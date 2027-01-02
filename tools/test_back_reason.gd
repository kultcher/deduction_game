## At a nomination, a bystander may back a reason the town has already heard, in their own voice (Michael, Dec 23):
##   - against: someone else's public reading or night sighting, or a story that doesn't add up, past the pile-on's
##     suspicion bar, when they have no reason of their own;
##   - for: a public reading that clears the nominee, or having been seen to stay in, from someone they trust;
##   - support, not evidence: an opinion like a vibes voice's, with no card and nothing new on anyone's record;
##   - one reason is backed once at a nomination, and no kind of reason twice;
##   - evil does it as its good self would, and the log calls it a lie.
## The meetings, readings and sightings are real ones, found by setup. How far the speaker suspects and trusts people
## is set directly, as in test_meeting_m2c: this checks who may back what, not how a belief forms.
##   godot --headless --path . --script res://tools/test_back_reason.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Support = preload("res://sim/mind_support.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _ctx() -> Dictionary:
	return {"for_ids": [], "accused": 0, "spoken": [], "nominator": "player", "case_facts": []}

func _init() -> void:
	_against("reading", 3)
	_against("sighting", 3)
	_for_reading()
	_for_one_of_two()
	_for_home()
	_evil()
	print("Back a reason: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A speaker with no reason of its own against someone, and one of `kind` that the town has heard.
func _found_against(kind: String, day: int, evil: bool) -> Dictionary:
	return Seeds.search(day, func(g):
		var w = g.w
		for s in w.living():
			if s.is_evil() != evil or s.silenced or (evil and s.shadow == null):
				continue
			var judge = s.shadow if evil else s
			for d in w.living_good():
				if d == s or load("res://sim/burdens.gd").shields_beloved(s, d.id) or load("res://sim/mind_meeting.gd").already_accused(w, s, d.id):
					continue
				if evil and load("res://sim/evil_frames.gd").is_frame(w, d.id):
					continue
				var r: Dictionary = Support.heard_reason_against(w, judge, d, {})
				if str(r.get("kind", "")) == kind and not Support._has_own_reason(w, judge, d, {}):
					return {"s": s, "d": d, "r": r}
		return {})

## Speak it, and see that nobody's record gained or lost anything: the whole of every ledger.
func _spoken(w, s, d, choice: Dictionary, ctx: Dictionary) -> Dictionary:
	var record: Callable = func(): return JSON.stringify(w.npcs.map(func(n): return n.ledger))
	var before: String = record.call()
	w.meeting["pending"] = w.meeting.get("pending", {})
	var out: Dictionary = {"lines": [], "facts": [], "speakers": []}
	Support._speak(w, s, d, choice, ctx, out)
	out["same_record"] = before == record.call()
	return out

func _against(kind: String, day: int) -> void:
	var f: Dictionary = _found_against(kind, day, false)
	check(not f.is_empty(), "a good soul with someone else's %s against a neighbour, heard by the town" % kind)
	if f.is_empty():
		return
	var w = f.g.w
	var s = f.s
	var d = f.d
	w.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.0 if topic == "support_back" else draw
	s.suspicion[d.id] = 0.3
	s.npc_trust[d.id] = 0.5
	check(Support.choose(w, s, d, _ctx()).get("move", "") != "back", "below the suspicion bar, they don't back it")
	s.suspicion[d.id] = 0.7
	var ctx: Dictionary = _ctx()
	var choice: Dictionary = Support.choose(w, s, d, ctx)
	check(choice.get("move", "") == "back" and choice.get("side", "") == "against", "past it, they do (%s)" % str(choice))
	if choice.get("move", "") != "back":
		return
	var src = w.by_id[choice.reason.src]
	check(src != s and src != d, "it's someone else's word")
	var out: Dictionary = _spoken(w, s, d, choice, ctx)
	var said: String = str(out.lines[0].get("text", "")) if not out.lines.is_empty() else ""
	check(out.lines.size() == 1 and src.name in said and d.name in said, "in one line, naming who said it: %s" % said)
	check(not ("you arrived" in said), "in words for the town, not for the player alone")
	check(out.facts.size() == 1 and out.facts[0].kind == "opinion" and out.facts[0].stance == "against", "it gives an opinion, not evidence")
	check(out.same_record, "nobody's record changes: the %s isn't counted twice" % kind)
	check(str(w.stances.get(s.id, {}).get("target", "")) == d.id, "it weighs what any voice against them does")
	var again: Dictionary = Support.heard_reason_against(w, s, d, ctx)
	check(str(again.get("id", "")) != choice.reason.id and str(again.get("kind", "")) != kind, "nobody backs it, or another %s, at the same nomination" % kind)
	w.meeting["accusations"] = [{"by": s.id, "target": d.id}]
	check(Support.choose(w, s, d, _ctx()).get("move", "") != "back", "nor someone who accused them at this meeting")

func _for_reading() -> void:
	var f: Dictionary = Seeds.search(3, func(g):
		var w = g.w
		for p in w.living_good():
			for e in p.info_log:
				# One that clears them of everything: a Dowser's "no Minion" doesn't speak for anyone.
				if not e.get("shared", false) or e.get("disowned", false) or load("res://sim/gifts.gd").clears_only(e) != "":
					continue
				for id in load("res://sim/gifts.gd").clears(e):
					var d = w.by_id[id]
					if not d.alive or d == p:
						continue
					for s in w.living_good():
						# With no clearing reading, window sighting or confided gift of its own, which come first.
						if s != p and s != d and Support.clearing_readings(s, d, w).is_empty() and s.known_claims.get(d.id, {}).is_empty():
							return {"s": s, "d": d, "p": p}
		return {})
	check(not f.is_empty(), "a public reading that clears someone")
	if f.is_empty():
		return
	var w = f.g.w
	w.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.0 if topic == "support_back" else draw
	f.s.suspicion[f.d.id] = 0.05
	f.s.suspicion[f.p.id] = 0.05
	for x in w.npcs:
		f.s.npc_trust[x.id] = 0.5
	check(Support.choose(w, f.s, f.d, _ctx()).get("move", "") != "back", "they don't back the word of someone they don't trust")
	f.s.npc_trust[f.p.id] = 0.8
	var ctx: Dictionary = _ctx()
	var choice: Dictionary = Support.choose(w, f.s, f.d, ctx)
	check(choice.get("move", "") == "back" and choice.get("side", "") == "for" and str(choice.get("reason", {}).get("key", "")) == "back_reading_for", "trusting the reader, they do (%s)" % str(choice))
	if choice.get("move", "") != "back":
		return
	var out: Dictionary = _spoken(w, f.s, f.d, choice, ctx)
	var said: String = str(out.lines[0].get("text", ""))
	check(f.p.name in said and f.d.name in said and out.facts[0].stance == "for" and out.same_record, "for them, in one line, and nobody's record changes: %s" % said)
	f.s.suspicion[f.d.id] = 0.6
	check(Support.heard_reason_for(w, f.s, f.d, {}).size() > 0 and str(Support.choose(w, f.s, f.d, _ctx()).get("side", "")) != "for", "suspecting the nominee, they don't")

## A Clerk's or a Rumormonger's reading proves one of two people good, so backing it says it *may* speak for them; any other
## reading that clears someone of everything does speak for them (Michael, Dec 26). A Dowser's "no Minion" or a Gainsayer's "not the Demon" doesn't.
func _for_one_of_two() -> void:
	for two in [true, false]:
		var kind: String = "one of two" if two else "one person"
		var f: Dictionary = Seeds.search(3, func(g):
			var w = g.w
			for p in w.living_good():
				for e in p.info_log:
					if not e.get("shared", false) or e.get("disowned", false) or (str(e.role) in ["clerk", "rumormonger"]) != two or str(e.role) == "medium" or load("res://sim/gifts.gd").clears_only(e) != "":
						continue
					for id in load("res://sim/gifts.gd").clears(e):
						var rest: Array = w.living_good().filter(func(x): return x != p and x.id != id)
						if w.by_id[id].alive and id != p.id and not rest.is_empty():
							return {"s": rest[0], "d": w.by_id[id], "p": p, "e": e}
			return {})
		check(not f.is_empty(), "(fixture) a public reading that clears %s" % kind)
		if f.is_empty():
			continue
		# Only the reader is someone they'd listen to.
		for x in f.g.w.npcs:
			f.s.npc_trust[x.id] = 0.8 if x == f.p else 0.1
		f.s.suspicion[f.p.id] = 0.05
		var reason: Dictionary = Support.heard_reason_for(f.g.w, f.s, f.d, {})
		check(reason.get("key", "") == "back_reading_for" and reason.get("pair", false) == two, "backing the %s's: %s" % [f.e.role, kind])
		var out: Dictionary = _spoken(f.g.w, f.s, f.d, {"move": "back", "side": "for", "reason": reason}, _ctx())
		var voice: Dictionary = load("res://sim/voices/%s.gd" % f.s.id).LINES
		var want = voice["back_pair_for" if two else "back_reading_for"]
		check(str(out.lines[0].text) == str(want).format({"reader": f.p.name, "target": f.d.name}), "said as it should be: %s" % out.lines[0].text)
		check(Support._good_among_two({"role": "medium", "data": {"item": {"type": "reading", "entry": f.e}}}) == two, "and the same relayed by a Medium")

## One bystander tells the town they saw the nominee go in for the night; another backs it.
func _for_home() -> void:
	var f: Dictionary = Seeds.search(3, func(g):
		for p in g.w.living_good():
			for b in p.beliefs:
				if b.get("kind", "") == "stayed_in" and g.w.by_id[b.who].alive and b.who != p.id:
					var rest: Array = g.w.living_good().filter(func(x): return x != p and x.id != b.who)
					if not rest.is_empty():
						return {"p": p, "d": g.w.by_id[b.who], "b": b, "s": rest[0]}
		return {})
	check(not f.is_empty(), "someone who saw a neighbour go in for the night")
	if f.is_empty():
		return
	var w = f.g.w
	for x in w.npcs:
		f.s.npc_trust[x.id] = 0.8 if x == f.p else 0.5
		f.s.suspicion[x.id] = 0.05
	var before: Dictionary = Support.heard_reason_for(w, f.s, f.d, {})
	check(str(before.get("key", "")) != "back_home_for", "nothing to back until the town has heard it")
	var ctx: Dictionary = _ctx()
	_spoken(w, f.p, f.d, {"move": "exonerate", "side": "for", "how": "alibi", "beliefs": [f.b]}, ctx)
	# Set again: taking in what was said weighed the witness afresh (seed 100001, where the new Dowser left them more suspected; #1771).
	f.s.suspicion[f.p.id] = 0.05
	ctx["backed"] = [{"id": "x", "kind": "reading"}]  # so a reading by the same person can't come first
	var r: Dictionary = Support.heard_reason_for(w, f.s, f.d, ctx)
	check(str(r.get("key", "")) == "back_home_for" and r.get("src", "") == f.p.id and int(r.get("night", -1)) == int(f.b.day), "then another may back it (%s)" % str(r))
	if r.is_empty():
		return
	var out: Dictionary = _spoken(w, f.s, f.d, {"move": "back", "side": "for", "reason": r}, ctx)
	var said: String = str(out.lines[0].get("text", ""))
	check(f.p.name in said and C.public_nights(C.ordinal_night(int(f.b.day))) in said and out.same_record, "naming the witness and the night: %s" % said)

func _evil() -> void:
	var f: Dictionary = _found_against("reading", 3, true)
	check(not f.is_empty(), "an evil soul whose good self would have such a reason")
	if f.is_empty():
		return
	var w = f.g.w
	w.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.0 if topic == "support_back" else draw
	f.s.shadow.suspicion[f.d.id] = 0.7
	f.s.shadow.npc_trust[f.d.id] = 0.5
	var ctx: Dictionary = _ctx()
	var choice: Dictionary = Support._choose_good(w, f.s.shadow, f.d, ctx)
	check(choice.get("move", "") == "back", "it backs it as its good self would (%s)" % str(choice))
	if choice.get("move", "") != "back":
		return
	var at: int = w.dlog.entries.size()
	_spoken(w, f.s, f.d, choice, ctx)
	check(w.dlog.entries.slice(at).any(func(e): return e.get("type", "") == "think" and e.get("actor", "") == f.s.id and bool(e.get("data", {}).get("lie", false)) and str(e.data.get("why", "")) != ""), "and the log calls it a lie, with its reason")
