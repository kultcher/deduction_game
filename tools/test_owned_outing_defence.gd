## Someone who has admitted being out on a night never calls a Night Watch list showing that outing
## false (playtest 84166; Michael, Dec 22: Nisha owned up to a walk to Fenwick's door, then said Jory
## had made his list up). Good and evil alike. A routine walk it has owned (a gift that walks every night, an
## Unrequited love) explains every night it could have walked. A gift that walks only on some nights (the
## Sexton's) explains the night it owned, and the denial of another names that night.
## The deal is a real one with a good Night Watch, a good soul whose gift stays home, and a Minion, found
## by setup alone. The watcher's lists, where the defender was and what it has admitted are placed
## directly, so each case differs in one thing only; a good soul really out holds an Unrequited love.
##   godot --headless --path . --script res://tools/test_owned_outing_defence.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const MindDefence = preload("res://sim/mind_defence.gd")
const Press = preload("res://sim/mind_press.gd")
const C = preload("res://sim/content.gd")
const Burdens = preload("res://sim/burdens.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


func _init() -> void:
	for evil in [false, true]:
		_case(evil)
	_relay()
	_wakeman()
	_not_yet_admitted()
	_routine()
	print("Owned outing defence: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A defender accused on the watcher's lists for `nights`, having admitted being out on `owned`. `really_out`: the
## nights it was out, admitted or not. `watcher`: the gift that names it, a Night Watch or a Wakeman.
func _defend(evil: bool, nights: Array, owned: Array, claim: String = "", home: Array = [], unrequited: bool = false, really_out: Array = owned, watcher: String = "nightwatch") -> Dictionary:
	var found: Dictionary = Seeds.search_deal(func(dg):
		var watches: Array = dg.w.living_good().filter(func(n): return n.role == watcher)
		var homes: Array = dg.w.living_good().filter(func(n): return not C.ROLES[n.role].get("night_walk", false) and n.secret_mod == "" and n.home_block != "docks")
		if watches.is_empty() or homes.is_empty() or dg.w.minion() == null:
			return {}
		return {"watch": watches[0].id, "good": homes[0].id}, 10, Seeds.SEEDS_FROM, 400, _dealt_from.bind(watcher) if watcher != "nightwatch" else null)
	check(not found.is_empty(), "a deal with a real %s, a good soul at home and a Minion (setup only)" % C.role_name(watcher))
	if found.is_empty():
		return {"moves": [], "lines": [], "text": ""}
	var g = found.g
	var w = g.w
	w.day = 3
	for n in w.npcs:
		for m in [n, n.shadow]:
			if m != null:
				m.info_log = []
				m.ledger = {}
				m.beliefs = []
				m.known_claims = {}
	var watch = w.by_id[found.watch]
	Seeds.inject_claim(watch, watcher)
	var d = w.minion() if evil else w.by_id[found.good]
	if not evil and not really_out.is_empty():
		Seeds.make_unrequited(w, d, "docks")
	d.traits["confidence"] = 0.9  # the voice that calls the reader a liar
	var spoken: Array = []
	for nd in nights:
		var e: Dictionary = {"day": nd, "role": watcher, "data": {"block": "docks", "seen": [d.id]} if watcher == "nightwatch" else {"block": "docks", "who": d.id, "out": true}, "true": not evil or nd in really_out,
			"text": "I watched the Docks: I saw %s out" % d.name, "shared": true}
		watch.info_log.append(e)
		d.history[w.time_key(nd, C.NIGHT)] = "night:docks" if nd in really_out else "home:" + d.home_block
		for l in w.living():
			if l != watch:
				Mind.apply_info(w, l, watch, e, 0.8)
		spoken.append({"kind": "info", "source": watch.id, "subject": [d.id], "role": watcher, "data": e.data, "day": nd, "text": e.text})
	for nd in owned:
		Press._own_night_account(w, d, nd, "docks")
	if claim != "":
		w.evil_plan["bluffs"][d.id] = claim
		Seeds.inject_claim(d, claim)
	if unrequited:
		Burdens.claim(w, d, "unrequited", true, "placed by the test")
	for nd in home:
		var accts: Dictionary = d.dialogue_memory.get("night_accounts", {})
		accts[str(nd)] = {"kind": "alibi", "home": true, "day": nd}
		d.dialogue_memory["night_accounts"] = accts
	var res: Dictionary = Mind.defend_self(w, d, watch.id, spoken)
	res["text"] = " ".join(PackedStringArray(res.lines.map(func(l): return str(l.get("text", "")))))
	res["statement"] = " ".join(PackedStringArray(res.lines.map(func(l): return str(l.get("statement", "")))))   # before anyone's own wording
	res["g"] = g
	return res


## The Default script with `watcher`, an experimental gift, in the Night Watch's place.
static func _dealt_from(watcher: String):
	var s = ScriptDef.default_script()
	s.town = s.town.map(func(r): return watcher if r == "nightwatch" else r)
	s.forced = [watcher]
	return s


## Really out, and not yet admitted: a good soul says the watcher saw true, whichever gift saw it (Beadle on #1408).
## At home, it doesn't.
func _not_yet_admitted() -> void:
	for watcher in ["nightwatch", "wakeman"]:
		var who: String = C.role_name(watcher)
		var res: Dictionary = _defend(false, [1], [], "", [], false, [1], watcher)
		check("saw true" in res.statement and not "lying" in res.moves and not "misled" in res.moves, "%s, really out and not yet admitted: it says they saw true (%s: %s)" % [who, str(res.moves), res.text])
		res = _defend(false, [1], [], "", [], false, [], watcher)
		check(not "saw true" in res.statement, "%s, at home: it doesn't (%s: %s)" % [who, str(res.moves), res.text])


func _case(evil: bool) -> void:
	var tag: String = "evil" if evil else "good"
	var res: Dictionary = _defend(evil, [1], [])
	check("lying" in res.moves or "misled" in res.moves or "dispute_night" in res.moves, "%s, nothing admitted: it answers the list (%s: %s)" % [tag, str(res.moves), res.text])
	res = _defend(evil, [1], [1])
	check(not "lying" in res.moves and not "misled" in res.moves, "%s, the outing admitted: it doesn't call the list false (%s: %s)" % [tag, str(res.moves), res.text])
	check(not "desperation" in res.moves, "%s: nor pleads that it doesn't know what's going on" % tag)


## A Medium's relay of the list is read as the list.
func _relay() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(7350, 10)
	var d = g.w.living_good()[0]
	var list: Dictionary = {"day": 1, "role": "nightwatch", "data": {"block": "docks", "seen": [d.id]}}
	var relay: Dictionary = {"day": 2, "role": "medium", "data": {"item": {"type": "reading", "entry": list}}}
	check(not MindDefence.outing_explained(g.w, d, list) and not MindDefence.outing_explained(g.w, d, relay), "nothing admitted, nothing owned")
	d.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "home": true}}
	check(not MindDefence.outing_explained(g.w, d, list), "a home alibi owns nothing")
	d.dialogue_memory["night_accounts"] = {"1": {"kind": "secret", "owner": d.id}}
	check(MindDefence.outing_explained(g.w, d, list) and MindDefence.outing_explained(g.w, d, relay), "a confession for that night owns the list, relayed or not")
	d.dialogue_memory["night_accounts"] = {"2": {"kind": "secret", "owner": d.id}}
	check(not MindDefence.outing_explained(g.w, d, list) and not MindDefence.outing_explained(g.w, d, relay), "one for another night doesn't")


## A Wakeman's word that it saw someone out is a sighting of them, as the list is (stand-in review of #1408); its word
## that it didn't see them owns nothing.
func _wakeman() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(7350, 10)
	var d = g.w.living_good()[0]
	var word := func(out: bool) -> Dictionary: return {"day": 1, "role": "wakeman", "data": {"block": "docks", "who": d.id, "out": out}}
	check(not MindDefence.outing_explained(g.w, d, word.call(true)), "a Wakeman's sighting, nothing admitted: nothing owned")
	d.dialogue_memory["night_accounts"] = {"1": {"kind": "secret", "owner": d.id}}
	check(MindDefence.outing_explained(g.w, d, word.call(true)) and MindDefence.outing_explained(g.w, d, {"day": 2, "role": "medium", "data": {"item": {"type": "reading", "entry": word.call(true)}}}), "a confession for that night owns it, relayed or not")
	check(not MindDefence.outing_explained(g.w, d, word.call(false)), "\"I didn't see them\" needs no explaining")


## What an owned routine explains, and what a gift out only on some nights doesn't.
func _routine() -> void:
	var list := func(d, nd: int) -> Dictionary: return {"day": nd, "role": "nightwatch", "data": {"block": "docks", "seen": [d.id]}}
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(7350, 10)
	var w = g.w
	w.day = 4
	var d = w.minion()
	for c in [["lamplighter", 0, true], ["nightwatch", 0, true], ["confessor", 0, false], ["confessor", 1, true], ["medium", 1, false], ["sexton", 1, false], ["clerk", 1, false]]:
		Seeds.inject_claim(d, c[0])
		check(MindDefence.outing_explained(w, d, list.call(d, c[1])) == c[2], "a claimed %s %s night %d" % [C.role_name(c[0]), "explains" if c[2] else "doesn't explain", c[1]])
	check(not MindDefence.outing_explained(w, d, {"day": 1, "role": "seer", "data": {"pair": [d.id, "x"], "yes": true}}), "a reading that calls it evil is never explained away")
	d.claimed_role = ""
	d.claim_public = false
	Burdens.claim(w, d, "unrequited", true, "placed by the test")
	check(range(0, 4).all(func(nd): return MindDefence.outing_explained(w, d, list.call(d, nd))), "an Unrequited love explains every night, the one before the player arrived too")
	# In the defence itself.
	var res: Dictionary = _defend(true, [2], [1], "", [2], true)
	check(not "lying" in res.moves and not "misled" in res.moves, "the Unrequited who said it was home on another night drops that denial (%s: %s)" % [str(res.moves), res.text])
	res = _defend(true, [2], [1], "sexton", [2])
	check("lying" in res.moves and ("last night" in res.text or "second night" in res.text), "the Sexton out only on its toll night denies another, by name (%s: %s)" % [str(res.moves), res.text])
	res = _defend(true, [0], [1], "sexton", [0])
	check("the night before the Demonologist arrived" in res.text, "before the town, the first of the nights is named without \"you\" (%s)" % res.text)
