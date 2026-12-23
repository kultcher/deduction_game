## Playtest 84166: the walls close in on evil. A town we want to keep.
##
## Michael (Dec 23): "It's a useful example of a game where we want the solver to be powerful enough to
## recognize that the walls have closed in on evil. Any future changes intended to make the town less
## independently competent should ideally preserve this kind of ending." Suggested by Astra.
##
## IF THIS FAILS, FLAG IT TO MICHAEL. Don't loosen a bar to get it green: a failure means the town no longer
## sees what it saw in this game, which is the thing he asked to be told about. He may decide that's fine.
##
## Good won on Day 4, hanging all three evil souls and nobody good (docs/playtests/84166.md). The town is
## frozen just before each of those votes (tools/fixtures/frozen_town.gd): what the board held and what every
## mind knew, with nothing worked out from it. Today's code reads it, judges it and dry-runs the votes.
## So this follows how evidence is read and weighed, and how people vote. It doesn't replay the game, so it
## can't show a change to what someone would have seen, said or remembered earlier on.
##
## The bars are the shape of the ending, not its numbers. Each leaves room for ordinary tuning, and for
## one listener to see it differently: in the game, Fenwick suspected Odette more than Dorian on Day 3
## (#1320 has since settled that).
##   godot --headless --path . --script res://tools/test_playtest_84166.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Mind = preload("res://sim/mind.gd")
const MindVote = preload("res://sim/mind_vote.gd")

## Each vote: who hanged, who nominated them, the votes it needed, and the good people the evidence had
## cleared by then (nobody yet on Day 2). `sees`: how many good listeners must suspect the nominee more than anyone good, by
## `margin` of suspicion (it runs from 0 to about 0.7 here).
const VOTES: Array = [
	{"day": 2, "nominee": "nisha", "by": "player", "need": 5, "sees": 4, "margin": 0.0, "cleared": []},
	{"day": 3, "nominee": "dorian", "by": "odette", "need": 4, "sees": 4, "margin": 0.2, "cleared": ["lian", "kiran"]},
	{"day": 4, "nominee": "agnes", "by": "player", "need": 3, "sees": 3, "margin": 0.2, "cleared": ["lian", "edda", "odette", "kiran"]},
]
## A cleared soul stays well under the doubt anyone starts with (three of ten are evil). They were at 6% or
## less in the game's own numbers.
const CLEAR_CHANCE: float = 0.2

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
	for v in VOTES:
		_vote(v)
	if fails > 0:
		print("The town no longer sees evil cornered in 84166. FLAG THIS TO MICHAEL; don't loosen the test (see the header).")
	print("Playtest 84166: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _vote(v: Dictionary) -> void:
	var data: Dictionary = Frozen.load_file("res://tests/fixtures/playtest_84166_day%d.town" % v.day)
	check(not data.is_empty(), "Day %d: the frozen town loads" % v.day)
	if data.is_empty():
		return
	var thawed: Dictionary = Frozen.thaw(data)
	var g = thawed.g
	var w = g.w
	check(thawed.lost.is_empty(), "Day %d: everything frozen still has a place to go (%s). If a field was renamed or removed, move its value over in FrozenTown.thaw" % [v.day, str(thawed.lost)])
	var who: String = w.by_id[v.nominee].name
	var sees: Array = []
	var yes: Array = []
	var said: Array = []
	var doubted: Array = []
	for n in w.living():
		if n.is_evil():
			continue
		Mind.refresh_beliefs(w, n, " (thawed)")
		var chances: Dictionary = g._workshop_evaluations.get(n.id + ":good", {}).get("proposal", {}).get("connections", {}).get("posterior", {})
		check(not chances.is_empty(), "Day %d: today's judge reads %s's mind" % [v.day, n.name])
		var on_them: float = Mind.susp(n, v.nominee)
		var most: float = 0.0   # the good person they suspect most
		for m in w.living():
			if m != n and not m.is_evil():
				most = maxf(most, Mind.susp(n, m.id))
		if on_them > most + v.margin:
			sees.append(n.id)
		var vote: Dictionary = MindVote.dry_vote(w, n, v.nominee, v.by)
		if vote.get("yes", false):
			yes.append(n.id)
		for id in v.cleared:
			if id != n.id and float(chances.get(id, 1.0)) >= CLEAR_CHANCE:
				doubted.append("%s by %s (%d%%)" % [id, n.id, roundi(100.0 * float(chances.get(id, 1.0)))])
		said.append("%s %.2f against %.2f, vote %+.2f" % [n.id, on_them, most, float(vote.get("margin", 0.0))])
	print("Day %d, %s: %s" % [v.day, who, "; ".join(PackedStringArray(said))])
	check(sees.size() >= v.sees, "Day %d: %d good listeners suspect %s clearly more than anyone good (at least %d)" % [v.day, sees.size(), who, v.sees])
	check(yes.size() >= v.need, "Day %d: %d of the good would vote to hang %s, without the player's lead (%d needed)" % [v.day, yes.size(), who, v.need])
	if v.cleared.is_empty():
		return
	check(doubted.is_empty(), "Day %d: the good people the evidence had cleared stay clear%s" % [v.day, "" if doubted.is_empty() else ": " + ", ".join(PackedStringArray(doubted))])
