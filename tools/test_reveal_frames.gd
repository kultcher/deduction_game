## The end-of-game reveal of evil's frames and the Changeling's faces (Michael, Dec 12):
## game/reveal_frames.gd, the records the simulation keeps for it (evil_plan["frame_history"],
## evil_plan["faces_worn"]), the reveal card's line (ui/reveal/reveal_plan.gd key moments) and
## the text grimoire's history (game/game_screens.gd).
##   godot --headless --path . --script res://tools/test_reveal_frames.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const RevealPlan = preload("res://ui/reveal/reveal_plan.gd")
const RevealFrames = preload("res://game/reveal_frames.gd")
const GameScreens = preload("res://game/game_screens.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const Evil = preload("res://sim/evil.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## A passive game played to its end (as tools/test_grim_reveal.gd plays them).
func _play(seed_v: int, size: int) -> Game:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.detailed_logging = false
	g.new_case(seed_v, size)
	var guard := 0
	while g.state != "over" and guard < 800:
		guard += 1
		var cmd: String = "look"
		match g.state:
			"approach": cmd = "decline"
			"day": cmd = "wait"
			"talk": cmd = "bye"
			"meeting": cmd = "done" if g.town_quiet else "wait"
			"nomination": cmd = "vote no" if g.w.meeting.pending.get("proceeded", false) else "hear"
			"night": cmd = "sleep"
		g.command(cmd)
	return g

func _init() -> void:
	var framed_game: Game = null
	var changeling_game: Game = null
	for seed_v in range(1, 60):
		var g = _play(seed_v, 10)
		if not g.w.game_over:
			continue
		var fh: Dictionary = g.w.evil_plan.get("frame_history", {})
		# A game where evil never pushed its own Revenant as the Minion frame (Michael, Dec 18): these
		# checks are about framing the innocent; tools/test_revenant_frame.gd covers the Revenant's record.
		var rv_framed: bool = g.w.npcs.any(func(n): return n.is_evil() and not n.turned and RevealFrames.last_frame(g.w, n.id) != "")
		if framed_game == null and not rv_framed and fh.size() >= 2 and g.w.npcs.any(func(n): return RevealFrames.last_frame(g.w, n.id) != ""):
			framed_game = g
		if changeling_game == null and not RevealFrames.faces(g.w).is_empty() and g.w.npcs.any(func(n): return n.role == "changeling"):
			changeling_game = g
		if framed_game != null and changeling_game != null:
			break
	check(framed_game != null, "found a passive 10-soul game with a frame history")
	check(changeling_game != null, "found a passive 10-soul game where the Changeling wore faces")

	if framed_game != null:
		var w = framed_game.w
		var fh: Dictionary = w.evil_plan["frame_history"]
		# The history starts on the first day (recorded at setup; Codex on #992) and is written each
		# morning after, so every day played has an entry naming who held each frame that day.
		var played: Array = range(1, w.day + 1)
		check(played.all(func(d): return fh.has(d)), "every day played has a frame entry, the first included (%s of days %s)" % [str(fh.keys()), str(played)])
		check(fh.values().all(func(e): return e is Array and e.all(func(x): return x.kind in ["demon", "minion"] and w.by_id.has(x.id))), "each entry lists who held which frame")
		var framed: Array = w.npcs.filter(func(n): return RevealFrames.last_frame(w, n.id) != "")
		check(framed.all(func(n): return not n.is_evil() or n.turned), "only good souls are framed (%s)" % str(framed.map(func(n): return n.id)))
		var n = framed[0]
		var line: String = RevealFrames.card_line(w, n.id)
		check(line in [RevealFrames.CARD_MINION, RevealFrames.CARD_DEMON], "a framed soul's card line is the approved one (\"%s\")" % line)
		var step: Dictionary = RevealPlan.step_for(framed_game, n, {})
		check(line in step["moments"], "and it shows under their reveal card (%s)" % str(step["moments"]))
		# However many other moments a soul has, the frame line survives the cap on lines (Codex on #992).
		check(framed.all(func(m): return RevealPlan.step_for(framed_game, m, {})["moments"][0] == RevealFrames.card_line(w, m.id)), "every framed soul's frame line leads their card's moments")
		var grim: String = GameScreens._grimoire(framed_game)
		var hist: String = RevealFrames.grimoire_line(w, n.id)
		check(hist.begins_with("framed as ") and hist in grim, "the text grimoire carries their frame history (\"%s\")" % hist)
		check(not ("evil's scapegoat" in grim) and not ("evil's demon frame" in grim), "the old grimoire tags are gone")
		var never = w.npcs.filter(func(m): return RevealFrames.last_frame(w, m.id) == "")
		if not never.is_empty():
			check(RevealFrames.card_line(w, never[0].id) == "" and RevealFrames.grimoire_line(w, never[0].id) == "", "a soul never framed gets no frame line")

	if changeling_game != null:
		var w = changeling_game.w
		var cl = w.npcs.filter(func(n): return n.role == "changeling")[0]
		var fs: Array = RevealFrames.faces(w)
		check(fs.all(func(f): return f[1] != cl.id and w.by_id.has(f[1])), "the faces worn are other souls, by night (%s)" % str(fs))
		var cline: String = RevealFrames.faces_card_line(w)
		check(cline.begins_with("Wore %s's face on the " % w.by_id[fs[0][1]].name) and cline.ends_with(".") and not ("0 night" in cline), "the Changeling's card line names the first face and night (\"%s\")" % cline)
		check(RevealPlan.step_for(changeling_game, cl, {})["moments"][0] == cline, "and it leads the Changeling's reveal card, whatever else it did")
		var gline: String = RevealFrames.faces_grimoire_line(w)
		check(gline.begins_with("faces worn: ") and gline in GameScreens._grimoire(changeling_game), "the text grimoire lists the faces (\"%s\")" % gline)

	# The wording of a history, on a real 10-soul world with its history replaced by a set one.
	# Injected: only the phrasing is under test here, and a game that switches one soul from the
	# Minion frame to the Demon frame on a chosen day can't be found reliably by seed.
	# A real 10-soul deal with two frames, found the shared way (CLAUDE.md; Codex on #992).
	var deal: Dictionary = FixtureSeeds.search_deal(func(g): return {"ok": true} if not EvilFrames.one_frame(g.w) and EvilFrames.frame(g.w, "minion") != "" and g.w.living_good().size() >= 3 else {}, 10)
	check(not deal.is_empty(), "found a 10-soul deal with two frames and a Minion frame")
	if deal.is_empty():
		print("\n%d checks, %d failed" % [checks, fails])
		quit(1)
		return
	var g2 = deal.g
	var w2 = g2.w
	var a: String = w2.npcs[0].id
	var b: String = w2.npcs[1].id
	w2.day = 4
	w2.evil_plan["frame_history"] = {1: [{"kind": "minion", "id": a}], 2: [{"kind": "minion", "id": a}], 3: [{"kind": "demon", "id": a}, {"kind": "minion", "id": b}], 4: [{"kind": "demon", "id": a}]}
	check(RevealFrames.grimoire_line(w2, a) == "framed as a Minion on days 1–2, then as the Demon from day 3", "two stretches read as approved (\"%s\")" % RevealFrames.grimoire_line(w2, a))
	check(RevealFrames.grimoire_line(w2, b) == "framed as a Minion on day 3", "a single closed day (\"%s\")" % RevealFrames.grimoire_line(w2, b))
	check(RevealFrames.card_line(w2, a) == RevealFrames.CARD_DEMON and RevealFrames.card_line(w2, b) == RevealFrames.CARD_MINION, "the card shows the last frame held, even one evil has moved on from")
	# A frame proven innocent and replaced the same day keeps its record (Codex on #992): a real
	# 10-soul world, its frames set and the first one proven innocent mid-day, as a Martyr's save would.
	# No Revenant with its curse ready, which would stand in for the Minion frame (Michael, Dec 18).
	var g3 = FixtureSeeds.search_deal(func(g): return {"ok": true} if not EvilFrames.one_frame(g.w) and EvilFrames.frame(g.w, "minion") != "" and EvilFrames.revenant_frame(g.w) == "" and g.w.living_good().size() >= 3 else {}, 10).g
	var w3 = g3.w
	var first: String = EvilFrames.frame(w3, "minion")
	check(first != "", "the deal has a Minion frame to replace")
	if first != "":
		Evil.record_frames(w3)
		w3.by_id[first].alive = false   # out of the frames, as a soul hanged or proven innocent is
		w3.evil_plan["scapegoat"] = ""
		Evil.ensure_scapegoat(w3)   # the pick records itself, as a hanged frame's night replacement does (Codex on #992)
		check(RevealFrames.last_frame(w3, first) == "minion", "a soul framed that morning and replaced the same day keeps its frame")
		var now: String = EvilFrames.frame(w3, "minion")
		check(now != "" and now != first and RevealFrames.last_frame(w3, now) == "minion", "and its replacement is recorded beside it when picked, with no morning review (%s)" % now)
	# A soul moved Minion, Demon, then Minion again in one day ends that day as the Minion frame
	# (Codex on #992). Injected: the frame slots are set by hand, since a same-day back-and-forth
	# can't be found by seed; each move is then recorded as the game records it.
	var w4 = g2.w
	var c: String = w4.living_good()[0].id
	var day_before: int = w4.day
	w4.day = 9
	w4.evil_plan["one_frame"] = false
	w4.totem = {}  # no Revenant frame standing in for the Minion frame (Michael, Dec 18): this checks the slots
	for k in ["minion", "demon", "minion"]:
		w4.evil_plan["scapegoat"] = c if k == "minion" else ""
		w4.evil_plan["demon_frame"] = c if k == "demon" else ""
		Evil.record_frames(w4)
	check(RevealFrames.held(w4, c, 9) == "minion", "a move back to an earlier frame the same day is kept (%s)" % str(w4.evil_plan["frame_history"].get(9, [])))
	# And the grimoire keeps the whole sequence, not just the day's last frame (Codex on #992).
	var sp: Array = RevealFrames.spans(w4, c).filter(func(x): return x.from == 9)
	check(sp.map(func(x): return x.kind) == ["minion", "demon", "minion"], "the grimoire's history keeps a switch within the day (%s)" % str(sp))
	w4.day = day_before
	w2.evil_plan["faces_worn"] = {1: a, 2: b}
	check(RevealFrames.faces_card_line(w2) == "Wore %s's face on the first night, and %s's on the second." % [w2.by_id[a].name, w2.by_id[b].name], "two faces read as approved (\"%s\")" % RevealFrames.faces_card_line(w2))
	check(RevealFrames.faces_grimoire_line(w2) == "faces worn: %s (first night), %s (second night)" % [w2.by_id[a].name, w2.by_id[b].name], "and in the grimoire")
	# Night after night in one face is said once; the night before the player arrived by name.
	w2.evil_plan["faces_worn"] = {0: a, 1: a, 2: b, 3: b, 4: b}
	check(RevealFrames.faces_card_line(w2) == "Wore %s's face on the night before you arrived through the first night, and %s's on the second to fourth nights." % [w2.by_id[a].name, w2.by_id[b].name], "runs of one face read once (\"%s\")" % RevealFrames.faces_card_line(w2))
	check(RevealFrames.faces_grimoire_line(w2) == "faces worn: %s (night before you arrived through the first night), %s (second to fourth nights)" % [w2.by_id[a].name, w2.by_id[b].name], "and in the grimoire (\"%s\")" % RevealFrames.faces_grimoire_line(w2))
	w2.evil_plan["faces_worn"] = {0: a}
	check(RevealFrames.faces_card_line(w2) == "Wore %s's face on the night before you arrived." % w2.by_id[a].name, "night 0 alone (\"%s\")" % RevealFrames.faces_card_line(w2))

	print("\n%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
