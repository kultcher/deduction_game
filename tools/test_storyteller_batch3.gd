## Storyteller Phase 2, batch 3 (sim/storyteller.gd; Michael's Dec 6 rules): the Marked and
## counting gifts, with Michael's evil-lean specifics (Dec 7). Every Marked registration (the
## Dowser, Surveyor, Magistrate, Monitor and Registrar) is the Storyteller's at the per-lean rate,
## or the world's own earlier rate with it off; a broken count is a bluffing Dowser's; a broken
## yes-or-no is wrong at the Seer's rate, and leaning evil gives each gift's own answer; the
## Monitor reads a good walker leaning evil and frames passers as Minions.
## Calls the hooks on a dealt 10-NPC case with the Storyteller's mode set by hand.
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	var d: int = w.day
	w.day = 1
	w.storyteller.read_town(w)
	w.day = d


func _rate(n: int, f: Callable) -> float:
	var hits: int = 0
	for i in n:
		if f.call():
			hits += 1
	return float(hits) / float(n)


func _init() -> void:
	Storyteller.mode_override = ""
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
		return {"ok": true} if goods.size() >= 4 and w.evil_team().size() >= 2 else {}, 10)
	_check(not found.is_empty(), "found a 10-NPC deal with four good souls and two evil")
	if found.is_empty():
		printerr("test_storyteller_batch3: no fixture deal found")
		quit(1)
		return
	var w = found.g.w
	var st = w.storyteller
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
	var evils: Array = w.npcs.filter(func(m): return m.is_evil())
	var reader = goods[0]
	var mk = goods[1]
	var saved_mod: String = mk.secret_mod
	mk.secret_mod = "marked"

	# ---- 1. A Marked soul reads as evil at the per-lean rate; evil always; good unmarked never.
	for pair in [["neutral", Tuning.Setup.MARKED_CHECK_CHANCE], ["evil", Tuning.Storyteller.MARKED_CHECK_EVIL], ["good", Tuning.Storyteller.MARKED_CHECK_GOOD]]:
		_lean(w, pair[0])
		var r: float = _rate(2000, func(): return st.registers_evil(w, reader, mk))
		_check(absf(r - float(pair[1])) < 0.04, "%s: a Marked soul registers evil at %.2f (%.3f)" % [pair[0], float(pair[1]), r])
	_check(st.registers_evil(w, reader, evils[0]) and not st.registers_evil(w, reader, goods[2]), "an evil soul always reads evil, an unmarked good soul never")
	st.mode = "off"
	var off_r: float = _rate(2000, func(): return st.registers_evil(w, reader, mk))
	_check(absf(off_r - Tuning.Setup.MARKED_EVIL_CHANCE) < 0.04, "Storyteller off: the world's own MARKED_EVIL_CHANCE (%.3f)" % off_r)

	# ---- 2. A broken count (Michael, Dec 7: a bluffing Dowser's): never the truth or beyond the
	# town's evil unless nothing else is left; plausible is one off, and in a crowd of four or
	# more only one over. Leaning evil, plausible at least the lean's share; neutral about half.
	var cap: int = 3
	for size in [3, 5]:
		for truth in [0, 1, 2]:
			var plaus := func(c: int) -> bool:
				if c == truth + 1 and c <= mini(size, cap):
					return true
				return c == truth - 1 and truth > 0 and (size <= 3 or truth + 1 > mini(size, cap))
			for mode in ["neutral", "evil", "good"]:
				_lean(w, mode)
				var hits: int = 0
				var bad: int = 0
				var hid_big: int = 0
				for i in 600:
					var c: int = int(st.mistaken_count(w, "test_count", reader, truth, size, cap, func(): return -1))
					if c == truth or c < 0 or c > size or c > cap:
						bad += 1
					if plaus.call(c):
						hits += 1
					if size >= 4 and c < truth and truth + 1 <= mini(size, cap) and mode == "evil":
						hid_big += 1
				var share: float = hits / 600.0
				_check(bad == 0, "%s, %d people, truth %d: never the truth or beyond the town's evil (%d bad)" % [mode, size, truth, bad])
				if mode == "evil":
					_check(share > Tuning.Storyteller.LEAN_SHARE - 0.06, "leaning evil, %d people, truth %d: a bluffing Dowser's count at least the lean's share (%.3f)" % [size, truth, share])
				else:
					_check(absf(share - Tuning.Storyteller.MISTAKEN_PLAUSIBLE_SHARE) < 0.08 or share > 0.98, "%s, %d people, truth %d: plausible about half (%.3f)" % [mode, size, truth, share])
	st.mode = "off"
	_check(int(st.mistaken_count(w, "test_count", reader, 1, 5, cap, func(): return 4)) == 4, "Storyteller off: the reader's own earlier draw")

	# ---- 3. A broken yes-or-no (Surveyor, Magistrate, Registrar; Michael, Dec 7): wrong at the
	# Seer's rate under neutral and leaning good; leaning evil, the gift's own answer when it has
	# one (always, even the truth), else wrong at the same rate.
	for pair in [["neutral", null, Tuning.Storyteller.SEER_BROKEN_WRONG], ["good", false, Tuning.Storyteller.SEER_BROKEN_WRONG],
			["evil", null, Tuning.Storyteller.SEER_BROKEN_WRONG], ["evil", false, 1.0], ["evil", true, 0.0]]:
		_lean(w, pair[0])
		var wr: float = _rate(2000, func(): return st.broken_yes_no(w, "test_yes_no", reader, true, pair[1], []) != true)
		_check(absf(wr - float(pair[2])) < 0.04, "%s, evil answer %s: wrong at %.2f (%.3f)" % [pair[0], str(pair[1]), float(pair[2]), wr])

	# ---- 4. The Magistrate's evil-lean answers, by the town's view (town_rank: the top three
	# suspected; the less suspected half trusted).
	var Mag = C.role_def("magistrate")
	var living_goods: Array = w.npcs.filter(func(m): return m.alive and not m.is_evil())
	var others: Array = living_goods.filter(func(m): return m != reader)
	var tg1 = others[0]
	var tg2 = others[1]
	var sus_good = others[2]
	var ev = evils[0]
	var set_view := func(ranked: Array) -> void:
		# The first ids most suspected, in order; the two trusted at 0; everyone else between.
		for g in living_goods:
			for m in w.npcs:
				g.suspicion[m.id] = 0.0 if m == tg1 or m == tg2 else 0.3
			for k in ranked.size():
				if ranked[k] != g.id:
					g.suspicion[ranked[k]] = 0.9 - 0.1 * k
	set_view.call([sus_good.id, others[3].id if others.size() > 3 else ev.id, ev.id])
	var rank: Array = Storyteller.town_rank(w)
	_check(Storyteller.is_suspected(rank, sus_good.id) and Storyteller.is_trusted(rank, tg1.id) and Storyteller.is_trusted(rank, tg2.id), "the town view is set: %s suspected, %s and %s trusted" % [sus_good.id, tg1.id, tg2.id])
	_check(Mag._evil_answer(w, tg1, ev) == true and Mag._evil_answer(w, ev, tg1) == true, "a trusted good soul and an evil one, either way round: \"they share an alignment\"")
	_check(Mag._evil_answer(w, tg1, tg2) == false, "a trusted good soul nominating another good soul: \"they do not\"")
	_check(Mag._evil_answer(w, sus_good, tg1) == false and Mag._evil_answer(w, sus_good, ev) == false, "a highly suspected good soul nominating a trusted one or an evil one: \"they do not\"")

	# ---- 5. The Monitor: leaning evil, the good walker is read; broken, never what passed; leaning
	# evil, a real passer is framed as a Minion, and with nobody out it's a Poisoner or Changeling.
	var Mon = C.role_def("monitor")
	var mon = goods[3]
	var walkers: Array = [evils[0], goods[2]]
	_lean(w, "evil")
	var good_read: float = _rate(400, func(): return not st.choose(w, "monitor_walker", walkers, func(m): return -1.0 if m.is_evil() else 1.0, {}).is_evil())
	_check(good_read > Tuning.Storyteller.LEAN_SHARE - 0.06, "leaning evil, the Monitor reads the good walker at least the lean's share (%.3f)" % good_read)
	var roles: Array = w.case_script.town + w.case_script.minions + w.case_script.demons
	var minion_roles: Array = roles.filter(func(r): return C.is_minion(str(r)))
	for mode in ["neutral", "evil"]:
		_lean(w, mode)
		var told: int = 0
		var framed: int = 0
		for walker in walkers:
			for i in 200:
				var got: Array = Mon._broken_reading(w, mon, walker, true, str(walker.role), roles, st)
				if bool(got[0]) and str(got[1]) == str(walker.role):
					told += 1
				if bool(got[0]) and str(got[1]) in minion_roles:
					framed += 1
		var nobody: int = 0
		var made_up: int = 0
		for i in 200:
			var got2: Array = Mon._broken_reading(w, mon, null, false, "", roles, st)
			if not bool(got2[0]):
				nobody += 1
			if str(got2[1]) in ["poisoner", "changeling"] or (not minion_roles.any(func(r): return r in ["poisoner", "changeling"]) and str(got2[1]) in minion_roles):
				made_up += 1
		_check(told == 0 and nobody == 0, "%s: a broken Monitor never tells what really passed (%d told, %d nobody when none passed)" % [mode, told, nobody])
		if mode == "evil":
			_check(framed / 400.0 > Tuning.Storyteller.LEAN_SHARE - 0.06 and made_up / 200.0 > Tuning.Storyteller.LEAN_SHARE - 0.06, "leaning evil, a passer is framed as a Minion (%.2f) and an empty night gets a Poisoner or Changeling (%.2f)" % [framed / 400.0, made_up / 200.0])

	# ---- 6. The Surveyor: leaning evil, a broken Surveyor picks an all-good block when it can and
	# says its folk don't share an alignment. On any other block it's wrong three times in four, not
	# always (Michael, Dec 22), so the reading can't simply be turned round.
	var Sur = C.role_def("surveyor")
	var sv = goods[2]
	sv.poisoned = true
	var eligible: Array = Sur._eligible_blocks(w, sv)
	var good_blocks: Array = eligible.filter(func(b): return w.npcs.filter(func(m): return m.home_block == b).all(func(m): return not m.is_evil()))
	if not good_blocks.is_empty():
		_lean(w, "evil")
		var on_good: int = 0
		var said_mixed: int = 0
		for i in 300:
			var e: Dictionary = Sur.generate_reading(w, sv, {}, null)
			if str(e.data.block) in good_blocks:
				on_good += 1
				if not bool(e.data.same):
					said_mixed += 1
		_check(on_good / 300.0 > Tuning.Storyteller.LEAN_SHARE - 0.06 and said_mixed == on_good, "leaning evil, a broken Surveyor reads an all-good block (%.2f) as not sharing an alignment (%d of %d)" % [on_good / 300.0, said_mixed, on_good])
	else:
		print("NOTE: no all-good block eligible for the Surveyor in this deal")
	# The Demon frame's block is left out: its guard turns some answers (test_storyteller_demon_frame).
	var other_blocks: Array = eligible.filter(func(b): return b not in good_blocks and not Sur.clears_demon_frame(w, b, true) and not Sur.clears_demon_frame(w, b, false))
	_check(not other_blocks.is_empty(), "the deal has a block with an evil resident for the Surveyor to read")
	# Balanced leaning evil still reads other blocks sometimes; Spiteful, only when no all-good one is there.
	for mode in ["evil", "neutral"]:
		_lean(w, mode)
		if mode == "evil":
			st.mode = "auto"
			st.lean = Storyteller.EVIL
		var read_other: int = 0
		var wrong_other: int = 0
		for i in 6000:
			var e: Dictionary = Sur.generate_reading(w, sv, {}, null)
			if str(e.data.block) in other_blocks:
				read_other += 1
				if not bool(e["true"]):
					wrong_other += 1
		_check(read_other > 300 and absf(wrong_other / maxf(1.0, read_other) - Tuning.Storyteller.SEER_BROKEN_WRONG) < 0.07, "%s: on a block with an evil resident, a broken Surveyor is wrong at %.2f (%d of %d)" % [mode, Tuning.Storyteller.SEER_BROKEN_WRONG, wrong_other, read_other])
	sv.poisoned = false

	# ---- 7. A broken Registrar keeps no Marked note for the reveal (Codex on #849): its answer
	# replaces the Marked one; a healthy one's Marked "yes" is kept.
	var Reg = C.role_def("registrar")
	var rg = goods[3]
	var rtarget = goods[1]  # Marked, above
	var saved_role: String = rg.role
	rg.role = "registrar"
	var non_match: Array = w.case_script.town.filter(func(r): return r != str(rtarget.role) and r != "registrar").slice(0, 2)
	rg.registrar_roles = non_match + [w.case_script.minions[0]]
	w.day = 2
	_lean(w, "evil")
	rg.poisoned = true
	var before: int = st.drama.size()
	for i in 60:
		rg.gift_request = {"night": w.day, "role": "registrar", "targets": [rtarget.id]}
		Reg.generate_reading(w, rg, {}, Mind)
	var marked_notes: int = st.drama.slice(before).filter(func(d): return d.kind == "marked" and d.get("reader", "") == rg.id).size()
	_check(marked_notes == 0, "a broken Registrar keeps no Marked note (%d)" % marked_notes)
	rg.poisoned = false
	before = st.drama.size()
	for i in 60:
		rg.gift_request = {"night": w.day, "role": "registrar", "targets": [rtarget.id]}
		Reg.generate_reading(w, rg, {}, Mind)
	_check(st.drama.slice(before).any(func(d): return d.kind == "marked" and d.get("reader", "") == rg.id), "a healthy Registrar's Marked yes is kept for the reveal")
	# Leaning evil, a broken Registrar incriminates a good claimant whenever it can (Michael, Dec 7).
	var g_claim = goods[2]
	var saved_claim: Array = [g_claim.claimed_role, g_claim.claim_public]
	var listed: Array = rg.registrar_roles
	var good_listed: String = str(listed[0])
	var good_unlisted: String = w.case_script.town.filter(func(r): return not (r in listed))[0]
	var town_only: Array = listed.filter(func(r): return not C.is_minion(str(r)))
	g_claim.claim_public = true
	g_claim.claimed_role = good_listed
	_check(Reg.evil_answer(w, g_claim, listed, true) == false and Reg.evil_answer(w, g_claim, town_only, false) == false, "a good soul's listed claim reads \"no\": it looks false")
	g_claim.claimed_role = good_unlisted
	_check(Reg.evil_answer(w, g_claim, listed, true) == true and Reg.evil_answer(w, g_claim, town_only, false) == true, "an unlisted claim reads \"yes\", with or without a Minion listed: not the role claimed")
	g_claim.claim_public = false
	g_claim.claimed_role = ""
	_check(Reg.evil_answer(w, g_claim, listed, true) == true and Reg.evil_answer(w, g_claim, town_only, false) == false, "no claim: \"yes\" only when a Minion is listed")
	g_claim.claimed_role = saved_claim[0]
	g_claim.claim_public = saved_claim[1]
	var ev_t = evils[0]
	var ev_bluff: String = str(w.evil_plan.get("bluffs", {}).get(ev_t.id, ""))
	if ev_bluff != "":
		_check(Reg.evil_answer(w, ev_t, [ev_bluff, str(ev_t.role), good_unlisted], true) == true, "an evil soul's listed bluff reads \"yes\", even beside its true role")
	rg.role = saved_role

	mk.secret_mod = saved_mod
	if fails == 0:
		print("test_storyteller_batch3: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_storyteller_batch3: %d/%d FAILED" % [fails, checks])
		quit(1)
