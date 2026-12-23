## Someone who has admitted being out on a night never calls a Night Watch list showing that outing
## false (playtest 84166; Michael, Dec 22: Nisha owned up to a walk to Fenwick's door, then said Jory
## had made his list up). Good and evil alike. A list of another night can still be disputed.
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
	print("Owned outing defence: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A defender accused on the watcher's lists for `nights`, having admitted being out on `owned`.
func _defend(evil: bool, nights: Array, owned: Array) -> Dictionary:
	var found: Dictionary = Seeds.search_deal(func(dg):
		var watches: Array = dg.w.living_good().filter(func(n): return n.role == "nightwatch")
		var homes: Array = dg.w.living_good().filter(func(n): return not C.ROLES[n.role].get("night_walk", false) and n.secret_mod == "" and n.home_block != "docks")
		if watches.is_empty() or homes.is_empty() or dg.w.minion() == null:
			return {}
		return {"watch": watches[0].id, "good": homes[0].id}, 10)
	check(not found.is_empty(), "a deal with a real Night Watch, a good soul at home and a Minion (setup only)")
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
	Seeds.inject_claim(watch, "nightwatch")
	var d = w.minion() if evil else w.by_id[found.good]
	if not evil and not owned.is_empty():
		Seeds.make_unrequited(w, d, "docks")
	d.traits["confidence"] = 0.9  # the voice that calls the reader a liar
	var spoken: Array = []
	for nd in nights:
		var e: Dictionary = {"day": nd, "role": "nightwatch", "data": {"block": "docks", "seen": [d.id]}, "true": not evil or nd in owned,
			"text": "I watched the Docks: I saw %s out" % d.name, "shared": true}
		watch.info_log.append(e)
		d.history[w.time_key(nd, C.NIGHT)] = "night:docks" if nd in owned else "home:" + d.home_block
		for l in w.living():
			if l != watch:
				Mind.apply_info(w, l, watch, e, 0.8)
		spoken.append({"kind": "info", "source": watch.id, "subject": [d.id], "role": "nightwatch", "data": e.data, "day": nd, "text": e.text})
	for nd in owned:
		Press._own_night_account(w, d, nd, "docks")
	var res: Dictionary = Mind.defend_self(w, d, watch.id, spoken)
	res["text"] = " ".join(PackedStringArray(res.lines.map(func(l): return str(l.get("text", "")))))
	res["g"] = g
	return res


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
	check(not MindDefence.owns_outing_in(d, list) and not MindDefence.owns_outing_in(d, relay), "nothing admitted, nothing owned")
	d.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "home": true}}
	check(not MindDefence.owns_outing_in(d, list), "a home alibi owns nothing")
	d.dialogue_memory["night_accounts"] = {"1": {"kind": "secret", "owner": d.id}}
	check(MindDefence.owns_outing_in(d, list) and MindDefence.owns_outing_in(d, relay), "a confession for that night owns the list, relayed or not")
	d.dialogue_memory["night_accounts"] = {"2": {"kind": "secret", "owner": d.id}}
	check(not MindDefence.owns_outing_in(d, list) and not MindDefence.owns_outing_in(d, relay), "one for another night doesn't")
