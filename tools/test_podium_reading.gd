## Pressed at the podium with a reading that calls them evil (Michael, Dec 23; Confront.town_reading,
## MindPodium.press_card):
##   - offered even when the nominee has told the town everything, and answered in one line;
##   - words only: nobody's suspicion moves. Calling the reader a liar costs the speaker that reader's trust;
##   - a dead reader is only denied, unnamed;
##   - someone Marked owns it before the town, and that counts;
##   - with more left to tell, the answer leads into the gift press, as it does in private;
##   - evil's answers are logged lies, drawn as good's are;
##   - a reading over a pair or a group adds "it isn't me, look at the other", at the podium and in private:
##     good only if it suspects the other at least as much as the reader, evil never at a teammate;
##   - a reading the defence has just answered can't be pressed again.
## The Seer's reading is set by hand: a broken Seer can be shown it, but a deal where one names this nominee is rare.
##   godot --headless --path . --script res://tools/test_podium_reading.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Confront = preload("res://sim/confront.gd")
const Podium = preload("res://sim/mind_podium.gd")
const Mind = preload("res://sim/mind.gd")
const Defence = preload("res://sim/mind_defence.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")
const Tuning = preload("res://sim/tuning.gd")
const Gifts = preload("res://sim/gifts.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


func _init() -> void:
	_run()
	print("Podium reading: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## Day 2: a living Seer, an evil soul, and two unburdened good souls whose own gift is soon all told, the first of whom could tell the Seer to look at the other.
func _pick(g) -> Dictionary:
	var w = g.w
	var seer: Array = w.living_good().filter(func(n): return n.role == "seer")
	var plain: Array = w.living_good().filter(func(n): return n.role != "seer" and str(n.secret_mod) == "" and not n.silenced and not Podium._ongoing_info(str(n.role)))
	var ev: Array = w.evil_team().filter(func(n): return n.alive and not n.silenced)
	plain.sort_custom(func(a, b): return int(Podium.options(w, a).gift != "") > int(Podium.options(w, b).gift != ""))
	if seer.is_empty() or plain.size() < 2 or ev.is_empty() or Podium.options(w, plain[0]).gift == "" \
			or load("res://sim/mind_defence.gd").look_elsewhere(w, plain[0], _card(seer[0], plain[0], plain[1]), seer[0].id).is_empty():
		return {}
	# Nobody else's reading may name the nominee: the defence would answer that one, not the one set here.
	if w.npcs.any(func(x): return x != seer[0] and x.info_log.any(func(e): return plain[0].id in Gifts.implicated(e))):
		return {}
	return {"seer": seer[0].id, "plain": plain[0].id, "other": plain[1].id, "evil": ev[0].id}


func _card(seer, n, other) -> Dictionary:
	return {"kind": "info", "role": "seer", "data": {"pair": [n.id, other.id], "yes": true}, "source": seer.id, "day": 1, "subject": [n.id, other.id], "text": "test reading"}


func _tell_all(n) -> void:
	Seeds.inject_claim(n, str(n.role))
	for e in n.info_log:
		e["shared"] = true


func _susp(w, id: String) -> Array:
	Mind.flush_beliefs(w)
	var out: Array = []
	for l in w.living():
		Mind.refresh_beliefs(w, l, " (test)")
		out.append(snappedf(Mind.susp(l, id), 0.000001))
	return out


func _run() -> void:
	var found: Dictionary = Seeds.search(2, _pick, 10, Seeds.SEEDS_FROM, 80)
	check(not found.is_empty(), "a deal for it (setup only)")
	if found.is_empty():
		return
	var w = found.g.w
	var seer = w.by_id[found.seer]
	var n = w.by_id[found.plain]
	var other = w.by_id[found.other]
	var card: Dictionary = _card(seer, n, other)
	check(Podium.card_category(w, n, card) == "gift", "with a gift still to tell, it presses on that")
	var early: Dictionary = Podium.press_card(w, n, card, true)
	check(early.mode == "gift" and early.lines.size() >= 2, "and the answer comes first, then the gift (%d lines)" % early.lines.size())
	_tell_all(n)
	check(Podium.options(w, n).gift == "", "(setup) %s has told the town everything" % n.role)
	check(Podium.card_fits(w, n, card), "a reading that calls them evil is still offered")
	var innocent: Dictionary = card.duplicate(true)
	innocent.data.yes = false
	check(not Podium.card_fits(w, n, innocent), "one that doesn't isn't")
	# Each answer over fixed days' own draws, and what it costs.
	seer.npc_trust[n.id] = 0.6
	var base: Array = _susp(w, n.id)
	var day: int = w.day
	var seen: Dictionary = {}
	for d in range(day, day + 20):
		w.day = d
		seer.npc_trust[n.id] = 0.6
		var r: Dictionary = Podium.press_card(w, n, card, true)
		var pick: String = str(w.dlog.entries.filter(func(e): return e.type == "think" and e.actor == n.id)[-1].reason).get_slice("answers '", 1).get_slice("'", 0)
		var want: float = 0.6 - (Tuning.Social.TRUST_ACCUSED_ME if pick == "reader_lying" else 0.0)
		if r.mode != "reading" or r.lines.size() != 1 or not r.facts.is_empty() or not is_equal_approx(float(seer.npc_trust[n.id]), want):
			check(false, "day %d, %s: one line, no card, the reader's trust %.2f (%s)" % [d, pick, want, str(r)])
		seen[pick] = r.lines[0].text
	w.day = day
	check(seen.size() == 4, "all four answers come up, one line each; only 'lying' costs the reader's trust: %s" % str(seen))
	seer.npc_trust[n.id] = 0.6
	var after: Array = _susp(w, n.id)
	if after != base:
		print("  %s\n  %s" % [base, after])
	check(after == base, "words only: nobody suspects them more or less for it")
	# Evil: the same answers, each a logged lie.
	var ev = w.by_id[found.evil]
	w.case_script.secrets = []  # no burden to bluff
	# Over the same days' draws, so every answer is checked. Pointing elsewhere logs a second line, saying whom it turned the reading onto.
	var lied: Dictionary = {}
	for d in range(day, day + 20):
		w.day = d
		var lies: int = w.dlog.entries.filter(func(e): return e.type == "think" and e.actor == ev.id and e.data.get("lie", false)).size()
		var er: Dictionary = Confront.town_reading(w, ev, _card(seer, ev, other), seer.id)
		var logged: int = w.dlog.entries.filter(func(e): return e.type == "think" and e.actor == ev.id and e.data.get("lie", false)).size() - lies
		if er.done or logged != (2 if er.pick == "look_elsewhere" else 1):
			check(false, "day %d, evil's '%s' is a logged lie (%d logged): %s" % [d, er.pick, logged, er.line.text])
		lied[er.pick] = er.line.text
	w.day = day
	check(lied.size() == 4, "evil gives all four answers, each a logged lie: %s" % str(lied))
	# A dead reader.
	seer.alive = false
	var dead_ok := true
	for d in range(day, day + 12):
		w.day = d
		var r: Dictionary = Podium.press_card(w, n, card, true)
		dead_ok = dead_ok and r.lines.size() == 1 and not (seer.name in str(r.lines[0].text)) and str(r.lines[0].statement) == "That reading is wrong. I'm not evil."
	w.day = day
	seer.alive = true
	check(dead_ok, "a dead reader is only denied, never called a liar")
	# Marked (set by hand, on someone unburdened): owned before the town, and it counts.
	w.case_script.secrets = ["marked"]
	other.secret_mod = "marked"
	other.burden_self_known = true
	_tell_all(other)
	var mr: Dictionary = Podium.press_card(w, other, _card(seer, other, n), true)
	check(mr.outcome == "marked" and mr.facts.size() == 1 and str(mr.facts[0].secret_kind) == "marked" and bool(mr.facts[0].public) and other.secret_public, "someone Marked owns it before the town: %s" % mr.lines[0].text)
	check(w.living_good().filter(func(l): return l != other).all(func(l): return l.ledger.keys().any(func(k): return str(k).begins_with("podium:%s:" % other.id))), "and every good listener hears it")
	_elsewhere(w, seer, n, ev)
	_just_answered(found.g, seer, n, ev)


## The answers drawn over `days` days' own draws, {answer: how many}.
func _tally(w, n, press: Callable) -> Dictionary:
	var day: int = w.day
	var out: Dictionary = {}
	for d in range(day, day + 200):
		w.day = d
		press.call()
		var why: String = str(w.dlog.entries.filter(func(e): return e.type == "think" and e.actor == n.id and "answers '" in str(e.reason))[-1].reason)
		var pick: String = why.get_slice("answers '", 1).get_slice("'", 0)
		out[pick] = int(out.get(pick, 0)) + 1
	w.day = day
	return out


func _elsewhere(w, seer, n, ev) -> void:
	var rd := func(a, b) -> Dictionary: return {"role": "seer", "data": {"pair": [a.id, b.id], "yes": true}, "day": 1}
	var mates: Array = w.evil_team().filter(func(m): return m.alive and m != ev)
	var goods: Array = w.living_good().filter(func(m): return m != seer and m != n)
	# Whom a good nominee suspects more than the reader, and less.
	goods.sort_custom(func(a, b): return Mind.susp(n, a.id) > Mind.susp(n, b.id))
	var hot = goods[0]
	var cold = goods[-1]
	print("  suspects %s %.3f, reader %.3f, %s %.3f" % [hot.name, Mind.susp(n, hot.id), Mind.susp(n, seer.id), cold.name, Mind.susp(n, cold.id)])
	for x in [hot, cold]:
		var fits: bool = Mind.susp(n, x.id) >= Mind.susp(n, seer.id)
		check((not Defence.look_elsewhere(w, n, rd.call(n, x), seer.id).is_empty()) == fits, "good, paired with %s: %s" % [x.name, "can point at them" if fits else "doesn't, trusting them more than the reader"])
	if not mates.is_empty():
		check(Defence.look_elsewhere(w, ev, rd.call(ev, mates[0]), seer.id).is_empty(), "evil never points at a teammate")
	check(not Defence.look_elsewhere(w, ev, rd.call(ev, hot), seer.id).is_empty(), "but can at anyone else")
	var public_t: Dictionary = _tally(w, ev, func(): Confront.town_reading(w, ev, rd.call(ev, hot), seer.id))
	var private_t: Dictionary = _tally(w, ev, func(): Confront.reading(w, ev, rd.call(ev, hot), seer.name, seer.id))
	# 200 seeded draws, an even quarter each, give or take a tenth.
	for t in [public_t, private_t]:
		check(t.size() == 4 and t.values().all(func(k): return absf(k / 200.0 - 0.25) < 0.1), "it joins the even draw (%s)" % str(t))
	check(public_t == private_t, "and the same day's draw gives the same answer in private and before the town")
	var town_said: Dictionary = Confront.town_reading(w, ev, rd.call(ev, hot), "nobody")
	check(str(town_said.line.statement) == "That reading is wrong. I'm not evil.", "no reader, nothing to point past")


## The defence answers the reading; the podium then won't take that card, but takes another that calls them evil.
func _just_answered(g, seer, n, ev) -> void:
	var w = g.w
	var e := {"day": 1, "role": "seer", "data": {"pair": [n.id, ev.id], "yes": true}, "text": "test reading", "true": true, "shared": true}
	seer.info_log = seer.info_log.filter(func(x): return int(x.day) != 1)  # in place of the night's real one
	seer.info_log.append(e)
	# The only reading there is to answer: which others have been told by now is the deal's, and any of them might weigh more.
	for m in w.npcs:
		if m != seer:
			m.info_log = []
	for l in w.living():
		if l != seer:
			Mind.apply_info(w, l, seer, e, Mind.heard_weight(l, seer), "", false, true)
	Mind.flush_beliefs(w)
	var nm: Dictionary = w.open_nomination(seer.id, n.id, "test")
	nm["case_facts"] = [_card(seer, n, ev)]  # the Seer gives the reading as its reason
	GameMeeting._defend_pending(g)
	print("  the defence answered: %s" % g.answered_reading)
	check(g.answered_reading == Mind.info_eid(seer.id, e), "the defence answers the reading against them")
	var card: Dictionary = _card(seer, n, ev)
	check(GameMeeting.press_refusal(g, card) == "They've just answered this reading.", "so it can't be pressed again")
	var other: Dictionary = _card(seer, n, ev)
	other.day = 0
	check(GameMeeting.press_refusal(g, other) == "", "another night's reading can")
	card.n = g.board.size() + 1
	g.board.append(card)
	g.state = "nomination"
	g.command("press card %d" % card.n)
	check(str(w.meeting.pending.press) == "open", "asking for it anyway doesn't spend the press")
