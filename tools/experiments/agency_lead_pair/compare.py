# compare.py BASE_RUN VAR_RUN [VAR_RUN...]: momentum and reach on paired seeds (bot cell)
import sys,json,gzip,ast,subprocess,os,statistics as st,collections
REPO=os.environ.get('REPO','.'); D=os.environ.get('RUNS','/tmp/agency_runs/')
os.makedirs(D,exist_ok=True)
def fetch(run):
    d=D+run+'/'
    if not os.path.exists(d+'sweep_merged.jsonl.gz'):
        os.makedirs(d,exist_ok=True)
        subprocess.run(['git','-C',REPO,'fetch','-q','origin','sweep-results/run-'+run],check=True)
        for f in ['sweep_merged.jsonl.gz','probe_agency_reply.jsonl.gz']:
            r=subprocess.run(['git','-C',REPO,'show','FETCH_HEAD:'+f],capture_output=True)
            if r.returncode==0: open(d+f,'wb').write(r.stdout)
    return d
def rows(p):
    for l in gzip.open(p,'rt'):
        try: yield json.loads(l)
        except: pass
def vd(v):
    if isinstance(v,str):
        try: v=ast.literal_eval(v)
        except: return None
    return v
def load(run):
    d=fetch(run)
    rec={r['seed']:r for r in rows(d+'sweep_merged.jsonl.gz') if r.get('mode','').startswith(MODE) and 'meetings_with_activity' in r and r.get('winner')}
    rep=[r for r in rows(d+'probe_agency_reply.jsonl.gz') if r.get('assessed')] if os.path.exists(d+'probe_agency_reply.jsonl.gz') else []
    return rec,rep
def momentum(rec,seeds):
    R=[rec[s] for s in seeds]; m=sum(r['meetings_with_activity'] for r in R) or 1; v=sum(r['votes'] for r in R) or 1
    return dict(games=len(R),good_wins=100*sum(r['winner']=='good' for r in R)/len(R),
        no_hang=100*sum(r['meetings_without_execution'] for r in R)/m, noms_per_meeting=sum(r['nominations'] for r in R)/m,
        unanimous=100*sum(r['votes_unanimous'] for r in R)/v, wrongful=sum(r['exec_good'] for r in R)/len(R), days=sum(r['days'] for r in R)/len(R))
def reach(rep,seeds):
    X=[]
    for r in rep:
        if r['seed'] not in seeds: continue
        vb,va=vd(r.get('vote_before')),vd(r.get('vote_after'))
        if not vb or not va or vb.get('margin') is None or va.get('margin') is None: continue
        sg=1 if r.get('kind') in ('evil','demon','suspicious') else -1
        X.append((vb['margin']*sg,va['margin']*sg))
    out={'listeners':len(X),'median_shift':round(st.median([b-a for a,b in X]),4) if X else None}
    for a,b in [(0,.05),(.05,.15),(.15,.25),(.25,.5)]:
        W=[x for x in X if a< -x[0]<=b]; out['carried_%g-%g'%(a,b)]='%d/%d'%(sum(x[1]>=0 for x in W),len(W))
    return out
MODE=os.environ.get('MODE','bot')
base=sys.argv[1]; B=load(base)
for var in sys.argv[2:]:
    V=load(var); seeds=sorted(set(B[0])&set(V[0]))
    print('=== %s vs base %s, paired seeds %d'%(var,base,len(seeds)))
    mb,mv=momentum(B[0],seeds),momentum(V[0],seeds)
    for k in mb: print('  %-17s base %7.2f  var %7.2f  diff %+6.2f'%(k,mb[k],mv[k],mv[k]-mb[k]))
    if not B[1]: continue
    print('  reach base',reach(B[1],set(seeds))); print('  reach var ',reach(V[1],set(seeds)))
