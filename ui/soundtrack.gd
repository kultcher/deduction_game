## The music (Nov 8, with Michael; widened Dec 20). Three moods, each on its own screen:
##   title  the title screen: "A Dragon's Lullaby" (Scott Buckley), looping
##   play   a case in progress: a shuffled playlist of whole tracks, the two "Whispers in the Town
##          Square" (Google Flow) kept in it beside Scott Buckley's and Alexander Nakarada's
##          (Michael, Dec 20)
##   end    the grimoire reveal at a case's end: "Katabasis I" (Scott Buckley), trimmed at its
##          quiet dip around 3:36 and faded (Michael: "can trim Katabasis if you can find a good
##          spot"), looping
## The title screen and the reveal say which mood they want (`Soundtrack.mood(node, "title")`);
## changing mood crossfades. Within the playlist, the next track starts a few seconds before the
## current one ends, so they overlap through the tail instead of leaving a gap. Every track is
## levelled to one loudness (Michael, Dec 20: "level them"), from each file's measured loudness,
## so none jumps out. Volume lives in user://settings.cfg under [audio] (music_volume_db,
## music_enabled) on a "Music" bus. Headless runs (tests, sweeps, golden captures) stay silent
## and never load the streams.
extends Node

const TITLE_TRACK := "res://assets/audio/music/title_dragons_lullaby.ogg"
const END_TRACK := "res://assets/audio/music/end_katabasis_i.ogg"
## The playlist during a case, shuffled.
const TRACKS: Array[String] = [
	"res://assets/audio/music/town_square_a.ogg",
	"res://assets/audio/music/town_square_b.ogg",
	"res://assets/audio/music/play_the_spaces_between.ogg",
	"res://assets/audio/music/play_village_ambiance.ogg",
	"res://assets/audio/music/play_intervention.ogg",
	"res://assets/audio/music/play_sanctuary.ogg",
	"res://assets/audio/music/play_echoes.ogg",
]
## Each file's integrated loudness (EBU R128, measured Dec 20), to level them to TARGET_LUFS.
const LOUDNESS := {
	"res://assets/audio/music/title_dragons_lullaby.ogg": -14.5,
	"res://assets/audio/music/end_katabasis_i.ogg": -17.9,
	"res://assets/audio/music/town_square_a.ogg": -14.5,
	"res://assets/audio/music/town_square_b.ogg": -14.0,
	"res://assets/audio/music/play_the_spaces_between.ogg": -20.9,
	"res://assets/audio/music/play_village_ambiance.ogg": -18.1,
	"res://assets/audio/music/play_intervention.ogg": -14.7,
	"res://assets/audio/music/play_sanctuary.ogg": -14.8,
	"res://assets/audio/music/play_echoes.ogg": -15.3,
}
const TARGET_LUFS := -16.0
## A quiet track is raised at most this far, so its own peaks don't clip.
const MAX_LIFT_DB := 4.0
const BUS := "Music"
const SETTINGS_PATH := "user://settings.cfg"
const DEFAULT_VOLUME_DB := -10.0
## Seconds of overlap: the next playlist track starts while the current one is in its tail.
const OVERLAP := 6.0
## Fade-in at launch so the music doesn't start at full volume.
const LAUNCH_FADE := 3.0
## Seconds to cross from one mood to the next.
const MOOD_FADE := 2.0
## With nobody asking for a mood this soon after launch (no title screen), the playlist starts.
const DEFAULT_AFTER := 0.4

var enabled: bool = true
var volume_db: float = DEFAULT_VOLUME_DB
var players: Array[AudioStreamPlayer] = []
var current: int = -1   # index into players of the one now leading
var track: int = -1     # index into TRACKS of the leading playlist track (-1 for title or end)
var mood_now: String = ""
var _order: Array = []  # the shuffled playlist still to play
var _wanted: String = ""  # a mood asked for this frame, applied at its end
## Each player's running fade, so reusing a player cancels a fade-out (and its stop) still running
## on it; otherwise a quick title → play → title would stop the new title track (Codex on #1152).
var _fades: Array = [null, null]
var _rng := RandomNumberGenerator.new()   # presentation only; never the game's


## The mood a screen wants, from anywhere in the tree. Silent without the player.
static func mood(from: Node, m: String) -> void:
	if from == null or not from.is_inside_tree():
		return
	var s: Node = from.get_tree().root.get_node_or_null("Soundtrack")
	if s != null and s.has_method("set_mood"):
		s.set_mood(m)


## The gain that levels a track to TARGET_LUFS (raising a quiet one by at most MAX_LIFT_DB).
static func level_db(path: String) -> float:
	return minf(TARGET_LUFS - float(LOUDNESS.get(path, TARGET_LUFS)), MAX_LIFT_DB)


## The next playlist position, wrapping (kept for the playlist's own tests).
static func next_track(i: int, count: int) -> int:
	return (i + 1) % count


static func should_start_next(position: float, length: float, overlap: float) -> bool:
	return length > 0.0 and position >= length - overlap


## A shuffled pass through the playlist that never starts with the track just played.
static func shuffled(count: int, last: int, rng: RandomNumberGenerator) -> Array:
	var order: Array = range(count)
	for i in range(count - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var t = order[i]
		order[i] = order[j]
		order[j] = t
	if count > 1 and order[0] == last:
		var t2 = order[0]
		order[0] = order[1]
		order[1] = t2
	return order


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() == "headless":
		set_process(false)
		return
	_rng.randomize()
	_load_settings()
	_ensure_bus()
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = BUS
		add_child(p)
		players.append(p)
	var tw := create_tween()
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS), -60.0)
	tw.tween_method(_set_bus_db, -60.0, volume_db, LAUNCH_FADE)
	get_tree().create_timer(DEFAULT_AFTER).timeout.connect(func():
		if mood_now == "":
			set_mood("play"))


## Crossfades to `m` ("title", "play" or "end"); asking for the mood already playing does nothing.
## Requests in one frame coalesce and the last wins, so closing the reveal straight onto the title
## screen ("play" then "title") doesn't start a playlist track only to fade it out again.
func set_mood(m: String) -> void:
	var pending := _wanted != ""
	_wanted = m
	if not pending:
		call_deferred("_apply_mood")


func _apply_mood() -> void:
	var m := _wanted
	_wanted = ""
	if m == "" or m == mood_now:
		return
	mood_now = m
	if players.is_empty() or not enabled:
		return
	_fade_out_current()
	_next_in_mood(MOOD_FADE)
	set_process(true)


func _fade_out_current() -> void:
	if current < 0:
		return
	var p := players[current]
	if p.playing:
		var tw := _fade(current)
		tw.tween_property(p, "volume_db", -60.0, MOOD_FADE)
		tw.tween_callback(p.stop)


## A fresh fade for player `i`, cancelling the one already running on it.
func _fade(i: int) -> Tween:
	var old: Tween = _fades[i]
	if old != null and old.is_valid():
		old.kill()
	var tw := create_tween()
	_fades[i] = tw
	return tw


func _start_playlist(fade: float) -> void:
	if _order.is_empty():   # the no-art build leaves out the two generated tracks (export_presets.cfg)
		_order = shuffled(TRACKS.size(), track, _rng).filter(func(t): return ResourceLoader.exists(TRACKS[t]))
	if _order.is_empty():
		return
	var i: int = _order.pop_front()
	_start(TRACKS[i], i, fade)


func _process(_delta: float) -> void:
	if current < 0:
		return
	var p := players[current]
	var loops: bool = mood_now in ["title", "end"]
	if not p.playing:
		# Missed the overlap window (e.g. the window was paused): just move on.
		_next_in_mood(0.5)
		return
	if not loops and should_start_next(p.get_playback_position(), p.stream.get_length(), OVERLAP):
		_start_playlist(0.5)   # the old track plays out its own tail under it


func _next_in_mood(fade: float) -> void:
	match mood_now:
		"title":
			_start(TITLE_TRACK, -1, fade)
		"end":
			_start(END_TRACK, -1, fade)
		_:
			_start_playlist(fade)


func _start(path: String, playlist_index: int, fade: float) -> void:
	var stream := load(path) as AudioStream
	if stream == null:
		push_warning("Soundtrack: can't load " + path)
		return
	if "loop" in stream:
		stream.loop = mood_now in ["title", "end"]
	current = 0 if current != 0 else 1
	track = playlist_index
	var p := players[current]
	p.stream = stream
	var level := level_db(path)
	p.volume_db = -60.0
	var tw := _fade(current)   # cancels a fade-out still running on this player
	p.play()  # the other player, if still going, plays out its fade or its tail
	tw.tween_property(p, "volume_db", level, fade)


func set_volume_db(db: float) -> void:
	volume_db = db
	_set_bus_db(db)
	_save_settings()


func set_enabled(on: bool) -> void:
	enabled = on
	if on and not players.is_empty() and (current < 0 or not players[current].playing):
		var m := mood_now if mood_now != "" else "play"
		mood_now = ""
		set_mood(m)
	elif not on:
		for p in players:
			p.stop()
		current = -1
		set_process(false)
	_save_settings()


func _set_bus_db(db: float) -> void:
	var idx := AudioServer.get_bus_index(BUS)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, db)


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
		enabled = bool(cfg.get_value("audio", "music_enabled", true))
		volume_db = float(cfg.get_value("audio", "music_volume_db", DEFAULT_VOLUME_DB))


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)  # keep other sections ([vn] etc.)
	cfg.set_value("audio", "music_enabled", enabled)
	cfg.set_value("audio", "music_volume_db", volume_db)
	cfg.save(SETTINGS_PATH)
