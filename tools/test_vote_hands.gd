## Raised hands at a vote (ui/vote_hands.gd, ui/meeting_view.gd; docs/design/voting.md, step 1; Michael, Dec 23):
## the sure go up when the vote opens, the undecided as the count nears them, someone wavers, and the two
## tallies follow. Who's sure and who wavers is the town's to say (sim/mind_vote.gd); the votes don't change.
##   godot --headless --path . --script res://tools/test_vote_hands.gd
extends SceneTree
const Hands = preload("res://ui/vote_hands.gd")
const MeetingView = preload("res://ui/meeting_view.gd")
const MindVote = preload("res://sim/mind_vote.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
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

	# People think again just before the vote: an early hand can end in a no, and its owner can be close enough to waver.
	h = Hands.new()
	h.open(["b"])
	h.advance(1.0)
	h.count(ORDER, ["a"], {"b": 1.0}, 0.5)
	h.advance(0.4)
	check(h.up_among(["b"]) == 1 and h.size_of("b") == 1.0, "a hand already up doesn't waver")
	h.advance(0.4)
	check(h.up_among(["b"]) == 0, "and comes down as the count reaches them, if they vote no")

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

	# On the ballot, in nominations set up here: each voter who isn't on the stand is sure of the nominee, so the
	# hands don't depend on how a seed's votes happen to go.
	var g = FixtureSeeds.search_deal(func(d): return {"ok": true} if d.w.living_good().size() >= 5 else {}, 7, 1, 40).g
	var mv = MeetingView.new()
	mv.size = Vector2(974, 722)
	root.add_child(mv)
	mv.set_game(g)
	GameMeeting._start_meeting(g)
	var goods: Array = g.w.living_good()
	for n in 4:
		var by = goods[n]
		var nominee = goods[(n + 1) % goods.size()]
		for v in goods:
			if v != nominee:
				v.suspicion[nominee.id] = 0.97
		g.w.open_nomination(by.id, nominee.id)
		g.state = "nomination"
		mv.stage.clear()
		mv.refresh()
		check(not mv.hands.is_open(), "nomination %d: no hands before the vote is the player's to cast" % (n + 1))
		g.w.meeting.pending["proceeded"] = true
		mv.refresh()
		if n < 3:
			_ballot(g, mv, n + 1)
		else:
			# Called off by Clemency, with no vote (Codex on #1396).
			for i in 60:
				mv._process(0.05)
			var up: int = mv.hands.up_among(g.w.seats())
			g.command("clemency")
			mv.refresh()
			check(up > 0 and not mv.hands.is_open() and mv.hands.up_among(g.w.seats()) == 0 and not "Hands up" in mv._tally_text(), "Clemency takes every hand down (%d were up)" % up)
	# A case put after Proceed (playtest 70821): the hands start again, on what the town thinks once it's heard it.
	var by5 = goods[0]
	var on5 = goods[1]
	g.w.open_nomination(by5.id, on5.id)
	g.state = "nomination"
	g.statement_used = false
	g.w.meeting.pending["proceeded"] = true
	mv.stage.clear()
	mv.refresh()
	for i in 60:
		mv._process(0.05)
	var before: int = mv.hands.up_among(g.w.seats())
	for v in goods:
		v.suspicion[on5.id] = 0.02
	g.statement_used = true
	mv.refresh()
	for i in 60:
		mv._process(0.05)
	check(before > mv.hands.up_among(g.w.seats()) and mv.hands.up_among(g.w.seats()) == MindVote.early_hands(g.w).size(), "a case put after Proceed settles the raised hands afresh (%d, then %d)" % [before, mv.hands.up_among(g.w.seats())])
	mv.queue_free()
	await process_frame
	print("Vote hands: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _ballot(g, mv, n: int) -> void:
	mv.refresh()
	var early: Array = MindVote.early_hands(g.w)
	check(mv.hands.is_open() and mv._tally_text().begins_with("Hands up: 0"), "vote %d: the bar counts the hands" % n)
	for i in 60:
		mv._process(0.05)
	check(mv._tally_text().begins_with("Hands up: %d" % early.size()), "and those who are sure go up (%d)" % early.size())
	var results: Array = g.w.meeting.results
	g.command("vote yes" if n % 2 == 1 else "vote no")
	mv.refresh()
	mv.set_process(false)
	var res: Dictionary = results[-1]
	var hanging: int = res.yes.size() + (1 if res.player_yes else 0)
	var both: bool = false
	if n == 3:
		mv.finish()
	else:
		for i in 200:
			mv._process(0.05)
			both = both or "Votes counted: " in mv._tally_text()
		check(both, "during the count, both tallies show")
	check(mv.hands.up_among(res.order) == hanging and mv._tally_text().begins_with("Votes to execute: %d" % hanging), "and the hands up at the end are the votes to hang (%d%s)" % [hanging, ", finished with a click" if n == 3 else ""])
