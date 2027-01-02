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
## never a teammate's, but for the Demon's now and then (demon_face).
## It skips someone who wouldn't look odd out at night, if it thinks of it (looks_usual; Michael, Jan 1).
## {"face": id, "why": text}, or an empty face when no good soul is left.
func pick_face(w, n) -> Dictionary:
	var EvilPlan = load("res://sim/evil.gd")
	var demons: Dictionary = demon_face(w, n)
	if not demons.is_empty():
		return demons
	var usual: Array = w.living().filter(func(o): return o != n and not o.is_evil() and looks_usual(w, n, o) and thinks_of(w, n, o.id)).map(func(o): return o.id)
	if w.living().all(func(o): return o == n or o.is_evil() or o.id in usual or EvilPlan.proven_innocent(w, o.id)):
		usual = []   # nobody would look odd, so whose it is makes no odds
	var df: String = EvilPlan.EvilFrames.frame_for(w, "changeling_face")
	for pair in [[df, "evil's demon frame"], [str(w.evil_plan.get("scapegoat", "")), "evil's scapegoat"]]:
		var f: String = pair[0]
		# The brakes (two frames, section 6): not a frame evil has noticed the town suspects plenty.
		if f in usual or (f != "" and f != df and EvilPlan.EvilFrames.braked(w, f)):
			continue
		if f != "" and f != n.id and w.by_id.has(f) and w.by_id[f].alive and not w.by_id[f].is_evil() and not EvilPlan.proven_innocent(w, f):
			return {"face": f, "why": pair[1]}
	var MM = load("res://sim/mind_meeting.gd")
	var best: String = ""
	var best_v: float = -1.0
	var goods: Array = w.living().filter(func(o): return o != n and not o.is_evil() and not o.id in usual)
	# Not a frame evil has noticed the town already suspects plenty (the brakes), while there's another.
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


## Whether being out tonight would be nothing odd for `o`, as far as `n` knows: a gift that walks, claimed or known to evil, on a night it could, or
## a claimed Unrequited love that still visits. Their face would frame nobody (Michael, Jan 1).
static func looks_usual(w, n, o) -> bool:
	var BorrowedFace = load("res://sim/borrowed_face.gd")
	return BorrowedFace.walks_on(w, load("res://sim/evil.gd").known_role(n, o), w.day) \
		or (o.id in load("res://sim/burdens.gd").known_claimants(w, n, "unrequited") and not BorrowedFace._visits_ended(o, w.day))


## Whether `n` thinks of it: a sharp one always, a dull one less often the duller it is, settled once for each `about`. On a draw of its own, so
## that no other moves.
static func thinks_of(w, n, about: String) -> bool:
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, "changeling_thinks", n.id, about])
	return r.randf() < float(n.traits.get("insight", 0.5)) / Tuning.Roles.SEER.sharp_insight_threshold


## The Demon's face, rarely (Michael, Jan 1), or {}:
##   - once a game at most, on the first night after the Demon has claimed a gift that walks, so that being seen out has its excuse;
##   - on a Vindictus's dark night evil knows of (Evil.knows_dark), when the town suspects the Demon: it can't be seen that night, so whoever was
##     seen can't be it. Only once it has publicly claimed a gift that walks that night (Beadle on #1813, Jan 2; waiting for Michael): with no
##     such claim it says it was home, and the sighting makes it look a liar.
func demon_face(w, n) -> Dictionary:
	var d = w.demon()
	if d == null or d == n or not d.alive:
		return {}
	var explained: bool = d.claim_public and load("res://sim/borrowed_face.gd").walks_on(w, str(d.claimed_role), w.day)
	if load("res://sim/evil.gd").knows_dark(w, w.day):
		var ST = load("res://sim/storyteller.gd")
		if explained and w.hidden_on(w.day, d.id) and ST.is_suspected(ST.town_rank(w), d.id) and thinks_of(w, n, "dark:%d" % w.day):
			return {"face": d.id, "why": "the Demon can't be seen tonight, so anyone who sees its face will think it somebody else"}
		return {}
	if explained and not w.evil_plan.has("demon_face_weighed"):
		w.evil_plan["demon_face_weighed"] = w.day
		var r := RandomNumberGenerator.new()
		r.seed = hash([w.seed_value, "changeling_demon_face"])
		if r.randf() < Tuning.Evil.DEMON_FACE_CHANCE:
			return {"face": d.id, "why": "the Demon's own, whose claimed gift explains being out"}
	return {}
