## Wakeman role definition and simulation hooks (experimental; the Night Watch rework, Michael, Dec 24. The name and
## every line here are placeholders until Michael approves wording: docs/design/experimental_roles_wording.md).
##
## Shape: NIGHT_SPOT. Each night it walks to a block and learns of one person, seen out there or not seen out there
## (`data.out`). People at home don't count as there. With nobody out it's always "not seen", and it's never told that
## the block was empty.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "wakeman"
	display_name = "Wakeman"
	align = "good"
	kind = "info"
	status = "experimental"
	tags = ["ongoing_info", "night_walker"]
	night_walk = true
	desc = "Each night, walks to one block and learns of one person who was out there, or one who wasn't. Is out on that block."
	shape = "NIGHT_SPOT"


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	return "%s: %s %s" % [content().block_name(d.get("block", "")).trim_prefix("the "), "saw" if d.get("out", false) else "didn't see", nm.call(d.get("who", ""))]


## Seeing someone out points at them, as a Night Watch's list does; not seeing them speaks for them that night only.
func implicated(d: Dictionary) -> Array:
	return [d.who] if d.get("out", false) and d.has("who") else []


## The block of its top suspect's home, as the Night Watch picks; any block on the first night.
func pick_targets(w, n, mind):
	var ranked: Array = mind.ranked_suspects(w, n)
	var b: String = w.decision_pick(n, "wakeman_block", content().BLOCKS.keys()) if w.day == 0 or ranked.is_empty() else ranked[0].home_block
	w.dlog.think(n.id, "watch_pick", "The Wakeman walks to the block of their top suspect's home.", {"block": b})
	return b


## Who shows on `block` tonight, by the face they show (a Changeling's stolen one), less the watcher's own face.
## Nobody, on a night no one can be seen (World.visible_walkers, Vindictus).
static func _faces(w, n, block: String) -> Array:
	var out: Array = []
	var walkers: Array = w.visible_walkers() if w.has_method("visible_walkers") else w.night_walkers
	for wk in walkers:
		if wk["id"] != n.id and block in wk.get("path", [wk["block"]]):
			var face: String = w.night_face_of(wk["id"], block)
			if face != n.id and not (face in out):
				out.append(face)
	return out


func _entry(w, block: String, who: String, out: bool) -> Dictionary:
	return {"data": {"block": block, "who": who, "out": out},
		"text": ("I walked to %s: I saw %s out there" if out else "I walked to %s: I didn't see %s out there") % [content().block_name(block), w.by_id[who].name]}


## Every reading that fits what showed (`faces`), or with `false_ones`, every one that doesn't. A sound "wasn't" never
## names someone who walked there behind a stolen face: that would be untrue.
func _options(w, n, block: String, faces: Array, false_ones: bool) -> Array:
	var out: Array = []
	var walked: Array = w.night_walkers.filter(func(wk): return block in wk.get("path", [wk["block"]])).map(func(wk): return wk["id"])
	for m in w.living():
		if m == n:
			continue
		var seen: bool = m.id in faces
		if seen != false_ones:
			out.append({"who": m.id, "out": true})
		elif false_ones or faces.is_empty() or not (m.id in walked):
			out.append({"who": m.id, "out": false})
	return out


## How much a true reading helps good, best highest (Michael, Dec 24: it should generally help good, by catching an
## evil out, or by bearing out someone evil has been framing; "was there" when it can).
static func _help(w, o: Dictionary, at_kill: bool) -> int:
	var m = w.by_id[o.who]
	var framed: bool = load("res://sim/evil_frames.gd").is_frame(w, m.id) or m.id == str(w.evil_plan.get("scapegoat", ""))
	if o.out:
		if m.is_evil():
			return 7
		if at_kill:
			return 2   # a good soul seen by the murder: true, but it hurts them
		return 6 if framed and m.claim_public and bool(content().ROLES.get(m.claimed_role, {}).get("night_walk", false)) else 5
	if m.is_evil():
		return 0
	return 4 if framed else 1 + int(at_kill) * 2


## The readings the Storyteller draws from. A sound gift gives the most helpful there is, or leaning evil any true
## one, still a sighting when there is one.
func _sound(w, block: String, opts: Array) -> Array:
	var st = w.storyteller
	if st != null and st.is_active() and st.lean == st.EVIL:
		var seen: Array = opts.filter(func(o): return o.out)
		return seen if not seen.is_empty() else opts
	var at_kill: bool = _kill_block(w) == block
	var best: int = opts.map(func(o): return _help(w, o, at_kill)).max()
	var pool: Array = opts.filter(func(o): return _help(w, o, at_kill) == best)
	# Among equals, someone who lives there is the one worth hearing about (Michael, Dec 24).
	var local: Array = pool.filter(func(o): return not o.out and w.by_id[o.who].home_block == block)
	return local if not local.is_empty() else pool


static func _kill_block(w) -> String:
	var hunter = w.night_killer()
	for wk in w.night_walkers:
		if hunter != null and wk["id"] == hunter.id:
			return str(wk["block"])
	return ""


## What a broken gift says to serve evil (Michael, Dec 24: it feeds a good frame or clears the Demon, above all at a
## murder), out of the readings that are false tonight.
func _harmful(w, block: String, wrong: Array) -> Array:
	var frames = load("res://sim/evil_frames.gd")
	var at_kill: bool = _kill_block(w) == block
	var out: Array = []
	var cleared: Array = wrong.filter(func(o): return not o.out and o.who == w.demon_id)
	var demon_frame: String = frames.frame(w, "demon")
	if at_kill:
		out = cleared + wrong.filter(func(o): return o.out and o.who == demon_frame)
	else:
		# Away from the murder: the Demon seen there while it hunted elsewhere, else evil's Minion frame out walking.
		if _kill_block(w) != "":
			out = wrong.filter(func(o): return o.out and o.who == w.demon_id)
		if out.is_empty():
			var mf: String = frames.frame(w, "minion")
			out = wrong.filter(func(o): return o.out and o.who == mf and mf != demon_frame)
	return out


func generate_reading(w, n, ctx: Dictionary, _mind) -> Dictionary:
	var block: String = ctx.get("wake_block", "")
	if block == "":
		return {}
	var st = w.storyteller
	var faces: Array = _faces(w, n, block)
	var right: Array = _options(w, n, block, faces, false)
	var picked = null
	if n.gift_broken():
		var frame: String = load("res://sim/evil_frames.gd").frame(w, "demon")
		# No broken reading clears evil's Demon frame (Michael, Dec 12).
		var wrong: Array = _options(w, n, block, faces, true).filter(func(o): return o.out or o.who != frame)
		var harmful: Array = _harmful(w, block, wrong)
		if not wrong.is_empty():
			picked = st.choose_mistaken(w, "wakeman_broken", harmful, wrong.filter(func(o): return not (o in harmful)), {"for": n.id, "block": block}) \
				if st != null else w.pick(wrong)
		if picked != null and st != null:
			st.note_reading(w, st.broken_cause(n), n, [picked.who], picked.out, not picked.out)
	if picked == null:
		if right.is_empty():
			return {}
		var pool: Array = _sound(w, block, right)
		picked = st.choose(w, "wakeman", pool, Callable(), {"for": n.id, "block": block}) if st != null else w.pick(pool)
	var out: Dictionary = _entry(w, block, picked.who, picked.out)
	out["true"] = picked.out == (picked.who in faces)
	return out


## Its reading answers "what did you see that night?", so it's told or held back there once, not beside a second refusal.
func night_result_in_sightings() -> bool:
	return true


## Asked about a night whose reading it hasn't told, it says where it was and holds the name back, as the Night Watch
## does. The line is Herald's draft.
func withholds_night_sightings(n, nd: int, mind) -> String:
	for e in n.info_log:
		if e.get("role", "") == "wakeman" and e.get("day", -1) == nd and not mind.reading_disclosed(n, e):
			return "I've said where I was. The name I came away with, I'll keep for now."
	return ""


## Stand-ins until evil's own rules (Beadle): evil's scapegoat, seen on their own block.
func generate_bluff_reading(w, n, plan: Dictionary, s: String, _mate, _asked: Array) -> Dictionary:
	if s == "" or s == n.id or not w.by_id.has(s):
		return {}
	return {"entry": _entry(w, w.by_id[s].home_block, s, true), "why": "claimed to have seen evil's scapegoat %s out on their own block" % s}


func fake_medium_reading(w, _n, dd, s: String, _sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	e.merge(_entry(w, dd.home_block, s, true), true)
	return {"entry": e, "why": "made up a reading from the late Wakeman %s that saw %s, evil's scapegoat, on their last walk" % [dd.id, s], "frames": true}


## Out on its rounds: a sound Wakeman says so when asked where it was. Evil's own story is Beadle's.
func uses_night_duty_alibi(_w, n, _nd: int, was_out: bool) -> bool:
	return not n.is_evil() and was_out and n.role == "wakeman" and n.claimed_role == "wakeman"


func night_duty_alibi(w, n, nd: int, was_out: bool, block: String, mind, block_name_fn: Callable) -> Dictionary:
	if not uses_night_duty_alibi(w, n, nd, was_out):
		return {}
	var bn: String = block_name_fn.call(block)
	return {
		"handled": true,
		"line": mind.say_voiced(n, "duty_wakeman", "Walking my round to %s, as is my duty." % bn, {"block": bn}),
		"fact": {"kind": "sighting", "subject": [n.id], "block": block, "day": nd, "phase": 3, "source": n.id, "watch_claim": true,
			"text": "%s says they walked their round to %s on night %d." % [n.name, bn, nd]},
		"vantage": block,
		"how": "street",
	}
