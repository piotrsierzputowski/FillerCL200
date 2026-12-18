# -*- coding: utf-8 -*-
"""Measures the Machine Expert read cost (IronPython, Tools > Scripting > Execute Script File).
Read only - nothing is written to the PLC. Takes about 30 s. Result in the message window
and in %TEMP%\\me_measure.log. The application must be online (simulation)."""
import time
import System

LOG = System.IO.Path.Combine(System.IO.Path.GetTempPath(), "me_measure.log")


def log(m):
    System.IO.File.AppendAllText(LOG, m + "\r\n")
    try:
        system.write_message(Severity.Information, "[measure] " + m)
    except Exception:
        print(m)


exprs = (["machine.io.out.Nozzle[%d]" % i for i in range(1, 33)] +
         ["machine.io.in.NozzlePresent[%d]" % i for i in range(1, 33)] +
         ["wMB_StateMachine", "wMB_StateSafety", "wMB_StateManual1", "wMB_StateHoldUp",
          "wMB_StateProduction", "wMB_StateValves", "wMBRun_StartReset", "wMBStop_StartReset"])

log("---- %s" % System.DateTime.Now)
onl = online.create_online_application(projects.primary.active_application)
try:
    if not onl.is_logged_in:
        onl.login(OnlineChangeOption.Keep, False)
    for n in (1, 5, 20, 72):
        e = tuple(exprs[:n])
        onl.read_values(e)                      # warm-up (monitoring registration)
        t = time.time()
        for k in range(5):
            onl.read_values(e)
        log("read_values %3d expressions: %6.0f ms per call" % (n, (time.time() - t) / 5 * 1000))
    for e in ("machine.safetyStatus", "machine.io.out.Nozzle", "wMBRun_StartReset.1"):
        try:
            t = time.time()
            v = onl.read_value(e)
            log("read_value %s (%.0f ms) -> %s" % (e, (time.time() - t) * 1000, str(v)[:300]))
        except Exception as ex:
            log("read_value %s -> ERROR %s" % (e, ex))
finally:
    onl.Dispose()
log("done")
