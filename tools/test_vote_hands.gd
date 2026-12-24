## Raised hands at a vote (ui/vote_hands.gd, ui/meeting_view.gd; docs/design/voting.md, step 1; Michael, Dec 23):
## the sure go up when the vote opens, the undecided as the count nears them, someone wavers, and the two
## tallies follow. Who's sure and who wavers is the town's to say (sim/mind_vote.gd); the votes don't change.
##   godot --headless --path . --script res://tools/test_vote_hands.gd
extends SceneTree
const Hands = preload("res://ui/vote_hands.gd")
const MeetingView = preload("res://ui/meeting_view.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

const ORDER = ["a", "b", "c", "player", "d", "e", "f"]

func _run() -> void:
	# The vote opens.
	var h = Hands.new()
	h.open(["d", "a"])
	check(h.is_open() and h.up_among(ORDER) == 0, "nobody's hand is up the moment the vote opens")
	h.advance(1.0)
	check(h.up_among(ORDER) == 1 and h.size_of("d") == 1.0 and h.size_of("a") == 0.0, "the sure go up one after another")
	h.advance(1.5)
	var biggest: float = 0.0
	for i in 20:
		biggest = maxf(biggest, h.size_of("a"))
		h.advance(0.02)
	check(biggest > 1.15 and is_equal_approx(h.size_of("a"), 1.0) and not h.moving(), "with a bounce past full size and back (%.2f)" % biggest)

	# The count: "a", "c" and "d" vote to hang with the player, "e" wavers and votes no, "f" wavers and votes yes.
	h.count(ORDER, ["a", "c", "player", "d", "f"], {"e": 0.5, "f": 1.0}, 0.5)
	check(h.up_among(["player"]) == 1 and h.up_among(["c"]) == 0, "the player's hand goes up with their vote; the undecided wait")
	h.advance(0.5)   # the count is at "b", a seat before "c"
	check(h.up_among(["c"]) == 1 and h.up_among(["b"]) == 0, "one goes up as the count nears them; a no never does")
	h.advance(1.3)   # at 1.8 of 2.5 to "e"
	check(h.size_of("e") > 0.3 and h.size_of("e") < 1.0 and h.up_among(["e"]) == 0, "a waverer shows a smaller hand, not counted as up (%.2f)" % h.size_of("e"))
	h.advance(0.8)
	check(h.size_of("e") == 0.0, "and takes it down before a no")
	h.advance(1.0)
	check(h.size_of("f") == 1.0 and h.up_among(["f"]) == 1, "or keeps it up for a yes")
	check(h.up_among(ORDER) == 5, "in the end, the hands up are the votes to hang")

	# Voting at once, clicking to finish, and reduced motion.
	h = Hands.new()
	h.open(["a", "d"])
	h.count(ORDER, ["a", "d"], {}, 0.5)
	h.advance(0.01)
	check(h.up_among(["a", "d"]) == 2, "voting at once brings every early hand up together")
	h.count(ORDER, ["a", "d"], {"e": 1.0}, 0.5)
	h.finish(["a", "d"])
	check(h.up_among(ORDER) == 2 and h.size_of("e") == 0.0 and not h.moving(), "finishing at once leaves only the votes to hang")
	h = Hands.new()
	h.still = true
	h.open(["a"])
	h.advance(Hands.FIRST + 0.01)
	check(h.size_of("a") == 1.0, "with reduced motion a hand is there at once, at its size")

	# On the ballot.
	var g = FixtureSeeds.search_deal(func(_g): return {"ok": true}, 7, 1, 1).g
	var mv = MeetingView.new()
	mv.size = Vector2(974, 722)
	root.add_child(mv)
	mv.set_game(g)
	mv.stage.visible = false
	var seats: Array = g.w.seats()
	var npcs: Array = seats.filter(func(s): return s != "player")
	g.state = "nomination"
	g.w.meeting["pending"] = {"by": npcs[0], "nominee": npcs[2]}
	mv.refresh()
	check(not mv.hands.is_open(), "no hands before the vote is the player's to cast")
	g.w.meeting["pending"]["proceeded"] = true
	mv.refresh()
	check(mv.hands.is_open() and mv._tally_text().begins_with("Hands up: 0"), "then the bar counts the hands (%s)" % mv._tally_text().get_slice("\n", 0))
	var order: Array = seats.slice(seats.find(npcs[2]) + 1) + seats.slice(0, seats.find(npcs[2]) + 1)
	g.w.meeting["results"] = [{"order": order, "yes": [order[0], order[1]], "player_yes": true, "nominee": npcs[2], "by": npcs[0], "threshold": 4, "outcome": "fails"}]
	mv.refresh()
	mv.set_process(false)
	var said: Array = []
	for i in 40:
		mv._process(0.1)
		said.append(mv._tally_text().get_slice("\n", 0))
	check(said.any(func(t): return t.begins_with("Hands up: ") and t.ends_with("Votes counted: 1")), "a hand leaves the first tally for the second as it's counted")
	mv.finish()
	check(mv._tally_text().begins_with("Votes to execute: 3") and mv.hands.up_among(seats) == 3, "and the result reads as before (%s)" % mv._tally_text().get_slice("\n", 0))
	g.w.meeting["pending"] = {"by": npcs[1], "nominee": npcs[3]}
	mv.refresh()
	check(mv.hands.up_among(seats) == 0 and not mv.hands.is_open(), "the next nomination starts with every hand down")
	mv.queue_free()
	await process_frame
	print("Vote hands: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
