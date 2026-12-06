## The Changeling (docs/design/changeling.md; Michael, Dec 6): one stolen face a night on every
## block. The sim shows the face to whoever glimpses it and the real walker to a Vigil and the
## Monitor; the judge treats a glimpse as possibly the face, once a night, only on its scripts.
##   godot --headless --path . --script res://tools/test_changeling.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Activity = preload("res://workshop/live_activity.gd")
const History = preload("res://workshop/live_history.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const SolverBackend = preload("res://workshop/solver_backend.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	call_deferred("_main")

func _main() -> void:
	_sim()
	_judge()
	print("Changeling: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _case(seed_v: int) -> Game:
	var sc = ScriptDef.default_script()
	sc.minions.append("changeling")
	sc.forced = sc.forced + ["changeling"]
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, 10, sc)
	return g

func _sim() -> void:
	var g = _case(4242)
	var w = g.w
	var cl = w.living_with_role("changeling")
	check(cl != null, "a forced Changeling is dealt")
	if cl == null:
		return
	check(ScriptDef.status_of("changeling") == "experimental" and not "changeling" in ScriptDef.default_minions(), "it stays off the Default script")
	var faces: Dictionary = {}
	var named_self: int = 0
	var face_seen: int = 0
	var off_face: int = 0
	var vigil_block: String = cl.home_block
	for night in range(40):
		for n in w.npcs:
			n.beliefs = []
		w.player_vigil = vigil_block
		w._night_movement("", "", null, "")
		var tour: Array = w.night_walkers.filter(func(x): return x["id"] == cl.id)
		if night == 0:
			check(tour.size() == 1 and tour[0]["path"].size() == C.BLOCKS.size(), "it walks every block, once")
			check(w.changeling_face != "" and w.changeling_face != cl.id, "it wears someone else's face")
		w._night_sightings()
		faces[w.changeling_face] = true
		check(cl.id in w.player_vigil_seen, "a Vigil on its door sees the real walker") if night == 0 else null
		var others_out: bool = w.night_walkers.size() > 1
		for n in w.npcs:
			for b in n.beliefs:
				if str(b.get("kind", "")) != "saw":
					continue
				if b.who == cl.id:
					named_self += 1
				if b.who == w.changeling_face:
					face_seen += 1
				elif not others_out:
					off_face += 1
	check(named_self == 0, "nobody ever glimpses it as itself")
	check(face_seen > 0, "people glimpse the stolen face (%d in 40 nights)" % face_seen)
	check(off_face == 0, "alone on the streets, only the stolen face is seen")
	var sg: String = str(w.evil_plan.get("scapegoat", ""))
	check(sg == "" or not w.by_id[sg].alive or faces.has(sg), "it wears the scapegoat")
	var nw = C.role_def("nightwatch")
	check(w.night_face_of(cl.id) == w.changeling_face, "a Night Watch reads the face")
	check(w.night_face_of("nobody") == "nobody" and nw != null, "anyone else looks like themselves")


func _view(minions: Array) -> Dictionary:
	var homes: Dictionary = {"a": "docks", "b": "docks", "c": "market", "d": "market", "e": "hill", "f": "hill", "g": "square", "h": "square", "i": "square", "j": "docks"}
	var people: Array = []
	for id in homes:
		people.append({"id": id, "name": id, "home": homes[id]})
	return {"people": people, "cards": [], "evil_count": 3, "script_minions": minions, "timeline": History.from_events([])}

func _seen(who: String, by: String, block: String, night: int = 1) -> Dictionary:
	return {"id": "s-%s-%s-%s" % [who, by, block], "kind": "sighting", "source": by, "subject": who, "subjects": [who], "block": block, "night": night, "observed_at": {"day": night}}

## [good, minion, demon] for person `who` on these cards.
func _prof(view: Dictionary, cards: Array, who: String) -> Array:
	var ids: Array = view.people.map(func(p): return p.id)
	var env: Dictionary = Activity._pack_view_env(view, ids)
	var packed: Dictionary = Activity._pack_activity_cards(ids, env.homes, cards, {}, {}, {}, env.get("summon", []), env.get("face", {}))
	var raw: PackedFloat64Array = SolverBackend._bridge().LiveAllProfiles(false, env.homes, env.deaths, env.demon_events, false, 0, 0, packed.ints, packed.doubles)
	var b: int = ids.find(who) * 3
	return [raw[b], raw[b + 1], raw[b + 2]]

func _judge() -> void:
	var off: Dictionary = _view(["poisoner", "scion"])
	var on: Dictionary = _view(["poisoner", "changeling"])
	var card: Dictionary = _seen("a", "c", "hill")
	check(is_zero_approx(Activity.changeling_share(off)), "no Changeling on the script: no stolen faces")
	check(is_equal_approx(Activity.changeling_share(on), 1.0), "two minions from a list of two: certainly dealt")

	var p_off: Array = _prof(off, [card], "a")
	var p_on: Array = _prof(on, [card], "a")
	check(p_on[0] > p_off[0] * 1.5, "a good soul's glimpse may be the face (%.3f against %.3f)" % [p_on[0], p_off[0]])
	check(p_on[2] > p_off[2], "anyone's face may be stolen, the Demon's too (%.3f against %.3f)" % [p_on[2], p_off[2]])

	var one: Array = _prof(on, [card], "a")
	var two: Array = _prof(on, [card, _seen("a", "d", "hill")], "a")
	check(is_equal_approx(one[0], two[0]), "two witnesses to one face count once (%.4f, %.4f)" % [one[0], two[0]])
	var other_night: Array = _prof(on, [card, _seen("a", "d", "hill", 2)], "a")
	check(other_night[0] < one[0] * 0.6, "seen again on another night still adds up (%.4f, %.4f)" % [other_night[0], one[0]])

	var vigil: Dictionary = {"id": "v", "kind": "sighting", "source": "player", "subject": "a", "subjects": ["a"], "block": "docks", "night": 1, "complete": true, "excluded": ["a"], "observed_at": {"day": 1}}
	check(is_equal_approx(_prof(on, [vigil], "a")[0], _prof(off, [vigil], "a")[0]), "a Vigil isn't fooled")

	var firsthand: Array = [_seen("a", "c", "hill")]
	check(Activity._routes_cs(off, firsthand, {}, {}, false).nights["1"].forced_out.has("a"), "without one, a believed glimpse forces a night out")
	check(not Activity._routes_cs(on, firsthand, {}, {}, false).nights.get("1", {"forced_out": []}).forced_out.has("a"), "with one, it doesn't")

	var nights: Dictionary = {"1": Tuning.Workshop.OWN_ERR}
	var lied_off: Dictionary = off.duplicate()
	lied_off["own_home"] = {"self": "a", "block": "docks", "nights": nights}
	var lied_on: Dictionary = on.duplicate()
	lied_on["own_home"] = {"self": "a", "block": "docks", "nights": nights}
	check(is_zero_approx(SourceDoubt.innocent_share_of_claim(lied_off, card, "a")), "a lie about me stays a lie off the script")
	check(is_equal_approx(SourceDoubt.innocent_share_of_claim(lied_on, card, "a"), Tuning.Workshop.CHANGELING_HONEST_SHARE), "on it, mostly an honest glimpse")
