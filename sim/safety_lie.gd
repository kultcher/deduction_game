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

static func _back(): return load("res://sim/take_back.gd")
static func _meeting(): return load("res://sim/mind_meeting.gd")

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
static func _worth_hiding(role: String) -> bool:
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
	if not w.good_lies or d.is_evil() or d.claim_public or d.dialogue_memory.has("safety_lie") or not _worth_hiding(str(d.role)) \
			or w.case_script == null or load("res://sim/scripted_case.gd").on(w):
		return ""
	# One nobody it knows of claims, and that explains any night the town has heard it was out.
	var out: Array = _back().seen_out(w, d).keys()
	var fits: Array = MODEST.filter(func(r): return r in w.case_script.town and _rivals(w, d, r).is_empty() \
		and out.all(func(nd): return _back().would_cover(w, d, r, nd)))
	if fits.is_empty() or not w.decision_roll(d, "safety_lie", clampf(float(d.traits.get("confidence", 0.5)) * share, 0.0, 1.0), {"fits": fits, "instead_of": over}):
		return ""
	return str(w.decision_pick(d, "safety_lie_as", fits))   # any that fits: always the first made it nearly always the Martyr (Michael, Dec 26)

## `d` claims `role` before the town, in place of holding back or of naming its gift (`over`).
static func tell(w, d, role: String, lines: Array, facts: Array, over: String = "holding back") -> void:
	d.dialogue_memory["safety_lie"] = {"role": role, "day": w.day, "telling": true, "told_player": d.max_tier >= 3}
	_meeting()._go_public(w, d, lines, facts, false, false)
	d.dialogue_memory["safety_lie"].erase("telling")
	w.dlog.add("safety_lie", d.id, "", {"as": role, "true_role": d.role, "instead_of": over}, "%s claims to be the %s, to keep it from the Demon that they're the %s." % [d.name, C.role_name(role), C.role_name(d.role)])
	w.dlog.think(d.id, "lie", "Pressed before the town, claimed to be the %s: naming the %s would bring the Demon." % [C.role_name(role), C.role_name(d.role)], {"lie": true, "good": true, "as": role, "true_role": d.role, "why": "to stay safe from the Demon"})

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
	var rivals: Array = _rivals(w, n, role)
	if not rivals.is_empty():  # its lie is hurting someone who may be honest (section 3: nearly always)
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
		if e.get("shared", false) or e.get("disowned", false):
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
