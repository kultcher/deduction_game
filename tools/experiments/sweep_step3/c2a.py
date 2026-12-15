import json,gzip,math,collections
D='/tmp/claude-0/-home-user-deduction-game/2b34847a-233a-51d1-a4a1-9ec6551d70aa/scratchpad/sweep/'
evil={}
for l in gzip.open(D+'sweep_merged.jsonl.gz','rt'):
    r=json.loads(l)
    if 'people' in r: evil.setdefault(r['seed'],{p['id'] for p in r['people'] if p.get('evil_at_start')})
lg=lambda p: math.log(max(p,1e-9)/max(1-p,1e-9)); sg=lambda x:1/(1+math.exp(-x))
S=collections.defaultdict(lambda: collections.Counter()); A=collections.defaultdict(float)
for l in gzip.open(D+'probe_agency_judge.jsonl.gz','rt'):
    try: r=json.loads(l)
    except: continue
    if r.get('event')!='refresh': continue
    cell=r['cell']; ev=evil.get(r['seed'],set())
    ppl={k:v for k,v in r['people'].items() if not v.get('settled') and not v.get('proved') and 0<v['posterior']<1}
    if len(ppl)<3: continue
    base={k:v['posterior'] for k,v in ppl.items()}
    for frac in (0.5,1.0):
        un={k:sg(lg(v['posterior'])-frac*v['l2_unnamed']) for k,v in ppl.items()}
        tgt=sum(base.values()); lo,hi=-10,10
        for _ in range(50):
            m=(lo+hi)/2; s=sum(sg(lg(p)+m) for p in un.values())
            lo,hi=(m,hi) if s<tgt else (lo,m)
        rd={k:sg(lg(p)+lo) for k,p in un.items()}
        top0=max(base,key=base.get)
        for name,new in (('unassigned',un),('redistributed',rd)):
            key=(cell,frac,name); c=S[key]; c['rows']+=1
            top1=max(new,key=new.get); c['top_changed']+=top1!=top0
            c['top_evil_before']+=top0 in ev; c['top_evil_after']+=top1 in ev
            for k in base:
                d=new[k]-base[k]
                if k in ev: A[key+('evil',)]+=d; c['n_evil']+=1
                else: A[key+('good',)]+=d; c['n_good']+=1
            A[key+('deficit',)]+=tgt-sum(new.values())
for key in sorted(S):
    c=S[key]; n=c['rows']
    print(key, "rows %d; top suspect changes %.1f%%; top suspect evil %.1f%% -> %.1f%%; mean change evil %+.3f good %+.3f; sum deficit %.2f"%(
        n,100*c['top_changed']/n,100*c['top_evil_before']/n,100*c['top_evil_after']/n,A[key+('evil',)]/max(1,c['n_evil']),A[key+('good',)]/max(1,c['n_good']),A[key+('deficit',)]/n))
