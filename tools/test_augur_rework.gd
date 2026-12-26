## The Augur rework (docs/design/augur_rework.md; Michael, Nov 21-22, released Nov 28): the
## judge's level chances and the sim's reading.
##   - Hot: the Demon of that day at the Augur's place; Warm: the Demon elsewhere on the block,
##     or a Minion at the place; Cold: neither. A good Marked soul registers as the Demon at
##     Setup.MARKED_CHECK_CHANCE. Chances by person from where they may have been.
##   - A Scion that rose after the reading was a Minion that day: the Demon of the day is the
##     hanged soul, at the Scion's odds (as the Seer's reading).
##   - The sim: the first free part of the day spent out, at a town place; Hot/Warm/Cold from where
##     everyone truly was; a part at home is passed over.
##   godot --headless --path . --script res://tools/test_augur_rework.gd
extends SceneTree

const Solver = preload("res://workshop/solver.gd")
const Tuning = preload("res://sim/tuning.gd")
const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _pres(rows: Array) -> PackedFloat64Array:
	var p := PackedFloat64Array()
	for r in rows:
		p.append(float(r[0]))
		p.append(float(r[1]))
	return p

func _near(a: float, b: float) -> bool:
	return absf(a - b) < 1e-9

func _init() -> void:
	# Person 0 is the Augur; 1 was at the place for sure, 2 on the block elsewhere, 3 far away,
	# 4 at the place half the time.
	var pres: PackedFloat64Array = _pres([[0, 0], [1, 0], [0, 1], [0, 0], [0.5, 0.25]])
	var probs = func(demon: int, evil: int, marked: int) -> Array:
		return Solver.augur_level_probs(pres, 0, demon, evil, marked)
	var p1: Array = probs.call(1, 1 << 1, -1)
	check(_near(p1[2], 1.0), "the Demon surely at the place: Hot for certain")
	var p2: Array = probs.call(2, 1 << 2, -1)
	check(_near(p2[1], 1.0), "the Demon surely elsewhere on the block: Warm")
	var p3: Array = probs.call(3, 1 << 3, -1)
	check(_near(p3[0], 1.0), "the Demon far away and no Minion near: Cold")
	var p3m: Array = probs.call(3, (1 << 3) | (1 << 1), -1)
	check(_near(p3m[1], 1.0), "a Minion surely at the place: Warm, not Hot")
	var p3n: Array = probs.call(3, (1 << 3) | (1 << 2), -1)
	check(_near(p3n[0], 1.0), "a Minion only on the block: still Cold")
	var p4: Array = probs.call(4, 1 << 4, -1)
	check(_near(p4[2], 0.5) and _near(p4[1], 0.25) and _near(p4[0], 0.25), "the Demon at the place half the time: Hot 0.5, Warm 0.25, Cold 0.25")
	var mk: Array = probs.call(3, 1 << 3, 1)
	var reg: float = Tuning.Setup.MARKED_CHECK_CHANCE  # the judge's chance (Michael, Dec 6: the Augur mirrors the Seer)
	check(_near(mk[2], reg) and _near(mk[0], 1.0 - reg), "a Marked soul at the place: a false Hot at the Marked chance (%.2f)" % mk[2])
	check(_near(probs.call(3, 1 << 3, 2)[1], reg), "a Marked soul on the block: a false Warm at the Marked chance")
	var sums_ok: bool = true
	for p in [p1, p2, p3, p3m, p4, mk]:
		sums_ok = sums_ok and _near(float(p[0]) + float(p[1]) + float(p[2]), 1.0)
	check(sums_ok, "the three levels always add to one")
	# The world's chance, and the Augur itself never the Demon.
	var spec: Dictionary = {"src_idx": 0, "level": 2, "pres": pres, "later": [], "minion_roles": 2}
	check(_near(Solver.augur_world_outcome_prob({"demon": 1, "evil": 1 << 1, "marked": -1}, spec), 1.0)
		and _near(Solver.augur_world_outcome_prob({"demon": 3, "evil": 1 << 3, "marked": -1}, spec), 0.0)
		and _near(Solver.augur_world_outcome_prob({"demon": 0, "evil": 1, "marked": -1}, spec), 0.0),
		"a Hot fits the Demon at the place, not one far away, and never the Augur as the Demon")
	# A Scion that rose after: the hanged soul 1 was the Demon that day; the Demon now (3, far away)
	# was then a Minion. Hot fits through the hanged one, at the Scion's odds.
	var scion: Dictionary = spec.duplicate(true)
	scion["later"] = [[1, 1 << 3]]
	var p_sc: float = Solver.augur_world_outcome_prob({"demon": 3, "evil": (1 << 3) | (1 << 1), "marked": -1}, scion)
	var r: float = 1.0 / 2.0
	check(_near(p_sc, (0.0 + r * 1.0) / (1.0 + r)), "a Scion that rose after reads the hanged Demon of that day, at the Scion's odds (%.3f)" % p_sc)
	check(_near(Solver.augur_world_outcome_prob({"demon": 3, "evil": 1 << 3, "marked": -1}, scion), 0.0),
		"no rise when the hanged soul wasn't evil in this world")
	# A picked explanation of a Hot (Codex on #609): the Marked soul 2, only ever on the block,
	# can't explain it even where the Demon (1) was at the place; one the listener holds no
	# record of isn't ruled out.
	var picked: Dictionary = spec.duplicate(true)
	picked["picked_idx"] = 2
	picked["picked_known"] = true
	check(_near(Solver.augur_world_outcome_prob({"demon": 1, "evil": 1 << 1, "marked": 2}, picked), 0.0),
		"a picked person known to be away from the place doesn't explain the Hot")
	picked["picked_known"] = false
	check(Solver.augur_world_outcome_prob({"demon": 1, "evil": 1 << 1, "marked": 2}, picked) > 0.0,
		"one with no record of where they were isn't ruled out")
	picked["picked_idx"] = 4
	picked["picked_known"] = true
	check(Solver.augur_world_outcome_prob({"demon": 4, "evil": 1 << 4, "marked": -1}, picked) > 0.0,
		"one who may have been at the place may explain it")
	_content_check()
	_parity()
	_sim()
	print("Augur rework: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)

## The C# kernel's chance agrees with the GDScript reference, on random presence and worlds.
func _parity() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var bridge = load("res://workshop/solver_backend.gd")._bridge()
	var worst: float = 0.0
	for t in range(300):
		var n: int = 7
		var rows: Array = []
		for j in range(n):
			var at: float = rng.randf() if rng.randf() < 0.7 else 0.0
			rows.append([at, rng.randf() * (1.0 - at)])
		var pres: PackedFloat64Array = _pres(rows)
		var src: int = rng.randi() % n
		var demon: int = rng.randi() % n
		var evil: int = (1 << demon) | (1 << (rng.randi() % n))
		var marked: int = (rng.randi() % n) if rng.randf() < 0.5 else -1
		var later: Array = [[rng.randi() % n, rng.randi() % (1 << n)]] if rng.randf() < 0.4 else []
		var level: int = rng.randi() % 3
		var spec: Dictionary = {"src_idx": src, "level": level, "pres": pres, "later": later, "minion_roles": rng.randi() % 3}
		var gd: float = Solver.augur_world_outcome_prob({"demon": demon, "evil": evil, "marked": marked}, spec)
		var blob := PackedFloat64Array([float(n), float(spec.minion_roles), float(later.size())])
		for lh in later:
			blob.append(float(lh[0]))
			blob.append(float(lh[1]))
		blob.append_array(pres)
		var cs: float = float(bridge.CaseEvalAugurWorldProb(blob, src, demon, evil, marked, level))
		worst = maxf(worst, absf(cs - gd))
	check(worst < 1e-12, "the C# kernel's Augur chance matches the GDScript reference on 300 random cases (worst %s)" % str(worst))

## The sim's reading: the first free part of the day, at a town place, the level as the truth
## stands; none for a first free part at home.
func _sim() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(1, 10)
	var w = g.w
	var Augur = C.role_def("augur")
	var a = w.living_good()[0]
	var others: Array = w.npcs.filter(func(m): return m != a)
	w.day = 2
	w.phase = C.NIGHT  # the Augur learns at the start of the night (Michael, Dec 7)
	a.work_phases = [C.MORNING]
	var loc: String = "tavern"
	var other_loc: String = "wharf"
	a.history[w.time_key(2, C.AFTERNOON)] = loc
	var demon = w.by_id[w.demon_id]
	for m in others:
		m.history[w.time_key(2, C.AFTERNOON)] = other_loc
		m.secret_mod = "" if m.secret_mod == "marked" else m.secret_mod
	check(Augur.first_free(w, a, 2) == {"phase": C.AFTERNOON, "loc": loc}, "the first free part is the afternoon when it works the morning")
	check(str(Augur.true_level(w, a, 2, C.AFTERNOON, loc).level) == "cold", "nobody near: Cold")
	demon.history[w.time_key(2, C.AFTERNOON)] = loc
	check(str(Augur.true_level(w, a, 2, C.AFTERNOON, loc).level) == "hot", "the Demon at the same place: Hot")
	demon.history[w.time_key(2, C.AFTERNOON)] = "well"
	check(str(Augur.true_level(w, a, 2, C.AFTERNOON, loc).level) == "warm", "the Demon elsewhere on the block (the well, by the tavern): Warm")
	demon.history[w.time_key(2, C.AFTERNOON)] = other_loc
	var minion = w.npcs.filter(func(m): return m.is_evil() and m.id != w.demon_id)[0]
	minion.history[w.time_key(2, C.AFTERNOON)] = loc
	check(str(Augur.true_level(w, a, 2, C.AFTERNOON, loc).level) == "warm", "a Minion at the same place: Warm")
	minion.history[w.time_key(2, C.AFTERNOON)] = other_loc
	var turned = others.filter(func(m): return not m.is_evil() and m.secret_mod != "marked")[0]
	turned.alignment = "evil"
	turned.history[w.time_key(2, C.AFTERNOON)] = loc
	check(str(Augur.true_level(w, a, 2, C.AFTERNOON, loc).level) == "cold", "a soul the curse turned keeps its good role: no Warm, as the judge's evil team")
	turned.alignment = "good"
	turned.history[w.time_key(2, C.AFTERNOON)] = other_loc
	# A Marked soul at the place beside the Demon: the Hot is accurate whether or not it
	# registers (Codex on #609); without the Demon, a registered Hot is false.
	var mk_soul = others.filter(func(m): return not m.is_evil())[0]
	var mk_old: String = mk_soul.secret_mod
	mk_soul.secret_mod = "marked"
	mk_soul.history[w.time_key(2, C.AFTERNOON)] = loc
	demon.history[w.time_key(2, C.AFTERNOON)] = loc
	var acc_ok: bool = true
	var reg_seen: bool = false
	for _t in range(40):
		var r_acc: Dictionary = Augur.generate_reading(w, a, {"night_start": true}, null)
		if a.gift_broken() or r_acc.is_empty():
			continue
		reg_seen = reg_seen or str(r_acc.get("why", "")) != ""
		acc_ok = acc_ok and bool(r_acc.get("true", false))
	check(acc_ok and (reg_seen or a.gift_broken()), "a Hot the Demon at the place makes is accurate even when a Marked soul there registers too")
	demon.history[w.time_key(2, C.AFTERNOON)] = other_loc
	var false_ok: bool = true
	for _t2 in range(40):
		var r_mk: Dictionary = Augur.generate_reading(w, a, {"night_start": true}, null)
		if a.gift_broken() or r_mk.is_empty():
			continue
		false_ok = false_ok and (bool(r_mk.get("true", true)) == (str(r_mk.data.level) == "cold"))
	check(false_ok, "a Marked soul alone: a Hot it makes is false, a Cold is true")
	# A broken gift that lands on the level no Marked soul touched tells the truth (Codex on #609).
	a.poisoned = true
	var broken_ok: bool = true
	var landed: bool = false
	for _t3 in range(40):
		var r_b: Dictionary = Augur.generate_reading(w, a, {"night_start": true}, null)
		if r_b.is_empty():
			continue
		var lv: String = str(r_b.data.level)
		landed = landed or lv == "cold"
		broken_ok = broken_ok and (bool(r_b.get("true", true)) == (lv == "cold"))
	a.poisoned = false
	check(broken_ok and landed, "a broken gift's Cold beside a registering Marked soul is accurate; any other level isn't")
	mk_soul.secret_mod = mk_old
	mk_soul.history[w.time_key(2, C.AFTERNOON)] = other_loc
	var e: Dictionary = Augur.generate_reading(w, a, {"night_start": true}, null)
	check(e.get("data", {}) == {"level": "cold", "phase": C.AFTERNOON, "loc": loc} or a.gift_broken(), "the reading names the level, the part of the day and the place (%s)" % [e.get("data", {})])
	a.work_phases = []
	a.history[w.time_key(2, C.MORNING)] = "home:" + a.home_block
	check(Augur.first_free(w, a, 2) == {"phase": C.AFTERNOON, "loc": loc}, "a free part spent at home is passed over for the next one out (Michael, Dec 23)")
	a.history[w.time_key(2, C.AFTERNOON)] = "home:" + a.home_block
	a.history[w.time_key(2, C.EVENING)] = loc
	check(Augur.first_free(w, a, 2) == {"phase": C.EVENING, "loc": loc}, "even an evening")
	a.history[w.time_key(2, C.EVENING)] = "home:" + a.home_block
	check(Augur.first_free(w, a, 2).is_empty() and Augur.generate_reading(w, a, {"night_start": true}, null).is_empty(), "none out in town, no reading")


## The GDScript content check (the live reasoner's _report_holds) takes a Hot's explanation
## and refuses one on a Warm or a Cold (Codex on #609).
func _content_check() -> void:
	var view: Dictionary = {"people": [{"id": "s", "name": "s", "home": "square"}, {"id": "d", "name": "d", "home": "docks"}, {"id": "x", "name": "x", "home": "hill"}]}
	var world: Dictionary = {"demon": 1, "evil": 1 << 1, "marked": -1}
	var hot: Dictionary = {"kind": "report", "role": "augur", "source": "s", "data": {"level": "hot", "phase": 0, "loc": "tavern"}}
	var warm: Dictionary = hot.duplicate(true)
	warm.data.level = "warm"
	check(Solver._report_content_impl(view, world, hot, {"positive": ["d"]}, false), "a Hot explained by the Demon holds")
	check(not Solver._report_content_impl(view, world, warm, {"positive": ["d"]}, false), "a Warm takes no explanation")
	# A Scion rose after the reading: d, the Demon of that day, was hanged on day 3 and x is the
	# Demon now. Naming d explains the Hot where d was evil; naming a good hanged soul doesn't.
	var six: Array = view.people.duplicate(true)
	for extra in ["e1", "e2", "e3"]:
		six.append({"id": extra, "name": extra, "home": "square"})
	var sv: Dictionary = {"people": six, "script_minions": ["scion"],
		"timeline": {"executions": {"3": ["d"]}, "death_ticks": {}}}
	var hot2: Dictionary = hot.duplicate(true)
	hot2["observed_at"] = {"day": 2, "phase": "afternoon"}
	var risen: Dictionary = {"demon": 2, "evil": (1 << 1) | (1 << 2), "marked": -1}
	var mask_ok: bool = Solver.augur_later_hanged_mask(sv, 2) == (1 << 1)
	check(mask_ok and Solver._report_content_impl(sv, risen, hot2, {"positive": ["d"]}, false)
		and not Solver._report_content_impl(sv, {"demon": 2, "evil": 1 << 2, "marked": -1}, hot2, {"positive": ["d"]}, false),
		"after a Scion's rise, the hanged Demon of the reading's day may explain its Hot (mask %d)" % Solver.augur_later_hanged_mask(sv, 2))
