## Summarised meeting answers (Michael, Nov 19; capped Dec 6). After a case is presented, at most
## MAX_FULL answers are said in full, the target's included. Everyone else chimes in under one
## of them: a small portrait and a short agreement line, with one point of difference when
## there is one ("…, but I still have some doubts", "…, except I think it's Dorian"). The text
## log shows the same: a chime-in is logged as said, and the full answer it stands in for isn't.
##
## Who speaks in full: answers are grouped by stance (accept, partial, reject). With room, each
## stance group has one full speaker; without, the lowest stance keeps its own and the rest
## share one. A group's full speaker is its strongest agreer, so a chime-in never shows more
## agreement than the answer it joins (Michael, Dec 6).
extends RefCounted

const Dialogue = preload("res://sim/dialogue.gd")
const C = preload("res://sim/content.gd")

## Answers said in full, the target's included (Michael, Dec 6).
const MAX_FULL = 3
## Most small portraits in one row; the rest are counted ("+2 more").
const MAX_SHOWN = 5
const STANCE_RANK = {"accept": 2, "partial": 1, "reject": 0}
const BAND_RANK = {"fell": 0, "still": 1, "rose": 2, "rose_lot": 3}
## The point of difference a chime-in adds (DRAFT wording for Michael, Dec 6). {name}: whom
## they name instead.
const TAG_DOUBTS = "but I still have some doubts"
const TAG_OTHER = "except I think it's {name}"
## A chime-in from someone the answer it joins names as a suspect (DRAFT wording; Greta said
## "Agreed." to being called evil in playtest 73881).
const CHIME_NAMED = "That's not so."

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

## entries: [{id, name, lines, facts, agreement, stance, delta, trust, seat}] in seat order.
## Returns what to say, in order: each full answer's lines (its first line carrying "agree",
## and "agree_more" past MAX_SHOWN), each chime-in as its own speech line marked "bundled",
## and {"facts": [...]} entries for cards anyone's answer added.
static func arrange(entries: Array, target: String) -> Array:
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
		for b in groups:
			var rep: Dictionary = _representative(b)
			var rest: Array = b.filter(func(e): return e != rep)
			var spoken: Array = rep.lines.duplicate()
			var first: Dictionary = (spoken[0] as Dictionary).duplicate() if spoken[0] is Dictionary else {}
			var chimes: Array = []
			var agree: Array = []
			for i in range(rest.size()):
				var o: Dictionary = rest[i]
				var said: String = chime(o, rep, i)
				chimes.append({"speaker": o.id, "name": o.name, "text": said, "statement": said, "bundled": true})
				if i < MAX_SHOWN:
					agree.append({"speaker": o.id, "name": o.name, "text": said, "own": said})
				if not o.facts.is_empty():
					facts.append_array(o.facts)
			if not first.is_empty():
				first["agree"] = agree
				if rest.size() > MAX_SHOWN:
					first["agree_more"] = rest.size() - MAX_SHOWN
				spoken[0] = first
			out.append_array(spoken)
			out.append_array(chimes)
			if not rep.facts.is_empty():
				facts.append_array(rep.facts)
	if not facts.is_empty():
		out.append({"facts": facts})
	for e in last:
		out.append_array(_spoken(e))
	return out

static func _rank(e: Dictionary) -> int:
	return int(STANCE_RANK.get(str(e.get("stance", "")), 1))

## A chime-in: the speaker's short agreement line, and one point of difference from the answer
## it joins when there is one: moved less (or a lower stance) first, then a different suspect.
static func chime(o: Dictionary, rep: Dictionary, i: int) -> String:
	if o.id in _suspects(rep):
		return CHIME_NAMED
	var base: String = agreement_line(o.id, i)
	var tag: String = ""
	if int(BAND_RANK.get(movement_band(float(o.delta)), 1)) < int(BAND_RANK.get(movement_band(float(rep.delta)), 1)) or _rank(o) < _rank(rep):
		tag = TAG_DOUBTS
	else:
		# Compared role by role (Demon, then accomplice), so a Marked mention isn't taken for
		# a suspect and swapped roles still count as a difference (Codex on #806).
		var mine: Array = _suspects(o)
		var theirs: Array = _suspects(rep)
		for k in range(mine.size()):
			if k >= theirs.size() or str(mine[k]) != str(theirs[k]):
				tag = TAG_OTHER.replace("{name}", _cast_name(str(mine[k])))
				break
	if tag == "":
		return base
	return base.rstrip(".!") + ", " + tag + "."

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
