## What the end-of-game reveal says about evil's frames and the Changeling's faces (Michael,
## Dec 12). Reads the records the simulation keeps for it (evil_plan["frame_history"], written by
## Evil.record_frames; evil_plan["faces_worn"], written by the Changeling's night tour) and never
## changes anything. The reveal cards show each soul's last frame; the text grimoire the history.
extends RefCounted

const C = preload("res://sim/content.gd")

## The approved wording (Michael, Dec 12).
const CARD_MINION = "Evil framed them as a Minion."
const CARD_DEMON = "Evil framed them as the Demon."
const GRIM_KIND = {"minion": "as a Minion", "demon": "as the Demon"}
const GRIM_FACES = "faces worn: %s"


## The days in the history, in order (day 0, before the player arrives, is left out).
static func _days(w) -> Array:
	var fh: Dictionary = w.evil_plan.get("frame_history", {})
	var days: Array = fh.keys().map(func(d): return int(d)).filter(func(d): return d >= 1)
	days.sort()
	return days

## Which frame `id` held on `day`: "demon", "minion" or "" (the later one, if it held both).
## A day's entry lists the frames in the order evil held them (Evil.record_frames).
static func held(w, id: String, day: int) -> String:
	var fh: Dictionary = w.evil_plan.get("frame_history", {})
	var entries = fh.get(day, fh.get(str(day), []))
	var kind: String = ""
	if entries is Array:
		for e in entries:
			if e is Dictionary and str(e.get("id", "")) == id:
				kind = str(e.get("kind", ""))
	return kind

## The last frame `id` ever held ("demon", "minion" or ""), even if evil later moved on: the
## frame that worked (say, they were hanged) is the one worth showing (Michael, Dec 12).
static func last_frame(w, id: String) -> String:
	var days: Array = _days(w)
	for i in range(days.size() - 1, -1, -1):
		var k: String = held(w, id, days[i])
		if k != "":
			return k
	return ""

## Runs of days `id` held one frame: [{"kind", "from", "to", "open"}], "open" when the run lasts
## to the last recorded day. Built from each day's entries in order, so a switch within a day
## (Minion, then Demon, then Minion) shows as its own runs, never merged away (Codex on #992).
static func spans(w, id: String) -> Array:
	var fh: Dictionary = w.evil_plan.get("frame_history", {})
	var days: Array = _days(w)
	var out: Array = []
	for d in days:
		var entries = fh.get(d, fh.get(str(d), []))
		if not entries is Array:
			continue
		var mine: Array = entries.filter(func(e): return e is Dictionary and str(e.get("id", "")) == id)
		if mine.is_empty():
			continue
		for e in mine:
			var k: String = str(e.get("kind", ""))
			if not out.is_empty() and out[-1].kind == k and out[-1].to >= d - 1:
				out[-1].to = d
			else:
				out.append({"kind": k, "from": d, "to": d, "open": false})
	if not out.is_empty() and not days.is_empty() and out[-1].to == days[-1]:
		out[-1].open = true
	return out

## The reveal card's line for a framed soul, or "".
static func card_line(w, id: String) -> String:
	match last_frame(w, id):
		"minion":
			return CARD_MINION
		"demon":
			return CARD_DEMON
	return ""

## The text grimoire's history: "framed as a Minion on days 1–2, then as the Demon from day 3".
static func grimoire_line(w, id: String) -> String:
	var parts: Array = []
	for s in spans(w, id):
		var when: String
		if s.open:
			when = "from day %d" % s.from
		elif s.from == s.to:
			when = "on day %d" % s.from
		else:
			when = "on days %d–%d" % [s.from, s.to]
		parts.append("%s %s" % [GRIM_KIND[s.kind], when])
	if parts.is_empty():
		return ""
	return "framed " + ", then ".join(PackedStringArray(parts))

## The faces the Changeling wore, by night: [[night, id]], nights in its own face left out.
static func faces(w) -> Array:
	var worn: Dictionary = w.evil_plan.get("faces_worn", {})
	var nights: Array = worn.keys().map(func(k): return int(k))
	nights.sort()
	var out: Array = []
	for nd in nights:
		var id: String = str(worn.get(nd, worn.get(str(nd), "")))
		if id != "" and w.by_id.has(id):
			out.append([nd, id])
	return out

## The faces grouped by runs of nights in the same face: [{"id", "from", "to"}], so a face worn
## night after night is said once ("Constance's on the second to fourth nights").
static func face_runs(w) -> Array:
	var out: Array = []
	for f in faces(w):
		if not out.is_empty() and out[-1].id == f[1] and out[-1].to == f[0] - 1:
			out[-1].to = f[0]
		else:
			out.append({"id": f[1], "from": f[0], "to": f[0]})
	return out

## A run of nights in words. `short` drops "night" after a single ordinal, as later parts of the
## card line do ("…and Jory's on the third"). Night 0 is the night before the player arrived.
static func _nights(a: int, b: int, short: bool) -> String:
	if a == b:
		if a == 0:
			return "the night before you arrived"
		return ("the %s" if short else "the %s night") % _ordinal(a)
	if a == 0:
		return "the night before you arrived through the %s night" % _ordinal(b)
	return "the %s to %s nights" % [_ordinal(a), _ordinal(b)]

## The Changeling's card line: "Wore Isolde's face on the second night, and Jory's on the third."
## Nights in its own face are left out (Michael, Dec 12).
static func faces_card_line(w) -> String:
	var runs: Array = face_runs(w)
	if runs.is_empty():
		return ""
	var parts: Array = []
	for i in runs.size():
		var name: String = w.by_id[runs[i].id].name
		var when: String = _nights(runs[i].from, runs[i].to, i > 0)
		parts.append(("%s's face on %s" % [name, when]) if i == 0 else ("%s's on %s" % [name, when]))
	var body: String
	if parts.size() == 1:
		body = parts[0]
	elif parts.size() == 2:
		body = "%s, and %s" % parts
	else:
		body = ", ".join(PackedStringArray(parts.slice(0, parts.size() - 1))) + ", and " + parts[-1]
	return "Wore %s." % body

## The text grimoire's line: "faces worn: Isolde (second night), Jory (third night)".
static func faces_grimoire_line(w) -> String:
	var runs: Array = face_runs(w)
	if runs.is_empty():
		return ""
	return GRIM_FACES % ", ".join(PackedStringArray(runs.map(func(r): return "%s (%s)" % [w.by_id[r.id].name, _nights(r.from, r.to, false).trim_prefix("the ")])))

static func _ordinal(k: int) -> String:
	return C.ORDINALS[k - 1] if k >= 1 and k <= C.ORDINALS.size() else str(k)
