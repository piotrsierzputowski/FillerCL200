# -*- coding: utf-8 -*-
"""Digital twin bridge - NON-BLOCKING version (IronPython 2.7 inside Machine Expert).

me_bridge.py runs a loop in the script and blocks the IDE. This script only starts a
Windows Forms timer and ends at once; the exchange runs in the timer ticks on the IDE thread,
so between ticks Machine Expert works normally (editors, online view, windows).

Tools > Scripting > Execute Script File... > me_bridge_bg.py
  1st run  -> starts the bridge
  2nd run  -> stops it (toggle)

Protocol (twin_client.py or twin_relay.py on the other side):
  PLC -> twin  UDP 127.0.0.1:5031  {"seq", "t", "dt_ms", "vars": {expr: value}}
                                   {"error": "..."}  (bad expression, refused or failed write)
  twin -> PLC  UDP 127.0.0.1:5030  {"subscribe": [expr, ...]}  replaces the list read every cycle
                                   {"write": {expr: value}}     only expressions starting with
                                                                one of WRITE_PREFIXES
Machine Expert reads any number of expressions in one call in about 200 ms, so the
subscription may be long (tested with 72); structures and arrays must be listed per element.
"""
import traceback
import System
LOG_FILE = System.IO.Path.Combine(System.IO.Path.GetTempPath(), "me_bridge_bg.log")


def flog(text):
    """Appends to %TEMP%\\me_bridge_bg.log (works even when the IDE message window does not)."""
    try:
        System.IO.File.AppendAllText(LOG_FILE, "%s  %s\r\n" % (System.DateTime.Now.ToString("HH:mm:ss.fff"), text))
    except Exception:
        pass


flog("---- script start")
try:
    import clr
    clr.AddReference("System.Windows.Forms")
    from System.Windows.Forms import Timer
    import socket
    import time
    import json
except Exception:
    flog("import failed:\n" + traceback.format_exc())
    raise

# ---------------------------------------------------------------- configuration
BRIDGE_ADDR = ("127.0.0.1", 5030)
TWIN_ADDR = ("127.0.0.1", 5031)
PERIOD_MS = 200                       # pause between ticks (the IDE works in this time)
RETRY_MS = 1000                       # pause after an error (e.g. logout)
MAX_ERRORS = 60                       # about 1 min without exchange -> stop

READ_VARS = [
    "worker_twinUdpTest.udiTxCnt",
    "worker_twinTest.udiRxCnt",
    "worker_twinTest.sLastRx",
    "MOTIONS_DOSING.distep_WorkDosing",
    "machine.center.state.out",
    "machine.tray.state.inOK",
]
# Writes are accepted only for these prefixes (simulation inputs, HMI command words, network data
# that in the simulator nobody else writes). Everything else is refused.
WRITE_PREFIXES = (
    "worker_twinTest.",
    "ETH_PDPToFl1_",            # safety controller PDP (NVL)
    "wMBRun_", "wMBStop_", "wMBStr_",   # HMI commands (Modbus words / bits)
    "machine.twin.", "twin_",   # digital twin variables (GVL_Twin, e.g. alarm mask)
    "wErr", "g_W_Tank_Err",     # HMI alarm clear words (wErrN_CLR, g_W_Tank_ErrN_CLR)
    "wMBDos_",                  # HMI dosing commands
)
STATS_EVERY = 100
KEY = "u2_twin_bridge"                # AppDomain slot holding the running bridge
# ------------------------------------------------------------------------------

try:
    _online = online
    _projects = projects
    _system = system
    _severity = Severity
    _change_option = OnlineChangeOption
except Exception:
    flog("script engine globals missing:\n" + traceback.format_exc())
    raise


def log(msg):
    flog(msg)
    try:
        _system.write_message(_severity.Information, "[twin] " + msg)
    except Exception:
        print(msg)


class Bridge(object):
    def __init__(self):
        self.names = list(READ_VARS)
        self.exprs = tuple(READ_VARS)
        self.onl = None
        self.sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.sock.bind(BRIDGE_ADDR)
        self.sock.setblocking(False)
        self.seq = 0
        self.t0 = time.time()
        self.t_prev = self.t0
        self.dt_ms = 0.0
        self.dts = []
        self.t_work = []
        self.writes = 0
        self.errors = 0
        self.paused = False
        self.timer = Timer()
        self.timer.Interval = PERIOD_MS
        self.timer.Tick += self.on_tick

    def connect(self):
        app = _projects.primary.active_application
        self.onl = _online.create_online_application(app)
        if not self.onl.is_logged_in:
            log("Login...")
            self.onl.login(_change_option.Keep, False)
        self.onl.read_values(self.exprs)

    def start(self):
        self.connect()
        self.timer.Start()
        log("Bridge started (%d ms), %d variables, twin %s:%d. Run the script again to stop."
            % (PERIOD_MS, len(self.names), TWIN_ADDR[0], TWIN_ADDR[1]))

    def stop(self):
        self.timer.Stop()
        self.timer.Dispose()
        try:
            self.sock.close()
        except Exception:
            pass
        try:
            if self.onl is not None:
                self.onl.Dispose()
        except Exception:
            pass
        log("Bridge stopped after %d cycles" % self.seq)

    def on_tick(self, sender, args):
        self.timer.Stop()                         # no re-entry while working
        # The user logged out: wait, never log in by ourselves (the user must be able to log out,
        # e.g. to download a new version). Exchange resumes when the user logs in again.
        try:
            logged = self.onl.is_logged_in
        except Exception:
            logged = False
        if not logged:
            if not self.paused:
                self.paused = True
                log("Application logged out - bridge waits for login (run the script again to stop)")
                self.send({"error": "ME: aplikacja wylogowana, most czeka na ponowne zalogowanie"})
            self.drain()
            self.timer.Interval = RETRY_MS
            self.timer.Start()
            return
        if self.paused:
            self.paused = False
            log("Application logged in again - exchange resumed")
        try:
            self.work()
            if self.errors:
                log("Exchange resumed after %d errors" % self.errors)
            self.errors = 0
            self.timer.Interval = PERIOD_MS
        except Exception as ex:
            self.errors += 1
            if self.errors == 1 or self.errors % 10 == 0:
                log("Error (%d): %s" % (self.errors, ex))
                flog(traceback.format_exc())
            if self.errors >= MAX_ERRORS:
                log("%d errors in a row - bridge stopped, run the script again" % MAX_ERRORS)
                System.AppDomain.CurrentDomain.SetData(KEY, None)
                self.stop()
                return
            self.timer.Interval = RETRY_MS
        self.timer.Start()

    def drain(self):
        # while paused: throw away queued requests, so old commands (e.g. Reset) are not replayed later
        while True:
            try:
                self.sock.recvfrom(65535)
            except Exception:
                return

    def send(self, msg):
        try:
            self.sock.sendto(json.dumps(msg), TWIN_ADDR)
        except socket.error:
            pass

    def find_bad(self, names):
        """Bisection: first expression that read_values refuses (a few calls of ~200 ms)."""
        lo = list(names)
        while len(lo) > 1:
            half = lo[:len(lo) // 2]
            try:
                self.onl.read_values(tuple(half))
                lo = lo[len(lo) // 2:]
            except Exception:
                lo = half
        return lo[0] if lo else "?"

    def subscribe(self, names):
        names = [str(n) for n in names if str(n).strip()]
        if names == self.names:
            return
        if names:
            try:
                self.onl.read_values(tuple(names))
            except Exception as ex:
                bad = self.find_bad(names)
                self.send({"error": "subscribe refused, cannot read '%s': %s" % (bad, ex)})
                log("Subscribe refused: '%s' (%s)" % (bad, ex))
                return
        self.names = names
        self.exprs = tuple(names)
        log("Subscribed %d variables" % len(names))

    def work(self):
        if self.onl is None:
            self.connect()
        ta = time.time()
        self.seq += 1

        # commands from the twin
        sub = None
        writes = {}
        while True:
            try:
                data, addr = self.sock.recvfrom(65535)
            except socket.error:
                break
            try:
                req = json.loads(data)
            except ValueError:
                continue
            if "subscribe" in req:
                sub = req["subscribe"]
            for expr, val in req.get("write", {}).items():
                writes[str(expr)] = str(val)
        if sub is not None:
            self.subscribe(sub)
        if writes:
            prepared = []
            for expr, val in writes.items():
                if expr.startswith(WRITE_PREFIXES):
                    self.onl.set_prepared_value(expr, val)
                    prepared.append(expr)
                else:
                    self.send({"error": "write refused (prefix not allowed): %s" % expr})
            if prepared:
                try:
                    self.onl.write_prepared_values()
                    self.writes += len(prepared)
                except Exception as ex:
                    for expr in prepared:
                        try:
                            self.onl.set_prepared_value(expr, "")
                        except Exception:
                            pass
                    self.send({"error": "write failed (%s): %s" % (", ".join(prepared), ex)})
                    log("Write failed: %s" % ex)

        # PLC -> twin
        if self.exprs:
            values = self.onl.read_values(self.exprs)
            vals = [str(v) for v in values]
        else:
            vals = []
        self.send({"seq": self.seq, "t": round(ta - self.t0, 3), "dt_ms": round(self.dt_ms, 1),
                   "vars": dict(zip(self.names, vals))})

        now = time.time()
        self.t_work.append((now - ta) * 1000.0)
        self.dt_ms = (now - self.t_prev) * 1000.0
        self.t_prev = now
        self.dts.append(self.dt_ms)
        if self.seq % STATS_EVERY == 0:
            log("seq %d  cycle avg %.0f ms (max %.0f)  IDE busy avg %.0f ms per tick  writes %d"
                % (self.seq, sum(self.dts) / len(self.dts), max(self.dts),
                   sum(self.t_work) / len(self.t_work), self.writes))
            self.dts = []
            self.t_work = []


def main():
    running = System.AppDomain.CurrentDomain.GetData(KEY)
    if running is not None:
        System.AppDomain.CurrentDomain.SetData(KEY, None)
        running.stop()
        return
    b = Bridge()
    try:
        b.start()
    except Exception:
        b.stop()
        raise
    System.AppDomain.CurrentDomain.SetData(KEY, b)


try:
    main()
except Exception:
    tb = traceback.format_exc()
    log("START FAILED - details in %s" % LOG_FILE)
    flog(tb)
    for line in tb.splitlines():
        try:
            _system.write_message(_severity.Error, "[twin] " + line)
        except Exception:
            pass
