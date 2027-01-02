## The Coroner (docs/roles/coroner.md; Michael, Dec 25): it secretly chooses someone before a meeting, and the morning after they die learns their
## side and every role whose working ability chose them.
##   - it waits on the first day unless somebody claims a gift the town can't spare, in public or to it alone, and never a claimant it doubts;
##   - by the second day it chooses someone it trusts who has claimed nothing;
##   - the list is the game's own record, whatever anyone claims; an empty list is an answer;
##   - a hanging at that very meeting counts;
##   - telling the town, it remarks on a reader of theirs who isn't on the list, and never when they are;
##   - asked by the Demonologist, it tells them if it trusts them enough, as its one telling, and otherwise says why it won't;
##   - it may tell one friend whom it chose, who keeps it quiet while the person lives.
## Deals are found by cast alone. Claims, trust and deaths are set, with the reason beside each.
##   godot --headless --path . --script res://tools/test_coroner.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const AbilityLog = preload("res://sim/ability_log.gd")
const Social = preload("res://sim/social.gd")
const Gifts = preload("res://sim/gifts.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_choosing()
	_reading()
	_confiding()
	_goes_first()
	_player()
	_off_list()
	_proven_right()
	print("Coroner: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A sound Coroner and a Seer, on a script with both.
func _deal() -> Dictionary:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.town.erase("sexton")
		sc.town.append("coroner")
		sc.forced = ["coroner", "seer"]
		return sc
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var n = g.w.living_with_role("coroner")
		var s = g.w.living_with_role("seer")
		return {} if n == null or s == null or n.is_evil() or s.is_evil() or n.secret_mod != "" or s.secret_mod != "" else {"n": n, "s": s}, 10, FixtureSeeds.SEEDS_FROM, 200, script)
	if f.is_empty():
		return f
	f["w"] = f.g.w
	f.w.day = 1
	f.w.phase = C.EVENING
	# Placed: everyone thinks alike of everyone, so what's set below decides it.
	for m in f.w.npcs:
		f.n.npc_trust[m.id] = 0.5
	return f

func _choosing() -> void:
	var f: Dictionary = _deal()
	check(not f.is_empty(), "a sound Coroner and a Seer (setup only)")
	check(ScriptDef.status_of("coroner") == "experimental" and not ("coroner" in ScriptDef.default_script().town), "experimental, and not on the default script")
	if f.is_empty():
		return
	var w = f.w
	var n = f.n
	var s = f.s
	check(n.info_log.is_empty() and n.coroner_target == "", "it knows nothing on the first night")
	w.open_meeting()
	check(n.coroner_target == "", "with nobody claiming anything on day 1, it waits")
	FixtureSeeds.inject_claim(s, "seer")
	n.suspicion[s.id] = 0.9   # placed: it doubts them
	w.open_meeting()
	check(n.coroner_target == "", "nor does it choose a claimant it doubts")
	n.suspicion[s.id] = 0.0
	w.open_meeting()
	check(n.coroner_target == s.id and n.coroner_day == 1, "a Seer it believes, it chooses")
	check(w.dlog.entries.any(func(e): return e.type == "coroner_choice" and e.actor == n.id and e.target == s.id), "logged, for the reveal")
	check(n.info_log.is_empty() and not w.public_log.any(func(e): return n.id in e.subjects), "and told to nobody")

	f = _deal()
	w = f.w
	n = f.n
	n.known_claims[f.s.id] = {"role": "seer", "readings": []}   # placed: told in private
	w.open_meeting()
	check(n.coroner_target == f.s.id, "one who has told it alone will do")

	f = _deal()
	w = f.w
	n = f.n
	var spent = w.living_good().filter(func(m): return m != n and m != f.s)[0]
	FixtureSeeds.inject_claim(spent, "clerk", true, "a gift that's already spent")
	w.open_meeting()
	check(n.coroner_target == "", "a gift already spent doesn't tempt it")
	w.day = 2
	var friend = w.living_good().filter(func(m): return m != n and m != spent)[0]
	n.npc_trust[friend.id] = 0.95
	n.npc_trust[spent.id] = 1.0
	n.suspicion[friend.id] = 0.0
	w.open_meeting()
	check(n.coroner_target == friend.id, "by day 2 it chooses someone it trusts who has claimed nothing")
	w.day = 3
	FixtureSeeds.inject_claim(f.s, "seer")
	w.open_meeting()
	check(n.coroner_target == friend.id and n.coroner_day == 2, "once a game")

## The morning after `x` dies.
func _morning(f: Dictionary, x) -> Dictionary:
	f.w.start_new_day()
	var got: Array = f.n.info_log.filter(func(e): return e.role == "coroner")
	return got[0] if got.size() == 1 else {}

func _reading() -> void:
	var f: Dictionary = _deal()
	var w = f.w
	var n = f.n
	var x = w.living_good().filter(func(m): return m != n and m != f.s and m.secret_mod == "")[0]
	n.coroner_target = x.id   # placed, with the day
	n.coroner_day = 1
	w.ability_log = []
	w.day = 1
	w.phase = C.NIGHT
	AbilityLog.note(w, f.s, [x.id])
	f.s.poisoned = true
	AbilityLog.note(w, f.s, [n.id])
	f.s.poisoned = false
	AbilityLog.note(w, w.demon(), [x.id])
	w._kill(x)
	check(not n.coroner_resolved, "it learns nothing on the night itself")
	var e: Dictionary = _morning(f, x)
	check(not e.is_empty() and int(e.day) == 2 and int(e.phase) == C.MORNING, "the morning after, one reading")
	if e.is_empty():
		return
	check(e.data == {"target": x.id, "chosen": 1, "align": "good", "roles": [str(w.demon().role), "seer"]}, "their side, and every role that chose them: %s" % str(e.data))
	check(e["true"] and Gifts.clears(e) == [x.id] and Gifts.implicated(e).is_empty(), "it speaks for them")
	print("  \"%s\"" % e.text)
	w.start_new_day()
	check(n.info_log.filter(func(q): return q.role == "coroner").size() == 1, "once")

	# Someone evil, hanged at the meeting straight after the choice, whom nothing ever chose.
	f = _deal()
	w = f.w
	n = f.n
	var m = w.evil_team().filter(func(q): return q.id != w.demon_id)[0]
	n.coroner_target = m.id
	n.coroner_day = 1
	w.ability_log = []
	w.begin_meeting()
	w.execute(m.id, {"by": "player", "yes": [], "player_yes": true})
	e = _morning(f, m)
	check(not e.is_empty() and e.data.align == "evil" and Gifts.implicated(e) == [m.id], "hanged at that very meeting, it reads evil")
	check(not e.is_empty() and e.data.has("roles") and e.data.roles.is_empty(), "with nothing having chosen them, the list is empty, and that's an answer")
	if not e.is_empty():
		print("  \"%s\"" % e.text)

func _confiding() -> void:
	var f: Dictionary = _deal()
	var w = f.w
	var n = f.n
	var def = C.role_def("coroner")
	var others: Array = w.living_good().filter(func(m): return m != n and m != f.s)
	var friend = others[0]
	var third = others[1]
	check(not def.maybe_confide(w, n, friend), "with nobody chosen, there's nothing to confide")
	n.coroner_target = f.s.id
	n.coroner_day = 1
	check(not def.maybe_confide(w, n, friend), "nor to someone it doesn't trust")
	n.npc_trust[friend.id] = 0.95
	n.npc_trust[third.id] = 0.95
	n.npc_trust[f.s.id] = 0.95
	check(not def.maybe_confide(w, n, f.s), "nor to the one it chose")
	# Its draw, set just over and just under the chance.
	var at := {"draw": Tuning.Social.SEED_CHANCE}
	w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, _n): return at.draw if topic == "coroner_confide" else draw
	check(not def.maybe_confide(w, n, friend) and not n.dialogue_memory.has("coroner_confided"), "a friend it trusts, only sometimes: its draw says no")
	at.draw = Tuning.Social.SEED_CHANCE - 0.001
	check(not def.maybe_confide(w, n, friend), "and it weighs each friend once")
	n.dialogue_memory.erase("coroner_weighed")
	check(def.maybe_confide(w, n, friend), "its draw says yes, and it tells them")
	w.decision_draw_override = Callable()
	var h: Array = friend.hearsay.filter(func(q): return q.kind == "reading" and q.from == n.id)
	check(h.size() == 1 and h[0].entry.data == {"target": f.s.id, "chosen": 1, "assigned": true} and int(h[0].entry.day) == w.day, "a card of its own, dated when it's told")
	check(n.info_log.is_empty() and not def.maybe_confide(w, n, third), "only one, and nothing it would tell the town")
	check(not _passes(w, friend, third), "the friend keeps it quiet while the person lives")
	# The Coroner dies first: what the dead told is passed on readily, but not this (Codex on #1517).
	n.alive = false
	check(not _passes(w, friend, third), "even with the Coroner dead")
	w.decision_draw_override = func(_d, _p, _who, _topic, _t, _e, _draw, _n): return 0.0
	var said: Array = []
	MindMeeting._late_relay(w, friend, [], said)
	load("res://sim/mind_dialogue.gd")._second_hand_gift_note(w, friend, n, [], said)
	check(not said.any(func(x): return x.kind == "info") and load("res://sim/mind_call_on.gd")._untold_late(w, friend).is_empty(), "nor told to the town or the Demonologist")
	f.s.alive = false
	f.s.death_day = w.day
	f.s.death_cause = "demon"
	MindMeeting._late_relay(w, friend, [], said)
	check(said.any(func(x): return x.kind == "info" and str(x.get("role", "")) == "coroner"), "and tells the town once they're dead, the Coroner being dead too")
	check(w.relayed_readings.any(func(r): return r.by == friend.id and r.src == n.id and str(r.entry.get("role", "")) == "coroner"), "and it's kept as one the town has heard")
	w.decision_draw_override = Callable()
	n.alive = true
	check(_passes(w, friend, third), "and may speak of it once they're dead")
	# Said of someone dead, on a day said aloud (maintenance report, Dec 28, A10).
	var retold: String = C.third_person(load("res://sim/gifts.gd").retold_text(w, h[0].entry))
	check(retold == "they chose %s, before the meeting on the first day" % f.s.name, "passed on, it reads as what they did: %s" % retold)

## A Coroner whose choice evil has heard dies before the one it chose (Michael, Dec 29). Whom it told is placed; nobody else's gift is known.
func _goes_first() -> void:
	const Evil = preload("res://sim/evil.gd")
	var f: Dictionary = _deal()
	var w = f.w
	var n = f.n
	var d = w.demon()
	n.coroner_target = f.s.id
	n.coroner_day = 1
	check(Evil.public_claim_value("coroner", 1) == Evil.public_claim_value("gravedigger", 1), "having named nobody, it's worth a Gravedigger to the Demon")
	check(Evil.coroner_first(w, d, f.s.id) == "", "whom it chose is its secret: the Demon knows nothing of it")
	n.npc_trust[d.id] = 0.95
	w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, _n): return 0.0 if topic == "coroner_confide" else draw
	check(C.role_def("coroner").maybe_confide(w, n, d), "it tells the Demon, whom it trusts")
	w.decision_draw_override = Callable()
	check(Evil.coroner_first(w, d, f.s.id) == n.id, "about to kill the one it chose, the Demon kills the Coroner first")
	var third = w.living_good().filter(func(m): return m != n and m != f.s)[0]
	check(Evil.coroner_first(w, d, third.id) == "", "it changes nothing about anyone else")
	n.alive = false
	check(Evil.coroner_first(w, d, f.s.id) == "", "nor once the Coroner is dead")

## Someone who trusts the Coroner, hearing its list on someone the Demonologist helped hang, trusts the Demonologist more if they were evil and less if they
## were an innocent friend, as from a Gravedigger (Codex on #1517). Placed: the hanging, and what the listener believes.
func _proven_right() -> void:
	for align in ["evil", "good"]:
		var f: Dictionary = _deal()
		var w = f.w
		var n = f.n
		var ex = w.demon() if align == "evil" else f.s
		var l = w.living_good().filter(func(m): return m != n and m != ex)[0]
		ex.alive = false
		ex.death_day = 1
		ex.death_cause = "executed"
		w.executions.append({"day": 1, "id": ex.id, "nominator": "player", "yes": [], "no": [], "player_yes": true, "player_nominated": true})
		w.day = 2
		l.friends = [ex.id]
		l.npc_trust[n.id] = 0.9
		l.suspicion[n.id] = 0.05
		l.suspicion[ex.id] = 0.95 if align == "evil" else 0.05
		var before: float = l.trust
		var e: Dictionary = {"role": "coroner", "day": 2, "phase": C.MORNING, "shared": true, "data": {"target": ex.id, "chosen": 1, "align": align, "roles": []}}
		w.on_execution_reading_heard(l, n, {"role": "coroner", "day": 1, "data": {"target": ex.id, "chosen": 1, "assigned": true}}, 1.0)
		check(is_equal_approx(l.trust, before), "hearing only whom it chose settles nothing (%s)" % align)
		w.on_execution_reading_heard(l, n, e, 1.0)
		check(l.trust > before if align == "evil" else l.trust < before, "its list says the one the Demonologist hanged was %s: %s" % [align, "trusted more" if align == "evil" else "trusted less, by a friend of theirs"])

## Whether `s` could pass the Coroner's choice on to `l` in a talk: one pick, read from what it chose among.
func _passes(w, s, l) -> bool:
	w.dlog.live_feed.enabled = true
	w.dlog.live_feed.records.clear()
	Social._pick_item(w, s, l)
	var seen: String = str(w.dlog.live_feed.records.filter(func(r): return "npc_share" in str(r)))
	w.dlog.live_feed.enabled = false
	return "coroner_choice" in seen

func _said(n, key: String, out: Dictionary, slots: Dictionary) -> bool:
	var line: String = Dialogue.voice_line(n.id, key, "", slots)
	return line != "" and out.lines.any(func(l): return line in str(l.get("text", l) if l is Dictionary else l))

func _player() -> void:
	var f: Dictionary = _deal()
	var w = f.w
	var n = f.n
	var name_of: String = w.by_id[f.s.id].name
	n.coroner_target = f.s.id
	n.coroner_day = 1
	n.trust = 0.3   # placed
	var out: Dictionary = Mind.answer_gift(w, n, 3)
	check(_said(n, "coroner_wont_say", out, {}) and not n.dialogue_memory.has("coroner_confided") and not out.facts.any(func(x): return f.s.id in x.get("subject", [])), "asked by someone it doesn't trust that far, it says why it won't say whom")
	n.trust = 0.95
	out = Mind.answer_gift(w, n, 4)
	check(_said(n, "coroner_chose", out, {"target": name_of}) and n.dialogue_memory.get("coroner_confided", {}).get("to", "") == "player", "trusted, the Demonologist is told")
	check(out.facts.any(func(x): return str(x.get("role", "")) == "coroner" and x.get("data", {}) == {"target": f.s.id, "chosen": 1, "assigned": true}), "with the card")
	# True, so it isn't a lie to "Why you lost", and calling it one is a wrong pick (Steward, Dec 28, A9).
	var word: Dictionary = out.facts.filter(func(x): return x.get("data", {}).get("assigned", false))[0]
	var WhyLost = load("res://game/why_lost.gd")
	var Picks = load("res://game/card_picks.gd")
	f.g.board.append(word.merged({"n": f.g.board.size() + 1}))
	var view: Dictionary = load("res://game/workshop_canvas.gd").view(f.g)
	var as_card: Dictionary = view.cards.filter(func(x): return x.get("data") is Dictionary and x.data.get("assigned", false))[0]
	var called: Array = Picks.picks_of(f.g, view, {"cards": [as_card.id], "answers": {}, "reading_challenges": {as_card.id: {"mode": "lying"}}})
	check(WhyLost.falsehood(w, word) == "", "\"I chose X\" isn't a lie")
	check(called.size() == 1 and called[0].right == false, "and calling it one is a wrong pick")
	var other: Dictionary = word.duplicate(true)
	other.data.target = w.living_good().filter(func(m): return m != n and m != f.s)[0].id
	check(WhyLost.falsehood(w, other) == "lie", "naming someone they never chose still is")
	var friend = w.living_good().filter(func(m): return m != n and m != f.s)[0]
	n.npc_trust[friend.id] = 0.95
	w.decision_draw_override = func(_d, _p, _who, _topic, _t, _e, _draw, _n): return 0.0   # its draw would say yes
	check(not C.role_def("coroner").maybe_confide(w, n, friend), "and nobody else is, after that")

func _off_list() -> void:
	for on_list in [false, true]:
		var f: Dictionary = _deal()
		var w = f.w
		var n = f.n
		var s = f.s
		var x = w.living_good().filter(func(m): return m != n and m != s)[0]
		var y = w.living_good().filter(func(m): return m != n and m != s and m != x)[0]
		# Injected: a Seer's reading of them before the town, and a Coroner's list with or without the Seer.
		FixtureSeeds.inject_claim(s, "seer")
		s.info_log = [{"role": "seer", "day": 1, "data": {"pair": [x.id, y.id], "yes": false}, "text": "test", "shared": true, "true": true}]
		w.day = 2
		x.alive = false
		x.death_day = 1
		x.death_cause = "demon"
		n.coroner_target = x.id
		n.coroner_day = 1
		n.coroner_resolved = true
		n.info_log = [{"role": "coroner", "day": 2, "phase": C.MORNING, "data": {"target": x.id, "chosen": 1, "align": "good", "roles": ["demon", "seer"] if on_list else ["demon"]}, "text": "test", "shared": false, "true": true}]
		w.open_meeting()
		var lines: Array = []
		MindMeeting._go_public(w, n, lines, [], true)
		check(_said(n, "coroner_off_list", {"lines": lines}, {"claimant": s.name, "target": x.name, "role": "Seer", "a_role": "a Seer"}) != on_list, "a Seer who read them and %s the list: %s" % ["is on" if on_list else "isn't on", "nothing to remark" if on_list else "it remarks on it"])
