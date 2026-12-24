## Why a case moved its listener, for the reply (workshop/reply_reason.gd; Michael, Dec 23): the main cause or the two
## that count together, movements only when they were it, and nothing when there's nothing clear to name.
##   godot --headless --path . --script res://tools/test_reply_reason.gd
extends SceneTree
const Reason = preload("res://workshop/reply_reason.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Reply = preload("res://sim/presentation_reply.gd")
const Mind = preload("res://sim/mind.gd")
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Tabs = preload("res://workshop/canvas_model.gd")
const GamePresentation = preload("res://game/game_presentation.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

## Hand-built judge results: the arithmetic of picking a cause, not a town.
const VIEW = {"cards": [
	{"id": "seer", "kind": "report", "role": "seer", "source": "a", "night": 1},
	{"id": "dowse", "kind": "report", "role": "dowser", "source": "b", "night": -1},
	{"id": "saw1", "kind": "sighting", "source": "a", "subject": "x", "night": 1},
	{"id": "saw2", "kind": "sighting", "source": "b", "subject": "x", "night": 1},
	{"id": "home", "kind": "context", "source": "a"}]}

func _conn(items: Dictionary, core: float = 0.0, cases: float = 0.0) -> Dictionary:
	var out: Array = []
	for key in items:
		out.append({"key": key, "kind": "movement" if key == "movement" else "card", "cards": items[key][0], "lean": {"x": items[key][1]}})
	return {"items": out, "core": {"lean": {"x": core}}, "cases": {"lean": {"x": cases}}}

func _of(before: Dictionary, after: Dictionary, moved: float, fresh: Array) -> Dictionary:
	return Reason.of(before, after, VIEW, "x", moved, fresh)

func _run() -> void:
	var none: Dictionary = _conn({})
	check(_of(none, _conn({"seer": [["seer"], 1.0]}), 0.3, ["seer"]) .cards == ["seer"], "one card that did it is named")
	check(_of(none, _conn({"seer": [["seer"], 1.0]}), 0.01, ["seer"]).is_empty(), "a case that hardly moved them gives no reason")
	check(_of(none, _conn({"seer": [["seer"], 1.0], "movement": [["saw1", "saw2"], 0.1]}), 0.3, ["seer", "saw1", "saw2"]).cards == ["seer"], "a minor piece isn't named in its place")
	check(_of(none, _conn({"seer": [["seer"], 0.1], "movement": [["saw1", "saw2"], 1.0]}), 0.3, ["seer", "saw1", "saw2"]).kind == "movement", "movements are, when they were it")
	check(_of(none, _conn({"movement": [["saw1"], 1.0]}), 0.3, ["saw1"]) .cards == ["saw1"], "and one new sighting is named itself")
	check(_of(_conn({"movement": [["saw1"], 1.0]}), _conn({"movement": [["saw1", "saw2"], 1.8], "seer": [["seer"], 0.2]}), 0.3, ["saw2", "seer"]).cards == ["saw2"], "a night they knew counts only for what was added")
	check(_of(_conn({"seer": [["seer"], 1.0]}), _conn({"seer": [["seer"], 1.0], "dowse": [["dowse"], 0.4]}), 0.1, ["dowse"]).cards == ["dowse"], "nor does a card they already weighed")
	check(_of(none, _conn({"seer": [["seer"], 1.0], "dowse": [["dowse"], -3.0]}), 0.3, ["seer", "dowse"]).cards == ["seer"], "only what pushed the way they moved")
	check(_of(none, _conn({"seer": [["seer"], -1.0]}), -0.3, ["seer"]) .up == false, "downward too")
	check(_of(none, _conn({"seer": [["seer"], 0.4], "dowse": [["dowse"], 0.35], "a": [["home"], 0.3]}, 0.0), 0.3, ["seer", "dowse"]).cards == ["seer", "dowse"], "two that did it between them are both named")
	# 0.40, 0.35 and 0.25: no one cause reached half (Codex on #1400).
	for swap in [[0.40, 0.35], [0.35, 0.40]]:
		check(_of(none, _conn({"movement": [["saw1", "saw2"], swap[0]], "seer": [["seer"], swap[1]], "a": [["home"], 0.25]}), 0.3, ["seer", "saw1", "saw2"]) == {"kind": "together", "cards": [], "up": true, "about": []}, "movements and a card that did it between them: the case together, neither alone")
		check(_of(none, _conn({"seer": [["seer"], swap[0]], "a": [["home"], 0.25]}, 0.0, swap[1]), 0.3, ["seer", "dowse"]).cards.is_empty(), "nor a card beside the cards' joint weight")
	check(_of(none, _conn({"movement": [["saw1", "saw2"], 0.40], "a": [["home"], 0.25]}, 0.35), 0.3, ["saw1", "saw2"]).kind == "beside_own", "movements and something of their own: said as that")
	check(_of(none, _conn({"seer": [["seer"], 0.2]}, 1.0), 0.3, ["seer"]).kind == "beside_own", "what it said beside something of their own")
	check(_of(none, _conn({"seer": [["seer"], 0.2]}, 0.0, 1.0), 0.3, ["seer", "dowse"]) .kind == "together", "a case's two cards taken together")
	check(_of(none, _conn({"seer": [["seer"], 0.2]}, 0.0, 1.0), 0.3, ["seer", "home"]).cards.is_empty(), "but not one there's no way to name (Beadle)")
	check(_of(none, _conn({"home": [["home"], 1.0]}), 0.3, ["home"]).is_empty(), "a card there's no way to name gives no reason")
	check(_of(none, _conn({"seer": [["seer"], 1.0]}), 0.3, []).is_empty(), "nor one the case didn't bring")
	check(_of(_conn({"seer": [["seer"], 1.0]}), _conn({"seer": [["seer"], 1.5]}), 0.1, ["seer"]).cards == ["seer"], "a card they knew that the case made them weigh more is named")
	check(_of(none, _conn({"pair": [["seer", "dowse"], 1.0]}), 0.3, ["seer", "dowse"]).cards == ["dowse", "seer"], "two the judge weighs as one thing are named together")
	_override()
	_teammate()
	_again()
	_real()
	print("Reply reason: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Real listeners on playtest 84166's Day 4 board, hearing Kiran's Archivist reading argued against Agnes.
func _real() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	var view: Dictionary = Live.view(g)
	var m = Tabs.new(view)
	m.contradiction_links = true
	var root: String = m.add_premise("agnes", "evil", Vector2.ZERO)
	var card: Array = view.cards.filter(func(c): return c.source == "kiran" and c.role == "archivist" and c.kind == "report")
	m.connect_cards("e:" + card[0].id, root)
	var number: int = Live.file(g, m.compile(root))
	check(number > 0, "a case files")
	var heard: int = 0
	for n in g.w.living_good():
		if n.id == "agnes":
			continue
		var was: float = float(n.suspicion.get("agnes", 0.1))
		var res: Dictionary = GamePresentation._evaluate_deduction(g, n, g.board[number - 1], 1.0, true)
		if res.get("blocked", false):
			continue
		heard += 1
		var text: String = " ".join(PackedStringArray(res.lines.map(func(l): return str(l.get("text", "")))))
		print("  %s %.2f -> %.2f: %s" % [n.id, was, float(n.suspicion.get("agnes", 0.1)), text])
		check(not ("{" in text) and not ("@" in text), "%s's reply has no empty slot" % n.id)
	check(heard > 0, "someone heard it")
	# What picking a cause costs, over a listener's real groups.
	var judged: Dictionary = g._workshop_evaluations[g.w.living_good()[0].id + ":good"].proposal.connections
	var t: int = Time.get_ticks_usec()
	for i in range(100):
		Reason.of({}, judged, view, "agnes", 0.3, [card[0].id])
	var each: float = (Time.get_ticks_usec() - t) / 100000.0
	check(each < 5.0, "and it costs %.2f ms a listener, over %d groups" % [each, judged.items.size()])

## What an evil soul says when it breaks from its good self (Beadle, Dec 24): the arithmetic, from the same results.
func _override() -> void:
	var none: Dictionary = _conn({})
	var both: Dictionary = _conn({"seer": [["seer"], 1.0], "dowse": [["dowse"], -0.8]}, 2.0)
	var fresh: Array = ["seer", "dowse"]
	check(Reason.toward(none, both, VIEW, "x", true, fresh).cards == ["seer"] and Reason.toward(none, both, VIEW, "x", false, fresh).cards == ["dowse"], "it names a card that points the way it speaks")
	check(Reason.toward(none, _conn({"seer": [["seer"], 1.0]}), VIEW, "x", false, fresh).is_empty(), "and none when no card does")
	check(Reason.toward(none, _conn({}, 2.0), VIEW, "x", true, fresh).is_empty(), "never \"something I already knew\"")
	check(Reason.toward(both, both, VIEW, "x", true, fresh).is_empty() and Reason.held(both, VIEW, "x", true, fresh).cards == ["seer"], "a case put again changes nothing, but it can name what the case already counted for")
	check(Reason.held(_conn({"seer": [["seer"], 3.0], "dowse": [["dowse"], 1.0]}), VIEW, "x", true, ["seer"]).cards == ["seer"] and Reason.held(_conn({"seer": [["seer"], 1.0], "dowse": [["dowse"], 3.0]}), VIEW, "x", true, ["seer"]).is_empty(), "when it's the main weight of all they hold, not a minor one")
	check(Reason.held(_conn({"dowse": [["dowse"], 3.0]}), VIEW, "x", true, ["seer"]).is_empty(), "the case's own cards only")
	check(Reason.held(_conn({"movement": [["saw1", "saw2"], 1.0]}), VIEW, "x", true, ["saw1"]).kind == "movement", "a night they already knew is movements, not one sighting")
	var g = load("res://game/game.gd").new()
	g.new_case(100001, 10)
	var evil = g.w.npcs.filter(func(n): return n.is_evil() and Presentations.Dialogue.has_voice(n.id))[0]
	var other = g.w.npcs.filter(func(n): return n != evil and not n.is_evil())[0]
	var causes: Dictionary = {"up": Reason.toward(none, both, VIEW, "x", true, fresh), "down": {}}
	var said := func(stance: String, already: bool, why: Dictionary) -> String:
		return str(Presentations.render_evil_override(g.w, evil, {"type": "evil", "a": other.id}, stance, already, false, "town", "canonical", {}, why).text)
	check(said.call("accept", false, causes).length() > said.call("accept", false, {}).length() and "Seer" in said.call("accept", false, causes), "an evil accept says why: %s" % said.call("accept", false, causes))
	check(said.call("reject", false, causes) == said.call("reject", false, {}) and said.call("accept", true, causes) == said.call("accept", true, {}), "a refusal, or \"already thought so\", doesn't")


## Evil taking up its good self's answer about a teammate drops "something I already knew" (Beadle, Dec 24), before the
## town and in private; an override in private says why. The good self's answer is a stand-in (w.workshop_present), so
## what's tested is what evil does with it: a town where the real one lands on each cause can't be searched for.
func _teammate() -> void:
	var g = load("res://game/game.gd").new()
	g.new_case(100001, 10)
	var w = g.w
	var evils: Array = w.npcs.filter(func(n): return n.is_evil())
	var voiced: Array = evils.filter(func(n): return Presentations.Dialogue.has_voice(n.id))
	var mate = w.by_id[w.demon_id]
	var evil = voiced.filter(func(n): return n != mate)[0]
	var good = w.npcs.filter(func(n): return not n.is_evil())[0]
	check(Reply.hides_what_it_knew(w, evil, mate.id, {"unexplained": "x"}) and not Reply.hides_what_it_knew(w, evil, good.id, {"unexplained": "x"}) \
		and not Reply.hides_what_it_knew(w, evil, mate.id, {}), "only about a teammate, and only that reason")
	var seer: Dictionary = {"kind": "cards", "cards": ["seer"], "up": true, "about": [VIEW.cards[0].merged({"source": good.id}, true)]}
	var answer: Dictionary = {"text": "MOVED. ALREADY KNEW."}
	w.workshop_present = func(n, _card, targets, _direction, _venue, _speak):
		return {"lines": [{"speaker": n.id, "name": n.name, "text": answer.text}], "facts": [], "agreement": 0.5, "repeated": false, "workshop": true, "assessment": {},
			"causes": {"up": seer, "down": {}, "unexplained": "MOVED."}, "dialogue": {"kind": "argument", "key": "k", "facts": [], "stance": "partial", "claim": "c",
			"target_id": targets[0] if not targets.is_empty() else "", "special": "canon", "voiced_text": answer.text, "voiced_reply_key": "present_partial", "voiced_named": [], "voiced_vote": ""}}
	var tell := func(about, text: String) -> String:
		var card: Dictionary = {"kind": "sighting", "subject": [about.id], "source": good.id, "day": 1, "phase": 3, "block": about.home_block, "text": text}
		evil.heard.clear()
		var res: Dictionary = Mind.hear_accusation(w, evil, about, card)
		return " ".join(PackedStringArray(res.lines.map(func(l): return str(l.text))))
	var kept: Array = evils.filter(func(n): return n != evil and n.id != w.demon_id)
	check(not kept.is_empty(), "a Minion beside the Demon to be told about")
	# Cover kept (a Minion isn't worth breaking it for) and broken (the Demon is): evil's own scoped choice each time.
	for about in kept.slice(0, 1) + [mate]:
		var seen: Dictionary = {}
		for i in range(40):
			var line: String = tell.call(about, "a sighting, telling %d" % i)
			seen["plain" if line == "MOVED." else ("leak" if "ALREADY KNEW" in line else ("why" if "Seer" in line else "other"))] = line
		print("  in private, about %s: %s" % [about.name, seen])
		check(not seen.has("leak"), "in private, evil never hints at what it knew of a teammate")
		if about == mate:
			check(seen.has("why"), "breaking cover for the Demon, half persuaded, it names the case's card")
		else:
			check(seen.has("plain"), "keeping it, it says what its good self would, less that")
	check("ALREADY KNEW" in tell.call(good, "a sighting of someone good"), "about someone good it keeps its good self's true reason")


## Evil breaking from its good self over a case put again (Seneschal and Beadle, Dec 24): it answers in full and gives a
## reason, as good listeners do, unless its good self would say "same as before". Again a stand-in for its good self.
func _again() -> void:
	var g = load("res://game/game.gd").new()
	g.new_case(100001, 10)
	var w = g.w
	var mate = w.by_id[w.demon_id]   # worth breaking cover for
	var evil = w.npcs.filter(func(n): return n.is_evil() and n != mate and Presentations.Dialogue.has_voice(n.id))[0]
	var good = w.npcs.filter(func(n): return not n.is_evil())[0]
	var seer: Dictionary = {"kind": "cards", "cards": ["seer"], "up": true, "about": [VIEW.cards[0].merged({"source": good.id}, true)]}
	var again: Dictionary = {"same": false}
	w.workshop_present = func(n, _card, _targets, _direction, _venue, _speak):
		return {"lines": [{"speaker": n.id, "name": n.name, "text": "MINE."}], "facts": [], "agreement": 0.0, "repeated": false, "workshop": true, "assessment": {},
			"causes": {"up": {}, "down": {}, "held": {"up": seer, "down": {}}}, "dialogue": {"kind": "argument", "key": "k", "facts": [], "stance": "accept", "claim": "c",
			"target_id": mate.id, "special": "canon", "voiced_text": "MINE.", "voiced_reply_key": "present_accept_open", "voiced_named": [], "voiced_vote": "", "same_again": again.same}}
	# What it says each time it breaks from its good self: `heard` is how often it has heard this case.
	var said := func(heard: bool) -> Dictionary:
		var out: Dictionary = {}
		for i in range(5):
			evil.heard.clear()
			var card: Dictionary = {"n": 1, "kind": "deduction", "text": "a case, telling %d" % i, "supports": [], "conclusion": {"type": "evil", "a": mate.id}}
			if heard:
				Reply.evaluate(w, evil, card, [], 0.75, false)
			w.dlog.entries.clear()
			var res: Dictionary = Reply.evaluate(w, evil, card, [], 0.75, true)
			var log: Array = w.dlog.entries.filter(func(e): return e.type == "argument_stance")
			if not log.is_empty() and log[-1].data.override and log[-1].data.stance == "partial":
				out[str(res.lines[0].text)] = bool(log[-1].data.gave_reason)
		return out
	var first: Dictionary = said.call(false)
	var second: Dictionary = said.call(true)
	print("  first: %s\n  again: %s" % [first, second])
	check(first.size() > 0 and not first.values().has(true), "a new case its good self saw nothing in gives it no reason")
	check(second.size() > 0 and not second.values().has(false), "put again, it names what the case already counted for")
	again.same = true
	var same: Dictionary = said.call(true)
	print("  same: %s" % same)
	check(same.size() > 0 and not same.values().has(true) and same.keys().all(func(t): return not second.has(t)), "\"same as before\" when its good self would say so, with no reason")
