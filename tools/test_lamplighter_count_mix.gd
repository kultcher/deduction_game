## A Lamplighter's count, mixed as sound or broken as a whole (Michael, Nov 19, the Lamplighter
## fix (b), step 1; Lantern's conditions): in a world where the Lamplighter is good the count is
## sound (the routes gate and the people it forces out) with chance 1 - b, or broken (it says
## nothing) with chance b, from its poison and Delusional priors; in a world where it is evil
## it says nothing at all. A count that no route mask of the certain evidence fits (the
## listener's own nights and sightings, the teller's own sightings, physical traces) makes the
## sound branch impossible, so
## it tells against the Lamplighter. Night Watch lists are unchanged.
##   godot --headless --path . --script res://tools/test_lamplighter_count_mix.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var f: Dictionary = _deal()
	check(not f.is_empty(), "(fixture) a deal with a good Lamplighter and others")
	if f.is_empty():
		_done()
		return
	_count_with_alibis(f)
	_impossible_count(_deal())
	_testimony_clash(_deal())
	_listener_keyed(_deal())
	_own_sighting(_deal())
	# With a Changeling on the script, as in 73956: any glimpse may be a stolen face, but a count
	# of nobody is still ruled out by the teller's own glimpse of anyone (someone wore the face).
	_own_sighting(_deal(true), " (a Changeling on the script)")
	_third_count(_deal())
	_spare_shapes(_deal())
	_done()


## Three counts, so one is past the mixing cap (Michael, Dec 21). In worlds where the teller is evil,
## the oldest, with everyone else's home alibi, must point at nobody: the odds between two suspects in
## those worlds are the same with it and without it. A good teller's worlds still read it.
## The counts and alibis are written in, not taken from play: the judge reads only the cards, and which
## nights a holder counts, and who then says "home", is the game's to choose. The holder is the deal's.
func _third_count(f: Dictionary) -> void:
	if f.is_empty():
		check(false, "(fixture) a deal for the third count")
		return
	var g = f.g
	var lamp = f.lamp
	var s = f.subject
	g.w.day = 4
	for d in [1, 2, 3]:
		GameBoard.add_card(g, {"kind": "info", "source": lamp.id, "role": "lamplighter", "day": d, "phase": C.NIGHT, "data": {"count": 1}, "text": "L: night %d, 1 other out (third)" % d})
	for n in g.w.npcs:
		if n.alive and n != s and n != lamp:
			GameBoard.add_card(g, {"kind": "alibi", "subject": [n.id], "source": n.id, "day": 1, "phase": C.NIGHT, "home": true, "block": n.home_block, "text": "%s: home (third)" % n.name})
	var view: Dictionary = Live.view(g)
	var CE = load("res://workshop/case_eval.gd")
	var listener: Dictionary = {"id": f.witness.id}
	var all: Array = view.cards.filter(func(c): return str(c.get("text", "")).ends_with("(third)"))
	var cards: Array = CE._list_broken(view, all, listener)
	var rest: Array = cards.filter(func(c): return c.get("count_rest", false))
	check(rest.size() == 1 and int(rest[0].get("night", -1)) == 1, "of three counts, the oldest is past the cap (%s)" % str(rest.map(func(c): return c.get("night"))))
	if rest.size() != 1:
		return
	var others: Array = cards.filter(func(c): return str(c.id) != str(rest[0].id))
	var ids: Array = view.people.map(func(p): return str(p.id))
	var with_f: Dictionary = LiveActivity.factors(view, cards, {})[0]
	var spare: Dictionary = with_f.get("list_mix", {})
	check(int(spare.get("watcher", -1)) == ids.find(lamp.id) and float(spare.get("broken", -1.0)) == 0.0 and bool(spare.get("count", false)),
		"it is weighed as saying nothing where its teller is evil, and in full where good")
	if spare.is_empty():
		return
	check(int(spare.omen) == 0 and not spare.alt.has("list_mix") and spare.next.has("list_mix"),
		"where its teller is evil, none of the teller's counts is weighed again (no tables for the two mixed)")
	# Who it singles out, by the branch: in the evil teller's, no more than without the count.
	var prof := func(fac: Dictionary) -> Array: return fac.profiles.map(func(p): return [p.good, p.demon])
	var y: int = ids.find(s.id)
	var evil: Array = prof.call(spare.alt)
	var good: Array = prof.call(spare.next)
	var none: Array = prof.call(LiveActivity.factors(view, others, {})[0])
	check(is_equal_approx(evil[y][0], none[y][0]) and is_equal_approx(evil[y][1], none[y][1]) and not is_equal_approx(good[y][0], none[y][0]),
		"the one soul left without an alibi: evil teller %s, no count %s, good teller %s" % [evil[y], none[y], good[y]])


## Which counts end up spare, on the same deal's people (cards written in, for the same reason as above).
func _spare_shapes(f: Dictionary) -> void:
	if f.is_empty():
		check(false, "(fixture) a deal for the spare counts")
		return
	var view: Dictionary = Live.view(f.g)
	var CE = load("res://workshop/case_eval.gd")
	var ids: Array = view.people.map(func(p): return str(p.id))
	var lamp: String = f.lamp.id
	var others: Array = ids.filter(func(x): return x != lamp and x != f.witness.id)
	var card := func(id: String, src: String, role: String, night: int, data: Dictionary, told: int = -1) -> Dictionary:
		return {"id": id, "fact_id": id, "kind": "report", "source": src, "subject": "", "subjects": [], "role": role, "night": night, "block": "", "data": data,
			"observed_at": {"day": night, "phase": "night"}, "reported_at": {"day": told if told >= 0 else night + 1, "phase": "evening"}}
	# Each spare group's cards, for cards the case judge has shared out.
	var groups := func(v: Dictionary, cs: Array) -> Array:
		return LiveActivity._spare_counts(v, cs, LiveActivity._mixed_lists(v, cs)).map(func(e): return [str(e.source), e.together])
	# A first count beside two Night Watch lists, which are mixed first.
	var lists: Array = [card.call("l1", others[0], "nightwatch", 1, {"block": "hill", "seen": []}), card.call("l2", others[0], "nightwatch", 2, {"block": "hill", "seen": []})]
	for l in lists:
		l["broken_chance"] = 0.1
	var first: Dictionary = card.call("c1", lamp, "lamplighter", 1, {"count": 1})
	first["count_rest"] = true
	check(groups.call(view, lists + [first]) == [[lamp, ["c1"]]], "a first count beside two mixed lists is spare")
	# A list with no broken chance under a fallen omen takes a slot the case judge didn't count: the count
	# it pushes out is spare, not believed (review of #1255).
	var omened: Dictionary = card.call("l3", others[0], "nightwatch", 2, {"block": "hill", "seen": []})
	omened["omen_claimants"] = [others[1]]
	var c1: Dictionary = card.call("c1", lamp, "lamplighter", 1, {"count": 1})
	var c3: Dictionary = card.call("c3", lamp, "lamplighter", 3, {"count": 1})
	for c in [c1, c3]:
		c["count_mix"] = true
		c["broken_chance"] = 0.05
	check(groups.call(view, [omened, c1, c3]) == [[lamp, ["c1"]]], "a count pushed out of the mix by a list under a fallen omen is spare (%s)" % str(groups.call(view, [omened, c1, c3])))
	# Two tellers: a group each.
	var theirs: Dictionary = card.call("d1", others[1], "lamplighter", 1, {"count": 2})
	theirs["count_rest"] = true
	var two: Array = groups.call(view, [first, theirs])
	check(two.size() == 2 and [lamp, ["c1"]] in two and [others[1], ["d1"]] in two, "two tellers' spare counts are weighed apart (%s)" % str(two))
	# A teller the Revenant's curse may have turned on day 3: what they told before it is another group.
	var cursed: Dictionary = view.duplicate()
	cursed["chronology"] = {"curse": {"from": 3 * 4 + 2, "until": 1000}}
	var before: Dictionary = card.call("b1", lamp, "lamplighter", 1, {"count": 1}, 2)
	var during: Dictionary = card.call("b2", lamp, "lamplighter", 2, {"count": 1}, 3)
	for c in [before, during]:
		c["count_rest"] = true
	check(groups.call(cursed, [before, during]).size() == 2, "counts told before and after a curse are weighed apart (%s)" % str(groups.call(cursed, [before, during])))
	# Scored by the kernel: with the teller evil, the spare count tells two suspects apart no better than
	# if they'd only said they walked their round; with the teller good, it does. (Not against leaving the
	# card out: the others' "home" is only weighed on a night with other evidence, and the round is that.)
	var home: Array = []
	for x in ids:
		if x != lamp and x != others[2]:
			var a: Dictionary = card.call("h:" + x, x, "", 1, {})
			a.merge({"kind": "alibi", "subject": x, "subjects": [x], "block": str(view.people[ids.find(x)].home)}, true)
			home.append(a)
	var three: Array = [card.call("t1", lamp, "lamplighter", 1, {"count": 1}), card.call("t2", lamp, "lamplighter", 2, {"count": 1}), card.call("t3", lamp, "lamplighter", 3, {"count": 1})]
	var shared: Array = CE._list_broken(view, home + three, {"id": f.witness.id})
	var fac: Dictionary = LiveActivity.factors(view, shared, {})[0]
	var round_only: Dictionary = shared.filter(func(c): return str(c.id) == "t1")[0].duplicate(true)
	round_only.erase("count_rest")
	round_only.merge({"duty_only": true, "data": {}}, true)
	var fac0: Dictionary = LiveActivity.factors(view, shared.map(func(c): return round_only if str(c.id) == "t1" else c), {})[0]
	var world := func(demon: String, minion: String) -> Dictionary: return {"evil": (1 << ids.find(demon)) | (1 << ids.find(minion)), "demon": ids.find(demon)}
	# others[2] is the one soul with no alibi for night 1.
	var tells := func(f2: Dictionary, minion: String) -> float:
		return LiveActivity.score(world.call(others[2], minion), f2) / LiveActivity.score(world.call(others[3], minion), f2)
	var evil_with: float = tells.call(fac, lamp)
	var evil_without: float = tells.call(fac0, lamp)
	check(evil_with > 0.0 and absf(evil_with / evil_without - 1.0) < 1e-9, "scored where the teller is evil, the spare count adds nothing (x%.6f, the round alone x%.6f)" % [evil_with, evil_without])
	var good_with: float = tells.call(fac, others[4])
	var good_without: float = tells.call(fac0, others[4])
	check(absf(good_with / good_without - 1.0) > 0.01, "scored where the teller is good, it still counts (x%.4f, the round alone x%.4f)" % [good_with, good_without])


## The count plus everyone else's home alibi, about the one left without one: mixed, the case is
## weaker than with the count taken as certain (the old behaviour, the mix switched off),
## because in worlds where the Lamplighter is evil or broken the count forces no one out.
func _count_with_alibis(f: Dictionary) -> void:
	var g = f.g
	var lamp = f.lamp
	var s = f.subject
	var nums: Array = [GameBoard.add_card(g, {"kind": "info", "source": lamp.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 1}, "text": "L: 1 other out"})]
	for n in g.w.npcs:
		if n.alive and n != s and n != lamp:
			nums.append(GameBoard.add_card(g, {"kind": "alibi", "subject": [n.id], "source": n.id, "day": 1, "phase": C.NIGHT, "home": true, "block": n.home_block, "text": "%s: home" % n.name}))
	var value: Dictionary = _case(g, s.id, "evil", nums)
	var mixed: Dictionary = Live.shape_reading(g, value)
	SourceDoubt.list_mix_enabled = false
	var certain: Dictionary = Live.shape_reading(g, value)
	SourceDoubt.list_mix_enabled = true
	check(mixed.get("ready", false) and certain.get("ready", false) and float(mixed.lr) < float(certain.lr) and float(mixed.lr) > 1.0,
		"mixed, the count still supports the case but less than taken as certain (x%.2f against x%.2f)" % [float(mixed.get("lr", 0.0)), float(certain.get("lr", 0.0))])


## A count of nobody out, against a witness's sighting of someone out that night, heard by a
## third party (Lantern on #346): either the witness or the Lamplighter could be lying, so the
## count isn't impossible to them and mustn't convict the Lamplighter. Only the listener's own
## sightings and nights, and physical traces, can rule a count out (certain_for_count below).
func _impossible_count(f: Dictionary) -> void:
	var g = f.g
	var lamp = f.lamp
	var out_one = f.subject
	var seen: int = GameBoard.add_card(g, {"kind": "sighting", "subject": [out_one.id], "block": "market" if out_one.home_block != "market" else "docks", "source": f.witness.id, "day": 1, "phase": C.NIGHT, "text": "W saw X out"})
	var count0: int = GameBoard.add_card(g, {"kind": "info", "source": lamp.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 0}, "text": "L: nobody out"})
	var with_count: Dictionary = Live.shape_reading(g, _case(g, lamp.id, "evil", [seen, count0]))
	var witness: Dictionary = Live.shape_reading(g, _case(g, f.witness.id, "evil", [seen, count0]))
	check(with_count.get("ready", false) and float(with_count.lr) < 1.5,
		"a third party hearing a sighting against the count doesn't convict the Lamplighter (x%.2f; the witness x%.2f)" % [float(with_count.get("lr", 0.0)), float(witness.get("lr", 0.0))])
	# Which cards can rule a count out.
	var cnt := {"id": "c1", "kind": "report", "source": lamp.id}
	check(LiveActivity.certain_for_count(cnt, "c1", "me"), "the count itself is in its own check")
	check(LiveActivity.certain_for_count({"id": "s1", "kind": "sighting", "source": "me"}, "c1", "me"), "the listener's own sighting can rule a count out")
	check(not LiveActivity.certain_for_count({"id": "s2", "kind": "sighting", "source": f.witness.id}, "c1", "me"), "another's sighting can't (it could be the lie)")
	check(not LiveActivity.certain_for_count({"id": "s3", "kind": "sighting", "source": f.witness.id}, "c1", ""), "nor can any sighting for a listener with no nights of its own")
	check(not LiveActivity.certain_for_count({"id": "a1", "kind": "alibi", "source": f.witness.id}, "c1", "me"), "nor anyone's alibi")
	check(LiveActivity.certain_for_count({"id": "h1", "kind": "alibi", "known_self": true, "self_doubt": Tuning.Workshop.OWN_ERR}, "c1", "me"), "the listener's own night can")
	check(not LiveActivity.certain_for_count({"id": "h2", "kind": "alibi", "known_self": true, "self_doubt": Tuning.Workshop.SLEEPWALK_SELF_DOUBT}, "c1", "me"),
		"but not a night it may have sleepwalked (a Sleepwalker script)")
	check(LiveActivity.certain_for_count({"id": "t1", "kind": "trace"}, "c1", "me") and not LiveActivity.certain_for_count({"id": "t2", "kind": "trace", "quoted": true}, "c1", "me"),
		"a trace seen for itself can, a report of one can't")
	# The count's own teller's sighting (playtest 73956): in the sound branch the teller is good,
	# so its own sighting that night is honest too. Not a quoted or relayed one, nor with faces.
	check(LiveActivity.certain_for_count({"id": "s4", "kind": "sighting", "source": lamp.id}, "c1", "me", false, lamp.id)
		and not LiveActivity.certain_for_count({"id": "s5", "kind": "sighting", "source": lamp.id, "quoted": true}, "c1", "me", false, lamp.id)
		and not LiveActivity.certain_for_count({"id": "s6", "kind": "sighting", "source": lamp.id}, "c1", "me", true, lamp.id)
		and not LiveActivity.certain_for_count({"id": "s7", "kind": "sighting", "source": lamp.id, "testimony_only": true, "anonymous": true}, "c1", "me", false, lamp.id)
		and not LiveActivity.own_glimpse_of_other({"id": "s8", "kind": "sighting", "source": lamp.id, "subjects": ["x"], "night": 1, "testimony_only": true, "anonymous": true}, "1", "me", lamp.id),
		"the count's own teller's sighting can rule it out (not quoted, not one it only passed on unnamed, nor with a Changeling's stolen faces)")


## A true count of 1 (the Demon was out) against everyone else's "home", the Demon's a lie
## (Lantern on #346): only testimony clashes, so the count isn't impossible. It must not
## convict the honest Lamplighter, as it did when anyone's alibi could rule it out.
func _testimony_clash(f: Dictionary) -> void:
	var g = f.g
	var lamp = f.lamp
	var count1: int = GameBoard.add_card(g, {"kind": "info", "source": lamp.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 1}, "text": "L: 1 other out"})
	var alibis: Array = []
	for n in g.w.npcs:
		if n.alive and n != lamp:
			alibis.append(GameBoard.add_card(g, {"kind": "alibi", "subject": [n.id], "source": n.id, "day": 1, "phase": C.NIGHT, "home": true, "block": n.home_block, "text": "%s: home" % n.name}))
	var r: Dictionary = Live.shape_reading(g, _case(g, lamp.id, "evil", [count1] + alibis))
	var d: Dictionary = Live.shape_reading(g, _case(g, f.subject.id, "evil", [count1] + alibis))
	check(r.get("ready", false) and float(r.lr) < 1.5,
		"a true count against a lying alibi doesn't convict the Lamplighter (x%.2f; the Demon x%.2f)" % [float(r.get("lr", 0.0)), float(d.get("lr", 0.0))])


## The same cards for two listeners with no home nights of their own (Codex on #346): the
## witness's own sighting rules the count out for the witness only, so the cached movement
## factor must not be shared between them.
func _listener_keyed(f: Dictionary) -> void:
	var g = f.g
	var lamp = f.lamp
	var out_one = f.subject
	var seen: int = GameBoard.add_card(g, {"kind": "sighting", "subject": [out_one.id], "block": "market" if out_one.home_block != "market" else "docks", "source": f.witness.id, "day": 1, "phase": C.NIGHT, "text": "W saw X out (keyed)"})
	var count0: int = GameBoard.add_card(g, {"kind": "info", "source": lamp.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 0}, "text": "L: nobody out (keyed)"})
	var view: Dictionary = Live.view(g)
	var cards: Array = view.cards.filter(func(c): return str(c.get("text", "")).ends_with("(keyed)")).map(func(c): return c.duplicate(true))
	for c in cards:
		if c.get("kind", "") == "report":
			c["count_mix"] = true
			c["broken_chance"] = 0.05
	var zero_for: Callable = func(me: String) -> bool:
		var v: Dictionary = view.duplicate(false)
		v["own_home"] = {"self": me, "block": "", "nights": {}}
		var fs: Array = LiveActivity.factors(v, cards, {})
		return not fs.is_empty() and bool(fs[0].get("list_mix", {}).get("sound_zero", false))
	var witness_zero: bool = zero_for.call(f.witness.id)
	var other_zero: bool = zero_for.call(lamp.id)
	var witness_again: bool = zero_for.call(f.witness.id)
	check(cards.size() == 2 and witness_zero and not other_zero and witness_again,
		"the witness's own sighting rules the count out for the witness only, cached or not (witness %s, other %s, witness again %s)" % [witness_zero, other_zero, witness_again])


## A count of nobody out beside the same teller's sighting of someone out that night (playtest
## 73956, Coroner's note 2 on #1189: Bartholomew, the Demon bluffing Lamplighter, counted 0 others
## and then said he saw Merrin out on his duty). The two can't both be honest, so the count's
## sound branch is impossible and the pair tells against its teller, as it didn't before. In play
## the pair comes from an evil bluffer; it's handed to the fixture's Lamplighter here because the
## judge reads only the cards, and a good holder's counts are true.
func _own_sighting(f: Dictionary, tag: String = "") -> void:
	if f.is_empty():
		check(false, "(fixture) a deal for the own-sighting check%s" % tag)
		return
	var g = f.g
	var lamp = f.lamp
	var out_one = f.subject
	var block: String = "market" if out_one.home_block != "market" else "docks"
	var seen: int = GameBoard.add_card(g, {"kind": "sighting", "subject": [out_one.id], "block": block, "source": lamp.id, "day": 1, "phase": C.NIGHT, "text": "L saw X out (own)"})
	var count0: int = GameBoard.add_card(g, {"kind": "info", "source": lamp.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 0}, "text": "L: nobody out (own)"})
	var count1: int = GameBoard.add_card(g, {"kind": "info", "source": lamp.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 1}, "text": "L: 1 other out (own)"})
	# Measured against the same sighting with a count that fits it: the sighting alone reads high
	# (it puts the teller out at night, and a count is what explains a Lamplighter's walk).
	var clash: Dictionary = Live.shape_reading(g, _case(g, lamp.id, "evil", [seen, count0]))
	var fits: Dictionary = Live.shape_reading(g, _case(g, lamp.id, "evil", [seen, count1]))
	check(clash.get("ready", false) and fits.get("ready", false) and float(clash.lr) > 3.0 * float(fits.lr),
		"a count of nobody beside the teller's own sighting of someone out tells against the teller%s (x%.2f; with a count that fits, x%.2f)" % [tag, float(clash.get("lr", 0.0)), float(fits.get("lr", 0.0))])
	check(fits.get("ready", false) and float(fits.lr) < 1.5,
		"a count that fits the teller's own sighting doesn't%s (x%.2f)" % [tag, float(fits.get("lr", 0.0))])


func _case(g, target: String, type: String, nums: Array) -> Dictionary:
	var view: Dictionary = Live.view(g)
	var model = CanvasModel.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var texts: Array = nums.map(func(n): return str(g.board[n - 1].text))
	var p: String = model.add_premise(target, type, Vector2(0, 0))
	for id in model.nodes:
		var nd = model.nodes[id]
		if nd.kind == "evidence" and str(Solver.card_by_id(view, nd.card).get("text", "")) in texts:
			model.connect_cards(id, p)
	return model.compile(p)


## A 10-NPC deal with a living good Lamplighter, a subject (the Demon) and a good witness.
## `changeling`: keep the Changeling on the script, and find a deal that dealt it.
func _deal(changeling: bool = false) -> Dictionary:
	for sd in range(1, 120):
		var g = Game.new()
		g.log_dir = "user://test_logs"
		# Off the Changeling: the witness's own sighting could otherwise be its stolen face, so
		# it would never rule the count out, which isn't what this suite is about.
		var sc = load("res://sim/script_def.gd").default_script()
		if changeling:
			if not "changeling" in sc.minions:
				sc.minions.append("changeling")
			sc.forced = sc.forced + ["changeling"]
		else:
			sc.minions.erase("changeling")
			sc.forced = sc.forced.filter(func(r): return r != "changeling")
		g.new_case(sd, 10, sc)
		var lamp = null
		for n in g.w.living_good():
			if n.role == "lamplighter":
				lamp = n
		if lamp == null:
			continue
		var witness = g.w.living_good().filter(func(n): return n != lamp)[0]
		g.w.day = 3
		return {"g": g, "lamp": lamp, "subject": g.w.by_id[g.w.demon_id], "witness": witness}
	return {}


func _done() -> void:
	print("Lamplighter count mix: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
