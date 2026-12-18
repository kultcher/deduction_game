## The player's answers passed on, cited and held to (NPC questions, stage 3; sim/player_words.gd;
## docs/design/npc_questions.md; Michael, Dec 17).
##   godot --headless --path . --script res://tools/test_player_words.gd
## One passive 7-NPC deal at its second meeting, found with FixtureSeeds (setup only: three good souls
## and one of the evil still alive). The answers go through NpcQuestions.answer, the function the
## game's answer command calls; which question is asked, and when, is test_npc_questions' business.
extends SceneTree

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")
const Social = preload("res://sim/social.gd")
const NpcQuestions = preload("res://sim/npc_questions.gd")
const PlayerWords = preload("res://sim/player_words.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var fails = 0
var checks = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_claims_unit()
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var good: Array = g.w.living_good()
		var evil: Array = g.w.living().filter(func(x): return x.is_evil())
		return {"ok": true} if good.size() >= 5 and not evil.is_empty() else {})
	_check(not found.is_empty(), "a passive 7-NPC deal has five good souls and one of the evil alive at its second meeting")
	if not found.is_empty():
		var g = found["g"]
		_relay(g)
		_evil_filter(g)
		_cited(g)
		_went_back(g)
		_nominated(g)
		_recency_limit(g)
	_minion_never_cites_demon()
	_late_relay_no_rollback()
	_two_hop_record_weight()
	_late_citation_keeps_newer()
	print("Player words: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## The player answers n's question q naming t, as the answer command does.
func _answer(g, n, q: String, ans: Dictionary, target: String = "") -> Dictionary:
	return NpcQuestions.answer(g.w, n, {"q": q, "target": target, "answers": "person" if q in ["suspect", "sure_good"] else "yesno"}, ans)


func _claims_unit() -> void:
	_check(PlayerWords.claims_of({"kind": "suspect", "target": "a"}) == [["evil", "a"]], "a top suspect says evil")
	_check(PlayerWords.claims_of({"kind": "stock", "target": "a", "answer": -1}) == [["good", "a"]], "'no, they were innocent' says good")
	_check(PlayerWords.claims_of({"kind": "count", "target": "", "answer": 2}).is_empty(), "a count names nobody")
	_check(PlayerWords.claims_of({"kind": "claim", "target": "a", "other": "b", "doubted": "b"}) == [["good", "a"], ["evil", "b"]], "picking one of two claimants says both")


## Told the player's top suspect, s passes it on; l takes it as hearsay, on its record too. A word the
## player told l directly isn't replaced.
func _relay(g) -> void:
	var w = g.w
	var good: Array = w.living_good()
	var s = good[0]
	var l = good[1]
	var t = good[2]
	_answer(g, s, "suspect", {"id": t.id})
	var items: Array = PlayerWords.share_items(w, s, l, 1.0)
	var it: Dictionary = {}
	for x in items:
		if str(x[1].about) == t.id:
			it = x[1]
	_check(not it.is_empty() and str(it.direction) == "evil" and float(it.push) == Tuning.Questions.WORD_SUSPECT, "%s may pass on that the player suspects %s" % [s.name, t.name])
	if it.is_empty():
		return
	_check(PlayerWords.share_items(w, s, t, 1.0).all(func(x): return str(x[1].about) != t.id), "but never to %s" % t.name)
	var wgt: float = PlayerWords.relay_weight(l, s.id)
	Social._deliver(w, s, l, it)
	var pw: Dictionary = l.player_words.get(t.id, {})
	_check(str(pw.get("via", "")) == s.id and is_equal_approx(float(pw.get("push", 0.0)), Tuning.Questions.WORD_SUSPECT * wgt),
		"%s holds it as hearsay: the push at the weight of passed-on word (%.3f of the asker's)" % [l.name, wgt])
	_check(str(l.claim_record.get(t.id, {}).get("type", "")) == "evil", "and it's on %s's record of the player" % l.name)
	_check(l.hearsay.any(func(h): return str(h.get("kind", "")) == "player_word"), "and among what %s heard" % l.name)
	_check(Social._told(s, l, it.key) and PlayerWords.share_items(w, s, l, 1.0).filter(func(x): return not Social._told(s, l, x[1].key)).all(func(x): return str(x[1].about) != t.id),
		"%s doesn't tell %s twice" % [s.name, l.name])
	# Told directly, then by hearsay: the direct word stands.
	var l2 = good[3]
	_answer(g, l2, "sure_good", {"id": t.id})
	var direct: Dictionary = l2.player_words.get(t.id, {}).duplicate()
	Social._deliver(w, s, l2, it)
	_check(l2.player_words.get(t.id, {}) == direct, "%s, told directly that %s is good, keeps that over the hearsay" % [l2.name, t.name])
	var cred_before_direct: Dictionary = l2.claim_record.get(t.id, {}).duplicate(true)
	var before_direct_push: Dictionary = l2.player_words.get(t.id, {}).duplicate()
	Social._deliver(w, s, l2, it)
	_check(l2.player_words.get(t.id, {}) == before_direct_push and l2.claim_record.get(t.id, {}) == cred_before_direct,
		"direct word stands and hearsay does not double-record credibility")
	# 2nd-hop attenuation & no bounce-back to the original teller.
	var bounce = Social._pick_item(w, l, s)
	_check(PlayerWords.share_items(w, l, s, 1.0).is_empty() and s.hearsay.all(func(h): return str(h.get("kind", "")) != "player_word") and (bounce == null or str(bounce.get("kind", "")) != "player_word"),
		"%s does not bounce a heard player_word back to %s" % [l.name, s.name])
	var c_hop2 = good[4]
	var hs_list: Array = l.hearsay.filter(func(h): return str(h.get("kind", "")) == "player_word" and str(h.get("about", "")) == t.id)
	_check(not hs_list.is_empty() and is_equal_approx(float(hs_list[0].get("push", 0.0)), Tuning.Questions.WORD_SUSPECT * wgt),
		"1st-hop hearsay stores the attenuated push (%.3f)" % [Tuning.Questions.WORD_SUSPECT * wgt])
	if not hs_list.is_empty():
		var wgt2: float = PlayerWords.relay_weight(c_hop2, l.id)
		Social._deliver(w, l, c_hop2, hs_list[0])
		_check(is_equal_approx(float(c_hop2.player_words.get(t.id, {}).get("push", 0.0)), Tuning.Questions.WORD_SUSPECT * wgt * wgt2),
			"2nd-hop hearsay attenuates by both relay weights (%.3f)" % [Tuning.Questions.WORD_SUSPECT * wgt * wgt2])
	# Same-day reversal gets a distinct share key so it isn't blocked by the morning's share.
	_answer(g, s, "sure_good", {"id": t.id})
	var rev_items: Array = PlayerWords.share_items(w, s, l, 1.0).filter(func(x): return str(x[1].about) == t.id)
	_check(not rev_items.is_empty() and not Social._told(s, l, rev_items[0][1].key),
		"same-day reversal uses a distinct key so %s can share it with %s" % [s.name, l.name])


## Evil passes on only the player's words that mislead.
func _evil_filter(g) -> void:
	var w = g.w
	var ev = w.living().filter(func(x): return x.is_evil())[0]
	var innocent = w.living_good()[4]
	var l = w.living_good()[3]
	_answer(g, ev, "suspect", {"id": innocent.id})
	_check(PlayerWords.share_items(w, ev, l, 1.0).any(func(x): return str(x[1].about) == innocent.id), "%s (evil) passes on that the player suspects the innocent %s" % [ev.name, innocent.name])
	_answer(g, ev, "sure_good", {"id": innocent.id})
	_check(PlayerWords.share_items(w, ev, l, 1.0).all(func(x): return str(x[1].about) != innocent.id), "but keeps quiet when the player calls them good")


## Cited at the meeting: on every other listener's record.
func _cited(g) -> void:
	var w = g.w
	var good: Array = w.living_good()
	var s = good[4]
	var t = good[3]
	_answer(g, s, "suspect", {"id": t.id})
	_check(not PlayerWords.citable(w, s, t.id, "evil").is_empty() and PlayerWords.citable(w, s, t.id, "good").is_empty(), "%s may cite the player's suspicion of %s, and only that way" % [s.name, t.name])
	PlayerWords.cited(w, s, t.id, "evil")
	var others: Array = w.living().filter(func(x): return x != s and x != t)
	_check(others.all(func(x): return str(x.claim_record.get(t.id, {}).get("type", "")) == "evil"), "cited, it's on every other listener's record")
	_check(not t.claim_record.has(t.id), "never on %s's own" % t.name)


## Telling an asker the opposite of before: the cost of a broken promise, and they say so.
func _went_back(g) -> void:
	var w = g.w
	var good: Array = w.living_good()
	var s = good[1]
	var t = good[4]
	_answer(g, s, "sure_good", {"id": t.id})
	var before: float = s.trust
	var r: Dictionary = _answer(g, s, "suspect", {"id": t.id})
	_check(s.player_answers.back().get("went_back_on", []) == [t.id], "calling %s a suspect after vouching for them goes back on it" % t.name)
	_check(r.lines.size() == 1 and str(r.lines[0].get("statement", "")) == "That's not what you told me before.", "and %s replies only that they went back on their word" % s.name)
	_check(s.trust < before and s.grievances.any(func(x): return str(x.why).begins_with("the Demonologist broke their word (")),
		"%s trusts the player less and holds it against them (%.2f -> %.2f)" % [s.name, before, s.trust])


## Nominating someone the player told an NPC was good: held to it, once.
func _nominated(g) -> void:
	var w = g.w
	var good: Array = w.living_good()
	var s = good[2]
	var t = null
	for x in w.living():
		if x != s and w.can_nominate("player", x.id) == "":
			t = x
			break
	_check(t != null, "the player can nominate someone")
	if t == null:
		return
	_answer(g, s, "sure_good", {"id": t.id})
	var before: float = s.trust
	g.state = "meeting"
	g.stock_beat = {}
	g.command("nominate %s raw" % t.id)
	_check(s.trust < before and PlayerWords.told(s, t.id).rec.get("held", false), "%s, told %s was good, holds the nomination against the player (%.2f -> %.2f)" % [s.name, t.name, before, s.trust])
	_check(PlayerWords.acted_against(w, t.id, "voted to hang").is_empty(), "once: voting for it too adds nothing")


## A vouch older than yesterday (2-day recency window: today or yesterday) is not held against the player.
func _recency_limit(g) -> void:
	var w = g.w
	var saved_day: int = int(w.day)
	var good: Array = w.living_good()
	var s = good[0]
	var t = good[3]
	w.day = 2
	_answer(g, s, "sure_good", {"id": t.id})
	w.day = 5
	_check(PlayerWords.contradicted(s, [["evil", t.id]], int(w.day)).is_empty(), "after two days, a contradictory answer is not a broken promise")
	_check(PlayerWords.acted_against(w, t.id, "nominated").is_empty(), "after two days, nominating a formerly vouched target is not held against the player")
	w.day = 3
	_check(PlayerWords.contradicted(s, [["evil", t.id]], int(w.day)) == [t.id], "within one day, a contradictory answer still holds")
	w.day = saved_day


## A Minion never cites the player against its own Demon (Michael, Dec 15 and Dec 17; #1045; Beadle on
## #1076): told the player suspects its Demon, it has nothing to cite. A Demon told the player suspects
## its Minion may cite it, as bussing a Minion is fine (Michael, Dec 15). Its own deal, found with
## FixtureSeeds: one with a living Minion and Demon at the second meeting (setup only).
func _minion_never_cites_demon() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var d = g.w.demon()
		var ms: Array = g.w.living().filter(func(x): return x.is_evil() and not C.is_demon(x.role))
		return {"ok": true} if d != null and d.alive and not ms.is_empty() else {})
	_check(not found.is_empty(), "a deal has a living Minion and Demon at its second meeting")
	if found.is_empty():
		return
	var g = found["g"]
	var w = g.w
	var d = w.demon()
	var m = w.living().filter(func(x): return x.is_evil() and not C.is_demon(x.role))[0]
	_answer(g, m, "suspect", {"id": d.id})
	_check(PlayerWords.citable(w, m, d.id, "evil").is_empty(), "%s (a Minion) never cites the player's suspicion of its Demon %s" % [m.name, d.name])
	_answer(g, d, "suspect", {"id": m.id})
	_check(not PlayerWords.citable(w, d, m.id, "evil").is_empty(), "the Demon %s may cite it against its Minion %s" % [d.name, m.name])


## A relay of yesterday's word that arrives after today's doesn't roll today's back (Codex on #1076).
func _late_relay_no_rollback() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		return {"ok": true} if g.w.living_good().size() >= 3 else {})
	if found.is_empty():
		return
	var w = found["g"].w
	var good: Array = w.living_good()
	var s = good[0]
	var l = good[1]
	var t = good[2]
	PlayerWords.hear(w, s, l, {"about": t.id, "direction": "good", "push": -0.5, "day": w.day, "q": "sure_good"}, 0.5)
	var today: Dictionary = l.player_words.get(t.id, {})
	PlayerWords.hear(w, s, l, {"about": t.id, "direction": "evil", "push": 0.5, "day": w.day - 1, "q": "suspect"}, 0.5)
	_check(not today.is_empty() and l.player_words.get(t.id, {}) == today, "%s keeps today's relayed word about %s over yesterday's arriving late" % [l.name, t.name])


## Passed on twice, the player's word goes on the record at both hops' weight, as it does on belief
## (Codex on #1077).
func _two_hop_record_weight() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		return {"ok": true} if g.w.living_good().size() >= 3 else {})
	if found.is_empty():
		return
	var w = found["g"].w
	var good: Array = w.living_good()
	var s = good[0]
	var l = good[1]
	var t = good[2]
	var weights: Array = []
	var was = w.player_statement
	w.player_statement = func(_n, _d, _t, _day, weight): weights.append(weight)
	var first_hop: float = Tuning.Questions.WORD_SUSPECT * 0.5
	PlayerWords.hear(w, s, l, {"about": t.id, "direction": "evil", "push": first_hop, "day": w.day, "q": "suspect"}, 0.5)
	w.player_statement = was
	_check(weights.size() == 1 and is_equal_approx(float(weights[0]), Tuning.Trust.CRED_WEIGHT_STATEMENT * 0.25),
		"a word passed on twice (0.5 then 0.5) goes on the record at a quarter weight (%s)" % str(weights))


## A citation of yesterday's answer keeps its day, and doesn't overwrite a listener's newer word from the
## player about the same person (Codex on #1076).
func _late_citation_keeps_newer() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		return {"ok": true} if g.w.living_good().size() >= 4 else {})
	if found.is_empty():
		return
	var w = found["g"].w
	var good: Array = w.living_good()
	var n = good[0]
	var t = good[1]
	var fresh = good[2]
	var stale = good[3]
	n.player_answers.append({"day": w.day - 1, "kind": "suspect", "target": t.id})
	fresh.claim_record[t.id] = {"type": "good", "day": w.day, "weight": 0.35}
	stale.claim_record.erase(t.id)
	var calls: Array = []
	var was = w.player_statement
	w.player_statement = func(l, dir, tid, day, _wt): calls.append([l.id, dir, tid, day])
	PlayerWords.cited(w, n, t.id, "evil")
	w.player_statement = was
	_check(not calls.any(func(c): return c[0] == fresh.id), "%s, told today that %s is good, keeps that over yesterday's suspicion cited late" % [fresh.name, t.name])
	_check(calls.any(func(c): return c[0] == stale.id and int(c[3]) == w.day - 1), "and the citation goes on other records under the day it was said (%s)" % str(calls.filter(func(c): return c[0] == stale.id)))

