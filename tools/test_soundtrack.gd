## Background music (Nov 8; widened Dec 20): a title track, an end track for the reveal, and a
## shuffled playlist of whole tracks during a case, levelled to one loudness and overlapping
## through each track's tail. Headless runs stay silent.
##   godot --headless --path . --script res://tools/test_soundtrack.gd
extends SceneTree

const Soundtrack = preload("res://ui/soundtrack.gd")

var _checks: int = 0
var _fails: int = 0


func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	# Playlist order.
	_check(Soundtrack.next_track(0, 2) == 1, "A is followed by B")
	_check(Soundtrack.next_track(1, 2) == 0, "B is followed by A again")
	# Hand-off timing.
	_check(not Soundtrack.should_start_next(280.0, 290.85, 6.0), "no hand-off before the overlap window")
	_check(Soundtrack.should_start_next(285.0, 290.85, 6.0), "the next track starts inside the last six seconds")
	_check(not Soundtrack.should_start_next(0.0, 0.0, 6.0), "a stream with no length never hands off")

	# Shuffle: every track once per pass, never the one just played first.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var n: int = Soundtrack.TRACKS.size()
	var repeats := 0
	for k in 50:
		var last: int = k % n
		var order: Array = Soundtrack.shuffled(n, last, rng)
		var sorted := order.duplicate()
		sorted.sort()
		if sorted != range(n):
			_check(false, "a pass plays every track once (%s)" % str(order))
			break
		if order[0] == last:
			repeats += 1
	_check(repeats == 0, "a pass never starts with the track just played")
	_check(Soundtrack.shuffled(1, 0, rng) == [0], "a one-track playlist still plays")

	# Levelling: a loud track is turned down, a quiet one raised but never past the cap.
	for path in Soundtrack.LOUDNESS:
		var db: float = Soundtrack.level_db(path)
		_check(db <= Soundtrack.MAX_LIFT_DB, "%s is raised at most the cap (%.1f dB)" % [path.get_file(), db])
	_check(Soundtrack.level_db("res://assets/audio/music/town_square_a.ogg") < 0.0, "a loud track is turned down")

	# Every track loads, is measured, and is a whole piece rather than a short loop.
	var all: Array = Soundtrack.TRACKS.duplicate()
	all.append(Soundtrack.TITLE_TRACK)
	all.append(Soundtrack.END_TRACK)
	for path in all:
		_check(Soundtrack.LOUDNESS.has(path), "%s has a measured loudness" % path.get_file())
		var s := load(path) as AudioStream
		_check(s != null, "loads " + path.get_file())
		if s != null:
			var length := s.get_length()
			_check(length > 120.0, "%s is a whole track (%.1fs)" % [path.get_file(), length])
			_check(length > Soundtrack.OVERLAP * 10.0, "%s is much longer than the overlap" % path.get_file())
	_check(not Soundtrack.TRACKS.has(Soundtrack.TITLE_TRACK) and not Soundtrack.TRACKS.has(Soundtrack.END_TRACK),
			"the title and end tracks stay out of the playlist")
	_check(Soundtrack.TRACKS.has("res://assets/audio/music/town_square_a.ogg")
			and Soundtrack.TRACKS.has("res://assets/audio/music/town_square_b.ogg"),
			"both Whispers in the Town Square tracks stay in the playlist (Michael, Dec 20)")

	# Headless: the node stays silent and creates no players.
	var node: Node = Soundtrack.new()
	root.add_child(node)
	await process_frame
	_check(node.players.is_empty(), "headless runs create no players")
	_check(node.current == -1, "headless runs play nothing")
	_check(not node.is_processing(), "headless runs don't poll")
	# Mood requests coalesce within a frame, the last winning, and play nothing headless.
	node.set_mood("play")
	node.set_mood("title")
	await process_frame
	_check(node.mood_now == "title", "the last mood asked for in a frame wins")
	_check(node.current == -1, "a mood change headless plays nothing")
	node.queue_free()

	# Codex on #1152: title → play → title inside one crossfade reuses the title's player while
	# its fade-out is still running; that old fade must not turn the new title track down or stop it.
	# Headless makes no players, so this gives a node two by hand.
	var m: Node = Soundtrack.new()
	root.add_child(m)
	await process_frame
	for i in 2:
		var pl := AudioStreamPlayer.new()
		m.add_child(pl)
		m.players.append(pl)
	m.mood_now = "title"
	m._next_in_mood(0.05)
	var title_player: int = m.current
	for step in ["play", "title"]:
		m.set_mood(step)
		await process_frame
	await create_timer(Soundtrack.MOOD_FADE + 0.5).timeout
	_check(m.current == title_player, "the title comes back on the player it left")
	var back: AudioStreamPlayer = m.players[m.current]
	_check(back.stream != null and back.stream.resource_path == Soundtrack.TITLE_TRACK, "that player holds the title track")
	_check(back.volume_db > -30.0, "the old fade-out didn't turn the returning title down (%.1f dB)" % back.volume_db)
	m.queue_free()

	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
