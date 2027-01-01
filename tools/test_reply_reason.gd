## Why a case moved its listener, for the reply (workshop/reply_reason.gd; Michael, Dec 23): the main cause or the two
## that count together, movements only when they were it, and nothing when there's nothing clear to name.
##   godot --headless --path . --script res://tools/test_reply_reason.gd
extends SceneTree
const Reason = preload("res://workshop/reply_reason.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const C = preload("res://sim/content.gd")
const Reply = preload("res://sim/presentation_reply.gd")
const Mind = preload("res://sim/mind.gd")
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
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
	_places()
	_clashes()
	_override()
	_teammate()
	_again()
	_real()
	print("Reply reason: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A Town Hall record and a Lookout can be what did it, and are named for what they are (Michael, Jan 1; playtest 54238: Odette named her own reading
## when it was the record, and "your sighting of Bartholomew" when it was that Jory stayed in).
func _places() -> void:
	var view: Dictionary = {"cards": [{"id": "hall", "kind": "town_hall", "source": "player", "night": -1, "data": {"roles": ["rumormonger", "gravedigger"]}},
		{"id": "quiet", "kind": "coverage", "source": "player", "night": 2, "block": "docks"}] + VIEW.cards}
	for id in ["hall", "quiet"]:
		check(Reason.of(_conn({}), _conn({id: [[id, "home"], 1.0], "seer": [["seer"], 0.1]}), view, "x", 0.3, [id, "seer"]).cards == [id], "%s did it, and is named" % id)
	var g = Seeds.search_deal(func(t): return {"n": t.w.npcs[0]}).g
	g.w.day = 4
	var ids: Array = g.w.npcs.map(func(n): return n.id)
	var phrase := func(card: Dictionary) -> String: return Presentations._cause_phrase(g.w, ids[0], card)
	check(phrase.call(view.cards[0]) == "the Town Hall's record", "the record")
	var saw: Dictionary = {"kind": "sighting", "source": "player", "subjects": [ids[1]], "night": 3, "block": "docks", "complete": true}
	check(phrase.call(saw) == "your lookout on the Docks last night", "a Lookout, by its place: %s" % phrase.call(saw))
	check(phrase.call(view.cards[1].merged({"night": 3}, true)) == "your lookout on the Docks last night", "the same when it saw nobody")
	check(phrase.call(saw.merged({"complete": false}, true)) == "your sighting of %s last night" % g.w.by_id[ids[1]].name, "anything else you saw, by whom")
	check(phrase.call(saw.merged({"source": ids[2], "complete": false}, true)).begins_with(g.w.by_id[ids[2]].name + "'s sighting of"), "and someone else's sighting, by theirs")


## Two cards that count together because they contradict each other are worded so, not as "the two together" (Michael, Dec 30; the test for
## it is Lantern's: a teller looks worse for the pair, though the other card isn't about them).
func _clashes() -> void:
	var clash := func(leans: Dictionary, cited: Array, view: Dictionary = VIEW, before: Dictionary = _conn({})) -> bool:
		var after: Dictionary = _conn({})
		after.cases.lean = leans
		var got: Dictionary = Reason.of(before, after, view, "x", 0.3 * signf(leans.x), cited)
		check(got.kind == "together" and got.cards.size() == 2, "two cards, taken together")
		return got.get("clash", false)
	check(clash.call({"x": 1.0, "a": 0.6}, ["seer", "dowse"]), "a teller who looks worse for the pair: they clash")
	check(clash.call({"x": 1.0, "b": 0.6}, ["seer", "dowse"]), "whichever teller it is")
	check(not clash.call({"x": 1.0, "a": 0.3, "b": -0.4}, ["seer", "dowse"]), "a little worse isn't enough")
	check(not clash.call({"x": 1.0, "a": -0.6, "b": -0.6}, ["seer", "dowse"]), "two that back each other up don't")
	check(clash.call({"x": -1.0, "a": 0.6}, ["seer", "dowse"]), "the same when it clears someone")
	check(not clash.call({"x": 1.0, "a": 0.9}, ["seer", "saw1"]), "nor one person's two accounts")
	var about: Dictionary = VIEW.duplicate(true)
	about.cards[1]["data"] = {"group": ["a", "x"]}
	check(not clash.call({"x": 1.0, "a": 0.9}, ["seer", "dowse"], about), "nor a teller the other card is about, who could look worse for that alone")
	about.cards[1].erase("data")
	about.cards[1]["who"] = "a"
	check(not clash.call({"x": 1.0, "a": 0.9}, ["seer", "dowse"], about), "wherever the card names them")
	var known: Dictionary = _conn({})
	known.cases.lean = {"a": 0.5}
	check(not clash.call({"x": 1.0, "a": 0.6}, ["seer", "dowse"], VIEW, known), "only what this case added counts")
	var g = Seeds.search_deal(func(t): return {"n": t.w.npcs[0]}).g
	var ids: Array = g.w.npcs.map(func(n): return n.id)
	var reason: Dictionary = {"kind": "together", "up": true, "clash": true, "about": [{"kind": "claim", "source": ids[1], "role": "seer"}, {"kind": "claim", "source": ids[2], "role": "warden"}]}
	var voice: Dictionary = preload("res://sim/dialogue_voices.gd").VOICES[ids[0]]
	var cause: String = Presentations._cause_phrase(g.w, ids[0], reason.about[0])
	var second: String = Presentations._cause_phrase(g.w, ids[0], reason.about[1])
	check(Presentations._reason_line(g.w, ids[0], reason, true) == voice.reason_clash.format({"cause": cause, "second": second}), "said as a clash: %s" % Presentations._reason_line(g.w, ids[0], reason, true))
	check(Presentations._reason_line(g.w, ids[0], reason, false) == voice.reason_two_against.format({"cause": cause, "second": second}), "one that points the other way says that instead")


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

## A fresh deal with the cast these need, by its setup alone: a Minion with a voice (`evil`), the Demon beside it
## (`mate`), another Minion (`minion`), and no Scion ready to take over, which would make the Demon worth less to
## evil. {} when none is found.
func _cast() -> Dictionary:
	return Seeds.search_deal(func(g):
		var evils: Array = g.w.npcs.filter(func(n): return n.is_evil() and n.id != g.w.demon_id)
		var voiced: Array = evils.filter(func(n): return Presentations.Dialogue.has_voice(n.id))
		if voiced.is_empty() or evils.size() < 2 or Evil.scion_fallback_active(g.w):
			return {}
		return {"evil": voiced[0], "mate": g.w.by_id[g.w.demon_id], "minion": evils.filter(func(n): return n != voiced[0])[0],
			"good": g.w.npcs.filter(func(n): return not n.is_evil())[0]}, 10)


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
	var cast: Dictionary = _cast()
	check(not cast.is_empty(), "a deal with two Minions, one with a voice, and no Scion ready")
	if cast.is_empty():
		return
	var g = cast.g
	var evil = cast.evil
	var other = cast.good
	var causes: Dictionary = {"up": Reason.toward(none, both, VIEW, "x", true, fresh), "down": {}}
	var said := func(stance: String, already: bool, why: Dictionary) -> String:
		return str(Presentations.render_evil_override(g.w, evil, {"type": "evil", "a": other.id}, stance, already, false, "town", "canonical", {}, why).text)
	check(said.call("accept", false, causes).length() > said.call("accept", false, {}).length() and "Seer" in said.call("accept", false, causes), "an evil accept says why: %s" % said.call("accept", false, causes))
	check(said.call("reject", false, causes) == said.call("reject", false, {}) and said.call("accept", true, causes) == said.call("accept", true, {}), "a refusal, or \"already thought so\", doesn't")


## Evil taking up its good self's answer about a teammate drops "something I already knew" (Beadle, Dec 24), before the
## town and in private; an override in private says why. The good self's answer is a stand-in (w.workshop_present), so
## what's tested is what evil does with it: a town where the real one lands on each cause can't be searched for.
func _teammate() -> void:
	var cast: Dictionary = _cast()
	if cast.is_empty():
		return   # _override has failed on it already
	var w = cast.g.w
	var mate = cast.mate
	var evil = cast.evil
	var good = cast.good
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
	# The draw is held at each end, and whether it breaks cover follows from who the case is about: a Minion isn't worth
	# it, the Demon is.
	for draw in [0.0, 0.99]:
		w.decision_draw_override = func(_d, _p, _who, _topic, _target, _event, _draw, _n): return draw
		var kept_line: String = tell.call(cast.minion, "a sighting, told at %.2f" % draw)
		check(_broke(w, evil) == false and kept_line == "MOVED.", "keeping cover over a Minion, it says what its good self would, less what it knew: %s" % kept_line)
		var broke_line: String = tell.call(mate, "a sighting, told at %.2f" % draw)
		check(_broke(w, evil) and "Seer" in broke_line and not ("ALREADY KNEW" in broke_line), "breaking it for the Demon, half persuaded, it names the case's card: %s" % broke_line)
	w.decision_draw_override = Callable()
	check("ALREADY KNEW" in tell.call(good, "a sighting of someone good"), "about someone good it keeps its good self's true reason")


## Whether `n`'s last choice to break cover was yes.
static func _broke(w, n) -> bool:
	var log: Array = w.dlog.entries.filter(func(e): return e.type == "think" and e.data.get("topic", "") == "override" and e.actor == n.id)
	return not log.is_empty() and bool(log[-1].data.get("override", false))


## Evil breaking from its good self over a case put again (Seneschal and Beadle, Dec 24): it answers in full and gives a
## reason, as good listeners do, unless its good self would say "same as before". Again a stand-in for its good self.
func _again() -> void:
	var cast: Dictionary = _cast()
	if cast.is_empty():
		return
	var w = cast.g.w
	var mate = cast.mate   # worth breaking cover for
	var evil = cast.evil
	var good = cast.good
	var seer: Dictionary = {"kind": "cards", "cards": ["seer"], "up": true, "about": [VIEW.cards[0].merged({"source": good.id}, true)]}
	var again: Dictionary = {"same": false}
	w.workshop_present = func(n, _card, _targets, _direction, _venue, _speak):
		return {"lines": [{"speaker": n.id, "name": n.name, "text": "MINE."}], "facts": [], "agreement": 0.0, "repeated": false, "workshop": true, "assessment": {},
			"causes": {"up": {}, "down": {}, "held": {"up": seer, "down": {}}}, "dialogue": {"kind": "argument", "key": "k", "facts": [], "stance": "accept", "claim": "c",
			"target_id": mate.id, "special": "canon", "voiced_text": "MINE.", "voiced_reply_key": "present_accept_open", "voiced_named": [], "voiced_vote": "", "same_again": again.same}}
	# Drawn to half-agree (PresentationReply._evil_mask), where its good self accepts: `heard` is whether it has had this case.
	w.decision_draw_override = func(_d, _p, _who, _topic, _target, _event, _draw, _n): return 0.99
	var said := func(heard: bool) -> Dictionary:
		evil.heard.clear()
		var card: Dictionary = {"n": 1, "kind": "deduction", "text": "a case", "supports": [], "conclusion": {"type": "evil", "a": mate.id}}
		if heard:
			Reply.evaluate(w, evil, card, [], 0.75, false)
		w.dlog.entries.clear()
		var res: Dictionary = Reply.evaluate(w, evil, card, [], 0.75, true)
		var log: Array = w.dlog.entries.filter(func(e): return e.type == "argument_stance")
		return {"text": str(res.lines[0].text), "broke": log[-1].data.override and log[-1].data.stance == "partial", "why": log[-1].data.gave_reason}
	var first: Dictionary = said.call(false)
	check(first.broke and not first.why, "a new case its good self saw nothing in gives it no reason: %s" % first.text)
	var second: Dictionary = said.call(true)
	check(second.broke and second.why and "Seer" in second.text, "put again, it names what the case already counted for: %s" % second.text)
	again.same = true
	var same: Dictionary = said.call(true)
	check(same.broke and not same.why and same.text != second.text and same.text != first.text, "\"same as before\" when its good self would say so, with no reason: %s" % same.text)
	_claims_doubted(w, good, evil)
	_stands_by(cast)
	# A witness's word is theirs, not the word of whoever it's about (Codex on #1400).
	var a = good
	var b = w.npcs.filter(func(n): return n != good and n != evil)[0]
	var word := func(src: String, about: String) -> String: return Presentations._cause_phrase(w, evil.id, {"kind": "alibi", "source": src, "subject": about, "night": 1})
	check(word.call(a.id, b.id).begins_with(a.name) and b.name in word.call(a.id, b.id) and word.call(b.id, b.id).begins_with(b.name), "a witness's alibi: \"%s\"; their own: \"%s\"" % [word.call(a.id, b.id), word.call(b.id, b.id)])


## A claim to a gift or a Burden is worded as a claim, and as a false one when the speaker thinks it is (Michael, Dec 29; playtest 97629).
## The chances are stand-ins for the listener's last judgement: only the wording is under test.
func _claims_doubted(w, good, evil) -> void:
	const Doubt = preload("res://workshop/own_gift_doubt.gd")
	var them = w.npcs.filter(func(n): return n != good and n != evil and not n.is_evil())[0]
	var burden: Dictionary = {"kind": "secret_claim", "source": them.id, "subject": them.id, "data": {"secret_kind": "ill_omened"}}
	var gift: Dictionary = {"kind": "claim", "source": them.id, "role": them.role}
	# Holding the town's one Burden, they know any other claim to one is false. Every kind here is dealt in play; the holder is set by hand
	# so that one town covers all three.
	var was: Array = [good.secret_mod, good.burden_self_known]
	for held in [["marked", true, true], ["ill_omened", true, true], ["", false, false], ["delusional", false, false]]:
		good.secret_mod = held[0]
		good.burden_self_known = held[1]
		var said: String = Presentations._cause_phrase(w, good.id, burden)
		check(("false" in said) == held[2], "a listener carrying '%s' hears it as: %s" % [held[0], said])
	good.secret_mod = ""
	good.burden_self_known = false
	for l in [good, evil]:
		var mind = l.shadow if l.is_evil() else l
		var before = mind.get_meta(Doubt.META) if mind.has_meta(Doubt.META) else null
		for chance in [0.5, 0.6]:
			mind.set_meta(Doubt.META, {"posterior": {them.id: chance}})
			var word: String = "false " if chance > 0.5 else ""
			check(Presentations._cause_phrase(w, l.id, burden) == "%s's %sclaim to be Ill-Omened" % [them.name, word], "%s, %d%% sure they're evil: %s" % [l.name, int(chance * 100), Presentations._cause_phrase(w, l.id, burden)])
			check(Presentations._cause_phrase(w, l.id, gift) == "%s's %sclaim to be the %s" % [them.name, word, C.role_name(them.role)], "and of a gift: %s" % Presentations._cause_phrase(w, l.id, gift))
		mind.set_meta(Doubt.META, {"posterior": {them.id: 0.1}})
		check("false" in Presentations._cause_phrase(w, l.id, {"kind": "claim", "source": them.id, "role": mind.role}), "a claim to the gift they say is their own is false, however good the claimant looks")
		mind.set_meta(Doubt.META, {"posterior": {l.id: 0.9}})
		check(Presentations._cause_phrase(w, l.id, {"kind": "claim", "source": l.id, "role": mind.role}).begins_with("my claim"), "never their own")
		if before == null:
			mind.remove_meta(Doubt.META)
		else:
			mind.set_meta(Doubt.META, before)
	good.secret_mod = was[0]
	good.burden_self_known = was[1]


## A case put again (Beadle, Dec 24): evil gives the answer it gave before, not half-agreement every time, unless its good
## self has changed its mind. The good self's answer is a stand-in again, and the draws are held.
func _stands_by(cast: Dictionary) -> void:
	var w = cast.g.w
	var evil = cast.evil
	var mine: Dictionary = {"stance": "accept"}
	w.workshop_present = func(n, card, _targets, _direction, _venue, _speak):
		return {"lines": [{"speaker": n.id, "name": n.name, "text": "MINE."}], "facts": [], "agreement": 0.0, "repeated": false, "workshop": true, "assessment": {},
			"causes": {}, "dialogue": {"kind": "argument", "key": "k", "facts": [], "stance": mine.stance, "claim": "c", "target_id": card.conclusion.a,
			"special": "canon", "voiced_text": "MINE.", "voiced_reply_key": "present_accept_open", "voiced_named": [], "voiced_vote": "", "same_again": bool(mine.get("same", false))}}
	var stance := func(about, draw: float) -> String:
		w.decision_draw_override = func(_d, _p, _who, _topic, _target, _event, _draw, _n): return draw
		var card: Dictionary = {"n": 1, "kind": "deduction", "text": "a case", "supports": [], "conclusion": {"type": "evil", "a": about.id}}
		return str(Reply.evaluate(w, evil, card, [], 1.0, true).dialogue.stance)
	evil.heard.clear()
	check(stance.call(cast.mate, 0.0) == "reject", "it turns down a case against its Demon")
	check(stance.call(cast.mate, 0.99) == "reject", "and turns it down when it's put again")
	check(stance.call(evil, 0.0) == "reject" and stance.call(evil, 0.99) == "reject", "it never half-agrees to a case against itself put again")
	check(stance.call(cast.minion, 0.99) == "accept", "a Minion isn't worth breaking cover for: its good self's answer")
	mine.stance = "reject"
	check(stance.call(cast.minion, 0.99) == "reject", "and it follows its good self when that changes its mind")
	# Its good self first took a case against its Demon, and evil went along; now it turns it down, which suits evil. The
	# answer kept from before mustn't be taken for what evil wants (the stand-in review of #1410).
	evil.heard.clear()
	mine.stance = "accept"
	stance.call(cast.mate, 0.0)
	for k in evil.dialogue_memory.case_answers:   # injected: as if too exposed to break cover the first time
		evil.dialogue_memory.case_answers[k] = {"stance": "accept", "special": "", "mine": "accept"}
	mine.stance = "reject"
	for g in w.living_good().slice(0, 3):
		w.public_event("accusation", [cast.mate.id], g.id)   # its Demon in danger enough to break cover for
	check(stance.call(cast.mate, 0.0) == "reject", "never breaking cover to agree with a case against its Demon")
	# Heard while it was good, before the curse turned it: `heard`, with no answer given as evil.
	stance.call(evil, 0.0)
	evil.dialogue_memory.erase("case_answers")
	check(stance.call(evil, 0.0) == "reject", "nor does one turned since half-agree to a case against itself it had heard before")
	_review(w, evil, cast, mine)


## The second stand-in review of #1410, each finding a sequence of tellings. `tell` puts one case at a meeting (or in private)
## with the good self's answer and the draw given, and returns the stance and the words.
func _review(w, evil, cast: Dictionary, mine: Dictionary) -> void:
	var demon = cast.mate
	var tell := func(about, good_self: String, draw: float, town: bool = true) -> Dictionary:
		mine.stance = good_self
		w.decision_draw_override = func(_d, _p, _who, _topic, _target, _event, _draw, _n): return draw
		var card: Dictionary = {"n": 1, "kind": "deduction", "text": "a case", "supports": [], "conclusion": {"type": "evil", "a": about.id}}
		var res: Dictionary = Reply.evaluate(w, evil, card, [], 0.75 if town else 1.0, true)
		return {"stance": str(res.dialogue.stance), "text": str(res.lines[0].text)}
	var fresh := func() -> void:
		evil.heard.clear()
		evil.dialogue_memory.erase("case_answers")
		mine.same = false
		w.open_meeting()
	# 1. It breaks cover to turn a case down; put again, its good self comes round to turning it down too.
	fresh.call()
	check(tell.call(demon, "partial", 0.0, false).stance == "reject", "in private it breaks cover to turn down a case against its Demon")
	check(tell.call(demon, "reject", 0.99).stance == "reject", "its good self now turns it down too: it doesn't half-agree instead")
	check(tell.call(demon, "partial", 0.99).stance == "reject", "nor when its good self wavers back to what it thought at first")
	# 2. A half-agreement forced by what it said aloud lasts for that meeting alone.
	fresh.call()
	check(tell.call(demon, "reject", 0.0).stance == "reject", "at a meeting it turns the case down")
	Evil.note_said(w, evil, demon.id, "against")
	var forced: Dictionary = tell.call(demon, "reject", 0.99)
	check(forced.stance == "partial", "having spoken against them since, it half-agrees")
	w.open_meeting()
	check(tell.call(demon, "reject", 0.99).stance == "reject", "the next meeting it turns the case down again")
	# Nor is it kept where its good self has changed its mind, and there's no earlier answer left to stand by (the third review).
	fresh.call()
	check(tell.call(demon, "accept", 0.99, false).stance == "partial", "in private it half-agrees where its good self accepts")
	for k in evil.dialogue_memory.case_answers:   # injected: as if too exposed to break cover the first time
		evil.dialogue_memory.case_answers[k] = {"stance": "accept", "special": "", "mine": "accept"}
	Evil.note_said(w, evil, demon.id, "against")
	check(tell.call(demon, "reject", 0.0).stance == "partial", "its good self now turns it down, but it has spoken against them: it half-agrees")
	w.open_meeting()
	check(tell.call(demon, "reject", 0.0).stance == "reject", "and turns it down at the next meeting")
	# Standing by an answer isn't weighed again: for a Minion not worth breaking cover for now, it keeps to the one it gave.
	fresh.call()
	tell.call(cast.minion, "accept", 0.0, false)
	for k in evil.dialogue_memory.case_answers:   # injected: as if it had been worth it the first time
		evil.dialogue_memory.case_answers[k] = {"stance": "reject", "special": "", "mine": "accept"}
	check(tell.call(cast.minion, "accept", 0.0, false).stance == "reject", "an answer it stands by isn't weighed afresh")
	# 3. Nor does it call that forced answer unchanged, whichever of its answers it takes.
	fresh.call()
	tell.call(demon, "reject", 0.0)
	Evil.note_said(w, evil, demon.id, "against")
	mine.same = true
	var again: Dictionary = tell.call(demon, "reject", 0.99)
	var same_line: String = str(Presentations.render_evil_override(w, evil, {"type": "evil", "a": demon.id}, "partial", false, true, "town", "x", {}).text)
	check(again.stance == "partial" and again.text == forced.text and again.text != same_line, "a forced half-agreement isn't \"the same as before\": %s" % again.text)
	fresh.call()
	tell.call(demon, "accept", 0.0)   # breaks cover to turn it down
	Evil.note_said(w, evil, demon.id, "against")
	mine.same = true
	again = tell.call(demon, "accept", 0.0)
	check(again.stance == "accept" and again.text != "MINE.", "nor its good self's answer, where it gave another before: %s" % again.text)
	# 4. "I'm already convinced" only of what it has agreed to.
	var soul = w.living_good().filter(func(m): return m != cast.good)[0]
	fresh.call()
	check(tell.call(soul, "reject", 0.99, false).stance != "accept", "a case against a good soul, not agreed to")
	var claim: Dictionary = {"type": "evil", "a": soul.id}
	var convinced := func() -> bool: return bool(Reply._evil_mask(w, evil, claim, Reply._agreed_before(evil, claim)).get("already", false))
	check(not convinced.call(), "it isn't already convinced by another like it")
	fresh.call()
	check(tell.call(soul, "accept", 0.0, false).stance == "accept" and convinced.call(), "once it has agreed to one, it is")
	w.decision_draw_override = Callable()
