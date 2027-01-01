## Storyteller Phase 2, batch 1 (sim/storyteller.gd; Michael, Dec 6): the Seer's Red Herring,
## Marked registration (Seer, Gravedigger, Coroner), a broken Seer's answer, the Gravedigger's
## mistaken role, the Clerk's and Archivist's readings, healthy and mistaken, under each lean.
## Calls the role hooks directly on a dealt 10-NPC case, with the Storyteller's mode and lean set
## by hand. Rates are sampled on the Storyteller's own stream.
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


static func _walks(m) -> bool:
	var rd = C.role_def(str(m.role))
	return m.secret_mod == "unrequited" or (rd != null and rd.night_walk)


## A 10-NPC deal with the Poisoner (a night-walking Minion), a walking and a non-walking good
## soul, and an evil soul with a planned good bluff.
func _find():
	return FixtureSeeds.search_deal(func(g):
		var w = g.w
		var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
		var poisoner: bool = w.npcs.any(func(m): return m.id in w.initial_minion_ids and m.role == "poisoner")
		var bluffs: Dictionary = w.evil_plan.get("bluffs", {})
		var has_bluff: bool = bluffs.keys().any(func(id): return str(bluffs[id]) in w.case_script.town and str(bluffs[id]) != "clerk")
		var ok: bool = poisoner and has_bluff and goods.any(func(m): return _walks(m)) and goods.any(func(m): return not _walks(m) and m.role != "martyr")
		return {"ok": true} if ok else {}, 10, FixtureSeeds.SEEDS_FROM, 120)


func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	w.day = 1
	w.storyteller.read_town(w)


func _rate(n: int, f: Callable) -> float:
	var hits: int = 0
	for i in n:
		if f.call():
			hits += 1
	return float(hits) / float(n)


func _init() -> void:
	Storyteller.mode_override = ""
	var found: Dictionary = _find()
	_check(not found.is_empty(), "found a 10-NPC deal with the Poisoner, walking and non-walking good souls, and a bluff")
	if found.is_empty():
		printerr("test_storyteller_batch1: no fixture deal found")
		quit(1)
		return
	var w = found.g.w
	var st = w.storyteller
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
	var seer_rd = C.role_def("seer")
	var holder = goods[0]

	# ---- 1. The Red Herring: leaning evil, the best by Michael's order; neutral spreads.
	_lean(w, "evil")
	var best: float = -9.0
	for m in goods:
		if m != holder:
			best = maxf(best, seer_rd.red_herring_value(m))
	seer_rd.choose_red_herring(w, holder)
	_check(seer_rd.red_herring_value(w.by_id[holder.red_herring]) == best and best == 3.0, "leaning evil, the Red Herring is a night-walker (value %.0f)" % seer_rd.red_herring_value(w.by_id[holder.red_herring]))
	_lean(w, "neutral")
	var herrings: Dictionary = {}
	for i in 40:
		seer_rd.choose_red_herring(w, holder)
		herrings[holder.red_herring] = true
	_check(herrings.size() >= 3, "neutral, the Red Herring is drawn evenly (%d different)" % herrings.size())
	_check(seer_rd.red_herring_value(w.by_id[goods[1].id]) >= -1.0 and (goods.filter(func(m): return m.role == "martyr").is_empty() or seer_rd.red_herring_value(goods.filter(func(m): return m.role == "martyr")[0]) < 0.0), "the Martyr is the least wanted Red Herring")

	# Leaning good (Friendly), a weighted draw, never one fixed answer (Michael, Dec 22): the strongest
	# gifts are rare but not never, first-night and soft information gifts likeliest, the Martyr
	# sometimes. The cast is these goods with their roles set for the check, so every kind is in it.
	_lean(w, "good")
	var was_cast: Dictionary = {}
	var cast: Array = ["nightwatch", "dowser", "psychologist", "clerk", "martyr", "warden"]
	var seated: Array = goods.filter(func(m): return m != holder)
	for i in seated.size():
		was_cast[seated[i].id] = [seated[i].role, seated[i].secret_mod]
		seated[i].role = cast[i % cast.size()]
		seated[i].secret_mod = ""
	var by_role: Dictionary = {}
	for i in 3000:
		seer_rd.choose_red_herring(w, holder)
		var rr: String = str(w.by_id[holder.red_herring].role)
		by_role[rr] = int(by_role.get(rr, 0)) + 1
	var per_seat := func(r: String) -> float: return float(by_role.get(r, 0)) / float(seated.filter(func(m): return m.role == r).size())
	print("  leaning good, the Red Herring over 3000 draws: %s" % by_role)
	_check(cast.all(func(r): return by_role.get(r, 0) > 0), "leaning good, every role can be the Red Herring: %s" % by_role)
	_check(["psychologist", "clerk"].all(func(r): return per_seat.call(r) > 1.5 * maxf(per_seat.call("martyr"), per_seat.call("warden"))), "a first-night or soft gift is likelier than the Martyr or the Warden")
	_check(["nightwatch", "dowser"].all(func(r): return per_seat.call(r) < 0.5 * minf(per_seat.call("martyr"), per_seat.call("warden"))), "and the strongest gifts are the rarest")
	seated[0].role = "clerk"
	seated[0].secret_mod = "unrequited"
	_check(is_equal_approx(seer_rd.red_herring_good_weight(seated[0]), Tuning.Storyteller.RED_HERRING_GOOD_WEIGHTS["middle"]), "an Unrequited Clerk, whom evil would like, is only middling")
	for m in seated:
		m.role = was_cast[m.id][0]
		m.secret_mod = was_cast[m.id][1]

	# ---- 2. Marked registration: neutral at the judge's rate, evil and good at their own.
	var subj = goods[1]
	var marked_rate := func(mode: String) -> float:
		_lean(w, mode)
		return _rate(3000, func(): return st.marked_check(w, holder, subj, "the Demon"))
	var r_neu: float = marked_rate.call("neutral")
	var r_evil: float = marked_rate.call("evil")
	var r_good: float = marked_rate.call("good")
	_check(absf(r_neu - Tuning.Setup.MARKED_CHECK_CHANCE) < 0.03, "neutral, a Marked soul registers at the judge's rate (%.3f)" % r_neu)
	_check(absf(r_evil - Tuning.Storyteller.MARKED_CHECK_EVIL) < 0.03, "leaning evil, at MARKED_CHECK_EVIL (%.3f)" % r_evil)
	_check(absf(r_good - Tuning.Storyteller.MARKED_CHECK_GOOD) < 0.03, "leaning good, at MARKED_CHECK_GOOD (%.3f)" % r_good)
	_check(not st.drama.any(func(d): return d.kind == "marked" and d.get("reader", "") == holder.id), "a bare Marked roll isn't kept for the reveal: the role keeps it once its reading uses it (Codex on #799)")
	# A healthy Gravedigger reading a hanged Marked soul that registers: kept once, as heard.
	var gd0 = C.role_def("gravedigger")
	var mk = goods.filter(func(m): return m != holder and m != subj and m.secret_mod == "")[0]
	var mk_mod: String = mk.secret_mod
	mk.secret_mod = "marked"
	_lean(w, "evil")
	w.executed_today = mk.id
	var gd_reader = goods.filter(func(m): return m != mk and not m.gift_broken())[0]
	var before_n: int = st.drama.filter(func(d): return d.kind == "marked").size()
	var reg_reads: int = 0
	for i in 60:
		var e0: Dictionary = gd0.generate_reading(w, gd_reader, {}, Mind)
		if e0.data.role != mk.role:
			reg_reads += 1
	var notes: Array = st.drama.filter(func(d): return d.kind == "marked")
	_check(reg_reads > 0 and notes.size() - before_n == reg_reads and notes.all(func(d): return d.get("reported", "") != d.get("truth", "")),
		"each Marked reading heard is kept for the reveal once, with what was reported (%d readings, %d notes)" % [reg_reads, notes.size() - before_n])
	gd_reader.poisoned = true
	var before_p: int = st.drama.filter(func(d): return d.kind == "marked").size()
	for i in 20:
		gd0.generate_reading(w, gd_reader, {}, Mind)
	_check(st.drama.filter(func(d): return d.kind == "marked").size() == before_p, "a poisoned reading of a Marked soul is kept as poison, not Marked")
	gd_reader.poisoned = false
	w.executed_today = ""
	mk.secret_mod = mk_mod

	# ---- 3. A broken Seer (Michael, Dec 6): under neutral and leaning good, wrong at
	# SEER_BROKEN_WRONG (poison is evil's: never simply working). Leaning evil, his rule: the
	# Demon in the pair reads "No"; the Red Herring or a Marked soul reads "Yes"; anyone else,
	# wrong at the same rate, so the answer can't be inverted.
	var seer_holder = goods.filter(func(m): return m != subj)[0]
	seer_holder.poisoned = true
	seer_holder.red_herring = goods.filter(func(m): return m != seer_holder)[0].id
	var tally := func(mode: String) -> Dictionary:
		_lean(w, mode)
		var t: Dictionary = {"demon": 0, "demon_no": 0, "rh": 0, "rh_yes": 0, "plain": 0, "plain_wrong": 0, "frame": 0, "frame_yes": 0}
		var df: String = load("res://sim/evil_frames.gd").frame(w, "demon")
		for i in 600:
			var e: Dictionary = seer_rd.generate_reading(w, seer_holder, {}, Mind)
			var pair: Array = e.data.pair
			# Evil's Demon frame in the pair: never cleared, whatever else is there (Michael,
			# Dec 12), checked below; the lean's own rules are checked on the other pairs.
			if df != "" and pair.has(df):
				t.frame += 1
				if e.data.yes:
					t.frame_yes += 1
				continue
			if pair.has(w.demon_id):
				t.demon += 1
				if not e.data.yes:
					t.demon_no += 1
			elif pair.has(seer_holder.red_herring) or pair.any(func(id): return w.by_id[id].secret_mod == "marked"):
				t.rh += 1
				if e.data.yes:
					t.rh_yes += 1
			else:
				t.plain += 1
				if e.data.yes:
					t.plain_wrong += 1
		return t
	var te: Dictionary = tally.call("evil")
	_check(te.demon > 0 and te.demon_no == te.demon, "leaning evil, a broken Seer looking at the Demon reads No (%d of %d)" % [te.demon_no, te.demon])
	_check(te.frame_yes == te.frame, "leaning evil, a broken Seer with the Demon frame in the pair reads Yes (%d of %d)" % [te.frame_yes, te.frame])
	_check(te.rh > 0 and te.rh_yes == te.rh, "leaning evil, a broken Seer looking at the Red Herring or a Marked soul reads Yes (%d of %d)" % [te.rh_yes, te.rh])
	_check(te.plain > 30 and absf(float(te.plain_wrong) / te.plain - Tuning.Storyteller.SEER_BROKEN_WRONG) < 0.12, "leaning evil, anyone else is wrong at the neutral rate (%d of %d)" % [te.plain_wrong, te.plain])
	for mode in ["neutral", "good"]:
		var tn: Dictionary = tally.call(mode)
		_check(tn.plain > 30 and absf(float(tn.plain_wrong) / tn.plain - Tuning.Storyteller.SEER_BROKEN_WRONG) < 0.12, "%s, a broken Seer is wrong at SEER_BROKEN_WRONG (%d of %d)" % [mode, tn.plain_wrong, tn.plain])
		_check(tn.demon > 0 and absf(float(tn.demon_no) / tn.demon - Tuning.Storyteller.SEER_BROKEN_WRONG) < 0.15, "%s, the Demon's pair isn't always hidden (%d of %d read No)" % [mode, tn.demon_no, tn.demon])
	# Off (tests, tutorials, Impartial): the old coin (Steward A18, Michael Dec 7).
	var toff: Dictionary = tally.call("off")
	_check(toff.plain > 30 and absf(float(toff.plain_wrong) / toff.plain - 0.5) < 0.1, "Storyteller off: a broken Seer is the old coin (%d of %d wrong)" % [toff.plain_wrong, toff.plain])
	_lean(w, "neutral")
	_check(st.drama.any(func(d): return d.kind == "poisoned" and d.get("reader", "") == seer_holder.id), "a poisoned Seer's wrong answer is kept for the reveal")
	seer_holder.poisoned = false

	# ---- 3b. In a real deal, the Red Herring is chosen once the Burden is placed, at the setup
	# lean (Codex on #799): with the Storyteller favouring evil, the night-walker comes first.
	Storyteller.mode_override = "evil"
	var dealt: Dictionary = FixtureSeeds.search_deal(func(g):
		var seers: Array = g.w.npcs.filter(func(m): return m.role == "seer" and not m.is_evil())
		return {"seer": seers[0].id} if not seers.is_empty() and g.w.npcs.any(func(m): return not m.is_evil() and m.role != "seer" and _walks(m)) else {}, 10, FixtureSeeds.SEEDS_FROM, 200)
	Storyteller.mode_override = ""
	_check(not dealt.is_empty(), "found a deal with a good Seer and a walking good soul")
	if not dealt.is_empty():
		var dw = dealt.g.w
		var sh = dw.by_id[dealt.seer]
		var dbest: float = -9.0
		for m in dw.npcs:
			if m != sh and not m.is_evil():
				dbest = maxf(dbest, seer_rd.red_herring_value(m))
		_check(sh.red_herring != "" and seer_rd.red_herring_value(dw.by_id[sh.red_herring]) == dbest, "a dealt Red Herring, favouring evil, is the best by Michael's order (%s, value %.0f of %.0f)" % [sh.red_herring, seer_rd.red_herring_value(dw.by_id[sh.red_herring]) if sh.red_herring != "" else -9.0, dbest])

	# ---- 4. The Gravedigger's mistaken role.
	var gd_rd = C.role_def("gravedigger")
	var good_ex = goods.filter(func(m): return m.secret_mod != "marked")[0]
	w.day = Tuning.Storyteller.CHANGELING_IMPLAUSIBLE_FROM_DAY
	var opts: Dictionary = gd_rd.mistaken_options(w, good_ex)
	_check(not opts.plausible.is_empty() and opts.plausible.all(func(r): return r in w.case_script.minions and r != "revenant" and r != "changeling" and r != good_ex.role), "a good soul's plausible mistaken roles are Minions, not the Revenant, not a late Changeling: %s" % str(opts.plausible))
	_check(not ("breathstealer" in opts.plausible + opts.arbitrary) or w.npcs.any(func(m): return m.role == "breathstealer"), "no Breathstealer that isn't in play")
	_check(not (good_ex.role in opts.plausible + opts.arbitrary), "never the true role")
	var bluffs: Dictionary = w.evil_plan.bluffs
	var bluffer_id: String = bluffs.keys().filter(func(id): return str(bluffs[id]) in w.case_script.town)[0]
	var bluffer = w.by_id[bluffer_id]
	var eo: Dictionary = gd_rd.mistaken_options(w, bluffer)
	var claim: String = str(bluffer.claimed_role) if str(bluffer.claimed_role) not in ["", "none"] else str(bluffs[bluffer_id])
	_check(eo.plausible == [claim], "a hanged evil soul's plausible mistaken role is its claim or bluff (%s, got %s)" % [claim, str(eo.plausible)])
	_check(eo.arbitrary.all(func(r): return (r in w.case_script.minions or r in w.case_script.demons) and r != bluffer.role), "its arbitrary ones are other evil roles: %s" % str(eo.arbitrary))
	_lean(w, "evil")
	var gd_holder = goods.filter(func(m): return m != bluffer and m != good_ex)[0]
	gd_holder.poisoned = true
	w.executed_today = bluffer_id
	var gd_e: Dictionary = gd_rd.generate_reading(w, gd_holder, {}, Mind)
	_check(gd_e.data.role == claim and not gd_e["true"], "leaning evil, a poisoned Gravedigger reads a hanged evil soul as its bluff (%s)" % gd_e.data.role)
	_lean(w, "neutral")
	var plaus: int = 0
	for i in 400:
		var e2: Dictionary = gd_rd.generate_reading(w, gd_holder, {}, Mind)
		if e2.data.role == claim:
			plaus += 1
	_check(absf(plaus / 400.0 - Tuning.Storyteller.MISTAKEN_PLAUSIBLE_SHARE) < 0.08, "neutral, it's plausible about MISTAKEN_PLAUSIBLE_SHARE of the time (%.3f)" % (plaus / 400.0))
	gd_holder.poisoned = false
	w.executed_today = ""

	# ---- 5. The Clerk.
	var clerk_rd = C.role_def("clerk")
	var clerk = goods.filter(func(m): return m != bluffer)[0]
	_lean(w, "evil")
	var ce: Dictionary = clerk_rd.generate_reading(w, clerk, {}, Mind)
	var named_rel: float = clerk_rd.claim_reluctance(str(ce.data.role))
	var max_rel: float = -99.0
	for m in w.npcs:
		if m != clerk and not m.is_evil():
			max_rel = maxf(max_rel, clerk_rd.claim_reluctance(str(m.role)))
	_check(ce["true"] and named_rel == max_rel, "leaning evil, a healthy Clerk names a role slow to claim early (%.2f of %.2f)" % [named_rel, max_rel])
	clerk.poisoned = true
	var cm: Dictionary = clerk_rd.generate_reading(w, clerk, {}, Mind)
	var bl_ids: Array = cm.data.pair.filter(func(id): return bluffs.has(id) and str(bluffs[id]) == str(cm.data.role))
	_check(not cm["true"] and not bl_ids.is_empty(), "leaning evil, a broken Clerk names an evil soul's bluff with them in the pair: %s %s" % [str(cm.data.pair), cm.data.role])
	_check(cm.data.pair.all(func(id): return str(w.by_id[id].role) != str(cm.data.role)), "a mistaken Clerk reading names a role neither holds")
	_lean(w, "neutral")
	var c_plaus: int = 0
	var c_true: int = 0
	for i in 300:
		var c2: Dictionary = clerk_rd.generate_reading(w, clerk, {}, Mind)
		if c2.data.pair.any(func(id): return bluffs.has(id) and str(bluffs[id]) == str(c2.data.role)):
			c_plaus += 1
		if not c2.data.pair.all(func(id): return str(w.by_id[id].role) != str(c2.data.role)) or c2["true"]:
			c_true += 1
	_check(c_true == 0, "a mistaken Clerk reading is never true (%d of 300 were)" % c_true)
	_check(c_plaus > 60 and c_plaus < 240, "neutral, a broken Clerk backs a bluff some of the time, not always (%d of 300)" % c_plaus)
	clerk.poisoned = false

	# ---- 6. The Archivist.
	var arch_rd = C.role_def("archivist")
	var arch = goods.filter(func(m): return m != clerk)[0]
	arch.poisoned = true
	_lean(w, "evil")
	var in_play: Array = w.npcs.filter(func(m): return m.id in w.initial_minion_ids).map(func(m): return str(m.role))
	var am: Dictionary = arch_rd.generate_reading(w, arch, {}, Mind)
	_check(not am["true"] and am.data.pair.all(func(id): return not w.by_id[id].is_evil()), "leaning evil, a broken Archivist names no evil soul: %s" % str(am.data.pair))
	_check(str(am.data.role) in in_play, "leaning evil, it names a Minion really in play (%s)" % am.data.role)
	_check(am.data.pair.any(func(id): return _walks(w.by_id[id])), "with the Poisoner dealt, the pair holds a night-walking townsfolk")
	# Leaning good, a broken Archivist's plausible pair isn't steered toward good (Codex on #799):
	# the decoys are drawn evenly, so over many readings more than the lowest-valued appear.
	_lean(w, "good")
	var good_pairs: Dictionary = {}
	for i in 120:
		var ag: Dictionary = arch_rd.generate_reading(w, arch, {}, Mind)
		for id in ag.data.pair:
			good_pairs[id] = true
	_check(st.choices.get("archivist_mistaken_named", {}).get("favoured_good", 0) == 0 and st.choices.get("archivist_mistaken_partner", {}).get("favoured_good", 0) == 0, "leaning good, a broken Archivist's pair never leans good (%s)" % str(st.choices.get("archivist_mistaken_named", {})))
	# Not leaning evil, one broken pair in three holds someone evil, and it's still wrong (Michael, Dec 27).
	for way in ["neutral", "good"]:
		_lean(w, way)
		var held: Dictionary = {}
		var with_evil: int = 0
		var never_true: bool = true
		for i in 600:
			var ax: Dictionary = arch_rd.generate_reading(w, arch, {}, Mind)
			var bad: Array = ax.data.pair.filter(func(id): return w.by_id[id].is_evil())
			with_evil += 1 if bad.size() == 1 else 0
			never_true = never_true and bad.size() < 2 and not ax["true"] and ax.data.pair.all(func(id): return str(w.by_id[id].role) != str(ax.data.role)) and ax.data.pair[0] != ax.data.pair[1]
			for id in bad:
				held[id] = true
		_check(absf(with_evil / 600.0 - Tuning.Storyteller.ARCHIVIST_BROKEN_EVIL) < 0.06, "leaning %s, a broken Archivist's pair holds someone evil one time in three (%d of 600)" % [way, with_evil])
		_check(never_true, "and the Minion named is neither of the two")
		_check(held.has(w.demon_id) and held.size() > 1, "sometimes the Demon, sometimes a Minion (%s)" % str(held.keys()))
	_lean(w, "evil")
	var steered: int = 0
	for i in 200:
		steered += 1 if arch_rd.generate_reading(w, arch, {}, Mind).data.pair.any(func(id): return w.by_id[id].is_evil()) else 0
	_check(steered == 0, "leaning evil, it never does (%d of 200)" % steered)
	arch.poisoned = false
	var ah: Dictionary = arch_rd.generate_reading(w, arch, {}, Mind)
	var partner_ids: Array = ah.data.pair.filter(func(id): return not (id in w.initial_minion_ids) and w.by_id[id].secret_mod != "marked")
	_check(partner_ids.all(func(id): return not w.by_id[id].is_evil()), "leaning evil, a healthy Archivist's partner isn't evil")
	_check(st.drama.any(func(d): return d.kind == "poisoned" and d.get("reader", "") == arch.id), "a broken Archivist's reading is kept for the reveal")

	# ---- 7. Off: the world's own draws still give working readings.
	st.mode = "off"
	var oc: Dictionary = clerk_rd.generate_reading(w, clerk, {}, Mind)
	var oa: Dictionary = arch_rd.generate_reading(w, arch, {}, Mind)
	_check(oc.has("data") and oa.has("data"), "with the Storyteller off, the Clerk and Archivist still read")

	if fails == 0:
		print("test_storyteller_batch1: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_storyteller_batch1: %d/%d FAILED" % [fails, checks])
		quit(1)
