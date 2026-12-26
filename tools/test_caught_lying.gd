## "Caught lying about me" (Michael, Nov 21; BACKLOG "Rapport and Warden-credit leftovers" (a)).
## Told something about itself that its own knowledge proves false (a sighting of it out on a
## night it spent at home, or a reading that names it alone as evil when it's good), an NPC
## trusts the teller less, by the public-accusation loss. Only the teller, never a relayer, and
## never a source hidden by passing on (Michael, Nov 28);
## once per teller and claim; only what it knows is false.
extends SceneTree
const Game = preload("res://game/game.gd")
const Social = preload("res://sim/social.gd")
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const LieGuilt = preload("res://sim/lie_guilt.gd")
const Press = preload("res://sim/mind_press.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _caught_entries(w, me, t) -> Array:
	return w.dlog.entries.filter(func(x): return x["type"] == "npc_trust" and x["actor"] == me.id and x["target"] == t.id and x.get("data", {}).get("why", "") == "caught_lying")

func _caught(w, me, t) -> int:
	return _caught_entries(w, me, t).size()

func _drop(w, me, t) -> Array:
	return _caught_entries(w, me, t).map(func(x): return snappedf(float(x["data"]["from"]) - float(x["data"]["to"]), 0.01))

func _init() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(54875, 10)
	var w = g.w
	w.day = 2
	var goods: Array = w.living_good()
	var me = goods[0]
	var teller = goods[1]
	var relayer = goods[2]
	me.history[w.time_key(1, C.NIGHT)] = "home:" + me.home_block
	me.history[w.time_key(0, C.NIGHT)] = "night:market"
	me.npc_trust[teller.id] = 0.6
	me.npc_trust[relayer.id] = 0.6
	var loss: float = Tuning.Social.TRUST_ACCUSED_ME
	# A sighting of it on a night it was home, told to it. (Each private share also moves the
	# teller's rapport by the gossip bond, so the logged reasons are what's compared.)
	Social._deliver(w, teller, me, {"kind": "sighting", "about": me.id, "block": "market", "day": 1, "from": teller.id, "key": "sighting:%s:1" % me.id})
	_check(_caught(w, me, teller) == 1, "told it was out on a night it spent at home, it trusts the teller less")
	# Lied about to its face (Michael, Nov 30): trust *= 1 - 0.95 * guilt, never less than the old loss.
	# The guilt as judged when the lie was told (logged); asked again afterwards it can read a
	# shade lower, the told sighting now in the listener's view (a stolen face, Changeling on
	# the script, explains a glimpse in a few worlds).
	var ent: Dictionary = _caught_entries(w, me, teller)[0]["data"]
	var g1: float = float(ent.get("guilt", LieGuilt.guilt(w, me, teller.id, {"kind": "sighting", "night": 1, "block": "market"})))
	var from1: float = float(ent["from"])
	var want1: float = clampf(minf(from1 - loss, from1 * (1.0 - Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE * g1)), 0.0, 1.0)
	_check(g1 > 0.9 and absf(float(ent["to"]) - want1) < 0.011, "a firsthand lie costs nearly all its trust in the teller (guilt %.3f; %.2f -> %.2f)" % [g1, from1, float(ent["to"])])
	Social._deliver(w, teller, me, {"kind": "sighting", "about": me.id, "block": "market", "day": 1, "from": teller.id, "key": "sighting:%s:1" % me.id})
	_check(_caught(w, me, teller) == 1, "the same lie counts once")
	# A sighting of a night it really was out: no lie it can prove.
	Social._deliver(w, teller, me, {"kind": "sighting", "about": me.id, "block": "market", "day": 0, "from": teller.id, "key": "sighting:%s:0" % me.id})
	_check(_caught(w, me, teller) == 1, "a sighting of a night it really was out costs nothing")
	# Relayed: passing on hides the source (Michael, Nov 28), so the listener has no one to pin
	# it on: neither the hidden source nor the relayer pays (Codex on #613).
	var other = goods[3]
	Social._deliver(w, relayer, me, {"kind": "sighting", "about": me.id, "block": "docks", "day": 1, "from": other.id, "relay": true, "key": "relay:sighting:%s:1:b" % me.id})
	_check(_caught(w, me, other) == 0 and _caught(w, me, relayer) == 0, "passed on with its source hidden, no one loses trust: not the unnamed source, not the relayer")
	# A dead source is named when passed on: then the one who first said it pays, not the relayer.
	var late = goods[5]
	late.alive = false
	Social._deliver(w, relayer, me, {"kind": "sighting", "about": me.id, "block": "docks", "day": 1, "from": late.id, "relay": true, "key": "relay:sighting:%s:1:c" % me.id})
	late.alive = true
	_check(_caught(w, me, late) == 1 and _caught(w, me, relayer) == 0, "passed on from a dead source, named: only the one who first said it loses trust")
	# A reading that names it alone as evil, when it's good.
	var reader = goods[4]
	me.npc_trust[reader.id] = 0.6
	var e: Dictionary = {"role": "martyr", "day": 1, "data": {"target": me.id, "evil": true}, "text": "x", "shared": true}
	_check(Social.caught_lying(w, me, reader.id, "reading", {"entry": e}), "a reading naming it alone as evil, when it's good, is a lie it knows")
	# Told it firsthand, its judge proves it false (a Martyr's "evil" needs its target hanged), so the
	# loss scales by guilt (the reading-lie build, Michael Dec 6), never less than the old flat loss.
	_check(float(me.npc_trust[reader.id]) <= 0.6 - loss + 0.0001, "and costs the reader at least the flat loss (%.3f)" % float(me.npc_trust[reader.id]))
	# A reading that names it among others proves nothing to it.
	# (A soul the suite hasn't killed and revived: goods[5] was dead when this listener last refreshed.)
	var pair: Dictionary = {"role": "seer", "day": 1, "data": {"pair": [me.id, goods[6].id], "yes": true}, "text": "x"}
	_check(not Social.caught_lying(w, me, goods[6].id, "reading", {"entry": pair}), "one naming it among others proves nothing (only the base rate says it's false)")
	# A Night Watch's route names who was out, not who's evil (Codex on #506).
	var watcher = goods[6]
	me.npc_trust[watcher.id] = 0.6
	var route_out: Dictionary = {"role": "nightwatch", "day": 0, "data": {"seen": [me.id], "block": "market"}, "text": "x"}
	_check(not Social.caught_lying(w, me, watcher.id, "reading", {"entry": route_out}), "a Night Watch truly seeing it out is no lie")
	var route_home: Dictionary = {"role": "nightwatch", "day": 1, "data": {"seen": [me.id], "block": "market"}, "text": "x"}
	_check(Social.caught_lying(w, me, watcher.id, "reading", {"entry": route_home}), "but one placing it out on a night it was home is")
	# A Night Watch route naming several, one of them home that night (Codex on #506).
	var other2 = goods[7] if goods.size() > 7 else goods[5]
	var watcher2 = goods[5] if other2 != goods[5] else goods[4]
	me.dialogue_memory.erase("caught:%s:sighting:1" % watcher2.id)
	var route_many: Dictionary = {"role": "nightwatch", "day": 1, "data": {"seen": [other2.id, me.id], "block": "market"}, "text": "x"}
	_check(Social.caught_lying(w, me, watcher2.id, "reading", {"entry": route_many}), "a route naming several still catches the one it puts out wrongly")
	# A reading contradicting what it knows of its own role is one its judge finds false (Michael,
	# Dec 6): here a Registrar's yes (no Registrar on this deal's script) listing roles it doesn't hold.
	var reg_wrong: Dictionary = {"role": "registrar", "day": 1, "data": {"target": me.id, "yes": true, "roles": ["poisoner"] + (["clerk"] if me.role != "clerk" else ["seer"])}, "text": "x"}
	_check(Social.caught_lying(w, me, goods[6].id, "reading", {"entry": reg_wrong}), "a Registrar's yes listing only roles it doesn't hold is a lie it knows")
	# A Medium's relay passes on what it heard: it asserts nothing itself (Codex on #506).
	var med: Dictionary = {"role": "medium", "day": 1, "data": {"item": {"type": "reading", "entry": e}}, "text": "x"}
	_check(not Social.caught_lying(w, me, goods[6].id, "reading", {"entry": med}), "a Medium's relayed reading never counts against the Medium")
	# Evil isn't caught out by a true evil reading of it.
	var ev = w.npcs.filter(func(m): return m.is_evil())[0]
	var e2: Dictionary = {"role": "martyr", "day": 1, "data": {"target": ev.id, "evil": true}, "text": "x"}
	_check(not Social.caught_lying(w, ev, reader.id, "reading", {"entry": e2}), "an evil NPC knows a reading naming it evil is true")
	# An evil NPC knows its own nights too: told it was out when it was home (Codex on #506).
	var ev2 = w.npcs.filter(func(m): return m.is_evil())[0]
	ev2.history[w.time_key(1, C.NIGHT)] = "home:" + ev2.home_block
	Social._deliver(w, teller, ev2, {"kind": "sighting", "about": ev2.id, "block": "market", "day": 1, "from": teller.id, "key": "sighting:%s:1" % ev2.id})
	_check(_caught(w, ev2, teller) == 1, "an evil NPC told it was out on a night it spent at home trusts the teller less too")
	# Hearsay keeps the old loss: the relayer could have made up "X said" (lied_about_me.md; Lantern).
	var hs = goods[8] if goods.size() > 8 else goods[3]
	me.npc_trust[hs.id] = 0.6
	me.dialogue_memory.erase("caught:%s:sighting:1" % hs.id)
	_check(Social.caught_lying(w, me, hs.id, "sighting", {"day": 1}, false) and is_equal_approx(me.npc_trust[hs.id], 0.6 - loss), "hearsay of a lie costs only the old small loss")
	# Shown the same lie firsthand afterwards, it takes the full loss, not the floor again (Codex on #760).
	var gh: float = LieGuilt.guilt(w, me, hs.id, {"kind": "sighting", "night": 1})
	var before_up: float = me.npc_trust[hs.id]
	_check(Social.caught_lying(w, me, hs.id, "sighting", {"day": 1}, true) and absf(me.npc_trust[hs.id] - before_up * (1.0 - Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE * gh)) < 0.0001, "heard first as hearsay, then shown firsthand: the full loss follows (%.3f -> %.3f)" % [before_up, me.npc_trust[hs.id]])
	_check(not Social.caught_lying(w, me, hs.id, "sighting", {"day": 1}, true) and not Social.caught_lying(w, me, hs.id, "sighting", {"day": 1}, false), "and after that, neither way charges it again")
	# A Night Watch list naming it, on a script with a Poisoner: an honest slip is possible, so the
	# loss is smaller than a plain sighting's, and never under the old loss.
	var gw: float = LieGuilt.guilt(w, me, watcher.id, {"kind": "nightwatch", "night": 1, "seen": [me.id]})
	_check(gw > 0.0 and gw <= g1, "a Night Watch list counts as surely a lie only as far as no poison or Delusion explains it (guilt %.3f vs %.3f)" % [gw, g1])
	# Pressed with a relayed sighting card (3b): the original witness pays, not the relayer.
	var wit = goods[2]
	var rel = goods[3]
	me.npc_trust[wit.id] = 0.6
	me.npc_trust[rel.id] = 0.6
	me.history[w.time_key(1, C.NIGHT)] = "home:" + me.home_block
	me.dialogue_memory.erase("caught:%s:sighting:1" % wit.id)
	me.dialogue_memory.erase("caught:%s:sighting:1" % rel.id)
	var relayed_card: Dictionary = {"kind": "sighting", "subject": [me.id], "source": rel.id, "relay_source": wit.id, "phase": C.NIGHT, "day": 1, "block": "market", "text": "x"}
	var before_rel: float = me.npc_trust[rel.id]
	me.traits["confidence"] = 0.2
	# Its answer for that night is settled as "not a stolen face", so this is the plain rebuttal: which excuse someone draws where a Changeling
	# is on the script is tools/test_confront_secret.gd's.
	me.dialogue_memory["face_blamed"] = {"1": false}
	var r: Dictionary = Press.press(w, me, relayed_card)
	# At least the flat loss: with several glimpses of it that night on record, a stolen face
	# (the Changeling on the script) may explain most of them, so the floor can be all it costs.
	_check(me.npc_trust[wit.id] <= 0.6 - loss + 0.0001 and is_equal_approx(me.npc_trust[rel.id], before_rel), "a relayed sighting the player shows lands on the original witness, not the relayer (%.3f, %.3f)" % [me.npc_trust[wit.id], me.npc_trust[rel.id]])
	var said: String = " ".join(PackedStringArray(r.get("lines", []).map(func(x): return str(x.get("text", x)) if x is Dictionary else str(x))))
	var rebutted: bool = r.get("lines", []).any(func(x): return x is Dictionary and wit.name in str(x.get("statement", "")) and "home" in str(x.get("statement", "")))
	_check(rebutted and not ("on last night" in said), "even an unconfident NPC rebuts it: %s" % said)
	# The player's own word never counts here.
	_check(not Social.caught_lying(w, me, "player", "sighting", {"day": 1}), "the player's own card isn't an NPC's lie")
	print("Caught lying about me: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
