## "82% old news" beside a case's grade: how much of it the town already knows and still has in mind (Michael, Dec 28;
## docs/playtests/case_freshness.md). game/case_news.gd.
##   godot --headless --path . --script res://tools/test_case_news.gd
extends SceneTree
const C = preload("res://sim/content.gd")
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const GameBoard = preload("res://game/game_board.gd")
const Live = preload("res://game/workshop_canvas.gd")
const News = preload("res://game/case_news.gd")
const Tip = preload("res://ui/workshop_grade_tip.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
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

func _run() -> void:
	_figure()
	_isobel()
	_words()
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _read(g, source, role: String, day: int, data: Dictionary) -> int:
	return GameBoard.add_card(g, {"kind": "info", "source": source.id, "role": role, "day": day, "phase": C.NIGHT, "data": data,
		"text": "%s %s day %d: %s" % [source.id, role, day, JSON.stringify(data)]})

func _value(g, type: String, target: String, numbers: Array) -> Dictionary:
	var model = CanvasModel.new(Live.view(g))
	model.contradiction_links = true
	var premise: String = model.add_premise(target, type, Vector2(400, 40))
	for number in numbers:
		var id: String = str(Evidence.normalize_card(g.board[number - 1]).id)
		model.connect_cards(model.nodes.keys().filter(func(x): return str(model.nodes[x].get("card", "")) == id)[0], premise)
	return model.compile(premise)

## An Archivist's pair with a Minion in it, and a Confessor who cleared the other one: a real deal, with true readings from their real holders.
func _figure() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var out: Dictionary = {}
		for role in ["archivist", "confessor"]:
			for n in g.w.npcs:
				if n.role == role and not n.is_evil():
					out[role] = n
		return out if out.size() == 2 else {}, 10, FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_COUNT,
		func(): return preload("res://sim/script_builder.gd").dynamic({"seed": 1, "forced": ["archivist", "confessor"]}))
	check(not found.is_empty(), "(fixture) a deal with an Archivist and a Confessor")
	if found.is_empty():
		return
	var g = found.g
	g.w.day = 3
	for reader in [found.archivist, found.confessor]:
		FixtureSeeds.inject_claim(reader, reader.role)
	var t = g.w.minion()
	var other = g.w.npcs.filter(func(n): return not n.is_evil() and n not in [found.archivist, found.confessor] and n.secret_mod != "marked")[0]
	var seen: int = _read(g, found.archivist, "archivist", 0, {"pair": [t.id, other.id], "role": t.role})
	var told: int = _read(g, found.confessor, "confessor", 1, {"target": other.id, "good": true, "loc": "chapel"})
	var value: Dictionary = _value(g, "evil", t.id, [seen, told])
	check(value.cards.size() == 2, "(fixture) the case holds both cards")
	var badge: Dictionary = Live.test_juror(g, value)
	var before: Dictionary = g.w.state_digest()

	check(News.percent(g, value) == 0, "nothing the town has heard: no old news (%s)" % News.weigh(g, value))
	# Said before the town today, one card and then both.
	var said := func(number: int, day: int) -> void:
		g.board[number - 1]["learned"] = [{"day": day, "phase": C.EVENING, "via": g.board[number - 1].source, "public": true}]
		g.public_citations[number] = true
	said.call(seen, 3)
	var part: int = News.percent(g, value)
	check(part > 0 and part < 100, "one card heard, and it's part old news (%d%%)" % part)
	said.call(told, 3)
	check(News.percent(g, value) == 100, "both heard today: all of it is")
	# Days on, some of it has slipped from mind, and the case brings it back.
	g.w.day = 5
	var later: int = News.percent(g, value)
	var kept: float = 1.0 - (1.0 - Tuning.Workshop.CONNECTIONS_ATTENTION_FLOOR) * (1.0 - exp(-2.0 * (Tuning.Workshop.CONNECTIONS_ATTENTION_DECAY_DULL + Tuning.Workshop.CONNECTIONS_ATTENTION_DECAY_SHARP) / 2.0))
	check(absi(later - roundi(100.0 * kept)) <= 1, "two days on it's fresher, as listeners' attention fades (%d%%)" % later)
	said.call(told, 5)
	check(News.percent(g, value) > later, "one of them said again, and less so (%d%%)" % News.percent(g, value))
	# Putting it to the town makes it old news again, all of it.
	var filed: int = Live.file(g, value)
	g.public_presentations[filed] = 5
	check(News.percent(g, value) == 100, "put to the town today, it's all old news")
	g.public_presentations.erase(filed)
	g.public_citations.clear()
	for number in [seen, told]:
		g.board[number - 1].learned = []
	g.public_presentations[filed] = 3
	check(News.last_said(g).get(value.cards[0], 0) == 3, "a case put to the town tells it the cards, whoever told the Demonologist")
	g.public_presentations.erase(filed)
	# An old card held up to the town for the first time today is fresh in mind (Codex on #1587).
	for number in [seen, told]:
		g.public_citations[number] = 5
	check(News.percent(g, value) == 100, "old cards the town was shown today are all old news (%d%%)" % News.percent(g, value))
	g.public_citations.clear()
	# What the town was told of a reading is what the case said then, not what the draft says now (Codex on #1587).
	var told_id: String = str(Evidence.normalize_card(g.board[told - 1]).id)
	var called := func(mode: String) -> Dictionary: return value.merged({"reading_challenges": {told_id: {"mode": mode, "supports": []}}}, true)
	var first: int = Live.file(g, called.call("lying"))
	check(first > 0, "(fixture) a case that calls the confession a lie is filed")
	g.public_presentations[first] = 5
	var changed: Dictionary = called.call("impaired").merged({"revises": first}, true)
	var job: Dictionary = News.start(g, changed)
	News.step(job)
	check(job.get("calls", {}).get(told_id, {}).get("mode", "") == "impaired" and job.get("old_calls", {}).get(told_id, {}).get("mode", "") == "lying", "a call that's changed is weighed as the town heard it")
	g.board[first - 1]["withdrawn"] = true
	job = News.start(g, changed)
	News.step(job)
	check(job.get("old_calls", {0: 0}).is_empty(), "and one taken back isn't weighed at all")
	g.board[first - 1].erase("withdrawn")
	# Nor when what's taken back is a revision the town never heard: its whole line goes (Codex on #1587).
	var second: int = Live.file(g, changed, first)
	check(second > first and int(g.board[second - 1].get("revises", 0)) == first, "(fixture) a revision of it, filed and not put")
	g.board[second - 1]["withdrawn"] = true
	job = News.start(g, value)
	News.step(job)
	check(job.get("old_calls", {0: 0}).is_empty(), "nor one whose unheard revision was taken back")
	g.board[second - 1].erase("withdrawn")
	g.public_presentations.erase(first)
	g.w.day = 3
	check(News.percent(g, value) == 0, "told only to the Demonologist, they're news")
	# Read as people think things over themselves, not as a case put to them is judged (Assessor on #1587).
	var ProfileJudge = News.ProfileJudge
	check(not ProfileJudge.judge(g, value, {"everything": true, "hearing_only": true}).plan_after.input.get("presented", false) \
		and ProfileJudge.judge(g, value, {"hearing_only": true}).plan_after.input.get("presented", false), "the town's own thinking, where the grade judges a case put to it")
	# Nothing in play reads it.
	check(Live.test_juror(g, value).get("lr", -1.0) == badge.lr and g.w.state_digest() == before, "the grade, the minds and the dice are as they were")
	check(News.percent(g, {"conclusion": {"type": "evil", "target": t.id}, "cards": []}) == -1, "an empty case has no figure")

## 54667's case #157, Isobel is evil: a strong argument the town knew, but for one Town Hall record (docs/playtests/case_freshness.md, 18% fresh).
## Taken back from the Day 5 save to the evening it was filed: Day 4, and not yet put to the town.
func _isobel() -> void:
	var g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_54667_day5.town")).g
	g.public_presentations.erase(157)
	g.w.day = 4
	var value: Dictionary = g.board[156].workshop_case
	var got: Dictionary = News.weigh(g, value)
	check(value.conclusion.target == "isolde" and value.cards.any(func(id): return not News.last_said(g).has(id)), "(fixture) her case, with a card the town hasn't heard")
	check(absi(News.shown(got) - 82) <= 2, "Isobel's case is about 82%% old news, as in Assessor's table (%d%%: %s)" % [News.shown(got), got])

func _words() -> void:
	var tip := func(more: Dictionary) -> Array: return Tip.lines({"category": "strong"}.merged(more, true), "The grade.", func(id): return id, "")
	check(News.TIP in tip.call({"old_news": 82}), "the tooltip says what the figure means")
	check(not News.TIP in tip.call({"old_news": 0}) and not News.TIP in tip.call({"old_news": -1}) and not News.TIP in tip.call({}), "and says nothing of a case that's all new")
	check(News.TIP_AGAINST in tip.call({"old_news": 36, "category": "contradicts"}) and not News.TIP_AGAINST in tip.call({"old_news": 36}), "a case that argues against its premise may move the town the other way")
	check(News.SHOWN % 82 == "82% old news", "\"82% old news\"")
