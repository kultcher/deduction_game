## Hiding a card and showing it again are both in the play log, with the card, day and phase, so a playtest review can
## tell when a case was put away (Michael, Dec 21; playtest 35941).
##   godot --headless --path . --script res://tools/test_card_hiding_log.gd
extends SceneTree
const Game = preload("res://game/game.gd")
const GameBoard = preload("res://game/game_board.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _entries(g) -> Array:
	return g.w.dlog.entries.filter(func(e): return e["type"] in ["card_hidden", "card_unhidden"])

func _init() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(3, 7)
	var n: int = GameBoard.add_card(g, {"kind": "note", "subject": [], "source": "player", "day": g.w.day, "phase": g.w.phase, "text": "A note."})
	g.command("hide %d" % n)
	var log: Array = _entries(g)
	check(log.size() == 1 and log[0]["type"] == "card_hidden" and int(log[0]["data"]["card"]) == n, "hiding a card is logged, with the card")
	check(log.size() == 1 and int(log[0]["day"]) == g.w.day and int(log[0]["phase"]) == g.w.phase, "and with the day and phase")
	check(log.size() == 1 and "A note." in str(log[0]["reason"]), "and what the card says")
	g.hide_card(n, true)
	check(_entries(g).size() == 1, "hiding it again changes nothing, and isn't logged")
	g.hide_card(n, false)
	log = _entries(g)
	check(log.size() == 2 and log[1]["type"] == "card_unhidden" and int(log[1]["data"]["card"]) == n and not g.board[n - 1]["hidden"], "showing it again is logged")
	g.hide_card(9999, true)
	check(_entries(g).size() == 2, "no such card: nothing logged")
	print("Card hiding log: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
