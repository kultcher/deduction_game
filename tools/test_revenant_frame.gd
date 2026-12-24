## The Revenant as the Minion frame (Michael, Dec 18; docs/design/smarter_evil.md): while the team's
## Revenant would curse the town if hanged (a totem hidden, not known poisoned, no bell believed),
## evil pushes it in place of its innocent Minion frame: its accusations, nominations and "either"
## lies go to it, and it's a frame evil votes to hang. The scapegoat slot keeps its innocent, and lies
## that name a Minion's role (the Archivist's kind) stay on the innocent, so nothing calls it the
## Revenant. The Revenant itself never pushes itself. When the curse stops being ready, evil goes back
## to the innocent, and each switch is logged.
##   godot --headless --path . --script res://tools/test_revenant_frame.gd
## The deal is a passive 10-NPC game found with FixtureSeeds (setup only: a living Revenant whose
## totem is hidden, and an innocent Minion frame alive).
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const Evil = preload("res://sim/evil.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1

func _logged(w, use: String) -> int:
	return w.dlog.entries.filter(func(e): return str(e.get("data", {}).get("use", "")) == use).size()

func _init() -> void:
	var found: Dictionary = {}
	for day in [2, 3]:
		found = Seeds.search(day, func(g):
			var rv = g.w.living_with_role("revenant")
			var sg: String = str(g.w.evil_plan.get("scapegoat", ""))
			var ok: bool = rv != null and Evil.revenant_curse_ready(g.w, rv) and sg != "" and g.w.by_id[sg].alive and g.w.living().size() > EvilFrames.FULL_PUSH_ALIVE
			return {"rv": rv.id, "sg": sg} if ok else {}, 10)
		if not found.is_empty():
			break
	check(not found.is_empty(), "a 10-NPC deal with the Revenant's totem hidden and the innocent Minion frame alive")
	if found.is_empty():
		_done()
		return
	var w = found.g.w
	var rv: String = found.rv
	var sg: String = found.sg
	# The brakes off for the innocent: nobody has accused them. Three have accused the Revenant.
	w.public_log = w.public_log.filter(func(ev): return str(ev.get("kind", "")) != "accusation")
	for n in w.living_good().slice(0, 3):
		w.public_event("accusation", [rv], n.id)

	check(EvilFrames.revenant_frame(w) == rv, "the Revenant is evil's Minion frame while its curse is ready")
	check(EvilFrames.push_target(w, true) == rv and EvilFrames.push_target(w) == rv, "evil's voices push the Revenant")
	check(EvilFrames.push_target(w, true, rv) != rv, "but the Revenant never pushes itself (it pushes %s)" % EvilFrames.push_target(w, true, rv))
	check(EvilFrames.frame(w, "minion") == sg, "the scapegoat slot keeps its innocent, %s" % sg)
	check(EvilFrames.is_frame(w, rv), "a frame evil votes to hang")
	check(EvilFrames.frame_for(w, "evil_unspecified") == rv and EvilFrames.frame_for(w, "leaving_home_sighting") == rv,
		"evil's lies that say evil, not which kind, go to the Revenant")
	check(EvilFrames.frame_for(w, "evil_unspecified", true) == sg, "the Storyteller's rules keep the innocent: a broken good gift never points at the Revenant")
	check(EvilFrames.frame_for(w, "archivist") == sg, "a lie naming a Minion's role stays on the innocent: nothing calls it the Revenant")
	check(EvilFrames.bluff_target(w, "dowser", false, rv) != rv, "the Revenant's own made-up reading doesn't aim at itself")
	check(not EvilFrames.braked(w, rv), "the town suspecting its Revenant is no reason for evil to ease off")
	check(not EvilFrames.all_braked(w) and not EvilFrames.all_braked(w, ""), "with its Revenant pushed, evil never counts every frame braked (Codex on #1107)")
	# A braked Demon frame falls back to the other frame (at five alive, the full push): that fallback
	# keeps the Revenant off itself, and off a teammate where none is named (Codex on #1107).
	var df: String = EvilFrames.frame(w, "demon")
	if df != "":
		check(EvilFrames.other_frame(w, df) == rv and EvilFrames.other_frame(w, df, rv) == sg and EvilFrames.other_frame(w, df, "", true) == sg,
			"a brake's fallback from the Demon frame goes to the Revenant, but never for the Revenant itself, nor where a teammate is never named")
		check(EvilFrames.other_frame(w, sg) == df, "the innocent Minion frame still falls back to the Demon frame while the Revenant is pushed (Codex on #1107)")
	check(_logged(w, "revenant_frame_on") == 1, "the switch to the Revenant is logged once, with its reason")
	Evil.record_frames(w)
	var today: Array = w.evil_plan.get("frame_history", {}).get(w.day, [])
	check(today.any(func(e): return str(e.get("id", "")) == rv and str(e.get("kind", "")) == "minion"), "the reveal's record shows the Revenant framed as a Minion today")

	# The totem burned (a search can do it in the game; set here, since the check is only about evil
	# noticing that the curse is no longer ready): evil goes back to its innocent.
	w.totem = {}
	check(EvilFrames.revenant_frame(w) == "", "no totem hidden: the Revenant is no longer the frame")
	check(EvilFrames.push_target(w, true) == sg, "evil pushes its innocent Minion frame again")
	check(_logged(w, "revenant_frame_off") == 1, "and that switch is logged too")
	_done()

func _done() -> void:
	print("Revenant frame: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
