## Which Minion a lie names, so that it isn't any at random (Michael, Dec 28; docs/roles/monitor.md and gravedigger.md, Part 3):
##   - never the Changeling but rarely, since it gives framed people a way to explain away sightings; and after day 2 only if the town has
##     heard of someone out at night who had no business there;
##   - for a night on a street (a bluffed Monitor), one that isn't in play and fits the night;
##   - for someone hanged (a bluffed Gravedigger), the one a reading has already tied to them, if there is one.
extends RefCounted

const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")
const Tuning = preload("res://sim/tuning.gd")

static func _evil(): return load("res://sim/evil.gd")

## The script's Minions, less those a Gainsayer has told the town aren't here: naming one would be caught, as for an Archivist bluff (Lantern, Dec 27).
static func _nameable(w, n) -> Array:
	var out: Array = load("res://sim/roles/archivist.gd").ruled_out(w, n)
	return w.case_script.minions.filter(func(r): return not r in out)

## The Minions evil soul `n` could say crossed `block` on `night`: on the script, held by nobody on its team, and fitting the night. [] if none.
##   - The Poisoner walks every night.
##   - The Maniac, only if that night's kill was on that street.
##   - The Changeling, rarely (changeling_fits).
##   - One that stays home, such as the Revenant, with a very small chance, and only when a Confessor who could have called it out may be in play.
## None on a night evil believes the Sexton's bell kept Minions in.
static func for_night(w, n, block: String, night: int) -> Array:
	var held: Array = w.evil_team().map(func(m): return str(m.role)) + w.npcs.filter(func(m): return m.id in w.initial_minion_ids).map(func(m): return str(m.role))
	if int(w.evil_plan.get("bell_believed", -1)) == night:
		return []
	var out: Array = []
	var home: Array = []
	for r in _nameable(w, n):
		if r in held:
			continue
		if r == "maniac":
			if _evil().strike_block(w, night) == block:
				out.append(r)
		elif r == "changeling":
			if changeling_fits(w, n, night):
				out.append(r)
		elif bool(C.ROLES.get(r, {}).get("night_walk", false)):
			out.append(r)
		else:
			home.append(r)
	if not home.is_empty() and _confessor_possible(w, n, night) and w.decision_roll(n, "false_homebody", Tuning.Evil.FALSE_HOMEBODY_CHANCE, {"night": night}):
		out += home
	return out

## The Minion evil soul `n` says the hanged `ex` was. The Revenant is as likely as any other (Michael, Dec 21). "" when nothing fits.
static func for_hanged(w, n, ex, night: int) -> String:
	var able: Array = _nameable(w, n)
	var tied: Array = tied_to(w, n, ex.id).filter(func(r): return r in able)
	if not tied.is_empty():
		return str(tied[0])
	var pool: Array = able.filter(func(r): return r != "changeling" or changeling_fits(w, n, night))
	return str(w.pick(pool)) if not pool.is_empty() else ""

## The Minions readings have tied to `id`, the latest first: those the town has heard, whoever told them, and those `n` has heard of.
static func tied_to(w, n, id: String) -> Array:
	var found: Array = _told_the_town(w)
	for it in n.intel.values():
		if str(it.get("kind", "")) == "heard_reading" and it.get("entry") is Dictionary and _evil().plausibly_heard(n, it) and _stands(w, str(it.get("about", "")), it["entry"]):
			found.append(it["entry"])
	return _named_in(w, found, id)

## The Minions the readings the town has heard have tied to `id`, the latest first: what a broken gift's reading of them follows, which is the
## Storyteller's choice and not one evil's (Michael, Dec 28; docs/roles/gravedigger.md).
static func tied_before_town(w, id: String) -> Array:
	return _named_in(w, _told_the_town(w), id)

static func _told_the_town(w) -> Array:
	var found: Array = []
	for src in w.npcs:
		for e in src.info_log:
			if not e.get("disowned", false) and not Gifts.withdrawn(e) and _evil().told_town(w, src.id, int(e.get("day", -1)), str(e.get("role", "")), bool(e.get("late", false))):
				found.append(e)
	return found

static func _named_in(w, found: Array, id: String) -> Array:
	found.sort_custom(func(a, b): return int(a.get("day", -1)) > int(b.get("day", -1)))
	var out: Array = []
	for e in found:
		var r: String = _minion_named(e, id)
		if r != "" and r in w.case_script.minions and not r in out:
			out.append(r)
	return out

## Whether `src` still stands by a reading evil heard. What evil keeps is a copy, which taking the claim back doesn't touch (Codex on #1643).
static func _stands(w, src: String, e: Dictionary) -> bool:
	return w.by_id.has(src) and w.by_id[src].info_log.any(func(x): return int(x.get("day", -1)) == int(e.get("day", -1)) and str(x.get("role", "")) == str(e.get("role", "")) \
		and x.get("data", {}) == e.get("data", {}) and not x.get("disowned", false) and not Gifts.withdrawn(x))

static func _minion_named(e: Dictionary, id: String) -> String:
	var d: Dictionary = e.get("data", {})
	var item: Dictionary = d.get("item", {})
	if str(item.get("type", "")) == "reading" and item.get("entry") is Dictionary:
		return _minion_named(item["entry"], id)
	return str(d.get("role", "")) if d.get("role", "") is String and C.is_minion(str(d.get("role", ""))) and id in Gifts.implicated(e) else ""

## Whether a lie about `night` may name the Changeling: rarely, and after day 2 only once there's an unexpected sighting for it to explain.
static func changeling_fits(w, n, night: int) -> bool:
	if night >= Tuning.Storyteller.CHANGELING_IMPLAUSIBLE_FROM_DAY and not unexpected_sighting(w):
		return false
	return w.decision_roll(n, "false_changeling", Tuning.Evil.FALSE_CHANGELING_CHANCE, {"night": night})

## Whether the town has heard of someone seen out at night whose claimed gift, if any, doesn't walk.
static func unexpected_sighting(w) -> bool:
	var StayedIn = load("res://sim/stayed_in.gd")
	return w.npcs.any(func(m): return not (m.claim_public and bool(C.ROLES.get(str(m.claimed_role), {}).get("night_walk", false))) and StayedIn.publicly_seen_out(w, m.id))

## Whether a Confessor could have called someone out that night: on the script, and not known to `n` to have died before it.
static func _confessor_possible(w, n, night: int) -> bool:
	return "confessor" in w.case_script.town and not w.npcs.any(func(m): return not m.alive and int(m.death_day) < night and _evil().known_role(n, m) == "confessor")
