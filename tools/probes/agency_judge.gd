## I1, the judge's decomposition (Lantern; agency review step 1, Michael, Dec 14). For each good
## listener and each other person, where the listener's chance that the person is evil comes from,
## read from the listener's stored connections result (Connections.refresh, kept on the proposal):
##   prior          the script's starting chance
##   l3_baseline    log-odds from the prior to the public baseline (deaths, hangings, proofs, claims)
##   l2_named       summed lean of evidence items whose cards name the person
##   l2_unnamed     summed lean of items whose cards don't name them (spillover, Astra's L2)
##   core, cases, withheld, spared    the other leans Connections.refresh adds
##   l1_shift       the common shift that keeps the total at the evil count (Astra's L1)
##   posterior      the listener's chance; proved/settled flag people the judge doesn't move
## Rows at every change of day or phase ("refresh"), and before and after each presentation,
## nomination and ballot. Reads stored state only (tools/probes/probe_out.gd rules).
extends RefCounted

const Connections = preload("res://workshop/connections.gd")

var out = null


func begin(g, _seed: int, writer) -> void:
	out = writer
	_last_tick = ""


var _last_tick: String = ""


var _ev: String = ""   # this command's event, classified on the state before it ran


func before(g, cmd: String, seq: int) -> void:
	_ev = event_of(cmd, str(g.state))
	var ev: String = _ev
	if ev != "":
		_rows(g, seq, cmd, ev + ":before")


func after(g, cmd: String, _reply: String, seq: int) -> void:
	var ev: String = _ev
	if ev != "":
		_rows(g, seq, cmd, ev + ":after")
	var tick: String = "%d:%d" % [int(g.w.day), int(g.w.phase)]
	if tick != _last_tick:
		_last_tick = tick
		_rows(g, seq, cmd, "refresh")


func finish(_g) -> void:
	pass


## Verbs that put a case to a listener: "present" or "show" (meeting or conversation), "case"
## (the case at a nomination, or in conversation), and the conversation shortcuts "convince" and
## "argue", which run the same assessment (GameConversation._talk_command; Codex on #1032).
const PRESENT_VERBS := ["present", "show", "case", "convince", "argue"]


static func verb_of(cmd: String) -> String:
	return cmd.strip_edges().get_slice(" ", 0).to_lower()


## Ballot shorthands GameMeeting._nomination_command accepts; they are ballots only while a
## nomination is open (state "nomination"), since "yes"/"no" answer other prompts too (Codex on #1032).
const BALLOT_SHORTHANDS := ["yes", "no", "y", "n"]


## "present" (any of PRESENT_VERBS), "nominate", "vote" or "" for a command. Pass the game's state
## from before the command ran, so a ballot shorthand counts as a vote only during a nomination.
static func event_of(cmd: String, state: String = "") -> String:
	var v: String = verb_of(cmd)
	if state == "nomination" and v in BALLOT_SHORTHANDS:
		return "vote"
	if v in PRESENT_VERBS:
		return "present"
	if v == "nominate":
		return "nominate"
	if v == "vote" or v == "clemency":
		return "vote"
	return ""


## A command that may put a case to listeners: a presentation by any route, or a nomination
## (GameMeeting._nominate runs GamePresentation.hear_town when the nominee has a filed case).
## The one classifier every agency probe uses, so the routes stay in step (Codex on #1032).
static func puts_case(cmd: String) -> bool:
	var ev: String = event_of(cmd)
	return ev == "present" or ev == "nominate"


func _rows(g, seq: int, cmd: String, event: String) -> void:
	for n in g.w.living_good():
		var row: Dictionary = out.key(g, seq, cmd, event)
		row["listener"] = n.id
		row["people"] = judge_rows(g, n.id)
		out.write("agency_judge", row)


## {person: decomposition} for listener `listener_id`'s stored judgement, or {} if it has none yet.
## Shared helper for the other agency probes (judge before/after a presentation).
static func judge_rows(g, listener_id: String) -> Dictionary:
	var key: String = listener_id + ":good"
	var cx: Dictionary = g._workshop_evaluations.get(key, {}).get("proposal", {}).get("connections", {})
	if cx.is_empty() or not cx.has("posterior"):
		return {}
	var view: Dictionary = g._workshop_plans.get(key, {}).get("prepared", {}).get("view", {})
	var by_id: Dictionary = {}
	for c in view.get("cards", []):
		by_id[str(c.get("id", ""))] = c
	var people: Array = g.w.npcs.map(func(m): return str(m.id))
	var named_by_item: Array = []
	for it in cx.get("items", []):
		var names: Dictionary = {}
		for cid in it.get("cards", []):
			_names_in(by_id.get(str(cid), {}), people, names)
		named_by_item.append(names)
	var proved: Dictionary = cx.get("core", {}).get("proved", {})
	var out: Dictionary = {}
	for p in cx.posterior:
		var prior: float = float(cx.get("prior", {}).get(p, -1.0))
		var base: float = float(cx.get("baseline", {}).get(p, -1.0))
		var named := 0.0
		var unnamed := 0.0
		var items: Array = cx.get("items", [])
		for i in range(items.size()):
			var lean: float = float(items[i].get("lean", {}).get(p, 0.0))
			if lean == 0.0:
				continue
			if named_by_item[i].has(p):
				named += lean
			else:
				unnamed += lean
		var settled: bool = base <= Connections.FIXED or base >= 1.0 - Connections.FIXED
		out[p] = {
			"prior": snappedf(prior, 0.0001), "baseline": snappedf(base, 0.0001),
			"l3_baseline": snappedf(Connections.logit(base) - Connections.logit(prior), 0.0001) if prior > 0.0 and base > 0.0 else 0.0,
			"l2_named": snappedf(named, 0.0001), "l2_unnamed": snappedf(unnamed, 0.0001),
			"core": snappedf(float(cx.get("core", {}).get("lean", {}).get(p, 0.0)), 0.0001),
			"cases": snappedf(float(cx.get("cases", {}).get("lean", {}).get(p, 0.0)), 0.0001),
			"withheld": snappedf(float(cx.get("withheld", {}).get("lean", {}).get(p, 0.0)), 0.0001),
			"spared": snappedf(float(cx.get("spared", {}).get("lean", {}).get(p, 0.0)), 0.0001),
			"l1_shift": snappedf(float(cx.get("shift", 0.0)), 0.0001),
			"posterior": snappedf(float(cx.posterior[p]), 0.0001),
			"proved": proved.has(p), "settled": settled}
	return out


## The people a card names: anyone whose id appears in its subjects, source, relay source or data
## (a pair, a group, a list). Deep scan of the card's values, matching whole ids only.
static func _names_in(v, people: Array, into: Dictionary) -> void:
	if v is Dictionary:
		for k in v:
			if str(k) in ["id", "fact_id", "text", "when", "learned", "observed_at", "block", "loc", "role", "kind"]:
				continue
			_names_in(v[k], people, into)
	elif v is Array:
		for x in v:
			_names_in(x, people, into)
	elif v is String and v in people:
		into[v] = true
