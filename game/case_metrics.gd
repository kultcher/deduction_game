## Post-case analysis only. Never consulted by NPCs or the player's bot policy.
extends RefCounted

const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")

## Everyone guessed as any minion role (the generic minion guess is any of them).
static func minion_guesses(guesses: Dictionary) -> Array:
	var ids: Array = []
	for id in guesses:
		if C.is_minion(guesses[id].get("guess", "")):
			ids.append(id)
	ids.sort()
	return ids

## Everyone you've guessed is a demon, of any type on the script (the Demon, the Hexer):
## naming the right person counts even if you guessed the wrong kind of demon.
static func demon_guesses(guesses: Dictionary) -> Array:
	var ids: Array = []
	for id in guesses:
		if C.is_demon(str(guesses[id].get("guess", ""))):
			ids.append(id)
	ids.sort()
	return ids

## The daily guess window's locked picks (ui/daily_guess.gd: the Demon's circle first, then one
## per Minion) as guesses in the profile's shape, so the summary reads the player's verdict
## (playtest 52102). An untyped pick takes a stand-in type of its side; the summary judges
## who, not which type.
static func window_guesses(picks: Array, minion_types: Array) -> Dictionary:
	var out: Dictionary = {}
	for i in range(picks.size()):
		var id: String = str(picks[i].get("id", ""))
		if id == "":
			continue
		var t: String = str(picks[i].get("type", ""))
		if i == 0:
			out[id] = {"guess": t if C.is_demon(t) else "demon", "confidence": 3}
		else:
			var fallback: String = str(minion_types[0]) if not minion_types.is_empty() else t
			out[id] = {"guess": t if C.is_minion(t) else fallback, "confidence": 3, "untyped": not C.is_minion(t)}
	return out

static func named_guesses(guesses: Dictionary, role: String) -> Array:
	var ids: Array = []
	for id in guesses:
		if guesses[id].get("guess", "") == role:
			ids.append(id)
	ids.sort()
	return ids

## Was there evidence pointing at the demon, and where? on_board: cards you held; reachable:
## held by living townsfolk (true readings, night sightings) or an unsearched true trace. A
## dead townsperson's counts only while a living good Medium could still reach them, or a
## living good townsperson they told holds it (Codex, #202)
## (playtest 89077: Edda's Night Watch reading, learned the night she was killed, with no
## Medium alive, was listed).
## The Medium only visits the Demon's victims, and a broken gift reads nothing true, so that
## route needs both (playtest 73881: Merrin's reading, with Bartholomew poisoned, was listed).
## A trace counts only if the Demon left it (points_at_demon).
## Descriptive only: it says what existed, not that the player should have found it.
static func demon_evidence(w, board: Array) -> Dictionary:
	var on_board: Array = board.filter(func(c): return points_at_demon(w, c)).map(func(c): return c["n"])
	return {"on_board": on_board, "reachable": _held(w).map(func(x): return x.line)}


## Whether board card `c` is about the Demon: a reading that names them, a sighting of them at night, or a trace they left. A trace that only fits
## their habits isn't: the Maniac's and a passer's often do (playtest 80217).
static func points_at_demon(w, c: Dictionary) -> bool:
	if c.get("deleted", false) or c.get("kind", "") == "deduction":
		return false
	if c.get("kind", "") != "trace":
		return _points_at(w, c.get("kind", ""), c.get("role", ""), c.get("data", {}), c.get("subject", []), c.get("phase", -1), w.demon_id)
	var traces: Array = w.scenes.get(c.get("scene", ""), {}).get("traces", [])
	var slot: int = int(c.get("trace_slot", -1))
	return slot >= 0 and slot < traces.size() and str(traces[slot].get("actor", "")) == w.demon_id


## Of the true evidence against the Demon, what no card the player ever had says, by any route: `reachable` above lists what the town
## held whether or not they'd told it (Codex on #1533).
static func demon_evidence_unheard(w, board: Array) -> Array:
	return _held(w).filter(func(x): return not board.any(func(c): return _says(c, x))).map(func(x): return x.line)


## Whether board card `c` gives the evidence `x` (_held): the same reading, or the Demon seen in the same place on the same night. A
## Medium's message gives what it passes on.
static func _says(c: Dictionary, x: Dictionary) -> bool:
	var item: Dictionary = c.get("data", {}).get("item", {}) if c.get("role", "") == "medium" else {}
	if x.has("entry"):
		var told: Dictionary = item.get("entry", {}) if not item.is_empty() else c
		return c.get("kind", "") == "info" and told.get("role", "") == x.entry.get("role", "") and int(told.get("day", -9)) == int(x.entry.get("day", -1)) and told.get("data", {}) == x.entry.get("data", {})
	if x.has("saw"):
		var at: Array = [int(x.saw.get("day", -1)), str(x.saw.get("block", ""))]
		if item.get("type", "") == "sighting":
			return str(item.get("who", "")) == str(x.saw.get("who", "")) and [int(item.get("night", -9)), str(item.get("block", ""))] == at
		return c.get("kind", "") in ["sighting", "vigil"] and int(c.get("phase", -1)) == 3 and str(x.saw.get("who", "")) in c.get("subject", []) and [int(c.get("day", -9)), str(c.get("block", ""))] == at
	return false


## The true evidence against the Demon that the town still held, or lay unsearched: [{"line", "entry" (a reading) or "saw" (a sighting)}].
static func _held(w) -> Array:
	var d: String = w.demon_id
	var dn = w.by_id[d]
	var out: Array = []
	# Whole for the rest of the case: a Delusional Medium never reads true, but poison lasts a night,
	# and the Medium visits the hearths again once it wears off (Seneschal's review of #897).
	var medium_whole: bool = w.npcs.any(func(m): return m.alive and m.role == "medium" and not m.is_evil() and m.secret_mod != "delusional")
	for n in w.npcs:
		if n.is_evil():
			continue
		# A dead witness's evidence: through a living Medium, or a living townsperson they told.
		var gone: bool = not n.alive and not (medium_whole and n.death_cause == "demon")
		for e in n.info_log:
			if not e.get("true", true):
				continue
			if gone and not _passed_on(w, n.id, func(h): return h.get("kind", "") == "reading" and h.get("entry", {}) == e):
				continue
			if _points_at(w, "info", e.get("role", ""), e.get("data", {}), [], -1, d):
				# The gift's name as the cards have it, and "day" for a reading taken by day (Steward, Dec 28, A5).
				var at: int = int(e.get("day", -1))
				var when: String = C.night_name(at) if int(e.get("phase", C.NIGHT)) == C.NIGHT else "day %d" % at
				out.append({"line": "%s's %s reading (%s)" % [n.name, C.role_name(str(e.get("role", ""))), when], "entry": e})
		for b in n.beliefs:
			if b.get("kind", "") == "saw" and b.get("who", "") == d and b.get("phase", -1) == 3:
				if gone and not _passed_on(w, n.id, func(h): return h.get("kind", "") == "sighting" and h.get("about", "") == d and int(h.get("day", -1)) == int(b.get("day", -1))):
					continue
				out.append({"line": "%s saw %s out on night %d" % [n.name, dn.name, b.get("day", -1)], "saw": b})
	for sid in w.scenes:
		var sc: Dictionary = w.scenes[sid]
		# Only a scene with something the Demon left: a Maniac's holds the Maniac's own traces (playtest 80217).
		if not sc["searched"] and sc["trace_true"] and sc.get("traces", []).any(func(t): return str(t.get("actor", "")) == d):
			out.append({"line": "the unsearched trace at %s" % sc["name"]})
	return out

## Does a living good townsperson hold, as hearsay, something `source` told them (pred)?
static func _passed_on(w, source: String, pred: Callable) -> bool:
	for m in w.npcs:
		if not m.alive or m.is_evil():
			continue
		for h in m.hearsay:
			if str(h.get("from", "")) == source and pred.call(h):
				return true
	return false

static func _points_at(w, kind: String, role: String, data: Dictionary, subj: Array, phase: int, d: String) -> bool:
	match kind:
		"info":
			return d in Gifts.implicated({"role": role, "data": data})
		"sighting", "vigil":
			return phase == 3 and d in subj
	return false

## Night outcomes: how often the demon was stopped, and by what; how well the Warden did.
static func night_stats(w) -> Dictionary:
	var out = {"kills": 0, "blocked_warden": 0, "blocked_veteran": 0, "blocked_ward": 0, "warden_protects": 0,
		"warden_spotted": 0, "warden_killed": false, "warden_in_play": false}
	for n in w.npcs:
		if n.role == "warden":
			out["warden_in_play"] = true
	for e in w.dlog.entries:
		match e["type"]:
			"kill":
				out["kills"] += 1
				if e["data"].get("role", "") == "warden":
					out["warden_killed"] = true
			"kill_failed":
				var why: String = e["data"].get("why", "")
				if why == "protected_warden":
					out["blocked_warden"] += 1
				elif why == "veteran":
					out["blocked_veteran"] += 1
				elif why == "protected_player":
					out["blocked_ward"] += 1
			"protect":
				if e["actor"] != "player":
					out["warden_protects"] += 1
			"evil_intel":
				if "likely the Warden" in e.get("reason", ""):
					out["warden_spotted"] += 1
	out["warden_hit_rate"] = float(out["blocked_warden"]) / out["warden_protects"] if out["warden_protects"] > 0 else null
	return out

static func summarize(w, snapshot: Dictionary, spoiled: bool, board: Array = [], snapshots: Array = []) -> Dictionary:
	var guesses: Dictionary = snapshot.get("guesses", {})
	var d_guesses = demon_guesses(guesses)
	var m_guesses = minion_guesses(guesses)
	var eligible = not spoiled and not snapshot.is_empty()
	# Credit goes for naming the active Demon, the original Demon, or having frozen a
	# pre-execution Demon guess on the original Demon when they were hung before Scion takeover.
	var first: String = w.first_demon_id if w.first_demon_id != "" else w.demon_id
	var pre_scion_hit: bool = false
	if eligible and first != "" and w.executions.any(func(ex): return ex.get("id", "") == first and not ex.get("martyr", false)):
		for snap in snapshots:
			if snap.get("spoiled", false):
				continue
			var ctx: Dictionary = snap.get("context", {})
			if (snap.get("reason", "") == "before_execution" and ctx.get("on_block", "") == first) or (snap.get("reason", "") == "before_vote" and ctx.get("nominee", "") == first):
				if demon_guesses(snap.get("guesses", {})) == [first]:
					pre_scion_hit = true
					break
	var demon_correct = eligible and (d_guesses == [w.demon_id] or d_guesses == [first] or pre_scion_hit)
	var true_minions: Array = w.minion_ids.duplicate()
	true_minions.sort()
	var minion_correct = eligible and m_guesses == true_minions
	var goods = w.npcs.filter(func(n): return not n.is_evil())
	var survivors = w.living_good().size()
	var executions: Array = []
	var wrongful = 0
	var martyr_saves = 0
	var backed_wrongful = 0
	var opposed_wrongful = 0
	var mixed_wrongful = 0
	for ex in w.executions:
		# A Martyr's death is recorded against the nomination: the nominee (who lived) and
		# the Martyr who died in their place.
		var target = w.by_id[ex.get("saved", ex["id"])]
		var died = w.by_id[ex["id"]]
		var accused = false
		var defended = false
		for event in w.dlog.entries:
			if event["day"] == ex["day"] and event["target"] == target.id and event["type"] == "player_statement":
				accused = accused or event["data"].get("statement", "") == "accuse"
				defended = defended or event["data"].get("statement", "") == "defend"
		var yes: bool = ex.get("player_yes", false)
		var nominated: bool = ex.get("player_nominated", false)
		var backed = nominated or yes or accused
		var opposed = not yes or defended
		var stance = "mixed" if backed and opposed else "backed" if backed else "opposed"
		var row = {"day": ex["day"], "id": target.id, "role": target.role, "alignment": target.alignment,
			"nominator": ex.get("nominator", ""), "player_nominated": nominated, "player_voted_yes": yes,
			"player_voted_no": not yes, "player_accused": accused, "player_defended": defended,
			"player_backed": backed, "player_opposed": opposed, "player_stance": stance}
		if ex.get("martyr", false):
			row["martyr_died"] = died.id
		executions.append(row)
		# The nominee lived and the Martyr chose the rope: a save, not a wrongful execution (playtest 73881).
		if ex.get("martyr", false):
			martyr_saves += 1
		elif not died.is_evil():
			wrongful += 1
			if stance == "backed":
				backed_wrongful += 1
			elif stance == "mixed":
				mixed_wrongful += 1
			else:
				opposed_wrongful += 1
	var saved: bool = w.game_over and w.winner == "good"
	var ev = demon_evidence(w, board)
	var loss_hint = ""
	if w.game_over and not saved:
		if demon_correct:
			loss_hint = "identified_not_persuaded"
		elif not ev["on_board"].is_empty():
			loss_hint = "evidence_on_board"
		elif not ev["reachable"].is_empty():
			loss_hint = "evidence_reachable"
		else:
			loss_hint = "no_evidence"
	var outcome = "incomplete"
	if w.game_over:
		outcome = "identified_and_saved" if saved and demon_correct else "saved_without_identification" if saved else "identified_but_lost" if demon_correct else "lost_without_identification"
	return {"schema_version": 2, "seed": w.seed_value, "loss_hint": loss_hint,
		"demon_evidence_on_board": ev["on_board"], "demon_evidence_reachable": ev["reachable"], "nights": night_stats(w), "complete": w.game_over, "winner": w.winner,
		"day": w.day, "reason": w.end_reason, "outcome": outcome, "town_saved": saved,
		"prediction_eligible": eligible, "prediction_spoiled": spoiled, "prediction": snapshot.duplicate(true),
		"demon_guesses": d_guesses, "minion_guesses": m_guesses,
		"demon_identified": demon_correct, "minion_identified": minion_correct,
		"both_identified": demon_correct and minion_correct, "identified_but_lost": demon_correct and w.game_over and not saved,
		"good_initial": goods.size(), "good_surviving": survivors,
		"good_survival_fraction": float(survivors) / maxi(1, goods.size()),
		"executions_total": executions.size() - martyr_saves, "martyr_saves": martyr_saves, "executions_good": wrongful, "executions_evil": executions.size() - martyr_saves - wrongful,
		"wrongful_execution_fraction": float(wrongful) / (executions.size() - martyr_saves) if executions.size() > martyr_saves else null,
		"wrongful_backed": backed_wrongful, "wrongful_opposed": opposed_wrongful, "wrongful_mixed": mixed_wrongful,
		"executions": executions, "lies_told": lies_told(w), "exchanges": exchange_stats(w)}

## Every lie anyone told, to anyone: the "lie" entries on the dev screen's "Every lie and false reading"
## (GameScreens._lies). An honest false reading isn't a lie, and a made-up reading counts when it's
## told, not when it's prepared (Michael, Dec 22: `exchanges.lies` was read as the total).
static func lies_told(w) -> int:
	return w.dlog.entries.filter(func(e): return e["type"] == "think" and e["data"].get("topic", "") == "lie").size()

## How much the town talked among itself: shares by kind, and evil conferences. Everything here is
## counted once for each person who heard it, so one lie before the whole town is several `lies_heard`
## and one of `lies_told` (in playtest 38229, 13 and 34).
static func exchange_stats(w) -> Dictionary:
	var out = {"shares": 0, "lies_heard": 0, "evil_conferences": 0, "by_kind": {}}
	for e in w.dlog.entries:
		if e["type"] == "npc_share":
			out["shares"] += 1
			if e["data"].get("lie", false):
				out["lies_heard"] += 1
			var k: String = e["data"].get("kind", "?")
			out["by_kind"][k] = out["by_kind"].get(k, 0) + 1
		elif e["type"] == "evil_share":
			out["evil_conferences"] += 1
	return out

static func aggregate(cases: Array) -> Dictionary:
	var complete: Array = cases.filter(func(c): return c.get("complete", false))
	var totals = {"cases": cases.size(), "complete": complete.size(), "incomplete": cases.size() - complete.size(),
		"town_saved": 0, "demon_identified": 0, "minion_identified": 0, "both_identified": 0, "identified_but_lost": 0,
		"prediction_eligible": 0, "prediction_spoiled": 0, "demon_recorded": 0,
		"executions_total": 0, "executions_good": 0, "executions_evil": 0,
		"wrongful_backed": 0, "wrongful_opposed": 0, "wrongful_mixed": 0, "good_surviving": 0, "saved_good_surviving": 0}
	for c in complete:
		for key in ["town_saved", "demon_identified", "minion_identified", "both_identified", "identified_but_lost", "prediction_eligible", "prediction_spoiled"]:
			if c[key]:
				totals[key] += 1
		if c["prediction_eligible"] and not c["demon_guesses"].is_empty():
			totals["demon_recorded"] += 1
		for key in ["executions_total", "executions_good", "executions_evil", "wrongful_backed", "wrongful_opposed", "wrongful_mixed", "good_surviving"]:
			totals[key] += c[key]
		if c["town_saved"]:
			totals["saved_good_surviving"] += c["good_surviving"]
	var hints = {}
	var nights = {"kills": 0, "blocked_warden": 0, "blocked_veteran": 0, "blocked_ward": 0, "warden_protects": 0, "warden_spotted": 0, "warden_killed": 0, "warden_cases": 0}
	for c in complete:
		var h: String = c.get("loss_hint", "")
		if h != "":
			hints[h] = hints.get(h, 0) + 1
		var ns: Dictionary = c.get("nights", {})
		for k in ["kills", "blocked_warden", "blocked_veteran", "blocked_ward", "warden_protects", "warden_spotted"]:
			nights[k] += ns.get(k, 0)
		if ns.get("warden_killed", false):
			nights["warden_killed"] += 1
		if ns.get("warden_in_play", false):
			nights["warden_cases"] += 1
	nights["warden_hit_rate"] = float(nights["blocked_warden"]) / nights["warden_protects"] if nights["warden_protects"] > 0 else null
	totals["loss_hints"] = hints
	totals["nights"] = nights
	totals["win_rate"] = float(totals["town_saved"]) / complete.size() if not complete.is_empty() else null
	totals["identification_rate"] = float(totals["demon_identified"]) / totals["prediction_eligible"] if totals["prediction_eligible"] > 0 else null
	totals["execution_wrongful_fraction"] = float(totals["executions_good"]) / totals["executions_total"] if totals["executions_total"] > 0 else null
	totals["saved_good_surviving_average"] = float(totals["saved_good_surviving"]) / totals["town_saved"] if totals["town_saved"] > 0 else null
	return totals
