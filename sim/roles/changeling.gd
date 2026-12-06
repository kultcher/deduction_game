## Changeling role definition and simulation hooks (docs/design/changeling.md; Michael, Dec 6).
## Each night it walks every block wearing one stolen face, usually evil's scapegoat. Whoever
## glimpses it sees that face; a Vigil and the Monitor read the real walker. Experimental.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "changeling"
	display_name = "Changeling"
	align = "evil"
	kind = "evil"
	tags = ["night_walker"]
	minion = true
	night_walk = true
	status = "experimental"
	desc = "Each night, walks every block wearing one person's face. Anyone who glimpses it sees that person."
	shape = "NONE"


## Whose face tonight: evil's scapegoat while it lives, else anyone else alive, the Demon too.
func pick_face(w, n) -> String:
	var scapegoat: String = str(w.evil_plan.get("scapegoat", ""))
	if scapegoat != "" and scapegoat != n.id and w.by_id.has(scapegoat) and w.by_id[scapegoat].alive:
		return scapegoat
	var others: Array = w.living().filter(func(o): return o != n)
	return w.pick(others).id if not others.is_empty() else ""
