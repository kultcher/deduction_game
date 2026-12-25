## Read-only taps for the balance sweep's belief-model counters (Lantern; Michael, Dec 20:
## "acting versus judge at the vote, by Insight" and "unmatched killer traces", on condition
## they don't noticeably slow sweeps). Nothing here draws from an RNG, refreshes a belief or
## calls the solver; it reads values the game already computed.
extends RefCounted

const InfluenceRecord = preload("res://game/influence_record.gd")
const C = preload("res://sim/content.gd")
const GameBoard = preload("res://game/game_board.gd")


## The influence recorder with one addition: at each good voter's ballot (the world's observe
## hook calls compare() right after that voter's own pre-vote refresh, sim/world_meeting.gd),
## note the voter's judge value and acting value on the nominee from that refresh's connections
## result. compare() itself runs unchanged.
class VoteGapRecord extends "res://game/influence_record.gd":
	var gap_rows: Array = []

	func compare(g, voter, nominee: String, by: String, actual: Dictionary) -> Dictionary:
		var out: Dictionary = super.compare(g, voter, nominee, by, actual)
		if not voter.is_evil() and not voter.is_shadow:
			var cx: Dictionary = g._workshop_evaluations.get(voter.id + ":good", {}).get("proposal", {}).get("connections", {})
			var judge = cx.get("judge_posterior", {}).get(nominee, null)
			var acting = cx.get("posterior", {}).get(nominee, null)
			if judge != null and acting != null:
				gap_rows.append({"day": int(g.w.day), "voter": voter.id, "nominee": nominee, "judge": float(judge),
					"acting": float(acting), "yes": bool(actual.get("yes", false)), "evil": g.w.by_id[nominee].is_evil()})
		return out


## Swap the game's recorder for VoteGapRecord, keeping what it already holds. Call after new_case.
static func attach(g) -> void:
	var rec := VoteGapRecord.new()
	rec.events = g.influence.events
	g.influence = rec


static func vote_gap_rows(g) -> Array:
	return g.influence.gap_rows if g.influence is VoteGapRecord else []


## The vote-gap summary for the sweep record: good voters' ballots with a stored connections
## result. gap = acting - judge on the nominee (chance of evil). "split": the two on opposite sides
## of even odds. Split by whether the nominee was evil.
static func vote_gap(rows: Array) -> Dictionary:
	var out := {"n": rows.size(), "abs_gap_sum": 0.0, "gap_sum": 0.0, "split": 0, "split_acting_higher": 0,
		"on_evil": {"n": 0, "judge_sum": 0.0, "acting_sum": 0.0}, "on_good": {"n": 0, "judge_sum": 0.0, "acting_sum": 0.0}}
	for r in rows:
		var d: float = r.acting - r.judge
		out.abs_gap_sum += absf(d)
		out.gap_sum += d
		if (r.acting >= 0.5) != (r.judge >= 0.5):
			out.split += 1
			if r.acting >= 0.5:
				out.split_acting_higher += 1
		var side: Dictionary = out.on_evil if r.evil else out.on_good
		side.n += 1
		side.judge_sum += r.judge
		side.acting_sum += r.acting
	return out


## Killer traces the town can't match (held pitch; built because it's free: one pass over the
## scenes and the board at game end, no solver). For each searched kill scene's "locations"
## trace left by the Demon who killed there: "seen" when the killer's work is among its places or
## a haunt the player has learned (a board card or profile receipt) names one of them; "unseen"
## when the killer fits it only through haunts the player hasn't learned; "no_fit" when the
## killer frequents none of them. Read at game end, so a haunt learned after the search counts.
static func killer_traces(g) -> Dictionary:
	var w = g.w
	var out := {"searched": 0, "seen": 0, "unseen": 0, "no_fit": 0}
	# The haunts the player has learned (Codex on #1147): profile receipts (tavern rumour, a talk,
	# an observation) as well as board cards, whose subject is a list; and the player's known_haunts.
	var haunt_cards: Dictionary = {}  # id -> [loc]
	for who in g.known_haunts:
		haunt_cards[who] = Array(g.known_haunts[who]).duplicate()
	for c in GameBoard.all_receipts(g):
		if c.get("deleted", false) or str(c.get("kind", "")) != "haunt":
			continue
		var subj = c.get("subject", c.get("subjects", []))
		for who in (subj if subj is Array else [subj]):
			if not haunt_cards.has(who):
				haunt_cards[who] = []
			for l in c.get("locs", [c.get("loc", "")]):
				if l != "":
					haunt_cards[who].append(l)
	for sid in w.scenes:
		var sc: Dictionary = w.scenes[sid]
		if not sc.get("searched", false):
			continue
		var victim = w.by_id.get(str(sc.get("victim", "")))
		if victim == null or str(victim.death_cause) != "demon":
			continue
		# Only the killer's traces (Codex on #1147): a passing night-walker can leave one too; a
		# Maniac can leave two of its own.
		var killer_id: String = str(sc.get("trace", {}).get("actor", ""))
		for tr in sc.get("traces", []):
			if str(tr.get("trace_family", "")) != "locations" or str(tr.get("actor", "")) != killer_id:
				continue
			var killer = w.by_id.get(killer_id)
			if killer == null:
				continue
			out.searched += 1
			var locs: Array = tr.get("locs", [])
			if killer.work in locs or haunt_cards.get(killer.id, []).any(func(l): return l in locs):
				out.seen += 1
			elif killer.haunts.any(func(l): return l in locs):
				out.unseen += 1
			else:
				out.no_fit += 1
	return out
