## What a new player is told once, in their first real cases (Michael, Dec 26, who wrote or approved every line):
##   - before the first case, if they've never finished or skipped the tutorial: an offer of it, which they can turn down;
##   - minions   at the very start: several kinds are on the script, and which is in play isn't known;
##   - traces    on the first morning after a murder;
##   - burdens   when the player first hears someone claim one;
##   - guess     with the first daily guess.
## No notes on the Ward or Clemency: "the player will see those buttons and the tooltips are pretty clear." Never in the tutorial. Anyone who already
## has cases in Past Cases counts as having seen them all; Settings can bring them back. Each is kept as seen in the profile's progress.cfg, beside
## the first script's "Recommended" (ui/new_case_screen.gd).
extends Node

const PlayerProfile = preload("res://ui/player_profile.gd")
const CaseArchive = preload("res://ui/archive/case_archive.gd")
const GameSettings = preload("res://ui/game_settings.gd")
const UITheme = preload("res://ui/theme.gd")
const NoteFrame = preload("res://ui/note_frame.gd")
const WikiPages = preload("res://ui/wiki/wiki_pages.gd")

const NOTES := ["minions", "traces", "burdens", "guess"]
const TRACES := "When the Demon kills, it always leaves behind a [Trace](guide:traces), which is linked to two or three of the locations in town. Collecting them can help you narrow down Demon candidates. See [Traces](guide:traces) and [Haunts](guide:workplaces_haunts) to learn more."
const BURDENS := "[Burdens](guide:burdens) can make good people look guilty. But evil can claim one too, as an excuse."
const GUESS := "Your guesses don't change the case, but good ones improve your score, even if you lose."
## The first script, for someone who has met the Poisoner in the tutorial.
const MINIONS_STARTER := "This script includes multiple types of minions. There is still only 1 minion in play, but you can't know which type it is. It may be the Poisoner, which you've already seen, or the [Revenant](role:revenant). Read up on its ability so you know how to counter it!"
const MINIONS := "This script includes multiple types of minions. %s%s Read up on each of them in the script, so you know how to counter them!"
const MINIONS_ONE := "Only 1 is in play, and you can't know which type it is."
const MINIONS_MORE := "Only %d are in play, and you can't know which types they are."
const MINIONS_MET := " One may be the Poisoner, which you've already seen."
const OFFER := "New to Vesper's Cross? The tutorial walks you through your first three days, and it's the best place to start."
const OFFER_YES := "Play the tutorial"
const OFFER_NO := "Start this case"

var m
var path: String = PlayerProfile.folder("progress.cfg")
var archive_dir: String = CaseArchive.default_dir()
## Headless runs (tests, tools) show nothing and write nothing unless a test turns this on.
var on: bool = DisplayServer.get_name() != "headless"
var _known := {}             # what the file says, read once: check() runs at every refresh
var queue: Array = []        # the notes waiting their turn, by name; the first is on screen
var panel: PanelContainer
var _text: RichTextLabel
var _frame: StyleBoxFlat
var _shown := ""

func _init(main = null) -> void:
	name = "FirstCase"
	m = main

# ---------------------------------------------------------------- what's been seen

func _load() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(path)
	if not cfg.has_section("notes"):
		var veteran: bool = not CaseArchive.list(archive_dir).cases.is_empty()
		for n in NOTES + ["offer"]:
			cfg.set_value("notes", n, veteran)
		_save(cfg)
	return cfg

func _save(cfg: ConfigFile) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	cfg.save(path)

func _read(section: String, key: String) -> bool:
	var k: String = section + "/" + key
	if not _known.has(k):
		_known[k] = bool(_load().get_value(section, key, false))
	return _known[k]

func seen(note: String) -> bool:
	return not on or _read("notes", note)

func _mark(section: String, key: String) -> void:
	if not on:
		return
	var cfg := _load()   # afresh: the New Case screen keeps things in the same file
	cfg.set_value(section, key, true)
	_save(cfg)
	_known.clear()

## Settings: every note may come up again, each at its own moment.
func show_again() -> void:
	if not on:
		return
	var cfg := _load()
	for n in NOTES:
		cfg.set_value("notes", n, false)
	_save(cfg)
	_known.clear()

## The tutorial's third day: the player knows Howell was the Poisoner. Someone who skipped it doesn't.
func met_poisoner() -> void:
	_mark("tutorial", "met_poisoner")

# ---------------------------------------------------------------- the offer of the tutorial

## Before a case starts: true if the offer has gone up, and `start` will run if it's turned down. Closing it any other way leaves them on the setup
## page, to be asked again.
func offer_tutorial(start: Callable) -> bool:
	if seen("offer") or GameSettings.tutorial_seen():
		return false
	var popup := PopupPanel.new()
	popup.name = "TutorialOffer"
	popup.theme = m.theme
	popup.add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("popup"), UITheme.color("accent"), 2, 8, 18))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	box.custom_minimum_size.x = 460
	popup.add_child(box)
	var words := Label.new()
	words.text = OFFER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.custom_minimum_size.x = 460
	words.add_theme_font_size_override("font_size", 20)
	box.add_child(words)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var no := _button(row, OFFER_NO, func():
		_mark("notes", "offer")
		popup.hide()
		start.call())
	no.name = "StartCase"
	var yes := _button(row, OFFER_YES, func():
		popup.hide()
		m.new_case_screen.hide()
		m.start_tutorial())
	yes.name = "PlayTutorial"
	m.add_child(popup)
	popup.popup_hide.connect(popup.queue_free, CONNECT_ONE_SHOT)
	popup.popup_centered()
	yes.grab_focus()
	return true

func _button(parent: Control, text: String, press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(press)
	parent.add_child(b)
	return b

# ---------------------------------------------------------------- the notes

## The main screen calls this whenever it refreshes: puts up whatever has come due, and keeps the window clear of the buttons.
func check() -> void:
	if not on or m == null or m.g == null:
		return
	if not _real_case():
		clear()
		return
	for n in ["minions", "traces", "burdens"]:
		if not n in queue and _due(n) and not seen(n):
			queue.append(n)
	_show()

func clear() -> void:
	queue.clear()
	_shown = ""
	if panel != null:
		panel.hide()

func _real_case() -> bool:
	return m._case_override.is_empty() and m.g.w.scripted.is_empty()

## What each is waiting for, cheapest first: this runs at every refresh.
func _due(note: String) -> bool:
	var w = m.g.w
	match note:
		"minions":
			return w.day == 1 and m.g.state == "day" and minions_text() != ""
		"traces":
			return m.g.state == "day" and w.npcs.any(func(n): return n.death_cause == "demon")
		"burdens":
			var Roles = preload("res://ui/main_roles.gd")
			return w.case_script != null and w.case_script.secrets.any(func(k): return not Roles.burden_claimers(w, k).is_empty())
	return false

## "" when the script has one kind of Minion, or none: there's nothing to tell apart.
func minions_text() -> String:
	var w = m.g.w
	if w.case_script == null or w.case_script.minions.size() < 2:
		return ""
	var in_play: int = (w.initial_minion_ids if not w.initial_minion_ids.is_empty() else w.minion_ids).size()
	var met: bool = "poisoner" in w.case_script.minions and _read("tutorial", "met_poisoner")
	if met and w.case_script.is_starter():
		return MINIONS_STARTER
	return MINIONS % [MINIONS_ONE if in_play == 1 else MINIONS_MORE % in_play, MINIONS_MET if met else ""]

func words(note: String) -> String:
	return {"minions": minions_text(), "traces": TRACES, "burdens": BURDENS, "guess": GUESS}.get(note, "")

## The first daily guess is up: its note goes with it, and with it goes away.
func guess_opened() -> void:
	if on and _real_case() and not seen("guess") and not "guess" in queue:
		queue.push_front("guess")
		_show()

func guess_closed() -> void:
	if "guess" in queue:
		_mark("notes", "guess")
		queue.erase("guess")
		_show()

## Nothing goes over a cutscene, the reveal, the New Case screen or the title, or gives away what someone is still saying.
func _held() -> bool:
	if queue[0] == "guess":
		return not m.daily_guess_open
	return m.pacing_open or m.daily_guess_open or m.has_node("GrimReveal") or m.new_case_screen.visible or m.title_screen.visible or m.case_view.visible \
		or NoteFrame.speaking(m) or m.g.meeting_streaming() or m.meeting_view.presenting()

func _show() -> void:
	if queue.is_empty() or _held():
		if panel != null:
			panel.hide()
		return
	_build()
	if _shown != queue[0]:
		_shown = queue[0]
		_write(words(_shown))
		NoteFrame.light_up(panel, _frame, bool(m.reduced_motion))
	panel.show()
	panel.reset_size()
	_place.call_deferred()

func _next() -> void:
	if queue.is_empty():
		return
	_mark("notes", queue.pop_front())
	_shown = ""
	_show()

func _build() -> void:
	if panel != null:
		return
	var layer := CanvasLayer.new()
	layer.layer = 31
	add_child(layer)
	panel = PanelContainer.new()
	panel.name = "FirstCaseNote"
	panel.theme = m.theme
	panel.custom_minimum_size.x = NoteFrame.WIDTH
	_frame = NoteFrame.frame()
	panel.add_theme_stylebox_override("panel", _frame)
	layer.add_child(panel)
	var parts: Dictionary = NoteFrame.fill(panel, "Tutorial")
	_text = NoteFrame.note_text()
	_text.name = "NoteText"
	_text.meta_underlined = true
	_text.meta_clicked.connect(func(id): m.open_field_manual(str(id)))
	parts.col.add_child(_text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	parts.col.add_child(row)
	_button(row, "Continue", _next).name = "NoteContinue"
	panel.get_viewport().size_changed.connect(_place)

## `[Traces](guide:traces)` opens that page of the Diabologue.
func _write(s: String) -> void:
	_text.clear()
	var i := 0
	for link in RegEx.create_from_string("\\[([^\\]]+)\\]\\(([^)]+)\\)").search_all(s):
		_text.add_text(s.substr(i, link.get_start() - i))
		_text.push_meta(link.get_string(2))
		_text.push_color(UITheme.color("accent"))
		_text.add_text(link.get_string(1))
		_text.pop()
		_text.pop()
		i = link.get_end()
	_text.add_text(s.substr(i))

func _place() -> void:
	if panel == null or not panel.visible:
		return
	var vp: Vector2 = panel.get_viewport_rect().size
	var sz: Vector2 = panel.size
	var home: Vector2 = NoteFrame.town_corner(m, sz)
	if _shown == "guess" or home == Vector2.INF:
		home = Vector2((vp.x - sz.x) * 0.5, vp.y - sz.y - 24.0)   # under the guess window
		panel.position = home
		return
	panel.position = NoteFrame.clear_of(home, sz, NoteFrame.live_buttons(m), vp)

func _process(_delta: float) -> void:
	if preload("res://ui/worker_guard.gd").running():
		return
	# Something has finished (a speech, a cutscene) without a refresh.
	if not queue.is_empty() and panel != null and m != null and m.g != null and panel.visible == _held():
		_show()
	elif not queue.is_empty() and panel == null and not _held():
		_show()
