## What a Warden's claimed save is worth (Michael, Dec 22; it was a flat 70%): as far as nothing else
## explains the quiet night, for the person guarded; and one credit for the Warden, at most
## Tuning.Roles.WARDEN_SAVE_CREDIT times as likely to be real, however many saves they tell of.
##   godot --headless --path . --script res://tools/test_warden_save_worth.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Solver = preload("res://workshop/solver.gd")
const Connections = preload("res://workshop/connections.gd")
const History = preload("res://workshop/live_history.gd")
const ScriptDef = preload("res://sim/script_def.gd")

const IDS = ["me", "w", "t", "x", "p", "q", "r", "s", "u", "v"]
const GIFTS = {"x": "seer", "p": "dowser", "q": "surveyor", "r": "archivist", "s": "gravedigger", "u": "sexton", "v": "psychologist"}

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	_rivals()
	_judged()
	_in_a_game()
	print("Warden save worth: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _card(id: String, src: String, kind: String, role: String, data: Dictionary = {}, night: int = 1, block: String = "") -> Dictionary:
	return {"id": id, "fact_id": id, "kind": kind, "source": src, "subject": src, "subjects": [src], "role": role, "night": night, "block": block,
		"data": data, "observed_at": {"day": night, "phase": "night" if kind == "report" else "evening"}}

## A town of ten on day 3, w claiming the Warden: built by hand, so each explanation for the quiet
## night can be added alone. Each is one the game makes (a claim, a ward's announcement, a save told).
func _view(cards: Array, over: Dictionary = {}) -> Dictionary:
	var people: Array = []
	for i in range(IDS.size()):
		people.append({"id": IDS[i], "name": IDS[i], "home": ["hill", "docks", "market", "square"][i % 4], "alive": true})
	var view: Dictionary = {"people": people, "cards": cards.duplicate(true), "evil_count": 3, "day": 3, "alignment_epoch": "Original alignment",
		"live_activity": true, "own_home": {"self": "me", "nights": {}}, "script_town": ScriptDef.DEFAULT_TOWN.duplicate(),
		"script_minions": ScriptDef.default_minions().duplicate(), "script_demons": ["demon"], "veteran_share": 0.4,
		"timeline": History.from_events([]), "world_options": {"roles": true, "identities": true, "modifiers": []}}
	view.merge(over, true)
	LiveActivity.mark_guards(view, view.cards, LiveActivity.claimed_gifts(view))
	return view

func _save(night: int = 1, target: String = "t") -> Dictionary:
	return _card("save%d" % night, "w", "report", "warden", {"target": target, "saved": true}, night, ["hill", "docks", "market", "square"][IDS.find(target) % 4])

func _rivals() -> void:
	var alone: Dictionary = _view([_card("wc", "w", "claim", "warden"), _save()], {"veteran_share": 0.0})
	_check(is_equal_approx(alone.cards[1].save_share, 1.0), "with no Veteran possible and an ordinary Demon, nothing else explains the quiet")
	var early: Dictionary = _view([_card("wc", "w", "claim", "warden"), _save()])
	var claims: Array = GIFTS.keys().map(func(k): return _card("c" + k, k, "claim", GIFTS[k]))
	var late: Dictionary = _view([_card("wc", "w", "claim", "warden"), _save()] + claims)
	var vet: Dictionary = _view([_card("wc", "w", "claim", "warden"), _save(), _card("cx", "x", "claim", "veteran")])
	_check(vet.cards[1].save_share < early.cards[1].save_share and early.cards[1].save_share < late.cards[1].save_share and late.cards[1].save_share < 1.0,
		"an unclaimed Veteran takes some of it, less as others claim, and a claimed one takes the most (%.2f, %.2f, %.2f)" % [vet.cards[1].save_share, early.cards[1].save_share, late.cards[1].save_share])
	_check(is_equal_approx(vet.cards[1].guard_share, 0.5), "a living Veteran claimant explains the quiet as well as the guard")
	var hexer: Dictionary = _view([_card("wc", "w", "claim", "warden"), _save()], {"script_demons": ["daykiller"]})
	_check(hexer.cards[1].save_share < early.cards[1].save_share, "a Hexer's hex can find nobody, so a quiet night says less of the guard")
	var ward: Dictionary = _view([_card("wc", "w", "claim", "warden"), _save()], {"timeline": _warded("u")})
	_check(ward.cards[1].save_share == 0.0 and ward.cards[1].guard_share == 0.0, "the player's ward stopped the Demon at another door: the save counts for nothing")
	# With the Breathstealer the visit is read from who was silenced next day (LiveActivity.guard_nights).
	var breath: Dictionary = _view([_card("wc", "w", "claim", "warden"), _save()], {"script_demons": ["breathstealer"],
		"timeline": History.from_events([{"kind": "silenced", "subjects": ["u"], "at": {"day": 2, "phase": "evening"}, "by": ""}])})
	_check(breath.cards[1].save_share == 0.0, "a soul silenced the next day: the Breathstealer had gone to them, so the guard saved no one")

func _warded(who: String) -> Dictionary:
	return History.from_events([{"kind": "demon_attack", "subjects": [who], "at": {"day": 1, "phase": "night"}, "by": ""}])

## How likely the listener holds each of `who` good, everything told in `view` cited.
func _good(view: Dictionary, who: Array, trust: float = 1.0) -> Dictionary:
	var rel: Dictionary = {}
	for c in view.cards:
		rel[c.id] = trust
	var out: Dictionary = {}
	for id in who:
		var case_data: Dictionary = Solver.empty_case()
		case_data.cards = view.cards.map(func(c): return c.id)
		case_data.conclusion = {"type": "evil", "target": id, "at": view.alignment_epoch}
		out[id] = 1.0 - float(CaseEval.evaluate(view, case_data, {"id": "me", "suspicion": {}, "knowledge": {"self": "me", "good": ["me"], "own_reports": []}, "reading_reliability": rel}).posterior)
	return out

func _odds(p: float) -> float:
	return p / (1.0 - p)

func _judged() -> void:
	var claim: Dictionary = _card("wc", "w", "claim", "warden")
	var before: Dictionary = _good(_view([claim]), ["w", "t"])
	var one: Dictionary = _good(_view([claim, _save()]), ["w", "t"])
	var lift: float = _odds(one.w) / _odds(before.w)
	_check(one.t > before.t + 0.05, "a save speaks for the person guarded (%.2f -> %.2f)" % [before.t, one.t])
	_check(lift > 1.1 and lift <= Tuning.Roles.WARDEN_SAVE_CREDIT + 0.01, "and lifts its Warden by no more than the credit (x%.2f)" % lift)
	var two: Dictionary = _good(_view([claim, _save(), _save(2, "p")]), ["w"])
	_check(two.w <= one.w + 0.01, "a second save adds nothing more for the Warden (%.3f, %.3f)" % [one.w, two.w])
	_nights_apart(claim)
	var vet_claim: Dictionary = _card("cx", "x", "claim", "veteran")
	var vb: Dictionary = _good(_view([claim, vet_claim]), ["w", "t"])
	var va: Dictionary = _good(_view([claim, vet_claim, _save()]), ["w", "t"])
	_check(va.t > vb.t and _odds(va.t) / _odds(vb.t) < _odds(one.t) / _odds(before.t) and _odds(va.w) / _odds(vb.w) < lift, "beside a living Veteran claimant it says less of both")
	var nb: Dictionary = _good(_view([claim], {"timeline": _warded("u")}), ["w", "t"])
	var na: Dictionary = _good(_view([claim, _save()], {"timeline": _warded("u")}), ["w", "t"])
	_check(absf(na.w - nb.w) < 0.01 and absf(na.t - nb.t) < 0.01, "with the Demon known to be elsewhere it says nothing of either (%.3f -> %.3f, %.3f -> %.3f)" % [nb.w, na.w, nb.t, na.t])
	var wary: Dictionary = _good(_view([claim, _save()]), ["w", "t"], 0.5)
	_check(wary.t < one.t and wary.w < one.w and wary.w >= before.w - 0.01, "a listener who doubts the telling takes less from it, and doesn't hold it against the Warden")

## Where the Demon's kind is unknown, a listener weighs each night by itself (Connections.items), so
## the credit must still come once (Codex on #1270). Both saves name the listener, whom it knows to be
## good, so all they can move is what it thinks of the Warden.
func _nights_apart(claim: Dictionary) -> void:
	var chance := func(saves: Array) -> float:
		var view: Dictionary = _view([claim] + saves, {"script_demons": ["demon", "daykiller"]})
		var case_data: Dictionary = Solver.empty_case()
		case_data.conclusion = {"type": "evil", "target": "w", "at": view.alignment_epoch}
		var rel: Dictionary = {}
		for c in view.cards:
			rel[c.id] = 1.0
		var r: Dictionary = Connections.refresh(view, case_data, {"id": "me", "trust": 0.5, "insight": 0.5, "suspicion": {}, "npc_trust": {},
			"knowledge": {"self": "me", "good": ["me"], "own_reports": []}, "reading_reliability": rel}, view.cards.map(func(c): return c.id), {})
		_nights = r.items.filter(func(i): return str(i.key).begins_with("night:")).size()
		return 1.0 - float(r.posterior.w)
	var none: float = chance.call([])
	var one: float = chance.call([_save(1, "me")])
	var two: float = chance.call([_save(1, "me"), _save(2, "me")])
	_check(_nights == 2 and one > none and two <= one + 0.005, "nights weighed apart (%d): a second save still adds nothing for the Warden (%.3f, %.3f, %.3f)" % [_nights, none, one, two])

var _nights: int = 0

## Through the game: a real Warden tells the good soul it guarded of a quiet night. The night is set
## on a fresh deal rather than played, as playing to one takes over a minute: a guard, nobody dead,
## and the game's own record of both (World._quiet_night, World._warden_credit).
func _in_a_game() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		for n in g.w.living_good():
			if n.role == "warden":
				return {"warden": n.id}
		return {}, 10)
	_check(not f.is_empty(), "a deal with a good Warden")
	if f.is_empty():
		return
	var w = f.g.w
	var wd = w.by_id[f.warden]
	var t = w.living_good().filter(func(m): return m != wd)[0]
	w.day = 1
	wd.warden_log["1"] = t.id
	w._quiet_night()
	w._warden_credit(wd, t.id)
	w.day = 2
	Mind.tell_save(w, wd, t, 1, 1.0)
	Mind.refresh_beliefs(w, t, " (test)")
	var view: Dictionary = f.g._workshop_plans.get(t.id + ":good", {}).get("prepared", {}).get("view", {})
	var told: Array = view.get("cards", []).filter(func(c): return c.kind == "report" and c.get("role", "") == "warden" and c.source == wd.id and c.get("data", {}).get("saved", false))
	_check(told.size() == 1 and float(view.get("veteran_share", 0.0)) > 0.0 and float(told[0].get("save_share", 1.0)) < 1.0 and float(told[0].save_share) > 0.5,
		"seed %d: the save reaches the judge, less the chance of an unclaimed Veteran (%s)" % [int(f.seed), str(told.map(func(c): return c.get("save_share")))])
