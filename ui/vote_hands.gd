## Raised hands at a vote (docs/design/voting.md, step 1; Michael, Dec 23): who has a hand up at each moment, and how
## big its icon is drawn. For show only: who raises early and who wavers is settled by the town (sim/mind_vote.gd),
## the votes don't change, and how long the player waits makes no difference.
##
## An icon by the voter, not an arm: it pops in with a quick bounce (Michael, Dec 23).
extends RefCounted

const FIRST = 0.4         # seconds from the vote opening to the first early hand
const SPREAD = 2.0        # and from the first to the last
const POP = 0.26          # the bounce: past full size and back
const POP_OVER = 1.28
const AWAY = 0.14         # shrinking out
const NEAR = 1.3          # seats before the count reaches someone undecided that their hand goes up
const WAVER = 1.9         # and that someone wavering shows a hand
const WAVER_FOR = 0.9     # how many seats' time they keep it up
const WAVER_LEAST = 0.45  # a waverer's icon, from barely showing it ...
const WAVER_MOST = 0.8    # ... to showing it plainly

var still: bool = false   # reduced motion: icons appear and go, with no bounce
var _clock: float = 0.0
var _marks: Dictionary = {}    # id -> [[time, size], ...]: the size its icon goes to from each time on
var _opened: float = -1.0


func clear() -> void:
	_marks = {}
	_opened = -1.0

func is_open() -> bool:
	return _opened >= 0.0

## The vote opens: those who are sure go up one after another, in the order given.
func open(early: Array) -> void:
	clear()
	_opened = _clock
	for i in early.size():
		_marks[early[i]] = [[_clock + FIRST + (SPREAD * i / float(early.size() - 1) if early.size() > 1 else 0.0), 1.0]]

## The player has voted and the count starts. `order`: the seats as they're counted, `yes`: who votes to hang,
## `wavers`: {id: how plainly it shows, 0 to 1}, `step`: seconds a seat.
func count(order: Array, yes: Array, wavers: Dictionary, step: float) -> void:
	_opened = _clock if _opened < 0.0 else _opened
	for i in order.size():
		var id: String = order[i]
		var votes: bool = id in yes
		if _marks.has(id):
			_marks[id][0][0] = minf(_marks[id][0][0], _clock)   # voting at once brings every early hand up together
			if not votes:
				_marks[id].append([_clock + step * i, 0.0])
		elif id == "player":
			if votes:
				_marks[id] = [[_clock, 1.0]]
		elif float(wavers.get(id, 0.0)) > 0.0 and i >= 1:
			var from: float = _clock + step * maxf(0.0, i - WAVER)
			var till: float = minf(from + step * WAVER_FOR, _clock + step * (i - 0.1))
			_marks[id] = [[from, lerpf(WAVER_LEAST, WAVER_MOST, clampf(wavers[id], 0.0, 1.0))], [till, 0.0]]
			if votes:
				_marks[id].append([maxf(till + AWAY, _clock + step * (i - 0.3)), 1.0])
		elif votes:
			_marks[id] = [[_clock + step * maxf(0.0, i - NEAR), 1.0]]

## The count finished at once, by a click: only the votes to hang stay up.
func finish(yes: Array) -> void:
	_marks = {}
	for id in yes:
		_marks[id] = [[_clock - 1.0, 1.0]]

func advance(delta: float) -> void:
	_clock += delta

## Whether anything is still to move.
func moving() -> bool:
	return _marks.values().any(func(m): return _clock < m[-1][0] + POP)

## The size to draw `id`'s icon at, 1 being full, 0 for none.
func size_of(id: String) -> float:
	var was: float = 0.0
	var now: float = 0.0
	var since: float = 0.0
	for mark in _marks.get(id, []):
		if _clock < mark[0]:
			break
		was = now
		now = mark[1]
		since = _clock - mark[0]
	if still:
		return now
	if now > was:
		var k: float = clampf(since / POP, 0.0, 1.0)
		return now * (lerpf(0.0, POP_OVER, k / 0.45) if k < 0.45 else lerpf(POP_OVER, 1.0, smoothstep(0.45, 1.0, k)))
	return lerpf(was, now, clampf(since / AWAY, 0.0, 1.0))

## How many hands are up among `ids`; someone wavering isn't counted.
func up_among(ids: Array) -> int:
	return ids.filter(func(id):
		var now: float = 0.0
		for mark in _marks.get(id, []):
			if _clock >= mark[0]:
				now = mark[1]
		return now >= 1.0).size()


const SKIN = Color("f0dcb4")
const INK = Color("1f150d")
const FINGERS = [[-4.6, 0.0, -5.6, -7.0], [-1.6, 0.0, -2.0, -9.5], [1.5, 0.0, 1.8, -9.0], [4.3, 0.0, 5.4, -6.0]]

## A raised hand, centred on `at`, `high` tall at full size.
static func draw_hand(on: CanvasItem, at: Vector2, high: float, scale: float) -> void:
	if scale <= 0.01:
		return
	var s: float = high * scale / 24.0
	var bar := func(ax: float, ay: float, bx: float, by: float, w: float, col: Color) -> void:
		var a: Vector2 = at + Vector2(ax, ay) * s
		var b: Vector2 = at + Vector2(bx, by) * s
		on.draw_line(a, b, col, w, true)
		for end in [a, b]:
			on.draw_circle(end, w / 2.0, col, true, -1.0, true)
	for edge in [maxf(2.4, 2.6 * s), 0.0]:   # the outline, then the hand
		var col: Color = INK if edge > 0.0 else SKIN
		bar.call(-2.4, 6.0, 2.4, 6.0, 8.6 * s + edge, col)
		bar.call(-2.6, 3.4, 2.6, 3.4, 7.4 * s + edge, col)
		for f in FINGERS:
			bar.call(f[0], f[1], f[2], f[3], 2.9 * s + edge, col)
		bar.call(-5.4, 6.0, -9.6, 0.6, 3.0 * s + edge, col)
