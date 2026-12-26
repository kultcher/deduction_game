## A good person may have claimed a modest gift to stay safe (docs/design/good_lies.md, section 11; Michael, Dec 24), only with "Good townsfolk
## may lie" on. Where such a claim can't be true, a town where its claimant is good isn't ruled out: they lied, which evil does more often
## (Tuning.Workshop.GOOD_LIAR_ODDS). One liar at a time, and nothing changes where the claim can be true.
extends RefCounted
const Tuning = preload("res://sim/tuning.gd")
const SafetyLie = preload("res://sim/safety_lie.gd")
const MOST = 2
## Tests and tools only: another value to try.
static var odds: float = Tuning.Workshop.GOOD_LIAR_ODDS

static func on(view: Dictionary) -> bool:
	return bool(view.get("good_lies", false))

static func modest(card: Dictionary) -> bool:
	return str(card.get("kind", "")) == "claim" and str(card.get("role", "")) in SafetyLie.MODEST and not card.get("quoted", false)

## Who may have told one, as [[person, gift], ...]: whoever's claim of a modest gift `cards` hold, but for `me`. Not someone who has stood by it
## since another claimed the same gift before the town on an earlier day: a good liar backs down at once (good_lies.md, section 3).
static func suspects(view: Dictionary, cards: Array, me: String) -> Array:
	var out: Array = []
	if not on(view):
		return out
	for c in cards:
		var pair: Array = [str(c.get("source", "")), str(c.get("role", ""))]
		if modest(c) and pair[0] != me and not pair in out and not _stood_by(view, pair[0], pair[1]):
			out.append(pair)
	out.sort()
	return out.slice(0, MOST)

static func _stood_by(view: Dictionary, who: String, role: String) -> bool:
	var claims: Array = view.get("timeline", {}).get("events", []).filter(func(e): return str(e.get("kind", "")) == "public_claim" \
		and str(e.get("data", {}).get("role", "")) == role and int(e.get("at", {}).get("day", -1)) < int(view.get("day", 0)))
	return claims.any(func(e): return who in e.get("subjects", [])) and claims.any(func(e): return not who in e.get("subjects", []))

## `cards` without what this person said as the holder of this gift.
static func without(cards: Array, pair: Array) -> Array:
	return cards.filter(func(c): return not (str(c.get("kind", "")) in ["claim", "report"] and str(c.get("source", "")) == pair[0] and str(c.get("role", "")) == pair[1]))

## What the movement model reads: a modest claim may hide a gift that walks, so it's no word on where its claimant spends their nights.
static func for_walks(view: Dictionary, cards: Array) -> Array:
	return cards.filter(func(c): return not modest(c)) if on(view) else cards
