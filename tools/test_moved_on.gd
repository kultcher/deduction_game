## Whom a case moved a listener on more than its own subject (Michael, Dec 29; playtest 90566: five agreed with the case against Jory,
## which had really moved them on Desmond). GamePresentation.moved_on, which game/response_bundles.gd words.
## The town is a real deal. The suspicions are placed: before, as they stand; after, moved as each check says.
##   godot --headless --path . --script res://tools/test_moved_on.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const GP = preload("res://game/game_presentation.gd")
const RB = preload("res://game/response_bundles.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		var good: Array = g.w.living_good()
		return {"n": good[0], "t": good[1], "x": good[2], "y": good[3], "m": g.w.minion(), "d": g.w.demon()} if g.w.minion() != null and g.w.minion().shadow != null and g.w.demon() != null else {}, 10)
	check(not f.is_empty(), "a town (setup only)")
	if not f.is_empty():
		_run(f)
		_said()
	print("Moved on somebody else: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _run(f: Dictionary) -> void:
	var w = f.g.w
	var was: Dictionary = {}
	for m in w.npcs:
		was[m.id] = 0.3
	# How far each moved, and how far the case moved the listener toward its claim.
	var on := func(n, mind, moves: Dictionary, toward: float) -> String:
		mind.suspicion = was.duplicate()
		for id in moves:
			mind.suspicion[id] = 0.3 + float(moves[id])
		return GP.moved_on(w, n, mind, was, f.t.id, toward)
	check(on.call(f.n, f.n, {f.t.id: 0.05, f.x.id: 0.30}, 0.05) == f.x.id, "far more on somebody else: them")
	check(on.call(f.n, f.n, {f.t.id: 0.40, f.x.id: 0.30}, 0.40) == "", "more on the accused: nobody")
	check(on.call(f.n, f.n, {f.t.id: 0.05, f.x.id: 0.10}, 0.05) == "", "more, but not a lot: nobody")
	check(on.call(f.n, f.n, {f.x.id: 0.20, f.y.id: 0.35}, 0.0) == f.y.id, "two of them: whoever moved most")
	check(on.call(f.n, f.n, {f.x.id: -0.28}, 0.0) == "", "somebody cleared: nobody")
	check(on.call(f.n, f.n, {f.t.id: -0.25, f.x.id: 0.20}, 0.25) == "" and on.call(f.n, f.n, {f.t.id: -0.05, f.x.id: 0.20}, 0.05) == f.x.id, "a defence is weighed by how far it cleared its subject")
	f.x.alive = false
	check(on.call(f.n, f.n, {f.x.id: 0.35}, 0.0) == "", "nor anybody dead")
	f.x.alive = true
	# A Minion answers as its good self.
	var self_ = f.m.shadow
	check(on.call(f.m, self_, {f.x.id: 0.30}, 0.05) == f.x.id, "a Minion's good self, moved on a good person: them")
	check(on.call(f.m, self_, {f.d.id: 0.35, f.x.id: 0.30}, 0.05) == "", "moved most on its Demon: nothing, and not the next name down")
	check(GP.moved_on(w, f.m, f.m, was, f.t.id, 0.0) == "", "and without a good self, nothing")

## What they say of it, short and full. Placed entries: the strip only words what hear_town hands it.
func _said() -> void:
	var voices: Dictionary = preload("res://sim/dialogue_voices.gd").VOICES
	var entry := func(id: String, agreement: float, on: String, text: String = "Quite so.") -> Dictionary:
		return {"id": id, "name": RB._cast_name(id), "lines": [{"speaker": id, "name": id, "text": text, "statement": text, "reply_suspects": []}], "facts": [],
			"agreement": agreement, "stance": "accept", "delta": 0.05, "trust": 0.5, "seat": 0, "held": false, "holds": true, "moved_on": on}
	var heard := func(entries: Array, accuses: bool = true) -> Dictionary:
		var out := {}
		for l in RB.arrange(entries, "jory", "On the case:", accuses):
			if l.has("speaker"):
				out[l.speaker] = l.text
		return out
	var short: String = str(voices.fenwick.chime_moved_on).replace("{name}", "Desmond")
	var full: String = str(voices.agnes.reply_moved_on).replace("{name}", "Desmond").replace("{target}", "Jory")
	var said: Dictionary = heard.call([entry.call("agnes", 0.9, "dorian"), entry.call("fenwick", 0.5, "dorian")])
	check(said.agnes == "Quite so. " + full and said.fenwick == short, "each says so, in full or short (%s)" % str(said))
	said = heard.call([entry.call("agnes", 0.9, ""), entry.call("fenwick", 0.5, "")])
	check(said.agnes == "Quite so." and not "Desmond" in said.fenwick, "moved on nobody else, they answer as before")
	said = heard.call([entry.call("agnes", 0.9, "dorian", "It makes me fear Desmond instead.")])
	check(said.agnes == "It makes me fear Desmond instead.", "a reply that names them already isn't said twice")
	said = heard.call([entry.call("agnes", 0.9, "dorian")], false)
	check(said.agnes == "Quite so. " + str(voices.agnes.chime_moved_on).replace("{name}", "Desmond"), "answering a defence, nobody's compared with its subject (%s)" % said.agnes)
	said = heard.call([entry.call("jory", 0.9, "dorian")])
	check(said.jory == "Quite so.", "nor does the accused compare themselves")
	for id in voices:
		check("{name}" in voices[id].chime_moved_on and "{name}" in voices[id].reply_moved_on and "{target}" in voices[id].reply_moved_on, "%s has both lines" % id)
	# A case that someone's good: the strip is about them, and of the full answers only the two it moved most name somebody else, after
	# their answer (Michael, Jan 1; playtest 79944: six of nine answered only about Merritt).
	var town: Array = []
	var stands: Array = ["accept", "partial", "reject"]
	var ids: Array = ["agnes", "bart", "constance", "edda", "greta", "nisha", "odette", "lian"]
	for i in ids.size():
		var e: Dictionary = entry.call(ids[i], 0.9 - 0.05 * i, "merrin")
		e.stance = stands[i % 3]
		e.holds = i % 3 == 0
		e["moved_by"] = 0.2 + 0.05 * i
		e.lines[0]["reply_suspects"] = []
		town.append(e)
	var lines: Array = RB.arrange(town, "jory", "On the case:", false).filter(func(l): return l.has("speaker"))
	var spoken: Array = lines.filter(func(l): return not l.get("bundled", false))
	var naming: Array = spoken.filter(func(l): return "Merritt" in l.text)
	check(spoken.size() == 3 and naming.size() == 2 and naming.all(func(l): return str(l.text).begins_with("Quite so. ")), "two full answers turn to Merritt, after answering (%s)" % [spoken.map(func(l): return l.text)])
	check(not spoken[0] in naming, "the two it moved most: not %s" % spoken[0].speaker)
	check(lines.filter(func(l): return l.get("bundled", false)).all(func(l): return not "Merritt" in l.text), "nobody in the strip does (%s)" % [lines.filter(func(l): return l.get("bundled", false)).map(func(l): return l.text)])
	check(RB.arrange(town, "jory", "On the case:", true).any(func(l): return l.get("bundled", false) and "Merritt" in l.text), "a case against somebody is answered as before")
