import re
def lit(tok, isdouble):
    t=tok.strip()
    if not isdouble:
        return str(int(t))
    m=re.fullmatch(r'([+-]?)(\d*)(\.?)(\d*)([eE][+-]?\d+)?',t)
    assert m, t
    sign,ip,dot,fp,ex=m.groups()
    if ip=='': ip='0'
    if dot=='' or fp=='':
        fp='0'
    return f"{sign}{ip}.{fp}"+(ex or '')
def extract(fname, arr, nint, ndbl):
    s=open('/tmp/erfa/src/'+fname).read()
    s=re.sub(r'/\*.*?\*/','',s,flags=re.S)
    i=s.index(arr+'[] = {')
    j=s.index('};',i)
    body=s[i+len(arr+'[] = {'):j]
    rows=re.findall(r'\{([^{}]*)\}',body)
    ints=[];dbls=[]
    for r in rows:
        toks=[x for x in r.replace('\n',' ').split(',') if x.strip()]
        assert len(toks)==nint+ndbl,(r,len(toks))
        ints.append([lit(x,False) for x in toks[:nint]])
        dbls.append([lit(x,True) for x in toks[nint:]])
    return ints,dbls
def emit(name, rows, ty, per_line_rows=1):
    out=[f"///|\nlet {name} : FixedArray[{ty}] = ["]
    for r in rows:
        out.append("  "+", ".join(r)+",")
    out.append("]\n")
    return "\n".join(out)
def write(path, header, parts):
    open(path,'w').write(header+"\n\n"+"\n".join(parts))
# nut00a
li,ld=extract('nut00a.c','xls',5,6)
pi,pd=extract('nut00a.c','xpl',17,0)
print('nut00a',len(li),len(pi))
write('/tmp/wt-g1/src/nut00a_table.mbt',
 f"// IAU 2000A nutation series used by nut00a, copied from ERFA nut00a.c.\n// Luni-solar: {len(li)} rows; nut00a_xls_n holds (nl,nlp,nf,nd,nom) and\n// nut00a_xls_c holds (sp,spt,cp,ce,cet,se) per row, stored flat.\n// Planetary: {len(pi)} rows of 17 ints (nl,nf,nd,nom,nme,nve,nea,nma,nju,nsa,nur,nne,npa,sp,cp,se,ce).",
 [emit('nut00a_xls_n',li,'Int'),emit('nut00a_xls_c',ld,'Double'),emit('nut00a_xpl',pi,'Int')])
li,ld=extract('nut00b.c','x',5,6)
print('nut00b',len(li))
write('/tmp/wt-g1/src/nut00b_table.mbt',
 f"// IAU 2000B luni-solar nutation series used by nut00b, copied from ERFA nut00b.c.\n// {len(li)} rows; nut00b_x_n holds (nl,nlp,nf,nd,nom) and nut00b_x_c holds\n// (ps,pst,pc,ec,ect,es) per row, stored flat.",
 [emit('nut00b_x_n',li,'Int'),emit('nut00b_x_c',ld,'Double')])
li,ld=extract('nut80.c','x',5,4)
print('nut80',len(li))
write('/tmp/wt-g1/src/nut80_table.mbt',
 f"// IAU 1980 nutation series used by nut80, copied from ERFA nut80.c.\n// {len(li)} rows; nut80_x_n holds (nl,nlp,nf,nd,nom) and nut80_x_c holds\n// (sp,spt,ce,cet) per row, stored flat.",
 [emit('nut80_x_n',li,'Int'),emit('nut80_x_c',ld,'Double')])
