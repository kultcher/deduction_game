## How much a nomination sways people is graded on what was cited, not on what the player happens to hold (Michael, Dec 31: "what the player knows should
## never directly affect NPC-to-NPC interactions"; game/case_lift.gd).
##   - a nomination that cites a reading the player never heard is graded as it would be if they had;
##   - what's lent to the grade is gone afterwards, and a card nobody can place is still left out.
##   godot --headless --path . --script res://tools/test_nomination_grade.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Lift = preload("res://game/case_lift.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const GameBoard = preload("res://game/game_board.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_unheard()
	print("Nominations are graded on what was cited: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Setup only: a good person holding somebody else's reading, about a third person, that the player has never heard: one that
## points at two people (an Archivist's, or a Seer's or Diviner's "yes"), so there's something to grade.
func _unheard() -> void:
	var f: Dictionary = Seeds.search(2, func(g):
		var on_board: Dictionary = {}
		for c in GameBoard.all_receipts(g):
			on_board[str(Evidence.normalize_card(c).id)] = true
		for n in g.w.living_good():
			for source in n.known_claims:
				for e in n.known_claims[source].get("readings", []):
					var card: Dictionary = Bridge._reading(source, e)
					var id: String = str(Evidence.normalize_card(card).id)
					var named: Array = g.w.living().filter(func(p): return p.id != n.id and p.id != source and JSON.stringify(e.get("data", {})).contains("\"%s\"" % p.id)).map(func(p): return p.id)
					if source != n.id and (bool(e.get("data", {}).get("yes", false)) or str(e.get("role", "")) == "archivist") and not named.is_empty() and not on_board.has(id) and g._workshop_plans.get(n.id + ":good", {}).get("input", {}).get("evidence", []).any(func(r): return r.id == id):
						return {"who": n.id, "about": named[0], "card": card}
		return {}, 7, Seeds.SEEDS_FROM, 40)
	check(not f.is_empty(), "somebody was told a reading the player hasn't heard")
	if f.is_empty():
		return
	var g = f.g
	var id: String = str(Evidence.normalize_card(f.card).id)
	var nomination: Dictionary = {"key": "nomination:%s:%s" % [f.who, f.about], "presenter": f.who, "target": f.about, "type": "evil", "cards": [id], "day": int(g.w.day)}
	var held: int = g.profile_receipts.size()
	var unheard: Dictionary = Lift.grade_nomination(g, nomination)
	check(Lift.beyond_board(g, nomination).map(func(r): return r.id) == [id], "the cited reading is found with whoever cited it")
	check(unheard.complete and g.profile_receipts.size() == held, "the grade counts it, and the player is left holding nothing new")
	var stranger: Dictionary = Lift.grade_nomination(g, nomination.merged({"cards": ["fact:nobody"]}, true))
	check(not stranger.complete and stranger.cat == "", "a card nobody can place is still left out")
	GameBoard.add_card(g, f.card.duplicate(true))
	var heard: Dictionary = Lift.grade_nomination(g, nomination)
	check(heard.complete and heard.cat != "" and heard.cat == unheard.cat, "and it's the grade they'd give with the reading on the player's board (%s)" % heard.cat)
