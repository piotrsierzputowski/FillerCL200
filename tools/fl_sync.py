"""FIL-30b: pilnuje, zeby wspolny kod FL1 i FL2 byl taki sam.

  python tools/fl_sync.py sprawdz            sprawdza pliki na dysku
  python tools/fl_sync.py sprawdz <commit>   sprawdza commit
  python tools/fl_sync.py przenies           przenosi zmiany miedzy projektami
  python tools/fl_sync.py przenies --z fl1   jak wyzej, zawsze z FL1 do FL2
  python tools/fl_sync.py instaluj           wlacza sprawdzanie przed git push

Porownywana jest tresc obiektow (deklaracja i implementacja). Metadane z GUID
zostaja osobne w kazdym projekcie. Dozwolone roznice: tools/fl_sync_wyjatki.txt
"""
import fnmatch
import io
import os
import subprocess
import sys
import tarfile

APP = ("fl{0}_unilever_CL200/fl{0}_unilever_CL200.fbsproj/MyController.device.xml.v3^/"
       "Plc Logic.plclogic.xml.v3^/Application.application.xml.v3^/")
EXT = (".st", ".gvl", ".struct", ".enum", ".union", ".alias")
RULES = "tools/fl_sync_wyjatki.txt"
RULES_TWIN = "tools/fl_sync_wyjatki_twin.txt"  # tylko na galezi twin-simulation
HOOK = """#!/bin/sh
# FIL-30b: zatrzymuje push, gdy wspolny kod FL1 i FL2 sie rozni (tools/fl_sync.py)
while read lref lsha rref rsha; do
  case "$lsha" in *[!0]*) ;; *) continue ;; esac
  git cat-file -e "$lsha:tools/fl_sync.py" 2>/dev/null || continue
  git show "$lsha:tools/fl_sync.py" | python - sprawdz "$lsha" || exit 1
done
exit 0
"""


def git(*args):
    return subprocess.run(["git", *args], check=True, stdout=subprocess.PIPE).stdout


ROOT = git("rev-parse", "--show-toplevel").decode("utf-8").strip()


def disk(path):
    """Sciezki projektow przekraczaja 260 znakow, stad prefiks Windows."""
    p = os.path.abspath(os.path.join(ROOT, path))
    return "\\\\?\\" + p if os.name == "nt" else p


def norm(raw):
    return raw.decode("utf-8").replace("\r\n", "\n")


def split(text):
    """Zwraca (metadane, tresc)."""
    marks = [i for i in (text.find("__DECLARATION__"), text.find("__IMPLEMENTATION__")) if i >= 0]
    if not marks:
        raise ValueError("brak sekcji __DECLARATION__ i __IMPLEMENTATION__")
    return text[:min(marks)], text[min(marks):]


def load(n, ref):
    """Slownik {sciezka obiektu: tresc} z dysku (ref=None) albo z commitu."""
    base, out = APP.format(n), {}
    if ref:
        tar = tarfile.open(fileobj=io.BytesIO(git("-C", ROOT, "archive", ref + ":" + base.rstrip("/"))))
        raw = {m.name: tar.extractfile(m).read() for m in tar if m.isfile() and m.name.endswith(EXT)}
    else:
        top, raw = disk(base), {}
        for folder, _, names in os.walk(top):
            for name in names:
                if name.endswith(EXT):
                    full = os.path.join(folder, name)
                    with open(full, "rb") as f:
                        raw[os.path.relpath(full, top).replace("\\", "/")] = f.read()
    if not raw:
        raise ValueError("nie znaleziono plikow projektu FL%d" % n)
    for path, data in raw.items():
        try:
            out[path] = split(norm(data))[1]
        except ValueError as e:
            raise ValueError("FL%d %s: %s" % (n, path, e))
    return out


def read(path, ref):
    if ref:
        return norm(git("-C", ROOT, "show", ref + ":" + path))
    with open(disk(path), "rb") as f:
        return norm(f.read())


def rules(ref):
    text = read(RULES, ref)
    twin = git("-C", ROOT, "ls-tree", "--name-only", ref, RULES_TWIN) if ref else os.path.exists(disk(RULES_TWIN))
    if twin:
        text += "\n" + read(RULES_TWIN, ref)
    out = {"ROZNE": [], "FL1": [], "FL2": []}
    for nr, line in enumerate(text.split("\n"), 1):
        line = line.split("#")[0].strip()
        if line:
            kind, _, pattern = line.partition(" ")
            if kind not in out or not pattern.strip():
                raise ValueError("lista wyjatkow, linia %d: nieznany wpis: %s" % (nr, line))
            out[kind].append(pattern.strip())
    return out


def match(path, patterns):
    return any(fnmatch.fnmatchcase(path, p) for p in patterns)


def compare(ref):
    a, b, r = load(1, ref), load(2, ref), rules(ref)
    common = set(a) & set(b)
    diff = sorted(p for p in common if a[p] != b[p] and not match(p, r["ROZNE"]))
    lone = [("FL1", p) for p in sorted(set(a) - common) if not match(p, r["FL1"])]
    lone += [("FL2", p) for p in sorted(set(b) - common) if not match(p, r["FL2"])]
    allowed = [p for p in common if match(p, r["ROZNE"])]
    stale = sorted(p for p in allowed if a[p] == b[p])
    return a, b, diff, lone, stale, len(common), len(allowed)


def check(ref):
    _, _, diff, lone, stale, common, allowed = compare(ref)
    for p in diff:
        print("ROZNICA    ", p)
    for side, p in lone:
        print("TYLKO", side, " ", p)
    for p in stale:
        print("uwaga: juz identyczny, mozna usunac z listy wyjatkow:", p)
    print("Pliki wspolne: %d, w tym %d na liscie wyjatkow." % (common, allowed))
    if diff or lone:
        print("BLAD: %d roznic i %d plikow tylko w jednym projekcie, spoza listy %s."
              % (len(diff), len(lone), RULES))
        print("Przeniesienie zmian: python tools/fl_sync.py przenies")
        return 1
    print("OK: wspolny kod FL1 i FL2 jest taki sam.")
    return 0


def write(n, path, body):
    """Podmienia tresc, zostawia metadane i konce linii pliku docelowego."""
    full = disk(APP.format(n) + path)
    with open(full, "rb") as f:
        raw = f.read()
    text = split(norm(raw))[0] + body
    if b"\r\n" in raw:
        text = text.replace("\n", "\r\n")
    with open(full, "wb") as f:
        f.write(text.encode("utf-8"))


def transfer(source):
    a, b, diff, lone, _, _, _ = compare(None)
    old_a, old_b = load(1, "HEAD"), load(2, "HEAD")
    blocked = 0
    allowed = rules(None)["ROZNE"]
    for p in sorted(set(a) & set(b)):
        if match(p, allowed) and (a[p] != old_a.get(p)) != (b[p] != old_b.get(p)):
            print("WYJATEK zmieniony tylko w FL%d, sprawdz recznie: %s" % (1 if a[p] != old_a.get(p) else 2, p))
    for p in diff:
        src = source
        if not src:
            # Zrodlem jest projekt zmieniony od ostatniego commitu.
            if b[p] == old_b.get(p) and a[p] != old_a.get(p):
                src = 1
            elif a[p] == old_a.get(p) and b[p] != old_b.get(p):
                src = 2
        if not src:
            print("POMINIETY (zmieniony w obu albo rozny juz w commicie):", p)
            blocked += 1
            continue
        write(3 - src, p, a[p] if src == 1 else b[p])
        print("FL%d -> FL%d  %s" % (src, 3 - src, p))
    for side, p in lone:
        print("TYLKO %s, dodaj w drugim projekcie w Machine Expert albo wpisz na liste: %s" % (side, p))
    if blocked:
        print("Dla pominietych wskaz zrodlo: --z fl1 albo --z fl2")
    if not diff and not lone:
        print("Nic do przeniesienia.")
    return 1 if blocked or lone else 0


def install():
    folder = os.path.join(ROOT, git("-C", ROOT, "rev-parse", "--git-path", "hooks").decode().strip())
    path = os.path.join(folder, "pre-push")
    if os.path.exists(path) and "fl_sync" not in open(path, encoding="utf-8").read():
        print("Istnieje inny hook, nic nie zmieniam:", path)
        return 1
    os.makedirs(folder, exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(HOOK)
    os.chmod(path, 0o755)
    print("Sprawdzanie przed push wlaczone:", path)
    return 0


def main(args):
    if args[:1] == ["sprawdz"] and len(args) <= 2:
        return check(args[1] if len(args) == 2 else None)
    if args == ["przenies"]:
        return transfer(None)
    if args in (["przenies", "--z", "fl1"], ["przenies", "--z", "fl2"]):
        return transfer(int(args[2][2]))
    if args == ["instaluj"]:
        return install()
    print(__doc__)
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except (ValueError, OSError, subprocess.CalledProcessError) as e:
        print("BLAD:", e)
        sys.exit(2)
