## A scripted case (the tutorial; docs/design/tutorial.md and tutorial_beats.md, Michael Nov 29):
## every deal, reading, poison, walk, kill and lie it names is fixed instead of rolled. NPC dialogue
## still goes through the normal voices. `w.scripted` holds it; empty (every ordinary case), and
## nothing here changes a thing.
##
## Keys, all optional:
##   cast:        [npc id, ...]                 who is in the town, in this order
##   homes:       {npc id: block}
##   haunts:      {npc id: [loc, ...]}          guaranteed haunts for that NPC (padded to 2)
##   roles:       {npc id: role}                the whole deal (one Demon, its Minions, the town)
##   bluff_list:  [role, ...]                   the roles evil may bluff (w.bluffs)
##   bluffs:      {evil npc id: role}           who bluffs what (evil_plan.bluffs)
##   scapegoat:   npc id
##   no_burdens:  true                          no burden is dealt
##   red_herring: {seer id: npc id}
##   kills:       {night: npc id}               the Demon's kill each night
##   poison:      {night: npc id}               the Poisoner's target each night
##   watch:       {night: block}                the Night Watch's block each night
##   guard:       {night: npc id | "none"}      the Warden's guard each night ("none": stays home)
##   readings:    {"<id>:<night>": {data, text, true}}   a good gift's reading that night
##   fakes:       {"<id>:<day>": {data, text, why}}      evil's made-up reading (night pass of
##                that night, or the day pass for a day gift)
##   nominations: {day: [{by, nominee, after_player?}, ...]}   on that day NPCs nominate only
##                these, in order (after_player: once the player has nominated)
##   player_first: ["<day>", ...]               on that day NPCs nominate as usual, but only once
##                the player has nominated someone; if the player never does, nobody does.
##                Days are strings, so they survive the log's JSON (a replay reads 3 back as 3.0)
##   votes:       {day: {nominee: {want: "block"|"tie"|"fail", voters: [npc id, ...]}}}  just
##                enough of the voters, in order, vote yes for that outcome, whatever the player
##                votes; the rest vote no. "*" covers any other nominee that day
##   claims:      {day: [npc id, ...]}          public claims at that day's meeting; with this key
##                set, nobody claims in public on a day that doesn't list them
##   lies_home:   [npc id, ...]                 evil NPCs who, asked about a night they were out,
##                always say they were home rather than refuse
##   hold_readings: {npc id: day}               shares no reading (privately or in public) before
##                that day; it may still say what its gift is
##   places:      {"<day>:<phase>": {npc id: place}}  where that NPC is that phase (off work)
##   busy:        {"<day>:<phase>": [[a, b], ...]}  a and b are deep in talk that phase
##   approaches:  {"<day>:<phase>": {npc, agenda}}  that NPC waves the player down then; with this key
##                set, no other NPC approaches the player
##   tavern_claims: {day: [npc id, ...]}        that evening's tavern talk names their claim
##   tavern_haunts: {day: [{id, loc}, ...]}     that evening's tavern talk names their haunt
##   meeting_sightings: {day: {npc id: {who, block, night, how}}}  an evil NPC tells the town a
##                made-up sighting at that day's meeting
##   town_hall:   [[role, role], ...]           each Town Hall consultation's pair, in order and
##                as shown; one is in play, the other on the script but not
## Night and day numbers are the world's `day` when they happen (night 0 is setup).

const C = preload("res://sim/content.gd")


static func on(w) -> bool:
	return w != null and not w.scripted.is_empty()


static func _val(w, key: String, default = null):
	return w.scripted.get(key, default) if on(w) else default


## The cast entries for the town, in the script's order, or [] to draw as usual.
static func cast(w) -> Array:
	var ids: Array = _val(w, "cast", [])
	if ids.is_empty():
		return []
	var by: Dictionary = {}
	for c in C.CAST:
		by[c["id"]] = c
	return ids.filter(func(i): return by.has(i)).map(func(i): return by[i])


static func apply_homes(w) -> void:
	var homes: Dictionary = _val(w, "homes", {})
	for id in homes:
		if w.by_id.has(id):
			w.by_id[id].home_block = str(homes[id])


static func apply_haunts(w) -> void:
	var haunts: Dictionary = _val(w, "haunts", {})
	for id in haunts:
		if not w.by_id.has(id):
			continue
		var n = w.by_id[id]
		var out: Array = []
		for loc in haunts[id]:
			var l: String = str(loc)
			if l != "" and l != n.work and not (l in out):
				out.append(l)
		for loc in n.haunts:
			if out.size() >= 2:
				break
			if loc != n.work and not (loc in out):
				out.append(loc)
		n.haunts = out


## The deal: roles, alignments, the evil team's ids and the bluff list. True if it applied.
static func apply_roles(w) -> bool:
	var roles: Dictionary = _val(w, "roles", {})
	if roles.is_empty():
		return false
	w.minion_ids = []
	for n in w.npcs:
		var r: String = str(roles.get(n.id, n.role))
		n.role = r
		var align: String = str(C.ROLES.get(r, {}).get("align", "good"))
		n.alignment = "evil" if align == "evil" else "good"
		if C.is_demon(r):
			w.demon_id = n.id
			w.first_demon_id = n.id
		elif n.alignment == "evil":
			w.minion_ids.append(n.id)
	w.minion_id = w.minion_ids[0] if not w.minion_ids.is_empty() else ""
	w.initial_good_roles = w.npcs.filter(func(n): return n.alignment != "evil").map(func(n): return n.role)
	w.initial_minion_ids = w.minion_ids.duplicate()
	w.initial_evil_ids = ([w.demon_id] + w.minion_ids).duplicate()
	var bl: Array = _val(w, "bluff_list", [])
	if not bl.is_empty():
		w.bluffs = bl.duplicate()
	return true


## The Town Hall's scripted pair for the next consultation, as shown ([first, second], one of them
## in play), or [] to draw as usual. `index` counts consultations already made.
static func town_hall_pair(w, index: int) -> Array:
	var pairs: Array = _val(w, "town_hall", [])
	return pairs[index].duplicate() if index < pairs.size() else []


static func no_burdens(w) -> bool:
	return bool(_val(w, "no_burdens", false))


## After the evil plan is made: who bluffs what, the scapegoat, and the Seer's red herring.
static func apply_plan(w) -> void:
	if not on(w):
		return
	var bluffs: Dictionary = _val(w, "bluffs", {})
	for id in bluffs:
		w.evil_plan["bluffs"][id] = str(bluffs[id])
	var sg: String = str(_val(w, "scapegoat", ""))
	if sg != "":
		w.evil_plan["scapegoat"] = sg
		# Two frames: a script that fixes the Demon frame too keeps both; one that fixes only the
		# scapegoat keeps one frame, as before (docs/design/two_frames.md, section 10).
		var df: String = str(_val(w, "demon_frame", ""))
		if df != "" and df != sg:
			w.evil_plan["demon_frame"] = df
		else:
			w.evil_plan["demon_frame"] = ""
			w.evil_plan["one_frame"] = true
	var rh: Dictionary = _val(w, "red_herring", {})
	for id in rh:
		if w.by_id.has(id):
			w.by_id[id].red_herring = str(rh[id])


## Tonight's fixed choice for a night key ("kills", "poison", "watch", "guard"), or "" to choose as usual.
static func night_choice(w, key: String) -> String:
	var m: Dictionary = _val(w, key, {})
	return str(m.get(str(w.day), m.get(w.day, "")))


## A fixed reading for n tonight, laid over the generated one ({} = keep it).
static func reading(w, n) -> Dictionary:
	var m: Dictionary = _val(w, "readings", {})
	return m.get("%s:%d" % [n.id, w.day], {})


## A fixed made-up reading for evil n this pass ({} = make one up as usual).
static func fake(w, n) -> Dictionary:
	var m: Dictionary = _val(w, "fakes", {})
	return m.get("%s:%d" % [n.id, w.day], {})


## Lay a scripted entry over a generated one: its data, and (for a good gift) truth. The text is
## the gift's own wording for that data, unless the script gives one.
static func overlay(w, role: String, entry: Dictionary, s: Dictionary) -> Dictionary:
	var out: Dictionary = entry.duplicate(true)
	if s.has("data"):
		out["data"] = s["data"].duplicate(true)
	var text: String = str(s.get("text", ""))
	if text == "" and s.has("data"):
		text = render(w, role, out["data"])
	if text != "":
		out["text"] = text
	if s.has("true"):
		out["true"] = bool(s["true"])
	out["scripted"] = true
	return out


## A reading's spoken text, as the gift itself words it, for the shapes the tutorial uses.
static func render(w, role: String, d: Dictionary) -> String:
	if d.has("nominator") and d.has("nominee"):
		return C.role_def("magistrate")._spoken_text(w, str(d["nominator"]), str(d["nominee"]), bool(d.get("same", false)))
	if d.has("pair") and d.has("role"):
		return "I learned that one of %s is the %s" % [w._names(d["pair"]), C.role_name(str(d["role"]))]
	if d.has("pair") and d.has("yes"):
		return "I looked at %s: %s" % [w._names(d["pair"]), "one of them reads as the Demon" if bool(d["yes"]) else "neither is the Demon"]
	return ""


## The scripted nomination due next today: {} for none yet (or none left); null when today isn't
## scripted, so NPCs nominate as usual.
static func next_nomination(w):
	if str(w.day) in _val(w, "player_first", []) and not ("player" in w.meeting["nominators"]):
		return {}
	var m: Dictionary = _val(w, "nominations", {})
	if not m.has(str(w.day)):
		return null
	for e in m[str(w.day)]:
		var by: String = str(e.get("by", ""))
		var nominee: String = str(e.get("nominee", ""))
		if not w.by_id.has(by) or not w.by_id.has(nominee) or not w.by_id[by].alive or not w.by_id[nominee].alive:
			continue
		if by in w.meeting["nominators"] or nominee in w.meeting["nominated"]:
			continue
		if bool(e.get("after_player", false)) and not ("player" in w.meeting["nominators"]):
			return {}
		return {"by": by, "nominee": nominee}
	return {}


## Who votes yes on a scripted nomination, given the player's vote; null when it isn't scripted.
## `voters` are taken in order until the count gives the wanted outcome against the block.
static func scripted_yes(w, nominee: String, player_yes: bool):
	var day_votes: Dictionary = _val(w, "votes", {}).get(str(w.day), {})
	if not day_votes.has(nominee) and not day_votes.has("*"):
		return null
	var plan: Dictionary = day_votes.get(nominee, day_votes.get("*", {}))
	var thr: int = w.vote_threshold()
	var block_count: int = int(w.meeting.get("block_count", 0))
	var p: int = 1 if player_yes else 0
	var target: int = 0
	match str(plan.get("want", "fail")):
		"block":
			target = maxi(thr, block_count + 1)
		"tie":
			target = maxi(thr, block_count)
		_:
			target = mini(thr - 1, block_count) if block_count > 0 else thr - 1
	var pool: Array = plan.get("voters", []).filter(func(id): return w.by_id.has(id) and w.by_id[id].alive)
	var k: int = clampi(target - p, 0, pool.size())
	return pool.slice(0, k)


## Whether n claims in public at today's meeting: true or false when the script says, null when it
## leaves it to n.
static func claims_today(w, n):
	if not w.scripted.has("claims"):
		return null
	return n.id in _val(w, "claims", {}).get(str(w.day), [])


## Whether evil n, asked about a night it was out, always says it was home (never stonewalls).
static func lies_home(w, n) -> bool:
	return n.id in _val(w, "lies_home", [])


## Whether n keeps its readings to itself today.
static func holds_readings(w, n) -> bool:
	var m: Dictionary = _val(w, "hold_readings", {})
	return m.has(n.id) and int(w.day) < int(m[n.id])


## This phase's scripted whereabouts: each NPC listed is at that place, off work and free to talk
## (a chance conversation that drew it elsewhere is called off).
static func apply_places(w) -> void:
	var m: Dictionary = _val(w, "places", {}).get("%d:%d" % [w.day, w.phase], {})
	for id in m:
		var n = w.by_id.get(str(id))
		if n == null or not n.alive:
			continue
		if n.busy_with != "" and w.by_id.has(n.busy_with):
			w.by_id[n.busy_with].busy_with = ""
		n.busy_with = ""
		n.working = false
		n.loc = str(m[id])


## This phase's scripted conversations: pairs them, freeing anyone either was talking with.
static func apply_busy(w) -> void:
	var m: Dictionary = _val(w, "busy", {})
	for pr in m.get("%d:%d" % [w.day, w.phase], []):
		var a = w.by_id.get(str(pr[0]))
		var b = w.by_id.get(str(pr[1]))
		if a == null or b == null or not a.alive or not b.alive or a.busy_with == b.id:
			continue
		for x in [a, b]:
			if x.busy_with != "" and w.by_id.has(x.busy_with):
				w.by_id[x.busy_with].busy_with = ""
			x.busy_with = ""
		a.working = false
		w._make_pair(a, b, "pre")


## A scripted approach this phase ({npc, agenda}), once; {} for none.
static func approach(w) -> Dictionary:
	var m: Dictionary = _val(w, "approaches", {})
	var key: String = "%d:%d" % [w.day, w.phase]
	if not m.has(key) or w.scripted.get("_approached", {}).has(key):
		return {}
	var e: Dictionary = m[key]
	var n = w.by_id.get(str(e.get("npc", "")))
	if n == null or not n.alive:
		return {}
	var done: Dictionary = w.scripted.get("_approached", {})
	done[key] = true
	w.scripted["_approached"] = done
	return {"npc": n, "agenda": str(e.get("agenda", "news"))}


## Tonight's tavern rumours of who claims what: [{id, role}].
static func tavern_claims(w) -> Array:
	var out: Array = []
	for id in _val(w, "tavern_claims", {}).get(str(w.day), []):
		var n = w.by_id.get(str(id))
		if n != null:
			out.append({"id": n.id, "role": w.evil_plan["bluffs"].get(n.id, n.role) if n.is_evil() else n.role})
	return out


## Tonight's tavern rumours of haunts: [{id, loc}].
static func tavern_haunts(w) -> Array:
	var out: Array = []
	for entry in _val(w, "tavern_haunts", {}).get(str(w.day), []):
		var id: String = str(entry.get("id", ""))
		var loc: String = str(entry.get("loc", ""))
		if w.by_id.has(id) and C.LOCATIONS.has(loc):
			out.append({"id": id, "loc": loc})
	return out


## A made-up sighting n tells the town at today's meeting, as a sighting belief, or {}.
static func meeting_sighting(w, n) -> Dictionary:
	var s: Dictionary = _val(w, "meeting_sightings", {}).get(str(w.day), {}).get(n.id, {})
	if s.is_empty() or not n.is_evil():
		return {}
	return {"kind": "saw", "who": str(s.get("who", "")), "loc": "", "block": str(s.get("block", n.home_block)),
		"day": int(s.get("night", w.day - 1)), "phase": C.NIGHT, "how": str(s.get("how", "window")), "detail": "street"}
