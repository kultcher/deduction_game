import json,glob,math,collections,os
S='/tmp/claude-0/s/640190377821/scratchpad/sf/'
ARMS=['today','sMr','2x','i10','i20']; NAME={'today':'Today','sMr':'1.5x','2x':'2x','i10':'10%','i20':'20%'}
lo=lambda x: math.log(min(max(x,.0005),.9995)/(1-min(max(x,.0005),.9995)))
NIGHT_ROLES={"lamplighter","nightwatch","warden","confessor"}
def games(arm,kind='bp'):
    out=[]
    for f in sorted(glob.glob(S+arm+'/[%s]*/probe/styles_full_*.jsonl'%kind)):
        T=open(f).read().splitlines()
        if not T or not T[-1].endswith('}') or '"t":"end"' not in T[-1]: continue
        L=[json.loads(x) for x in T]
        if L and L[-1]['t']=='end': out.append((f.split('/')[-3],L))
    return out
def snaps(L):
    """per day: end-of-meeting rows (before a hanging, else the day's last), first rows after it, hangings"""
    end={};after={};hang={};cur={};hung=set();evil={};alive={};first={};order=[]
    for r in L:
        d=r['day']
        if r['t']=='ev':
            if r['type']=='execution': hang.setdefault(d,[]).append((r['target'],r['data'].get('align')=='evil')); hung.add(d); evil[d]=r['evil']; 
            alive_now=r['alive']
        if r['t']=='mind':
            if d in hung or any(h<d for h in hung):
                h=max(h for h in hung if h<=d)
                after.setdefault(h,{}).setdefault(r['who'],r)
            first.setdefault((d,r['who']),r)
            if d>=1 and d not in hung and r['phase']<=2: end.setdefault(d,{})[r['who']]=r
    # only those still alive when the meeting ends
    for d in end:
        last=max(end[d].values(),key=lambda r:r['seq']); al=set(last['alive'])
        end[d]={w:r for w,r in end[d].items() if w in al}
    return end,after,hang,first
def rank(post,alive,me): return sorted((p for p in post if p in alive and p!=me),key=lambda p:-post[p])
def pct(a,b): return '%d of %d (%.0f%%)'%(a,b,100*a/b) if b else 'none'
