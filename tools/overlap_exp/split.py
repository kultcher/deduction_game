import json,glob,collections
S='/tmp/claude-0/s/640190377821/scratchpad/ov/'
m=lambda v:sum(v)/max(1,len(v))
for name,pat in(('Michael','h*/probe/ov_*'),('bot','b*/probe/ov_*')):
    d=collections.defaultdict(list); n=c=noms=0; f_=[]; nominee=''; cases=collections.Counter()
    for f in sorted(glob.glob(S+pat)):
        cur={}
        for l in open(f):
            if not l.endswith('}\n'): continue
            r=json.loads(l); cmd=r['cmd'].split()
            for e in r['ev']:
                if e['type']=='nomination': noms+=1; nominee=e['target']
            t=r['target'] or (cmd[1] if cmd and cmd[0]=='nominate' and len(cmd)>2 else nominee if cmd and cmd[0]=='case' else '')
            if t and r['ch']: c+=1
            for w,x in r['ch'].items():
                if t and w in cur and t in x['after']['none']:
                    n+=1
                    a,b,q=[100*(x['after'][k][t]-cur[w][k][t]) for k in('none','once','full')]
                    e=100*(x['after']['once'][t]-x['after']['none'][t])
                    d['none'].append(a); d['once'].append(b); d['full'].append(q); d['end'].append((e,t in r['evil'])); d['endf'].append((100*(x['after']['full'][t]-x['after']['none'][t]),t in r['evil']))
                    if b<=-1 or a<=-1 or abs(e)>=4 or abs(d['endf'][-1][0])>=1: f_.append((r['seed'],r['day'],r['cmd'],w,t,'evil' if t in r['evil'] else 'good',r['badge'],'today %.1f once %.1f full %.1f'%(a,b,q),'ends %.0f / %.0f / %.0f'%tuple(100*x['after'][k][t] for k in('none','once','full'))))
                cur[w]=x['after']
    print(name,'reactions',n,'cases',c,'nominations',noms,'rise today %.2f once %.2f full %.2f'%(m(d['none']),m(d['once']),m(d['full'])))
    for g in(True,False):
        v=[e for e,k in d['end'] if k==g]; u=[e for e,k in d['endf'] if k==g]
        print('  ','evil' if g else 'good','n',len(v),'once: avg %.2f softer 1+: %d harder 1+: %d'%(m(v),sum(x<=-1 for x in v),sum(x>=1 for x in v)),'full: avg %.2f changed 1+: %d'%(m(u),sum(abs(x)>=1 for x in u)))
    [print('   ',*x) for x in f_]
