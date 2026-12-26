## The player's record: every figure on the archive's left side, worked out from the saved cases' facts
## (CaseArchive.list) each time it opens (rules and figures: Michael, Dec 23). Plain data in and out.
extends RefCounted

const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")

## Games together before someone, or a role, can be the best ally or worst enemy.
const TOGETHER_MIN := 3


## Which cases count: the first attempt at each. The same case is the same seed, town size and script.
## Returns the ids of the ones that don't.
static func replays(cases: Array) -> Dictionary:
	var seen := {}
	var out := {}
	for c in _oldest_first(cases):
		if seen.has(c.case_key):
			out[c.id] = true
		seen[c.case_key] = true
	return out


static func _oldest_first(cases: Array) -> Array:
	var out: Array = cases.duplicate()
	out.sort_custom(func(a, b): return [a.played_at, a.id] < [b.played_at, b.id])
	return out


## The name someone goes by today, for the totals over many cases. A case keeps the names it was played with, and five people were renamed on Dec 26,
## so the totals would otherwise show whichever name their oldest case had (Bailiff on #1502).
static func name_now(p: Dictionary) -> String:
	for c in C.CAST:
		if c.id == p.id:
			return c.name
	return str(p.name)

## The script's name as the record groups it: every Dynamic script has its own roles, so they share a line.
static func script_label(c: Dictionary) -> String:
	match str(c.get("script_kind", "")):
		"dynamic": return "Dynamic"
		"default": return ScriptDef.DEFAULT_NAME
		"starter": return ScriptDef.STARTER_NAME
	return str(c.script.get("name", ScriptDef.DEFAULT_NAME))


static func build(cases: Array) -> Dictionary:
	var again: Dictionary = replays(cases)
	var counted: Array = _oldest_first(cases).filter(func(c): return not again.has(c.id))
	var won: Array = counted.filter(func(c): return c.won)
	var out := {"cases": counted.size(), "won": won.size(), "lost": counted.size() - won.size(),
		"rate": roundi(100.0 * won.size() / counted.size()) if not counted.is_empty() else 0,
		"streak": _streak(counted), "scripts": _scripts(counted),
		"ally_role": best(counted, false, true), "ally": best(counted, false, false),
		"enemy_role": best(counted, true, true), "enemy": best(counted, true, false)}
	for key in ["nominations", "votes", "influence"]:
		out[key] = _sum(counted, key)
	out["lookouts"] = counted.reduce(func(n, c): return n + int(c.get("demon_lookouts", 0)), 0)
	out["got_away"] = counted.filter(func(c): return not c.won and bool(c.get("identified", {}).get("demon", false))).size()
	out["fastest"] = _fastest(counted)
	out["unluckiest"] = _unluckiest(counted)
	out["liar"] = _liar(counted)
	return out


static func _sum(cases: Array, key: String) -> Dictionary:
	var out := {}
	for c in cases:
		var held: Dictionary = c.get(key, {})
		for k in held:
			if held[k] is int:
				out[k] = int(out.get(k, 0)) + int(held[k])
	return out


static func _streak(counted: Array) -> int:
	var run: int = 0
	var longest: int = 0
	for c in counted:
		run = run + 1 if c.won else 0
		longest = maxi(longest, run)
	return longest


## Most played first: [{"name", "won", "lost"}].
static func _scripts(counted: Array) -> Array:
	var by := {}
	for c in counted:
		var name: String = script_label(c)
		if not by.has(name):
			by[name] = {"name": name, "won": 0, "lost": 0}
		by[name]["won" if c.won else "lost"] += 1
	var out: Array = by.values()
	out.sort_custom(func(a, b): return a.won + a.lost > b.won + b.lost or (a.won + a.lost == b.won + b.lost and a.name < b.name))
	return out


## The good role or person the player wins with at the best rate, or the evil one they lose to at the
## worst, over at least TOGETHER_MIN cases: {"id", "name", "hits", "games"}, or {} when nobody qualifies.
## People count on the side they were on in each case; a role only on its own side, so a good soul turned
## by the Revenant doesn't make their gift the Worst Enemy (review of #1350). An evil role that was in every case (the plain
## Demon, usually) says nothing about which is worst, so it's passed over.
static func best(counted: Array, evil: bool, roles: bool) -> Dictionary:
	var by := {}
	for c in counted:
		var here := {}
		for p in c.people:
			if bool(p.evil) == evil and (not roles or (p.role in C.MINION_ROLES or C.is_demon(p.role)) == evil):
				here[p.role if roles else p.id] = C.role_name(p.role) if roles else name_now(p)
		for k in here:
			if not by.has(k):
				by[k] = {"id": k, "name": here[k], "hits": 0, "games": 0}
			by[k].games += 1
			by[k].hits += int(c.won != evil)
	var fit: Array = by.values().filter(func(x): return x.games >= TOGETHER_MIN and x.hits > 0 and not (evil and roles and x.games == counted.size()))
	if fit.is_empty():
		return {}
	fit.sort_custom(func(a, b):
		var ra: float = float(a.hits) / a.games
		var rb: float = float(b.hits) / b.games
		if not is_equal_approx(ra, rb):
			return ra > rb
		return a.games > b.games or (a.games == b.games and a.name < b.name))
	return fit[0]


static func _fastest(counted: Array) -> Dictionary:
	var out := {}
	for c in counted:
		for p in c.people:
			if C.is_demon(p.role) and p.get("death_cause", "") == "executed" and (out.is_empty() or int(p.death_day) < out.day):
				out = {"day": int(p.death_day), "case": c}
	return out


static func _unluckiest(counted: Array) -> Dictionary:
	var by := {}
	for c in counted:
		for p in c.people:
			if not by.has(p.id):
				by[p.id] = {"id": p.id, "name": name_now(p), "deaths": 0, "games": 0}
			by[p.id].games += 1
			by[p.id].deaths += int(not p.alive)
	var fit: Array = by.values().filter(func(x): return x.deaths > 0)
	fit.sort_custom(func(a, b): return a.deaths > b.deaths or (a.deaths == b.deaths and (a.games < b.games or (a.games == b.games and a.name < b.name))))
	return {} if fit.is_empty() else fit[0]


static func _liar(counted: Array) -> Dictionary:
	var out := {}
	for c in counted:
		for p in c.people:
			if int(p.get("lies", 0)) > int(out.get("lies", 0)):
				out = {"id": p.id, "name": name_now(p), "lies": int(p.lies), "case": c}
	return out
