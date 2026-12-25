## Shared by the LiveActivity chain (`live_activity_profiles` <- `live_activity_pack` <-
## `live_activity_factors` <- `live_activity`): the preloads and the movement constants.
## Split from `workshop/live_activity.gd`.
extends RefCounted
const WatchReports = preload("res://workshop/watch_reports.gd")
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const History = preload("res://workshop/live_history.gd")
const DayPresence = preload("res://workshop/day_presence.gd")
const Chronology = preload("res://workshop/chronology.gd")
const VIGIL_MISS = Tuning.Workshop.VIGIL_MISS
const GOOD_OWN_ALIBI_OUT = Tuning.Workshop.GOOD_OWN_ALIBI_OUT
const STAY_HOME_ALIBI_OUT = Tuning.Workshop.STAY_HOME_ALIBI_OUT

## The chance this case dealt a Changeling (docs/design/changeling.md): the minions a town
## deals over the script's minion list; 0 when it isn't on the list. Public: the script.
## A view with "face_off" (SourceDoubt's face_share) reads no stolen face at all; every cache that
## reads this keys on that flag too.
static func changeling_share(view: Dictionary) -> float:
	var minions: Array = view.get("script_minions", [])
	if not "changeling" in minions or bool(view.get("face_off", false)):
		return 0.0
	return clampf(float(maxi(0, int(view.get("evil_count", 2)) - 1)) / float(minions.size()), 0.0, 1.0)

## Whether a card is a glimpse a stolen face could explain: someone's word of a person seen out,
## not a Vigil's door list, a person's own admission, a claimed guard, or inferred evidence.
static func face_eligible(card: Dictionary, ids: Array) -> bool:
	if str(card.get("kind", "")) != "sighting" or bool(card.get("quoted", false)) or bool(card.get("complete", false)) \
			or bool(card.get("admitted", false)) or card.has("guard_claim") or bool(card.get("duty_only", false)):
		return false
	return str(card.get("source", "")) in ids

## The chance a given person's face was the one worn on a given night, or 0 for no Changeling.
static func face_chance(share: float, deaths: PackedInt32Array, night: int) -> float:
	if share <= 0.0:
		return 0.0
	var living: int = 0
	for d in deaths:
		if d > night:
			living += 1
	return clampf(share / float(maxi(1, living - 1)), 0.0, 1.0)

## "I saw my own face" (Michael, Dec 22): the Changeling, met in the street wearing the witness's own face.
## What `cards` say of it, as {"any": the best belief in any of them, "nights": {night: {witness: belief}}},
## a belief being how far the listener credits the teller: its trust in them, less any doubt of them, and no
## part of it given to someone it doesn't trust at all (SharedLedger, Michael, Dec 23); the witness's own
## card in full. To that extent a Changeling is in play, and that night's one face was the witness's. Never a
## quoted card, and none on `skip` nights (a Sexton's toll leaves the Changeling no face to wear).
static func own_faces(cards: Array, skip: Dictionary = {}) -> Dictionary:
	var out: Dictionary = {"any": 0.0, "nights": {}}
	for c in cards:
		if str(c.get("kind", "")) != "own_face" or bool(c.get("quoted", false)):
			continue
		var night: int = int(c.get("night", -1))
		if night < 0 or skip.has(night):
			continue
		var told: float = clampf(float(c.get("hearing_weight", 1.0)), 0.0, 1.0)
		if told <= 0.0:
			continue
		var who: String = str(c.get("source", ""))
		out.any = maxf(float(out.any), told)
		if not out.nights.has(night):
			out.nights[night] = {}
		out.nights[night][who] = maxf(float(out.nights[night].get(who, 0.0)), told)
	return out

## The Changeling's share once `own` (own_faces) is heard: certain as far as it's believed. Reports of
## someone who told of their own face (among `about`) keep the share as it was: the claim answers for
## that night alone, and never softens what was seen of its teller on the others (Michael, Dec 23).
static func share_told(share: float, own: Dictionary, about: Array = []) -> float:
	if about.any(func(p): return own.nights.values().any(func(told): return told.has(p))):
		return share
	return share + (1.0 - share) * float(own.any) if share > 0.0 else 0.0

## Whether `cards` have `person` saying they were out on `block` on `night` themselves: their own word, or
## the place their gift took them. A sighting of them there fits what they say, so their own stolen face
## has nothing to explain, and it still speaks for them (Beadle, seed 813025: a Night Watch reported on its
## watch lost that support by telling of the face it met). `residents`: who lives on `block`, for a Warden's door.
static func says_there(cards: Array, person: String, night: int, block: String, residents: Array) -> bool:
	for c in cards:
		if str(c.get("source", "")) != person or bool(c.get("quoted", false)) or c.has("relay_source") or int(c.get("night", -1)) != night:
			continue
		if str(c.get("kind", "")) == "sighting" and bool(c.get("admitted", false)) and str(c.get("block", "")) == block:
			return true
		if str(c.get("kind", "")) != "report" or not c.get("data") is Dictionary:
			continue
		match str(c.get("role", "")):
			"lamplighter", "sexton":
				return true  # they walk every block
			"nightwatch", "wakeman", "medium":
				if str(c.data.get("block", c.get("block", ""))) == block:
					return true
			"warden":
				if str(c.data.get("target", "")) in residents:
					return true
			"confessor":
				if C.LOCATIONS.has(str(c.data.get("loc", ""))) and C.loc_block(str(c.data.loc)) == block:
					return true
	return false

## The chance `night`'s face was `person`'s, or anyone's else ("" or someone who told of none), given the
## chance `fc` before that night's own-face words were heard. One face a night: where a witness is
## believed, nobody else's was worn. Someone else's word for it makes their face at most
## OWN_FACE_EXCUSE_MAX times as likely to be the one worn as anybody's was (Michael, Dec 23), so a report of
## them still counts; the witness, who met it, is certain.
static func face_told(fc: float, own: Dictionary, night: int, person: String = "") -> float:
	var told: Dictionary = own.nights.get(night, {})
	var rest: float = 1.0
	for who in told:
		if who != person:
			rest *= 1.0 - float(told[who])
	var mine: float = float(told.get(person, 0.0))
	var worn: float = mine + (1.0 - mine) * fc
	if mine < 1.0:
		worn = minf(worn, Tuning.Workshop.OWN_FACE_EXCUSE_MAX * fc)
	return rest * worn

## The Confessor's summons (docs/design/confessor_rework.md): on a script that can deal a
## Confessor, each night from the first anyone, evil too, may be the one it summons, about one in
## those it may pick (the living less itself and last night's pick; Beadle's prior, Nov 28),
## times the chance a Confessor is dealt. The summoned walks to the meeting place's block and
## sincerely believes it stayed home. 0 off such scripts and on night 0.
static func summon_share(view: Dictionary, night: int) -> float:
	var share: float = float(view.get("confessor_share", 0.0))
	if share <= 0.0 or night < 1:
		return 0.0
	var living: Array = view.get("people", []).map(func(p): return str(p.get("id", ""))).filter(func(id): return History.alive_at_night(view, id, night))
	if view.has("confessor_open") and not living.any(func(id): return id in view.confessor_told):
		var fit: float = share * float(living.filter(func(id): return id in view.confessor_open).size()) / float(maxi(1, living.size()))
		share = fit / (fit + 1.0 - share) if fit > 0.0 else 0.0
	return share / float(maxi(1, living.size() - 2))

## Who could still be the Confessor (Michael, Dec 21, option B of docs/design/nothing_explains_it.md):
## stamps `view` with "confessor_told", who has claimed or reported as the Confessor, and
## "confessor_open", who hasn't claimed another gift. While anyone in the first is alive on a night,
## the summons keeps the script's full chance that night. Otherwise the chance a Confessor was dealt
## is weighed by how many of that night's living are still open, so the summons fades to nothing as
## the town accounts for itself. `claimed` is {person: [roles they've claimed or reported as]}.
## It takes a good person's claim as true: "we may need to revisit this when we add good NPCs that
## can lie" about their gift (Michael, Dec 21).
static func mark_confessor_open(view: Dictionary, claimed: Dictionary) -> void:
	if float(view.get("confessor_share", 0.0)) <= 0.0:
		return
	var ids: Array = view.get("people", []).map(func(p): return str(p.get("id", "")))
	view["confessor_told"] = ids.filter(func(id): return "confessor" in claimed.get(id, []))
	view["confessor_open"] = ids.filter(func(id): return claimed.get(id, []).is_empty())

## The gifts each person has claimed or reported under, as a view holds them: its own claim and
## report cards (told in private counts), and the public claims.
static func claimed_gifts(view: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var add := func(who: String, role: String) -> void:
		if who != "" and role != "":
			if not out.has(who):
				out[who] = []
			if role not in out[who]:
				out[who].append(role)
	for c in view.get("cards", []):
		if str(c.get("kind", "")) in ["claim", "report"] and not c.get("quoted", false) and not c.get("testimony_only", false):
			add.call(str(c.get("source", "")), str(c.get("role", "")))
	for ev in view.get("public_claim_events", []):
		if not ev.get("subjects", []).is_empty():
			add.call(str(ev.subjects[0]), str(ev.get("data", {}).get("role", "")))
	return out

## What the route check reads of the summons, for the key of anything that keeps its answer or a
## role fit built on it (Codex on #914): the blocks each person could be called to, [] on scripts
## without a Confessor. The odds don't matter to it, only which places are possible, and on which
## nights: once everyone alive has claimed another gift, no summons opens a route (mark_confessor_open;
## Codex on #1238).
static func summon_reach(view: Dictionary) -> Array:
	if float(view.get("confessor_share", 0.0)) <= 0.0:
		return []
	var nights: Array = range(1, int(view.get("day", 0)) + 1).filter(func(nd): return summon_share(view, nd) > 0.0) if view.has("confessor_open") else ["all"]
	if nights.is_empty():
		return []
	return [nights] + view.get("people", []).map(func(p): return summon_blocks(view, p).map(func(bw): return bw[0]))

## Where a summons takes `person`: [[block, weight]...] summing to 1. The workplace's block at
## Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE, else each of the two haunts equally; a haunt the
## view doesn't know (view.regular_haunts) is any block alike.
static func summon_blocks(view: Dictionary, person: Dictionary) -> Array:
	var p_work: float = Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE
	var out: Dictionary = {}
	var work: String = str(person.get("work", ""))
	var known: Array = view.get("regular_haunts", {}).get(str(person.get("id", "")), [])
	var h_cnt: int = int(person.get("haunt_count", 2))
	var active_haunts: int = mini(2, maxi(0, h_cnt))
	if not C.LOCATIONS.has(work):
		p_work = 0.0
	elif active_haunts == 0:
		p_work = 1.0
	if p_work > 0.0:
		var wb: String = C.loc_block(work)
		out[wb] = float(out.get(wb, 0.0)) + p_work
	if active_haunts == 0 and p_work <= 0.0:
		var hb_home: String = str(person.get("home", ""))
		if hb_home != "":
			out[hb_home] = float(out.get(hb_home, 0.0)) + 1.0
	elif active_haunts > 0:
		var hw: float = (1.0 - p_work) / float(active_haunts)
		for h_i in range(active_haunts):
			if h_i < known.size() and C.LOCATIONS.has(str(known[h_i])):
				var hb: String = C.loc_block(str(known[h_i]))
				out[hb] = float(out.get(hb, 0.0)) + hw
			else:
				for b in C.BLOCKS:
					out[b] = float(out.get(b, 0.0)) + hw / float(C.BLOCKS.size())
	var result: Array = []
	for b in C.BLOCKS:
		if float(out.get(b, 0.0)) > 0.0:
			result.append([b, float(out[b])])
	return result
const WALKER_CLAIM_GIFT = Tuning.Workshop.WALKER_CLAIM_GIFT
const WALKER_CLAIM_HOME = Tuning.Workshop.WALKER_CLAIM_HOME
