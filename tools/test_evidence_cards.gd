## Evidence on the board: cards and their provenance, corroboration, sightings and vigils, wards, traces, false-reading causes.
## Merged from: test_backlog_batch3, test_backlog_batch4, test_fixes, test_playtest_followups, test_playtest_regressions.
extends SceneTree
const GameScreens = preload("res://game/game_screens.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const GameDayNight = preload("res://game/game_day_night.gd")
const GameConversation = preload("res://game/game_conversation.gd")
const GameBoard = preload("res://game/game_board.gd")
const MainActions = preload("res://ui/main_actions.gd")
const MainPickers = preload("res://ui/main_pickers.gd")

const Game = preload("res://game/game.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const CardList = preload("res://ui/card_list.gd")
const Mind = preload("res://sim/mind.gd")
const Speech = preload("res://tools/speech.gd")
const Canvas = preload("res://workshop/canvas_model.gd")
const Live = preload("res://game/workshop_canvas.gd")

var checks = 0
var fails = 0
var failures = 0
var _checks = 0
var _fails = 0


func _init() -> void:
	# Whether a made-up sighting is worth telling has its own suite (test_invented_sightings); here evil tells what it has.
	preload("res://sim/invented_sightings.gd").enabled = false
	call_deferred("_main")


func _main() -> void:
	await _run_backlog_batch3()
	_run_backlog_batch4()
	_run_fixes()
	_run_playtest_followups()
	_run_playtest_regressions()
	print("Evidence: cards: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## One shared check helper (the merged suites used both names).
func check(ok: bool, label: String) -> void:
	_count(ok, label)


func _check(ok: bool, label: String) -> void:
	_count(ok, label)


func _count(ok: bool, label: String) -> void:
	checks += 1
	_checks += 1
	if not ok:
		fails += 1
		failures += 1
		_fails += 1
		printerr("FAIL: " + label)


# ---------------------------------------------------------------- from test_backlog_batch3

func _run_backlog_batch3() -> void:
	await ward_warnings()
	totem_signpost()
	ward_evidence()
	bot_options()


# ---------------------------------------------------------------- from test_backlog_batch4

func _run_backlog_batch4() -> void:
	false_reading_causes()


# ---------------------------------------------------------------- from test_fixes

func _run_fixes() -> void:
	_roads()
	_home_cards()
	_haunts()
	_corroboration()
	_victim_trace()
	_cite_provenance()
	_relay_unnamed()


# ---------------------------------------------------------------- from test_playtest_followups

func _run_playtest_followups() -> void:
	ward_promise()


# ---------------------------------------------------------------- from test_playtest_regressions

func _run_playtest_regressions() -> void:
	_public_sighting()
	_vigil_leavers_only()
	_multi_subject_vigil_no_collateral_note()


# ---- test_backlog_batch3


func fresh(count: int = 10):
	var g = Game.new()
	g.detailed_logging = false
	g.log_dir = "user://batch3_tests"
	g.new_case(4242, count)
	return g


func ward_warnings():
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	var g = scene.g
	var person = g.w.living_good()[0]
	g.events = []
	GameConversation._offer_command(g, person, "ward")
	check(g.w.tools.ward == 1 and g.offer.ward == person.id and Game.render(g.events).contains("Promising does not spend your ward; keeping the promise does"), "ward promises explain the limit and do not consume the tool")
	g.state = "night"
	scene._ward_target = person.id
	MainActions.refresh(scene)
	await process_frame
	var buttons: Array = scene.actions.get_children().filter(func(n): return n is Button and "ward" in n.text.to_lower())
	check(buttons.size() >= 3 and buttons.all(func(b): return "1 left, once per case" in b.text), "every direct-night Ward button displays the remaining limit")
	var dialog = MainPickers.confirm_ward(scene, person.id)
	check(dialog.dialog_text == "This spends your only ward. Ward %s?" % person.name and g.w.tools.ward == 1, "direct UI warding asks for confirmation before spending")
	dialog.canceled.emit()
	await process_frame
	check(g.w.tools.ward == 1 and g.state == "night", "canceling a ward confirmation spends nothing")
	var output = g.command("ward " + person.id)
	check(g.w.tools.ward == 0 and g.ward_log.has(1) and "You chalk a warding sigil" in output, "typed ward commands go straight through and consume exactly one use")
	for i in range(3): await process_frame
	scene.free()


func totem_signpost():
	var g = fresh()
	g.w.totem = {"loc": "well", "material": "market", "day": 1, "owner": g.w.minion().id}
	g.events = []
	var rng = g.w.rng.state
	g.loc = "well"
	GameDayNight._search(g)
	check(g.board.any(func(c): return c.kind == "totem" and "The Revenant will hide another." in c.text), "totem-burned receipt warns of another totem")
	check(g.events.any(func(e): return e.k == "headline" and e.kind == "totem" and "The Revenant will hide another." == e.subtitle), "totem warning also appears as a headline")
	check(g.w.totem.is_empty() and g.w.rng.state == rng, "totem signpost preserves burn behavior and RNG")


func ward_evidence():
	var g = fresh()
	var target = g.w.living_good()[0]
	for n in g.w.living_good():
		n.role = "clerk"
		n.secret_mod = ""
	# The one claimed Seer among spent Clerks: whom the Demon wants most tonight. It used to be picked because evil had
	# been out near them, which counts for nothing since #1380.
	target.role = "seer"
	FixtureSeeds.inject_claim(target, "seer", true)
	# The burdens are gone, so evil's knowledge of who was dealt the Ill-Omened goes too: left in,
	# the Demon spares the target as better hanged than killed, and nothing attacks the ward.
	g.w.evil_plan["omen_holder"] = ""
	# Nor a Poisoner, for the same reason: it strikes first and goes for the Seer too, and the Demon passes over someone just
	# poisoned (Michael, Dec 24; #1436). A Scion does nothing at night.
	var poisoner = g.w.living_with_role("poisoner")
	if poisoner != null:
		poisoner.role = "scion"
	g.state = "night"
	g.command("ward " + target.id)
	var spent: Array = g.board.filter(func(c): return c.kind == "ward")
	var sigils: Array = g.board.filter(func(c): return c.kind == "scorched_sigil")
	check(spent.size() == 1 and spent[0].target == target.id and spent[0].loc == "home_" + target.id and spent[0].night == 1, "spending a ward records protectee, door and night")
	check(g.w.ward_saves.any(func(save): return save.target == target.id and save.night == 1) and sigils.size() == 1, "an actual blocked attack leaves one scorched-sigil card next morning")
	# "An attack", not "the Demon": a ward stops a Hexer or a Maniac too (Michael, Dec 21).
	check(sigils.size() == 1 and "an attack came to that door" in str(sigils[0].text) and not ("Demon" in str(sigils[0].text)), "the sigil card says an attack came, without saying whose")
	if sigils.is_empty(): return
	var sigil: Dictionary = sigils[0]
	check(sigil.private and not sigil.learned.any(func(d): return d.public), "the newly found sigil is player-only")
	var other = g.w.minion()
	for n in g.w.living():
		n.trust_cap = 1.0
		n.trust = 0.3
	g.state = "talk"
	g.talk_with = other
	g.questions_left = 3
	other.silenced = true
	var deliveries = g.workshop_deliveries.size()
	g.command("present %d" % sigil.n)
	# Trust is the warded one's only; every listener takes the sigil as a claim proven right (Michael, Dec 12).
	check(is_equal_approx(other.trust, 0.3) and str(other.claim_record.get(target.id, {}).get("type", "")) == "good" and g.questions_left == 2, "private showing counts for even an evil/silenced listener as a claim proven right, gives it no trust, and costs one question")
	g.command("present %d" % sigil.n)
	check(is_equal_approx(other.trust, 0.3) and other.claim_record.size() == 1, "repeated private showing changes nothing more")
	g.state = "meeting"
	g.presented_today = false
	g.command("present %d" % sigil.n)
	check(is_equal_approx(target.trust, 0.5) and is_equal_approx(other.trust, 0.3), "meeting showing grants protectee +0.20 total")
	check(g.w.living().all(func(n): return n == target or (is_equal_approx(n.trust, 0.3) and str(n.claim_record.get(target.id, {}).get("type", "")) == "good")), "every other living NPC, either alignment, takes it as a claim proven right and no trust (Michael, Dec 12)")
	check(not g.presented_today and g.shown_protection.has(int(sigil.n)) and sigil.learned.any(func(d): return d.public) and not sigil.private, "meeting showing leaves the day's floor free and makes the receipt public")
	var trust_now: float = target.trust
	g.command("present %d" % sigil.n)
	check(is_equal_approx(target.trust, trust_now) and g.shown_protection.size() == 1, "a protection receipt is shown to the town once")
	check(g.workshop_deliveries.size() == deliveries, "showing protection context does not invent a shared-model adapter")
	var second = GameBoard.add_card(g, {"kind": "scorched_sigil", "subject": [other.id], "source": "evidence", "target": other.id, "text": "Another distinct sigil", "private": true})
	other.trust = 0.49
	other.trust_cap = 0.5
	GamePresentation._show_ward_context(g, g.board[second - 1], [other])
	check(is_equal_approx(other.trust, 0.5), "sigil trust honors existing caps")
	g.new_case(4242, 10)
	check(g.sigil_heard.is_empty(), "new cases reset per-sigil reward ownership")


func bot_options():
	var Bot = preload("res://tools/autoplay.gd")
	var g = fresh()
	var n = g.w.living_good()[0]
	g.state = "talk"
	g.talk_with = n
	g.questions_left = 2
	n.max_tier = 3
	n.claimed_role = "seer"
	var used = {}
	check(Bot.new_talk_option(g, used) == "offer ward", "bot offers an available ward to a known info claimant")
	g.offer = {"ward": n.id}
	check(Bot.new_night_option(g) == "ward " + n.id, "bot keeps its ward promise before ordinary night choices")
	check(Bot.new_talk_option(g, used).begins_with("ask check "), "bot requests a disclosed Seer's gift")
	check(Bot.new_talk_option(g, used) == "", "bot does not repeat a free offer or gift request")
	g.questions_left = 1
	check(Bot.new_talk_option(g, used).begins_with("ask about "), "bot asks about another person to learn haunts, traits and relationships")
	g.pending_request = {"kind": "confidence"}
	check(Bot.new_talk_option(g, used) == "yes" and Bot.new_action_kind(g, "yes") == "answer_confidence", "bot answers and counts confidence requests")
	g.pending_request = {"kind": "protect", "what": "ward"}
	check(Bot.new_talk_option(g, used) == "no", "bot answers protection requests without promising a second incompatible action")
	g.offer = {}
	check(Bot.new_talk_option(g, used) == "yes" and Bot.new_action_kind(g, "yes") == "answer_protection", "bot accepts and counts feasible protection requests")
	g.pending_request = {}
	n.grievances = [{"apologised": false}]
	check(Bot.new_talk_option(g, {}) == "apologise 1", "bot apologises for a player-visible grievance")
	n.grievances = []
	n.max_tier = 0
	n.claim_public = false
	check(Bot.new_talk_option(g, {}) == "offer vigil", "hidden role assignments do not influence the bot's protection offer")
	g.offer = {"vigil": {n.id: n.home_block}}
	check(Bot.new_night_option(g) == "vigil " + n.home_block, "bot keeps a vigil promise")
	for role in ["warden", "nightwatch"]:
		n.claimed_role = role
		n.max_tier = 3
		g.questions_left = 2
		var command = Bot.new_talk_option(g, {})
		check(command.begins_with("ask guard " if role == "warden" else "ask watch "), "bot covers each other supported gift request")
		check(Bot.new_action_kind(g, command) == ("request_guard" if role == "warden" else "request_watch"), "run-summary classification counts each gift action")


# ---- test_backlog_batch4


func backlog_batch4__fresh():
	var g = Game.new()
	g.detailed_logging = false
	g.log_dir = "user://batch4_tests"
	g.new_case(4242, 10)
	return g


func false_reading_causes():
	var g = backlog_batch4__fresh()
	var n = g.w.living_good()[0]
	n.role = "medium"
	n.secret_mod = ""
	n.poisoned = false
	var rng = g.w.rng.state
	for explicit in ["red herring Agnes", "Marked reads as evil", "evil fabrication: cover"]:
		var entry = {"text": "diagnostic false result", "data": {}, "true": false, "why": explicit}
		g.w._add_info(n, entry)
		check(n.info_log[-1].why == explicit and g.w.dlog.entries[-1].data.why == explicit, "stored and exported false reading preserve explicit cause: " + explicit)
	for impaired in ["poisoned", "delusional"]:
		n.poisoned = impaired == "poisoned"
		n.secret_mod = "delusional" if impaired == "delusional" else ""
		g.w._add_info(n, {"text": "diagnostic false result", "data": {}, "true": false})
		check(n.info_log[-1].why == impaired, "current impairment is recorded at creation: " + impaired)
	n.secret_mod = ""
	n.poisoned = false
	g.w._add_info(n, {"text": "relayed fake", "data": {"item": {"type": "reading", "lie": true, "entry": {"fake": true, "why": "evil fabrication: cover"}}}, "true": false})
	check("evil fabrication relayed from the dead" in n.info_log[-1].why and "cover" in n.info_log[-1].why, "healthy Medium records the fabricated relay's provenance")
	g.w._add_info(n, {"text": "unknown false path", "data": {}, "true": false, "why": "?"})
	check(n.info_log[-1].why.begins_with("fallback:") and not n.info_log[-1]["true"], "unrecorded cause is explicit fallback without changing truth status")
	g.w.dlog.add("info", n.id, "", {"text": "old missing reason", "true": false, "why": "?"})
	g.w.dlog.add("fake_info", n.id, "", {"text": "old fake reason"})
	var output = GameScreens._lies(g)
	check(not "(?)" in output and "cause was not recorded" in output and "old fake reason (evil fabrication)" in output, "lies summary handles older missing causes without inventing past impairment")
	check(g.w.rng.state == rng, "diagnostic cause annotation consumes no random draws")


# ---- test_fixes


func _game(sd: int, size: int = 10):
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(sd, size)
	return g


func _victim_trace() -> void:
	var victim_excluded = true
	var demon_always_matches = true
	var extra_passer_spawned = false
	for seed_v in range(7140, 7160):
		var g = _game(seed_v, 7)
		var w = g.w
		var victim = w.living_good()[0]
		var d = w.demon()
		w.night_walkers = [{"id": victim.id, "block": victim.home_block, "path": [victim.home_block], "why": "keeping watch"}]
		w._kill(victim)
		var sc1: Dictionary = w.scenes["scene_" + victim.id]
		victim_excluded = victim_excluded and sc1["traces"].size() == 1 and (victim.id not in sc1.get("passer_ids", []))
		demon_always_matches = demon_always_matches and w.actor_fits_trace_truth(d, sc1["traces"][0])
		var next_victim = w.living_good()[0]
		var passer = w.living_good()[1]
		w.night_walkers = [{"id": passer.id, "block": next_victim.home_block, "path": [next_victim.home_block], "why": "passing by"}]
		w._kill(next_victim)
		var sc2: Dictionary = w.scenes["scene_" + next_victim.id]
		demon_always_matches = demon_always_matches and sc2["traces"].any(func(t): return w.actor_fits_trace_truth(d, t))
		if sc2["traces"].size() == 2 and sc2["traces"].any(func(t): return w.actor_fits_trace_truth(passer, t)):
			extra_passer_spawned = true
	_check(victim_excluded, "a victim's own night walk never spawns a second passer trace at their cottage")
	_check(demon_always_matches and extra_passer_spawned, "Demon trace is always present and eligible passers can add a second trace")


func _roads() -> void:
	var direct = true
	for a in C.BLOCKS:
		for b in C.BLOCKS:
			if a != b and C.route(a, b).size() != 2:
				direct = false
	_check(direct, "every block has its own road to every other (routes are home -> destination)")


func _home_cards() -> void:
	var g = _game(7101)
	var board_homes: Array = g.board.filter(func(c): return c["kind"] == "home")
	var homes: Array = g.profile_receipts.filter(func(c): return c["kind"] == "home")
	var works: Array = g.profile_receipts.filter(func(c): return c["kind"] == "work")
	_check(board_homes.is_empty(), "main case board starts free of home-card clutter")
	_check(homes.size() == g.w.npcs.size() and works.size() == g.w.npcs.size(), "one hidden home and work profile receipt per resident at the start")
	_check(homes.all(func(c): return g.w.by_id[c["subject"][0]].home_block == c["block"]), "home profile receipts say where each person really lives")


func _talk_to(g, n) -> void:
	g.state = "talk"
	g.talk_with = n
	g.questions_left = 3
	g.free_repeats = 0
	g.talk_offered = false
	g.talk_approached = false
	g.loc = n.loc if C.LOCATIONS.has(n.loc) else "tavern"


func _haunts() -> void:
	# Setup-only deal (CLAUDE.md's fixture rule): the scenario sets workplaces, haunts
	# and friendships by hand, so the search only supplies a 10-NPC cast.
	var found: Dictionary = FixtureSeeds.search_deal(func(gg): return {"cast": true} if gg.w.npcs.size() >= 4 else {}, 10)
	_check(not found.is_empty(), "a 10-NPC deal for the haunt-sharing scenario exists")
	var g = found.g
	var w = g.w
	var t = w.npcs[1]
	_check(g.profile_data(t.id)["haunts"] == "", "nobody's haunts are known at the start")
	# A speaker who doesn't know the target's haunts never reveals them, however chatty
	# and trusting (Michael, Dec 16): not a friend, no shared workplace or haunt.
	t.work = "chapel"
	t.haunts = ["tavern", "graveyard"]
	var stranger = w.npcs[2]
	stranger.work = "smithy"
	stranger.haunts = ["mill", "well"]
	stranger.friends = []
	stranger.traits.discretion = 0.0
	stranger.trust = 1.0
	stranger.silenced = false
	for k in range(6):
		_talk_to(g, stranger)
		g.command("ask about " + t.id)
	_check(g.known_haunts.get(t.id, []).is_empty(), "asking someone who doesn't know their haunts reveals none")
	w.npcs[3].friends = [t.id]   # a friend knows both haunts, so the loop below can land
	var told = false
	for n in w.npcs:
		if n == t:
			continue
		n.traits.discretion = 0.0
		n.trust = 1.0
		n.silenced = false
		for k in range(6):
			_talk_to(g, n)
			g.command("ask about " + t.id)
			if g.known_haunts.has(t.id):
				told = true
				break
		if told:
			break
	_check(told and g.known_haunts[t.id].all(func(x): return x in t.haunts), "asking a chatty, trusting person about someone can reveal their haunts")
	_check(g.profile_receipts.any(func(c): return c["kind"] == "haunt" and c["subject"] == [t.id]) and not g.board.any(func(c): return c["kind"] == "haunt"), "a revealed haunt creates a hidden profile receipt without cluttering the main board")
	_check(g.profile_data(t.id)["haunts"] != "", "the profile shows haunts once you've been told")


## A reason is citable only to an audience that already has it (Oct 19 provenance fix).
func _corroboration() -> void:
	var g = _game(7130)
	var w = g.w
	g.board = []
	g._card_keys = {}
	g._fact_keys = {}
	var ids: Array = w.living().map(func(n): return n.id)
	var x: String = ids[0]
	var y: String = ids[1]
	var wit = w.by_id[ids[2]]
	var listener = w.by_id[ids[3]]
	var mine = GameBoard.add_card(g, {"kind": "conversation", "subject": [x, y], "block": "square", "loc": "tavern", "day": 1, "phase": 0, "source": "player", "text": "You saw X and Y talking"})
	var theirs = GameBoard.add_card(g, {"kind": "sighting", "subject": [x], "block": "square", "day": 1, "phase": 0, "source": wit.id, "text": "W saw X on the square"})
	_check(wit.id in g.board[mine - 1].get("corroborated_by", []) and "player" in g.board[theirs - 1].get("corroborated_by", []), "the same fact from you and a witness: each card names the other source")
	_check("also seen by" in CardList.line_for(g.board[mine - 1]), "the card list says who else saw it")
	var plain = {"kind": "sighting", "subject": [x], "source": "player", "text": "x"}
	_check(not g.board[mine - 1].get("corroborated_by", []).is_empty() and plain.get("corroborated_by", []).is_empty(), "corroborated card records its independent witness while an uncorroborated card stays bare")
	# A witness asked about a pair you saw yourself still says so, but it backs your card instead of
	# making a new one (Michael, Dec 22; they used to leave it out).
	var seen = GameBoard.seen_pairs(g)
	_check(not seen.is_empty(), "your own conversation cards are known as seen pairs")
	var n = w.by_id[ids[4]]
	n.traits.discretion = 0.0
	n.traits["insight"] = 1.0
	n.beliefs.append({"kind": "saw", "who": x, "loc": "tavern", "block": "square", "day": 1, "phase": 0, "how": "street", "with": y})
	w.day = 1
	w.phase = 1
	var r = Mind.answer_today(w, n, "morning", "", seen)
	var t: String = Speech.said(r["lines"][0])
	_check(w.by_id[x].name in t and w.by_id[y].name in t, "a pair you saw yourself is named like anyone else (%s)" % t)
	_check(r["facts"].any(func(f): return f.get("silent", false)), "...as silent backing")
	var had: Array = g.board.filter(func(c): return x in c.get("subject", [])).map(func(c): return c.n)
	GameBoard._facts(g, r["facts"])
	_check(g.board.filter(func(c): return x in c.get("subject", [])).map(func(c): return c.n) == had, "...with no new card about them")
	_check(n.id in g.board[mine - 1].get("corroborated_by", []), "...which lands on your card")


func _setup_private_reading(sd: int, size: int = 10):
	return _private_reading_in(_game(sd, size))


func _private_reading_in(g):
	var w = g.w
	var good: Array = w.living_good()
	var n = good[0]
	var t = good[1]
	var x = good[2]
	n.role = "seer"
	n.claimed_role = ""
	n.claim_public = false
	# Their own gift is part of what they know: replace the dealt role's own claim and
	# reading too, or the shared model sees a Seer reading in another gift's hands.
	n.ledger = {}
	Mind.hear_claim(w, n, n.id, "seer", 1.5, "own")
	n.info_log = [{"day": 0, "role": "seer", "data": {"pair": [t.id, x.id], "yes": true},
		"text": "I learned that one of %s and %s is the demon" % [t.name, x.name], "shared": false, "true": false, "why": "test"}]
	n.applied_info = 0
	n.told_readings = 0
	Mind.update_from_own_info(w)
	return [g, w, n, t]


func _cite_provenance() -> void:
	var r = _setup_private_reading(7200)
	var w = r[1]
	var n = r[2]
	var t = r[3]
	var rs = Mind.reason_status(w, n, t.id)
	_check(str(rs.get("eid", "")).begins_with("info:%s:" % n.id), "the reason records its source: their own reading (%s)" % str(rs.get("eid", "")))
	_check(rs["kind"] == "private" and rs["strength"] > 0.8, "an unshared Seer yes is a private, strong reason")
	_check(Mind.citable_reason(w, n, t.id, "town") == "" and Mind.citable_reason(w, n, t.id, "player") == "", "a private reason can't be cited to anyone")
	n.told_readings = 1
	_check(Mind.reason_status(w, n, t.id)["kind"] == "player", "told to the player privately: the player's to hear")
	_check(Mind.citable_reason(w, n, t.id, "player") != "" and Mind.citable_reason(w, n, t.id, "town") == "", "citable to the player, not the town")
	n.info_log[0]["shared"] = true
	_check(Mind.citable_reason(w, n, t.id, "town") != "", "once shared at the meeting, citable to the town")


## Meeting-flow step 2: the nominee's defence moves.
## Twenty deals, not ten (Dec 12): over ten, the direct median sat on two deals where hearing the
## Seer moved the listener not at all, and Michael's bluff rule (#966) moved it from +0.017 to 0.
const RELAY_DEALS := 20

func _relay_unnamed() -> void:
	# Over twenty deals from the fixture range, not one seed (#804 moved seed 7340's into an outlier, where the listener's
	# whole picture shifted at once). In each: three good people with no reason of their own
	# about the target before hearing anything. One hears the Seer's private reading and relays
	# it to the second; the third hears it from the Seer.
	var deals := 0
	var all_uncited := true
	var kinds: Array = []
	var named_ok := true
	var text := ""
	var relayed_moves: Array = []
	var direct_moves: Array = []
	var from: int = FixtureSeeds.SEEDS_FROM
	var eligible := func(g) -> Dictionary:
		var rr = _private_reading_in(g)
		# "No reason of their own" is read after a refresh: an NPC that hasn't had one yet holds
		# none, and its first refresh (on hearing the Seer) would also count its own sightings, one
		# of which may be citable (a window sighting; Lantern, Dec 8, deals 100004 and 100014).
		var cands: Array = rr[1].living_good().filter(func(x): return x != rr[2] and x != rr[3])
		for x in cands:
			Mind.refresh_beliefs(rr[1], x, "test: before hearing the Seer")
		var fr: Array = cands.filter(func(x): return Mind.reason_status(rr[1], x, rr[3].id)["kind"] == "none")
		return {"r": rr, "fresh": fr} if fr.size() >= 3 else {}
	while deals < RELAY_DEALS:
		var found: Dictionary = FixtureSeeds.search_deal(eligible, 10, from, 5 * FixtureSeeds.SEEDS_COUNT)
		if found.is_empty():
			break
		from = int(found["seed"]) + 1
		var r = found["r"]
		var w = r[1]
		var seer = r[2]
		var t = r[3]
		var fresh: Array = found["fresh"]
		deals += 1
		var n = fresh[0]
		Mind.apply_info(w, n, seer, seer.info_log[0], 1.0)
		# Shared-model sizes (purge 2c): one relayed Seer ping moves the listener only a little
		# (the pair may hold the red herring), often below the citable cut. What matters is
		# that it is never a reason the listener can cite as their own or the town's.
		var rs = Mind.reason_status(w, n, t.id)
		kinds.append(rs["kind"])
		# shared_private: a joint reason built partly on the relay; still not citable as is.
		# private: the listener's own reading (taken with the others) once the relay lifts the target
		# over the reason bar (the acting layer's smaller moves lowered that bar; Dec 16). Never the
		# relayed reading itself.
		var own_reason: bool = rs["kind"] == "private" and str(rs.get("eid", "")).begins_with("info:%s:" % n.id)
		all_uncited = all_uncited and (rs["kind"] in ["relay", "none", "shared_private"] or own_reason) and Mind.citable_reason(w, n, t.id, "town") == ""
		var lis = fresh[1]
		var before = lis.suspicion[t.id]
		var lines: Array = []
		var facts: Array = []
		Mind.relay_reading(w, n, seer, seer.info_log[0], lines, facts)
		if text == "":
			text = lines[0]["text"]
		named_ok = named_ok and "the Seer" in lines[0]["text"] and not (seer.name in lines[0]["text"])
		relayed_moves.append(lis.suspicion[t.id] - before)
		var lis2 = fresh[2]
		var b2 = lis2.suspicion[t.id]
		Mind.apply_info(w, lis2, seer, seer.info_log[0], Mind.heard_weight(lis2, seer))
		direct_moves.append(lis2.suspicion[t.id] - b2)
	if deals < RELAY_DEALS:
		_check(false, "%d deals with three good people who hold no reason about the target (found %d)" % [RELAY_DEALS, deals])
		return
	_check(all_uncited, "a reading heard in private is a relay, not citable, and can't be quoted as is (%s)" % str(kinds))
	_check(named_ok, "the gift is named, the person isn't: %s" % text)
	# Medians: in a few deals the whole picture moves at once on hearing the Seer (the target's
	# chance can even fall), which would swamp a mean.
	relayed_moves.sort()
	direct_moves.sort()
	var mid: int = RELAY_DEALS / 2
	var rel_med: float = (relayed_moves[mid - 1] + relayed_moves[mid]) / 2.0
	var dir_med: float = (direct_moves[mid - 1] + direct_moves[mid]) / 2.0
	print("NOTE: relayed moves %s; direct moves %s" % [str(relayed_moves.map(func(x): return snappedf(x, 0.001))), str(direct_moves.map(func(x): return snappedf(x, 0.001)))])
	_check(dir_med > 0.0 and rel_med < dir_med * 0.6, "typically much weaker than hearing it from the Seer (median %.3f vs %.3f over %d deals)" % [rel_med, dir_med, deals])


# ---- test_playtest_followups


func playtest_followups__fresh():
	var g = Game.new()
	g.detailed_logging = false
	g.log_dir = "user://followup_tests"
	g.new_case(4242, 10)
	return g


func ward_promise():
	var g = playtest_followups__fresh()
	var w = g.w
	var n = w.living_good()[0]
	var neighbour = w.living_good()[1]
	n.home_block = "square"
	neighbour.home_block = "square"
	w.player_vigil = "market"
	w.day = 2
	for person in [n, neighbour]: person.trust = 0.5
	g.offer = {"vigil": {n.id: "square", neighbour.id: "square"}}
	g.protect_pending[n.id] = true
	g.ward_log[w.day] = n.id
	var rng = w.rng.state
	GameConversation._settle_offers(g)
	# A Lookout is on someone else's block now (Michael, Nov 29): a ward on their door no longer keeps it.
	check(is_equal_approx(n.trust, 0.35) and not n.fear_eased and not (n.id in g.divulge_due), "a ward on the promised person's door no longer keeps a vigil promise")
	check(is_equal_approx(neighbour.trust, 0.35) and not neighbour.fear_eased, "a ward does not fulfil another resident's vigil promise")
	check(g.offer.is_empty() and g.protect_pending.is_empty() and w.rng.state == rng, "settlement clears obligations without RNG draws")
	GameConversation._settle_offers(g)
	check(is_equal_approx(n.trust, 0.35), "settlement settles only once")
	n.trust = 0.5
	g.offer = {"ward": n.id, "vigil": {n.id: "square"}}
	GameConversation._settle_offers(g)
	check(is_equal_approx(n.trust, 0.41), "a ward and a vigil promised to one NPC settle as two promises (ward kept, vigil broken)")
	n.trust = 0.5
	g.offer = {"vigil": {n.id: "square"}}
	g.ward_log = {w.day - 1: n.id}
	GameConversation._settle_offers(g)
	check(is_equal_approx(n.trust, 0.35), "yesterday's ward does not keep tonight's promise")
	n.trust = 0.5
	w.player_vigil = "square"
	g.offer = {"vigil": {n.id: "square"}}
	GameConversation._settle_offers(g)
	check(is_equal_approx(n.trust, 0.56), "ordinary promised vigils retain their reward")


# ---- test_playtest_regressions


func playtest_regressions__game():
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(25923, 10)
	return g


func _public_sighting() -> void:
	var g = playtest_regressions__game()
	var w = g.w
	# An evil teller and a good scapegoat, chosen by alignment so the deal can move.
	var n = w.by_id[w.minion_ids[0]]
	var target = w.living_good()[-1]
	var b = {"kind": "saw", "who": target.id, "day": 1, "phase": C.NIGHT, "block": n.home_block, "how": "window", "detail": "street"}
	w.evil_plan["fake_sightings"][n.id + ":1"] = b
	var lines: Array = []
	var facts: Array = []
	w.day = 2
	w.meeting = {"accusations": []}
	w.evil_plan["scapegoat"] = target.id
	n.traits["insight"] = 1.0
	n.traits["confidence"] = 1.0
	n.pressure = 10.0
	Mind._public_accusation(w, n, lines, facts)
	_check(facts.size() == 1 and facts[0]["subject"] == [target.id] and facts[0]["source"] == n.id and facts[0]["day"] == 1, "a publicly cited fake sighting becomes usable, attributed evidence")
	var before: int = g.board.size()
	GameBoard._facts(g, facts)
	GameBoard._facts(g, facts)
	_check(g.board.size() == before + 1, "repeating the same public sighting does not duplicate its card")


func _vigil_leavers_only() -> void:
	var g = playtest_regressions__game()
	var w = g.w
	var a = w.npcs[0]
	var b = w.npcs[1]
	var lamp = w.npcs[2]
	a.home_block = "docks"
	b.home_block = "market"
	lamp.home_block = "square"
	w.night_walkers = [
		{"id": a.id, "block": "hill", "path": ["docks", "hill"], "why": "leaving docks for hill"},
		{"id": b.id, "block": "docks", "path": ["market", "docks"], "why": "arriving on docks"},
		{"id": lamp.id, "block": "square", "path": C.BLOCKS.keys(), "why": "walking the lamp route"},
	]
	w.player_vigil = "docks"
	w._night_sightings()
	# Since Nov 17 the vigil watches who leaves the block (docs/design/vigil.md option A).
	# Since Nov 19 a tour of every block is seen only from its walker's home block: the
	# Lamplighter lives on the Square, so a vigil on the Docks misses it.
	_check((a.id in w.player_vigil_seen) and not (b.id in w.player_vigil_seen) and not (lamp.id in w.player_vigil_seen),
		"player vigil spots residents leaving the block, not visitors arriving from another block nor the Lamplighter's tour from elsewhere")
	# The tour runs in the town's block order (the Square first) wherever the Lamplighter
	# lives, so the vigil reads their home, not the path (Codex on #300): a Lamplighter at
	# home on the Docks is seen by a Docks vigil, and not by a Square one.
	lamp.home_block = "docks"
	w.player_vigil_seen = []
	w._night_sightings()
	var seen_docks: bool = lamp.id in w.player_vigil_seen
	w.player_vigil = "square"
	w.player_vigil_seen = []
	w._night_sightings()
	_check(seen_docks and not (lamp.id in w.player_vigil_seen),
		"a Lamplighter living on the Docks is seen by a Docks vigil, not a Square one, though the tour starts on the Square")
	w.player_vigil = "docks"
	var watch_def = C.role_def("nightwatch")
	var shown: Array = watch_def.faces_out(w, w.npcs[3].id, "docks")
	_check(a.id in shown and b.id in shown,
		"Night Watch still sees both departing residents and arriving visitors on the watched block")


func _multi_subject_vigil_no_collateral_note() -> void:
	var g = playtest_regressions__game()
	var w = g.w
	var target = w.demon()
	var bystander = w.living_good()[0]
	var victim = w.living_good()[1]
	target.home_block = "docks"
	bystander.home_block = "market"
	victim.home_block = "hill"
	GameBoard.add_card(g, {"kind": "death", "source": "player", "subject": [victim.id], "night": 1, "block": "hill", "text": "Killed on hill"})
	var vig = GameBoard.add_card(g, {"kind": "sighting", "source": "player", "subject": [target.id, bystander.id], "day": 1, "phase": C.NIGHT, "block": "docks", "vigil": true, "text": "Night 1 vigil: saw both on the Docks."})
	var view: Dictionary = Live.view(g)
	var m = Canvas.new(view)
	var p = m.add_premise(target.id, "evil", Vector2.ZERO)
	m.connect_cards("e:" + Live.Evidence.normalize_card(g.board[vig - 1]).id, p)
	var listener = w.living_good()[2]
	var eval_res: Dictionary = preload("res://workshop/jury.gd").evaluate(view, m.compile(p), {"id": listener.id, "name": listener.name, "trust": 0.5, "confidence": 0.5, "insight": 0.9, "reasoning_mode": "bounded", "suspicion": {}, "npc_trust": {}, "reading_reliability": {}, "theories": {}, "ledger": {}, "case_memory": {}, "knowledge": {"self": listener.id, "good": [listener.id], "own_role": listener.role, "own_reports": [], "own_outings": {}}})
	_check(not eval_res.get("response", "").is_empty() and not eval_res.response.contains(bystander.name + "'s sighting"), "multi-subject vigil card produces a response without Seen elsewhere notes for unrelated bystanders")
