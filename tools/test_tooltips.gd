## Every button says what it does, or is on the list of those that don't need to (Michael, Dec 20
## and 22: "Ensure most buttons have tooltips"). Walks the title, the new case screen, the town, a
## place, a conversation and its menus, the meeting, a nomination, the night, the closed case, the
## case board and the Workshop, and fails on a button with no tooltip that isn't in BARE.
##   godot --headless --path . --script res://tools/test_tooltips.gd
extends SceneTree
const ScriptCard = preload("res://ui/script_card.gd")
const C = preload("res://sim/content.gd")
const TermDefs = preload("res://ui/term_defs.gd")
const FreeTag = preload("res://ui/free_tag.gd")
const MainActions = preload("res://ui/main_actions.gd")
const Pickers = preload("res://ui/main_pickers.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const GameDayNight = preload("res://game/game_day_night.gd")
const ColumnMenus = preload("res://ui/column_menus.gd")
const FormattedLabel = preload("res://ui/formatted_text_label.gd")

## Bare by choice: the label says it all (Michael, Dec 22).
const BARE = ["New case", "How to play", "Settings", "Credits", "Quit", "Back", "Back to the case", "Start", "Play", "Load…", "Save…",
	"Cancel", "Add", "Remove", "Notes", "Skip tutorial", "More ▾", "About", "Leave", "Leave conversation", "Next trace", "Done", "Continue",
	"✕ Close", "Close", "Hide", "Use this card", "Say no", "Not tonight", "Go on your way", "Wave them off", "Back to town view",
	"Keep talking (uses this phase)", "Hear them out (uses this phase)", "Clear filters", "Clear all", "Open case board", "Send",
	"◀ Back to town", "about their gift", "about their readings", "This case", "Ask what their gift has shown them",
	"Press them on their gift", "Press their account of a night…", "Watch again", "Next",
	"Open the Case Workshop"]   # names what it opens; its label was approved without a tooltip (Michael, Dec 21)

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL " + label)

func _init() -> void:
	_run.call_deferred()

func _frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _bare(text: String, extra: Array) -> bool:
	return text in BARE or text in extra or (not extra.is_empty() and text.begins_with("…"))   # "…last night"

## Every visible button under `top` has a tooltip or is bare by choice. `extra`: picker entries
## that are only a name, a place or a time. Returns how many buttons it read.
func scan(where: String, top: Node, extra: Array = []) -> int:
	var read := 0
	for b in top.find_children("*", "BaseButton", true, false):
		if not b.is_visible_in_tree() or b.is_queued_for_deletion():
			continue
		if b.get_script() == ScriptCard and b.description != "":
			continue   # a script's card says what it is on its face
		var text: String = str(b.get("text")) if b.get("text") != null else ""
		read += 1
		check(b.tooltip_text.strip_edges() != "" or _bare(text, extra), "%s: \"%s\" (%s) has no tooltip" % [where, text, b.name])
	return read

## A menu's entries, once it has opened; one that reads nothing is a failure, not a pass.
func menu(where: String, m, extra: Array) -> void:
	await _frames(3)
	check(scan(where, m.popup, extra) >= 2, "%s: the menu's buttons were read" % where)

func button(top: Node, starts: String) -> Button:
	for b in top.find_children("*", "Button", true, false):
		if b.text.begins_with(starts) and b.is_visible_in_tree() and not b.is_queued_for_deletion():
			return b
	return null

func tip(top: Node, starts: String) -> String:
	var b := button(top, starts)
	return b.tooltip_text if b != null else "(no such button)"

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	# A button without an entry is caught, so the walk below means something.
	var control := HBoxContainer.new()
	root.add_child(control)
	var plain := Button.new()
	plain.text = "Unexplained"
	control.add_child(plain)
	check(plain.tooltip_text == "" and not _bare(plain.text, []), "a button with no entry would fail the walk")
	control.free()

	var m = load("res://ui/main.tscn").instantiate()
	m.reduced_motion = true
	root.add_child(m)
	await _frames(6)
	var names: Array = C.BLOCKS.keys().map(func(b): return C.block_name(b))
	m.title_screen.open()
	await _frames(2)
	check(scan("title", m.title_screen) >= 5, "the title's buttons were read")
	check(tip(m.title_screen, "New case") == "" and tip(m.title_screen, "How to play") == "" and tip(m.title_screen, "Tutorial") != "", "on the title only Tutorial explains itself")
	m.title_screen.hide()

	# Any deal will do: the walk reads labels and tooltips, not this case's facts.
	m.seed_box.value = 18899
	m._new_case()
	await _frames(8)
	var g = m.g
	if g.state == "approach":
		scan("approach", m.conversation_view, [])
		m._run("decline")
		m.finish_streaming()
		await _frames(4)
	names.append_array(g.w.npcs.map(func(n): return n.name))
	names.append_array(g.w.npcs.map(func(n): return n.name + " †"))
	m.new_case_screen.open(true)
	await _frames(3)
	scan("new case", m.new_case_screen)
	for page in ["usual", "dynamic", "custom"]:
		m.new_case_screen.open_page(page)
		await _frames(3)
		scan("new case, " + page, m.new_case_screen)
	m.new_case_screen.hide()

	check(scan("the town", m, names) >= 12, "the town's buttons were read")
	check(tip(m, "Roles") == TermDefs.TIPS.roles and tip(m, "Notes") == "", "Roles explains itself and Notes stays bare")
	var mp: PopupMenu = m.more_popup
	for want in [[m.MoreItem.NEW_CASE, true], [m.MoreItem.MANUAL, true], [m.MoreItem.MAIN_MENU, true], [m.MoreItem.SETTINGS, false], [m.MoreItem.EXIT, false]]:
		var at: int = mp.get_item_index(want[0])
		check((mp.get_item_tooltip(at) != "") == want[1], "More: \"%s\" %s" % [mp.get_item_text(at), "has a tooltip" if want[1] else "stays bare"])

	m.map.zoom_to("square", false)
	MainActions.refresh(m)
	await _frames(3)
	scan("a block", m, names)
	m._loc_pick = "tavern"
	m._sync_travel_button()
	check(tip(m.travel_row, "Listen to the gossip") == "The gossip is in the evening.", "a greyed shortcut says why")
	m._loc_pick = "town_hall"
	m._sync_travel_button()
	check(tip(m.travel_row, "Check the Town Hall records").begins_with("Learn two roles"), "an open one says what it does")

	# A place with someone free to talk to.
	var who = null
	for n in g.w.living():
		if g.can_see(n) and n.busy_with == "" and not n.silenced and not n.at_home():
			who = n
			break
	check(who != null, "someone is about and free to talk")
	m._run("go " + who.loc)
	m.finish_streaming()
	await _frames(4)
	scan("a place", m, names)
	check(tip(m.actions, "Talk to %s" % who.name) == TermDefs.TIPS.talk_here, "at the place, Talk to is a talk, not a walk")
	check(tip(m.actions, "Search") != "(no such button)" or C.is_player_building(g.loc), "a place can be searched")
	m._run("talk " + who.id)
	m.finish_streaming()
	await _frames(4)
	g.pending_request = {}
	MainActions.refresh(m)
	await _frames(2)
	var talk_box: Control = m.conversation_view.controls
	check(scan("a conversation", talk_box) >= 6, "the conversation's buttons were read")
	check(tip(talk_box, "Ask about others") != tip(talk_box, "Ask about their" if button(talk_box, "Ask about their") != null else "Ask about %s's" % who.name), "the two Ask abouts keep their own lines")
	Pickers.ask_gift(m, null)
	await menu("their gift", m, names)
	check(tip(m.popup, C.role_name(g.w.case_script.town[0])) == C.ROLES[g.w.case_script.town[0]]["desc"], "a role in a picker shows its description")
	Pickers.ask_about(m, null)
	await menu("about others", m, names)
	Pickers.offer(m, null)
	await menu("offers", m, names)
	Pickers.ask_when(m, null)
	await menu("when", m, names)
	Pickers.card(m, "Present a card", func(_c): return true, func(_n, _x): pass, true, true, "", true)
	await menu("a card", m, names)
	m.popup.hide()
	# Their request to you, set by hand for the UI check in the shape the game gives it.
	g.pending_request = {"kind": "confidence"}
	MainActions.refresh(m)
	check(tip(talk_box, "Promise to keep it quiet") == TermDefs.control_tip("Promise") + "\n" + FreeTag.TIP, "a promise warns of breaking it, and still says it's free")
	g.pending_request = {}
	m._run("bye")
	m.finish_streaming()
	await _frames(3)

	# The meeting, a nomination, the night and the closed case.
	g.w.day = 2
	g.w.phase = C.EVENING
	g.stream_meeting = false
	GameMeeting._start_meeting(g)
	MainActions.refresh(m)
	await _frames(4)
	if m.meeting_view.stage.busy():
		m.meeting_view.stage.clear()
	MainActions.refresh(m)
	check(scan("the meeting", m.actions) >= 4, "the meeting's buttons were read")
	m.meeting_view._hits = [{"id": who.id, "rect": Rect2(10, 10, 40, 40)}]
	check(m.meeting_view._get_tooltip(Vector2(20, 20)) == TermDefs.TIPS.circle_person and m.meeting_view._get_tooltip(Vector2(90, 90)) == "", "a person in the circle has a tooltip, the floor doesn't")
	g.stock_beat = {"target": who.id}   # set by hand: taking stock of yesterday's hanging
	MainActions.refresh(m)
	scan("taking stock", m.actions)
	g.stock_beat = {}
	# Someone who can't be chosen says why (set by hand, in the state the game leaves).
	who.silenced = true
	Pickers.people(m, null, "Call on whom?", func(_id): pass, func(n): return GameMeeting.call_on_rejection(g, n))
	await menu("call on whom", m, names)
	var mute := button(m.popup, who.name)
	check(mute != null and mute.disabled and mute.tooltip_text == "%s's voice has been stolen; they can't answer." % who.name, "a silenced person is greyed, with the reason")
	who.silenced = false
	g.w.meeting["nominated"].append(who.id)
	Pickers.people(m, null, "Nominate whom?", func(_id): pass, func(n): return g.w.can_nominate("player", n.id))
	await menu("nominate whom", m, names)
	var named := button(m.popup, who.name)
	check(named != null and named.disabled and named.tooltip_text == "%s has already been nominated today." % who.name, "so is one already nominated")
	check(m.popup.find_children("*", "Button", true, false).any(func(b): return b.text in names and not b.disabled and b.tooltip_text == ""), "the rest can be chosen")
	g.w.meeting["nominated"].erase(who.id)
	Pickers.nomination_menu(m, null, who.id)
	await menu("a nomination's menu", m, names)
	m.popup.hide()
	g.command("nominate %s raw" % who.id)
	MainActions.refresh(m)
	await _frames(4)
	if m.meeting_view.stage.busy():
		m.meeting_view.stage.clear()
	MainActions.refresh(m)
	scan("a nomination", m.actions)
	if g.state == "nomination":
		Pickers.press_menu(m, null, who.id)
		await menu("pressing", m, names)
		m.popup.hide()
	g.state = "night"
	g.offer = {"ward": who.id, "vigil": {who.id: "square"}}
	MainActions.refresh(m)
	check(scan("the night", m.actions) >= 5, "the night's buttons were read")
	check("One use per case" in tip(m.actions, "Keep your word: ward") and "leaves their homes" in tip(m.actions, "Keep your word: lookout"), "each promise kept has its own line")
	g.offer = {}
	m.reveal_seen_for = g
	g.state = "over"
	MainActions.refresh(m)
	check(scan("the case closed", m.actions) == 5, "the closed case's buttons were read")

	# The case board and the Workshop.
	g.state = "day"
	m.case_view.visible = true
	m.case_view.refresh()
	await _frames(4)
	check(scan("the case board", m.case_view, names) >= 15, "the board's buttons were read")
	m.case_view.open_workshop()
	await _frames(6)
	check(scan("the Workshop", m.case_view.workshop.editor, names) >= 8, "the Workshop's buttons were read")
	var ed = m.case_view.workshop.editor
	for b in ed.top_row.get_children() + ed.bottom_row.get_children():
		if b is Button:
			check(not ("0.0" in b.tooltip_text) and not ("Stage 2" in b.tooltip_text), "\"%s\" is explained in game terms" % b.text)
	# "Challenge: how": each greyed choice has its reason, from the script and the reading alone.
	var Workshop = preload("res://ui/workshop_card_layout.gd")
	var bare_view := {"world_options": {"modifiers": []}, "script_minions": ["maniac"]}
	var full_view := {"world_options": {"modifiers": ["delusional"]}, "script_minions": ["maniac"]}
	var count := {"kind": "report", "role": "surveyor", "data": {"count": 1}}
	var relayed: Dictionary = count.merged({"relay_source": "medium"})
	check(Workshop.challenge_refusals(bare_view, count, "")[2] == TermDefs.TIPS.why_not_delusional, "no Delusional burden on the script")
	check(Workshop.challenge_refusals(full_view, count, "") == ["", "", ""], "a Surveyor's count with Delusional about: every choice is open")
	check(Workshop.challenge_refusals(full_view, relayed, "transmission")[2] == TermDefs.TIPS.why_not_relayed, "the passing-on isn't the reading")
	var marked_view := {"world_options": {"modifiers": ["marked"]}, "script_minions": ["maniac"]}
	var seen: Dictionary = {"kind": "report", "role": "seer", "data": {"pair": ["agnes", "greta"], "yes": true}, "relay_source": "medium"}
	check(Workshop.challenge_refusals(marked_view, seen, "original")[0] == "" and Workshop.challenge_refusals(marked_view, seen, "transmission")[0] == TermDefs.TIPS.why_not_relayed, "a Marked soul could fool the reading, not its passing-on")
	check(Workshop.challenge_refusals(bare_view, {"kind": "report", "role": "clerk", "data": {}, "relay_source": "medium"}, "transmission")[0] == TermDefs.TIPS.why_not_mistaken, "nothing could fool either side")
	# A Veteran who lived through an attack had a gift that worked (Michael, Dec 29).
	var vet: Dictionary = {"kind": "report", "role": "veteran", "data": {"attacked": 2, "block": "square"}}
	var poison_view := {"world_options": {"modifiers": ["delusional", "marked"]}, "script_minions": ["poisoner"]}
	var no: String = TermDefs.TIPS.why_not_mistaken
	check(Workshop.challenge_refusals(poison_view, vet, "") == [no, "", no], "a Veteran's report: only Lying is open, whatever the script")
	var vet_told: Dictionary = vet.merged({"relay_source": "medium"})
	check(Workshop.challenge_refusals(poison_view, vet_told, "original")[0] == no and Workshop.challenge_refusals(poison_view, vet_told, "transmission")[0] == "" and Workshop.challenge_refusals(poison_view, vet_told, "")[0] == "", "a Medium may still have passed one on wrong")
	# The Open and Link buttons are drawn on the card; the topmost card under the pointer answers.
	preload("res://ui/live_workshop_fields.gd").add_premise(ed)
	var card_id: String = ed.board.nodes.keys()[0]
	ed.canvas.hit = {card_id: Rect2(0, 0, 300, 200)}
	ed.canvas.tips = []
	ed.canvas.open_buttons = {card_id: ed.canvas._open_rect(Rect2(0, 0, 300, 200))}
	check(ed.canvas._get_tooltip(ed.canvas._open_rect(Rect2(0, 0, 300, 200)).get_center()) == TermDefs.TIPS.card_open, "a card's Open button has a tooltip")
	check(ed.canvas._get_tooltip(ed.canvas._link_rect(Rect2(0, 0, 300, 200)).get_center()) == TermDefs.TIPS.card_link, "and its Link button")

	# A card link in the log: its line while the pointer is on it, nothing elsewhere.
	check(m.out._get_tooltip(Vector2.ZERO) == "", "the log has no tooltip of its own")
	m.out.meta_hover_started.emit("card:1")
	check(m.out._get_tooltip(Vector2.ZERO) == TermDefs.TIPS.log_card_link, "a card link in the log says what it does")
	m.out.meta_hover_ended.emit("card:1")
	check(m.out._get_tooltip(Vector2.ZERO) == "", "and stops once the pointer leaves")

	# Your suspicions: each circle, kind and choice.
	var guess = preload("res://ui/daily_guess.gd").open(m, func(_ok): pass, func(): pass)
	await _frames(2)
	check(scan("your suspicions", guess, [""] + names) >= 5, "the suspicions window's buttons were read")
	# A long tooltip wraps rather than running across the screen; a short one keeps its size.
	for long in [true, false]:
		var label := Label.new()
		label.theme_type_variation = &"TooltipLabel"
		label.text = C.ROLES["psychologist"]["desc"] if long else "The day before."
		# As Godot shows it: the label in a popup that isn't open yet.
		var slip := PopupPanel.new()
		slip.visible = false
		slip.add_child(label)
		m.add_child(slip)
		check(not long or absf(label.custom_minimum_size.x - 480.0) < 1.0, "a long tooltip is as wide as the log's (%d)" % int(label.custom_minimum_size.x))
		check((label.autowrap_mode != TextServer.AUTOWRAP_OFF and label.custom_minimum_size.x <= 480.0 and label.custom_minimum_size.y > 40.0) == long, "a %s tooltip %s" % ["long" if long else "short", "wraps" if long else "stays on its line"])
		slip.free()
	print("Tooltips: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
