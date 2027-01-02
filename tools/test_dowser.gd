## The Dowser (Michael, Dec 24; the Diviner until Dec 31): whether at least one of the crowd is a Minion. Who counts, the Marked,
## a broken gift, and the reading as evidence.
##   godot --headless --path . --script res://tools/test_dowser.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Validity = preload("res://workshop/live_assessment_validity.gd")
const Mind = preload("res://sim/mind.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

static func dealt_from():
	var s = ScriptDef.default_script()
	s.name = "Dowser test"
	s.town = s.town.map(func(r): return "dowser" if r == "dowser" else r)
	s.forced = ["dowser", "scion"]
	return s

## The Dowser stood in the market with exactly these others; everyone else at home. Placed by hand: which crowd it
## meets is the town's choice, and what's tested is what it learns from one.
func _read(w, dv, crowd: Array) -> Dictionary:
	for n in w.npcs:
		n.loc = "home"
	for n in [dv] + crowd:
		n.loc = "bakery"
	dv.dowsed_day = -1
	return C.role_def("dowser").generate_reading(w, dv, {"day_phase": true}, Mind)

func _run() -> void:
	check(ScriptDef.status_of("dowser") != "experimental" and "dowser" in ScriptDef.default_script().town and not C.ROLES.has("diviner"), "a ready role, on the Default script, and the only gift of its kind")
	var found: Dictionary = Seeds.search(1, func(g):
		var dv = g.w.living_with_role("dowser")
		var good: Array = g.w.living_good().filter(func(n): return n != dv and n.secret_mod != "marked")
		return {"dv": dv} if dv != null and dv.secret_mod == "" and not dv.gift_broken() and good.size() >= 3 and g.w.living_with_role("scion") != null else {}, 10, 1, 60, dealt_from)
	check(not found.is_empty(), "a 10-person town with a sound Dowser and a Scion")
	if found.is_empty():
		_done()
		return
	var w = found.g.w
	var dv = found.dv
	var good: Array = w.living_good().filter(func(n): return n != dv and n.secret_mod != "marked")
	var demon = w.by_id[w.demon_id]
	var minion = w.by_id[w.minion_ids.filter(func(id): return w.by_id[id].alive)[0]]
	var e: Dictionary = _read(w, dv, [good[0], minion])
	check(e.data.yes and e["true"] and not e.data.has("count"), "a Minion in the crowd: yes (%s)" % e.text)
	e = _read(w, dv, [good[0], demon])
	check(not e.data.yes and e["true"], "the Demon doesn't count (%s)" % e.text)
	check(_read(w, dv, [good[0]]).is_empty(), "nothing from a crowd of one")
	var scion = w.living_with_role("scion")
	check(_read(w, dv, [good[0], scion]).data.yes, "a Scion counts")
	var was: String = w.demon_id
	w.demon_id = scion.id
	check(not _read(w, dv, [good[0], scion]).data.yes, "but not once it's the Demon")
	w.demon_id = was
	# Injected: turning, the Mark and the poison are set by hand, to test the reading alone.
	good[1].turned = true
	check(not _read(w, dv, [good[0], good[1]]).data.yes, "nor someone the Revenant turned")
	good[1].turned = false
	good[1].secret_mod = "marked"
	var yes := 0
	for i in range(200):
		var r: Dictionary = _read(w, dv, [good[0], good[1]])
		yes += int(r.data.yes)
		if r.data.yes and r["true"]:
			check(false, "a Marked soul's yes is marked untrue")
	check(yes > 20 and yes < 190, "a Marked soul sometimes registers (%d of 200)" % yes)
	good[1].secret_mod = ""
	dv.poisoned = true
	var wrong := 0
	for i in range(400):
		wrong += int(not _read(w, dv, [good[0], minion] if i % 2 == 0 else [good[0], good[1]])["true"])
	check(wrong > 260 and wrong < 340, "poisoned, it's wrong about three times in four (%d of 400)" % wrong)
	dv.poisoned = false
	var rdef = C.role_def("dowser")
	var y: Dictionary = {"group": [good[0].id, good[1].id], "block": "market", "yes": true}
	var n: Dictionary = y.merged({"yes": false}, true)
	check(rdef.implicated(y) == y.group and rdef.clears(y).is_empty() and rdef.implicated(n).is_empty() and rdef.clears(n) == n.group, "a yes points at the crowd, a no speaks for it")
	var ids: Array = w.npcs.map(func(p): return p.id)
	var blk: String = w.loc_block("bakery")
	var receipt := func(d: Dictionary) -> Dictionary: return {"kind": "info", "source": dv.id, "observed_at": {"day": 1, "phase": "afternoon"}, "content": {"role": "dowser", "data": d}}
	check(Validity.reading_valid(receipt.call(y.merged({"block": blk}, true)), ids, []) and not Validity.reading_valid(receipt.call({"group": y.group, "block": blk, "count": 1}), ids, []), "its reading is good evidence, and a count isn't one")
	_done()

func _done() -> void:
	print("Dowser: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
