## Good people lying to stay safe (sim/safety_lie.gd; docs/design/good_lies.md, sections 6 and 9; Michael, Dec 24):
##   - with "Good townsfolk may lie" off nobody does; with it on, someone who would have held back, or was about to name a gift the Demon wants, by their confidence;
##   - they claim a modest gift nobody else claims, that explains where they've been seen, and tell no reading;
##   - in private they repeat it, or tell a Demonologist they trust the truth; evil told the truth goes by that;
##   - they come clean, once, when the town speaks against them before a vote, the real holder speaks up, a new reading points at someone, they're seen out, few are left, or they hang.
## A real deal found by its cast. The draws, places and later events are made here, and say so.
##   godot --headless --path . --script res://tools/test_safety_lie.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const Lie = preload("res://sim/safety_lie.gd")
const TakeBack = preload("res://sim/take_back.gd")
const Podium = preload("res://sim/mind_podium.gd")
const Meeting = preload("res://sim/mind_meeting.gd")
const Mind = preload("res://sim/mind.gd")
const Social = preload("res://sim/social.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var _seed := FixtureSeeds.SEEDS_FROM   # where the deal was found, so later calls don't search again
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run()
	print("Safety lie: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A good Seer nobody has heard of, on day 2, holding back at the podium. `bold`: its draw to lie comes up.
func _deal(on: bool = true, bold: bool = true) -> Dictionary:
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var s = g.w.living_with_role("seer")
		return {"s": s} if s != null and not s.is_evil() and "martyr" in g.w.case_script.town and g.w.living_with_role("martyr") == null else {}, 7, _seed)
	if f.is_empty():
		return f
	var w = f.g.w
	_seed = int(f.seed)
	w.good_lies = on
	w.day = 2
	w.phase = C.EVENING
	w.meeting = {"nominated": [f.s.id], "accusations": [], "block": ""}
	# Drawn: it won't name its gift or hint, and it does or doesn't dare to lie.
	w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, _draw, _n): return (0.0 if bold else 0.999) if topic == "safety_lie" else (0 if topic == "safety_lie_as" else 0.999)
	f["out"] = Podium.press_role(w, f.s, true)
	return f

func _wants(f: Dictionary) -> String:
	return str(TakeBack.wants(f.g.w, f.s).get("cause", ""))

func _run() -> void:
	var off: Dictionary = _deal(false)
	check(not off.is_empty(), "a good Seer, with the Martyr on the script and undealt (setup only)")
	if off.is_empty():
		return
	check(not off.s.claim_public and off.out.outcome != "claim", "with the switch off, it holds back as today")
	var meek: Dictionary = _deal(true, false)
	check(not meek.s.claim_public and meek.out.outcome == off.out.outcome, "on, someone who doesn't dare holds back the same way")
	var f: Dictionary = _deal()
	var w = f.g.w
	var s = f.s
	check(s.claim_public and s.claimed_role == "martyr" and Lie.standing(s) == "martyr" and f.out.outcome == "claim", "someone who dares claims the Martyr")
	check(f.out.facts.any(func(x): return x.kind == "claim" and x.role == "martyr") and not f.out.facts.any(func(x): return x.kind == "info") and not s.info_log.any(func(e): return e.get("shared", false)), "and tells the town no reading")
	check(w.dlog.entries.any(func(e): return e.type == "safety_lie" and e.actor == s.id), "its reason is logged")
	check(_wants(f) == "", "it stands by it with nothing to come clean for")
	# In private.
	w.decision_draw_override = Callable()
	s.trust = 0.0
	var a: Dictionary = Mind.answer_gift(w, s)
	check(a.facts.any(func(x): return x.kind == "claim" and x.role == "martyr") and not a.facts.any(func(x): return str(x.get("role", "")) == "seer"), "a Demonologist it doesn't trust hears the same lie")
	var b: Dictionary = Mind.answer_gift(w, s, 3)
	check(b.facts.any(func(x): return x.kind == "claim" and x.role == "seer" and x.private) and s.claimed_role == "martyr" and s.claim_public, "one it trusts hears the truth, in private, and the town's claim stays")
	# Evil: its public claim, until it has told one of them the truth. Injected: the word evil keeps of a private claim.
	var d = w.demon()
	check(Evil.known_role(d, s) == "martyr", "the Demon takes the claim at its word")
	Evil.add_intel(w, d, "heard_claim", s.id, 0.0, "told in private", {"teller": s.id, "role": "seer"})
	check(Evil.known_role(d, s) == "seer", "unless it was told otherwise in private")
	# A friend it told before. Injected: the confidence, and later a death.
	var two: Array = w.living_good().filter(func(n): return n != s)
	var friend = two[0]
	var stranger = two[1]
	friend.known_claims[s.id] = {"role": "seer", "readings": [], "via": s.id, "first_claimed_day": 1}
	stranger.known_claims.erase(s.id)
	check(Lie.keeps_secret(s, friend) and not Lie.keeps_secret(s, stranger), "a friend it told before knows better")
	var tells := func(n) -> bool: 
		return range(300).any(func(_i):
			var it = Social._pick_item(w, s, n)   # null when it has nothing to say
			return it != null and str(it.get("kind", "")) == "reading")
	check(not s.info_log.is_empty() and tells.call(friend) and not tells.call(stranger), "it tells its readings in private to that friend, and to nobody else")
	var said_dead := func() -> Array:
		var fs: Array = []
		load("res://sim/mind_dialogue.gd")._second_hand_gift_note(w, friend, s, [], fs)
		return fs.filter(func(x): return str(x.get("kind", "")) == "claim" and str(x.role) == "seer")
	check(said_dead.call().is_empty(), "the friend keeps the secret while it lives")
	s.alive = false
	check(not said_dead.call().is_empty(), "and tells you of it once it's dead")
	s.alive = true
	friend.known_claims.erase(s.id)
	# Coming clean. Each event is made here, then undone.
	var other = w.living_good().filter(func(n): return n != s)[0]
	s.info_log.append({"day": 2, "role": "seer", "shared": false, "text": "test", "data": {"picks": [d.id], "target": d.id, "pair": [d.id, other.id], "yes": true}, "true": true, "subjects": [d.id]})
	var new_reading: String = _wants(f)
	s.info_log.pop_back()
	check(new_reading == "reading", "it comes clean for a new reading that points at someone: %s" % new_reading)
	other.told_to["town|sighting:%s:%s:1:%d:%s" % [other.id, s.id, C.NIGHT, other.home_block]] = true
	check(_wants(f) == "seen_out", "or once it's known to have been out, which a Martyr isn't")
	other.told_to.erase("town|sighting:%s:%s:1:%d:%s" % [other.id, s.id, C.NIGHT, other.home_block])
	other.known_claims.clear()
	s.known_claims[other.id] = {"role": "martyr"}
	check(_wants(f) == "real_holder", "or when someone else claims the gift")
	var trusts: float = other.npc_trust.get(s.id, 0.5)
	var lines: Array = []
	var facts: Array = []
	var change: Dictionary = TakeBack.wants(w, s)
	TakeBack.take_back(w, s, change.now, change.why, lines, facts, change.how, change.rival)
	check(s.claimed_role == "seer" and s.claim_public and Lie.standing(s) == "" and facts.any(func(x): return x.kind == TakeBack.KIND) and facts.any(func(x): return x.kind == "claim" and x.role == "seer"), "it takes the Martyr back and claims the Seer")
	check(other.npc_trust.get(s.id, 0.5) < trusts and w.claims_withdrawn.size() == 1, "which costs it trust")
	check(Evil.known_role(d, s) == "seer" and _wants(f) == "" and Lie.choose(w, s) == "", "and it's done with lying for the game")
	# In its own defence, with nobody pressing it.
	for on in [false, true]:
		var o: Dictionary = _deal(on, false)
		o.g.w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, _draw, _n): return 0.0 if topic == "safety_lie" else (0 if topic == "safety_lie_as" else 0.999)
		var said: Dictionary = Mind.defend_self(o.g.w, o.s, o.g.w.living().filter(func(n): return n != o.s)[0].id)
		check(said.facts.any(func(x): return x.kind == "claim" and x.role == "martyr") == on, "defending itself with its gift kept back, it %s" % ("may lie too" if on else "never lies with the switch off"))
	# Before the vote. Given: who has spoken, for and against.
	var before_vote := func(sides: Array) -> Dictionary:
		var v: Dictionary = _deal()
		var out: Dictionary = {"lines": [], "facts": [], "speakers": sides.map(func(x): return {"side": x})}
		Lie.before_vote(v.g.w, v.s, out)
		v["back"] = v.s.claimed_role == "seer" and out.facts.any(func(x): return x.kind == TakeBack.KIND)
		return v
	check(before_vote.call(["against", "for", "against"]).back, "with more voices against it than for it, it tells the truth before the vote")
	check(not before_vote.call(["for"]).back and not before_vote.call([]).back and not before_vote.call(["for", "against"]).back, "otherwise it stands by the lie")
	# About to hang.
	var h: Dictionary = _deal()
	var last: Dictionary = Meeting.last_words(h.g.w, h.s)
	check(h.s.claimed_role == "seer" and h.g.w.claims_withdrawn.size() == 1 and last.facts.any(func(x): return x.kind == TakeBack.KIND), "about to hang, it tells the truth with its last words")
	check(not h.s.info_log.is_empty() and not h.s.info_log.any(func(e): return e.get("shared", false)) and not last.facts.any(func(x): return x.kind == "info"), "and tells no reading with them, as nobody does in their last words")
	# Few left. Injected: deaths, down to four.
	var q: Dictionary = _deal()
	for n in q.g.w.living_good().filter(func(n): return n != q.s):
		if q.g.w.living().size() > 4:
			n.alive = false
	check(_wants(q) == "few_left", "or with four left alive")
	_instead_of_its_gift()

## About to name its gift at the podium: the draw to claim comes up, and so does the draw to lie. `change`: made here before it's pressed. `which`: of the gifts that fit, the one drawn.
func _naming(on: bool, change: Callable = Callable(), which: int = 0) -> Dictionary:
	var f: Dictionary = _deal(false)   # nothing said yet: with the switch off and every draw against it, it held back
	var w = f.g.w
	w.good_lies = on
	f.s.info_log = f.s.info_log.filter(func(e): return e.get("shared", false))   # no reading the town would want: that comes first, below
	if change.is_valid():
		change.call(w, f.s)
	w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, _n): return 0.0 if topic in ["podium_claim", "safety_lie"] else (which if topic == "safety_lie_as" else draw)
	Podium.press_role(w, f.s, true)
	return f

func _instead_of_its_gift() -> void:
	var off: Dictionary = _naming(false)
	check(off.s.claimed_role == "seer" and off.s.claim_public, "about to name its gift, with the switch off it names it")
	var f: Dictionary = _naming(true)
	check(f.s.claimed_role == "martyr" and Lie.standing(f.s) == "martyr", "with it on, it may name the Martyr instead")
	check(f.g.w.dlog.entries.any(func(e): return e.type == "safety_lie" and e.actor == f.s.id and e.data.instead_of == "naming its gift"), "and the log says what it lied in place of")
	var second: String = str(_naming(true, Callable(), 1).s.claimed_role)
	check(second in Lie.MODEST and second != "martyr", "or another that fits, as it's drawn (the %s)" % C.role_name(second))
	# Its confidence is the chance: one draw, and two people who differ only in that.
	for bold in [0.8, 0.2]:
		var again: Dictionary = _deal(false)
		again.g.w.good_lies = true
		again.s.info_log = []
		again.s.traits["confidence"] = bold
		again.g.w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, _draw, _n): return 0.0 if topic == "podium_claim" else (0 if topic == "safety_lie_as" else 0.5)
		Podium.press_role(again.g.w, again.s, true)
		check((again.s.claimed_role == "martyr") == (bold > 0.5), "on the same draw, someone %s" % ("bold lies" if bold > 0.5 else "timid tells the truth"))
	# When the truth is wanted now. Each reason is made here.
	var reasons: Dictionary = {
		"nobody is pressing it": func(w, _s): w.meeting = {"nominated": [], "accusations": [], "block": ""},
		"someone else claims its gift": func(w, s): s.known_claims[w.living_good().filter(func(n): return n != s)[0].id] = {"role": "seer"},
		"it holds a reading that points at someone": func(w, s): s.info_log.append({"day": 1, "role": "seer", "shared": false, "text": "test", "data": {"picks": [w.demon_id], "target": w.demon_id, "pair": [w.demon_id, w.living_good().filter(func(n): return n != s)[0].id], "yes": true}, "true": true, "subjects": [w.demon_id]}),
		"four are left": func(w, s):
			for n in w.living_good().filter(func(n): return n != s):
				if w.living().size() > 4:
					n.alive = false,
	}
	for why in reasons:
		check(_naming(true, reasons[why]).s.claimed_role == "seer", "but it names its real gift when %s" % why)
	_dead_claimants()
	_readings_kept()
	_private_word()

## In private the town's claim opens nothing of the real gift: it says as much as it would have unclaimed (Codex and Bailiff on #1512).
func _private_word() -> void:
	var f: Dictionary = _deal()
	var w = f.g.w
	var s = f.s
	var Gate = load("res://sim/mind_dialogue.gd")
	w.decision_draw_override = func(_d, _p, _who, _topic, _t, _e, _draw, _n): return 0.999
	s.trust = 0.5
	check(int(Gate.disclosure_gate(w, s).tier) < 4 and int(w.dlog.entries.back().get("data", {}).get("public_floor", 0)) == 0, "claiming the Martyr doesn't open its Seer's readings to the Demonologist")
	var clears: String = str(load("res://sim/gifts.gd").clears(s.info_log[0])[0]) if not load("res://sim/gifts.gd").clears(s.info_log[0]).is_empty() else str(load("res://sim/gifts.gd").implicated(s.info_log[0])[0])
	check(load("res://sim/answer_disclosure.gd")._reading(w, s, clears).is_empty(), "nor lets one slip while it answers about someone")
	var who: Dictionary = load("res://sim/social_approaches.gd").answer_about_role(w, s, "seer")
	check(not who.lines.any(func(l): return str(l.get("statement", l.get("text", ""))) == "That would be me.") and not who.facts.any(func(x): return x.kind == "claim" and x.role == "seer" and x.source == s.id), "nor does it own to being the Seer when asked who is")
	var gift: Dictionary = Mind.answer_gift(w, s, 3)
	check(gift.facts.any(func(x): return x.kind == "claim" and x.role == "seer") and not gift.facts.any(func(x): return x.kind == "info"), "trusting enough to name its gift, it names it and keeps its readings")
	s.trust = 0.0
	check(Mind.answer_gift(w, s).facts.any(func(x): return x.kind == "claim" and x.role == "seer"), "having told the truth, it doesn't go back to the lie in private")
	# Told in private first, then the lie to the town. Injected: that it had been told.
	var g: Dictionary = _deal(false)
	g.g.w.good_lies = true
	g.s.max_tier = 3
	Lie.tell(g.g.w, g.s, "martyr", [], [])
	check(Lie.standing(g.s) == "martyr" and Lie.player_knows(g.s) and not Lie.player_knows(_deal().s), "someone told before the lie still knows, and nobody else does")

## Its real readings stay out of the town's hearing while the lie stands, whatever brings it to speak; for a reason of its own it takes the lie back first (Codex on #1512).
func _readings_kept() -> void:
	var f: Dictionary = _deal()
	var w = f.g.w
	var s = f.s
	var lines: Array = []
	var facts: Array = []
	var untold := func(n) -> bool: return not n.info_log.is_empty() and not n.info_log.any(func(e): return e.get("shared", false))
	var plain := func(fs: Array) -> bool: return not fs.any(func(x): return x.kind == "info")
	s.claimed_role = "sexton"   # Set by hand: a gift with no readings at all, whose menu would show it held some.
	s.dialogue_memory.safety_lie.role = "sexton"
	check(Lie.standing(s) == "sexton" and Podium.options(w, s).gift == "", "claiming the Sexton, the podium's menu doesn't show that it holds readings")
	s.claimed_role = "martyr"
	s.dialogue_memory.safety_lie.role = "martyr"
	Meeting._public_disclosure(w, s, lines, facts)
	check(untold.call(s) and plain.call(facts), "at its next turn it keeps its readings back")
	check(Podium.press_readings(w, s).outcome == "nothing_new" and untold.call(s), "and at the podium, asked for them")
	w.decision_draw_override = func(_d, _p, _who, _topic, _t, _e, _draw, _n): return 0.999
	var called: Dictionary = load("res://sim/mind_call_on.gd").respond(w, s)
	check(called.outcome != "deferred" and called.outcome != "deflected" and untold.call(s) and plain.call(called.facts), "and called on, says nothing of holding any (%s)" % called.outcome)
	check(not Meeting.reveal_cost(w, s).is_empty(), "bringing out its gift costs it what it costs anyone still hiding")
	# To clear someone. Given: that it chose to.
	w.meeting["pending"] = {}
	var d = w.living_good().filter(func(n): return n != s)[0]
	var out: Dictionary = {"lines": [], "facts": [], "speakers": [], "for_ids": [], "against_ids": []}
	load("res://sim/mind_support.gd")._speak(w, s, d, {"move": "exonerate", "side": "for", "how": "reveal", "entries": s.info_log.duplicate()}, {"for_ids": [], "spoken": [], "case_facts": []}, out)
	check(s.claimed_role == "seer" and w.claims_withdrawn.size() == 1 and out.facts.any(func(x): return x.kind == TakeBack.KIND) and s.info_log.all(func(e): return e.get("shared", false)), "to clear someone with a reading, it takes the lie back and tells them")

## A gift someone now dead claimed before the town. Injected: the claim and the death.
func _dead_claimants() -> void:
	var claimed := func(w, s) -> void:
		var o = w.living_good().filter(func(n): return n != s)[0]
		w.public_claims.append({"day": 1, "who": o.id, "role": "martyr"})
		o.alive = false
	check(_naming(true, claimed).s.claimed_role != "martyr", "it doesn't take a gift that someone now dead had claimed")
	var f: Dictionary = _deal()
	check(_wants(f) == "", "(standing by the Martyr)")
	claimed.call(f.g.w, f.s)
	check(_wants(f) == "real_holder", "and comes clean if whoever else claimed it has died since")
