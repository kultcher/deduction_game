## EvilFrames (two frames, step 0; Michael, Dec 11): until evil keeps two frames, both are its one
## scapegoat, so a caller switched to the accessor changes nothing. A frame is living and not proven
## innocent; each lie kind goes to the frame section 3 of two_frames.md gives it.
##   godot --headless --path . --script res://tools/test_evil_frames.gd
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

func _init() -> void:
	var found: Dictionary = Seeds.search(2, func(g):
		var sg: String = str(g.w.evil_plan.get("scapegoat", ""))
		return {"sg": sg} if sg != "" and g.w.by_id[sg].alive else {}, 10)
	check(not found.is_empty(), "a day-2 meeting with a living scapegoat")
	if found.is_empty():
		print("Evil frames: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var w = found.g.w
	var sg: String = found.sg
	check(EvilFrames.frame(w, "demon") == sg and EvilFrames.frame(w, "minion") == sg, "both frames are the scapegoat for now")
	for k in EvilFrames.LIE_KINDS:
		var want: String = "" if EvilFrames.LIE_KINDS[k] == "neither" else sg
		check(EvilFrames.frame_for(w, k) == want, "a %s lie goes to %s" % [k, want if want != "" else "no frame"])
	check(EvilFrames.frame_for(w, "no_such_lie") == "" and EvilFrames.frame(w, "neither") == "", "an unknown kind names no frame")
	# Proven innocent, as Evil.proven_innocent has it: no frame.
	check(EvilFrames.proven_innocent(w, sg) == Evil.proven_innocent(w, sg), "the same proof as evil's own check")
	w.public_event("ward_announced", [sg], sg)
	check(EvilFrames.frame(w, "demon") == "" and EvilFrames.frame_for(w, "archivist") == "", "proven innocent (a ward announced): no frame")
	check(EvilFrames.proven_innocent(w, sg) == Evil.proven_innocent(w, sg), "still agreeing with evil's own check")
	w.public_log.pop_back()
	w.by_id[sg].alive = false
	check(EvilFrames.frame(w, "minion") == "", "dead: no frame")
	w.by_id[sg].alive = true
	w.evil_plan["scapegoat"] = ""
	check(EvilFrames.frame(w, "demon") == "", "no scapegoat: no frame")
	print("Evil frames: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
