## Lie-about-me part 3 (docs/design/lied_about_me.md 3a): a sighting told the town that puts
## someone out on a night it spent at home is answered on the spot. The victim moves up to speak
## next, rebuts in Herald's words, and its home alibi for that night is heard by the town. Once per
## liar and night; nothing when it really was out; evil answers only where its account says home.
##   godot --headless --path . --script res://tools/test_lied_rebuttal.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const MM = preload("res://sim/mind_meeting.gd")
const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _sighting(liar, v, nd: int) -> Dictionary:
	return {"kind": "sighting", "source": liar.id, "subject": [v.id], "day": nd, "phase": C.NIGHT, "block": "docks", "text": "x"}

func _text(lines: Array) -> String:
	return " ".join(PackedStringArray(lines.map(func(x): return str(x.get("text", x)) if x is Dictionary else str(x))))

func _init() -> void:
	var g := Game.new()
	g.detailed_logging = false
	g.new_case(FixtureSeeds.SEEDS_FROM, 10)
	var w = g.w
	w.day = 2
	var goods: Array = w.living_good()
	var v = goods[0]
	var liar = goods[1]
	v.history[w.time_key(1, C.NIGHT)] = "home:" + v.home_block
	v.history[w.time_key(0, C.NIGHT)] = "night:docks"
	var st: Dictionary = {"i": 0, "speakers": w.living(), "reactive": {}, "interjected": {}, "spoke_ids": {}, "substantive_turns": 0}
	MM._queue_reactions(w, st, liar, [_sighting(liar, v, 1)])
	check(st.get("rebut", {}).has(v.id), "a sighting of it out on a night it spent at home queues its rebuttal")
	check(st["speakers"].find(v) == 0, "and it moves up to speak next")
	var lines: Array = []
	var facts: Array = []
	MM._rebut_lies(w, st, v, lines, facts)
	check(lines.size() == 1 and _text(lines) != "" and not ("on last night" in _text(lines)), "it answers before the town: %s" % _text(lines))
	var alibis: Array = facts.filter(func(f): return f.get("kind", "") == "alibi" and f.get("home", false) and int(f.get("day", -1)) == 1 and f.get("source", "") == v.id)
	check(alibis.size() == 1 and bool(alibis[0].get("public", false)), "its home alibi for that night goes public")
	var heard: bool = goods[2].ledger.keys().any(func(k): return str(k).begins_with("podium:%s:" % v.id))
	check(heard, "and the town hears it as testimony")
	var rec: Array = goods[2].heard_statements.filter(func(r): return str(r.get("public_stmt", {}).get("source", "")) == v.id)
	check(not rec.is_empty() and not rec.any(func(r): return bool(r.get("is_false", false))), "and each listener records it as a true statement, for a Psychologist (%s)" % str(rec))
	# Already spoken and already interjected once: a new lie about it still gets it a turn (Codex on #761).
	var v2 = goods[5]
	v2.history[w.time_key(1, C.NIGHT)] = "home:" + v2.home_block
	var st5: Dictionary = {"i": 3, "speakers": w.living(), "reactive": {}, "interjected": {v2.id: true}, "spoke_ids": {v2.id: true}, "substantive_turns": 0}
	st5["speakers"].erase(v2)
	st5["speakers"].insert(0, v2)
	MM._queue_reactions(w, st5, liar, [_sighting(liar, v2, 1)])
	check(st5["speakers"].find(v2, 1) == 3, "having spoken and interjected already, it still gets a turn to answer a new lie")
	# A Night Watch's report told the town, naming it out on a night it was home (Codex on #763).
	var v3 = goods[6]
	v3.history[w.time_key(1, C.NIGHT)] = "home:" + v3.home_block
	var nw: Dictionary = {"kind": "info", "role": "nightwatch", "source": liar.id, "day": 1, "subject": [v3.id], "data": {"block": "docks", "seen": [v3.id]}, "text": "x"}
	var st7: Dictionary = {"i": 0, "speakers": w.living(), "reactive": {}, "interjected": {}, "spoke_ids": {}, "substantive_turns": 0}
	MM._queue_reactions(w, st7, liar, [nw])
	check(st7.get("rebut", {}).has(v3.id), "a Night Watch report naming it out on a night it was home is answered too")
	check(str(st7.get("rebut", {}).get(v3.id, [{}])[0].get("claim", {}).get("kind", "")) == "nightwatch", "and weighed as a report, not a sighting")
	# Once per liar and night.
	MM._queue_reactions(w, st, liar, [_sighting(liar, v, 1)])
	var l2: Array = []
	var f2: Array = []
	MM._rebut_lies(w, st, v, l2, f2)
	check(l2.is_empty() and f2.is_empty(), "the same lie is answered once")
	# A sighting of a night it really was out: nothing to rebut.
	var st2: Dictionary = {"i": 0, "speakers": w.living(), "reactive": {}, "interjected": {}, "spoke_ids": {}, "substantive_turns": 0}
	MM._queue_reactions(w, st2, liar, [_sighting(liar, v, 0)])
	check(not st2.get("rebut", {}).has(v.id), "a true sighting isn't rebutted by a good NPC")
	# Evil: out that night, but its account says home: it answers as its good self would.
	var ev = w.evil_team()[0]
	ev.history[w.time_key(1, C.NIGHT)] = "night:docks"
	ev.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "home": true, "source": ev.id}}
	var st3: Dictionary = {"i": 0, "speakers": w.living(), "reactive": {}, "interjected": {}, "spoke_ids": {}, "substantive_turns": 0}
	MM._queue_reactions(w, st3, liar, [_sighting(liar, ev, 1)])
	check(st3.get("rebut", {}).has(ev.id), "evil whose account says home rebuts as its good self would")
	# Evil home that night, but out as a claimed Lamplighter on its rounds: its cover says out (Codex on #761).
	ev.history[w.time_key(1, C.NIGHT)] = "home:" + ev.home_block
	ev.dialogue_memory["night_accounts"] = {}
	ev.claimed_role = "lamplighter"
	ev.claim_public = true
	var st6: Dictionary = {"i": 0, "speakers": w.living(), "reactive": {}, "interjected": {}, "spoke_ids": {}, "substantive_turns": 0}
	MM._queue_reactions(w, st6, liar, [_sighting(liar, ev, 1)])
	check(not st6.get("rebut", {}).has(ev.id), "evil out on a claimed walking duty that night doesn't say it was home")
	ev.claimed_role = ""
	ev.claim_public = false
	ev.history[w.time_key(1, C.NIGHT)] = "night:docks"
	ev.dialogue_memory["night_accounts"] = {}
	var st4: Dictionary = {"i": 0, "speakers": w.living(), "reactive": {}, "interjected": {}, "spoke_ids": {}, "substantive_turns": 0}
	MM._queue_reactions(w, st4, liar, [_sighting(liar, ev, 1)])
	check(not st4.get("rebut", {}).has(ev.id), "evil with no home account of that night doesn't")
	print("Lie rebuttal (public): %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
