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
const Mind = preload("res://sim/mind.gd")
const Caches = preload("res://workshop/caches.gd")

var checks: int = 0
var fails: int = 0
var leftover: float = -1.0   # the doubt a clash leaves where nothing can break the gift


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
		_archivist(false, true)
		_archivist(true, true)
		_archivist(true, false)
		_veteran()
		_lamplighter()
	print("Own gift doubt: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _threshold() -> void:
	# Supply only the lazy result on a disposable NPC. All scenarios below
	# populate that result through the real refresh and judge.
	var n = preload("res://sim/npc.gd").new()
	var t: float = Tuning.Workshop.SELF_DOUBT_TRIGGER
	n.set_meta(OwnGiftDoubt.META, {"result": {3: t + 0.001, 1: t - 0.001, 2: t}})
	check(SourceDoubt.doubts_own_gift(n) == [2, 3], "include equality and above in chronological order")


func _deal(sc, archivist: bool = false) -> Dictionary:
	Caches.clear_all()
	sc.secrets = ["unrequited"]  # isolate poison from Delusion, Marked and Ill-Omened
	if not sc.ok(7):
		check(false, str(sc.check(7).errors))
		return {}
	var pick := func(g):
		var n = g.w.living_with_role("dowser")
		if n == null or n.poisoned or not n.info_log.is_empty():
			return {}
		if archivist:
			# An evil Archivist who has made up a pair of two good people, neither of them the Dowser, and two more to read.
			var liar = g.w.by_id.get(g.w.evil_plan.bluffs.find_key("archivist"))
			var fake: Array = liar.info_log.filter(func(e): return str(e.get("role", "")) == "archivist") if liar != null else []
			if fake.is_empty() or not fake[0].data.pair.all(func(id): return id != n.id and not g.w.by_id[id].is_evil()):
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
	sc.minions = sc.minions.filter(func(r): return r != "poisoner")   # a gift poisoned that night doesn't save them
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


# A Lamplighter whose own count can't be true, given what it saw itself that night, knows its gift was turned
# and says so (Michael, Dec 24). A healthy count never raises it. The deal is found by setup alone.
func _lamplighter() -> void:
	var sc = ScriptDef.default_script()
	sc.forced = ["lamplighter", "poisoner"]
	sc.minions.erase("changeling")  # a glimpse could be a stolen face, so only a count of nobody could be ruled out by one
	sc.town.erase("sexton")  # no bell suppressing the poison
	sc.secrets = ["unrequited"]
	sc.forced_bluffs = ["seer", "archivist"]  # neither walks, so evil has no count of its own to give (Lamplighter.evil_count)
	for poisoned in [true, false]:
		Caches.clear_all()
		var pick := func(g):
			var n = g.w.living_with_role("lamplighter")
			return {} if n == null or n.is_evil() or n.gift_broken() else {"reader": n}
		var found := Seeds.search_deal(pick, 10, Seeds.SEEDS_FROM, 16, sc)
		if found.is_empty():
			check(false, "no sober good Lamplighter in 16 deals")
			return
		var w = found.g.w
		var n = found.reader
		var others: Array = w.living_good().filter(func(p): return p != n)
		w.scripted = {"poison": {1: n.id if poisoned else others[0].id}, "kills": {1: others[1].id}}
		w.player_ward = others[1].id  # the attack fails: a death would itself put its killer out that night
		w.storyteller.mode = "evil"
		# A broken count keeps an offset from evil's baseline (Lamplighter._broken_count): one that makes it nobody.
		w.day = 1
		w.storyteller.lamp_offsets[n.id] = -C.role_def("lamplighter").claim_baseline(w, n, w.evil_plan)
		w.resolve_night()
		var reads: Array = n.info_log.filter(func(e): return str(e.role) == "lamplighter" and int(e.day) == 1)
		check(reads.size() == 1 and n.poisoned == poisoned and (int(reads[0].data.count) == 0) == poisoned and bool(reads[0].get("true", false)) != poisoned,
			"(seed %d) %s Lamplighter counted %s" % [int(found.seed), "a poisoned" if poisoned else "a healthy", str(reads.map(func(e): return e.data.count))])
		if reads.size() != 1:
			return
		# Whom it glimpsed on its round is the night's own chance; one it could have had is given here: the
		# Demon, out for the kill, on the block of the one it attacked.
		n.beliefs.append({"kind": "saw", "who": w.demon_id, "loc": "", "block": others[1].home_block, "day": 1, "phase": C.NIGHT, "how": "street", "detail": "street"})
		w.start_new_day()
		w.defer_beliefs = false
		found.g._workshop_evaluations.erase(n.id + ":good")
		Mind.refresh_beliefs(w, n, "lamplighter fixture")
		var judged: Dictionary = SourceDoubt.self_doubt(n)
		var nights: Array = SourceDoubt.doubts_own_gift(n)
		check(nights == ([1] if poisoned else []), "%s: doubts %s (%s)" % ["counted nobody but saw someone out" if poisoned else "a count that fits what it saw", str(nights), str(judged)])
		if not poisoned:
			continue
		# Said aloud with the line every gift already has.
		n.claim_public = true
		n.claimed_role = "lamplighter"
		var staged: Dictionary = n.get_meta(OwnGiftDoubt.META)
		var count: Dictionary = staged.view.cards.filter(func(c): return str(c.id) in staged.held and str(c.get("role", "")) == "lamplighter" and str(c.kind) == "report" and int(c.night) == 1)[0]
		var lines: Array = []
		load("res://sim/mind_meeting.gd")._say_gift_doubt(w, n, lines, [])
		check(lines.size() == 1 and w.public_log.any(func(e): return str(e.kind) == "self_doubt" and str(e.by) == n.id), "it tells the town its gift may have been turned (%s)" % str(lines))
		# Nobody else's word can do it, nor a script where nothing turns a gift.
		var sights: Array = staged.view.cards.filter(func(c): return str(c.kind) == "sighting" and str(c.source) == n.id and int(c.get("night", -1)) == 1)
		check(not sights.is_empty(), "the judge holds its own sighting")
		var hearsay: Dictionary = staged.view.duplicate(false)
		hearsay["cards"] = staged.view.cards.map(func(c):
			if not c in sights:
				return c
			var other: Dictionary = c.duplicate(true)
			other["source"] = others[0].id
			return other)
		check(OwnGiftDoubt.own_count_impossible(staged.view, count, staged.held, n.id) and not OwnGiftDoubt.own_count_impossible(hearsay, count, staged.held, n.id),
			"its own sighting rules the count out; the same from someone else, who could be lying, doesn't")
		var sound: Dictionary = staged.view.duplicate(false)
		sound["script_minions"] = ["scion"]
		sound["world_options"] = {"modifiers": []}
		check(not OwnGiftDoubt.own_count_impossible(sound, count, staged.held, n.id), "where nothing on the script turns a gift, no doubt")


# Use the world's scripted choices for places and targets only. Both nights
# resolve normally, including poison wearing off. The evil lean picks the
# wrong answer for the poisoned all-good pair: a gift turned this way is wrong three times in four, and the deal is one where it is.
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
	var pair := [others[0], others[1] if clash else w.by_id[w.initial_minion_ids[0]]]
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
	var said: Array = n.info_log.map(func(e): return e.data.yes)
	var same_pair: bool = n.info_log.all(func(e): return e.data.group.size() == 2 and pair.all(func(p): return p.id in e.data.group))
	check(same_pair and said == ([false, true, false] if clash else [true, true, true]), "same pair each day, a Minion there: %s" % str(said))
	var r := _judge(deal, [1, 2, 3])
	if r.is_empty():
		return
	var margin: float = r.judged[2] - Tuning.Workshop.SELF_DOUBT_TRIGGER
	check(r.nights == ([2] if clash else []), "only the contradictory reading crosses the trigger (day 2 margin %+.4f)" % margin)
	for day in [1, 2, 3]:
		var prior: float = r.prior.get(day, 0.0)
		if clash and day != 2:
			# Two things pull against each other: the two days agree, and day 2 shows a Poisoner is about, who could have got to another night
			# too. When a turned gift is wrong three times in four, "the other two were the broken ones" is a fair story, so they come out about
			# level (Lantern, Jan 1).
			check(prior > 0.0 and absf(r.judged[day] - prior) < 0.02, "day %d doubt stays by its prior (%.3f, %.3f)" % [day, r.judged[day], prior])
			check(r.judged[2] > 5.0 * r.judged[day], "far below the day that contradicts them (%.3f)" % r.judged[2])
			continue
		check(prior > 0.0 and (r.judged[day] > prior if clash else r.judged[day] < prior),
			"day %d doubt moves %s its prior" % [day, "above" if clash else "below"])


# A contradictory sequence of own readings would be impossible without poison. Instead compare a legal bluff against the
# same true "no Minion" on both scripts: an Archivist who put a Minion between the two the Dowser read, or between two
# others. (A Seer did this against the first Dowser's 0, which said that neither was the Demon; a "no Minion" doesn't.)
# The actual Scion keeps the reader sober even when poison is publicly possible.
func _archivist(poison_possible: bool, clash: bool) -> void:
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
	var teller = w.by_id.get(w.evil_plan.bluffs.find_key("archivist"))
	var told: Array = teller.info_log.filter(func(x): return str(x.get("role", "")) == "archivist" and x.get("fake", false)) if teller != null else []
	if told.is_empty():
		check(false, "need an evil Archivist bluffer with a made-up pair")
		return
	var e: Dictionary = told[0]
	var others: Array = w.living_good().filter(func(p): return p != n and p.id not in e.data.pair)
	var pair: Array = e.data.pair.map(func(id): return w.by_id[id]) if clash else others.slice(0, 2)
	# Judge both reports together, before the "no" shifts suspicion on its own.
	w.defer_beliefs = true
	w.phase = C.AFTERNOON
	for p in w.npcs:
		p.loc = "well" if p == n or p in pair else "smithy"
	w._day_gifts()
	if n.info_log.size() != 1 or n.info_log[0].data.yes:
		check(false, "expected one real \"no Minion\" from the Dowser")
		return
	w.day += 1
	w.phase = C.MORNING
	teller.loc = n.loc
	n.npc_trust[teller.id] = 0.8
	var expected_id: String = Mind.WorkshopLedger.reading(teller.id, e, teller.id).id
	Social._deliver(w, teller, n, {"kind": "reading", "entry": e, "about": "", "from": teller.id,
		"key": "reading:%d:%s" % [e.day, e.role], "lie": true})
	check(n.known_claims.get(teller.id, {}).get("role") == "archivist", "the Dowser heard the Archivist claim")
	var r := _judge(deal, [1])
	if r.is_empty():
		return
	var staged: Dictionary = n.get_meta(OwnGiftDoubt.META)
	var heard := func(c):
		return c.id == expected_id and c.id in staged.held and c.kind == "report" and c.source == teller.id and c.role == "archivist"
	check(staged.view.cards.any(heard), "the judge holds the intended Archivist report")
	var prior: float = r.prior.get(1, 0.0)
	if poison_possible:
		check(prior > 0.0 and (r.judged[1] > prior if clash else r.judged[1] < prior),
			"an Archivist's clash raises doubt, a pair elsewhere lowers it (clash=%s: %.4f, prior %.4f)" % [clash, r.judged[1], prior])
		if clash:
			check(leftover >= 0.0 and leftover < r.judged[1] / 5.0, "with nothing to break the gift, they mostly blame the teller: under a fifth of the doubt (%.4f against %.4f)" % [leftover, r.judged[1]])
	else:
		# Everyone keeps a small chance of having misread their own gift, and a well-trusted teller against them raises it a little (Lantern, Jan 1).
		leftover = r.judged[1]
		check(prior == 0.0 and leftover < 0.03 and r.nights.is_empty(), "no break route leaves near-zero doubt (%.4f)" % leftover)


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
