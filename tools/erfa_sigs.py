#!/usr/bin/env python3
"""Parse ERFA's erfa.h into a signature table used by the porting tools.

Convention (see README "API conventions"): array parameters stay parameters
(caller-allocated FixedArray, like C); scalar pointer parameters (double*,
int*, char*) become return values, after the C return value.
"""
import json, re, sys

def parse(path):
    s = open(path).read()
    s = re.sub(r'/\*.*?\*/', '', s, flags=re.S)
    sigs = {}
    for m in re.finditer(r'^(int|double|void)\s+era(\w+)\s*\(([^)]*)\)\s*;', s, re.M):
        ret, name, params = m.group(1), m.group(2), m.group(3)
        ps = []
        for p in params.split(','):
            p = ' '.join(p.split())
            if p in ('void', ''):
                continue
            mm = re.match(r'(const\s+)?(\w+)\s*(\*?)\s*(\w+)\s*((\[\w*\])*)$', p)
            if not mm:
                raise SystemExit(f"cannot parse param {p!r} of {name}")
            ctype, ptr, pname, dims = mm.group(2), mm.group(3), mm.group(4), mm.group(5)
            dims = [d.strip('[]') for d in re.findall(r'\[\w*\]', dims)]
            if ctype == 'char' and ptr and mm.group(1):
                kind = 'string'
            elif ptr and ctype in ('double', 'int', 'char'):
                kind = 'out'
            elif ptr or dims:
                kind = 'array' if ctype in ('double', 'int') else 'struct'
            else:
                kind = 'in'
            ps.append({'name': pname, 'ctype': ctype, 'kind': kind, 'dims': dims})
        sigs[name.lower()] = {'c_name': 'era' + name, 'ret': ret, 'params': ps}
    return sigs

if __name__ == '__main__':
    sigs = parse(sys.argv[1] if len(sys.argv) > 1 else '/tmp/erfa/src/erfa.h')
    json.dump(sigs, sys.stdout, indent=1)
