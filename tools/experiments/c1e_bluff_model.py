# Exact model: 10 NPCs, 3 evil, the listener good (knows it). The Dowser D claims; a group of k
# from the other 8 is read "none". Worlds: every choice of 3 evil among the 9 others (D + 8).
from itertools import combinations
E=0.01; PAD=0.75
def run(k, mode):
    people=['D']+['p%d'%i for i in range(8)]
    group=['p%d'%i for i in range(k)]
    worlds=list(combinations(people,3))
    # q today: the share of worlds where D could read healthily (D good) in which "none" is true.
    good=[w for w in worlds if 'D' not in w]
    q=sum(1 for w in good if not set(w)&set(group))/len(good)
    def lik(w):
        truth=len(set(w)&set(group))
        if 'D' not in w:
            return (1-E)*(truth==0)+E*q
        if mode=='today':
            return q
        # evil's bluff policy (sim/roles/dowser.gd), no scapegoat in the group, no hot ally
        if k==2: return 1.0
        if k==3: return 1.0 if truth<2 else 0.0
        return (1-PAD) if truth==0 else 0.0
    def stats(weights):
        tot=sum(weights)
        pd=sum(wt for w,wt in zip(worlds,weights) if 'D' in w)/tot
        mem=sum(wt*len(set(w)&set(group)) for w,wt in zip(worlds,weights))/tot/k
        return pd,mem
    before=stats([1.0]*len(worlds))
    after=stats([lik(w) for w in worlds])
    return before,after
for k in [2,3,5]:
    for mode in ['today','bluff']:
        (pd0,m0),(pd1,m1)=run(k,mode)
        print("size %d %-5s: Dowser evil %.2f -> %.2f; each member evil %.2f -> %.2f"%(k,mode,pd0,pd1,m0,m1))
