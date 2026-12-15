import sys,json,gzip,ast,collections
D='runs/'
def vd(v):
    if isinstance(v,str):
        try: v=ast.literal_eval(v)
        except: return None
    return v
for run in sys.argv[1:]:
    X=[]
    for l in gzip.open(D+run+'/probe_agency_reply.jsonl.gz','rt'):
        try: r=json.loads(l)
        except: continue
        if not r.get('assessed'): continue
        vb,va=vd(r.get('vote_before')),vd(r.get('vote_after'))
        if not vb or not va or vb.get('margin') is None or va.get('margin') is None: continue
        sg=1 if r.get('kind') in ('evil','demon','suspicious') else -1
        X.append((vb['margin']*sg,va['margin']*sg))
    bins=[(-1,-.25),(-.25,-.15),(-.15,-.05),(-.05,0),(0,.05),(.05,1)]
    c=collections.Counter()
    for b,a in X:
        for lo,hi in bins:
            if lo<b<=hi: c[(lo,hi)]+=1
    print(run,len(X),' '.join('%s..%s:%d(%.0f%%)'%(lo,hi,c[(lo,hi)],100*c[(lo,hi)]/len(X)) for lo,hi in bins))
