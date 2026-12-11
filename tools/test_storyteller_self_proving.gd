## The Martyr is rare in the readings it would solve (Storyteller.hold_back; Michael, Dec 10;
## playtest 73881, note 3): the Clerk's two seats and named role, the Archivist's two seats and the
## Chronicler's trio, whatever the lean, whole or broken; the Chronicler's the same for anyone
## already proven good before the town. Rare, never barred.
## Calls the role hooks directly on a dealt 10-NPC case with a Martyr, with the Storyteller's mode
## set by hand, as the other Storyteller suites do.
extends SceneTree

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")

const DRAWS = 600

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + msg)
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	var d: int = w.day
	w.day = 1
	w.storyteller.read_town(w)
	w.day = d


func _init() -> void:
	Storyteller.mode_override = ""
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var ms: Array = g.w.npcs.filter(func(m): return m.role == "martyr" and m.secret_mod == "")
		if ms.is_empty():
			return {}
		var reader: Array = g.w.npcs.filter(func(m): return not m.is_evil() and m.role != "martyr" and m.secret_mod == "")
		var plain: Array = C.role_def("chronicler")._case_start_pools(g.w, reader[0])["townsfolk"] if not reader.is_empty() else []
		# Three plain townsfolk beyond the Martyr and the one it will save.
		return {"martyr": ms[0], "reader": reader[0]} if plain.size() >= 5 and ms[0] in plain else {}, 10, FixtureSeeds.SEEDS_FROM, 120)
	_check(not found.is_empty(), "found a 10-NPC deal with a Martyr who bears nothing and plain townsfolk around it")
	if found.is_empty():
		quit(1)
		return
	var w = found.g.w
	var st = w.storyteller
	var martyr = found.martyr
	var reader = found.reader
	var weight: float = Tuning.Storyteller.PROVES_ITSELF_WEIGHT

	# ---- 1. Which roles, and hold_back itself.
	var which: Array = C.GOOD_ROLES.filter(func(r): return Storyteller.role_proves_itself(str(r)))
	_check(which == ["martyr"], "only the Martyr proves itself (%s)" % str(which))
	_lean(w, "neutral")
	var is_rare := func(o): return o == "rare"
	var kept: int = 0
	for i in 4000:
		if "rare" in st.hold_back(["rare", "a", "b"], is_rare):
			kept += 1
	_check(absf(kept / 4000.0 - weight) < 0.02, "a rare option is kept a tenth of the time (%.3f)" % (kept / 4000.0))
	var state_before: int = st.rng.state
	_check(st.hold_back(["a", "b"], is_rare) == ["a", "b"] and st.rng.state == state_before, "no rare option, no draw")
	var never_short: bool = true
	for i in 100:
		if st.hold_back(["rare"], is_rare).size() != 1 or st.hold_back(["rare", "a", "b"], is_rare, 3).size() != 3:
			never_short = false
	_check(never_short, "it never leaves fewer than the choice needs")
	# Only the shortfall comes back, after the kept ones (Argon on #908: a whole revert put every
	# held-back option back, in its place).
	var order_ok: bool = true
	var extra_rare: int = 0
	var is_rare2 := func(o): return str(o).begins_with("rare")
	for i in 400:
		var got: Array = st.hold_back(["rare1", "a", "rare2", "b"], is_rare2, 3)
		var n_rare: int = got.filter(is_rare2).size()
		# Three at least, and every plain option kept, in its order (a held-back one comes back last).
		if got.size() < 3 or not ("a" in got and "b" in got) or got.find("a") > got.find("b"):
			order_ok = false
		if n_rare == 2:
			extra_rare += 1
	var both: float = extra_rare / 400.0
	_check(order_ok, "short of the floor, every plain option is kept and only enough held-back ones come back")
	_check(both < 0.25, "short by one, only one held-back option comes back, not both (both kept %.3f)" % both)
	_lean(w, "off")
	state_before = st.rng.state
	_check(st.hold_back(["rare", "a"], is_rare) == ["rare", "a"] and st.rng.state == state_before, "with the Storyteller off, the options stay as they are")

	# ---- 2. The Clerk and the Archivist, under each lean, whole and broken.
	for role in ["clerk", "archivist"]:
		var rd = C.role_def(role)
		for mode in ["evil", "neutral", "good"]:
			for broken in [false, true]:
				_lean(w, mode)
				reader.poisoned = broken
				var in_pair: int = 0
				var named: int = 0
				for i in DRAWS:
					var d: Dictionary = rd.generate_reading(w, reader, {}, null).data
					if martyr.id in d.pair:
						in_pair += 1
					if str(d.role) == "martyr":
						named += 1
				# At most a tenth for each seat, when the lean would have taken the Martyr every time.
				_check(in_pair <= DRAWS * 0.25, "%s, %s, %s: the Martyr is rarely in the pair (%.3f)" % [role, mode, "broken" if broken else "whole", in_pair / float(DRAWS)])
				_check(named <= DRAWS * 0.14, "%s, %s, %s: the Martyr is rarely the role named (%.3f)" % [role, mode, "broken" if broken else "whole", named / float(DRAWS)])
				if role == "clerk" and mode == "neutral" and not broken:
					_check(in_pair > 0, "rare, not barred: a neutral Clerk still hears of the Martyr sometimes (%d in %d)" % [in_pair, DRAWS])
	reader.poisoned = false

	# ---- 3. The Chronicler: the Martyr, and the one it saved, on night 2.
	var chron = C.role_def("chronicler")
	w.day = 2
	var plain: Array = chron._case_start_pools(w, reader)["townsfolk"].filter(func(m): return m != martyr)
	var saved = plain[0]
	_lean(w, "neutral")
	var before: int = _in_trio(w, chron, reader, saved)
	# The public record a save leaves (MartyrDeclare.resolve): the declaration, heard by all.
	w.public_event("martyr_declared", [martyr.id, saved.id], martyr.id, {"saved": true})
	_check(w.proven_good(saved.id), "the one the Martyr saved is proven good")
	var after: int = _in_trio(w, chron, reader, saved)
	_check(before > DRAWS * 0.1 and after < before * 0.4, "once proven good, the one saved is rarely in the trio (%d before, %d after, of %d)" % [before, after, DRAWS])
	for broken in [false, true]:
		for mode in ["evil", "neutral", "good"]:
			_lean(w, mode)
			reader.poisoned = broken
			var m_in: int = _in_trio(w, chron, reader, martyr)
			_check(m_in <= DRAWS * 0.14, "chronicler, %s, %s: the Martyr is rarely in the trio (%.3f)" % [mode, "broken" if broken else "whole", m_in / float(DRAWS)])
	reader.poisoned = false
	# The evil reading itself, with the town's top suspects the Martyr and the one it saved (Argon on
	# #908: a whole revert named the saved soul about nine times in ten): rare, both of them.
	_lean(w, "evil")
	reader.poisoned = true
	var plain_now: Array = chron._case_start_pools(w, reader)["townsfolk"].filter(func(m): return m != reader)
	for g in w.living_good():
		for m in w.npcs:
			g.suspicion[m.id] = 0.95 if m == martyr or m == saved else 0.1
	var top_hits: int = 0
	for i in DRAWS:
		var tr: Array = chron.evil_reading(w, reader, chron._case_start_pools(w, reader), st)
		if martyr.id in tr or saved.id in tr:
			top_hits += 1
	_check(top_hits <= DRAWS * 0.25, "leaning evil, the Martyr and the soul it saved, though most suspected, are rarely in the trio (%.3f, %d plain)" % [top_hits / float(DRAWS), plain_now.size()])
	reader.poisoned = false
	_lean(w, "neutral")
	var fits: bool = true
	var pools: Dictionary = chron._case_start_pools(w, reader)
	if not pools["secrets"].is_empty():
		for i in 100:
			fits = fits and chron._fits(chron.generate_reading(w, reader, {}, null).data.trio, pools)
	_check(fits, "a whole Chronicler's trio still holds one of each")

	_small_town()
	print("test_storyteller_self_proving: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A seven-soul town with only three plain townsfolk, the Martyr among them (Argon on #908: a whole
## revert named the Martyr in every evil-leaning broken trio there). Now it falls back to the
## arbitrary trio, which holds the Martyr back across everyone.
func _small_town() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var ms: Array = g.w.npcs.filter(func(m): return m.role == "martyr" and m.secret_mod == "")
		if ms.is_empty():
			return {}
		var reader: Array = g.w.npcs.filter(func(m): return not m.is_evil() and m.role != "martyr" and m.secret_mod == "")
		if reader.is_empty():
			return {}
		var plain: Array = C.role_def("chronicler")._case_start_pools(g.w, reader[0])["townsfolk"].filter(func(m): return m != reader[0])
		return {"martyr": ms[0], "reader": reader[0]} if plain.size() <= 3 and ms[0] in plain else {}, 7, FixtureSeeds.SEEDS_FROM, 200)
	if found.is_empty():
		print("NOTE: no seven-soul deal with three or fewer plain townsfolk around the Martyr in the range")
		return
	var w = found.g.w
	var st = w.storyteller
	var chron = C.role_def("chronicler")
	var martyr = found.martyr
	var reader = found.reader
	w.day = 2
	_lean(w, "evil")
	reader.poisoned = true
	var m_in: int = _in_trio(w, chron, reader, martyr)
	_check(m_in <= DRAWS * 0.2, "seven souls, three plain: leaning evil, a broken Chronicler rarely names the Martyr (%.3f)" % (m_in / float(DRAWS)))
	reader.poisoned = false


func _in_trio(w, chron, reader, who) -> int:
	var hits: int = 0
	for i in DRAWS:
		if who.id in chron.generate_reading(w, reader, {}, null).data.trio:
			hits += 1
	return hits
