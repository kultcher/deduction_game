import sys,re
d=sys.argv[1]+'/'
p=d+'workshop/connections.gd'; s=open(p).read()
a='	Profiler.count("connections_judgements", int(run.judgements))\n	Profiler.count("connections_kept", int(cache_stats.hits) - kept_before)\n	Profiler.close(span)\n	return {"prior": '
assert s.count(a)==1,s.count(a)
s=s.replace(a,'''	var rethink: Dictionary = {}
	if Rethink.on and core_state.has("day"):
		rethink = Rethink.step(run, by_id, item_list, values, own, told, [held_back, passed_over], lift, core_state, ids, settled)
'''+a.replace('return {"prior": ','return {"rethink": rethink, "prior": '))
i=s.index('const '); s=s[:i]+'const Rethink = preload("res://workshop/exp_rethink.gd")\n'+s[i:]
open(p,'w').write(s)
p=d+'game/workshop_ownership.gd'; s=open(p).read()
a='''			committed_inputs[0].listener.connections.core = state.connections.core.duplicate(true)
'''
assert s.count(a)==1
s=s.replace(a,a+'''			if not n.is_shadow and not n.is_evil() and not cache_hit and not proposal.connections.get("rethink", {}).is_empty():
				load("res://workshop/exp_rethink.gd").commit(n.id, proposal.connections)
''')
open(p,'w').write(s)
import shutil; shutil.copy(sys.argv[2]+'/exp_rethink.gd',d+'workshop/exp_rethink.gd'); shutil.copy(sys.argv[2]+'/_probe_rethink.gd',d+'tools/_probe_rethink.gd')
