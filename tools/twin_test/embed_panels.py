"""Copy the twin panels (plc_panel.*, hmi_data.js, hmi_panel.*) into the production simulator HTML.

    python embed_panels.py [simulator.html ...]
default targets: Filler_visu/Flexible Filler Simulation CL200-CL100.html and
docs/symulacja_produkcji/symulacja_produkcji.html (kept identical).
Each file goes into its own <style id=...> / <script id=...> block before </body>; cards are inserted before
the "Takt" card when missing.
"""
import io
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
TARGETS = [os.path.join(ROOT, "Filler_visu", "Flexible Filler Simulation CL200-CL100.html"),
           os.path.join(ROOT, "docs", "symulacja_produkcji", "symulacja_produkcji.html")]
# block id, tag, file  (order matters: plc panel first, it provides window.twinPLC)
BLOCKS = [("plcPanelCss", "style", "plc_panel.css"), ("hmiPanelCss", "style", "hmi_panel.css"),
          ("plcPanelJs", "script", "plc_panel.js"), ("hmiData", "script", "hmi_data.js"),
          ("hmiPanelJs", "script", "hmi_panel.js")]
CARDS = ['<div class="card" id="hmiCard"></div>', '<div class="card" id="plcCard"></div>']


def rd(p):
    with io.open(p, encoding="utf-8", newline="") as f:
        return f.read()


def embed(html):
    for card in CARDS:
        if card not in html:
            anchor = html.index('<div class="card" id="plcCard"></div>') if 'id="plcCard"' in html else None
            if anchor is None:
                raise SystemExit("no plcCard anchor in the simulator")
            html = html[:anchor] + card + "\n    " + html[anchor:]
    for bid, tag, fn in BLOCKS:
        body = rd(os.path.join(HERE, fn))
        open_tag = '<%s id="%s">' % (tag, bid)
        block = open_tag + "\n" + body + "</%s>" % tag
        if open_tag in html:
            a = html.index(open_tag)
            e = html.index("</%s>" % tag, a) + len("</%s>" % tag)
            html = html[:a] + block + html[e:]
        else:
            e = html.rindex("</body>")
            html = html[:e] + block + "\n" + html[e:]
    return html


def main():
    targets = sys.argv[1:] or TARGETS
    src = rd(targets[0])
    out = embed(src)
    for t in targets:
        with io.open(t, "w", encoding="utf-8", newline="") as f:
            f.write(out)
        print("embedded into", t, len(out), "bytes")


if __name__ == "__main__":
    main()
