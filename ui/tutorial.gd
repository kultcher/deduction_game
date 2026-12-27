## The tutorial controller (docs/design/tutorial_beats.md §4): a list of steps in data, worked
## through in order. Each step may
##   coach      narrator text, shown in a panel when the step begins ("" for none); absent =
##              the step id's line in ui/tutorial_text.gd (COACH), where Michael edits them. A step with neither
##              keeps the last note up, so the window never goes away on its own (Michael, Dec 26)
##   highlight  label prefixes of buttons to outline
##   allow      command prefixes the player may run ("talk agnes", "wait"); absent = any
##   buttons    label prefixes of buttons left enabled; absent = follow `allow` only for
##              commands (every button stays enabled)
##   popup_buttons  label prefixes of buttons left enabled inside a picker popup
##   forbid     command prefixes refused even when nothing else is limited (["records"])
##   require_case  an npc id whose filed case a `nominate` command must cite (cannot be `raw`)
##   unlock_commands  `off_commands` prefixes re-enabled for this step (["search"])
##   unlock_buttons   `off_buttons` prefixes re-enabled for this step (["Search "])
##   board_gate Case Board / Workshop gate during this step: "read", "add_hollis_n1",
##              "open_drawer", "workshop_premise", "workshop_link", "workshop_badge",
##              "workshop_file", or "tab_statements"
##   panel_pos  "bottom" to place the un-dragged narrator panel at the bottom edge of the Case Board. In town it always sits at the
##              bottom right of the map, beside the profile (Michael, Dec 26), and moves only to clear a spotlight or the buttons
##              A step with HINTS in ui/tutorial_text.gd offers them on buttons once its note is read (day 3)
##   after_speech  true: the note waits until whoever is talking has finished, so it never gives away what they're about to say
##   dismiss    true: show a button ("End tutorial", or `dismiss_label`) that closes the panel
##              without ending the tutorial or clearing its checkpoint. Its title bar stays, with a button to bring it back
##   reason     the one-line tooltip on a greyed-out button, and the refusal for a command;
##              absent = the step id's line in ui/tutorial_text.gd (REASON)
##   grey       label prefixes of buttons greyed out (with `reason`), the rest left alone
##   until      when the step is done: {"ack": true} (the panel's Continue), or game state
##              to match: state, day, phase, loc, talk_with, nominee, cmd (a prefix of the last
##              command run), case_on (an id a filed case of yours names), votes (at least
##              this many votes finished in the current meeting), pending_request
##              (pending_request.kind, or "" for none), reading_closed (true once a reading
##              page closes), case_board (bool), case_board_view (string), workshop_staged
##              ("hollis_n1"), workshop_fraction (float), workshop_premise ({target, type}),
##              workshop_linked ("hollis_n1"). Absent = done as soon as it begins.
##   checkpoint true: a failure later returns here (the day 3 reset, tutorial_beats.md §1)
##   reset_when a failure that sends the case back to the checkpoint: hanged_other_than (ids;
##              anyone else hanged since the checkpoint), winner ("evil")
##   id         a name for the step, so goto() and the debug step list can jump to it
##   spotlight  a box the yellow-orange highlight draws around, to draw the eye: an element's
##              name (see target()), or {"rect": [x, y, w, h]} in fractions of the screen
##   on_start   the name of a function in ui/tutorial_steps.gd, run as the step begins: f(main)
##   on_end     the same, run as the step ends
## docs/tutorial_steps.md has the whole list, with examples; ui/tutorial_steps.gd holds the steps.
## The reset deals the case again with `restart` and replays the commands the player ran up
## to the checkpoint. The sim is deterministic from its seed, so the town comes back as it
## was (Bailiff's suggestion, Nov 30); the meeting is replayed unstreamed, which runs the same
## turns.
## Presentation only: it reads the game and refuses commands before they reach it, so a case
## with no tutorial plays exactly as before. The case's scripted beats are the sim's (Beadle).
extends Node

signal step_started(step: Dictionary)
signal finished
## The player pressed Skip tutorial (after `finished`). `history` says whether they'd begun.
signal skipped

const Text = preload("res://ui/tutorial_text.gd")

const UITheme = preload("res://ui/theme.gd")

## Buttons that move the story along or back out, never greyed out.
## "Wave them off" declines an approach, which would otherwise stand in a forced step's way.
const ALWAYS_BUTTONS := ["Continue", "Leave conversation", "Next trace", "Done", "Finish the count", "Back to town view", "Wave them off"]
## Commands that only look at things.
const ALWAYS_COMMANDS := ["help", "log", "board", "roles", "done", "bye", "leave", "decline"]
const SKIP_LABEL := Text.SKIP_LABEL
const DEFAULT_REASON := Text.DEFAULT_REASON

var m = null
var steps: Array = []
var index: int = -1
var last_cmd: String = ""
## Everything the player did that changes the case, in order: {"kind", "cmd"} for a command
## ("cmd", or "workshop" for a presentation) and {"kind", "args"} for what the screens change
## without one (a Workshop filing, a retraction, a hidden or deleted card, a profile guess, the
## daily guess's locked picks: Codex on #671). The screens report those through note().
var history: Array = []
var checkpoint: Dictionary = {}   # {"commands": n, "step": index, "day": day} once one is set
## Deals the tutorial case afresh (main's new-case path with the tutorial's seed and script).
var restart: Callable
var resets: int = 0
## Off for the whole tutorial, whatever the step (the ward, Clemency, searching): command and
## button-label prefixes. Empty unless the real step list sets them (ui/tutorial_steps.gd).
var off_commands: Array = []
var off_buttons: Array = []
var panel: PanelContainer
var panel_text: RichTextLabel
var panel_body: MarginContainer       # everything under the title bar
var panel_show: Button                # on the title bar while the window is hidden
var hint_box: VBoxContainer
var _drag_hint: Label
var _speech_frames: int = 0   # after_speech: the step begins before their words reach the screen, so the first frames count as speaking (Codex on #1515)
var _waiting: bool = false     # the last note is still up while someone finishes speaking (after_speech)
## What the window shows of a step with hints: -1 its note, -2 the list of hints, or the one open.
var hint_view: int = -1
var _frame: StyleBoxFlat
var _glow: Tween               # the frame lights up as a new note arrives
var panel_button: Button
var panel_back: Button                # from a hint to the list
var panel_skip: Button
var panel_prev: Button
var panel_next: Button
var panel_latest: Button
var panel_counter: Label
var skip_confirm: PopupPanel
var _layer: CanvasLayer
var coach_log: Array[Dictionary] = []
var view_index: int = -1
var _current_has_coach: bool = false
var _panel_dismissed: bool = false
var _panel_moved: bool = false
var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _spotlight_time: float = 0.0
## The buttons that lead to the tavern's gossip on the first evening, in the order they appear.
const EVENING_ROUTE = ["Examine the Square", "Visit the Square", "Travel to the Square", "Listen to the gossip"]
var _vp_connected: Viewport = null
var _board_bound = null
var overlay: Control          # the yellow-orange highlight round a spotlight
var navigator: Window         # the debug step list (F9 in a debug build)
## Where on_start / on_end functions live (tests swap it).
var hooks = preload("res://ui/tutorial_steps.gd").new()
const SPOTLIGHT_COLOR := Color(1.0, 0.68, 0.16, 1.0)
const SPOTLIGHT_GLOW := Color(1.0, 0.56, 0.08, 1.0)
const SPOTLIGHT_PULSE_HZ := 0.65
const PANEL_WIDTH := 560.0
const PANEL_TOP_Y := 64.0
const PANEL_MARGIN := 8.0
const PANEL_CLEAR := 14.0     # the gap it keeps from what a step points at, and from the buttons

func _init(steps_in: Array = []) -> void:
	name = "Tutorial"
	steps = steps_in.duplicate(true)

## Starts at the first step. The main scene calls this once the tutorial case is dealt.
func start(main) -> void:
	m = main
	coach_log.clear()
	view_index = -1
	_current_has_coach = false
	_panel_dismissed = false
	_panel_moved = false
	_dragging = false
	_spotlight_time = 0.0
	_build_panel()
	_bind_skip()
	_bind_board()
	if m != null and m.get_viewport() != null:
		var vp: Viewport = m.get_viewport()
		if _vp_connected != vp:
			if _vp_connected != null and is_instance_valid(_vp_connected) and _vp_connected.size_changed.is_connected(_on_viewport_resized):
				_vp_connected.size_changed.disconnect(_on_viewport_resized)
			_vp_connected = vp
			if not vp.size_changed.is_connected(_on_viewport_resized):
				vp.size_changed.connect(_on_viewport_resized)
	_watch(m.g)
	index = -1
	_advance()
	# The first step may already be done (no `until`, or its state holds): Codex P2 on #671.
	check()

## What the screens call after changing the case without a command, so a reset can replay it.
static func note(g, kind: String, args: Array) -> void:
	if g != null and g.has_meta("tutorial"):
		var t = g.get_meta("tutorial")
		if t != null and is_instance_valid(t) and t.active():
			t.history.append({"kind": kind, "args": args.duplicate(true)})
			t.call_deferred("_after_note")   # a filed case may end a step (until case_on)

func _after_note() -> void:
	if not active():
		return
	var before: int = index
	check()
	if index != before and m != null:
		m.refresh_actions()

func _watch(g) -> void:
	if g != null:
		g.set_meta("tutorial", self)

func active() -> bool:
	return index >= 0 and index < steps.size()

func current() -> Dictionary:
	return steps[index] if active() else {}

## "" if the command may run now, else the reason it may not.
func refuse(cmd: String) -> String:
	var step: Dictionary = current()
	var c: String = cmd.strip_edges().to_lower()
	for p in step.get("forbid", []):
		if c.begins_with(str(p).to_lower()):
			return reason(step)
	var req_case: String = str(step.get("require_case", ""))
	if req_case != "" and c.begins_with("nominate ") and m != null and m.g != null:
		var words: PackedStringArray = c.split(" ", false)
		var tail: String = words[-1] if words.size() > 2 else ""
		if tail == "raw":
			return reason(step)
		if not tail.trim_prefix("#").is_valid_int() and m.g.on_deck_case(req_case).is_empty():
			return reason(step)
	if c.get_slice(" ", 0) in ALWAYS_COMMANDS:
		return ""
	var unlocked_cmds: Array = step.get("unlock_commands", [])
	for p in off_commands:
		if c.begins_with(str(p).to_lower()) and not _matches_ci(c, unlocked_cmds):
			return Text.OFF_REASON
	if not step.has("allow"):
		return ""
	for p in step["allow"]:
		if c.begins_with(str(p).to_lower()):
			return ""
	return reason(step)

## The step's one line for what it doesn't allow: its own, else tutorial_text.gd's for its id.
func reason(step: Dictionary) -> String:
	if step.has("reason"):
		return str(step["reason"])
	return str(Text.REASON.get(str(step.get("id", "")), DEFAULT_REASON))

## The step's narrator text: its own, else tutorial_text.gd's for its id.
func coach_text(step: Dictionary) -> String:
	if step.has("coach"):
		return str(step["coach"])
	return str(Text.COACH.get(str(step.get("id", "")), ""))

## After a command has run: note it, and move on when the step's condition is met.
## Returns true if the command failed the tutorial and the case went back to the checkpoint:
## the caller drops what that command printed and shows the reset case instead.
func after_command(cmd: String, workshop: bool = false) -> bool:
	last_cmd = cmd.strip_edges().to_lower()
	history.append({"kind": "workshop" if workshop else "cmd", "cmd": cmd})
	if _failed():
		await reset_to_checkpoint()
		return true
	check()
	return false

## Back to the checkpoint: deal again, replay the commands that led to it, and pick the
## tutorial up at the checkpoint's step. Returns false if there's no checkpoint or no restart.
func reset_to_checkpoint() -> bool:
	if checkpoint.is_empty() or not restart.is_valid():
		return false
	var replay: Array = history.slice(0, int(checkpoint["commands"]))
	# The case being left may be partway through streaming a meeting, and a new case can't be
	# dealt over one. Its meeting is played out first (the case is thrown away anyway): Quill on
	# the Storyteller deal, Dec 6, where the checkpoint fell as a meeting opened.
	var old = m.g
	if old != null:
		while old.meeting_streaming():
			old.testimony_step()
	restart.call()
	var g = m.g
	if g == null or g == old:
		return false   # the deal was refused (a presentation still running): don't replay onto the old case
	var streamed: bool = g.stream_meeting
	g.stream_meeting = false
	for h in replay:
		var a: Array = h.get("args", [])
		match str(h["kind"]):
			"cmd":
				g.command(h["cmd"])
			"workshop":
				await g.workshop_command(h["cmd"], func(_p): pass)
			"file":
				preload("res://game/workshop_canvas.gd").file(g, a[0], a[1])
			"retract":
				g.workshop_retract(a[0], a[1])
			"hide":
				g.hide_card(a[0], a[1])
			"delete":
				g.delete_deduction(a[0])
			"guess":
				g.set_guess(a[0], a[1], a[2], a[3])
			"secret_guess":
				g.set_secret_guess(a[0], a[1], a[2])
			"meta":
				g.set_meta(a[0], a[1])
	g.stream_meeting = streamed
	_watch(g)
	history = replay
	resets += 1
	var cp_step: int = int(checkpoint["step"])
	var cp_id: String = str(steps[cp_step].get("id", "")) if cp_step >= 0 and cp_step < steps.size() else ""
	# The checkpoint's "<id>_reset" line, if tutorial_text.gd has one, says why it's begun again.
	var again: String = str(Text.COACH.get(cp_id + "_reset", ""))
	_go_to(cp_step, again)   # the case was dealt again: no step is being left
	# The checkpoint step may already be done, as it was the first time (Codex P2 on #671).
	check()
	if g.state == "talk" and g.talk_with != null and m.get("conversation_view") != null:
		m.conversation_show_map = false
		m.conversation_finished = false
		m.conversation_view.begin(g.talk_with.id, g.talk_with.name)
		m.conversation_view.set_location(g.loc)
		m.conversation_view.consume(g.last_events)
	if m.has_method("_refresh_all"):
		m._refresh_all()
	return true

func _failed() -> bool:
	if checkpoint.is_empty() or m == null or m.g == null:
		return false
	var f: Dictionary = current().get("reset_when", {})
	var w = m.g.w
	if f.has("winner") and w.game_over and str(w.winner) == str(f["winner"]):
		return true
	if f.has("hanged_other_than"):
		for n in w.npcs:
			if n.death_cause == "executed" and int(n.death_day) >= int(checkpoint["day"]) and not (n.id in f["hanged_other_than"]):
				return true
	return false

## Moves on through every step whose condition now holds.
func check() -> void:
	while active() and _done(current()):
		_advance()

func skip() -> void:
	index = steps.size()
	if m != null and m.g != null and m.g.has_meta("tutorial"):
		m.g.remove_meta("tutorial")
	_clear_extras()
	if panel != null:
		panel.hide()
	finished.emit()
	skipped.emit()
	decorate_case_board()
	if m != null:
		m.refresh_actions()

## Greys out what this step doesn't teach and outlines what it does. MainActions.refresh
## calls this after it builds the buttons.
func decorate(main) -> void:
	decorate_case_board()
	_reposition_panel.call_deferred()   # the buttons have changed, and they're laid out by then
	var step: Dictionary = current()
	if step.is_empty():
		return
	for parent in [main.actions, main.conversation_view.controls]:
		if parent == null:
			continue
		# Buttons one level down too, for any that sit in a row of their own (Codex on #1215).
		var btns: Array = []
		for child in parent.get_children():
			if child is Button:
				btns.append(child)
			elif child is Container:
				btns.append_array(child.get_children().filter(func(x): return x is Button))
		for b in btns:
			if b.is_queued_for_deletion():
				continue
			var held: String = button_block(b.text)
			if held != "":
				b.disabled = true
				b.tooltip_text = held
			if step.has("highlight") and _matches(b.text, step["highlight"]) and not b.disabled:
				b.add_theme_stylebox_override("normal", _highlight_style())
				b.set_meta("tutorial_highlight", true)

## Why this step greys an action button with this label, or "" if it's live. The map's shortcut
## asks too (ui/main.gd _sync_shortcut).
func button_block(label: String) -> String:
	var step: Dictionary = current()
	if step.is_empty():
		return ""
	if _matches(label, off_buttons) and not _matches(label, step.get("unlock_buttons", [])):
		return Text.OFF_REASON
	var explicitly_greyed: bool = step.has("grey") and _matches(label, step["grey"])
	var implicitly_greyed: bool = step.has("buttons") and not _matches(label, step["buttons"]) and not _matches(label, ALWAYS_BUTTONS)
	return reason(step) if explicitly_greyed or implicitly_greyed else ""

## Greys out submenu buttons inside a picker popup when the step names `popup_buttons`.
func decorate_popup(root: Node) -> void:
	var step: Dictionary = current()
	if step.is_empty() or not step.has("popup_buttons"):
		return
	var allowed: Array = step["popup_buttons"]
	for b in root.find_children("*", "Button", true, false):
		if b.text == "✕ Close" or _matches(b.text, ALWAYS_BUTTONS):
			continue
		if not _matches(b.text, allowed):
			b.disabled = true
			b.tooltip_text = reason(step)

func _matches(label: String, prefixes: Array) -> bool:
	for p in prefixes:
		if label.begins_with(str(p)):
			return true
	return false

func _matches_ci(label: String, prefixes: Array) -> bool:
	var low: String = label.to_lower()
	for p in prefixes:
		if low.begins_with(str(p).to_lower()):
			return true
	return false

func _done(step: Dictionary) -> bool:
	var u: Dictionary = step.get("until", {})
	if u.get("ack", false):
		return false   # only the panel's Continue ends it
	if m == null or m.g == null:
		return u.is_empty()
	var g = m.g
	if u.has("state") and str(g.state) != str(u["state"]):
		return false
	if u.has("day") and int(g.w.day) != int(u["day"]):
		return false
	if u.has("phase") and int(g.w.phase) != int(u["phase"]):
		return false
	if u.has("loc") and str(g.loc) != str(u["loc"]):
		return false
	if u.has("talk_with") and (g.talk_with == null or str(g.talk_with.id) != str(u["talk_with"])):
		return false
	if u.has("nominee"):
		var pending: Dictionary = g.w.meeting.get("pending", {})
		if str(pending.get("nominee", "")) != str(u["nominee"]):
			return false
	if u.has("cmd") and not last_cmd.begins_with(str(u["cmd"]).to_lower()):
		return false
	if u.has("case_on") and g.on_deck_case(str(u["case_on"])).is_empty():
		return false
	if u.has("votes") and g.w.meeting.get("results", []).size() < int(u["votes"]):
		return false
	if u.has("pending_request"):
		var want: String = str(u["pending_request"])
		if want == "":
			if not g.pending_request.is_empty():
				return false
		elif str(g.pending_request.get("kind", "")) != want:
			return false
	if u.has("case_board"):
		var cv = m.get("case_view")
		if cv == null or bool(cv.visible) != bool(u["case_board"]):
			return false
	if u.has("case_board_view"):
		var cv2 = m.get("case_view")
		if cv2 == null or not cv2.visible or cv2.state == null or str(cv2.state.view) != str(u["case_board_view"]):
			return false
	if u.has("workshop_staged") and str(u["workshop_staged"]) == "hollis_n1":
		var cv3 = m.get("case_view")
		if cv3 == null:
			return false
		var req: Array[int] = hollis_n1_cards(g)
		if req.is_empty():
			return false
		var staged_nums: Array = cv3.staged
		if cv3.workshop != null and cv3.workshop.editor != null:
			staged_nums = cv3.workshop.editor.board_numbers()
		for n in req:
			if not (n in staged_nums):
				return false
	if u.has("workshop_fraction"):
		var cv4 = m.get("case_view")
		if cv4 == null or cv4.workshop == null:
			return false
		if not cv4.workshop.fullscreen and float(cv4.workshop.fraction) < float(u["workshop_fraction"]):
			return false
	if u.has("workshop_premise"):
		var cv5 = m.get("case_view")
		if cv5 == null or cv5.workshop == null or cv5.workshop.editor == null:
			return false
		var wp: Dictionary = u["workshop_premise"]
		if find_premise_id(cv5.workshop.editor, str(wp.get("target", "")), str(wp.get("type", "")), false) == "":
			return false
	if u.has("workshop_linked") and str(u["workshop_linked"]) == "hollis_n1":
		var cv6 = m.get("case_view")
		if cv6 == null or cv6.workshop == null or cv6.workshop.editor == null:
			return false
		var ed = cv6.workshop.editor
		var pid: String = find_premise_id(ed, "hollis", "evil", false)
		var nids: Array[String] = hollis_n1_norm_ids(g)
		if pid == "" or nids.is_empty():
			return false
		var compiled: Array = ed.board.compile(pid).cards
		for nid in nids:
			if not (nid in compiled):
				return false
	return true

func _advance() -> void:
	if active():
		_hook(current().get("on_end", ""))
	_go_to(index + 1)

## Enters step i (or finishes, past the end). The step being left has already had its on_end.
func _go_to(i: int, coach_override: String = "") -> void:
	index = i
	last_cmd = ""
	_panel_dismissed = false
	hint_view = -1
	_speech_frames = 3 if active() and bool(current().get("after_speech", false)) else 0
	if not active():
		_dragging = false
		_current_has_coach = false
		_clear_extras()
		if panel != null:
			panel.hide()
		finished.emit()
		return
	var step: Dictionary = current()
	if step.get("checkpoint", false) and m != null and m.g != null:
		checkpoint = {"commands": history.size(), "step": index, "day": int(m.g.w.day)}
	var coach: String = coach_override if coach_override != "" else coach_text(step)
	_current_has_coach = coach != "" or not coach_log.is_empty()
	if coach != "":
		if coach_log.is_empty() or int(coach_log[-1]["step"]) != index or str(coach_log[-1]["text"]) != coach:
			coach_log.append({"step": index, "id": str(step.get("id", "")), "text": coach})
	view_index = coach_log.size() - 1
	_refresh_panel()
	if coach != "" and not _waiting:
		_light_up()
	decorate_case_board()
	_enter(step)
	step_started.emit(step)

func _acknowledge() -> void:
	if not active() or not at_latest():
		return
	if current().get("until", {}).get("ack", false):
		_advance()
		check()
		if m != null:
			m.refresh_actions()
	elif not hints().is_empty() and hint_view == -1:
		show_hint(-2)
	elif bool(current().get("dismiss", false)):
		_panel_dismissed = true
		_refresh_panel()

## This step's hints ({"ask", "say"}), or none.
func hints() -> Array:
	return Text.HINTS.get(str(current().get("id", "")), []) if active() else []

## Opens hint `i`; -2 lists them, -1 goes back to the note.
func show_hint(i: int) -> void:
	hint_view = i
	_refresh_panel()

func show_panel() -> void:
	_panel_dismissed = false
	_refresh_panel()

func after_reading_closed() -> void:
	if not active():
		return
	if current().get("until", {}).get("reading_closed", false):
		_advance()
		check()
		if m != null:
			m.refresh_actions()

func sync_visibility() -> void:
	_refresh_panel()
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_redraw()

func at_latest() -> bool:
	return coach_log.is_empty() or view_index >= coach_log.size() - 1

func nav_prev() -> void:
	if at_latest() and hint_view != -1:
		show_hint(-1)   # from the hints back to the note they came from
		return
	if view_index > 0:
		view_index -= 1
		_refresh_panel()

func nav_next() -> void:
	if view_index < coach_log.size() - 1:
		view_index += 1
		_refresh_panel()

func nav_latest() -> void:
	if not coach_log.is_empty() and view_index != coach_log.size() - 1:
		view_index = coach_log.size() - 1
		_refresh_panel()

func _refresh_panel() -> void:
	if panel == null:
		return
	if not active() or not _current_has_coach or coach_log.is_empty() or (m != null and (bool(m.get("pacing_open")) or m.has_node("GrimReveal"))):   # never over a cutscene or the reveal
		_dragging = false
		panel.hide()
		return
	view_index = clampi(view_index, 0, coach_log.size() - 1)
	var is_latest: bool = at_latest()
	panel.visible = true
	panel_body.visible = not _panel_dismissed
	panel_show.visible = _panel_dismissed
	_drag_hint.visible = not _panel_dismissed
	var listing: bool = is_latest and hint_view == -2
	var one: bool = is_latest and hint_view >= 0 and hint_view < hints().size()
	panel_text.visible = not listing
	_waiting = is_latest and view_index > 0 and bool(current().get("after_speech", false)) and (_speech_frames > 0 or _speaking())
	panel_text.text = str(hints()[hint_view].say) if one else str(coach_log[view_index - (1 if _waiting else 0)]["text"])
	hint_box.visible = listing
	for ch in hint_box.get_children():
		hint_box.remove_child(ch)
		ch.queue_free()
	if listing:
		for i in hints().size():
			var b := Button.new()
			b.text = hints()[i].ask
			b.pressed.connect(show_hint.bind(i))
			hint_box.add_child(b)
	for c in [panel_counter, panel_next, panel_latest]:
		c.visible = not listing and not one
	panel_prev.visible = not one
	if panel_counter != null:
		panel_counter.text = "%d / %d" % [view_index + 1, coach_log.size()]
	if panel_prev != null:
		panel_prev.disabled = view_index <= 0 and not listing
	if panel_next != null:
		panel_next.disabled = is_latest
	if panel_latest != null:
		panel_latest.disabled = is_latest
	var can_ack: bool = current().get("until", {}).get("ack", false)
	var can_dismiss: bool = bool(current().get("dismiss", false))
	var to_hints: bool = hint_view == -1 and not hints().is_empty()   # the note first, then what it leads to
	panel_button.visible = is_latest and not one and not _waiting and (can_ack or can_dismiss or to_hints)
	panel_button.text = str(current().get("dismiss_label", Text.END_TUTORIAL_LABEL)) if (can_dismiss and not can_ack and not to_hints) else Text.CONTINUE_LABEL
	panel_back.visible = one
	panel.reset_size()
	_reposition_panel()
	call_deferred("_reposition_panel")

## A new note: the frame glows for a moment, so the eye goes to it. With reduced motion it keeps a steady, fainter glow.
func _light_up() -> void:
	if _frame == null or panel == null or not panel.is_inside_tree():
		return
	if _glow != null:
		_glow.kill()
	if m != null and bool(m.get("reduced_motion")):
		_frame.shadow_color = Color(SPOTLIGHT_GLOW, 0.35)
		return
	_frame.shadow_color = Color(SPOTLIGHT_GLOW, 0.85)
	_glow = panel.create_tween()
	_glow.tween_property(_frame, "shadow_color", Color(SPOTLIGHT_GLOW, 0.3), 1.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

func _highlight_style() -> StyleBox:
	return UITheme.flat(UITheme.color("paper"), UITheme.color("border"), 3, 4, 8)

## The narrator: a movable panel in the cutscenes' voice (tutorial_beats.md §1). It never blocks
## the screen under it.
func _build_panel() -> void:
	if panel != null or m == null:
		return
	var layer := CanvasLayer.new()
	layer.name = "TutorialLayer"
	layer.layer = 31
	m.add_child(layer)
	_layer = layer
	panel = PanelContainer.new()
	panel.name = "TutorialPanel"
	if m.theme != null:
		panel.theme = m.theme
	# A gold frame and a gold title bar, so it stands out from everything round it (Michael, Dec 26: "a bit more punch").
	_frame = UITheme.flat(UITheme.color("popup"), UITheme.color("accent"), 3, 10, 0)
	_frame.shadow_color = Color(SPOTLIGHT_GLOW, 0.0)
	_frame.shadow_size = 18
	panel.add_theme_stylebox_override("panel", _frame)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	panel.grow_vertical = Control.GROW_DIRECTION_END
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.mouse_default_cursor_shape = Control.CURSOR_MOVE
	panel.gui_input.connect(_on_panel_gui_input)
	panel.tooltip_text = preload("res://ui/term_defs.gd").TIPS.note_drag
	layer.add_child(panel)
	_build_extras(layer)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	panel.add_child(col)
	var band := PanelContainer.new()
	var gold: StyleBoxFlat = UITheme.flat(UITheme.color("accent"), Color.TRANSPARENT, 0, 0, 0)
	gold.corner_radius_top_left = 7
	gold.corner_radius_top_right = 7
	gold.content_margin_left = 14
	gold.content_margin_right = 14
	gold.content_margin_top = 2
	gold.content_margin_bottom = 3
	band.add_theme_stylebox_override("panel", gold)
	band.mouse_filter = Control.MOUSE_FILTER_PASS
	band.mouse_default_cursor_shape = Control.CURSOR_MOVE
	col.add_child(band)
	var bar := HBoxContainer.new()
	bar.name = "TutorialDragBar"
	bar.mouse_filter = Control.MOUSE_FILTER_PASS
	bar.mouse_default_cursor_shape = Control.CURSOR_MOVE
	band.add_child(bar)
	var pad := MarginContainer.new()
	pad.mouse_filter = Control.MOUSE_FILTER_PASS
	for side in ["left", "right"]:
		pad.add_theme_constant_override("margin_" + side, 14)
	pad.add_theme_constant_override("margin_top", 8)
	pad.add_theme_constant_override("margin_bottom", 10)
	col.add_child(pad)
	panel_body = pad
	col = VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_theme_constant_override("separation", 8)
	pad.add_child(col)
	var tag := Label.new()
	tag.name = "TutorialTitle"
	tag.text = "Tutorial"
	tag.add_theme_font_override("font", UITheme.headline_font())
	tag.add_theme_font_size_override("font_size", 26)
	tag.add_theme_color_override("font_color", UITheme.color("red"))
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(tag)
	var bar_spacer := Control.new()
	bar_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(bar_spacer)
	var hint := Label.new()
	hint.text = "Drag to move"
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", UITheme.color("ink_soft"))
	hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(hint)
	_drag_hint = hint
	panel_show = Button.new()
	panel_show.name = "TutorialShow"
	panel_show.text = Text.SHOW_LABEL
	panel_show.pressed.connect(show_panel)
	bar.add_child(panel_show)
	panel_text = RichTextLabel.new()
	panel_text.name = "TutorialText"
	panel_text.bbcode_enabled = false
	panel_text.fit_content = true
	panel_text.scroll_active = false
	panel_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_text.custom_minimum_size.x = PANEL_WIDTH - 34.0
	panel_text.add_theme_font_override("normal_font", UITheme.serif())
	panel_text.add_theme_font_size_override("normal_font_size", 18)
	panel_text.mouse_filter = Control.MOUSE_FILTER_PASS
	panel_text.mouse_default_cursor_shape = Control.CURSOR_MOVE
	col.add_child(panel_text)
	hint_box = VBoxContainer.new()
	hint_box.name = "TutorialHints"
	hint_box.add_theme_constant_override("separation", 6)
	hint_box.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_child(hint_box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	col.add_child(row)
	panel_prev = Button.new()
	panel_prev.name = "TutorialPrev"
	panel_prev.text = "◀"
	panel_prev.tooltip_text = "Previous note"
	panel_prev.pressed.connect(nav_prev)
	row.add_child(panel_prev)
	panel_counter = Label.new()
	panel_counter.name = "TutorialCounter"
	panel_counter.add_theme_color_override("font_color", UITheme.color("muted"))
	panel_counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(panel_counter)
	panel_next = Button.new()
	panel_next.name = "TutorialNext"
	panel_next.text = "▶"
	panel_next.tooltip_text = "Next note"
	panel_next.pressed.connect(nav_next)
	row.add_child(panel_next)
	panel_latest = Button.new()
	panel_latest.name = "TutorialLatest"
	panel_latest.text = "▶▶"
	panel_latest.tooltip_text = "Jump to current note"
	panel_latest.pressed.connect(nav_latest)
	row.add_child(panel_latest)
	var row_spacer := Control.new()
	row_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(row_spacer)
	panel_button = Button.new()
	panel_button.name = "TutorialContinue"
	panel_button.text = Text.CONTINUE_LABEL
	panel_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	panel_button.pressed.connect(_acknowledge)
	row.add_child(panel_button)
	panel_back = Button.new()
	panel_back.name = "TutorialBack"
	panel_back.text = Text.BACK_LABEL
	panel_back.pressed.connect(show_hint.bind(-2))
	row.add_child(panel_back)
	_reposition_panel()
	panel.hide()

func _on_panel_gui_input(ev: InputEvent) -> void:
	if panel == null:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			_dragging = true
			_drag_offset = panel.position - ev.global_position
			panel.accept_event()
		elif _dragging:
			_dragging = false
			panel.accept_event()
	elif ev is InputEventMouseMotion and _dragging:
		move_panel(ev.global_position + _drag_offset)
		panel.accept_event()

func move_panel(pos: Vector2) -> void:
	_panel_moved = true
	if panel != null:
		panel.position = _clamped_panel_pos(pos)

func _clamped_panel_pos(pos: Vector2) -> Vector2:
	if panel == null:
		return pos
	var vp: Vector2 = panel.get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return pos
	var sz := Vector2(maxf(panel.size.x, PANEL_WIDTH), maxf(panel.size.y, 40.0))
	var max_x := maxf(PANEL_MARGIN, vp.x - sz.x - PANEL_MARGIN)
	var max_y := maxf(PANEL_MARGIN, vp.y - sz.y - PANEL_MARGIN)
	return Vector2(clampf(pos.x, PANEL_MARGIN, max_x), clampf(pos.y, PANEL_MARGIN, max_y))

func _reposition_panel() -> void:
	if panel == null or not is_instance_valid(panel):
		return
	if _panel_moved:
		panel.position = _clamped_panel_pos(panel.position)
		return
	var vp: Vector2 = panel.get_viewport_rect().size
	if vp.y <= 0.0:
		return
	var sz := Vector2(maxf(panel.size.x, PANEL_WIDTH), maxf(panel.size.y, 40.0))
	var home: Vector2 = _town_corner(sz)
	if home == Vector2.INF:
		panel.position = _clamped_panel_pos(_board_place(sz, vp))
		return
	# In its corner; clear of what this step points at and of the buttons, by sliding down over the log, or up. The whole map lit up isn't
	# something to clear: he placed it over the map's corner.
	var taken: Array = spotlight_rects().filter(func(r): return r.has_area() and r.size.y < vp.y * 0.5).map(func(r): return r.grow(-6.0)) + _live_buttons()
	var tries: Array = [home]
	for r in taken:
		tries.append(Vector2(home.x, r.end.y + PANEL_CLEAR))
		tries.append(Vector2(home.x, r.position.y - sz.y - PANEL_CLEAR))
	tries = tries.filter(func(p): return Rect2(PANEL_MARGIN, PANEL_MARGIN, vp.x - PANEL_MARGIN * 2.0, vp.y - PANEL_MARGIN * 2.0).encloses(Rect2(p, sz)) \
		and not taken.any(func(r): return r.intersects(Rect2(p, sz))))
	tries.sort_custom(func(p, q): return absf(p.y - home.y) < absf(q.y - home.y))
	panel.position = _clamped_panel_pos(tries[0] if not tries.is_empty() else home)

## Where the window lives in town: the bottom right of the map, beside the profile (Michael, Dec 26, from his picture). INF on the Case Board.
func _town_corner(sz: Vector2) -> Vector2:
	if m == null or m.get("profile") == null or m.get("map_stage") == null or not m.profile.is_visible_in_tree():
		return Vector2.INF
	if m.get("case_view") != null and m.case_view.is_visible_in_tree():
		return Vector2.INF
	return Vector2(m.profile.get_global_rect().position.x, m.map_stage.get_global_rect().end.y) - sz - Vector2(4, 4)

## The Case Board: near the top, or at the bottom when the step asks or what it points at is up there.
func _board_place(sz: Vector2, vp: Vector2) -> Vector2:
	var top := Vector2((vp.x - sz.x) * 0.5, PANEL_TOP_Y)
	var sp: Rect2 = spotlight_rect()
	if str(current().get("panel_pos", "")) == "bottom" or (sp.has_area() and Rect2(top, sz).intersects(sp.grow(16.0))):
		return Vector2(top.x, vp.y - sz.y - 72.0)
	return top

## The buttons the player may need while the window is up: a talk's and a meeting's stand in the middle of the screen.
func _live_buttons() -> Array:
	var out: Array = []
	for parent in [m.get("actions"), m.conversation_view.controls if m.get("conversation_view") != null else null, m.get("travel_row")]:
		if parent == null or not parent.is_visible_in_tree():
			continue
		for b in parent.find_children("*", "Button", true, false):
			if b.is_visible_in_tree() and not b.is_queued_for_deletion():
				out.append(b.get_global_rect())
	return out

func _on_viewport_resized() -> void:
	_reposition_panel()

func _bind_skip() -> void:
	if m == null:
		return
	if m.get("tutorial_skip_button") != null:
		panel_skip = m.tutorial_skip_button
	if panel_skip != null:
		panel_skip.text = SKIP_LABEL
		if not panel_skip.pressed.is_connected(_request_skip):
			panel_skip.pressed.connect(_request_skip)
		panel_skip.show()

func _unbind_skip() -> void:
	if panel_skip != null and is_instance_valid(panel_skip):
		if panel_skip.pressed.is_connected(_request_skip):
			panel_skip.pressed.disconnect(_request_skip)
		var owner = m.get("tutorial") if m != null else null
		if owner == self or owner == null:
			panel_skip.hide()

func _request_skip() -> void:
	if not active() or m == null:
		return
	if skip_confirm != null and is_instance_valid(skip_confirm) and skip_confirm.visible:
		return
	var popup := PopupPanel.new()
	popup.name = "TutorialSkipConfirm"
	if m.theme != null:
		popup.theme = m.theme
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size.x = 380
	popup.add_child(box)
	var text := Label.new()
	text.text = Text.SKIP_CONFIRM_TEXT
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = 380
	text.add_theme_font_size_override("font_size", 20)
	box.add_child(text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var cancel := Button.new()
	cancel.name = "Cancel"
	cancel.text = Text.SKIP_CANCEL_LABEL
	cancel.add_theme_font_size_override("font_size", 18)
	row.add_child(cancel)
	var ok := Button.new()
	ok.name = "Ok"
	ok.text = Text.SKIP_OK_LABEL
	ok.add_theme_font_size_override("font_size", 18)
	row.add_child(ok)
	m.add_child(popup)
	cancel.pressed.connect(func(): popup.hide())
	ok.pressed.connect(func():
		popup.hide()
		skip())
	popup.popup_hide.connect(func():
		if skip_confirm == popup:
			skip_confirm = null
		popup.queue_free(), CONNECT_ONE_SHOT)
	skip_confirm = popup
	popup.popup_centered()
	cancel.grab_focus()


# ---------------------------------------------------------------- authoring helpers

## Jumps to the step with this id (the debug step list uses it). False if there's none.
func goto(id: String) -> bool:
	var i: int = find_step(id)
	if i < 0:
		return false
	# The step being left ends; the destination is entered directly (Codex on #693).
	if active():
		_hook(current().get("on_end", ""))
	_go_to(i)
	check()
	if m != null:
		m.refresh_actions()
	return true

## The index of the step with this id, or -1.
func find_step(id: String) -> int:
	for i in range(steps.size()):
		if str(steps[i].get("id", "")) == id:
			return i
	return -1

## A screen element by name, for spotlight. The names below are the main screen's parts;
## "button:<label start>" finds a button by its text; anything else is looked up as a node
## name under the main scene. null if it isn't there or isn't showing.
func target(name: String) -> Control:
	if m == null:
		return null
	var c = null
	match name:
		"map": c = m.map_stage
		"actions": c = m.actions
		"log": c = m.out
		"cast": c = m.cast_list
		"profile": c = m.profile
		"day": c = m.day_panel
		"conversation": c = m.conversation_view
		"meeting": c = m.meeting_view
		"case_board": c = m.case_view
		_:
			if name.begins_with("button:"):
				c = _find_button(m, name.substr(7))
			else:
				c = m.find_child(name, true, false)
	return c if c is Control and c.is_visible_in_tree() else null

func _find_button(node: Node, label: String):
	for ch in node.get_children():
		if ch is Button and ch.is_visible_in_tree() and ch.text.begins_with(label):
			return ch
		var found = _find_button(ch, label)
		if found != null:
			return found
	return null

## All active spotlight boxes on screen now (empty if none or hidden).
func spotlight_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var sp = current().get("spotlight", null)
	if overlay == null or sp == null or (m != null and bool(m.get("pacing_open"))):
		return out
	if sp is Dictionary and sp.has("rect"):
		var f: Array = sp["rect"]
		var screen: Vector2 = overlay.get_viewport_rect().size
		out.append(Rect2(float(f[0]) * screen.x, float(f[1]) * screen.y, float(f[2]) * screen.x, float(f[3]) * screen.y))
		return out
	var key: String = str(sp)
	if key == "case_board_tabs":
		var cv = m.get("case_view") if m != null else null
		if cv != null and cv.is_visible_in_tree():
			var merged := Rect2()
			for b in cv.view_tabs:
				if b is Control and b.is_visible_in_tree():
					var gr: Rect2 = b.get_global_rect()
					merged = gr if not merged.has_area() else merged.merge(gr)
			if merged.has_area():
				out.append(merged.grow(6))
		return out
	if key.begins_with("case_board_tab:"):
		var want_view: String = key.substr(15)
		var cv2 = m.get("case_view") if m != null else null
		if cv2 != null and cv2.is_visible_in_tree():
			for b in cv2.view_tabs:
				if b is Control and b.is_visible_in_tree() and str(b.get_meta("view", "")) == want_view:
					out.append(b.get_global_rect().grow(6))
		return out
	# The evening's trip to the tavern, whichever way is showing (playtest 58715: the playtester
	# clicked the Tavern and the greyed "Visit the Square", and only the map's "Travel to the
	# Square" moved on). Every visible step of the way is ringed and live.
	if key == "evening_route":
		for label in EVENING_ROUTE:
			var b: Control = target("button:" + label)
			if b != null:
				out.append(b.get_global_rect().grow(6))
		return out
	if key == "board_cards:hollis_n1":
		var cv3 = m.get("case_view") if m != null else null
		if cv3 != null and cv3.is_visible_in_tree() and cv3.board != null and cv3.board.is_visible_in_tree() and m.g != null:
			var ids: Array[int] = hollis_n1_cards(m.g)
			var merged := Rect2()
			for it in cv3.board._items:
				if int(it.get("n", 0)) in ids:
					var ir: Rect2 = it.rect
					merged = ir if not merged.has_area() else merged.merge(ir)
			if merged.has_area():
				var vr: Rect2 = cv3.board._visible_rect()
				var clipped: Rect2 = merged.intersection(vr)
				if clipped.has_area():
					var g_rect: Rect2 = _clipped_global(cv3.board, clipped, 10.0)
					if g_rect.has_area():
						out.append(g_rect)
		return out
	if key == "workshop_pullout":
		var cv4 = m.get("case_view") if m != null else null
		if cv4 != null and cv4.is_visible_in_tree() and cv4.workshop != null and cv4.workshop.is_visible_in_tree():
			var ws = cv4.workshop
			var wr: Rect2 = ws.handle.get_global_rect()
			if ws.is_collapsed() and ws.sheet != null:
				wr = wr.merge(ws.sheet.get_global_rect())
			if wr.has_area():
				out.append(wr.grow(4))
		return out
	if key == "workshop_premise":
		var cv5 = m.get("case_view") if m != null else null
		if cv5 != null and cv5.is_visible_in_tree() and cv5.workshop != null and not cv5.workshop.is_collapsed() and cv5.workshop.editor != null:
			var ed = cv5.workshop.editor
			if ed.canvas != null and ed.canvas.is_visible_in_tree() and ed.board != null:
				var pid: String = find_premise_id(ed, "hollis", "evil", true)
				if pid != "" and ed.board.nodes.has(pid):
					var local_r: Rect2 = ed.canvas._screen(ed.canvas.world_rect(pid))
					var gr: Rect2 = _clipped_global(ed.canvas, local_r, 6.0)
					if gr.has_area():
						out.append(gr)
		return out
	if key == "workshop_evidence:hollis_n1":
		var cv6 = m.get("case_view") if m != null else null
		if cv6 != null and cv6.is_visible_in_tree() and cv6.workshop != null and not cv6.workshop.is_collapsed() and cv6.workshop.editor != null and m.g != null:
			var ed2 = cv6.workshop.editor
			if ed2.canvas != null and ed2.canvas.is_visible_in_tree() and ed2.board != null:
				for nid in unlinked_hollis_n1_nodes(ed2):
					if ed2.board.nodes.has(nid):
						var local_r2: Rect2 = ed2.canvas._screen(ed2.canvas.world_rect(nid))
						var gr2: Rect2 = _clipped_global(ed2.canvas, local_r2, 6.0)
						if gr2.has_area():
							out.append(gr2)
		return out
	if key == "workshop_file_button":
		var cv7 = m.get("case_view") if m != null else null
		if cv7 != null and cv7.is_visible_in_tree() and cv7.workshop != null and not cv7.workshop.is_collapsed() and cv7.workshop.editor != null:
			var ed7 = cv7.workshop.editor
			var hollis: String = find_premise_id(ed7, "hollis", "evil", false)
			if hollis != "" and ed7.canvas.is_visible_in_tree():
				var file_r: Rect2 = ed7.canvas.file_rect(ed7.canvas._screen(ed7.canvas.world_rect(hollis)))
				var gr7: Rect2 = _clipped_global(ed7.canvas, file_r, 6.0)
				if gr7.has_area():
					out.append(gr7)
		return out
	var c: Control = target(key)
	if c != null:
		out.append(c.get_global_rect().grow(6))
	return out

func _clipped_global(ctrl: Control, local_rect: Rect2, grow_px: float = 6.0) -> Rect2:
	if ctrl == null or not ctrl.is_visible_in_tree():
		return Rect2()
	var g_ctrl: Rect2 = ctrl.get_global_rect()
	var clipped: Rect2 = Rect2(g_ctrl.position + local_rect.position, local_rect.size).intersection(g_ctrl)
	return clipped.grow(grow_px) if clipped.has_area() else Rect2()

## The spotlight's box on screen now (union when multiple), or an empty Rect2.
func spotlight_rect() -> Rect2:
	var rs: Array[Rect2] = spotlight_rects()
	if rs.is_empty():
		return Rect2()
	var merged: Rect2 = rs[0]
	for i in range(1, rs.size()):
		merged = merged.merge(rs[i])
	return merged

func _enter(step: Dictionary) -> void:
	if overlay != null:
		overlay.queue_redraw()
	if navigator != null and navigator.visible:
		_fill_navigator()
	_hook(step.get("on_start", ""))

func _hook(fn) -> void:
	var name := str(fn)
	if name == "" or m == null:
		return
	if hooks != null and hooks.has_method(name):
		hooks.call(name, m)
	else:
		push_warning("Tutorial: no function '%s' in ui/tutorial_steps.gd" % name)

func _speaking() -> bool:
	var cv = m.get("conversation_view") if m != null else null
	return cv != null and cv.is_visible_in_tree() and cv.speech != null and cv.speech.visible_characters >= 0 and cv.speech.visible_characters < cv.reveal_total

func _process(delta: float) -> void:
	_speech_frames = maxi(0, _speech_frames - 1)
	if _waiting and _speech_frames == 0 and not _speaking():
		_refresh_panel()
		_light_up()
	if overlay != null and active() and current().has("spotlight"):
		var reduced: bool = m != null and bool(m.get("reduced_motion"))
		if not reduced:
			_spotlight_time += delta
		overlay.queue_redraw()

func _spotlight_pulse() -> float:
	if m != null and bool(m.get("reduced_motion")):
		return 0.65
	return 0.5 + 0.5 * sin(_spotlight_time * TAU * SPOTLIGHT_PULSE_HZ)

## A softly animated yellow-orange box round each spotlight target. It doesn't block clicks.
func _draw_overlay() -> void:
	var rs: Array[Rect2] = spotlight_rects()
	if rs.is_empty():
		return
	var reduced: bool = m != null and bool(m.get("reduced_motion"))
	var pulse: float = _spotlight_pulse()
	var pad: float = 0.0 if reduced else lerpf(0.0, 2.5, pulse)
	for r in rs:
		if not r.has_area():
			continue
		overlay.draw_rect(r.grow(pad + 3.0), Color(SPOTLIGHT_GLOW.r, SPOTLIGHT_GLOW.g, SPOTLIGHT_GLOW.b, lerpf(0.16, 0.34, pulse)), false, 6.0, true)
		overlay.draw_rect(r.grow(pad + 1.0), Color(SPOTLIGHT_COLOR.r, SPOTLIGHT_COLOR.g, SPOTLIGHT_COLOR.b, lerpf(0.35, 0.62, pulse)), false, 3.5, true)
		overlay.draw_rect(r.grow(pad), Color(SPOTLIGHT_COLOR.r, SPOTLIGHT_COLOR.g, SPOTLIGHT_COLOR.b, lerpf(0.78, 1.0, pulse)), false, 2.5, true)

## Debug only: a list of the steps; pressing one jumps there (F9 in a debug build).
func toggle_navigator() -> void:
	if navigator == null:
		navigator = Window.new()
		navigator.name = "TutorialSteps"
		navigator.title = "Tutorial steps (debug)"
		navigator.visible = false   # a new Window starts shown
		navigator.size = Vector2i(320, 520)
		navigator.close_requested.connect(func(): navigator.hide())
		var scroll := ScrollContainer.new()
		scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		navigator.add_child(scroll)
		var list := VBoxContainer.new()
		list.name = "List"
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(list)
		m.add_child(navigator)
	if navigator.visible:
		navigator.hide()
		return
	_fill_navigator()
	navigator.popup_centered()

func _fill_navigator() -> void:
	var list: VBoxContainer = navigator.find_child("List", true, false)
	for ch in list.get_children():
		ch.queue_free()
	for i in range(steps.size()):
		var id: String = str(steps[i].get("id", ""))
		var b := Button.new()
		b.text = ("▶ " if i == index else "   ") + ("%d. %s" % [i + 1, id if id != "" else "(no id)"])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = id == ""
		b.pressed.connect(func(): goto(id))
		list.add_child(b)

func _unhandled_key_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and ev.keycode == KEY_F9 and active() and m != null \
			and not preload("res://ui/game_settings.gd").release_ui():
		toggle_navigator()

func _clear_extras() -> void:
	_dragging = false
	_unbind_skip()
	_unbind_board()
	if skip_confirm != null and is_instance_valid(skip_confirm):
		var popup := skip_confirm
		skip_confirm = null
		popup.hide()
		if is_instance_valid(popup) and not popup.is_queued_for_deletion():
			popup.queue_free()
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_redraw()
	if navigator != null and is_instance_valid(navigator):
		navigator.hide()

func _exit_tree() -> void:
	_unbind_skip()
	_unbind_board()
	if _vp_connected != null and is_instance_valid(_vp_connected) and _vp_connected.size_changed.is_connected(_on_viewport_resized):
		_vp_connected.size_changed.disconnect(_on_viewport_resized)
	_vp_connected = null
	if skip_confirm != null and is_instance_valid(skip_confirm):
		skip_confirm.queue_free()
		skip_confirm = null
	if _layer != null and is_instance_valid(_layer):
		_layer.queue_free()
		_layer = null
	if navigator != null and is_instance_valid(navigator):
		navigator.queue_free()
		navigator = null


# ---------------------------------------------------------------- case board & workshop

func _bind_board() -> void:
	var cv = m.get("case_view") if m != null else null
	if _board_bound == cv:
		return
	_unbind_board()
	if cv == null:
		return
	_board_bound = cv
	if not cv.visibility_changed.is_connected(_on_board_signal):
		cv.visibility_changed.connect(_on_board_signal)
	if cv.state != null and not cv.state.changed.is_connected(_on_board_signal):
		cv.state.changed.connect(_on_board_signal)
	if cv.workshop != null and not cv.workshop.changed.is_connected(_on_board_signal):
		cv.workshop.changed.connect(_on_board_signal)

func _unbind_board() -> void:
	if _board_bound != null and is_instance_valid(_board_bound):
		if _board_bound.visibility_changed.is_connected(_on_board_signal):
			_board_bound.visibility_changed.disconnect(_on_board_signal)
		if _board_bound.state != null and _board_bound.state.changed.is_connected(_on_board_signal):
			_board_bound.state.changed.disconnect(_on_board_signal)
		if _board_bound.workshop != null and _board_bound.workshop.changed.is_connected(_on_board_signal):
			_board_bound.workshop.changed.disconnect(_on_board_signal)
	_board_bound = null

func _on_board_signal() -> void:
	if not active():
		return
	var before: int = index
	check()
	decorate_case_board()
	if index != before and m != null:
		m.refresh_actions()
		_refresh_panel()
	_reposition_panel.call_deferred()   # onto the board, or back to its corner in town
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_redraw()

func board_gate() -> String:
	return str(current().get("board_gate", "")) if active() else ""

func allow_workshop_card(num: int) -> String:
	var gate: String = board_gate()
	if gate == "" or m == null or m.g == null:
		return ""
	if gate == "add_hollis_n1" and num in hollis_n1_cards(m.g):
		return ""
	return reason(current())

func _set_gate_btn(b: Button, disabled: bool, lock: bool, tip: String) -> void:
	if not b.has_meta("_orig_tip"):
		b.set_meta("_orig_tip", b.tooltip_text)
	b.disabled = disabled
	b.tooltip_text = tip if lock else str(b.get_meta("_orig_tip", ""))

func decorate_case_board() -> void:
	var cv = m.get("case_view") if m != null else null
	if cv == null or not is_instance_valid(cv):
		return
	var gate: String = board_gate()
	var tip: String = reason(current()) if gate != "" else ""
	if cv.back_button != null:
		_set_gate_btn(cv.back_button, gate != "", gate != "", tip)
	for b in cv.view_tabs:
		if not (b is Button):
			continue
		var allow_tab: bool = gate == "" or (gate == "tab_statements" and str(b.get_meta("view", "")) == "statements")
		_set_gate_btn(b, not allow_tab, not allow_tab, tip)
	if cv.dock != null:
		for ch in cv.dock.get_children():
			if ch is Button:
				_set_gate_btn(ch, gate != "", gate != "", tip)
	if cv.workshop != null and cv.workshop.editor != null:
		var ed = cv.workshop.editor
		if ed.top_row != null:
			var lock_tools: bool = gate.begins_with("workshop_")
			for ch in ed.top_row.get_children() + ed.bottom_row.get_children():
				if not (ch is Button) or ch == ed.debug_menu:
					continue
				if ch.text in ["All cards", "Fit case", "Fullscreen", "Exit fullscreen"]:
					_set_gate_btn(ch, false, false, tip)
				elif ch == ed.undo_button:
					_set_gate_btn(ch, lock_tools or ed._undo.is_empty(), lock_tools, tip)
				else:
					_set_gate_btn(ch, lock_tools, lock_tools, tip)
		ed.file_lock = tip if gate != "" and gate != "workshop_file" else ""
		ed.canvas.queue_redraw()

## Board numbers for the player's Night 1 Market lookout on Howell and Howell's Night 1 alibi.
func hollis_n1_cards(g) -> Array[int]:
	var out: Array[int] = []
	if g == null:
		return out
	for c in g.board:
		if c.get("deleted", false) or int(c.get("day", -1)) != 1 or int(c.get("phase", -1)) != 3:
			continue
		var subj: Array = Array(c.get("subject", []))
		if not ("hollis" in subj):
			continue
		var kind: String = str(c.get("kind", ""))
		var src: String = str(c.get("source", ""))
		if (kind == "sighting" and src == "player") or (kind == "alibi" and src == "hollis"):
			out.append(int(c.n))
	return out

func hollis_n1_norm_ids(g) -> Array[String]:
	var out: Array[String] = []
	if g == null:
		return out
	var Live = preload("res://game/workshop_canvas.gd")
	for num in hollis_n1_cards(g):
		if num >= 1 and num <= g.board.size():
			out.append(str(Live.Evidence.normalize_card(g.board[num - 1]).id))
	return out

func find_premise_id(editor, target_id: String = "hollis", prem_type: String = "evil", fallback_any: bool = false) -> String:
	if editor == null or editor.board == null:
		return ""
	for id in editor.board.nodes:
		var node: Dictionary = editor.board.nodes[id]
		if node.get("kind", "") != "premise" or node.get("draft", false):
			continue
		var conc: Dictionary = node.get("conclusion", {})
		if (target_id == "" or str(conc.get("target", "")) == target_id) and (prem_type == "" or str(conc.get("type", "")) == prem_type):
			return str(id)
	if not fallback_any:
		return ""
	if editor.board.nodes.has(editor.board.selected) and editor.board.nodes[editor.board.selected].get("kind", "") == "premise":
		return str(editor.board.selected)
	for id in editor.board.nodes:
		if editor.board.nodes[id].get("kind", "") == "premise":
			return str(id)
	return ""

func unlinked_hollis_n1_nodes(editor) -> Array[String]:
	var out: Array[String] = []
	if editor == null or editor.board == null or m == null or m.g == null:
		return out
	var pid: String = find_premise_id(editor, "hollis", "evil", false)
	var linked: Array = editor.board.compile(pid).cards if pid != "" else []
	for nid in hollis_n1_norm_ids(m.g):
		var node_id: String = "e:" + nid
		if editor.board.nodes.has(node_id) and not (nid in linked):
			out.append(node_id)
	return out

func _build_extras(layer: CanvasLayer) -> void:
	overlay = Control.new()
	overlay.name = "TutorialSpotlight"
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.draw.connect(_draw_overlay)
	layer.add_child(overlay)
	layer.move_child(overlay, 0)   # under the narrator panel
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
