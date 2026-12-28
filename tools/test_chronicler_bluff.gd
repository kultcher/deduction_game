extends SceneTree
## Evil's made-up Chronicler reading (Michael, Dec 28; docs/roles/chronicler.md, Part 3). None of a Chronicler's three was the Demon, so evil's Demon frame is
## never among them, however few are alive; an evil Medium's invention for a dead Chronicler keeps to that too. And one of the three is somebody good who
## is known for a Burden: the Ill-Omened, whom evil always knows, or whoever has claimed one before the town. A dull liar can miss that.
## A fixed cohort of deals (COHORT, an evil Chronicler forced), each asked for its night 2 reading many times.
##   godot --headless --path . --script res://tools/test_chronicler_bluff.gd

const C = preload("res://sim/content.gd")
const Frames = preload("res://sim/evil_frames.gd")
const Evil = preload("res://sim/evil.gd")
const Burdens = preload("res://sim/burdens.gd")
const Gifts = preload("res://sim/gifts.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const FROM: int = 410000
const COHORT: int = 5
const DRAWS: int = 30

var checks: int = 0
var fails: int = 0


func _check(ok: bool, what: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _initialize() -> void:
	for few in [false, true]:
		_frames(few)
	_burden("ill_omened")
	_burden("marked")
	_noticed()
	print("test_chronicler_bluff: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A dealt town on night 2, with the liar bluffing Chronicler. `few`: down to five by then, as one hanging and one night's kill leave a town of seven
## (made here, rather than played: what matters is only how many are left, and that neither frame is among the dead).
func _town(s: int, burden: String = "", few: bool = false) -> Dictionary:
	var sc = ScriptDef.default_script()
	sc.town = sc.town.filter(func(r): return r != "psychologist") + ["chronicler"]   # not on the default script
	sc.forced = [burden] if burden != "" else []
	sc.forced_bluffs = ["chronicler"]
	var g = load("res://game/game.gd").new()
	g.detailed_logging = false
	g.new_case(s, 7, sc)
	var w = g.w
	var liar: Array = w.evil_team().filter(func(m): return str(w.evil_plan.get("bluffs", {}).get(m.id, "")) == "chronicler")
	var df: String = Frames.frame(w, "demon")
	var mf: String = Frames.frame(w, "minion")
	if liar.is_empty() or df == "" or mf == "" or df == mf:
		return {}
	w.day = 2
	w.phase = C.NIGHT
	if few:
		for m in w.living_good().filter(func(x): return not x.id in [df, mf]).slice(0, 2):
			m.alive = false
			m.death_day = 1
			m.death_cause = "demon"
	return {"g": g, "w": w, "n": liar[0], "df": df, "mf": mf}


func _trio(t: Dictionary) -> Array:
	var r: Dictionary = C.role_def("chronicler").generate_bluff_reading(t.w, t.n, t.w.evil_plan, Frames.bluff_target(t.w, "chronicler", false, t.n.id), t.n, [])
	return r.entry.data.trio


func _frames(few: bool) -> void:
	var n: int = 0
	var demon: int = 0
	var minion: int = 0
	var odd: int = 0
	var medium: int = 0
	var medium_bad: int = 0
	for s in range(FROM, FROM + COHORT):
		var t: Dictionary = _town(s, "", few)
		if t.is_empty():
			continue
		for i in DRAWS:
			var trio: Array = _trio(t)
			n += 1
			demon += 1 if t.df in trio else 0
			minion += 1 if t.mf in trio else 0
			odd += 1 if trio.size() != 3 or t.n.id in trio or trio[0] == trio[1] or trio[1] == trio[2] or trio[0] == trio[2] else 0
		# Hanged on day 3, so they lived through the Chronicler's night: somebody good, neither frame, whom an evil Medium says was one.
		var dd: Array = t.w.living_good().filter(func(m): return not m.id in [t.df, t.mf])
		dd[0].alive = false
		dd[0].death_day = 3
		dd[0].death_cause = "executed"
		t.w.day = 3
		for i in DRAWS:
			var r: Dictionary = Evil._fake_dead_reading(t.w, t.n, dd[0], "chronicler", Frames.bluff_target(t.w, "chronicler", false, t.n.id), 2, true)
			if r.is_empty():
				continue
			medium += 1
			medium_bad += 1 if t.df in r.entry.data.trio or dd[0].id in r.entry.data.trio else 0
	var how: String = "five alive" if few else "seven alive"
	print("%s: %d made-up threes, the Minion frame in %d and the Demon frame in %d; %d told for the dead, the Demon frame or the dead in %d" % [how, n, minion, demon, medium, medium_bad])
	_check(n >= 100 and demon == 0, "%s: evil's Demon frame is never among a made-up Chronicler's three (%d of %d)" % [how, demon, n])
	_check(n > 0 and minion == n, "%s: its Minion frame always is (%d of %d)" % [how, minion, n])
	_check(odd == 0, "%s: three different people, never the teller" % how)
	_check(medium >= 100 and medium_bad == 0, "%s: nor is it in what an evil Medium makes up for a dead Chronicler (%d of %d)" % [how, medium_bad, medium])


## With `burden` dealt: its holder is among the three when the liar thinks of it, and left to chance when it doesn't.
func _burden(burden: String) -> void:
	var sharp: Dictionary = {"n": 0, "has": 0}
	var dull: Dictionary = {"n": 0, "has": 0}
	for s in range(FROM, FROM + COHORT + 3):
		var t: Dictionary = _town(s, burden)
		if t.is_empty():
			continue
		var h: Array = t.w.npcs.filter(func(m): return m.secret_mod == burden and not m.is_evil())
		if h.is_empty() or h[0].id in [t.df, t.mf]:
			continue   # a holder evil frames is there already, or can't be
		if burden != "ill_omened":
			Burdens.claim(t.w, h[0], burden, true, "test: told the town")
		for c in [sharp, dull]:
			var draw: float = 0.0 if c == sharp else 0.999
			t.w.decision_draw_override = func(_d, _p, _who, topic, _target, _event, was, _n): return draw if topic == "chronicler_burden" else was
			for i in DRAWS:
				c.n += 1
				c.has += 1 if h[0].id in _trio(t) else 0
		t.w.decision_draw_override = Callable()
	_check(sharp.n >= 60 and sharp.has == sharp.n, "%s: a liar who thinks of it always has its holder among the three (%d of %d)" % [burden, sharp.has, sharp.n])
	_check(dull.has < dull.n * 0.75, "%s: one who doesn't has them there by chance (%d of %d)" % [burden, dull.has, dull.n])


## The check on every made-up reading knows a Chronicler's three clear the Demon frame, and a scripted case's one frame is let be.
func _noticed() -> void:
	for s in range(FROM, FROM + COHORT):
		var t: Dictionary = _town(s)
		if t.is_empty():
			continue
		var others: Array = t.w.living_good().filter(func(m): return not m.id in [t.df, t.mf]).map(func(m): return m.id)
		var e: Dictionary = {"role": "chronicler", "day": 2, "fake": true, "data": {"trio": [t.df, others[0], others[1]]}}
		_check(Frames.clears_demon_frame(t.w, e), "three with the Demon frame among them clear it")
		e.data.trio = [t.mf, others[0], others[1]]
		_check(not Frames.clears_demon_frame(t.w, e), "three with only the Minion frame don't")
		t.w.evil_plan["one_frame"] = true
		_check(not Frames.clears_demon_frame(t.w, e), "nor in a case with one frame for both")
		return
	_check(false, "a town with both frames")
