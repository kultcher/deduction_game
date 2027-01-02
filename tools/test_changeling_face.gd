## Whose face the Changeling wears (Michael, Jan 1; docs/roles/changeling.md, Part 3, rows 1 to 3):
##   - not someone who wouldn't look odd out at night, if it thinks of it: evil's other frame then, or the most suspected with no reason to be out;
##   - the Demon's, for one night, in about 1 game in 20 where the Demon claims a gift that walks;
##   - the Demon's on a Vindictus's dark night evil knows of, when the town suspects the Demon and it has claimed a gift that walks;
##   - and a Demon who meets itself has nothing to tell.
## A real deal found by its cast. Claims, the dark night and what people think are set here.
##   godot --headless --path . --script res://tools/test_changeling_face.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const ScriptDef = preload("res://sim/script_def.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run()
	print("Changeling's face: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Before the town. A good soul's claim of a gift it doesn't hold is meant to be wrong: the Changeling goes by what they claimed, and the three it
## chooses among, as dealt, hold gifts of their own. The game's good people hide behind a gift that stays home, and never one that walks.
func _claim(w, n, role: String) -> void:
	Seeds.inject_claim(n, role, true, "only what they claimed matters to whose face it picks, not what they hold")
	w.public_claims.append({"day": w.day, "who": n.id, "role": role})

func _run() -> void:
	var script := func():
		var s = ScriptDef.default_script()
		s.forced = ["changeling"]
		return s
	var f: Dictionary = Seeds.search(0, func(g):
		var cl = g.w.living_with_role("changeling")
		return {"cl": cl} if cl != null else {}, 10, Seeds.SEEDS_FROM, 40, script)
	check(not f.is_empty(), "a town with a Changeling (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var cl = f.cl
	var gift = C.role_def("changeling")
	var goods: Array = w.living_good()
	var a = goods[0]
	var b = goods[1]
	var c = goods[2]
	w.day = 2
	w.evil_plan["demon_frame"] = a.id
	w.evil_plan["scapegoat"] = b.id
	for n in w.npcs:
		n.claim_public = false
		n.claimed_role = ""
		n.known_claims = {}
		n.intel = {}
		for o in w.npcs:
			n.suspicion[o.id] = 0.3 if o == c else 0.05
	cl.traits["insight"] = 0.9

	# 1. A face that would look odd.
	check(gift.pick_face(w, cl).face == a.id, "it wears evil's Demon frame")
	_claim(w, a, "clerk")
	check(gift.pick_face(w, cl).face == a.id, "...who claims a gift that stays home")
	_claim(w, a, "lamplighter")
	check(gift.pick_face(w, cl).face == b.id, "once they claim the Lamplighter, it wears evil's other frame")
	_claim(w, b, "medium")
	check(gift.pick_face(w, cl).face == b.id, "a claimed Medium with nobody to visit yet still looks odd")
	_claim(w, b, "warden")
	check(gift.pick_face(w, cl).face == c.id, "with both explained, whoever the town suspects most")
	var keep: Dictionary = w.burden_claims.duplicate(true)
	w.burden_claims["unrequited"] = [c.id]
	check(gift.pick_face(w, cl).face == c.id, "nor does it know of an Unrequited love told to somebody else")
	w.burden_claims["unrequited:public"] = [c.id]
	check(not gift.pick_face(w, cl).face in [a.id, b.id, c.id], "but not someone who owns to an Unrequited love")
	w.burden_claims = keep
	cl.traits["insight"] = 0.0
	check(gift.pick_face(w, cl).face == a.id, "a dull one doesn't think of it")
	cl.traits["insight"] = 0.9
	for o in goods:
		_claim(w, o, "lamplighter")
	check(gift.pick_face(w, cl).face == a.id, "with everyone explained, it wears the Demon frame as ever")
	for o in goods:
		o.claim_public = false
		o.claimed_role = ""

	# 2. The Demon's, 1 game in 20.
	var demon = w.demon()
	var keep_seed: int = w.seed_value
	var worn := func(role: String) -> int:
		_claim(w, demon, role)
		var n: int = 0
		for s in range(2000):
			w.seed_value = s
			w.evil_plan.erase("demon_face_weighed")
			if gift.pick_face(w, cl).face == demon.id:
				n += 1
				if gift.pick_face(w, cl).face == demon.id:
					n += 100000   # only one night
		return n
	check(worn.call("clerk") == 0, "never while the Demon claims a gift that stays home")
	var times: int = worn.call("lamplighter")
	check(times > 70 and times < 130, "about 1 game in 20 once it claims one that walks, and for one night (%d of 2,000)" % times)
	w.seed_value = keep_seed
	w.evil_plan["demon_face_weighed"] = 1
	check(gift.pick_face(w, cl).face == a.id, "weighed once a game")

	# 3. A Vindictus's dark night.
	_claim(w, demon, "lamplighter")
	w.dark_nights[2] = {"demon": demon.id, "marked": false, "hanged": ""}
	check(gift.pick_face(w, cl).face == a.id, "a dark night, the Demon not suspected: as ever")
	for n in w.npcs:
		n.suspicion[demon.id] = 0.5
	demon.claim_public = false
	demon.claimed_role = ""
	check(gift.pick_face(w, cl).face == a.id, "the town suspecting the Demon, which has claimed nothing: as ever (Beadle on #1813)")
	Seeds.inject_claim(demon, "lamplighter", false)
	check(gift.pick_face(w, cl).face == a.id, "...or has named a gift that walks in private only")
	_claim(w, demon, "clerk")
	check(gift.pick_face(w, cl).face == a.id, "...or claims one that stays home")
	_claim(w, demon, "medium")
	check(gift.pick_face(w, cl).face == a.id, "...or the Medium, before the Demon has killed anybody")
	_claim(w, demon, "lamplighter")
	check(gift.pick_face(w, cl).face == demon.id, "once it has claimed one that walks, the Changeling wears its face")
	w.dark_nights[2].marked = true
	check(gift.pick_face(w, cl).face == a.id, "not on one evil doesn't know of, after a Marked soul's hanging")
	w.dark_nights[2].marked = false

	# 4. The Demon meets itself: nothing to tell. Others take it for the Demon.
	var met: int = 0
	var seen: int = 0
	for night in range(60):
		for n in w.npcs:
			n.beliefs = []
		w._night_movement("", "", null, "")
		if w.changeling_face != demon.id:
			continue
		w._night_sightings()
		met += demon.beliefs.filter(func(x): return str(x.get("kind", "")) == "own_face").size()
		for n in w.living_good():
			seen += n.beliefs.filter(func(x): return str(x.get("kind", "")) == "saw" and x.who == demon.id and str(x.get("really", "")) == cl.id).size()
	check(met == 0, "the Demon never comes away with a tale of its own face")
	check(seen > 0, "and good people see the Demon's face, that night of all nights (%d glimpses)" % seen)
