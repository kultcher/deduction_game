## Public observations and witnessed facts. No referee state is read.
extends RefCounted
const Maniac = preload("res://workshop/maniac.gd")
const Tuning = preload("res://sim/tuning.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const C = preload("res://sim/content.gd")

const DEMON_VICTIM_GOOD = Tuning.Workshop.DEMON_VICTIM_GOOD
## A warded soul's public "the Demon came for me" (sim: w.public_event, data.night the attack's).
const WARD_ANNOUNCED = "ward_announced"

## Public role claims as public record (Michael, Dec 7: option (a)). Every juror heard the
## claims made in public, so each person's latest one is known to all, the way the Martyr's
## role is, but as a claim, never a known role. Events from the world's public claims: one
## "public_claim" per person, its latest (an earlier one it replaced, an honest correction or
## a changed bluff, stays card-only).
const PUBLIC_CLAIM = "public_claim"
## A switch for measuring (set before play); on in play.
static var claims_public: bool = true

## A view for judging a presented case (Michael, Dec 7: "the intent was just to lower player
## busywork"): the view's public claims (view.public_claim_events, from WorkshopBridge.capture)
## join its timeline, so every cache keyed on the timeline tells the two apart. An NPC's own
## refresh never reads them. Returns the view itself when there are none or they're in already.
static func presented(view: Dictionary) -> Dictionary:
	var evs: Array = view.get("public_claim_events", [])
	var tl: Dictionary = view.get("timeline", {})
	if evs.is_empty() or tl.get("events", []).any(func(e): return str(e.get("kind", "")) == PUBLIC_CLAIM):
		return view
	var out: Dictionary = view.duplicate(false)
	var tl2: Dictionary = tl.duplicate(false)
	tl2["events"] = tl.get("events", []) + evs
	out["timeline"] = tl2
	# The claims are role evidence, so the role check runs whatever the case cites (Codex on #814).
	var wo: Dictionary = view.get("world_options", {}).duplicate(true)
	wo["roles"] = true
	out["world_options"] = wo
	return out

## Stamped the evening of the claim's day: claims go public at the meeting, whose facts (and so
## the claim's own card) are evening-stamped (GameMeeting), and the role check's statement times
## (claims before or after a reading, a Scion's rise or a curse) read the same tick either way.
static func claim_events(public_claims: Array) -> Array:
	var latest: Dictionary = {}
	var order: Array = []
	for pc in public_claims:
		var who: String = str(pc.get("who", ""))
		if who == "":
			continue
		if not latest.has(who):
			order.append(who)
		latest[who] = pc
	var out: Array = []
	for who in order:
		var pc: Dictionary = latest[who]
		out.append({"kind": PUBLIC_CLAIM, "subjects": [who], "by": who,
			"at": {"day": int(pc.get("day", 0)), "phase": "evening"}, "data": {"role": str(pc.get("role", ""))}})
	return out

## The claim cards the public record adds to a judgement: one per public claim of a good role
## by someone in the town, unless `cited` already holds that person's claim of that role (no
## double count). Marked "public_claim": background on both sides of a case, never the player's
## evidence.
static func claim_cards(view: Dictionary, cited: Array) -> Array:
	var ids: Array = view.get("people", []).map(func(p): return str(p.get("id", "")))
	var out: Array = []
	for e in view.get("timeline", {}).get("events", []):
		if str(e.get("kind", "")) != PUBLIC_CLAIM or e.get("subjects", []).is_empty():
			continue
		var who: String = str(e.subjects[0])
		var role: String = str(e.get("data", {}).get("role", ""))
		if who not in ids or not C.GOOD_ROLES.has(role):
			continue
		# Only a cited card that asserts the claim replaces it: a quoted one (a Psychologist's false
		# statement) asserts nothing, so the public record stays (Codex on #814).
		if cited.any(func(c): return str(c.get("kind", "")) == "claim" and str(c.get("source", "")) == who and str(c.get("role", "")) == role and not bool(c.get("quoted", false))):
			continue
		out.append({"id": "public_claim:" + who, "fact_id": "public_claim:" + who, "kind": "claim", "source": who, "subject": who,
			"subjects": [who], "role": role, "data": {}, "observed_at": e.get("at", {}), "public_claim": true,
			"text": "%s publicly claims the %s." % [who, role]})
	return out

static func martyr_receipts(events: Array, ids: Array) -> Array:
	var receipts = {}
	for event in events:
		var subjects: Array = event.get("subjects", [])
		var actor: String = event.get("by", "")
		var day: int = event.get("at", {}).get("day", -1)
		if event.get("kind") != "martyr" or day < 1 or subjects.size() != 2 or subjects[0] == subjects[1] or actor not in subjects or not subjects.all(func(id): return id in ids):
			continue
		var saved: String = subjects[1] if subjects[0] == actor else subjects[0]
		var receipt = Evidence.normalize_card({"kind": "martyr", "source": "player", "subject": [actor, saved], "martyr": actor, "saved": saved,
			"day": day, "phase": 2, "text": "A public Martyr substitution."})
		receipts[receipt.id] = receipt
	return receipts.values()

static func known_good(events: Array, ids: Array) -> Array:
	var result: Array = []
	for receipt in martyr_receipts(events, ids):
		for person in receipt.subjects:
			if person not in result:
				result.append(person)
	return result

## Those the Demon came for: killed by it, or saved by a ward and saying so at the meeting
## ("the Demon came for me"; Michael, Nov 29). The announcement is always true: evil souls
## announce a ward only in its "didn't come for me" form, which posts nothing, since the Demon
## never comes for them. If evil is ever given a false "came for me", this weight is Michael's
## call again. Both carry the victim's innocence and sincerity.
static func demon_victims(events: Array, ids: Array) -> Array:
	var result: Array = []
	for event in events:
		if event.get("kind") not in ["demon_death", WARD_ANNOUNCED] or event.get("at", {}).get("day", -1) < 1:
			continue
		for person in event.get("subjects", []):
			if person in ids and person not in result:
				result.append(person)
	return result

## A public vote's record as a view carries it: who was named and by whom, how each voted, and how
## it ended. A Revenant's curse is accepted only beside the vote that hanged it (History.chronology),
## so both view builders use this (WorkshopBridge.capture and ReasonAttribution.public_view_from_world):
## the second dropped it, and evil's estimate of the town never learned what a curse proves (Dec 22).
static func vote_record(data: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for field in ["nominee", "nominator", "yes", "no", "player_yes", "count", "threshold", "outcome"]:
		if data.has(field):
			out[field] = data[field].duplicate(true) if data[field] is Array else data[field]
	return out

## The Demon's visit each "the Demon came for me" announces: a `demon_attack` at the
## announcer's home on the attack's night, for the movement model. Both view builders use it
## (LiveAssessment.prepare and ReasonAttribution.public_view_from_world; Codex on #636).
static func ward_attacks(events: Array) -> Array:
	var out: Array = []
	for event in events:
		if event.get("kind") != WARD_ANNOUNCED or event.get("subjects", []).is_empty():
			continue
		var night: int = int(event.get("data", {}).get("night", -1))
		if night >= 1:
			out.append({"kind": "demon_attack", "subjects": [event.subjects[0]], "at": {"day": night, "phase": "night"}, "by": ""})
	return out

## 95:5 support for innocence, expressed as an odds multiplier. Setup rules,
## private knowledge and other evidence still determine the final probability.
static func victim_ratio() -> float:
	return (1.0 - DEMON_VICTIM_GOOD) / DEMON_VICTIM_GOOD

static func factors(view: Dictionary) -> Array:
	var events: Array = view.get("timeline", {}).get("events", [])
	var result: Array = []
	for person in demon_victims(events, view.people.map(func(p): return p.id)):
		var own: Array = events.filter(func(e): return e.kind in ["demon_death", WARD_ANNOUNCED] and person in e.subjects)
		var killed: bool = own.any(func(e): return e.kind == "demon_death")
		var stamp = view.get("alignment_epoch", "")
		if view.get("chronology", {}).has("curse"):
			# Dated to the night the Demon came, not the meeting that heard of it: a curse
			# lifted between the two mustn't move it (Codex on #636). A death is that night.
			var dated: Array = own.filter(func(e): return e.kind == "demon_death")
			if not dated.is_empty():
				stamp = dated[0].at
			elif int(own[0].get("data", {}).get("night", -1)) >= 1:
				stamp = {"day": int(own[0].data.night), "phase": "night"}
			else:
				stamp = own[0].at
		result.append({"target": person, "log2_ratio": log(victim_ratio()) / log(2.0),
			"epoch": stamp, "origin": "public_evidence",
			"key": ("demon_death:" if killed else "ward:") + person,
			"label": ("Killed by the Demon: " if killed else "Warded against the Demon: ") + person, "cards": []})
	# Whose killings they were, beside a Breathstealer and a Maniac (workshop/maniac.gd).
	var handed: Dictionary = Maniac.hanged_odds(view)
	# The Maniac was dealt evil: someone the Revenant had turned by the time they hanged never was it.
	var dealt = {"day": 0, "phase": "night"} if view.get("chronology", {}).has("curse") else view.get("alignment_epoch", "")
	for person in handed:
		if not is_equal_approx(float(handed[person]), 1.0):
			result.append({"target": person, "log2_ratio": log(float(handed[person])) / log(2.0), "epoch": dealt,
				"origin": "public_evidence", "key": "hanged_killings:" + person, "label": "The killings before and after they were hanged: " + person, "cards": []})
	# Convert the existing -.12 alignment contribution at the native .3 reference
	# prior to a finite likelihood ratio. Rehearing an event is not a new silence.
	var prior = 0.3
	var posterior = prior * (1.0 - 0.12 / 0.45)
	var ratio = (posterior / (1.0 - posterior)) / (prior / (1.0 - prior))
	var seen = {}
	for event in events:
		var day: int = event.get("at", {}).get("day", -1)
		if event.get("kind") != "silenced" or day < 1:
			continue
		for person in event.get("subjects", []):
			var key = "silenced:%s:%d" % [person, day]
			if seen.has(key) or not view.people.any(func(p): return p.id == person):
				continue
			seen[key] = true
			result.append({"target": person, "log2_ratio": log(ratio) / log(2.0),
				"epoch": event.at if view.get("chronology", {}).has("curse") else view.get("alignment_epoch", ""), "origin": "public_evidence",
				"key": key, "label": "Silenced at the meeting: " + person, "cards": []})
	return result

## Transitional native ledger uses the same finite odds update and the existing
## alignment contribution coefficient. The shared owner retracts this entry.
static func victim_effect(prior: float) -> float:
	prior = clampf(prior, 0.02, 0.98)
	var odds = prior / (1.0 - prior) * victim_ratio()
	var posterior = odds / (1.0 + odds)
	return 0.45 * (posterior - prior) / prior
