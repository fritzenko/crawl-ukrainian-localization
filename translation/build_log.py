"""Builds game/dat/clua/uk.lua (the Ukrainian message log) from source/log."""
import json, os, re, sys, collections
ROOT = os.path.dirname(os.path.abspath(__file__))
L = os.path.join(ROOT, "source", "log")
UA = "абвгґдеєжзиіїйклмнопрстуфхцчшщьюя"

def rd(f):
    return [l.rstrip("\r\n") for l in open(os.path.join(L, f), encoding="utf8") if l.strip() and not l.startswith("#")]

# ---------------------------------------------------------------- declension
V = "аеиіоуяюєї"
SOFT = ("дружній",)
def adj(w, g):
    if not re.search(r"(ий|ій|їй|а|я|е|є)$", w) or " " in w: return [w] * 5
    if w in ("ваш", "ваша", "ваше"): pass
    s = w[:-2] if w[-2:] in ("ий", "ій", "їй") else w[:-1]
    if g in "mi":
        if w.endswith("ий"): r = [s + "ого", s + "ому", s + "им"]
        elif w.endswith("їй"): r = [s + "його", s + "йому", s + "їм"]
        else: r = [s + "ього", s + "ьому", s + "ім"]
        return [w, r[0], r[1], r[0] if g == "m" else w, r[2]]
    if g == "f":
        if w.endswith("а"): return [w, s + "ої", s + "ій", s + "у", s + "ою"]
        return [w, s + "ьої", s + "ій", s + "ю", s + "ьою"]
    if w.endswith("є"): return [w, s + "ього", s + "ьому", w, s + "ім"]
    return [w, s + "ого", s + "ому", w, s + "им"]

GEN_U = re.compile(r"(сувій|нефрит|обладунок|громовідвід|пергамент|хаос|холод|дощ|мороз|розряд|храм|Храм|Базар|подих|вибух|сплеск|залп|намул|потік|порив|туман|дим|пил|газ|струм|гарпун|розрив|град|імпульс|конденсат|постріл|пух|Коціт|Тартар|Зикурат|Лабіринт)$")
def noun(w, g):
    st = None
    if "/" in w: w, st = w.split("/", 1)
    H = "жчшщ"
    if g in "mi" and w[-1] not in "ая":
        b = st or w
        if b.endswith("ь"): b = b[:-1]; r, d, i = b + "я", b + "ю", b + "ем"
        elif b.endswith("й"): b = b[:-1]; r, d, i = b + "я", b + "ю", b + "єм"
        elif b.endswith("ц"): r, d, i = b + "я", b + "ю", b + "ем"
        elif b[-1] in H: r, d, i = b + "а", b + "у", b + "ем"
        else: r, d, i = b + "а", b + "у", b + "ом"
        if g == "i" and GEN_U.search(w): r = r[:-1] + ("ю" if r.endswith("я") else "у")
        return [w, r, d, r if g == "m" else w, i]
    if g == "n":
        b = w[:-1]
        if w.endswith("о"): return [w, b + "а", b + "у", w, b + "ом"]
        if w.endswith("е"): return [w, b + "я", b + "ю", w, b + "ем"]
        return [w, w, b + "ю", w, w + "м"]
    b = w[:-1]
    if w.endswith("а"):
        alt = {"г": "з", "ґ": "з", "к": "ц", "х": "с"}
        d = b[:-1] + alt.get(b[-1], b[-1]) + "і"
        if b[-1] in H: return [w, b + "і", d, b + "у", b + "ею"]
        return [w, b + "и", d, b + "у", b + "ою"]
    if w.endswith("я"):
        if b[-1] in V + "’ь": return [w, b + "ї", b + "ї", b + "ю", b + "єю"]
        return [w, b + "і", b + "і", b + "ю", b + "ею"]
    if w.endswith("ь"):
        ins = w[:-1] + b[-1] + "ю" if b[-2:-1] in V else b + "ю"
        q = {"тінь": "тіні", "міль": "молі"}.get(w, b + "і")
        return [w, q, q, w, ins]
    raise SystemExit("cannot decline: " + w)

def hyph(n, g):
    h = n.split("-")
    first = [h[0]] * 5 if h[0] in ("мана", "динамо", "тенґу", "оні") else noun(h[0], g)
    ALT = {"лицар": "лицар/лицарь", "звір": "звір/звірь", "жрець": "жрець/жерць", "чаротворець": "чаротворець/чаротворць", "капітан": "капітан", "стрілець": "стрілець/стрільць"}
    h[-1] = ALT.get(h[-1], h[-1])
    if h[-1] in ("вбивця", "убивця"): last = [h[-1]] + [h[-1][:-1] + x for x in ("і", "і", "ю", "ею")]
    elif h[-1] == "охоронець": last = ["охоронець", "охоронця", "охоронцю", "охоронця", "охоронцем"]
    else: last = noun(h[-1], "m" if "/" in h[-1] or h[-1][-1] not in "аяь" else "f")
    if g == "i": last = last[:3] + [last[0]] + last[4:]
    return ["-".join((first[j], last[j])) for j in range(5)]

def forms(p, code):
    g = code[0]; k = int(code[1:] or 0) if g != "q" else 0
    if g == "x": return [p] * 5
    if g == "q": return p.split("/")
    if g == "p":
        a = p.split("/"); return [a[0], a[1], a[2], a[0], a[3]]
    w = p.split(" ")
    if k and k == len(w): cols = [adj(x, g) for x in w]
    elif w[0] in ("вартовий", "Вартовий"): cols = [adj(w[0], g)] + [[x] * 5 for x in w[1:]]
    elif k and w[k - 1].endswith("вартовий") : cols = [adj(x, g) for x in w[:k]] + [[x] * 5 for x in w[k:]]
    else:
        n = w[k]
        cols = [adj(x, g) for x in w[:k]] + [hyph(n, g) if "-" in n else noun(n, g)] + [[x] * 5 for x in w[k + 1:]]
    return [" ".join(c[j] for c in cols) for j in range(5)]

def adj25(a):
    if a == "ваш":
        m = ["ваш", "вашого", "вашому", "вашого", "вашим"]; i = m[:3] + ["ваш", "вашим"]
        f = ["ваша", "вашої", "вашій", "вашу", "вашою"]; n = ["ваше", "вашого", "вашому", "ваше", "вашим"]
        p = ["ваші", "ваших", "вашим", "ваші", "вашими"]
        return m + i + f + n + p
    if " " in a: # "отруєний кураре"
        h, t = a.split(" ", 1)
        if not re.search("(ий|ій)$", h): return [a] * 25
        return [x + " " + t for x in adj25(h)]
    s = a[:-2]
    if a.endswith("ий"): f, n, p = s + "а", s + "е", [s + "і", s + "их", s + "им", s + "і", s + "ими"]
    else: f, n, p = s + "я", s + "є", [s + "і", s + "іх", s + "ім", s + "і", s + "іми"]
    return adj(a, "m") + adj(a, "i") + adj(f, "f") + adj(n, "n") + p

# ---------------------------------------------------------------- names
N, A, O, VB = {}, {}, {}, {}
def put(e, v):
    N.setdefault(e, v)
for f in ("monsters", "items", "people", "gods", "places", "beams", "clouds") + (("../../ui/n_people",) if os.environ.get("CRAWL_UI") else ()):
    for l in rd(f"names_{f}.txt" if "/" not in f else "../ui/n_people.txt"):
        e, r = l.split("=", 1); p, c = r.rsplit("|", 1)
        big = f == "monsters"      # upper case gender = a creature
        if c[0] == "x": put(e, ("X|" if big else "x|") + p); continue
        F = forms(p, c)
        g = c[0]
        if g == "q": g = c[1:] or ("m" if big else "i")
        put(e, (g.upper() if big else g) + "|" + "|".join(F))
for l in rd("names_features.txt"):
    e, r = l.split("=", 1); put(e, "x|" + r)
for l in rd("names_misc.txt"):
    e, r = l.split("=", 1); put(e, "x|" + r)
for l in rd("names_states.txt"):
    e, r = l.split("=", 1); N["~" + e] = r
for l in rd("names_adj.txt"):
    e, r = l.split("=", 1); A[e] = "|".join(adj25(r))
for l in rd("names_ofs.txt"):
    e, r = l.split("=", 1); O[e.lower()] = r
for l in rd("names_says.txt"):
    e, r = l.split("=", 1); N["\"" + e] = r
LOOK = dict(l.split("=", 1) for l in rd("names_look.txt"))
if os.environ.get("CRAWL_UI"):       # names only the modified game shows
    LOOK.update(l.split("=", 1) for l in rd(os.path.join("..", "ui", "n_look.txt")))
    for f in ("n_feat.txt", "n_spells.txt"):
        for l in rd(os.path.join("..", "ui", f)):
            e, r = l.split("=", 1); put(e, "x|" + r)
KEYS = {}
for l in rd("names_keys.txt"):
    m = re.fullmatch(r"(.+ - .+?)=(.+ - .+)", l); KEYS[m.group(1)] = m.group(2)
for l in rd("names_books.txt"):
    e, r = l.split("=", 1); O["book|" + e.lower()] = r
def third(b):
    w = b.split(" ")[0]; t = b[len(w):]
    if "-" in w: h, w = w.rsplit("-", 1); h += "-"
    else: h = ""
    if re.search("(s|sh|ch|x|z)$", w): w += "es"
    elif re.search("[^aeiou]y$", w): w = w[:-1] + "ies"
    else: w += "s"
    return h + w + t
for l in rd("verbs.txt"):
    b, y, t = l.split("=")
    VB[b] = y; VB.setdefault(third(b), t)

# ---------------------------------------------------------------- templates
E, T = {}, []       # exact lines; (priority, pattern, types, out, words)
MAGIC = set("^$()%.[]*+-?")
def esc(s): return "".join("%" + c if c in MAGIC else c for c in s)
def capfirst(s): return s[:1].upper() + s[1:]   # same rule as cap() in engine.lua
WORD = re.compile(r"[A-Za-z']+")

def add(parts, out, prio, src, prep=None):
    """parts: list of str (literal) or (type,) captures."""
    lit = "".join(p for p in parts if isinstance(p, str))
    if not any(isinstance(p, tuple) for p in parts):
        E.setdefault(capfirst(lit), out.replace("%%", "%")); return
    if isinstance(parts[0], str): parts[0] = capfirst(parts[0])
    pat, types, words = "^", "", []
    for i, p in enumerate(parts):
        if isinstance(p, str):
            pat += esc(p)
            for m in WORD.finditer(p):
                if m.start() == 0 and i > 0: continue
                if m.end() == len(p) and i < len(parts) - 1 and parts[i + 1] != ("!",): continue
                words.append(m.group().lower())
        else:
            t = p[0]; types += t
            pat += {"n": "([-+]?%d+)", "j": "([-+]?%d[%d.,:]*)", "!": "([.!]+)", "v": "(\3)", "u": "(\3)", "q": "(%l[%l ]-)", "p": "(%a+)", "k": "(%S)", "w": "([%a ,'-]-)",
                    "o": f"({prep} .-)" if prep else "(.-)"}.get(t, "(.-)")
    pat += "$"
    letters = len(re.sub("[^A-Za-z]", "", lit))
    if "v" not in types and "u" not in types and not words and not types.startswith("k"): return
    if src == "m" and letters < 6: return
    T.append((letters + prio, pat, types, out, words))

SPEC = re.compile(r"%(?:%|[-+0-9.]*(?:s|d|u|c|i|zu|f|ld|lld))|@[a-z_A-Z ]+@")
def from_k(eng, ukr):
    subj = 1 if eng.startswith(" ") else 0
    parts = [("s",)] if subj else []
    pos = 0
    def lit(s):
        if not s: return
        if parts and isinstance(parts[-1], str): parts[-1] += s
        else: parts.append(s)
    for m in SPEC.finditer(eng):
        lit(eng[pos:m.start()]); pos = m.end()
        q = m.group()
        if q == "%%": lit("%")
        elif q[-1] in "duif": parts.append(("n",))
        else: parts.append(("s",))
    lit(eng[pos:])
    out = re.sub(r"%(\d)([a-z]?)", lambda m: "\2" + m.group(1) + m.group(2), ukr)
    out = out.replace("%%", "%").replace("%", "%%").replace("\2", "%")
    if not any(isinstance(p, tuple) for p in parts): out = ukr
    n = sum(isinstance(p, tuple) for p in parts)
    for d in re.findall(r"%(\d)", out.replace("%%", "")):
        if int(d) > n and n: print("bad index", eng, "=>", ukr)
    parts = [re.sub(r"</?[a-z]+>", "", p) if isinstance(p, str) else p for p in parts]
    add(parts, out, 0, "m")

def expand(s):
    m = re.search(r"\[([^\[\]]*\|[^\[\]]*)\]", s)
    if not m: return [s]
    r = []
    for a in m.group(1).split("|"): r += expand(s[:m.start()] + a + s[m.end():])
    return r

def from_x(line, src):
    e, u = line.split(" => ", 1)
    u = re.sub(r"\{([vu])\} \{(\w)a\}", r"{\1} {\2a}{\1i}", u)
    for en in expand(e):
        parts, idx = [], {}
        for p in re.split(r"(\{[a-z!]\})", en):
            if not p: continue
            m = re.fullmatch(r"\{([a-z!])\}", p)
            if m: idx.setdefault(m.group(1), len(idx) + 1); parts.append((m.group(1),))
            else: parts.append(p)
        def sub(m):
            if m.group(1) not in idx: print("no capture", m.group(), line); return ""
            return "%" + str(idx[m.group(1)]) + (m.group(2) or "")
        # repeated captures would shift numbers
        if len(idx) != sum(isinstance(p, tuple) for p in parts): print("repeated capture", line)
        out = re.sub(r"\{([a-z!])([a-z]?)\}", sub, u.replace("%", "%%"))
        t = "".join(p[0] for p in parts if isinstance(p, tuple))
        # "throws a dart at you": the preposition has to be part of the pattern
        if re.search(r"\{[biw]\} \{o\}", en):
            for prep in ("at", "next to", "past", "near", "beside", "towards"):
                add(list(parts), out, 3, src, prep)
            continue
        add(parts, out, 3 + (2 if "b" in t else 0) + (1 if "v" in t or "u" in t else 0), src)

K = json.load(open(os.path.join(L, "k.json"), encoding="utf8"))
if os.environ.get("CRAWL_UI"):       # further messages, only in the modified game; first, so that they win
    for l in rd(os.path.join("..", "ui", "x_messages.txt")): from_x(l, "x")
for f in ("extra", "extra2", "extra3", "extra4", "extra5", "spells", "spells2", "spells3"):
    for l in rd(f + ".txt"): from_x(l, "x")
def from_t(line):
    """templates of the interface: %1, %2a ... name the captures by number"""
    e, u = line.split(" => ", 1)
    parts = [(p[1],) if re.fullmatch(r"\{[a-z!]\}", p) else p for p in re.split(r"(\{[a-z!]\})", e) if p]
    n = sum(isinstance(p, tuple) for p in parts)
    out = re.sub(r"%(\d[a-z]?)|%%?", lambda m: m.group() if m.group(1) else "%%", u)
    for d in re.findall(r"%(\d)", out.replace("%%", "")):
        if int(d) > n: print("bad index", line)
    add(parts, out, 4, "t")
if os.environ.get("CRAWL_UI"):
    for f in sorted(os.listdir(os.path.join(ROOT, "source", "ui"))):
        if f.startswith("t_"):
            for l in rd(os.path.join("..", "ui", f)): from_t(l)
nk = 0
for f in sorted(x for x in os.listdir(L) if re.fullmatch(r"m\d+\.txt", x)):
    for l in rd(f):
        i, u = l.split("|", 1); from_k(K[int(i)], u); nk += 1

T.sort(key=lambda t: -t[0])
seen, U = set(), []
for t in T:
    if (t[1], t[2]) in seen: continue
    seen.add((t[1], t[2])); U.append(t)
freq = collections.Counter(w for t in U for w in set(t[4]))
B = collections.defaultdict(list)
for i, t in enumerate(U, 1):
    if "v" in t[2] or "u" in t[2]: B["\1"].append(i)
    elif t[4]: B[min(set(t[4]), key=lambda w: (freq[w], -len(w), w))].append(i)
    else: B[""].append(i)
VI = " ".join(map(str, B.pop("\1"))); B.setdefault("", [0])

# ---------------------------------------------------------------- output
def q(s):
    s = s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\1", "\\1").replace("\3", "\\3").replace("’", "ʼ")
    return '"' + s + '"'
def table(name, d):
    return f"{name} = {{\n" + "".join(f"[{q(k)}]={q(v)},\n" for k, v in d.items()) + "}\n"
UP = {c: c.upper() for c in UA}
o = ["-- Ukrainian message log, generated file\nlocal N, A, V, E, P, B, O, UP, VI, LK, KY\nVI = \"" + VI + "\"\n"]
o.append(table("N", N)); o.append(table("A", A)); o.append(table("V", VB)); o.append(table("O", O)); o.append(table("UP", UP)); o.append(table("LK", LOOK)); o.append(table("KY", KEYS))
o.append(table("E", E))
o.append("P = {\n" + "".join(q("\1".join((t[1], t[2], t[3]))) + ",\n" for t in U) + "}\n")
o.append(table("B", {k: " ".join(map(str, v)) for k, v in B.items()}))
for f in ("engine.lua", "hook.lua"): o.append(open(os.path.join(L, f), encoding="utf8").read().replace("’", "ʼ"))
txt = "".join(o)
if __name__ == "__main__":
    out = os.path.join(ROOT, "game", "dat", "clua", "uk.lua")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "w", encoding="utf-8-sig", newline="\n").write(txt)
    big = sorted(((len(v), k) for k, v in B.items()), reverse=True)[:8]
    print(f"names {len(N)}, exact {len(E)}, patterns {len(U)}, from k {nk}, size {len(txt.encode())//1024} KB, buckets {len(B)}, biggest {big}")
