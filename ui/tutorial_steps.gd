## The guided first case's steps, in order (docs/design/tutorial_beats.md). Michael edits this
## file; docs/tutorial_steps.md lists every field. All the text here is a placeholder (DRAFT).
## The case itself (who claims, lies, dies and votes how) is Beadle's: sim/tutorial_case.gd.
extends RefCounted

const C = preload("res://sim/content.gd")

const STEPS = [
	# ---- Before day 1 -------------------------------------------------------------------
	{"id": "welcome", "window": {"title": "Your first case",
		"text": "DRAFT: A Demon hides among the townsfolk. Find it and see it hanged before it wins. This case walks you through your first three days.",
		"buttons": [{"label": "Begin", "goto": "next"}, {"label": "Skip tutorial", "goto": "skip"}]}},
	{"id": "script", "point_at": ["button:Roles"],
		"callout": {"at": "button:Roles", "text": "DRAFT: The script lists every gift that may be in play. Not all of them are."},
		"coach": "DRAFT: Every gift that might be in play is on the script.", "until": {"ack": true}},

	# ---- Day 1 --------------------------------------------------------------------------
	{"id": "d1_morning", "point_at": ["map"],
		"coach": "DRAFT: Each phase you can do one thing. Talk to Agnes or Hollis this morning.",
		"allow": ["go", "talk agnes", "talk hollis"], "reason": "DRAFT: Talk to Agnes or Hollis this morning.",
		"until": {"state": "talk"}},
	{"id": "d1_talk", "point_at": ["actions"],
		"callout": {"at": "actions", "text": "DRAFT: Three questions per talk. Ask about their gift, and about others."},
		"until": {"phase": C.AFTERNOON}},
	{"id": "d1_afternoon", "coach": "DRAFT: The afternoon is yours.",
		"forbid": ["records"], "reason": "DRAFT: The Town Hall comes tomorrow.",
		"until": {"phase": C.EVENING}},
	{"id": "d1_evening", "coach": "DRAFT: Evenings, the tavern trades gossip. Go and listen.",
		"allow": ["go", "gossip"], "buttons": ["Examine", "Visit", "Listen to the gossip", "Travel"],
		"reason": "DRAFT: Listen to the gossip at the tavern tonight.", "until": {"cmd": "gossip"}},
	{"id": "d1_meeting", "coach": "DRAFT: The town meets. Hear the nominations, then vote.",
		"until": {"state": "night"}},
	{"id": "d1_night", "point_at": ["map"],
		"coach": "DRAFT: Agnes asked you to watch Hollis. Keep a lookout on the Market.",
		"allow": ["lookout market", "vigil market"], "buttons": ["Keep your word", "Keep a lookout on the Market"],
		"reason": "DRAFT: Keep your lookout on the Market tonight.", "until": {"day": 2}},

	# ---- Day 2: to write (tutorial_beats.md §2) ------------------------------------------
	{"id": "d2_todo", "coach": "DRAFT: Day 2 steps go here.", "until": {"day": 3}},

	# ---- Day 3: open, and a wrong hanging starts the day again ---------------------------
	{"id": "d3", "checkpoint": true, "reset_when": {"hanged_other_than": ["dorian"]},
		"coach": "DRAFT: The rest is yours. Find the Demon.", "until": {"state": "over"}},
]
