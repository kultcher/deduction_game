## Reasoning styles (Michael, Dec 31: "primarily to change the early game, and ensure that the town doesn't just find its 3 evils and hang them
## successively with no friction"; docs/design/reasoning_styles.md). Half a ten-person town weighs clues its own way: an Empiricist counts what
## anyone could see or find for more and what people claim for less, and a Believer the other way round. The rest weigh everything alike.
##
## - Only the weight changes, never what someone saw, read or was told, and never which worlds are possible.
## - What someone knows themselves is never passed over: their own readings and sights, what others say of them, and a claim to their own gift.
## - It fades as people die: full with STYLE_FULL_ALIVE or more alive, gone at STYLE_GONE_ALIVE (Michael, Dec 29).
## - It's dealt without regard to side, from its own draw, so the rest of the deal doesn't move. Evil's good self carries it (MindBase.SHADOW_SAME),
##   so a style never gives evil away.
## - A scripted case (the tutorial) deals none, nor does a town size with no entry in STYLED_PEOPLE.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")

const EMPIRICIST := "empiricist"
const BELIEVER := "believer"
## What anyone could see or find: sightings, alibis, traces, where people were by day. Refusing to say where one was counts with the alibis.
const PHYSICAL_KINDS := ["sighting", "vigil", "alibi", "coverage", "refusal", "own_face", "trace", "location", "evening", "watch_log"]
## Gifts that only say who was out, or where: read with the sightings (Michael's six questions, Dec 30).
const PHYSICAL_GIFTS := ["lamplighter", "nightwatch", "warden", "confessor"]
## What someone claims to be, to have read, or to carry.
const GIFT_KINDS := ["report", "claim", "secret_claim", "town_hall"]

## Off for tests and comparisons: the styles are still dealt, and nobody weighs by them.
static var enabled: bool = true
static var liked: float = Tuning.Workshop.STYLE_LIKED
static var passed_over: float = Tuning.Workshop.STYLE_PASSED_OVER


## Gives each person their `reasoning`: "" for most, and as many styled as STYLED_PEOPLE says. An odd one out goes to either style at random.
static func deal(w) -> void:
	var styled: int = int(Tuning.Workshop.STYLED_PEOPLE.get(w.npcs.size(), 0))
	if styled <= 0 or not w.scripted.is_empty():
		return
	var r := RandomNumberGenerator.new()
	r.seed = hash("%d:reasoning_styles" % w.seed_value)
	var ids: Array = w.npcs.map(func(n): return n.id)
	for i in range(ids.size() - 1, 0, -1):
		var j: int = r.randi_range(0, i)
		var kept: String = ids[i]
		ids[i] = ids[j]
		ids[j] = kept
	var first: String = EMPIRICIST if r.randi_range(0, 1) == 0 else BELIEVER
	for i in range(mini(styled, ids.size())):
		w.by_id[ids[i]].reasoning = first if i % 2 == 0 else (BELIEVER if first == EMPIRICIST else EMPIRICIST)


## How much of a style is left with this many alive: 1 at first, 0 near the end.
static func strength(alive: int) -> float:
	return clampf(float(alive - Tuning.Workshop.STYLE_GONE_ALIVE) / float(Tuning.Workshop.STYLE_FULL_ALIVE - Tuning.Workshop.STYLE_GONE_ALIVE), 0.0, 1.0)


## What a listener brings to Connections: {"kind", "strength", "gift": the gift they know to be theirs}. {} for anyone who weighs everything alike.
static func of(w, n) -> Dictionary:
	if not enabled or n.reasoning == "":
		return {}
	var left: float = strength(w.living().size())
	return {"kind": n.reasoning, "strength": left, "gift": n.role} if left > 0.0 else {}


## "physical", "gift", or "other" for what nobody told: deaths, hangings, homes and work, the player's own notes.
static func sort_of(card: Dictionary) -> String:
	var kind: String = str(card.get("kind", ""))
	if kind in PHYSICAL_KINDS or (kind == "report" and str(card.get("role", "")) in PHYSICAL_GIFTS):
		return "physical"
	return "gift" if kind in GIFT_KINDS else "other"


## How much one card counts to `me` under `style`. `named`: whom the card names.
static func weight(style: Dictionary, card: Dictionary, me: String, named: Array) -> float:
	var source: String = str(card.get("source", ""))
	var sort: String = sort_of(card)
	if style.is_empty() or sort == "other" or source in ["", me]:
		return 1.0
	var likes: String = "physical" if style.kind == EMPIRICIST else "gift"
	var w: float = lerpf(1.0, liked if sort == likes else passed_over, float(style.strength))
	# What they can check against what they know themselves is never passed over.
	var own_gift: bool = str(card.get("kind", "")) in ["claim", "report"] and str(style.get("gift", "")) != "" and str(card.get("role", "")) == str(style.gift)
	return maxf(w, 1.0) if me in named or own_gift else w
