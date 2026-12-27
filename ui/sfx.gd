## Interface sounds (docs/audio/sfx_catalog.md §2; clips chosen by Michael, Dec 19). Five kinds
## cover every control, so each control sounds like one family rather than having its own sound:
##   tap     any ordinary button, tab, menu item or toggle (Michael picked a light wooden tick:
##           "the thuds are a little heavy for an every-click sound")
##   choose  picking one of several: a button inside the action pane's picker menu
##   commit  an action that spends something or can't be taken back (Vote, Ward, Clemency, Start,
##           Nominate, a confirmation's OK)
##   refuse  a greyed-out button pressed
##   open / close  a window or popup appearing or going away (two turns of one page; the close
##           is quieter, Michael, Dec 19)
## And the case board's paper sounds (catalog §3; clips chosen by Michael, Dec 19), cued by the
## board and the Workshop with `Sfx.cue(node, kind)`, except picking up and dropping a card,
## which follow any card drag here:
##   pin       new evidence lands on the board (a card set down, then a tack)
##   pickup / drop  a card dragged off the board, and let go (unless it went into the Workshop)
##   workshop  a card put into the Workshop (a paper slide Michael cut from Old_book)
##   link      two Workshop cards linked: the board's tack, in place of a knot tied (Michael, Dec 26)
##   cut       a string cut on the board: one snap of a pair of scissors (Michael, Dec 26)
##   file      a case filed (the wax seal pressed)
## And the phase bells (catalog §5; Michael, Dec 19), played as their headline appears:
##   dawn      "Day N Dawns": a distant rooster, a pause, then one stroke of the church bell
##   meeting   the town meeting called: the church bell's first stroke, a double ring, fading
##   nightfall "Night N Falls": one deep stroke, the only single deep stroke in the game
##   ward      a door warded at night (chalk on wood: Michael picked the chalk on a board)
##   afternoon "Day N, Afternoon": town birdsong swelling in and away (Michael, Dec 19)
##   evening   "Day N, Evening": crickets underneath, a crow calling two seconds in
## And the town meeting (catalog §6; clips chosen by Michael, Dec 20): a staff struck on boards
## rather than a gavel, and no gasps.
##   staff     the meeting opens and closes: three slow strikes
##   nominate  a nomination: one strike
##   block     someone goes on the block: two quick strikes
##   vote      each vote to execute as the count goes round: a coin's clink
##   clemency  Clemency invoked: a bell
##   crowd     the gathered town's murmur, looping very quietly while the meeting is on screen
## And the execution and the night's reveal (catalog §7; Michael, Dec 20), cued by
## ui/pacing/cutscene_sounds.gd: wheel_click, wheel_stop, whoosh, kill, nokill, tear (a pool),
## hang_drop (the rope pulling tight and the trapdoor) and toll (the execution's bell, which
## stands in for the nightfall bell that follows it, so the deep stroke isn't heard twice).
## And the end of a case (catalog §7; Michael, Dec 20):
##   won / lost  the "Victory" / "Defeat" headline: the quick bell rung twice through over a small
##               crowd's cheer; or wind and crows, one crow's call, and the deep bell far away
##   grim_open   the grimoire reveal opens: a book thumped open (a staff's thump)
##   grim_page   each person's page turned
##   grim_deal   each role card dealt off the deck
##   grim_stamp  each alignment seal stamped down
## And the town (catalog §4; Michael, Dec 20):
##   walk_dirt / walk_wood / walk_stone  five footsteps, fading, as you arrive somewhere: dirt for
##               Chapel Hill and the Market, wood for the Docks, stone for the Square
##   lookout     keeping a lookout: a lantern's shutter, then an exhale (Michael, Dec 20)
##   sleep       sleeping: a candle blown out, its low pop filtered away
##   rebuff      a ward holds: the pitchfork's bump with glass ringing over it
##   search      rummaging, as you search a place. A found trace has no sound of its own yet: the
##               coin and the marble "don't fit a lot of the traces" (Michael, Dec 20)
## The bells ring long, so they play on a player of their own and a click never cuts them off.
## Hooks itself onto every button and window as they enter the tree, so call sites only say
## which kind a button is when it isn't a tap: `Sfx.mark(button, "commit")`, or mark a container
## so that every button inside it is that kind (`Sfx.mark_children(popup, "choose")`).
## Hover makes no sound. Settings live in user://settings.cfg [audio] (sfx_enabled,
## sfx_volume_db) and play through a "UI" bus. Headless runs stay silent and hook nothing.
extends Node

const STREAMS := {
	"tap": "res://assets/audio/sfx/ui_tap.wav",
	"choose": "res://assets/audio/sfx/ui_choose.wav",
	"commit": "res://assets/audio/sfx/ui_commit.wav",
	"refuse": "res://assets/audio/sfx/ui_refuse.wav",
	"open": "res://assets/audio/sfx/ui_open.wav",
	"close": "res://assets/audio/sfx/ui_close.wav",
	"pin": "res://assets/audio/sfx/board_pin.wav",
	"pickup": "res://assets/audio/sfx/board_pickup.wav",
	"drop": "res://assets/audio/sfx/board_drop.wav",
	"workshop": "res://assets/audio/sfx/board_workshop.wav",
	"link": "res://assets/audio/sfx/board_pin.wav",
	"cut": "res://assets/audio/sfx/board_cut.wav",
	"file": "res://assets/audio/sfx/board_file.wav",
	"dawn": "res://assets/audio/sfx/phase_dawn.ogg",
	"meeting": "res://assets/audio/sfx/phase_meeting.ogg",
	"nightfall": "res://assets/audio/sfx/phase_nightfall.ogg",
	"ward": "res://assets/audio/sfx/night_ward.wav",
	"afternoon": "res://assets/audio/sfx/phase_afternoon.ogg",
	"evening": "res://assets/audio/sfx/phase_evening.ogg",
	"staff": "res://assets/audio/sfx/meet_staff_open.wav",
	"nominate": "res://assets/audio/sfx/meet_nominate.wav",
	"block": "res://assets/audio/sfx/meet_block.wav",
	"vote": "res://assets/audio/sfx/meet_vote.wav",
	"clemency": "res://assets/audio/sfx/meet_clemency.wav",
	"crowd": "res://assets/audio/sfx/meet_crowd_loop.ogg",
	"wheel_click": "res://assets/audio/sfx/cut_wheel_click.wav",
	"wheel_stop": "res://assets/audio/sfx/cut_wheel_click.wav",
	"whoosh": "res://assets/audio/sfx/cut_whoosh.wav",
	"kill": "res://assets/audio/sfx/cut_kill.wav",
	"nokill": "res://assets/audio/sfx/cut_nokill.wav",
	"hang_drop": "res://assets/audio/sfx/cut_hang_drop.wav",
	"toll": "res://assets/audio/sfx/phase_nightfall.ogg",
	"won": "res://assets/audio/sfx/end_won.ogg",
	"lost": "res://assets/audio/sfx/end_lost.ogg",
	"grim_open": "res://assets/audio/sfx/grim_open.wav",
	"grim_page": "res://assets/audio/sfx/grim_page.wav",
	"grim_deal": "res://assets/audio/sfx/grim_deal.wav",
	"grim_stamp": "res://assets/audio/sfx/grim_stamp.wav",
	"walk_dirt": "res://assets/audio/sfx/town_walk_dirt.wav",
	"walk_wood": "res://assets/audio/sfx/town_walk_wood.wav",
	"walk_stone": "res://assets/audio/sfx/town_walk_stone.wav",
	"search": "res://assets/audio/sfx/town_search.wav",
	"lookout": "res://assets/audio/sfx/night_lookout.wav",
	"sleep": "res://assets/audio/sfx/night_sleep.wav",
	"rebuff": "res://assets/audio/sfx/cut_rebuff.wav",
	# A pool: each tear draws one of five (Michael dropped one that "sounds a bit like a fold").
	"tear": ["res://assets/audio/sfx/cut_tear_1.wav", "res://assets/audio/sfx/cut_tear_2.wav",
		"res://assets/audio/sfx/cut_tear_3.wav", "res://assets/audio/sfx/cut_tear_4.wav",
		"res://assets/audio/sfx/cut_tear_5.wav"],
}
## The Demon's kill rips the portrait seven times in a flurry, overlapping, so its tears draw
## from the same pool, played softer.
const ALIASES := {"tear_fast": "tear"}
## The kinds that loop until stopped (set_loop), on the loop player.
const LOOPS := ["crowd"]
## Seconds a loop takes to fade in and out.
const LOOP_FADE := 1.5
## The kinds that ring for seconds: each takes the bell player, which a later bell replaces.
const BELLS := ["dawn", "meeting", "nightfall", "afternoon", "evening", "toll", "hang_drop", "kill", "won", "lost"]
## Each clip is stored peaking at -3 dB; these set how loud each kind sits against the others.
## The catalog's rule: quiet by default, the weightier sounds a little louder, and a close
## quieter than its open (Michael, Dec 19: "page_2 needs to be toned down a little").
const GAIN_DB := {"tap": -6.0, "choose": -4.0, "commit": -2.0, "refuse": -5.0, "open": -6.0, "close": -11.0,
	# The drop is softer than the pin (catalog §3), and Michael found the card deal "a bit too
	# strong" for it (Dec 19). The filed case's seal is the most satisfying commit.
	"pin": -4.0, "pickup": -6.0, "drop": -10.0, "workshop": -5.0, "link": -4.0, "cut": -7.0, "file": -1.0,
	"dawn": -4.0, "meeting": -4.0, "nightfall": -3.0, "ward": -5.0,
	# The birdsong is dense, so it sits well under the bells (Michael, Dec 19: "a lot louder
	# than some of the other sounds"): about as loud as the nightfall bell.
	"afternoon": -10.0, "evening": -7.0,
	# The crowd is "very subtle and low volume" (Michael, Dec 20).
	"staff": -4.0, "nominate": -4.0, "block": -3.0, "vote": -6.0, "clemency": -6.0, "crowd": -26.0,
	# The wheel ticks quietly and lands its last click hard (catalog §7).
	"wheel_click": -12.0, "wheel_stop": -4.0, "whoosh": -6.0, "kill": -2.0, "nokill": -5.0,
	"tear": -4.0, "tear_fast": -10.0, "hang_drop": -3.0, "toll": -3.0,
	"won": -3.0, "lost": -3.0, "grim_open": -4.0, "grim_page": -4.0, "grim_deal": -12.0, "grim_stamp": -3.0,
	"walk_dirt": -8.0, "walk_wood": -8.0, "walk_stone": -8.0, "search": -6.0,
	"lookout": -5.0, "sleep": -6.0, "rebuff": -4.0}
## The ground underfoot in each block (Michael, Dec 20).
const GROUND := {"square": "walk_stone", "market": "walk_dirt", "hill": "walk_dirt", "docks": "walk_wood"}
const BUS := "UI"
const SETTINGS_PATH := "user://settings.cfg"
const DEFAULT_VOLUME_DB := -6.0
## A double-click doesn't play twice (catalog §2: about 40 ms per sound).
const COOLDOWN_MS := 40
## A window opening or closing in the same moment as a button press replaces the press's sound
## (opening a menu plays the page, not tick-and-page), and a choice that closes its menu plays
## only the choice.
const OVERLAP_MS := 120
## Pitch varies a little so repeats don't sound mechanical (catalog: ±4%); toggles go up for on
## and down for off.
const PITCH_JITTER := 0.04
const TOGGLE_PITCH := 0.06
const META := "sfx"            # on a control: its kind ("none" for silent)
const META_CHILDREN := "sfx_children"   # on a container or window: the kind of buttons inside it
const META_WINDOW := "sfx_window"   # on a window: "none" keeps its opening and closing silent
const VOICES := 4

var enabled: bool = true
var volume_db: float = DEFAULT_VOLUME_DB
var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _last_ms := {}   # kind -> Time.get_ticks_msec() of its last play
var _last_press := {"ms": -100000, "player": null, "kind": ""}
var _last_open_ms := -100000
var _card_drag := false
var _tolled := false
## COOLDOWN_MS, unless a test sets it to 0 to play frames faster than real time.
var cooldown_ms: int = COOLDOWN_MS
var _bell: AudioStreamPlayer
var _loop: AudioStreamPlayer
var _loop_kind := ""
var _loop_tween: Tween
var _rng := RandomNumberGenerator.new()
## Every kind played, in order, for tests (tools/test_ui_sfx.gd); kept to the last 64.
var played: Array[String] = []


## Marks a control with its kind; returns it so a call site can wrap the constructor.
static func mark(node: Node, kind: String) -> Node:
	node.set_meta(META, kind)
	return node


## Every button inside `node` gets `kind`, unless it is marked itself.
static func mark_children(node: Node, kind: String) -> Node:
	node.set_meta(META_CHILDREN, kind)
	return node


## Plays `kind` from anywhere in the tree (the board and the Workshop cue their own sounds).
## Silent when the player isn't running (headless, or no UISounds autoload).
static func cue(from: Node, kind: String, pitch: float = 1.0, scheduled: bool = false) -> void:
	if from == null or not from.is_inside_tree():
		return
	var player: Node = from.get_tree().root.get_node_or_null("UISounds")
	if player != null:
		player.play(kind, pitch, scheduled)


## Starts or stops a loop from anywhere in the tree (the meeting's crowd). Silent without the
## player, like cue.
static func set_loop(from: Node, kind: String, on: bool) -> void:
	if from == null or not from.is_inside_tree():
		return
	var player: Node = from.get_tree().root.get_node_or_null("UISounds")
	if player != null:
		player.loop(kind, on)


## Whether a drag carries board cards: the case board, the card lists and the deduction tray
## all hand over {"cards": [...]}, and a deduction dragged to be pinned {"pin": n}.
static func is_card_drag(data) -> bool:
	return data is Dictionary and (data.has("cards") or data.has("pin"))


## The kind a button plays when pressed: its own mark, else the nearest container's, else a tap.
static func kind_for(button: Node) -> String:
	if button.has_meta(META):
		return str(button.get_meta(META))
	var n: Node = button.get_parent()
	while n != null:
		if n.has_meta(META_CHILDREN):
			return str(n.get_meta(META_CHILDREN))
		n = n.get_parent()
	return "tap"


## Whether a window's appearing and going away make a sound. Dropdown and context menus
## (PopupMenu) only tick for the item chosen, and tooltips are silent.
static func window_sounds(win: Window) -> bool:
	if win is PopupMenu or win.get_class() == "TooltipPanel":
		return false
	return str(win.get_meta(META_WINDOW, "")) != "none"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() == "headless":
		return
	_load_settings()
	_ensure_bus()
	arm()


## Loads the clips and hooks the tree. Runs at launch outside headless; a test calls it itself.
func arm() -> void:
	for kind in STREAMS:
		if STREAMS[kind] is Array:
			var pool: Array = []
			for path in STREAMS[kind]:
				var ps := load(path) as AudioStream
				if ps != null:
					pool.append(ps)
			if not pool.is_empty():
				_streams[kind] = pool
			continue
		var s := load(STREAMS[kind]) as AudioStream
		if s != null:
			_streams[kind] = s
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = BUS
		add_child(p)
		_players.append(p)
	_bell = AudioStreamPlayer.new()
	_bell.bus = BUS
	add_child(_bell)
	_loop = AudioStreamPlayer.new()
	_loop.bus = BUS
	add_child(_loop)
	for kind in LOOPS:
		if _streams.has(kind) and "loop" in _streams[kind]:
			_streams[kind].loop = true
	get_tree().node_added.connect(_hook)
	for n in get_tree().root.find_children("*", "", true, false):
		_hook(n)


func _hook(n: Node) -> void:
	if n is BaseButton:
		var b := n as BaseButton
		if b.toggle_mode:
			b.toggled.connect(func(on: bool): _press(kind_for(b), 1.0 + (TOGGLE_PITCH if on else -TOGGLE_PITCH)))
		else:
			b.pressed.connect(func(): _press(kind_for(b)))
		b.gui_input.connect(func(e: InputEvent): _refused(b, e))
	elif n is PopupMenu:
		(n as PopupMenu).id_pressed.connect(func(_id): _press("tap"))
	if n is Window:
		var w := n as Window
		if window_sounds(w):
			w.visibility_changed.connect(func(): _window_changed(w))
	elif n is TabBar:
		(n as TabBar).tab_clicked.connect(func(_i): _press("tap"))


## Picking up and letting go of a card (every node hears a drag begin and end). Dropped into
## the Workshop, the Workshop's slide has already played, so the drop doesn't follow it.
func _notification(what: int) -> void:
	if _players.is_empty():
		return
	if what == NOTIFICATION_DRAG_BEGIN:
		_card_drag = is_card_drag(get_viewport().gui_get_drag_data())
		if _card_drag:
			play("pickup")
	elif what == NOTIFICATION_DRAG_END and _card_drag:
		_card_drag = false
		if not _recent(int(_last_ms.get("workshop", -100000))):
			play("drop")


## A greyed-out button gets no `pressed`, so its click is caught here.
func _refused(b: BaseButton, e: InputEvent) -> void:
	if b.disabled and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_press("refuse")


func _window_changed(w: Window) -> void:
	if w.visible:
		w.set_meta("_sfx_shown", true)
		# The button that opened this window was only a tap: the page replaces it. Its handler
		# may run before or after this one (call sites connect `pressed` before the hook does).
		if _recent(_last_press.ms) and _last_press.kind == "tap" and is_instance_valid(_last_press.player):
			(_last_press.player as AudioStreamPlayer).stop()
		_last_open_ms = Time.get_ticks_msec()
		play("open")
	elif w.get_meta("_sfx_shown", false):
		w.set_meta("_sfx_shown", false)
		# Decided once this input has been handled: a choice or commit that closed its menu has
		# already been heard, whichever handler ran first.
		_maybe_close.call_deferred(Time.get_ticks_msec())


func _maybe_close(hidden_ms: int) -> void:
	if int(_last_press.ms) >= hidden_ms - OVERLAP_MS:
		return
	play("close")


func _recent(ms: int) -> bool:
	return Time.get_ticks_msec() - ms < OVERLAP_MS


func _press(kind: String, pitch: float = 1.0) -> void:
	if kind == "none":
		return   # silent, and leaves a closing window its page (the menu's ✕ Close)
	if kind == "tap" and _recent(_last_open_ms):
		_last_press = {"ms": Time.get_ticks_msec(), "player": null, "kind": kind}
		return   # the window this opened already played its page
	var p := play(kind, pitch)
	_last_press = {"ms": Time.get_ticks_msec(), "player": p, "kind": kind}


## Plays one kind now; returns the player, or null when silent (off, unknown, in cooldown).
## `scheduled`: an animation's own beat (a tear, a wheel's tick), which skips the double-click
## cooldown, since its timing is the animation's and close beats are meant (Codex on #1136).
func play(kind: String, pitch: float = 1.0, scheduled: bool = false) -> AudioStreamPlayer:
	if not enabled or kind == "none" or not _streams.has(ALIASES.get(kind, kind)) or _players.is_empty():
		return null
	var now := Time.get_ticks_msec()
	if not scheduled and now - int(_last_ms.get(kind, -100000)) < cooldown_ms:
		return null
	# The execution's toll is the deep stroke; the nightfall that follows it doesn't ring again.
	if kind == "toll":
		_tolled = true
	elif kind == "nightfall" and _tolled:
		_tolled = false
		return null
	elif kind in ["dawn", "meeting", "afternoon", "evening"]:
		_tolled = false
	_last_ms[kind] = now
	played.append(kind)
	if played.size() > 64:
		played.pop_front()
	var stream = _streams[ALIASES.get(kind, kind)]
	var p := _bell if kind in BELLS and _bell != null else _players[_next]
	if p != _bell:
		_next = (_next + 1) % _players.size()
	p.stream = stream.pick_random() if stream is Array else stream
	p.volume_db = float(GAIN_DB.get(kind, 0.0))
	p.pitch_scale = pitch if p == _bell else pitch * (1.0 + _rng.randf_range(-PITCH_JITTER, PITCH_JITTER))
	p.play()
	return p


## A loop fades in when turned on and out when turned off. Turning on the one already playing
## changes nothing, so a caller can say so on every refresh.
func loop(kind: String, on: bool) -> void:
	if _loop == null:
		return
	var wanted: bool = on and enabled and _streams.has(kind)
	if wanted == (_loop_kind == kind):
		return
	if _loop_tween != null and _loop_tween.is_valid():
		_loop_tween.kill()
	_loop_tween = create_tween()
	if wanted:
		_loop_kind = kind
		_loop.stream = _streams[kind]
		_loop.volume_db = -60.0
		_loop.play()
		_loop_tween.tween_property(_loop, "volume_db", float(GAIN_DB.get(kind, 0.0)), LOOP_FADE)
		played.append(kind)
	else:
		_loop_kind = ""
		_loop_tween.tween_property(_loop, "volume_db", -60.0, LOOP_FADE)
		_loop_tween.tween_callback(_loop.stop)


func set_volume_db(db: float) -> void:
	volume_db = db
	var idx := AudioServer.get_bus_index(BUS)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, db)
	_save_settings()


func set_enabled(on: bool) -> void:
	enabled = on
	if not on:
		for p in _players:
			p.stop()
		if _bell != null:
			_bell.stop()   # a ringing bell stops too (Codex on #1129)
		if _loop != null:
			_loop.stop()
			_loop_kind = ""
	_save_settings()


func _ensure_bus() -> void:
	if AudioServer.get_bus_index(BUS) >= 0:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, BUS)
	AudioServer.set_bus_send(idx, "Master")
	AudioServer.set_bus_volume_db(idx, volume_db)


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		enabled = bool(cfg.get_value("audio", "sfx_enabled", true))
		volume_db = float(cfg.get_value("audio", "sfx_volume_db", DEFAULT_VOLUME_DB))


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)  # keep the music's keys and the other sections
	cfg.set_value("audio", "sfx_enabled", enabled)
	cfg.set_value("audio", "sfx_volume_db", volume_db)
	cfg.save(SETTINGS_PATH)
