## The Seer's target choice (reading_interpretation.md §2.1, Michael, Nov 21).
## - It looks for the Demon, not just for evil: someone its own "no" cleared of being the
##   Demon isn't its first pick, however evil it thinks them.
## - After a "yes" not yet narrowed down, a focused Seer re-checks one of the two beside
##   someone fresh or someone it trusts as good (one it has cleared, else its least
##   suspected), on a coin flip (Michael, Nov 21).
extends SceneTree
const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _seer(sd: int):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	var w = g.w
	var sr = w.living_good()[0]
	var holder = w.npc_with_role("seer")
	if holder != null and holder != sr:
		holder.role = sr.role
	sr.role = "seer"
	sr.traits["insight"] = 0.95
	sr.info_log = []
	sr.cleared = {}
	# The readings below are written in by hand, so no refresh has judged them: rank by
	# suspicion (the fallback) to test the pick rules alone. demon_ranked is checked below.
	load("res://workshop/own_gift_doubt.gd").clear(sr)
	w.day = 2
	return [w, sr]

func _reading(sr, day: int, pair: Array, yes: bool) -> void:
	sr.info_log.append({"role": "seer", "day": day, "data": {"pair": pair, "yes": yes}, "text": "x", "shared": false})
	if not yes:
		for i in pair:
			sr.cleared[i] = true

func _init() -> void:
	# Demon, not just evil: the most suspected person, cleared by its own "no", isn't re-checked.
	var top_cleared: int = 0
	var top_open: int = 0
	var scattered_n: int = 0
	for sd in range(9600, 9630):
		var ws = _seer(sd)
		var w = ws[0]
		var sr = ws[1]
		var others: Array = w.living().filter(func(m): return m != sr)
		for i in range(others.size()):
			sr.suspicion[others[i].id] = 0.9 - 0.05 * i
		_reading(sr, 0, [others[0].id, others[5].id], false)
		var picks: Array = Mind.seer_picks(w, sr)
		# The rule is the focused look's: a scattered look (its focus roll failed) picks two at
		# random, and isn't what this measures.
		var scattered: bool = w.dlog.entries.any(func(e): return e["type"] == "think" and e["actor"] == sr.id and str(e["data"].get("topic", "")) == "seer_pick" and "scattered look" in str(e["reason"]))
		if scattered:
			scattered_n += 1
			continue
		top_cleared += int(others[0].id in picks)
		top_open += int(others[1].id in picks)
	print("cleared top suspect picked %d/%d focused looks; next suspect picked %d (%d scattered looks left out)" % [top_cleared, 30 - scattered_n, top_open, scattered_n])
	_check(top_cleared == 0, "a Seer never re-checks someone its own \"no\" cleared as its top Demon suspect")
	_check(top_open >= 15, "it looks at its likeliest Demon instead")
	_scattered()
	# Narrowing a "yes": one of the two again, beside someone it has cleared.
	var narrowed: int = 0
	var beside_cleared: int = 0
	var beside_fresh: int = 0
	for sd in range(9630, 9660):
		var ws = _seer(sd)
		var w = ws[0]
		var sr = ws[1]
		var others: Array = w.living().filter(func(m): return m != sr)
		for i in range(others.size()):
			sr.suspicion[others[i].id] = 0.5
		var a = others[0]
		var b = others[1]
		var c = others[2]
		var d = others[3]
		sr.suspicion[a.id] = 0.8  # its top suspect is in the "yes"
		_reading(sr, 0, [c.id, d.id], false)
		_reading(sr, 1, [a.id, b.id], true)
		var picks: Array = Mind.seer_picks(w, sr)
		var last: Array = w.dlog.entries.filter(func(x): return x["type"] == "think" and x["actor"] == sr.id and x.get("data", {}).get("topic", "") == "seer_pick")
		var narrowing: bool = not last.is_empty() and "narrows" in str(last[-1].get("reason", ""))
		var has_one: bool = (a.id in picks) != (b.id in picks)
		narrowed += int(narrowing and has_one)
		beside_cleared += int(narrowing and has_one and (c.id in picks or d.id in picks))
		beside_fresh += int(narrowing and has_one and not (c.id in picks or d.id in picks))
	print("after a yes: one of the two re-checked %d/30, beside someone cleared %d, someone fresh %d" % [narrowed, beside_cleared, beside_fresh])
	_check(narrowed >= 15, "after a \"yes\", a sharp Seer usually re-checks one of the two")
	_check(beside_cleared + beside_fresh == narrowed and beside_cleared >= 5 and beside_fresh >= 5, "narrowing, beside someone it has cleared or someone fresh, about half each")
	# Its top suspect isn't in the "yes" (Michael, Nov 22): it reads its top suspect instead.
	var ws3 = _seer(9661)
	var w3 = ws3[0]
	var sr3 = ws3[1]
	var o3: Array = w3.living().filter(func(m): return m != sr3)
	for i in range(o3.size()):
		sr3.suspicion[o3[i].id] = 0.5
	sr3.suspicion[o3[5].id] = 0.9
	_reading(sr3, 1, [o3[0].id, o3[1].id], true)
	var ranked3: Array = Mind.ranked_suspects(w3, sr3)
	_check(C.role_def("seer")._narrowing_pick(w3, sr3, ranked3, {}, {o3[0].id: 1, o3[1].id: 1}).is_empty(), "with its top suspect outside the \"yes\", it doesn't narrow")
	# Once narrowed (the partner cleared since), the "yes" is settled and no longer narrowed.
	var ws2 = _seer(9660)
	var w2 = ws2[0]
	var sr2 = ws2[1]
	var o2: Array = w2.living().filter(func(m): return m != sr2)
	_reading(sr2, 0, [o2[0].id, o2[1].id], true)
	_reading(sr2, 1, [o2[1].id, o2[2].id], false)
	_check(C.role_def("seer")._narrowing_pick(w2, sr2, o2, {}, {o2[0].id: 1}).is_empty(), "once one of the two is cleared, the \"yes\" is narrowed down")
	# The likeliest Demon, not the likeliest evil (Lantern's DemonCandidates): one it's sure is
	# evil but the joint judgement puts outside the Demon's seat ranks below a half-suspect.
	var wsd = _seer(9661)
	var wd = wsd[0]
	var srd = wsd[1]
	var od: Array = wd.living().filter(func(m): return m != srd)
	for m in od:
		srd.suspicion[m.id] = 0.2
	srd.suspicion[od[0].id] = 0.9
	srd.suspicion[od[1].id] = 0.5
	# Its chances of each being the Demon (DemonCandidates.demon_chances_of_npc): the one it's
	# surest is evil (od[0]) is, by its readings, a Minion; the half-suspect (od[1]) is likelier
	# the Demon.
	var dmap: Dictionary = {}
	for m in od:
		dmap[m.id] = 0.05
	dmap[od[0].id] = 0.04
	dmap[od[1].id] = 0.5
	srd.set_meta(load("res://workshop/own_gift_doubt.gd").META, {"view": {}, "listener": {}, "held": [], "demon_chances": dmap})
	var rd: Array = C.role_def("seer").demon_ranked(wd, srd, Mind)
	_check(rd[0] == od[1] and rd.find(od[0]) > 0, "it ranks the likeliest Demon first, above someone it's surer is evil but not the Demon")
	srd.remove_meta(load("res://workshop/own_gift_doubt.gd").META)
	_check(C.role_def("seer").demon_ranked(wd, srd, Mind)[0] == od[0], "with no refresh staged, its suspicion alone")
	# Narrowing beside someone trusted as good: the least suspected of evil, not the least
	# likely Demon (Codex on #549). A Minion it's sure of ranks last as a Demon but is no
	# trusted partner.
	var wt = _seer(9662)
	var wtw = wt[0]
	var srt = wt[1]
	var ot: Array = wtw.living().filter(func(m): return m != srt)
	for m in ot:
		srt.suspicion[m.id] = 0.3
	srt.suspicion[ot[0].id] = 0.6
	srt.suspicion[ot[1].id] = 0.5
	srt.suspicion[ot[2].id] = 0.95  # the sure Minion
	srt.suspicion[ot[3].id] = 0.0   # the one it trusts
	_reading(srt, 1, [ot[0].id, ot[1].id], true)
	var demon_order: Array = [ot[0]] + ot.slice(1).filter(func(m): return m != ot[2]) + [ot[2]]
	var trusted_seen := false
	var minion_seen := false
	for k in range(12):
		srt.dialogue_memory.clear()
		wtw.day = 2 + k
		var np: Array = C.role_def("seer")._narrowing_pick(wtw, srt, demon_order, {}, {ot[0].id: 1, ot[1].id: 1}, {ot[0].id: true, ot[1].id: true}, Mind.ranked_suspects(wtw, srt))
		if np.size() == 3 and np[2] == "whom it trusts":
			trusted_seen = trusted_seen or np[1] == ot[3]
			minion_seen = minion_seen or np[1] == ot[2]
	_check(trusted_seen and not minion_seen, "beside someone it trusts, it picks the least suspected, never the Minion it's sure of")
	print("Seer targets: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A scattered look (its focus roll failed) picks two it hasn't checked, as its log says: never
## one its own "no" cleared while others are left (Bailiff's full run of #627, seed 9616).
func _scattered() -> void:
	var looks := 0
	var ok := true
	for sd in range(9600, 9700):
		var ws = _seer(sd)
		var w = ws[0]
		var sr = ws[1]
		sr.traits["insight"] = 0.0
		var others: Array = w.living().filter(func(m): return m != sr)
		for i in range(others.size()):
			sr.suspicion[others[i].id] = 0.9 - 0.05 * i
		_reading(sr, 0, [others[0].id, others[5].id], false)
		var n0: int = w.dlog.entries.size()
		var picks: Array = Mind.seer_picks(w, sr)
		var scattered: bool = w.dlog.entries.slice(n0).any(func(e): return e["type"] == "think" and str(e["data"].get("topic", "")) == "seer_pick" and "scattered look" in str(e["reason"]))
		if not scattered:
			continue
		looks += 1
		ok = ok and not (others[0].id in picks) and not (others[5].id in picks)
	_check(looks >= 20 and ok, "a scattered look never picks someone its own \"no\" cleared (%d looks)" % looks)
