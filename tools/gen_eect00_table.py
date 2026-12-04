"""Extract the eect00 complementary-terms series (e0, e1) from ERFA eect00.c
into src/eect00_table.mbt. Usage: python3 tools/gen_eect00_table.py [erfa_src_dir]"""
import os, re, sys

SRC = sys.argv[1] if len(sys.argv) > 1 else '/tmp/erfa/src'
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src', 'eect00_table.mbt')


def lit(tok):
    t = tok.strip()
    m = re.fullmatch(r'([+-]?)(\d*)(\.?)(\d*)([eE][+-]?\d+)?', t)
    assert m, t
    sign, ip, dot, fp, ex = m.groups()
    if ip == '':
        ip = '0'
    if dot == '' or fp == '':
        fp = '0'
    return f"{sign}{ip}.{fp}" + (ex or '')


def extract(s, arr):
    i = s.index(arr + '[] = {')
    j = s.index('};', i)
    body = s[i + len(arr + '[] = {'):j]
    rows = re.findall(r'\{\{([^{}]*)\}\s*,([^{}]*)\}', body)
    ints, dbls = [], []
    for nfa, sc in rows:
        n = [x.strip() for x in nfa.split(',')]
        d = [x.strip() for x in sc.split(',') if x.strip()]
        assert len(n) == 8 and len(d) == 2, (nfa, sc)
        ints.append([str(int(x)) for x in n])
        dbls.append([lit(x) for x in d])
    return ints, dbls


def emit(name, rows, ty):
    out = [f"///|\nlet {name} : FixedArray[{ty}] = ["]
    for r in rows:
        out.append("  " + ", ".join(r) + ",")
    out.append("]\n")
    return "\n".join(out)


s = open(os.path.join(SRC, 'eect00.c')).read()
s = re.sub(r'/\*.*?\*/', '', s, flags=re.S)
n0, c0 = extract(s, 'e0')
n1, c1 = extract(s, 'e1')
print('eect00', len(n0), len(n1))
hdr = (f"// EE complementary-terms series used by eect00, copied from ERFA eect00.c.\n"
       f"// e0 (t^0): {len(n0)} rows; e1 (t^1): {len(n1)} rows. *_nfa holds the 8\n"
       f"// multipliers of (l,l',F,D,Om,LVe,LE,pA) and *_sc holds (s,c) per row, flat.")
open(OUT, 'w').write(hdr + "\n\n" + "\n".join([
    emit('eect00_e0_nfa', n0, 'Int'), emit('eect00_e0_sc', c0, 'Double'),
    emit('eect00_e1_nfa', n1, 'Int'), emit('eect00_e1_sc', c1, 'Double')]))
