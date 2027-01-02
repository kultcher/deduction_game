## Good people lying to stay safe (docs/design/good_lies.md, sections 6 and 11, step 2; Michael, Dec 24). Only with "Good townsfolk may
## lie" on (World.good_lies). Pressed before the town for a gift the Demon would want, someone confident who would have held it back names a
## modest gift instead: never volunteered, and only under pressure. At a later meeting they come clean, by the
## same act evil uses (TakeBack), once it matters more than hiding.
## Some who would have named their real gift under pressure lie too (Michael, Dec 26: "about 1 game in 5 or 6"). The truth stays available in private to a Demonologist they trust.
extends RefCounted

const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")

## Gifts the Demon has little reason to kill for, with nothing to report (good_lies.md, section 6).
const MODEST: Array = ["martyr", "sexton", "veteran"]
## First-night gifts, spent by the time anyone asks, whose reading a good person can hold back or make up harmlessly (Michael, Dec 29: "more roles to
## hide behind"). Off until the judge allows that a claim of one may be a good person's lie (Lantern's workshop/good_liars.gd): without that, a good
## liar who's contradicted looks almost certainly evil.
## The Magistrate has a new one after each meeting, and the Psychologist after each day it heard enough (Michael, Jan 1).
const WITH_READING: Array = ["clerk", "rumormonger", "surveyor", "magistrate", "psychologist"]
static var with_readings: bool = false
## Marks a reading made up to stay safe. It isn't the teller's own knowledge: they don't believe it, and never use it to argue.
const MADE_UP := "to_stay_safe"

static func _back(): return load("res://sim/take_back.gd")
static func _meeting(): return load("res://sim/mind_meeting.gd")
static func _bait(): return load("res://sim/bait.gd")

## The false gift `n` stands by before the town, or "".
static func standing(n) -> String:
	var role: String = str(n.dialogue_memory.get("safety_lie", {}).get("role", ""))
	return role if role != "" and not n.is_evil() and n.claim_public and str(n.claimed_role) == role else ""

## Whether the town doesn't know `n`'s real gift: it hasn't claimed, or it stands by a lie. Bringing out what the gift showed it costs it that (Codex on #1512).
static func hidden(n) -> bool:
	return not n.claim_public or standing(n) != ""

## Whether `n` has told the Demonologist its real gift. Lying to the town, only if it did so in private, before the lie or since.
static func player_knows(n) -> bool:
	return bool(n.dialogue_memory.safety_lie.get("told_player", false)) if standing(n) != "" else n.claim_public or n.max_tier >= 3

## About to bring out before the town what only its real gift explains, `n` takes its lie back first. Whether it did.
static func come_out(w, n, why: String, lines: Array, facts: Array, share: bool = true) -> bool:
	return standing(n) != "" and not _back().take_back(w, n, n.role, why, lines, facts, "truth", "", share).is_empty()

## Whether `l` was told `n`'s real gift in private while `n` claims another before the town: a secret for `l` to keep.
static func keeps_secret(n, l) -> bool:
	return standing(n) != "" and str(l.known_claims.get(n.id, {}).get("role", "")) == str(n.role)

## What `n` names when it comes out before the town: the lie it has just chosen, else its own gift.
static func claim_of(n) -> String:
	var lie: Dictionary = n.dialogue_memory.get("safety_lie", {})
	return str(lie.role) if lie.get("telling", false) else str(n.role)

## Whether the Demon would come for someone with this gift: by the worth evil gives a claim of it.
static func worth_hiding(role: String) -> bool:
	return not role in MODEST and not role in C.START_ROLES and (role in C.INFO_ROLES or load("res://sim/tuning.gd").Evil.KILL_CLAIM_BY_ROLE.has(role))

## Whether the town is pressing `n`: up for hanging, or accused or nominated since yesterday's meeting began.
static func pressed(w, n) -> bool:
	if n.id in w.meeting.get("nominated", []) or str(w.meeting.get("block", "")) == n.id or w.meeting.get("accusations", []).any(func(a): return str(a.get("target", "")) == n.id):
		return true
	return w.public_log.any(func(e): return str(e.kind) in ["accusation", "nomination"] and int(e.day) >= w.day - 1 and n.id in e.subjects)

## The gift `n` claims in place of its own, which it was about to name to the town, or "". Not when the truth is wanted now: someone else claims its
## gift, few are left, or it holds a reading that points at someone or speaks for someone accused.
static func instead(w, n) -> String:
	if not w.good_lies or n.is_evil() or w.living().size() <= 4 or not pressed(w, n) or not _meeting().rival_claimants(w, n, str(n.role)).is_empty() \
			or not _wanted_reading(w, n, -1).is_empty():
		return ""
	return choose(w, n, load("res://sim/tuning.gd").Social.SAFETY_LIE_INSTEAD, "naming its gift")

## The gift `d` claims rather than hold back, or "". Its confidence is the chance ("a Kiran is much more likely to bluff than an Isolde"), times `share`.
static func choose(w, d, share: float = 1.0, over: String = "holding back") -> String:
	if not w.good_lies or d.is_evil() or d.claim_public or d.dialogue_memory.has("safety_lie") or not worth_hiding(str(d.role)) \
			or w.case_script == null or load("res://sim/scripted_case.gd").on(w):
		return ""
	# One nobody it knows of claims, and that explains any night the town has heard it was out.
	var out: Array = _back().seen_out(w, d).keys()
	# A gift with readings only where the Demon wants it less than the real one tonight, or it hides nothing: a Magistrate is as good a mark as a Monitor (Beadle on #1808).
	var E = load("res://sim/evil.gd")
	var safer: Array = WITH_READING.filter(func(r): return E.public_claim_value(r, w.day) < E.public_claim_value(str(d.role), w.day)) if with_readings else []
	var fits: Array = (MODEST + safer).filter(func(r): return r in w.case_script.town and _rivals(w, d, r).is_empty() \
		and out.all(func(nd): return _back().would_cover(w, d, r, nd)))
	if fits.is_empty() or not w.decision_roll(d, "safety_lie", clampf(float(d.traits.get("confidence", 0.5)) * share, 0.0, 1.0), {"fits": fits, "instead_of": over}):
		return ""
	return str(w.decision_pick(d, "safety_lie_as", fits))   # any that fits: always the first made it nearly always the Martyr (Michael, Dec 26)

## `d` claims `role` before the town, in place of holding back or of naming its gift (`over`).
static func tell(w, d, role: String, lines: Array, facts: Array, over: String = "holding back") -> void:
	d.dialogue_memory["safety_lie"] = {"role": role, "day": w.day, "telling": true, "told_player": d.max_tier >= 3}
	_meeting()._go_public(w, d, lines, facts, false, false)
	d.dialogue_memory["safety_lie"].erase("telling")
	if role == "psychologist":   # what a real one says before it catches a contradiction (Michael, Jan 1)
		lines.append(load("res://sim/mind.gd").say_voiced(d, "psychologist_nothing_yet", "Nothing has come of it yet."))
	w.dlog.add("safety_lie", d.id, "", {"as": role, "true_role": d.role, "instead_of": over}, "%s claims to be the %s, to keep it from the Demon that they're the %s." % [d.name, C.role_name(role), C.role_name(d.role)])
	w.dlog.think(d.id, "lie", "Pressed before the town, claimed to be the %s: naming the %s would bring the Demon." % [C.role_name(role), C.role_name(d.role)], {"lie": true, "good": true, "as": role, "true_role": d.role, "why": "to stay safe from the Demon"})

static func is_made_up(e: Dictionary) -> bool:
	return e.get(MADE_UP, false)

## The nights whose reading `n`'s claimed gift would have by now, or []: the first night's, or a Magistrate's after each meeting where a nomination
## counted, which the whole town saw, or a Psychologist's after each day it heard enough to be told anything.
static func _nights(w, n) -> Array:
	var role: String = standing(n)
	if role == "magistrate":
		return range(C.role_def(role).min_gift_day, w.day).filter(func(nd): return not C.role_def(role).first_eligible_nomination(w, nd, n.id).is_empty())
	if role == "psychologist":
		return range(C.role_def(role).min_gift_day, w.day).filter(func(nd): return _heard_on(n, nd).size() >= C.role_def(role).STATEMENTS_NEEDED)
	if role in _bait().GIFTS:
		return _bait().nights(w, n, role)
	return [0] if role in WITH_READING else []

## What `n` was told on day `nd` that a Psychologist's gift would judge.
static func _heard_on(n, nd: int) -> Array:
	return n.heard_statements.filter(func(x): return int(x.get("day_heard", -1)) == nd)

## What `n` made up for night `nd`, or {}.
static func _made_up_for(n, nd: int) -> Dictionary:
	for e in n.info_log:
		if is_made_up(e) and int(e.get("day", 0)) == nd and not e.get("disowned", false):
			return e
	return {}

## Standing by a gift with a reading, the first one `n` hasn't told the town: what it's keeping back, as it would for that gift. {role, day}, or {}.
static func owes(w, n) -> Dictionary:
	for nd in _nights(w, n):
		if not _made_up_for(n, nd).get("shared", false):
			return {"role": standing(n), "day": nd}
	return {}

## Whether its claimed gift would have a reading it has made nothing up for.
static func holds_back(w, n) -> bool:
	return _nights(w, n).any(func(nd): return _made_up_for(n, nd).is_empty())

## The readings `n` gives for the gift it stands by, now that someone asks for them: each made up once and kept to. A night it can't think of one for
## that harms nobody is left out, and it goes on keeping that back. It only says what `n` believes already (good_lies.md, section 7; Michael, Dec 24 and 29).
static func readings(w, n) -> Array:
	var role: String = standing(n)
	var out: Array = []
	for nd in _nights(w, n):
		var e: Dictionary = _made_up_for(n, nd)
		if e.is_empty():
			var options: Array = harmless(w, n, role, nd)
			if options.is_empty():
				continue
			e = w.decision_pick(n, "safety_reading", options)
			e.merge({"role": role, "day": nd, "shared": false, "fake": true, MADE_UP: true, "why": "made up to stay safe"}, true)
			n.info_log.append(e)
			w.dlog.add("safety_reading", n.id, "", {"as": role, "true_role": n.role, "data": e.data, "text": e.text}, "%s makes up a harmless %s's reading: %s." % [n.name, C.role_name(role), e.text])
			w.dlog.think(n.id, "lie", "Asked for the %s's reading, made up one that harms nobody: %s." % [C.role_name(role), e.text], {"lie": true, "good": true, "as": role, "why": "to stay safe from the Demon"})
		if not e.get("shared", false):
			out.append(e)
	return out

## What `role` could have shown `n` that only repeats what it thinks: everyone it speaks for is someone it already believes good.
##   Clerk: someone who has claimed a gift, that nobody else claims, beside another.
##   Rumormonger: someone who has owned to a Burden before the town, beside another.
##   Surveyor: a street where it believes in everyone who lives there: they're all on the same side.
##   Magistrate: the day's first nomination, where it believes in both: they're on the same side.
##   Psychologist: a day when it believes in everyone who told it anything: none of it was false. Never a pair, which accuses somebody.
static func harmless(w, n, role: String, nd: int = 0) -> Array:
	var believes := func(id: String) -> bool: return id != n.id and _back().believes_good(n, id)
	var good: Array = w.npcs.map(func(p): return str(p.id)).filter(believes)
	var out: Array = []
	var pairs := func(first: String, data: Dictionary, says: String) -> void:
		for other in good:
			if other != first:
				var pair: Array = [first, other]
				pair.sort()
				out.append({"data": {"pair": pair}.merged(data), "text": says % w._names(pair)})
	match role:
		"clerk":
			for pc in w.standing_claims():
				var gift: String = str(pc.role)
				if str(pc.who) in good and not gift in [role, str(n.role)] and w.standing_claims().filter(func(c): return str(c.role) == gift).size() == 1:
					pairs.call(str(pc.who), {"role": gift}, "I learned that one of %s is the " + C.role_name(gift))
		"rumormonger":
			for burden in w.case_script.secrets:
				var owners: Array = load("res://sim/burdens.gd").public_claimants(w, burden)
				if owners.size() == 1 and str(owners[0]) in good:
					pairs.call(str(owners[0]), {"secret": burden}, "I heard that one of %s is " + w._secret_phrase(burden))
		"surveyor":
			var gift = C.role_def("surveyor")
			for block in gift._eligible_blocks(w, n):
				if w.npcs.filter(func(p): return p.home_block == block).all(func(p): return str(p.id) in good):
					out.append({"data": {"block": block, "same": true}, "text": gift._spoken_text(block, true)})
		"magistrate":
			var gift = C.role_def("magistrate")
			var nom: Dictionary = gift.first_eligible_nomination(w, nd, n.id)
			if not nom.is_empty() and str(nom.nominator) in good and str(nom.nominee) in good:
				out.append({"data": {"nominator": nom.nominator, "nominee": nom.nominee, "same": true}, "text": gift._spoken_text(w, nom.nominator, nom.nominee, true)})
		"seer", "dowser", "augur":
			return _bait().harmless(w, n, role, nd, good)
		"psychologist":
			if _heard_on(n, nd).all(func(x): return str(x.public_stmt.source) in good):
				var told: Dictionary = C.role_def("psychologist")._none_false_dict(nd, false)
				out.append({"data": told.data, "text": told.text})
	return out

## Whoever `n` knows of that claims `role`: the living, and the dead who claimed it before the town. The judge counts both (Lantern, Dec 26), so a lie kept
## up against a dead person's claim would convict its teller.
static func _rivals(w, n, role: String) -> Array:
	var out: Array = _meeting().rival_claimants(w, n, role)
	for pc in w.standing_claims():
		if str(pc.role) == role and str(pc.who) != n.id and not str(pc.who) in out:
			out.append(str(pc.who))
	return out

## Why `n` would come clean at its turn in a meeting: {cause, why}, or {}.
static func comes_clean(w, n) -> Dictionary:
	var role: String = standing(n)
	if role == "" or n.silenced or _back().done(w, n.id):
		return {}
	var over: Dictionary = _bait().over(w, n)
	if not over.is_empty():
		return over
	var rivals: Array = _rivals(w, n, role)
	if not rivals.is_empty() and not (_bait().stands_a_night and _bait().baiting(n) and int(n.dialogue_memory.safety_lie.day) == w.day):  # its lie is hurting someone who may be honest (section 3: nearly always)
		return {"cause": "real_holder", "why": "%s claims the %s too" % [w._names(rivals), C.role_name(role)]}
	for nd in _back().seen_out(w, n):
		if not _back().would_cover(w, n, role, nd):
			return {"cause": "seen_out", "why": "seen out on night %d, which the %s doesn't explain" % [nd, C.role_name(role)]}
	if w.living().size() <= 4:
		return {"cause": "few_left", "why": "only %d are left alive" % w.living().size()}
	var wanted: String = _wanted_reading(w, n, int(n.dialogue_memory.safety_lie.day))
	return {} if wanted == "" else {"cause": "reading", "why": wanted}

## Why the town needs a reading `n` hasn't told it, from night `since` on where it points at someone, or "".
static func _wanted_reading(w, n, since: int) -> String:
	var accused: Array = w.meeting.get("accusations", []).map(func(a): return str(a.get("target", ""))).filter(func(id): return id != n.id)
	for e in n.info_log:
		if e.get("shared", false) or e.get("disowned", false) or is_made_up(e):
			continue
		if int(e.get("day", -1)) >= since and not Gifts.implicated(e).is_empty():
			return "a new reading points at %s" % w._names(Gifts.implicated(e))
		var saved: Array = Gifts.clears(e).filter(func(x): return x in accused)
		if not saved.is_empty():
			return "its reading speaks for %s, whom the town accuses" % w._names(saved)
	return ""

## Up for hanging with its lie still standing, once the town has spoken and before the vote: with more voices against it than for it, and nobody
## else sure to hang instead, it tells the truth while that may still save it (Vicar, Dec 25). `out` is MindSupport.run's.
static func before_vote(w, d, out: Dictionary) -> void:
	if standing(d) == "" or d.silenced or _back().done(w, d.id) or _meeting().block_safety(w, d) > 0.0:
		return
	var against: int = out.speakers.filter(func(x): return str(x.get("side", "")) == "against").size()
	if against * 2 > out.speakers.size():
		_back().take_back(w, d, d.role, "the town isn't convinced, and it may hang", out.lines, out.facts, "truth")
