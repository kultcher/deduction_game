## A finished case as plain data, for the case archive (Michael, Dec 23). A seed plays differently on a
## newer build, so an old case can't be dealt again: everything its entry and its grim reveal show is
## saved when it ends. Reads the finished game and changes nothing.
extends RefCounted

const C = preload("res://sim/content.gd")
const BuildInfo = preload("res://sim/build_info.gd")
const CaseNotesStore = preload("res://ui/case_notes_store.gd")
const RevealPlan = preload("res://ui/reveal/reveal_plan.gd")
const Report = preload("res://ui/reveal/influence_report.gd")
const GameScreens = preload("res://game/game_screens.gd")
const Score = preload("res://game/score.gd")

## Goes up when a field changes meaning or goes away. Adding one doesn't need it.
const SCHEMA := 1


## {"facts": what the archive lists and counts, "reveal": what the grim reveal shows}.
## `verdict` is the daily windows' last locked guesses (DailyGuess.verdict); `kind` is the script's:
## "default", "starter", "custom" or "dynamic".
static func build(g, verdict: Dictionary, kind: String) -> Dictionary:
	var plan: Dictionary = RevealPlan.build(g, verdict)
	var report: Dictionary = report_of(g)
	var score: Dictionary = score_of(g)
	var listed: Dictionary = facts(g, plan, report, kind)
	listed["score"] = {"total": score.total, "version": score.version}
	return {"facts": plain(listed),
		"reveal": plain({"schema": SCHEMA, "score": score, "plan": plan, "cast": cast_order(g), "report": report, "pages": pages(g), "why": why_of(g)})}


## ---- What the reveal shows (ui/reveal/reveal_overlay.gd takes these from here, live or saved) ----

static func cast_order(g) -> Array:
	return g.w.npcs.map(func(n): return n.id)

## The final screen's text tabs, in order.
static func pages(g) -> Array:
	return [GameScreens._grimoire(g), GameScreens._lies(g), GameScreens._exchanges(g)]

## The score sheet, from the last guess locked in the daily window.
static func score_of(g) -> Dictionary:
	var daily = load("res://ui/daily_guess.gd")
	return Score.build(g, daily.locked(g), daily.demon_changes_left(g), daily.locked_day(g))

## Why the player lost, {} until the reveal has worked it out. The case is saved again then.
static func why_of(g) -> Dictionary:
	return g.why_lost if g.why_lost != null else {}

## The influence panel's report. Votes still being compared when it's saved count as unknown: nobody
## is weighing them once the game is gone, so the entry never says it's waiting. It's saved again when
## they're done.
static func report_of(g) -> Dictionary:
	var report: Dictionary = Report.build(g)
	report["unfinished"] = report["waiting"]
	report["waiting"] = false
	return report


## ---- What the archive lists and counts ----

static func facts(g, plan: Dictionary, report: Dictionary, kind: String) -> Dictionary:
	var w = g.w
	var evil: Array = w.npcs.filter(func(n): return n.is_evil())
	var steps: Dictionary = {}
	for s in plan.steps:
		steps[s.npc] = s
	return {"schema": SCHEMA, "build": {"version": BuildInfo.version(), "commit": BuildInfo.commit()},
		"case_key": CaseNotesStore.case_key(w), "seed": w.seed_value, "population": w.npcs.size(),
		"storyteller": w.storyteller_setting, "good_lies": w.good_lies, "script_kind": kind,
		"script": w.case_script.to_dict() if w.case_script != null else {},
		"won": w.winner == "good", "day": w.day, "ending": w.end_reason,
		"good_alive": w.living_good().size(), "good_total": w.npcs.size() - evil.size(),
		"evil_alive": evil.filter(func(n): return n.alive).size(), "evil_total": evil.size(),
		"people": w.npcs.map(func(n): return _person(w, n, steps[n.id])),
		"demon": w.demon_id, "first_demon": _first_demon(w), "minions": w.minion_ids.duplicate(),
		"bluffs": w.bluffs.map(func(r): return {"role": r, "used_by": _users(w, evil, r)}),
		"nominations": _nominations(g), "votes": _votes(g), "demon_lookouts": _demon_lookouts(w),
		"spoiled": g.prediction_spoiled, "identified": _identified(g), "influence": _influence(report), "notes": g.case_notes}


static func _person(w, n, step: Dictionary) -> Dictionary:
	return {"id": n.id, "name": n.name, "role": n.role, "role_text": step.role_text, "evil": n.is_evil(),
		"alive": n.alive, "burden": n.secret_mod, "claimed": n.claimed_role if _told(n) else "",
		"death_cause": n.death_cause if not n.alive else "", "death_day": n.death_day if not n.alive else -1, "lies": _lies(w, n.id),
		"guess": step.get("guess", ""), "guess_correct": step.get("guess_correct", false)}


## Every lie they told, as CaseMetrics.lies_told counts them for the whole town (the "Best Liar": Michael, Dec 23).
static func _lies(w, id: String) -> int:
	return w.dlog.entries.filter(func(e): return e["actor"] == id and e["type"] == "think" and e["data"].get("topic", "") == "lie").size()


## They've told someone a role: the town, or you (as RevealPlan.key_moments counts it).
static func _told(n) -> bool:
	return n.claim_public or n.max_tier >= 3

static func _first_demon(w) -> String:
	return w.first_demon_id if w.first_demon_id != "" else w.demon_id

## Which of evil claimed the bluffed role, to the town or to you.
static func _users(w, evil: Array, role: String) -> Array:
	var said: Array = w.public_claims.filter(func(pc): return str(pc.get("role", "")) == role).map(func(pc): return str(pc.get("who", "")))
	return evil.filter(func(n): return (_told(n) and n.claimed_role == role) or n.id in said).map(func(n): return n.id)



static func _ballots(g) -> Array:
	return g.influence.events.filter(func(e): return e.kind == "ballot").map(func(e): return e.data)

static func _nominations(g) -> Dictionary:
	var out := {"good": 0, "evil": 0}
	for e in g.influence.events:
		if e.kind == "nomination" and e.data.by == "player" and g.w.by_id.has(e.data.nominee):
			out["evil" if g.w.by_id[e.data.nominee].is_evil() else "good"] += 1
	return out

static func _votes(g) -> Dictionary:
	var out := {"hang_good": 0, "hang_evil": 0, "spare_good": 0, "spare_evil": 0}
	for b in _ballots(g):
		out[("hang_" if b.player_yes else "spare_") + ("evil" if b.evil else "good")] += 1
	return out


## Nights the player's lookout saw whoever was the Demon that night. A Scion takes over only once the
## first Demon is dead, so the first one counts up to the night they died.
static func _demon_lookouts(w) -> int:
	var first = w.by_id.get(_first_demon(w))
	var out: int = 0
	for e in w.dlog.entries:
		if e["type"] != "player_vigil":
			continue
		var demon: String = w.demon_id
		if first != null and (first.alive or int(e["day"]) < first.death_day):
			demon = first.id
		if demon in e["data"].get("seen", []):
			out += 1
	return out

static func _identified(g) -> Dictionary:
	return {"demon": bool(g.case_summary.get("demon_identified", false)), "minions": bool(g.case_summary.get("minion_identified", false)),
		"counted": bool(g.case_summary.get("prediction_eligible", false))}

static func _influence(report: Dictionary) -> Dictionary:
	return {"minds": report.people, "shifts": report.moves, "toward_truth": report.closer, "votes": report.votes,
		"votes_unknown": report.unknown, "unfinished": report.unfinished}


## ---- Plain data ----

## Only what JSON holds, as it will read back: whole numbers as ints, keys and names as Strings.
static func plain(v):
	match typeof(v):
		TYPE_DICTIONARY:
			var d := {}
			for k in v:
				d[str(k)] = plain(v[k])
			return d
		TYPE_ARRAY, TYPE_PACKED_STRING_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY:
			var a := []
			for x in v:
				a.append(plain(x))
			return a
		TYPE_FLOAT:
			return int(v) if is_finite(v) and v == floorf(v) and absf(v) < 9.0e15 else v
		TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_STRING:
			return v
		TYPE_STRING_NAME:
			return String(v)
	push_error("The case archive can't save a %s" % type_string(typeof(v)))
	return null
