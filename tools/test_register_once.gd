## A Registrar's three roles are said once in an answer, with the first reading (Michael, Jan 1; playtest 79944). The cards keep them.
##   godot --headless --path . --script res://tools/test_register_once.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const Registrar = preload("res://sim/roles/registrar.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_words()
	_told()
	print("The register said once: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _words() -> void:
	var said := {}
	var slate := "My register listed three roles: the Clerk, the Martyr, and the Poisoner."
	var greta := "I checked Greta against my register (Clerk, Martyr, Poisoner): they hold one of those roles."
	check(Registrar.list_once(slate, said) == slate, "the roles are said the first time")
	check(Registrar.list_once(greta, said) == "I checked Greta against my register: they hold one of those roles.", "and left out after")
	check(Registrar.list_once(greta, {}) == greta, "one reading alone keeps them")
	check(Registrar.list_once(greta + " " + greta, {}) == greta + " I checked Greta against my register: they hold one of those roles.", "within one line too")
	check(Registrar.list_once(C.third_person(greta), {}) == C.third_person(greta) and not "(" in Registrar.list_once(C.third_person(greta), said), "passed on by somebody else, the same")
	var other := "I checked Greta against my register (Seer, Martyr, Poisoner): they hold none of those roles."
	check(Registrar.list_once(other, said) == other, "a different register is said in full")

## Through the game: a good Registrar and an evil one bluffing it. Their readings are put in by hand, in the words the role gives them.
func _told() -> void:
	var f: Dictionary = Seeds.search_deal(func(g): return {"good": g.w.living_good()[0].id, "evil": g.w.evil_team()[0].id}, 10)
	for side in ["good", "evil"]:
		var g = f.g
		var n = g.w.by_id[f[side]]
		var roles: Array = ["clerk", "martyr", "poisoner"]
		var def = C.role_def("registrar")
		if n.is_evil():
			g.w.evil_plan["bluffs"][n.id] = "registrar"
		else:
			n.role = "registrar"
		n.info_log = [{"role": "registrar", "day": 0, "shared": false, "true": true, "data": {"roles": roles}, "text": "my register listed three roles: %s" % def._roles_prose(roles)}]
		for i in [1, 2]:
			var t = g.w.living().filter(func(m): return m != n)[i]
			n.info_log.append({"role": "registrar", "day": i, "shared": false, "true": true, "data": {"roles": roles, "target": t.id, "yes": false},
				"text": "I checked %s against my register (%s): they hold none of those roles" % [t.name, def._roles_short_list(roles)]})
		g.w.day = 3
		var lines: Array = Mind.info_lines(g.w, n, n.info_log)
		g.events.clear()
		g._lines([Mind.say_all(n, lines.map(func(l): return l.text))])
		var said: Dictionary = g.events[0]
		check(said.text.count("Martyr") == 1 and said.text.count("my register:") == 2, "%s: all of it in one go has the roles once: %s" % [side, said.text])
		check(" ".join(PackedStringArray(said.get("parts", []))) == said.text, "%s: and so does the window, set apart" % side)
		g.events.clear()
		g._lines([lines[1]])
		check("Martyr" in g.events[0].text, "%s: one alone has them" % side)
		g.events.clear()
		g._lines([lines[1], lines[2]])
		check("Martyr" in g.events[0].text and not "Martyr" in g.events[1].text and "my register:" in g.events[1].text, "%s: nor do two lines running" % side)
		check("Martyr" in str(Mind.info_fact(g.w, n, n.info_log[2]).text), "%s: the card still has them" % side)
