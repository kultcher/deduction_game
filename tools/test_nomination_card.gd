## The nomination card (Michael, Dec 7; BACKLOG "Show the no votes on the vote card"; shape agreed
## by Quill and Herald): one card per nomination, from real meetings. Each public vote has one
## card with the nominator, those for and those against by name, and the player's own vote; its
## subjects are the nominee, the nominator and every voter; the day's outcome is filled when the
## meeting closes without changing the card's evidence identity; and Clemency files a struck,
## spared card. Plays passive 7-NPC games, voting yes on each day's first nomination and invoking
## Clemency once.
extends SceneTree

const Game = preload("res://game/game.gd")
const Evidence = preload("res://workshop/live_evidence.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _init() -> void:
	var votes_seen: int = 0
	var settled_seen: int = 0
	var yes_seen: int = 0
	var spared_seen: int = 0
	var hanged_seen: int = 0
	var id_kept: bool = true
	var shape_ok: bool = true
	var shape_msg: String = ""
	for sd in [41, 52, 63, 74]:
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(sd, 7)
		var ids_at_vote: Dictionary = {}  # card n -> evidence id when filed
		var voted_today: int = -1
		var clemency_used: bool = false
		var steps: int = 0
		while g.w.day <= 3 and not g.w.game_over and steps < 300:
			var cmd: String = "look"
			match g.state:
				"day": cmd = "wait"
				"approach": cmd = "decline"
				"talk": cmd = "bye"
				"meeting": cmd = "done" if g.town_quiet else "wait"
				"night": cmd = "sleep"
				"nomination":
					var nm: Dictionary = g.w.meeting.pending
					if not clemency_used and g.w.tools.get("clemency", 0) > 0 and str(nm.get("by", "")) != "player":
						cmd = "clemency"
						clemency_used = true
					elif not nm.get("proceeded", false):
						cmd = "hear"
					else:
						cmd = "vote yes" if voted_today != g.w.day else "vote no"
						voted_today = g.w.day
			g.command(cmd)
			steps += 1
			for c in g.board:
				if str(c.get("kind", "")) == "nomination" and not ids_at_vote.has(int(c.n)):
					ids_at_vote[int(c.n)] = Evidence.normalize_card(c).id
		var cards: Array = g.board.filter(func(c): return str(c.get("kind", "")) == "nomination")
		# Every public vote has exactly one card that records it.
		for ev in g.w.public_log.filter(func(e): return str(e.get("kind", "")) == "vote"):
			var d: Dictionary = ev.get("data", {})
			var match_c: Array = cards.filter(func(c): return int(c.day) == int(ev.day) and c.nominee == d.nominee and c.yes == d.yes and c.no == d.no and c.vote_outcome == d.outcome and c.nominator == d.nominator and (c.player_vote == "yes") == bool(d.player_yes))
			if match_c.size() != 1:
				shape_ok = false
				shape_msg = "seed %d day %d vote on %s: %d cards" % [sd, int(ev.day), d.nominee, match_c.size()]
			votes_seen += 1
		for c in cards:
			var want: Array = [c.nominee] + ([c.nominator] if c.nominator != "player" else []) + c.yes + c.no
			if not want.all(func(p): return p in c.subject) or not c.subject.all(func(p): return p in want):
				shape_ok = false
				shape_msg = "seed %d card %d subjects %s, want %s" % [sd, int(c.n), str(c.subject), str(want)]
			if int(c.day) < g.w.day or g.w.game_over:
				_check(str(c.outcome) in ["hanged", "failed", "spared"], "seed %d: a settled day's card says how it ended (%s)" % [sd, str(c.outcome)])
				settled_seen += 1
			if str(c.outcome) == "hanged":
				hanged_seen += 1
				_check(g.w.executions.any(func(x): return int(x.day) == int(c.day) and str(x.id) == c.nominee), "seed %d: a hanged card's nominee was hanged that day" % sd)
			if c.player_vote == "yes":
				yes_seen += 1
				_check(str(c.text).contains("For:") and str(c.text).split("Against:")[0].contains("you"), "seed %d: your yes is among those for (%s)" % [sd, c.text])
			if c.vote_outcome == "struck":
				spared_seen += 1
				_check(c.outcome == "spared" and c.yes.is_empty() and c.no.is_empty() and c.player_vote == "none", "seed %d: Clemency files a struck, spared card" % sd)
			if ids_at_vote.has(int(c.n)) and ids_at_vote[int(c.n)] != Evidence.normalize_card(c).id:
				id_kept = false
		# Each day's cards are numbered in order.
		for day in range(1, g.w.day + 1):
			var orders: Array = cards.filter(func(c): return int(c.day) == day).map(func(c): return int(c.order))
			_check(orders == range(1, orders.size() + 1), "seed %d day %d: the nominations are numbered in order (%s)" % [sd, day, str(orders)])
	_check(shape_ok, "every public vote has one nomination card with its nominator, those for and against, and the player's vote; its subjects are the nominee, nominator and every voter%s" % ("" if shape_ok else " (" + shape_msg + ")"))
	_check(votes_seen >= 8 and settled_seen >= 8, "the games hold enough votes (%d) and settled cards (%d)" % [votes_seen, settled_seen])
	_check(yes_seen >= 4, "the player's yes is carried (%d)" % yes_seen)
	_check(spared_seen >= 1, "a Clemency card was filed (%d)" % spared_seen)
	_check(id_kept, "filling the day's outcome keeps each card's evidence identity")
	print("test_nomination_card: votes %d, settled %d, hanged %d, yes %d, clemency %d" % [votes_seen, settled_seen, hanged_seen, yes_seen, spared_seen])
	if fails == 0:
		print("test_nomination_card: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_nomination_card: %d/%d FAILED" % [fails, checks])
		quit(1)
