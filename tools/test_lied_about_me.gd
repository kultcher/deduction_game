## A lie about me that I know is false (docs/design/lied_about_me.md, part 1; Michael, Nov 30).
## SourceDoubt.innocent_share_of_claim, each row of the design's table, and the judge's side:
## SharedLedger.lied_about_me builds knowledge.evil from what the listener heard firsthand.
## The judge weighs the lie once, through the movement model (the liar's sighting against the
## listener's own home night, its honest share included); Michael, Dec 5: that single count is
## the intended strength. The lie is heard at full weight, not by the trust it was taken in
## with (Michael, Dec 6): before, its strength ranged from x5 to x2000 between deals with that
## trust; now a proven lie leaves the liar about 99.8% to 100% likely evil on every deal measured.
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
const SharedLedger = preload("res://workshop/shared_ledger.gd")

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
	# A sighting of me by the Confessor who says it called me that night is that summons (playtest 84166).
	var v_called: Dictionary = _view(0.5)
	v_called.cards = [conf]
	check(SourceDoubt.innocent_share_of_claim(v_called, _sighting(1), "me") < 0.0, "a sighting of me from the Confessor who called me that night: never")
	check(SourceDoubt.innocent_share_of_claim(v_called, _sighting(2), "me") >= 0.0, "from the same Confessor, of another night: still weighed")
	check(SourceDoubt.innocent_share_of_claim(v_called, _sighting(1, {"source": "c"}), "me") >= 0.0, "from anyone else that night: still weighed")
	var seer: Dictionary = {"id": "seer", "kind": "report", "role": "seer", "source": "b", "night": 1, "data": {"pair": ["me", "c"], "yes": true}}
	check(SourceDoubt.innocent_share_of_claim(v, seer, "me") < 0.0, "a reading calling me evil: never, for now")
	# Claims that can't be pinned on their teller.
	check(SourceDoubt.innocent_share_of_claim(v, _sighting(1, {"relay_source": "d"}), "me") < 0.0, "a relayed claim (a Medium may forge): -1")
	check(SourceDoubt.innocent_share_of_claim(v, _sighting(1, {"quoted": true}), "me") < 0.0, "a quoted claim: -1")
	check(SourceDoubt.innocent_share_of_claim(v, _sighting(1, {"source": ""}), "me") < 0.0, "an anonymous one: -1")
	check(SourceDoubt.innocent_share_of_claim(v, _sighting(1, {"subjects": ["c"], "subject": "c"}), "me") < 0.0, "a sighting of someone else: -1")


## The judge's single count with no honest way out: a Changeling's stolen face is one (the
## judge prices it from the script), so this deals from the Default script without the
## Changeling, as test_nightwatch_whole_list does.
static func _no_changeling_script():
	var sc = load("res://sim/script_def.gd").default_script()
	sc.minions.erase("changeling")
	sc.forced = sc.forced.filter(func(r): return r != "changeling")
	return sc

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
		return {}, 7, Seeds.SEEDS_FROM, Seeds.SEEDS_COUNT, _no_changeling_script)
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
	# Heard at full weight (Michael, Dec 6), whatever the trust it was taken in with: the
	# teller certainly said it, and whether they're honest is what the contest weighs.
	var lie_cards: Array = plan.get("prepared", {}).get("view", {}).get("cards", []).filter(func(c): return c.get("known_lie", false))
	check(not lie_cards.is_empty() and lie_cards.all(func(c): return str(c.source) == liar.id and is_equal_approx(float(c.get("hearing_weight", 0.0)), 1.0)),
		"the lie's sighting is marked known_lie and heard at full weight (%s)" % [lie_cards.map(func(c): return [c.source, c.get("hearing_weight")])])
	# The judge's single count: near-certain on every deal (99.8% to 100% across twelve).
	check(after > 0.99 and ratio >= 100.0, "the lie makes the listener near-certain the liar is evil (%.4f, from %.4f before; odds x%.0f)" % [after, before, ratio])
	# A later doubt about the teller (caught lying, argued a liar) doesn't fade the lie itself.
	var adjusted: Dictionary = SharedLedger._doubt_adjusted(plan, {}, {liar.id + ":*": 0.9}, {liar.id + ":*": 0.9})
	var adj_lie: Array = adjusted.view.cards.filter(func(c): return c.get("known_lie", false))
	check(not adj_lie.is_empty() and adj_lie.all(func(c): return is_equal_approx(float(c.hearing_weight), 1.0)), "a doubt about the teller leaves the lie at full weight (%s)" % [adj_lie.map(func(c): return c.hearing_weight)])
	var susp_after: float = Mind.susp(listener, liar.id)
	check(susp_after - susp_before > 0.3, "the listener's suspicion of the liar takes a large jump (%.3f -> %.3f)" % [susp_before, susp_after])
	print("lied about me (seed %d): %s on %s, evil chance %.4f -> %.4f -> %.4f, suspicion %.3f -> %.3f" % [found.seed, liar.id, listener.id, before, heard, after, susp_before, susp_after])
