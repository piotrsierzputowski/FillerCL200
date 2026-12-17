# -*- coding: utf-8 -*-
"""Digital twin bridge - runs INSIDE Machine Expert (IronPython 2.7 script engine).

Machine Expert: Tools > Scripting > Execute Script File... > me_bridge.py
(the FL1 project open, simulation started, application downloaded).
Stop: Cancel button in the script progress window.

Each cycle:
  1. reads READ_VARS from the PLC (read_values) and sends them to the twin as UDP JSON
     {"seq": n, "t": <s>, "dt_ms": <last cycle>, "vars": {"expr": "value", ...}}
  2. receives datagrams from the twin {"write": {"expr": "value", ...}}
     and writes them to the PLC (set_prepared_value + write_prepared_values).
     Only expressions listed in WRITE_VARS are written.

Values are ST strings as in the IDE: TRUE/FALSE, 123, 1.5, 'text'.
"""
import socket
import time
import json

# ---------------------------------------------------------------- configuration
BRIDGE_ADDR = ("127.0.0.1", 5030)     # this script listens here (twin -> PLC)
TWIN_ADDR = ("127.0.0.1", 5031)       # twin listens here (PLC -> twin)
PERIOD_MS = 50                        # requested cycle; the real one is limited by the IDE

READ_VARS = [
    "worker_twinUdpTest.udiTxCnt",          # changes every 100 ms - liveness
    "worker_twinTest.udiRxCnt",             # written by the twin - round-trip check
    "worker_twinTest.sLastRx",
    "MOTIONS_DOSING.distep_WorkDosing",
    "machine.center.state.out",
    "machine.tray.state.inOK",
]

WRITE_VARS = [
    "worker_twinTest.udiRxCnt",
    "worker_twinTest.sLastRx",
]
STATS_EVERY = 100                     # cycles between statistics lines
# ------------------------------------------------------------------------------


def log(msg):
    print(msg)
    try:
        system.write_message(Severity.Information, "[twin] " + msg)
    except Exception:
        pass


def main():
    proj = projects.primary
    if proj is None:
        raise Exception("No open project")
    app = proj.active_application
    onl = online.create_online_application(app)
    try:
        if not onl.is_logged_in:
            log("Login...")
            onl.login(OnlineChangeOption.Keep, False)
        log("Logged in, application state: %s" % str(onl.application_state))

        sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        sock.bind(BRIDGE_ADDR)
        sock.setblocking(False)
        log("Bridge %s:%d -> twin %s:%d, %d variables to read"
            % (BRIDGE_ADDR[0], BRIDGE_ADDR[1], TWIN_ADDR[0], TWIN_ADDR[1], len(READ_VARS)))

        allowed = set(WRITE_VARS)
        seq = 0
        t0 = time.time()
        t_prev = t0
        dt_ms = 0.0
        dts = []
        t_read = []
        writes = 0
        exprs = tuple(READ_VARS)

        # check each expression once, so a wrong name is reported clearly
        for e in READ_VARS:
            try:
                log("  %s = %s" % (e, onl.read_value(e)))
            except Exception as ex:
                raise Exception("Cannot read '%s': %s" % (e, ex))

        while not system.aborting:
            seq += 1
            # PLC -> twin
            ta = time.time()
            values = onl.read_values(exprs)
            t_read.append((time.time() - ta) * 1000.0)
            msg = {"seq": seq, "t": round(time.time() - t0, 3), "dt_ms": round(dt_ms, 1),
                   "vars": dict(zip(READ_VARS, [str(v) for v in values]))}
            try:
                sock.sendto(json.dumps(msg), TWIN_ADDR)
            except socket.error:
                pass

            # twin -> PLC
            prepared = 0
            while True:
                try:
                    data, addr = sock.recvfrom(65535)
                except socket.error:
                    break
                try:
                    req = json.loads(data)
                except ValueError:
                    continue
                for expr, val in req.get("write", {}).items():
                    if expr in allowed:
                        onl.set_prepared_value(expr, str(val))
                        prepared += 1
            if prepared:
                onl.write_prepared_values()
                writes += prepared

            system.delay(PERIOD_MS)
            now = time.time()
            dt_ms = (now - t_prev) * 1000.0
            t_prev = now
            dts.append(dt_ms)

            if seq % STATS_EVERY == 0:
                log("seq %d  cycle avg %.0f ms (min %.0f, max %.0f)  read_values avg %.0f ms  writes %d"
                    % (seq, sum(dts) / len(dts), min(dts), max(dts), sum(t_read) / len(t_read), writes))
                dts = []
                t_read = []
        log("Stopped by user")
    finally:
        try:
            sock.close()
        except Exception:
            pass
        onl.Dispose()


main()
