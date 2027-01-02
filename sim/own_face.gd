## "I saw my own face" (Michael, Dec 22 and 23): telling of having met the Changeling
## in one's own stolen face. World.note_own_face makes the belief; the judge weighs the telling
## (LiveActivityBase.own_faces, Lantern): as far as the teller is believed it explains sightings of them that
## night, and earns no trust by itself.
##   - **When it's told to the town:** seen from the window, at the next meeting; as a Night Watch's one report for
##     the night, with that report (Michael, Dec 28); met out of doors, once the teller has owned the walk. Privately, whenever they tell the
##     Demonologist what they saw that night.
##   - **Evil's lie:** it was out that night on work it must hide, and says a stolen face was seen from its window.
##     At most once a game, on 1 in 4 (Tuning.Evil.OWN_FACE_FAKE_CHANCE) of the nights that would pay; it may come
##     before anyone reports having seen it, since it knows it walked. Never with a Changeling of its own alive then
##     or now, nor once it really knows the town hanged the Changeling.
##     The same liar may blame a stolen face for another night as well (Confront), the "that wasn't me" story beside this one: "Changeling: leave it"
##     (Michael, Dec 30, on playtest 97629, where Lian told both). Evil used one or the other in 49 of 80 ten-person games, 13 of them with one liar
##     on two nights or more; good people honestly blamed one in 39 (docs/design/changeling.md).
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

static func _mind():
	return load("res://sim/mind.gd")

static func _key(nd: int) -> String:
	return "town|own_face:%d" % nd

## What `n` can say of meeting its own face on night `nd` (evil's made-up one included), or {}.
static func of_night(n, nd: int) -> Dictionary:
	for b in n.beliefs:
		if str(b.get("kind", "")) == "own_face" and int(b.get("day", -1)) == nd:
			return b
	return {}

static func told_town(n, nd: int) -> bool:
	return n.told_to.has(_key(nd))

## Whether it could speak of `b` before the town now: told already, or free to tell.
static func can_say(w, n, b: Dictionary) -> bool:
	return told_town(n, int(b["day"])) or _may_tell_town(w, n, b)

## It has just answered a sighting of night `nd` with it before the town: its own telling this meeting then adds
## the card without saying it twice.
static func note_answer(w, n, nd: int, public: bool) -> void:
	if public:
		n.dialogue_memory["own_face_answered"] = {"night": nd, "day": w.day}

static func fact(_w, n, b: Dictionary) -> Dictionary:
	return {"kind": "own_face", "source": n.id, "subject": [n.id], "block": b["block"], "day": int(b["day"]), "phase": C.NIGHT,
		"text": "%s says they saw their own face on %s on night %d, worn by the Changeling." % [n.name, C.block_name(b["block"]), int(b["day"])]}

## The card that goes with a Night Watch's report when its own face is all it tells of (Michael, Dec 28), or {}.
static func of_reading(w, src, e: Dictionary) -> Dictionary:
	if str(e.get("role", "")) != "nightwatch" or not bool(e.get("data", {}).get("own_face", false)):
		return {}
	return fact(w, src, {"block": str(e.data.block), "day": int(e.day)})

## Met on its watch, it is the night's report: told with that, never apart from it.
static func _on_watch(b: Dictionary) -> bool:
	return str(b.get("how", "")) == "watch"

static func line(w, n, b: Dictionary, public: bool) -> Dictionary:
	var when: String = C.spoken_when(int(b["day"]), w.day)
	if public:
		when = C.public_nights(when)
	var block: String = C.block_name(b["block"])
	if _on_watch(b):
		return _mind().say_voiced(n, "own_face_watch", "I watched %s %s, and I saw my own face go by. A Changeling is wearing it." % [block, when], {"block": block, "when": when})
	return _mind().say_voiced(n, "own_face_seen", "I saw my own face on %s %s. It wasn't me. A Changeling is wearing it." % [block, when], {"block": block, "when": when})

## Whether telling the town gives nothing away it hasn't told already.
static func _may_tell_town(w, n, b: Dictionary) -> bool:
	match str(b.get("how", "")):
		"window":
			# Not after telling of being elsewhere that night: from its window it was at home.
			var acct: Dictionary = n.dialogue_memory.get("night_accounts", {}).get(str(int(b["day"])), {})
			return acct.is_empty() or str(acct.get("kind", "")) == "refusal" or bool(acct.get("home", false))
		"watch":
			return n.claim_public and n.info_log.any(func(e): return str(e.get("role", "")) == "nightwatch" and int(e.get("day", -1)) == int(b["day"]) and bool(e.get("shared", false)))
	# It has told the town it was out there that night, the reason kept to itself: that owns the walk (Michael, Dec 22).
	var owned: Dictionary = n.dialogue_memory.get("night_accounts", {}).get(str(int(b["day"])), {})
	if bool(owned.get("public", false)) and str(owned.get("kind", "")) == "alibi" and not bool(owned.get("home", false)) and str(owned.get("block", "")) == str(b["block"]):
		return true
	return load("res://sim/mind_meeting.gd")._public_sighting_allowed(w, n, b)

## On its turn at a meeting: every such night it hasn't told the town yet and may.
static func tell_town(w, n, lines: Array, facts: Array) -> void:
	if n.silenced:
		return
	_consider_fake(w, n)
	tell_now(w, n, lines, facts)

## The same without a turn of its own: on trial or answering a case before the town, once it has owned the walk or
## told that night's list, it tells of meeting its face at once: its turn may be past, and it may hang (Codex on
## #1340). Called when all it has to say there is said, so an answer that already told of it isn't doubled. No new
## lie starts here.
static func tell_now(w, n, lines: Array, facts: Array) -> void:
	if n.silenced:
		return
	for b in n.beliefs:
		var nd: int = int(b.get("day", -1))
		if str(b.get("kind", "")) != "own_face" or nd >= w.day or told_town(n, nd) or not _may_tell_town(w, n, b):
			continue
		n.told_to[_key(nd)] = true
		var f: Dictionary = fact(w, n, b)
		f["public"] = true
		if not _on_watch(b) and n.dialogue_memory.get("own_face_answered", {}) != {"night": nd, "day": w.day}:   # its report has said it
			lines.append(line(w, n, b, true))
		facts.append(f)
		load("res://sim/mind_podium.gd")._town_hears(w, n, [f])
		var seen: Dictionary = _seen_out(w, n, nd)
		if b.get("fake", false):
			w.dlog.think(n.id, "lie", "Told the town it saw its own face on night %d, a Changeling's: it was out itself." % nd,
				{"lie": true, "use": "own_face", "night": nd, "why": "it walked that night, and this explains any sighting of it", "reported": seen.reported, "glimpsed": seen.glimpsed})
		else:
			w.dlog.think(n.id, "own_face", "Told the town of meeting its own stolen face on night %d." % nd,
				{"night": nd, "how": b.get("how", ""), "reported": seen.reported, "glimpsed": seen.glimpsed})

## Whether anyone living has told the town they saw `n` out that night, and whether anyone really glimpsed it: for the log.
static func _seen_out(w, n, nd: int) -> Dictionary:
	return {"reported": w.npcs.any(func(o): return o.told_to.keys().any(func(k): return str(k).begins_with("town|sighting:%s:%s:%d:" % [o.id, n.id, nd]))),
		"glimpsed": w.npcs.any(func(o): return o != n and o.beliefs.any(func(b): return str(b.get("kind", "")) == "saw" and str(b.get("who", "")) == n.id and int(b.get("day", -1)) == nd and int(b.get("phase", -1)) == C.NIGHT and not b.get("fake", false)))}

## Whether saying it saw its own face on night `nd` would pay evil `n`, and couldn't be shown false by its own side:
## it was out on work it can't explain, with no other account given.
static func fake_pays(w, n, nd: int) -> bool:
	if not n.is_evil() or n.turned or w.case_script == null or not ("changeling" in w.case_script.minions) or not w.scripted.is_empty():
		return false
	if nd < 0 or not str(n.history.get(w.time_key(nd, C.NIGHT), "")).begins_with("night:"):
		return false
	if w.hidden_on(nd, n.id) and load("res://sim/evil.gd").knows_dark(w, nd):
		return false   # nobody can have seen it out, so there's nothing to explain
	for m in w.npcs:
		if m.role == "changeling" and (m.alive or int(m.death_day) > nd or (int(m.death_day) == nd and str(m.death_cause) != "executed")):
			return false
	var role: String = str(n.claimed_role) if str(n.claimed_role) != "" else str(w.evil_plan.get("bluffs", {}).get(n.id, ""))
	if C.ROLES.get(role, {}).get("night_walk", false) or role == "monitor":
		return false  # a walking gift explains the outing itself; a Monitor sees nothing from its window
	var acct: Dictionary = n.dialogue_memory.get("night_accounts", {}).get(str(nd), {})
	if not acct.is_empty() and not bool(acct.get("home", false)):
		return false
	if load("res://sim/borrowed_face.gd").known_toll(w, n, nd):
		return false
	# Nor when the town has been told there's none, if it minds (Michael, Dec 27; playtest 76676).
	return not load("res://sim/confront.gd").knows_changeling_dead(w, n, nd) and not load("res://sim/denied_excuse.gd").avoids(w, n, "changeling", nd)

## Last night, if it would pay: one draw for each evil soul and night, on its own seeded stream.
static func _consider_fake(w, n) -> void:
	var nd: int = w.day - 1
	if w.evil_plan.has("own_face_fake") or not fake_pays(w, n, nd) or not of_night(n, nd).is_empty():
		return
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, "own_face_fake", nd, n.id])
	var draw: float = r.randf()
	if w.decision_draw_override.is_valid():
		draw = w.decision_draw_override.call(w.day, w.phase, n.id, "own_face_fake", "", "", draw, 0)
	w.dlog.decision(n.id, "own_face_fake", "roll", draw < Tuning.Evil.OWN_FACE_FAKE_CHANCE, {"p": Tuning.Evil.OWN_FACE_FAKE_CHANCE, "draw": draw, "night": nd})
	if draw >= Tuning.Evil.OWN_FACE_FAKE_CHANCE:
		return
	w.evil_plan["own_face_fake"] = {"who": n.id, "night": nd}
	n.beliefs.append({"kind": "own_face", "who": n.id, "loc": "", "block": n.home_block, "day": nd, "phase": C.NIGHT, "how": "window", "fake": true})
	# At its window, so at home: it answers a sighting of that night the same way (MindMeeting.says_home).
	n.dialogue_memory["fresh_cover:%d" % nd] = true

## Asked in private about night `nd`: added to what else it saw, unless it says it was somewhere it couldn't have
## seen this from. Returns whether it told.
static func answer(w, n, nd: int, vantage: String, refused: bool, lines: Array, facts: Array) -> bool:
	var b: Dictionary = of_night(n, nd)
	if b.is_empty() or C.role_def("confessor").saw_nobody(n, nd) or (vantage != "" and str(b["block"]) != vantage) or (refused and str(b["block"]) != n.home_block):
		return false
	if _on_watch(b) and not n.info_log.any(func(e): return not of_reading(w, n, e).is_empty() and int(e.day) == nd and _mind().reading_disclosed(n, e)):
		return false   # its report for that night, which it hasn't told
	lines.append(line(w, n, b, false))
	facts.append(fact(w, n, b))
	n.told_to["player|own_face:%d" % nd] = true
	return true
