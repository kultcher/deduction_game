## "Why you lost" (game/why_lost.gd; Michael, Dec 26; docs/design/scoring.md, section 6): which reason fits a lost case, what counts as a
## lie, and that working it out leaves the game alone.
##   godot --headless --path . --script res://tools/test_why_lost.gd
## On playtest 84166's Day 2 and Day 3 boards: Dorian is the Demon and Agnes the Scion. That case was won; the loss is injected.
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const WhyLost = preload("res://game/why_lost.gd")
const CaseMetrics = preload("res://game/case_metrics.gd")
const Picks = preload("res://game/card_picks.gd")
const WhyAway = preload("res://game/why_away.gd")
const DailyGuess = preload("res://ui/daily_guess.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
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
	# These checks need a board that points to the Demon, which since Dec 28 this town only has with one report set by hand (see the constant).
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_%s.town" % day, Frozen.JORY_84166_BY_HAND)).g
	if winner != "":
		g.w._finish(winner, "injected")
	return g

func _result(g) -> Dictionary:
	var job: Dictionary = WhyLost.start(g)
	while not job.done:
		WhyLost.step(job)
	return job.result

func _run() -> void:
	print("NOTE: Jory's Night Watch report on the first night is SET BY HAND here (FrozenTown.JORY_84166_BY_HAND). The game wouldn't give it.")
	_reasons()
	_knew()
	_false_cards()
	_real_misreads()
	_misled()
	_never_heard()
	_ruled_out()
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _reasons() -> void:
	check(_result(_town("day3", "")).is_empty() and _result(_town("day3", "good")).is_empty(), "a case still running, or won, shows nothing")

	var early: Dictionary = _result(_town("day2"))
	check(early.reason == "unclear" and early.who == "" and early.cards.is_empty() and early.line == "Nothing on your board singled anyone out.", "on Day 2 nobody stood out")
	check(early.caveat == "This is only an estimate.", "with no cards to show, the note says only that it's an estimate (Michael, Dec 27)")

	var g = _town("day3")
	var before: String = str(g.w.state_digest())
	var events: int = g.w.dlog.entries.size()
	var late: Dictionary = _result(g)
	check(late.reason == "missed" and late.who == "dorian" and late.chance >= Tuning.WhyLost.STOOD_OUT, "by Day 3 the board pointed to the Demon (%.2f)" % late.chance)
	check(late.line == "Your board pointed to %s, the Demon. These cards told the most:" % g.w.by_id.dorian.name and late.caveat == "This is only an estimate. Showing the town these cards might not have changed the ending.", "and says so, as an estimate")
	var shown: Array = Live.view(g).cards.filter(func(c): return late.cards.any(func(x): return x.id == c.id))
	check(late.cards.size() >= 1 and late.cards.size() <= Tuning.WhyLost.CARDS_SHOWN and shown.size() == late.cards.size() and g.board.all(func(b): return WhyLost.falsehood(g.w, b) == "" or not late.cards.any(func(x): return x.id == Evidence.normalize_card(b).id)),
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

## Every kind of statement that can be false, against what the game holds as true (Codex and Bailiff on #1533).
func _false_cards() -> void:
	var g = _town("day3")
	var w = g.w
	var told: Array = g.board.filter(func(c): return w.by_id.has(str(c.get("source", ""))))
	var by := func(kind: String, who: String) -> Dictionary: return told.filter(func(c): return c.kind == kind and c.source == who)[0].duplicate(true)
	var readings: Array = told.filter(func(c): return c.kind == "info")
	check(readings.filter(func(c): return w.by_id[c.source].is_evil()).size() >= 3 and readings.all(func(c): return (WhyLost.falsehood(w, c) == "lie") == w.by_id[c.source].is_evil()), "evil's made-up readings are lies, and nobody good's are")
	var seen: Array = told.filter(func(c): return c.kind == "sighting" and int(c.get("phase", -1)) == 3)
	check(seen.size() >= 4 and seen.all(func(c): return WhyLost.falsehood(w, c) == ""), "true sightings aren't, a stolen face included: Odette really saw Jory's (%d)" % seen.size())
	# Injected on a real reading: false, as poison leaves it, and as a Marked soul does (World._add_info, the Archivist's own reason).
	var arch: Dictionary = w.by_id.kiran.info_log[0]
	arch.merge({"true": false, "why": "poisoned"}, true)
	check(WhyLost.falsehood(w, by.call("info", "kiran")) == "broken", "an honest soul's false reading is a broken gift, not a lie")
	arch.why = "a Marked soul reads as a Minion"
	check(WhyLost.falsehood(w, by.call("info", "kiran")) == "", "from a working gift, fooled by a Marked soul, it's neither")
	w.dlog.entries.append({"type": "poison", "actor": "agnes", "target": "kiran", "day": 0, "data": {}})
	check(WhyLost.falsehood(w, by.call("info", "kiran")) == "broken", "poisoned that night, it's broken, whatever reason it kept")
	w.dlog.entries.pop_back()

	# What follows is injected: a real card of this town's, changed to one the game could have made.
	var late: Dictionary = by.call("info", "lian")
	late.source = "jory"
	late.via = "agnes"
	check(WhyLost.falsehood(w, late) == "lie", "a reading the dead never had is a lie, as evil invents them (Evil.dead_invention)")
	late.merge({"source": "rumour", "anonymous": true}, true)
	check(WhyLost.falsehood(w, late) == "", "passed on unnamed, a reading someone did have is as true as theirs")
	w.by_id.dorian.info_log.push_front(w.by_id.lian.info_log[0].duplicate(true).merged({"fake": true, "true": false}, true))
	check(WhyLost.falsehood(w, late) == "", "though a liar claimed the very same")
	w.by_id.dorian.info_log.pop_front()
	late.data = {"pair": ["edda", "kiran"], "secret": "marked"}
	check(WhyLost.falsehood(w, late) == "lie", "and one nobody had is a lie")
	var spied: Dictionary = seen.filter(func(c): return c.source == "nisha")[0].duplicate(true)
	spied.block = "hill"
	check(WhyLost.falsehood(w, spied) == "lie", "a made-up sighting is a lie")
	var own: Dictionary = spied.duplicate(true)
	own.subject = ["nisha"]
	check(WhyLost.falsehood(w, own) == "", "owning to an outing is true of someone who was out")
	own.merge({"watch_claim": true}, true)
	check(WhyLost.falsehood(w, own) == "lie", "'I kept watch' is a lie from anyone but a Night Watch")
	own.merge({"source": "jory", "subject": ["jory"]}, true)
	check(WhyLost.falsehood(w, own) == "", "and not from one")

	var home := {"kind": "alibi", "source": "odette", "subject": ["odette"], "home": true, "day": 1, "phase": 3, "block": w.by_id.odette.home_block}
	check(WhyLost.falsehood(w, home) == "lie", "'I was home', from a Confessor who walked that night, is a lie")
	home.home = false
	check(WhyLost.falsehood(w, home) == "", "'I was out' isn't")
	var vouch := {"kind": "alibi", "source": "lian", "subject": ["dorian"], "home": true, "witness": true, "day": 1, "phase": 3, "block": "market"}
	check(WhyLost.falsehood(w, vouch) == "lie", "'they stayed in', from someone who never watched them, is a lie")
	w.by_id.lian.beliefs.append({"kind": "stayed_in", "who": "dorian", "block": "market", "day": 1, "phase": 3, "how": "window"})
	check(WhyLost.falsehood(w, vouch) == "", "and from someone who did, isn't")
	var face := {"kind": "own_face", "source": "kiran", "subject": ["kiran"], "day": 1, "phase": 3, "block": "square"}
	check(WhyLost.falsehood(w, face) == "lie", "nor did Kiran meet their own face")
	check(WhyLost.falsehood(w, by.call("claim", "dorian")) == "lie" and WhyLost.falsehood(w, by.call("claim", "kiran")) == "", "a claim to a gift they don't hold is a lie")
	# Freed from a Revenant's curse: what they saw while turned is gone from their memory, and stays in the game's log.
	var lost: Array = w.by_id.lian.beliefs.filter(func(b): return b.kind == "stayed_in")
	w.by_id.lian.beliefs = w.by_id.lian.beliefs.filter(func(b): return b.kind != "stayed_in")
	w.dlog.entries.append({"type": "night_alibi", "actor": "lian", "target": "dorian", "day": 1, "data": {"block": "market"}})
	check(WhyLost.falsehood(w, vouch) == "", "nor from someone who did, and was made to forget it")
	w.dlog.entries.pop_back()
	w.by_id.lian.beliefs.append_array(lost)
	spied.block = "hill"
	w.dlog.entries.append({"type": "night_sighting", "actor": "nisha", "target": spied.subject[0], "day": int(spied.day), "data": {"block": "hill"}})
	check(WhyLost.falsehood(w, spied) == "", "the same for a sighting")
	w.dlog.entries.pop_back()
	check(WhyLost.falsehood(w, spied) == "lie", "which is a lie if nothing records it")
	# Turned, a good soul keeps their gift's name but not its work.
	var watcher = w.by_id.jory
	var turned_was: Array = [watcher.turned_day, watcher.freed_day]
	watcher.turned_day = int(own.day)
	check(WhyLost.falsehood(w, own) == "lie", "'I kept watch' is a lie from a Night Watch a Revenant has turned")
	watcher.freed_day = int(own.day)
	check(WhyLost.falsehood(w, own) == "", "and isn't once they're freed")
	watcher.turned_day = turned_was[0]
	watcher.freed_day = turned_was[1]
	var hearing: Dictionary = home.merged({"home": false, "duty": "confession"}, true)
	check(WhyLost.falsehood(w, hearing) == "", "'I was hearing a confession' isn't a lie from a Confessor")
	hearing.merge({"source": "agnes", "subject": ["agnes"]}, true)
	check(WhyLost.falsehood(w, hearing) == "lie", "and is from evil, wherever they really were")
	var burden := {"kind": "secret", "source": "kiran", "owner": "kiran", "subject": ["kiran"], "burden": true, "mod": "marked"}
	check(WhyLost.falsehood(w, burden) == "lie", "and to a Burden they don't hold")
	burden.merge({"owner": "isolde", "source": "isolde", "mod": "delusional"}, true)
	check(WhyLost.falsehood(w, burden) == "", "not to one they do")

	# A Medium's message, since this town had no Medium.
	var said := {"role": "medium", "day": 2, "phase": 3, "data": {"item": {"type": "sighting", "who": "lian", "block": "hill", "night": 1, "lie": true}}, "fake": true, "text": "a message"}
	w.by_id.agnes.info_log.append(said)
	check(WhyLost.falsehood(w, Bridge._reading("agnes", said)) == "lie", "a false message is its Medium's lie")
	said.data.item.lie = false
	check(WhyLost.falsehood(w, Bridge._reading("agnes", said)) == "", "and a true one from a lying Medium isn't")
	# The same message from an honest Medium with a broken gift: what it seemed to hear is made up too, but nobody lied.
	said.data.item = {"type": "reading", "entry": {"role": "archivist", "day": 0, "fake": true, "true": false}, "lie": true}
	said.data["dead"] = "isolde"
	said.merge({"fake": false, "true": false, "why": "poisoned"}, true)
	check(WhyLost.falsehood(w, Bridge._reading("agnes", said)) == "broken", "a poisoned Medium's false message is a broken gift")
	said.merge({"why": "evil fabrication relayed from the dead"}, true)
	check(WhyLost.falsehood(w, Bridge._reading("agnes", said)) == "lie", "a sound one's, from the evil dead, is their lie")


## Real first-night readings that came out false (stand-in review of #1533): one from a working gift, one from a Delusional or poisoned one.
func _real_misreads() -> void:
	for x in [[false, "", "fooled by a Red Herring or a Marked soul, from a working gift, is neither a lie nor broken"], [true, "broken", "from a poisoned or Delusional reader, is a broken gift"]]:
		var f: Dictionary = Seeds.search_deal(func(g):
			for n in g.w.living_good():
				for e in n.info_log:
					if not e.get("true", true) and n.gift_broken() == x[0]:
						return {"w": g.w, "n": n, "e": e}
			return {}, 10)
		check(not f.is_empty() and WhyLost.falsehood(f.w, Bridge._reading(f.n.id, f.e)) == x[1], "a real false reading, " + x[2] + (" (%s)" % f.e.why if not f.is_empty() else ""))


## "Nothing singled anyone out" lists what the player never had, not what they did (Codex on #1533). As if Agnes and Jory had been the Demon.
func _never_heard() -> void:
	var early = _town("day2")
	early.w.demon_id = "agnes"
	var kirans := "%s's Archivist reading (the night before you arrived)" % early.w.by_id.kiran.name
	check(CaseMetrics.demon_evidence_unheard(early.w, early.board) == [kirans] and _result(early).missing == [kirans], "a reading Kiran hadn't told by Day 2 is listed")
	# Dated by what they are: the same reading, had it been taken by day, and one from a later night (Steward, Dec 28, A5).
	var his: Dictionary = early.w.by_id.kiran.info_log[0]
	var dated: Array = [int(his.day), his.get("phase", 3)]
	his.merge({"day": 2, "phase": 2}, true)
	check(CaseMetrics.demon_evidence_unheard(early.w, early.board) == ["%s's Archivist reading (day 2)" % early.w.by_id.kiran.name], "a reading taken by day is a day's")
	his.phase = 3
	check(CaseMetrics.demon_evidence_unheard(early.w, early.board) == ["%s's Archivist reading (night 2)" % early.w.by_id.kiran.name], "and one taken at night a night's")
	his.merge({"day": dated[0], "phase": dated[1]}, true)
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
	# The whole way, on Day 4's board, which points to Agnes with or without the lies on it.
	var job: Dictionary = WhyLost.start(_town("day4"))
	WhyLost.step(job)
	job.who = "agnes"
	job.erase("moved")
	job.todo = []
	WhyLost.step(job)
	check(job.done and job.result.reason == "luck", "someone who stands out just as much without the lies wasn't framed by them")


## The board pointed to the Demon by ruling out the others (Michael, Dec 30): playtest 80217 as it was lost, on the build it was played on. Its log
## keeps neither the last "done" nor the guess, so the guess is set by hand: Merritt (merrin), as the log's own record of the window has it.
func _ruled_out() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_80217_end.town")).g
	var names := func(id: String) -> String: return g.w.by_id[id].name
	var ids := func(ns: Array) -> Array: return ns.map(func(n): return Evidence.normalize_card(g.board.filter(func(c): return c.n == n)[0]).id)
	g.set_meta(DailyGuess.META_LOCKED, {"picks": [{"id": "merrin", "type": "vindictus"}]})
	var why: Dictionary = _result(g)
	check(why.reason == "missed" and why.who == "bart" and why.line == "Your board pointed to %s, the Demon, mostly by ruling out the others." % names.call("bart") and why.cards.is_empty(), "80217: no card about the Demon told the most, and the box says so (%s)" % why.line)
	check(why.away.map(func(x): return [x.who, x.line]) == [["merrin", "This card pointed away from %s:" % names.call("merrin")], ["fenwick", "These cards pointed away from %s:" % names.call("fenwick")]], "it starts with the person the player guessed (%s)" % [why.away.map(func(x): return x.line)])
	check(why.away.map(func(x): return x.cards.map(func(c): return c.id)) == [ids.call([118]), ids.call([31, 122])], "with Merritt seen out the night after a Minion hanged, then the two about Finnegan")
	check(why.away.map(func(g2): return g2.cards.map(func(c): return c.why)) == [[WhyAway.DARK], [WhyAway.BURDEN_PAIR, WhyAway.CLAIM]], "each with why (%s)" % [why.away.map(func(g2): return g2.cards.map(func(c): return c.why))])
	check(why.caveat.begins_with("This is only an estimate. Showing"), "still only an estimate")
	check(JSON.parse_string(JSON.stringify(why)).away.size() == 2, "and it can be saved with the case")

	# The Maniac left every trace at these scenes, and each fits the Demon's habits.
	var traces: Array = g.board.filter(func(c): return c.kind == "trace")
	check(traces.size() == 4 and traces.all(func(c): return str(g.w.scenes[c.scene].traces[int(c.trace_slot)].actor) == "merrin"), "80217's four traces are the Maniac's")
	check(CaseMetrics.demon_evidence(g.w, g.board).on_board.is_empty(), "so none is evidence against the Demon")
	for sid in g.w.scenes:
		g.w.scenes[sid].searched = false   # injected: never searched
	check(CaseMetrics.demon_evidence_unheard(g.w, []).filter(func(x): return x.begins_with("the unsearched trace")).is_empty(), "nor is one never found")
	# In 84166, with no Maniac, they were the Demon's.
	var plain = _town("day3")
	var his: Array = plain.board.filter(func(c): return c.kind == "trace" and str(plain.w.scenes[c.scene].traces[int(c.trace_slot)].actor) == "dorian")
	check(not his.is_empty() and his.all(func(c): return c.n in CaseMetrics.demon_evidence(plain.w, plain.board).on_board), "the Demon's own still are (%d)" % his.size())
	plain.w.scenes[his[0].scene].searched = false
	check(CaseMetrics.demon_evidence_unheard(plain.w, []).any(func(x): return x.begins_with("the unsearched trace")), "found or not")

	_who_first(g)


## Which kind is shown, and in what order, from injected weights on 80217's town.
func _who_first(g) -> void:
	var card := func(id: String, demon: float, moves: Dictionary) -> Dictionary: return {"card": {"id": id, "text": id}, "moved": demon, "moves": moves.merged({"bart": demon})}
	var heard: Dictionary = Picks.board_heard(g, Live.view(g), "bart")
	var none: Dictionary = heard.merged({"cards": []}, true)   # without the cards about the Demon nobody stands out
	var shown := func(guess: String, moved: Array, about: Dictionary = {}, board: Dictionary = heard) -> Dictionary:
		g.set_meta(DailyGuess.META_LOCKED, {"picks": [{"id": guess, "type": "demon"}]})
		var job := {"g": g, "done": false, "result": {}, "todo": [], "board": board, "who": "bart", "people": ["fenwick", "merrin", "bart"], "odds": {"bart": 0.9}, "untrue": {}, "about": about, "raw": {}, "moved": moved}
		WhyLost._show(job)
		return job.result
	var order := func(r: Dictionary) -> Array: return r.away.map(func(x): return [x.who, x.cards.map(func(c): return c.id)])
	var f1: Dictionary = card.call("f1", 0.3, {"fenwick": -0.4, "merrin": 0.1})
	var f2: Dictionary = card.call("f2", 0.2, {"fenwick": -0.3, "merrin": 0.1})
	var f3: Dictionary = card.call("f3", 0.1, {"fenwick": -0.2, "merrin": 0.1})
	var both: Dictionary = card.call("both", 0.13, {"fenwick": -0.07, "merrin": -0.06})
	var weak: Dictionary = card.call("weak", 0.08, {"fenwick": -0.04, "merrin": -0.04})
	check(order.call(shown.call("merrin", [f1, f2, f3, both])) == [["merrin", ["both"]], ["fenwick", ["f1", "f2"]]], "the player's guess keeps a place among three, by the card that says the most about them")
	check(order.call(shown.call("", [f3, f1, f2, both])) == [["fenwick", ["f1", "f2", "f3"]]], "with no guess, whatever ruled anyone out the most")
	check(shown.call("merrin", [weak]).line == "Your board pointed to %s, the Demon." % g.w.by_id.bart.name, "a card that rules nobody out by enough isn't shown")
	var named: Dictionary = card.call("named", 0.3, {"fenwick": -0.2, "merrin": -0.1})
	var told: Dictionary = shown.call("merrin", [named, f1], {"named": true}, none)
	check(told.cards.map(func(c): return c.id) == ["named"] and told.away.is_empty() and told.line.ends_with("These cards told the most:"), "when the Demon wouldn't have stood out without the cards about them, those are shown, as before")
	# The whole board points to Bartholomew without the card injected here.
	var spare: Dictionary = shown.call("merrin", [named, f1], {"named": true})
	check(spare.cards.is_empty() and order.call(spare) == [["fenwick", ["f1"]]], "and when they would have, it was the others being ruled out")
	# Several small ones about the Demon did it together, none of them enough to show: here every card on the board counts as about them.
	var small: Dictionary = card.call("small", 0.04, {"fenwick": -0.02, "merrin": -0.02})
	var together: Dictionary = shown.call("merrin", [small, f1], heard.cards.reduce(func(d, id): return d.merged({id: true}), {"small": true}))
	check(together.away.is_empty() and together.cards.is_empty() and together.line == "Your board pointed to %s, the Demon." % g.w.by_id.bart.name, "nor is it put down to ruling out the others when several small cards about the Demon did it (Codex on #1718)")
