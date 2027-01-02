## Medium role definition and simulation hooks.
##
## Shape: ROLE_AT_SITE (hearth_relay mode: each night after the first Demon kill, visits
## a Demon victim's hearth of the Storyteller's choosing, learning one unshared piece of
## knowledge they held).
extends "res://sim/role_def.gd"

const BURDENS_TOLD: Array = ["marked", "ill_omened", "unrequited"]   # those their holder knows of

static var _gifts_script
static var _evil_script


static func _gifts():
	if _gifts_script == null:
		_gifts_script = load("res://sim/gifts.gd")
	return _gifts_script


static func _evil():
	if _evil_script == null:
		_evil_script = load("res://sim/evil.gd")
	return _evil_script


func _init() -> void:
	id = "medium"
	display_name = "Medium"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "night_walker", "role_id"]
	night_walk = true
	desc = "Each night after the first Demon kill, visits a Demon victim's hearth. Learns something they knew but never shared, if anything new remains."
	shape = "ROLE_AT_SITE"
	site_mode = "hearth_relay"


func implicated(d: Dictionary) -> Array:
	var it: Dictionary = d.get("item", {})
	match it.get("type", ""):
		"reading":
			return _gifts().implicated(it["entry"])
		"sighting":
			return [it["who"]]
		"suspicion":
			return [] # Opinions remain opinions when relayed by a gift (Q4).
	return []


func clears(d: Dictionary) -> Array:
	var it: Dictionary = d.get("item", {})
	if it.get("type", "") == "reading":
		return _gifts().clears(it["entry"])
	return []


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	var it: Dictionary = d.get("item", {})
	var dead: String = "Late " + str(nm.call(d.get("dead", "")))
	match it.get("type", ""):
		"reading":
			return "%s (%s, %s): %s" % [dead, content().role_name(str(it["entry"]["role"])), ("day %d" % int(it["entry"].day)) if it["entry"].has("phase") else content().night_name(int(it["entry"].get("day", 0))), _gifts().short_text(it["entry"]["role"], it["entry"]["data"], dead, nm)]
		"sighting":
			return "%s saw %s out" % [dead, nm.call(it.get("who", ""))]
		"suspicion":
			return "%s suspected %s" % [dead, nm.call(it.get("about", ""))]
		"home":
			return "%s: home, night %d" % [dead, it.get("night", 0)]
		"guard":
			return "%s guarded %s, night %d" % [dead, nm.call(it.get("who", "")), it.get("night", 0)]
		"gift":   # these and the spoken lines below are Michael's (Dec 31)
			return "%s was the %s" % [dead, content().role_name(str(it.get("role", "")))]
		"burden":
			if str(it.get("secret", "")) == "unrequited":
				return "%s loved %s (Unrequited)" % [dead, nm.call(it.get("beloved", ""))]
			return "%s was %s" % [dead, content().SECRET_MODS[str(it.secret)].name]
	return "%s: nothing to tell" % dead


## Public hearth eligibility: Demon victims only. The Storyteller picks a real Medium's, by what's left to learn there (Michael, Dec 29:
## docs/roles/medium.md); with nothing left anywhere, or for evil's bluff, the latest unvisited, then the latest.
func pick_targets(w, m, _mind, before_day: int = -1):
	var dead: Array = w.npcs.filter(func(x): return not x.alive and x.death_cause == "demon" and (before_day < 0 or x.death_day < before_day))
	if dead.is_empty():
		return ""
	dead.sort_custom(func(a, b): return a.death_day > b.death_day)
	var unvisited: Array = dead.filter(func(x): return x.id not in m.medium_visited)
	var chosen = unvisited[0] if not unvisited.is_empty() else dead[0]
	if _storyteller_picks(w) and m.role == "medium" and not m.is_evil():
		var best: float = 0.0
		for x in unvisited + dead.filter(func(d): return not d in unvisited):   # an even choice goes as before
			var worth: float = _known(w, x).map(func(it): return _worth(w, it)).max() if not _known(w, x).is_empty() else 0.0
			if worth > best:
				best = worth
				chosen = x
	if chosen.id not in m.medium_visited:
		m.medium_visited.append(chosen.id)
	w.dlog.think(m.id, "medium_pick", "Medium visits %s's home." % chosen.id)
	return chosen.id


## What the Medium hears from the dead: something they knew and never said in public.
func medium_item(w, m, dead, broken: bool, mind) -> Dictionary:
	var C = content()
	if broken:
		# A good person the dead could have seen, where they really were that night, who was home and would say so: false, but possible (Michael,
		# Dec 27; playtest 54667; Quill on #1550). They look like a liar, so one the town already suspects comes first, whichever night that takes
		# (Michael, Dec 29). Their last night but one first, then the night they died, then earlier ones.
		var Evil = _evil()
		var others: Array = w.living().filter(func(x): return x != m)
		var last: int = maxi(0, dead.death_day - 1)
		var nights: Array = [last, int(dead.death_day)] + range(last - 1, -1, -1)
		var rank: Array = w.storyteller.town_rank(w) if w.storyteller != null else []
		var says_home: Callable = func(x): return not x.is_evil() and not w.proven_good(x.id) and not (x.claim_public and bool(C.ROLES.get(str(x.claimed_role), {}).get("night_walk", false)))
		for fits in [func(x): return says_home.call(x) and w.storyteller != null and w.storyteller.is_suspected(rank, x.id), says_home, func(_x): return true]:
			for nt in nights:
				var street: String = Evil.dead_street(w, dead, nt, true)
				var indoors: Array = others.filter(func(x): return fits.call(x) and not Evil.really_out(w, x, nt))
				if street != "" and not indoors.is_empty():
					return {"type": "sighting", "who": w.pick(indoors).id, "block": street, "night": nt, "lie": true}
		# They could have seen nobody: a distrust they never had.
		var trusted: Array = others.duplicate()
		trusted.sort_custom(func(a, b): return mind.susp(dead, a.id) < mind.susp(dead, b.id) if mind.susp(dead, a.id) != mind.susp(dead, b.id) else a.id < b.id)
		if mind.susp(dead, trusted[0].id) <= Tuning.Roles.MEDIUM.dead_suspicion_min:
			return {"type": "suspicion", "about": trusted[0].id, "lie": true}
		return {"type": "nothing", "lie": false}   # they distrusted everyone living, so any name would be true (Codex on #1550)
	var left: Array = _known(w, dead)
	var item: Dictionary = {"type": "nothing", "lie": false}   # no untold knowledge remains
	if not left.is_empty():
		item = left[0]
		if _storyteller_picks(w):
			var best: float = left.map(func(it): return _worth(w, it)).max()
			item = w.storyteller.choose(w, "medium_item", left.filter(func(it): return _worth(w, it) == best), Callable(), {"for": m.id, "dead": dead.id})
	if item.type == "reading":
		dead.info_log[item.index]["shared"] = true
	elif item.has("mark"):
		dead.told_to[item.mark] = true
	item = item.duplicate()
	item.erase("mark")
	item.erase("index")
	return item


static func _storyteller_picks(w) -> bool:
	return w.storyteller != null and w.storyteller.is_active()


## What the dead knew and never told the town, in the old fixed order: readings, night sightings, doors they guarded, whom they distrusted, their gift
## and Burden, and last that they were home. A good person's harmless made-up reading (SafetyLie.is_made_up) isn't something they knew. "mark" keeps
## one from being heard twice, and "index" is the reading's place in their log. Nothing is marked here. Nor is a reading the town heard after their death,
## from someone they'd told (playtest 11604: Isobel told Greta's on day 2, and Agnes heard the same one on night 3 as "what they never told us").
static func _known(w, dead) -> Array:
	var C = content()
	var mind = load("res://sim/mind.gd")
	var out: Array = []
	for i in dead.info_log.size():
		var e: Dictionary = dead.info_log[i]
		if not e.get("shared", false) and not e.get("disowned", false) and not _passed_on(w, dead, e) and not load("res://sim/safety_lie.gd").is_made_up(e) and C.ROLES.get(e.get("role", ""), {}).get("kind", "") == "info":
			var told: Dictionary = e.duplicate(true)
			told["shared"] = true
			out.append({"type": "reading", "entry": told, "lie": e.get("fake", false), "index": i})
	for b in dead.beliefs:
		if b["kind"] != "saw" or b["phase"] != C.NIGHT or not w.by_id.has(b["who"]) or dead.told_to.has("medium|" + b["who"]) or (dead.is_evil() and w.by_id[b["who"]].is_evil()) \
				or dead.told_to.has(load("res://sim/mind_meeting.gd")._town_sighting_key(dead, b)):   # never one they told the town (Michael, Dec 29)
			continue
		out.append({"type": "sighting", "who": b["who"], "block": b["block"], "night": b["day"], "mark": "medium|" + b["who"]})
	# A Warden's doors: whom they guarded, night by night (never said aloud).
	for k in dead.warden_log:
		if not dead.told_to.has("medium|guard:" + str(k)) and w.by_id.has(dead.warden_log[k]):
			out.append({"type": "guard", "who": dead.warden_log[k], "night": int(k), "lie": dead.is_evil(), "mark": "medium|guard:" + str(k)})
	if dead.is_evil():
		var sg: String = load("res://sim/evil_frames.gd").push_target(w)
		if sg != "" and w.by_id[sg].alive and not dead.told_to.has("medium|cover"):
			out.append({"type": "suspicion", "about": sg, "lie": true, "mark": "medium|cover"})
		return out
	var best: String = ""
	var bs: float = Tuning.Roles.MEDIUM.dead_suspicion_min
	for k in dead.suspicion:
		if w.by_id[k].alive and mind.susp(dead, k) > bs:
			bs = mind.susp(dead, k)
			best = k
	if best != "" and not dead.told_to.has("medium|susp:" + best):
		out.append({"type": "suspicion", "about": best, "mark": "medium|susp:" + best})
	# Their gift, and a Burden they knew they held, when the town never heard of it (Michael, Dec 29 and 30; docs/roles/medium.md, Part 3, row 5). A reading of
	# theirs that's been told, or a door they guarded, has named the gift already. Someone Delusional never knew it.
	if not dead.told_to.has("medium|gift") and not _gift_told(w, dead):
		out.append({"type": "gift", "role": dead.role, "lie": false, "mark": "medium|gift"})
	if not dead.told_to.has("medium|burden") and str(dead.secret_mod) in BURDENS_TOLD and dead.burden_self_known and not dead.secret_public:
		var burden: Dictionary = {"type": "burden", "secret": str(dead.secret_mod), "lie": false, "mark": "medium|burden"}
		if burden.secret == "unrequited":
			burden["beloved"] = str(dead.beloved)
		if burden.secret != "unrequited" or w.by_id.has(str(dead.beloved)):
			out.append(burden)
	# Home on their last night, when it's true, once: only evil's bluff said so before, which gave it away (Michael, Dec 29).
	var last: int = maxi(0, dead.death_day - 1)
	if not dead.told_to.has("medium|home") and not _evil().really_out(w, dead, last):
		out.append({"type": "home", "night": last, "block": dead.home_block, "lie": false, "mark": "medium|home"})
	return out


## Whether somebody has told the town this reading of `dead`'s since they died (MindMeeting._late_relay). One who told it otherwise, as evil may make one
## up, leaves the real one still unheard, so it's matched on what it says too.
static func _passed_on(w, dead, e: Dictionary) -> bool:
	return w.relayed_readings.any(func(r): return str(r.src) == dead.id and _gifts().night_key(r.entry) == _gifts().night_key(e) \
		and JSON.stringify(r.entry.get("data", {}), "", true) == JSON.stringify(e.get("data", {}), "", true))


## Whether the town has heard what `dead`'s gift was: they claimed it, or something it showed them has been told.
static func _gift_told(w, dead) -> bool:
	return (dead.claim_public and str(dead.claimed_role) == str(dead.role)) or w.public_claims.any(func(c): return str(c.who) == dead.id and str(c.role) == str(dead.role)) \
		or dead.info_log.any(func(e): return e.get("shared", false) and str(e.get("role", "")) == str(dead.role)) \
		or w.relayed_readings.any(func(r): return str(r.src) == dead.id and str(r.entry.get("role", "")) == str(dead.role)) or dead.told_to.keys().any(func(k): return str(k).begins_with("medium|guard:"))


## How much the Storyteller wants a Medium to learn `item`, best highest (Michael, Dec 29): the most useful thing left for the town to act on now. Leaning
## evil, something true that misleads, which a dead person honestly believed. An order, not a measure: only which is higher counts.
static func _worth(w, item: Dictionary) -> float:
	if item.type == "home":
		return 0.5   # whatever the lean, only when nothing better is left; still worth a visit (Codex on #1682)
	if item.type in ["gift", "burden"]:
		# After anything they saw or read, and before that they were home (Vicar's order). A gift someone evil is claiming catches them; leaning evil, it comes after the other.
		var claimed: bool = item.type == "gift" and w.living().any(func(m): return m.is_evil() and m.claim_public and str(m.claimed_role) == str(item.role))
		return 0.7 if not claimed else (0.6 if w.storyteller.lean == w.storyteller.EVIL else 0.8)
	var rank: Array = w.storyteller.town_rank(w)
	var points: Array = []   # the living it speaks against
	var frees: Array = []   # and for
	match item.type:
		"reading":
			points = _gifts().implicated(item.entry)
			frees = _gifts().clears(item.entry)
		"sighting":
			points = [item.who]
		"suspicion":
			points = [item.about]
	points = points.filter(func(id): return w.by_id.has(id) and w.by_id[id].alive)
	frees = frees.filter(func(id): return w.by_id.has(id) and w.by_id[id].alive)
	var catches: bool = points.any(func(id): return w.by_id[id].is_evil())
	var weight: float = {"reading": 3.0, "sighting": 2.0, "suspicion": 1.0}.get(item.type, 0.0)
	if w.storyteller.lean == w.storyteller.EVIL:
		if not points.is_empty() and not catches:
			return 10.0 + weight   # it speaks against good people alone
		if frees.any(func(id): return w.by_id[id].is_evil()):
			return 10.0
		return 1.0 + (3.0 - weight if catches else 3.0)   # else the least it can give away
	if item.get("lie", false):
		return 1.0
	if catches:
		return 10.0 + weight
	if frees.any(func(id): return not w.by_id[id].is_evil() and w.storyteller.is_suspected(rank, id)):
		return 9.0   # it clears someone good the town suspects
	if item.type == "reading" and points.is_empty():
		return 5.0
	if item.type == "sighting" and load("res://sim/roles/nightwatch.gd").framed(w, item.who) and w.by_id[item.who].claim_public and bool(content().ROLES.get(w.by_id[item.who].claimed_role, {}).get("night_walk", false)):
		return 4.0   # it bears out someone evil is framing
	return 3.0 if item.type == "guard" else 2.0   # the rest speaks only against someone good


## A broken Medium's message under an active Storyteller (batch 4; Michael, Dec 7): plausible is
## what the dead would say were they an evil bluffer, by an evil Medium bluff's own rules
## (Evil._fake_medium_item, about evil's Demon frame, or the town's most suspected good soul when
## evil has none), when that is a falsehood; arbitrary is a random soul's sighting, as before.
## {} for the arbitrary one.
## Evil's own tally of its Medium frames is left as it was: this frame isn't evil's doing.
func _broken_item(w, n, dead, st) -> Dictionary:
	var pick = st.choose_mistaken(w, "medium_broken", ["bluffer"], ["arbitrary"], {"for": n.id, "dead": dead.id})
	if str(pick) != "bluffer":
		return {}
	# Its frame is a sighting near the victim's hearth on their last night, on the murder block, so
	# evil's Demon frame (two frames, section 3; the scapegoat until step 1). Evil._fake_medium_item
	# routes each kind of message to its own frame once two frames are built.
	# The Storyteller's rule: not braked (Michael, Dec 11, settling question C; Codex on #974).
	var sg: String = load("res://sim/evil_frames.gd").frame_for(w, "murder_block_sighting", true)
	if sg == "" or not w.by_id.has(sg) or not w.by_id[sg].alive or w.by_id[sg].is_evil():
		sg = ""
		for id in st.town_rank(w):
			if id != n.id and not w.by_id[id].is_evil():
				sg = id
				break
	if sg == "":
		return {}
	var frames = w.evil_plan.get("medium_frames", 0)
	var fk: Dictionary = _evil()._fake_medium_item(w, n, dead, sg, true)
	w.evil_plan["medium_frames"] = frames
	# Only a falsehood: the bluff's rules also offer true messages (nothing new to tell, the dead's
	# open distrust, a night at home), which a broken gift must never give (Codex on #858). Those
	# fall back to the arbitrary message.
	if fk.is_empty() or not bool(fk["item"].get("lie", false)):
		return {}
	var item: Dictionary = fk["item"].duplicate(true)
	# Nor a made-up reading that happens to be true: the bluff aims at whom it frames, not at being wrong (Codex on #1550).
	if item.get("type", "") == "reading" and load("res://sim/fake_truth.gd").judge(w, str(item.entry.role), item.entry.data, dead.id, int(item.entry.day)).get("truth", false):
		return {}
	# No broken reading clears evil's Demon frame (Michael, Dec 12): a relayed reading that would
	# falls back to the arbitrary message, a sighting, which clears nobody.
	if load("res://sim/evil_frames.gd").clears_demon_frame(w, {"role": "medium", "data": {"item": item}}):
		return {}
	st.note_reading(w, st.broken_cause(n), n, [dead.id], item.get("type", ""), "")
	return item


## The dead person's reading, led by when it was from, or nobody could tell which night they meant (playtest 11604). Kept to be retold on later days, so a
## fixed "the first night", never "last night". One that says its own day isn't told it twice.
func _with_when(w, e: Dictionary) -> String:
	var C = content()
	var day: int = int(e.get("day", 0))
	var said: String = C.third_person(_gifts().retold_text(w, e)).trim_suffix(".")
	if said.contains(C.spoken_day(day)):
		return said
	var when: String = C.spoken_when(day, -1)
	if e.has("phase"):
		when = "on %s, in the %s" % [C.spoken_day(day), str(C.PHASES[int(e.phase)]).to_lower()]
	else:
		said = said.replace(" on night %d" % day, "")
		if str(e.get("role", "")) == "confessor":
			said = C.role_def("confessor").without_night(said)
	return "%s, %s" % [when, said]


func medium_text(w, dead, it: Dictionary) -> String:
	var C = content()
	match it["type"]:
		"reading":
			return "communing with the dead at %s's hearth, I heard what they never told us: %s" % [dead.name, _with_when(w, it["entry"])]
		"sighting":
			# Spoken, and kept to be retold on later days: a fixed ordinal ("the second night"),
			# not the card's "night 2" or a "last night" that would go stale (89077).
			return "communing with the dead at %s's hearth, I learned they saw %s out on %s %s" % [dead.name, w.by_id[it["who"]].name, C.block_name(it["block"]), C.spoken_when(int(it["night"]), -1)]
		"suspicion":
			return "communing with the dead at %s's hearth, I felt their distrust of %s" % [dead.name, w.by_id[it["about"]].name]
		"gift":
			return "communing with the dead at %s's hearth, I learned their true gift: they were the %s" % [dead.name, C.role_name(str(it["role"]))]
		"burden":
			var what: String = "Unrequited, and it was %s they loved" % w.by_id[it["beloved"]].name if str(it["secret"]) == "unrequited" else str(C.SECRET_MODS[str(it["secret"])].name)
			return "communing with the dead at %s's hearth, I learned what they never told us: they were %s" % [dead.name, what]
		"nothing":
			return "communing with the dead at %s's hearth, I learned nothing they hadn't already told us" % dead.name
		"guard":
			return "communing with the dead at %s's hearth, I learned they stood guard at %s's door %s" % [dead.name, w.by_id[it["who"]].name, C.spoken_when(int(it["night"]), -1)]
	return "communing with the dead at %s's hearth, I learned only that they were home on their last night" % dead.name


func generate_reading(w, n, ctx: Dictionary, mind) -> Dictionary:
	var medium_t: String = ctx.get("medium_t", "")
	if medium_t == "":
		return {}
	var broken: bool = n.gift_broken()
	var dead = w.by_id[medium_t]
	var st = w.storyteller
	var item: Dictionary = {}
	if broken and st != null and st.is_active():
		item = _broken_item(w, n, dead, st)
	if item.is_empty():
		item = medium_item(w, n, dead, broken, mind)
	return {
		"data": {"dead": medium_t, "item": item},
		"true": not broken and not item.get("lie", false),
		"text": medium_text(w, dead, item),
	}


func generate_bluff_reading(w, n, _plan: Dictionary, s: String, _mate, _asked: Array) -> Dictionary:
	# Match the real Medium's public hearth eligibility and revisit policy (INFO_BEFORE_KILL).
	# Nor with nobody to frame (EvilFrames.bluff_target can be "").
	if w.day == 0 or s == "" or not w.by_id[s].alive:
		return {}
	var cutoff_day: int = w.day if content().INFO_BEFORE_KILL else -1
	var dead_id: String = pick_targets(w, n, null, cutoff_day)
	if dead_id == "":
		return {}
	var dd = w.by_id[dead_id]
	var fk: Dictionary = _evil()._fake_medium_item(w, n, dd, s)
	if fk.is_empty():
		return {}
	var it: Dictionary = fk["item"]
	var entry: Dictionary = {
		"data": {"dead": dd.id, "item": it},
		"text": medium_text(w, dd, it),
	}
	return {"entry": entry, "why": fk["why"]}


## Whose hearth a Medium's reading (real, or an evil bluff's fake) for night `nd` names.
func hearth_dead(w, n, nd: int):
	for e in n.info_log:
		if e.get("role", "") == "medium" and e.get("day", -1) == nd and (e.get("fake", false) == n.is_evil()):
			var dead = w.by_id.get(e.get("data", {}).get("dead", ""))
			if dead != null:
				return dead
	return null


## The block of the hearth an evil Medium bluff's fake reading for night `nd` names ("" if none).
func bluff_hearth(w, n, nd: int) -> String:
	var dead = hearth_dead(w, n, nd)
	return dead.home_block if dead != null and n.is_evil() else ""


func public_sighting_allowed(w, n, b: Dictionary) -> bool:
	return bluff_hearth(w, n, b.day) == b.block


## A real Medium tells the duty only for a night their gift took them out, a night with a
## hearth to sit at (triage 3.8: "out because I'm the Medium" on the first kill night, when
## no one had died yet, gave them away). A bluffer only with a fake reading for that night.
func uses_night_duty_alibi(w, n, nd: int, was_out: bool) -> bool:
	return (n.claim_public or n.max_tier >= 3) and ((n.role == "medium" and was_out and hearth_dead(w, n, nd) != null) or n.is_evil()) and not (n.is_evil() and bluff_hearth(w, n, nd) == "")


func night_duty_alibi(w, n, nd: int, was_out: bool, block: String, mind, block_name_fn: Callable) -> Dictionary:
	if not uses_night_duty_alibi(w, n, nd, was_out):
		return {}
	if n.is_evil():
		block = bluff_hearth(w, n, nd)
		w.dlog.think(n.id, "lie", "Claimed to have sat at a hearth on %s %s, as the Medium." % [content().block_name(block), content().spoken_when(nd, -1)], {"lie": true})
	var hearth = hearth_dead(w, n, nd)
	var duty: String = "Communing with the dead at %s's hearth, as my gift asks." % hearth.name if hearth != null else "Communing with the dead, as my gift asks."
	var duty_line: Dictionary = mind.say_voiced(n, "duty_medium_hearth", duty, {"target": hearth.name}) if hearth != null else mind.say_voiced(n, "duty_medium_plain", duty)
	return {
		"handled": true,
		"line": duty_line,
		"fact": {
			"kind": "sighting",
			"subject": [n.id],
			"block": block,
			"day": nd,
			"phase": 3,
			"source": n.id,
			"duty_claim": true,
			"duty": "medium",
			"text": "%s says they were out on %s on night %d (visiting the dead)." % [n.name, block_name_fn.call(block), nd],
		},
		"vantage": block,
		"how": "street",
	}


func pressed_night_line(w, n, _fact: Dictionary, night: int, when: String, alternate: bool, _block_name_fn: Callable) -> String:
	var dead = hearth_dead(w, n, night)
	var hearth: String = "%s's hearth" % dead.name if dead != null else "the dead"
	return ("My account stands: I was visiting %s %s." if alternate else "My gift took me to %s %s. That is still my account.") % [hearth, when]


func pressed_night_slots(w, n, _fact: Dictionary, night: int, when: String, _block_name_fn: Callable) -> Dictionary:
	var dead = hearth_dead(w, n, night)
	var hearth: String = "%s's hearth" % dead.name if dead != null else "the dead"
	return {"hearth": hearth, "when": when}
