## The Maniac in the judge (docs/design/maniac_judge.md; Michael, Dec 24): a Minion who hunts in the Demon's place
## until they're hanged, the Demon at home meanwhile. What the movement model needs to weigh it: who could still
## hunt, on which nights, and the readings that bear on it. The weighing itself is LiveActivityKernel.ManiacScore.
extends RefCounted
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const CoronerList = preload("res://workshop/coroner_list.gd")
const History = preload("res://workshop/live_history.gd")
## The Demons the judge can weigh a Maniac beside. A script pairs it with no other (ScriptDef.JINXES): "Deal it only with
## Demons the judge is ready for" (Michael, Dec 24), however many a script has. With two kinds, which it is stays
## one hidden fact, mixed as it is without a Maniac, until something settles it (a declaration, or someone waking silenced).
## The Vindictus needs nothing of its own here: whether a night was dark goes by whether the hanged soul was a Minion, whichever Minion hunted, so
## each reading of the night (LiveActivityFactors._dark_mix) weighs the Maniac by itself.
## Beside the Hexer, someone walks to the victim's door on the Maniac's nights, and the hex accounts only for the others (LiveActivityKernel.HexFactor).
const READY_DEMONS = ["demon", "breathstealer", "vindictus", "daykiller"]
## How far the town still allows for a killing that doesn't fit who it takes for the Maniac: a bell nobody told of, say. The doubt it keeps
## that the Demon's victims were good (Tuning.Workshop.DEMON_VICTIM_GOOD); no new number.
const MISFIT = 1.0 - Tuning.Workshop.DEMON_VICTIM_GOOD
## At most this many told tolls of the bell: an honest Sexton's, and a liar's.
const BELLS_MAX = 2
const NEVER = 2147483647
## Diagnostics: turn it off to measure what it adds and costs (tools only; clear the caches with it).
static var enabled: bool = true

## Whether a Maniac may be doing the killing: only on a script known to have one.
static func possible(view: Dictionary) -> bool:
	var demons: Array = view.get("script_demons", [])
	return enabled and "maniac" in view.get("script_minions", []) and demons.all(func(d): return str(d) in READY_DEMONS)

## Beside a Breathstealer each killing shows whose it was. The Demon's victim wakes silenced the day after the visit and dies the night after;
## the Maniac's dies at once, never silenced. {"maniac", "demon"}: the nights each is known to have hunted, as bits. Both 0 with another Demon. With
## two kinds on the script, nothing shows until someone wakes silenced, and then every killing does, the earlier ones too.
static func hunted(view: Dictionary) -> Dictionary:
	var out: Dictionary = {"maniac": 0, "demon": 0}
	var demons: Array = C.demons_left(view, false)
	if not possible(view) or demons.is_empty() or not demons.all(func(d): return C.is_delayed_demon(str(d))):
		return out
	var events: Array = view.get("timeline", {}).get("events", [])
	var silenced: Dictionary = {}
	for e in events:
		var d: int = int(e.get("at", {}).get("day", -1))
		if str(e.get("kind", "")) == "silenced" and d >= 1 and d <= 31:
			out.demon |= 1 << (d - 1)
			for v in e.get("subjects", []):
				silenced["%d:%s" % [d, str(v)]] = true
	for e in events:
		var d: int = int(e.get("at", {}).get("day", -1))
		if str(e.get("kind", "")) == "demon_death" and d >= 1 and d < 31 and e.get("subjects", []).any(func(v): return not silenced.has("%d:%s" % [d, str(v)])):
			out.maniac |= 1 << d
	return out

## The night someone came for a person killed at night (-1: nobody did): the night they died (the timeline's "deaths" holds the first
## night they weren't alive) or, for a Breathstealer's victim, who wakes silenced and dies the night after, the night before that.
static func came_on(view: Dictionary, victim: String) -> int:
	var night: int = int(view.get("timeline", {}).get("deaths", {}).get(victim, 0)) - 1
	var visited: bool = night > 0 and view.get("script_demons", []).any(func(d): return C.is_delayed_demon(str(d))) and \
		view.get("timeline", {}).get("events", []).any(func(e): return str(e.get("kind", "")) == "silenced" and int(e.get("at", {}).get("day", -1)) == night and victim in e.get("subjects", []))
	return night - 1 if visited else night

## How well someone's having been the Maniac until night `end` (NEVER: still) fits whose killings those were: 1, or MISFIT. The Maniac
## hunts every night but the first, when it and the Demon both keep home.
static func fits_hunts(by: Dictionary, end: int) -> float:
	var alive: int = (1 << mini(end, 31)) - 1
	return MISFIT if (int(by.maniac) & ~alive) != 0 or (int(by.demon) & alive) != 0 else 1.0

## What the killings alone say of each hanged person, before any card: {id: odds of a Minion}. Killings that change hands when someone hangs
## point at them; one hanged before a Maniac's killing wasn't it. A public fact, so it counts once, with the others (PublicEvidence.factors).
static func hanged_odds(view: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var by: Dictionary = hunted(view)
	var minions: float = float(int(view.get("evil_count", 2)) - 1)
	if (int(by.maniac) | int(by.demon)) == 0 or minions < 1.0:
		return out
	var ids: Array = view.get("people", []).map(func(p): return str(p.id))
	var hung: Dictionary = hangings(view)
	var never_was: int = barred(view, ids)
	var each: float = 1.0 / kinds_left(view, minions)
	var none: float = maxf(0.0, 1.0 - minions * each) * (1.0 if int(by.maniac) == 0 else MISFIT)
	var fit: Dictionary = {}
	for i in range(ids.size()):
		if never_was & (1 << i) == 0:
			fit[ids[i]] = fits_hunts(by, int(hung.get(ids[i], NEVER)))
	for id in hung:
		if not fit.has(id) or fit.size() < 2:
			continue
		var others: float = 0.0
		for o in fit:
			others += float(fit[o]) if o != id else 0.0
		others /= float(fit.size() - 1)
		var is_minion: float = none + each * (float(fit[id]) + (minions - 1.0) * others)
		out[id] = is_minion / (none + each * minions * others)
	return out

## The Minion kinds the script has, never fewer than the Minions dealt.
static func kinds_left(view: Dictionary, minions: float) -> float:
	return maxf(float(kinds(view)), minions)

## How many Minion kinds the script has, each as likely as the next to have been dealt; 0 without a Maniac.
static func kinds(view: Dictionary) -> int:
	return view.script_minions.size() if possible(view) else 0

## Roughly how likely a Maniac was to be hunting on a night, before any card: that one was dealt, and isn't among those hanged by then, each no
## likelier than anyone else to have been it.
static func hunting_odds(view: Dictionary, night: int) -> float:
	var minions: float = float(int(view.get("evil_count", 2)) - 1)
	if not possible(view) or night < 1 or minions < 1.0:
		return 0.0
	var hung: Dictionary = hangings(view)
	var gone: float = float(hung.values().filter(func(d): return int(d) <= night).size()) / float(maxi(view.get("people", []).size() - 1, 1))
	return minions / kinds_left(view, minions) * maxf(0.0, 1.0 - gone)

## Everyone hanged, as {id: the day}.
static func hangings(view: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var execs: Dictionary = view.get("timeline", {}).get("executions", {})
	for day in execs:
		for id in execs[day]:
			out[str(id)] = int(day)
	return out

## Whether `id` was killed at night. Not everyone who wasn't hanged: a Martyr may have died in somebody's place (Codex on #1517).
static func killed_at_night(view: Dictionary, id: String) -> bool:
	return view.get("timeline", {}).get("events", []).any(func(e): return str(e.get("kind", "")) == "demon_death" and id in e.get("subjects", []))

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

## What of `cards` changes the Maniac walk variants (bell nights only; bells and readings are attached after caching).
static func walk_signature(view: Dictionary, cards: Array) -> Array:
	return bells(cards).map(func(c): return int(c.data.get("night", c.get("night", -1)))) if possible(view) else []

## The Demon events with the killer at home on some nights (bits), as LiveActivityKernel.BuildProfilePaths reads them.
static func home_events(events: PackedInt32Array, nights: int) -> PackedInt32Array:
	var out := PackedInt32Array([-5, nights])
	out.append_array(events)
	return out
