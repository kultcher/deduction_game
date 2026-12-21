## Own-gift doubt (RFC F7). Night Watch lists have no checkable "holds" verdict,
## so use a Dowser. Day D's reading is keyed by D even when poisoned on D-1.
## For the separate passive simulation, append -- --incidence to the script command.
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const OwnGiftDoubt = preload("res://workshop/own_gift_doubt.gd")
const Tuning = preload("res://sim/tuning.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const Social = preload("res://sim/social.gd")
const Frames = preload("res://sim/evil_frames.gd")
const Mind = preload("res://sim/mind.gd")
const Caches = preload("res://workshop/caches.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	if "--incidence" in OS.get_cmdline_user_args():
		_incidence()
	else:
		_threshold()
		_repeat_reading(true)
		_repeat_reading(false)
		_seer(false, true)
		_seer(true, true)
		_seer(true, false)
		_veteran()
	print("Own gift doubt: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _threshold() -> void:
	# Supply only the lazy result on a disposable NPC. All scenarios below
	# populate that result through the real refresh and judge.
	var n = preload("res://sim/npc.gd").new()
	var t: float = Tuning.Workshop.SELF_DOUBT_TRIGGER
	n.set_meta(OwnGiftDoubt.META, {"result": {3: t + 0.001, 1: t - 0.001, 2: t}})
	check(SourceDoubt.doubts_own_gift(n) == [2, 3], "include equality and above in chronological order")


func _deal(sc, seer: bool = false) -> Dictionary:
	Caches.clear_all()
	sc.secrets = ["unrequited"]  # isolate poison from Delusion, Marked and Ill-Omened
	if not sc.ok(7):
		check(false, str(sc.check(7).errors))
		return {}
	var pick := func(g):
		var n = g.w.living_with_role("dowser")
		if n == null or n.poisoned or not n.info_log.is_empty():
			return {}
		if seer and Frames.bluff_target(g.w, "seer") in ["", n.id]:
			return {}
		return {"reader": n}
	var found := Seeds.search_deal(pick, 7, Seeds.SEEDS_FROM, 16, sc)
	if found.is_empty():
		check(false, "no sober Dowser before the first reading in 16 deals")
	return found


func _judge(deal: Dictionary, days: Array) -> Dictionary:
	var g = deal.g
	var n = deal.reader
	g.w.defer_beliefs = false
	g._workshop_evaluations.erase(n.id + ":good")
	Mind.refresh_beliefs(g.w, n, "own gift fixture")
	var prior := SourceDoubt.self_doubt_prior(n)
	var judged := SourceDoubt.self_doubt(n)
	var nights := SourceDoubt.doubts_own_gift(n)
	print("deal %d, %s: prior %s, judged %s, doubts %s" % [deal.seed, n.id, prior, judged, nights])
	var staged: Dictionary = n.get_meta(OwnGiftDoubt.META, {})
	if staged.is_empty() or judged.size() != days.size() or not days.all(func(d): return judged.has(d)):
		check(false, "expected a judgement for exactly %s" % str(days))
		return {}
	for day in days:
		var report := func(c):
			return c.id in staged.held and c.kind == "report" and c.source == n.id and c.role == "dowser" \
				and not c.has("relay_source") and int(c.get("observed_at", {}).get("day", -1)) == day \
				and OwnGiftDoubt.checked(staged.view, c)
		check(staged.view.cards.any(report), "day %d has the reader's own checkable card" % day)
	return {"prior": prior, "judged": judged, "nights": nights}


# A Veteran who survives the Demon's attack never doubts its own gift (Michael, Dec 21;
# playtest 35941: Odette, attacked and alive, said "something's been tampering with my gift" at
# 38%). Its reading comes only from surviving, which a broken gift doesn't. The deal is found by
# setup alone; the attack is the world's own, aimed through the scripted case's kill key.
func _veteran() -> void:
	Caches.clear_all()
	var sc = ScriptDef.default_script()
	sc.forced = ["veteran"]
	var pick := func(g):
		var n = g.w.living_with_role("veteran")
		if n == null or n.is_evil() or n.gift_broken():
			return {}
		return {"reader": n}
	var found := Seeds.search_deal(pick, 7, Seeds.SEEDS_FROM, 16, sc)
	if found.is_empty():
		check(false, "no sober good Veteran in 16 deals")
		return
	var g = found.g
	var n = found.reader
	g.w.scripted = {"kills": {1: n.id}}
	var guard := 0
	while guard < 400 and not (g.state in ["day", "meeting"] and int(g.w.day) >= 2):
		guard += 1
		g.command({"approach": "decline", "day": "wait", "talk": "bye", "meeting": "done" if g.town_quiet else "wait", "nomination": "vote no" if g.w.meeting.get("pending", {}).get("proceeded", false) else "hear", "night": "sleep"}.get(g.state, "look"))
	var read: bool = n.alive and n.info_log.any(func(e): return str(e.get("role", "")) == "veteran")
	check(read, "(seed %d) the Veteran survived the attack and learned where it came from" % int(found.seed))
	if not read:
		return
	g.w.defer_beliefs = false
	g._workshop_evaluations.erase(n.id + ":good")
	Mind.refresh_beliefs(g.w, n, "veteran fixture")
	var judged: Dictionary = SourceDoubt.self_doubt(n)
	check(judged.is_empty() and SourceDoubt.doubts_own_gift(n).is_empty(), "a Veteran that survived the attack doesn't doubt its own gift (%s)" % str(judged))


# Use the world's scripted choices for places and targets only. Both nights
# resolve normally, including poison wearing off. The evil lean picks the
# plausible wrong count (one) for the poisoned all-good pair.
func _repeat_reading(clash: bool) -> void:
	var sc = ScriptDef.default_script()
	sc.forced = ["dowser", "poisoner"]
	sc.town.erase("sexton")  # no bell suppressing the poison
	var deal := _deal(sc)
	if deal.is_empty():
		return
	var w = deal.g.w
	var n = deal.reader
	var others: Array = w.living_good().filter(func(p): return p != n)
	if others.size() < 4 or w.living_with_role("poisoner") == null:
		check(false, "need four other good NPCs and a living Poisoner")
		return
	var pair := [others[0], others[1] if clash else w.demon()]
	var places := {}
	for p in w.npcs:
		places[p.id] = "well" if p == n or p in pair else "smithy"
	var first := "1:%d" % C.AFTERNOON
	var second := "2:%d" % C.MORNING
	var third := "3:%d" % C.MORNING
	w.scripted = {
		"poison": {1: n.id if clash else others[0].id, 2: others[1].id},
		"kills": {1: others[2].id, 2: others[3].id},
		"places": {first: places, second: places, third: places},
	}
	w.storyteller.mode = "evil"
	w.phase = C.AFTERNOON
	w.start_phase()
	for night in [1, 2]:
		w.resolve_night()
		var target = w.by_id[w.scripted.poison[night]]
		check(target.poisoned and n.poisoned == (clash and night == 1), "night %d poison reached its intended target" % night)
		w.start_new_day()
	if n.info_log.size() != 3 or not n.info_log.all(func(e): return e.role == "dowser"):
		check(false, "expected exactly three Dowser readings")
		return
	var counts: Array = n.info_log.map(func(e): return e.data.count)
	var same_pair: bool = n.info_log.all(func(e): return e.data.group.size() == 2 and pair.all(func(p): return p.id in e.data.group))
	check(same_pair and counts == ([0, 1, 0] if clash else [1, 1, 1]), "same pair each day, counts %s" % str(counts))
	var r := _judge(deal, [1, 2, 3])
	if r.is_empty():
		return
	var margin: float = r.judged[2] - Tuning.Workshop.SELF_DOUBT_TRIGGER
	check(r.nights == ([2] if clash else []), "only the contradictory reading crosses the trigger (day 2 margin %+.4f)" % margin)
	for day in [1, 2, 3]:
		var prior: float = r.prior.get(day, 0.0)
		var rises: bool = clash and day == 2
		check(prior > 0.0 and (r.judged[day] > prior if rises else r.judged[day] < prior),
			"day %d doubt moves %s its prior" % [day, "above" if rises else "below"])


# A contradictory sequence of own counts would be impossible without poison.
# Instead compare a legal bluff against the same true zero on both scripts.
# The actual Scion keeps the reader sober even when poison is publicly possible.
func _seer(poison_possible: bool, clash: bool) -> void:
	var sc = ScriptDef.default_script()
	sc.forced = ["dowser", "scion"]
	sc.forced_bluffs = ["seer", "archivist"]
	if not poison_possible:
		sc.minions.erase("poisoner")
	var deal := _deal(sc, true)
	if deal.is_empty():
		return
	var w = deal.g.w
	var n = deal.reader
	var teller = w.by_id.get(w.evil_plan.bluffs.find_key("seer"))
	if teller == null or not teller.is_evil():
		check(false, "need an evil Seer bluffer")
		return
	# A requested Seer pair gets a yes exactly when it includes the Demon
	# frame. Choose the inputs before the night, never search for a verdict.
	var frame = w.by_id[Frames.bluff_target(w, "seer")]
	var others: Array = w.living_good().filter(func(p): return p != n and p != frame)
	# Don't ask for a no that clears someone implicated by the night-zero bluff.
	var fresh: Array = others.filter(func(p): return p.id not in teller.bluff_frame.get(frame.id, []))
	if fresh.size() < 2:
		check(false, "need two good subjects outside the previous frame")
		return
	var pair := [fresh[0], frame if clash else fresh[1]]
	# Judge both reports together, before the zero shifts suspicion on its own.
	w.defer_beliefs = true
	w.phase = C.AFTERNOON
	for p in w.npcs:
		p.loc = "well" if p == n or p in pair else "smithy"
	w._day_gifts()
	if n.info_log.size() != 1 or n.info_log[0].data.count != 0:
		check(false, "expected one real Dowser zero")
		return
	var ids: Array = n.info_log[0].data.group
	# Exercise the role's requested-pair generator directly. The full night
	# can rewrite a bluff or add unrelated sightings before the judge runs.
	w.phase = C.NIGHT
	var bluff: Dictionary = C.role_def("seer").generate_bluff_reading(w, teller, w.evil_plan, frame.id,
		Seeds.Evil.mate(w, teller), ids.duplicate())
	if bluff.is_empty():
		check(false, "the planned Seer could not answer the request")
		return
	var e := Seeds.Evil._stamp_fake(w, bluff.entry, "seer", false)
	Seeds.Evil._mark_fake(e)
	e["why"] = "evil fabrication: " + bluff.why
	teller.info_log.append(e)
	Mind.update_from_own_info(w)
	if e.data.yes != clash or e.data.pair.size() != 2 or not ids.all(func(id): return id in e.data.pair):
		check(false, "expected the requested Seer bluff on %s, got %s" % [ids, e])
		return
	w.day += 1
	w.phase = C.MORNING
	teller.loc = n.loc
	n.npc_trust[teller.id] = 0.8
	var expected_id: String = Mind.WorkshopLedger.reading(teller.id, e, teller.id).id
	Social._deliver(w, teller, n, {"kind": "reading", "entry": e, "about": "", "from": teller.id,
		"key": "reading:%d:%s" % [e.day, e.role], "lie": true})
	check(n.known_claims.get(teller.id, {}).get("role") == "seer", "the Dowser heard the Seer claim")
	var r := _judge(deal, [1])
	if r.is_empty():
		return
	var staged: Dictionary = n.get_meta(OwnGiftDoubt.META)
	var heard := func(c):
		return c.id == expected_id and c.id in staged.held and c.kind == "report" and c.source == teller.id and c.role == "seer" and c.data.yes == clash
	check(staged.view.cards.any(heard), "the judge holds the intended Seer report")
	var prior: float = r.prior.get(1, 0.0)
	if poison_possible:
		check(prior > 0.0 and (r.judged[1] > prior if clash else r.judged[1] < prior),
			"Seer clash raises doubt, agreement lowers it (clash=%s)" % clash)
	else:
		# OWN_ERR leaves a small residual even with no honest failure route.
		check(prior == 0.0 and r.judged[1] < 0.02 and r.nights.is_empty(), "no break route leaves near-zero doubt")


# Fixed simulation cohort, independent of the fast verdict checks. Historical
# incidence roughly 20% of day-four meetings (F7). Report even a zero-hit
# cohort, and flag rates outside 5–50% for review without gating CI.
func _incidence() -> void:
	var meetings := 0
	var hits := 0
	for seed_v in range(3000, 3020):
		var g = Seeds.play_to_meeting(seed_v, 4, 10)
		if g == null:
			print("seed %d ended before day four" % seed_v)
			continue
		meetings += 1
		var hit: bool = g.w.living_good().any(func(n): return not SourceDoubt.doubts_own_gift(n).is_empty())
		hits += int(hit)
		print("seed %d reached day four, doubt=%s" % [seed_v, hit])
	print("Doubt in %d/%d eligible meetings from 20 games" % [hits, meetings])
	check(meetings > 0, "nonempty day-four cohort")
	if meetings > 0 and (hits == 0 or 2 * hits > meetings):
		print("Outside the monitoring band, investigate the cohort")
