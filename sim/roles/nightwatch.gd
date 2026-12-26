## Night Watch role definition and simulation hooks.
##
## Shape: NIGHT_ROUTE (each night, watches one block and learns who moved through it).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "nightwatch"
	display_name = "Night Watch"
	align = "good"
	kind = "info"
	tags = ["night_walker"]
	night_walk = true
	desc = "Each night, watches one block and learns who moved through it. Is out on that block."
	shape = "NIGHT_ROUTE"
	request_agree_line = "I'll keep my watch over %s tonight, then."
	request_agree_voice_key = "gift_req_agree_watch"
	request_agree_slot = "block"


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	var C = content()
	var seen: Array = d.get("seen", [])
	var bname: String = C.block_name(d.get("block", "")).trim_prefix("the ")
	return "%s: saw %s" % [bname, ", ".join(PackedStringArray(seen.map(nm))) if not seen.is_empty() else "nobody"]


func pick_targets(w, n, mind):
	var asked: Array = mind.requested_targets(w, n, "nightwatch")
	if not asked.is_empty():
		w.dlog.think(n.id, "watch_pick", "Night Watch watches the block the Demonologist asked for.", {"block": asked[0]})
		return asked[0]
	var ranked: Array = mind.ranked_suspects(w, n)
	var b: String = ""
	if w.day == 0 or ranked.is_empty():
		b = w.decision_pick(n, "watch_block", content().BLOCKS.keys())
	else:
		b = ranked[0].home_block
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


func generate_reading(w, n, ctx: Dictionary, _mind) -> Dictionary:
	var watch_block: String = ctx.get("watch_block", "")
	if watch_block == "":
		return {} # didn't go out (the knell)
	var broken: bool = n.gift_broken()
	var seen: Array = []
	var own_face: bool = false
	for wk in w.visible_walkers():
		if watch_block in wk.get("path", [wk["block"]]) and wk["id"] != n.id:
			# The watch sees a face: the Changeling's stolen one. Its own is told beside the list, never in it
			# (Michael, Dec 22): the watcher knows it for a Changeling, not who's behind it.
			# The Changeling wearing someone also out on this block is that face seen twice, and
			# the watch says so (Michael, Dec 12: read it literally). Each walker shows one face,
			# so only that pair can repeat a name.
			var shown: String = w.night_face_of(wk["id"], watch_block)
			if shown == n.id:
				# A broken watch can't show it: it knows nothing of the night's truth.
				if not broken:
					own_face = true
					w.note_own_face(n, wk["id"], watch_block, "watch")
				continue
			var face: String = shown
			if seen.count(face) < 2:
				seen.append(face)
	var real: Array = seen.duplicate()
	var st = w.storyteller
	if broken and st != null and st.is_active():
		seen = _broken_seen(w, n, watch_block, real, st)
		if not _same_souls(seen, real):
			st.note_reading(w, st.broken_cause(n), n, seen, seen, real)
	elif broken:
		seen = []
		var innocent = w.pick(w.living().filter(func(m): return m != n and not (m.id in real)))
		if innocent:
			seen.append(innocent.id)
	return {
		"data": {"block": watch_block, "seen": seen},
		"true": seen == real,
		"text": ("I watched %s: %s" % [content().block_name(watch_block),
			("I saw " + _seen_names(w, seen)) if not seen.is_empty() else ("I saw nobody else" if own_face else "I saw nobody")]) + _changeling_tag(w, seen),
	}


## A broken watch's sightings (Storyteller batch 4; Michael, Dec 7). Never the true list.
## Plausible, what an evil Storyteller would show, keeping any good who really passed (it's
## more credible):
## - the Demon walked tonight and the watch is elsewhere than the kill: the Demon, seen away
##   from the kill block (an alibi);
## - the watch is on the kill block: evil's Demon frame (EvilFrames; a murder-block sighting);
## - otherwise: evil's Minion frame, seen leaving home (EvilFrames; Michael, Dec 12, Q1), when it
##   isn't also the Demon frame; with no Minion frame, a good soul who stayed in (Q2), never the
##   Demon frame (no Demon frame away from the kill block).
## Arbitrary: any other soul who wasn't there, with the good who really passed.
func _broken_seen(w, n, watch_block: String, real: Array, st) -> Array:
	var goods_there: Array = real.filter(func(id): return w.by_id.has(id) and not w.by_id[id].is_evil())
	var kill_block: String = ""
	var demon_walked: bool = false
	var hunter = w.night_killer()
	for wk in w.night_walkers:
		if hunter != null and wk["id"] == hunter.id:
			kill_block = str(wk["block"])
		if wk["id"] == w.demon_id:
			demon_walked = true
	var walker_ids: Array = w.night_walkers.map(func(wk): return wk["id"])
	var EvilFrames = load("res://sim/evil_frames.gd")
	var demon_frame: String = EvilFrames.frame(w, "demon")
	var shown: Array = []  # who to add to the good really there, one option each
	if demon_walked and kill_block != "" and watch_block != kill_block:
		shown = [w.demon_id]
	elif kill_block != "" and watch_block == kill_block:
		# A sighting on the murder block goes to evil's Demon frame (two frames, section 3; the
		# scapegoat until step 1).
		# The Storyteller's rule: not braked (Michael, Dec 11, settling question C).
		var sg: String = EvilFrames.frame_for(w, "murder_block_sighting", true)
		if _frameable(w, n, sg):
			shown = [sg]
	else:
		# Off the kill block: the Minion frame, out walking (Q1), never the Demon frame. Asked for
		# by name, not as a leaving-home lie, which goes to the Demon frame from five alive (two
		# frames' push_target). Until step 1 both frames are the scapegoat, so this waits for it.
		var mf: String = EvilFrames.frame(w, "minion")
		if mf != demon_frame and _frameable(w, n, mf):
			shown = [mf]
	if watch_block != kill_block:
		var phantom: Array = _phantom_changeling(w, n, watch_block, goods_there, real, demon_frame, st)
		if not phantom.is_empty():
			return phantom
	var plausible: Array = _with_goods(goods_there, shown, real)
	if plausible.is_empty():
		# Q2: no frame to show, today's choice: a good soul who stayed in, but not the Demon frame
		# away from the kill block (Q1).
		var home_goods: Array = w.living_good().filter(func(m): return m != n and not (m.id in walker_ids) and (m.id != demon_frame or watch_block == kill_block)).map(func(m): return m.id)
		plausible = _with_goods(goods_there, home_goods, real)
	# Arbitrary: any other soul who wasn't there, still with the good who really passed (Codex on
	# #858: they're kept whichever way the Storyteller draws).
	var others: Array = w.living().filter(func(m): return m != n and not (m.id in real)).map(func(m): return m.id)
	var arbitrary: Array = _with_goods(goods_there, others, real).filter(func(o): return not (o in plausible))
	var picked = st.choose_mistaken(w, "nightwatch_broken", plausible, arbitrary, {"for": n.id, "block": watch_block, "truth": real})
	if picked != null:
		return picked
	# Nothing else to say (everyone else alive passed, and nobody stayed in): the good who passed,
	# alone, when that isn't the truth (Codex on #858); else nobody.
	return goods_there if not _same_souls(goods_there, real) else []


## A phantom Changeling (C16; Michael, Dec 12): one face named twice, as if a Changeling wore it,
## when the script has a Changeling and none is alive (a dealt one that died counts). Away from the
## kill block only (on it, the Demon frame wins). Leaning evil at PHANTOM_CHANGELING_SHARE, neutral
## at PHANTOM_CHANGELING_NEUTRAL_SHARE, never leaning good. The face doubled: a good soul who really
## passed (one true sighting and a copy is the most credible), else evil's Minion frame out
## walking; never the Demon frame (a doubled Demon frame says a Changeling wore it, half clearing
## it). Returns the sightings, or [] for none.
func _phantom_changeling(w, n, watch_block: String, goods_there: Array, real: Array, demon_frame: String, st) -> Array:
	if w.living_with_role("changeling") != null:
		return []  # a real Changeling: the tell exists, and a fake one would only confirm it
	var ScriptDef = load("res://sim/script_def.gd")
	var minions: Array = w.case_script.minions if w.case_script != null else ScriptDef.default_minions()
	if not ("changeling" in minions):
		return []  # off the script the tell is impossible, and would give the broken gift away
	var face: String = ""
	for id in goods_there:
		if id != demon_frame and id != n.id:
			face = id
			break
	if face == "":
		var mf: String = load("res://sim/evil_frames.gd").frame(w, "minion")
		if mf != demon_frame and _frameable(w, n, mf):
			face = mf
	if face == "":
		return []
	var tune = Tuning.Storyteller
	if not st.choose_chance(w, "nightwatch_phantom_changeling", tune.PHANTOM_CHANGELING_NEUTRAL_SHARE, true,
			{"for": n.id, "block": watch_block, "face": face, "truth": real}, false, false,
			tune.PHANTOM_CHANGELING_SHARE, 0.0):
		return []
	var out: Array = goods_there.duplicate()
	if not (face in out):
		out.append(face)
	out.append(face)
	return out


## Whether `id` can be shown as a frame to watcher `n`: someone living and good, not the watcher.
static func _frameable(w, n, id: String) -> bool:
	return id != "" and id != n.id and w.by_id.has(id) and w.by_id[id].alive and not w.by_id[id].is_evil()


## One sighting list per soul in `shown`: the good really there, and that soul. Never the truth.
static func _with_goods(goods_there: Array, shown: Array, real: Array) -> Array:
	var out: Array = []
	for id in shown:
		var opt: Array = goods_there.duplicate()
		if not (id in opt):
			opt.append(id)
		if not _same_souls(opt, real) and not (opt in out):
			out.append(opt)
	return out


## Whether two sighting lists name the same souls, in any order (Codex on #858: the hunter is
## listed before the good who passed, so order alone can't tell a list from the truth).
## Counted with repeats (C16): a face named twice isn't the same list as that face and another.
static func _same_souls(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false
	return a.all(func(x): return a.count(x) == b.count(x))


func generate_bluff_reading(w, n, plan: Dictionary, s: String, _mate, asked: Array) -> Dictionary:
	# About half the nights with a kill, the murder block, with the Demon frame seen there; else the frame's
	# home block (Michael, Dec 22; Evil.watches_the_kill). A block the player asked it to watch comes first.
	var ev = load("res://sim/evil.gd")
	var at_kill: bool = asked.is_empty() and ev.watches_the_kill(w, n, w.day)
	# Kept for every report, asked for or not drawn too: the day's planter leaves a home night's alone (review
	# of #1254). A scripted case keeps none, and is planted as before.
	if w.scripted.is_empty():
		if not plan.has("watch_split"):
			plan["watch_split"] = {}
		plan["watch_split"]["%s:%d" % [n.id, w.day]] = at_kill
	if at_kill:
		s = load("res://sim/evil_frames.gd").plant_target(w, false, n.id)
	var sg_valid: bool = s != "" and s != n.id and w.by_id.has(s)
	var block: String = asked[0] if not asked.is_empty() else (ev.strike_block(w, w.day) if at_kill else (w.by_id[s].home_block if sg_valid else n.home_block))
	var seen: Array = []
	# Teammates never reach this list: walker intel only ever names good people (own
	# sightings in Evil.gather_night_intel; a told sighting of a teammate becomes a threat in
	# Evil.intel_from_share). That's what "hiding teammates" in the log below means.
	# Checked in tools/test_nightwatch_bluff_teammates.gd.
	for k in n.intel:
		var it: Dictionary = n.intel[k]
		if it["kind"] == "walker" and it.get("night", -1) == w.day and it.get("block", "") == block and it["about"] != n.id and w.by_id[it["about"]].alive:
			if not (it["about"] in seen):
				seen.append(it["about"])
	var why: String = ""
	if ev.knows_dark(w, w.day):
		seen = []
		why = "said nobody stirred: with a Minion hanged today, nobody could be seen out"
	elif sg_valid and at_kill:
		if not (s in seen):
			seen.append(s)
		why = "watched the murder block, and saw evil's frame %s there" % s
	elif sg_valid and not (s in seen) and w.day >= 1 and w.by_id[s].home_block == block:
		seen.append(s)
		why = "watched the block of evil's scapegoat, and added a false sighting of %s to the true ones" % s
	else:
		why = "told of the walkers they knew of on that street, leaving out their fellow evil"
	plan["fake_watch"][str(w.day)] = block
	var entry: Dictionary = {
		"data": {"block": block, "seen": seen},
		"text": "I watched %s: %s" % [content().block_name(block),
			("I saw " + w._names(seen) + " out") if not seen.is_empty() else "I saw nobody"],
	}
	return {"entry": entry, "why": why}


func fake_medium_reading(w, _n, dd, s: String, sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	if load("res://sim/evil.gd").knows_dark(w, int(e.get("day", -1))):
		return {}   # nobody could be seen out that night (the stand-in review of #1409)
	e["data"] = {"block": dd.home_block, "seen": [s]}
	e["text"] = "I watched %s: I saw %s out" % [content().block_name(dd.home_block), sg.name]
	return {"entry": e, "why": "made up a reading from the late Night Watch %s that saw %s, evil's scapegoat, on their last watch" % [dd.id, s], "frames": true}


func bluff_reading_at(w, n, block: String) -> Dictionary:
	return generate_bluff_reading(w, n, w.evil_plan, "", null, [block])


## An evil member's made-up Night Watch report for night `nd`, or `{}`.
func fake_watch_entry(n, nd: int) -> Dictionary:
	for e in n.info_log:
		if e.get("fake", false) and e.get("role", "") == "nightwatch" and e.get("day", -1) == nd:
			return e
	return {}


func check_public_sighting_pregate(_w, n, b: Dictionary, mind) -> int:
	for e in n.info_log:
		if e.get("role", "") == "nightwatch" and e.get("day", -1) == b.day and not mind.reading_disclosed(n, e):
			return -1
	if n.is_evil():
		var story: Dictionary = fake_watch_entry(n, b.day)
		return 1 if (not story.is_empty() and b.block == story.data.block and b.who in story.data.get("seen", [])) else -1
	return 0


func uses_night_duty_alibi(w, n, nd: int, was_out: bool) -> bool:
	if n.is_evil():
		return w.evil_plan["fake_watch"].has(str(nd))
	return was_out and n.role == "nightwatch" and n.claimed_role == "nightwatch"


func night_duty_alibi(w, n, nd: int, was_out: bool, block: String, mind, block_name_fn: Callable) -> Dictionary:
	if not uses_night_duty_alibi(w, n, nd, was_out):
		return {}
	var watch_b: String = block
	if n.is_evil():
		# Its own report first: two evil Night Watches may have watched different blocks, and `fake_watch`
		# keeps one a night (review of #1254).
		watch_b = str(fake_watch_entry(n, nd).get("data", {}).get("block", w.evil_plan["fake_watch"][str(nd)]))
		var where: String = n.history.get(w.time_key(nd, 3), "home:" + n.home_block)
		w.dlog.think(n.id, "lie", "Claimed to have kept watch on %s, though they were %s." % [content().block_name(watch_b), ("out on " + content().block_name(where.split(":")[1])) if where.begins_with("night:") else "at home"], {"lie": true})
	return {
		"handled": true,
		"line": mind.say_voiced(n, "duty_nightwatch", "Keeping watch over %s, as is my duty." % block_name_fn.call(watch_b), {"block": block_name_fn.call(watch_b)}),
		"fact": {
			"kind": "sighting",
			"subject": [n.id],
			"block": watch_b,
			"day": nd,
			"phase": 3,
			"source": n.id,
			"watch_claim": true,
			"text": "%s says they kept watch on %s on night %d." % [n.name, block_name_fn.call(watch_b), nd],
		},
		"vantage": watch_b,
		"how": "street",
	}


func night_result_in_sightings() -> bool:
	return true


func withholds_night_sightings(n, nd: int, mind) -> String:
	for e in n.info_log:
		if e.get("role", "") == "nightwatch" and e.get("day", -1) == nd and not mind.reading_disclosed(n, e):
			return "Where I kept watch is one thing. Who I saw there, I'm not ready to share."
	return ""


func override_night_sightings(w, n, nd: int, _reported: Array = []) -> Dictionary:
	if not n.is_evil():
		return {}
	var watch_story: Dictionary = fake_watch_entry(n, nd)
	if watch_story.is_empty():
		return {}
	var reported: Array = []
	for x in watch_story["data"].get("seen", []):
		if x != n.id and w.by_id.has(x):
			reported.append({"kind": "saw", "who": x, "loc": "", "block": watch_story["data"]["block"], "day": nd, "phase": 3, "how": "street", "detail": "street"})
	w.dlog.think(n.id, "lie", "Told sightings %s to match its made-up watch%s." % [content().spoken_when(nd, -1), "" if reported.is_empty() else " (%s)" % w._names(reported.map(func(r): return r["who"]))])
	return {"handled": true, "reported": reported}


func pressed_night_line(_w, _n, fact: Dictionary, _night: int, when: String, alternate: bool, block_name_fn: Callable) -> String:
	return ("I was keeping watch on %s %s; my account stands." if alternate else "My watch took me through %s %s. That's where I was.") % [block_name_fn.call(fact.block), when]


func pressed_night_slots(_w, _n, fact: Dictionary, _night: int, when: String, block_name_fn: Callable) -> Dictionary:
	return {"block": block_name_fn.call(fact.get("block", "")), "when": when}


## After a face seen twice, the watcher draws the conclusion, only with the Changeling on the
## script (Michael, Dec 12: Herald's tag (A)). Text only; the reading's data is unchanged:
## "One of those wasn't really Isolde. A Changeling, I'd wager." for one name doubled, and
## "Not all of those were who they seemed. A Changeling, I'd wager." for two or more.
static func _changeling_tag(w, seen: Array) -> String:
	if w.case_script == null or not ("changeling" in w.case_script.minions):
		return ""
	var twice: Array = []
	for id in seen:
		if seen.count(id) > 1 and not (id in twice):
			twice.append(id)
	if twice.is_empty():
		return ""
	if twice.size() == 1:
		return ". One of those wasn't really %s. A Changeling, I'd wager." % w._names(twice)
	return ". Not all of those were who they seemed. A Changeling, I'd wager."


## The names a watch tells and "out", a face seen twice said with "twice" after the list:
## "Isolde out twice", "Jory and Isolde out, Isolde twice", "Jory and Isolde out, both twice".
## It says only what was seen, not "two places at once" (Herald's draft for Michael, Dec 12;
## Beadle caught "Isolde and Isolde" on #957).
static func _seen_names(w, seen: Array) -> String:
	var order: Array = []
	for id in seen:
		if not (id in order):
			order.append(id)
	var listed: String = w._names(order) + " out"
	var twice: Array = order.filter(func(id): return seen.count(id) > 1)
	if twice.is_empty():
		return listed
	if order.size() == 1:
		return listed + " twice"
	if twice.size() == order.size():
		return listed + (", both twice" if order.size() == 2 else ", all twice")
	return listed + ", " + w._names(twice) + " twice"
