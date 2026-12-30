import sys; from lib import *
MO=['sMr','sMr:2x','sMr:i10','sMr:i20']; kind=sys.argv[1] if len(sys.argv)>1 else 'bp'
c=collections.Counter(); chg={}; byd=collections.defaultdict(collections.Counter); bys=collections.defaultdict(collections.Counter); ex=collections.Counter()
n=0; land=collections.defaultdict(list); low=[]; votes=collections.Counter(); vm=[]
def g(st): return ([x for x in 'SEK' if x in st] or ['-'])[0]+('B' if 'B' in st else '')
CC={}
for f in glob.glob(S+'today/b*/probe/styles_cases_*.jsonl'):
    for l in open(f): r=json.loads(l); CC[(r['seed'],r['seq'])]=r
for name,L in games('today',kind):
    end,after,hang,first=snaps(L)
    for d in end:
        for w,r in end[d].items():
            n+=1; t=rank(r['posts']['today'],r['alive'],w)[0]; new={m:rank(r['posts'][m],r['alive'],w)[0] for m in MO}; ch={m for m in MO if new[m]!=t}
            byd[d]['n']+=1; bys[g(r['style'])]['n']+=1
            for m in ch: c[m]+=1; byd[d][m]+=1; bys[g(r['style'])][m]+=1
            if ch: c['any']+=1; c['pattern '+' '.join(sorted(m[4:] or '1.5' for m in ch))]+=1; c['same new suspect' if len({new[m] for m in ch})==1 else 'different new suspects']+=1
            for a,b in (('sMr:x','sMr'),('sMr:i10x','sMr:i10')):
                A,B=(rank(r['posts'][x],r['alive'],w)[0] for x in(a,b)); mv=max(abs(r['posts'][a][p]-r['posts'][b][p]) for p in r['posts'][a])
                if 'E' in r['style'] and r['strength']>0:
                    ex[b+' n']+=1; ex[b+' leader changes']+=A!=B; ex[b+' someone moves 5 points']+=mv>=.05
    last={}
    # Only where each command leaves them: a case is taken out and put back within its own command.
    fin={}
    for r in L:
        if r['t']=='mind': fin[(r['who'],r['seq'])]=r
    for r in L:
        if r['t']!='mind' or fin[(r['who'],r['seq'])] is not r: continue
        k=r['who']; key=(r['seed'],r['seq'])
        if k in last and r['cmd'].startswith('present') and key in CC and last[k]['seq']<=r['seq'] and not (last[k]['seq']==r['seq']):
            cs=CC[key]; T=cs['target']; a=last[k]['posts'];b=r['posts']
            if T in b['today'] and T in a['today'] and T!=k:
                ks={('physical' if x['kind'] in('sighting','alibi','coverage','refusal','own_face','trace','location','evening','watch_log') or x['kind']=='report' and x['role'] in NIGHT_ROLES else 'gift' if x['kind'] in('report','claim','secret_claim','town_hall') else 'other') for x in cs['cited']}-{'other'}
                kk='mixed' if len(ks)>1 else (list(ks) or ['other'])[0]
                if 1:
                    v=[lo(b[m][T])-lo(a[m][T]) for m in['today']+MO]; pp=[b[m][T]-a[m][T] for m in['today']+MO]
                    for q in(('all',),('style',g(r['style'])),('clue',kk),('day',r['day']),('style+clue',g(r['style'])[0],kk)): land[q].append((v,pp))
                    for i,m in enumerate(['today']+MO):
                        if pp[i]<=-.02: low.append((round(pp[i],2),name,r['day'],k,g(r['style']),T,T in r['evil'],m,a[m][T],b[m][T],kk,'today %.2f to %.2f'%(a['today'][T],b['today'][T])))
        last[k]=r
    cur={}
    for r in L:
        if r['t']=='mind': cur[r['who']]=r['posts']
        if r['t']=='ev' and r['type']=='vote_tally':
            v=r['data']; T=v['nominee']; votes['ballots']+=1
            for m in MO:
                delta=0;fl=[]
                for w,x in v.get('voter_parts',{}).items():
                    if w in r['evil'] or w not in cur or T not in cur[w]['today'] or x.get('margin') is None: continue
                    if m==MO[0]: votes['good votes']+=1
                    y=x['margin']+.87*(cur[w][m][T]-cur[w]['today'][T])
                    if (y>=0)!=(x['margin']>=0): votes['flipped '+m]+=1; delta+=1 if y>=0 else -1; fl.append((w,round(cur[w]['today'][T],2),round(cur[w][m][T],2),'yes' if y>=0 else 'no'))
                p0=v['count']>=v['threshold']; p1=v['count']+delta>=v['threshold']
                votes['passes changed '+m]+=p0!=p1
                if p0!=p1: vm.append((name,r['day'],T,'evil' if T in r['evil'] else 'good',m,'count',v['count'],'->',v['count']+delta,'needs',v['threshold'],fl))
print('person-days',n,dict(c)); 
for d,b in sorted(byd.items()): print(' day',d,dict(b))
for d,b in sorted(bys.items()): print(' style',d,dict(b))
print('exemption',dict(ex))
for q,v in sorted(land.items(),key=str): print(' land',q,len(v),'log-odds',[round(sum(x[0][i] for x in v)/len(v),2) for i in range(5)],'points',[round(100*sum(x[1][i] for x in v)/len(v)) for i in range(5)])
cl=collections.Counter((x[7]) for x in low); print('lowered the accused',dict(cl)); [print('  ',*x) for x in sorted(low)[:14]]
print(dict(votes)); [print('  ',*x) for x in vm]
