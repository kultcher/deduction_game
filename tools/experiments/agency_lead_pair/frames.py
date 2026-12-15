import gzip,json,ast,collections,sys
def load(run,mode):
    out={}
    for l in gzip.open('runs/%s/sweep_merged.jsonl.gz'%run,'rt'):
        try: r=json.loads(l)
        except: continue
        if not r.get('mode','').startswith(mode) or not r.get('winner'): continue
        w=r.get('watch'); w=ast.literal_eval(w) if isinstance(w,str) else (w or {})
        out[r['seed']]=w.get('wrongful_by_frame',{})
    return out
mode=sys.argv[1]; base=sys.argv[2]; B=load(base,mode)
for v in sys.argv[3:]:
    V=load(v,mode); S=sorted(set(B)&set(V)); n=len(S)
    def tot(D):
        c=collections.Counter()
        for s in S: c.update(D[s])
        return ' '.join('%s %.2f'%(k,c[k]/n) for k in ['demon','minion','both','unframed'])
    print('%s %s n=%d | base: %s | var: %s'%(mode,v,n,tot(B),tot(V)))
