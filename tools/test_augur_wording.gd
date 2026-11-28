## The Augur's reading, as said (the rework, docs/design/augur_rework.md; wording placeholders
## until Herald's, TODO(Herald)): it names its level, the part of the day, the place and the day
## as an ordinal. Reported at a meeting, it isn't led by "This evening", which would read as
## when evil was near. Voices go through augur_reading_hot / _warm / _cold ({phase}, {building}, {day}).
##   godot --headless --path . --script res://tools/test_augur_wording.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var augur = C.role_def("augur")
	var hot: Dictionary = {"level": "hot", "phase": 0, "loc": "tavern"}
	var text: String = augur.reading_text(hot, 2)
	check(text.to_lower().begins_with("hot") and "morning" in text and "the second day" in text and C.loc_name("tavern") in text,
		"a Hot names its level, the morning, the place and the day (%s)" % text)
	var cold: String = augur.reading_text({"level": "cold", "phase": 1, "loc": "wharf"}, 3)
	check(cold.to_lower().begins_with("cold") and "afternoon" in cold and "the third day" in cold, "a Cold too, in the afternoon (%s)" % cold)
	var slots: Dictionary = augur.reading_slots(hot, 2)
	check(slots.level == "hot" and slots.phase == "morning" and slots.building == C.loc_name("tavern") and slots.day == "the second day", "the voice slots carry the level, part of the day, place and day")
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(7300, 10)
	var w = g.w
	w.day = 2
	w.phase = C.EVENING
	var n = w.living_good()[0]
	var entry: Dictionary = {"role": "augur", "day": 2, "phase": C.EVENING, "data": hot, "text": text}
	var said: String = str(MindMeeting._info_intent(w, n, entry).statement)
	check("the second day" in said and not said.begins_with("This"), "at the meeting it names the day, with no lead (%s)" % said)
	check(not ("evening" in said.to_lower()), "with no evening in it")
	w.day = 4
	said = str(MindMeeting._info_intent(w, n, entry).statement)
	check("the second day" in said, "days later it still names the second day (%s)" % said)
	var other: Dictionary = {"role": "dowser", "day": 2, "phase": C.EVENING, "data": {}, "text": "something"}
	check(str(MindMeeting._info_intent(w, n, other).statement).begins_with("On the second day, in the evening"), "other readings keep their lead, the day spoken (Coroner, 51795)")
	print("Augur wording: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
