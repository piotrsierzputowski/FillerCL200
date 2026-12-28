"""Build hmi_data.js for the UniTouch HMI replica in the production simulator (digital twin).

Reads the UniTouch configuration (mech.xml, mechsettings.xml, alarms.xml, translations.xml, comm.xml)
and the FL1 and FL2 PLC projects (AT %MW declarations), and writes tools/twin_test/hmi_data.js:
    window.HMI_DATA = {main, packml, alarms, tr, info}
Every register reference is resolved to a PLC expression (variable or variable.bit) where the register
belongs to one of the simulated controllers (socket of node FL1 or FL2) and an AT %MW variable exists there.
FL2 registers carry "plc": "FL2", FL2 commands a third element: [expression, value, "FL2"]; without it: FL1.

Usage:  python build_hmi_data.py [UniTouch config dir]
        default: <repo>/HMI config (current HMI configuration), else <repo>/UniTouchV12.8.2_dev_and_config_pdp_3792/config
"""
import io
import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PLCS = ("FL1", "FL2")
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


def plc_mw_map(plc):
    """%MW index -> (variable, type) from the AT declarations of the project of one filler."""
    mw = {}
    name = plc.lower() + "_unilever_CL200"
    app = os.path.join(ROOT, name, name + ".fbsproj", "MyController.device.xml.v3^",
                       "Plc Logic.plclogic.xml.v3^", "Application.application.xml.v3^")
    if os.name == "nt":
        app = "\\\\?\\" + app         # paths longer than 260 characters
    files = [os.path.join(d, f) for d, _, fs in os.walk(app) for f in fs if f.endswith((".gvl", ".st"))]
    for f in files:
        text = re.sub(r"\(\*.*?\*\)", "", read(f), flags=re.S)
        for m in re.finditer(r"^[ \t]*([A-Za-z_]\w*)\s+AT\s+%MW(\d+)\s*:\s*(\w+)", text, re.M):
            if m.group(3).upper() == "ARRAY":   # AT %MWn : ARRAY[a..b] OF WORD/INT - one register per element
                a = re.match(r"\s*\[(\d+)\.\.(\d+)\]\s*OF\s+(WORD|INT|UINT)\b", text[m.end():])
                if a:
                    for k in range(int(a.group(1)), int(a.group(2)) + 1):
                        mw.setdefault(int(m.group(2)) + k - int(a.group(1)), ("%s[%d]" % (m.group(1), k), a.group(3).upper()))
                continue
            mw.setdefault(int(m.group(2)), (m.group(1), m.group(3).upper()))
    return mw


def sim_nodes(comm_text):
    """Node -> (plc, GlobalOffset) for the nodes on the sockets of FL1 and FL2 (the simulated controllers)."""
    socket = None
    offs = {}
    for m in re.finditer(r'<node\s+([^>]*)>', strip_comments(comm_text)):
        a = dict(re.findall(r'(\w+)\s*=\s*"([^"]*)"', m.group(1)))
        if "Socket" in a:
            socket = a["Socket"]
        elif "Node" in a:
            offs.setdefault(socket, {})[a["Node"]] = int(a.get("GlobalOffset", "0") or 0)
    out = {p: (p, 0) for p in PLCS}
    for nd in offs.values():
        for p in PLCS:
            if p in nd:
                out.update((n, (p, o)) for n, o in nd.items())
    return out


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
    plc, offset = offs[node]
    if plc != "FL1":
        r["plc"] = plc
    mw = mw[plc]
    idx = reg - 400001 + offset
    r["mw"] = idx
    var = mw.get(idx)
    if var:
        r["t"] = var[1]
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
        elif kind.startswith("f32"):
            r["e"] = None
            r["why"] = "f32 nieobsługiwane"
    return r


def write_cmd(reg, val):
    """Register + value -> list of [expression, value] writes ('16#..' for words, bit writes for one bit)."""
    if not reg or not reg.get("e") or val in (None, ""):
        return None
    try:
        v = int(val)
    except ValueError:
        return None
    plc = [reg["plc"]] if "plc" in reg else []
    if "bit" in reg:
        return [[reg["e"], "TRUE" if v else "FALSE"] + plc]
    if v > 0 and v & (v - 1) == 0:          # one bit: set only that bit, like a pulse command
        return [["%s.%d" % (reg["e"], v.bit_length() - 1), "TRUE"] + plc]
    return [[reg["e"], "16#%X" % (v & 0xFFFF)] + plc]


def main():
    cfg = sys.argv[1] if len(sys.argv) > 1 else next(
        d for d in (os.path.join(ROOT, "HMI config"), os.path.join(ROOT, "UniTouchV12.8.2_dev_and_config_pdp_3792", "config"))
        if os.path.isfile(os.path.join(d, "menu.xml")))
    mw = {p: plc_mw_map(p) for p in PLCS}
    offs = sim_nodes(read(os.path.join(cfg, "comm.xml")))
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
        return it

    main_items = [item(a) for a in nodes(mech_text) if a.get("Type", "").startswith("MECH.")]
    packml = [item(a) for a in nodes(read(os.path.join(cfg, "mechsettings.xml"))) if a.get("Type") == "PACKML"]

    # mechanical settings (mechsettings.xml): used by the menu items with Specials="MECH.IO"
    mset = {}
    for a in nodes(read(os.path.join(cfg, "mechsettings.xml"))):
        if a.get("Type", "").startswith("MECH."):
            it = item(a)
            it["OnStatus"], it["NoneStatus"], it["FullStatus"] = a.get("OnStatus", ""), a.get("NoneStatus", ""), a.get("FullStatus", "")
            it["status2"] = R(a.get("Status2Reg"))
            mset[a.get("Id")] = it
            if a.get("Id", "").startswith("MECHANICAL.SETTINGS."):   # "reg;reg" = "val;val": every resolved register
                it["set"] = [w for r, v in zip(a.get("SetReg", "").split(";"), a.get("SetVal", "").split(";"))
                             for w in write_cmd(R(r), v) or []]

    # parameter menu (menu.xml): nested <node> (MENU.GRID / MENU.LIST) with <Item> parameters
    menu_text = strip_comments(read(os.path.join(cfg, "menu.xml")))
    root = {"Name": "Menu", "Id": "ROOT", "kids": [], "items": []}
    stack = [root]
    hidden = {}     # parameters of inactive menus / items with a register: only for loading recipes
    for m in re.finditer(r"<(/?)(node|Item)\b([^>]*?)(/?)>", menu_text, re.S):
        close, tag, body, selfclose = m.group(1), m.group(2), m.group(3), m.group(4)
        if tag == "node":
            if close:
                if len(stack) > 1:
                    stack.pop()
                continue
            a = dict(re.findall(r'([A-Za-z_][\w.]*)\s*=\s*"([^"]*)"', body))
            n = {k: a.get(k, "") for k in ("Name", "Id", "Type", "Level", "Active")}
            n["kids"], n["items"] = [], []
            if n["Id"].startswith("MECHANICAL.SETTINGS."):   # manual mode of the filler: on at entry, off at exit
                for key, mid in (("enter", n["Id"]), ("exit", n["Id"] + ".EXIT")):
                    if (mset.get(mid) or {}).get("set"):
                        n[key] = {"cmd": mset[mid]["set"], "ConfirmText": mset[mid]["ConfirmText"]}
            # inactive menus are hidden on the real HMI too: keep them out of the replica
            n["skip"] = stack[-1].get("skip") or a.get("Active", "true").lower() == "false"
            if not n["skip"]:
                stack[-1]["kids"].append(n)
            if not selfclose:
                stack.append(n)
        elif not close:
            a = dict(re.findall(r'([A-Za-z_][\w.]*)\s*=\s*"([^"]*)"', body))
            it = {k: a.get(k, "") for k in ("Name", "Id", "Type", "Level", "Unit", "ValueMin", "ValueMax",
                                           "ValueDef", "ValueDelta", "Values", "Specials")}
            # the value of a parameter is at Address; MECH.IO items have also buttons / status from mechsettings.xml
            if a.get("Address") and a.get("Address") != "INTERNAL":
                it["reg"] = R(a.get("Address"))
            if stack[-1].get("skip") or a.get("Active", "true").lower() == "false":
                if (it.get("reg") or {}).get("e") and a.get("Id") not in hidden:
                    hidden[a.get("Id")] = it
                continue
            if a.get("Specials") == "MECH.IO" and a.get("Id") in mset:
                it["mech"] = mset[a["Id"]]
            stack[-1]["items"].append(it)

    alarms = []
    for a in nodes(read(os.path.join(cfg, "alarms.xml"))):
        if a.get("Type") not in ("ALARM", "WARN", "AUTOCLEAR", "EXTERNAL"):   # WARN: FIL-52 warnings
            continue
        st = R(a.get("StatusReg"))
        alarms.append({"Type": a.get("Type"), "Id": a.get("Id", ""), "Header": a.get("Header", "").strip(),
                       "Active": a.get("Active", "true"), "status": st,
                       "clear": write_cmd(R(a.get("ClearReg")), a.get("ClearVal")),
                       "clearRaw": [R(a.get("ClearReg")) and R(a.get("ClearReg")).get("e"), a.get("ClearVal")]})

    # popups (fun.xml, FUN.WINDOW.*): DIRECT = window while Value equals WindowStatus (default true), with optional
    # Yes / No buttons; BLOCK = info why the line is blocked; ONSTART / ONSTARTINIT = shown when the PLC reports
    # a start request (ONSTARTFUN Window bit, acknowledged with its ConfirmReg); INTERVAL = HMI ready, written periodically
    popups, onstart, interval = [], None, []
    fun_path = os.path.join(cfg, "fun.xml")
    for a in (nodes(read(fun_path)) if os.path.isfile(fun_path) else []):
        pid, typ = a.get("Id", ""), a.get("Type", "")
        if not pid.startswith("FUN.WINDOW."):
            continue
        if typ == "ONSTARTFUN":
            onstart = {"window": R(a.get("Window")), "ack": write_cmd(R(a.get("ConfirmReg")), a.get("ConfirmVal"))}
            continue
        if typ == "INTERVAL":
            interval.append({"Id": pid, "cmd": write_cmd(R(a.get("ConfirmReg")), a.get("ConfirmVal"))})
            continue
        if typ not in ("DIRECT", "BLOCK", "ONSTART", "ONSTARTINIT"):
            continue
        p = {"Id": pid, "Type": typ, "Header": a.get("Header", "").strip(), "Message": a.get("Message", "").strip(),
             "status": R(a.get("Value")), "show": a.get("WindowStatus", "true").strip().lower() != "false"}
        for b in ("Yes", "No"):
            if a.get(b + "Button", "").strip().lower() == "true":
                p[b.lower()] = {"name": a.get(b + "Name", b), "cmd": write_cmd(R(a.get(b + "Reg")), a.get(b + "Val"))}
        popups.append(p)

    # Polish names of the used Ids (UniTouch translations: EntityType Parameter / Catalog, AttributeType Name)
    tr = {}
    for m in re.finditer(r'<item\s+Id="([^"]*)"\s+EntityType="[^"]*"\s+AttributeType="Name"\s+Lang="pl"\s+Value="([^"]*)"',
                         read(os.path.join(cfg, "translations.xml"))):
        if m.group(2):
            tr[m.group(1)] = m.group(2)

    writes = set()
    for it in main_items + packml:
        for k in ("set", "clear", "reset", "setLong"):
            for w in it[k] or []:
                writes.add(w[0].split(".")[0])
    for al in alarms:
        for w in al["clear"] or []:
            writes.add(w[0].split(".")[0])
    for p in popups:
        for b in ("yes", "no"):
            for w in (p.get(b) or {}).get("cmd") or []:
                writes.add(w[0].split(".")[0])
    for c in ([onstart["ack"]] if onstart else []) + [i["cmd"] for i in interval]:
        for w in c or []:
            writes.add(w[0].split(".")[0])

    def walk(n):
        for key in ("enter", "exit"):
            for w in (n.get(key) or {}).get("cmd") or []:
                writes.add(w[0].split(".")[0])
        for it in n["items"]:
            mech = it.get("mech")
            if mech:
                for k in ("set", "clear", "reset", "setLong"):
                    for w in mech[k] or []:
                        writes.add(w[0].split(".")[0])
            reg = it.get("reg")
            if reg and reg.get("e") and it.get("Specials") not in ("COUNTER", "STATUS", "INFO"):
                writes.add(reg["e"].split(".")[0])
                if reg.get("e2"):
                    writes.add(reg["e2"])
        for k in n["kids"]:
            walk(k)
    walk(root)
    shown_ids = set()

    def sids(n):
        shown_ids.update(i["Id"] for i in n["items"])
        for k in n["kids"]:
            sids(k)
    sids(root)
    hidden = [it for k, it in hidden.items() if k not in shown_ids and it.get("Specials") not in ("COUNTER", "STATUS", "INFO")]
    for it in hidden:
        writes.add(it["reg"]["e"].split(".")[0])
        if it["reg"].get("e2"):
            writes.add(it["reg"]["e2"])

    used = set()

    def ids(n):
        used.add(n.get("Id"))
        for it in n.get("items", []):
            used.add(it.get("Id"))
        for k in n.get("kids", []):
            ids(k)
    ids(root)
    used.update(i["Id"] for i in hidden)
    used.update(i["Id"] for i in main_items + packml)
    tr = {k: v for k, v in tr.items() if k in used}

    def prune(o):
        if isinstance(o, dict):
            return {k: prune(v) for k, v in o.items()
                    if (v not in ("", None, [], {}) or k in ("kids", "items")) and k not in ("skip", "k", "mw")}
        if isinstance(o, list):
            return [prune(v) for v in o]
        return o

    data = {"main": main_items, "grid": grid, "packml": packml, "alarms": alarms, "tr": tr, "menu": root, "hidden": hidden,
            "popups": popups, "onstart": onstart, "interval": interval,
            "info": {"source": os.path.basename(os.path.dirname(os.path.abspath(cfg))), "offsets": offs,
                     "mwVars": {p: len(m) for p, m in mw.items()}, "writeVars": sorted(writes)}}
    data = prune(data)
    js = "/* generated by tools/twin_test/build_hmi_data.py - do not edit */\nwindow.HMI_DATA=" + \
        json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/") + ";\n"   # safe inside <script>
    with io.open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write(js)
    # variables the bridge may write for the HMI (read by me_bridge_bg.py)
    with io.open(os.path.join(os.path.dirname(OUT), "hmi_write_vars.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("# generated by build_hmi_data.py: PLC variables the HMI replica may write\n")
        f.write("\n".join(sorted(writes)) + "\n")
    res = lambda lst: sum(1 for i in lst if i["status"] and i["status"].get("e"))
    print("hmi_data.js: %d bytes; main %d (status resolved %d), packml %d (%d), alarms %d (%d), warnings %d, pl names %d"
          % (len(js), len(main_items), res(main_items), len(packml), res(packml), len(alarms), res(alarms),
             sum(1 for a in alarms if a["Type"] == "WARN"), len(tr)))
    cnt = {"items": 0, "resolved": 0, "mech": 0}

    def count(n):
        for it in n["items"]:
            cnt["items"] += 1
            cnt["resolved"] += 1 if (it.get("reg") or {}).get("e") else 0
            cnt["mech"] += 1 if it.get("mech") else 0
        for k in n["kids"]:
            count(k)
    count(root)
    print("menu: %(items)d items, %(resolved)d registers resolved, %(mech)d mechanical buttons" % cnt)
    print("hidden parameters with a register (recipes only): %d" % len(hidden))
    print("popups (fun.xml): %d, resolved %d; on-start window %s; interval %d"
          % (len(popups), sum(1 for p in popups if (p["status"] or {}).get("e")),
             (onstart or {}).get("window", {}).get("e") if onstart else None, len(interval)))
    print("write variables: %d (hmi_write_vars.txt)" % len(writes))


if __name__ == "__main__":
    main()
