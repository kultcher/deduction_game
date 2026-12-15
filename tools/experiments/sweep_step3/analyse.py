import json,gzip,ast,collections,statistics as st,math,sys
D='/tmp/claude-0/-home-user-deduction-game/2b34847a-233a-51d1-a4a1-9ec6551d70aa/scratchpad/sweep/'
def rows(f):
    for l in gzip.open(D+f,'rt'):
        try: yield json.loads(l)
        except: pass
def vd(v):
    if isinstance(v,str):
        try: v=ast.literal_eval(v)
        except: return None
    return v
# ---------- A: reach (bot cell, assessed listeners, accusations)
R=[]
for r in rows('probe_agency_reply.jsonl.gz'):
    if r.get('cell')!='10_bot_1' or not r.get('assessed'): continue
    vb,va=vd(r.get('vote_before')),vd(r.get('vote_after'))
    if not vb or not va or vb.get('margin') is None or va.get('margin') is None: continue
    sign=1 if r.get('kind') in ('evil','demon','suspicious') else -1
    R.append(dict(key=(r['cell'],r['seed'],r['seq'],r['listener']),kind=r['kind'],m0=vb['margin']*sign,m1=va['margin']*sign,
                  s0=r['susp_before'],s1=r['susp_after'],spoken=r.get('spoken'),scoped=r.get('scoped_stance')))
print("A. reach: listener rows",len(R),collections.Counter(x['kind'] for x in R))
d=[x['m1']-x['m0'] for x in R]; q=st.quantiles(d,n=10)
print(" shift: median %.3f, deciles %s, max %.3f"%(st.median(d),[round(v,3) for v in q],max(d)))
print(" share moving <0.005: %.0f%%, 0.005-0.02: %.0f%%, 0.02-0.05: %.0f%%, 0.05-0.10: %.0f%%, >=0.10: %.0f%%"%tuple(100*sum(a<=v<b for v in map(abs,d))/len(d) for a,b in [(0,.005),(.005,.02),(.02,.05),(.05,.10),(.10,9)]))
print(" away moves <-0.02: %d"%sum(v<-0.02 for v in d))
for a,b in [(0,.05),(.05,.15),(.15,.25),(.25,.5),(.5,9)]:
    W=[x for x in R if a< -x['m0']<=b]
    c=sum(x['m1']>=0 for x in W)
    print(f" start {a:.2f}-{b:.2f} below line: {len(W)} listeners, carried {c} ({100*c/max(1,len(W)):.0f}%)")
fl=[ -x['m0'] for x in R if x['m0']<0<=x['m1']]
print(" flips %d; reach (furthest carried) %.3f; 90th pct of carried distance %.3f"%(len(fl),max(fl),st.quantiles(fl,n=10)[-1] if len(fl)>9 else 0))
mv=[(x['s1']-x['s0'],x['m1']-x['m0']) for x in R if abs(x['s1']-x['s0'])>=0.005]
print(" margin per belief move (median) %.2f over %d"%(st.median(b/a for a,b in mv),len(mv)))
# ---------- B: non-movers, joined to presentation rows
P={}
for r in rows('probe_agency_presentation.jsonl.gz'):
    if r.get('event')!='present' and 'reject_reason' not in r: continue
    P[(r['cell'],r['seed'],r['seq'],r['listener'])]=r
J=[(x,P.get(x['key'])) for x in R]
print("B. joined",sum(1 for x,p in J if p),"of",len(J))
def cls(x):
    s=x['m1']-x['m0']
    return 'moved>=0.05' if s>=0.05 else ('small 0.02-0.05' if s>=0.02 else 'barely <0.02')
T=collections.defaultdict(collections.Counter)
for x,p in J:
    if not p: continue
    rr=p.get('reject_reason') or ('(not reject: %s)'%p.get('stance'))
    T[cls(x)][rr]+=1
    T[cls(x)+' joined_before=%s'%p.get('joined_before')]['n']+=1
    held=[c.get('held_before') for c in p.get('cards',[])]
    if held: T[cls(x)+' all cards held']['%s'%all(held)]+=1
for k in sorted(T): print(" ",k,dict(T[k]))
# within-reach misses
W=[(x,p) for x,p in J if p and -0.25<=x['m0']<0 and x['m1']<0]
c=collections.Counter(); 
for x,p in W:
    bm=abs(x['s1']-x['s0'])>=0.02
    c[('belief moved' if bm else 'belief <2pt', p.get('reject_reason') or p.get('stance'))]+=1
print(" misses within 0.25:",len(W),dict(c))
