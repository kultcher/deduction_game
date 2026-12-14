## How each good vote was decided (narrowing and agency plan, step 1 · I3; Michael, Dec 14).
## Reads the finished game's log only: every `vote_tally` already carries each good voter's
## margin and its parts (`voter_parts`, sim/world_meeting.gd), the same terms MindVote weighs.
## No draws, no decisions, nothing written back. An evil voter's entry there is its shadow's
## evaluation, not the ballot it cast, so rows cover only voters good at the time of the vote
## (case-start alignment, then the Revenant's `turned` and the totem's `freed`; Codex on #1031).
##
## Per vote: the margin (score - need), the parts, whether it sat within CLOSE of the line,
## whether it was pivotal (one vote either way would have changed the tally's outcome), the
## single terms whose removal alone would flip it, and the listener's stance on any case about
## the nominee presented that day (`argument_stance`), so a vote can be joined to the case that
## preceded it by (day, voter, nominee).
extends RefCounted

const CLOSE = 0.05
## Every recorded part is a term MindVote adds to the score (role terms such as a Gravedigger's
## included), so all of them are read; the need is kept whole (its parts aren't in the tally).
const NOT_TERMS = ["total", "need"]

## The tally's outcome for `count` yes votes (World.tally_votes).
static func outcome(count: int, threshold: int, prev_block_count: int) -> String:
	if count < threshold:
		return "fails"
	if count > prev_block_count:
		return "on_block"
	if count == prev_block_count:
		return "tie"
	return "short_of_block"

## One row per good vote, in log order.
static func rows(w) -> Array:
	var out: Array = []
	var stances: Dictionary = {}  # "day|listener|target" -> latest stance that day
	var turned: Dictionary = {}  # id -> evil now, as of this point in the log
	for e in w.dlog.entries:
		if e["type"] in ["turned", "freed"]:
			turned[str(e.get("target", ""))] = e["type"] == "turned"
			continue
		if e["type"] == "argument_stance" and not bool(e["data"].get("evil", false)):
			stances["%d|%s|%s" % [int(e["day"]), str(e["actor"]), str(e["target"])]] = str(e["data"].get("stance", ""))
			continue
		if e["type"] != "vote_tally":
			continue
		var d: Dictionary = e["data"]
		var count: int = int(d.get("count", 0))
		var thr: int = int(d.get("threshold", 0))
		var prev: int = int(d.get("prev_block_count", 0))
		var nominee: String = str(d.get("nominee", ""))
		var parts_map: Dictionary = d.get("voter_parts", {})
		# The ballots actually cast: a good voter decided before any scoring (a Martyr holding
		# its declaration open) has no parts but is still a vote (Codex on #1031).
		var ballots: Array = []
		for vid in d.get("yes", []):
			ballots.append([str(vid), true])
		for vid in d.get("no", []):
			ballots.append([str(vid), false])
		for b in ballots:
			var vid: String = b[0]
			var yes: bool = b[1]
			# Good at the time of the vote only: an evil voter's entry is its shadow's.
			if bool(turned.get(vid, vid in w.initial_evil_ids)) or vid == nominee:
				continue
			var vp: Dictionary = parts_map.get(vid, {})
			var early: bool = vp.is_empty()
			var margin = null if early else float(vp.get("margin", 0.0))
			var parts: Dictionary = vp.get("parts", {})
			var flips: Array = []
			for k in ([] if early else parts.keys()):
				if k in NOT_TERMS:
					continue
				var v: float = float(parts.get(k, 0.0))
				if v == 0.0:
					continue
				# Removing a helping term sinks a yes; removing a hindering one lifts a no.
				if (yes and v > 0.0 and margin - v < 0.0) or (not yes and v < 0.0 and margin - v >= 0.0):
					flips.append(k)
			var other: int = count - 1 if yes else count + 1
			out.append({"day": int(e["day"]), "nominee": nominee, "nominator": str(d.get("by", "")), "voter": str(vid),
				"yes": yes, "margin": margin, "parts": parts, "close": not early and absf(margin) < CLOSE, "early": early,
				"pivotal": outcome(other, thr, prev) != outcome(count, thr, prev), "flips_alone": flips,
				"outcome": str(d.get("outcome", "")), "case_stance": stances.get("%d|%s|%s" % [int(e["day"]), str(vid), nominee], "")})
	return out

## Raw tallies for a sweep record (summed across games by the report).
static func summary(w) -> Dictionary:
	var s := {"votes": 0, "yes": 0, "early": 0, "close": 0, "pivotal": 0, "close_pivotal": 0, "after_case": 0, "after_case_yes": 0,
		"flips_alone": {}, "pivotal_flips_alone": {}}
	for r in rows(w):
		s.votes += 1
		s.yes += int(r.yes)
		s.early += int(r.early)
		s.close += int(r.close)
		s.pivotal += int(r.pivotal)
		s.close_pivotal += int(r.close and r.pivotal)
		if r.case_stance != "":
			s.after_case += 1
			s.after_case_yes += int(r.yes)
		for k in r.flips_alone:
			s.flips_alone[k] = int(s.flips_alone.get(k, 0)) + 1
			if r.pivotal:
				s.pivotal_flips_alone[k] = int(s.pivotal_flips_alone.get(k, 0)) + 1
	return s
