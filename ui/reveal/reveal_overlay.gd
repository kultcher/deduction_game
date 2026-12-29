## The grim reveal overlay and the final screen (stage 1; docs/design/grim_reveal.md).
## A full-screen sheet over the town: a lead line, Limner's RevealCard for one person at a
## time (about 90% x 74% of the screen), their key moments beneath, a row of the town's
## portraits, and Next / Skip. After the last person, or on Skip, the score (Michael, Dec 24), then the final screen: every
## truth at once, the player's locked guesses against it (right or wrong only),
## the detail views as tabs, and Watch again. Presentation only.
extends Control

const Sfx = preload("res://ui/sfx.gd")
const Soundtrack = preload("res://ui/soundtrack.gd")
const InfluencePanel = preload("res://ui/reveal/influence_panel.gd")
const RevealPlan = preload("res://ui/reveal/reveal_plan.gd")
const RevealCard = preload("res://ui/reveal/reveal_card.gd")
const ScoreView = preload("res://ui/reveal/score_view.gd")
const Snapshot = preload("res://ui/archive/case_snapshot.gd")
const WhyLost = preload("res://game/why_lost.gd")
const UITheme = preload("res://ui/theme.gd")
const VNPortraits = preload("res://ui/vn_portraits.gd")
const C = preload("res://sim/content.gd")

## Wording (Michael, Nov 21: approved).
const NEXT = "Next"
const SKIP = "Skip to the score"
const SKIP_NO_SCORE = "Skip to the end"  # a saved case from before scoring
const TO_GRIMOIRE = "Open the grimoire"
const TO_SCORE = "Back to the score"
const FINAL_TITLE = "The grimoire"
const WATCH_AGAIN = "Watch again"
const CLOSE = "Close"
const TAB_TRUTH = "The town"
const TAB_GRIMOIRE = "Grimoire (full)"
const TAB_LIES = "Every lie"
const TAB_TALK = "Who told whom what"
const HEAD_PERSON = "Person"
const HEAD_TRUTH = "Truly"
const HEAD_GUESS = "Your guess"
const HEAD_MOMENT = "Key moment"
const RIGHT = "✓"
const WRONG = "✗"
const NO_GUESS = "—"
const SUMMARY = "You named %d of the %d evil rightly."

const CARD_W = 0.90
const CARD_H = 0.74
const SHEET_PAD = 0.01
const TILE = 56

## The votes are all weighed and why the case was lost is worked out (the archive saves the case again).
signal weighed

var g   # null when the case comes from the archive
var _saved: Dictionary = {}   # the archive's copy (CaseSnapshot), when there's no game
var plan: Dictionary = {}
var index: int = -1
var reduced_motion: bool = false
var card
var _lead: Label
var _moments: Label
var _row: HBoxContainer
var _next: Button
var _skip: Button
var _stage: Control
var _final: Control
var _score: Dictionary = {}   # the score sheet, {} for a saved case from before scoring
var _score_page: Control
var _tiles: Dictionary = {}
var _on_close: Callable
var _comparison: Thread
var _why_job: Dictionary = {}   # "Why you lost", a step at a time between the comparisons (game/why_lost.gd)
var _on_why := false            # what the thread is working on: that, or a comparison
var _closing := false   # Close was pressed while a comparison ran
var _influence: PanelContainer   # the final screen's influence panel, filled once the votes are weighed


## Opens over `parent` and starts the reveal. `verdict` maps person ids to the guesses locked in the daily windows.
static func open(parent: Control, game, verdict: Dictionary, on_close: Callable = Callable(), reduced: bool = false) -> Control:
	var v = load("res://ui/reveal/reveal_overlay.gd").new()
	v.name = "GrimReveal"
	v.g = game
	v.reduced_motion = reduced
	v._on_close = on_close
	v.plan = RevealPlan.build(game, verdict)
	v._score = Snapshot.score_of(game)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(v)
	v._build()
	if game.why_lost == null:
		v._why_job = WhyLost.start(game)
		v._keep_why()
	v.set_process(not v._why_job.is_empty() or not game.influence.pending.is_empty())
	v.start()
	return v


## Opens a case from the archive (CaseArchive.reveal): the same reveal, with no game behind it.
static func open_saved(parent: Control, saved: Dictionary, on_close: Callable = Callable(), reduced: bool = false) -> Control:
	var v = load("res://ui/reveal/reveal_overlay.gd").new()
	v.name = "GrimReveal"
	v._saved = saved
	v.reduced_motion = reduced
	v._on_close = on_close
	v.plan = saved.plan
	v._score = saved.get("score", {})
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(v)
	v._build()
	v.set_process(false)
	v.start()
	return v

## The reveal has its own music (Michael, Dec 20); leaving it goes back to the title's or the
## playlist's, whichever screen is showing.
func _enter_tree() -> void:
	Soundtrack.mood(self, "end")


func _exit_tree() -> void:
	# Finish at most the current voter. Reopening the reveal resumes the rest.
	if _comparison != null:
		_finish_work()
	var title: Node = get_tree().root.find_child("TitleScreen", true, false)
	Soundtrack.mood(self, "title" if title is CanvasItem and title.visible else "play")


# The solver owns shared scratch state. Use one worker only after gameplay
# ends, never alongside a command (Michael, Dec 21). Skip and reduced motion
# can show the truth grid immediately, even if comparisons are still queued.
func _process(_delta: float) -> void:
	if _comparison != null:
		if _comparison.is_alive():
			return
		_finish_work()
	if _closing:
		_leave()
		return
	# The score comes before the influence panel, so what it shows goes first.
	_on_why = not _why_job.is_empty()
	if not _on_why and g.influence.pending.is_empty():
		set_process(false)
		if _influence != null:
			_influence.fill(InfluencePanel.Report.build(g), not reduced_motion)
		weighed.emit()
		return
	_comparison = Thread.new()
	var work: Callable = WhyLost.step.bind(_why_job) if _on_why else g.influence.next_comparison()
	if _comparison.start(work) != OK:
		_comparison = null
		_apply(work.call())


## Takes what the thread has done, waiting for it if it's still at it.
func _finish_work() -> void:
	var done = _comparison.wait_to_finish()
	_comparison = null
	_apply(done)


func _apply(done) -> void:
	if _on_why:
		_keep_why()
	else:
		g.influence.apply_comparison(done)


## Keeps why the case was lost once it's known, and puts it on the score if that's showing. Closed before then, the
## reveal starts it again when it's opened.
func _keep_why() -> void:
	if not _why_job.done:
		return
	g.why_lost = _why_job.result
	_why_job = {}
	if _score_page != null and _score_page.is_inside_tree():   # not while the reveal is leaving (Bailiff on #1557)
		(_score_page.find_child("Score", true, false) as ScoreView).show_why(g.why_lost, not reduced_motion)


## Votes are still being compared, so nothing else may use the solver: they share its caches.
func scoring() -> bool:
	return is_processing()


## Closing never waits (Michael, Dec 21): the reveal goes from the screen at once. If a comparison
## is running, this stays behind, unseen, only to keep clicks from the town until it ends (the
## case board uses the same solver). It took 2.4 s at worst on a slow machine, a third of a second
## typically. The rest of the queue waits for the reveal to be opened again.
func _close() -> void:
	if _closing:
		return
	if _comparison == null:
		_leave()
		return
	_closing = true
	for child in get_children():
		if child is CanvasItem:
			child.hide()
	Soundtrack.mood(self, "play")


## The keyboard stays in the reveal while it's up, and does nothing once it's closing. A button
## still focused in the town would answer Enter, and Case board would use the solver mid-comparison
## (Quill on #1241, Dec 22).
func _input(ev: InputEvent) -> void:
	if not (ev is InputEventKey or ev is InputEventJoypadButton):
		return
	if _closing or not _has_focus():
		get_viewport().set_input_as_handled()
	# Once the key has done its work: Tab can walk out to the town's buttons. Once a key, never on
	# the focus changing, which two reveals (a test's) would answer to each other for ever.
	_take_focus.call_deferred()


func _has_focus() -> bool:
	var at: Control = get_viewport().gui_get_focus_owner()
	return at != null and is_ancestor_of(at)


## Next while the cards play, Close on the final screen: Enter works on both. No focus ring until
## the player uses the keyboard.
func _take_focus() -> void:
	if _closing or not is_inside_tree() or _has_focus():
		return
	var to: Button = _final.find_child("Close", true, false) if _final != null else (_score_page.find_child("OpenGrimoire", true, false) if _score_page != null else _next)
	if to != null and to.is_visible_in_tree():
		to.grab_focus(true)


func _leave() -> void:
	set_process(false)
	var cb: Callable = _on_close
	queue_free()
	if cb.is_valid():
		cb.call()


func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade = ColorRect.new()
	shade.color = Color(0.05, 0.04, 0.04, 0.92)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	shade.mouse_filter = Control.MOUSE_FILTER_PASS
	_stage = Control.new()
	_stage.name = "Stage"
	_stage.mouse_filter = Control.MOUSE_FILTER_PASS
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	_lead = Label.new()
	_lead.name = "Lead"
	_lead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lead.add_theme_font_size_override("font_size", 26)
	_lead.anchor_left = 0.05
	_lead.anchor_right = 0.95
	_lead.anchor_top = 0.015
	_lead.anchor_bottom = 0.09
	_lead.text = plan.lead.text
	_stage.add_child(_lead)
	# The card's labels are ink on paper (as in tools/reveal_card_capture.gd), so it sits on a
	# cream sheet rather than straight on the dark shade (Codex on #499).
	var sheet = Panel.new()
	sheet.name = "Sheet"
	sheet.mouse_filter = Control.MOUSE_FILTER_PASS
	var sb = StyleBoxFlat.new()
	sb.bg_color = UITheme.color("paper")
	sb.set_corner_radius_all(8)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 18
	sheet.add_theme_stylebox_override("panel", sb)
	sheet.anchor_left = (1.0 - CARD_W) / 2.0 - SHEET_PAD
	sheet.anchor_right = 1.0 - (1.0 - CARD_W) / 2.0 + SHEET_PAD
	sheet.anchor_top = 0.09 - SHEET_PAD
	sheet.anchor_bottom = 0.09 + CARD_H + SHEET_PAD
	_stage.add_child(sheet)
	card = RevealCard.new()
	card.name = "Card"
	card.anchor_left = (1.0 - CARD_W) / 2.0
	card.anchor_right = 1.0 - (1.0 - CARD_W) / 2.0
	card.anchor_top = 0.09
	card.anchor_bottom = 0.09 + CARD_H
	card.reduced_motion = reduced_motion
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	card.finished.connect(_on_card_finished)
	# Each role card dealt off the deck flicks, and the seal stamps as the true card settles
	# (sfx catalog §7; Michael, Dec 20).
	card.card_dealt.connect(func(): Sfx.cue(self, "grim_deal"))
	card.landed.connect(func(): Sfx.cue(self, "grim_stamp"))
	_stage.add_child(card)
	_moments = Label.new()
	_moments.name = "Moments"
	_moments.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_moments.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_moments.add_theme_font_size_override("font_size", 18)
	_moments.anchor_left = 0.1
	_moments.anchor_right = 0.9
	_moments.anchor_top = 0.09 + CARD_H + SHEET_PAD + 0.004   # below the paper sheet (Limner's shots: line one hid under it)
	_moments.anchor_bottom = 0.9
	_stage.add_child(_moments)
	var bar = HBoxContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_PASS
	bar.anchor_left = 0.03
	bar.anchor_right = 0.97
	bar.anchor_top = 0.9
	bar.anchor_bottom = 0.985
	_stage.add_child(bar)
	_row = HBoxContainer.new()
	_row.name = "TownRow"
	_row.mouse_filter = Control.MOUSE_FILTER_PASS
	_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_row.add_theme_constant_override("separation", 6)
	bar.add_child(_row)
	for s in plan.steps:
		var t = TextureRect.new()
		t.name = "Tile_" + s.npc
		t.texture = _portrait(s.npc)
		t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(TILE, TILE)
		t.tooltip_text = s.name
		t.modulate = Color(0.45, 0.45, 0.45) if s.dead else Color(0.75, 0.75, 0.75)
		_row.add_child(t)
		_tiles[s.npc] = t
	_skip = Button.new()
	_skip.name = "Skip"
	_skip.text = SKIP_NO_SCORE if _score.is_empty() else SKIP
	_skip.tooltip_text = preload("res://ui/term_defs.gd").TIPS.reveal_skip
	_skip.flat = true
	# A flat button takes the plaque's ink colour, which all but vanished on the dark shade; it's
	# light text on navy, like the lead line above (Herald, Dec 19 scale and resolution pass).
	_skip.add_theme_color_override("font_color", UITheme.color("text"))
	_skip.add_theme_color_override("font_hover_color", UITheme.color("accent"))
	_skip.add_theme_color_override("font_pressed_color", UITheme.color("accent"))
	_skip.add_theme_color_override("font_focus_color", UITheme.color("accent"))
	_skip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_skip.pressed.connect(show_score)
	bar.add_child(_skip)
	_next = Button.new()
	_next.name = "Next"
	_next.text = NEXT
	# Centred in the strip at its own height and given room for the word, not stretched into a
	# tall plaque the strip's full height.
	_next.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_next.custom_minimum_size = Vector2(120, 0)
	_next.pressed.connect(next)
	bar.add_child(_next)

func start() -> void:
	_influence = null
	index = -1
	_put_away()
	_stage.visible = true
	_lead.text = plan.lead.text
	Sfx.cue(self, "grim_open")   # the grimoire thumped open
	next()
	_take_focus()

## Next: while a card is still playing, land it at once; otherwise go to the next person.
func next() -> void:
	if index >= 0 and card.playing:
		card.skip_to_end()
		return
	index += 1
	if index >= plan.steps.size():
		show_score()
		return
	var s: Dictionary = plan.steps[index].duplicate()
	Sfx.cue(self, "grim_page")   # a page for each person
	s["portrait"] = _portrait(s.npc)
	_moments.text = "\n".join(PackedStringArray(s.get("moments", [])))
	_moments.modulate.a = 0.0
	for id in _tiles:
		var tile: TextureRect = _tiles[id]
		tile.scale = Vector2.ONE
	if _tiles.has(s.npc):
		_tiles[s.npc].modulate = Color(1, 1, 1)
	card.play(s)

func _on_card_finished() -> void:
	_moments.modulate.a = 1.0

func _put_away() -> void:
	for page in [_final, _score_page]:
		if page != null:
			page.hide()   # lets go of the keyboard now, so _take_focus can hand it on (Bailiff's review of #1427)
			page.queue_free()
	_final = null
	_score_page = null


## The score, between the last person and the final screen (Michael, Dec 24). A saved case from before scoring has none,
## and goes straight on.
func show_score() -> void:
	if _score.is_empty():
		show_final()
		return
	if card.playing:
		card.skip_to_end()
	_stage.visible = false
	_put_away()
	Sfx.cue(self, "grim_page")
	_score_page = VBoxContainer.new()
	_score_page.name = "ScorePage"
	_score_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	_score_page.add_theme_constant_override("separation", 12)
	add_child(_score_page)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_score_page.add_child(scroll)
	var middle := CenterContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(middle)
	var sheet = ScoreView.new()
	sheet.build(_score, reduced_motion, size.x - 80.0 if size.x > 0.0 else ScoreView.WIDE)
	middle.add_child(sheet)
	sheet.show_why(Snapshot.why_of(g) if g != null else _saved.get("why", {}))   # a case saved before this has none
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	_score_page.add_child(buttons)
	for b in [["WatchAgain", WATCH_AGAIN, start], ["OpenGrimoire", TO_GRIMOIRE, show_final]]:
		var button := Button.new()
		button.name = b[0]
		button.text = b[1]
		button.pressed.connect(b[2])
		buttons.add_child(button)
	_take_focus()

## The final screen: every truth at once, the verdict against it, the detail views.
func show_final() -> void:
	if card.playing:
		card.skip_to_end()
	_stage.visible = false
	_put_away()
	_final = _final_screen()
	add_child(_final)
	_take_focus()

func _final_screen() -> Control:
	var root = MarginContainer.new()
	root.name = "Final"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + side, 32)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	root.add_child(box)
	var title = Label.new()
	title.text = FINAL_TITLE
	title.add_theme_font_size_override("font_size", 28)
	box.add_child(title)
	var summary = Label.new()
	summary.name = "Summary"
	summary.text = SUMMARY % verdict_score()
	box.add_child(summary)
	var tabs = TabContainer.new()
	tabs.name = "Tabs"
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(tabs)
	var truth = ScrollContainer.new()
	truth.name = TAB_TRUTH
	tabs.add_child(truth)
	var grid = GridContainer.new()
	grid.name = "TruthGrid"
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 8)
	var spread := BoxContainer.new()
	spread.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spread.add_theme_constant_override("separation", 26)
	truth.add_child(spread)
	grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	spread.add_child(grid)
	for h in ["", HEAD_PERSON, HEAD_TRUTH, HEAD_GUESS, HEAD_MOMENT]:
		var l = Label.new()
		l.text = h
		l.add_theme_color_override("font_color", UITheme.color("muted"))
		grid.add_child(l)
	var by_cast: Array = plan.steps.duplicate()
	var cast_order: Array = Snapshot.cast_order(g) if g != null else _saved.cast
	by_cast.sort_custom(func(a, b): return cast_order.find(a.npc) < cast_order.find(b.npc))
	for s in by_cast:
		var face = TextureRect.new()
		face.texture = _portrait(s.npc)
		face.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(40, 40)
		if s.dead:
			face.modulate = Color(0.55, 0.55, 0.55)
		grid.add_child(face)
		var nm = Label.new()
		nm.text = s.name
		grid.add_child(nm)
		var tr = Label.new()
		tr.text = "%s, %s%s" % [s.role_text, s.align_text, (" · " + s.burden_name) if s.burden_name != "" else ""]
		tr.add_theme_color_override("font_color", UITheme.color("role_evil") if s.evil else UITheme.color("text"))   # board colours: this grid sits on the dark overlay (Codex)
		grid.add_child(tr)
		var gs = Label.new()
		var gtext: String = str(s.get("guess", ""))
		gs.text = NO_GUESS if gtext == "" else "%s %s" % [RIGHT if s.get("guess_correct", false) else WRONG, gtext.trim_prefix(RevealPlan.GUESS_LINE.split("%s")[0])]
		grid.add_child(gs)
		var mo = Label.new()
		var ms: Array = s.get("moments", [])
		mo.text = ms[0] if not ms.is_empty() else ""
		mo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mo.custom_minimum_size = Vector2(360, 0)
		grid.add_child(mo)
	_influence = InfluencePanel.new()
	_influence.build(InfluencePanel.Report.build(g) if g != null else _saved.report)
	spread.add_child(_influence)
	# Stack the report on smaller windows or when long role names fill the grid.
	var fit := func():
		spread.vertical = truth.size.x < grid.get_combined_minimum_size().x + 530
	truth.resized.connect(fit)
	fit.call()
	var pages: Array = Snapshot.pages(g) if g != null else _saved.pages
	for i in pages.size():
		var tx = TextEdit.new()
		tx.name = [TAB_GRIMOIRE, TAB_LIES, TAB_TALK][i]
		tx.text = pages[i]
		tx.editable = false
		tabs.add_child(tx)
	var buttons = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(buttons)
	if not _score.is_empty():
		var back = Button.new()
		back.name = "BackToScore"
		back.text = TO_SCORE
		back.pressed.connect(show_score)
		buttons.add_child(back)
	var again = Button.new()
	again.name = "WatchAgain"
	again.text = WATCH_AGAIN
	again.pressed.connect(start)
	buttons.add_child(again)
	var close = Button.new()
	close.name = "Close"
	close.text = CLOSE
	close.pressed.connect(_close)
	buttons.add_child(close)
	return root

## How many of the evil were named rightly, out of how many evil there were. Right or wrong
## only: points wait for scoring (Michael, Q2).
func verdict_score() -> Array:
	var right: int = 0
	var evil: int = 0
	for s in plan.steps:
		if s.evil:
			evil += 1
			if s.get("guess", "") != "" and s.get("guess_correct", false):
				right += 1
	return [right, evil]

## A click anywhere on the reveal (not on a button) lands a playing card, or moves on. The
## stage and the card pass their clicks up to here (Codex on #499: _unhandled_input never saw
## them, because the overlay stops GUI events).
func _gui_input(ev: InputEvent) -> void:
	if _stage.visible and ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		next()
		accept_event()

func _portrait(id: String) -> Texture2D:
	# The full-size papercraft portrait, as the capture tool already used. The small
	# art/portraits faces at half size were being stretched over most of the card.
	return VNPortraits.texture(id, "neutral")
