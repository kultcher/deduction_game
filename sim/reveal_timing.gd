## When people come out with their gifts before the town (Michael, Dec 29; docs/design/reveal_timing.md). One place for every gift, so that a role needs
## little of its own. Each has:
##   - a usual day: by that meeting someone of middling traits under no pressure is about as likely as not to have claimed;
##   - what it waits for, if anything: a gift that hasn't fired yet isn't volunteered. A lean, not a lock: pressure wears it away, and once nominated it's gone;
##   - what counts as a key reading, which makes it readier at once.
## Before the usual day, the duller and less composed speak up sooner, and the sharper and calmer wait. Pressure, openness, silence and the rest are
## MindMeeting._public_claim_decision's, as for any gift.
## Evil keeps to the timing of the gift it's bluffing, its made-up readings counting as real ones do, or a claim that came too early would give it away.
## Telling one person in private is separate: the need to grows with each day the gift stays hidden (need_to_tell). A gift with no entry keeps the old timing (RoleDef).
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")

static func _evil(): return load("res://sim/evil.gd")

static func has(role: String) -> bool:
	return Tuning.Reveal.USUAL_DAY.has(role)


## The gift `n` would claim: its own, or evil's bluff.
static func role_of(w, n) -> String:
	return str(w.evil_plan.get("bluffs", {}).get(n.id, "")) if n.is_evil() else str(n.role)


## The day `role` usually comes out in this town. In a seven-person town everything from day 2 on comes a day sooner, though never before the
## gift's first reading. A Clerk shown a gift the Demon badly wants waits a day longer.
static func usual_day(w, n, role: String) -> float:
	var day: float = float(Tuning.Reveal.USUAL_DAY[role])
	if role == "clerk":
		for e in _readings(n, role):
			if C.role_def("clerk").claim_reluctance(str(e.data.get("role", ""))) > 0.0:
				day += 1.0
				break
	if w.npcs.size() <= 7 and day >= 2.0:
		day = maxf(day - 1.0, float(C.role_def(role).min_gift_day + 1))
	return day


## The readings `n` has under `role` that it could tell of, honest or made up.
static func _readings(n, role: String) -> Array:
	return n.info_log.filter(func(e): return str(e.get("role", "")) == role and not Gifts.withdrawn(e) and not e.get("disowned", false) and not e.get("quiet", false))


## Whether a gift that waits has what it waits for: its first reading; the Coroner's list, not its choice; the Psychologist's first contradiction; the
## Sexton's bell, once it has worn off.
static func fired(w, n, role: String) -> bool:
	match role:
		"sexton":
			if not n.is_evil():
				return bool(n.gift_used) and C.role_def("sexton").toll_window_over(w)
			return _readings(n, role).any(func(e): return C.role_def("sexton").may_share_reading(w, n, e))
		"coroner":
			return bool(n.coroner_resolved) or _readings(n, role).any(func(e): return not e.data.get("assigned", false))
		"psychologist":
			return _readings(n, role).any(func(e): return str(e.data.get("mode", "")) != "none_false")
		"medium":
			return _readings(n, role).any(func(e): return str(e.data.get("item", {}).get("type", "")) != "nothing")
	return not _readings(n, role).is_empty()


static func waiting(w, n, role: String) -> bool:
	return role in Tuning.Reveal.WAITS and not fired(w, n, role)


## The gift's own part in whether `n` claims it at this meeting, added to `parts`.
static func score(w, n, role: String, parts: Dictionary) -> void:
	if waiting(w, n, role):
		# "Most people will still claim their role if under pressure, especially if nominated" (Michael, Dec 29).
		parts["not_fired_yet"] = Tuning.Reveal.ON_THE_DAY - (0.0 if _nominated(w, n) else Tuning.Reveal.WAIT * (1.0 - clampf(n.pressure, 0.0, 1.0)))
		return
	var key: float = key_reading(w, n, role)
	if key > 0.0:
		parts["key_reading"] = Tuning.Reveal.KEY_READING * key
	if role in Tuning.Reveal.ONCE_FIRED:
		parts["gift_has_fired"] = float(Tuning.Reveal.ONCE_FIRED[role])
		return
	var early: float = usual_day(w, n, role) - float(w.day)
	# Not a gift that can't have read yet (a Confessor, Augur or Monitor): "a gift that hasn't fired yet isn't volunteered" (Michael, Dec 29, rule 6;
	# through Seneschal, Jan 1). By the gift alone, so evil bluffing one keeps to it too.
	# A quiet Day 1 still hurries the Rumormonger, though its usual day is now Day 3: "Leave it" (Michael, Dec 31).
	if early > 0.0 and not role in Tuning.Reveal.LATE and has_news(w, n, role) and quiet_first_day(w):
		early *= 1.0 - Tuning.Reveal.QUIET_EASES
	parts["usual_day"] = Tuning.Reveal.ON_THE_DAY - (Tuning.Reveal.EARLY_SLOPE if early > 0.0 else Tuning.Meeting.PUBLIC_CLAIM_DAY_SLOPE) * early
	if early > 0.0:
		parts["patience"] = Tuning.Reveal.PATIENCE * minf(early, 1.0) * ((0.5 - float(n.traits.get("insight", 0.5))) + (0.5 - float(n.traits.get("composure", 0.5))))


## Whether a quiet first meeting can bring `n` out with `role`: it has had a night to read by then. A Dowser reads by day, so it may have read already, but
## only a "yes" counts: "For Dowser: I would say nudge only on a positive reading" (Michael, Jan 1). Evil bluffing one keeps to what its made-up
## reading says, or a made-up "no" told early would stand out (Seneschal).
static func has_news(w, n, role: String) -> bool:
	if role == "dowser":
		return _readings(n, role).any(func(e): return e.data.get("yes", false))
	return int(C.role_def(role).min_gift_day) < int(w.day)


## The first day's meeting has gone quiet (it's asking everyone a second time: MindMeeting.testimony_step) with hardly anyone out. Evil feels it too, or a
## claim made then would be a good person's (Michael, Dec 30, through Seneschal: a quiet first day pushes harder, and nothing changes where people are talking).
static func quiet_first_day(w) -> bool:
	if w.day != 1 or not w.meeting is Dictionary:
		return false
	var st: Dictionary = w.meeting.get("testimony", {})
	return st.get("second_pass", false) and not st.get("done", true) and w.living().filter(func(m): return m.claim_public).size() <= Tuning.Reveal.QUIET_CLAIMS


## What coming out would cost it at a nomination, an accusation or the podium: the days still to go until its usual one.
static func cost(w, n, role: String) -> float:
	if _nominated(w, n) or key_reading(w, n, role) > 0.0:
		return 0.0
	if waiting(w, n, role):
		return Tuning.Reveal.COST_MAX
	if role in Tuning.Reveal.ONCE_FIRED:
		return 0.0
	return clampf(Tuning.Reveal.COST_PER_DAY * (usual_day(w, n, role) - float(w.day)), 0.0, Tuning.Reveal.COST_MAX)


## How much `n` wants to tell one person its gift in private: more each day it stays hidden, until it has told someone or the town. The
## Demonologist counts as someone, once told the gift itself; a hint doesn't (Michael, Dec 31).
static func need_to_tell(w, n) -> float:
	return 0.0 if n.confided or n.claim_public or n.max_tier >= 3 else clampf(Tuning.Reveal.CONFIDE_PER_DAY * w.day, Tuning.Reveal.CONFIDE_FIRST_DAY, Tuning.Reveal.CONFIDE_MAX)


## How much `role` gives its owner reason to ask the Demonologist for secrecy, from 0 to 1: "A high-priority role should lean toward asking the
## player for secrecy" (Michael, Dec 31). By what the Demon would give for the claim, as anyone can tell from the gift and the day, so evil asks as
## the gift it bluffs would. Pressure wears it away, and someone nominated doesn't haggle, nor someone with a reading it would come out for (playtest 11604).
static func secrecy(w, n, role: String) -> float:
	if n.claim_public or _nominated(w, n) or key_reading(w, n, role) > 0.0:
		return 0.0
	var most: float = Tuning.Evil.KILL_INFO_CLAIM + Tuning.Evil.KILL_IDENTIFIER_BONUS
	return clampf((load("res://sim/evil.gd").public_claim_value(role, w.day) - 1.0) / (most - 1.0), 0.0, 1.0) * (1.0 - clampf(n.pressure, 0.0, 1.0))


static func _nominated(w, n) -> bool:
	return w.meeting is Dictionary and (n.id in w.meeting.get("nominated", []) or str(w.meeting.get("pending", {}).get("nominee", "")) == n.id)


## How far the pressure of a quiet meeting reaches this gift: first-night ones in full, those that wait for something hardly at all (Michael, Dec 29).
static func silence_share(role: String) -> float:
	if not has(role):
		return 1.0
	if role in Tuning.Reveal.WAITS or role in Tuning.Reveal.LATE:
		return Tuning.Reveal.SILENCE_LATE
	# The Rumormonger among them: a quiet Day 1 still hurries it (Michael, Dec 31).
	return 1.0 if C.role_def(role).first_night else Tuning.Reveal.SILENCE_OTHERS


## How much what `n` has learned is worth coming out for: 0 for nothing out of the ordinary, about 1 for something that is.
static func key_reading(w, n, role: String) -> float:
	var held: Array = _readings(n, role)
	if held.is_empty():
		return 0.0
	match role:
		"seer":
			# A "yes", and more so several that point at one person.
			var yes: Array = held.filter(func(e): return e.data.get("yes", false))
			var twice: bool = yes.any(func(e): return e.data.pair.any(func(id): return yes.filter(func(o): return id in o.data.pair).size() > 1))
			return 0.0 if yes.is_empty() else (1.5 if twice else 1.0)
		"augur":
			return 1.0 if held.any(func(e): return str(e.data.get("level", "")) == "hot") else 0.0
		"dowser":
			return 1.0 if held.filter(func(e): return e.data.get("yes", false)).size() >= 2 else 0.0
		"gravedigger":
			return 1.0 if held.any(func(e): return _surprising_hanging(w, e)) else 0.0
		"nightwatch":
			return 1.0 if held.any(func(e): return _telling_sighting(w, n, e)) else 0.0
		"registrar":
			# A "yes" it expected or a "no" it didn't: its register answers a claim it knows of.
			return 1.0 if held.any(func(e): return e.data.has("target") and w.by_id.has(str(e.data.target)) and _known_claim(w, n, str(e.data.target)) in e.data.get("roles", [])) else 0.0
		"clerk":
			return Tuning.Reveal.CLERK_CONFIRMED if held.any(func(e): return _pair_settled(w, e)) else 0.0
		"rumormonger":
			# About Day 3, or as soon as it would contradict or support something (Michael, Dec 31).
			return Tuning.Reveal.CLERK_CONFIRMED if held.any(func(e): return load("res://sim/burden_relevance.gd").for_rumour(w, n, e) != "") else 0.0
	return 0.0


## Someone the town was sure of, hanged by two votes in three, who reads as good.
static func _surprising_hanging(w, e: Dictionary) -> bool:
	if str(C.ROLES.get(str(e.data.get("role", "")), {}).get("align", "")) != "good":
		return false
	return w.public_log.any(func(v):
		var d: Dictionary = v.get("data", {})
		return str(d.get("nominee", "")) == str(e.data.get("executed", "")) and d.get("yes") is Array and d.get("no") is Array \
			and float(d.yes.size() + int(d.get("player_yes", false))) >= Tuning.Reveal.SURE_SHARE * float(d.yes.size() + d.no.size() + 1))


## Someone out on the murder's street, or out though their claimed gift keeps them home.
static func _telling_sighting(w, n, e: Dictionary) -> bool:
	if not e.data.get("out", false) or not w.by_id.has(str(e.data.get("who", ""))):
		return false
	if w.scenes.values().any(func(s): return load("res://sim/social.gd").scene_walk_night(s) == int(e.get("day", -1)) and str(s.get("block", "")) == str(e.data.get("block", ""))):
		return true
	var claim: String = _known_claim(w, n, str(e.data.who))
	return claim != "" and not bool(C.ROLES.get(claim, {}).get("night_walk", false))


## The gift `n` knows `id` to have claimed, before the town or to it in private, or "".
static func _known_claim(w, n, id: String) -> String:
	var o = w.by_id[id]
	return str(o.claimed_role) if o.claim_public else str(n.known_claims.get(id, {}).get("role", ""))


## One of a Clerk's pair has claimed the gift it was shown, or both have claimed something else.
static func _pair_settled(w, e: Dictionary) -> bool:
	var claims: Array = e.data.get("pair", []).filter(func(id): return w.by_id.has(id) and w.by_id[id].claim_public).map(func(id): return str(w.by_id[id].claimed_role))
	return str(e.data.get("role", "")) in claims or claims.size() >= 2
