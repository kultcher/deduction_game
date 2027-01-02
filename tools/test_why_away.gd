## Why a card pointed away from somebody (game/why_away.gd; the words approved by Michael, Dec 31): each reason where it's true, and none where it isn't.
##   godot --headless --path . --script res://tools/test_why_away.gd
## On playtest 80217 as it was lost, whose Demon was a Vindictus (bart) with a Maniac (merrin). Its cards are the game's own. What's changed by hand is said
## where it's done: the murders are made the Demon's, and cards of kinds it didn't have are written in the shape the game gives them.
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Why = preload("res://game/why_away.gd")
const C = preload("res://sim/content.gd")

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
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_80217_end.town")).g
	var w = g.w
	var demon = w.by_id[w.demon_id]
	var x = w.by_id.fenwick
	var card := func(n: int) -> Dictionary: return g.board.filter(func(c): return c.n == n)[0]
	var info := func(role: String, data: Dictionary, day: int = 1) -> Dictionary: return {"kind": "info", "source": "odette", "role": role, "data": data, "day": day, "phase": C.NIGHT}
	var why := func(c: Dictionary) -> String: return Why.reason(w, x.id, c)

	# 7. Seen out on a night the Vindictus couldn't be.
	var out: Dictionary = card.call(118)
	check(int(out.day) in w.dark_nights and Why.reason(w, "merrin", out) == Why.DARK, "#118: Merritt seen out the night after a Minion hanged")
	w.dark_nights[int(out.day)].marked = true
	check(Why.reason(w, "merrin", out) != Why.DARK, "not when it was a Marked soul who hanged")
	w.dark_nights[int(out.day)].marked = false
	check(Why.reason(w, "merrin", out.merged({"day": int(out.day) + 1}, true)) != Why.DARK, "nor on another night")
	check(Why.reason(w, "merrin", out.merged({"source": "merrin"}, true)) != Why.DARK, "nor on their own word")

	# 1. Home on a night of murder. The Maniac did this town's killing, so its scenes are made the Demon's, by hand.
	var sid: String = w.scenes.keys()[0]
	var night: int = int(w.scenes[sid].day)
	var dark: Dictionary = w.dark_nights
	w.dark_nights = {}
	var lookout := {"kind": "vigil", "source": "player", "subject": [], "block": x.home_block, "day": night, "phase": C.NIGHT}
	var home := {"kind": "alibi", "source": "greta", "subject": [x.id], "home": true, "witness": true, "block": x.home_block, "day": night, "phase": C.NIGHT}
	check(why.call(lookout) == "" and why.call(home) == "", "nobody's cleared by staying in when the Maniac did the murder")
	w.scenes[sid].trace.actor = demon.id
	check(why.call(lookout) == Why.WATCHED, "the player's lookout on their block, the night the Demon murdered someone")
	check(why.call(lookout.merged({"kind": "sighting", "vigil": true, "subject": ["edda"]}, true)) == Why.WATCHED, "one that saw somebody else leave, too")
	check(why.call(lookout.merged({"kind": "sighting", "vigil": true, "subject": [x.id]}, true)) != Why.WATCHED, "not one that saw them leave")
	check(why.call(lookout.merged({"block": "nowhere"}, true)) == "", "nor one kept somewhere else")
	check(why.call(home) == Why.HOME, "somebody who saw them stay in")
	check(why.call(home.merged({"home": false}, true)) == "" and why.call(home.merged({"day": 90}, true)) == "", "not if it says they were out, or there was no murder")
	w.dark_nights = {night: {"hanged": "hollis", "marked": false, "demon": demon.id}}
	check(why.call(lookout) == "" and why.call(home) == Why.HOME, "on a night the Demon couldn't be seen, not seeing them says nothing, though seeing them stay in does")
	w.dark_nights = {}
	w.scenes[sid].trace_day = night - 1
	check(why.call(lookout) == "", "nor when the death came a night after the Demon's visit")
	w.scenes[sid].trace_day = night
	var was: String = demon.role
	demon.role = "daykiller"
	check(why.call(lookout) == "" and why.call(home) == "", "nor for a Hexer, who needn't leave home")
	demon.role = was

	# 6. The Demon came for them, and was stopped.
	var guard := {"kind": "sighting", "source": "nisha", "subject": ["nisha"], "guard_claim": x.id, "day": 3, "phase": C.NIGHT}
	w.dlog.entries.append({"type": "kill_failed", "actor": demon.id, "target": x.id, "day": 3, "data": {"why": "protected_warden"}})
	check(why.call(guard) == "", "with a Maniac about, nobody can say which of them came")
	w.by_id.merrin.role = "poisoner"
	check(why.call(guard) == Why.ATTACKED, "a guard on their door, the night the Demon came to it")
	check(why.call(info.call("veteran", {"attacked": 3}, 3).merged({"source": x.id}, true)) == Why.ATTACKED, "their own word as the Veteran it came for")
	check(why.call(guard.merged({"day": 2}, true)) == "" and why.call(guard.merged({"guard_claim": "edda"}, true)) == "", "not on a night it didn't, or at another door")
	w.dlog.entries.pop_back()
	w.by_id.merrin.role = "maniac"

	# 4. It spoke for them.
	check(why.call(info.call("seer", {"pair": [x.id, "edda"], "yes": false})) == Why.NOT_DEMON and why.call(info.call("gainsayer", {"person": x.id, "minion": "", "secret": ""})) == Why.NOT_DEMON, "a Seer's or a Gainsayer's no")
	check(why.call(info.call("seer", {"pair": [x.id, "edda"], "yes": true})) == "", "not a yes")
	check([true, false].all(func(yes): return why.call(info.call("dowser", {"group": [x.id, "edda"], "yes": yes, "block": "market"})) == ""), "nor either of a Dowser's answers: one they had no Minion in doesn't say they weren't the Demon")
	check(why.call(info.call("confessor", {"target": x.id, "good": true, "loc": "mill"})) == Why.NO_EVIL and why.call(info.call("confessor", {"target": "edda", "good": true, "loc": "mill"})) == "" and why.call(info.call("confessor", {"forgot": true, "loc": "mill"})) == "", "a Confessor who found them good, and not another or one it forgot")

	# 5. A Minion instead.
	check(why.call(info.call("archivist", {"pair": [x.id, "edda"], "role": "scion"})) == "This said they might be the Scion, and a Minion isn't the Demon.", "a reading that they might be a Minion")
	w.scion_rose = "bart"
	check(why.call(info.call("archivist", {"pair": [x.id, "edda"], "role": "scion"})) == "", "not the Scion, once one has risen to be the Demon")
	w.scion_rose = ""

	# 3. A Burden.
	check(why.call(card.call(31)) == Why.BURDEN_PAIR, "#31: one of two is Unrequited")
	check(why.call({"kind": "secret", "burden": true, "owner": x.id, "subject": [x.id], "source": x.id, "mod": "marked"}) == Why.BURDEN, "or they own to one")
	check(why.call({"kind": "secret", "burden": true, "owner": "edda", "subject": ["edda"], "source": "edda", "mod": "marked"}) == "", "not somebody else's")

	# 2. The gift they claimed.
	check(why.call(card.call(122)) == Why.CLAIM, "#122: a Medium's word of a reading that places it")
	var claimed: String = x.claimed_role
	x.claim_public = false
	check(why.call(card.call(122)) == "", "not if they never claimed it")
	x.claim_public = true
	x.claimed_role = "lamplighter"
	check(why.call(info.call("registrar", {"target": x.id, "yes": true, "roles": ["lamplighter", "clerk", "seer"]})) == Why.CLAIM, "a Registrar's yes with it on the list")
	check(why.call(info.call("registrar", {"target": x.id, "yes": false, "roles": ["lamplighter", "clerk", "seer"]})) == "", "not a no")
	check(why.call(info.call("monitor", {"walked": true, "role": "lamplighter", "block": "docks"})) == Why.CLAIM, "a Monitor who read it abroad")
	check(why.call(info.call("nightwatch", {"who": x.id, "out": true, "block": "docks"})) == Why.CLAIM, "seen out, as a gift that walks would have them")
	x.claimed_role = "augur"
	check(why.call(info.call("nightwatch", {"who": x.id, "out": true, "block": "docks"})) == "", "but not as one that doesn't")
	x.claimed_role = claimed

	# The first that's true, in the order agreed; and none.
	w.dark_nights = dark
	w.by_id.merrin.claimed_role = "lamplighter"
	check(Why.reason(w, "merrin", out) == Why.DARK, "of two that are true, the one that says the most")
	check(why.call(info.call("surveyor", {"block": x.home_block, "same": true})) == "" and why.call({}) == "", "a card with no short true reason gives none")
	print("Why a card pointed away: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
