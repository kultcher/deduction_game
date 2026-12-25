## Changeling role definition and simulation hooks (docs/design/changeling.md; Michael, Dec 6).
## Each night it walks every block wearing one stolen face, usually evil's scapegoat. Whoever
## glimpses it sees that face; a Vigil and the Monitor read the real walker. Experimental.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "changeling"
	display_name = "Changeling"
	align = "evil"
	kind = "evil"
	tags = ["night_walker", "bell_stopped"]
	minion = true
	night_walk = true
	status = "ready"
	desc = "Each night, walks every block wearing one person's face. Anyone who glimpses it sees that person."
	shape = "NONE"


## Whose face tonight, and why (Michael, Dec 6): evil's Demon frame while it lives (two frames;
## Michael, Dec 11), else its scapegoat; else the
## living good soul the town suspects most (its mean suspicion, as the nomination gate reads it);
## not one proven innocent before the town while there's another (Michael, Dec 10);
## never a teammate's. {"face": id, "why": text}, or an empty face when no good soul is left.
func pick_face(w, n) -> Dictionary:
	var EvilPlan = load("res://sim/evil.gd")
	var df: String = EvilPlan.EvilFrames.frame_for(w, "changeling_face")
	for pair in [[df, "evil's demon frame"], [str(w.evil_plan.get("scapegoat", "")), "evil's scapegoat"]]:
		var f: String = pair[0]
		# The brakes (two frames, section 6): not a frame evil has noticed the town suspects plenty.
		if f != "" and f != df and EvilPlan.EvilFrames.braked(w, f):
			continue
		if f != "" and f != n.id and w.by_id.has(f) and w.by_id[f].alive and not w.by_id[f].is_evil() and not EvilPlan.proven_innocent(w, f):
			return {"face": f, "why": pair[1]}
	var MM = load("res://sim/mind_meeting.gd")
	var best: String = ""
	var best_v: float = -1.0
	# Not a frame evil has noticed the town already suspects plenty (the brakes), while there's another.
	var goods: Array = w.living().filter(func(o): return o != n and not o.is_evil())
	var unbraked: Array = goods.filter(func(o): return not EvilPlan.EvilFrames.braked(w, o.id))
	if not unbraked.is_empty():
		goods = unbraked
	var unproven: Array = goods.filter(func(o): return not EvilPlan.proven_innocent(w, o.id))
	for o in (goods if unproven.is_empty() else unproven):
		var v: float = MM.town_view_of(w, o.id, [])
		if v > best_v or (v == best_v and o.id < best):
			best = o.id
			best_v = v
	return {"face": best, "why": "the good soul the town suspects most"} if best != "" else {"face": "", "why": ""}
