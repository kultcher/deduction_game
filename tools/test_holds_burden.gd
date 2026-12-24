## "X holds a Burden" (Michael, Dec 23; workshop/burden_case.gd, DESIGN.md): a case's own evidence carries it, the
## player's word adds a small push, and backing one holder tells against anyone else who claims the burden.
extends SceneTree
const Game = preload("res://game/game.gd")
const GameBoard = preload("res://game/game_board.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const BurdenCase = preload("res://workshop/burden_case.gd")
const Connections = preload("res://workshop/connections.gd")
const Shared = preload("res://workshop/shared_ledger_facts.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Deduction = preload("res://sim/deduction.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	_odds()
	_words()
	_merged()
	_town()
	print("Holds a Burden: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## The word is worth the odds it's meant to be, by the judge's own reading of a card's error.
func _odds() -> void:
	check(BurdenCase.push_odds(0.0) == 1.0, "a player nobody believes pushes nothing")
	check(BurdenCase.push_odds(1.0) < Tuning.Workshop.LR_WEAK * 2.0 and BurdenCase.push_odds(1.0) > 1.0, "the push stays small at full credibility (x%.2f)" % BurdenCase.push_odds(1.0))
	for odds in [1.0, 1.7, 5.0, 40.0]:
		var r: float = BurdenCase.reliability_for(odds)
		var err: float = 1.0 - r * (1.0 - CaseEval.DEFAULT_ERR)
		check(absf(1.0 / err - odds) < 1e-6, "a word meant to be worth x%.1f is" % odds)
	check(BurdenCase.reliability_for(1e6) <= 1.0, "and never certain")


func _words() -> void:
	var holds: Dictionary = {"type": "secret_mod", "holds": true, "mod": "marked", "a": "x"}
	check(Deduction.spoken_type(holds) == "marked", "a burden its holder knows of is answered as a case for them")
	check(Deduction.spoken_type(holds.merged({"mod": "delusional"}, true)) == "secret_mod", "a hidden one as it always was")
	check(Deduction.spoken_type({"type": "evil"}) == "evil", "and nothing else changes")


func _word(g, l, id: String) -> bool:
	return g._workshop_plans.has(l.id + ":good") and id in g._workshop_plans[l.id + ":good"].prepared.case.cards


func _file(g, target, mod: String, texts: Array) -> int:
	var view: Dictionary = Live.view(g)
	var m = CanvasModel.new(view)
	var p: String = m.add_premise(target.id, "holds", Vector2(400, 40))
	m.nodes[p].conclusion["mod"] = mod
	for t in texts:
		for id in m.nodes.keys():
			var nd: Dictionary = m.nodes[id]
			if nd.kind == "evidence" and Solver.card_by_id(view, nd.card).get("text", "") == t:
				m.connect_cards(id, p)
	return Live.file(g, m.compile(p))


## A dealt Marked holder M and the Demon S both claim the mark, and the real Seer said yes to S and another.
func _town() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g) -> Dictionary:
		var w = g.w
		var m = null
		var seer = null
		for n in w.npcs:
			if n.secret_mod == "marked":
				m = n
			elif n.role == "seer" and not n.is_evil() and n.secret_mod == "":
				seer = n
		return {"m": m.id, "seer": seer.id} if m != null and seer != null else {}, 10)
	check(not found.is_empty(), "a deal with a real Marked and a healthy Seer")
	if found.is_empty():
		return
	print("  found: ", found.keys())
	var g = found.g
	var w = g.w
	var pick: Dictionary = found.get("pick", found)
	var m = w.by_id[pick.m]
	var seer = w.by_id[pick.seer]
	var s = w.by_id[w.demon_id]
	var other = null
	for n in w.npcs:
		if not n.is_evil() and n != m and n != seer:
			other = n
			break
	w.day = 2
	var texts: Array = []
	for card in [
		{"kind": "info", "source": seer.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [s.id, other.id], "yes": true}, "text": "Seer: %s or %s" % [s.name, other.name]},
		{"kind": "claim", "subject": [seer.id], "role": "seer", "source": seer.id, "text": "%s claims the Seer" % seer.name},
		{"kind": "secret", "source": s.id, "subject": [s.id], "owner": s.id, "secret_kind": "marked", "day": 2, "phase": 0, "text": "%s: I carry the mark" % s.name},
		{"kind": "secret", "source": m.id, "subject": [m.id], "owner": m.id, "secret_kind": "marked", "day": 2, "phase": 1, "text": "%s: no, I do" % m.name}]:
		GameBoard.add_card(g, card)
		texts.append(card.text)
	var l = null
	for n in w.npcs:
		if n.alive and not n.is_evil() and n not in [m, seer, other]:
			l = n
			break
	var before_m: float = float(l.suspicion.get(m.id, 0.0))
	# The canvas: the menu's own name, and only this script's burdens.
	var cm = CanvasModel.new(Live.view(g))
	var p: String = cm.add_premise(m.id, "holds", Vector2.ZERO)
	check(cm.menu_type(cm.nodes[p].conclusion) == "holds" and cm.title(p) == "%s holds a Burden" % m.name, "the premise reads \"%s\"" % cm.title(p))
	check("marked" in cm.script_burdens() and not cm.script_burdens().has("lovers"), "the picker offers this script's burdens: %s" % ", ".join(PackedStringArray(cm.script_burdens())))
	var n_case: int = _file(g, m, "marked", texts)
	check(n_case > 0, "the case files (%s)" % g.last_error)
	if n_case <= 0:
		return
	var tj: Dictionary = Live.test_juror(g, g.board[n_case - 1].workshop_case)
	check(tj.get("ready", false), "the Test juror judges it: %s" % str(tj.get("issues", [])))
	var id_m: String = Shared.holder_word_id(m.id, "marked")
	GamePresentation._evaluate_deduction(g, l, g.board[n_case - 1], 1.0, false)
	var kept: Dictionary = l.workshop_state.presentations.values()[-1].get("burden_strength", {})
	check(kept.has(id_m) and float(kept[id_m].ratio) > 1.0 and kept[id_m].new.size() == 4, "the listener keeps the case's strength, from its four new cards (x%.1f)" % float(kept.get(id_m, {}).get("ratio", 0.0)))
	var plan: Dictionary = g._workshop_plans[l.id + ":good"]
	check(_word(g, l, id_m) and not _word(g, l, BurdenCase.full_id(id_m)), "the push is counted; the full word is context only")
	var backed_m: float = float(l.suspicion[m.id])
	var backed_s: float = float(l.suspicion[s.id])
	# Told again: the same strength, no more.
	GamePresentation._evaluate_deduction(g, l, g.board[n_case - 1], 1.0, false)
	check(l.workshop_state.presentations.values()[-1].burden_strength == kept, "hearing it again adds nothing")
	check(absf(float(l.suspicion[m.id]) - backed_m) < 1e-6, "and their suspicion doesn't move")
	_kept(g, l, m, id_m, kept, texts)
	# The same cards with no word.
	Shared.player_words = false
	load("res://sim/mind.gd").refresh_beliefs(w, l, "")
	var cards_m: float = float(l.suspicion[m.id])
	var cards_s: float = float(l.suspicion[s.id])
	Shared.player_words = true
	print("  %s (backed): cards alone %.3f, with the word %.3f; %s (rival): %.3f, %.3f" % [m.name, cards_m, backed_m, s.name, cards_s, backed_s])
	check(backed_m < cards_m, "backing M clears M")
	check(backed_s > cards_s, "and tells against S, who claims the same mark")
	# Not of this script.
	var bad: Dictionary = {"type": "secret_mod", "holds": true, "mod": "lovers", "target": m.id, "at": plan.prepared.case.conclusion.at}
	check(not Live.Assess.conclusion_issues(plan.prepared.view, {"conclusion": bad}).is_empty(), "a burden the script hasn't got is refused")
	# Evidence against it: no word.
	var again: Dictionary = l.workshop_state.presentations.duplicate(true)
	for k in again:
		if again[k].has("burden_strength"):
			again[k].burden_strength[id_m].ratio = 0.5   # injected: whatever the cards say, the strength read is what counts here
	var weak: Dictionary = load("res://workshop/shared_ledger.gd").prepare(plan.input, again, l.ledger, {}, [])
	check(weak.ready and id_m not in weak.prepared.case.cards, "a case whose own evidence tells against it brings no word")


## A merged set reads the word once, and as the push where the case's own cards are (Lantern's review, Dec 24).
func _merged() -> void:
	var full: Dictionary = {"id": "w:full", "context_only": true, "push": "w", "holds": "x", "rests_on": ["r1"]}
	var run: Dictionary = {"by_id": {"w": {"id": "w"}, "w:full": full, "r1": {"id": "r1"}, "r2": {"id": "r2"}}}
	check(Connections.outside_of(run, ["r2"], ["w:full"]) == ["w:full"], "a set apart from the case's cards reads the full word")
	check(Connections.outside_of(run, ["r1", "r2"], ["w", "w:full"]) == ["w"], "a merged set never reads both")
	check(Connections.outside_of(run, ["r1", "r2"], ["w:full"]) == ["w"], "beside the case's own cards it reads the push")
	check(Connections.outside_of(run, ["w", "r2"], ["w:full"]) == [], "and nothing more where the push is counted already")


## The strength stays with the case that brought it, and follows how far its cards are trusted.
func _kept(g, l, m, id_m: String, kept: Dictionary, texts: Array) -> void:
	var first_key: String = str(l.workshop_state.presentations.keys()[-1])
	var susp: float = float(l.suspicion[m.id])
	# A second case on the same cards, about someone else.
	var view: Dictionary = Live.view(g)
	var cm = CanvasModel.new(view)
	var p: String = cm.add_premise(g.w.demon_id, "evil", Vector2(400, 40))
	for id in cm.nodes.keys():
		if cm.nodes[id].kind == "evidence" and Solver.card_by_id(view, cm.nodes[id].card).get("text", "") == texts[0]:
			cm.connect_cards(id, p)
	var second: int = Live.file(g, cm.compile(p))
	GamePresentation._evaluate_deduction(g, l, g.board[second - 1], 1.0, false)
	var now: Dictionary = l.workshop_state.presentations[first_key].burden_strength
	check(now[id_m].new == kept[id_m].new and absf(float(now[id_m].ratio) / float(kept[id_m].ratio) - 1.0) < 0.35,
		"a second case on the same card leaves the first its strength (x%.1f, was x%.1f)" % [float(now[id_m].ratio), float(kept[id_m].ratio)])
	# A card trusted differently is noticed: a reading by its reliability, anything else by its hearing weight.
	var plan: Dictionary = g._workshop_plans[l.id + ":good"]
	var weighed: Dictionary = BurdenCase._weighed(plan, l.ledger)
	var brought: Array = kept[id_m].new
	var print_was: int = BurdenCase._print(weighed, brought)
	var reading: String = str(brought.filter(func(id): return Solver.card_by_id(weighed.view, id).get("kind", "") == "report")[0])
	var doubted: Dictionary = weighed.duplicate(true)
	doubted.listener.reading_reliability[reading] = 0.3
	check(BurdenCase._print(doubted, brought) != print_was, "a reading they come to doubt is noticed")
	doubted = weighed.duplicate(true)
	for c in doubted.view.cards:
		if c.id in brought and c.id != reading:
			c["hearing_weight"] = 0.2
	check(BurdenCase._print(doubted, brought) != print_was, "and so is a card heard with less trust")
	# A Medium's relay keeps its own route trust when the dead reader is doubted (injected: no Medium in this deal).
	var relayed: Dictionary = weighed.duplicate(true)
	for c in relayed.view.cards:
		if c.id == reading:
			c["accuracy_origin"] = "health:" + reading
	var relay_was: int = BurdenCase._print(relayed, brought)
	relayed.listener.reading_reliability["health:" + reading] = 0.2
	check(BurdenCase._print(relayed, brought) != relay_was, "and so is doubt of the reader behind a relay")
	# The Seer caught lying the next day (injected: a caught lie's doubt, however it came about).
	l.workshop_state["manual_source_doubt"] = {str(Solver.card_by_id(weighed.view, reading).source) + ":*": 0.9}
	var mind = load("res://sim/mind.gd")
	g.w.day += 1
	mind.refresh_beliefs(g.w, l, "")
	var later: Dictionary = l.workshop_state.presentations[first_key].burden_strength
	print("  strength with the Seer discredited: x%.1f" % float(later[id_m].ratio))
	check(later[id_m].print != now[id_m].print, "a Seer discredited the next day has the case weighed again")
	l.workshop_state.erase("manual_source_doubt")
	g.w.day -= 1
	mind.refresh_beliefs(g.w, l, "")
	l.workshop_state.presentations.erase(str(second))
	mind.refresh_beliefs(g.w, l, "")
	print("  back as it was: %.3f, %.3f" % [susp, float(l.suspicion[m.id])])
