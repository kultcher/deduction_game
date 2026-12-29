## Past Cases: the player's record on the left, every finished case on the right (Michael, Dec 23; layout
## and wording from the mockup he approved that day). Opened from the title screen. It reads the archive's
## files and nothing from the game; a case's grim reveal plays from its file, over this screen.
extends Control

signal closed
## Play this case again: the same seed, town size, script and Storyteller.
signal play_requested(facts: Dictionary)

const UITheme = preload("res://ui/theme.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Archive = preload("res://ui/archive/case_archive.gd")
const Record = preload("res://ui/archive/case_record.gd")
const LogImport = preload("res://ui/archive/log_import.gd")
const Roles = preload("res://ui/main_roles.gd")
const RevealPlan = preload("res://ui/reveal/reveal_plan.gd")
const RevealOverlay = preload("res://ui/reveal/reveal_overlay.gd")
const PortraitBadge = preload("res://ui/portrait_badge.gd")
const NewCaseScreen = preload("res://ui/new_case_screen.gd")

const TITLE := "Past Cases"
const HEAD_RECORD := "Your record"
const ALLY_NOTE := "Allies were good in those cases, and enemies evil. At least three cases each."
const NOT_COUNTED := "Played before, not counted"
const OLD_LOG := "From an old log"
const MONTHS := ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
## Approved by Michael, Dec 23: what shows where there's nothing to show.
const EMPTY := "No finished cases yet."
## Files the screen can't show (Michael, Dec 23), for one and for several.
const UNREADABLE := ["1 saved case couldn't be read.", "%d saved cases couldn't be read."]
const NEWER := ["1 case was saved by a newer version of the game.", "%d cases were saved by a newer version of the game."]
const NO_MATCH := "No cases match."
const NOBODY_YET := "Not enough cases yet"
const READING_LOGS := "Reading your old logs: %d of %d"
const REVEAL_LOST := "This case's reveal can't be read."

## Below this width the record goes above the cases, in one scroll.
const SIDE_BY_SIDE := 1430.0
const RECORD_W := 556.0
## Entries built at a time; more are added as the list is scrolled to its end.
const PAGE := 30

var dir: String = Archive.default_dir()
var logs_dir: String = LogImport.LOGS_DIR
var reduced_motion: bool = false
var cases: Array = []
var damaged: int = 0
var newer: int = 0
var replays: Dictionary = {}
var shown: Array = []       # the cases that pass the filters
var _open: Dictionary = {}  # ids whose details are open
var _built: int = 0
var _filters: Dictionary = {}
var _stars_only: Button
var _count: Label
var _unseen: Label   # how many cases can't be shown, if any
var _split: HBoxContainer
var _record_side: ScrollContainer
var _record: PanelContainer
var _scroll: ScrollContainer
var _page: VBoxContainer
var _list: VBoxContainer
var _back: Button
var _sheets: Control   # everything on the screen, put away while a reveal plays: its shade lets paper show through
var _stacked: bool = false
var _tight: bool = false
var _scan: Thread        # the old log being read, if any
var _logs: Array = []    # the ones still to read
var _logs_total: int = 0
var _logs_added: int = 0
var _leaving: bool = false


static func open(parent: Control, from_dir: String = Archive.default_dir(), reduced: bool = false, from_logs: String = LogImport.LOGS_DIR) -> Control:
	var v = load("res://ui/archive/archive_screen.gd").new()
	v.name = "PastCases"
	v.dir = from_dir
	v.logs_dir = from_logs
	v.reduced_motion = reduced
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(v)
	v._build()
	return v


func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var read: Dictionary = Archive.list(dir)
	cases = LogImport.without_doubles(read.cases)
	damaged = read.damaged
	newer = read.newer
	replays = Record.replays(cases)
	var bg := ColorRect.new()
	bg.color = UITheme.color("bg")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var edge := MarginContainer.new()
	edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		edge.add_theme_constant_override("margin_" + side, 20)
	add_child(edge)
	_sheets = edge
	var page := _box(edge, true, 10)
	var top := _box(page, false)
	var title := _label(top, TITLE, 40, "accent", UITheme.headline_font())
	title.name = "Title"
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	_back = _button(top, "Back", close)
	_back.name = "Back"
	_split = HBoxContainer.new()
	_split.add_theme_constant_override("separation", 20)
	_split.size_flags_vertical = SIZE_EXPAND_FILL
	page.add_child(_split)
	_record_side = ScrollContainer.new()
	_record_side.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_record_side.custom_minimum_size.x = RECORD_W
	_record_side.follow_focus = true
	_split.add_child(_record_side)
	_record = _sheet(_record_side, 20)
	_record.name = "Record"
	_record.size_flags_horizontal = SIZE_EXPAND_FILL
	_record.size_flags_vertical = SIZE_EXPAND_FILL
	_fill_record()
	var right := _box(_split, true, 10)
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	_filter_bar(right)
	_scroll = ScrollContainer.new()
	_scroll.name = "Cases"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.follow_focus = true   # Tab brings the next case into view, and more as it nears the end
	right.add_child(_scroll)
	_page = VBoxContainer.new()
	_page.size_flags_horizontal = SIZE_EXPAND_FILL
	_page.add_theme_constant_override("separation", 10)
	_scroll.add_child(_page)
	_list = VBoxContainer.new()
	_list.name = "List"
	_list.add_theme_constant_override("separation", 10)
	_page.add_child(_list)
	_unseen = _label(_page, "", 15, "muted")
	_unseen.name = "Unseen"
	_unseen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_scroll.get_v_scroll_bar().value_changed.connect(func(_v): _more_if_near_the_end())
	resized.connect(_fit)
	_fit(true)
	_back.grab_focus()
	get_viewport().gui_focus_changed.connect(_keep_focus)
	_read_old_logs()


## Cases from before the archive, read from their logs the first time the screen opens after they were
## written. Each is scanned on another thread, so the screen stays alive, and the list and the record are
## drawn again at the end.
func _read_old_logs() -> void:
	_logs = LogImport.unread(dir, logs_dir)
	_logs_total = _logs.size()
	set_process(_logs_total > 0)


func _process(_delta: float) -> void:
	if _scan != null:
		if _scan.is_alive():
			return
		var found: Dictionary = _scan.wait_to_finish()
		_scan = null
		var file: String = _logs.pop_front()
		var became: int = LogImport.keep(file, found, cases, dir, logs_dir)
		_logs_added += int(became == LogImport.KEPT)
		if became != LogImport.FAILED:
			LogImport.mark([file], dir, logs_dir)
	if _logs.is_empty():
		set_process(false)
		_old_logs_read()
		return
	_count.text = READING_LOGS % [_logs_total - _logs.size() + 1, _logs_total]
	_scan = Thread.new()
	_scan.start(LogImport.scan.bind(logs_dir + "/" + _logs[0]))


func _old_logs_read() -> void:
	if _logs_added == 0:
		_refill()
		return
	var read: Dictionary = Archive.list(dir)
	cases = LogImport.without_doubles(read.cases)
	damaged = read.damaged
	newer = read.newer
	replays = Record.replays(cases)
	for old in _record.get_children():
		_record.remove_child(old)
		old.queue_free()
	_fill_record()
	_fill_script_filter()
	_refill()


## The record beside the cases, or above them in one scroll where there isn't room (the Steam Deck).
func _fit(first: bool = false) -> void:
	var stacked: bool = size.x < SIDE_BY_SIDE
	var tight: bool = size.x - (0.0 if stacked else RECORD_W) < 1200.0
	if stacked != _stacked or first:
		_stacked = stacked
		_record.reparent(_page if stacked else _record_side, false)
		if stacked:
			_page.move_child(_record, 0)
		_record_side.visible = not stacked
	if tight != _tight or first:
		_tight = tight
		_refill()


## Tab stays on this screen: the title, or the town, is still there behind it.
func _keep_focus(to: Control) -> void:
	if not _leaving and is_inside_tree() and to != null and not is_ancestor_of(to) and to.get_viewport() == get_viewport():
		_back.grab_focus.call_deferred()


func _unhandled_key_input(ev: InputEvent) -> void:
	if ev.is_pressed() and not ev.is_echo() and ev is InputEventKey and ev.keycode == KEY_ESCAPE and get_node_or_null("GrimReveal") == null:
		get_viewport().set_input_as_handled()
		close()


func _exit_tree() -> void:
	if _scan != null:
		_scan.wait_to_finish()
		_scan = null


func close() -> void:
	_leaving = true   # the title takes the keyboard back as this closes
	closed.emit()
	queue_free()


# ---------------------------------------------------------------- the record

func _fill_record() -> void:
	var r: Dictionary = Record.build(cases)
	var b := _box(_record, true, 7)
	_label(b, HEAD_RECORD, 30, "red", UITheme.headline_font())
	var top := _box(b, false, 0)
	for x in [[str(r.cases), "case" if r.cases == 1 else "cases"], [str(r.won), "won"], [str(r.lost), "lost"], ["%d%%" % r.rate, "win rate"], [str(r.streak), "best streak"]]:
		var c := _box(top, true, -2)
		c.size_flags_horizontal = SIZE_EXPAND_FILL
		_label(c, x[0], 29, "ink", UITheme.plaque_font())
		_label(c, x[1], 15, "ink_soft")
	_rule(b)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 8)
	b.add_child(grid)
	_best(grid, "Best Ally", r.ally_role, true, false)
	_best(grid, "", r.ally, false, false)
	_best(grid, "Worst Enemy", r.enemy_role, true, true)
	_best(grid, "", r.enemy, false, true)
	_label(b, ALLY_NOTE, 13, "ink_soft").autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_section(b, "At the gallows")
	_row(b, "You nominated evil / good", "%d / %d" % [r.nominations.get("evil", 0), r.nominations.get("good", 0)])
	_row(b, "You voted to hang evil / good", "%d / %d" % [r.votes.get("hang_evil", 0), r.votes.get("hang_good", 0)])
	_row(b, "You voted to spare evil / good", "%d / %d" % [r.votes.get("spare_evil", 0), r.votes.get("spare_good", 0)])
	_section(b, "Your hand in it")
	_row(b, "Minds changed", str(r.influence.get("minds", 0)))
	_row(b, "Shifts toward the truth", "%d of %d" % [r.influence.get("toward_truth", 0), r.influence.get("shifts", 0)])
	_row(b, "Votes swayed", str(r.influence.get("votes", 0)))
	_section(b, "For the books")
	_row(b, "Fastest Catch", "—" if r.fastest.is_empty() else "Day %d, %s" % [r.fastest.day, title_of(r.fastest.case)])
	_row(b, "Lookouts that caught the Demon", str(r.lookouts))
	_row(b, "The One That Got Away", "%d %s with the Demon named" % [r.got_away, "loss" if r.got_away == 1 else "losses"])
	_row(b, "Unluckiest Soul", "—" if r.unluckiest.is_empty() else "%s, dead in %d of %d" % [r.unluckiest.name, r.unluckiest.deaths, r.unluckiest.games])
	_row(b, "Best Liar", "—" if r.liar.is_empty() else "%s, %d %s in one case" % [r.liar.name, r.liar.lies, "lie" if r.liar.lies == 1 else "lies"])
	if not r.scripts.is_empty():
		_section(b, "By script")
		for s in r.scripts:
			_row(b, s.name, ", ".join(PackedStringArray(([] if s.won == 0 else ["%d won" % s.won]) + ([] if s.lost == 0 else ["%d lost" % s.lost]))))


func _best(grid: Node, heading: String, who: Dictionary, role: bool, evil: bool) -> void:
	var team: String = "role_evil_ink" if evil else "role_good_ink"
	var r := _box(grid, false, 10)
	r.size_flags_horizontal = SIZE_EXPAND_FILL
	if who.is_empty():
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(50, 50)
		r.add_child(gap)
	elif role:
		_icon(r, who.id, 50, team)
	else:
		_face(r, who.id, 50, true)
	var c := _box(r, true, -2)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	_label(c, heading if heading != "" else " ", 14, "ink_soft")
	_label(c, "—" if who.is_empty() else str(who.name), 22, team, UITheme.plaque_font())
	_label(c, NOBODY_YET if who.is_empty() else ("Lost %d of %d against them" if evil else "Won %d of %d together") % [who.hits, who.games], 14, "ink")


func _section(b: Node, heading: String) -> void:
	_rule(b)
	_label(b, heading, 19, "red", UITheme.plaque_font())


# ---------------------------------------------------------------- the filters

func _filter_bar(parent: Node) -> void:
	var bar := HFlowContainer.new()
	bar.name = "Filters"
	bar.add_theme_constant_override("h_separation", 10)
	parent.add_child(bar)
	_filter(bar, "script", "Any script", [])
	_fill_script_filter()
	_filter(bar, "result", "Any result", [["Won", true], ["Lost", false]])
	_filter(bar, "storyteller", "Any Storyteller", NewCaseScreen.STORYTELLER_NAMES.keys().map(func(k): return [NewCaseScreen.STORYTELLER_NAMES[k], k]))
	_stars_only = _button(bar, "☆ Favorites", _refill)
	_stars_only.name = "FavoritesOnly"
	_stars_only.toggle_mode = true
	_stars_only.toggled.connect(func(on): _stars_only.text = "★ Favorites" if on else "☆ Favorites")
	_count = _label(bar, "", 15, "muted")
	_count.name = "Count"
	_count.size_flags_vertical = SIZE_SHRINK_CENTER


## The scripts the player has finished cases on.
func _fill_script_filter() -> void:
	var o: OptionButton = _filters.script
	while o.item_count > 1:
		o.remove_item(1)
	var scripts: Array = []
	for c in cases:
		if not (Record.script_label(c) in scripts):
			scripts.append(Record.script_label(c))
	scripts.sort()
	for s in scripts:
		o.add_item(s)
		o.set_item_metadata(o.item_count - 1, s)
	o.select(0)


func _filter(bar: Node, key: String, any: String, choices: Array) -> void:
	var o := OptionButton.new()
	o.name = "Filter_" + key
	o.add_item(any)
	for c in choices:
		o.add_item(str(c[0]))
		o.set_item_metadata(o.item_count - 1, c[1])
	o.item_selected.connect(func(_i): _refill())
	bar.add_child(o)
	_filters[key] = o


func _passes(c: Dictionary) -> bool:
	var facts := {"script": Record.script_label(c), "result": c.won, "storyteller": c.get("storyteller", "")}
	for key in _filters:
		var want = _filters[key].get_selected_metadata()
		if _filters[key].selected > 0 and facts[key] != want:
			return false
	return not _stars_only.button_pressed or bool(c.get("favorite", false))


# ---------------------------------------------------------------- the cases

func _refill() -> void:
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	shown = cases.filter(_passes)
	_built = 0
	var left_out: int = shown.filter(func(c): return replays.has(c.id)).size()
	_count.text = "%d %s%s" % [shown.size(), "case" if shown.size() == 1 else "cases", ", %d not counted" % left_out if left_out > 0 else ""]
	_unseen.text = " ".join(PackedStringArray([[damaged, UNREADABLE], [newer, NEWER]].filter(func(x): return x[0] > 0).map(func(x): return x[1][0] if x[0] == 1 else x[1][1] % x[0])))
	_unseen.visible = _unseen.text != ""
	if shown.is_empty() and (not cases.is_empty() or _unseen.text == ""):
		_label(_list, EMPTY if cases.is_empty() else NO_MATCH, 18, "muted")
	_more()


func _more() -> void:
	for c in shown.slice(_built, _built + PAGE):
		_list.add_child(_entry(c))
	_built = mini(_built + PAGE, shown.size())


func _more_if_near_the_end() -> void:
	var bar := _scroll.get_v_scroll_bar()
	if _built < shown.size() and bar.value + bar.page > bar.max_value - 600.0:
		_more()


static func title_of(c: Dictionary) -> String:
	return "%s #%d" % [Record.script_label(c), c.seed]


## How it ended, in the archive's words.
static func ending_of(c: Dictionary) -> String:
	if c.won:
		return "The Demon's host was hanged on day %d. %d of %d good and %s evil lived." % [c.day, c.good_alive, c.good_total,
			"none of the" if c.evil_alive == 0 else "%d of %d" % [c.evil_alive, c.evil_total]]
	var why: String = str(c.get("ending", ""))
	if why.begins_with("Only two"):
		return "Only two townsfolk were left, and the Demon was one of them. It ended on day %d." % c.day
	if why.begins_with("No good"):
		return "No good soul was left. It ended on day %d." % c.day
	return "%s It ended on day %d." % [why, c.day]


## "December 22", with the year once it isn't this one, by the player's own clock.
static func date_of(when: int, now: int = -1) -> String:
	var shift: int = int(Time.get_time_zone_from_system().bias) * 60
	var d: Dictionary = Time.get_date_dict_from_unix_time(when + shift)
	var today: Dictionary = Time.get_date_dict_from_unix_time((now if now >= 0 else int(Time.get_unix_time_from_system())) + shift)
	return "%s %d%s" % [MONTHS[d.month - 1], d.day, "" if d.year == today.year else ", %d" % d.year]


static func fate_of(p: Dictionary) -> String:
	if p.alive:
		return "Lived"
	match str(p.get("death_cause", "")):
		"demon": return "Killed on the %s" % RevealPlan._night(int(p.death_day))
		"martyr": return (RevealPlan.MOMENT_MARTYR % RevealPlan._day(int(p.death_day))).trim_suffix(".")
	return "Hanged on the %s" % RevealPlan._day(int(p.death_day))


func _entry(c: Dictionary) -> Control:
	var s := _sheet(null, 14)
	s.name = "Case_" + str(c.id).validate_node_name()
	s.set_meta("id", c.id)
	var b := _box(s, true, 10)
	var head := _box(b, _tight, 9)
	var left := _box(head, false, 12)
	left.size_flags_horizontal = SIZE_EXPAND_FILL
	var plaque := PanelContainer.new()
	plaque.custom_minimum_size = Vector2(92, 0)
	plaque.size_flags_vertical = SIZE_SHRINK_CENTER
	plaque.add_theme_stylebox_override("panel", UITheme.nine("ui/plaque_gold" if c.won else "ui/plaque_red", 38, [12, 10, 12, 10], [12, 6, 12, 6]))
	left.add_child(plaque)
	_label(plaque, "Won" if c.won else "Lost", 19, "ink" if c.won else "paper", UITheme.plaque_font()).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var text := _box(left, true, 1)
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	var line := _box(text, false, 10)
	line.add_child(_star(c))
	_label(line, title_of(c), 21, "ink", UITheme.plaque_font()).name = "CaseTitle"
	var old: bool = c.get("source", "") == "log"
	for tag in ([OLD_LOG] if old else []) + ([NOT_COUNTED] if replays.has(c.id) else []):
		_label(line, tag, 14, "red").size_flags_vertical = SIZE_SHRINK_CENTER
	_label(text, ending_of(c), 16, "ink").autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(text, "%d townsfolk · %s Storyteller · %s" % [c.people.size(), NewCaseScreen.STORYTELLER_NAMES.get(c.get("storyteller", ""), str(c.get("storyteller", "")).capitalize()), date_of(c.played_at)], 14, "ink_soft")
	if c.get("good_lies", false):
		_label(text, NewCaseScreen.GOOD_LIES_NAME, 14, "ink_soft").name = "GoodLies"
	# Cases finished before scoring, and those read from old logs, have none (Michael, Dec 24).
	if c.has("score"):
		var won := _box(left, true, -6)
		won.name = "Score"
		won.size_flags_vertical = SIZE_SHRINK_CENTER
		_label(won, str(int(c.score.total)), 30, "ink", UITheme.plaque_font()).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label(won, "Score", 14, "ink_soft").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Beside the text, or on a line of their own under it where that's too narrow.
	var strip := _box(head, false, 10)
	strip.alignment = BoxContainer.ALIGNMENT_END
	var again := _button(strip, "Play again", func():
		_leaving = true
		play_requested.emit(c))
	again.name = "PlayAgain"
	again.tooltip_text = preload("res://ui/term_defs.gd").TIPS.archive_play_again
	if c.get("script_kind", "") == "dynamic" and not c.script.is_empty():
		_button(strip, "See the script", _show_script.bind(c)).name = "SeeScript"
	if not old:
		_button(strip, "Watch the reveal", _watch.bind(c)).name = "WatchReveal"
	var more := _button(strip, "", Callable())
	more.name = "Details"
	more.text = "Details ▴" if _open.has(c.id) else "Details ▾"
	more.pressed.connect(func():
		if _open.has(c.id):
			_open.erase(c.id)
			b.get_node("DetailsBody").free()
		else:
			_open[c.id] = true
			_details(b, c)
		more.text = "Details ▴" if _open.has(c.id) else "Details ▾")
	if _open.has(c.id):
		_details(b, c)
	return s


func _star(c: Dictionary) -> Button:
	var star := Button.new()
	star.name = "Star"
	star.flat = true
	star.size_flags_vertical = SIZE_SHRINK_CENTER
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		star.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	star.add_theme_font_size_override("font_size", 20)
	var show_it := func():
		var on: bool = bool(c.get("favorite", false))
		star.text = "★" if on else "☆"
		for col in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			star.add_theme_color_override(col, UITheme.color("border" if on else "ink_soft"))
	show_it.call()
	star.pressed.connect(func():
		if Archive.set_favorite(c.id, not bool(c.get("favorite", false)), dir):
			c["favorite"] = not bool(c.get("favorite", false))
			show_it.call())
	return star


func _details(entry: Node, c: Dictionary) -> void:
	var b := _box(entry, true, 10)
	b.name = "DetailsBody"
	_rule(b)
	var grid := GridContainer.new()
	grid.name = "People"
	grid.columns = 2 if size.x >= 1000.0 else 1
	grid.add_theme_constant_override("h_separation", 26)
	grid.add_theme_constant_override("v_separation", 7)
	b.add_child(grid)
	for p in c.people:
		var team: String = "role_evil_ink" if p.evil else "role_good_ink"
		var r := _box(grid, false, 10)
		r.size_flags_horizontal = SIZE_EXPAND_FILL
		_face(r, p.id, 40, p.alive)
		_icon(r, p.role, 32, team)
		var t := _box(r, true, -3)
		t.size_flags_horizontal = SIZE_EXPAND_FILL
		var names := _box(t, false, 6)
		_label(names, p.name, 17, "ink")
		_label(names, str(p.get("role_text", C.role_name(p.role))) + (" · " + C.secret_name(p.burden) if str(p.get("burden", "")) != "" else ""), 17, team)
		_label(t, fate_of(p), 14, "ink_soft")
		if str(p.get("guess", "")) != "":
			_label(r, "%s %s" % [p.guess, "✓" if p.guess_correct else "✗"], 14, "role_good_ink" if p.guess_correct else "role_evil_ink").size_flags_vertical = SIZE_SHRINK_CENTER
	if not c.get("bluffs", []).is_empty():
		_rule(b)
		var names := {}
		for p in c.people:
			names[p.id] = p.name
		var line := HFlowContainer.new()
		line.name = "Bluffs"
		line.add_theme_constant_override("h_separation", 22)
		b.add_child(line)
		_label(line, "The Demon's bluffs", 18, "red", UITheme.plaque_font()).size_flags_vertical = SIZE_SHRINK_CENTER
		for bluff in c.bluffs:
			var r := _box(line, false, 8)
			_icon(r, bluff.role, 30, "muted" if bluff.used_by.is_empty() else "role_good_ink")
			var t := _box(r, true, -3)
			_label(t, C.role_name(bluff.role), 16, "ink")
			_label(t, "Never used" if bluff.used_by.is_empty() else "Claimed by " + " and ".join(PackedStringArray(bluff.used_by.map(func(id): return names.get(id, id)))), 14, "ink_soft")
	var notes: String = str(c.get("notes", "")).strip_edges()
	if notes != "":
		_rule(b)
		var r := _box(b, false, 18)
		_label(r, "Your notes", 18, "red", UITheme.plaque_font()).size_flags_vertical = SIZE_SHRINK_BEGIN
		var body := _label(r, notes, 15, "ink")
		body.name = "Notes"
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.size_flags_horizontal = SIZE_EXPAND_FILL


func _watch(c: Dictionary) -> void:
	var saved: Dictionary = Archive.reveal(c.id, dir)
	if saved.is_empty():
		_say(REVEAL_LOST)
		return
	var from: Control = get_viewport().gui_get_focus_owner()
	_sheets.hide()
	RevealOverlay.open_saved(self, saved, func():
		_sheets.show()
		if is_instance_valid(from) and from.is_inside_tree():
			from.grab_focus()
		else:
			_back.grab_focus(), reduced_motion)


func _say(words: String) -> void:
	var box := AcceptDialog.new()
	box.title = TITLE
	box.dialog_text = words
	add_child(box)
	box.visibility_changed.connect(func():
		if not box.visible:
			box.queue_free())
	box.popup_centered()


## A Dynamic case's script, on the same sheet as in play.
func _show_script(c: Dictionary) -> void:
	var popup := PopupPanel.new()
	popup.name = "ScriptSheet"
	var sb := StyleBoxFlat.new()
	sb.bg_color = UITheme.color("paper")
	sb.border_color = UITheme.color("border")
	sb.set_border_width_all(2)
	sb.set_content_margin_all(18)
	popup.add_theme_stylebox_override("panel", sb)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	popup.add_child(scroll)
	var box := _box(scroll, true, 10)
	box.size_flags_horizontal = SIZE_EXPAND_FILL
	Roles.build_sheet(box, ScriptDef.from_dict(c.script), c.people.size(), c.minions.size(), null, false, c.get("good_lies", false))
	add_child(popup)
	popup.popup_hide.connect(popup.queue_free)
	popup.popup_centered(Vector2i(mini(920, int(size.x) - 60), mini(820, int(size.y) - 60)))


# ---------------------------------------------------------------- pieces

func _box(parent: Node, vertical: bool, sep: int = 8) -> BoxContainer:
	var b := BoxContainer.new()
	b.vertical = vertical
	b.add_theme_constant_override("separation", sep)
	parent.add_child(b)
	return b


func _label(parent: Node, words: String, points: int, tint: String, font: Font = null) -> Label:
	var l := Label.new()
	l.text = words
	l.add_theme_font_size_override("font_size", points)
	l.add_theme_color_override("font_color", UITheme.color(tint))
	if font != null:
		l.add_theme_font_override("font", font)
	parent.add_child(l)
	return l


func _button(parent: Node, words: String, on: Callable) -> Button:
	var b := Button.new()
	b.text = words
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	if on.is_valid():
		b.pressed.connect(on)
	parent.add_child(b)
	return b


func _sheet(parent: Node, pad: float) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = UITheme.color("paper")
	sb.border_color = UITheme.color("border")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(pad)
	p.add_theme_stylebox_override("panel", sb)
	if parent != null:
		parent.add_child(p)
	return p


func _rule(parent: Node) -> void:
	var r := ColorRect.new()
	r.color = Color(UITheme.color("border"), 0.6)
	r.custom_minimum_size = Vector2(0, 1)
	parent.add_child(r)


func _row(parent: Node, what: String, value: String) -> void:
	var h := _box(parent, false)
	var l := _label(h, what, 16, "ink_soft")
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	_label(h, value, 16, "ink")


func _icon(parent: Node, role: String, px: float, team: String) -> void:
	var ic := TextureRect.new()
	var t = UITheme.tex("ui/roles/" + role, 0.1)
	ic.texture = t if t != null else UITheme.tex("ui/roles/unknown", 0.1)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(px, px)
	ic.size_flags_vertical = SIZE_SHRINK_CENTER
	ic.material = Roles.team_icon_material(UITheme.color(team))
	parent.add_child(ic)


func _face(parent: Node, id: String, px: float, alive: bool) -> void:
	var f := PortraitBadge.new()
	f.custom_minimum_size = Vector2(px, px)
	f.size_flags_vertical = SIZE_SHRINK_CENTER
	f.show_person(id, alive)
	parent.add_child(f)
