"""Test of twin_relay.py without Machine Expert: two simulated bridges (FL1, FL2) on other ports.

Run:  python test_twin_relay.py        (about 15 s; a running relay and bridges are not disturbed)
"""
import json
import os
import socket
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.request

HTTP = 18766
PORTS = {"FL1": (15031, 15030), "FL2": (15041, 15040)}      # (to the relay, from the relay)
URL = "http://127.0.0.1:%d" % HTTP


class FakeBridge(threading.Thread):
    """Answers like me_bridge_bg.py: subscribed values every 100 ms, writes into the 'PLC' memory."""

    def __init__(self, name):
        super().__init__(daemon=True)
        self.name_, self.mem, self.names, self.written, self.run_ = name, {}, [], [], True
        self.sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.sock.bind(("127.0.0.1", PORTS[name][1]))
        self.sock.setblocking(False)

    def run(self):
        while True:
            time.sleep(0.1)
            while True:
                try:
                    req = json.loads(self.sock.recvfrom(65535)[0])
                except OSError:
                    break
                self.names = req.get("subscribe", self.names)
                for k, v in req.get("write", {}).items():
                    self.mem[k] = v
                    self.written.append(k)
            if self.run_:
                msg = {"plc": self.name_, "seq": 1, "vars": {n: self.mem.get(n, "FALSE") for n in self.names}}
                self.sock.sendto(json.dumps(msg).encode(), ("127.0.0.1", PORTS[self.name_][0]))


def post(path, obj):
    req = urllib.request.Request(URL + path, json.dumps(obj).encode(), {"Content-Type": "application/json"})
    return json.load(urllib.request.urlopen(req, timeout=5))


def get(path):
    return json.load(urllib.request.urlopen(URL + path, timeout=5))


def events(plc, seconds):
    got = []
    with urllib.request.urlopen(URL + "/events" + plc, timeout=5) as r:
        t = time.time()
        while time.time() - t < seconds:
            line = r.readline()
            if line.startswith(b"data: "):
                got.append(json.loads(line[6:]))
    return got


def wait(cond, seconds=5.0):
    t = time.time()
    while time.time() - t < seconds:
        if cond():
            return True
        time.sleep(0.05)
    return False


results = []


def check(name, ok):
    results.append(bool(ok))
    print(("ok    " if ok else "ERROR ") + name, flush=True)


def main():
    relay = subprocess.Popen([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), "twin_relay.py"),
                              str(PORTS["FL1"][0]), str(PORTS["FL1"][1]), str(HTTP),
                              "--fl2", str(PORTS["FL2"][0]), str(PORTS["FL2"][1])], stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    try:
        f1, f2 = FakeBridge("FL1"), FakeBridge("FL2")
        f1.start()
        time.sleep(1.0)
        # FL1 alone: as before
        post("/subscribe", {"vars": ["twin_dwCmd"]})
        f1.mem["twin_dwCmd"] = "DWORD#16#0001"
        check("FL1 alone: data without ?plc", any(e["vars"].get("twin_dwCmd") == "DWORD#16#0001" for e in events("", 1.5)))
        st = get("/status")
        check("FL1 alone: status", st["bridge_alive"] and not st["plcs"]["FL2"]["bridge_alive"] and not st["exchange"]["running"])
        # both
        f2.start()
        check("both: exchange running", wait(lambda: get("/status")["exchange"]["running"]))
        f1.mem.update({"ETH_FL1ToFL2_Cnt": "INT#77", "ETH_FL1ToFL2_CenterPSEActPos": "REAL#12.5",
                       "ETH_FL1ToFL2_fl2_FillingMode": "WORD#16#0002", "ETH_FL1ToFL2_Cmd.startCmd": "TRUE"})
        check("FL1 -> FL2", wait(lambda: [f2.mem.get(k) for k in ("ETH_FL1ToFL2_Cnt", "ETH_FL1ToFL2_CenterPSEActPos",
              "ETH_FL1ToFL2_fl2_FillingMode", "ETH_FL1ToFL2_Cmd.startCmd")] == ["77", "12.5", "16#0002", "TRUE"]))
        f2.mem.update({"ETH_FL2ToFL1_Ack.startDone": "TRUE", "ETH_FL2ToFL1_State.workState.nState": "DINT#6"})
        check("FL2 -> FL1", wait(lambda: f1.mem.get("ETH_FL2ToFL1_Ack.startDone") == "TRUE"
              and f1.mem.get("ETH_FL2ToFL1_State.workState.nState") == "6"))
        check("only network variables written", all(k.startswith("ETH_FL1ToFL2") for k in f2.written)
              and all(k.startswith("ETH_FL2ToFL1") for k in f1.written))
        f1.mem["ETH_FL2ToFL1_Ack.startDone"] = "FALSE"
        check("receiver overwrote a value: refreshed", wait(lambda: f1.mem["ETH_FL2ToFL1_Ack.startDone"] == "TRUE", 3.5))
        # browser: each controller separately
        post("/subscribe?plc=FL2", {"vars": ["machine.state.active"]})
        post("/write?plc=FL2", {"wMBRun_StartReset.5": "TRUE"})
        check("write to FL2 only", wait(lambda: f2.mem.get("wMBRun_StartReset.5") == "TRUE") and "wMBRun_StartReset.5" not in f1.mem)
        check("events FL2 only", (lambda e: e and all(x["plc"] == "FL2" for x in e) and "machine.state.active" in e[-1]["vars"])(events("?plc=FL2", 1)))
        check("events without ?plc: FL1 only", all(x["plc"] == "FL1" for x in events("", 1)))
        check("events ?plc=all", {x["plc"] for x in events("?plc=all", 1)} == {"FL1", "FL2"})
        try:
            post("/write?plc=FL3", {"a": "1"})
            check("unknown plc refused", False)
        except urllib.error.HTTPError as ex:
            check("unknown plc refused", ex.code == 400)
        # switched off / one bridge stopped
        post("/exchange", {"on": False})
        time.sleep(0.5)
        n = len(f2.written)
        time.sleep(2.5)
        check("exchange off: nothing written", len(f2.written) == n)
        post("/exchange", {"on": True})
        check("exchange on again", wait(lambda: len(f2.written) > n))
        f2.run_ = False
        time.sleep(3.5)
        n = len(f2.written)
        time.sleep(2.5)
        check("FL2 stopped: exchange stopped", len(f2.written) == n and not get("/status")["exchange"]["running"])
    finally:
        relay.terminate()
        out = relay.communicate(timeout=5)[0].decode("utf-8", "replace")
    if not all(results):
        print(out)
    print("%d of %d ok" % (sum(results), len(results)))
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
