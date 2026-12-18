"""Build hmi_data.js for the UniTouch HMI replica in the production simulator (digital twin).

Reads the UniTouch configuration (mech.xml, mechsettings.xml, alarms.xml, translations.xml, comm.xml)
and the FL1 PLC project (AT %MW declarations), and writes tools/twin_test/hmi_data.js:
    window.HMI_DATA = {main, packml, alarms, tr, info}
Every register reference is resolved to a PLC expression (variable or variable.bit) where the register
belongs to the simulated FL1 controller (socket of node FL1) and an AT %MW variable exists.

Usage:  python build_hmi_data.py [UniTouch config dir]
        default: <repo>/UniTouchV12.8.2_dev_and_config_pdp_3792/config
"""
import glob
import io
import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
APP = os.path.join(ROOT, "fl1_unilever_CL200", "fl1_unilever_CL200.fbsproj", "MyController.device.xml.v3^",
                   "Plc Logic.plclogic.xml.v3^", "Application.application.xml.v3^")
OUT = os.path.join(os.path.dirname(__file__), "hmi_data.js")


def read(path):
    with io.open(path, encoding="utf-8", errors="replace") as f:
        return f.read()


def strip_comments(text):
    return re.sub(r"<!--.*?-->", "", text, flags=re.S)


def nodes(text, tag="node"):
    """Attribute dicts of <tag ...> elements (the UniTouch files are not always well-formed XML)."""
    out = []
    for m in re.finditer(r"<%s\s+(.*?)>" % tag, strip_comments(text), re.S):
        attrs = dict((a, v) for a, v in re.findall(r'([A-Za-z_][\w.]*)\s*=\s*"([^"]*)"', m.group(1)))
        out.append(attrs)
    return out


def plc_mw_map():
    """%MW index -> (variable, type) from the AT declarations of the FL1 project."""
    mw = {}
    files = glob.glob(os.path.join(APP, "**", "*.gvl"), recursive=True) + \
        glob.glob(os.path.join(APP, "**", "*.st"), recursive=True)
    for f in files:
        text = re.sub(r"\(\*.*?\*\)", "", read(f), flags=re.S)
        for m in re.finditer(r"^[ \t]*([A-Za-z_]\w*)\s+AT\s+%MW(\d+)\s*:\s*(\w+)", text, re.M):
            mw.setdefault(int(m.group(2)), (m.group(1), m.group(3).upper()))
    return mw


def sim_offsets(comm_text):
    """GlobalOffset of the nodes on the socket of node FL1 (the controller the ME simulator runs)."""
    socket = None
    offs = {}
    for m in re.finditer(r'<node\s+([^>]*)>', strip_comments(comm_text)):
        a = dict(re.findall(r'(\w+)\s*=\s*"([^"]*)"', m.group(1)))
        if "Socket" in a:
            socket = a["Socket"]
        elif "Node" in a:
            offs.setdefault(socket, {})[a["Node"]] = int(a.get("GlobalOffset", "0") or 0)
    for sock, nd in offs.items():
        if "FL1" in nd:
            return nd
    return {"FL1": 0}


REG = re.compile(r"\[(\w+):\[(\w+)\](\d{6})(?:\.(\d+))?\]?")


def resolve(ref, offs, mw):
    """'[b:[FL1]400002.15]' -> {k, node, mw, bit, e (expression) or None}."""
    if not ref:
        return None
    m = REG.search(ref)
    if not m:
        return None
    kind, node, reg, bit = m.group(1), m.group(2), int(m.group(3)), m.group(4)
    r = {"k": kind, "node": node, "reg": m.group(3) + ("." + bit if bit else "")}
    if node not in offs:
        r["e"] = None
        r["why"] = "inny sterownik"
        return r
    idx = reg - 400001 + offs[node]
    r["mw"] = idx
    var = mw.get(idx)
    if not var:
        r["e"] = None
        r["why"] = "brak zmiennej AT %%MW%d" % idx
        return r
    if bit is not None:
        r["bit"] = int(bit)
        r["e"] = "%s.%s" % (var[0], bit)
    else:
        r["e"] = var[0]
        if kind.startswith("w32"):
            hi = mw.get(idx + 1)
            r["e2"] = hi[0] if hi else None
    return r


def write_cmd(reg, val):
    """Register + value -> list of [expression, value] writes ('16#..' for words, bit writes for one bit)."""
    if not reg or not reg.get("e") or val in (None, ""):
        return None
    try:
        v = int(val)
    except ValueError:
        return None
    if "bit" in reg:
        return [[reg["e"], "TRUE" if v else "FALSE"]]
    if v > 0 and v & (v - 1) == 0:          # one bit: set only that bit, like a pulse command
        return [["%s.%d" % (reg["e"], v.bit_length() - 1), "TRUE"]]
    return [[reg["e"], "16#%X" % (v & 0xFFFF)]]


def main():
    cfg = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "UniTouchV12.8.2_dev_and_config_pdp_3792", "config")
    mw = plc_mw_map()
    offs = sim_offsets(read(os.path.join(cfg, "comm.xml")))
    R = lambda ref: resolve(ref, offs, mw)

    mech_text = read(os.path.join(cfg, "mech.xml"))
    head = re.search(r"<main\s+([^>]*)>", mech_text)
    grid = dict(re.findall(r'(\w+)\s*=\s*"([^"]*)"', head.group(1))) if head else {}

    def item(a):
        st = R(a.get("StatusReg"))
        it = {k: a.get(k, "") for k in ("Type", "Id", "Header", "Tail", "DotPlace", "Level", "OnButton", "OffButton",
                                       "ResetButton", "OnStatus", "OffStatus", "Confirm", "ConfirmText",
                                       "StatusVisu", "OnButtonVisu", "OffButtonVisu", "ResetButtonVisu")}
        it["status"] = st
        it["set"] = write_cmd(R(a.get("SetReg")), a.get("SetVal"))
        it["clear"] = write_cmd(R(a.get("ClearReg")), a.get("ClearVal"))
        it["reset"] = write_cmd(R(a.get("ResetReg")), a.get("ResetVal"))
        it["setLong"] = write_cmd(R(a.get("SetRegLong")), a.get("SetValLong"))
        it["regs"] = {k: a.get(k) for k in ("StatusReg", "SetReg", "ClearReg", "ResetReg") if a.get(k)}
        return it

    main_items = [item(a) for a in nodes(mech_text) if a.get("Type", "").startswith("MECH.")]
    packml = [item(a) for a in nodes(read(os.path.join(cfg, "mechsettings.xml"))) if a.get("Type") == "PACKML"]

    alarms = []
    for a in nodes(read(os.path.join(cfg, "alarms.xml"))):
        if a.get("Type") not in ("ALARM", "AUTOCLEAR", "EXTERNAL"):
            continue
        st = R(a.get("StatusReg"))
        alarms.append({"Type": a.get("Type"), "Id": a.get("Id", ""), "Header": a.get("Header", "").strip(),
                       "Active": a.get("Active", "true"), "status": st,
                       "clear": write_cmd(R(a.get("ClearReg")), a.get("ClearVal")),
                       "clearRaw": [R(a.get("ClearReg")) and R(a.get("ClearReg")).get("e"), a.get("ClearVal")]})

    # Polish names of the used Ids (UniTouch translations: EntityType Parameter / Catalog, AttributeType Name)
    used = set(i["Id"] for i in main_items + packml)
    tr = {}
    for m in re.finditer(r'<item\s+Id="([^"]*)"\s+EntityType="[^"]*"\s+AttributeType="Name"\s+Lang="pl"\s+Value="([^"]*)"',
                         read(os.path.join(cfg, "translations.xml"))):
        if m.group(1) in used and m.group(2):
            tr[m.group(1)] = m.group(2)

    writes = set()
    for it in main_items + packml:
        for k in ("set", "clear", "reset", "setLong"):
            for w in it[k] or []:
                writes.add(w[0].split(".")[0])
    for al in alarms:
        for w in al["clear"] or []:
            writes.add(w[0].split(".")[0])

    data = {"main": main_items, "grid": grid, "packml": packml, "alarms": alarms, "tr": tr,
            "info": {"source": os.path.basename(os.path.dirname(os.path.abspath(cfg))), "offsets": offs,
                     "mwVars": len(mw), "writeVars": sorted(writes)}}
    js = "/* generated by tools/twin_test/build_hmi_data.py - do not edit */\nwindow.HMI_DATA=" + \
        json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/") + ";\n"   # safe inside <script>
    with io.open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write(js)
    res = lambda lst: sum(1 for i in lst if i["status"] and i["status"].get("e"))
    print("hmi_data.js: %d bytes; main %d (status resolved %d), packml %d (%d), alarms %d (%d), pl names %d"
          % (len(js), len(main_items), res(main_items), len(packml), res(packml), len(alarms), res(alarms), len(tr)))
    print("write variables:", ", ".join(sorted(writes)))


if __name__ == "__main__":
    main()
