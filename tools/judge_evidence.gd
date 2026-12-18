## Separate diagnostics on snapshots after replay. No counterfactual feeds the town.
extends RefCounted

const Solver = preload("res://workshop/solver.gd")
const Jury = preload("res://workshop/jury.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Activity = preload("res://workshop/live_activity.gd")
const Clock = preload("res://workshop/chronology.gd")

static func analyze(snap: Dictionary, target: String) -> Dictionary:
	var prep: Dictionary = snap.prepared
	if prep.is_empty() or snap.ids.is_empty():
		return {"warning": "No selected cards available for this listener."}
	var view: Dictionary = prep.view
	var base: Dictionary = prep.listener
	var listener := Jury._eval_listener(base, base.knowledge.get("own_reports", []))
	var bare := Connections.template(prep.case, target)
	var selected: Array = snap.ids
	var ids: Array = []
	var ctx: Array = []
	var labels := []
	var sources := []
	var facts := []
	for id in selected:
		var hits: Array = view.cards.filter(func(c): return c.id == id)
		if hits.is_empty() or not snap.held.has(id):
			labels.append({"id": id, "text": "Outside listener's scored items", "excluded": true})
			continue
		var c: Dictionary = hits[0]
		ids.append(id)
		labels.append({"id": id, "text": c.get("text", id), "source": c.get("source", "")})
		if c.get("source", "") != target and c.get("source", "") in Solver.person_ids(view) and c.source not in sources:
			sources.append(c.source)
		facts.append(c)
	if ids.is_empty():
		return {"warning": "None of these cards were scored as items."}
	for item in snap.items:
		if item.kind != "day" and item.cards.any(func(id): return id in ids):
			ctx = Connections._union(ctx, item.ctx)
			ctx = Connections._union(ctx, item.cards)
	ctx = ctx.filter(func(id): return id not in ids)
	var data := {"cards": labels, "context": ctx, "variants": [], "sources": sources}
	var subsets := {"Context only": [], "All cited": ids}
	for id in ids:
		var label := str(selected.find(id) + 1)
		subsets["Only " + label] = [id]
		subsets["Without " + label] = ids.filter(func(other): return other != id)
	var results := {}
	var saved := CaseEval.capture_worlds
	var previous := CaseEval.captured
	CaseEval.captured = []
	for name in subsets:
		var subset: Array = subsets[name]
		var k := JSON.stringify(subset)
		if results.has(k):
			results[k].labels.append(name)
			continue
		CaseEval.capture_worlds = name == "All cited"
		var ev := Connections._judge(view, bare, listener, Connections._union(ctx, subset))
		var row := {"labels": [name], "ids": subset, "impossible": ev.get("impossible", false)}
		results[k] = row
		data.variants.append(row)
		if row.impossible:
			continue
		row["prob"] = ev.people[target].posterior
		row["sources"] = {}
		for src in sources:
			row.sources[src] = ev.people[src].posterior
		if name == "All cited":
			data["accuracy"] = {}
			for id in ids:
				if ev.get("acceptance", {}).has(id):
					data.accuracy[id] = ev.acceptance[id]
			if not CaseEval.captured.is_empty():
				data["worlds"] = _worlds(view, CaseEval.captured[-1].worlds, target, sources, row.prob)
	CaseEval.captured = previous
	CaseEval.capture_worlds = saved
	data["crossings"] = []
	if Activity.available(view):
		var person: Dictionary = view.people[Solver.person_index(view, target)]
		var evidence: Array = view.cards.filter(func(c): return c.id in ctx or c.id in ids)
		for c in facts:
			if c.kind != "sighting" or c.get("subject") != target or c.get("block", "") == "" or int(c.get("night", -1)) < 0:
				continue
			var entry := {"night": c.night, "block": c.block}
			for role in ["good", "minion"]:
				entry[role] = Activity.crossing_probability(view, evidence, person, int(c.night), role, str(c.block))
			data.crossings.append(entry)
	return data


static func _worlds(view: Dictionary, mass: PackedFloat64Array, target: String, sources: Array, expected: float) -> Dictionary:
	var worlds := Solver.universe(view)
	if worlds.size() != mass.size():
		return {"warning": "World index mismatch."}
	var idx := Solver.person_index(view, target)
	var ids := Solver.person_ids(view)
	var epoch = view.alignment_epoch
	var total := 0.0
	var evil := 0.0
	var count := 0
	var groups := {}
	var demons := {}
	for i in range(mass.size()):
		var weight := mass[i]
		if weight <= 0.0:
			continue
		count += 1
		total += weight
		var w: Dictionary = worlds[i]
		var bad := Clock.evil_index(view, w, idx, epoch)
		if bad:
			evil += weight
		var demon := int(w.get("demon", -1))
		var role := "Good"
		if bad:
			role = "Demon" if demon == idx else ("Converted" if w.get("converted", -1) == idx else "Other evil")
		if demon >= 0 and demon < ids.size():
			demons[ids[demon]] = demons.get(ids[demon], 0.0) + weight
		if not sources.is_empty():
			role += " / " + str(sources[0]) + (" evil" if Clock.evil_at(view, w, sources[0], epoch) else " good")
		groups[role] = groups.get(role, 0.0) + weight
	if total <= 0.0 or absf(evil / total - expected) > 0.0001:
		return {"warning": "World mass disagrees with the target marginal. Groups suppressed."}
	for bucket in [groups, demons]:
		for k in bucket:
			bucket[k] /= total
	return {"positive": count, "universe": worlds.size(), "groups": groups, "demons": demons}
