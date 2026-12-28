## Every past a small town could have had, listed one by one, against the judge's role check (Bailiff and Seneschal, Dec 27, after #1571's reviews).
## The test never calls the rule it checks. It deals every town that ends with the same evil people and the same Demon today: who was the first Demon,
## and which Minion role each of the others held. It plays the hangings through (a Demon hanged with five or more alive and the Scion living is followed
## by the Scion; otherwise the case would be over), and asks what a sound gift would have told its reader in that town, from the role files:
##   Seer         "yes" where the pair holds that night's Demon or the Red Herring, or, 65 times in 100, a Marked soul (sim/roles/seer.gd)
##   Gravedigger  the role of whoever was hanged that day, a Demon by its kind; a Marked soul may read as any evil role (sim/roles/gravedigger.gd)
##   Archivist    one of the pair holds that Minion role on the first night, or is Marked (sim/roles/archivist.gd)
##   Chronicler   when the case began, one of the three was a Minion, one a good soul with a Burden, and one an ordinary good soul (sim/roles/chronicler.gd)
##   Registrar    a register with a role in play, and "yes" about whoever holds one of its roles: a risen Scion is still the Scion there, and the Demon
##                is on none; a Marked soul may read as a Minion (sim/roles/registrar.gd)
##   Clerk        one of the pair is good and holds that role (sim/roles/clerk.gd)
## Compared: whether the readings could all be true in the town, and how heavily it counts. As the judge has it, a past counts by whether some deal in it
## fits, not by how many do; the starting odds between pasts are the number of deals in each; and a past ruled out by anything but what a Seer heard
## counts for nothing either way. Only whether a town is possible is compared where a Marked soul was checked by name and
## the answer was right although it might not have been: the judge gives that no odds of its own.
## Someone evil who tells a reading made it up, and a Delusional's gift is a fancy: theirs say nothing (a Registrar's register still holds).
## A Town Hall record has exactly one of its two gifts in play. A Revenant hanged with no curse falling counts at the judge's own small odds.
## Half the towns are as a town of ten can be, three evil and nobody bluffing; in the rest four are evil, or one of the three bluffs a gift, and up to
## three have been hanged. Left out: the Diviner, Veteran and Coroner, Mediums and what's heard second-hand, and poisoned nights.
## The view is a real listener's in a real town of ten. The hangings, the readings and the towns asked about are set on top, from a fixed seed.
##   godot --headless --path . --script res://tools/test_every_past.gd [-- --seed 5 --cases 6000]
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
const Roles = preload("res://workshop/role_constraints.gd")
const History = preload("res://workshop/live_history.gd")
const Caches = preload("res://workshop/caches.gd")
const Tuning = preload("res://sim/tuning.gd")

const CASES := 500   # of each shape
const SEER := 3
const GRAVE := 4
const ARCH := 5
const CHRON := 6
const REG := 7
const CLERK := 8
const OTHER := 9
const READER := {SEER: "seer", GRAVE: "gravedigger", ARCH: "archivist", CHRON: "chronicler", REG: "registrar", CLERK: "clerk", 2: "surveyor"}   # 2 only where they're good
const SPARE := ["martyr", "warden", "monitor", "medium", "augur"]   # what the one good soul who has claimed nothing may hold, or the gift of anyone evil who bluffs
const MARK := 0.65   # the judge's rate for a Marked soul checked by name (Michael, Dec 6)
## [who, day]. 0, 1 and 2 are evil, 9 is good; never more than one a day.
const HANGINGS := [[], [[1, 1]], [[1, 2]], [[1, 3]], [[1, 1], [2, 3]], [[1, 2], [2, 3]], [[1, 1], [2, 2]], [[9, 1], [1, 2]], [[1, 1], [9, 2]], [[9, 2]]]
## A "yes" about the Scion given after it rose is true, and the judge doesn't have that yet: its own PR follows #1571 (Michael, Dec 27).
const LATE_YES_KNOWN := true
## Also known, and older (Lantern, Dec 28): a Registrar's "no" isn't held against a Town Hall record of the same gifts, so the two are never asked about together.
const HALL_NO_KNOWN := true

var cases: int = CASES
var checks := 0
var fails := 0
var evil: Array = [0, 1, 2]
var kinds: Array = []   # the script's Minions, one set or the other
var hall: Array = []    # two gifts, exactly one of them in play, as the Town Hall has it
var deluded: int = -1   # the soul whose Burden is that their gift is a fancy
var rng := RandomNumberGenerator.new()
var mismatches: Dictionary = {}
var tally: Dictionary = {}


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	# -- --seed N --cases N: other towns than the usual ones.
	var args: PackedStringArray = OS.get_cmdline_user_args()
	rng.seed = int(args[args.find("--seed") + 1]) if "--seed" in args else 1571
	cases = int(args[args.find("--cases") + 1]) if "--cases" in args else CASES
	_run()
	print("Every past: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Every deal that ends with `demon` the Demon today: {"first", "minions": {who: role}, "since": the day the Scion rose or -1, "kind"}.
func _deals(hangings: Array, demon: int, kind: String) -> Array:
	var out: Array = []
	for first in evil:
		var rest: Array = evil.filter(func(e): return e != first)
		for parts in _dealt(rest.size(), kinds):
			var minions: Dictionary = {}
			for i in rest.size():
				minions[rest[i]] = parts[i]
			var now: int = first
			var since: int = -1
			var alive: int = 10
			var dead: Array = []
			var over: bool = false
			for h in hangings:
				if h[0] == now:
					var heir: Array = minions.keys().filter(func(m): return minions[m] == "scion" and not m in dead)
					if since >= 0 or heir.is_empty() or alive < 5:
						over = true
						break
					now = heir[0]
					since = h[1]
				dead.append(h[0])
				alive -= 1
			if not over and now == demon:
				# A Revenant hanged with no curse falling on the town: rare, at the judge's own odds.
				var rev: bool = dead.any(func(p): return minions.get(p, "") == "revenant")
				out.append({"first": first, "minions": minions, "since": since, "kind": kind, "odd": Tuning.Workshop.REVENANT_NON_CURSE_WEIGHT if rev else 1.0})
	return out


## Every way to deal `n` different parts out of `from`, in order.
func _dealt(n: int, from: Array) -> Array:
	if n == 0:
		return [[]]
	var out: Array = []
	for k in from:
		for more in _dealt(n - 1, from.filter(func(x): return x != k)):
			out.append([k] + more)
	return out


func _demon_on(d: Dictionary, demon: int, night: int) -> int:
	return demon if d.since < 0 or night >= d.since else int(d.first)


## The part someone was dealt, as a register or a grave has it.
func _part(d: Dictionary, who: int, spare: String) -> String:
	if who == d.first:
		return d.kind
	if d.minions.has(who):
		return d.minions[who]
	return READER.get(who, spare)


## How likely a sound reader is to have been told this in deal `d`; a second value says the judge has its own rate for it.
func _told(c: Dictionary, d: Dictionary, world: Dictionary, demon: int, spare: String) -> Array:
	var data: Dictionary = c.raw
	var marked: int = int(world.marked)
	if c.who in evil or (c.who == deluded and c.who != REG):
		return [1.0, false]   # evil made it up; a Delusional's gift is a fancy
	match c.who:
		GRAVE:
			if data.role == _part(d, data.executed, spare):
				return [1.0, data.executed == marked]
			return [MARK, false] if data.executed == marked and (data.role in kinds or data.role == d.kind) else [0.0, false]
		ARCH:
			if data.pair.any(func(p): return d.minions.get(p, "") == data.role):
				return [1.0, false]
			return [_misled(data.role in d.minions.values(), d.minions.size()), false] if marked in data.pair and marked != ARCH else [0.0, false]
		CHRON:
			var burdened: Array = [int(world.holder)]
			var ok: bool = data.trio.any(func(p): return d.minions.has(p)) and data.trio.any(func(p): return p in burdened) \
				and data.trio.any(func(p): return not p in evil and not p in burdened)
			return [1.0 if ok else 0.0, false]
		CLERK:
			return [1.0 if data.pair.any(func(p): return not p in evil and _part(d, p, spare) == data.role) else 0.0, false]
		REG:
			var in_play: Array = d.minions.values() + _gifts(spare)
			if not data.roles.any(func(r): return r in in_play):
				return [0.0, false]
			if c.who == deluded:
				return [1.0, false]   # the register itself is always sound; its checks aren't
			var holds: bool = _part(d, data.target, spare) in data.roles
			var may: bool = data.target == marked and data.roles.any(func(r): return r in kinds)
			if holds:
				return [1.0 if data.yes else 0.0, false]
			if may:
				return [MARK, false] if data.yes else [1.0, true]
			return [0.0 if data.yes else 1.0, false]
	return [0.0, false]


## All of a Seer's readings together, over who their one Red Herring may be.
func _seer_told(cards: Array, d: Dictionary, marked: int, demon: int) -> float:
	var total := 0.0
	var n := 0
	for herring in range(0, 10):
		if herring == SEER or herring in evil:
			continue
		n += 1
		var w := 1.0
		for c in cards:
			var pair: Array = c.raw.pair
			var yes: float = 1.0 if _demon_on(d, demon, c.night) in pair or herring in pair else (MARK if marked in pair else 0.0)
			w *= yes if c.raw.yes else 1.0 - yes
		total += w
	return total / n


## [weight, whether only its being possible is to be compared].
func _expected(cards: Array, hangings: Array, world: Dictionary, kind: String) -> Array:
	var demon: int = world.demon
	var seer: Array = cards.filter(func(c): return c.who == SEER and not SEER in evil and SEER != deluded)
	var rest: Array = cards.filter(func(c): return c.who != SEER)
	var odds: Dictionary = {}   # whom today's Demon followed (-1: nobody) -> how many deals
	var best: Dictionary = {}
	var loose := false
	for d in _deals(hangings, demon, kind):
		var past: int = -1 if d.since < 0 else int(d.first)
		odds[past] = int(odds.get(past, 0)) + 1
		for spare in SPARE + evil.filter(func(p): return READER.has(p) and p > 2).map(func(p): return READER[p]):
			var w: float = d.odd
			if not hall.is_empty() and hall.filter(func(x): return x in _gifts(spare)).size() != 1:
				continue
			for c in rest:
				var t: Array = _told(c, d, world, demon, spare)
				w *= t[0]
				loose = loose or (t[1] and t[0] > 0.0)
			if w > 0.0:
				var s: float = _seer_told(seer, d, world.marked, demon)
				best[past] = maxf(float(best.get(past, 0.0)), w * s)
	var sum := 0.0
	var all := 0.0
	for past in best:
		sum += odds[past] * best[past]
		all += odds[past]
	return [sum / all if all > 0.0 else 0.0, loose]


## How likely an Archivist is to name a Minion's part over a Marked soul, against naming it over the Minion who holds it (sim/roles/archivist.gd). The
## Marked joins the `n` Minions to be picked from when they register as evil. Picked, they're given a dealt Minion's part, any alike, 3 times in 4,
## and otherwise any part on the script.
func _misled(dealt: bool, n: int) -> float:
	var real: float = float(Tuning.Roles.ARCHIVIST.marked_real_role_chance)
	var over_marked: float = MARK / (n + 1) * ((real / n if dealt else 0.0) + (1.0 - real) / kinds.size())
	var over_minion: float = (1.0 - MARK) / n + MARK / (n + 1)
	return over_marked / over_minion


## The good gifts in play: everyone good who has said what they are, and the one who hasn't.
func _gifts(spare: String) -> Array:
	return READER.keys().filter(func(p): return not p in evil).map(func(p): return READER[p]) + ([] if OTHER in evil else [spare])


func _pick(from: Array):
	return from[rng.randi_range(0, from.size() - 1)]


## Readings for one case: some true of a deal picked at random, some made up, on nights before and after the hangings.
func _readings(hangings: Array, world: Dictionary, kind: String, deal: Dictionary) -> Array:
	var spare: String = _pick(SPARE)
	var out: Array = []
	var add := func(who: int, night: int, raw: Dictionary): out.append({"who": who, "night": night, "raw": raw})
	for who in [SEER, SEER, GRAVE, GRAVE, ARCH, CHRON, REG, REG, CLERK]:
		if rng.randf() < 0.5:
			continue
		for attempt in 12:
			var night: int = 0
			var raw: Dictionary = {}
			var a: int = _pick([0, 0, 1, 1, 2, 3, 4, 8, 9, 9])
			var b: int = _pick([0, 1, 2, 5, 6, 9, 9])
			if a == b or a == who or b == who:
				continue
			match who:
				SEER:
					night = rng.randi_range(0, 3)
					raw = {"pair": [a, b], "yes": rng.randf() < 0.6}
				GRAVE:
					if hangings.is_empty():
						break
					var h: Array = _pick(hangings)
					night = h[1]
					raw = {"executed": h[0], "role": _pick(kinds + [kind, kind, _part(deal, h[0], spare)])}
				ARCH:
					raw = {"pair": [a, b], "role": _pick(kinds + ["scion", "scion"])}
				CHRON:
					night = 2
					raw = {"trio": [a, b, int(world.holder)]}
					if raw.trio.any(func(p): return raw.trio.count(p) > 1) or CHRON in raw.trio:
						continue
				REG:
					night = rng.randi_range(1, 3)
					raw = {"roles": [_pick(["scion", "scion", "poisoner"]), "martyr", _pick(["seer", "medium"])], "target": a, "yes": rng.randf() < 0.6}
				CLERK:
					raw = {"pair": [a, b], "role": _pick(["seer", "martyr", "warden"])}
			var c: Dictionary = {"who": who, "night": night, "raw": raw}
			var true_here: bool = _seer_told([c], deal, world.marked, world.demon) > 0.0 if who == SEER else _told(c, deal, world, world.demon, spare)[0] > 0.0
			if out.any(func(o): return o.who == who and o.night == night) or (who == REG and out.any(func(o): return o.who == REG and o.raw.roles != raw.roles)):
				continue
			if true_here or rng.randf() < 0.1:
				add.call(who, night, raw)
				break
	return out


func _run() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		s.minions = ["poisoner", "changeling", "scion", "maniac"]
		s.forced = ["seer"]
		return s
	var f: Dictionary = Seeds.search(1, func(g):
		for l in g.w.living_good():
			if g._workshop_plans.get(l.id + ":good", {}).has("prepared"):
				return {"l": l.id}
		return {}, 10, Seeds.SEEDS_FROM, 30, script)
	check(not f.is_empty(), "a real town of ten with the Scion on its script")
	if f.is_empty():
		return
	var base: Dictionary = f.g._workshop_plans[f.l + ":good"].prepared.view.duplicate(true)
	base.world_options["identities"] = true
	base.world_options["roles"] = true
	base.day = 4
	base.cards = []
	for r in READER.values() + ["martyr", "warden", "monitor", "medium", "augur", "surveyor"]:
		if not r in base.script_town:
			base.script_town.append(r)
	var ids: Array = base.people.map(func(p): return str(p.id))
	var asked := 0
	var risen := 0
	for n in cases * 2:
		# Three evil and the hangings above; then four evil, or three with one of them bluffing a gift, and up to three hangings.
		evil = [0, 1, 2] if n < cases else _pick([[0, 1, 2, 9], [0, 1, SEER], [0, 1, GRAVE], [0, 1, ARCH], [0, 1, CHRON], [0, 1, REG]])
		kinds = _pick([["poisoner", "changeling", "scion", "maniac"], ["poisoner", "changeling", "scion", "revenant"]])
		hall = _pick([[], [], ["martyr", "medium"], ["warden", "monitor"], ["seer", "augur"], ["martyr", "gravedigger"]])
		var hangings: Array = _pick(HANGINGS)
		if n >= cases:
			hangings = []
			var left: Array = evil + [CLERK]
			for day in [1, 2, 3]:
				if rng.randf() < 0.6:
					hangings.append([left.pop_at(rng.randi_range(0, left.size() - 1)), day])
		var kind: String = _pick(["demon", "vindictus"])
		var alive: Array = evil.filter(func(e): return not hangings.any(func(h): return h[0] == e))
		var holder: int = _pick([OTHER, OTHER, SEER, CLERK, ARCH].filter(func(p): return not p in evil))
		var burden: String = _pick(["marked", "marked", "unrequited", "unrequited", "delusional"])
		var is_marked: bool = burden == "marked"
		deluded = holder if burden == "delusional" else -1
		var towns: Array = []
		for demon in alive:
			towns.append({"evil": evil.reduce(func(m, e): return m | (1 << e), 0), "demon": demon, "marked": holder if is_marked else -1, "modifier": burden, "holders": 1 << holder, "holder": holder})
		if towns.is_empty():
			continue   # all the evil hanged: no case
		var truth: Dictionary = _pick(towns)
		var deals: Array = _deals(hangings, truth.demon, kind)
		if deals.is_empty():
			continue
		var past: int = _pick([0, 1])   # as often one where the Scion rose, where there is one
		var some: Array = deals.filter(func(d): return (d.since >= 0) == (past == 1))
		var cards: Array = _readings(hangings, truth, kind, _pick(some if not some.is_empty() else deals))
		if cards.size() < 2:
			continue
		var v: Dictionary = base.duplicate(true)
		v["script_demons"] = [kind]
		v["script_minions"] = kinds.duplicate()
		v.timeline = History.from_events(hangings.map(func(h): return {"kind": "execution", "subjects": [ids[h[0]]], "at": {"day": h[1], "phase": "evening"}, "by": ""}))
		var held: Array = range(cards.size()).map(func(i): return _card(cards[i], ids, "r%d" % i))
		for who in READER:   # everyone but 9 has said what they are
			if who == 2 and 2 in evil:
				continue
			held.append({"id": "c%d" % who, "fact_id": "c%d" % who, "kind": "claim", "source": ids[who], "subject": ids[who], "role": READER[who], "data": {}, "observed_at": {"day": 1, "phase": "evening"}, "text": "c"})
		if not hall.is_empty():
			held.append({"id": "hall", "fact_id": "hall", "kind": "town_hall", "source": "town", "subject": "", "subjects": [], "role": "", "data": {"roles": hall.duplicate()}, "observed_at": {"day": 1, "phase": "morning"}, "text": "h"})
		Caches.clear_all()
		var fits: PackedFloat64Array = Roles.fits_weights(v, towns, held, {}, {}, true)
		for t in towns.size():
			if LATE_YES_KNOWN and cards.any(func(c): return c.who == REG and c.raw.yes and c.raw.target == towns[t].demon and hangings.any(func(h): return h[0] in evil and h[1] <= c.night)):
				continue
			if HALL_NO_KNOWN and cards.any(func(c): return c.who == REG and c.raw.has("roles") and hall.any(func(x): return x in c.raw.roles)):
				continue
			var want: Array = _expected(cards, hangings, towns[t], kind)
			var got: float = fits[t] if held.all(func(c): return c.kind != "report" or ids.find(c.source) in evil or (ids.find(c.source) == deluded and c.role != "registrar") or Solver._report_holds(v, towns[t], c, {})) else 0.0
			asked += 1
			risen += 1 if hangings.any(func(h): return h[0] in evil) else 0
			for w in cards.map(func(c): return READER[c.who]):
				tally[w] = int(tally.get(w, 0)) + 1
			var what: String = ""
			if (want[0] > 0.0) != (got > 0.0):
				what = "ruled out, though it could be" if want[0] > 0.0 else "allowed, though it can't be"
			elif not want[1] and absf(want[0] - got) > 1e-6:
				what = "counts for too much" if got > want[0] else "counts for too little"
			if what != "":
				if not mismatches.has(what):
					mismatches[what] = []
				mismatches[what].append("%s %.4f, not %.4f: evil %s of %s, hall %s, hanged %s, %s, Demon now %d, %s %d; %s" % [what, got, want[0], evil, kinds[3], hall, hangings, kind, towns[t].demon, towns[t].modifier, holder,
					cards.map(func(c): return "%s n%d %s" % [READER[c.who], c.night, c.raw])])
	print("  %d towns asked about, %d after an evil hanging; readings in them: %s" % [asked, risen, tally])
	check(asked >= cases and risen >= cases / 2 and tally.size() == 6, "enough towns, with every kind of reading")
	for what in ["ruled out, though it could be", "allowed, though it can't be", "counts for too much", "counts for too little"]:
		var those: Array = mismatches.get(what, [])
		those.sort_custom(func(a, b): return a.length() < b.length())
		check(those.is_empty(), "no town %s (%d of %d)" % [what, those.size(), asked])
		for line in those.slice(0, 5):
			print("    " + line)


func _card(c: Dictionary, ids: Array, id: String) -> Dictionary:
	var data: Dictionary = c.raw.duplicate(true)
	for k in ["pair", "trio"]:
		if data.has(k):
			data[k] = data[k].map(func(p): return ids[p])
	for k in ["executed", "target"]:
		if data.has(k):
			data[k] = ids[data[k]]
	return {"id": id, "fact_id": id, "kind": "report", "source": ids[c.who], "role": READER[c.who], "data": data, "night": c.night, "subject": "", "subjects": [],
		"observed_at": {"day": c.night, "phase": "night"}, "reported_at": {"day": 4, "phase": "evening"}, "text": id}
