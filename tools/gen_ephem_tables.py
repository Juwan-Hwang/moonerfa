#!/usr/bin/env python3
"""Extract coefficient tables for epv00, plan94 and moon98 from the ERFA C
sources, keeping the exact decimal literals.  Usage:
    python3 tools/gen_ephem_tables.py /tmp/erfa/src
Writes src/epv00_table.mbt and rewrites the GENERATED blocks of
src/plan94.mbt and src/moon98.mbt."""
import re, sys, os

SRC = sys.argv[1] if len(sys.argv) > 1 else "/tmp/erfa/src"
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src")
BEGIN = "// ---- BEGIN GENERATED TABLES (tools/gen_ephem_tables.py) ----"
END = "// ---- END GENERATED TABLES ----"


def strip_comments(s):
    return re.sub(r"/\*.*?\*/", "", s, flags=re.S)


NUM = re.compile(r"[-+]?(?:\d+\.\d*|\.\d+|\d+)(?:[eE][-+]?\d+)?")


def dbl(tok):
    """C double literal -> MoonBit Double literal, digits unchanged."""
    tok = tok.lstrip("+")
    m = re.fullmatch(r"(-?)(\d*)(\.\d*)?([eE][-+]?\d+)?", tok)
    assert m, tok
    sign, ip, frac, ex = m.group(1), m.group(2), m.group(3), m.group(4) or ""
    if ip == "":
        ip = "0"
    if frac is None or frac == ".":
        frac = ".0"
    return sign + ip + frac + ex


def body(src, name):
    m = re.search(r"\b" + re.escape(name) + r"\s*\[[^\]]*\](?:\s*\[[^\]]*\])?\s*=\s*\{",
                  src)
    assert m, name
    i = m.end() - 1
    depth = 0
    for j in range(i, len(src)):
        if src[j] == "{":
            depth += 1
        elif src[j] == "}":
            depth -= 1
            if depth == 0:
                return src[i:j + 1]
    raise ValueError(name)


def rows(text):
    """Split a 2-D initializer into rows of tokens."""
    inner = text.strip()[1:-1]
    return [NUM.findall(r) for r in re.findall(r"\{([^{}]*)\}", inner)]


def fmt_flat(vals, per_line):
    out = []
    for k in range(0, len(vals), per_line):
        out.append("  " + ", ".join(vals[k:k + per_line]) + ",")
    return "\n".join(out)


def emit_1d(name, vals, per_line=3, ty="Double"):
    return (f"///|\nlet {name} : FixedArray[{ty}] = [\n"
            + fmt_flat(vals, per_line) + "\n]\n")


def emit_2d(name, rws):
    lines = [f"///|\nlet {name} : FixedArray[FixedArray[Double]] = ["]
    for r in rws:
        lines.append("  [" + ", ".join(dbl(t) for t in r) + "],")
    lines.append("]\n")
    return "\n".join(lines)


def header_of(path):
    """Keep an existing upstream notice (added by tools/headers.py)."""
    if not os.path.exists(path):
        return ""
    s = open(path).read()
    k = s.find("// ---- END UPSTREAM NOTICE ----")
    if k < 0:
        return ""
    return s[:k + len("// ---- END UPSTREAM NOTICE ----")] + "\n\n"


def splice(path, gen):
    s = open(path).read()
    a, b = s.index(BEGIN), s.index(END)
    open(path, "w").write(s[:a] + BEGIN + "\n\n" + gen + "\n" + s[b:])


# ---- epv00 -----------------------------------------------------------
src = strip_comments(open(os.path.join(SRC, "epv00.c")).read())
parts = ["// Coefficient tables for epv00, extracted verbatim from ERFA epv00.c\n"
         "// by tools/gen_ephem_tables.py.  Each array holds (amplitude, phase,\n"
         "// frequency) triplets, stored flat as in the C.\n"]
for grp in ["e0", "e1", "e2", "s0", "s1", "s2"]:
    for c in "xyz":
        nm = grp + c
        vals = [dbl(t) for t in NUM.findall(body(src, nm)[1:-1])]
        assert len(vals) % 3 == 0, nm
        parts.append(emit_1d("epv00_" + nm, vals))
for grp in ["e0", "e1", "e2", "s0", "s1", "s2"]:
    parts.append(f"///|\nlet epv00_c{grp} : FixedArray[FixedArray[Double]] = [\n"
                 f"  epv00_{grp}x, epv00_{grp}y, epv00_{grp}z,\n]\n")
p = os.path.join(ROOT, "epv00_table.mbt")
open(p, "w").write(header_of(p) + "\n".join(parts))

# ---- plan94 ----------------------------------------------------------
src = strip_comments(open(os.path.join(SRC, "plan94.c")).read())
gen = []
amas = NUM.findall(body(src, "amas")[1:-1])
gen.append(emit_1d("plan94_amas", [dbl(t) for t in amas], 8))
for nm in ["a", "dlm", "e", "pi", "dinc", "omega", "kp", "ca", "sa", "kq",
           "cl", "sl"]:
    gen.append(emit_2d("plan94_" + nm, rows(body(src, nm))))
splice(os.path.join(ROOT, "plan94.mbt"), "\n".join(gen))

# ---- moon98 ----------------------------------------------------------
src = strip_comments(open(os.path.join(SRC, "moon98.c")).read())
gen = []
for nm, ncoef in [("tlr", 2), ("tb", 1)]:
    rws = rows(body(src, nm))
    for k, f in enumerate(["nd", "nem", "nemp", "nf"]):
        gen.append(emit_1d(f"moon98_{nm}_{f}", [r[k] for r in rws], 15, "Int"))
    names = ["coefl", "coefr"] if ncoef == 2 else ["coefb"]
    for k, f in enumerate(names):
        gen.append(emit_1d(f"moon98_{nm}_{f}", [dbl(r[4 + k]) for r in rws], 6))
    assert all(len(r) == 4 + ncoef for r in rws)
splice(os.path.join(ROOT, "moon98.mbt"), "\n".join(gen))
print("ok")
