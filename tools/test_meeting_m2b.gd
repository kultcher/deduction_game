## Meeting plan M2b (docs/meeting_flow_plan.md section 3, Step 3): the podium press.
##   - Opens after the defence, once per nomination; voting or a statement skips/closes it;
##     a silenced nominee can't be pressed.
##   - press role: public claim, hint or refusal (refusal: pressure, public receipt);
##     press readings once claimed; press night: a public account the town hears, kept on
##     record; an evil walker never tells the truth of its night; press card routes by card.
##   - Everything said is heard by every other living listener.
extends SceneTree

const GameMeeting = preload("res://game/game_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")
const C = preload("res://sim/content.gd")
const Game = preload("res://game/game.gd")
const MindPodium = preload("res://sim/mind_podium.gd")
const Mind = preload("res://sim/mind.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var _checks: int = 0
var _fails: int = 0


func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)


func _init() -> void:
	_test_flow()
	_test_press_role()
	_test_press_night_public()
	_test_evil_walker()
	_test_cards()
	_test_silenced()
	print("Meeting M2b: %d checks, %d failures" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)


func _meeting_game(sd: int, day: int = 2):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 7)
	if g.state == "approach":
		g.command("decline")
	g.w.day = day
	g.w.phase = C.EVENING
	g.stream_meeting = false
	GameMeeting._start_meeting(g)
	return g


## Play the town forward (passively) to a day's meeting.
func _played_game(sd: int, day: int):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 7)
	for i in range(80):
		if g.w.day >= day and g.state == "meeting":
			break
		match g.state:
			"night":
				g.command("sleep")
			"meeting":
				g.command("done" if g.town_quiet else "wait")
			"nomination":
				g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			"approach":
				g.command("decline")
			_:
				g.command("wait")
	return g


func _heard_by_town(g, d) -> bool:
	var prefix: String = "podium:%s:" % d.id
	for l in g.w.living():
		if l == d:
			continue
		# Evil listeners hear through their good self (the shadow); their own ledger stays empty.
		var mind = l.shadow if l.is_evil() else l
		if mind == null or not mind.ledger.keys().any(func(k): return str(k).begins_with(prefix)):
			return false
	return true


func _unclaimed(g) -> Array:
	var free: Array = g.w.living().filter(func(n): return not n.silenced and g.w.can_nominate("player", n.id) == "")
	var out: Array = free.filter(func(n): return not n.claim_public)
	return out if not out.is_empty() else free


func _test_flow() -> void:
	var g = _meeting_game(8401)
	var t = _unclaimed(g)[0]
	var out: String = g.command("nominate %s raw" % t.name.to_lower())
	_check(g.w.meeting.pending.get("press", "") == "open" and "press role" in out, "the press opens after the defence and the prompt offers it")
	g.command("press night")
	_check(g.w.meeting.pending.get("press", "") == "done", "a press is spent once used")
	var again: String = g.command("press role")
	_check("already had your chance" in again and g.state == "nomination", "only one press per nomination")
	var early: String = g.command("vote no")
	_check("isn't open yet" in early and g.state == "nomination", "the vote waits for Proceed after a press")
	g.command("hear")
	g.command("vote no")
	_check(g.state == "meeting", "voting after Proceed resolves the nomination as before")
	var g2 = _meeting_game(8402)
	var t2 = _unclaimed(g2)[0]
	var case2: int = GameBoard.file_deduction(g2, {"type": "evil", "a": t2.id}, [g2.board.filter(func(c): return c.get("kind", "") in ["sighting", "info", "claim"])[0].n])
	g2.command("nominate %s raw" % t2.name.to_lower())
	g2.command("case %d" % case2)
	_check(g2.statement_used and g2.w.meeting.pending.get("press", "") == "closed" and "already had your chance" in g2.command("press night"),
		"putting a case closes the press (the case comes after it)")
	var g3 = _meeting_game(8403)
	var t3 = _unclaimed(g3)[0]
	g3.command("nominate %s raw" % t3.name.to_lower())
	var refused: String = g3.command("vote no")
	_check("isn't open yet" in refused and g3.state == "nomination", "voting straight away is refused: the vote waits for Proceed")
	g3.command("hear")
	_check(g3.w.meeting.pending.get("press", "") == "closed", "Proceeding without pressing closes the press")
	g3.command("vote no")
	_check(g3.state == "meeting", "Proceeding straight away skips the press, then the vote resolves")
	var g4 = _meeting_game(8404)
	var t4 = _unclaimed(g4)[0]
	g4.command("nominate %s raw" % t4.name.to_lower())
	g4.command("press skip")
	_check(g4.w.meeting.pending.get("press", "") == "skipped" and g4.state == "nomination", "'press skip' holds your peace and keeps the nomination open")
	var gated: String = g4.command("vote no")
	_check("isn't open yet" in gated and g4.state == "nomination", "a skipped press still waits for Proceed before the vote")
	g4.command("hear")
	g4.command("vote no")
	_check(g4.state == "meeting", "and Proceed opens it")


func _test_press_role() -> void:
	var seen: Dictionary = {}
	for sd in range(8410, 8440):
		if seen.size() == 3:
			break  # claim, hint and refusal all checked
		var g = _meeting_game(sd)
		var cands: Array = _unclaimed(g)
		if cands.is_empty():
			continue
		var t = cands[0]
		# Lean the outcome: private people refuse, open pressured ones claim.
		t.traits["privacy"] = 0.95 if sd % 2 == 0 else 0.05
		t.pressure = 0.0 if sd % 2 == 0 else 2.0
		g.command("nominate %s raw" % t.name.to_lower())
		var p0: float = t.pressure
		g.command("press role")
		var outcome: String = ""
		if t.claim_public:
			outcome = "claim"
		elif g.board.any(func(c): return c.get("kind", "") == "hint" and c.get("source", "") == t.id):
			outcome = "hint"
		elif g.board.any(func(c): return c.get("kind", "") == "refusal" and c.get("source", "") == t.id):
			outcome = "refusal"
		if outcome == "" or seen.has(outcome):
			continue
		seen[outcome] = true
		match outcome:
			"claim":
				_check(g.board.any(func(c): return c.get("kind", "") == "claim" and c.get("source", "") == t.id) and g.w.public_claims.any(func(pc): return pc.who == t.id),
					"press role: a public claim goes on the board and on the town's record")
			"hint":
				_check(t.max_tier >= 2 and _heard_by_town(g, t), "press role: a hint is public and every listener hears it")
			"refusal":
				_check(t.pressure > p0 and _heard_by_town(g, t), "press role: a refusal raises their pressure and the town hears it")
	_check(seen.has("claim") and seen.has("hint") and seen.has("refusal"), "press role produces claims, hints and refusals across the sample (%s)" % ", ".join(PackedStringArray(seen.keys())))
	# Once claimed, the gift press asks for readings instead.
	var g = _meeting_game(8441)
	var claimed: Array = g.w.living().filter(func(n): return n.claim_public and g.w.can_nominate("player", n.id) == "")
	if not claimed.is_empty():
		var c = claimed[0]
		var opts: Dictionary = MindPodium.options(g.w, c)
		_check(opts.gift in ["readings", ""], "a claimed nominee is pressed for readings, not their gift (%s)" % opts.gift)
	else:
		_check(false, "case 8441 has a claimed nominee to press (Steward Nov 19 silent skip)")


func _test_press_night_public() -> void:
	var g = _meeting_game(8450)
	var t = _unclaimed(g)[0]
	g.command("nominate %s raw" % t.name.to_lower())
	var before: int = g.board.size()
	g.command("press night 1")
	var cards: Array = g.board.slice(before)
	_check(cards.any(func(c): return c.get("kind", "") in ["alibi", "refusal"] and c.get("source", "") == t.id),
		"press night: their account goes on the board")
	_check(_heard_by_town(g, t), "press night: every other listener hears the account")
	# And their shared model takes it in as testimony (Shared.prepare reads 'tell' receipts).
	var listener = g.w.living().filter(func(l): return l != t and not l.is_evil())[0]
	var heard: Array = listener.ledger.keys().filter(func(k): return str(k).begins_with("podium:%s:" % t.id))
	var rid: String = listener.ledger[heard[0]].meta.workshop_card.id if not heard.is_empty() else ""
	g.w.defer_beliefs = false
	Mind.refresh_beliefs(g.w, listener, "test")
	_check(rid != "" and rid in listener.workshop_state.get("facts", []), "a listener's shared model reasons with the press answer")
	_check(t.dialogue_memory.get("night_accounts", {}).has("1"), "press night: the account is kept on record for later questions")
	_check(not g.w.meeting.pending.get("case_facts", []).is_empty(), "what the press shook loose feeds the trial's case facts")
	_check(g.w.dlog.entries.any(func(e): return e.get("type", "") == "podium_press" and e.get("target", "") == t.id), "the press is logged")


func _test_evil_walker() -> void:
	var ran: int = 0
	# Two games found by the scenario (tools/fixture_seeds.gd), not named seeds: the day-3
	# meeting with the Demon alive, nominable and out the night before (burdens prototype:
	# 8301/8305 moved).
	var Seeds = preload("res://tools/fixture_seeds.gd")
	var pick: Callable = func(g):
		var dm = g.w.demon()
		if dm == null or not dm.alive or g.w.can_nominate("player", dm.id) != "":
			return {}
		return {"ok": true} if str(dm.history.get(g.w.time_key(g.w.day - 1, C.NIGHT), "home")).begins_with("night:") else {}
	var games: Array = []
	var from: int = Seeds.SEEDS_FROM
	for k in 2:
		var f: Dictionary = Seeds.search(3, pick, 7, from)
		if f.is_empty():
			break
		games.append([f.seed, f.g])
		from = int(f.seed) + 1
	for pair in games:
		var sd: int = pair[0]
		var g = pair[1]
		var nd: int = g.w.day - 1
		var t = g.w.demon()
		ran += 1
		var was_out: bool = str(t.history.get(g.w.time_key(nd, C.NIGHT), "home")).begins_with("night:")
		g.command("nominate %s raw" % t.name.to_lower())
		var before: int = g.board.size()
		var res: Dictionary = MindPodium.press_night(g.w, t, nd, true)
		_check(was_out and res.outcome in ["lie", "refusal", "duty"], "case %d: the demon out last night lies, refuses or tells its bluff's duty (%s)" % [sd, res.outcome])
		_check(not res.facts.any(func(f): return f.get("kind", "") == "secret" or (f.get("kind", "") == "alibi" and not f.get("home", true) and not f.get("duty_claim", false))),
			"case %d: and never gives away where it really was" % sd)
	_check(ran == 2, "both evil-walker cases reach a meeting with the Demon nominable (%d of 2; Steward Nov 19 silent skip)" % ran)


func _test_cards() -> void:
	var g = _meeting_game(8460)
	var t = _unclaimed(g)[0]
	var day_card: Dictionary = {"kind": "sighting", "subject": [t.id], "phase": C.MORNING, "day": 1, "text": "x"}
	var night_card: Dictionary = {"kind": "sighting", "subject": [t.id], "phase": C.NIGHT, "day": 1, "block": t.home_block, "source": "player", "text": "y"}
	_check(not MindPodium.card_fits(g.w, t, day_card), "a daytime sighting isn't something to press them on")
	_check(MindPodium.card_fits(g.w, t, night_card), "a night sighting of them is")
	_check(not MindPodium.card_fits(g.w, t, {"kind": "sighting", "subject": ["nobody"], "phase": C.NIGHT, "day": 1, "text": "z"}), "a card about someone else isn't")
	g.command("nominate %s raw" % t.name.to_lower())
	var res: Dictionary = MindPodium.press_card(g.w, t, night_card, true)
	_check(res.get("mode", "") == "night" and int(res.get("night", -1)) == 1, "a night sighting card presses their account of that night")
	var g2 = _meeting_game(8461)
	var t2 = _unclaimed(g2)[0]
	g2.command("nominate %s raw" % t2.name.to_lower())
	var out: String = g2.command("press card 1")
	_check(g2.state == "nomination" and (g2.w.meeting.pending.press == "open" or g2.w.meeting.pending.press == "done"), "press card with an unfitting card is refused without spending the press (%s)" % out.substr(0, 60))

	# Night Watch sighting (stored as kind "info", role "nightwatch") routes to night-account
	# press rather than press_readings, even when the nominee is already out with nothing left.
	# Built from what the game could produce (Dec 7 fixture rule): each reading comes from a
	# real holder of its gift, the rival claim from an evil soul (only evil lies about a gift),
	# and the nominee claims the gift it holds, one with nothing left to tell once shared.
	var pick_nw: Callable = func(game):
		var w = game.w
		var arch: Array = w.npcs.filter(func(n): return n.role == "archivist")
		var watch: Array = w.npcs.filter(func(n): return n.role == "nightwatch")
		if arch.is_empty() or watch.is_empty():
			return {}
		for tgt in _unclaimed(game):
			if tgt.is_evil() or tgt.claim_public or tgt == arch[0] or tgt == watch[0]:
				continue
			if MindPodium.options(w, tgt).gift == "":
				continue
			# A gift that runs dry once shared: no readings, or a start reading it holds.
			if C.has_readings(tgt.role) and not (tgt.role in C.START_ROLES and tgt.info_log.any(func(e): return str(e.get("role", tgt.role)) == tgt.role)):
				continue
			var rivals: Array = w.npcs.filter(func(n): return n.is_evil() and n != tgt)
			if rivals.is_empty():
				continue
			return {"target": tgt, "archivist": arch[0], "watch": watch[0], "rival": rivals[0]}
		return {}
	# Check the cast on the bare deal first (cheap), and play only those deals to the meeting:
	# few deals hold both gifts, and playing every seed to Day 2 cost minutes.
	var has_cast: Callable = func(game):
		var roles: Array = game.w.npcs.map(func(n): return n.role)
		return {"ok": true} if "archivist" in roles and "nightwatch" in roles else {}
	var nw_fx: Dictionary = {}
	for npcs in [7, 10]:
		var from: int = FixtureSeeds.SEEDS_FROM
		# Up to 12 cast-matching deals within 240 seeds: a deal's Day 2 shifts with every change to
		# play, so a narrow window broke when main moved (#928's first CI run).
		for attempt in 12:
			var deal: Dictionary = FixtureSeeds.search_deal(has_cast, npcs, from, FixtureSeeds.SEEDS_FROM + 240 - from)
			if deal.is_empty():
				break
			from = int(deal.seed) + 1
			var game = FixtureSeeds.play_to_meeting(int(deal.seed), 2, npcs)
			if game == null:
				continue
			var found: Dictionary = pick_nw.call(game)
			if not found.is_empty():
				found["g"] = game
				nw_fx = found
				break
		if not nw_fx.is_empty():
			break
	_check(not nw_fx.is_empty(), "fixture found a Day 2 meeting with an Archivist, a Night Watch, an evil rival and an unclaimed good nominee")
	if nw_fx.is_empty():
		return
	var g3 = nw_fx.g
	g3.stream_meeting = false
	var nw_target = nw_fx.target
	var arch_n = nw_fx.archivist
	var watch_n = nw_fx.watch
	var rival_n = nw_fx.rival
	var out1: bool = FixtureSeeds.was_out(g3.w, nw_target, 1)
	var pair_reading: Dictionary = {"kind": "info", "role": "archivist", "source": arch_n.id, "day": 0, "subject": [nw_target.id, rival_n.id], "data": {"pair": [nw_target.id, rival_n.id], "role": str(rival_n.role)}, "text": "pair"}
	var alibi_card: Dictionary = {"kind": "alibi", "source": nw_target.id, "subject": [nw_target.id], "day": 1, "phase": C.NIGHT, "home": not out1, "block": nw_target.home_block, "text": "account"}
	var own_claim: Dictionary = {"kind": "claim", "source": nw_target.id, "subject": [nw_target.id], "role": str(nw_target.role), "text": "own claim"}
	var rival_claim: Dictionary = {"kind": "claim", "source": rival_n.id, "subject": [rival_n.id], "role": str(nw_target.role), "text": "rival claim"}
	var nw_seen: Dictionary = {"kind": "info", "role": "nightwatch", "source": watch_n.id, "day": 1, "subject": [nw_target.id], "data": {"block": nw_target.home_block, "who": nw_target.id, "out": true}, "text": "nw saw"}
	var nw_empty: Dictionary = {"kind": "info", "role": "nightwatch", "source": watch_n.id, "day": 1, "subject": [nw_target.id], "data": {"block": nw_target.home_block, "who": nw_target.id, "out": false}, "text": "nw quiet"}
	_check(MindPodium.card_fits(g3.w, nw_target, pair_reading) and MindPodium.card_category(g3.w, nw_target, pair_reading) == "gift", "unclaimed nominee can be pressed on an Archivist reading naming them")
	_check(not MindPodium.card_fits(g3.w, nw_target, alibi_card) and not MindPodium.card_fits(g3.w, nw_target, own_claim), "alibi and own claim have no set podium response")
	_check(MindPodium.card_category(g3.w, nw_target, nw_empty) == "gift", "a Night Watch that didn't see them is a reading naming them, like any other: it asks for their gift, not their night")
	FixtureSeeds.inject_claim(nw_target, str(nw_target.role))
	for e in nw_target.info_log:
		e["shared"] = true
	_check(FixtureSeeds.claim_issues(g3.w).is_empty(), "fixture claims are ones the game could make (%s)" % str(FixtureSeeds.claim_issues(g3.w)))
	_check(MindPodium.options(g3.w, nw_target).gift == "", "test fixture has no remaining gift/readings press (%s)" % nw_target.role)
	# One that calls them evil can still be put to them, to answer the reading itself (Michael, Dec 23); one that
	# doesn't (a Seer's "no") can't.
	_check(MindPodium.card_category(g3.w, nw_target, pair_reading) == "reading", "a reading that calls the nominee evil still fits once they've told the town everything")
	var no_reading: Dictionary = {"kind": "info", "role": "seer", "source": arch_n.id, "day": 0, "subject": [nw_target.id, rival_n.id], "data": {"pair": [nw_target.id, rival_n.id], "yes": false}, "text": "no"}
	_check(not MindPodium.card_fits(g3.w, nw_target, no_reading), "but one that doesn't no longer fits")
	_check(MindPodium.card_fits(g3.w, nw_target, rival_claim) and MindPodium.card_category(g3.w, nw_target, rival_claim) == "claim", "rival public claim still fits as counter-claim")
	_check(MindPodium.card_fits(g3.w, nw_target, nw_seen) and MindPodium.card_category(g3.w, nw_target, nw_seen) == "night", "Night Watch report seeing them fits as a night press even after a public claim with nothing left to tell")
	g3.command("nominate %s raw" % nw_target.name.to_lower())
	var nw_res: Dictionary = MindPodium.press_card(g3.w, nw_target, nw_seen, true)
	_check(nw_res.get("mode", "") == "night" and int(nw_res.get("night", -1)) == 1 and nw_res.get("outcome", "") != "nothing_new", "press_card routes Night Watch report to night account (%s)" % str(nw_res.get("outcome", "")))


func _test_silenced() -> void:
	var g = _meeting_game(8470)
	var t = _unclaimed(g)[0]
	t.silenced = true
	g.command("nominate %s raw" % t.name.to_lower())
	_check(g.w.meeting.pending.get("press", "") == "silenced", "a silenced nominee can't be pressed")
	var out: String = g.command("press night")
	_check("taken their voice" in out and g.state == "nomination", "and the command says why without spending anything")
	_check(MindPodium.options(g.w, t).silenced, "options() reports them silenced")
