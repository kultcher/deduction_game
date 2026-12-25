## Three allowances the movement model made for things the game doesn't do (Michael, Dec 21;
## docs/design/nothing_explains_it.md):
##   1. A Night Watch list or Monitor report has no flat 8% error: its doubt is its watcher's poison
##      and Delusional chance (SourceDoubt.unmixed_error where nothing mixes it whole).
##   2. A good person out who says "I was home", or refuses to say, keeps the 0.2 only for a claimed
##      walker or no claim; with a gift that stays home it's STAY_HOME_ALIBI_OUT, except for the
##      Unrequited, a lie since excused, and a Sexton on the night it tolled.
##   3. The Confessor's summons fades as the living claim other gifts, and keeps the script's full
##      chance while anyone alive has claimed or reported as the Confessor.
## Pure model checks on hand-built views: the kernel's arithmetic, not a game's outcome.
##   godot --headless --path . --script res://tools/test_doubt_allowances.gd
extends SceneTree

const Activity = preload("res://workshop/live_activity.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Tuning = preload("res://sim/tuning.gd")
const W = Tuning.Workshop

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


func _init() -> void:
	_home_words()
	_watch_error()
	_summons()
	print("Doubt allowances: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _view(cards: Array, extra: Dictionary = {}) -> Dictionary:
	var people: Array = []
	var homes: Dictionary = {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	for id in homes:
		people.append({"id": id, "name": id, "home": homes[id], "alive": true, "work": "smithy"})
	var v: Dictionary = {"people": people, "cards": cards, "evil_count": 2, "day": 4, "alignment_epoch": "Original alignment", "live_activity": true,
		"script_town": ["gravedigger", "warden", "sexton", "nightwatch", "monitor"], "script_minions": ["maniac"], "script_demons": ["demon"],
		"world_options": {"roles": true, "identities": true, "modifiers": []}, "timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}
	v.merge(extra, true)
	return v


func _card(id: String, kind: String, who: String, more: Dictionary = {}) -> Dictionary:
	var c: Dictionary = {"id": id, "fact_id": id, "kind": kind, "source": who, "subject": who, "subjects": [who], "night": 2, "role": "", "data": {},
		"observed_at": {"day": 2, "phase": "night"}}
	c.merge(more, true)
	return c


# --- 2. "I was home" ---

func _home_words() -> void:
	var seen: Dictionary = _card("seen", "sighting", "player", {"subject": "a", "subjects": ["a"], "block": "market", "hearing_weight": 1.0})
	var home: Dictionary = _card("home", "alibi", "a", {"block": "hill"})
	var refusal: Dictionary = _card("no", "refusal", "a", {"answer_weight": W.REFUSAL_ANSWER_WEIGHT, "data": {"topic": "night"}})
	# The share of a good a's chance of being seen out that its word leaves, in the given worlds.
	var share := func(word: Dictionary, claims: Array, unrequited: bool = false) -> float:
		var with_word: Array = [seen, word] + claims
		var v: Dictionary = _view(with_word, {"world_options": {"roles": true, "identities": true, "modifiers": ["unrequited"]}})
		var a: Dictionary = v.people[0]
		if unrequited:
			return Activity.unrequited_likelihood(v, with_word, a) / Activity.unrequited_likelihood(v, [seen] + claims, a)
		return Activity._likelihood(v, with_word, a, "good") / Activity._likelihood(v, [seen] + claims, a, "good")
	var digger: Dictionary = _card("cl", "claim", "a", {"role": "gravedigger"})
	var warden: Dictionary = _card("cl", "claim", "a", {"role": "warden"})
	var stays: float = share.call(home, [digger])
	check(is_equal_approx(stays, W.STAY_HOME_ALIBI_OUT), "a claimed Gravedigger seen out who says home: %.3f" % stays)
	check(is_equal_approx(share.call(home, [warden]), W.GOOD_OWN_ALIBI_OUT), "a claimed Warden keeps the walker's rate")
	check(is_equal_approx(share.call(home, []), W.GOOD_OWN_ALIBI_OUT), "so does someone with no claim")
	check(is_equal_approx(share.call(home, [digger], true), W.GOOD_OWN_ALIBI_OUT), "a claimed Gravedigger keeps it in the worlds where it holds the Unrequited")
	var loves: Dictionary = _card("sc", "secret_claim", "a", {"data": {"secret_kind": "unrequited"}, "applies": {"from": 0, "through": 9}})
	check(is_equal_approx(share.call(home, [digger, loves]), W.GOOD_OWN_ALIBI_OUT), "and so does a claimed Gravedigger who has claimed the Unrequited")
	var excused: Dictionary = home.duplicate(true)
	excused["out_rate"] = W.EXCUSED_OWN_ALIBI_OUT
	check(is_equal_approx(share.call(excused, [digger]), W.EXCUSED_OWN_ALIBI_OUT), "a lie since excused keeps the excused rate")
	for night in [2, 1]:
		var toll: Dictionary = _card("toll", "report", "a", {"role": "sexton", "night": night, "data": {"night": night}})
		# On a toll night a good Sexton walks every block, so read the rate itself.
		var want: float = W.GOOD_OWN_ALIBI_OUT if night == 2 else W.STAY_HOME_ALIBI_OUT
		check(is_equal_approx(Activity._own_home_out_rate(home, [toll, home]), want), "a Sexton who tolled on night %d and says home about night 2: %.2f" % [night, want])
	check(Activity.is_night_refusal(refusal) == false or is_equal_approx(share.call(refusal, [digger]), pow(W.STAY_HOME_ALIBI_OUT, W.REFUSAL_ANSWER_WEIGHT)),
		"a refusal follows the same rule")
	check(is_equal_approx(Activity._own_home_out_rate(refusal, [refusal, digger]), W.STAY_HOME_ALIBI_OUT) and is_equal_approx(Activity._own_home_out_rate(refusal, [refusal, warden]), W.GOOD_OWN_ALIBI_OUT),
		"a refusal reads its speaker's claim as a \"home\" does")


# --- 1. The watcher's error ---

func _watch_error() -> void:
	var listener: Dictionary = {"id": "g", "knowledge": {"self": "g"}}
	var lists: Array = []
	for nd in range(4):
		lists.append(_card("nw%d" % nd, "report", "b", {"role": "nightwatch", "night": nd, "data": {"block": "market", "seen": ["a"]}, "observed_at": {"day": nd, "phase": "night"}}))
	var mon: Dictionary = _card("mon", "report", "c", {"role": "monitor", "data": {"block": "market", "walked": false}})
	var own: Dictionary = _card("own", "report", "g", {"role": "nightwatch", "data": {"block": "market", "seen": ["a"]}})
	var all_cards: Array = lists + [mon, own]
	var clean: Dictionary = _view(all_cards)
	for c in all_cards:
		check(SourceDoubt.unmixed_error(clean, listener, c) == 0.0, "no Poisoner or Delusional on the script: %s carries no doubt of its own" % c.id)
	var poisoned: Dictionary = _view(all_cards, {"script_minions": ["poisoner"]})
	check(SourceDoubt.unmixed_error(poisoned, listener, mon) > 0.05, "with a Poisoner, a Monitor's report carries its poison chance (%.3f)" % SourceDoubt.unmixed_error(poisoned, listener, mon))
	check(SourceDoubt.unmixed_error(poisoned, listener, own) > 0.05, "so does the listener's own list (%.3f)" % SourceDoubt.unmixed_error(poisoned, listener, own))
	var told: Array = CaseEval._list_broken(poisoned, all_cards, listener)
	for c in told:
		check(c.has("broken_chance") != c.has("report_error"), "%s is doubted once, %s" % [c.id, "mixed whole" if c.has("broken_chance") else "name by name"])
	check(told.filter(func(c): return c.has("broken_chance")).size() == SourceDoubt.LIST_MIX_MAX, "the latest lists are the ones mixed whole")


# --- 3. The summons ---

func _summons() -> void:
	var others: Array = ["b", "c", "d", "e", "f", "g"]
	var share := func(claims: Array, deaths: Dictionary = {}, night: int = 2) -> float:
		var v: Dictionary = _view(claims, {"confessor_share": 0.5, "timeline": {"events": [], "deaths": deaths, "death_ticks": {}, "executions": {}}})
		Activity.mark_confessor_open(v, Activity.claimed_gifts(v))
		var seen: Dictionary = _card("seen", "sighting", "player", {"subject": "a", "subjects": ["a"], "block": "market", "hearing_weight": 1.0, "night": night})
		var home: Dictionary = _card("home", "alibi", "a", {"block": "hill", "night": night})
		# The kernel's good a, seen out and saying home, follows the same share: more with it, never less.
		_last = Activity._likelihood(v, [seen, home], v.people[0], "good")
		return Activity.summon_share(v, night)
	var bare: Dictionary = _view([], {"confessor_share": 0.5})
	var full: float = Activity.summon_share(bare, 2)
	check(is_equal_approx(share.call([]), full), "nobody has claimed: the script's full chance (%.3f)" % full)
	var open_like: float = _last
	var half: Array = others.slice(0, 3).map(func(p): return _card("c" + p, "claim", p, {"role": "gravedigger"}))
	var three: float = share.call(half)
	check(three > 0.0 and three < full, "three of seven claim other gifts: less (%.3f)" % three)
	check(_last < open_like, "and the kernel explains a good person's \"home\" less by it")
	var all_claim: Array = (["a"] + others).map(func(p): return _card("c" + p, "claim", p, {"role": "gravedigger"}))
	check(share.call(all_claim) == 0.0, "everyone living has claimed another gift: none")
	var none_like: float = _last
	var v0: Dictionary = _view([])
	var plain: Array = [_card("seen", "sighting", "player", {"subject": "a", "subjects": ["a"], "block": "market", "hearing_weight": 1.0}), _card("home", "alibi", "a", {"block": "hill"})]
	check(is_equal_approx(none_like, Activity._likelihood(v0, plain, v0.people[0], "good")), "and the kernel reads it as a script without a Confessor")
	var told: Array = all_claim.slice(0, 6) + [_card("cg", "report", "g", {"role": "confessor", "data": {"forgot": true}})]
	check(is_equal_approx(share.call(told), full), "one of them has reported as the Confessor, even in private: the full chance")
	check(is_equal_approx(share.call(told, {"g": 3}, 2), 0.5 / 5.0), "still so for a night before that Confessor died")
	check(share.call(told, {"g": 2}, 3) == 0.0, "and none for a night after, with everyone else accounted for")
	check(share.call(all_claim.slice(0, 6), {"g": 3}, 2) > 0.0 and share.call(all_claim.slice(0, 6), {"g": 3}, 3) == 0.0,
		"someone who died unclaimed may have been the Confessor on the nights they lived, not after")

	_summons_routes()


## Whether a route is possible is cached; the answer must not outlive the summons that opened it
## (Codex on #1238). a, home on the hill, was seen on two far blocks the same night: without
## a summons on the way, only the Lamplighter walks both.
func _summons_routes() -> void:
	var far: Array = []
	for blk in ["market", "docks"]:
		far.append(_card("s_" + blk, "sighting", "player", {"subject": "a", "subjects": ["a"], "block": blk, "hearing_weight": 1.0}))
	var claims: Array = ["a", "b", "c", "d", "e", "f", "g"].map(func(p): return _card("c" + p, "claim", p, {"role": "gravedigger"}))
	var answers: Array = []
	for order in [[false, true], [true, false]]:
		Activity.route_cache.clear()
		var got: Dictionary = {}
		for closed in order:
			var v: Dictionary = _view(far, {"confessor_share": 0.5})
			# The same cards either way: only the background differs.
			Activity.mark_confessor_open(v, Activity.claimed_gifts(_view(claims)) if closed else {})
			got[closed] = str(Activity.routes(v, far))
		answers.append(got)
	check(answers[0] == answers[1], "the route check answers the same whichever view was judged first")
	var open_v: Dictionary = _view(far, {"confessor_share": 0.5})
	Activity.mark_confessor_open(open_v, {})
	var shut_v: Dictionary = _view(far, {"confessor_share": 0.5})
	Activity.mark_confessor_open(shut_v, Activity.claimed_gifts(_view(claims)))
	check(Activity.summon_reach(open_v) != Activity.summon_reach(shut_v) and Activity.summon_reach(shut_v).is_empty(), "the summons' reach tells the two views apart")
	check(answers[0][true] != answers[0][false], "(fixture) and the two answers differ")


var _last: float = 0.0
