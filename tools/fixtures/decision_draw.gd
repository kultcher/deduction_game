## One expected world-stream draw (test RFC H1/H2). Keep a reference until finish().
## No static state or reference back to the world. A miss, duplicate, wrong key or
## invalid value fails finish(). Pass eligible=false to forbid this draw.
## Other actors and topics keep their original draws.
extends RefCounted

var key: Array
var value
var seen := 0
var expected := 1
var problem := ""


func _init(w, actor: String, topic: String, replacement, target := "", event := "", phase := -1, eligible := true) -> void:
	key = [w.day, w.phase if phase < 0 else phase, actor, topic, target, event]
	value = replacement
	expected = 1 if eligible else 0
	if w.decision_draw_override.is_valid():
		problem = "overlapping draw fixtures"
		return
	w.decision_draw_override = _replace


func _replace(day: int, phase: int, actor: String, topic: String, target: String, event: String, draw, size: int):
	if actor != key[2] or topic != key[3]:
		return draw
	var actual := [day, phase, actor, topic, target, event]
	if actual != key:
		problem = "unexpected draw %s" % [actual]
		return draw
	seen += 1
	if seen != 1 or expected == 0:
		return draw
	if size > 0:
		if value is int and value >= 0 and value < size:
			return value
	elif value is float and value >= 0.0 and value <= 1.0:
		return value
	problem = "invalid replacement %s for choice count %d" % [value, size]
	return draw


func finish(w) -> bool:
	if w.decision_draw_override != _replace:
		print("Draw fixture %s: %s" % [key, problem if problem != "" else "wrong world or detached callback"])
		return false
	w.decision_draw_override = Callable()
	if seen != expected or not problem.is_empty():
		print("Draw fixture %s: %d matches, expected %d. %s" % [key, seen, expected, problem])
		return false
	return true
