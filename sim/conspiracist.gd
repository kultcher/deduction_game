## What a Conspiracist says of the plots they see (workshop/plots.gd). EXPERIMENT: nobody is one in the real game.
## Every line here is a placeholder. Michael approves the wording.
extends RefCounted

const WHY := "two people tell one story against %s, and I don't like how neat that is"


static func _mind(n):
	return n.shadow if n.is_evil() and n.shadow != null else n


## The plots `n` sees now: {accused: {"day", "tellers", "over"}}.
static func plots(n, over: bool = false) -> Dictionary:
	if not n.plotter:
		return {}
	var all: Dictionary = _mind(n).workshop_state.get("connections", {}).get("plots", {})
	var out: Dictionary = {}
	for t in all:
		if (str(all[t].get("over", "")) != "") == over:
			out[t] = all[t]
	return out


static func _names(w, ids: Array) -> String:
	var names: Array = ids.map(func(id): return w.by_id[id].name)
	return names[0] if names.size() == 1 else ", ".join(PackedStringArray(names.slice(0, -1))) + " and " + names[-1]


## Their reason for suspecting `t_id` when it's the plot, for MindNomination.case_against: {} when it isn't.
static func reason(w, n, t_id: String) -> Dictionary:
	var of: Array = plots(n).keys().filter(func(t): return plots(n)[t].tellers.has(t_id) and w.by_id[t].alive)
	if of.is_empty():
		return {}
	of.sort_custom(func(a, b): return float(plots(n)[a].tellers[t_id].up) > float(plots(n)[b].tellers[t_id].up))
	return {"eid": "plot:%s:%s" % [of[0], t_id], "why": WHY % w.by_id[of[0]].name, "kind": "public", "strength": 0.6, "contrib": 1.0, "entry": {}, "channel": "plot", "cards": []}


## Why they don't suspect `t_id` more, when that's the plot. "" otherwise.
static func easing(w, n, t_id: String) -> String:
	var p: Dictionary = plots(n).get(t_id, {})
	return "" if p.is_empty() else "%s have one story between them about %s, and it's too neat for me" % [_names(w, p.tellers.keys()), w.by_id[t_id].name]


## Their turn at the meeting: each plot is told once when they've seen it, and once when a killing ends it.
static func speak(w, n, lines: Array) -> void:
	if not n.plotter:
		return
	var said: Dictionary = n.dialogue_memory.get("plots_told", {})
	var mind = load("res://sim/mind.gd")
	for t in plots(n):
		if said.has(t) or not w.by_id[t].alive:
			continue
		said[t] = "seen"
		var who: String = _names(w, plots(n)[t].tellers.keys())
		lines.append(mind.say_voiced(n, "plot_seen", "%s have one story between them about %s. I don't like how neat that is." % [who, w.by_id[t].name], {"tellers": who, "target": w.by_id[t].name}))
	for t in plots(n, true):
		var over: String = str(plots(n, true)[t].over)
		if str(said.get(t, "")) != "seen" or not over.begins_with("killed:"):
			continue
		said[t] = "over"
		var dead: String = w.by_id[over.trim_prefix("killed:")].name
		lines.append(mind.say_voiced(n, "plot_over", "The fiend took %s. So that was no plot against %s, and I was wrong to call it one." % [dead, w.by_id[t].name], {"dead": dead, "target": w.by_id[t].name}))
	n.dialogue_memory["plots_told"] = said
