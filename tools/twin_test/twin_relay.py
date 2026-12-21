"""Digital twin relay: browser (production simulator) <-> me_bridge_bg.py (Machine Expert).

Browser side (HTTP, 127.0.0.1:8766, CORS open, so the simulator also works from file://):
  GET  /events      Server-Sent Events, one JSON message per bridge cycle:
                    {"seq", "t", "dt_ms", "vars": {expr: value}} or {"error": "..."}
  POST /subscribe   {"vars": [expr, ...]}   list of PLC expressions to read every cycle
  POST /write       {"expr": "value", ...}  values to write (ST literals: TRUE, 16#FF, 12, 'txt')
  GET  /status      relay state (bridge alive, last cycle)
  GET  /recipes?path=<file.sqlite>   UniTouch recipe database (read-only): {"path", "current", "recipes":
                    [{"id", "name", "values": {parameter Id: value}}]}; without path: def.sqlite in the repository root

Bridge side (UDP): PLC data arrive on 5031, commands go to the bridge on 5030.
Do not run twin_client.py at the same time (it also listens on 5031).

Run:  python twin_relay.py        (Ctrl+C to stop)
"""
import json
import os
import queue
import sqlite3
import socket
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, quote, urlparse

HTTP_ADDR = ("127.0.0.1", 8766)
FROM_BRIDGE = ("127.0.0.1", 5031)
TO_BRIDGE = ("127.0.0.1", 5030)
RESUBSCRIBE_S = 3.0          # the bridge may be restarted - repeat the subscription

DEFAULT_DB = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "def.sqlite"))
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


udp = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
lock = threading.Lock()
clients = []                 # one queue per SSE client
state = {"subscription": [], "last": None, "last_time": 0.0, "packets": 0, "error": None}


def to_bridge(msg):
    udp.sendto(json.dumps(msg).encode("utf-8"), TO_BRIDGE)


def broadcast(text):
    with lock:
        for q in list(clients):
            try:
                q.put_nowait(text)
            except queue.Full:
                pass


def bridge_listener():
    while True:
        try:
            data, _ = udp.recvfrom(1 << 20)
        except ConnectionResetError:          # Windows: ICMP after a send to a closed port
            continue
        except OSError:
            time.sleep(0.2)
            continue
        text = data.decode("utf-8", "replace")
        try:
            msg = json.loads(text)
        except ValueError:
            continue
        with lock:
            state["packets"] += 1
            state["last_time"] = time.time()
            if "error" in msg:
                if msg["error"] != state["error"]:
                    print("bridge: " + msg["error"], flush=True)
                state["error"] = msg["error"]
            else:
                state["last"] = msg
                state["error"] = None
        broadcast(text)


def resubscriber():
    while True:
        time.sleep(RESUBSCRIBE_S)
        with lock:
            sub = list(state["subscription"])
        if sub:
            to_bridge({"subscribe": sub})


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
            self.send_response(200)
            self._cors()
            self.send_header("Content-Type", "text/event-stream")
            self.send_header("Cache-Control", "no-cache")
            self.send_header("Connection", "keep-alive")
            self.end_headers()
            q = queue.Queue(maxsize=20)
            with lock:
                clients.append(q)
                last = state["last"]
            try:
                if last is not None:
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
                    if q in clients:
                        clients.remove(q)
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
                age = time.time() - state["last_time"] if state["last_time"] else None
                self._json({"bridge_alive": age is not None and age < 3.0,
                            "last_age_s": None if age is None else round(age, 2),
                            "packets": state["packets"], "error": state["error"],
                            "subscription": len(state["subscription"]), "clients": len(clients)})
            return
        self._json({"error": "unknown path"}, 404)

    def do_POST(self):
        try:
            body = self._body()
        except ValueError:
            self._json({"error": "bad JSON"}, 400)
            return
        if self.path.startswith("/subscribe"):
            vars_ = [str(v) for v in body.get("vars", [])]
            with lock:
                state["subscription"] = vars_
            to_bridge({"subscribe": vars_})
            print(f"subscribe: {len(vars_)} variables")
            self._json({"ok": True, "count": len(vars_)})
            return
        if self.path.startswith("/write"):
            writes = {str(k): str(v) for k, v in body.items()}
            to_bridge({"write": writes})
            if "quiet" not in self.path:      # /write?quiet: periodic writes (HMI ready), no terminal line
                print("write: " + ", ".join(f"{k}={v}" for k, v in writes.items()))
            self._json({"ok": True, "count": len(writes)})
            return
        self._json({"error": "unknown path"}, 404)


def main():
    global FROM_BRIDGE, TO_BRIDGE, HTTP_ADDR
    sys.stdout.reconfigure(line_buffering=True)
    # optional: python twin_relay.py <port from bridge> <port to bridge> [http port]  (tests without ME;
    # the simulator page then needs ?relay=http://127.0.0.1:<http port>)
    if len(sys.argv) >= 3:
        FROM_BRIDGE = ("127.0.0.1", int(sys.argv[1]))
        TO_BRIDGE = ("127.0.0.1", int(sys.argv[2]))
    if len(sys.argv) >= 4:
        HTTP_ADDR = ("127.0.0.1", int(sys.argv[3]))
    # on Windows SO_REUSEADDR lets a second relay bind the same port silently; fail instead
    ThreadingHTTPServer.allow_reuse_address = False
    udp.bind(FROM_BRIDGE)
    threading.Thread(target=bridge_listener, daemon=True).start()
    threading.Thread(target=resubscriber, daemon=True).start()
    srv = ThreadingHTTPServer(HTTP_ADDR, Handler)
    srv.daemon_threads = True
    print(f"Twin relay: http://{HTTP_ADDR[0]}:{HTTP_ADDR[1]}  (bridge UDP in {FROM_BRIDGE[1]}, out {TO_BRIDGE[1]})")
    srv.serve_forever()


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
