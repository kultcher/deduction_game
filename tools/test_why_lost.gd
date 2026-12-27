## "Why you lost" (game/why_lost.gd; Michael, Dec 26; docs/design/scoring.md, section 6): which reason fits a lost case, what counts as a
## lie, and that working it out leaves the game alone.
##   godot --headless --path . --script res://tools/test_why_lost.gd
## On playtest 84166's Day 2 and Day 3 boards: Dorian is the Demon and Agnes the Scion. That case was won; the loss is injected.
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const WhyLost = preload("res://game/why_lost.gd")
const CaseMetrics = preload("res://game/case_metrics.gd")
const DailyGuess = preload("res://ui/daily_guess.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _town(day: String, winner: String = "evil"):
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_%s.town" % day)).g
	if winner != "":
		g.w._finish(winner, "injected")
	return g

func _result(g) -> Dictionary:
	var job: Dictionary = WhyLost.start(g)
	while not job.done:
		WhyLost.step(job)
	return job.result

func _run() -> void:
	_reasons()
	_knew()
	_false_cards()
	_misled()
	_never_heard()
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _reasons() -> void:
	check(_result(_town("day3", "")).is_empty() and _result(_town("day3", "good")).is_empty(), "a case still running, or won, shows nothing")

	var early: Dictionary = _result(_town("day2"))
	check(early.reason == "unclear" and early.who == "" and early.cards.is_empty() and early.line == "Nothing on your board singled anyone out.", "on Day 2 nobody stood out")

	var g = _town("day3")
	var before: String = str(g.w.state_digest())
	var events: int = g.w.dlog.entries.size()
	var late: Dictionary = _result(g)
	check(late.reason == "missed" and late.who == "dorian" and late.chance >= Tuning.WhyLost.STOOD_OUT, "by Day 3 the board pointed to the Demon (%.2f)" % late.chance)
	check(late.line == "Your board pointed to %s, the Demon. These cards told the most:" % g.w.by_id.dorian.name and late.caveat != "", "and says so, as an estimate")
	var shown: Array = Live.view(g).cards.filter(func(c): return late.cards.any(func(x): return x.id == c.id))
	check(late.cards.size() >= 1 and late.cards.size() <= Tuning.WhyLost.CARDS_SHOWN and shown.size() == late.cards.size() and shown.all(func(c): return WhyLost.falsehood(g.w, c) == ""),
		"with up to three cards from the board, none of them a lie")
	check(JSON.parse_string(JSON.stringify(late)).line == late.line, "the answer can be saved with the case")
	check(str(g.w.state_digest()) == before and g.w.dlog.entries.size() == events, "working it out changes nothing in the town")

	# Injected: the same board, had Agnes been the Demon and Dorian a Minion.
	g.w.demon_id = "agnes"
	var other: Dictionary = _result(g)
	check(other.reason == "wrong_evil" and other.line == "Your board pointed to %s, who was evil, but not the Demon." % g.w.by_id.dorian.name, "someone evil who wasn't the Demon is said to be")

	# Who can be the Demon: Isolde was hanged on Day 1, and Jory and Nisha died on Day 2, before the last meeting.
	var can: Array = WhyLost.candidates(g.w)
	check(not "isolde" in can and not "jory" in can and not "nisha" in can and can.size() == 7, "nobody dead before the last meeting is a candidate")
	g.w.by_id.lian.alive = false
	g.w.by_id.lian.death_day = 3
	check("lian" in WhyLost.candidates(g.w), "someone who died at the last one, or that night, still is")
	g.w.scion_rose = "agnes"
	g.w.scion_rose_from = "dorian"
	check(not "dorian" in WhyLost.candidates(g.w) and "agnes" in WhyLost.candidates(g.w), "a Demon a Scion replaced isn't, and the Scion is")
	g.w.scion_rose = ""
	g.w.day = g.w.max_days + 1
	g.w.by_id.lian.death_day = g.w.max_days
	check("lian" in WhyLost.candidates(g.w), "when time ran out, the last meeting was the day before")

func _knew() -> void:
	var g = _town("day3")
	check(not WhyLost.knew(g), "no guess and no case against the Demon: they didn't have it")
	var filed: Dictionary = {"n": g.board.size() + 1, "kind": "deduction", "class": "speech", "text": "", "conclusion": {"type": "evil", "a": "dorian"}}
	g.board.append(filed)
	check(not WhyLost.knew(g), "a case only filed doesn't count (Michael, Dec 26)")
	g.public_presentations[filed.n] = 3
	check(WhyLost.knew(g) and _result(g).line == "You had the Demon, but the town never hanged them.", "put to the town, it does")
	filed["withdrawn"] = true
	check(not WhyLost.knew(g), "taken back, it doesn't")
	filed.erase("withdrawn")
	var revised: Dictionary = {"n": filed.n + 1, "kind": "deduction", "class": "speech", "text": "", "conclusion": {"type": "evil", "a": "kiran"}, "revises": filed.n}
	g.board.append(revised)
	check(WhyLost.knew(g), "a revision only filed leaves the one the town heard standing")
	g.public_presentations[revised.n] = 3
	check(not WhyLost.knew(g), "put to the town, a revision naming someone else replaces it")
	revised.conclusion = {"type": "evil", "a": "dorian"}
	check(WhyLost.knew(g), "one still naming the Demon counts")
	revised["withdrawn"] = true
	check(not WhyLost.knew(g), "and taking it back takes back every version (Codex on #1533)")
	g.public_presentations.erase(revised.n)
	g.board.pop_back()
	g.set_meta(DailyGuess.META_LOCKED, {"picks": [{"id": "kiran", "type": "demon"}]})
	check(not WhyLost.knew(g), "nor when their last guess was someone else")
	g.set_meta(DailyGuess.META_LOCKED, {"picks": [{"id": "dorian", "type": "demon"}]})
	g.public_presentations.erase(filed.n)
	check(WhyLost.knew(g), "a locked guess counts alone")
	g.w.demon_id = "agnes"
	check(not WhyLost.knew(g), "not for the Demon a Scion replaced")

func _false_cards() -> void:
	var g = _town("day3")
	var w = g.w
	var cards: Array = Live.view(g).cards
	var lies: Array = cards.filter(func(c): return WhyLost.falsehood(w, c) != "")
	check(lies.size() >= 3 and lies.all(func(c): return w.by_id[c.source].is_evil() and WhyLost.falsehood(w, c) == "lie"), "evil's made-up readings are lies, and nobody good's are (%d)" % lies.size())
	var seen: Array = cards.filter(func(c): return c.kind == "sighting" and w.by_id.has(str(c.source)))
	check(seen.size() >= 4 and seen.all(func(c): return WhyLost.falsehood(w, c) == ""), "true sightings aren't, a stolen face included: Odette really saw Jory's (%d)" % seen.size())
	var arch: Dictionary = cards.filter(func(c): return c.kind == "report" and c.source == "kiran")[0]
	w.by_id.kiran.info_log[0]["true"] = false   # injected: as poison leaves it
	check(WhyLost.falsehood(w, arch) == "broken", "an honest soul's false reading is a broken gift, not a lie")
	var made_up: Dictionary = seen.filter(func(c): return c.source == "nisha")[0].duplicate(true)
	made_up.block = "hill"   # injected: a sighting she never had
	check(WhyLost.falsehood(w, made_up) == "lie", "a made-up sighting is a lie")
	var own: Dictionary = seen.filter(func(c): return c.source == "odette")[0].duplicate(true)
	own.subject = "odette"   # injected: a Confessor owning to her own walk, which is on the same kind of card
	check(WhyLost.falsehood(w, own) == "", "someone owning to an outing isn't making up a sighting")
	# Injected: a Medium's message, since this town had no Medium. The card is reduced to what's read of it.
	var said := {"role": "medium", "day": 2, "phase": 3, "data": {"item": {"type": "sighting", "who": "lian", "block": "hill", "night": 1, "lie": true}}, "fake": true, "text": "a message"}
	w.by_id.agnes.info_log.append(said)
	var relay := {"id": Evidence.normalize_card(Bridge._reading("agnes", said)).id, "kind": "sighting", "source": "isolde", "relay_source": "agnes"}
	check(WhyLost.falsehood(w, relay) == "lie", "a false message is its Medium's lie")
	said.data.item.lie = false
	relay.id = Evidence.normalize_card(Bridge._reading("agnes", said)).id
	check(WhyLost.falsehood(w, relay) == "", "and a true one from a lying Medium isn't")

## "Nothing singled anyone out" lists what the player never had, not what they did (Codex on #1533). As if Agnes and Jory had been the Demon.
func _never_heard() -> void:
	var early = _town("day2")
	early.w.demon_id = "agnes"
	var kirans := "%s's archivist reading (night 0)" % early.w.by_id.kiran.name
	check(CaseMetrics.demon_evidence_unheard(early.w, early.board) == [kirans] and _result(early).missing == [kirans], "a reading Kiran hadn't told by Day 2 is listed")
	var late = _town("day3")
	late.w.demon_id = "agnes"
	check(kirans in CaseMetrics.demon_evidence(late.w, late.board).reachable and CaseMetrics.demon_evidence_unheard(late.w, late.board).is_empty(), "told on Day 3, it isn't")
	late.w.demon_id = "jory"
	var eddas := "%s saw %s out on night 2" % [late.w.by_id.edda.name, late.w.by_id.jory.name]
	check(CaseMetrics.demon_evidence_unheard(late.w, late.board) == [eddas], "of three sightings of Jory, only the one never told is")
	# Injected: the same two, passed on by a Medium, since this town had none.
	early.board.append({"n": early.board.size() + 1, "kind": "info", "role": "medium", "source": "lian", "data": {"item": {"type": "reading", "entry": early.w.by_id.kiran.info_log[0]}}})
	check(CaseMetrics.demon_evidence_unheard(early.w, early.board).is_empty(), "a reading a Medium passed on counts as heard")
	late.board.append({"n": late.board.size() + 1, "kind": "info", "role": "medium", "source": "lian", "data": {"item": {"type": "sighting", "who": "jory", "block": "docks", "night": 2}}})
	check(CaseMetrics.demon_evidence_unheard(late.w, late.board).is_empty(), "and so does a sighting")


## The end of the working, from injected weights: which card is blamed, and when none is.
func _misled() -> void:
	var g = _town("day3")
	var told := func(moved: Array) -> Dictionary:
		var job := {"g": g, "done": false, "result": {}, "todo": [], "board": {}, "who": "kiran", "odds": {"kiran": 0.8}, "untrue": {"x": "lie", "y": "broken"}, "moved": moved}
		WhyLost.step(job)
		return job.result
	var x := {"card": {"id": "x", "text": "x"}, "moved": 0.2}
	var y := {"card": {"id": "y", "text": "y"}, "moved": 0.3}
	var both: Dictionary = told.call([x, y])
	check(both.reason == "broken" and both.cards.map(func(c): return c.id) == ["y"], "the one false card that moved the most is shown, here a broken gift")
	check(told.call([x]).line.ends_with("it was a lie:"), "or a lie")
	check(told.call([]).reason == "luck" and told.call([]).cards.is_empty(), "with none that mattered enough, no one lie is blamed")
	# The whole way: this board doesn't point to Kiran without its lies, so they are weighed; it points to Dorian with them.
	var job: Dictionary = WhyLost.start(g)
	WhyLost.step(job)
	job.who = "dorian"
	job.erase("moved")
	job.todo = []
	WhyLost.step(job)
	check(job.done and job.result.reason == "luck", "someone who stands out just as much without the lies wasn't framed by them")
