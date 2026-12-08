## The tutorial controller (docs/design/tutorial_beats.md §4): a list of steps in data, worked
## through in order. Each step may
##   coach      narrator text, shown in a panel when the step begins ("" for none); absent =
##              the step id's line in ui/tutorial_text.gd (COACH), where Michael edits them
##   highlight  label prefixes of buttons to outline
##   allow      command prefixes the player may run ("talk agnes", "wait"); absent = any
##   buttons    label prefixes of buttons left enabled; absent = follow `allow` only for
##              commands (every button stays enabled)
##   popup_buttons  label prefixes of buttons left enabled inside a picker popup
##   forbid     command prefixes refused even when nothing else is limited (["records"])
##   reason     the one-line tooltip on a greyed-out button, and the refusal for a command;
##              absent = the step id's line in ui/tutorial_text.gd (REASON)
##   grey       label prefixes of buttons greyed out (with `reason`), the rest left alone
##   until      when the step is done: {"ack": true} (the panel's Continue), or game state
##              to match: state, day, phase, loc, talk_with, cmd (a prefix of the last
##              command run), case_on (an id a filed case of yours names), pending_request
##              (pending_request.kind, or "" for none). Absent = done as soon as it begins.
##   checkpoint true: a failure later returns here (the day 3 reset, tutorial_beats.md §1)
##   reset_when a failure that sends the case back to the checkpoint: hanged_other_than (ids;
##              anyone else hanged since the checkpoint), winner ("evil")
##   id         a name for the step, so goto() and the debug step list can jump to it
##   spotlight  a box the screen is dimmed around, to draw the eye: an element's name (see
##              target()), or {"rect": [x, y, w, h]} in fractions of the screen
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
var panel_button: Button
var panel_skip: Button
var overlay: Control          # the dimmed screen round a spotlight
var navigator: Window         # the debug step list (F9 in a debug build)
## Where on_start / on_end functions live (tests swap it).
var hooks = preload("res://ui/tutorial_steps.gd").new()
## How dark the screen is round a spotlight.
const SPOTLIGHT_DIM := Color(0, 0, 0, 0.6)

func _init(steps_in: Array = []) -> void:
	name = "Tutorial"
	steps = steps_in.duplicate(true)

## Starts at the first step. The main scene calls this once the tutorial case is dealt.
func start(main) -> void:
	m = main
	_build_panel()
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
	if c.get_slice(" ", 0) in ALWAYS_COMMANDS:
		return ""
	for p in off_commands:
		if c.begins_with(str(p).to_lower()):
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
	_go_to(int(checkpoint["step"]))   # the case was dealt again: no step is being left
	# The checkpoint's "<id>_reset" line, if tutorial_text.gd has one, says why it's begun again.
	var again: String = str(Text.COACH.get(str(current().get("id", "")) + "_reset", ""))
	if again != "" and panel != null:
		panel.visible = true
		panel_text.text = again
	# The checkpoint step may already be done, as it was the first time (Codex P2 on #671).
	check()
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
	if m != null:
		m.refresh_actions()

## Greys out what this step doesn't teach and outlines what it does. MainActions.refresh
## calls this after it builds the buttons.
func decorate(main) -> void:
	var step: Dictionary = current()
	if step.is_empty():
		return
	for parent in [main.actions, main.conversation_view.controls]:
		if parent == null:
			continue
		for b in parent.get_children():
			if not (b is Button) or b.is_queued_for_deletion():
				continue
			if _matches(b.text, off_buttons):
				b.disabled = true
				b.tooltip_text = Text.OFF_REASON
				continue
			var greyed: bool = (step.has("buttons") and not _matches(b.text, step["buttons"])) or (step.has("grey") and _matches(b.text, step["grey"]))
			if greyed and not _matches(b.text, ALWAYS_BUTTONS):
				b.disabled = true
				b.tooltip_text = reason(step)
			if step.has("highlight") and _matches(b.text, step["highlight"]) and not b.disabled:
				b.add_theme_stylebox_override("normal", _highlight_style())
				b.set_meta("tutorial_highlight", true)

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
	if u.has("cmd") and not last_cmd.begins_with(str(u["cmd"]).to_lower()):
		return false
	if u.has("case_on") and g.on_deck_case(str(u["case_on"])).is_empty():
		return false
	if u.has("pending_request"):
		var want: String = str(u["pending_request"])
		if want == "":
			if not g.pending_request.is_empty():
				return false
		elif str(g.pending_request.get("kind", "")) != want:
			return false
	return true

func _advance() -> void:
	if active():
		_hook(current().get("on_end", ""))
	_go_to(index + 1)

## Enters step i (or finishes, past the end). The step being left has already had its on_end.
func _go_to(i: int) -> void:
	index = i
	last_cmd = ""
	if not active():
		_clear_extras()
		if panel != null:
			panel.hide()
		finished.emit()
		return
	var step: Dictionary = current()
	if step.get("checkpoint", false) and m != null and m.g != null:
		checkpoint = {"commands": history.size(), "step": index, "day": int(m.g.w.day)}
	var coach: String = coach_text(step)
	if panel != null:
		panel.visible = coach != ""
		panel_text.text = coach
		panel_button.visible = step.get("until", {}).get("ack", false)
	_enter(step)
	step_started.emit(step)

func _acknowledge() -> void:
	if active() and current().get("until", {}).get("ack", false):
		_advance()
		check()
		if m != null:
			m.refresh_actions()

func _highlight_style() -> StyleBox:
	return UITheme.flat(UITheme.color("paper"), UITheme.color("border"), 3, 4, 8)

## The narrator: a plain panel at the top of the screen, in the cutscenes' voice
## (tutorial_beats.md §1). It never blocks the screen under it.
func _build_panel() -> void:
	if panel != null or m == null:
		return
	var layer := CanvasLayer.new()
	layer.name = "TutorialLayer"
	layer.layer = 31
	m.add_child(layer)
	panel = PanelContainer.new()
	panel.name = "TutorialPanel"
	panel.add_theme_stylebox_override("panel", UITheme.panel("popup"))
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	panel.custom_minimum_size = Vector2(560, 0)
	panel.offset_left = -280
	panel.offset_right = 280
	panel.offset_top = 64
	panel.grow_vertical = Control.GROW_DIRECTION_END
	layer.add_child(panel)
	_build_extras(layer)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	panel_text = RichTextLabel.new()
	panel_text.name = "TutorialText"
	panel_text.bbcode_enabled = false
	panel_text.fit_content = true
	panel_text.scroll_active = false
	panel_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_text.add_theme_font_override("normal_font", UITheme.serif())
	panel_text.add_theme_font_size_override("normal_font_size", 18)
	col.add_child(panel_text)
	panel_button = Button.new()
	panel_button.name = "TutorialContinue"
	panel_button.text = Text.CONTINUE_LABEL
	panel_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	panel_button.pressed.connect(_acknowledge)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	panel_skip = Button.new()
	panel_skip.name = "TutorialSkip"
	panel_skip.text = SKIP_LABEL
	panel_skip.pressed.connect(skip)
	row.add_child(panel_skip)
	row.add_child(panel_button)
	panel.hide()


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

## The spotlight's box on screen now, or an empty Rect2 (no spotlight, or its element is
## hidden: then nothing is dimmed).
func spotlight_rect() -> Rect2:
	var sp = current().get("spotlight", null)
	if overlay == null or sp == null:
		return Rect2()
	if sp is Dictionary and sp.has("rect"):
		var f: Array = sp["rect"]
		var screen: Vector2 = overlay.get_viewport_rect().size
		return Rect2(float(f[0]) * screen.x, float(f[1]) * screen.y, float(f[2]) * screen.x, float(f[3]) * screen.y)
	var c: Control = target(str(sp))
	return c.get_global_rect().grow(6) if c != null else Rect2()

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

func _process(_delta: float) -> void:
	if overlay != null and active() and current().has("spotlight"):
		overlay.queue_redraw()

## The screen dimmed all round the spotlight's box. It doesn't block clicks.
func _draw_overlay() -> void:
	var r: Rect2 = spotlight_rect()
	if not r.has_area():
		return
	var s: Vector2 = overlay.get_viewport_rect().size
	overlay.draw_rect(Rect2(0, 0, s.x, r.position.y), SPOTLIGHT_DIM)
	overlay.draw_rect(Rect2(0, r.end.y, s.x, s.y - r.end.y), SPOTLIGHT_DIM)
	overlay.draw_rect(Rect2(0, r.position.y, r.position.x, r.size.y), SPOTLIGHT_DIM)
	overlay.draw_rect(Rect2(r.end.x, r.position.y, s.x - r.end.x, r.size.y), SPOTLIGHT_DIM)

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
	if overlay != null:
		overlay.queue_redraw()
	if navigator != null:
		navigator.hide()

func _build_extras(layer: CanvasLayer) -> void:
	overlay = Control.new()
	overlay.name = "TutorialSpotlight"
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.draw.connect(_draw_overlay)
	layer.add_child(overlay)
	layer.move_child(overlay, 0)   # under the narrator panel
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
