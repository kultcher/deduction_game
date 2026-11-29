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

## The Confessor's summons (docs/design/confessor_rework.md): on a script that can deal a
## Confessor, each night from the first a good person may be the one it summons, about one in
## those it may pick (the living less itself and last night's pick; Beadle's prior, Nov 28),
## times the chance a Confessor is dealt. The summoned walks to the meeting place's block and
## sincerely believes it stayed home. 0 off such scripts and on night 0.
static func summon_share(view: Dictionary, night: int) -> float:
	var share: float = float(view.get("confessor_share", 0.0))
	if share <= 0.0 or night < 1:
		return 0.0
	var living: int = view.get("people", []).filter(func(p): return History.alive_at_night(view, str(p.get("id", "")), night)).size()
	return share / float(maxi(1, living - 2))

## Where a summons takes `person`: [[block, weight]...] summing to 1. The workplace's block at
## Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE, else each of the two haunts equally; a haunt the
## view doesn't know (view.regular_haunts) is any block alike.
static func summon_blocks(view: Dictionary, person: Dictionary) -> Array:
	var p_work: float = Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE
	var out: Dictionary = {}
	var work: String = str(person.get("work", ""))
	var known: Array = view.get("regular_haunts", {}).get(str(person.get("id", "")), [])
	if not C.LOCATIONS.has(work):
		p_work = 0.0
	if p_work > 0.0:
		var wb: String = C.loc_block(work)
		out[wb] = float(out.get(wb, 0.0)) + p_work
	for h_i in range(2):
		var hw: float = (1.0 - p_work) / 2.0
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
