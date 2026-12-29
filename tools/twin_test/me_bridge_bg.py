# -*- coding: utf-8 -*-
"""Digital twin bridge - NON-BLOCKING version (IronPython 2.7 inside Machine Expert).

me_bridge.py runs a loop in the script and blocks the IDE. This script only starts a
Windows Forms timer and ends at once; the exchange runs in the timer ticks on the IDE thread,
so between ticks Machine Expert works normally (editors, online view, windows).

Tools > Scripting > Execute Script File... > me_bridge_bg.py
  1st run  -> starts the bridge
  2nd run  -> stops it (toggle)
Closing the project stops the bridge: after reopening run the script again. (A bridge that stayed in the window
kept its port, and the projects may come back in the other window.)

Two controllers: run the script in both Machine Expert windows (FL1 and FL2 project). The filler is taken
from the file name of the open project; each one has its own ports and log file (see STATIONS).

Writes go out only while the controller is in simulation mode (Online > Simulation): never to a real PLC.

Protocol (twin_client.py or twin_relay.py on the other side), ports of FL1:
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

# filler: (UDP port of this script, UDP port of the relay, log file); the same ports are in twin_relay.py
STATIONS = {
    "FL1": (5030, 5031, "me_bridge_bg.log"),
    "FL2": (5040, 5041, "me_bridge_bg_FL2.log"),
}


def station_of_project():
    """FL2 when the file name of the open project starts with fl2, else FL1."""
    try:
        name = System.IO.Path.GetFileName(str(projects.primary.path).rstrip("\\/"))
    except Exception:
        name = ""
    return "FL2" if name.lower().startswith("fl2") else "FL1"


STATION = station_of_project()
LOG_FILE = System.IO.Path.Combine(System.IO.Path.GetTempPath(), STATIONS[STATION][2])


def flog(text):
    """Appends to LOG_FILE in %TEMP% (works even when the IDE message window does not)."""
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
BRIDGE_ADDR = ("127.0.0.1", STATIONS[STATION][0])
TWIN_ADDR = ("127.0.0.1", STATIONS[STATION][1])
PERIOD_MS = 200                       # pause between ticks (the IDE works in this time)
RETRY_MS = 1000                       # pause after an error (e.g. logout)
SPARE_HANDLES = 20                    # online handles prepared at the start, see Bridge.next_handle
NOT_LOGGED_RETRY = 3                  # reads refused with "Not logged in" although logged in -> next handle
BUSY_FLAGS = 2 + 4 + 64 + 256 + 512 + 1024   # OperatingState: download, online change, run after download, exit, delete, reset
READY_TICKS = 3                       # PLC in RUN for so many checks after a login -> exchange starts again
FRESH_S = 5.0                         # new program in the PLC: next handle so many seconds after compileinfo was written
MAX_ERRORS = 60                       # about 1 min without exchange -> stop

READ_VARS = [                         # until the first subscription; variables of both projects
    "MOTIONS_DOSING.distep_WorkDosing",
    "machine.center.state.out",
    "machine.tray.state.inOK",
]
# Writes are accepted only for these prefixes (simulation inputs, HMI command words, network data
# that in the simulator nobody else writes). Everything else is refused.
WRITE_PREFIXES = (
    "worker_twinTest.",
    "ETH_PDPToFl1_" if STATION == "FL1" else "ETH_PDPToFl2_",   # safety controller PDP (NVL)
    "wMBRun_", "wMBStop_", "wMBStr_",   # HMI commands (Modbus words / bits)
    "machine.twin.", "twin_",   # digital twin variables (GVL_Twin, e.g. alarm mask)
    "wErr", "g_W_Tank_Err",     # HMI alarm clear words (wErrN_CLR, g_W_Tank_ErrN_CLR)
    "wMBDos_",                  # HMI dosing commands
)
# Network variables received from the other filler (NVL): twin_relay.py copies them between the two simulators,
# because the simulator sends no UDP. Written only when the simulation mode is confirmed.
EXCHANGE_PREFIX = "ETH_FL2ToFL1" if STATION == "FL1" else "ETH_FL1ToFL2"
# The HMI replica may also write the parameters / command words of its menu: the list is generated by
# build_hmi_data.py into tools/twin_test/hmi_write_vars.txt (base variable names, one per line).
# The list is read again when the file changes (after build_hmi_data.py), no restart of the bridge needed.
HMI_VARS_FILE = "hmi_write_vars.txt"
HMI_PATH_FILE = "u2_twin_hmi_vars_path.txt"      # in %TEMP%, written by twin_relay.py
_hmi_path = [None]
_hmi_tried = []


def _find_hmi_vars():
    """Looks for hmi_write_vars.txt, first hit wins:
      1. tools/twin_test above the folder of the project open in ME,
      2. the path written to %TEMP% by twin_relay.py at its start (HMI_PATH_FILE),
      3. tools/twin_test above the current folder (depends on how the project was opened),
      4. next to this script (a copy there gets old, so it comes last).
    _hmi_tried keeps what was checked, for the log."""
    P = System.IO.Path
    F = System.IO.File
    del _hmi_tried[:]
    cands = []

    def above(d):
        while d:
            cands.append(P.Combine(d, "tools", "twin_test", HMI_VARS_FILE))
            d = P.GetDirectoryName(d)

    def from_project():
        above(P.GetDirectoryName(str(projects.primary.path).rstrip("\\/")))

    def from_relay():
        f = P.Combine(P.GetTempPath(), HMI_PATH_FILE)
        if F.Exists(f):
            cands.append(F.ReadAllText(f).strip())
        else:
            _hmi_tried.append("relay: no " + f)

    def from_current():
        above(System.IO.Directory.GetCurrentDirectory())

    def from_script():
        cands.append(P.Combine(P.GetDirectoryName(P.GetFullPath(__file__)), HMI_VARS_FILE))

    for name, source in (("project", from_project), ("relay", from_relay),
                         ("current folder", from_current), ("script folder", from_script)):
        del cands[:]
        try:
            source()
            for c in cands:
                if F.Exists(c):
                    return c
            if cands:
                _hmi_tried.append("%s: not in %s" % (name, cands[0]))
        except Exception as ex:
            _hmi_tried.append("%s: %s" % (name, ex))
    return None


def hmi_vars_path():
    if not _hmi_path[0] or not System.IO.File.Exists(_hmi_path[0]):
        _hmi_path[0] = _find_hmi_vars()
    return _hmi_path[0]


def load_hmi_vars():
    path = hmi_vars_path()
    if not path or not System.IO.File.Exists(path):
        return set()
    return set(l.strip() for l in System.IO.File.ReadAllLines(path) if l.strip() and not l.startswith("#"))


HMI_VARS = load_hmi_vars()
_hmi_stamp = [None]


def hmi_vars():
    global HMI_VARS
    path = hmi_vars_path()
    try:
        stamp = System.IO.File.GetLastWriteTimeUtc(path).Ticks if path and System.IO.File.Exists(path) else None
    except Exception:
        stamp = None
    if stamp != _hmi_stamp[0]:
        if _hmi_stamp[0] is not None or not HMI_VARS:   # changed, or found only now
            HMI_VARS = load_hmi_vars()
            log("HMI write list reloaded: %d variables" % len(HMI_VARS))
        _hmi_stamp[0] = stamp
    return HMI_VARS


def write_allowed(expr):
    return expr.startswith(WRITE_PREFIXES) or expr.startswith(EXCHANGE_PREFIX) or expr.split(".")[0].split("[")[0] in hmi_vars()


STATS_EVERY = 100
SIM_CHECK_EVERY = 10                  # cycles between checks of the simulation mode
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
        _system.write_message(_severity.Information, "[twin %s] " % STATION + msg)
    except Exception:
        print(msg)


def simulation_mode():
    """TRUE / FALSE from the controller of the project, None when Machine Expert does not tell."""
    try:
        for obj in _projects.primary.get_children(False):
            if getattr(obj, "is_device", False):
                return bool(obj.get_simulation_mode())
    except Exception:
        flog("simulation mode unknown:\n" + traceback.format_exc())
    return None


SOCK_KEY = "u2_twin_bridge_sock"      # AppDomain slot holding the bridge socket (closed by the next run if orphaned)


def close_socket(sock):
    try:
        sock.close()
    except Exception:
        pass
    if System.AppDomain.CurrentDomain.GetData(SOCK_KEY) is sock:
        System.AppDomain.CurrentDomain.SetData(SOCK_KEY, None)


def open_socket():
    """UDP socket on BRIDGE_ADDR. A socket left open by an earlier bridge run that did not stop cleanly
    (e.g. a script error, or the bridge object lost) keeps the port: it is closed here and the bind retried."""
    for attempt in range(1, 9):
        sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        try:
            sock.bind(BRIDGE_ADDR)
        except socket.error as ex:
            sock.close()
            old = System.AppDomain.CurrentDomain.GetData(SOCK_KEY)
            if old is not None:
                log("UDP port %d still held by an earlier bridge run - closing it" % BRIDGE_ADDR[1])
                close_socket(old)
            if attempt < 8:
                # a socket closed by the previous run is sometimes released by Windows / .NET only after a while
                # (seen: port busy for ~1 min after a clean stop): collect garbage and wait before giving up
                if attempt == 1:
                    log("UDP port %d busy - waiting for it to be released" % BRIDGE_ADDR[1])
                System.GC.Collect()
                System.GC.WaitForPendingFinalizers()
                time.sleep(0.5)
                continue
            raise Exception("UDP port %d is in use (%s). Another bridge is still running: run the script "
                            "once more to stop it, or check that no other program uses the port." % (BRIDGE_ADDR[1], ex))
        sock.setblocking(False)
        System.AppDomain.CurrentDomain.SetData(SOCK_KEY, sock)
        return sock


def open_project():
    """Path of the project open in this window, "" when none."""
    try:
        return str(_projects.primary.path)
    except Exception:
        return ""


def compile_stamp():
    """Time of the newest compileinfo of the project (ME writes it at every download and online change), 0 = unknown."""
    P = System.IO.Path
    try:
        path = open_project().rstrip("\\/")
        for d in (path, P.GetDirectoryName(path)):
            d = P.Combine(d, ".sidecars")
            if System.IO.Directory.Exists(d):
                t = [System.IO.File.GetLastWriteTimeUtc(f).Ticks for f in System.IO.Directory.GetFiles(d, "*.compileinfo")]
                if t:
                    return max(t)
    except Exception:
        pass
    return 0


class Bridge(object):
    def __init__(self):
        self.station = STATION
        self.project = open_project()
        self.closed_ticks = 0
        self.names = list(READ_VARS)
        self.exprs = tuple(READ_VARS)
        self.onl = None
        self.spares = []                          # unused online handles
        self.stamp = compile_stamp()
        self.fresh_at = 0                         # time to take a fresh handle, 0 = not needed
        self.not_logged = 0
        self.pending = None                       # variable list to try again with a new online handle
        self.sock = open_socket()
        self.seq = 0
        self.t0 = time.time()
        self.t_prev = self.t0
        self.dt_ms = 0.0
        self.dts = []
        self.t_work = []
        self.writes = 0
        self.errors = 0
        self.paused = False
        self.ready_ticks = 0
        self.wait_why = None                      # last reported reason of waiting
        self.stopped = False
        self.in_tick = False
        self.sim = None                           # simulation_mode(), read again every SIM_CHECK_EVERY cycles
        self.sim_known = False
        self.refused = set()                      # refused variables already reported
        self.timer = Timer()
        self.timer.Interval = PERIOD_MS
        self.timer.Tick += self.on_tick

    def connect(self):
        app = _projects.primary.active_application
        self.onl = _online.create_online_application(app)
        if not self.onl.is_logged_in:
            if simulation_mode() is False:        # never log in to a real controller by ourselves
                raise Exception("the controller is not in simulation mode: turn on Online > Simulation and log in")
            log("Login...")
            self.onl.login(_change_option.Keep, False)
        self.onl.read_values(self.exprs)
        for _ in range(SPARE_HANDLES):
            self.spares.append(_online.create_online_application(app))
        for h in [self.onl] + self.spares:        # default 60 s: a blocked read stops the whole IDE for that time
            try:
                h.timeout = max(1, h.timeout // 20)
            except Exception:
                pass

    def check_sim(self):
        sim = simulation_mode()
        if not self.sim_known or sim != self.sim:
            self.sim_known = True
            self.refused = set()
            log({True: "Simulation mode: writes enabled",
                 False: "Controller NOT in simulation mode: read only, all writes are refused",
                 None: "Simulation mode unknown: exchange between FL1 and FL2 is refused (%s)" % LOG_FILE}[sim])
        self.sim = sim

    def allowed(self, expr):
        if self.sim is False or not write_allowed(expr):
            return False
        return self.sim is True or not expr.startswith(EXCHANGE_PREFIX)

    def start(self):
        self.connect()
        self.check_sim()
        self.timer.Start()
        log("Bridge %s started (%d ms), %d variables, twin %s:%d. Run the script again to stop."
            % (STATION, PERIOD_MS, len(self.names), TWIN_ADDR[0], TWIN_ADDR[1]))
        n = len(hmi_vars())
        log("HMI write list: %d variables (%s)" % (n, hmi_vars_path() or "file not found"))
        if not n:
            for t in list(_hmi_tried):
                log("  searched - " + t)
            log("WARNING: HMI write list empty - parameter writes from the HMI replica will be refused")

    def stop(self):
        # ME pumps window messages while it reads values: a script run (the stop) can come in the middle of
        # on_tick. The flag makes on_tick end without starting the timer again.
        self.stopped = True
        close_socket(self.sock)                   # first: the port must be free even if the rest fails
        try:
            self.timer.Stop()
            self.timer.Dispose()
        except Exception:
            pass
        for h in [self.onl] + self.spares:
            try:
                if h is not None:
                    h.Dispose()
            except Exception:
                pass
        self.spares = []
        log("Bridge stopped after %d cycles" % self.seq)

    def restart(self, interval):
        if self.stopped:
            return
        self.timer.Interval = interval
        self.timer.Start()

    def on_tick(self, sender, args):
        self.timer.Stop()                         # no re-entry while working
        if self.stopped or self.in_tick:
            return
        self.in_tick = True
        try:
            self.tick()
        finally:
            self.in_tick = False

    def next_handle(self, why):
        """Drops the online handle and takes a spare one. After a download the used handle refuses its variables
        ("Invalid variable reference"). A new handle cannot be created here: outside of a script run (timer tick)
        create_online_application always fails with "Stack empty", so the spares are created in connect()."""
        try:
            if self.onl is not None:
                self.onl.Dispose()
        except Exception:
            pass
        self.onl = self.spares.pop(0) if self.spares else None
        self.not_logged = 0
        log("Next online handle, %d left (%s)" % (len(self.spares), why))

    def refresh_handle(self):
        """A used handle can keep the addresses of the old program without any error: after the online change of
        29.12.2026 all machine.* variables of FL1 stood still. Every new program -> a handle not used before."""
        now = compile_stamp()
        if now != self.stamp:
            self.stamp = now
            self.fresh_at = time.time() + FRESH_S
        if self.fresh_at and time.time() >= self.fresh_at:
            self.fresh_at = 0
            if self.spares:
                self.next_handle("new program in the PLC")
            else:
                log("WARNING: new program in the PLC and no spare handle - values may be old, run the script twice (stop, start)")

    def busy(self, need_run):
        """Reason not to touch the online handle now, "" = free. During a download is_logged_in is already True:
        a read at that moment waits in the IDE thread and blocks the download (29.12.2026)."""
        try:
            if System.Convert.ToInt32(self.onl.operation_state) & BUSY_FLAGS:
                return "download, online change or reset in progress"
            state = System.Convert.ToInt32(self.onl.application_state)     # ApplicationState: 0 none, 1 run
        except Exception as ex:
            return "state of the application unknown: %s" % ex
        if state == 0:
            return "no application in the PLC"
        if need_run and state != 1:
            return "PLC not in RUN"
        return ""

    def wait(self, why, text):
        """No online access in this tick, next check after RETRY_MS."""
        self.paused = True
        self.ready_ticks = 0
        if why != self.wait_why:
            self.wait_why = why
            log("Bridge waits: %s" % why)
            self.send({"error": text})
        self.drain()
        self.restart(RETRY_MS)

    def find_logged(self):
        """While waiting for the login: a spare handle that reports it goes first, the present one is kept as spare."""
        for h in list(self.spares):
            try:
                if h.is_logged_in:
                    self.spares.remove(h)
                    self.spares.append(self.onl)
                    self.onl = h
                    return True
            except Exception:
                pass
        return False

    def give_up(self, why):
        log(why)
        self.send({"error": "most zatrzymany: kliknij ME Bridge - Start/Stop w ME (%s)" % why})
        if System.AppDomain.CurrentDomain.GetData(KEY) is self:
            System.AppDomain.CurrentDomain.SetData(KEY, None)
        self.stop()

    def project_gone(self):
        """True when the project of this bridge was closed (3 ticks in a row) or another one is open here."""
        now = open_project()
        if now == self.project:
            self.closed_ticks = 0
            return False
        self.closed_ticks += 1
        return bool(now) or self.closed_ticks >= 3

    def tick(self):
        if self.project_gone():                   # release the port, never serve another project
            log("Project closed - bridge %s stops, run the script again after opening the project" % self.station)
            if System.AppDomain.CurrentDomain.GetData(KEY) is self:
                System.AppDomain.CurrentDomain.SetData(KEY, None)
            self.stop()
            return
        # The user logged out: wait, never log in by ourselves (the user must be able to log out,
        # e.g. to download a new version). Exchange resumes when the user logs in again.
        if self.onl is None:
            self.give_up("No online handle left - bridge stopped, run the script again")
            return
        why = ""
        try:
            logged = self.onl.is_logged_in
        except Exception as ex:
            logged = False
            why = " (%s)" % ex
        if not logged:
            logged = self.paused and self.find_logged()
        if not logged:
            self.wait("application logged out, login needed" + why,
                      "ME: aplikacja wylogowana, most czeka na ponowne zalogowanie")
            return
        why = self.busy(self.paused)
        if why:
            self.wait(why, "ME: most czeka na koniec pobierania i RUN w PLC")
            return
        if self.paused:
            self.ready_ticks += 1
            if self.ready_ticks < READY_TICKS:
                self.drain()
                self.restart(RETRY_MS)
                return
            self.paused = False
            self.wait_why = None
            self.errors = 0
            log("Application logged in and running - exchange resumed")
            self.check_sim()
        self.refresh_handle()
        try:
            self.work()
            if self.errors:
                log("Exchange resumed after %d errors" % self.errors)
            self.errors = 0
            self.not_logged = 0
            self.timer.Interval = PERIOD_MS
        except Exception as ex:
            if self.stopped:
                return
            self.errors += 1
            if self.errors == 1 or self.errors % 10 == 0:
                log("Error (%d): %s" % (self.errors, ex))
                flog(traceback.format_exc())
            if self.errors >= MAX_ERRORS:
                self.give_up("%d errors in a row - bridge stopped, run the script again" % MAX_ERRORS)
                return
            msg = str(ex).lower()
            if "invalid variable reference" in msg:
                self.next_handle(ex)
            elif "not logged in" in msg:          # a logout: the next tick sees it and waits, the handle stays
                self.not_logged += 1
                if self.not_logged >= NOT_LOGGED_RETRY:
                    self.next_handle(ex)
            self.restart(RETRY_MS)
            return
        self.restart(self.timer.Interval)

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
            except Exception as err:
                msg = str(err)
                if "not logged in" in msg.lower():
                    self.pending = names          # not a bad expression: again after the login
                    raise
                # Is it the expression or the online handle (after a download / online change the handle can refuse
                # valid expressions)? The list read so far tells.
                if self.pending is None:
                    try:
                        if self.exprs:
                            self.onl.read_values(self.exprs)
                    except Exception as err2:
                        self.pending = names      # the handle: tick() takes the next one and tries the list once more
                        raise Exception("online handle refuses known variables: %s" % err2)
                self.pending = None
                bad = self.find_bad(names)
                self.send({"error": "subscribe refused, cannot read '%s': %s" % (bad, msg)})
                log("Subscribe refused: '%s' (%s)" % (bad, msg))
                return
        self.pending = None
        self.names = names
        self.exprs = tuple(names)
        log("Subscribed %d variables" % len(names))

    def work(self):
        ta = time.time()
        self.seq += 1
        if self.seq % SIM_CHECK_EVERY == 0:
            self.check_sim()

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
            self.pending = None                   # a new list replaces the one waiting for a retry
        elif self.pending is not None:
            sub = self.pending
        if sub is not None:
            self.subscribe(sub)
        if writes:
            prepared = []
            for expr, val in writes.items():
                if self.allowed(expr):
                    self.onl.set_prepared_value(expr, val)
                    prepared.append(expr)
                elif expr not in self.refused or not expr.startswith(EXCHANGE_PREFIX):
                    self.refused.add(expr)        # exchange variables come every cycle: report each one once
                    why = {True: "not allowed", False: "PLC not in simulation mode", None: "simulation mode unknown or variable not allowed"}[self.sim]
                    self.send({"error": "write refused (%s): %s" % (why, expr)})
                    log("Write refused (%s): %s" % (why, expr))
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
        self.send({"plc": STATION, "seq": self.seq, "t": round(ta - self.t0, 3), "dt_ms": round(self.dt_ms, 1),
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
        if getattr(running, "station", STATION) == STATION:
            return
        log("Stopped a bridge of the other filler left in this window - starting %s" % STATION)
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
