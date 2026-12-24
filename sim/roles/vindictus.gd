## Vindictus role definition (placeholder name; Michael, Dec 24): a Demon of its own that kills as the base Demon
## does. If a Minion was hanged that day, nobody can be seen out that night (World.is_dark, World.visible_walkers).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "vindictus"
	display_name = "Vindictus"
	align = "evil"
	kind = "evil"
	minion = false
	day = false
	status = "experimental"
	# DRAFT wording (Herald: docs/design/experimental_roles_wording.md), for Michael.
	desc = "Kills one person each night (not the night before you arrived), walking to their block to do it. If a Minion was hanged that day, nobody can be seen out that night."
	shape = "NONE"


## Whether tonight is dark (see above), settled once as the night begins. A Marked soul's hanging can set it off,
## at the Storyteller's rate for a Marked soul registering. Never told to anyone: people simply see nobody.
## Small calls (Seneschal, Dec 24): a hanged Scion counts unless it had become the Demon (it has the Demon's role by
## then); hanging the Demon doesn't, even if a Scion rises; and the Sexton's bell doesn't stop it (this is no Minion's gift).
## Returns {} or {"hanged", "marked"}.
func dark_tonight(w, vi) -> Dictionary:
	for x in w.executions:
		if int(x.get("day", -1)) != w.day or not w.by_id.has(str(x.get("id", ""))):
			continue
		var h = w.by_id[str(x.id)]
		# By role: a good soul the Revenant's curse turned isn't a Minion.
		if content().is_minion(str(h.role)):
			return {"hanged": h.id, "marked": false}
		if h.secret_mod == "marked" and not h.is_evil() and _registers(w, vi, h):
			return {"hanged": h.id, "marked": true}
	return {}


func _registers(w, vi, h) -> bool:
	if w.storyteller != null and w.storyteller.is_active():
		return w.storyteller.marked_check(w, vi, h, "a Minion")
	return w.registers_evil(h)
