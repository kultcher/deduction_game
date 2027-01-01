## Lie-about-me part 3 (docs/design/lied_about_me.md 3a): a sighting told the town that puts
## someone out on a night it spent at home is answered on the spot. The victim moves up to speak
## next, rebuts in Herald's words, and its home alibi for that night is heard by the town. Once per
## liar and night; nothing when it really was out; evil answers where its account says home, or,
## truly seen out with no account yet, when it chooses to lie (Michael, Dec 6).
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
	var nw: Dictionary = {"kind": "info", "role": "nightwatch", "source": liar.id, "day": 1, "subject": [v3.id], "data": {"block": "docks", "who": v3.id, "out": true}, "text": "x"}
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
	# Truly seen out, with no account of that night yet (Michael, Dec 6): it decides on the spot,
	# lie or stonewall with the usual weights. Bold, it mostly calls it a lie; guarded, mostly not.
	var rebut_rate = func(conf: float, priv: float) -> int:
		ev.traits["confidence"] = conf
		ev.traits["privacy"] = priv
		var hits: int = 0
		for i in 200:
			ev.dialogue_memory.erase("fresh_cover:1")
			var st4: Dictionary = {"i": 0, "speakers": w.living(), "reactive": {}, "interjected": {}, "spoke_ids": {}, "substantive_turns": 0}
			MM._queue_reactions(w, st4, liar, [_sighting(liar, ev, 1)])
			if st4.get("rebut", {}).has(ev.id):
				hits += 1
		return hits
	var bold_n: int = rebut_rate.call(1.0, 0.0)
	var shy_n: int = rebut_rate.call(0.0, 1.0)
	check(bold_n > 120, "evil truly seen out, bold, mostly calls the sighting a lie (%d/200)" % bold_n)
	check(shy_n < 80 and shy_n < bold_n, "and guarded, mostly leaves it to its defences (%d/200)" % shy_n)
	# The choice stands for that night: decided against, a later sighting of the same night isn't rebutted.
	ev.dialogue_memory["fresh_cover:1"] = false
	var st8: Dictionary = {"i": 0, "speakers": w.living(), "reactive": {}, "interjected": {}, "spoke_ids": {}, "substantive_turns": 0}
	MM._queue_reactions(w, st8, liar, [_sighting(liar, ev, 1)])
	check(not st8.get("rebut", {}).has(ev.id), "once it chose not to, it doesn't for that night later")
	# Decided for: it rebuts, the lie is logged with its reason, and the night is one it lied about.
	ev.dialogue_memory["fresh_cover:1"] = true
	var st9: Dictionary = {"i": 0, "speakers": w.living(), "reactive": {}, "interjected": {}, "spoke_ids": {}, "substantive_turns": 0}
	MM._queue_reactions(w, st9, liar, [_sighting(liar, ev, 1)])
	var l9: Array = []
	var f9: Array = []
	MM._rebut_lies(w, st9, ev, l9, f9)
	check(l9.size() == 1 and 1 in ev.lied_nights, "decided for, it rebuts and counts the night as one it lied about")
	check(str(ev.dialogue_memory.get("night_accounts", {}).get("1", {}).get("kind", "")) == "alibi", "and its home alibi becomes its account of that night")
	# Two people saw it on the same night: "that was a Changeling" answers both, once (Michael, Dec 27; playtest 76676). Its story of having
	# met its own face is injected, as OwnFace makes it.
	ev.dialogue_memory.erase("night_accounts")
	ev.dialogue_memory["fresh_cover:1"] = true
	for k in ev.dialogue_memory.keys().filter(func(x): return str(x).begins_with("rebutted:")):
		ev.dialogue_memory.erase(k)
	ev.beliefs.append({"kind": "own_face", "who": ev.id, "loc": "", "block": ev.home_block, "day": 1, "phase": C.NIGHT, "how": "window", "fake": true})
	var st10: Dictionary = {"i": 0, "speakers": w.living(), "reactive": {}, "interjected": {}, "spoke_ids": {}, "substantive_turns": 0}
	for seer in [goods[3], goods[4]]:
		MM._queue_reactions(w, st10, seer, [_sighting(seer, ev, 1)])
	check(st10["rebut"][ev.id].size() == 2, "two people saw it that night")
	var l10: Array = []
	var f10: Array = []
	MM._rebut_lies(w, st10, ev, l10, f10)
	check(l10.size() == 1 and f10.size() == 1 and "Changeling" in _text(l10), "it blames the Changeling once for both (%d lines): %s" % [l10.size(), _text(l10)])
	print("Lie rebuttal (public): %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
