## A good person may have claimed a modest gift to stay safe (docs/design/good_lies.md, section 11; Michael, Dec 24), only with "Good townsfolk
## may lie" on. Where such a claim can't be true, a town where its claimant is good isn't ruled out: they lied, which evil does more often
## (Tuning.Workshop.GOOD_LIAR_ODDS). One liar at a time, and nothing changes where the claim fits at least as well
## as a lie would. One that could be true but fits the rest badly can still be likelier a lie (Michael, Jan 1).
extends RefCounted
const Tuning = preload("res://sim/tuning.gd")
const SafetyLie = preload("res://sim/safety_lie.gd")
const History = preload("res://workshop/live_history.gd")
## Tests and tools only: another value to try.
static var odds: float = Tuning.Workshop.GOOD_LIAR_ODDS
static var reading_odds: float = Tuning.Workshop.GOOD_LIAR_READING_ODDS
static var made_up: float = Tuning.Workshop.GOOD_LIAR_READING_DOUBT

static func on(view: Dictionary) -> bool:
	return bool(view.get("good_lies", false))

## Whether a good person might claim `role` to stay safe. The Clerk, Rumormonger and Surveyor only once the townsfolk may (SafetyLie.with_readings).
static func safe(role: String) -> bool:
	return role in SafetyLie.MODEST or SafetyLie.with_readings and role in SafetyLie.WITH_READING

## How much likelier evil is than someone good to have made this claim falsely.
static func odds_of(role: String) -> float:
	return reading_odds if role in SafetyLie.WITH_READING else odds

## The chance that a good person who tells `role`'s reading made it up to stay safe. People doubt it by that much, as they do a gift that may have been
## poisoned (SourceDoubt.derive), and so does whoever hears a Psychologist name it as false (CaseEval._psych_statement_broken).
static func reading_doubt(view: Dictionary, role: String) -> float:
	return made_up if on(view) and SafetyLie.with_readings and role in SafetyLie.WITH_READING else 0.0

## What a Medium says a dead person was is the Medium's word, and no claim of theirs.
static func modest(card: Dictionary) -> bool:
	return str(card.get("kind", "")) == "claim" and safe(str(card.get("role", ""))) and not card.get("quoted", false) and not card.has("relay_source")

## Who may have told one, as [[person, gift], ...]: whoever's claim of a modest gift `cards` hold, but for `me`. Not someone who has stood by it
## since another claimed the same gift before the town: a good liar backs down as soon as they can (good_lies.md, section 3; _stood_by).
static func suspects(view: Dictionary, cards: Array, me: String) -> Array:
	var out: Array = []
	if not on(view):
		return out
	for c in cards:
		var pair: Array = [str(c.get("source", "")), str(c.get("role", ""))]
		if modest(c) and pair[0] != me and not pair in out and not _stood_by(view, cards, me, pair[0], pair[1]):
			out.append(pair)
	out.sort()
	return out

## They've let a whole meeting go by since both claims were made, one they could speak at. A rival may claim after they've had their say, or on an
## evening they're silenced, and then they can only answer at the next (Beadle, Dec 26). The dead can't answer at all (Codex on #1800).
static func _stood_by(view: Dictionary, cards: Array, me: String, who: String, role: String) -> bool:
	var events: Array = view.get("timeline", {}).get("events", [])
	var claims: Array = events
	if not events.any(func(e): return str(e.get("kind", "")) == "public_claim"):
		# A townsperson's own judgement, with no case before it, holds the public claims apart (PublicEvidence.presented). It goes by those it has
		# heard, and its own (Codex on #1800).
		claims = view.get("public_claim_events", []).filter(func(e): return str(e.by) == me or cards.any(func(c): return str(c.get("kind", "")) == "claim" \
			and str(c.get("source", "")) == str(e.by) and str(c.get("role", "")) == str(e.data.role) and not c.get("quoted", false)))
	var first := func(theirs: bool) -> int:
		var days: Array = claims.filter(func(e): return str(e.get("kind", "")) == "public_claim" and str(e.get("data", {}).get("role", "")) == role \
			and (who in e.get("subjects", [])) == theirs).map(func(e): return int(e.get("at", {}).get("day", -1)))
		return days.min() if not days.is_empty() else -1
	var said: int = first.call(true)
	var rival: int = first.call(false)
	if said < 0 or rival < 0:
		return false
	return range(maxi(said, rival) + 1, int(view.get("day", 0))).any(func(d): return History.observer_alive(view, who, {"day": d, "phase": "evening"}) \
		and not events.any(func(e): return str(e.get("kind", "")) == "silenced" \
		and who in e.get("subjects", []) and int(e.get("at", {}).get("day", -1)) == d))

## `cards` without what this person said as the holder of this gift. What a Medium says they were stays.
static func without(cards: Array, pair: Array) -> Array:
	return cards.filter(func(c): return not (str(c.get("kind", "")) in ["claim", "report"] and str(c.get("source", "")) == pair[0] and str(c.get("role", "")) == pair[1] and not c.has("relay_source")))

## What the movement model reads: a modest claim may hide a gift that walks, so it's no word on where its claimant spends their nights.
static func for_walks(view: Dictionary, cards: Array) -> Array:
	return cards.filter(func(c): return not modest(c)) if on(view) else cards
