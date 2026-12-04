#!/usr/bin/env python3
"""Translate test functions of ERFA's t_erfa_c.c into MoonBit tests.

usage: gen_tests.py <t_erfa_c.c> <signatures.json> name [name ...]
Prints MoonBit test blocks. Lines it cannot translate are emitted as
`// TODO(port): <C line>` so they get fixed by hand, never silently dropped.
"""
import json, re, sys

src, sigfile, names = sys.argv[1], sys.argv[2], sys.argv[3:]
C = open(src).read()
SIG = json.load(open(sigfile))

FLOAT = r'(?<![\w.\[])(\d+\.?\d*(?:[eE][-+]?\d+)?|\.\d+(?:[eE][-+]?\d+)?)'

def fix_num(tok):
    t = tok
    if t.startswith('.'):
        t = '0' + t
    if re.fullmatch(r'\d+', t):
        return str(int(t)) + '.0'
    if re.fullmatch(r'\d+[eE][-+]?\d+', t):
        a, e = re.split(r'[eE]', t)
        return a + '.0e' + e
    if re.fullmatch(r'\d+\.', t):
        return t + '0'
    if re.fullmatch(r'\d+\.[eE][-+]?\d+', t):
        return t.replace('.', '.0', 1)
    return t

def dbl_expr(e, vars_):
    """Expression in double context: make every numeric literal a double."""
    e = re.sub(r'\bERFA_', '', e.strip())
    e = re.sub(r'\(int\)\s*(\w+)', r'\1.to_int()', e)
    e = call_exprs(e, vars_)
    return re.sub(FLOAT, lambda m: fix_num(m.group(1)), e)

def int_expr(e, vars_):
    e = e.strip()
    e = re.sub(r'\(int\)\s*(\w+)', r'\1.to_int()', e)
    if re.fullmatch(r"'.'", e):
        return e + '.to_int()'
    if re.fullmatch(r'0\d+', e):
        e = str(int(e))
    if vars_.get(e) == 'char':
        return e + '.to_int()'
    return call_exprs(e, vars_)

def arg_expr(p, a, vars_):
    if p['kind'] == 'in' and p['ctype'] == 'double':
        return dbl_expr(a, vars_)
    if p['kind'] == 'in' and p['ctype'] == 'int':
        a = re.sub(r'\bERFA_', '', a.strip())
        return str(int(a)) if re.fullmatch(r'-?0\d+', a) else a
    return a.strip().replace('"', '"')

def split_args(s):
    out, depth, cur = [], 0, ''
    for ch in s:
        if ch == ',' and depth == 0:
            out.append(cur); cur = ''
            continue
        depth += ch in '([{'
        depth -= ch in ')]}'
        cur += ch
    if cur.strip():
        out.append(cur)
    return out

def call_exprs(e, vars_):
    """Translate pure calls (no & outputs) inside an expression."""
    def rep(m):
        name = m.group(1).lower()
        inner = m.group(2)
        sig = SIG.get(name)
        if sig is None:
            return m.group(0)
        args = split_args(inner)
        conv = [arg_expr(p, a, vars_) for p, a in zip(sig['params'], args)]
        return f"{name}({', '.join(conv)})"
    # innermost-first
    prev = None
    while prev != e:
        prev = e
        e = re.sub(r'\bera(\w+)\(([^()]*)\)', rep, e)
    return e

def body_of(name):
    m = re.search(r'static void t_' + name + r'\s*\(int \*status\s*\)', C)
    if not m:
        raise SystemExit('no test for ' + name)
    rest = re.sub(r'/\*.*?\*/', '', C[m.end():], flags=re.S)
    start = rest.index('{') + 1
    end = re.search(r'\n\s?\}\s*\n', rest[start:]).start() + start
    return rest[start:end]

def stmts(body):
    # join continued lines into statements ending with ';' (or braces)
    out, cur = [], ''
    for line in body.split('\n'):
        l = line.strip()
        if not l:
            continue
        cur = (cur + ' ' + l).strip()
        if cur.endswith(';') or cur.endswith('{') or cur == '}':
            out.append(cur); cur = ''
    if cur:
        out.append(cur)
    return out

def translate(name):
    vars_ = {}
    lines = []
    body = body_of(name)
    # Local variables that shadow a ported function name get a trailing '_'.
    for v in set(re.findall(r'\b([a-z]\w*)\b', body)):
        if v in SIG:
            body = re.sub(r'(?<![\w"])' + v + r'\b(?!\s*\()', v + '_', body)
    for st in stmts(body):
        st = re.sub(r'^\(void\)\s*', '', st)
        st = re.sub(r'\b(era\w+|vvd|viv)\s+\(', r'\1(', st)
        st = re.sub(r'(?<=\()\s+', '', st)
        m = re.match(r'^(double|int|char|eraASTROM|eraLDBODY)\s+(.*);$', st)
        if m:
            ty = m.group(1)
            for d in split_args(m.group(2)):
                d = d.strip()
                im = re.match(r'(\w+)\s*=\s*(.*)$', d)
                am = re.match(r'(\w+)\[\]\s*=\s*\{(.*)\}$', d)
                if am:
                    v = am.group(1)
                    vars_[v] = 'array'
                    vals = ', '.join(dbl_expr(x, vars_) for x in split_args(am.group(2)))
                    lines.append(f'let {v} : FixedArray[Double] = [{vals}]')
                    continue
                if im and ty in ('double', 'int'):
                    v = im.group(1)
                    vars_[v] = ty
                    e = dbl_expr(im.group(2), vars_) if ty == 'double' else int_expr(im.group(2), vars_)
                    lines.append(f'let mut {v} = {e}')
                    continue
                dm = re.match(r'(\w+)((\[\d+\])*)$', d)
                if not dm:
                    lines.append(f'// TODO(port): {st}'); continue
                v, dims = dm.group(1), [int(x) for x in re.findall(r'\d+', dm.group(2))]
                vars_[v] = ty if not dims else 'array'
                if ty == 'eraASTROM':
                    lines.append(f'let {v} = Astrom::new()')
                elif ty == 'eraLDBODY':
                    lines.append(f'let {v} = FixedArray::makei({dims[0]}, fn(_) {{ LdBody::new() }})')
                elif not dims:
                    init = {'double': '0.0', 'int': '0', 'char': "' '"}[ty]
                    lines.append(f'let mut {v} = {init}')
                else:
                    z = '0.0' if ty == 'double' else '0'
                    if len(dims) == 1:
                        lines.append(f'let {v} = FixedArray::make({dims[0]}, {z})')
                    else:
                        lines.append(f'let {v} = FixedArray::makei({dims[0]}, fn(_) {{ FixedArray::make({dims[1]}, {z}) }})')
            continue
        m = re.match(r'^(vvd|viv)\((.*)\s*,\s*status\);$', st)
        if m:
            args = split_args(m.group(2))
            if m.group(1) == 'vvd':
                a = [dbl_expr(x, vars_) for x in args[:3]] + [x.strip() for x in args[3:]]
            else:
                a = [int_expr(x, vars_) for x in args[:2]] + [x.strip() for x in args[2:]]
            lines.append(f"{m.group(1)}({', '.join(a)})")
            continue
        m = re.match(r'^(?:(\w+)\s*=\s*)?era(\w+)\((.*)\);$', st)
        if m and m.group(2).lower() in SIG:
            lhs, fname = m.group(1), m.group(2).lower()
            sig = SIG[fname]
            args = split_args(m.group(3))
            if len(args) != len(sig['params']):
                lines.append(f'// TODO(port): {st}'); continue
            conv, outs = [], []
            for p, a in zip(sig['params'], args):
                if p['kind'] == 'out':
                    outs.append(a.strip().lstrip('&').strip())
                elif p['kind'] == 'struct':
                    conv.append(a.strip().lstrip('&').strip())
                else:
                    conv.append(arg_expr(p, a, vars_))
            rets = ([lhs or '_'] if sig['ret'] != 'void' else []) + outs
            call = f"{fname}({', '.join(conv)})"
            if not rets:
                lines.append(call)
            elif len(rets) == 1:
                lines.append(f'{rets[0]} = {call}' if rets[0] != '_' else f'let _ = {call}')
            else:
                tmp = [f'tr_{i}' for i in range(len(rets))]
                lines.append(f"let ({', '.join(tmp)}) = {call}")
                for t, r in zip(tmp, rets):
                    if r != '_':
                        lines.append(f'{r} = {t}')
            continue
        m = re.match(r'^([\w.\[\]]+)\s*=\s*(.*);$', st)
        if m:
            tgt, e = m.group(1), m.group(2)
            base = re.match(r'\w+', tgt).group(0)
            if vars_.get(base) in ('int',) or re.fullmatch(r"'.'", e.strip()):
                lines.append(f'{tgt} = {int_expr(e, vars_)}')
            else:
                lines.append(f'{tgt} = {dbl_expr(e, vars_)}')
            continue
        lines.append(f'// TODO(port): {st}')
    # Emit `let mut` only for locals that are reassigned later (avoids unused_mut).
    for k, l in enumerate(lines):
        mm = re.match(r'let mut (\w+) = ', l)
        if mm and not any(re.match(re.escape(mm.group(1)) + r' = ', l2) for l2 in lines[k+1:]):
            lines[k] = 'let ' + l[len('let mut '):]
    # A local that is only declared and assigned (an output the C test never
    # checks) gets a leading '_' so MoonBit does not warn it is unused.
    for v in list(vars_):
        uses = [l for l in lines if re.search(r'\b' + v + r'\b', l)]
        if uses and all(re.match(r'(let mut |let )?' + v + r'\s*=', l.strip()) for l in uses):
            lines = [re.sub(r'\b' + v + r'\b', '_' + v, l) for l in lines]
    out = [f'///|', f'test "{name}" {{']
    out += ['  ' + l for l in lines]
    out.append('}')
    return '\n'.join(out)

print('\n\n'.join(translate(n) for n in names))
