## A lie about me that I know is false (docs/design/lied_about_me.md, part 1; Michael, Nov 30).
## SourceDoubt.innocent_share_of_claim, each row of the design's table, and the judge's side:
## SharedLedger.lied_about_me builds knowledge.evil from what the listener heard firsthand.
## The judge already weighs the lie once, through the movement model (the liar's sighting
## against the listener's own home night, its honest share included); Michael, Dec 5: that
## single count is the intended strength. Its size depends on the deal (the sighting contest's
## outsider balance): about 99.7% sure on one, 90.6% on another. Counted once, never twice.
##   godot --headless --path . --script res://tools/test_lied_about_me.gd
extends SceneTree

const SourceDoubt = preload("res://workshop/source_doubt.gd")
const History = preload("res://workshop/live_history.gd")
const ActivityBase = preload("res://workshop/live_activity_base.gd")
const ReadingChallenges = preload("res://workshop/reading_challenges.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Social = preload("res://sim/social.gd")
const Mind = preload("res://sim/mind.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_table()
	_judge()
	print("Lied about me: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _view(confessor: float = 0.0, minions: Array = ["poisoner"], modifiers: Array = []) -> Dictionary:
	var people: Array = []
	for id in ["me", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": "market"})
	return {"people": people, "cards": [], "evil_count": 2, "live_activity": true, "timeline": History.from_events([]),
		"confessor_share": confessor, "script_minions": minions, "script_demons": ["demon"],
		"world_options": {"roles": true, "identities": true, "modifiers": modifiers},
		"own_home": {"self": "me", "block": "market", "nights": {"1": Tuning.Workshop.OWN_ERR, "2": Tuning.Workshop.OWN_ERR}, "out_nights": {"3": ["market", "square"]}}}


func _sighting(night: int, extra: Dictionary = {}) -> Dictionary:
	var c: Dictionary = {"id": "s%d" % night, "kind": "sighting", "source": "b", "subject": "me", "subjects": ["me"], "night": night, "block": "square",
		"observed_at": {"day": night, "phase": "night"}}
	c.merge(extra, true)
	return c


func _table() -> void:
	var v: Dictionary = _view()
	# A sighting of me out on a night I know I was home.
	check(is_zero_approx(SourceDoubt.innocent_share_of_claim(v, _sighting(1), "me")), "a sighting of me on a night I was home, with no Confessor: no honest explanation (0)")
	var vc: Dictionary = _view(0.5)
	var s_c: float = SourceDoubt.innocent_share_of_claim(vc, _sighting(1), "me")
	check(s_c > 0.0 and is_equal_approx(s_c, ActivityBase.summon_share(vc, 1)), "with a Confessor on the script, the night's summons share (%.4f)" % s_c)
	check(is_zero_approx(SourceDoubt.innocent_share_of_claim(v, _sighting(1, {"source": "c", "role": "lamplighter"}), "me")), "a Lamplighter's or Warden's sighting fires the same way")
	check(SourceDoubt.innocent_share_of_claim(v, _sighting(3), "me") < 0.0, "a night I was out: not provable (-1)")
	check(SourceDoubt.innocent_share_of_claim(v, _sighting(4), "me") < 0.0, "a night I don't know: not provable (-1)")
	# A Night Watch list naming me: the summons, or the list broken that night.
	var nw: Dictionary = {"id": "nw", "kind": "report", "role": "nightwatch", "source": "b", "night": 1, "data": {"block": "square", "seen": ["me"]},
		"observed_at": {"day": 1, "phase": "night"}}
	var s_nw: float = SourceDoubt.innocent_share_of_claim(v, nw, "me")
	var poison: float = ReadingChallenges.poison_chance(v, {"id": "me", "knowledge": {"self": "me"}}, 1, "b")
	check(s_nw > 0.0 and is_equal_approx(s_nw, poison), "a Night Watch list naming me, with a Poisoner on the script: the list's broken share (%.4f)" % s_nw)
	var v_clean: Dictionary = _view(0.0, ["scion"])
	check(is_zero_approx(SourceDoubt.innocent_share_of_claim(v_clean, nw, "me")), "with nothing to break it: no honest explanation")
	var nw_other: Dictionary = nw.duplicate(true)
	nw_other.data.seen = ["c"]
	check(SourceDoubt.innocent_share_of_claim(v, nw_other, "me") < 0.0, "a list that doesn't name me: -1")
	# Never.
	var ll: Dictionary = {"id": "ll", "kind": "report", "role": "lamplighter", "source": "b", "night": 1, "data": {"count": 3}}
	check(SourceDoubt.innocent_share_of_claim(v, ll, "me") < 0.0, "a Lamplighter count names no one: never")
	var mon: Dictionary = {"id": "mon", "kind": "report", "role": "monitor", "source": "b", "night": 1, "data": {"block": "market", "walked": true, "role": "seer"}}
	check(SourceDoubt.innocent_share_of_claim(v, mon, "me") < 0.0, "a Monitor's 'a Seer walked' names a role: never")
	var conf: Dictionary = {"id": "conf", "kind": "report", "role": "confessor", "source": "b", "night": 1, "data": {"target": "me", "good": true, "loc": "tavern"}}
	check(SourceDoubt.innocent_share_of_claim(v, conf, "me") < 0.0, "a Confessor placing me at the meeting place: never")
	var seer: Dictionary = {"id": "seer", "kind": "report", "role": "seer", "source": "b", "night": 1, "data": {"pair": ["me", "c"], "yes": true}}
	check(SourceDoubt.innocent_share_of_claim(v, seer, "me") < 0.0, "a reading calling me evil: never, for now")
	# Claims that can't be pinned on their teller.
	check(SourceDoubt.innocent_share_of_claim(v, _sighting(1, {"relay_source": "d"}), "me") < 0.0, "a relayed claim (a Medium may forge): -1")
	check(SourceDoubt.innocent_share_of_claim(v, _sighting(1, {"quoted": true}), "me") < 0.0, "a quoted claim: -1")
	check(SourceDoubt.innocent_share_of_claim(v, _sighting(1, {"source": ""}), "me") < 0.0, "an anonymous one: -1")
	check(SourceDoubt.innocent_share_of_claim(v, _sighting(1, {"subjects": ["c"], "subject": "c"}), "me") < 0.0, "a sighting of someone else: -1")


## The judge, in a real game: a good listener home on the first night hears a neighbour say it
## saw the listener out that night.
func _judge() -> void:
	# A passive game at the first meeting with a good listener home on the first night, a
	# teller good to it so far, and a third living soul to pass the lie on (found by search,
	# not a named seed).
	var found: Dictionary = Seeds.search(1, func(g):
		var w = g.w
		for n in w.living_good():
			if not str(n.history.get("0:3", "")).begins_with("home"):
				continue
			var others: Array = w.npcs.filter(func(m): return m != n and m.alive)
			others.sort_custom(func(a, b): return a.id < b.id)
			if others.size() >= 2 and Mind.susp(n, others[0].id) < 0.3:
				return {"listener": n.id, "liar": others[0].id, "relayer": others[1].id}
		return {})
	check(not found.is_empty(), "found a listener home on the first night, with a teller it doesn't yet suspect")
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	var listener = w.by_id[found.listener]
	var liar = w.by_id[found.liar]
	var relayer = w.by_id[found.relayer]
	var evil_chance := func() -> float:
		Mind.flush_beliefs(w)
		var plan: Dictionary = g._workshop_plans.get(listener.id + ":good", {})
		if plan.is_empty():
			return -1.0
		Caches.clear_all()
		var bare: Dictionary = plan.prepared.case.duplicate(true)
		bare.cards = []
		var r: Dictionary = CaseEval.evaluate(plan.prepared.view, bare, plan.prepared.listener)
		return float(r.get("people", {}).get(liar.id, {}).get("posterior", -1.0))
	var before: float = evil_chance.call()
	var susp_before: float = Mind.susp(listener, liar.id)
	# Passed on by someone else: hearsay, not something the listener can pin on the witness.
	Social._deliver(w, relayer, listener, {"kind": "sighting", "about": listener.id, "block": "square", "day": 0, "key": "sighting:%s:0" % listener.id, "from": liar.id, "relay": true})
	var heard: float = evil_chance.call()
	var plan0: Dictionary = g._workshop_plans.get(listener.id + ":good", {})
	check(not plan0.is_empty() and plan0.prepared.listener.knowledge.get("evil", []).is_empty(), "hearsay of the lie doesn't fire (%s)" % [plan0.get("prepared", {}).get("listener", {}).get("knowledge", {}).get("evil", [])])
	# Told by the liar itself.
	Social._deliver(w, liar, listener, {"kind": "sighting", "about": listener.id, "block": "square", "day": 0, "key": "sighting:%s:0b" % listener.id, "from": liar.id})
	var after: float = evil_chance.call()
	var plan: Dictionary = g._workshop_plans.get(listener.id + ":good", {})
	var lies: Array = plan.get("prepared", {}).get("listener", {}).get("knowledge", {}).get("evil", [])
	check(lies.size() == 1 and str(lies[0].person) == liar.id and is_zero_approx(float(lies[0].innocent_share)) and int(lies[0].night) == 0,
		"told firsthand, it's knowledge.evil: the liar, no honest share, the first night (%s)" % [lies])
	var odds := func(p: float) -> float: return p / maxf(1.0 - p, 1e-12)
	var ratio: float = odds.call(after) / maxf(odds.call(heard), 1e-12)
	# The judge's single count (Michael, Dec 5): the movement model's sighting contest, whose
	# strength depends on how often an honest sighting of the listener would happen from an
	# outsider's view (x976, 99.7%, on one deal; x38, 90.6%, on another). Strong, and never
	# counted twice: at most about 1 / OWN_ERR.
	check(after > 0.85 and ratio >= 10.0, "the lie makes the listener far surer the liar is evil (%.4f, from %.4f before; odds x%.0f)" % [after, before, ratio])
	check(ratio < 4.0 / Tuning.Workshop.OWN_ERR, "counted once: the odds move by at most about 1 / OWN_ERR (x%.0f)" % ratio)
	var susp_after: float = Mind.susp(listener, liar.id)
	check(susp_after - susp_before > 0.3, "the listener's suspicion of the liar takes a large jump (%.3f -> %.3f)" % [susp_before, susp_after])
	print("lied about me (seed %d): %s on %s, evil chance %.4f -> %.4f -> %.4f, suspicion %.3f -> %.3f" % [found.seed, liar.id, listener.id, before, heard, after, susp_before, susp_after])
