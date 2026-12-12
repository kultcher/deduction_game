## Shared by the LiveActivity chain (`live_activity_profiles` <- `live_activity_pack` <-
## `live_activity_factors` <- `live_activity`): the preloads and the movement constants.
## Split from `workshop/live_activity.gd`.
extends RefCounted
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const History = preload("res://workshop/live_history.gd")
const DayPresence = preload("res://workshop/day_presence.gd")
const Chronology = preload("res://workshop/chronology.gd")
const VIGIL_MISS = Tuning.Workshop.VIGIL_MISS
const GOOD_OWN_ALIBI_OUT = Tuning.Workshop.GOOD_OWN_ALIBI_OUT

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

## The chance a stolen face explains one glimpse of a person on `night`, from the view alone
## (the rules-only estimate the movement model packs: _pack_activity_cards' face_chance): the
## Changeling's share over the living others that night, and none on a night a Sexton's toll is
## claimed, when it walks in its own face. Source doubt reads it (SourceDoubt.derive), so a
## glimpse the movement model allows as a face isn't written off as a caught lie first.
static func view_face_chance(view: Dictionary, night: int) -> float:
	var share: float = changeling_share(view)
	if share <= 0.0 or night < 0:
		return 0.0
	for c in view.get("cards", []):
		if str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "sexton" and not bool(c.get("quoted", false)) \
				and int(c.get("night", c.get("data", {}).get("night", -1))) == night:
			return 0.0
	var d_map: Dictionary = view.get("timeline", {}).get("deaths", {})
	var deaths := PackedInt32Array()
	for p in view.get("people", []):
		deaths.append(int(d_map.get(str(p.get("id", "")), 2147483647)))
	return face_chance(share, deaths, night)

## The Confessor's summons (docs/design/confessor_rework.md): on a script that can deal a
## Confessor, each night from the first anyone, evil too, may be the one it summons, about one in
## those it may pick (the living less itself and last night's pick; Beadle's prior, Nov 28),
## times the chance a Confessor is dealt. The summoned walks to the meeting place's block and
## sincerely believes it stayed home. 0 off such scripts and on night 0.
static func summon_share(view: Dictionary, night: int) -> float:
	var share: float = float(view.get("confessor_share", 0.0))
	if share <= 0.0 or night < 1:
		return 0.0
	var living: int = view.get("people", []).filter(func(p): return History.alive_at_night(view, str(p.get("id", "")), night)).size()
	return share / float(maxi(1, living - 2))

## What the route check reads of the summons, for the key of anything that keeps its answer or a
## role fit built on it (Codex on #914): the blocks each person could be called to, [] on scripts
## without a Confessor. The odds don't matter to it, only which places are possible.
static func summon_reach(view: Dictionary) -> Array:
	if float(view.get("confessor_share", 0.0)) <= 0.0:
		return []
	return view.get("people", []).map(func(p): return summon_blocks(view, p).map(func(bw): return bw[0]))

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
const WALKER_CLAIM_SECRET = Tuning.Workshop.WALKER_CLAIM_SECRET
