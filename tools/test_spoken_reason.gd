## The words someone gives for suspecting someone name what really did it, and change nothing else (Michael, Dec 27;
## docs/playtests/suspicion-journeys.md). sim/spoken_reason.gd, workshop/suspicion_cause.gd.
##   godot --headless --path . --script res://tools/test_spoken_reason.gd
extends SceneTree
const C = preload("res://sim/content.gd")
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
	_evil()
	_bluffed_hint()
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
	var watch := _card("report", "nisha", {"role": "nightwatch", "data": {"block": "market", "who": "edda", "out": false}})
	var seen := _card("sighting", "jory", {"subject": "nisha", "subjects": ["nisha"], "block": "docks"})
	var saw_edda := _card("sighting", "nisha", {"subject": "edda", "subjects": ["edda"], "block": "docks"})
	var nobody := _card("report", "nisha", {"role": "monitor", "data": {"block": "docks", "walked": false}})
	var both: String = "they said they were home on the first night, and also that they were keeping watch on the Market"
	check(said.call(home, watch) == both and said.call(watch, home) == both, "two accounts of their own of one night, home first whichever came last")
	# A story that changed: home, and then owned to being out (Michael, Dec 28). Only that way round, and never called their duty (Codex on #1591).
	var told_home := home.merged({"reported_at": {"day": 2, "phase": "morning"}})
	var owned := _card("sighting", "nisha", {"admitted": true, "block": "market", "reported_at": {"day": 2, "phase": "evening"}})
	var changed: String = "they said they were home on the first night, and later owned they'd been out"
	check(said.call(told_home, owned) == changed and said.call(owned, told_home) == changed, "home, and later owned they'd been out")
	check(said.call(home.merged({"reported_at": {"day": 3, "phase": "morning"}}), owned) == "", "not when the walk was owned to first")
	check(said.call(owned, _card("alibi", "jory", {"subject": "nisha", "subjects": ["nisha"]})) == "", "owning to being out isn't seeing themselves out")
	check(said.call(nobody, _card("sighting", "edda", {"admitted": true, "block": "docks"})) == "", "nor is it for somebody else who passed the house, and what was said isn't left hanging")
	var blamed := _card("own_face", "nisha")
	check(said.call(blamed) == "they said the Changeling wore their face on the first night" and said.call(blamed, owned.merged({"source": "edda", "subject": "edda", "subjects": ["edda"]}, true)) == said.call(blamed), "blaming a Changeling stands by itself, whatever is beside it")
	# Anyone may say it, of anyone: whose side either is on doesn't come into it.
	var pairs := 0
	var same := 0
	for speaker in w.npcs:
		for subject in w.npcs:
			if speaker == subject:
				continue
			pairs += 1
			var by := {"source": subject.id, "subject": subject.id, "subjects": [subject.id]}
			same += int(Spoken.clause(w, speaker, subject.id, {"card": told_home.merged(by, true), "beside": owned.merged(by, true), "why": ""}, yes) == changed)
	check(same == pairs and w.npcs.any(func(x): return x.is_evil()), "good and evil both say it, and it's said of both (%d of %d pairs)" % [same, pairs])
	check(said.call(home, _card("sighting", "nisha", {"guard_claim": "edda", "block": "market"})) == "they said they were home on the first night, and also that they were standing guard at someone's door", "a Warden's guard is")
	check(said.call(home, seen) == "they said they were home on the first night, but Jory saw them out", "home, and seen out")
	check(said.call(home) == "" and said.call(watch) == "", "being home, or at work, is nothing against them alone")
	check(said.call(seen) == "Jory saw them out on the Docks on the first night", "seen out")
	check(said.call(saw_edda, _card("alibi", "jory", {"subject": "edda", "subjects": ["edda"]})) == "they said they saw Edda out on the Docks on the first night, but Jory saw Edda go in, and never come out", "somebody they say was out, and was watched staying in")
	check(Cause._denies(saw_edda, _card("alibi", "jory", {"subject": "edda", "subjects": ["edda"]}), "nisha", "docks") and not Cause._denies(saw_edda, _card("sighting", "jory", {"subject": "edda", "subjects": ["edda"], "block": "market"}), "nisha", "docks"), "that's a contradiction; being seen in two places isn't")
	var stayed := _card("alibi", "lian", {"subject": "nisha", "subjects": ["nisha"]})
	check(not Cause._denies(saw_edda, stayed, "nisha", "docks") and Cause._denies(saw_edda, stayed, "nisha", "hill"), "somebody who stayed in can still see their own street from the window, but nobody else's")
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

	# Somebody else known for one passed it too, until they take it back or die (Beadle's review, Dec 28).
	n.claim_public = false
	w.public_claims.append({"who": "edda", "role": "lamplighter", "day": 1})
	var edda_out := _card("sighting", "jory", {"subject": "edda", "subjects": ["edda"], "block": "market", "night": 2})
	var walks: String = "they said no one passed their house on the first night, but Edda walks the lamps past it every night"
	check(said.call(nobody, edda_out) == walks, "a known Lamplighter passed it, whichever night they were seen")
	w.by_id["edda"].alive = false
	check(said.call(nobody, edda_out) != walks, "not once they're dead")
	w.by_id["edda"].alive = true
	w.claims_withdrawn.append({"who": "edda", "was": "lamplighter", "day": 2})
	check(said.call(nobody, edda_out) != walks, "nor once they've taken it back")

	# What eases a mind, and the morning after a curse.
	var eased := func(card: Dictionary) -> String:
		w.workshop_easing = func(_n, _t, _told): return card
		return Spoken.easing(w, n, "nisha")
	check(eased.call(_card("secret_claim", "nisha", {"data": {"secret_kind": "unrequited", "beloved": "fenwick"}})) == "their love for %s explains why they were out" % w.by_id["fenwick"].name, "a love that explains a walk")
	check(eased.call(_card("alibi", "jory", {"subject": "nisha", "subjects": ["nisha"]})) == "Jory watched them go in on the first night, and never come out", "somebody who watched them stay in")
	# Not of a night no Demon here walks (playtest 79944).
	var in_then := func(night: int, demons: Array) -> String:
		var was: Array = w.case_script.demons
		w.case_script.demons = demons
		var out: String = eased.call(_card("alibi", "jory", {"subject": "nisha", "subjects": ["nisha"], "night": night}))
		w.case_script.demons = was
		return out
	check(in_then.call(0, ["demon"]) == "" and in_then.call(0, ["vindictus"]) == "", "nobody is trusted for staying in the night before the Demonologist came, when no Demon walked")
	check(in_then.call(0, ["demon", "breathstealer"]) != "", "unless one on the script silences, and did")
	check(in_then.call(1, ["daykiller"]) == "" and in_then.call(1, ["demon", "daykiller"]) != "", "nor on any night of a Hexer's, if it can only be a Hexer")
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

## A blank says nothing about whose side they're on (Beadle's review, Dec 28): a reason carelessly left out stays out for everyone, and evil with no
## lie to tell has its good self's.
func _evil() -> void:
	var g = null
	var n = null
	var t = null
	for seed_v in range(700, 720):
		g = FixtureSeeds.play_to_meeting(seed_v, 2, 7)
		if g == null:
			continue
		for e in g.w.living().filter(func(x): return x.is_evil()):
			for x in g.w.living().filter(func(y): return y != e):
				if n == null and _plain(Meeting.citable_reason(g.w, e, x.id, "town")):
					n = e
					t = x
		if n != null:
			break
	check(n != null, "(fixture) an evil speaker whose good self has a reason against somebody")
	if n == null:
		return
	var w = g.w
	var good: String = Meeting.citable_reason(w, n, t.id, "town")
	n.traits["insight"] = 1.0   # never careless
	var dice: int = w.rng.state
	var borrowed: String = Meeting._spoken(w, n, t, "")
	var good_words: String = borrowed
	check(borrowed != "" and borrowed == Meeting._spoken(w, n, t, good, "town", good), "evil with none of its own gives its good self's (\"%s\")" % borrowed)
	check(Meeting._spoken(w, n, t, "a lie of its own", "town", "a lie of its own") == "a lie of its own", "and its own lie as it is")
	check(Meeting._spoken(w, n, t, "", "town", good) == "", "one it left out stays out")
	n.traits["insight"] = 0.5
	var seed_was = w.seed_value
	var left_out: int = range(400).filter(func(i):
		w.seed_value = i
		return Spoken.careless(w, n, t.id)).size()
	w.seed_value = seed_was
	check(left_out > 60 and left_out < 140, "of middling insight, it leaves a borrowed one out about a quarter of the time, as Evil.cite does (%d of 400)" % left_out)
	n.traits["insight"] = 0.0
	w.seed_value = range(400).filter(func(i):
		w.seed_value = i
		return Spoken.careless(w, n, t.id))[0]
	check(Meeting._spoken(w, n, t, "") == "" and Meeting._spoken(w, n, t, "", "town", "", false) == good_words, "but never where good people don't, as when asking for a lookout")
	w.seed_value = seed_was
	check(w.rng.state == dice, "and the game's own dice don't move")
	for l in w.living().filter(func(x): return not x.is_evil() and x != t):
		var had: String = Meeting.citable_reason(w, l, t.id, "town")
		if had != "":
			check(Meeting._spoken(w, l, t, "", "town", had) == "", "%s, who's good: one left out stays out too" % l.id)
			break
	# Nominating on a borrowed reason, it isn't recalled again in the next line, but it's still what they cited.
	var Nomination = load("res://sim/mind_nomination.gd")
	var public_whys: Array = Nomination.case_against(w, n, t.id).filter(func(x): return x["kind"] == "public").map(func(x): return str(x["why"]))
	check(not public_whys.is_empty(), "(fixture) that reason is a public one")
	if public_whys.is_empty():
		return
	var top: String = public_whys[0]
	var hearer = w.living().filter(func(x): return not x.is_evil() and x != t)[0]
	var recalled: Array = []
	var cited: Array = []
	for said in ["", top]:
		var case: Dictionary = Nomination.nomination_case(w, n, t, "", said)
		recalled.append(case["lines"].filter(func(x): return top.trim_suffix(".").to_lower() in str(x.get("text", "")).to_lower()).size())
		var heard: Array = hearer.workshop_state.get("connections", {}).get("nominations", []).filter(func(c): return c.presenter == n.id and c.target == t.id)
		cited.append(heard[-1].cards if not heard.is_empty() else [])
	check(recalled == [1, 0], "a nominator doesn't say the same reason twice running (\"%s\": %s)" % [top, recalled])
	check(cited[0] == cited[1] and not cited[0].is_empty(), "and the town remembers the same cards cited")

## "But I've cause to doubt it", from someone who'd have walked past that house: good by their real walk, evil only by the gift it's bluffing
## (Michael, Dec 28: "Let evil bluff it"). Injected: where each was on the night, evil's bluff and its made-up report, so each ground is seen alone.
func _bluffed_hint() -> void:
	var g = FixtureSeeds.play_to_meeting(700, 2, 7)
	var w = g.w
	var evil = w.living().filter(func(x): return x.is_evil())[0]
	var good = w.living().filter(func(x): return not x.is_evil())[0]
	var night: int = w.day - 1
	var there: String = C.BLOCKS.keys().filter(func(b): return not b in [evil.home_block, good.home_block])[0]
	var quiet := _card("report", "nobody", {"role": "monitor", "night": night, "data": {"block": there, "walked": false}})
	var hint := func(n) -> String: return Spoken._own_walk(w, n, quiet)
	for n in [evil, good]:
		n.claim_public = false
		n.claimed_role = ""
		n.dialogue_memory.erase("night_accounts")
	var walked := func(n, block: String) -> void: n.history[w.time_key(night, C.NIGHT)] = ("night:" if block != n.home_block else "home:") + block
	var bluffs := func(role: String, block: String = "") -> void:
		w.evil_plan["bluffs"][evil.id] = role
		evil.info_log = evil.info_log.filter(func(e): return int(e.get("day", -1)) != night)
		if block != "":
			evil.info_log.append({"role": role, "day": night, "phase": C.NIGHT, "fake": true, "shared": false, "data": {"block": block, "who": good.id, "out": false}})

	walked.call(good, there)
	check(hint.call(good) == Spoken.UNTOLD, "a good soul who walked past has cause to doubt it")
	walked.call(good, good.home_block)
	check(hint.call(good) == "", "one who stayed in hasn't")

	# Evil's real walk is never the ground, whatever it's bluffing.
	walked.call(evil, there)
	for role in ["seer", "monitor", "warden", "confessor", "medium", "nightwatch"]:
		bluffs.call(role)
		evil.warden_log[str(night)] = w.living().filter(func(x): return x != evil)[0].id
		check(hint.call(evil) == "", "evil out there for real, bluffing %s with nothing made up for that night, says nothing" % role)
	evil.warden_log.erase(str(night))
	for role in ["nightwatch"]:
		bluffs.call(role, evil.home_block)
		check(hint.call(evil) == "", "nor bluffing %s with its watch kept elsewhere" % role)

	# Its bluff is, wherever it really was; and then the words are a good soul's.
	walked.call(good, there)
	for role in ["nightwatch"]:
		bluffs.call(role, there)
		for real in [there, evil.home_block]:
			walked.call(evil, real)
			check(hint.call(evil) == hint.call(good), "bluffing a %s who'd have passed it, evil says what a good walker does (really %s)" % [role, "there" if real == there else "at home"])
		var duty: Dictionary = C.role_def(role).night_duty_alibi(w, evil, night, false, evil.home_block, load("res://sim/mind.gd"), C.block_name)
		check(str(duty.fact.block) == there, "asked about that night, it answers from the same made-up report")
	bluffs.call("lamplighter")
	check(hint.call(evil) == hint.call(good), "and so for a bluffed Lamplighter, whose round goes past every house")
	evil.dialogue_memory["night_accounts"] = {str(night): {"kind": "alibi", "home": true}}
	check(hint.call(evil) == "", "but not once it has said it was home that night")
	evil.claim_public = true
	evil.claimed_role = "lamplighter"
	check(hint.call(evil) == "", "nor when its Lamplighter claim is public")
	evil.dialogue_memory.erase("night_accounts")
	check(hint.call(evil) == "but I walk the lamps past it every night", "which it otherwise says outright")
	good.dialogue_memory["night_accounts"] = {str(night): {"kind": "alibi", "home": true}}
	check(hint.call(good) == "", "and a good walker who said they were home keeps quiet too")

func _plain(why: String) -> bool:
	return why != "" and not why.begins_with("my own")   # a gift it hasn't claimed isn't cited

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
