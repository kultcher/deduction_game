## The town meeting, shown in place of the map while the town meets. The living townsfolk
## stand in a ring (you at the bottom), the nominee's portrait is in the middle, and when
## a vote is taken a hand sweeps clockwise from the seat after the nominee (BotC order; the
## nominee votes last), counting each vote as it passes. Those voting to execute step in;
## those against pull back. Click anywhere to finish the count at once; click a person to
## show them in the profile.
##
## The courtroom stage (meeting plan M3a) sits over the ring: whoever speaks comes forward
## with their portrait while the town testifies, argues a nomination and hears last words.
## The vote count waits until the speakers before it are done, and the voters who explain
## themselves come forward after the hand has gone round.
extends Control

signal person_clicked(id)
signal settled        # nothing left to show: the stage is empty and no count is running

const Sfx = preload("res://ui/sfx.gd")
const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const CourtroomStage = preload("res://ui/courtroom_stage.gd")
const BlockPanel = preload("res://ui/block_panel.gd")
const VoteHands = preload("res://ui/vote_hands.gd")
const GameSettings = preload("res://ui/game_settings.gd")
const MeetingGreen = preload("res://ui/meeting_green.gd")
const MindVote = preload("res://sim/mind_vote.gd")

const STEP = 0.5          # seconds per seat as the hand goes round
const IN = 0.24           # how far a yes voter steps in (fraction of the ring radius)
const OUT = 0.1           # how far a no voter pulls back
## The ring's half-width follows the stage's width, but no further than RING_WIDEST times its
## half-height. On an ultrawide screen the ring stretched into a long oval, with the seats strung
## out at either end. A 1920×1080 screen gives 1.74 (a 974×721 stage), so a 16:9 or taller
## screen draws as before, and an ultrawide one draws the 1080p ring in the middle of its wider
## stage (Herald, Dec 19: release readiness, the ultrawide centre stage).
const RING_WIDEST = 1.75
const SCAFFOLD_STANDEE = 0.38   # the nominee on the gallows, as a part of its height
const HAND = 0.34         # a raised hand's icon, as a part of the voter's height
const DUSK_ARRIVAL = 1.2  # seconds the town gathers in the ring before the first speaker
const VOTE_MARK = "Votes to execute "   # the tally's narration: what's said after it waits for the count
const MEETING_HEADER = "the town meeting"   # GameMeeting._start_meeting's header ("Day N: the town meeting")

var g
var _res: Dictionary = {}    # the vote being shown (or last shown)
var _seen_results = 0
var _pending_key = ""
var _vote_hint = ""   # captured before the count: never infer it from the final result
var _t = -1.0                # hand position in seats along the order; -1 = idle
var _counted = 0             # how many seats along the order have been counted
var hands = VoteHands.new()  # who has a hand up (docs/design/voting.md, step 1; Michael, Dec 23)
var _offset = {}             # id -> current step (-1 back .. +1 in)
var _target = {}
var _hits: Array = []        # {rect, id}
var _font: Font
## Vote callouts (Michael, Dec 21; playtest 73956): what up to CALLOUT_MAX voters say as their
## vote lands, in a small bubble by their standee, edged in their vote's colour. Each stays up
## through the count; every vote line still goes to the conversation log.
const CALLOUT_MAX = 3
var _callouts: Dictionary = {}     # id -> what they say as their vote is counted
var _callout_on: Dictionary = {}   # id -> true once their vote has landed
var _heads: Dictionary = {}        # id -> their standee's rect this frame
var stage                    # the courtroom stage overlay
var on_scaffold := true      # the nominee stands on the gallows, their place in the ring empty; else their portrait
var green                    # ui/meeting_green.gd: the hanging green behind the ring
var block_panel              # ui/block_panel.gd: who's on the block
var _deferred: Dictionary = {}   # a vote waiting for the speakers before it
var _after_count: Array = []     # speech to show once the hand has gone round
var _explaining: bool = false    # the stage is showing what was said after the count

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	_font = UITheme.serif()
	green = MeetingGreen.new()
	add_child(green)
	stage = CourtroomStage.new()
	add_child(stage)
	stage.finished.connect(_on_stage_finished)
	stage.status_for = _status_for
	stage.votes_for = func() -> String: return g.vote_requirement_text() if g != null and not g.w.meeting.get("pending", {}).is_empty() and g.state in ["meeting", "nomination"] else ""
	block_panel = BlockPanel.new()
	add_child(block_panel)
	stage.visibility_changed.connect(_place_block)
	resized.connect(_place_block)

func set_game(game) -> void:
	g = game
	_res = {}
	_seen_results = 0
	_pending_key = ""
	_vote_hint = ""
	_t = -1.0
	_counted = 0
	_offset = {}
	_target = {}
	_deferred = {}
	_after_count = []
	_callouts = {}
	_callout_on = {}
	_explaining = false
	hands.clear()
	stage.reset()
	set_process(false)
	queue_redraw()

## The hand is going round, or a vote is waiting on the stage to count.
## A vote count running, or one received and still waiting to start (consume() queues what follows
## the tally; refresh() starts the hands going round). The main screen holds a ballot's result
## until it ends (main.after_count; Codex on #1167).
func counting() -> bool:
	return animating() or not _after_count.is_empty()


func animating() -> bool:
	return _t >= 0.0 or not _deferred.is_empty()

func stage_busy() -> bool:
	return stage.busy()

var _arrivals: int = 0   # each arrival's number; a later one, or leaving, makes its strike stale

## The town is gathering: a beat on the full ring before anyone speaks.
func arrive() -> void:
	_arrivals += 1
	stage.hold_for(DUSK_ARRIVAL)
	# The staff opens the meeting once the town has gathered, after the bell's double ring
	# (sfx catalog §6; Michael, Dec 20). Here, so every way into the meeting plays it (Codex on
	# #1132: a meeting reached from a conversation or a reading arrives by another path).
	get_tree().create_timer(DUSK_ARRIVAL).timeout.connect(_open_staff.bind(_arrivals))

## The player left before the staff struck (Main Menu, a new case): it stays silent, rather than
## strike over the title screen (maintenance report A-H3, Dec 21).
func cancel_arrival() -> void:
	_arrivals += 1

func _open_staff(arrival: int) -> void:
	if is_inside_tree() and arrival == _arrivals:
		Sfx.cue(self, "staff")

## A command's events: speech goes to the stage; anything said after the tally waits for
## the count to finish.
func consume(events: Array) -> void:
	# A finished count's bubbles stay until whatever comes next (Michael, Dec 21: they stay up
	# through the count; the last voter's would otherwise vanish as it lands).
	if not counting():
		_callout_on = {}
		_callouts = {}
	# A command that also opened the meeting (the evening's last question, say) carries the
	# day's conversation before the meeting's header. That speech was already shown in the
	# conversation view: only what's said from the meeting's opening on comes to the stage.
	for i in range(events.size() - 1, -1, -1):
		if events[i].get("k", "") == "header" and MEETING_HEADER in str(events[i].get("text", "")):
			stage.push_log(events.slice(0, i))   # still logged, in order
			events = events.slice(i)
			break
	var cut: int = -1
	for i in range(events.size()):
		var e: Dictionary = events[i]
		if e.get("k", "") == "narration" and str(e.get("text", "")).begins_with(VOTE_MARK):
			cut = i
	if cut < 0:
		stage.push(events)
	else:
		stage.push(events.slice(0, cut))
		var later: Array = events.slice(cut)
		_callouts = pick_callouts(later)
		_callout_on = {}
		_after_count.append_array(later)

func _on_stage_finished() -> void:
	_explaining = false
	if not _deferred.is_empty():
		var res: Dictionary = _deferred
		_deferred = {}
		_start(res)
	_open_hands()
	queue_redraw()
	if not animating() and not stage.busy():
		settled.emit()

## Whether anything is still being shown: a speaker, a waiting vote, or the hand going round.
func presenting() -> bool:
	return stage.busy() or animating() or not _after_count.is_empty()

func _count_done() -> void:
	if _res.get("outcome", "") == "on_block":
		green.leap()   # the torches flare
	if _after_count.is_empty():
		_show_block()
		if not stage.busy():
			settled.emit()
		return
	var later: Array = _after_count
	_after_count = []
	_show_block()
	_explaining = true
	_push_after_count(later)
	if not stage.busy():   # nobody spoke after the tally: it was all for the log
		_explaining = false
		settled.emit()

## What's said after a count: the vote lines were shown as bubbles (or, past the first few, not
## at all: the rest just vote), so they go to the log only; anything else comes to the stage, in
## order.
func _push_after_count(events: Array) -> void:
	var run: Array = []
	var run_is_vote: bool = false
	for e in events:
		var is_vote: bool = e.get("k", "") == "speech" and bool(e.get("vote_line", false))
		if not run.is_empty() and is_vote != run_is_vote:
			stage.push_log(run) if run_is_vote else stage.push(run)
			run = []
		run.append(e)
		run_is_vote = is_vote
	if not run.is_empty():
		stage.push_log(run) if run_is_vote else stage.push(run)

## The voters who get a bubble and what it says: the first CALLOUT_MAX who explain their vote, in
## the order the town says them, one line each (Michael, Dec 21: about three; the rest just vote).
static func pick_callouts(events: Array) -> Dictionary:
	var out: Dictionary = {}
	for e in events:
		if out.size() >= CALLOUT_MAX:
			break
		if e.get("k", "") != "speech" or not bool(e.get("vote_line", false)):
			continue
		var id: String = str(e.get("speaker", ""))
		if id != "" and id != "player" and not out.has(id):
			out[id] = str(e.get("text", ""))
	return out

## The status pill for whoever is speaking: the phase, the block, what the vote needs.
func _status_for(speaker: String) -> String:
	if g == null:
		return ""
	var m: Dictionary = g.w.meeting
	var pend: Dictionary = m.get("pending", {})
	var phase: String
	if g.state not in ["meeting", "nomination"]:
		phase = "Last Words"
	elif g.meeting_streaming() or (pend.is_empty() and m.get("results", []).is_empty() and m.get("nominators", []).is_empty()):
		phase = "Opening Testimony"
	elif pend.is_empty():
		phase = "After the Count" if _explaining else "Open Floor"
	elif speaker == pend.get("by", ""):
		phase = "Accuser's Case"
	elif speaker == pend.get("nominee", ""):
		phase = "Podium Press" if pend.get("press", "") in ["done", "skipped", "closed"] else "Nominee's Defence"
	else:
		phase = "Town Speaks"
	return phase

## Who's on the block, as the town has seen it so far: a count that's still going, or waiting for a
## speaker to finish, keeps the block as it stood.
func _show_block() -> void:
	if g == null or counting():
		return
	var m: Dictionary = g.w.meeting
	var blk: String = m.get("block", "")
	block_panel.show_block(blk, g.w.by_id[blk].name if g.w.by_id.has(blk) else "", int(m.get("block_count", 0)))
	_place_block()

## Over the speech, or in the bar under the circle, which places it as it's drawn (its height follows
## its text).
func _place_block() -> void:
	if not stage.visible:
		queue_redraw()
		return
	var at: Rect2 = stage.block_rect()
	block_panel.set_line(at.size.x if stage.narrow() else 0.0)
	block_panel.position = at.position

## Called after every command: start counting a new vote, or reset for a new nomination.
func refresh() -> void:
	if g == null:
		return
	var m: Dictionary = g.w.meeting
	var results: Array = m.get("results", [])
	if results.size() < _seen_results:
		_seen_results = 0  # a new meeting
		_res = {}
		hands.clear()
		_reset_steps()
	var pend: Dictionary = m.get("pending", {})
	var pk = "" if pend.is_empty() else "%s>%s" % [pend.get("by", ""), pend.get("nominee", "")]
	if pk != "" and pk != _pending_key:
		_vote_hint = g.vote_requirement_text()
		_res = {}
		hands.clear()
		_reset_steps()
		_t = -1.0
	if pk == "" and _pending_key != "" and results.size() <= _seen_results:
		hands.clear()   # called off with no vote, by Clemency (Codex on #1396)
	_pending_key = pk
	if results.size() > _seen_results:
		_seen_results = results.size()
		if stage.busy():
			_deferred = results.back()   # count once the speakers before it are done
		else:
			_start(results.back())
	_open_hands()
	_show_block()
	queue_redraw()

## Once the vote is the player's to cast and nobody's speaking, those who are sure raise their hands. The player can
## watch, or vote at once.
func _open_hands() -> void:
	var pend: Dictionary = g.w.meeting.get("pending", {}) if g != null else {}
	if g == null or g.state != "nomination" or not pend.get("proceeded", false) or stage.busy() or counting() or hands.is_open():
		return
	hands.still = GameSettings.reduced_motion()
	hands.open(MindVote.early_hands(g.w))
	set_process(true)

func finish() -> void:
	if not _deferred.is_empty():
		var res: Dictionary = _deferred
		_deferred = {}
		stage.clear()
		_start(res)
	if _t < 0.0:
		return
	while _counted < _res["order"].size():
		_count_next()
	for id in _target:
		_offset[id] = _target[id]
	_t = -1.0
	hands.finish(_voted_yes())
	set_process(false)
	_count_done()
	queue_redraw()

func _reset_steps() -> void:
	green.set_dread(0.0)
	_offset = {}
	_target = {}
	_counted = 0

func _start(res: Dictionary) -> void:
	_res = res
	_reset_steps()
	if not res.has("order"):
		_count_done()   # nothing to count: what was said after the tally comes forward now
		return
	_t = 0.0
	hands.still = GameSettings.reduced_motion()
	hands.count(res["order"], _voted_yes(), MindVote.wafflers(g.w, res), STEP)
	set_process(true)

func _voted_yes() -> Array:
	return _res["order"].filter(_votes_yes)

func _votes_yes(id: String) -> bool:
	return _res["player_yes"] if id == "player" else id in _res["yes"]

func _count_next() -> void:
	var id: String = _res["order"][_counted]
	_counted += 1
	var yes: bool = _votes_yes(id)
	_target[id] = 1.0 if yes else -1.0
	green.set_dread(float(_counted) / _res["order"].size())   # the dark closes in as votes land
	if _callouts.has(id):
		_callout_on[id] = true
	if yes:
		Sfx.cue(self, "vote")   # a token into the pot, so the count is heard (Michael, Dec 7; coin, Dec 20)

func _process(delta: float) -> void:
	hands.advance(delta)
	if _t >= 0.0:
		_t += delta / STEP
		while _counted < _res["order"].size() and _t >= _counted:
			_count_next()
		if _t >= _res["order"].size() + 0.6:
			_t = -1.0
			_count_done()
	var moving = false
	for id in _target:
		var cur: float = _offset.get(id, 0.0)
		var nxt = move_toward(cur, _target[id], delta * 4.0)
		_offset[id] = nxt
		moving = moving or not is_equal_approx(nxt, _target[id])
	if _t < 0.0 and not moving and not hands.moving():
		set_process(false)
	queue_redraw()

# ---------------------------------------------------------------- geometry

func _seats() -> Array:
	return g.w.seats()  # nobody dies mid-meeting, so the ring holds still through a count

func _center() -> Vector2:
	return Vector2(size.x / 2.0, size.y * 0.52)

func _radii() -> Vector2:
	var ry: float = size.y * 0.31
	return Vector2(minf(size.x * 0.4, ry * RING_WIDEST), ry)

func _angle_of(i: int, n: int) -> float:
	return PI / 2.0 + i * TAU / float(n)  # seat 0 (you) at the bottom; clockwise on screen

func _standee_height() -> float:
	return clampf(size.y * 0.22, 60.0, 150.0) * minf(1.0, 8.0 / float(_seats().size()))  # a bigger ring stands closer

func _portrait_radius() -> float:
	return clampf(size.y * 0.09, 32.0, 72.0)

func _seat_pos(i: int, n: int, step: float) -> Vector2:
	var a = _angle_of(i, n)
	var k = 1.0 - IN * step if step > 0 else 1.0 - OUT * step
	return _center() + Vector2(cos(a), sin(a)) * _radii() * k

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	_hits = []
	_heads = {}
	if g == null:
		return
	var c = _center()
	var rad = _radii()
	green.reduced_motion = GameSettings.reduced_motion()
	green.place(c, rad, _portrait_radius(), c + Vector2(0, rad.y - _standee_height() * 0.45))
	# The ring on the ground.
	_ellipse(c, rad, Color(0.95, 0.85, 0.6, 0.35), 3.0)
	_ellipse(c, rad * (1.0 - IN), Color(0.62, 0.2, 0.17, 0.25), 2.0)
	var seats: Array = _seats()
	var n = seats.size()
	var pend: Dictionary = g.w.meeting.get("pending", {})
	var nominee: String = pend.get("nominee", _res.get("nominee", ""))
	var nominator: String = pend.get("by", _res.get("by", ""))
	# The hand.
	if _t >= 0.0 and _res.has("order"):
		var start = seats.find(_res["order"][0])
		var a = _angle_of(start, n) + clampf(_t, 0.0, n - 1.0) * TAU / float(n)
		_draw_hand(c, a, rad)
	# Standees, back to front.
	var order: Array = []
	for i in range(n):
		var id: String = seats[i]
		order.append({"i": i, "id": id, "pos": _seat_pos(i, n, _offset.get(id, 0.0) * (0.45 if id == "player" else 1.0))})
	order.sort_custom(func(x, y): return x["pos"].y < y["pos"].y)
	var h: float = _standee_height()
	for e in order:
		if on_scaffold and e["id"] == nominee and nominee != "player":
			_draw_empty_place(e["pos"], h)
		else:
			_draw_person(e["id"], e["pos"], h, e["id"] == nominee, e["id"] == nominator)
	# The nominee in the middle.
	_draw_center(c, nominee, nominator)
	_draw_tally()
	# Bubbles last, clear of the other standees and of each other.
	var placed: Array = []
	for cid in _res.get("order", []):
		if _callout_on.has(cid) and _heads.has(cid):
			placed.append(_draw_callout(cid, _heads[cid], str(_callouts[cid]), _target.get(cid, 0.0) > 0, placed))

func _ellipse(c: Vector2, r: Vector2, col: Color, w: float) -> void:
	var pts = PackedVector2Array()
	for k in range(65):
		var a = k * TAU / 64.0
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	draw_polyline(pts, col, w, true)

func _draw_hand(c: Vector2, a: float, rad: Vector2) -> void:
	var d = Vector2(cos(a), sin(a))
	var r0 = c + d * rad * 0.42
	var r1 = c + d * rad * 0.66
	var side = Vector2(-d.y, d.x)
	var gold = UITheme.color("border")
	draw_line(r0, r1 - d * 10, Color(0.1, 0.07, 0.04, 0.8), 7.0)
	draw_line(r0, r1 - d * 10, gold, 4.0)
	var tip = PackedVector2Array([r1 + d * 8, r1 - d * 12 + side * 11, r1 - d * 12 - side * 11])
	draw_colored_polygon(tip, gold)
	draw_polyline(PackedVector2Array([tip[0], tip[1], tip[2], tip[0]]), Color(0.1, 0.07, 0.04, 0.9), 2.0)

func _draw_person(id: String, foot: Vector2, h: float, is_nominee: bool, is_nominator: bool) -> void:
	var step: float = _offset.get(id, 0.0)
	var counted = _target.has(id)
	var yes = counted and _target[id] > 0
	var fs = int(clampf(h * 0.15, 13, 19))
	if id == "player":
		# Your seat: a candle and a plaque.
		var ct = UITheme.tex("ui/candle", 0.25)
		var cr = Rect2(foot - Vector2(h * 0.2, h * 0.55), Vector2(h * 0.4, h * 0.55))
		draw_circle(foot, h * 0.22, Color(0, 0, 0, 0.3))
		if ct != null:
			var ts = Vector2(ct.get_width(), ct.get_height())
			var k = minf(cr.size.x / ts.x, cr.size.y / ts.y)
			draw_texture_rect(ct, Rect2(Vector2(foot.x - ts.x * k / 2.0, foot.y - ts.y * k), ts * k), false)
		_label(foot + Vector2(0, fs + 4), "You", fs, yes and counted, counted and not yes)
		if yes:
			_token(foot + Vector2(h * 0.38, -h * 0.25), _yes_number(id), fs)  # beside the candle, clear of the nominee
		VoteHands.draw_hand(self, foot + Vector2(-h * 0.36, -h * 0.28), h * HAND, hands.size_of(id))
		_hits.append({"rect": cr, "id": ""})
		return
	var n = g.w.by_id[id]
	var t = UITheme.tex("art/standees/" + id, 0.3)
	var rr = Rect2(foot - Vector2(h * 0.4, h), Vector2(h * 0.8, h))
	draw_circle(foot + Vector2(0, -2), h * 0.26, Color(0, 0, 0, 0.35))
	var tint = Color.WHITE if (not counted or yes) else Color(0.8, 0.78, 0.78)
	if t != null:
		var ts = Vector2(t.get_width(), t.get_height())
		var k = minf(rr.size.x / ts.x, rr.size.y / ts.y)
		var sz = ts * k
		rr = Rect2(Vector2(foot.x - sz.x / 2.0, foot.y - sz.y), sz)
		draw_texture_rect(t, rr, false, tint)
	else:
		draw_circle(rr.get_center(), h * 0.3, C.npc_color(id))
	if is_nominee and not on_scaffold:
		draw_rect(rr.grow(4), UITheme.color("red"), false, 3.0)
	elif is_nominator:
		draw_rect(rr.grow(3), UITheme.color("accent"), false, 2.0)
	_label(foot + Vector2(0, fs + 4), n.name, fs, yes, counted and not yes, C.npc_color(id))
	if yes:
		_token(rr.position + Vector2(rr.size.x / 2.0, -fs * 0.6), _yes_number(id), fs)
	VoteHands.draw_hand(self, rr.position + Vector2(rr.size.x * 0.5 + h * 0.36, h * 0.1), h * HAND, hands.size_of(id))
	# A bubble keeps clear of the standee and its name plaque below it.
	var plaque_w: float = _font.get_string_size(n.name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + fs * 1.2
	_heads[id] = rr.merge(Rect2(foot.x - plaque_w / 2.0, foot.y, plaque_w, fs * 1.9))
	_hits.append({"rect": rr, "id": id})

const CALLOUT_FS = 14
const CALLOUT_W = 180.0
const CALLOUT_TOP = 70.0   # clear of the breadcrumbs and the day plaque
const CALLOUT_TAIL = 11.0  # every tail the same short length (Michael, Dec 21)
const CALLOUT_TAIL_W = 7.0 # half the tail's width where it meets the bubble
const CALLOUT_CORNER = 8   # the bubble's corner radius

## Where a bubble of size `bsz` goes beside the standee `head`: the first of a few spots around
## the head (above it, then beside it high, beside it low, on either side) that covers no other
## standee in `others` and no bubble already placed, else the one that covers least. Voters packed
## close on the ring's sides get theirs at a different height from a neighbour's (Michael, Dec 21).
static func place_callout(head: Rect2, bsz: Vector2, others: Array, placed: Array, bounds: Rect2, outward_right: bool) -> Rect2:
	var sides: Array = [outward_right, not outward_right]
	var cands: Array = []
	for right in sides:
		var ax: float = head.get_center().x + (head.size.x * 0.25 if right else -head.size.x * 0.25)
		var x_above: float = ax + 6.0 if right else ax - 6.0 - bsz.x
		var x_beside: float = head.end.x + 6.0 if right else head.position.x - 6.0 - bsz.x
		cands.append(Rect2(Vector2(x_above, head.position.y + head.size.y * 0.12 - bsz.y - 10.0), bsz))
		cands.append(Rect2(Vector2(x_beside, head.position.y + head.size.y * 0.05), bsz))
		cands.append(Rect2(Vector2(x_beside, head.position.y + head.size.y * 0.5), bsz))
	var best: Rect2 = cands[0]
	var best_cost: float = INF
	for r in cands:
		var cost: float = 0.0
		var inside: Rect2 = r.intersection(bounds)
		cost += (r.get_area() - inside.get_area()) * 4.0   # off the stage counts double and more
		for o in others:
			cost += r.intersection(o.grow(-2.0)).get_area()
		for p in placed:
			cost += r.intersection(p).get_area() * 2.0
		if cost < best_cost - 0.5:
			best_cost = cost
			best = r
		if cost <= 0.5:
			break
	return best

func _callout_lines(text: String) -> Array:
	var lines: Array = []
	var cur: String = ""
	for wd in text.split(" "):
		var tryl: String = wd if cur == "" else cur + " " + wd
		if _font.get_string_size(tryl, HORIZONTAL_ALIGNMENT_LEFT, -1, CALLOUT_FS).x > CALLOUT_W and cur != "":
			lines.append(cur)
			cur = wd
		else:
			cur = tryl
	if cur != "":
		lines.append(cur)
	return lines

## A tail as a triangle: its point `length` beyond `edge_pt` along `dir`, its base `inside` back
## inside the bubble, `half_w` either side at the bubble's edge (wider still at the hidden base).
static func tail_points(edge_pt: Vector2, dir: Vector2, length: float, half_w: float, inside: float) -> PackedVector2Array:
	var side := Vector2(-dir.y, dir.x)
	var tip: Vector2 = edge_pt + dir * length
	var k: float = (length + inside) / length   # the sides run straight on, under the bubble
	var b: Vector2 = edge_pt - dir * inside
	return PackedVector2Array([b - side * half_w * k, b + side * half_w * k, tip])

## The triangle `t` with each side moved `d` inward (the tail's paper inside its outline).
static func inset_triangle(t: PackedVector2Array, d: float) -> PackedVector2Array:
	var c: Vector2 = (t[0] + t[1] + t[2]) / 3.0
	var lines: Array = []
	for i in range(3):
		var a: Vector2 = t[i]
		var b: Vector2 = t[(i + 1) % 3]
		var n := Vector2(-(b - a).y, (b - a).x).normalized()
		if n.dot(c - a) < 0.0:
			n = -n
		lines.append([a + n * d, b - a])
	var out := PackedVector2Array()
	for i in range(3):
		var l1: Array = lines[(i + 2) % 3]
		var l2: Array = lines[i]
		var p = Geometry2D.line_intersects_line(l1[0], l1[1], l2[0], l2[1])
		out.append(p if p != null else t[i])
	return out

## A voter's bubble, its tail to their head, edged red for a yes (the yes token's colour) and gold
## for a no (Michael, Dec 21). Returns where it went.
func _draw_callout(id: String, head: Rect2, text: String, yes: bool, placed: Array) -> Rect2:
	var lines: Array = _callout_lines(text)
	var w: float = 0.0
	for l in lines:
		w = maxf(w, _font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, CALLOUT_FS).x)
	var pad := Vector2(9, 6)
	var lh: float = CALLOUT_FS * 1.25
	var bsz := Vector2(w + pad.x * 2.0, lines.size() * lh + pad.y * 2.0)
	var others: Array = []
	for oid in _heads:
		if oid != id:
			others.append(_heads[oid])
	var bounds := Rect2(Vector2(4.0, CALLOUT_TOP), size - Vector2(8.0, CALLOUT_TOP + 4.0))
	var r: Rect2 = place_callout(head, bsz, others, placed, bounds, head.get_center().x >= size.x / 2.0)
	# The tail: short and always the same length, from the bubble's edge nearest the voter,
	# pointing at the middle of their portrait (Michael, Dec 21). It starts inside the bubble and
	# is drawn behind it, so its outline runs under the bubble's edge and joins it flush; it
	# stays off the rounded corners, where an edge curves away from it.
	var target := Vector2(head.get_center().x, head.position.y + head.size.y * 0.3)
	var mx: float = minf(CALLOUT_CORNER + CALLOUT_TAIL_W, r.size.x / 2.0)
	var my: float = minf(CALLOUT_CORNER + CALLOUT_TAIL_W, r.size.y / 2.0)
	var base_c := Vector2(clampf(target.x, r.position.x + mx, r.end.x - mx), clampf(target.y, r.position.y + my, r.end.y - my))
	var dir: Vector2 = (target - base_c).normalized() if target.distance_to(base_c) > 0.5 else Vector2(0, 1)
	var to_edge: float = INF
	if absf(dir.x) > 0.001:
		to_edge = minf(to_edge, ((r.end.x if dir.x > 0 else r.position.x) - base_c.x) / dir.x)
	if absf(dir.y) > 0.001:
		to_edge = minf(to_edge, ((r.end.y if dir.y > 0 else r.position.y) - base_c.y) / dir.y)
	var edge_pt: Vector2 = base_c + dir * maxf(0.0, to_edge)
	var outline: PackedVector2Array = tail_points(edge_pt, dir, CALLOUT_TAIL, CALLOUT_TAIL_W, 6.0)
	var paper: Color = UITheme.color("paper")
	var edge: Color = UITheme.color("red") if yes else UITheme.color("border")
	draw_style_box(UITheme.flat(Color(0, 0, 0, 0.35), Color(0, 0, 0, 0), 0, 8, 0), Rect2(r.position + Vector2(2, 3), r.size))
	draw_colored_polygon(outline, edge)   # behind the bubble
	draw_style_box(UITheme.flat(paper, edge, 2, CALLOUT_CORNER, 0), r)
	# The mouth: the tail's paper inset by the border's width, over the bubble's edge, so the
	# outline's two sides carry straight on into the bubble's border.
	draw_colored_polygon(inset_triangle(outline, 2.0), paper)
	for i in range(lines.size()):
		draw_string(_font, Vector2(r.position.x + pad.x, r.position.y + pad.y + (i + 0.8) * lh), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, CALLOUT_FS, UITheme.color("ink"))
	return r

## The order in which a yes vote was counted (1, 2, 3 ...), as BotC tallies go.
func _yes_number(id: String) -> int:
	var k = 0
	for j in range(_counted):
		var o: String = _res["order"][j]
		if (o == "player" and _res["player_yes"]) or o in _res["yes"]:
			k += 1
		if o == id:
			return k
	return k

func _token(c: Vector2, num: int, fs: int) -> void:
	var r = fs * 0.85
	draw_circle(c, r, UITheme.color("red"))
	draw_arc(c, r, 0, TAU, 24, UITheme.color("border"), 2.0)
	draw_string(_font, Vector2(c.x - r, c.y + fs * 0.35), str(num), HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, fs, UITheme.color("paper"))

func _label(c: Vector2, text: String, fs: int, yes: bool, no: bool, col: Color = Color.WHITE) -> void:
	var w = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + fs * 1.2
	var hgt = fs * 1.6
	var r = Rect2(c - Vector2(w / 2.0, hgt * 0.75), Vector2(w, hgt))
	var plaque = UITheme.nine("ui/plaque_red" if yes else ("ui/plaque_grey" if no else "ui/plaque_cream"), hgt, [hgt * 0.3, hgt * 0.25, hgt * 0.3, hgt * 0.25])
	if plaque != null:
		draw_style_box(plaque, r)
	else:
		draw_rect(r, UITheme.color("paper"))
	var ink = UITheme.color("paper") if yes else (UITheme.color("ink_soft") if no else UITheme.ink_of(col))
	draw_string(_font, Vector2(r.position.x, r.position.y + hgt * 0.7), text, HORIZONTAL_ALIGNMENT_CENTER, w, fs, ink)

## Where the nominee stood, before they were called up.
func _draw_empty_place(foot: Vector2, h: float) -> void:
	draw_set_transform(foot, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, h * 0.26, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO)

func _draw_center(_c: Vector2, nominee: String, nominator: String) -> void:
	var scaffold: Rect2 = green.gallows_rect()
	var rad: float = _portrait_radius()
	var fs = int(clampf(rad * 0.3, 14, 22))
	var c: Vector2 = green.noose() + Vector2(0, rad * 1.06)
	if nominee == "":
		var blk: String = g.w.meeting.get("block", "")
		var msg = "The town meets" if blk == "" else "%s is on the block" % g.w.by_id[blk].name
		_label(c, msg, fs + 2, blk != "", false)
		return
	var nn = g.w.by_id[nominee]
	var by = "you" if nominator == "player" else (g.w.by_id[nominator].name if g.w.by_id.has(nominator) else "")
	if on_scaffold and nominee != "player":
		var tall: float = scaffold.size.y * SCAFFOLD_STANDEE
		var foot: Vector2 = green.trapdoor() + Vector2(0, tall * 0.03)
		_draw_person(nominee, foot, tall, true, false)
		if by != "":
			_label(foot + Vector2(0, tall * 0.42), "nominated by " + by, int(fs * 0.8), false, false)
		return
	draw_circle(c, rad + 6, Color(0, 0, 0, 0.35))
	draw_circle(c, rad, C.npc_color(nominee).darkened(0.35))
	var tex = UITheme.tex("art/portraits/" + nominee, 0.3)
	if tex != null:
		# Clip the portrait to a circle. A square crop pokes through the ring's corners.
		var portrait_radius = rad - 4.0
		var src_h = minf(tex.get_height(), tex.get_width())
		var points = PackedVector2Array()
		var uvs = PackedVector2Array()
		for i in range(64):
			var direction = Vector2.from_angle(i * TAU / 64.0)
			points.append(c + direction * portrait_radius)
			uvs.append(Vector2((direction.x + 1.0) * 0.5, (direction.y + 1.0) * 0.5 * src_h / tex.get_height()))
		draw_polygon(points, PackedColorArray([Color.WHITE]), uvs, tex)
	var ring = UITheme.tex("ui/ring_gold", 0.4)
	if ring != null:
		draw_texture_rect(ring, Rect2(c - Vector2(rad, rad) * 1.08, Vector2(rad, rad) * 2.16), false)
	else:
		draw_arc(c, rad, 0, TAU, 48, UITheme.color("border"), 3.0)
	_label(c + Vector2(0, rad + fs + 6), nn.name, fs, true, false)
	if by != "":
		# Under the name, so the noose shows above the portrait (Michael, Dec 25), unless a small stage leaves no room.
		var below: float = rad + fs * 2.2
		var clear: bool = below + fs * 0.6 < _radii().y - _standee_height() * 0.55
		_label(c + Vector2(0, below if clear else -(rad + fs * 0.6)), "nominated by " + by, int(fs * 0.8), false, false)

const TALLY_FONT := 17

## The bar under the circle: what the vote needs or how the count stands. Who's on the block is at its
## left end (block_panel).
func _tally_text() -> String:
	if g == null:
		return ""
	var lines: Array = []
	if not _res.is_empty() and _res.has("order"):
		var count = 0
		for j in range(_counted):
			var o: String = _res["order"][j]
			if (o == "player" and _res["player_yes"]) or o in _res["yes"]:
				count += 1
		if animating():
			# A hand leaves the first number for the second as it's counted (Michael, Dec 23).
			lines.append("Hands up: %d        Votes counted: %d" % [hands.up_among(_res["order"].slice(_counted)), count])
		else:
			lines.append("Votes to execute: %d" % count)
		lines.append(_vote_hint if _vote_hint != "" else "Minimum votes: %d" % _res["threshold"])
		if not animating():
			lines.append({"on_block": "%s goes on the block." % g.w.by_id[_res["nominee"]].name,
				"tie": "A tie with the block: nobody is on the block.",
				"short_of_block": "Not enough to take the block.",
				"fails": "The nomination fails."}.get(_res["outcome"], ""))
		else:
			lines.append("Counting... (click to finish)")
	else:
		if hands.is_open():
			lines.append("Hands up: %d" % hands.up_among(_seats()))
		lines.append(g.vote_requirement_text())
	return "\n".join(PackedStringArray(lines.filter(func(x): return x != "")))

## Too narrow for who's on the block to sit beside the text (a larger UI scale): it goes on a line above.
func _narrow_bar() -> bool:
	return size.x < 620.0

func _tally_width() -> float:
	return maxf(1.0, size.x - 28.0 - 24.0 - (0.0 if _narrow_bar() else BlockPanel.SIZE.x))

## Explanatory counts wrap inside the bar instead of running off it.
func _tally_height() -> float:
	return _font.get_multiline_string_size(_tally_text(), HORIZONTAL_ALIGNMENT_CENTER, _tally_width(), TALLY_FONT).y

func _tally_rect(text_height: float) -> Rect2:
	var tall: float = text_height + 12.0 + BlockPanel.LINE_HEIGHT if _narrow_bar() else maxf(text_height + 12.0, BlockPanel.SIZE.y)
	return Rect2(14, size.y - tall - 6.0, size.x - 28.0, tall)

func _draw_tally() -> void:
	var height: float = _tally_height()
	var r: Rect2 = _tally_rect(height)
	draw_rect(r, Color(0.07, 0.09, 0.14, 0.85))
	draw_rect(r, UITheme.color("border").darkened(0.2), false, 1.0)
	var at := Vector2(12.0, BlockPanel.LINE_HEIGHT + 6.0) if _narrow_bar() else Vector2(BlockPanel.SIZE.x + 12.0, (r.size.y - height) * 0.5)
	draw_multiline_string(_font, r.position + at + Vector2(0, _font.get_ascent(TALLY_FONT)), _tally_text(),
		HORIZONTAL_ALIGNMENT_CENTER, _tally_width(), TALLY_FONT, -1, UITheme.color("accent"))
	if not stage.visible:
		block_panel.set_line(r.size.x if _narrow_bar() else 0.0)
		block_panel.position = r.position + (Vector2(0, 4) if _narrow_bar() else Vector2.ZERO)

# ---------------------------------------------------------------- input

func _get_tooltip(at: Vector2) -> String:
	# While the votes are counted, a click finishes the count instead.
	if not animating() and _hits.any(func(h): return h["id"] != "" and h["rect"].has_point(at)):
		return preload("res://ui/term_defs.gd").TIPS.circle_person
	return ""

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		if animating():
			finish()
			accept_event()
			return
		for i in range(_hits.size() - 1, -1, -1):
			var hit = _hits[i]
			if hit["id"] != "" and hit["rect"].has_point(ev.position):
				person_clicked.emit(hit["id"])
				accept_event()
				return
