"""Builds the Ukrainian manual for the modified game from source/manual/*.txt.
Usage: python build_manual.py <the game's docs folder>
  @ A. NAME   chapter      ## / ### / ####  smaller headings
  : term      followed by its text; "> text" one more paragraph of it
  / Title:    a title on its own line, followed by its text
  * text, - text, -- text   lists       |text   kept as it is"""
import glob, os, sys, textwrap
W, SRC = 75, os.path.join(os.path.dirname(os.path.abspath(__file__)), "source", "manual")
out = []
def wrap(s, a="", b=None):
    out.extend(textwrap.wrap(s, W, initial_indent=a, subsequent_indent=a if b is None else b,
                             break_long_words=False, break_on_hyphens=False))
def gap():
    if out and out[-1]: out.append("")
for f in sorted(glob.glob(os.path.join(SRC, "*.txt"))):
    L = open(f, encoding="utf8").read().replace("’", "ʼ").split("\n")
    i, after = 0, None
    while i < len(L):
        s = L[i]; i += 1
        if after == "term" and s:
            wrap(s, "  "); after = "def"; continue
        if not s.strip():
            if after not in ("tight",): gap()
            after = None; continue
        if s[0] == "|": out.append(s[1:])
        elif s.startswith("@ "):
            key, name = s[2:].split(" ", 1); gap()
            out.extend(["-" * 72, key + name.center(72 - 2 * len(key)).rstrip(), "-" * 72])
        elif s.startswith("#"):
            n = len(s.split(" ")[0]); gap()
            out.extend([s[n + 1:], {2: "=", 3: "-", 4: "^"}[n] * 40])
        elif s.startswith(": "): gap(); out.append(s[2:]); after = "term"
        elif s.startswith("> "): gap(); wrap(s[2:], "  "); after = "def"
        elif s.startswith("/ "): gap(); out.append(s[2:])
        elif s.startswith("-- "): wrap(s[3:], "  * ", "    ")
        elif s.startswith("* "): wrap(s[2:], "  * ", "    ")
        elif s.startswith("- "): wrap(s[2:], "- ", "  ")
        else: wrap(s)
text = "\n".join(out).rstrip("\n") + "\n"
while "\n\n\n" in text: text = text.replace("\n\n\n", "\n\n")
long = [l for l in text.split("\n") if len(l) > 79 or len(l.encode()) > 190]
p = os.path.join(sys.argv[1], "crawl_manual_uk.txt")
open(p, "w", encoding="utf8", newline="\n").write(text)
print(p, text.count("\n"), "lines,", len(text), "characters; too long:", long)
