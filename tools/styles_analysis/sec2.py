import sys; from lib import *
kind=sys.argv[1] if len(sys.argv)>1 else 'bp'
c=collections.Counter(); parts=collections.Counter(); byday=collections.defaultdict(collections.Counter); acc=[]; accM=[0,0]
def argm(D,al): return max(al,key=lambda p:D.get(p,0))
for name,L in games('today',kind):
    end,after,hang,first=snaps(L)
    outs={(r['of_day'],r['who']):r for r in L if r['t']=='out'}
    lastrow={}
    for r in L:
        if r['t']=='mind': lastrow[(r['day'],r['who'])]=r
    for d in end:
        for w,r in end[d].items():
            al=[p for p in r['alive'] if p!=w]; P=r['posts']['today']; R=rank(P,al,w)
            if len(R)<2: continue
            c['n']+=1; A,B=R[0],R[1]; b=byday[d]; b['n']+=1
            phys=collections.Counter(); gift=collections.Counter(); tot={p:lo(r['base'][p]) for p in al}; I=collections.defaultdict(dict)
            seg={k:collections.Counter() for k in('own','reports','movement','other')}
            mixed=0
            for it in r['items']:
                n=it[:5]; lean=it[7]; 
                cat='mixed' if n[0] and n[1] else 'phys' if n[0] else 'gift' if n[1] else 'other'
                if cat=='mixed': mixed+=1
                s='own' if n[3] and not it[5] else 'movement' if it[5] else 'reports' if n[1] else 'other'
                for p,x in lean.items():
                    if p in tot:
                        tot[p]+=x; seg[s][p]+=x
                        if cat=='phys': phys[p]+=x
                        if cat=='gift': gift[p]+=x
            c['with a mixed item']+=mixed>0
            for p in al: tot[p]+=r['core'].get(p,0)+r['cases'].get(p,0)+r['rest'].get(p,0)
            # Q1
            hp=max([phys[p] for p in al]); hg=max([gift[p] for p in al])
            if hp>=.1 and hg>=.1:
                c['q1 n']+=1; df=argm(phys,al)!=argm(gift,al); c['q1 differ']+=df; b['q1n']+=1; b['q1']+=df
                pb={p:lo(r['base'][p])+phys[p] for p in al}; gb={p:lo(r['base'][p])+gift[p] for p in al}
                c['q1 differ, with where they start']+=argm(pb,al)!=argm(gb,al)
            else: c['q1 only physical']+=hp>=.1; c['q1 only gift']+=hg>=.1; c['q1 neither']+=hp<.1 and hg<.1
            # Q2
            q=argm(r['base'],al)==A; c['q2']+=q; b['q2']+=q; c['q2 chance']+=1/len(al)*1000
            if r['proved'].get(A) or P[A]>=.995: c['leader proven']+=1
            else:
                m=lo(P[A])-lo(P[B]); z=r['posts']['sZ']; mz=lo(z[A])-lo(z[B]); 
                c['q3 n']+=1; acc.append((m,mz)); c['q3 leader changes with all of it gone']+=rank(z,al,w)[0]!=A
                for M in('sMr','sMr:2x','sMr:i10','sMr:i20'):
                    if r['strength']>=.99 and r['style']!='': y=r['posts'][M]; parts['moved '+M]+=abs((lo(y[A])-lo(y[B]))-m); parts['of '+M]+=m
                T=tot[A]-tot[B]; parts['T']+=T; parts['base']+=lo(r['base'][A])-lo(r['base'][B])
                for s in seg: parts[s]+=seg[s][A]-seg[s][B]
                for s in('core','cases','rest'): parts[s]+=r[s].get(A,0)-r[s].get(B,0)
                big=max(['base','own','reports','movement','core','cases','other'],key=lambda s:(lo(r['base'][A])-lo(r['base'][B])) if s=='base' else r[s].get(A,0)-r[s].get(B,0) if s in('core','cases') else seg[s][A]-seg[s][B]); c['biggest part: '+big]+=1; c['parts n']+=1
    # Q4-6 on each person's last weighing of the day
    for (d,w),o in outs.items():
        r=lastrow.get((d,w))
        if not r or w not in r['alive']: continue
        al=[p for p in r['alive'] if p!=w]
        if len(al)<2: continue
        A,B=rank(o['today'],al,w)[:2]; c['out n']+=1
        c['control moved']+=rank(o['without']['all']['post'],al,w)[0]!=A
        for k,late in(('gift','sG'),('physical','sP')):
            t=rank(o['without'][k]['post'],al,w)[0]; l=rank(r['posts'][late],al,w)[0]
            c[k+' truly out: leader changes']+=t!=A; c[k+' turned to zero late: leader changes']+=l!=A; c[k+' the two agree on the leader']+=t==l; c[k+' only truly']+=t!=A and l==A; c[k+' only late']+=t==A and l!=A; byday[d][k]+=t!=A
        byday[d]['out']+=1
        ind={p:0 for p in al}; inter={p:r['core'].get(p,0)+r['cases'].get(p,0) for p in al}; mv={p:0 for p in al}
        for it in r['items']:
            for p,x in it[7].items():
                if p in ind:
                    if it[5]: mv[p]+=x
                    else: ind[p]+=x
        sp=sum(abs(o['pile'].get(p,0)) for p in al); sc=sum(abs(x) for x in mv.values())/sp if sp>.05 else 1
        for p in al: ap=sc*o['apart'].get(p,0); ind[p]+=ap; inter[p]+=mv[p]-ap
        if r['proved'].get(A): c['q6 proven']+=1; continue
        i=inter[A]-inter[B]; s=ind[A]-ind[B]; c['q6 n']+=1; c['q6 dominates']+=abs(i)>abs(s) and abs(i)>=.1; c['q6 dominates and for the leader']+=i>abs(s) and i>=.1; core=r['core'].get(A,0)-r['core'].get(B,0)+r['cases'].get(A,0)-r['cases'].get(B,0); c['q6 of it, core and cases alone dominate']+=abs(core)>abs(s) and abs(core)>=.1
        c['q6 leader differs without interaction']+=argm({p:lo(r['base'][p])+ind[p]+r['rest'].get(p,0) for p in al},al)!=argm({p:lo(r['base'][p])+ind[p]+inter[p]+r['rest'].get(p,0) for p in al},al)
        byday[d]['q6n']+=1; byday[d]['q6']+=abs(i)>abs(s) and abs(i)>=.1
for k,v in c.items(): print(k,v)
import statistics as st
sm=sum(m for m,_ in acc); print('margin total',round(sm,1),'left with all accessible gone',round(sum(z for _,z in acc),1),'accessible share',round(1-sum(z for _,z in acc)/sm,3),'median per person-day',round(st.median(max(0,min(1,1-z/m)) for m,z in acc if m>.02),2))
print({k:round(v,1) for k,v in parts.items()}); print('shares of the margin',{k:round(parts[k]/parts['T'],3) for k in('base','own','reports','movement','core','cases','other','rest')})
for d,b in sorted(byday.items()): print('D',d,dict(b))
