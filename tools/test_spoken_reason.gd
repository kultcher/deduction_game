## The words someone gives for suspecting someone name what really did it, and change nothing else (Michael, Dec 27;
## docs/playtests/suspicion-journeys.md). sim/spoken_reason.gd, workshop/suspicion_cause.gd.
##   godot --headless --path . --script res://tools/test_spoken_reason.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Spoken = preload("res://sim/spoken_reason.gd")
const Cause = preload("res://workshop/suspicion_cause.gd")
const Meeting = preload("res://sim/mind_meeting.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	_words()
	_town()
	_only_words()
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _card(kind: String, source: String, more: Dictionary = {}) -> Dictionary:
	return {"id": "%s:%s:%s" % [kind, source, str(more)], "kind": kind, "source": source, "subject": source, "subjects": [source], "role": "", "night": 1, "block": "", "data": {}}.merged(more, true)

## Every clause, on hand-made cards: what's said of each kind of statement, and of what it doesn't fit.
func _words() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day3.town")).g
	var w = g.w
	var n = w.by_id["lian"]
	var yes := func(_c): return true
	var said := func(card: Dictionary, beside: Dictionary = {}, told: Callable = yes) -> String:
		return Spoken.clause(w, n, "nisha", {"card": card, "beside": beside, "why": ""}, told)
	var home := _card("alibi", "nisha", {"block": "docks"})
	var watch := _card("report", "nisha", {"role": "nightwatch", "data": {"block": "market", "seen": []}})
	var seen := _card("sighting", "jory", {"subject": "nisha", "subjects": ["nisha"], "block": "docks"})
	var saw_edda := _card("sighting", "nisha", {"subject": "edda", "subjects": ["edda"], "block": "docks"})
	var nobody := _card("report", "nisha", {"role": "monitor", "data": {"block": "docks", "walked": false}})
	var both: String = "they said they were home on the first night, and also that they were keeping watch on the Market"
	check(said.call(home, watch) == both and said.call(watch, home) == both, "two accounts of their own of one night, home first whichever came last")
	check(said.call(home, seen) == "they said they were home on the first night, but Jory saw them out", "home, and seen out")
	check(said.call(home) == "" and said.call(watch) == "", "being home, or at work, is nothing against them alone")
	check(said.call(seen) == "Jory saw them out on the Docks on the first night", "seen out")
	check(said.call(saw_edda, _card("alibi", "jory", {"subject": "edda", "subjects": ["edda"]})) == "they said they saw Edda out on the Docks on the first night, but Jory saw Edda go in, and never come out", "somebody they say was out, and was watched staying in")
	check(Cause._denies(saw_edda, _card("alibi", "jory", {"subject": "edda", "subjects": ["edda"]}), "nisha") and not Cause._denies(saw_edda, _card("sighting", "jory", {"subject": "edda", "subjects": ["edda"], "block": "market"}), "nisha"), "that's a contradiction; being seen in two places isn't")
	check(said.call(saw_edda, _card("alibi", "lian", {"subject": "nisha", "subjects": ["nisha"]})) == "they said they saw Edda out on the Docks on the first night, but I saw them go in that night, and never come out", "what they couldn't have seen from indoors")
	check(said.call(nobody, _card("sighting", "jory", {"subject": "edda", "subjects": ["edda"], "block": "docks"})) == "they said no one passed their house on the first night, but Jory saw Edda out that night", "nobody passed, and somebody did")
	check(said.call(_card("refusal", "nisha")) == "they won't say where they were on the first night", "they won't say")
	var mine := _card("sighting", "lian", {"subject": "edda", "subjects": ["edda"], "block": "market"})
	check(said.call(nobody, mine, func(c): return c.source != "lian") == "they said no one passed their house on the first night, but I've cause to doubt it", "what the speaker hasn't told is only hinted at")
	check(said.call(home, _card("sighting", "jory", {"subject": "nisha", "subjects": ["nisha"]}), func(c): return c.source != "jory") == "", "and somebody else's secret isn't even that")
	# A Lamplighter who has said so walks past every house.
	w.public_claims.append({"who": "lian", "role": "lamplighter", "day": 1})
	n.claim_public = true
	n.claimed_role = "lamplighter"
	check(said.call(nobody) == "they said no one passed their house on the first night, but I walk the lamps past it every night", "a Lamplighter knows better")

	# What eases a mind, and the morning after a curse.
	var eased := func(card: Dictionary) -> String:
		w.workshop_easing = func(_n, _t, _told): return card
		return Spoken.easing(w, n, "nisha")
	check(eased.call(_card("secret_claim", "nisha", {"data": {"secret_kind": "unrequited", "beloved": "fenwick"}})) == "their love for %s explains why they were out" % w.by_id["fenwick"].name, "a love that explains a walk")
	check(eased.call(_card("alibi", "jory", {"subject": "nisha", "subjects": ["nisha"]})) == "Jory watched them go in on the first night, and never come out", "somebody who watched them stay in")
	check(eased.call(_card("report", "odette", {"role": "seer"})) == "Odette's reading speaks for them" and eased.call(_card("report", "lian", {"role": "seer"})) == "my own reading speaks for them", "a reading that clears them")
	w.workshop_cause = func(_n, _t, _aud, _tests, _told, _walked): return {}
	check(Spoken.of(w, n, "nisha", "") == "", "nothing to say, and nothing's said")
	w.public_event("curse", ["agnes"], "agnes")
	check(Spoken.of(w, n, "nisha", "") == Spoken.TURNED and Spoken.of(w, n, "nisha", "I trust my own eyes") == "I trust my own eyes", "after a curse, a doubt with no reason of its own is put down to it")
	w.day += 2
	check(Spoken.of(w, n, "nisha", "") == "", "but not for long")

## Playtest 84166, Day 2: Nisha said they were home, and Jory's watch saw them out.
func _town() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day2.town")).g
	var w = g.w
	for id in ["lian", "fenwick", "edda", "odette"]:
		var n = w.by_id[id]
		w.workshop_refresh.call(n)
		var why: String = Meeting.citable_reason(w, n, "nisha", "town")
		var words: String = Meeting._spoken(w, n, w.by_id["nisha"], why)
		check(words == "they said they were home last night, but Jory saw them out", "%s names both halves (\"%s\")" % [id, words])
		check(Meeting.citable_reason(w, n, "nisha", "town") == why, "and the reason itself is as it was")
	# Told to nobody, a card is never named.
	var lian = w.by_id["lian"]
	var none: Dictionary = w.workshop_cause.call(lian, "nisha", "nobody", true, func(_c): return false, func(_c): return false)
	check(none.is_empty(), "with nothing told, there's no cause to name")

## The same game with the new words and with the old: every decision, belief, card and draw the log keeps is the same.
func _only_words() -> void:
	var played := 0
	for seed_v in range(700, 720):
		if played == 1:
			break
		var on: Array = _play(seed_v, true)
		if on.is_empty():
			continue   # over before its third day
		played += 1
		var off: Array = _play(seed_v, false)
		Spoken.enabled = true
		check(on[0] == off[0] and on[0].size() > 100, "seed %d: the same game, entry by entry (%d of them)" % [seed_v, on[0].size()])
		check(on[1] == off[1], "and the same minds and dice at the end")
	check(played == 1, "a game got that far")

func _play(seed_v: int, words: bool) -> Array:
	Spoken.enabled = words
	var g = FixtureSeeds.play_to_meeting(seed_v, 3, 7)
	if g == null:
		return []
	# All but what was said: a command's text, and the log's note of whether an accusation gave a reason.
	return [g.w.dlog.entries.map(func(e): return [e.type, e.actor, e.target, e.data if not e.type in ["player_command", "accusation_line"] else {}]), g.w.state_digest()]
