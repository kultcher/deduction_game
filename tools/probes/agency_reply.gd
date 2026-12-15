## I4, the reply against the move (Herald; agency review step 1, Michael, Dec 14). Measurement only:
## no line changes (wording and presentation are on hold, Michael, Dec 14).
## Around each command that puts a case to listeners (a presentation, the case at a nomination, or
## a nomination with a filed case), for every good listener who assessed it (an
## "argument_stance" entry this command logged), one row with:
##   reply_key, voiced_stance, scoped_stance   what they said, and the scoped assessment behind it
##   kind, target                              the case's conclusion type and its subject
##   susp_before/after, toward                 their stored suspicion of the target, and how far it
##                                             moved toward the claim (WorkshopPresentation.belief_toward)
##   judge_before/after                        their judge posterior for the target (agency_judge.judge_rows)
##   lean_tail                                 the reply carries the "movements favour that reading" tail
##   spoken, bundled, lean_tail_seen           what the player saw of it: "full" (their own reply), "chime"
##                                             (summarised into a short agreement; bundled=true), "none";
##                                             the tail counts as seen only in a full reply
##   vote_before/after                         a dry-run vote on the target (Beadle's tools/dry_vote.gd); null
##                                             until #1031 lands; margin_delta is the change in its margin
##   moved_3pt, moved_5pt                       whether |net move| reaches 3 or 5 points (Lantern's side bands)
##   flags                                     the four mismatches I4 counts:
##     lean_tail_on_reject   the tail, shown in full, favours the case while the voiced stance is reject
##     reject_moved_away     "reject" voiced for a belief that moved away (vs. one that stayed put)
##     vote_flip_unvoiced    the dry vote changed and nothing in the reply says so (no reply voices
##                           a vote intent today, so every flip counts)
##     moved_no_vote_change  accept or partial voiced, but the dry vote didn't change
## A good listener who answered from the repeat cache (no assessment) gets a row with assessed=false and
## repeat=true, when their own repeat line shows in the command's speech (see after()).
## Reads stored state only (tools/probes/probe_out.gd rules).
extends RefCounted

const WP = preload("res://game/workshop_presentation.gd")
const Judge = preload("res://tools/probes/agency_judge.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Tuning = preload("res://sim/tuning.gd")

var out = null
var _log_size: int = 0
var _susp: Dictionary = {}      # listener -> suspicion copy
var _judge: Dictionary = {}     # listener -> judge_rows
var _repeats: Dictionary = {}   # repeat_key -> result dictionary (identity, to spot fresh ones)
var _votes: Dictionary = {}     # listener -> {target: vote}
var _has_dry: bool = false
var _shown: Dictionary = {}  # listener -> {text, bundled}: their speech this command
var _grade: Dictionary = {}  # the presented case's badge, read before the command
var _case_target: String = ""  # the presented card's subject, read before the command
static var _dv: Script = null  # tools/dry_vote.gd, loaded at run time so the probe parses without it
## On: DryVote.evaluate_id routes to MindVote.dry_vote, which skips reconsider and restores
## everything it touches (Beadle, #1031). Without tools/dry_vote.gd the columns stay null. An
## earlier dry vote refreshed beliefs, so the game drifted (Beadle and Lantern, Dec 14).
const DRY_VOTE_ON := true
## The canonical repeat answers (WorkshopPresentation._present's repeat path); voiced lines keep
## them as their statement.
const REPEAT_STATEMENTS := ["I heard you say that at the meeting. My assessment is unchanged.",
	"You've heard this from me already. My assessment is unchanged."]


func begin(_g, _seed: int, writer) -> void:
	out = writer
	_has_dry = DRY_VOTE_ON and ResourceLoader.exists("res://tools/dry_vote.gd")
	if _has_dry:
		_dv = load("res://tools/dry_vote.gd")


func before(g, cmd: String, _seq: int) -> void:
	_susp.clear()
	if not presents(cmd):
		return
	_case_target = case_target(g, cmd)
	_grade = case_grade(g, cmd)
	_log_size = g.w.dlog.entries.size()
	_susp.clear()
	_judge.clear()
	_votes.clear()
	_repeats = g._workshop_repeats.duplicate()  # shallow: values keep their identity
	for n in g.w.living_good():
		_susp[n.id] = n.suspicion.duplicate()
		_judge[n.id] = Judge.judge_rows(g, n.id)
		if _has_dry:
			var v: Dictionary = {}
			for m in g.w.living():
				if m.id != n.id:
					v[m.id] = _dry(g, n, m.id)
			_votes[n.id] = v


func after(g, cmd: String, _reply: String, seq: int) -> void:
	if not presents(cmd) or _susp.is_empty():
		return
	var event: String = Judge.event_of(cmd)
	var fresh: Dictionary = {}  # listener -> latest fresh result this command
	for rk in g._workshop_repeats:
		var res = g._workshop_repeats[rk].get("result", {})
		if _repeats.has(rk) and is_same(_repeats[rk].get("result", {}), res):
			continue
		fresh[str(rk).split("|")[0].split(":")[0]] = res
	# What the player actually saw from each listener: a summarised town answer
	# (game/response_bundles.gd) shows most listeners as a short chime ("bundled"), not their own
	# reply, so the reply columns say whether the words were shown (Codex on #1032).
	_shown.clear()
	for ev in g.last_events:
		if str(ev.get("k", "")) == "speech":
			var sp: String = str(ev.get("speaker", ""))
			var was: Dictionary = _shown.get(sp, {"text": "", "bundled": true})
			_shown[sp] = {"text": str(was.text) + " " + str(ev.get("text", "")),
				"bundled": bool(was.bundled) and bool(ev.get("bundled", false))}
	var entries: Array = g.w.dlog.entries
	var seen: Dictionary = {}
	# The presented card's subject, so repeat rows carry a target even when every listener took the
	# cached-repeat path and no stance was logged (Codex on #1032); a logged stance overrides it.
	var target: String = _case_target
	for i in range(_log_size, entries.size()):
		var e: Dictionary = entries[i]
		if e.type != "argument_stance" or bool(e.data.get("evil", false)):
			continue
		var lid: String = str(e.actor)
		if not _susp.has(lid) or seen.has(lid):
			continue
		seen[lid] = true
		target = str(e.target)
		out.write("agency_reply", _row(g, seq, cmd, event, lid, str(e.target), e.data, fresh.get(lid, {})))
	# A listener answered from the repeat cache (WorkshopPresentation._present's early return) logs
	# no stance and leaves _workshop_repeats as it was (Codex on #1032). What still shows is their
	# own "my assessment is unchanged" line in the command's speech, so only that canonical repeat
	# statement makes a row. Any other speech (a summarised chime, a nominee's defence) can't be told
	# from a repeat, so it makes none (Lantern and Codex on #1032). On a nomination the nominee
	# defends themselves rather than hearing the case, so they're left out there; in conversation
	# the case's subject is the audience and counts (Codex on #1032).
	var repeats: Dictionary = {}
	for ev in g.last_events:
		if str(ev.get("k", "")) != "speech" or not (str(ev.get("statement", "")) in REPEAT_STATEMENTS):
			continue
		var sid: String = str(ev.get("speaker", ""))
		if _susp.has(sid) and not seen.has(sid) and not (event == "nominate" and sid == target):
			repeats[sid] = true
	for lid in repeats:
		var row: Dictionary = out.key(g, seq, cmd, event)
		row.merge({"listener": lid, "target": target, "assessed": false, "repeat": true})
		out.write("agency_reply", row)
	_susp.clear()


## A command that may put a case to listeners, by any route (Judge.puts_case; Codex on #1032).
static func presents(cmd: String) -> bool:
	return Judge.puts_case(cmd)


## The board card a command presents, by the game's own routing (Codex on #1039):
## - nominate: as GameMeeting._player_nomination reads it. The last word "raw" means no case,
##   "N" or "#N" picks card N, and otherwise the case on deck for the nominee
##   (GameMeeting.on_deck_case).
## - any other command: the first card number among its words ("#N" or "N").
## {} if none.
static func case_card(g, cmd: String) -> Dictionary:
	var words: PackedStringArray = cmd.strip_edges().split(" ", false)
	if words.is_empty():
		return {}
	if words[0] == "nominate":
		var rest: PackedStringArray = words.slice(1)
		if rest.is_empty():
			return {}
		var last: String = rest[-1].to_lower()
		if rest.size() > 1 and last == "raw":
			return {}
		if rest.size() > 1 and last.trim_prefix("#").is_valid_int():
			return _board_card(g, last.trim_prefix("#").to_int())
		var n = g.find_npc(" ".join(rest))
		return GameMeeting.on_deck_case(g, n.id) if n != null else {}
	for word in words.slice(1):
		var w: String = word.trim_prefix("#")
		if w.is_valid_int():
			var card: Dictionary = _board_card(g, w.to_int())
			if not card.is_empty():
				return card
	return {}


static func _board_card(g, num: int) -> Dictionary:
	return g.board[num - 1] if num >= 1 and num <= g.board.size() else {}


## The subject of the card a command presents (case_card), "" if none.
static func case_target(g, cmd: String) -> String:
	var conc = case_card(g, cmd).get("conclusion", {})
	return str(conc.get("a", conc.get("target", ""))) if conc is Dictionary else ""


## The badge the player saw on the presented case, as the Workshop computes it (WorkshopCanvas
## .test_juror on the card's workshop case; Michael, Dec 15: agency targets by case strength).
## band maps the badge onto Michael's words (Lantern and Herald, Dec 15): Strong, Damning or
## Conclusive = strong, Moderate = moderate, Weak = weak; Negligible and Argues against =
## unsupported. {} for a card with no workshop case (a flat deduction) or one the juror can't weigh.
static func case_grade(g, cmd: String) -> Dictionary:
	var card: Dictionary = case_card(g, cmd)
	if not card.has("workshop_case"):
		return {}
	var r: Dictionary = WorkshopCanvas.test_juror(g, card.workshop_case)
	if not r.get("ready", false):
		return {}
	var cat: String = str(r.get("category", ""))
	# The chip's label, as ui/workshop_canvas_view.gd STRENGTH_TEXT has it.
	var text: String = {"contradicts": "Argues against", "none": "Negligible", "weak": "Weak", "moderate": "Moderate", "strong": "Strong"}.get(cat, cat)
	if cat == "damning":
		# The chip as ui/workshop_canvas_view.gd top_tier() shows it: Damning on a premise
		# naming someone that doesn't clear them, Conclusive on good / not the Demon, else Strong.
		var conc: Dictionary = card.workshop_case.get("conclusion", {})
		var ctype: String = str(conc.get("type", ""))
		if str(conc.get("target", "")) != "" and ctype not in WorkshopCanvas.PREMISE_CLEARS:
			text = "Damning"
		elif ctype in ["good", "notdemon"]:
			text = "Conclusive"
		else:
			text = "Strong"
	var band: String = {"damning": "strong", "strong": "strong", "moderate": "moderate", "weak": "weak"}.get(cat, "unsupported")
	return {"case_grade": cat, "case_badge": text, "case_band": band, "case_lr": snappedf(float(r.get("lr", 0.0)), 0.0001)}


func finish(_g) -> void:
	pass


func _row(g, seq: int, cmd: String, event: String, lid: String, target: String, stance_data: Dictionary, res: Dictionary) -> Dictionary:
	var n = g.w.by_id[lid]
	var dlg: Dictionary = res.get("dialogue", {})
	var kind: String = _kind(res, target)
	var before: float = float(_susp[lid].get(target, 0.1))
	var after: float = float(n.suspicion.get(target, 0.1))
	var toward: float = WP.belief_toward(kind, before, after)
	var voiced: String = str(stance_data.get("stance", ""))
	var text: String = str(dlg.get("voiced_text", ""))
	var tail_line: String = Dialogue.voice_line(lid, "present_move_trace_lean", "The movements favor that reading, though as circumstantial support rather than proof.")
	var lean_tail: bool = tail_line != "" and text.contains(tail_line.substr(0, mini(28, tail_line.length())))
	# What the player saw: the listener's own reply, a chime standing in for it, or nothing.
	var shown: Dictionary = _shown.get(lid, {})
	var spoken: String = "none" if shown.is_empty() else ("chime" if bool(shown.bundled) else "full")
	var lean_tail_seen: bool = lean_tail and spoken == "full"
	var jb: Dictionary = _judge.get(lid, {}).get(target, {})
	var ja: Dictionary = Judge.judge_rows(g, lid).get(target, {})
	var vb = _votes.get(lid, {}).get(target, null) if _has_dry else null
	var va = _dry(g, n, target) if _has_dry and g.w.by_id.has(target) and target != lid else null
	var flags: Array = []
	if lean_tail_seen and voiced == "reject":
		flags.append("lean_tail_on_reject")
	if voiced == "reject" and toward <= -float(Tuning.Workshop.STANCE_MOVE.partial):
		flags.append("reject_moved_away")
	var vote_changed = null
	if vb != null and va != null:
		vote_changed = _yes(vb) != _yes(va)
		if vote_changed:
			flags.append("vote_flip_unvoiced")
		elif voiced in ["accept", "partial"]:
			flags.append("moved_no_vote_change")
	var row: Dictionary = out.key(g, seq, cmd, event)
	row.merge({"listener": lid, "target": target, "assessed": true, "kind": kind, "repeat": bool(stance_data.get("repeat", false)),
		"reply_key": str(dlg.get("voiced_reply_key", "")), "voiced_stance": voiced, "scoped_stance": str(stance_data.get("scoped_stance", "")),
		"susp_before": snappedf(before, 0.0001), "susp_after": snappedf(after, 0.0001), "toward": snappedf(toward, 0.0001),
		"band": _band(toward), "moved_3pt": absf(toward) >= 0.03, "moved_5pt": absf(toward) >= 0.05,
		"judge_before": jb.get("posterior", null), "judge_after": ja.get("posterior", null),
		"case_grade": _grade.get("case_grade", null), "case_badge": _grade.get("case_badge", null), "case_band": _grade.get("case_band", null), "case_lr": _grade.get("case_lr", null),
		"lean_tail": lean_tail, "spoken": spoken, "bundled": spoken == "chime", "lean_tail_seen": lean_tail_seen, "vote_before": vb, "vote_after": va, "vote_changed": vote_changed, "margin_delta": _margin_delta(vb, va), "flags": flags})
	return row


## The case's conclusion type: the headline claim's, as WorkshopPresentation._present takes it from the
## presented root (Codex on #1032). assessment.claims is in argument-id order, not root first, so the
## root is the claim nothing else feeds into (no parents; workshop/canvas_model.gd) about this
## stance's target. Falls back to any parentless claim, then any claim about the target, then "evil".
static func _kind(res: Dictionary, target: String) -> String:
	var claims: Array = res.get("assessment", {}).get("claims", [])
	var picks: Array = [
		func(c): return c.get("parents", []).is_empty() and _claim_target(c) == target,
		func(c): return c.get("parents", []).is_empty(),
		func(c): return _claim_target(c) == target]
	for pick in picks:
		for c in claims:
			var t: String = str(c.get("conclusion", {}).get("type", ""))
			if t != "" and pick.call(c):
				return t
	return "evil"


static func _claim_target(c: Dictionary) -> String:
	var conc: Dictionary = c.get("conclusion", {})
	return str(conc.get("target", conc.get("a", "")))


## Where the net move falls against the voiced-stance thresholds: away, unchanged, partial, accept.
static func _band(toward: float) -> String:
	var mv: Dictionary = Tuning.Workshop.STANCE_MOVE
	if toward >= float(mv.accept):
		return "accept"
	if toward >= float(mv.partial):
		return "partial"
	if toward <= -float(mv.partial):
		return "away"
	return "unchanged"


## Beadle's per-voter dry run ({yes, margin, parts, evil}). Must leave beliefs as it found them.
static func _dry(g, n, nominee: String):
	return _dv.call("evaluate_id", g.w, str(n.id), nominee)


static func _yes(v) -> bool:
	if v is Dictionary:
		return bool(v.get("yes", false))
	return bool(v)


static func _margin_delta(vb, va):
	if vb is Dictionary and va is Dictionary and vb.get("margin") != null and va.get("margin") != null:
		return snappedf(float(va.margin) - float(vb.margin), 0.0001)
	return null
