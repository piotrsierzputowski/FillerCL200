"""Digital twin test client (CPython 3) for me_bridge.py.

Receives PLC variables from the bridge (UDP 5031), prints them, and once a second
writes worker_twinTest.udiRxCnt = <k> and worker_twinTest.sLastRx = 'TWIN <k>'.
Measures the round trip: time from sending the write until the value comes back in the read data.

Run:  python twin_client.py      (Ctrl+C to stop)
"""
import json
import socket
import sys
import time

TWIN_ADDR = ("127.0.0.1", 5031)
BRIDGE_ADDR = ("127.0.0.1", 5030)
ECHO_VAR = "worker_twinTest.udiRxCnt"


def main():
    sys.stdout.reconfigure(line_buffering=True)
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.bind(TWIN_ADDR)
    sock.settimeout(0.05)
    print(f"Twin listening on {TWIN_ADDR}, writing to the bridge {BRIDGE_ADDR}")
    k = 0
    t_write = None
    k_pending = None
    t_next = time.time() + 1.0
    last_print = 0.0
    rtts = []
    while True:
        try:
            data, _ = sock.recvfrom(65535)
            msg = json.loads(data)
            v = msg["vars"]
            # ME returns typed literals, e.g. 'UDINT#56' -> compare the part after '#'
            echo = str(v.get(ECHO_VAR, "")).split("#")[-1]
            if k_pending is not None and echo == str(k_pending):
                rtts.append((time.time() - t_write) * 1000)
                k_pending = None
            if time.time() - last_print > 1.0:
                last_print = time.time()
                rtt = f"{sum(rtts)/len(rtts):.0f} ms" if rtts else "-"
                print(f"seq {msg['seq']:6d} dt {msg['dt_ms']:6.1f} ms  round trip {rtt}  {v}")
                rtts.clear()
        except socket.timeout:
            pass
        except ConnectionResetError:
            pass
        if time.time() >= t_next:
            t_next += 1.0
            k += 1
            req = {"write": {ECHO_VAR: str(k), "worker_twinTest.sLastRx": f"'TWIN {k}'"}}
            sock.sendto(json.dumps(req).encode(), BRIDGE_ADDR)
            t_write = time.time()
            k_pending = k


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
