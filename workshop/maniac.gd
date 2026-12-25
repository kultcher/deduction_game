## The Maniac in the judge (docs/design/maniac_judge.md; Michael, Dec 24): a Minion who hunts in the Demon's place
## until they're hanged, the Demon at home meanwhile. What the movement model needs to weigh it: who could still
## hunt, on which nights, and the readings that bear on it. The weighing itself is LiveActivityKernel.ManiacScore.
extends RefCounted
const C = preload("res://sim/content.gd")
const CoronerList = preload("res://workshop/coroner_list.gd")
const History = preload("res://workshop/live_history.gd")
## The Demons the judge can weigh a Maniac beside. A script pairs it with no other (ScriptDef.JINXES): "Deal it only with
## Demons the judge is ready for" (Michael, Dec 24). Next: the Breathstealer, the Vindictus, the Hexer, then two at once.
const READY_DEMONS = ["demon"]
## At most this many told tolls of the bell: an honest Sexton's, and a liar's.
const BELLS_MAX = 2
const NEVER = 2147483647
## Diagnostics: turn it off to measure what it adds and costs (tools only; clear the caches with it).
static var enabled: bool = true

## Whether a Maniac may be doing the killing: only on a script known to have one.
static func possible(view: Dictionary) -> bool:
	return enabled and "maniac" in view.get("script_minions", []) and view.get("script_demons", []).all(func(d): return str(d) in READY_DEMONS)

## How many Minion kinds the script has, each as likely as the next to have been dealt; 0 without a Maniac.
static func kinds(view: Dictionary) -> int:
	return view.script_minions.size() if possible(view) else 0

## Everyone hanged, as {id: the day}.
static func hangings(view: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var execs: Dictionary = view.get("timeline", {}).get("executions", {})
	for day in execs:
		for id in execs[day]:
			out[str(id)] = int(day)
	return out

## Who was killed at night, as a mask: the Maniac never kills its own side, itself least of all.
static func barred(view: Dictionary, ids: Array) -> int:
	var hanged: Dictionary = hangings(view)
	var deaths: Dictionary = view.get("timeline", {}).get("deaths", {})
	var mask: int = 0
	for i in range(ids.size()):
		if deaths.has(ids[i]) and not hanged.has(str(ids[i])):
			mask |= 1 << i
	return mask

## Who was able to hunt on a night, as a mask, were they the Maniac.
static func can_hunt(view: Dictionary, ids: Array, night: int) -> int:
	var mask: int = 0
	for i in range(ids.size()):
		if History.alive_at_night(view, ids[i], night):
			mask |= 1 << i
	return mask & ~barred(view, ids)

## The nights the Sexton's bell is said to have rung, latest first: the Maniac kept home and the Demon hunted.
static func bells(cards: Array) -> Array:
	var out: Array = []
	for c in cards:
		if str(c.get("kind", "")) != "report" or str(c.get("role", "")) != "sexton" or c.get("quoted", false) or not c.get("data") is Dictionary:
			continue
		var night: int = int(c.data.get("night", c.get("night", -1)))
		if night > 0 and not out.any(func(o): return int(o.data.get("night", o.get("night", -1))) == night and o.source == c.source):
			out.append(c)
	out.sort_custom(func(a, b): return [int(a.data.get("night", a.get("night", -1))), str(b.source)] > [int(b.data.get("night", b.get("night", -1))), str(a.source)])
	return out.slice(0, BELLS_MAX)

## The readings that bear on who the Maniac is, beyond how anyone moved: where a Veteran's attacker came from, and which
## Minion a Gravedigger found the hanged soul to be, and which of the two a Coroner's list has for someone killed at night.
static func readings(cards: Array) -> Array:
	return cards.filter(func(c): return str(c.get("kind", "")) == "report" and not c.get("quoted", false) and c.get("data") is Dictionary and \
		(killer(c) != "" or str(c.get("role", "")) == "veteran" or (str(c.get("role", "")) == "gravedigger" and bool(C.ROLES.get(str(c.data.get("role", "")), {}).get("minion", false)))))

## Who came for the dead person, from a Coroner's list (docs/roles/coroner.md): "maniac" or "demon". "" where it names both, or neither.
static func killer(card: Dictionary) -> String:
	if not CoronerList.told(card):
		return ""
	var roles: Array = card.data.get("roles", [])
	var by_demon: bool = roles.any(func(r): return C.is_demon(str(r)))
	return "" if by_demon == ("maniac" in roles) or bool(card.data.get("partial", false)) else ("demon" if by_demon else "maniac")

## Whether a listener's doubt of this reading reaches the Maniac's weighing (SourceDoubt.unmixed_error): a toll that may not
## have worked, a Gravedigger's reading that names a Minion, or a Coroner's list of who came for someone.
static func doubted(view: Dictionary, card: Dictionary) -> bool:
	return str(card.get("role", "")) in ["sexton", "gravedigger", "coroner"] and possible(view) and not (bells([card]) + readings([card])).is_empty()

## What of `cards` the movement factor's own cache can't see otherwise.
static func signature(view: Dictionary, cards: Array) -> Array:
	return (bells(cards) + readings(cards)).map(func(c): return [c.get("id", ""), c.get("source", ""), c.get("night", -1), c.get("data", {}), c.get("broken_chance", 0.0), c.get("report_error", 0.0), c.get("passed_by", []), c.get("reported_at", {}), c.get("relay_source", ""), c.get("relay_observed_at", {}), c.get("omen_claimants", [])]) if possible(view) else []

## The Demon events with the killer at home on some nights (bits), as LiveActivityKernel.BuildProfilePaths reads them.
static func home_events(events: PackedInt32Array, nights: int) -> PackedInt32Array:
	var out := PackedInt32Array([-5, nights])
	out.append_array(events)
	return out
