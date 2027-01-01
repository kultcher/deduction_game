## Excuses for a caught "I was home" (Michael, Nov 19, Quill's form; Beadle's caught-out ladder
## supplies the excuse facts). While an excuse stands, that night's own "home" alibi reads as a
## good person's at Workshop.EXCUSED_OWN_ALIBI_OUT instead of GOOD_OWN_ALIBI_OUT, so the lie
## softens a little; a contradicted excuse counts as a second caught lie at
## Workshop.CONTRADICTED_EXCUSE_WEIGHT of the first (SourceDoubt). And a person's own "I was
## out" is read as what it says: before, it lost its `home` flag on the way into the judge's
## view and read as another "I was home".
##   godot --headless --path . --script res://tools/test_caught_lie_softening.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const History = preload("res://workshop/live_history.gd")
const Mind = preload("res://sim/mind.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Shared = preload("res://workshop/shared_ledger.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_views()
	_softer()
	_owned_unasked()
	_owned_as_heard()
	_contradicted_doubt()
	_admitted_place()
	_shared_admission()
	print("Caught-lie softening: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _game() -> Dictionary:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(5, 7)
	g.w.day = 3
	var x = g.w.living_good()[0]
	var other: String = "market" if x.home_block != "market" else "docks"
	return {"g": g, "x": x, "other": other}


func _card(view: Dictionary, text: String) -> Dictionary:
	for c in view.cards:
		if str(c.get("text", "")) == text:
			return c
	return {}


func _views() -> void:
	var f: Dictionary = _game()
	var g = f.g
	var x = f.x
	GameBoard.add_card(g, {"kind": "alibi", "subject": [x.id], "source": x.id, "day": 1, "phase": C.NIGHT, "home": true, "block": x.home_block, "text": "HOME1"})
	GameBoard.add_card(g, {"kind": "alibi", "subject": [x.id], "source": x.id, "day": 2, "phase": C.NIGHT, "home": true, "block": x.home_block, "text": "HOME2"})
	GameBoard.add_card(g, {"kind": "alibi", "subject": [x.id], "source": x.id, "day": 2, "phase": C.NIGHT, "home": false, "block": f.other, "text": "OUT2"})
	GameBoard.add_card(g, {"kind": "alibi", "subject": [x.id], "source": x.id, "day": 1, "phase": C.NIGHT, "home": false, "block": "", "excuse": "admit", "excuses_night": 1, "text": "ADMIT1"})
	var view: Dictionary = Live.view(g)
	var out2: Dictionary = _card(view, "OUT2")
	check(str(out2.get("kind", "")) == "sighting" and out2.get("admitted", false) and str(out2.get("block", "")) == f.other,
		"a person's own \"I was out\" reaches the judge as their own sighting of themselves out, not a home claim (%s)" % str(out2.get("kind", "")))
	check(is_equal_approx(float(_card(view, "HOME1").get("out_rate", -1.0)), Tuning.Workshop.EXCUSED_OWN_ALIBI_OUT),
		"an excuse for night 1 softens that night's own \"home\" alibi (out-rate %s)" % str(_card(view, "HOME1").get("out_rate", "none")))
	check(not _card(view, "HOME2").has("out_rate"), "a night with no excuse keeps the ordinary out-rate")
	# A claimed watch with no watch report, once the night is past: contradicted.
	var h: Dictionary = _game()
	var g2 = h.g
	var y = h.x
	GameBoard.add_card(g2, {"kind": "alibi", "subject": [y.id], "source": y.id, "day": 1, "phase": C.NIGHT, "home": true, "block": y.home_block, "text": "HOMEY"})
	GameBoard.add_card(g2, {"kind": "alibi", "subject": [y.id], "source": y.id, "day": 1, "phase": C.NIGHT, "home": false, "block": h.other, "watch_claim": true,
		"excuse": "duty", "excuses_night": 1, "duty_role": "nightwatch", "text": "WATCHY"})
	var view2: Dictionary = Live.view(g2)
	check(_card(view2, "HOMEY").get("excuse_contradicted", false) and not _card(view2, "HOMEY").has("out_rate"),
		"a claimed watch with no watch report, once the night is past, contradicts the excuse")


## The case "X is evil" on the player's sighting of X out against X's "I was home", with and
## without X's "Fine, I was out" excuse: softer with it.
func _softer() -> void:
	var f: Dictionary = _game()
	var g = f.g
	var x = f.x
	var home: int = GameBoard.add_card(g, {"kind": "alibi", "subject": [x.id], "source": x.id, "day": 1, "phase": C.NIGHT, "home": true, "block": x.home_block, "text": "HOMEX"})
	var seen: int = GameBoard.add_card(g, {"kind": "sighting", "subject": [x.id], "source": "player", "day": 1, "phase": C.NIGHT, "block": f.other, "text": "SEENX"})
	var plain: Dictionary = Live.shape_reading(g, _case(g, x.id, ["HOMEX", "SEENX"]))
	# A case is judged on its own cards, so the excuse counts where the case cites it (a
	# listener's own view holds every card it has heard).
	GameBoard.add_card(g, {"kind": "alibi", "subject": [x.id], "source": x.id, "day": 1, "phase": C.NIGHT, "home": false, "block": "", "excuse": "admit", "excuses_night": 1, "text": "ADMITX"})
	var excused: Dictionary = Live.shape_reading(g, _case(g, x.id, ["HOMEX", "SEENX", "ADMITX"]))
	check(plain.get("ready", false) and excused.get("ready", false) and float(excused.lr) < float(plain.lr),
		"with \"Fine, I was out\" standing, the caught lie weighs less against them (x%.3f against x%.3f)" % [float(excused.get("lr", 0.0)), float(plain.get("lr", 0.0))])


## Owning up unasked (Michael, Dec 26; playtest 70821): "I was home", then a walking gift claimed with a report for that
## very night, softens the lie, though less than an excuse given when confronted does (Michael, Dec 27). The claims are made by hand, as `case`, so the
## rule is tested whatever a deal's people would say; it reads only the cards, so whose they are can't matter.
func _owned_unasked() -> void:
	var soft: float = Tuning.Workshop.OWNED_UP_ALIBI_OUT
	check(Tuning.Workshop.GOOD_OWN_ALIBI_OUT < soft and soft < Tuning.Workshop.EXCUSED_OWN_ALIBI_OUT, "owning up unasked counts for something, but less than when confronted")
	var rate := func(evil: bool, told_day: int, report: Dictionary, more: Array = [], home_night: int = 1) -> float:
		var f: Dictionary = _game()
		var g = f.g
		var x = g.w.npcs.filter(func(n): return n.is_evil())[0] if evil else f.x
		# Each is told on its own day: the board stamps a card with the day it's added.
		var tell := func(day: int, card: Dictionary):
			g.w.day = day
			GameBoard.add_card(g, {"source": x.id, "phase": C.NIGHT}.merged(card))
		var home: Dictionary = {"kind": "alibi", "subject": [x.id], "day": home_night, "home": true, "block": x.home_block, "text": "HOME"}
		if not report.is_empty() and told_day < 3:
			tell.call(told_day, {"kind": "info", "day": 1, "text": "REPORT"}.merged(report))
		tell.call(3, home)
		if not report.is_empty() and told_day >= 3:
			tell.call(told_day, {"kind": "info", "day": 1, "text": "REPORT"}.merged(report))
		g.w.day = 4
		for m in more:
			tell.call(4, {"kind": "alibi", "subject": [x.id], "day": 1, "home": false, "block": "", "text": "ADMIT"}.merged(m))
		return float(_card(Live.view(g), "HOME").get("out_rate", -1.0))
	var someone: String = str(_game().g.w.living_good()[1].id)
	var watch: Dictionary = {"role": "nightwatch", "data": {"block": "market", "who": someone, "out": true}}
	check(rate.call(false, 3, {}) < 0.0, "\"I was home\" alone keeps the ordinary rate")
	check(is_equal_approx(rate.call(false, 3, watch), soft), "a walking gift told of the same day, with a report for that night, softens it")
	check(is_equal_approx(rate.call(false, 4, watch), soft), "so does one told the next day")
	check(is_equal_approx(rate.call(true, 3, watch), soft), "evil's bluff gets the same")
	check(rate.call(false, 2, watch) < 0.0, "a report told before the \"home\" isn't owning up to it")
	check(rate.call(false, 3, {"role": "surveyor", "data": {"block": "hill", "same": false}}) < 0.0, "a gift that stays home explains nothing")
	check(rate.call(false, 3, watch, [], 2) < 0.0, "a report for another night explains nothing")
	check(is_equal_approx(rate.call(false, 3, watch, [{"excuse": "admit", "excuses_night": 1}]), Tuning.Workshop.EXCUSED_OWN_ALIBI_OUT), "owning up both ways softens it once, as an excuse does")


## The same in a townsperson's own view of what they've heard, and for a Medium (Codex on #1577). Each statement is told to them on its day.
func _owned_as_heard() -> void:
	var soft: float = Tuning.Workshop.OWNED_UP_ALIBI_OUT
	# The "home" rate in the view of someone who hears `x` say "I was home" about `night` two days on, and tell `report` the day after that or the day before; and the Workshop's.
	var rates := func(late: bool, report: Callable, night: int = 1) -> Array:
		var f: Dictionary = _game()
		var g = f.g
		var w = g.w
		var x = f.x
		var l = w.living_good().filter(func(n): return n != x)[0]
		var dead = w.living_good().filter(func(n): return n != x and n != l)[0]
		var tell := func(day: int, card: Dictionary):
			w.day = day
			GameBoard.add_card(g, {"source": x.id, "phase": C.NIGHT}.merged(card))
			var receipt: Dictionary = Mind.WorkshopLedger.Evidence.normalize_card({"source": x.id, "via": x.id, "phase": C.NIGHT, "learned": [{"day": day, "phase": w.phase, "via": x.id}]}.merged(card))
			Mind.ledger_hear(w, l, "heard:" + receipt.id, [], 0.9, [x.id, day, "report"],
				{"kind": "tell", "workshop_card": receipt, "workshop_teller": x.id, "workshop_origin": x.id, "workshop_public": false})
		var said: Dictionary = report.call(w, dead)
		var home: Dictionary = {"kind": "alibi", "subject": [x.id], "day": night, "home": true, "block": x.home_block, "text": "HOME"}
		if not late:
			tell.call(night + 1, said)
		tell.call(night + 2, home)
		if late:
			tell.call(night + 3, said)
		w.day = night + 3
		var plan: Dictionary = Shared.prepare(Bridge.capture(g, [], l.id, "private", l), {}, l.ledger, {})
		var heard: Dictionary = {}
		for c in plan.get("prepared", {}).get("view", {}).get("cards", []):
			if str(c.get("text", "")) == "HOME":
				heard = c
		check(not heard.is_empty(), "the listener holds the \"home\"")
		return [float(heard.get("out_rate", -1.0)), float(_card(Live.view(g), "HOME").get("out_rate", -1.0))]
	var watch := func(w, dead) -> Dictionary: return {"kind": "info", "day": 1, "role": "nightwatch", "data": {"block": "market", "who": dead.id, "out": true}, "text": "WATCH"}
	# Injected: the Demon killed someone on night 1. The Medium visits them on night 2, and hears they were home the night before the case.
	var visit := func(w, dead) -> Dictionary:
		dead.alive = false
		dead.death_day = 1
		dead.death_cause = "demon"
		w.public_log.append({"kind": "demon_death", "day": 1, "phase": C.NIGHT, "subjects": [dead.id]})
		return {"kind": "info", "day": 2, "role": "medium", "data": {"dead": dead.id, "item": {"type": "home", "night": 0}}, "text": "VISIT"}
	var same := func(got: Array, want: float) -> bool: return got.all(func(r): return is_equal_approx(r, want) if want > 0.0 else r < 0.0)
	var late: Array = rates.call(true, watch)
	check(same.call(late, soft), "heard in order, owning up softens it for a listener and in the Workshop alike (%s)" % str(late))
	var early: Array = rates.call(false, watch)
	check(same.call(early, -1.0), "a report told before the \"home\" softens it for neither (%s)" % str(early))
	var medium: Array = rates.call(true, visit, 2)
	check(same.call(medium, soft), "a Medium who tells of the visit has owned up to being out (%s)" % str(medium))
	var medium_early: Array = rates.call(false, visit, 2)
	check(same.call(medium_early, -1.0), "but not where they told of it before the \"home\" (%s)" % str(medium_early))


func _case(g, target: String, texts: Array) -> Dictionary:
	var view: Dictionary = Live.view(g)
	var model = CanvasModel.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var p: String = model.add_premise(target, "evil", Vector2(0, 0))
	for id in model.nodes:
		var nd = model.nodes[id]
		if nd.kind == "evidence" and str(Solver.card_by_id(view, nd.card).get("text", "")) in texts:
			model.connect_cards(id, p)
	return model.compile(p)


## SourceDoubt: a contradicted excuse adds a second caught lie at half weight.
func _contradicted_doubt() -> void:
	var night: float = Tuning.Workshop.DOUBT_CAUGHT_ALIBI_NIGHT
	var general: float = Tuning.Workshop.DOUBT_CAUGHT_ALIBI_GENERAL
	var w2: float = Tuning.Workshop.CONTRADICTED_EXCUSE_WEIGHT
	var plain: Dictionary = _doubt(false)
	var twice: Dictionary = _doubt(true)
	check(is_equal_approx(float(plain.get("x:1", 0.0)), night), "a caught lie alone: the night's doubt as before (%.3f)" % float(plain.get("x:1", 0.0)))
	check(is_equal_approx(float(twice.get("x:1", 0.0)), 1.0 - (1.0 - night) * (1.0 - w2 * night)) and is_equal_approx(float(twice.get("x:*", 0.0)), 1.0 - (1.0 - general) * (1.0 - w2 * general)),
		"its excuse contradicted: a second caught lie at half weight (%.3f that night, %.3f in general)" % [float(twice.get("x:1", 0.0)), float(twice.get("x:*", 0.0))])


func _doubt(contradicted: bool) -> Dictionary:
	var people: Array = []
	for id in ["l", "x", "a", "b", "c", "d", "e"]:
		people.append({"id": id, "name": id, "home": "square"})
	var home: Dictionary = {"id": "home", "kind": "alibi", "source": "x", "subject": "x", "subjects": ["x"], "night": 1, "block": "square", "observed_at": {"day": 1, "phase": "night"}, "data": {}}
	if contradicted:
		home["excuse_contradicted"] = true
	var cards: Array = [
		{"id": "seen", "kind": "sighting", "source": "l", "subject": "x", "subjects": ["x"], "night": 1, "block": "docks", "observed_at": {"day": 1, "phase": "night"}},
		home]
	var plan: Dictionary = {"ready": true, "input": {"public_events": []}, "owned": {}, "owners": {},
		"prepared": {"view": {"people": people, "cards": cards, "evil_count": 2},
			"listener": {"id": "l", "knowledge": {"self": "l"}, "suspicion": {"x": 0.3}, "npc_trust": {}}}}
	return SourceDoubt.derive(plan).get("pre_eval", {})


## An admitted outing is only its teller's word (Codex on #372): where the teller is evil it
## owns the outing but may lie about where. So naming a block away from the kill clears less
## than a witness seeing them there, while admitting the kill block counts as being seen there.
func _admitted_place() -> void:
	var adm = {"id": "adm", "fact_id": "adm", "kind": "sighting", "admitted": true, "source": "a", "subject": "a", "subjects": ["a"], "night": 1, "block": "docks", "data": {}, "role": "", "observed_at": {"day": 1, "phase": "night"}}
	var at_kill = adm.duplicate(true); at_kill.id = "ak"; at_kill.fact_id = "ak"; at_kill.block = "square"
	var seen = {"id": "sn", "fact_id": "sn", "kind": "sighting", "source": "player", "subject": "a", "subjects": ["a"], "night": 1, "block": "docks", "data": {}, "role": "", "hearing_weight": 1.0, "observed_at": {"day": 1, "phase": "night"}}
	var seen_kill = seen.duplicate(true); seen_kill.id = "sk"; seen_kill.fact_id = "sk"; seen_kill.block = "square"
	var p_seen: float = _p([seen])
	var p_adm: float = _p([adm])
	var p_adm_kill: float = _p([at_kill])
	var p_seen_kill: float = _p([seen_kill])
	check(p_adm > p_seen + 0.1 and p_adm < p_adm_kill - 0.1,
		"admitting a place away from the kill clears less than being seen there: the place may be a lie (%.3f against %.3f; admitting the kill block %.3f)" % [p_adm, p_seen, p_adm_kill])
	check(absf(p_adm_kill - p_seen_kill) < 0.05, "admitting the kill block counts about as much as being seen there (%.3f against %.3f)" % [p_adm_kill, p_seen_kill])
	# An admission the listener doesn't credit at all (Codex on #372) clears no one.
	var unheard = at_kill.duplicate(true); unheard.id = "uh"; unheard.fact_id = "uh"; unheard.block = "docks"; unheard["hearing_weight"] = 0.0
	var p_none: float = _p([])
	var p_unheard: float = _p([unheard])
	check(absf(p_unheard - p_none) < 0.005, "an admission the listener doesn't credit moves nothing (%.3f against %.3f with no cards)" % [p_unheard, p_none])


## P(a evil) on a hand-built town (as test_lie_severity): a killing on the Square on night 1.
func _p(cards: Array) -> float:
	var people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": {"a": "hill", "g": "square"}.get(id, "market")})
	var view: Dictionary = {"people": people, "cards": cards, "evil_count": 2, "day": 2, "alignment_epoch": "Original alignment", "live_activity": true,
		"timeline": History.from_events([{"kind": "demon_death", "subjects": ["g"], "at": {"day": 1, "phase": "night"}}]),
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked", "delusional", "sleepwalker", "lovers"]}}
	var c = Solver.empty_case()
	c.conclusion = {"type": "evil", "target": "a", "at": view.alignment_epoch}
	c.cards = cards.map(func(x): return x.id)
	return float(CaseEval.evaluate(view, c, CaseEval.neutral_listener(view)).get("posterior", -1))


## An admission heard as testimony is weighed by how well it was heard (Codex on #372): the
## fact is an alibi, but the view reads it as a sighting, and sightings heard from a teller
## take the hearing's weight (SharedLedger.prepare). Before, it fell between the sighting and
## alibi branches and counted in full.
func _shared_admission() -> void:
	var f: Dictionary = _game()
	var g = f.g
	var w = g.w
	var x = f.x
	var l = null
	for n in w.living_good():
		if n != x:
			l = n
			break
	var card: Dictionary = {"kind": "alibi", "subject": [x.id], "source": x.id, "via": x.id, "day": 1, "phase": C.NIGHT, "home": false, "block": f.other,
		"excuse": "admit", "excuses_night": 1, "learned": [{"day": w.day, "phase": w.phase, "via": x.id}], "text": "HEARDX"}
	var receipt: Dictionary = Mind.WorkshopLedger.Evidence.normalize_card(card)
	Mind.ledger_hear(w, l, "heard:" + receipt.id, [], 0.3, [x.id, 1, "report"],
		{"kind": "tell", "workshop_card": receipt, "workshop_teller": x.id, "workshop_origin": x.id, "workshop_public": false})
	var plan: Dictionary = Shared.prepare(Bridge.capture(g, [], l.id, "private", l), {}, l.ledger, {})
	var got: Dictionary = {}
	for c in plan.get("prepared", {}).get("view", {}).get("cards", []):
		if c.get("admitted", false) and x.id in c.get("subjects", []):
			got = c
	check(not got.is_empty() and float(got.get("hearing_weight", 1.0)) <= 0.3 + 1e-6,
		"an admission heard at weight 0.3 counts at most that much (hearing weight %s)" % str(got.get("hearing_weight", "none")))
