## The sounds of the execution and the night's reveal (sfx catalog §7; clips chosen by Michael,
## Dec 20), cued from what the pacing overlay is showing so they land on the animation:
##   - the wheel: a ratchet click each time a slice passes the pitchfork, each a little lower as
##     the spin slows, and the last click harder;
##   - the pitchfork's wind-up: a low whoosh;
##   - the strike: on a kill, a heavy thud and a bowed-saw wail ("kill_a"); when a ward holds,
##     the wooden bump with glass ringing over it (Kenney's glass_004, Michael, Dec 20); on a
##     quiet night, the bump alone and a smaller one as the pitchfork falls;
##   - every tear across a portrait, the kill's and the execution's: one tear from a pool of
##     five, so no two sound alike (Michael: "use them in a pool for both kill and execution");
##     the kill's seven fast tears overlap, so they play softer;
##   - the execution: the rope creaking and pulling tight, then the trapdoor, as the condemned's
##     portrait comes up; then the toll once the line below the torn portrait appears.
## Presentation only. Silent headless, like every cue.
extends RefCounted

const Sfx = preload("res://ui/sfx.gd")
const KillWheel = preload("res://ui/fx/kill_wheel.gd")
const ExecutionMark = preload("res://ui/fx/execution_mark.gd")

## The wheel's ticks drop by this much (as a pitch factor) from the first to the last.
const CLICK_DROP := 0.12

var _host: Node
var _execution := false     # this sequence hangs someone
var _marked := false        # the execution's portrait has been torn
var _wheel = null
var _slice := -1
var _whooshed := false
var _tear = null
var _tears_heard := {}
var _warded := false       # the wheel now spinning lands on a door a ward protects


func _init(host: Node, beats: Array) -> void:
	_host = host
	_execution = beats.any(func(b): return str(b.get("type", "")) == "mark")


## A beat begins.
func beat(b: Dictionary) -> void:
	match str(b.get("type", "")):
		"portrait":
			if _execution and not _marked:
				Sfx.cue(_host, "hang_drop")
		"headline":
			# No toll under a winning hanging: the victory bell rings next (Michael, Dec 20).
			if _execution and _marked and str(b.get("pos", "")) == "below" and not b.get("won", false):
				Sfx.cue(_host, "toll")
		"mark":
			_marked = true
		"wheel":
			_warded = bool(b.get("warded", false))


## Each frame, with whatever is playing on the stage (a KillWheel, an ExecutionMark, or null).
func tick(busy) -> void:
	if busy == null or not is_instance_valid(busy):
		return
	if busy is KillWheel:
		_tick_wheel(busy)
		_tick_tear(busy.tear)
	elif busy is ExecutionMark:
		_tick_tear(busy.tear)


func _tick_wheel(wh) -> void:
	if wh != _wheel:
		_wheel = wh
		_slice = -1
		_whooshed = false
		wh.landed.connect(func(): Sfx.cue(_host, "wheel_stop"))
		wh.struck.connect(func(): Sfx.cue(_host, "kill" if wh.kill else ("rebuff" if _warded else "nokill")))
	var plan: Dictionary = wh._plan
	if plan.has("spin") and wh.t < float(plan.spin[1]):
		var n: int = maxi(1, wh.people.size())
		var slice: int = int(floor(-wh.wheel_rotation(wh.t) / (TAU / n)))
		if _slice >= 0 and slice != _slice:
			var u: float = clampf((wh.t - float(plan.spin[0])) / (float(plan.spin[1]) - float(plan.spin[0])), 0.0, 1.0)
			_play_pitched("wheel_click", 1.0 - CLICK_DROP * u)
		_slice = slice
	# The whoosh leads into the strike; a click that jumps past the strike skips it, so it never
	# comes after the blow.
	var windup = plan.get("windup", plan.get("bump", null))
	if windup != null and not _whooshed and wh.t >= float(windup[0]):
		_whooshed = true
		if wh.t < float(plan.get("strike", INF)):
			Sfx.cue(_host, "whoosh")


## A tear sound as each tear across the portrait begins to run.
func _tick_tear(tr) -> void:
	if tr == null or not is_instance_valid(tr) or tr._tears.is_empty():
		return
	if tr != _tear:
		_tear = tr
		_tears_heard = {}
	# Each tear plays as it starts, however close together (they skip the click cooldown: Codex
	# on #1136). Several due in one frame (a click jumping to the end) sound as one.
	var due := 0
	var slow := false
	for i in tr._tears.size():
		if not _tears_heard.has(i) and tr.t >= float(tr._tears[i].from):
			_tears_heard[i] = true
			due += 1
			slow = float(tr._tears[i].get("to", 0.0)) - float(tr._tears[i].from) > 0.2   # the kill's first rips, when it ramps up
	if due > 0:
		# The execution's three slow tears play full; the kill's flurry of seven, softer.
		Sfx.cue(_host, "tear" if tr.mode == "execution" or slow else "tear_fast", 1.0, true)


func _play_pitched(kind: String, pitch: float) -> void:
	Sfx.cue(_host, kind, pitch, true)
