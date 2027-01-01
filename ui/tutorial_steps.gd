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
const OFF_BUTTONS := ["Ward ", "Keep your word: ward", "Invoke Clemency", "Search "]   # "Search <place>" (playtest 35941, U5)

const STEPS = [
	# ---- Before day 1: the goal, winning and losing, the script ---------------------------
	{"id": "welcome", "allow": [], "buttons": [], "until": {"ack": true}},
	{"id": "win_lose", "allow": [], "buttons": [], "until": {"ack": true}},
	# The script's window would cover the narrator, so the step points at the Roles button.
	{"id": "script", "spotlight": "button:Roles", "allow": [], "buttons": [], "until": {"ack": true}},
	{"id": "script_2", "spotlight": "button:Roles", "allow": [], "buttons": [], "until": {"ack": true}},   # Michael, Dec 26

	# ---- Day 1 ----------------------------------------------------------------------------
	# Morning, forced: talk to Agnes (Michael, Dec 4). Ask about her gift first, spend the rest
	# of the 3 questions without leaving or offering early, then agree to her end-of-talk lookout
	# ask on Howell.
	{"id": "d1_morning", "spotlight": "map",
		"allow": ["go agnes", "go hill", "go chapel", "talk agnes"],
		"buttons": ["Find Agnes", "Talk to Agnes"], "until": {"talk_with": "agnes"}},   # find, then talk (Michael, Dec 20)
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
		"buttons": ["Watch Howell tonight"],
		"until": {"phase": C.AFTERNOON}},
	{"id": "d1_traits", "allow": [], "buttons": [], "until": {"ack": true}},
	# Afternoon, free (Howell can be talked to now), but the Town Hall waits for day 2.
	{"id": "d1_afternoon", "forbid": ["records"], "grey": ["Check the Town Hall"], "until": {"phase": C.EVENING}},
	# Evening, forced: the tavern's gossip. The tavern is on the Square: only that trip.
	# Every button on the way is live and ringed (playtest 58715).
	{"id": "d1_evening", "allow": ["go tavern", "go square", "gossip"], "spotlight": "evening_route",
		"buttons": ["Examine the Square", "Visit the Square", "Travel to the Square", "Listen to the gossip"], "until": {"cmd": "gossip"}},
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
	# Morning, forced: Howell is busy, so the Town Hall instead.
	{"id": "d2_morning", "allow": ["go town hall", "go town_hall", "go square", "records"],
		"buttons": ["Check the Town Hall"], "until": {"cmd": "records"}},
	{"id": "d2_records", "allow": [], "buttons": [], "until": {"ack": true, "reading_closed": true}},
	# Afternoon, forced: find Howell at the tavern, and ask about last night first.
	{"id": "d2_afternoon", "allow": ["go tavern", "go square", "talk hollis"],
		"buttons": ["Find Howell", "Talk to Howell"], "until": {"talk_with": "hollis"}},   # find, then talk (Michael, Dec 20)
	{"id": "d2_talk",
		"allow": ["ask night"], "forbid": ["bye", "leave", "done"],
		"buttons": ["Ask where they were"],
		"popup_buttons": ["…last night"],
		"until": {"cmd": "ask night"}},
	{"id": "d2_talk_rest", "until": {"state": "day"}},
	# ---- Day 2 Case Board & Workshop (Michael, Dec 8) -------------------------------------
	{"id": "d2_board", "spotlight": "button:Case board", "allow": [], "buttons": [],
		"until": {"case_board": true}},
	{"id": "d2_board_sections", "spotlight": "case_board_tabs", "panel_pos": "bottom",
		"allow": [], "buttons": [], "board_gate": "read",
		"on_start": "prepare_board_places", "until": {"ack": true}},
	{"id": "d2_board_add", "spotlight": "board_cards:hollis_n1",
		"allow": [], "buttons": [], "board_gate": "add_hollis_n1",
		"on_start": "prepare_board_places", "until": {"workshop_staged": "hollis_n1"}},
	{"id": "d2_board_drawer", "spotlight": "workshop_pullout",
		"allow": [], "buttons": [], "board_gate": "open_drawer",
		"until": {"workshop_fraction": 0.48}},
	{"id": "d2_workshop_premise", "spotlight": "workshop_premise",
		"allow": [], "buttons": [], "board_gate": "workshop_premise",
		"on_start": "prepare_workshop_premise", "until": {"workshop_premise": {"target": "hollis", "type": "evil"}}},
	{"id": "d2_workshop_link", "spotlight": "workshop_evidence:hollis_n1",
		"allow": [], "buttons": [], "board_gate": "workshop_link", "on_start": "show_workshop_cards",
		"until": {"workshop_linked": "hollis_n1"}},
	{"id": "d2_workshop_badge", "spotlight": "workshop_premise",
		"allow": [], "buttons": [], "board_gate": "workshop_badge",
		"on_start": "show_workshop_badge", "until": {"ack": true}},
	{"id": "d2_workshop_file", "spotlight": "workshop_file_button",
		"allow": [], "buttons": [], "board_gate": "workshop_file",
		"on_start": "select_hollis_premise", "until": {"case_on": "hollis"}},
	{"id": "d2_board_statements", "spotlight": "case_board_tab:statements", "panel_pos": "bottom",
		"allow": [], "buttons": [], "board_gate": "tab_statements",
		"on_start": "collapse_workshop_for_statements", "until": {"case_board_view": "statements"}},
	# Evening, free (after viewing Statements, player returns to town map and finishes evening).
	# The whole case is fitted to the board as it opens: its cards were usually out of view (Michael, Dec 26).
	{"id": "d2_evening", "panel_pos": "bottom", "on_start": "fit_statements", "until": {"state": "meeting"}},
	# The meeting, forced: nominate Howell with the case. He panics and nominates Nisha; he hangs.
	{"id": "d2_meeting", "allow": ["nominate hollis", "guess"],
		"forbid": ["nominate hollis raw"],
		"require_case": "hollis",
		"buttons": ["Nominate"],
		"popup_buttons": ["Howell", "Nominate on case", "Update case", "Nominate on another case", "File a case", "Use this card", "Cancel"],
		"until": {"state": "nomination"}},
	{"id": "d2_vote", "allow": ["wait", "hear", "vote", "press", "guess"],
		"buttons": ["Let the town speak", "Proceed", "Vote to", "Press them", "Close the meeting"], "until": {"state": "nomination", "nominee": "nisha"}},
	{"id": "d2_counter_nom", "allow": ["wait", "hear", "vote", "press", "guess"],
		"buttons": ["Let the town speak", "Proceed", "Vote to", "Press them", "Close the meeting"], "until": {"state": "night"}},
	# Howell has hanged (the town's vote is scripted to carry).
	{"id": "d2_hanging", "allow": [], "buttons": [], "until": {"ack": true}},   # Michael, Dec 26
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
	# Her news said, a word on it before the day opens up (Michael, Dec 26).
	{"id": "d3_greta2", "after_speech": true, "allow": [], "buttons": [], "until": {"ack": true}},
	{"id": "d3", "checkpoint": true, "reset_when": {"hanged_other_than": ["dorian"], "winner": "evil"},
		"unlock_commands": ["search"], "unlock_buttons": ["Search "], "dismiss": true,
		"until": {"state": "over"}},
	{"id": "end", "until": {"ack": true}},
]

# ---- Hooks (on_start / on_end) -----------------------------------------------------------

func open_board(main) -> void:
	main._open_case_view()

func prepare_board_places(main) -> void:
	if main == null or main.get("case_view") == null:
		return
	var cv = main.case_view
	if cv.workshop != null:
		cv.workshop.collapse()
	if cv.state != null:
		if cv.state.is_filtered():
			cv.state.clear()
		cv.state.set_view("places")
	if cv.board != null:
		cv.board.fit_as_opened()   # it's day 2

func prepare_workshop_premise(main) -> void:
	if main == null or main.get("case_view") == null or main.case_view.workshop == null:
		return
	var ed = main.case_view.workshop.editor
	if ed == null or main.get("tutorial") == null:
		return
	var pid: String = main.tutorial.find_premise_id(ed, "hollis", "evil", true)
	if pid != "":
		ed._select_card(pid)
	if ed.canvas != null:
		ed.canvas.fit_case(true, ed.canvas.INITIAL_ZOOM)
		ed.canvas.call_deferred("fit_case", true, ed.canvas.INITIAL_ZOOM)

## Every card in view: opening the Workshop fits it to the premise alone, which left the two cards to link out of sight below.
func show_workshop_cards(main) -> void:
	if main == null or main.get("case_view") == null or main.case_view.workshop == null or main.case_view.workshop.editor == null:
		return
	var canvas = main.case_view.workshop.editor.canvas
	if canvas != null:
		canvas.fit_case.call_deferred(true, canvas.INITIAL_ZOOM)

func show_workshop_badge(main) -> void:
	if main == null or main.get("case_view") == null or main.case_view.workshop == null:
		return
	var ed = main.case_view.workshop.editor
	if ed != null:
		ed._run_test_juror()

func select_hollis_premise(main) -> void:
	if main == null or main.get("case_view") == null or main.case_view.workshop == null:
		return
	var ed = main.case_view.workshop.editor
	if ed != null and main.get("tutorial") != null:
		var pid: String = main.tutorial.find_premise_id(ed, "hollis", "evil", false)
		if pid != "":
			ed._select_card(pid)

## Every card on the Statements board in view. The board lays itself out for the new section first.
func fit_statements(main) -> void:
	if main == null or main.get("case_view") == null or main.case_view.board == null or not main.case_view.visible:
		return
	var board = main.case_view.board
	board.fit_all.call_deferred()

func collapse_workshop_for_statements(main) -> void:
	if main == null or main.get("case_view") == null or main.case_view.workshop == null:
		return
	main.case_view.workshop.collapse()
