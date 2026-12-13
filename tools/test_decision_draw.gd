## Test RFC H1/H2. Substitution is local to one world and consumes the normal draw.
extends SceneTree

const World = preload("res://sim/world.gd")
const Mind = preload("res://sim/mind.gd")
const Draw = preload("res://tools/fixtures/decision_draw.gd")

var fails := 0
var checks := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		print("FAIL: " + label)
		fails += 1


func _init() -> void:
	var w = World.new()
	var control = World.new()
	var a = World.NPC.new()
	a.id = "agnes"
	var b = World.NPC.new()
	b.id = "bart"
	for world in [w, control]:
		world.rng.seed = 1234
		world.day = 1
		world.dlog.configure_trace(true)

	# Substituting the actual draw leaves the decision and its entire trace identical.
	var expected := Mind.decide(control, a, "test", {"base": 0.0}, "reason")
	var roll: float = control.dlog.trace_events()[0].data.draw
	var fixture := Draw.new(w, a.id, "test", roll)
	check(Mind.decide(w, a, "test", {"base": 0.0}, "reason") == expected, "identity result")
	check(fixture.finish(w), "identity draw consumed")
	check(w.dlog.trace_events() == control.dlog.trace_events(), "identity trace")
	check(w.rng.state == control.rng.state, "identity RNG state")

	# Same topic, other actor and world. Only the nominated draw changes.
	fixture = Draw.new(w, a.id, "test", 0.0, b.id, "for")
	check(w.decision_roll(b, "test", 0.5) == control.decision_roll(b, "test", 0.5), "other actor")
	control.rng.randf()
	check(Mind.decide(w, a, "test", {"base": 0.0}, "reason", b.id, "for"), "low draw")
	check(fixture.finish(w) and w.rng.state == control.rng.state, "weighted draw consumes RNG")

	for comparison in ["<", "<="]:
		fixture = Draw.new(w, a.id, "ask", 0.5, b.id)
		var yes := w.decision_roll(a, "ask", 0.5, {}, b.id, comparison)
		check(yes == (comparison == "<="), "preserve boundary " + comparison)
		control.rng.randf()
		check(fixture.finish(w) and w.rng.state == control.rng.state, "probability draw consumes RNG")
	fixture = Draw.new(w, "world", "pick", 2)
	check(w.decision_pick(null, "pick", []) == null, "empty choices consume nothing")
	check(w.decision_pick(null, "pick", ["a", "b", "c"]) == "c", "uniform choice")
	control.rng.randi_range(0, 2)
	check(fixture.finish(w) and w.rng.state == control.rng.state, "uniform choice consumes RNG")
	w.day = 2
	control.day = 2
	check(w.rng.randf() == control.rng.randf(), "same next draw after matching call paths")

	# Simultaneous expectations with the same key in two worlds.
	var left := Draw.new(w, a.id, "test", 0.0)
	var right := Draw.new(control, a.id, "test", 1.0)
	check(w.decision_roll(a, "test", 0.5), "first world accepts")
	check(not control.decision_roll(a, "test", 0.5), "second world declines")
	check(left.finish(w) and right.finish(control), "independent expectations")
	check(w.rng.state == control.rng.state, "opposite answers consume the same draw")
	fixture = Draw.new(w, a.id, "test", null, "", "", -1, false)
	check(fixture.finish(w), "ineligible actor skips draw")

	fixture = Draw.new(w, a.id, "test", 0.0)
	var overlap := Draw.new(w, b.id, "ask", 1.0)
	check(not overlap.finish(w) and overlap.problem == "overlapping draw fixtures", "overlap diagnosed")
	check(w.decision_roll(a, "test", 0.5) and fixture.finish(w), "original expectation survives overlap")

	# Negative controls. A stale, missed, repeated or mistargeted expectation must fail.
	fixture = Draw.new(w, a.id, "test", 0.0)
	check(not fixture.finish(w), "unused expectation")
	fixture = Draw.new(w, a.id, "test", 0.0)
	w.decision_roll(a, "test", 0.5)
	w.decision_roll(a, "test", 0.5)
	check(not fixture.finish(w), "duplicate draw")
	fixture = Draw.new(w, a.id, "test", 0.0, b.id)
	w.decision_roll(a, "test", 0.5, {}, "someone_else")
	check(not fixture.finish(w), "wrong target")
	fixture = Draw.new(w, "world", "pick", 7)
	check(w.decision_pick(null, "pick", ["a"]) == "a" and not fixture.finish(w), "invalid choice")
	fixture = Draw.new(w, a.id, "test", null, "", "", -1, false)
	w.decision_roll(a, "test", 0.5)
	check(not fixture.finish(w), "ineligible actor attempted draw")
	fixture = Draw.new(w, a.id, "test", 0.0)
	w.day += 1
	w.decision_roll(a, "test", 0.5)
	check(not fixture.finish(w), "wrong day")
	fixture = Draw.new(w, a.id, "test", 0.0, "", "", w.phase + 1)
	w.decision_roll(a, "test", 0.5)
	check(not fixture.finish(w), "wrong phase")
	check(not w.decision_draw_override.is_valid(), "fixture detached")
	print("Decision draws: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
