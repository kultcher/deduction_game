## "I have my reasons, but I'm not ready to say", asked what they make of someone: good people say it of a reading they haven't told, and evil
## of one its bluff has made up, or now and then of none, so the words don't prove anyone good (Michael, Dec 28).
##   godot --headless --path . --script res://tools/test_held_reasons.gd
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const Dialogue = preload("res://sim/mind_dialogue.gd")
const Answers = preload("res://sim/mind_answers.gd")
const Evil = preload("res://sim/evil.gd")
const Gifts = preload("res://sim/gifts.gd")
const C = preload("res://sim/content.gd")
const Spoken = preload("res://sim/spoken_reason.gd")

const HELD := "I have my reasons, but I'm not ready to say."
const VAGUE := "Something's off about them."

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _asked(w, n, t) -> String:
	return " ".join(PackedStringArray(Mind.answer_opinion(w, n, t).lines.map(func(l): return str(l.get("text", "")))))

## Someone evil with a made-up reading, told to nobody, against the one evil is framing, and nothing else it could say: nor has the player heard
## anything against them that it could give as its reason (Dec 29: a teammate's Archivist records named Howell). The setup only.
func _pick(g) -> Dictionary:
	var w = g.w
	for e in w.evil_team():
		if not e.alive or not C.has_readings(str(w.evil_plan.bluffs.get(e.id, ""))):
			continue
		for t in w.living_good():
			if Evil.EvilFrames.is_frame(w, t.id) and not Mind._unshared_fake_on(e, t.id).is_empty() and Evil._bluff_reason_options(w, e, t).is_empty() \
					and Spoken.of(w, e, t.id, "", "player") == "":
				return {"e": e, "t": t}
	return {}

func _init() -> void:
	var f: Dictionary = FixtureSeeds.search(2, _pick, 10)
	check(not f.is_empty(), "a town where evil has an untold reading against the one it's framing")
	if not f.is_empty():
		_evil(f)
	_good()
	print("test_held_reasons: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _evil(f: Dictionary) -> void:
	var w = f.g.w
	var e = f.e
	var t = f.t
	var fake: Dictionary = Mind._unshared_fake_on(e, t.id)
	print("seed %d: %s, bluffing %s, on %s" % [f.seed, e.id, w.evil_plan.bluffs[e.id], t.id])
	var dice = w.rng.state
	var hinted: Dictionary = e.hints.duplicate(true)   # it may have hinted at this meeting already
	check(Dialogue._evil_holds_reason(w, e, t) and w.rng.state == dice, "it holds the reading back, and the game's own dice don't move")
	check(HELD in _asked(w, e, t), "evil says it has its reasons")
	check(HELD in _asked(w, e, t), "and the same when it's asked again")
	check(e.hints == hinted, "it offers no more to ask about than someone good would")
	check(Evil._lie_committed(e, e.info_log.find(fake)), "the reading it held back is now its story")
	var told: Dictionary = Answers.answer_gift(w, e, 4, false)
	var cards: Array = told.facts.filter(func(x): return str(x.get("kind", "")) == "info" and str(x.get("source", "")) == e.id)
	check(cards.any(func(c): return str(c.role) == str(w.evil_plan.bluffs[e.id]) and t.id in Gifts.implicated(c)), "asked for its gift and readings later, it tells one of its bluffed gift that's against them")

	# With nothing made up yet: by chance, and only for a gift that gives readings. Injected: its readings taken away, and the draw.
	e.info_log.clear()
	e.dialogue_memory.erase("held_readings")
	if Mind.citable_reason(w, e, t.id, "player") != "":
		(e.shadow if e.shadow != null else e).workshop_state["reasons"] = {}
	var draw := {"v": 0.0}
	w.decision_draw_override = func(_d, _p, _n, topic, _t, _e, d, _c): return draw.v if topic == "opinion_held_reason" else d
	check(HELD in _asked(w, e, t), "with none ready it still may")
	draw.v = 0.99
	check(VAGUE in _asked(w, e, t), "and otherwise it's only that something's off")
	draw.v = 0.0
	var silent: Array = C.GOOD_ROLES.filter(func(r): return not C.has_readings(r))
	w.evil_plan.bluffs[e.id] = silent[0]
	check(VAGUE in _asked(w, e, t), "never when it's bluffing a gift with no readings (%s)" % silent[0])
	w.decision_draw_override = Callable()

func _good() -> void:
	var f: Dictionary = FixtureSeeds.search(2, func(g):
		for n in g.w.living_good():
			for t in g.w.living():
				if t != n and n.beloved != t.id and Mind.reason_status(g.w, n, t.id)["kind"] == "private":
					return {"n": n, "t": t}
		return {}, 10)
	check(not f.is_empty(), "a town where someone good has an untold reason against someone")
	if f.is_empty():
		return
	f.n.suspicion[f.t.id] = 0.6   # set by hand: suspicious enough to say so
	check(HELD in _asked(f.g.w, f.n, f.t), "good says the same words (%s)" % f.n.id)
