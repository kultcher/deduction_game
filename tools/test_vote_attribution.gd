## The vote attribution and dry-run vote tools (narrowing and agency plan, step 1 · I3; Michael,
## Dec 14): rows read from a vote tally's own parts, the outcome rule, and a dry run that leaves
## the world's random stream, log and meeting as they were.
##   godot --headless --path . --script res://tools/test_vote_attribution.gd
extends SceneTree

const World = preload("res://sim/world.gd")
const VoteAttribution = preload("res://tools/vote_attribution.gd")
const DryVote = preload("res://tools/dry_vote.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const MindVote = preload("res://sim/mind_vote.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: " + label)


func _init() -> void:
	_outcome()
	_rows()
	_dry()
	print("Vote attribution: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _outcome() -> void:
	check(VoteAttribution.outcome(2, 3, 0) == "fails", "below the threshold fails")
	check(VoteAttribution.outcome(3, 3, 0) == "on_block", "at the threshold goes on the block")
	check(VoteAttribution.outcome(4, 3, 4) == "tie", "a tie with the block")
	check(VoteAttribution.outcome(3, 3, 4) == "short_of_block", "short of the block")


func _rows() -> void:
	var w = World.new()
	w.dlog.set_time(2, "Evening")
	w.dlog.add("argument_stance", "ann", "zed", {"key": "k", "stance": "accept", "evil": false})
	w.dlog.add("argument_stance", "bob", "zed", {"key": "k", "stance": "reject", "evil": true})
	# Three yes (with the player's) against a threshold of three: every yes is pivotal.
	w.dlog.add("vote_tally", "world", "zed", {"nominee": "zed", "by": "ann", "count": 3, "threshold": 3, "prev_block_count": 0,
		"outcome": "on_block", "yes": ["ann", "cat"], "no": ["bob", "dan", "hal", "zed"], "voter_parts": {
		"ann": {"yes": true, "margin": 0.03, "parts": {"suspicion": 0.5, "town_pressure": 0.1, "player_votes_yes": 0.1}},
		"cat": {"yes": true, "margin": 0.3, "parts": {"suspicion": 0.6, "shared_execution_priority": 0.2}},
		"bob": {"yes": false, "margin": -0.1, "parts": {"suspicion": 0.4, "prefers_block": -0.4}},
		"dan": {"yes": false, "margin": -0.5, "parts": {"suspicion": 0.1, "distrusts_nominator": -0.15}},
		"eve": {"yes": true, "margin": 0.2, "parts": {"suspicion": 0.7}}}})
	w.initial_evil_ids = ["fay"]
	# An evil voter's entry is its shadow's evaluation, not its ballot: left out. A role term
	# (the Gravedigger's) is read like any other.
	w.dlog.add("vote_tally", "world", "yan", {"nominee": "yan", "by": "cat", "count": 2, "threshold": 3, "prev_block_count": 0,
		"outcome": "fails", "yes": ["fay", "gus"], "no": [], "voter_parts": {
		"fay": {"yes": false, "margin": -0.2, "parts": {"suspicion": 0.2}},
		"gus": {"yes": true, "margin": 0.05, "parts": {"suspicion": 0.4, "gravedigger_wants_hanging": 0.08}}}})
	var rows: Array = VoteAttribution.rows(w)
	var by := {}
	for r in rows:
		by[r.voter] = r
	check(rows.size() == 6 and not by.has("eve") and not by.has("zed"), "only votes actually cast are rows, never the nominee's own")
	check(by.hal.early and by.hal.margin == null and not by.hal.close and by.hal.flips_alone.is_empty(), "a ballot decided before any scoring is still a row")
	check(not by.has("fay"), "an evil voter's shadow entry is not a good vote")
	check(by.gus.flips_alone.has("gravedigger_wants_hanging"), "a role's own vote term can decide a vote")
	check(by.ann.close and by.ann.pivotal and by.ann.case_stance == "accept", "a close, pivotal yes after an accepted case")
	check(by.ann.flips_alone.has("town_pressure") and by.ann.flips_alone.has("player_votes_yes") and by.ann.flips_alone.has("suspicion"), "each helping term alone flips a close yes")
	check(by.cat.flips_alone == ["suspicion"] and by.cat.pivotal and not by.cat.close, "only suspicion flips a comfortable yes")
	check(by.bob.flips_alone == ["prefers_block"] and by.bob.case_stance == "", "preferring the block alone holds a no; evil stances are ignored")
	check(by.dan.flips_alone.is_empty() and not by.dan.pivotal, "a no that one more yes wouldn't change")
	var s: Dictionary = VoteAttribution.summary(w)
	check(s.votes == 6 and s.yes == 3 and s.early == 1 and s.close == 1 and s.after_case == 1 and s.after_case_yes == 1, "summary tallies")
	check(int(s.flips_alone.get("suspicion", 0)) == 3 and int(s.pivotal_flips_alone.get("prefers_block", 0)) == 0, "summary term counts")


func _dry() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var good: Array = g.w.living_good()
		return {"voter": good[0], "nominee": good[1]} if good.size() >= 2 else {}, 7, FixtureSeeds.SEEDS_FROM, 3)
	if found.is_empty():
		check(false, "no deal with two good souls")
		return
	var w = found.g.w
	var rng_before = w.rng.state
	var log_before: int = w.dlog.entries.size()
	var meeting_before: Dictionary = w.meeting.duplicate(true)
	var r: Dictionary = DryVote.evaluate(w, found.voter, found.nominee.id)
	check(r.has("yes") and r.has("margin") and r.parts.has("suspicion"), "a dry vote returns its parts")
	check(bool(r.yes) == (float(r.margin) >= 0.0), "yes exactly when the margin clears the line")
	check(w.rng.state == rng_before and w.dlog.entries.size() == log_before and w.meeting == meeting_before, "nothing left behind")
	var again: Dictionary = DryVote.evaluate(w, found.voter, found.nominee.id)
	check(is_equal_approx(float(again.margin), float(r.margin)), "a second dry run agrees")
	var no_vote: Dictionary = DryVote.evaluate(w, found.voter, found.nominee.id, "", false)
	check(float(no_vote.parts.get("player_votes_no", 0.0)) < 0.0 and float(no_vote.margin) < float(r.margin), "the player's declared no weighs")
	var plan_before: String = var_to_str(w.evil_plan)
	var ev: Dictionary = DryVote.evaluate(w, w.demon(), found.nominee.id)
	check(ev.get("evil", false) and ev.has("yes") and ev.margin == null, "an evil voter's dry vote gives its strategy's choice")
	check(w.rng.state == rng_before and w.dlog.entries.size() == log_before and w.meeting == meeting_before, "nothing left behind by an evil dry vote")
	w.evil_plan["martyr_intent"] = {"stale": {"by": "x", "yes": true}}
	var plan_marked: String = var_to_str(w.evil_plan)
	DryVote.evaluate(w, w.demon(), found.nominee.id)
	check(var_to_str(w.evil_plan) == plan_marked and plan_before != "", "evil's plan (its cached Martyr intents) is restored after a dry vote")
	w.evil_plan.erase("martyr_intent")
	check(DryVote.evaluate_id(w, found.voter.id, found.nominee.id).margin == r.margin, "by id")
	# No drift: the voter's mind is untouched, even where a real vote's refresh would re-weigh it.
	var v = found.voter
	v.trust = clampf(v.trust_at_reconsider + 0.3, 0.0, 1.0) if v.trust_at_reconsider < 0.7 else v.trust_at_reconsider - 0.3
	var mind_before: String = _mind_state(v)
	DryVote.evaluate(w, v, found.nominee.id)
	check(_mind_state(v) == mind_before, "a dry vote leaves the voter's ledger, beliefs and suspicion as they were")
	MindVote.dry_margin(w, v, found.nominee.id)
	check(_mind_state(v) != mind_before, "(control) the game's own dry_margin does refresh them")
	check(DryVote.evaluate(w, found.voter, found.voter.id).is_empty(), "no dry vote on oneself")


func _mind_state(v) -> String:
	var ledger := {}
	for k in v.ledger:
		ledger[k] = v.ledger[k].get("weight", 0.0)
	return var_to_str([ledger, v.trust_at_reconsider, v.suspicion, v.beliefs.size()])
