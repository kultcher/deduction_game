## End-of-case read model. Never ask a voter to reconsider a decision here.
extends RefCounted

const C = preload("res://sim/content.gd")
const Social = preload("res://sim/social_tavern.gd")


static func mean(values: Array):
	if values.is_empty():
		return null
	return values.reduce(func(a, b): return a + b, 0.0) / values.size()


## Missing observations stay missing, including the sole good listener's self-rating.
static func point(snapshot: Dictionary, names: Dictionary) -> Dictionary:
	var observers: Array = snapshot.listeners.keys()
	var values := {}
	var ranks := {}
	var roles := {}
	var innocent := ""
	for id in snapshot.cast:
		var person: Dictionary = snapshot.cast[id]
		var scores := []
		for who in observers:
			var held: Dictionary = snapshot.listeners[who].suspicion
			if who != id and held.has(id):
				scores.append(held[id])
		if scores.is_empty():
			continue
		ranks[id] = mean(scores)
		if person.evil:
			values[id] = ranks[id]
			roles[id] = "Demon" if C.is_demon(person.role) else "Minion"
		elif innocent == "" or ranks[id] > ranks[innocent]:
			innocent = id
	if innocent != "":
		values["innocent"] = ranks[innocent]
	var info := []
	for id in roles:
		var above := ranks.values().filter(func(x): return x > ranks[id]).size()
		info.append("%s (%s) ranked #%d" % [names[id], roles[id], above + 1])
	if innocent != "":
		info.append("Most suspected innocent — " + names[innocent])
	var trust := []
	if not observers.is_empty():
		for field in ["rapport", "credibility"]:
			values[field] = mean(observers.map(func(who): return snapshot.listeners[who][field]))
		trust.append(Social.VIBE_RAPPORT[Social.vibe_band(values.rapport)])
		trust.append(Social.VIBE_COMPETENCE[Social.vibe_band(values.credibility)])
	return {"values": values, "roles": roles, "observers": observers, "innocent": innocent,
		"info": info, "trust": trust}


static func days(events: Array, names: Dictionary) -> Array:
	var by_day := {}
	for e in events:
		if not by_day.has(e.day):
			by_day[e.day] = {"day": e.day, "marks": [], "samples": {}}
		var day: Dictionary = by_day[e.day]
		var d: Dictionary = e.data
		match e.kind:
			"dawn", "meeting_close", "final":
				day.samples[e.kind] = point(d, names)
			"resolution":
				if d.executed != "":
					day.marks.append(("Martyr sacrifice - " if d.saved != "" else "Executed ") + names[d.executed])
					day["death"] = true
			"presentation":
				var label := "Public case #%d" % d.card
				if d.venue in ["nomination", "meeting"] and d.card > 0 and label not in day.marks:
					day.marks.append(label)
					day["public_case"] = true
	var rows := []
	for day in by_day.values():
		if day.samples.is_empty():
			continue
		var phase: String = "meeting_close" if day.samples.has("meeting_close") else day.samples.keys().back()
		day.merge(day.samples[phase])
		day["phase"] = phase
		if not rows.is_empty():
			var gone := []
			for id in rows.back().observers:
				if id not in day.observers:
					gone.append(names[id])
			if not gone.is_empty():
				day.marks.append("No longer among the listeners — " + ", ".join(gone))
		rows.append(day)
	return rows


static func milestone(history: Array, demon: String, names: Dictionary) -> String:
	if demon == "" or not names.has(demon):
		return ""
	var first := -1
	var changed := false
	var right := false
	for snap in history:
		if snap.get("spoiled", false):
			return ""
		var picks := []
		for id in snap.guesses:
			var pick: String = snap.guesses[id].get("guess", "")
			if pick == "demon" or C.is_demon(pick):
				picks.append(id)
		right = picks == [demon]
		if first < 0 and right:
			first = snap.day
		elif first >= 0 and not right:
			changed = true
	if first < 0:
		return ""
	var line := "Day %d   You first named %s as the Demon" % [first, names[demon]]
	if not right:
		return line + ", then let that theory go."
	if changed:
		return line + " and came back to that guess by the end."
	if first < history.back().day:
		return line + " and stuck with it."
	return line + "."


## What the player's card picks did to one ballot, each way: "Day 3   You read the cards right, and it won you Lian's vote to hang
## Agnes." (wording: Michael, Dec 25). `ballot` is its event.
static func picks_lines(ballot: Dictionary, names: Dictionary) -> Array:
	var out := []
	for effect in ["won", "lost"]:
		for to_hang in [true, false]:
			# A vote lost is the one they'd have cast.
			var voters: Array = ballot.data.get("picks", {}).keys().filter(func(id):
				return ballot.data.picks[id] == effect and ((id in ballot.data.yes) == (effect == "won")) == to_hang)
			if voters.is_empty():
				continue
			var whose: String = "%s's vote" % names[voters[0]] if voters.size() == 1 else "%s votes" % preload("res://sim/taking_stock.gd").number_word(voters.size())
			out.append("Day %d   You read the cards %s you %s to %s %s." % [ballot.day, "right, and it won" if effect == "won" else "wrong, and it lost",
				whose, "hang" if to_hang else "spare", names[ballot.data.nominee]])
	return out


static func build(g) -> Dictionary:
	var names := {}
	for n in g.w.npcs:
		names[n.id] = n.name
	var waiting: bool = not g.influence.pending.is_empty()
	var report := describe(g.influence.events, g.influence.summary_so_far() if waiting else g.influence.summarize(), names,
		g.prediction_snapshots, g.w.demon_id, g.w.ward_saves)
	report["waiting"] = waiting
	return report


static func describe(events: Array, summary: Dictionary, names: Dictionary, history: Array, demon: String, saves: Array) -> Dictionary:
	var stories := []
	var details := []
	var candidates := []
	var sources := {}
	var eligible := 0
	var picks := []
	var answered := 0
	var declined := 0
	var passed := 0
	var counts := [0, 0, 0, 0]
	var decisive: Dictionary = summary.decisive
	if not decisive.is_empty():
		var actual: String = names.get(decisive.actual, "no one")
		var other: String = names.get(decisive.alternative, "no one")
		var result := "The town condemned " + str(actual) if decisive.actual != "" else "No one was condemned"
		var alternate := "the town likely would have condemned " + str(other) if decisive.alternative != "" else "the town likely would have spared everyone"
		candidates.append("Day %d   %s. Without your influence, %s." % [decisive.day, result, alternate])
	# A Scion can take over. Never call an early Minion guess a Demon find.
	var stable := true
	for e in events:
		if e.kind in ["dawn", "meeting_close", "final"] and e.data.cast.has(demon) and not C.is_demon(e.data.cast[demon].role):
			stable = false
	var theory := milestone(history, demon, names) if stable else ""
	if theory != "":
		candidates.append(theory)
	for save in saves:
		var line := "Night %d   Your ward saved %s." % [save.night, names[save.target]]
		candidates.append(line)
		details.append(line)
	for e in events:
		sources[e.id] = e
		match e.kind:
			"ballot":
				eligible += e.data.eligible.size()
				var read: Array = picks_lines(e, names)
				picks.append_array(read)
				details.append_array(read)
			"clemency":
				var line := "Day %d   You used Clemency to stop %s's nomination of %s." % [e.day, names[e.data.by], names[e.data.nominee]]
				candidates.append(line)
				details.append(line)
			"answer":
				answered += 1
			"decline":
				if e.data.implicit:
					passed += 1
				else:
					declined += 1
	var groups := {}
	var closer := 0
	for move in summary.movements:
		closer += int(move.correct)
		var d: Dictionary = sources[move.event].data
		var venue: String = d.get("venue", "private")
		var source = move.event if venue == "private" else d.get("key", move.event)
		var key := str([move.day, move.subject, source, venue, move.delta > 0])
		if not groups.has(key):
			groups[key] = []
		groups[key].append(move)
		var cause := "your answer" if move.source == "answer" else ("case #%d" % d.card if d.card > 0 else "your case")
		var effect := "a nudge" if move.band == "nudged" else "a strong shift"
		if move.backfired:
			effect += " against your argument"
		details.append("Day %d   After %s, %s grew %s suspicious of %s (%s, %s)." % [move.day, cause,
			names[move.listener], "more" if move.delta > 0 else "less", names[move.subject], effect,
			"closer to the truth" if move.correct else "further from the truth"])
	var best := []
	for group in groups.values():
		if group.size() > best.size():
			best = group
	if not best.is_empty():
		var m: Dictionary = best[0]
		var d: Dictionary = sources[m.event].data
		var cause := "your answer" if m.source == "answer" else ("case #%d" % d.card if d.card > 0 else "your case")
		var who: String = names[m.listener] if best.size() == 1 else "%d people" % best.size()
		if best.size() == 2:
			who = "%s and %s" % [names[m.listener], names[best[1].listener]]
		candidates.insert(mini(1, candidates.size()), "Day %d   After %s, %s grew %s suspicious of %s. %s" % [m.day, cause, who,
			"more" if m.delta > 0 else "less", names[m.subject], "They were right to." if m.correct else "That led them astray."])
	var vote_story := ""
	for vote in summary.votes:
		var evil: bool = vote.yes == vote.correct
		counts[(0 if vote.yes else 2) + (0 if evil else 1)] += 1
		var line := "Day %d   %s %s %s (%s)." % [vote.day, names[vote.listener], "voted to hang" if vote.yes else "voted to spare",
			names[vote.subject], "evil" if evil else "innocent"]
		var reason := "Your vote tipped the balance." if vote.source == "hand" else "Your earlier influence mattered."
		if not vote.with_player:
			reason = "Your earlier influence worked against your own vote."
		details.append(line + " " + reason)
		if (decisive.is_empty() or vote.day != decisive.day or vote.subject not in [decisive.actual, decisive.alternative]) and (vote_story == "" or not vote.with_player):
			vote_story = line + (" Your earlier influence likely swung their vote against yours." if not vote.with_player else " Your influence likely tipped their vote.")
	if vote_story != "":
		candidates.append(vote_story)
	# The latest is always among the stories, since nothing in play ever says so.
	if not picks.is_empty():
		candidates.insert(mini(1, candidates.size()), picks.back())
	for story in candidates:
		if stories.size() < 3:
			stories.append(story)
		elif story not in details:
			details.append(story)
	return {"days": days(events, names), "stories": stories, "details": details, "counts": counts,
		"people": summary.people, "moves": summary.movements.size(), "closer": closer,
		"votes": summary.votes.size(), "unknown": summary.unknown, "eligible": eligible,
		"questions": "Questions   %d answered  /  %d declined  /  %d passed over" % [answered, declined, passed]}
