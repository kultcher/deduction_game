## The tutorial's scripted case (sim/tutorial_case.gd over sim/scripted_case.gd): the fixed deal,
## and nights 0 and 1 as docs/design/tutorial.md lays them out. An ordinary case is untouched.
##   godot --headless --path . --script res://tools/test_tutorial_case.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const TutorialCase = preload("res://sim/tutorial_case.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Social = preload("res://sim/social.gd")
const LogReplay = preload("res://tools/log_replay.gd")

var fails = 0
var checks = 0

func _init() -> void:
	_deal_and_night_0()
	_night_1()
	for pv in [[false, false], [true, false], [false, true], [true, true]]:
		_day_1_meeting(pv[0], pv[1])
	_day_2(false)
	_day_2(true)
	_day_3_morning()
	_replay_deals_the_same()
	_tavern_and_day_3_meeting()
	_lookout_asks()
	_day_3_waits_for_the_player()
	_walkthrough_fixes()
	_ordinary_untouched()
	print("Tutorial case: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _game():
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.detailed_logging = false
	g.new_case(TutorialCase.SEED, 7, TutorialCase.case_script(), TutorialCase.scripted())
	return g

func _reading(n, nd: int) -> Dictionary:
	for e in n.info_log:
		if int(e.get("day", -1)) == nd:
			return e
	return {}

func _deal_and_night_0() -> void:
	var w = _game().w
	var sc: Dictionary = TutorialCase.scripted()
	var ids: Array = w.npcs.map(func(n): return n.id)
	_check(ids == sc["cast"], "the town is the tutorial's seven")
	var roles_ok: bool = w.npcs.all(func(n): return n.role == sc["roles"][n.id] and n.home_block == sc["homes"][n.id])
	_check(roles_ok, "each holds its role and lives where the case says")
	_check(w.demon_id == "dorian" and w.minion_ids == ["hollis"], "Desmond is the Demon, Howell the Poisoner")
	_check(w.evil_plan["bluffs"]["hollis"] == "clerk" and w.evil_plan["bluffs"]["dorian"] == "magistrate", "Howell bluffs Clerk, Desmond Magistrate")
	_check(w.npcs.all(func(n): return str(n.secret_mod) == ""), "no burden is dealt")
	_check(w.by_id["constance"].red_herring == "bart", "Bartholomew is the Seer's Red Herring")
	var ag: Dictionary = _reading(w.by_id["agnes"], 0)
	_check(ag.get("data", {}).get("pair", []) == ["hollis", "nisha"] and ag.get("data", {}).get("role", "") == "poisoner", "night 0: Agnes learns Howell or Nisha is the Poisoner")
	_check(str(ag.get("text", "")).contains("Howell") and str(ag.get("text", "")).contains("Poisoner"), "in the Archivist's own words")
	var co: Dictionary = _reading(w.by_id["constance"], 0)
	_check(co.get("data", {}).get("pair", []) == ["dorian", "agnes"] and not bool(co.get("data", {}).get("yes", true)) and not bool(co.get("true", true)), "night 0: Constance, poisoned, gets a false No on Desmond and Agnes")
	_check(w.dlog.entries.any(func(e): return e["type"] == "poison" and e["actor"] == "hollis" and e["target"] == "constance" and int(e["day"]) == 0), "Howell poisons Constance on night 0")
	var ho: Dictionary = {}
	for e in w.by_id["hollis"].info_log:
		if e.get("fake", false):
			ho = e
	_check(ho.get("data", {}).get("pair", []) == ["dorian", "greta"] and ho.get("data", {}).get("role", "") == "magistrate", "Howell's Clerk lie: Desmond or Greta is the Magistrate")
	_check(str(ho.get("why", "")).begins_with("evil fabrication:"), "with its logged reason")
	var ni: Dictionary = _reading(w.by_id["nisha"], 0)
	_check(str(ni.get("data", {}).get("block", "")) == "docks" and ni.data.get("who", "") == "bart" and ni.data.get("out", true) == false, "Nisha watches the Docks, and doesn't see Bartholomew out (%s)" % str(ni.get("data", {})))

func _night_1() -> void:
	var g = _game()
	var w = g.w
	w.player_vigil = "market"
	w.resolve_night()
	_check(not w.by_id["bart"].alive, "night 1: Desmond kills Bartholomew")
	_check(w.by_id["greta"].poisoned, "Howell poisons Greta")
	_check("hollis" in w.player_vigil_seen and w.player_vigil_seen.size() == 1, "the Vigil on the Market sees only Howell leave (%s)" % str(w.player_vigil_seen))
	var ni: Dictionary = _reading(w.by_id["nisha"], 1)
	_check(str(ni.get("data", {}).get("block", "")) == "hill" and ni.data.get("who", "") == "hollis" and ni.data.get("out", false), "Nisha watches Chapel Hill and sees Howell (%s)" % str(ni.get("data", {})))
	var co: Dictionary = _reading(w.by_id["constance"], 1)
	_check(co.get("data", {}).get("pair", []) == ["greta", "nisha"] and not bool(co.get("data", {}).get("yes", true)) and bool(co.get("true", false)), "Constance gets a true No on Greta and Nisha")
	_check(not w.dlog.entries.any(func(e): return e["type"] == "protect" and e["actor"] == "bart" and int(e["day"]) == 1), "Bartholomew guards no one, and stays home")
	# The Magistrate reads at night (Codex on #670): night 1's lie is about day 1's first town
	# nomination (Agnes on Nisha), ready for day 2's meeting.
	var dl: Dictionary = {}
	for e in w.by_id["dorian"].info_log:
		if e.get("fake", false) and int(e.get("day", -1)) == 1:
			dl = e
	_check(dl.get("data", {}).get("nominator", "") == "agnes" and dl.get("data", {}).get("nominee", "") == "nisha" and not bool(dl.get("data", {}).get("same", true)),
		"night 1: Desmond makes up that Agnes and Nisha are on different sides (%s)" % str(dl.get("data", {})))

func _ordinary_untouched() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.detailed_logging = false
	g.new_case(TutorialCase.SEED, 7)
	_check(g.w.scripted.is_empty(), "an ordinary case has no script")


## The next NPC nomination, opened and voted on with the player's vote. {} when there's none.
func _npc_nominates(w, player_yes: bool) -> Dictionary:
	var nm = Mind.next_nomination(w)
	if nm == null:
		return {}
	w.open_nomination(nm["by"], nm["nominee"], nm["reason"])
	var res: Dictionary = w.vote_pending(player_yes)
	res["by"] = nm["by"]
	return res

func _day_1_meeting(yes_nisha: bool, yes_hollis: bool) -> void:
	var w = _game().w
	w.begin_meeting()
	var label: String = "player votes %s on Nisha, %s on Howell" % ["yes" if yes_nisha else "no", "yes" if yes_hollis else "no"]
	_check(w.by_id["agnes"].claim_public and w.by_id["hollis"].claim_public and not w.by_id["constance"].claim_public and not w.by_id["greta"].claim_public,
		"day 1: Agnes and Howell claim; Constance and Greta stay quiet (%s)" % label)
	var a: Dictionary = _npc_nominates(w, yes_nisha)
	var b: Dictionary = _npc_nominates(w, yes_hollis)
	_check(a.get("by", "") == "agnes" and a.get("nominee", "") == "nisha" and b.get("by", "") == "nisha" and b.get("nominee", "") == "hollis",
		"day 1: Agnes nominates Nisha, then Nisha nominates Howell (%s)" % label)
	_check(Mind.next_nomination(w) == null, "and nobody else nominates")
	var hanged: String = w.end_meeting()
	_check(hanged == "" and b.get("outcome", "") == "tie", "day 1 ends in a tie, nobody hanged (%s)" % label)

func _day_2(player_yes: bool) -> void:
	var w = _game().w
	w.begin_meeting()
	_npc_nominates(w, false)
	_npc_nominates(w, false)
	w.end_meeting()
	w.resolve_night()
	w.day = 2
	w.phase = C.MORNING
	w.start_phase()
	_check(w.by_id["hollis"].busy_with == "greta", "day 2 morning: Howell is busy talking with Greta")
	w.phase = C.EVENING
	w.begin_meeting()
	_check(Mind.next_nomination(w) == null, "day 2: Howell waits for the player's nomination")
	w.open_nomination("player", "hollis")
	var res: Dictionary = w.vote_pending(player_yes)
	var pan_nm = Mind.next_nomination(w)
	var pan: Dictionary = {}
	if pan_nm != null:
		w.open_nomination(pan_nm["by"], pan_nm["nominee"], pan_nm["reason"])
		load("res://sim/mind_support.gd").run(w, pan_nm["nominee"], pan_nm["by"])
		pan = w.vote_pending(false)
		pan["by"] = pan_nm["by"]
	_check(pan.get("by", "") == "hollis" and pan.get("nominee", "") == "nisha" and pan.get("outcome", "") == "fails", "Howell panics and nominates Nisha; it fails")
	_check(not w.by_id["constance"].claim_public and w.by_id["constance"].info_log.all(func(e): return not e.get("shared", false)), "day 2: Constance keeps her Seer claim and readings held even during Nisha's nomination (%s)" % ("player yes" if player_yes else "player no"))
	var hanged: String = w.end_meeting()
	_check(hanged == "hollis", "Howell hangs, the player voting %s" % ("yes" if player_yes else "no"))
	_check(w.by_id["dorian"].claim_public and w.by_id["dorian"].info_log.any(func(e): return e.get("fake", false) and int(e.get("day", -1)) == 1 and e.get("shared", false)),
		"day 2: Desmond claims Magistrate and tells his lie about Agnes and Nisha")
	_check("dorian" in res.get("yes", []), "Desmond votes to hang his teammate")

func _day_3_morning() -> void:
	var w = _game().w
	w.day = 2
	var ans: Dictionary = Mind.answer_gift(w, w.by_id["constance"], 4)
	_check(ans.get("request", {}).is_empty() and w.by_id["constance"].claimed_role == "seer" and w.by_id["constance"].told_readings == 0, "before day 3, Constance may say she's the Seer privately, shares no reading, and asks no tier-4 promise")
	# Codex on #673: nor through a public path (an accusation's reveal, the podium).
	var pl: Array = []
	var pf: Array = []
	Mind.MindMeeting._public_disclosure(w, w.by_id["constance"], pl, pf, true)
	_check(not pf.any(func(f): return str(f.get("kind", "")) == "info"), "nor when she goes public before day 3")
	# Codex on #673: nor when another NPC asks her for them in private.
	var shared_any: bool = false
	for i in range(20):
		var ar: Dictionary = load("res://sim/mind_withheld.gd").answer_private(w, w.by_id["constance"], w.by_id["agnes"], {"role": "seer"})
		shared_any = shared_any or str(ar.get("outcome", "")) == "shared"
	_check(not shared_any and w.by_id["constance"].info_log.all(func(e): return not e.get("shared", false)), "nor when another NPC asks her for them")
	w.day = 3
	w.phase = C.MORNING
	var c = Social.approach_candidate(w)
	_check(c != null and c["npc"].id == "greta" and c["agenda"] == "news", "day 3 morning: Greta comes to the player with news")
	var again = Social.approach_candidate(w)
	_check(again == null or again["npc"].id != "greta" or again["agenda"] != "news", "only once")
## Dec 4 (Herald's walkthrough, #747): the Town Hall's pair, Hollis's lie about night 1, Constance's
## held reading kept from the tavern, and no approach but Greta's.
func _walkthrough_fixes() -> void:
	var w = _game().w
	w.day = 2
	w.phase = C.MORNING
	# Only the scripted Lookout ask: nobody asks on day 2, however much they suspect someone.
	var VS = load("res://sim/vigil_suspect.gd")
	var none_day_2: bool = true
	for n in w.living():
		n.trust = 1.0
		n.suspicion["constance"] = 1.0
		none_day_2 = none_day_2 and VS.ask(w, n).is_empty()
	_check(none_day_2, "nobody asks for a Lookout on day 2")
	w = _game().w
	w.day = 2
	w.phase = C.MORNING
	var th: Dictionary = w.consult_town_hall()
	_check(th.get("roles", []) == ["warden", "lamplighter"] and th.get("in_play", "") == "warden", "the Town Hall shows the Warden or the Lamplighter (%s)" % str(th.get("roles", [])))
	# Hollis, out on night 1, says he was home, whatever his traits.
	var g = _game()
	w = g.w
	w.resolve_night()
	w.day = 2
	w.phase = C.AFTERNOON
	var hol = w.by_id["hollis"]
	hol.traits["privacy"] = 1.0
	hol.traits["confidence"] = 0.0
	var ans: Dictionary = Mind.answer_night(w, hol, 1)
	var home: bool = ans.get("facts", []).any(func(f): return str(f.get("kind", "")) == "alibi")
	var refused: bool = ans.get("facts", []).any(func(f): return str(f.get("kind", "")) == "refusal")
	_check(home and not refused, "asked about night 1, Howell says he was home, never refuses (%s)" % " ".join(PackedStringArray(ans.get("lines", []))))
	# No seeding of a held reading: Constance, trusting everyone, seeds nothing before day 3.
	w = _game().w
	var con = w.by_id["constance"]
	var seeded: bool = false
	for l in w.living():
		if l != con:
			con.npc_trust[l.id] = 1.0
			seeded = load("res://sim/social_seed.gd").maybe_seed(w, con, l) or seeded
	_check(not seeded, "Constance seeds no held reading before day 3, so the tavern can't repeat it")
	# No approach but the scripted one.
	var any_other: bool = false
	for d in [1, 2]:
		for ph in [C.MORNING, C.AFTERNOON, C.EVENING]:
			w.day = d
			w.phase = ph
			for _i in range(5):
				any_other = any_other or Social.approach_candidate(w) != null
	_check(not any_other, "nobody approaches the player on days 1 and 2")
	# Day 2 afternoon: Hollis is at the tavern, whatever he'd choose.
	w = _game().w
	w.resolve_night()
	w.day = 2
	w.phase = C.AFTERNOON
	w.start_phase()
	_check(w.by_id["hollis"].loc == "tavern" and not w.by_id["hollis"].working, "day 2 afternoon: Howell is at the tavern (%s)" % w.by_id["hollis"].loc)


## Codex on #670: a replay of the log deals the case that was played.
func _replay_deals_the_same() -> void:
	var g = _game()
	var events: Array = JSON.parse_string(JSON.stringify(g.w.dlog.entries))
	var r = LogReplay.new_game(events)
	var same: bool = r != null and r.w.npcs.size() == g.w.npcs.size()
	if same:
		for i in range(g.w.npcs.size()):
			var a = g.w.npcs[i]
			var b = r.w.npcs[i]
			same = same and a.id == b.id and a.role == b.role and a.home_block == b.home_block
	_check(same, "a replay from the log deals the same scripted case")
	# The replay's script has been through the log's JSON, where a bare 3 comes back as 3.0 (Beadle on #1595).
	var held: bool = r != null
	if held:
		r.w.day = 3
		r.w.phase = C.EVENING
		r.w.begin_meeting()
		# {} is the script holding them; null would leave the town to nominate as usual.
		var due = load("res://sim/scripted_case.gd").next_nomination(r.w)
		held = due != null and due.is_empty()
	_check(held, "and still holds the town's day 3 nominations for the player")


func _tavern_and_day_3_meeting() -> void:
	var g = _game()
	var w = g.w
	w.phase = C.EVENING
	var tav: Dictionary = load("res://sim/social_tavern.gd").tavern_evening_gossip(g)
	var tav_text: String = " ".join(PackedStringArray(tav["lines"]))
	_check(tav_text.contains("Bartholomew claims to be the Warden"), "day 1 evening: the tavern talk says Bartholomew claims Warden")
	_check("tavern" in w.by_id["hollis"].haunts and tav_text.contains("Howell likes to hang out at the Drowned Lamb") and tav.get("haunts", []).any(func(h): return h.get("id", "") == "hollis" and h.get("loc", "") == "tavern"), "day 1 evening: tavern gossip names Howell's tavern haunt")
	# Play on to day 3: day 1's tie, night 1, day 2's hanging, night 2.
	w.begin_meeting()
	_npc_nominates(w, false)
	_npc_nominates(w, false)
	w.end_meeting()
	w.resolve_night()
	w.day = 2
	w.phase = C.EVENING
	w.begin_meeting()
	w.open_nomination("player", "hollis")
	w.vote_pending(true)
	_npc_nominates(w, false)
	w.end_meeting()
	w.resolve_night()
	w.day = 3
	w.phase = C.EVENING
	w.begin_meeting()
	var told: bool = w.evil_plan["fake_sightings"].has("dorian:2") and str(w.evil_plan["fake_sightings"]["dorian:2"].get("who", "")) == "constance"
	_check(told and w.dlog.entries.any(func(e): return e["type"] == "think" and e["actor"] == "dorian" and str(e.get("reason", "")).contains("made-up sighting of Constance")),
		"day 3 meeting: Desmond tells the town he saw Constance out")
	_check(w.by_id["constance"].claim_public, "and Constance claims the Seer")
	_check(w.by_id["dorian"].info_log.any(func(e): return e.get("fake", false) and int(e.get("day", -1)) == 2 and e.get("shared", false)),
		"and Desmond, a public Magistrate since day 2, tells his night 2 lie")


## Plays the case through its commands from day 1, the player waiting through every phase and voting no, bar two things: on day 2
## they nominate Howell, and from day 3 `noms` ({day: npc id}) names whom they nominate, voting yes. Stops when the case ends or
## day 5 begins. "asked" holds [day, by, nominee] for each nomination from day 3 on; "stuck" is true if the commands ran out first.
func _play_from_day_3(noms: Dictionary) -> Dictionary:
	var g = _game()
	g.stream_meeting = false
	var asked: Array = []
	var stuck: bool = true
	for _i in range(200):
		if g.w.game_over or g.w.day > 4:
			stuck = false
			break
		var day: int = g.w.day
		match str(g.state):
			"approach":
				g.command("accept")
			"talk":
				g.command("bye")
			"night":
				g.command("sleep")
			"nomination":
				var p: Dictionary = g.w.meeting["pending"]
				if day >= 3:
					asked.append([day, p["by"], p["nominee"]])
				g.command("hear")
				g.command("vote yes" if p["by"] == "player" else "vote no")
			"meeting":
				var mine: String = "hollis" if day == 2 else str(noms.get(day, ""))
				if mine != "" and not ("player" in g.w.meeting["nominators"]):
					g.command("nominate %s raw" % mine)
				else:
					g.command("wait")
					if g.state == "meeting":
						g.command("done")
			_:
				g.command("wait")
	return {"w": g.w, "asked": asked, "stuck": stuck}


## Day 3: the town holds its nominations until the player has made one (Michael, Dec 28). A player who never does still gets to
## day 4 with nobody hanged, and the case can be won or lost from there.
func _day_3_waits_for_the_player() -> void:
	var idle: Dictionary = _play_from_day_3({})
	var on_3: Array = idle.asked.filter(func(a): return a[0] == 3)
	_check(not idle.stuck and on_3.is_empty() and idle.w.day >= 4 and not idle.w.npcs.any(func(n): return n.death_cause == "executed" and n.death_day == 3),
		"day 3: a player who only waits sees no nomination and no hanging, and day 4 comes (%s)" % str(idle.asked))
	var led: Dictionary = _play_from_day_3({3: "greta"})
	on_3 = led.asked.filter(func(a): return a[0] == 3)
	_check(on_3.size() > 1 and on_3[0][1] == "player" and on_3.slice(1).all(func(a): return a[1] != "player"), "once the player has nominated, the town nominates as usual (%s)" % str(on_3))
	var won: Dictionary = _play_from_day_3({3: "dorian"})
	_check(won.w.game_over and won.w.winner == "good" and won.w.day == 3 and won.asked[0] == [3, "player", "dorian"], "nominating Desmond on day 3 wins")
	var late: Dictionary = _play_from_day_3({4: "dorian"})
	_check(late.w.game_over and late.w.winner == "good" and late.w.day == 4, "so does waiting out day 3 and nominating him on day 4")
	var lost: Dictionary = _play_from_day_3({4: "agnes"})
	_check(lost.w.game_over and lost.w.winner == "evil", "and waiting out day 3, then going after Agnes, loses")


## The tutorial's two Lookout asks (sim/vigil_suspect.gd, #662): Agnes about Hollis on day 1, and
## about Constance on day 2.
func _lookout_asks() -> void:
	var w = _game().w
	var VS = load("res://sim/vigil_suspect.gd")
	var a1_start: Dictionary = VS.ask(w, w.by_id["agnes"], "start")
	var a1: Dictionary = VS.ask(w, w.by_id["agnes"], "end")
	w.day = 2
	var a2: Dictionary = VS.ask(w, w.by_id["agnes"])
	_check(a1_start.is_empty() and a1.get("suspect", "") == "hollis" and a2.get("suspect", "") != "constance", "Agnes asks for a Lookout on Howell at the end of her day 1 talk; night 2's on Constance is the narrator's (Michael, Dec 4)")
