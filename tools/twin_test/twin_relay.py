"""Digital twin relay: browser (production simulator) <-> me_bridge_bg.py in Machine Expert, for FL1 and FL2.

Each Machine Expert window (project FL1, project FL2) runs its own bridge script on its own UDP ports.
The relay passes the PLC data to the browser and copies the network variables between the two controllers
(FL1 -> FL2: ETH_FL1ToFL2*, FL2 -> FL1: ETH_FL2ToFL1*), because the simulators send no UDP themselves.
With one bridge only, that controller works as before and nothing is copied.

Browser side (HTTP, 127.0.0.1:8766, CORS open, so the simulator also works from file://);
?plc=FL1 | FL2 selects the controller, without it FL1:
  GET  /events      Server-Sent Events, one JSON message per bridge cycle (?plc=all: both controllers):
                    {"plc", "seq", "t", "dt_ms", "vars": {expr: value}} or {"plc", "error": "..."}
  POST /subscribe   {"vars": [expr, ...]}   list of PLC expressions to read every cycle
  POST /write       {"expr": "value", ...}  values to write (ST literals: TRUE, 16#FF, 12, 'txt')
  POST /exchange    {"on": true | false}    copying between FL1 and FL2 (on at start)
  GET  /status      relay state: FL1 at the top level, "plcs" both controllers, "exchange"
  GET  /recipes?path=<file.sqlite>   UniTouch recipe database (read-only): {"path", "current", "recipes":
                    [{"id", "name", "values": {parameter Id: value}}]}; without path: def.sqlite in the repository root

Bridge side (UDP, 127.0.0.1): FL1 data arrive on 5031, commands go to 5030; FL2: 5041 and 5040.
Do not run twin_client.py at the same time (it also listens on 5031).

Run:  python twin_relay.py        (Ctrl+C to stop)
"""
import argparse
import glob
import json
import os
import queue
import re
import socket
import sqlite3
import sys
import tempfile
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, quote, urlparse

HTTP_ADDR = ("127.0.0.1", 8766)
PORTS = {"FL1": (5031, 5030), "FL2": (5041, 5040)}     # (from the bridge, to the bridge), as in me_bridge_bg.py
OTHER = {"FL1": "FL2", "FL2": "FL1"}
RESUBSCRIBE_S = 3.0          # the bridge may be restarted - repeat the subscription
ALIVE_S = 3.0                # no data for this time: bridge not running or application logged out
REFRESH_S = 2.0              # exchange: changed values at once, all values every REFRESH_S
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
HMI_VARS_FILE = os.path.join(ROOT, "tools", "twin_test", "hmi_write_vars.txt")
HMI_PATH_FILE = os.path.join(tempfile.gettempdir(), "u2_twin_hmi_vars_path.txt")    # read by me_bridge_bg.py

DEFAULT_DB = os.path.join(ROOT, "def.sqlite")
META_COLS = {"ID", "ID_SORT", "NAME", "LEVEL", "GLOBAL", "PHOTO_NAME", "PDF_NAME", "DESCRIPTION_NAME", "TAGS_NAME"}


def read_recipes(path):
    """UniTouch def.sqlite: table PARAMETERS, one row per recipe, one column per parameter Id (display values)."""
    path = os.path.normpath(path or DEFAULT_DB)
    if os.path.splitext(path)[1].lower() not in (".sqlite", ".sqlite3", ".db"):
        raise ValueError("expected a .sqlite / .db file")
    if not os.path.isfile(path):
        raise ValueError("file not found: " + path)
    con = sqlite3.connect("file:%s?mode=ro" % quote(path.replace("\\", "/"), safe="/:"), uri=True)
    try:
        cols = [r[1] for r in con.execute("PRAGMA table_info(PARAMETERS)")]
        if not cols:
            raise ValueError("no PARAMETERS table (not a UniTouch recipe database)")
        recipes = []
        for row in con.execute("SELECT * FROM PARAMETERS ORDER BY ID_SORT, ID"):
            r = dict(zip(cols, row))
            recipes.append({"id": r.get("ID"), "name": r.get("NAME"),
                            "values": {k: v for k, v in r.items() if k not in META_COLS and v is not None}})
        current = None
        try:
            v = con.execute("SELECT CURRENT_RECIPE_ID FROM VOLATILE_PARAMETERS LIMIT 1").fetchone()
            current = v[0] if v else None
        except sqlite3.Error:
            pass
        return {"path": path, "current": current, "recipes": recipes}
    finally:
        con.close()


def exchange_exprs(src):
    """Network variables sent by filler src, one expression per elementary element (structures expanded):
    read from the sender list GV_ETH_FLx_TO_FLy and the structure definitions in the PLC project."""
    n = src[-1]
    app = os.path.join(ROOT, "fl%s_unilever_CL200" % n, "fl%s_unilever_CL200.fbsproj" % n, "MyController.device.xml.v3^",
                       "Plc Logic.plclogic.xml.v3^", "Application.application.xml.v3^")

    def read(path):
        with open(path, encoding="utf-8-sig") as f:
            return re.sub(r"//[^\n]*|\(\*.*?\*\)", "", f.read(), flags=re.S)

    def fields(text):
        return re.findall(r"^[ \t]*(\w+)[ \t]*:[ \t]*(\w+)[^;\n]*;", text, re.M)

    structs = {os.path.basename(p)[:-7].lower(): p for p in glob.glob(glob.escape(app) + "/**/*.struct", recursive=True)}

    def expand(name, typ):
        if typ.lower() not in structs:
            return [name]
        body = re.search(r"\bSTRUCT\b(.*?)\bEND_STRUCT\b", read(structs[typ.lower()]), re.S).group(1)
        return [e for f, t in fields(body) for e in expand(name + "." + f, t)]

    text = read(os.path.join(app, "ETH_WORK", "GV_ETH", "GV", "GV_ETH_%s_TO_%s.gvl.xml.v3" % (src, OTHER[src])))
    body = re.search(r"\bVAR_GLOBAL\b(.*?)\bEND_VAR\b", text, re.S).group(1)
    return [e for name, typ in fields(body) for e in expand(name, typ)]


def literal(value):
    """Machine Expert returns typed literals (UDINT#56, WORD#16#0003): the part to write back."""
    return re.sub(r"^[A-Za-z_]\w*#", "", value)


class Plc:
    """One controller: the UDP link to its bridge and the last data."""

    def __init__(self, name):
        self.name = name
        self.udp = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.subscription = []       # asked by the browser
        self.exchange = []           # network variables this controller sends to the other one
        self.last = None
        self.last_time = 0.0
        self.packets = 0
        self.error = None
        self.sent = {}               # network variables last written to this controller
        self.refresh_time = 0.0

    def to_bridge(self, msg):
        self.udp.sendto(json.dumps(msg).encode("utf-8"), ("127.0.0.1", PORTS[self.name][1]))

    def age(self):
        return time.time() - self.last_time if self.last_time else None

    def alive(self):
        return self.last_time > 0 and self.age() < ALIVE_S

    def subscribe(self):
        names = list(dict.fromkeys(self.subscription + self.exchange))
        if names:
            self.to_bridge({"subscribe": names})

    def status(self):
        age = self.age()
        return {"bridge_alive": self.alive(), "last_age_s": None if age is None else round(age, 2),
                "packets": self.packets, "error": self.error, "subscription": len(self.subscription)}


lock = threading.RLock()
clients = []                 # (queue, controller or "all") per SSE client
plcs = {name: Plc(name) for name in PORTS}
exchange = {"on": True, "running": False, "writes": 0}


def broadcast(name, text):
    with lock:
        for q, want in list(clients):
            if want in (name, "all"):
                try:
                    q.put_nowait(text)
                except queue.Full:
                    pass


def copy_to_other(src, values):
    """Network variables of src -> the other controller, like the network variable lists on the machine."""
    dst = plcs[OTHER[src.name]]
    with lock:
        running = exchange["on"] and src.alive() and dst.alive()
        if running != exchange["running"]:
            exchange["running"] = running
            print("exchange FL1 <-> FL2: " + ("running" if running else "stopped"), flush=True)
        if not dst.alive():
            dst.sent = {}
        if not running:
            return
        now = time.time()
        new = {e: literal(values[e]) for e in src.exchange if e in values}
        if now - dst.refresh_time >= REFRESH_S:
            dst.refresh_time = now
            writes = new
        else:
            writes = {e: v for e, v in new.items() if dst.sent.get(e) != v}
        dst.sent = new
        exchange["writes"] += len(writes)
    if writes:
        dst.to_bridge({"write": writes})


def bridge_listener(plc):
    while True:
        try:
            data, _ = plc.udp.recvfrom(1 << 20)
        except ConnectionResetError:          # Windows: ICMP after a send to a closed port
            continue
        except OSError:
            time.sleep(0.2)
            continue
        try:
            msg = json.loads(data.decode("utf-8", "replace"))
        except ValueError:
            continue
        if msg.get("plc", plc.name) != plc.name:
            continue                          # bridge of the other project on this port
        msg["plc"] = plc.name
        with lock:
            plc.packets += 1
            if "error" in msg:
                if msg["error"] != plc.error:
                    print("bridge %s: %s" % (plc.name, msg["error"]), flush=True)
                plc.error = msg["error"]
            else:
                plc.last_time = time.time()
                plc.last = msg
                plc.error = None
        broadcast(plc.name, json.dumps(msg))
        if "vars" in msg:
            copy_to_other(plc, msg["vars"])


def resubscriber():
    while True:
        time.sleep(RESUBSCRIBE_S)
        for plc in plcs.values():
            with lock:
                plc.subscribe()


class Handler(BaseHTTPRequestHandler):
    def handle(self):
        try:
            super().handle()
        except (ConnectionAbortedError, ConnectionResetError, BrokenPipeError):
            pass                     # the browser closed the connection (page reload) - not an error

    protocol_version = "HTTP/1.1"

    def log_message(self, fmt, *args):       # quiet
        pass

    def _cors(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")

    def _json(self, obj, code=200):
        body = json.dumps(obj).encode("utf-8")
        self.send_response(code)
        self._cors()
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _plc(self, default="FL1"):
        """Controller from ?plc=...; None (and an error reply) for an unknown one."""
        name = (parse_qs(urlparse(self.path).query).get("plc") or [default])[0].upper()
        if name in plcs or (name == "ALL" and self.command == "GET"):
            return name.replace("ALL", "all")
        self._json({"error": "unknown plc: " + name}, 400)
        return None

    def _body(self):
        n = int(self.headers.get("Content-Length", 0) or 0)
        return json.loads(self.rfile.read(n) or b"{}")

    def do_OPTIONS(self):
        self.send_response(204)
        self._cors()
        self.send_header("Content-Length", "0")
        self.end_headers()

    def do_GET(self):
        if self.path.startswith("/events"):
            want = self._plc()
            if want is None:
                return
            self.send_response(200)
            self._cors()
            self.send_header("Content-Type", "text/event-stream")
            self.send_header("Cache-Control", "no-cache")
            self.send_header("Connection", "keep-alive")
            self.end_headers()
            q = queue.Queue(maxsize=40)
            with lock:
                clients.append((q, want))
                lasts = [p.last for p in plcs.values() if p.last is not None and want in (p.name, "all")]
            try:
                for last in lasts:
                    self.wfile.write(("data: " + json.dumps(last) + "\n\n").encode("utf-8"))
                    self.wfile.flush()
                while True:
                    try:
                        text = q.get(timeout=5)
                        self.wfile.write(("data: " + text + "\n\n").encode("utf-8"))
                    except queue.Empty:
                        self.wfile.write(b": keep-alive\n\n")
                    self.wfile.flush()
            except (BrokenPipeError, ConnectionResetError, ConnectionAbortedError, OSError):
                pass
            finally:
                with lock:
                    if (q, want) in clients:
                        clients.remove((q, want))
            return
        if self.path.startswith("/recipes"):
            q = parse_qs(urlparse(self.path).query)
            try:
                self._json(read_recipes((q.get("path") or [""])[0].strip().strip('"')))
            except (ValueError, sqlite3.Error) as ex:
                self._json({"error": str(ex)}, 400)
            return
        if self.path.startswith("/status"):
            with lock:
                self._json(dict(plcs["FL1"].status(), clients=len(clients),
                                plcs={p.name: p.status() for p in plcs.values()}, exchange=dict(exchange)))
            return
        self._json({"error": "unknown path"}, 404)

    def do_POST(self):
        try:
            body = self._body()
        except ValueError:
            self._json({"error": "bad JSON"}, 400)
            return
        if self.path.startswith("/exchange"):
            with lock:
                exchange["on"] = bool(body.get("on", True))
            print("exchange FL1 <-> FL2: " + ("on" if exchange["on"] else "off"))
            self._json({"ok": True, "on": exchange["on"]})
            return
        name = self._plc()
        if name is None:
            return
        plc = plcs[name]
        if self.path.startswith("/subscribe"):
            vars_ = [str(v) for v in body.get("vars", [])]
            with lock:
                plc.subscription = vars_
                plc.subscribe()
            print(f"subscribe {name}: {len(vars_)} variables")
            self._json({"ok": True, "count": len(vars_)})
            return
        if self.path.startswith("/write"):
            writes = {str(k): str(v) for k, v in body.items()}
            plc.to_bridge({"write": writes})
            if "quiet" not in self.path:      # /write?quiet: periodic writes (HMI ready), no terminal line
                print("write " + name + ": " + ", ".join(f"{k}={v}" for k, v in writes.items()))
            self._json({"ok": True, "count": len(writes)})
            return
        self._json({"error": "unknown path"}, 404)


def publish_hmi_path():
    """The bridge script runs from the Machine Expert folder: tell it where the list of writable HMI variables is."""
    try:
        with open(HMI_PATH_FILE, "w", encoding="utf-8") as f:
            f.write(HMI_VARS_FILE)
    except OSError as ex:
        print("cannot write %s: %s" % (HMI_PATH_FILE, ex))


def main():
    global HTTP_ADDR
    sys.stdout.reconfigure(line_buffering=True)
    # other ports: tests without ME; the simulator page then needs ?relay=http://127.0.0.1:<http port>
    ap = argparse.ArgumentParser(description="Digital twin relay: browser <-> Machine Expert (FL1, FL2)")
    ap.add_argument("ports", nargs="*", type=int, help="FL1: <port from bridge> <port to bridge> [http port]")
    ap.add_argument("--fl2", nargs=2, type=int, metavar=("FROM", "TO"), help="FL2: port from bridge, port to bridge")
    ap.add_argument("--no-exchange", action="store_true", help="do not copy the variables between FL1 and FL2")
    args = ap.parse_args()
    if len(args.ports) >= 2:
        PORTS["FL1"] = tuple(args.ports[:2])
    if len(args.ports) >= 3:
        HTTP_ADDR = ("127.0.0.1", args.ports[2])
    if args.fl2:
        PORTS["FL2"] = tuple(args.fl2)
    exchange["on"] = not args.no_exchange
    try:
        for plc in plcs.values():
            plc.exchange = exchange_exprs(plc.name)
        print("exchange variables: " + ", ".join("%s -> %s %d" % (p.name, OTHER[p.name], len(p.exchange)) for p in plcs.values()))
    except (OSError, AttributeError) as ex:
        for plc in plcs.values():
            plc.exchange = []
        exchange["on"] = False
        print("exchange FL1 <-> FL2 off, cannot read the variable lists of the projects: %s" % ex)
    # on Windows SO_REUSEADDR lets a second relay bind the same port silently; fail instead
    ThreadingHTTPServer.allow_reuse_address = False
    for plc in plcs.values():
        plc.udp.bind(("127.0.0.1", PORTS[plc.name][0]))
        threading.Thread(target=bridge_listener, args=(plc,), daemon=True).start()
    threading.Thread(target=resubscriber, daemon=True).start()
    srv = ThreadingHTTPServer(HTTP_ADDR, Handler)
    srv.daemon_threads = True
    print(f"Twin relay: http://{HTTP_ADDR[0]}:{HTTP_ADDR[1]}  (bridge UDP in/out: FL1 {PORTS['FL1']}, FL2 {PORTS['FL2']})")
    if not args.ports:           # not for tests on other ports
        publish_hmi_path()
    srv.serve_forever()


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
