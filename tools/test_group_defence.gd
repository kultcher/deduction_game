## "It's another of us" (BACKLOG, 89077 Coroner finding 1; Michael, Nov 17): the pair
## defence ("it's the other one") for a reading over a group. A nominee named by a count
## over a group, a role found within one, a Chronicler's three or a Surveyor's mixed block
## says it's one of the others, naming them when there are one or two, never shielding a
## teammate by name. Setup as test_playtest_23973.
extends SceneTree
const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const MindDefence = preload("res://sim/mind_defence.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	_named_small_group()
	_unnamed_large_group()
	_surveyor_block()
	_evil_shields_no_teammate()
	_trusts_the_others()
	_not_for_full_counts_or_relayed_lists()
	_augur_place()
	print("Group defence: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _game():
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(7350, 10)
	g.w.day = 4
	for n in g.w.npcs:
		for listener in [n, n.shadow]:
			if listener == null:
				continue
			listener.info_log = []
			listener.ledger = {}
			listener.beliefs = []
			listener.known_claims = {}
			listener.cleared = {}
			listener.traits.confidence = 0.5
			for id in listener.suspicion:
				listener.suspicion[id] = 0.1
			Mind.refresh_beliefs(g.w, listener, " (clean)")
	return g

## Only `people` live on `blk`, one of the deal's real blocks (Content.BLOCKS): town cards are
## built from current homes, so an unknown block breaks them (Bailiff, Dec 16).
func _reside(g, people: Array, blk: String, src) -> void:
	for x in g.w.npcs:
		if x.home_block == blk and not (x in people):
			x.home_block = "docks" if blk != "docks" else "market"
	for x in people:
		x.home_block = blk
	if src.home_block == blk:
		src.home_block = "market"

func _said(r: Dictionary) -> Array:
	return r.get("lines", []).map(func(l): return str(l.get("statement", l.get("text", ""))) if l is Dictionary else str(l))

## `source` tells a reading of `role` with `data`; `d` defends. Others in the group are
## suspected 0.5 by d, the source 0.3, unless `susp_others` says otherwise.
func _defend(g, source, d, role: String, data: Dictionary, susp_others: float = 0.5) -> Dictionary:
	var w = g.w
	d.secret = {}
	source.role = role
	source.claimed_role = role
	source.claim_public = true
	var reading = {"day": 1, "role": role, "data": data, "text": "A reading", "shared": true}
	source.info_log = [reading]
	Mind.apply_info(w, source, source, reading, 1.0)
	for x in w.npcs:
		if x != d and x != source:
			d.suspicion[x.id] = susp_others
	d.suspicion[source.id] = 0.3
	# The nomination's case cites the reading, as a told card does in play.
	return Mind.defend_self(w, d, source.id, [MindMeeting.info_fact(w, source, reading)])

func _named_small_group() -> void:
	var g = _game()
	var goods: Array = g.w.living_good()
	var src = goods[0]
	var d = goods[1]
	var a = goods[2]
	var b = goods[3]
	_reside(g, [d, a, b], "hill", src)
	var r: Dictionary = _defend(g, src, d, "dowser", {"group": [d.id, a.id, b.id], "yes": true, "block": "hill"})
	var said: Array = _said(r)
	_check("group_other" in r.get("moves", []), "a Dowser count over three: 'it's another of us' (%s)" % str(said))
	_check(said.any(func(s): return a.name in s and b.name in s and "isn't me" in s), "naming the two others (%s)" % str(said))
	_check(not ("lying" in r.get("moves", [])) and not ("misled" in r.get("moves", [])), "and not also calling the reading wrong")

func _unnamed_large_group() -> void:
	var g = _game()
	var goods: Array = g.w.living_good()
	var src = goods[0]
	var d = goods[1]
	_reside(g, [d, goods[2], goods[3], goods[4]], "hill", src)
	var grp: Array = [d.id, goods[2].id, goods[3].id, goods[4].id]
	var r: Dictionary = _defend(g, src, d, "dowser", {"group": grp, "yes": true, "block": "hill"})
	var said: Array = _said(r)
	_check("group_other" in r.get("moves", []), "a count over four: still another of us (%s)" % str(said))
	_check(said.any(func(s): return "among the rest" in s) and not said.any(func(s): return goods[2].name in s), "without naming three people (%s)" % str(said))

func _surveyor_block() -> void:
	var g = _game()
	var w = g.w
	var goods: Array = w.living_good()
	var src = goods[0]
	var d = goods[1]
	var mate = goods[2]
	for x in w.npcs:
		if x != d and x != mate and x.home_block == "hill":
			x.home_block = "docks" if src.home_block != "docks" else "market"
	d.home_block = "hill"
	mate.home_block = "hill"
	var r: Dictionary = _defend(g, src, d, "surveyor", {"block": "hill", "same": false})
	var said: Array = _said(r)
	_check("group_other" in r.get("moves", []), "a Surveyor's mixed block of two: another of us (89077) (%s)" % str(said))
	_check(said.any(func(s): return mate.name in s), "naming the other resident (%s)" % str(said))

func _evil_shields_no_teammate() -> void:
	var g = _game()
	var w = g.w
	var evil: Array = w.evil_team()
	if evil.size() < 2:
		_check(false, "the deal has two evil")
		return
	var d = evil[0]
	var mate = evil[1]
	var goods: Array = w.living_good()
	var src = goods[0]
	var good_one = goods[1]
	_reside(g, [d, mate, good_one], "hill", src)
	var r: Dictionary = _defend(g, src, d, "dowser", {"group": [d.id, mate.id, good_one.id], "yes": true, "block": "hill"})
	var said: Array = _said(r)
	_check("group_other" in r.get("moves", []), "an evil nominee also says another of us (%s)" % str(said))
	_check(not said.any(func(s): return mate.name in s), "but never names its teammate (%s)" % str(said))
	# Every lie has a logged reason (Michael, Dec 7; A7, seed 100041): the deflection is logged as one.
	var lies: Array = w.dlog.entries.filter(func(e): return e.get("type", "") == "think" and str(e.get("actor", "")) == d.id and e.get("data", {}).get("lie", false) and e.get("data", {}).get("move", "") == "group_other")
	_check(not lies.is_empty() and str(lies[-1].get("reason", "")).contains(src.name), "and logs it as a lie, with its reason (%s)" % str(lies.map(func(e): return e.get("reason", ""))))
	# A good defender's "another of us" is no lie, and isn't logged as one.
	var g2 = _game()
	var w2 = g2.w
	var goods2: Array = w2.living_good()
	var gd = goods2[1]
	_reside(g2, [gd, goods2[2], goods2[3]], "hill", goods2[0])
	_defend(g2, goods2[0], gd, "dowser", {"group": [gd.id, goods2[2].id, goods2[3].id], "yes": true, "block": "hill"})
	_check(not w2.dlog.entries.any(func(e): return str(e.get("actor", "")) == gd.id and e.get("data", {}).get("lie", false) and e.get("data", {}).get("move", "") == "group_other"), "a good defender's 'another of us' isn't logged as a lie")

func _trusts_the_others() -> void:
	var g = _game()
	var goods: Array = g.w.living_good()
	var src = goods[0]
	var d = goods[1]
	_reside(g, [d, goods[2], goods[3]], "hill", src)
	var r: Dictionary = _defend(g, src, d, "dowser", {"group": [d.id, goods[2].id, goods[3].id], "yes": true, "block": "hill"}, 0.05)
	_check(not ("group_other" in r.get("moves", [])), "suspecting the source more than anyone in the group: no 'another of us' (%s)" % str(_said(r)))


## Codex on #249: a count as large as the group implicates the nominee too; a Medium's
## relayed Night Watch list is still a list of sightings.
func _not_for_full_counts_or_relayed_lists() -> void:
	var g = _game()
	var w = g.w
	var goods: Array = w.living_good()
	var d = goods[1]
	var a = goods[2]
	var b = goods[3]
	var full: Dictionary = {"role": "dowser", "data": {"group": [d.id, a.id], "yes": true, "block": "hill"}}
	_check(not (d.id in MindDefence._reading_group(w, full)), "two evil among two: no 'another of us'")
	var part: Dictionary = {"role": "dowser", "data": {"group": [d.id, a.id, b.id], "yes": true, "block": "hill"}}
	_check(d.id in MindDefence._reading_group(w, part), "two evil among three: still a group")
	var watch: Dictionary = {"role": "nightwatch", "day": 1, "data": {"block": "hill", "who": d.id, "out": true}}
	var relayed: Dictionary = {"role": "medium", "data": {"item": {"type": "reading", "entry": watch}}}
	_check(MindDefence._reading_group(w, relayed).is_empty(), "a Medium's relayed Night Watch report isn't a group")
	var relayed_count: Dictionary = {"role": "medium", "data": {"item": {"type": "reading", "entry": part}}}
	_check(d.id in MindDefence._reading_group(w, relayed_count), "a relayed Dowser count is")

## An Augur's Hot at a place: "check the other who was there" before "they're lying"
## (Michael, Nov 29; playtest 94541). Who was there is the town's daytime whereabouts.
func _augur_place() -> void:
	var C = preload("res://sim/content.gd")
	for level in ["hot", "warm", "cold"]:
		for evil_d in [false, true]:
			var g = _game()
			var w = g.w
			var goods: Array = w.living_good()
			var src = goods[0]
			var d = w.evil_team()[0] if evil_d else goods[1]
			var other = goods[2]
			var loc: String = C.LOCATIONS.keys()[0]
			var tk: String = w.time_key(1, C.MORNING)
			for x in w.npcs:
				x.history[tk] = "home:" + x.home_block
			for x in [src, d, other]:
				x.history[tk] = loc
			var r: Dictionary = _defend(g, src, d, "augur", {"level": level, "phase": C.MORNING, "loc": loc})
			var said: Array = _said(r)
			var who: String = "an evil defender" if evil_d else "a good defender"
			# After a Hot only (Michael, Dec 23; augur.md Part 3 #3): a Warm may come from the Demon being elsewhere on the block.
			if level != "hot":
				_check(not ("group_other" in r.get("moves", [])), "a %s Augur reading points at nobody in the building: no 'another of us' (%s)" % [level.capitalize(), who])
			else:
				_check("group_other" in r.get("moves", []) and said.any(func(t): return other.name in t and "isn't me" in t) and not said.any(func(t): return src.name + " is lying" in t),
					"an Augur %s at a place %s shared with one other: look at them, not 'they're lying' (%s)" % [level, who, str(said)])

