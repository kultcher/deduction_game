import sys; from lib import *
kind=sys.argv[1] if len(sys.argv)>1 else 'bp'
for arm in ARMS:
    G=games(arm,kind)
    if not G: continue
    c=collections.Counter(); share=collections.defaultdict(list); sure=collections.defaultdict(list); know=collections.defaultdict(list); known2=[]; later=[]; ov=collections.defaultdict(list); gap=collections.defaultdict(list); s70=collections.Counter(); knowA=collections.defaultdict(list); full=collections.defaultdict(list); per=[]
    for name,L in G:
        end,after,hang,first=snaps(L); days=max(r['day'] for r in L if r['t']=='ev' or r['t']=='mind'); win=[r['data'].get('winner') for r in L if r['t']=='ev' and r['type']=='game_over']
        c['games']+=1; c['days']+=days; c['good wins']+=win==['good']; gh=sum(1 for d in hang for t,e in hang[d] if not e); eh=sum(1 for d in hang for t,e in hang[d] if e); c['good hanged']+=gh; c['evil hanged']+=eh; c['none wrong']+=gh==0; c['no hangings at all']+=gh+eh==0
        vt=[r['data'] for r in L if r['t']=='ev' and r['type']=='vote_tally']; c['ballots']+=len(vt); c['unanimous']+=sum(v['count']>=len(v['order'])-1 for v in vt); c['close']+=sum(abs(v['count']-v['threshold'])<=1 for v in vt)
        settled=None
        for d in sorted(end):
            E=end[d]; 
            if len(E)<2: continue
            tops=[];k3=[]
            hit=[]
            for w,r in E.items():
                P=r['posts']['acts']; R=rank(P,r['alive'],w); ev=[e for e in r['evil'] if e in r['alive']]; k=len(ev)
                tops.append(R[0]); k3.append(set(R[:3])); hit.append(k>0 and set(R[:k])==set(ev)); 
                know[d].append(sum(e in R[:k] for e in ev)/k if k else 0)
                n=len(r['evil']); RA=sorted((p for p in P),key=lambda p:-P[p]); full[d].append(set(RA[:n])==set(r['evil']))
                sv=[p for p in R if P[p]>=.7]; sure[d].append(len(sv)); s70['n']+=len(sv); s70['evil']+=sum(p in ev for p in sv)
                nxt=[x for (dd,ww),x in first.items() if ww==w and dd==d+1]
                if nxt:
                    for p in sv:
                        if p in nxt[0]['alive']: s70['next']+=1; s70['last']+=nxt[0]['posts']['acts'].get(p,0)>=.7
                good=[P[p] for p in R if p not in ev]
                if ev and good: gap[d].append(min(P[e] for e in ev)-max(good))
            share[d].append(collections.Counter(tops).most_common(1)[0][1]/len(tops))
            prs=[len(a&b)/3 for i,a in enumerate(k3) for b in k3[i+1:]]; ov[d].append(sum(prs)/len(prs))
            c['whole-team person-days']+=sum(hit); c['person-days']+=len(hit)
            if settled is None and sum(hit)*2>len(hit): settled=d
        for d in after:
            for w,r in after[d].items():
                ev=[e for e in r['evil'] if e in r['alive']]
                if ev: R=rank(r['posts']['acts'],r['alive'],w); knowA[d].append(set(R[:len(ev)])==set(ev))
        later_h=[(t,e) for d in sorted(hang) if settled and d>=settled for t,e in hang[d]]
        E0=set(next(r for r in L if r['t']=='mind')['evil']); chg=any(r['t']=='mind' and set(r['evil'])!=E0 for r in L); scion=any(x['role']=='scion' for x in L[-1]['deal'].values())
        per.append((name,'days',days,'win',win,'hanged',[(d,t,'E' if e else 'G') for d in sorted(hang) for t,e in hang[d]],'known',settled,'left',days-settled if settled else None,'then',''.join('E' if e else 'G' for t,e in later_h),'sides changed' if chg else '','scion' if scion else ''))
        if settled: known2.append(days-settled); later+=later_h
    m=lambda D:' '.join('D%d %.2f(%d)'%(d,sum(v)/len(v),len(v)) for d,v in sorted(D.items()) if d<=6)
    print('=====',NAME[arm],dict(c)); print(' share top',m(share)); print(' top-3 overlap',m(ov)); print(' sure of (70%)',m(sure),dict(s70)); print(' gap evil-innocent',m(gap)); print(' living evil in top k, share',m(know)); print(' whole team incl. dead known',m(full)); print(' first refresh after a hanging, whole living team',m(knowA))
    print(' known by most in',len(known2),'games; days left',known2,'hangings from then: evil',sum(e for t,e in later),'good',sum(not e for t,e in later))
    for p in per: print('   ',*[x for x in p if x!=''])
