#!/usr/bin/env python3
"""Generate src/s00_table.mbt, src/s06_table.mbt, src/xy06_table.mbt from ERFA C.

Usage: python3 tools/gen_cio_tables.py <erfa-src-dir>
Decimal literals are kept exactly as written in C (".0" appended to
integer-looking doubles so they are valid MoonBit Double literals).
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lit(tok, isdouble):
    t = tok.strip()
    if not isdouble:
        return str(int(t))
    m = re.fullmatch(r'([+-]?)(\d*)(\.?)(\d*)([eE][+-]?\d+)?', t)
    assert m, t
    sign, ip, dot, fp, ex = m.groups()
    if ip == '':
        ip = '0'
    if fp == '':
        fp = '0'
    return f"{sign}{ip}.{fp}" + (ex or '')


def source(srcdir, fname):
    s = open(os.path.join(srcdir, fname)).read()
    return re.sub(r'/\*.*?\*/', '', s, flags=re.S)


def body(s, name):
    m = re.search(r'\b' + re.escape(name) + r'\s*(\[[^\]]*\])+\s*=\s*\{', s)
    assert m, name
    i = m.end()
    depth = 1
    j = i
    while depth:
        c = s[j]
        if c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
        j += 1
    return s[i:j - 1]


def tokens(b):
    return [x for x in re.split(r'[\s,{}]+', b) if x]


def terms(s, name):
    """TERM tables {{8 ints}, s, c} -> (flat ints, flat doubles)."""
    rows = re.findall(r'\{\{([^{}]*)\}\s*,([^{}]*)\}', body(s, name))
    ints, dbls = [], []
    for nfa, sc in rows:
        n = tokens(nfa)
        d = tokens(sc)
        assert len(n) == 8 and len(d) == 2, (nfa, sc)
        ints.append([lit(x, False) for x in n])
        dbls.append([lit(x, True) for x in d])
    return ints, dbls


def emit(name, rows, ty):
    out = [f"///|\nlet {name} : FixedArray[{ty}] = ["]
    for r in rows:
        out.append("  " + ", ".join(r) + ",")
    out.append("]\n")
    return "\n".join(out)


def chunk(xs, n):
    return [xs[i:i + n] for i in range(0, len(xs), n)]


def write(name, header, parts):
    path = os.path.join(ROOT, 'src', name)
    open(path, 'w').write(header + "\n\n" + "\n".join(parts))
    print('wrote', path)


def gen_s(srcdir, fn):
    s = source(srcdir, fn + '.c')
    sp = [lit(x, True) for x in tokens(body(s, 'sp'))]
    assert len(sp) == 6
    parts = [emit(f'{fn}_sp', [sp], 'Double')]
    counts = []
    for k in range(5):
        ints, dbls = terms(s, f's{k}')
        counts.append(len(ints))
        parts.append(emit(f'{fn}_s{k}_nfa', ints, 'Int'))
        parts.append(emit(f'{fn}_s{k}_sc', dbls, 'Double'))
    write(f'{fn}_table.mbt',
          f"// CIO locator series used by {fn}, copied from ERFA {fn}.c.\n"
          f"// {fn}_sp: polynomial coefficients; {fn}_sK_nfa holds 8 multipliers per\n"
          f"// row and {fn}_sK_sc holds (s, c) per row, stored flat.\n"
          f"// Row counts s0..s4: {counts}.",
          parts)


def gen_xy06(srcdir):
    s = source(srcdir, 'xy06.c')
    xyp = [lit(x, True) for x in tokens(body(s, 'xyp'))]
    assert len(xyp) == 12
    mfals = [lit(x, False) for x in tokens(body(s, 'mfals'))]
    mfapl = [lit(x, False) for x in tokens(body(s, 'mfapl'))]
    nc = [lit(x, False) for x in tokens(body(s, 'nc'))]
    a = [lit(x, True) for x in tokens(body(s, 'a'))]
    assert len(mfals) % 5 == 0 and len(mfapl) % 14 == 0
    nfls, nfpl = len(mfals) // 5, len(mfapl) // 14
    assert len(nc) == nfls + nfpl, (len(nc), nfls, nfpl)
    write('xy06_table.mbt',
          "// IAU 2006/2000A CIP X,Y series used by xy06, copied from ERFA xy06.c.\n"
          f"// xy06_xyp: 2 x 6 polynomial coefficients (row-major); xy06_mfals:\n"
          f"// {nfls} rows x 5; xy06_mfapl: {nfpl} rows x 14; xy06_nc: {len(nc)} pointers;\n"
          f"// xy06_a: {len(a)} amplitudes.",
          [emit('xy06_xyp', chunk(xyp, 6), 'Double'),
           emit('xy06_mfals', chunk(mfals, 5), 'Int'),
           emit('xy06_mfapl', chunk(mfapl, 14), 'Int'),
           emit('xy06_nc', chunk(nc, 10), 'Int'),
           emit('xy06_a', chunk(a, 5), 'Double')])


if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit('usage: gen_cio_tables.py <erfa-src-dir>')
    d = sys.argv[1]
    gen_s(d, 's00')
    gen_s(d, 's06')
    gen_xy06(d)
