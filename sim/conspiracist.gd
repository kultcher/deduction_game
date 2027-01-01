## What a Conspiracist says of the plots they see (workshop/plots.gd; Michael, Dec 31 and Jan 1). For review: not in the real game until Michael has seen it.
## The lines are Michael's (Jan 1: "Go with the recommended ones"; docs/design/conspiracist_lines.md). Character voices come later.
##
## - They name only what the town has heard, or, to the Demonologist alone, what the Demonologist has heard as well (Michael, Jan 1: "never give away something
##   told in private"). Two of a plot's claims have to be out before they speak of it.
## - An evil one plays the part: its good self sees the plots, and it says what that self would, but for a plot that would cast doubt on a teammate.
extends RefCounted

const WHY := "they're one of those who spoke against %s, and it was all too neat for my liking"


static func _mind(n):
	return n.shadow if n.is_evil() and n.shadow != null else n


## The plots `n` sees now, or those that are `over`: {accused: {"day", "tellers", "over"}}.
static func plots(n, over: bool = false) -> Dictionary:
	if not n.plotter:
		return {}
	var all: Dictionary = _mind(n).workshop_state.get("connections", {}).get("plots", {})
	var out: Dictionary = {}
	for t in all:
		if (str(all[t].get("over", "")) != "") == over:
			out[t] = all[t]
	return out


## The tellers of `plot` whose word against the accused `audience` has heard ("town", or "player" for the Demonologist alone).
static func _heard(w, n, plot: Dictionary, audience: String) -> Array:
	var Nomination = load("res://sim/mind_nomination.gd")
	var mind = _mind(n)
	var maps: Dictionary = Nomination._visibility_maps(w, mind, n)
	return plot.tellers.keys().filter(func(p): return plot.tellers[p].cards.any(func(id):
		return Nomination._root_is_public(w, mind, n, str(id), maps["public"]) or (audience == "player" and maps["player"].has(str(id)))))


static func _names(w, ids: Array) -> String:
	var names: Array = ids.map(func(id): return w.by_id[id].name)
	return names[0] if names.size() == 1 else ", ".join(PackedStringArray(names.slice(0, -1))) + " and " + names[-1]


## Their reason for suspecting `t_id` when it's the plot, for MindNomination.case_against. {} when it isn't, or when too little of it has been said where
## the Demonologist could hear: then they give another reason, or none. What only the Demonologist has heard comes after anything the town has.
static func reason(w, n, t_id: String) -> Dictionary:
	var seen: Dictionary = plots(n)
	var of: Array = seen.keys().filter(func(t): return seen[t].tellers.has(t_id) and w.by_id[t].alive)
	if of.is_empty():
		return {}
	of.sort_custom(func(a, b): return float(seen[a].tellers[t_id].up) > float(seen[b].tellers[t_id].up))
	for audience in ["town", "player"]:
		for t in of:
			var out: Array = _heard(w, n, seen[t], audience)
			if out.size() >= 2 and t_id in out:
				return {"eid": "plot:%s:%s" % [t, t_id], "why": WHY % w.by_id[t].name, "kind": "public" if audience == "town" else "shared_player", "strength": 0.6,
					"contrib": 1.0 if audience == "town" else 0.0, "entry": {}, "channel": "plot", "cards": []}
	return {}


## Why they don't suspect `t_id` more, said to the Demonologist, when that's the plot. "" otherwise.
static func easing(w, n, t_id: String) -> String:
	var plot: Dictionary = plots(n).get(t_id, {})
	if plot.is_empty():
		return ""
	var heard: Array = _heard(w, n, plot, "player")
	return "%s have each spoken against them, and I can't help wondering who put them up to it" % _names(w, heard) if heard.size() >= 2 else ""


## Their turn at the meeting: each plot is told once, when the town has heard both sides of it, and once more when something ends it.
static func speak(w, n, lines: Array) -> void:
	if not n.plotter:
		return
	var said: Dictionary = n.dialogue_memory.get("plots_told", {})
	var mind = load("res://sim/mind.gd")
	var seen: Dictionary = plots(n)
	for t in seen:
		if said.has(t) or not w.by_id[t].alive:
			continue
		var heard: Array = _heard(w, n, seen[t], "town")
		if heard.size() < 2:
			continue
		if n.is_evil() and heard.any(func(p): return w.by_id[p].is_evil()):
			w.dlog.think(n.id, "plot", "Says nothing of a plot against %s: a teammate is one of those who spoke." % t, {"evil": true})
			continue
		said[t] = "seen"
		var who: String = _names(w, heard)
		lines.append(mind.say_voiced(n, "plot_seen", "I had my doubts about %s already. But %s have each brought something against them, and now it's too neat for my liking." % [w.by_id[t].name, who], {"tellers": who, "target": w.by_id[t].name}))
	var done: Dictionary = plots(n, true)
	for t in done:
		if str(said.get(t, "")) != "seen":
			continue
		var how: PackedStringArray = str(done[t].over).split(":")
		# Only of somebody the town has heard speak: the one it ended with may not be among them.
		if how[1] != t and not how[1] in _heard(w, n, done[t], "town"):
			continue
		said[t] = "over"
		var about: String = w.by_id[how[1]].name
		var target: String = w.by_id[t].name
		if how[0] == "killed":
			lines.append(mind.say_voiced(n, "plot_teller_killed", "The Demon took %s. I'd thought %s part of a plot against %s, and I was wrong. I'll have to think about %s again." % [about, about, target, target], {"dead": about, "target": target}))
		elif how[1] == t and how[2] == "evil":
			lines.append(mind.say_voiced(n, "plot_target_evil", "So %s was evil after all. I called it a plot, and it was only the truth." % target, {"target": target}))
		elif how[1] == t:
			lines.append(mind.say_voiced(n, "plot_target_good", "%s was good all along. I said it was too neat." % target, {"target": target}))
		elif how[2] == "good":
			lines.append(mind.say_voiced(n, "plot_teller_good", "%s is proven good, so that was no plotter's word. I'll have to think about %s again." % [about, target], {"teller": about, "target": target}))
		else:
			lines.append(mind.say_voiced(n, "plot_teller_evil", "So %s was evil. I'm not sorry I doubted what was said about %s." % [about, target], {"teller": about, "target": target}))
	n.dialogue_memory["plots_told"] = said
