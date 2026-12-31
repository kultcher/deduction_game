## Evil's bare accusations (Michael, Dec 18; docs/notes/smarter_evil_surveys.md section 3): with no lie
## of the team's to cite, evil first borrows a reason from the town's talk about its frame (one its
## good self would give that the town already has), and otherwise sometimes holds its tongue rather
## than accuse on "something's off" alone (Tuning.Evil.BARE_ACCUSE_HOLD).
##   godot --headless --path . --script res://tools/test_evil_bare_accuse.gd
## Deals are passive 10-NPC games at a meeting, found with FixtureSeeds (setup only: an evil soul whose
## frame it could accuse today, with or without a reason the town already has). Whether it holds its
## tongue, and whether it decides to speak at all, are steered through w.decision_draw_override (#1016).
extends SceneTree

const Evil = preload("res://sim/evil.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var fails = 0
var checks = 0
var hold_draw: float = -1.0   # < 0: leave the hold draw alone

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## Pin the hold draw when asked, and always let the accuser decide to speak, so each check sees the
## branch it's about.
func _steer(day, phase, id, topic, target, event, draw, count):
	if topic == "evil_bare_accuse_hold" and hold_draw >= 0.0:
		return hold_draw
	if topic == "accuse":
		return 0.0
	if topic == "hint_without_reading":
		return 1.0  # no free hint: the line is the bare one these checks compare against
	return draw

## An evil soul at this meeting that could accuse its frame now: alive and free to speak, the frame
## alive, no teammate has spoken against it today, and no planter's patience holds it back. `want`
## "bare": nothing to cite or borrow, and nothing to hint at. "borrow": no lie of the team's, but a
## reason the town already has.
func _pick(want: String) -> Callable:
	return func(g):
		var w = g.w
		if w.day < 2 or not w.meeting is Dictionary:
			return {}
		for n in w.living():
			if not n.is_evil() or n.silenced or w.meeting.get("called_out", {}).has(n.id):
				continue
			# Each speaker's own frame: a curse-ready Revenant is its teammates' frame but never its own
			# (#1107), so the target is asked per speaker, as _public_accusation does.
			var sg: String = Evil.EvilFrames.push_target(w, false, n.id)
			if sg == "" or not w.by_id[sg].alive:
				continue
			var t = w.by_id[sg]
			_rewind(w, sg)
			if MindMeeting._mate_accused_today(w, n, sg) or MindMeeting.already_accused(w, n, sg):
				continue
			var planter: String = str(w.evil_plan.get("daily_planter", ""))
			if planter != "" and planter != n.id and w.meeting.get("accusations", []).any(func(a): return a.get("target", "") == sg):
				continue
			if not Evil._bluff_reason_options(w, n, t).is_empty():
				continue
			var borrowed: String = MindMeeting.citable_reason(w, n, sg, "town")
			if want == "bare" and borrowed == "" and MindMeeting._bare_for_evil(w, n, t):
				return {"n": n.id, "t": sg}
			if want == "borrow" and borrowed != "":
				return {"n": n.id, "t": sg, "why": borrowed}
		return {}

## The passive game has already played its testimony, where evil spoke against its frame. Take the
## meeting back to just before that: evil's accusations of the frame today are struck from the
## meeting's list and the public record (their trust and pressure effects stay, which these checks
## don't read). This is the state the game passes through, not one it couldn't produce.
func _rewind(w, sg: String) -> void:
	var by_evil: Callable = func(by: String) -> bool: return w.by_id.has(by) and w.by_id[by].is_evil()
	w.meeting["accusations"] = w.meeting.get("accusations", []).filter(func(a): return not (str(a.get("target", "")) == sg and by_evil.call(str(a.get("by", "")))))
	w.public_log = w.public_log.filter(func(e): return not (int(e.get("day", -1)) == w.day and str(e.get("kind", "")) == "accusation" and sg in e.get("subjects", []) and by_evil.call(str(e.get("by", "")))))

func _logged(w, n_id: String, use: String) -> int:
	return w.dlog.entries.filter(func(e): return str(e.get("actor", "")) == n_id and str(e.get("data", {}).get("use", "")) == use).size()

func _init() -> void:
	var bare: Dictionary = {}
	for day in [2, 3]:
		bare = FixtureSeeds.search(day, _pick("bare"), 10, FixtureSeeds.SEEDS_FROM, 20)
		if not bare.is_empty():
			break
	_check(not bare.is_empty(), "a 10-NPC deal with an evil soul that has nothing to say against its frame")
	if not bare.is_empty():
		var w = bare["g"].w
		var n = w.by_id[str(bare["n"])]
		w.decision_draw_override = Callable(self, "_steer")
		hold_draw = 0.0
		# It may have held its tongue in play already, so count only this one.
		var held_before: int = _logged(w, n.id, "bare_accuse_held")
		var r = MindMeeting._public_accusation(w, n)
		_check(r == null and _logged(w, n.id, "bare_accuse_held") == held_before + 1, "holding its tongue: no accusation, and the reason is logged")
		hold_draw = 1.0
		r = MindMeeting._public_accusation(w, n)
		var text: String = str(r.get("line", {}).get("statement", r.get("line", {}).get("text", ""))) if r != null else ""
		_check(r != null and text.contains("Something's off"), "not holding it: the bare accusation as before (%s)" % text)

	var bor: Dictionary = {}
	for day in [2, 3]:
		bor = FixtureSeeds.search(day, _pick("borrow"), 10, FixtureSeeds.SEEDS_FROM, 20)
		if not bor.is_empty():
			break
	_check(not bor.is_empty(), "a 10-NPC deal with an evil soul whose frame the town already has a reason against")
	if not bor.is_empty():
		var w = bor["g"].w
		var n = w.by_id[str(bor["n"])]
		var t = w.by_id[str(bor["t"])]
		w.decision_draw_override = Callable(self, "_steer")
		hold_draw = 0.0  # would hold, if it had nothing: borrowing comes first
		n.traits["insight"] = 1.0  # a dull liar sometimes forgets to give its reason (Evil.cite), which isn't what's checked here
		var held_before: int = _logged(w, n.id, "bare_accuse_held")
		var r = MindMeeting._public_accusation(w, n)
		var line: Dictionary = r.get("line", {}) if r != null else {}
		var said: String = str(line.get("statement", line.get("text", "")))
		_check(r != null and not said.contains("Something's off") and _logged(w, n.id, "borrowed_reason") >= 1,
			"it borrows the town's reason against %s rather than hold its tongue (%s)" % [t.name, said])
		_check(_logged(w, n.id, "bare_accuse_held") == held_before, "and never holds its tongue when it has a reason")
	print("Evil bare accusations: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
