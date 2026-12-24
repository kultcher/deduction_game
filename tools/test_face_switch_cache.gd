## The role fit asked with stolen faces off (SourceDoubt's face_share: how much of a teller's honesty only a
## Changeling explains) never reuses the answer worked out with them on, nor the other way (Argon found it on
## #1373, seed 54875: 0.96 kept where 0 was right).
##
## Built by hand, not from a deal: it's a cache-key check that needs one person seen in two places on a night,
## which only a stolen face or a lie allows, and nothing else in the town.
##   godot --headless --path . --script res://tools/test_face_switch_cache.gd
extends SceneTree

const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	var people: Array = []
	var homes := {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	for id in homes:
		people.append({"id": id, "name": id, "home": homes[id], "alive": true, "work": ""})
	var on := {"people": people, "evil_count": 2, "day": 3, "live_activity": true,
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked"]},
		"script_town": ["dowser", "surveyor", "lamplighter", "seer", "archivist", "warden", "medium"],
		"script_minions": ["changeling"], "script_demons": ["demon"],
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}
	var off: Dictionary = on.duplicate()
	off["face_off"] = true
	var cards: Array = [_seen("s1", "c", "g", "hill"), _seen("s2", "d", "g", "market")]
	var knowledge := {"self": "a", "own_role": "archivist", "own_outings": {}}
	var fresh_on: PackedFloat64Array = _fits(on, cards, knowledge, true)
	var fresh_off: PackedFloat64Array = _fits(off, cards, knowledge, true)
	check(fresh_on != fresh_off, "seen in two places at once: a stolen face changes what fits")
	_fits(on, cards, knowledge, true)
	check(_fits(off, cards, knowledge, false) == fresh_off, "asked with faces off after on: the faces-off answer")
	_fits(off, cards, knowledge, true)
	check(_fits(on, cards, knowledge, false) == fresh_on, "and with them on after off")
	print("Face switch cache: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


static func _seen(id: String, by: String, who: String, block: String) -> Dictionary:
	return {"id": id, "fact_id": id, "kind": "sighting", "source": by, "subject": who, "subjects": [who], "night": 1, "block": block,
		"role": "", "data": {}, "observed_at": {"day": 1, "phase": "night"}}


## The fit of each world's class, by world, so the two views' classes needn't match.
func _fits(view: Dictionary, cards: Array, knowledge: Dictionary, fresh: bool) -> PackedFloat64Array:
	if fresh:
		Caches.clear_all()
	var cc: Dictionary = CaseEval.compile(view, cards, {"cards": cards.map(func(c): return c.id), "conclusion": {"type": "evil", "target": "b"}}, [])
	var fits: PackedFloat64Array = CaseEval._class_fits(view, cc, cards, knowledge)
	var out := PackedFloat64Array()
	for c in cc.class_of:
		out.append(fits[c] if c >= 0 else -1.0)
	return out
