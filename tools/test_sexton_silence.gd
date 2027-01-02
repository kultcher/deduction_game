## The town grows doubtful of a Sexton that never tolls (Michael, Nov 30, BACKLOG "Sexton
## bluffs"; option (a), Dec 4). A real Sexton tolls once and tells the town once the bell has worn off, so a claimed Sexton who stayed alive
## and never told of a toll is less likely the real one as the days pass
## (RoleConstraints.sexton_silence_factors). The chances are the sim's own for a
## Sexton that waits for a night that matters or doesn't (Sexton.rung_by), from the public record.
##   godot --headless --path . --script res://tools/test_sexton_silence.gd
extends SceneTree

const RC = preload("res://workshop/role_constraints.gd")
const History = preload("res://workshop/live_history.gd")
const Domain = preload("res://workshop/world_domain.gd")
const Caches = preload("res://workshop/caches.gd")
const Sexton = preload("res://sim/roles/sexton.gd")
const Tuning = preload("res://sim/tuning.gd")
const Connections = preload("res://workshop/connections.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _view(day: int, events: Array, town: Array = ["sexton", "seer", "clerk", "medium", "warden"]) -> Dictionary:
	var people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": "market"})
	return {"people": people, "cards": [], "evil_count": 2, "day": day, "alignment_epoch": "Original alignment", "live_activity": true,
		"timeline": History.from_events(events), "script_town": town, "script_minions": ["poisoner"], "script_demons": ["demon"],
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked"]}}


func _claim(src: String, day: int) -> Dictionary:
	return {"id": "claim:%s" % src, "fact_id": "claim:%s" % src, "kind": "claim", "role": "sexton", "source": src, "data": {},
		"observed_at": {"day": day, "phase": "evening"}}


func _night(living: int, dead: int, hanged: bool) -> Dictionary:
	return {"living": living, "dead": dead, "executed_today": hanged}


func _init() -> void:
	# Night 0's kill (g, dead before night 1), a hanging on day 1 (f) and day 2 (e, the Demon's
	# kill that night too: d).
	var events: Array = [
		{"kind": "demon_death", "subjects": ["g"], "at": {"day": 0}},
		{"kind": "execution", "subjects": ["f"], "at": {"day": 1}},
		{"kind": "execution", "subjects": ["e"], "at": {"day": 2}},
		{"kind": "demon_death", "subjects": ["d"], "at": {"day": 2}},
	]
	var claim: Dictionary = _claim("c", 1)
	# Day 5: nights 1 and 2 have run their course (told by the meetings of days 3 and 4).
	var f5: Array = RC.sexton_silence_factors(_view(5, events), [claim])
	# Night 1: f was hanged that day, g dead: 5 living. Night 2: e hanged that day, d dies
	# that night (still alive at its start): 4 living, so "few left" too.
	var p_none: float = 1.0 - Sexton.rung_by([_night(5, 2, true), _night(4, 3, true)], ["poisoner"])
	check(f5.size() == 1 and int(f5[0][0]) == 2, "a claimed Sexton with no toll told is weighed (%s)" % [f5])
	if f5.size() == 1:
		check(is_equal_approx(float(f5[0][1]), 1.0 / p_none), "its evil worlds take 1 / P, P the chance a real Sexton hadn't tolled by night 2 (%.4f, P %.4f)" % [float(f5[0][1]), p_none])
	var f6: Array = RC.sexton_silence_factors(_view(6, events), [claim])
	check(f6.size() == 1 and float(f6[0][1]) > float(f5[0][1]) if f5.size() == 1 else false, "the doubt grows as the days pass (%s against %s)" % [f6, f5])
	# A Sexton that thinks holds the bell for a night that matters, so silence says less where there is something to wait for (Michael, Dec 31).
	var plain: Dictionary = _view(5, events)
	plain.script_minions = ["changeling"]
	check(float(RC.sexton_silence_factors(plain, [claim])[0][1]) > float(f5[0][1]), "silence tells more against a Sexton with nothing to wait for (%.2f, against %.2f)" % [float(RC.sexton_silence_factors(plain, [claim])[0][1]), float(f5[0][1])])
	# However long it goes on, a real one may still be waiting.
	check(float(RC.sexton_silence_factors(_view(12, events), [claim])[0][1]) <= 1.0 / (1.0 - Tuning.Roles.SEXTON.toll_sure_at_most) + 1e-6, "and a long silence never makes it certain")
	check(RC.sexton_silence_factors(_view(3, events), [claim]).is_empty(), "on day 3 a first-night toll could still be kept quiet: no doubt yet")
	var told: Dictionary = {"id": "toll:c", "fact_id": "toll:c", "kind": "report", "role": "sexton", "source": "c", "data": {"night": 1},
		"observed_at": {"day": 3, "phase": "evening"}}
	check(RC.sexton_silence_factors(_view(5, events), [claim, told]).is_empty(), "a Sexton who told of a toll draws no doubt")
	var held: Dictionary = _view(5, events)
	held.cards = [told]
	check(RC.sexton_silence_factors(held, [claim]).is_empty(), "nor when the toll is a card the listener holds outside the case")
	check(RC.sexton_silence_factors(_view(5, events, ["seer", "clerk"]), [claim]).is_empty(), "no doubt from silence on a script without a Sexton (the claim is already a bluff)")
	var dead_early: Array = events + [{"kind": "execution", "subjects": ["c"], "at": {"day": 1}}]
	check(RC.sexton_silence_factors(_view(6, dead_early), [claim]).is_empty(), "a Sexton hanged before the first night it could toll draws none")
	# Codex on #755: a toll is told at the meeting two days after its night, so a claimant who
	# died before telling had no chance to: that night says nothing.
	var killed_n1: Array = events + [{"kind": "demon_death", "subjects": ["c"], "at": {"day": 1}}]
	check(RC.sexton_silence_factors(_view(6, killed_n1), [claim]).is_empty(), "a Sexton killed on the first night (dead before telling) draws none")
	var hanged_d3: Array = events + [{"kind": "execution", "subjects": ["c"], "at": {"day": 3}}]
	check(RC.sexton_silence_factors(_view(6, hanged_d3), [claim]).is_empty(), "nor one hanged on day 3, before the meeting that would tell of a first-night toll")
	var killed_n3: Array = events + [{"kind": "demon_death", "subjects": ["c"], "at": {"day": 3}}]
	var f_n3: Array = RC.sexton_silence_factors(_view(6, killed_n3), [claim])
	var p_n1: float = 1.0 - Sexton.rung_by([_night(5, 2, true)], ["poisoner"])
	check(f_n3.size() == 1 and is_equal_approx(float(f_n3[0][1]), 1.0 / p_n1), "one killed on the third night counts only the first night, whose toll it lived to tell (%s, expected %.4f)" % [f_n3, 1.0 / p_n1])
	# Codex on #755: silenced at the meeting that would have told of a first-night toll, the
	# claimant had no chance to: on day 4 nothing counts; on day 5 the day-4 meeting did.
	var silenced_d3: Array = events + [{"kind": "silenced", "subjects": ["c"], "at": {"day": 3}}]
	check(RC.sexton_silence_factors(_view(4, silenced_d3), [claim]).is_empty(), "a Sexton silenced at the day-3 meeting draws none on day 4")
	var silenced_d4: Array = events + [{"kind": "silenced", "subjects": ["c"], "at": {"day": 4}}]
	var f_sil5: Array = RC.sexton_silence_factors(_view(5, silenced_d4), [claim])
	check(f_sil5.size() == 1 and is_equal_approx(float(f_sil5[0][1]), 1.0 / p_n1), "silenced on day 4, on day 5 the first night counts (the day-3 meeting was free) but not the second (%s, expected %.4f)" % [f_sil5, 1.0 / p_n1])
	var quoted: Dictionary = claim.duplicate()
	quoted["quoted"] = true
	check(RC.sexton_silence_factors(_view(5, events), [quoted]).is_empty(), "a quoted claim is someone else's word: none")
	# The weight reaches the role check: the worlds where c is evil gain against those where c
	# is the real Sexton.
	var view: Dictionary = _view(6, events)
	view.cards = [claim]
	Caches.clear_all()
	var worlds: Array = Domain.worlds(view)
	var wts: PackedFloat64Array = RC.bluff_weights(view, worlds, [claim])
	var ic: int = 2
	var evil_w: float = 0.0
	var good_w: float = 0.0
	for i in range(worlds.size()):
		if int(worlds[i].evil) & (1 << ic):
			evil_w = maxf(evil_w, float(wts[i]))
		else:
			good_w = maxf(good_w, float(wts[i]))
	check(evil_w > good_w * float(f6[0][1]) * 0.99 * Tuning.Workshop.BLUFF_WEIGHT if f6.size() == 1 else false,
		"the role check's bluff weights carry it: c evil %.4f, c good %.4f" % [evil_w, good_w])
	# Regression (Lantern on #1287): a publicly claimed Sexton is read without a Sexton card in
	# the judged set (PublicEvidence.claim_cards), and its silence is weighed by view.day. The
	# Connections judge key must include the day when such a public claim exists.
	var pub_events: Array = [{"kind": "public_claim", "by": "c", "subjects": ["c"], "data": {"role": "sexton"}, "at": {"day": 1}}]
	var v4: Dictionary = _view(4, pub_events)
	var v6: Dictionary = _view(6, pub_events)
	var bare_t: Dictionary = {"cards": [], "conclusion": {"type": "evil", "target": "c"}}
	var pub_listener: Dictionary = {"id": "a", "knowledge": {"own_reports": []}, "npc_trust": {}, "reading_reliability": {}}
	check(Connections.judge_key(v4, bare_t, pub_listener, [], false) != Connections.judge_key(v6, bare_t, pub_listener, [], false),
		"judge_key separates day 4 and day 6 when a Sexton is claimed in public with no Sexton card")
	var ctx4: Dictionary = Connections._prepare_key_ctx(v4, bare_t, pub_listener)
	var ctx6: Dictionary = Connections._prepare_key_ctx(v6, bare_t, pub_listener)
	check(Connections._judge_key_fast(ctx4, bare_t, pub_listener, [], false) != Connections._judge_key_fast(ctx6, bare_t, pub_listener, [], false),
		"_judge_key_fast separates day 4 and day 6 when a Sexton is claimed in public with no Sexton card")
	# A claimed burden weighed beside the silent Sexton: both ways of making the key say the same, and still tell the silence apart
	# (Connections._mix_key_inner; #1817). Connections.cache_verify compares them.
	var burden: Dictionary = {"id": "omen:b", "fact_id": "omen:b", "kind": "secret_claim", "role": "", "source": "b", "subject": "b", "subjects": ["b"], "data": {"secret_kind": "ill_omened"},
		"observed_at": {"day": 3, "phase": "evening"}}
	var both: Dictionary = _view(5, events)
	both.cards = [claim, burden]
	both.world_options.modifiers = ["marked", "ill_omened"]
	var both_ids: Array = [claim.id, burden.id]
	var both_ctx: Dictionary = Connections._prepare_key_ctx(both, bare_t, pub_listener)
	check(not RC.burden_claim_factors(both, [burden]).is_empty() and not RC.sexton_silence_factors(both, both.cards).is_empty(), "a claimed burden and a silent Sexton are both weighed")
	check(Connections._judge_key_fast(both_ctx, bare_t, pub_listener, both_ids, false) == Connections.judge_key(both, bare_t, pub_listener, both_ids, false),
		"with both, the fast key and the full one agree")
	var late: Dictionary = both.duplicate(true)
	late.day = 6
	check(Connections._mix_key(late, pub_listener, late.cards) != Connections._mix_key(both, pub_listener, both.cards), "and a longer silence is a new judgement")
	print("Sexton silence: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
