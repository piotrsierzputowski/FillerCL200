# -*- coding: utf-8 -*-
"""Digital twin bridge - NON-BLOCKING version (IronPython 2.7 inside Machine Expert).

me_bridge.py runs a loop in the script and blocks the IDE. This script only starts a
Windows Forms timer and ends at once; the exchange runs in the timer ticks on the IDE thread,
so between ticks Machine Expert works normally (editors, online view, windows).

Tools > Scripting > Execute Script File... > me_bridge_bg.py
  1st run  -> starts the bridge
  2nd run  -> stops it (toggle)

Protocol the same as me_bridge.py (twin_client.py works with both):
  PLC -> twin  UDP 127.0.0.1:5031  {"seq", "t", "dt_ms", "vars": {expr: value}}
  twin -> PLC  UDP 127.0.0.1:5030  {"write": {expr: value}}   (only WRITE_VARS)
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
WRITE_VARS = [
    "worker_twinTest.udiRxCnt",
    "worker_twinTest.sLastRx",
]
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
        self.exprs = tuple(READ_VARS)
        self.allowed = set(WRITE_VARS)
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
        self.timer = Timer()
        self.timer.Interval = PERIOD_MS
        self.timer.Tick += self.on_tick

    def connect(self):
        app = _projects.primary.active_application
        self.onl = _online.create_online_application(app)
        if not self.onl.is_logged_in:
            log("Login...")
            self.onl.login(_change_option.Keep, False)
        for e in READ_VARS:                       # clear message for a wrong name
            try:
                self.onl.read_value(e)
            except Exception as ex:
                raise Exception("Cannot read '%s': %s" % (e, ex))

    def start(self):
        self.connect()
        self.timer.Start()
        log("Bridge started (%d ms), %d variables, twin %s:%d. Run the script again to stop."
            % (PERIOD_MS, len(READ_VARS), TWIN_ADDR[0], TWIN_ADDR[1]))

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
            # A new online application cannot be created after the script has ended
            # ("Stack empty"), so keep the existing one and try to log it in again.
            if "not logged in" in str(ex):
                try:
                    self.onl.login(_change_option.Keep, False)
                    log("Logged in again")
                except Exception as ex2:
                    if self.errors == 1 or self.errors % 10 == 0:
                        log("Login failed: %s" % ex2)
            if self.errors >= MAX_ERRORS:
                log("%d errors in a row - bridge stopped, run the script again" % MAX_ERRORS)
                System.AppDomain.CurrentDomain.SetData(KEY, None)
                self.stop()
                return
            self.timer.Interval = RETRY_MS
        self.timer.Start()

    def work(self):
        if self.onl is None:
            self.connect()
        ta = time.time()
        self.seq += 1
        values = self.onl.read_values(self.exprs)
        msg = {"seq": self.seq, "t": round(ta - self.t0, 3), "dt_ms": round(self.dt_ms, 1),
               "vars": dict(zip(READ_VARS, [str(v) for v in values]))}
        try:
            self.sock.sendto(json.dumps(msg), TWIN_ADDR)
        except socket.error:
            pass

        prepared = 0
        while True:
            try:
                data, addr = self.sock.recvfrom(65535)
            except socket.error:
                break
            try:
                req = json.loads(data)
            except ValueError:
                continue
            for expr, val in req.get("write", {}).items():
                if expr in self.allowed:
                    self.onl.set_prepared_value(expr, str(val))
                    prepared += 1
        if prepared:
            self.onl.write_prepared_values()
            self.writes += prepared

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
