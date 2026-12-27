"""Builds dat/clua/uk_core.lua for the modified game: the log translator
(build_log.py) plus the texts of the panel, menus and tooltips (source/ui).
Usage: python build_ui.py <the game's dat folder>"""
import os, re, sys
os.environ["CRAWL_UI"] = "1"   # also take the t_*.txt templates
import build_log as b
UI = os.path.join(b.ROOT, "source", "ui")
def rd(f):
    d = {}
    for i, l in enumerate(open(os.path.join(UI, f), encoding="utf8"), 1):
        l = l.rstrip("\r\n")
        if not l.strip() or (l.startswith("#") and " => " not in l): continue
        if " => " not in l: sys.exit(f"{f}:{i}: no ' => ' in {l!r}")
        e, u = l.split(" => ", 1)
        if f == "captions.txt": e = e.strip()
        e, u = e.replace("\\n", "\n"), u.replace("\\n", "\n")
        if d.get(e, u) != u: print(f"{f}:{i}: second translation of {e!r}")
        d[e] = u
    return d
U = {}
for f in sorted(x for x in os.listdir(UI) if x.endswith(".txt") and x != "captions.txt" and not x.startswith(("t_", "n_", "x_"))):
    for e, u in rd(f).items(): U.setdefault(e, u)
C = rd("captions.txt")
o = b.o[:-1] + ["local U, C\n", b.table("U", U), b.table("C", C),
    *(open(os.path.join(b.L, f), encoding="utf8").read().replace("’", "ʼ") for f in ("ui.lua", "mons.lua", "death.lua"))]
out = os.path.join(sys.argv[1], "clua", "uk_core.lua")
txt = "".join(o)
# one word for "ancestor" everywhere, the one of the descriptions
for x, y in (("ом", "ком"), ("ові", "кові"), ("ів", "ків"), ("ам", "кам"), ("ах", "ках"), ("а", "ка"), ("у", "ку"), ("и", "ки"), ("", "ок")):
    for p, r in (("пращур", "пред"), ("Пращур", "Пред")): txt = re.sub(p + x + "(?![а-яіїєґ])", r + y, txt)
open(out, "w", encoding="utf-8-sig", newline="\n").write(txt)
print(f"{out}: ui {len(U)}, captions {len(C)}, {os.path.getsize(out)//1024} KB")
