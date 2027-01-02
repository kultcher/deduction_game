## EvilFrames (two frames, step 1; Michael, Dec 11-12; docs/design/two_frames.md): evil keeps a
## Minion frame (its scapegoat) and a Demon frame, never the same person. A frame is living and not
## proven innocent; each lie kind goes to the frame section 3 gives it, and "either" to the frame
## evil is pushing (the Minion frame until five alive, then the Demon frame). No evil plant clears
## the Demon frame. A scripted case that fixes only the scapegoat keeps one frame.
##   godot --headless --path . --script res://tools/test_evil_frames.gd
extends SceneTree
const FabricationCheck = preload("res://sim/fabrication_check.gd")

const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const Evil = preload("res://sim/evil.gd")
const Gifts = preload("res://sim/gifts.gd")
const Tuning = preload("res://sim/tuning.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")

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
		var df: String = str(g.w.evil_plan.get("demon_frame", ""))
		# No Revenant with its curse ready: then evil pushes the Revenant instead of the Minion frame
		# (Michael, Dec 18; tools/test_revenant_frame.gd), and these checks are about the two frames.
		var no_rv: bool = EvilFrames.revenant_frame(g.w) == ""
		return {"sg": sg, "df": df} if no_rv and sg != "" and df != "" and g.w.by_id[sg].alive and g.w.by_id[df].alive and g.w.living().size() > EvilFrames.FULL_PUSH_ALIVE else {}, 10)
	check(not found.is_empty(), "a day-2 meeting with both frames alive and more than five alive")
	if found.is_empty():
		print("Evil frames: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var w = found.g.w
	var sg: String = found.sg
	var df: String = found.df
	# The brakes off for the checks before theirs: nobody has accused either frame.
	_accuse(w, {sg: 0, df: 0})
	check(EvilFrames.frame(w, "minion") == sg and EvilFrames.frame(w, "demon") == df and sg != df, "two frames, never the same person (minion %s, demon %s)" % [sg, df])
	check(not w.by_id[sg].is_evil() and not w.by_id[df].is_evil(), "both frames are good souls")
	check(EvilFrames.push_target(w) == sg and EvilFrames.plant_target(w) == df, "early on evil pushes the Minion frame; the day's plant goes to the Demon frame")
	for k in EvilFrames.LIE_KINDS:
		var kind: String = EvilFrames.LIE_KINDS[k]
		var want: String = {"neither": "", "demon": df, "minion": sg, "either": sg}[kind]
		check(EvilFrames.frame_for(w, k) == want, "a %s lie goes to %s" % [k, want if want != "" else "no frame"])
	check(EvilFrames.bluff_target(w, "seer") == df and EvilFrames.bluff_target(w, "archivist") == sg and EvilFrames.bluff_target(w, "dowser") == sg, "a made-up Seer aims at the Demon frame, an Archivist and a Dowser at the Minion frame")
	check(EvilFrames.frame_for(w, "no_such_lie") == "" and EvilFrames.frame(w, "neither") == "", "an unknown kind names no frame")
	check(EvilFrames.is_frame(w, sg) and EvilFrames.is_frame(w, df) and not EvilFrames.is_frame(w, ""), "both are frames")
	# No plant clears the Demon frame (Michael, Dec 12).
	check(EvilFrames.clears_demon_frame(w, {"role": "seer", "data": {"pair": [df, sg], "yes": false}}), "a Seer 'no' on the Demon frame would clear it")
	check(EvilFrames.clears_demon_frame(w, {"role": "confessor", "data": {"target": df, "good": true}}), "so would a Confessor who found it pure")
	check([true, false].all(func(yes): return not EvilFrames.clears_demon_frame(w, {"role": "dowser", "data": {"group": [df, sg], "yes": yes, "block": "market"}})), "neither of a Dowser's answers does: its \"no Minion\" leaves the Demon free")
	check(not EvilFrames.clears_demon_frame(w, {"role": "seer", "data": {"pair": [sg, w.evil_team()[0].id], "yes": false}}), "a Seer 'no' on the Minion frame is fine")
	# A Magistrate's parity reading (Codex on #955): a good soul nominating the Demon frame is
	# "different teams"; "same side" beside a good soul clears them; beside one of evil's own, it doesn't.
	var other_good: String = w.living_good().filter(func(x): return x.id != df and x.id != sg)[0].id
	var mate_id: String = w.evil_team()[0].id
	check(EvilFrames.clears_demon_frame(w, {"role": "magistrate", "data": {"nominator": other_good, "nominee": df, "same": true}}), "a Magistrate's 'same side' between a good soul and the Demon frame would clear it")
	check(not EvilFrames.clears_demon_frame(w, {"role": "magistrate", "data": {"nominator": other_good, "nominee": df, "same": false}}), "'different teams' there doesn't")
	check(EvilFrames.clears_demon_frame(w, {"role": "magistrate", "data": {"nominator": mate_id, "nominee": df, "same": false}}), "'different teams' beside one of evil's own would")
	# A Surveyor's "same" or "mixed" on the Demon frame's block (Vicar's surveyor.md, Part 3), whoever lives
	# there: "same" beside only good neighbours clears them, and "mixed" there doesn't.
	var near: Array = w.npcs.filter(func(m): return m.id != df and m.home_block == w.by_id[df].home_block)
	var homes: Dictionary = {}
	for m in near:
		homes[m.id] = m.home_block
	# Homes are moved for the check, so the block holds the Demon frame and one good soul, then restored.
	var df_blk: String = w.by_id[df].home_block
	var elsewhere: String = w.npcs.filter(func(m): return m.home_block != df_blk)[0].home_block
	for m in near:
		m.home_block = elsewhere
	var og = w.by_id[other_good]
	var og_home: String = homes.get(other_good, og.home_block)
	og.home_block = df_blk
	check(EvilFrames.clears_demon_frame(w, {"role": "surveyor", "data": {"block": df_blk, "same": true}}), "a Surveyor's 'same' on the Demon frame's block would clear it")
	check(not EvilFrames.clears_demon_frame(w, {"role": "surveyor", "data": {"block": df_blk, "same": false}}), "'mixed' there doesn't")
	check(not EvilFrames.clears_demon_frame(w, {"role": "surveyor", "data": {"block": elsewhere, "same": true}}), "nor does 'same' on another block")
	check(EvilFrames.clears_demon_frame(w, {"role": "medium", "data": {"dead": "x", "item": {"type": "reading", "entry": {"role": "surveyor", "data": {"block": df_blk, "same": true}}}}}), "a dead Surveyor's 'same', relayed, would clear it too")
	# The neighbour turned by a curse since: the reading still says what it said on the first night. The turn is
	# set directly.
	var og_was: Array = [og.alignment, og.turned, og.turned_day]
	og.alignment = "evil"
	og.turned = true
	og.turned_day = 2
	check(og.is_evil() and EvilFrames.clears_demon_frame(w, {"role": "surveyor", "day": 0, "data": {"block": df_blk, "same": true}}), "a neighbour turned since: 'same' would still clear the frame")
	check(not EvilFrames.clears_demon_frame(w, {"role": "surveyor", "day": 0, "data": {"block": df_blk, "same": false}}), "and 'mixed' still doesn't")
	check(EvilFrames.clears_demon_frame(w, {"role": "magistrate", "day": 1, "data": {"nominator": other_good, "nominee": df, "same": true}}), "nor does the turn change what a Magistrate's day-1 'same side' says")
	og.alignment = og_was[0]
	og.turned = og_was[1]
	og.turned_day = og_was[2]
	# Beside one of evil's own (Michael, Dec 22): "same" is kept, and so is "mixed", unless it's the Demon.
	var sv = C.role_def("surveyor")
	var dm = w.demon()
	var mn = w.evil_team().filter(func(m): return m != dm)[0]
	og.home_block = elsewhere
	var ev_homes: Array = [dm.home_block, mn.home_block]
	for pair in [[mn, dm, false], [dm, mn, true]]:
		pair[0].home_block = df_blk
		pair[1].home_block = elsewhere
		check(not EvilFrames.clears_demon_frame(w, {"role": "surveyor", "day": 0, "data": {"block": df_blk, "same": true}}), "'same' beside %s is kept" % ("the Demon" if pair[2] else "a Minion"))
		check(EvilFrames.clears_demon_frame(w, {"role": "surveyor", "day": 0, "data": {"block": df_blk, "same": false}}) == pair[2], "'mixed' beside %s is %s" % (["the Demon", "avoided"] if pair[2] else ["a Minion", "kept"]))
		check(sv.mixed_points_at_demon(w, df_blk) == pair[2], "and only the Demon's block counts as pointing at it")
	# The first Demon gone and another in its place since: the block it lived on still counts (the stand-in review
	# of #1291). Set directly.
	var was_ids: Array = [w.demon_id, w.first_demon_id]
	w.first_demon_id = dm.id
	w.demon_id = mn.id
	check(EvilFrames.clears_demon_frame(w, {"role": "surveyor", "day": 0, "data": {"block": df_blk, "same": false}}) and sv.mixed_points_at_demon(w, df_blk), "'mixed' beside the first Demon is avoided after a Scion takes over")
	w.demon_id = was_ids[0]
	w.first_demon_id = was_ids[1]
	# Two of evil's own with the frame, neither the Demon: "mixed" puts the frame on the good side.
	var third = w.living_good().filter(func(m): return m.id != df and m != og)[0]
	var third_was: Array = [third.home_block, third.alignment]
	dm.home_block = elsewhere
	mn.home_block = df_blk
	third.home_block = df_blk
	third.alignment = "evil"
	check(EvilFrames.clears_demon_frame(w, {"role": "surveyor", "day": 0, "data": {"block": df_blk, "same": false}}), "'mixed' on a block of three with two Minions would clear the frame")
	third.home_block = third_was[0]
	third.alignment = third_was[1]
	dm.home_block = df_blk
	mn.home_block = elsewhere
	# The bluffer's own draft, on the first night: never "mixed" about the frame and the Demon alone.
	var sv_day: int = w.day
	w.day = 0
	var drafts := {"same": 0, "mixed": 0}
	for i in range(80):
		var g: Dictionary = sv.generate_bluff_reading(w, mn, w.evil_plan, df, dm, [])
		if not g.is_empty() and str(g["entry"]["data"]["block"]) == df_blk:
			drafts["same" if g["entry"]["data"]["same"] else "mixed"] += 1
	check(drafts["same"] > 0 and drafts["mixed"] == 0, "80 drafts: %s about the block the frame shares with the Demon alone" % str(drafts))
	w.day = sv_day
	dm.home_block = ev_homes[0]
	mn.home_block = ev_homes[1]
	og.home_block = og_home
	for id in homes:
		w.by_id[id].home_block = homes[id]
	# Relayed by a Medium, the same reading clears the same way (Codex on #955).
	check(EvilFrames.clears_demon_frame(w, {"role": "medium", "data": {"dead": "x", "item": {"type": "reading", "entry": {"role": "magistrate", "data": {"nominator": other_good, "nominee": df, "same": true}}}}}), "a Medium relaying that 'same side' would clear it too")
	check(not EvilFrames.clears_demon_frame(w, {"role": "medium", "data": {"dead": "x", "item": {"type": "reading", "entry": {"role": "magistrate", "data": {"nominator": other_good, "nominee": df, "same": false}}}}}), "and relaying 'different teams' there doesn't")
	# Refilling an empty Demon frame slot (the Revenant turned it) keeps the Minion frame's story.
	var keeper = w.evil_team()[0]
	var bf_was: Dictionary = keeper.bluff_frame.duplicate(true)
	keeper.bluff_frame[sg] = ["kept"]
	var df_was: String = str(w.evil_plan.get("demon_frame", ""))
	w.evil_plan["demon_frame"] = ""
	Evil._pick_demon_frame(w, "test: empty slot")
	check(keeper.bluff_frame.get(sg, []) == ["kept"], "filling an empty Demon frame slot keeps what the Minion frame's story holds (%s)" % str(keeper.bluff_frame))
	w.evil_plan["demon_frame"] = df_was
	keeper.bluff_frame = bf_was
	# And refilling an empty Minion frame slot keeps the Demon frame's story (Codex on #955).
	keeper.bluff_frame[df] = ["kept"]
	var sg_was: String = str(w.evil_plan.get("scapegoat", ""))
	w.evil_plan["scapegoat"] = ""
	Evil._pick_scapegoat(w, "test: empty Minion slot")
	check(keeper.bluff_frame.get(df, []) == ["kept"], "filling an empty Minion frame slot keeps what the Demon frame's story holds (%s)" % str(keeper.bluff_frame))
	w.evil_plan["scapegoat"] = sg_was
	w.evil_plan["demon_frame"] = df_was
	keeper.bluff_frame = bf_was
	# The morning review never makes the Demon frame the scapegoat evil kept, even a fallback kept
	# with no Minion candidate (Codex on #955: a lone good soul under a told Seer "yes").
	var day_was: int = w.day
	var alive_keep: Dictionary = {}
	for x in w.living_good():
		alive_keep[x.id] = true
		if x.id != sg:
			x.alive = false
	w.day = maxi(2, w.day)
	w.evil_plan["scapegoat"] = sg
	w.evil_plan["demon_frame"] = ""
	keeper.bluff_frame[sg] = ["kept"]
	Evil.review_scapegoat(w)
	check(str(w.evil_plan.get("demon_frame", "")) != str(w.evil_plan.get("scapegoat", "")), "the morning review keeps the Demon frame off the scapegoat with one good soul left (%s, %s)" % [str(w.evil_plan.get("demon_frame", "")), str(w.evil_plan.get("scapegoat", ""))])
	check(keeper.bluff_frame.get(sg, []) == ["kept"] or str(w.evil_plan.get("scapegoat", "")) != sg, "and an empty Demon frame slot wipes no frame memory")
	for id in alive_keep:
		w.by_id[id].alive = true
	w.day = day_was
	w.evil_plan["scapegoat"] = sg_was
	w.evil_plan["demon_frame"] = df_was
	keeper.bluff_frame = bf_was
	# An untold Medium relay that would clear the Demon frame is held at a recheck, though the
	# assessor skips Medium readings, and spoken again once it no longer would (Codex on #955).
	var relay: Dictionary = {"role": "medium", "day": w.day, "data": {"dead": "x", "item": {"type": "reading", "entry": {"role": "magistrate", "data": {"nominator": other_good, "nominee": df, "same": true}}}}, "text": "x", "fake": true, "shared": false, "true": false, "why": "evil fabrication: test", "vet": {"outcome": "ok", "record": "stale"}}
	keeper.info_log.append(relay)
	Evil.recheck_lies(w, keeper)
	check(relay.get("quiet", false) and relay.get("frame_held", false), "a Medium relay clearing the Demon frame is kept quiet at a recheck")
	relay["data"]["item"]["entry"]["data"]["same"] = false
	Evil.recheck_lies(w, keeper)
	check(not relay.get("quiet", false) and not relay.has("frame_held"), "and spoken again once it no longer clears them")
	keeper.info_log.erase(relay)
	# An Augur's Cold where the Demon frame was that day clears them (Codex on #955).
	var dfn = w.by_id[df]
	var tk: String = w.time_key(1, 0)
	var place_was = dfn.history.get(tk, "")
	dfn.history[tk] = "tavern"
	check(EvilFrames.clears_demon_frame(w, {"role": "augur", "day": 1, "data": {"level": "cold", "phase": 0, "loc": "tavern"}}), "an Augur's Cold at the place the Demon frame was would clear it")
	check(not EvilFrames.clears_demon_frame(w, {"role": "augur", "day": 1, "data": {"level": "hot", "phase": 0, "loc": "tavern"}}), "a Hot there doesn't")
	dfn.history[tk] = place_was
	# A recheck (Codex on #955): an untold made-up Seer 'no' that now clears the Demon frame isn't
	# volunteered as it stands: changed for one that spares them, or kept quiet.
	var liar = w.evil_team()[0]
	w.evil_plan["bluffs"][liar.id] = "seer"
	var e_no: Dictionary = {"role": "seer", "day": 1, "data": {"pair": [df, other_good], "yes": false}, "text": "x", "fake": true, "shared": false, "true": false, "why": "evil fabrication: test", "vet": {"outcome": "ok", "record": "stale"}}
	liar.info_log.append(e_no)
	Evil.recheck_lies(w, liar)
	var after: Dictionary = liar.info_log[liar.info_log.size() - 1]
	check(not EvilFrames.clears_demon_frame(w, after) or after.get("quiet", false), "rechecked, a lie that would clear the Demon frame is changed or kept quiet (%s)" % str(after.get("data", {})))
	check(after.has("vet"), "and what it would tell is vetted, so later rechecks still see it")
	liar.info_log.pop_back()
	# Already vetted against today's record, and even slipped: the frame check still runs, since
	# the frame can move without the record changing (Codex on #955).
	for outcome in ["ok", "slipped"]:
		var e_cur: Dictionary = {"role": "seer", "day": 1, "data": {"pair": [df, other_good], "yes": false}, "text": "x", "fake": true, "shared": false, "true": false, "why": "evil fabrication: test", "vet": {"outcome": outcome, "record": FabricationCheck.record_key(w)}}
		liar.info_log.append(e_cur)
		Evil.recheck_lies(w, liar)
		var a2: Dictionary = liar.info_log[liar.info_log.size() - 1]
		check(not EvilFrames.clears_demon_frame(w, a2) or a2.get("quiet", false), "vetted against today's record (%s), a lie clearing the Demon frame is still changed or kept quiet" % outcome)
		liar.info_log.pop_back()
	# A reading backfilled for a bluff taken up later (a Clerk's first-night pair, say) never
	# clears the Demon frame either (Codex on #955).
	var bf_bad := 0
	var bf_made := 0
	for k in range(12):
		w.rng.seed = 7000 + k
		liar.info_log = liar.info_log.filter(func(x): return str(x.get("role", "")) != "clerk")
		var was_day: int = w.day
		Evil.backfill_start_reading(w, liar, "clerk")
		w.day = was_day
		var made: Array = liar.info_log.filter(func(x): return str(x.get("role", "")) == "clerk")
		if made.is_empty():
			continue
		bf_made += 1
		if EvilFrames.clears_demon_frame(w, made[0]) and not made[0].get("quiet", false):
			bf_bad += 1
	check(bf_made > 0 and bf_bad == 0, "a backfilled Clerk reading never volunteers a word for the Demon frame (%d made)" % bf_made)
	liar.info_log = liar.info_log.filter(func(x): return str(x.get("role", "")) != "clerk")
	# Only the Demon frame left as a good soul a frame can hold (Codex on #955): it becomes the
	# scapegoat, with no Demon frame, and the night kill doesn't fail on an empty scapegoat.
	var saved_plan: Dictionary = w.evil_plan.duplicate(true)
	var alive_was: Dictionary = {}
	for x in w.living_good():
		alive_was[x.id] = true
		if x.id != df:
			x.alive = false
	w.evil_plan["scapegoat"] = ""
	Evil._pick_scapegoat(w, "test: only the Demon frame left")
	check(str(w.evil_plan["scapegoat"]) == df and str(w.evil_plan.get("demon_frame", "")) == "", "with only the Demon frame left, it becomes the scapegoat (%s)" % str(w.evil_plan["scapegoat"]))
	w.evil_plan["mood"] = "cunning"
	w.evil_plan["scapegoat"] = ""
	Evil.choose_kill_target(w)
	check(true, "the cunning Demon's kill copes with no scapegoat")
	for id in alive_was:
		w.by_id[id].alive = true
	w.evil_plan = saved_plan
	# A Medium's relay of a reading speaks as the gift it relays (Codex on #955): an Archivist's
	# reading relayed is a Minion story, a Seer's "yes" a Demon one; a relayed sighting stays the
	# Medium's own kind.
	var arch_relay: Dictionary = {"role": "medium", "data": {"dead": "x", "item": {"type": "reading", "entry": {"role": "archivist", "data": {}}}}}
	var seer_relay: Dictionary = {"role": "medium", "data": {"dead": "x", "item": {"type": "reading", "entry": {"role": "seer", "data": {"pair": [df, sg], "yes": true}}}}}
	var sight_relay: Dictionary = {"role": "medium", "data": {"dead": "x", "item": {"type": "sighting", "who": df}}}
	check(EvilFrames.entry_frame_kind(arch_relay) == EvilFrames.entry_frame_kind({"role": "archivist", "data": {}}) and EvilFrames.entry_frame_kind(arch_relay) == "minion", "a relayed Archivist reading is a Minion story (%s)" % EvilFrames.entry_frame_kind(arch_relay))
	check(EvilFrames.entry_frame_kind(seer_relay) == "demon", "a relayed Seer 'yes' is a Demon story (%s)" % EvilFrames.entry_frame_kind(seer_relay))
	check(EvilFrames.entry_frame_kind(sight_relay) == EvilFrames.entry_frame_kind({"role": "medium", "data": {}}), "a relayed sighting keeps the Medium's own kind")
	# Choosing from readings (step 2, Michael Dec 12): a true reading the town heard leans its
	# innocent toward the frame its gift speaks to. Sharp evil (Insight 1) always notices. Read as
	# what the one added reading changes, over whatever the deal's own readings already say.
	var teller = w.living_good().filter(func(x): return x.id != df and x.id != sg)[0]
	var innocent = w.living_good().filter(func(x): return x.id != df and x.id != sg and x.id != teller.id)[0]
	var d0 = w.demon()
	var ins_was = d0.traits.get("insight", 0.5)
	d0.traits["insight"] = 1.0
	var log_was: Array = teller.info_log.duplicate(true)
	var base_d: float = Evil._reading_lean(w, innocent.id, "demon")
	var base_m: float = Evil._reading_lean(w, innocent.id, "minion")
	teller.info_log.append({"role": "seer", "day": w.day, "data": {"pair": [w.demon_id, innocent.id], "yes": true}, "text": "x", "shared": true, "true": true})
	var unheard_d: float = Evil._reading_lean(w, innocent.id, "demon") - base_d
	check(is_equal_approx(unheard_d, 0.0), "a reading marked shared but never told the town leans nobody (Codex on #972: a Medium's retrieval)")
	var plog_was: Array = w.public_log.duplicate(true)
	w.public_event("reading", [w.demon_id, innocent.id], innocent.id, {"reading": {"role": "archivist", "src": innocent.id, "made": w.day}})
	check(is_equal_approx(Evil._reading_lean(w, innocent.id, "demon") - base_d, 0.0), "another telling that names the same pair doesn't count as this reading heard (Codex on #972)")
	var pair_before: Array = teller.info_log[-1]["data"]["pair"].duplicate()
	Evil._reading_lean(w, innocent.id, "demon")
	check(teller.info_log[-1]["data"]["pair"] == pair_before, "weighing a reading leaves it as it was (Codex on #972)")
	w.public_log = plog_was.duplicate(true)
	# A Medium's made-up relay credited to the teller, with the same gift and night but another
	# pair, isn't the real reading heard (Codex on #972).
	var fake_relay: Dictionary = {"role": "medium", "day": w.day, "data": {"dead": teller.id, "item": {"type": "reading", "entry": {"role": "seer", "day": w.day, "data": {"pair": [innocent.id, teller.id], "yes": true}, "fake": true}}}}
	w.public_event("reading", Gifts.implicated(fake_relay["data"]["item"]["entry"]), teller.id, {"reading": Gifts.identity("x", fake_relay)})
	check(is_equal_approx(Evil._reading_lean(w, innocent.id, "demon") - base_d, 0.0), "a fabricated relay with the teller's gift and night but another pair isn't this reading heard (Codex on #972)")
	w.public_log = plog_was.duplicate(true)
	w.public_event("reading", [w.demon_id, innocent.id], teller.id, {"reading": Gifts.identity(teller.id, teller.info_log[-1])})
	var seer_d: float = Evil._reading_lean(w, innocent.id, "demon") - base_d
	var seer_m: float = Evil._reading_lean(w, innocent.id, "minion") - base_m
	check(is_equal_approx(seer_d, Tuning.Evil.FRAME_READING_LEAN) and is_equal_approx(seer_m, 0.0), "a Seer 'yes' on the Demon and an innocent leans the innocent toward the Demon frame, not the Minion frame (%+.2f, %+.2f)" % [seer_d, seer_m])
	teller.info_log = log_was.duplicate(true)
	teller.info_log.append({"role": "archivist", "day": w.day, "data": {"pair": [innocent.id, teller.id], "role": "poisoner"}, "text": "x", "shared": true, "true": true})
	w.public_event("reading", [innocent.id, teller.id], teller.id, {"reading": Gifts.identity(teller.id, teller.info_log[-1])})
	var arch_d: float = Evil._reading_lean(w, innocent.id, "demon") - base_d
	var arch_m: float = Evil._reading_lean(w, innocent.id, "minion") - base_m
	check(is_equal_approx(arch_m, Tuning.Evil.FRAME_READING_LEAN) and is_equal_approx(arch_d, 0.0), "an Archivist pair leans only toward the Minion frame (%+.2f, %+.2f)" % [arch_m, arch_d])
	d0.traits["insight"] = 0.0
	teller.info_log = log_was.duplicate(true)
	teller.info_log.append({"role": "seer", "day": w.day, "data": {"pair": [w.demon_id, innocent.id], "yes": true}, "text": "x", "shared": true, "true": true})
	check(is_equal_approx(float(Evil._reading_lean(w, innocent.id, "demon")), 0.0), "evil with no Insight notices none of it")
	# Told by a friend after the teller's death, the teller's own entry stays unshared but counts
	# once the town has heard it; a Medium's copy of it doesn't count again (Codex on #972).
	d0.traits["insight"] = 1.0
	teller.info_log = log_was.duplicate(true)
	w.public_log = plog_was.duplicate(true)
	teller.info_log.append({"role": "seer", "day": w.day, "data": {"pair": [w.demon_id, innocent.id], "yes": true}, "text": "x", "shared": false, "true": true})
	w.public_event("reading", [w.demon_id, innocent.id], innocent.id, {"reading": Gifts.identity(teller.id, teller.info_log[-1])})
	var relayed_d: float = Evil._reading_lean(w, innocent.id, "demon") - base_d
	var medium = w.living_good().filter(func(x): return x.id != teller.id and x.id != innocent.id)[0]
	var med_log: Array = medium.info_log.duplicate(true)
	medium.info_log.append({"role": "medium", "day": w.day, "data": {"dead": teller.id, "item": {"type": "reading", "entry": teller.info_log[-1].duplicate(true)}}, "text": "x", "shared": true, "true": true})
	var with_medium_d: float = Evil._reading_lean(w, innocent.id, "demon") - base_d
	check(is_equal_approx(relayed_d, Tuning.Evil.FRAME_READING_LEAN) and is_equal_approx(with_medium_d, relayed_d), "a reading the town heard through a relay counts once, a Medium's copy not again (%+.2f, %+.2f)" % [relayed_d, with_medium_d])
	medium.info_log = med_log
	teller.info_log = log_was
	w.public_log = plog_was
	d0.traits["insight"] = ins_was
	# The kill: the Demon frame spared as the scapegoat was, the Minion frame half as much.
	var parts_d: Dictionary = _kill_parts(w, df)
	var parts_m: Dictionary = _kill_parts(w, sg)
	# More so for each night a claimant worth killing has lived through, unless their reading named the Demon (Michael, Dec 13; test_spared_frame): this
	# deal's may have claimed already.
	var outlived: int = 0 if Evil.intel_threat(w.demon(), df) > 0.0 else Evil.spared_frame_nights(w, w.by_id[df])
	check(is_equal_approx(float(parts_d.get("keep_demon_frame", 0.0)), Tuning.Evil.KILL_KEEP_SCAPEGOAT * (1.0 + Tuning.Evil.SPARED_FRAME_NIGHT_GROWTH * outlived)), "the Demon frame is spared at night as the scapegoat was (%d nights outlived)" % outlived)
	check(is_equal_approx(float(parts_m.get("keep_scapegoat", 0.0)), Tuning.Evil.KILL_KEEP_SCAPEGOAT * Tuning.Evil.MINION_FRAME_KILL_SPARE), "the Minion frame half as much")
	# Votes: evil hangs either frame.
	check(Evil.evil_vote(w, w.evil_team()[0], df, 0) == true or w.evil_team()[0].id == df, "evil votes to hang its Demon frame if the town turns on it")
	# The full push at five alive: evil pushes the Demon frame.
	var killed: Array = []
	for n in w.living():
		if w.living().size() <= EvilFrames.FULL_PUSH_ALIVE:
			break
		if n.id != sg and n.id != df and not n.is_evil():
			n.alive = false
			killed.append(n)
	check(w.living().size() > EvilFrames.FULL_PUSH_ALIVE or EvilFrames.push_target(w) == df, "at five alive evil pushes the Demon frame")
	for n in killed:
		n.alive = true
	_check_brakes(w, sg, df, other_good, mate_id)
	_accuse(w, {sg: 0, df: 0})
	# Proven innocent: replaced the same evening (Michael, Dec 11).
	check(EvilFrames.proven_innocent(w, df) == Evil.proven_innocent(w, df), "the same proof as evil's own check")
	w.public_event("ward_announced", [df], df)
	check(EvilFrames.frame(w, "demon") == "", "proven innocent (a ward announced): no Demon frame until it's replaced")
	Evil.on_proven_innocent(w, df)
	var df2: String = str(w.evil_plan.get("demon_frame", ""))
	check(df2 != "" and df2 != df and df2 != str(w.evil_plan["scapegoat"]) and EvilFrames.frame(w, "demon") == df2, "replaced the same evening by someone else (%s)" % df2)
	# One frame (a scripted case that fixes only the scapegoat): both frames are the scapegoat.
	w.evil_plan["one_frame"] = true
	var sg_now: String = str(w.evil_plan["scapegoat"])
	check(EvilFrames.frame(w, "demon") == sg_now and EvilFrames.frame(w, "minion") == sg_now, "one frame: both are the scapegoat")
	w.evil_plan["one_frame"] = false
	w.by_id[sg_now].alive = false
	check(EvilFrames.frame(w, "minion") == "", "dead: no frame")
	w.by_id[sg_now].alive = true
	print("Evil frames: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Whether the Demon notices a frame's load today, as EvilFrames.braked rolls it.
func _noticed(w, id: String) -> bool:
	var ins: float = clampf(float(w.demon().traits.get("insight", 0.5)), 0.0, 1.0)
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, "frame_plenty", w.day, id])
	return r.randf() < Tuning.Evil.FABRICATION_NOTICE_BASE + Tuning.Evil.FABRICATION_NOTICE_INSIGHT * ins

## The public record's accusations replaced: for each id, that many different people accused them today.
func _accuse(w, counts: Dictionary) -> void:
	w.public_log = w.public_log.filter(func(ev): return str(ev.get("kind", "")) != "accusation")
	for id in counts:
		for n in w.npcs.filter(func(x): return x.id != id).slice(0, counts[id]):
			w.public_event("accusation", [id], n.id)

## The brakes (two frames, section 6; Michael, Dec 12 and 23).
func _check_brakes(w, sg: String, df: String, other_good: String, mate_id: String) -> void:
	var d0 = w.demon()
	var ins_was = d0.traits.get("insight", 0.5)
	d0.traits["insight"] = 1.0
	var day0: int = w.day
	var hi: int = Tuning.Evil.FRAME_ACCUSERS
	var lo: int = hi - 1
	for k in range(60):
		w.day = day0 + k
		if _noticed(w, sg) and _noticed(w, df):
			break
	check(_noticed(w, sg) and _noticed(w, df), "a day the Demon notices both frames' load (day %d)" % w.day)
	_accuse(w, {sg: lo, df: lo})
	check(not EvilFrames.braked(w, sg) and EvilFrames.push_target(w) == sg and EvilFrames.plant_target(w) == df, "two accusers: no brakes")
	_accuse(w, {sg: lo, df: lo})
	w.public_event("accusation", [sg], w.public_log[-1].by if w.public_log[-1].subjects == [sg] else w.public_log.filter(func(ev): return ev.kind == "accusation" and ev.subjects == [sg])[0].by)
	check(EvilFrames.recent_accusers(w, sg) == lo, "someone who accuses them again isn't counted twice")
	_accuse(w, {sg: hi, df: lo})
	for ev in w.public_log:
		if ev.kind == "accusation":
			ev.day = w.day - 1
	check(EvilFrames.recent_accusers(w, sg) == hi, "yesterday's accusers count")
	for ev in w.public_log:
		if ev.kind == "accusation":
			ev.day = w.day - 2
	check(EvilFrames.recent_accusers(w, sg) == 0 and not EvilFrames.braked(w, sg), "those of the day before don't")
	_accuse(w, {sg: hi, df: lo})
	check(EvilFrames.braked(w, sg) and EvilFrames.push_target(w) == df and EvilFrames.frame_for(w, "archivist") == df and EvilFrames.plant_target(w) == df, "the Minion frame suspected plenty: evil's next lies and accusations go to the Demon frame")
	check(EvilFrames.push_target(w, true) == sg and EvilFrames.frame_for(w, "archivist", true) == sg and EvilFrames.is_frame(w, sg), "unbraked for the Storyteller's rules, and still a frame evil votes to hang")
	# By hand: nobody has spoken up for the Minion frame, and no reading has cleared them, so the town could still believe it (EvilFrames.believable; Michael, Jan 1).
	w.spoken_for.erase(sg)
	w.relayed_readings.clear()
	w.public_log = w.public_log.filter(func(ev): return not (str(ev.kind) == "clear" and sg in ev.subjects))
	_accuse(w, {sg: lo, df: hi})
	check(EvilFrames.plant_target(w) == sg and EvilFrames.frame_for(w, "seer_yes") == sg and EvilFrames.push_target(w) == sg, "the Demon frame suspected plenty: the plant and a Seer 'yes' go to the Minion frame")
	_accuse(w, {sg: hi, df: hi})
	check(EvilFrames.all_braked(w) and EvilFrames.push_target(w) == "" and EvilFrames.plant_target(w) == "" and EvilFrames.frame_for(w, "seer_yes") == "", "both suspected plenty: evil accuses and plants against nobody")
	check(EvilFrames.bluff_target(w, "seer") != "", "a made-up reading still has someone to aim at, then is swapped for one that spares the frames")
	var face: String = str(load("res://sim/content.gd").role_def("changeling").pick_face(w, w.by_id[mate_id]).get("face", ""))
	check(face != "" and face != sg and face != df, "both braked: the Changeling wears neither frame's face, its fallback too (Codex on #974; %s)" % face)
	var mate = w.by_id[mate_id]
	var framing: Dictionary = {"role": "seer", "day": w.day, "data": {"pair": [sg, other_good], "yes": true}}
	var framing2: Dictionary = {"role": "seer", "day": w.day, "data": {"pair": [df, other_good], "yes": true}}
	var harmless: Dictionary = {"role": "seer", "day": w.day, "data": {"pair": [other_good, mate_id], "yes": false}}
	var alts: Callable = func(): return [{"entry": framing2}, {"entry": harmless}]
	check(Evil._spare_braked(w, mate, framing, alts).get("entry", {}) == harmless, "a made-up reading adding to a braked frame is swapped for one that adds to none")
	check(Evil._spare_braked(w, mate, harmless, alts).is_empty(), "one that adds to none is kept")
	check(Evil._spare_braked(w, mate, framing, func(): return [{"entry": framing2}]).is_empty(), "with no other, it's told as it is")
	check(Evil._alts_sparing_braked(w, alts).call() == [{"entry": harmless}], "the check on made-up readings can't rework one back into a braked frame (Codex on #974)")
	# An Augur names a place, not a person: Hot where a braked frame was then adds to them (Codex on #974).
	var Cn = load("res://sim/content.gd")
	var loc: String = str(Cn.LOCATIONS.keys()[0])
	var tk: String = w.time_key(1, 0)
	var hist_was = w.by_id[sg].history.get(tk, null)
	w.by_id[sg].history[tk] = loc
	var hot: Dictionary = {"role": "augur", "day": 1, "data": {"level": "hot", "phase": 0, "loc": loc}}
	check(sg in Evil._brake_named(w, hot) and not (sg in Evil._brake_named(w, {"role": "augur", "day": 1, "data": {"level": "cold", "phase": 0, "loc": loc}})), "an Augur's Hot where the Minion frame was adds to them; a Cold doesn't")
	check(Evil._spare_braked(w, mate, hot, func(): return [{"entry": harmless}]).get("entry", {}) == harmless, "so a braked frame's Augur Hot is swapped too")
	if hist_was == null:
		w.by_id[sg].history.erase(tk)
	else:
		w.by_id[sg].history[tk] = hist_was
	check(EvilFrames.bluff_target(w, "seer", true) == df and EvilFrames.plant_target(w, true) == df, "the Storyteller's broken Medium reads the frames unbraked (Codex on #974)")
	# Careless: a day it doesn't notice, it keeps on.
	for k in range(60):
		w.day = day0 + k
		if not _noticed(w, sg):
			break
	_accuse(w, {sg: hi, df: lo})
	check(not _noticed(w, sg) and not EvilFrames.braked(w, sg) and EvilFrames.push_target(w) == sg, "not noticed (an Insight roll): it keeps on at the Minion frame")
	w.day = day0
	# Two evil voices don't speak against the same frame on the same day.
	if w.meeting is Dictionary:
		var acc_was: Array = w.meeting.get("accusations", []).duplicate(true)
		var plog_was: Array = w.public_log.duplicate(true)
		w.public_log = w.public_log.filter(func(ev): return not (str(ev.get("kind", "")) == "accusation" and int(ev.get("day", -1)) == w.day))
		w.meeting["accusations"] = [{"by": mate_id, "target": sg}]
		var other_evil = w.evil_team().filter(func(m): return m.id != mate_id)
		check(not MindMeeting._mate_accused_today(w, mate, sg), "its own accusation isn't a teammate's")
		if not other_evil.is_empty():
			check(MindMeeting._mate_accused_today(w, other_evil[0], sg) and not MindMeeting._mate_accused_today(w, other_evil[0], df), "a teammate's accusation of the Minion frame today, not of the Demon frame")
		w.meeting["accusations"] = acc_was
		w.public_log = plog_was
	d0.traits["insight"] = ins_was

## The night kill's named parts for one person, as choose_kill_target scores them.
func _kill_parts(w, id: String) -> Dictionary:
	Evil.choose_kill_target(w)
	for e in range(w.dlog.entries.size() - 1, -1, -1):
		var le: Dictionary = w.dlog.entries[e]
		var sc = le["data"].get("scores", {})
		if le["type"] == "think" and sc is Dictionary and sc.has(id) and sc[id] is Dictionary and sc[id].has("parts"):
			return sc[id]["parts"]
	return {}
