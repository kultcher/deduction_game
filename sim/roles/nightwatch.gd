## Night Watch role definition and simulation hooks.
##
## Shape: NIGHT_SPOT. Each night it walks to a block and learns of one person, seen out there or not seen out there
## (`data.out`). People at home don't count as there. With nobody out it's always "not seen", and it's never told that
## the block was empty.
## These were the Wakeman's rules, an experiment (Michael, Dec 24). They replaced the first Night Watch, which learned of everyone who
## passed, on Michael's word: "Make the switch" (Dec 28).
##
## A Changeling out there in the watcher's own face can be the night's report instead, naming nobody: {"block", "own_face": true}
## (Michael, Dec 28: "let's keep 'own face' if it's the most interesting thing that could be seen that night").
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "nightwatch"
	display_name = "Night Watch"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "night_walker"]
	night_walk = true
	desc = "Each night, watches one block and learns either one person who was out there, or one who wasn't. Is out on that block."
	shape = "NIGHT_SPOT"
	request_agree_line = "I'll keep my watch over %s tonight, then."
	request_agree_voice_key = "gift_req_agree_watch"
	request_agree_slot = "block"


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	if d.get("own_face", false):
		return "%s: saw their own face" % content().block_name(d.get("block", "")).trim_prefix("the ")
	return "%s: %s %s" % [content().block_name(d.get("block", "")).trim_prefix("the "), "saw" if d.get("out", false) else "didn't see", nm.call(d.get("who", ""))]


## Seeing someone out points at them; not seeing them speaks for them that night only.
func implicated(d: Dictionary) -> Array:
	return [d.who] if d.get("out", false) and d.has("who") else []


## Passed on, in one clause: "they watched the Square, and didn't see Kiran out" (playtest 11604: two colons in a row once a Medium told it).
func retold_text(w, e: Dictionary) -> String:
	var d: Dictionary = e.get("data", {})
	var at: String = "I watched %s, and " % content().block_name(str(d.get("block", "")))
	if d.get("own_face", false):
		return at + "saw my own face out there"
	if not w.by_id.has(str(d.get("who", ""))):
		return super(w, e)
	return at + ("saw %s out" if d.get("out", false) else "didn't see %s out") % w.by_id[d.who].name


## The block the Demonologist asked for, else that of its top suspect's home; any block on the first night.
func pick_targets(w, n, mind):
	var asked: Array = mind.requested_targets(w, n, "nightwatch")
	if not asked.is_empty():
		w.dlog.think(n.id, "watch_pick", "Night Watch watches the block the Demonologist asked for.", {"block": asked[0]})
		return asked[0]
	var ranked: Array = mind.ranked_suspects(w, n)
	var b: String = w.decision_pick(n, "watch_block", content().BLOCKS.keys()) if w.day == 0 or ranked.is_empty() else ranked[0].home_block
	w.dlog.think(n.id, "watch_pick", "Night Watch watches the block of their top suspect's home.", {"block": b})
	return b


func score_gift_request(w, _n, targets: Array, top: String, parts: Dictionary, _mind) -> void:
	if top != "" and w.by_id[top].home_block == targets[0]:
		parts["already_wondering"] = Tuning.Roles.NIGHTWATCH.req_already_wondering


func counter_gift_request(w, _n, targets: Array, top: String) -> String:
	if w.by_id[top].home_block != targets[0]:
		return "I'd sooner watch %s." % content().block_name(w.by_id[top].home_block)
	return ""


func request_target_text(_w, targets: Array, block_name_fn: Callable) -> String:
	return block_name_fn.call(targets[0])


## Who shows on `block` tonight, by the face they show (a Changeling's stolen one), less the watcher's own face.
## Not a Demon hidden that night (World.visible_walkers, Vindictus).
static func _faces(w, n, block: String) -> Array:
	return faces_out(w, n.id, block)


static func faces_out(w, watcher: String, block: String, night: int = -1) -> Array:
	var out: Array = []
	for wk in w.visible_walkers(night if night >= 0 else w.day):
		if wk["id"] != watcher and block in wk.get("path", [wk["block"]]):
			var face: String = w.night_face_of(wk["id"], block)
			if face != watcher and not (face in out):
				out.append(face)
	return out


func _entry(w, block: String, who: String, out: bool) -> Dictionary:
	return {"data": {"block": block, "who": who, "out": out},
		"text": ("I watched %s: I saw %s out" if out else "I watched %s: I didn't see %s out") % [content().block_name(block), w.by_id[who].name]}


## Every reading that fits what showed (`faces`), or with `false_ones`, every one that doesn't. A sound "wasn't" never
## names someone who walked there behind a stolen face, the watcher's own included: that would be untrue. Of those who
## walked there it may name only a Demon that couldn't be seen (stand-in review of #1408; Michael, Dec 29).
func _options(w, n, block: String, faces: Array, false_ones: bool) -> Array:
	var out: Array = []
	var walked: Array = w.night_walkers.filter(func(wk): return block in wk.get("path", [wk["block"]])).map(func(wk): return wk["id"])
	for m in w.living():
		if m == n:
			continue
		var seen: bool = m.id in faces
		if seen != false_ones:
			out.append({"who": m.id, "out": true})
		elif false_ones or w.hidden_on(w.day, m.id) or not (m.id in walked):
			out.append({"who": m.id, "out": false})
	return out


## How much seeing someone out helps good, best highest (Michael, Dec 24: it should generally help good, by catching an evil out,
## or by bearing out someone evil has been framing). At the murder a good soul seen there is told of last, since it hurts them.
static func _sight(w, o: Dictionary, at_kill: bool) -> int:
	var m = w.by_id[o.who]
	if m.is_evil():
		return 3
	if at_kill:
		return 0
	return 2 if framed(w, m.id) and m.claim_public and bool(content().ROLES.get(m.claimed_role, {}).get("night_walk", false)) else 1


static func framed(w, id: String) -> bool:
	return not w.by_id[id].is_evil() and (load("res://sim/evil_frames.gd").is_frame(w, id) or id == str(w.evil_plan.get("scapegoat", "")))


## Whom it tells of not seeing, for a sound gift (Michael, Dec 26): someone good evil is framing, if the town has come to suspect
## them and this would clear them; else anyone who lives there, whichever side they're on; else anyone. Not being seen speaks for
## someone only on their own street, which they'd have had to leave, or where the murder was.
static func _unseen(w, block: String, opts: Array, at_kill: bool) -> Array:
	var gone: Array = opts.filter(func(o): return not o.out)
	var home: Array = gone.filter(func(o): return w.by_id[o.who].home_block == block)
	var frame_bites: Array = (gone if at_kill else home).filter(func(o): return framed(w, o.who) and suspected(w, o.who))
	for pool in [frame_bites, home]:
		if not pool.is_empty():
			return pool
	return gone


## Whether evil's frame on someone is working: the living good suspect them well above the town's average (Michael, Dec 26).
static func suspected(w, id: String) -> bool:
	var town: Array = w.living().map(func(m): return doubt(w, m.id))
	var average: float = town.reduce(func(t, x): return t + x, 0.0) / town.size()
	return doubt(w, id) > 0.0 and doubt(w, id) >= Tuning.Storyteller.FRAME_WORKS_RATIO * average


## How far the living good suspect `id`, on average, leaving out `id`.
static func doubt(w, id: String) -> float:
	var minds: Array = w.living_good().filter(func(m): return m.id != id)
	return minds.reduce(func(t, m): return t + load("res://sim/mind.gd").susp(m, id), 0.0) / maxi(1, minds.size())


## The readings the Storyteller draws from. A sound gift tells of someone out when it can, the most helpful to good. Leaning evil,
## any true one, still a sighting when there is one.
func _sound(w, block: String, opts: Array) -> Array:
	var st = w.storyteller
	var seen: Array = opts.filter(func(o): return o.out)
	if st != null and st.is_active() and st.lean == st.EVIL:
		return seen if not seen.is_empty() else opts
	var at_kill: bool = _kill_block(w) == block
	var best: int = seen.map(func(o): return _sight(w, o, at_kill)).max() if not seen.is_empty() else 0
	if best > 0:
		return seen.filter(func(o): return _sight(w, o, at_kill) == best)
	var unseen: Array = _unseen(w, block, opts, at_kill)
	return unseen if not unseen.is_empty() else seen


## The Changeling out on `block` tonight in the watcher's own face, or "".
static func _own_face_wearer(w, n, block: String) -> String:
	for wk in w.visible_walkers():
		if wk["id"] != n.id and block in wk.get("path", [wk["block"]]) and w.night_face_of(wk["id"], block) == n.id:
			return wk["id"]
	return ""


## `pool` where the watcher's own face was out there too (Michael, Dec 28; the order is Quill's small call, from Seneschal's suggestion): it's told
## of before anything but someone evil out at the murder. Leaning evil, it's one sighting among the rest.
func _with_own_face(w, block: String, pool: Array) -> Array:
	var st = w.storyteller
	var own: Dictionary = {"own_face": true}
	var seen: Array = pool.filter(func(o): return o.out)
	if st != null and st.is_active() and st.lean == st.EVIL:
		return seen + [own]
	return seen if _kill_block(w) == block and seen.any(func(o): return w.by_id[o.who].is_evil()) else [own]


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


## What else a wrong one says (Michael, Dec 29; docs/roles/nightwatch.md): it didn't see a good person who really did walk there, so that they look like
## a liar when they own up to it. Someone the town already suspects comes first, and never someone it has seen proven good.
func _denied(w, block: String, wrong: Array) -> Array:
	var walked: Array = w.night_walkers.filter(func(wk): return block in wk.get("path", [wk["block"]])).map(func(wk): return wk["id"])
	var out: Array = wrong.filter(func(o): return not o.out and o.who in walked and not w.by_id[o.who].is_evil() and not w.proven_good(o.who))
	var st = w.storyteller
	if st == null or out.is_empty():
		return out
	var rank: Array = st.town_rank(w)
	var doubted: Array = out.filter(func(o): return st.is_suspected(rank, o.who))
	return doubted if not doubted.is_empty() else out


## What a broken gift draws from when it comes out right: an ordinary true answer, "was there" when it can and otherwise
## someone who lives there, as a sound one prefers, but not steered to help good (Michael, Dec 24). Never one that clears
## evil's Demon frame (Michael, Dec 12).
func _plain(w, block: String, right: Array, demon_frame: String) -> Array:
	var pool: Array = right.filter(func(o): return o.out or o.who != demon_frame)
	var seen: Array = pool.filter(func(o): return o.out)
	if not seen.is_empty():
		return seen
	var local: Array = pool.filter(func(o): return w.by_id[o.who].home_block == block)
	return local if not local.is_empty() else pool


func generate_reading(w, n, ctx: Dictionary, _mind) -> Dictionary:
	var block: String = ctx.get("watch_block", "")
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
		var plain: Array = _plain(w, block, right, frame)
		# Wrong three times in four, whichever way the Storyteller leans, so nobody who knows it's broken can simply turn
		# its answer round (Michael, Dec 24).
		var wrong_rate: float = Tuning.Storyteller.SEER_BROKEN_WRONG
		var errs: bool = not wrong.is_empty() and (plain.is_empty() or (st.choose_chance(w, "nightwatch_broken_wrong", wrong_rate, true, {"for": n.id}, false, true, wrong_rate) \
			if st != null else w.chance(wrong_rate)))
		if errs:
			var walked: Array = _denied(w, block, wrong)
			picked = st.choose_mistaken(w, "nightwatch_broken", harmful, walked if not (harmful + walked).is_empty() else wrong, {"for": n.id, "block": block}) \
				if st != null else w.pick(wrong)
		elif not plain.is_empty():
			picked = st.choose(w, "nightwatch_broken_right", plain, Callable(), {"for": n.id, "block": block}) if st != null else w.pick(plain)
		if errs and st != null:
			st.note_reading(w, st.broken_cause(n), n, [picked.who], picked.out, not picked.out)
	if picked == null:
		var pool: Array = _sound(w, block, right)
		var wearer: String = "" if n.gift_broken() else _own_face_wearer(w, n, block)
		if wearer != "":
			pool = _with_own_face(w, block, pool)
		if pool.is_empty():
			return {}
		picked = st.choose(w, "nightwatch", pool, Callable(), {"for": n.id, "block": block}) if st != null else w.pick(pool)
		if picked.has("own_face"):
			w.note_own_face(n, wearer, block, "watch")
			return {"data": {"block": block, "own_face": true}, "text": "I watched %s: I saw my own face out there" % content().block_name(block), "true": true}
	var out: Dictionary = _entry(w, block, picked.who, picked.out)
	out["true"] = picked.out == (picked.who in faces)
	return out


## Its reading answers "what did you see that night?", so it's told or held back there once, not beside a second refusal.
func night_result_in_sightings() -> bool:
	return true


## Asked about a night whose reading it hasn't told, it says where it was and holds the name back.
func withholds_night_sightings(n, nd: int, mind) -> String:
	for e in n.info_log:
		if e.get("role", "") == "nightwatch" and e.get("day", -1) == nd and not mind.reading_disclosed(n, e):
			return "I've said where I was. The name I came away with, I'll keep for now."
	return ""


## Evil's made-up report (Michael, Dec 24; small calls, Beadle), one person like a real one:
##   - about half the nights with a kill, from the murder block, or away from it (Evil.watches_the_kill): it
##     saw the Demon frame there; or it didn't see its own Demon there, the likelier the more the town suspects the
##     Demon (the alibi lie's rule, Evil.alibi_lies: its Insight weighted by that pressure);
##   - otherwise evil's frame `s`, out on their own block;
##   - with nobody to frame, someone good it knows was out, or else someone good it didn't see: harmless, to pass as honest.
## It never names a teammate as seen. On a night evil knows its Demon was hidden it frames nobody (Evil.knows_dark): there it covers its
## Demon, or tells of someone good, out or not.
func generate_bluff_reading(w, n, _plan: Dictionary, s: String, _mate, asked: Array) -> Dictionary:
	var ev = load("res://sim/evil.gd")
	var dark: bool = ev.knows_dark(w, w.day)
	var at_kill: bool = asked.is_empty() and ev.watches_the_kill(w, n, w.day)
	# Kept for every report, asked for or not drawn too: the day's planter leaves one from away from the murder alone (review of #1254). A
	# scripted case keeps none, and is planted as before.
	if w.scripted.is_empty():
		if not w.evil_plan.has("watch_split"):
			w.evil_plan["watch_split"] = {}
		w.evil_plan["watch_split"]["%s:%d" % [n.id, w.day]] = at_kill
	if not asked.is_empty():   # a block the player asked it to watch comes first (Michael, Dec 22)
		if not dark and s != "" and s != n.id and w.by_id.has(s) and w.by_id[s].alive and w.by_id[s].home_block == asked[0] and w.day >= ev.first_walk_night(w):
			return {"entry": _entry(w, asked[0], s, true), "why": "watched the block it was asked to, and claimed to have seen evil's scapegoat %s out there" % s}
		return _harmless(w, n, asked[0])
	if at_kill:
		var at: String = ev.strike_block(w, w.day)
		var d = w.demon()
		if d != null and d.alive and d != n and w.decision_roll(n, "nightwatch_covers", clampf(float(n.traits.get("insight", 0.5)) * ev.town_view(w, d), 0.0, 1.0), {"block": at}, d.id):
			return {"entry": _entry(w, at, d.id, false), "why": "claimed to have been at the murder block, and not to have seen %s, its Demon" % d.id}
		var df: String = load("res://sim/evil_frames.gd").plant_target(w, false, n.id)
		if not dark and df != "" and df != n.id:
			return {"entry": _entry(w, at, df, true), "why": "claimed to have seen evil's frame %s at the murder block" % df}
	if not dark and s != "" and s != n.id and w.by_id.has(s) and w.by_id[s].alive and w.day >= ev.first_walk_night(w):
		return {"entry": _entry(w, w.by_id[s].home_block, s, true), "why": "claimed to have seen evil's scapegoat %s out on their own block" % s}
	for k in n.intel:
		var it: Dictionary = n.intel[k]
		if it["kind"] == "walker" and int(it.get("night", -1)) == w.day and str(it.get("block", "")) != "" and it["about"] != n.id and w.by_id[it["about"]].alive and not w.by_id[it["about"]].is_evil() \
				and not (dark and load("res://sim/evil_frames.gd").is_frame(w, str(it["about"]))):   # it would clear its own frame
			return {"entry": _entry(w, str(it["block"]), it["about"], true), "why": "told of %s, whom it knows was out" % it["about"]}
	return _harmless(w, n, "")


## Someone good, not seen on their own block (or on `block`): never a frame of evil's, whom it would speak for.
func _harmless(w, n, block: String) -> Dictionary:
	var frames = load("res://sim/evil_frames.gd")
	var pool: Array = w.living_good().filter(func(m): return m != n and not frames.is_frame(w, m.id))
	# On a given block, someone who lives there, as a real one would tell of.
	var local: Array = pool.filter(func(m): return m.home_block == block)
	if not local.is_empty():
		pool = local
	if pool.is_empty():
		return {}
	var g = w.pick(pool)
	return {"entry": _entry(w, g.home_block if block == "" else block, g.id, false), "why": "said it didn't see %s, which harms nobody" % g.id}


## Its own face, told in each voice's own words (Michael, Dec 22); "" for a report that names someone, told as any reading is.
func voiced_reading(w, n, e: Dictionary, audience: String) -> String:
	if load("res://sim/own_face.gd").of_reading(w, n, e).is_empty():
		return ""
	var said: Dictionary = load("res://sim/own_face.gd").line(w, n, {"block": e.data.block, "day": e.day, "how": "watch"}, audience == "town")
	return str(said.get("text", ""))


## Told to the town, its own face goes on the board and into everyone's reckoning with it.
func after_public_reading(w, n, e: Dictionary, lines: Array, facts: Array, _mind) -> void:
	if not load("res://sim/own_face.gd").of_reading(w, n, e).is_empty():
		load("res://sim/own_face.gd").tell_now(w, n, lines, facts)


func bluff_reading_at(w, n, block: String) -> Dictionary:
	return _harmless(w, n, block)


## Another report from the same walk, for when evil lets up on a frame or won't clear one.
func bluff_alternatives(w, n, _plan: Dictionary, s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var out: Array = []
	var dark: bool = load("res://sim/evil.gd").knows_dark(w, int(entry.get("day", w.day)))   # the night it speaks of
	if not dark and s != "" and s != n.id and w.by_id.has(s) and w.by_id[s].alive and not (s == d.get("who", "") and d.get("out", false)) and w.by_id[s].home_block == str(d.get("block", "")):
		out.append({"entry": _entry(w, str(d.block), s, true), "why": "says it saw %s out there instead" % s})
	var h: Dictionary = _harmless(w, n, str(d.get("block", "")))
	if not h.is_empty():
		out.append(h)
	return out


## An evil soul's made-up report for night `nd`, or {}.
static func _fake_report(n, nd: int) -> Dictionary:
	return load("res://sim/evil.gd")._own_fake_reading(n, nd, "nightwatch")


## A dead Night Watch's last watch, made up by a Medium: evil's scapegoat, seen on the dead one's own block. None for a
## night evil knows its Demon was hidden: it would clear them.
func fake_medium_reading(w, _n, dd, s: String, _sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	if load("res://sim/evil.gd").knows_dark(w, int(e.get("day", -1))):
		return {}
	e.merge(_entry(w, dd.home_block, s, true), true)
	return {"entry": e, "why": "made up a reading from the late Night Watch %s that saw %s, evil's scapegoat, on their last watch" % [dd.id, s], "frames": true}


## Out on its watch: a real Night Watch says so when asked where it was, and so does an evil soul with a report for that night.
func uses_night_duty_alibi(_w, n, nd: int, was_out: bool) -> bool:
	if n.is_evil():
		return not _fake_report(n, nd).is_empty()
	return was_out and n.role == "nightwatch" and n.claimed_role == "nightwatch"


func night_duty_alibi(w, n, nd: int, was_out: bool, block: String, mind, block_name_fn: Callable) -> Dictionary:
	if not uses_night_duty_alibi(w, n, nd, was_out):
		return {}
	if n.is_evil():
		block = str(_fake_report(n, nd).data.block)
		var where: String = n.history.get(w.time_key(nd, 3), "home:" + n.home_block)
		w.dlog.think(n.id, "lie", "Claimed to have kept watch on %s, though they were %s." % [content().block_name(block), ("out on " + content().block_name(where.split(":")[1])) if where.begins_with("night:") else "at home"], {"lie": true})
	var bn: String = block_name_fn.call(block)
	return {
		"handled": true,
		"line": mind.say_voiced(n, "duty_nightwatch", "Keeping watch over %s, as is my duty." % bn, {"block": bn}),
		"fact": {"kind": "sighting", "subject": [n.id], "block": block, "day": nd, "phase": 3, "source": n.id, "watch_claim": true,
			"text": "%s says they kept watch on %s on night %d." % [n.name, bn, nd]},
		"vantage": block,
		"how": "street",
	}


func pressed_night_line(_w, _n, fact: Dictionary, _night: int, when: String, alternate: bool, block_name_fn: Callable) -> String:
	return ("I was keeping watch on %s %s; my account stands." if alternate else "My watch took me through %s %s. That's where I was.") % [block_name_fn.call(fact.get("block", "")), when]


func pressed_night_slots(_w, _n, fact: Dictionary, _night: int, when: String, block_name_fn: Callable) -> Dictionary:
	return {"block": block_name_fn.call(fact.get("block", "")), "when": when}


## Whether a good Night Watch may speak of seeing someone out that night: not while it holds its reading back, and never against its own "I didn't see them" on that block, which a broken gift can say of someone it
## passed in the street (stand-in review of #1408).
static func may_tell_sighting(n, b: Dictionary, mind) -> bool:
	for e in n.info_log:
		if str(e.get("role", "")) != "nightwatch" or int(e.get("day", -1)) != int(b.day):
			continue
		if not mind.reading_disclosed(n, e) or (not bool(e.data.get("out", true)) and str(e.data.get("who", "")) == str(b.who) and e.data.block == b.block):
			return false
	return true


## An evil soul's story of the night is its report: it tells the town of no other sighting, nor of that one before the report.
func check_public_sighting_pregate(_w, n, b: Dictionary, mind) -> int:
	if not n.is_evil():
		return 0 if may_tell_sighting(n, b, mind) else -1
	var story: Dictionary = _fake_report(n, int(b.day))
	return 1 if not story.is_empty() and mind.reading_disclosed(n, story) and bool(story.data.out) and b.block == story.data.block and b.who == story.data.who else -1


## Asked whom it saw. An evil soul says only what its report says: whoever it told of seeing out, once the report is told, as a real one
## would say again; otherwise nothing (what it truly saw from its window would give the round away).
func override_night_sightings(w, n, nd: int, reported: Array = []) -> Dictionary:
	if n.is_evil():
		var story: Dictionary = _fake_report(n, nd)
		if story.is_empty():
			return {}
		if not bool(story.data.out) or not w.by_id.has(story.data.who) or not load("res://sim/mind.gd").reading_disclosed(n, story):
			return {"handled": true, "reported": []}
		w.dlog.think(n.id, "lie", "Told of seeing %s %s, to match its made-up watch." % [story.data.who, content().spoken_when(nd, -1)])
		return {"handled": true, "reported": [{"kind": "saw", "who": story.data.who, "loc": "", "block": story.data.block, "day": nd, "phase": 3, "how": "street", "detail": "street"}]}
	return {"handled": true, "reported": reported.filter(func(b): return may_tell_sighting(n, {"day": nd, "who": b.who, "block": b.get("block", "")}, load("res://sim/mind.gd")))}
