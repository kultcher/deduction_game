import json,glob,collections,sys
S='/tmp/claude-0/s/640190377821/scratchpad/ov/'
M=['none','full','teller','best','even','literal','once','once_full']
acts={}; reac=collections.defaultdict(list); T=collections.Counter(); fl=collections.defaultdict(list); hang=[]; badge=[]; cost=[]
for f in sorted(glob.glob(S+(sys.argv[1] if len(sys.argv)>1 else 'b*/probe/ov_*'))):
    cur={}; T['games']+=1; c={}
    for l in open(f):
        if not l.endswith('}\n'): continue
        r=json.loads(l); c=r['cost']
        for w,x in r['ch'].items():
            T['minds']+=1; prev=cur.get(w); T['minds with an accusing case counting less']+=bool(x['cases'])
            for e in x['cases']:
                for t,o in e['o'].items():
                    k=(r['seed'],e['key'],t,w)
                    if k not in acts or r['day']==e['day']: acts[k]=(r['day'],e,o,'evil' if t in r['evil'] else 'good')
            t=r['target']
            if t and prev and t in x['after']['none']:
                reac['all'].append({'k':(r['seed'],r['day'],r['cmd'],w,t,'evil' if t in r['evil'] else 'good'),'badge':r['badge'],**{m:(prev[m][t],x['after'][m][t]) for m in M}})
            cur[w]=x['after']
        for e in r['ev']:
            if e['type']=='vote_tally':
                v=e['data'];t=v['nominee'];T['ballots']+=1; add=collections.Counter()
                for w,p in v.get('voter_parts',{}).items():
                    if w in cur and t in cur[w]['none'] and p.get('margin') is not None and w not in r['evil']:
                        T['good votes']+=1
                        for m in M[1:]:
                            y=p['margin']+.87*(cur[w][m][t]-cur[w]['none'][t])
                            if abs(cur[w][m][t]-cur[w]['none'][t])>.005: T['votes moved '+m]+=1
                            if (y>=0)!=(p['margin']>=0): add[m]+=1 if y>=0 else -1; fl[m].append((r['seed'],r['day'],w,t,'evil' if t in r['evil'] else 'good',round(p['margin'],3),round(y,3)))
                for m in M[1:]:
                    if (v['count']>=v['threshold'])!=(v['count']+add[m]>=v['threshold']): hang.append((m,r['seed'],r['day'],t,'evil' if t in r['evil'] else 'good',v['count'],add[m],v['threshold']))
    for k,v in c.items(): T['cost '+k]+=v
print(dict(T))
R=reac['all']
for m in M:
    d=[(100*(x[m][1]-x[m][0]),x) for x in R]
    if d: print('%-8s'%m,'n',len(d),'avg %.2f'%(sum(a for a,_ in d)/len(d)),'falls 1+:',sum(a<=-1 for a,_ in d),'3+:',sum(a<=-3 for a,_ in d),'| changed vs today by .5+:',[(g,len(q),round(sum(q)/len(q),1)) for g in('evil','good') for q in [[100*(x[m][1]-x['none'][1]) for x in R if x['k'][5]==g and abs(x[m][1]-x['none'][1])>=.005]] if q])
print('falls today'); [print('  ',x['k'],x['badge'],{m:'%.0f'%(100*x[m][1]) for m in M},'from %.0f'%(100*x['none'][0])) for x in sorted(R,key=lambda x:x['none'][1]-x['none'][0]) if x['none'][1]-x['none'][0]<=-.01]
for m in fl: print('votes',m,len(fl[m]),fl[m][:12])
print('ballots',hang)
print('acting (case,target,listener):',len(acts)); 
for m in('full','teller','best'): 
    q=[(a[3],a[2][m]*a[1]['weight']) for a in acts.values() if a[2][m]>1e-4]; print(m,'acts on',len(q),'cases',len({k[:3] for k,a in acts.items() if a[2][m]>1e-4}),collections.Counter(g for g,_ in q),'mean push %.2f max %.2f'%((sum(x for _,x in q)/len(q),max(x for _,x in q)) if q else (0,0)))
if '-v' in sys.argv:
    seen=collections.Counter()
    for k,(d,e,o,g) in sorted(acts.items(),key=lambda z:-z[1][2]['literal']*z[1][1]['weight']):
        if seen[k[:3]]>=1: continue
        seen[k[:3]]+=1
        print(k,g,'day',d,'w %.2f'%e['weight'],'merged' if e['merged'] else '','added %.2f full %.2f teller %.2f best %.2f'%(o['added'],o['full'],o['teller'],o['best']),'all %.2f'%o['all'],'helps',o['helps'])
        for p,q in o['parts'].items(): print('      ',p,'alone %.2f gives %.2f'%(q['alone'],q.get('gives',0)),'CH' if q.get('challenged') else '',[i[:110] for i in q['ids'][:4]],len(q['ids']))
