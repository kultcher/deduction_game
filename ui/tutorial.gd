## The tutorial controller (docs/design/tutorial_beats.md §4): a list of steps in data, worked
## through in order. Each step may
##   coach      narrator text, shown in a panel when the step begins ("" for none)
##   highlight  label prefixes of buttons to outline
##   allow      command prefixes the player may run ("talk agnes", "wait"); absent = any
##   buttons    label prefixes of buttons left enabled; absent = follow `allow` only for
##              commands (every button stays enabled)
##   reason     the one-line tooltip on a greyed-out button, and the refusal for a command
##   until      when the step is done: {"ack": true} (the panel's Continue), or game state
##              to match: state, day, phase, loc, talk_with, cmd (a prefix of the last
##              command run). Absent = done as soon as it begins.
##   checkpoint true: a failure later returns here (the day 3 reset, tutorial_beats.md §1)
##   reset_when a failure that sends the case back to the checkpoint: hanged_other_than (ids;
##              anyone else hanged since the checkpoint), winner ("evil")
## The reset deals the case again with `restart` and replays the commands the player ran up
## to the checkpoint. The sim is deterministic from its seed, so the town comes back as it
## was (Bailiff's suggestion, Nov 30); the meeting is replayed unstreamed, which runs the same
## turns.
## Presentation only: it reads the game and refuses commands before they reach it, so a case
## with no tutorial plays exactly as before. The case's scripted beats are the sim's (Beadle).
extends Node

signal step_started(step: Dictionary)
signal finished

const UITheme = preload("res://ui/theme.gd")

## Buttons that move the story along or back out, never greyed out.
const ALWAYS_BUTTONS := ["Continue", "Leave conversation", "Next trace", "Done", "Finish the count", "Back to town view"]
## Commands that only look at things.
const ALWAYS_COMMANDS := ["help", "log", "cast", "timeline", "board", "roles", "done", "bye", "leave"]
const DEFAULT_REASON := "Not yet: the tutorial will come to it."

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
var panel: PanelContainer
var panel_text: RichTextLabel
var panel_button: Button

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
	if not step.has("allow"):
		return ""
	var c: String = cmd.strip_edges().to_lower()
	if c.get_slice(" ", 0) in ALWAYS_COMMANDS:
		return ""
	for p in step["allow"]:
		if c.begins_with(str(p).to_lower()):
			return ""
	return str(step.get("reason", DEFAULT_REASON))

## After a command has run: note it, and move on when the step's condition is met.
## Returns true if the command failed the tutorial and the case went back to the checkpoint:
## the caller drops what that command printed and shows the reset case instead.
func after_command(cmd: String, workshop: bool = false) -> bool:
	last_cmd = cmd.strip_edges().to_lower()
	history.append({"kind": "workshop" if workshop else "cmd", "cmd": cmd})
	if _failed():
		reset_to_checkpoint()
		return true
	check()
	return false

## Back to the checkpoint: deal again, replay the commands that led to it, and pick the
## tutorial up at the checkpoint's step. Returns false if there's no checkpoint or no restart.
func reset_to_checkpoint() -> bool:
	if checkpoint.is_empty() or not restart.is_valid():
		return false
	var replay: Array = history.slice(0, int(checkpoint["commands"]))
	restart.call()
	var g = m.g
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
	index = int(checkpoint["step"]) - 1
	_advance()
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
	if panel != null:
		panel.hide()
	finished.emit()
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
			if step.has("buttons") and not _matches(b.text, step["buttons"]) and not _matches(b.text, ALWAYS_BUTTONS):
				b.disabled = true
				b.tooltip_text = str(step.get("reason", DEFAULT_REASON))
			if step.has("highlight") and _matches(b.text, step["highlight"]) and not b.disabled:
				b.add_theme_stylebox_override("normal", _highlight_style())
				b.set_meta("tutorial_highlight", true)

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
	return true

func _advance() -> void:
	index += 1
	last_cmd = ""
	if not active():
		if panel != null:
			panel.hide()
		finished.emit()
		return
	var step: Dictionary = current()
	if step.get("checkpoint", false) and m != null and m.g != null:
		checkpoint = {"commands": history.size(), "step": index, "day": int(m.g.w.day)}
	var coach: String = str(step.get("coach", ""))
	if panel != null:
		panel.visible = coach != ""
		panel_text.text = coach
		panel_button.visible = step.get("until", {}).get("ack", false)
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
	panel_button.text = "Continue"
	panel_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	panel_button.pressed.connect(_acknowledge)
	col.add_child(panel_button)
	panel.hide()
