import json,glob,collections,math,sys
S='/tmp/claude-0/s/640190377821/scratchpad/rt/'
A=['today','R','P']; C={a:collections.Counter() for a in A}; ex={a:[] for a in A}; fired=collections.Counter(); op=collections.Counter(); K={a:collections.defaultdict(lambda:[0,0]) for a in A}; land={a:[] for a in A}; games=0; left={a:[] for a in A}; top=collections.Counter(); reuse={a:[] for a in A}; lies=[]; votes=collections.Counter(); vl=[]; rows=collections.Counter()
lo=lambda x: math.log(min(max(x,.001),.999)/(1-min(max(x,.001),.999)))
for f in sorted(glob.glob(S+sys.argv[1])):
    L=[json.loads(l) for l in open(f) if l.endswith('}\n')]; games+=1; prev={}; dead=set(); closed=set(); latest={}; bef={a:{} for a in A}; days=0
    fin={}; acc={}
    for i,r in enumerate(L):
        if r['t']=='mind': fin[(r['who'],r['seq'])]=i
    hangs=[]
    for i,r in enumerate(L):
        days=max(days,r['day'])
        if r['t']=='ev':
            if r['type'] in('execution','martyr','no_execution'):
                who=r['target'] if r['type']=='execution' else r['actor'] if r['type']=='martyr' else None
                if who: hangs.append((r['day'],who,who in r['evil'] if r['type']=='martyr' else r['data'].get('align')=='evil'))
                al=set(r['alive'])|({who} if who else set())
                bef['today'][r['day']]={w:(x,al) for w,x in latest.items() if w in al}
            if r['type']=='vote_tally':
                v=r['data'];t=v['nominee'];votes['ballots']+=1; add=collections.Counter()
                for w,x in v.get('voter_parts',{}).items():
                    if w in latest and x.get('margin') is not None and w not in r['evil'] and t in latest[w]['today']:
                        votes['good votes']+=1
                        for a in('R','P'):
                            y=x['margin']+.87*(latest[w][a][t]-latest[w]['today'][t])
                            if (y>=0)!=(x['margin']>=0): votes['flip '+a]+=1; add[a]+=1 if y>=0 else -1
                for a in('R','P'):
                    if (v['count']>=v['threshold'])!=(v['count']+add[a]>=v['threshold']): votes['outcome '+a]+=1; vl.append((f[-12:-6],r['day'],a,t,'evil' if t in r['evil'] else 'good',v['count'],v['count']+add[a],v['threshold']))
            continue
        if r['t']!='mind': continue
        rows[r['row']]+=1; latest[r['who']]=r
        for k,n in r['fired'].items(): fired[k]+=n
        op['minds']+=1; op['new']+=r['new']; op['reopened']+=r['reopened']; op['kept']+=r['kept']; op['core reopened']+=r['core_open']; op['minds with a prompt']+=bool(r['fired'])
        b=acc.setdefault(r['who'],[set(),0]); b[0]|=set(p for _,N in r['touched']+r['new_about'] for p in N); b[1]+=r['new']+len(r['touched'])
        if fin[(r['who'],r['seq'])]!=i: continue
        got=acc.pop(r['who'])
        o=prev.get(r['who'])
        for a in A: top['differs '+a]+=max(r[a],key=r[a].get)!=max(r['today'],key=r['today'].get)
        top['n']+=1
        if o:
            about=got[0]; news=set(o['alive'])!=set(r['alive'])
            night='overnight' if r['day']!=o['day'] else 'same day'
            for a in A:
                for p in r[a]:
                    if p not in r['alive'] or p not in o[a]: continue
                    d=r[a][p]-o[a][p]
                    if d>=.08:
                        why='about them' if p in about or p in r['proved'] else 'a death only' if news and not got[1] else 'other news' if got[1] or news else 'NOTHING NEW'
                        C[a][(why,night)]+=1; C[a][why+' points']+=round(100*d)
                        if why!='about them': ex[a].append((round(d,2),f[-12:-6],o['day'],r['day'],r['cmd'][:22],r['who'],p,why,'evil' if p in r['evil'] else 'good',{b:(o[b][p],r[b][p]) for b in A}))
            if r['cmd'].startswith(('present','case ','show','convince','argue')) or '#' in r['cmd']:
                for p in set(q for k,N in r['touched'] if k=='case' for q in N):
                    pass
                T=max((q for q in r['today'] if q in o['today'] and q in r['alive']),key=lambda q:r['today'][q]-o['today'][q])
                if r['today'][T]-o['today'][T]>=.02:
                    for a in A: land[a].append((r[a][T]-o[a][T],r[a][T],f[-12:-6],r['day'],r['cmd'][:20],r['who'],T))
        prev[r['who']]=r
    for a in A:
        when=None
        for d in sorted(bef['today']):
            g=[]
            for w,(x,al) in bef['today'][d].items():
                P=x[a];e=[P[p] for p in P if p in al and p in x['evil']];g2=[P[p] for p in P if p in al and p not in x['evil'] and p!=w]
                if g2: g.append(bool(e) and min(e)>max(g2))
            K[a][d][0]+=sum(g);K[a][d][1]+=len(g)
            if when is None and g and sum(g)*2>len(g): when=d
        left[a].append(None if when is None else days-when)
print('games',games,'rows',dict(rows))
for a in A: print(a,'rises of 8+ points:',{str(k):v for k,v in sorted(C[a].items(),key=str)})
print('prompts',dict(fired)); print(dict(op)); print(dict(top))
for a in A: print(a,'knows the team',{d:'%d/%d'%tuple(v) for d,v in sorted(K[a].items())},'days left',left[a])
print('reactions to cases',len(land['today']),{a:'rise %.1f to %.0f%%'%(100*sum(x[0] for x in land[a])/max(1,len(land[a])),100*sum(x[1] for x in land[a])/max(1,len(land[a]))) for a in A})
for x,y,z in list(zip(*[land[a] for a in A]))[:40]: print('   ',x[2:],*['%.2f->%.2f'%(q[1]-q[0],q[1]) for q in(x,y,z)])
print(dict(votes)); [print('  ',*x) for x in vl]
for a in A: print('--',a); [print('  ',*x) for x in sorted(ex[a],key=lambda x:-x[0])[:9]]

g=collections.defaultdict(list)
for f in sorted(glob.glob(S+sys.argv[1])):
    last={}
    for l in open(f):
        if not l.endswith('}\n'): continue
        r=json.loads(l)
        if r['t']=='mind': last[(r['day'],r['who'])]=r
    for r in last.values():
        for a in A:
            for p in r[a]:
                if p in r['alive']: g[(a,'evil' if p in r['evil'] else 'innocent')].append(r[a][p])
print({k:round(100*sum(v)/len(v),1) for k,v in g.items()})
