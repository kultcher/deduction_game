## The guided first case's steps, in order (docs/design/tutorial_beats.md). docs/tutorial_steps.md
## lists every field. The narrator's words are in ui/tutorial_text.gd, keyed by each step's id,
## so Michael's wording pass touches only that file.
## The case itself (who claims, lies, dies and votes how) is Beadle's: sim/tutorial_case.gd.
## Functions below are the steps' on_start / on_end hooks: each takes the main scene.
extends RefCounted

const C = preload("res://sim/content.gd")

## Off for the whole tutorial (tutorial_beats.md §1): the ward, Clemency and searching a place.
## The daily guess is off too (main.start_tutorial). Command prefixes, then button-label prefixes.
const OFF_COMMANDS := ["ward", "offer ward", "clemency", "search"]
const OFF_BUTTONS := ["Ward ", "Keep your word: ward", "Invoke Clemency", "Search here"]

const STEPS = [
	# ---- Before day 1: the goal, winning and losing, the script ---------------------------
	{"id": "welcome", "allow": [], "buttons": [], "until": {"ack": true}},
	{"id": "win_lose", "allow": [], "buttons": [], "until": {"ack": true}},
	# The script's window would cover the narrator, so the step points at the Roles button.
	{"id": "script", "spotlight": "button:Roles", "allow": [], "buttons": [], "until": {"ack": true}},

	# ---- Day 1 ----------------------------------------------------------------------------
	# Morning, forced: talk to Agnes (Michael, Dec 4). Ask about her gift first, spend the rest
	# of the 3 questions without leaving or offering early, then agree to her end-of-talk lookout
	# ask on Hollis.
	{"id": "d1_morning", "spotlight": "map",
		"allow": ["go agnes", "go hill", "go chapel", "talk agnes"],
		"buttons": ["Talk to Agnes"], "until": {"talk_with": "agnes"}},
	{"id": "d1_talk",
		"allow": ["ask gift"], "forbid": ["bye", "leave", "done"],
		"buttons": ["Ask about Agnes's gift", "Ask about their readings"],
		"popup_buttons": ["about their gift", "about their readings"],
		"until": {"cmd": "ask gift"}},
	{"id": "d1_talk_rest",
		"forbid": ["bye", "leave", "done", "offer", "promise"],
		"grey": ["Leave", "Offer"],
		"until": {"pending_request": "lookout"}},
	{"id": "d1_promise",
		"allow": ["yes", "y", "accept", "promise", "agree"],
		"forbid": ["no", "n", "refuse", "decline", "bye", "leave", "done"],
		"buttons": ["Watch Hollis tonight"],
		"until": {"phase": C.AFTERNOON}},
	{"id": "d1_traits", "allow": [], "buttons": [], "until": {"ack": true}},
	# Afternoon, free (Hollis can be talked to now), but the Town Hall waits for day 2.
	{"id": "d1_afternoon", "forbid": ["records"], "grey": ["Check the Town Hall"], "until": {"phase": C.EVENING}},
	# Evening, forced: the tavern's gossip. The tavern is on the Square: only that trip.
	{"id": "d1_evening", "allow": ["go tavern", "go square", "gossip"],
		"buttons": ["Listen to the gossip"], "until": {"cmd": "gossip"}},
	# The meeting: the town's two nominations come first, then the votes (a tie, scripted).
	{"id": "d1_meeting", "allow": ["wait", "hear", "vote", "guess"],
		"buttons": ["Let the town speak", "Proceed", "Vote to", "Close the meeting"], "until": {"state": "nomination"}},
	{"id": "d1_nomination", "allow": ["wait", "hear", "vote", "guess"],
		"buttons": ["Let the town speak", "Proceed", "Vote to", "Close the meeting"], "until": {"state": "meeting", "votes": 2}},
	{"id": "d1_meeting_end", "allow": ["wait", "done", "guess"],
		"buttons": ["Let the town speak", "Close the meeting"], "until": {"state": "night"}},
	{"id": "d1_guesses", "spotlight": "profile", "allow": [], "buttons": [], "until": {"ack": true}},
	# Night, forced: a lookout on the Market, as Agnes asked.
	{"id": "d1_night", "spotlight": "actions", "allow": ["lookout market", "vigil market"],
		"buttons": ["Keep your word: lookout", "Keep a lookout on"], "until": {"day": 2}},

	# ---- Day 2 ----------------------------------------------------------------------------
	{"id": "d2_dawn", "allow": [], "buttons": [], "until": {"ack": true}},
	# Morning, forced: Hollis is busy, so the Town Hall instead.
	{"id": "d2_morning", "allow": ["go town hall", "go town_hall", "go square", "records"],
		"buttons": ["Check the Town Hall"], "until": {"cmd": "records"}},
	{"id": "d2_records", "allow": [], "buttons": [], "until": {"ack": true, "reading_closed": true}},
	# Afternoon, forced: find Hollis at the tavern, and ask about last night first.
	{"id": "d2_afternoon", "allow": ["go tavern", "go square", "talk hollis"],
		"buttons": ["Talk to Hollis"], "until": {"talk_with": "hollis"}},
	{"id": "d2_talk",
		"allow": ["ask night"], "forbid": ["bye", "leave", "done"],
		"buttons": ["Ask where they were"],
		"popup_buttons": ["…last night"],
		"until": {"cmd": "ask night"}},
	{"id": "d2_talk_rest", "until": {"state": "day"}},
	# The case board, then the Workshop: a case that Hollis is evil.
	{"id": "d2_board", "allow": [], "buttons": [], "until": {"case_on": "hollis"}},
	# Evening, free.
	{"id": "d2_evening", "until": {"state": "meeting"}},
	# The meeting, forced: nominate Hollis with the case. He panics and nominates Nisha; he hangs.
	{"id": "d2_meeting", "allow": ["nominate hollis", "guess"],
		"forbid": ["nominate hollis raw"],
		"require_case": "hollis",
		"buttons": ["Nominate"],
		"popup_buttons": ["Hollis", "Nominate on case", "Update case", "Nominate on another case", "File a case", "Use this card", "Cancel"],
		"until": {"state": "nomination"}},
	{"id": "d2_vote", "allow": ["wait", "hear", "vote", "press", "guess"],
		"buttons": ["Let the town speak", "Proceed", "Vote to", "Press them", "Close the meeting"], "until": {"state": "nomination", "nominee": "nisha"}},
	{"id": "d2_counter_nom", "allow": ["wait", "hear", "vote", "press", "guess"],
		"buttons": ["Let the town speak", "Proceed", "Vote to", "Press them", "Close the meeting"], "until": {"state": "night"}},
	# Night, forced: a lookout on Chapel Hill, where Constance lives. The narrator prompts it
	# because she's been quiet; no one asks (Michael, Dec 4).
	{"id": "d2_night", "allow": ["lookout hill", "vigil hill"],
		"buttons": ["Keep your word: lookout", "Keep a lookout on"], "until": {"day": 3}},

	# ---- Day 3: Greta first, then open with search unlocked; wrong hanging resets day 3 ---
	{"id": "d3_greta", "allow": ["accept", "yes", "y", "talk"],
		"forbid": ["decline", "no", "n"],
		"buttons": ["Hear them out"],
		"grey": ["Wave them off"],
		"until": {"talk_with": "greta"}},
	{"id": "d3", "checkpoint": true, "reset_when": {"hanged_other_than": ["dorian"], "winner": "evil"},
		"unlock_commands": ["search"], "unlock_buttons": ["Search here"], "dismiss": true,
		"until": {"state": "over"}},
	{"id": "end", "until": {"ack": true}},
]

# ---- Hooks (on_start / on_end) -----------------------------------------------------------

func open_board(main) -> void:
	main._open_case_view()
