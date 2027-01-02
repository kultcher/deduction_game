## A claim taken back (docs/design/good_lies.md, section 4; Michael, Dec 24): "I said I was the Martyr. I'm the Seer." Good
## and evil can each do it once a game, only with "Good townsfolk may lie" on. For whoever heard it:
##   - the old claim, and every reading told under it, stops asserting anything. The cards stay, quoted, as a statement known
##     to be false is, so every part of the judge that reads a claim or a reading already passes them over;
##   - the person looks worse for having lied, not guilty: the more so if the lie hurt or cleared someone (unless it only repeated what
##     this listener already believed), or if the new gift happens to explain something they were caught in.
## The simulation records it (Beadle); each hearer holds a "claim_withdrawn" card. The judge never learns why they did it.
extends RefCounted
const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")
const Tuning = preload("res://sim/tuning.gd")
const Chronology = preload("res://workshop/chronology.gd")
const KIND = "claim_withdrawn"
const SafetyLie = preload("res://sim/safety_lie.gd")
const GoodLiars = preload("res://workshop/good_liars.gd")

## A receipt of one, as the judge's card, or {} if it doesn't hold together.
static func card(e: Dictionary, ids: Array) -> Dictionary:
	var was: String = str(e.content.get("role", ""))
	var now: String = str(e.content.get("now", ""))
	if not e.source in ids or e.subjects != [e.source] or not was in C.GOOD_ROLES or (now != "" and not now in C.GOOD_ROLES) or now == was or int(e.observed_at.day) < 0:
		return {}
	var data: Dictionary = {"was": was, "now": now}
	if not e.content.get("repeated", []).is_empty():
		data["repeated"] = e.content.repeated.duplicate()  # the readings that had told this listener nothing new (TakeBack.already_held)
	return {"id": e.id, "fact_id": e.fact_id, "kind": KIND, "source": e.source, "subject": e.source, "subjects": [e.source], "role": "", "night": -1,
		"block": "", "data": data, "observed_at": e.observed_at, "text": e.text}

## Quotes what these cards take back, in place. Only what was told by then: someone who takes the same gift up again later
## is claiming it afresh. Readings are taken back at their source, so one a Medium or a gossip passed on falls too.
static func apply(cards: Array, public_events: Array = []) -> void:
	for w in cards.filter(func(c): return str(c.kind) == KIND):
		var then: int = Chronology.tick(w.observed_at)
		for c in cards:
			if str(c.get("kind", "")) in ["claim", "report"] and str(c.get("source", "")) == str(w.source) and str(c.get("role", "")) == str(w.data.was) \
					and Chronology.tick(Chronology.statement_time(c)) <= then:
				c["quoted"] = true
				c["taken_back"] = w.id
		# Written on the card, since a judgement may read it without the rest.
		w.data["harm"] = _touched_someone(w, cards)
		w.data["excuse"] = _explains_outing(w, cards, public_events)

## Whether `who` has since taken back this claim to `role`, in a view `apply` hasn't been through (the Workshop's).
static func taken_back(view: Dictionary, who: String, role: String, claim: Dictionary) -> bool:
	return view.get("cards", []).any(func(w): return str(w.get("kind", "")) == KIND and str(w.source) == who and str(w.data.was) == role \
		and Chronology.tick(Chronology.statement_time(claim)) <= Chronology.tick(w.observed_at))

## Someone told in private "I'm the Seer", who then hears the same person claim the Martyr before the town, takes it for hiding, not for two
## claims of which one must be a lie (Beadle, Dec 25; good_lies.md, section 9): the public claim is quoted, in place, and the private one stands.
## How far they believe that one is as it was. `events`: the public claims. If the public one is later taken back for the gift they were told of,
## it's no news to them ("known": factors).
## They suspect the speaker more for it ("two_stories": how much likelier it is of evil; Michael, Jan 1; docs/design/private_and_public_claims.md). Where it
## looks like hiding, a gift the Demon wants kept behind a modest one, as much as owning up to a modest lie costs: 33% suspected to 38%. Otherwise
## as much as any false claim: to 67%. That covers a public gift that explains a night they'd been seen out, as none of the modest ones walks.
static func confide(cards: Array, events: Array) -> void:
	var first := func(who: String, role: String, before: int) -> bool:
		return cards.any(func(c): return str(c.get("kind", "")) == "claim" and str(c.get("source", "")) == who and str(c.get("role", "")) == role \
			and not c.get("quoted", false) and Chronology.tick(c.observed_at) < before)
	for w in cards.filter(func(c): return str(c.kind) == KIND):
		w.data["known"] = first.call(str(w.source), str(w.data.now), Chronology.tick(w.observed_at))
	for e in events:
		var who: String = str(e.get("by", ""))
		var said: String = str(e.get("data", {}).get("role", ""))
		var at: int = Chronology.tick(e.get("at", {}))
		var told: Array = cards.filter(func(c): return str(c.get("kind", "")) == "claim" and str(c.get("source", "")) == who and str(c.get("role", "")) != said \
			and not c.get("quoted", false) and Chronology.tick(c.observed_at) < at)
		if told.is_empty():
			continue
		for c in cards:
			if str(c.get("kind", "")) == "claim" and str(c.get("source", "")) == who and str(c.get("role", "")) == said and Chronology.tick(c.observed_at) >= at:
				c["quoted"] = true
				c["hiding"] = told[0].id
				var was: String = str(told[0].role)
				c["two_stories"] = Tuning.Workshop.WITHDRAWN_CLAIM_ODDS if SafetyLie.worth_hiding(was) and GoodLiars.safe(said) else Tuning.Workshop.GOOD_LIAR_ODDS

## Someone who only heard of the private claim from whoever was told, and sides with them (sim/two_gifts.gd; Beadle, Jan 2), suspects the speaker less than
## the one who was told does: to them it's one person's word. `heard.call(id)` is how well they heard that claim, 1.0 from the speaker's own mouth.
static func as_heard(cards: Array, heard: Callable) -> void:
	for c in cards:
		if c.has("two_stories"):
			c["two_stories"] = lerpf(1.0, float(c.two_stories), float(heard.call(str(c.hiding))))

## The public claims this listener knows were taken back, or knows for a friend's cover, left out.
static func public_events(events: Array, cards: Array) -> Array:
	var gone: Array = cards.filter(func(c): return str(c.kind) == KIND)
	var cover: Array = cards.filter(func(c): return c.has("hiding"))
	return events.filter(func(e): return not cover.any(func(c): return str(c.source) == str(e.get("by", "")) and str(c.role) == str(e.get("data", {}).get("role", "")))).filter(func(e): return not gone.any(func(w): return str(w.source) == str(e.get("by", "")) and str(w.data.was) == str(e.get("data", {}).get("role", "")) \
		and Chronology.tick(e.get("at", {})) <= Chronology.tick(w.observed_at)))

## How much worse each person looks for having taken a claim back, or for claiming before the town another gift than they'd told this listener: one factor
## a card, on who said it.
static func factors(cards: Array) -> Array:
	var out: Array = []
	for w in cards:
		if w.has("two_stories"):
			out.append({"target": str(w.source), "log2_ratio": log(float(w.two_stories)) / log(2.0), "label": "Told me of another gift: " + str(w.source), "origin": "speech_evidence", "cards": [w.id]})
			continue
		if str(w.get("kind", "")) != KIND or w.get("quoted", false) or w.data.get("known", false):
			continue
		var odds: float = Tuning.Workshop.WITHDRAWN_CLAIM_ODDS
		if w.data.get("harm", false):
			odds *= Tuning.Workshop.WITHDRAWN_HARM_ODDS
		if w.data.get("excuse", false):
			odds *= Tuning.Workshop.WITHDRAWN_EXCUSE_ODDS
		out.append({"target": str(w.source), "log2_ratio": log(odds) / log(2.0), "label": "Took back a claim: " + str(w.source), "origin": "speech_evidence", "cards": [w.id]})
	return out

## Whether a reading told under the old gift pointed at someone else, or cleared them (Gifts.implicated, Gifts.clears: someone
## a Night Watch list named as out counts). Not one that only told this listener what they already believed: that lie brings more scrutiny,
## and doesn't damn (Michael, Dec 29). The player's board and the Test have no listener to ask, so there every one counts.
static func _touched_someone(w: Dictionary, cards: Array) -> bool:
	var repeated: Array = w.data.get("repeated", [])
	return cards.any(func(c): return str(c.get("taken_back", "")) == str(w.id) and str(c.kind) == "report" and not str(c.id) in repeated \
		and (Gifts.implicated(c) + Gifts.clears(c)).any(func(x): return str(x) != str(w.source)))

## Whether someone had seen them out by then, on a night the new gift takes its holder out and the old one didn't. A Medium
## has nowhere to go until the Demon's first victim is a night dead (Beadle's games, Dec 25: a Medium seen out before that
## became a Warden).
static func _explains_outing(w: Dictionary, cards: Array, public_events: Array) -> bool:
	if str(w.data.now) == "":
		return false
	var walks := func(role: String, night: int) -> bool:
		var gift = C.role_def(role)
		return gift != null and gift.night_walk and night >= gift.min_gift_day \
			and (role != "medium" or public_events.any(func(e): return str(e.get("kind", "")) == "demon_death" and int(e.get("at", {}).get("day", -1)) >= 0 and int(e.at.day) < night))
	return cards.any(func(c): return str(c.get("kind", "")) == "sighting" and not c.get("quoted", false) and str(w.source) in c.get("subjects", []) and str(c.get("source", "")) != str(w.source) \
		and int(c.get("night", -1)) >= 0 and walks.call(str(w.data.now), int(c.night)) and not walks.call(str(w.data.was), int(c.night)) \
		and Chronology.tick(Chronology.statement_time(c)) <= Chronology.tick(w.observed_at))
