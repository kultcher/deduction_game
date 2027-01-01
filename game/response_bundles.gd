## Summarised meeting answers (Michael, Nov 19; capped Dec 6). After a case is presented, at most
## MAX_FULL answers are said in full, the target's included. Everyone else has a word in the
## room strip (Michael, Dec 9, playtest 73881): a small portrait and a short line saying where
## they stand on the case itself, under a heading that names the case. They used to agree with
## the speaker they sat under, which read wrongly when that speaker turned on someone else or
## turned the case down. The text log shows the same: a chime-in is logged as said, and the full
## answer it stands in for isn't.
##
## Who speaks in full: answers are grouped by stance (accept, partial, reject). With room, each
## stance group has one full speaker; without, the lowest stance keeps its own and the rest
## share one. A group's full speaker is its strongest agreer (Michael, Dec 6), from among those whose
## vote the case changed when there are any (Michael, Dec 18).
extends RefCounted

const Dialogue = preload("res://sim/dialogue.gd")
const C = preload("res://sim/content.gd")

## Answers said in full, the target's included (Michael, Dec 6).
const MAX_FULL = 3
## How many of them may turn to somebody else after answering a case that someone is good (Michael, Jan 1).
const NAMES_MOST = 2
const STANCE_RANK = {"accept": 2, "partial": 1, "reject": 0}
const BAND_RANK = {"fell": 0, "still": 1, "rose": 2, "rose_lot": 3}
## Where someone stands on the case, in the order the strip shows them.
const ROOM_KINDS = ["convinced", "already", "partly", "unconvinced"]
## The strip's lines in each voice (chime_already, chime_partly, chime_unconvinced, chime_other;
## wording by Michael, Dec 9), and these for anyone without one. {name}: whom they name instead.
const CHIME_PARTLY = "Perhaps, but I still have some doubts."
const CHIME_ALREADY = "I thought as much already."
const CHIME_UNCONVINCED = "I'm not convinced."
const CHIME_OTHER = "I'm not convinced. I think it's {name}."
## When how someone would vote parts from what they make of the case (Michael, Dec 22; Beadle): an entry's
## `vote_reply` is "no_hang" (agrees, but wouldn't vote to hang) or "would_hang" (turns it down, but
## would hang them anyway). It's set where the full reply is chosen (present_accept_no_hang and
## present_reject_would_hang), so both say it of the same people.
const CHIME_VOTES = {"no_hang": "I agree, but I wouldn't hang them.", "would_hang": "I'm not convinced, but I'd hang them anyway."}

## When the case moved someone a lot, and more on somebody else than on its subject (`moved_on`, GamePresentation.moved_on): they say
## so, in the strip and in a full answer, or it reads as plain agreement (Michael, Dec 29; playtest 90566, day 2).
const CHIME_MOVED_ON = "Perhaps, but it's {name} it makes me wonder about."
const REPLY_MOVED_ON = "But it's {name} it makes me wonder about, more than {target}."

## How far the case moved a listener toward its claim, in points out of 100 (Michael, Nov 19).
## The caller passes movement toward the claim, so a clearing case counts falling suspicion.
static func movement_band(delta: float) -> String:
	var pts: float = delta * 100.0
	if pts >= 15.0:
		return "rose_lot"
	if pts >= 5.0:
		return "rose"
	if pts > -5.0:
		return "still"
	return "fell"

## entries: [{id, name, lines, facts, agreement, stance, delta, trust, seat, held, holds, vote_reply?, moved_on?}] in
## seat order; held and holds: whether they believed the case's claim before it and after.
## heading: what the room strip says the room is judging.
## Returns what to say, in order: each full answer's lines, each chime-in as its own speech line
## marked "bundled", and {"facts": [...]} entries for cards anyone's answer added. The first full
## line carries "room" ({heading, people}), and the later ones "room_hold", so the strip stays up
## through the whole answer to the case.
## accuses: whether the case is against its subject; a defence isn't compared with them ("more than Jory" would read wrongly).
static func arrange(entries: Array, target: String, heading: String = "", accuses: bool = true) -> Array:
	var last: Array = []
	var others: Array = []
	for e in entries:
		if e.lines.is_empty():
			continue
		if e.id == target:
			last.append(e)
		else:
			others.append(e)
	var out: Array = []
	var facts: Array = []
	var room: Array = []
	if not others.is_empty():
		var slots: int = maxi(1, MAX_FULL - last.size())
		# Stance groups, highest first; without room, the lowest keeps its own and the rest share.
		var ranks: Array = []
		for e in others:
			var r: int = _rank(e)
			if not ranks.has(r):
				ranks.append(r)
		ranks.sort()
		ranks.reverse()
		var groups: Array = []
		if ranks.size() <= slots:
			for r in ranks:
				groups.append(others.filter(func(e): return _rank(e) == r))
		else:
			var low: int = ranks.back()
			groups.append(others.filter(func(e): return _rank(e) != low))
			groups.append(others.filter(func(e): return _rank(e) == low))
		var reps: Array = groups.map(func(b): return _representative(b))
		if not accuses:
			# Hearing that someone's good, people answer about them: a full answer may end on whom it turned them against, for the
			# NAMES_MOST it moved most, and nobody in the strip does (Michael, Jan 1; playtest 79944: six of nine spoke only of Merritt).
			var turned: Array = reps.filter(func(e): return str(e.get("moved_on", "")) != "")
			turned.sort_custom(func(x, y): return float(x.get("moved_by", 0.0)) > float(y.get("moved_by", 0.0)))
			var named: Array = turned.slice(0, NAMES_MOST).map(func(e): return e.id)
			groups = groups.map(func(b): return b.map(func(e): return e if e.id in named else e.merged({"moved_on": ""}, true)))
		for b in groups:
			var rep: Dictionary = b.filter(func(e): return reps.any(func(r): return r.id == e.id))[0]
			var rest: Array = b.filter(func(e): return e != rep)
			var spoken: Array = _with_moved_on(rep, target, accuses)
			var chimes: Array = []
			for o in rest:
				var said: String = chime(o, room.size(), target, accuses)
				chimes.append({"speaker": o.id, "name": o.name, "text": said, "statement": said, "bundled": true})
				room.append({"speaker": o.id, "name": o.name, "text": said, "own": said, "kind": room_kind(o)})
				if not o.facts.is_empty():
					facts.append_array(o.facts)
			out.append_array(spoken)
			out.append_array(chimes)
			if not rep.facts.is_empty():
				facts.append_array(rep.facts)
	if not facts.is_empty():
		out.append({"facts": facts})
	for e in last:
		out.append_array(_spoken(e))
	return _with_room(out, room, heading)

## Hangs the strip on the first full line and holds it through the others.
static func _with_room(said: Array, room: Array, heading: String) -> Array:
	if room.is_empty():
		return said
	var people: Array = []
	for k in ROOM_KINDS:
		people.append_array(room.filter(func(p): return p.kind == k))
	var out: Array = []
	var placed: bool = false
	for line in said:
		if not (line is Dictionary and line.has("speaker") and not line.get("bundled", false)):
			out.append(line)
			continue
		var held: Dictionary = line.duplicate()
		if placed:
			held["room_hold"] = true
		else:
			held["room"] = {"heading": heading, "people": people}
			placed = true
		out.append(held)
	return out

static func _rank(e: Dictionary) -> int:
	return int(STANCE_RANK.get(str(e.get("stance", "")), 1))

## Where someone stands on the case: their voiced stance only says how far it moved them, so
## someone who believed it all along reads "reject" (playtest 73881, day 2: the "rejecting" town
## voted 7 to 3 to hang Bart). What they believe after it settles that.
static func room_kind(e: Dictionary) -> String:
	var still: bool = movement_band(float(e.get("delta", 0.0))) == "still"
	var fell: bool = movement_band(float(e.get("delta", 0.0))) == "fell"
	var held: bool = bool(e.get("held", false))
	if str(e.get("stance", "")) == "accept":
		return "already" if held and still else "convinced"
	if bool(e.get("holds", false)):
		if fell:
			return "partly"
		return "already" if held else "convinced"
	return "partly" if str(e.get("stance", "")) == "partial" else "unconvinced"

## A chime-in: a short line on the case in the speaker's voice. Someone unconvinced says whom
## they suspect instead, when that's someone other than the case's target, unless `names` is off.
static func chime(o: Dictionary, i: int, target: String = "", names: bool = true) -> String:
	if str(o.get("moved_on", "")) != "":
		return _moved_on_short(o)
	var vote: String = str(o.get("vote_reply", ""))
	if CHIME_VOTES.has(vote):
		return Dialogue.voice_line(o.id, "chime_" + vote, CHIME_VOTES[vote])
	match room_kind(o):
		"already":
			return Dialogue.voice_line(o.id, "chime_already", CHIME_ALREADY)
		"partly":
			return Dialogue.voice_line(o.id, "chime_partly", CHIME_PARTLY)
		"unconvinced":
			for s in _suspects(o) if names else []:
				if str(s) != target:
					var who: String = _cast_name(str(s))
					return Dialogue.voice_line(o.id, "chime_other", CHIME_OTHER.replace("{name}", who), {"name": who})
			return Dialogue.voice_line(o.id, "chime_unconvinced", CHIME_UNCONVINCED)
	return agreement_line(o.id, i)

static func _moved_on_short(e: Dictionary) -> String:
	var who: String = _cast_name(str(e.moved_on))
	return Dialogue.voice_line(e.id, "chime_moved_on", CHIME_MOVED_ON.replace("{name}", who), {"name": who})

## A full answer's lines, its reply ending on whom the case really moved them on, unless it names them already.
static func _with_moved_on(e: Dictionary, target: String, accuses: bool) -> Array:
	var out: Array = e.lines.duplicate()
	var who: String = str(e.get("moved_on", ""))
	if who == "" or not (out[0] is Dictionary and out[0].has("text")) or who in _suspects(e) or _cast_name(who) in str(out[0].text):
		return out
	var said: String = _moved_on_short(e)
	if accuses:
		var slots := {"name": _cast_name(who), "target": _cast_name(target)}
		said = Dialogue.voice_line(e.id, "reply_moved_on", REPLY_MOVED_ON.format(slots), slots)
	out[0] = out[0].duplicate()
	out[0]["text"] = str(out[0].text) + " " + said
	return out

static func _cast_name(id: String) -> String:
	for p in C.CAST:
		if str(p["id"]) == id:
			return str(p["name"])
	return id.capitalize()

static func _suspects(e: Dictionary) -> Array:
	var line = e.lines[0] if not e.lines.is_empty() else {}
	return Array(line.get("reply_suspects", [])) if line is Dictionary else []

static func _spoken(e: Dictionary) -> Array:
	var out: Array = e.lines.duplicate()
	if not e.facts.is_empty():
		out.append({"facts": e.facts})
	return out

## The group's strongest agreer (Michael, Dec 6): the highest voiced stance first (a shared
## group mixes accepting and partial answers, and an evil listener's agreement score needn't
## match its stance; Codex on #806), then agreement, then trust in the player, then seat order.
static func _representative(b: Array) -> Dictionary:
	# Someone whose vote the case changed speaks for their group first (Michael, Dec 18), so the
	# answers shown in full include a changed mind whenever there is one.
	var changed: Array = b.filter(func(e): return bool(e.get("vote_changed", false)))
	if not changed.is_empty() and changed.size() < b.size():
		b = changed
	var best: Dictionary = b[0]
	for e in b:
		var sr: int = _rank(e) - _rank(best)
		if sr > 0:
			best = e
			continue
		if sr < 0:
			continue
		var d: float = float(e.agreement) - float(best.agreement)
		if d > 0.0001 or (absf(d) <= 0.0001 and (float(e.trust) > float(best.trust) + 0.0001 or (absf(float(e.trust) - float(best.trust)) <= 0.0001 and int(e.seat) < int(best.seat)))):
			best = e
	return best

## A short agreement line in the speaker's voice, alternating two so a row doesn't repeat.
static func agreement_line(id: String, i: int) -> String:
	var key: String = "agree_short_a" if i % 2 == 0 else "agree_short_b"
	return Dialogue.voice_line(id, key, "Agreed.")
