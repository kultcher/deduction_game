## While the bell holds, a Sexton confides in one person it trusts, the day after ringing, if a hanging a Scion or Revenant could spoil still
## looks likely (docs/roles/sexton.md, row 2; Michael, Dec 31). Evil's fake does the same by the same test.
##   godot --headless --path . --script res://tools/test_sexton_confides.gd
## The night is set (the toll is made, not waited for), and the town's talk is given with World.public_event. Trust and suspicion are set.
extends SceneTree
const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const Gifts = preload("res://sim/gifts.gd")
const Mind = preload("res://sim/mind.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Social = preload("res://sim/social.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_friend()
	_evil_friend()
	_player()
	_fake()
	_broken()
	_worn_off()
	_neighbours()
	print("Sexton confides: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## The morning after a toll on night 2. `n` is the Sexton (or evil bluffing it), `friend` and `other` good people it trusts, `t` the one the town talks of.
func _deal(evil: bool) -> Dictionary:
	var s: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var real: Array = w.living_good().filter(func(m): return m.role == "sexton" and m.secret_mod == "")
		if evil != real.is_empty():
			return {}
		var n = w.evil_team().filter(func(m): return m != w.demon()).front() if evil else real[0]
		var rest: Array = w.living_good().filter(func(m): return m != n)
		return {} if n == null or rest.size() < 4 else {"n": n, "friend": rest[0], "other": rest[1], "t": rest[2] if evil else w.demon()}, 10)
	check(not s.is_empty(), "a deal with %s (setup only)" % ("evil to bluff an absent Sexton" if evil else "a real Sexton"))
	var w = s.g.w
	s["w"] = w
	w.case_script.minions = ["poisoner", "scion"]
	w.day = 2
	w.phase = C.NIGHT
	var def = C.role_def("sexton")
	w.decision_draw_override = func(_d, _p, _n, topic, _t, _e, draw, _s): return 0.0 if topic == "sexton_toll" else draw
	if evil:
		w.evil_plan["bluffs"][s.n.id] = "sexton"
		var made: Dictionary = def.generate_bluff_reading(w, s.n, w.evil_plan, "", null, [])
		check(made.has("entry"), "its fake toll is settled, by the game's own draw (setup only)")
		Evil.add_late_story(w, s.n, "sexton", made, 2)
	else:
		check(def.try_toll(w, s.n, Mind), "it rings (setup only)")
	w.decision_draw_override = Callable()
	w.day = 3
	w.phase = C.MORNING
	for m in [s.friend, s.other]:
		s.n.npc_trust[m.id] = Tuning.Social.SEED_TRUST_MIN + 0.1
	_talk(s, true)
	return s

## The town talks against `t`, and the Sexton suspects them, or nobody is likely to hang.
func _talk(s: Dictionary, likely: bool) -> void:
	s.n.suspicion[s.t.id] = 0.6 if likely else 0.0
	if s.n.is_evil():
		load("res://sim/mind_shadow.gd").shadow_eval(s.w, s.n, func(sh): sh.suspicion[s.t.id] = 0.6 if likely else 0.0)
	if likely:
		for by in s.w.living_good().filter(func(m): return m != s.t and m != s.n).slice(0, 3):
			s.w.public_event("accusation", [s.t.id], by.id)

func _heard(l, n) -> bool:
	return l.hearsay.any(func(h): return str(h.get("kind", "")) == "reading" and str(h.get("from", "")) == n.id and str(h.entry.get("role", "")) == "sexton")

func _told(n) -> String:
	return str(n.dialogue_memory.get("toll_confided", {}).get("to", ""))

func _friend() -> void:
	var s: Dictionary = _deal(false)
	var def = C.role_def("sexton")
	_talk(s, false)
	def.maybe_confide(s.w, s.n, s.friend)
	check(_told(s.n) == "", "with nobody it expects to hang, it tells nobody")
	s.n.suspicion[s.t.id] = 0.6
	s.w.case_script.minions = ["poisoner", "maniac"]
	def.maybe_confide(s.w, s.n, s.friend)
	check(_told(s.n) == "", "nor with no Scion or Revenant possible")
	s.w.case_script.minions = ["poisoner", "scion"]
	s.n.npc_trust[s.friend.id] = Tuning.Social.SEED_TRUST_MIN - 0.1
	def.maybe_confide(s.w, s.n, s.friend)
	check(_told(s.n) == "", "nor somebody it doesn't trust enough")
	s.n.npc_trust[s.friend.id] = Tuning.Social.SEED_TRUST_MIN + 0.1
	s.w.day = 4
	def.maybe_confide(s.w, s.n, s.friend)
	check(_told(s.n) == "", "nor once the bell has worn off")
	s.w.day = 3
	Social.converse(s.w, s.n, s.friend, "morning")
	check(_told(s.n) == s.friend.id and _heard(s.friend, s.n), "talking with a friend while the bell holds, it confides")
	check(int(s.w.evil_plan.get("bell_believed", -1)) < 0, "and evil doesn't know")
	var e: Dictionary = s.friend.hearsay.filter(func(h): return str(h.get("from", "")) == s.n.id and str(h.get("kind", "")) == "reading")[0].entry
	check(not Gifts.may_pass_on(s.w, e), "the friend keeps it quiet while the bell holds")
	s.w.day = 4
	check(Gifts.may_pass_on(s.w, e), "and may speak of it afterwards")
	s.w.day = 3
	def.maybe_confide(s.w, s.n, s.other)
	check(not _heard(s.other, s.n), "it tells one person in all")
	s.n.trust = 0.95
	check(not _says(s), "the Demonologist included")

func _evil_friend() -> void:
	var s: Dictionary = _deal(false)
	var m = s.w.evil_team().filter(func(x): return x != s.t)[0]
	s.n.npc_trust[m.id] = Tuning.Social.SEED_TRUST_MIN + 0.1
	C.role_def("sexton").maybe_confide(s.w, s.n, m)
	check(_told(s.n) == m.id and Evil.believes_bell(s.w), "confiding in someone evil, it tells evil that the bell rang")

## Whether, asked about its gift, it says the approved line.
func _says(s: Dictionary, trust: float = 0.95) -> bool:
	s.n.trust = trust
	var lines: Array = []
	var facts: Array = []
	var out: Dictionary = C.role_def("sexton").answer_gift_custom(s.w, s.n, true, 4, lines, facts, Mind, C.night_name, C.block_name)
	return not out.is_empty() and str(lines[0].get("text", "")) != "" and facts.size() == 1

func _player() -> void:
	var s: Dictionary = _deal(false)
	check(not _says(s, Tuning.Social.SEED_TRUST_MIN - 0.1), "asked by a Demonologist it doesn't trust enough, it keeps the bell to itself")
	check(_says(s) and _told(s.n) == "player", "trusting them, it tells them, and that's its one confidence")
	check(_says(s), "asked again that day, it says so again")
	C.role_def("sexton").maybe_confide(s.w, s.n, s.friend)
	check(not _heard(s.friend, s.n), "and tells no friend as well")
	s.w.day = 4
	check(not _says(s), "\"last night\" isn't said the day after")

func _fake() -> void:
	var s: Dictionary = _deal(true)
	var def = C.role_def("sexton")
	var mate = s.w.demon()
	s.n.npc_trust[mate.id] = 0.95
	def.maybe_confide(s.w, s.n, mate)
	check(_told(s.n) == "", "evil doesn't confide its fake in a teammate")
	_talk(s, false)
	def.maybe_confide(s.w, s.n, s.friend)
	check(_told(s.n) == "", "nor in anyone when its good self expects no hanging")
	_talk(s, true)
	def.maybe_confide(s.w, s.n, s.friend)
	check(_told(s.n) == s.friend.id and _heard(s.friend, s.n), "otherwise it confides in a friend as a real one would")
	check(C.role_def("sexton")._fake_told(s.n) and not Evil.believes_bell(s.w), "its night is settled by it, and evil isn't fooled by its own lie")
	check(s.w.dlog.entries.any(func(e): return str(e.get("actor", "")) == s.n.id and str(e["data"].get("to", "")) == s.friend.id and e["data"].get("lie", false)), "logged as a lie")

func _broken() -> void:
	var s: Dictionary = _deal(false)
	# Injected: the same toll with a broken gift leaves no reading behind (Sexton.try_toll).
	s.n.info_log = s.n.info_log.filter(func(e): return str(e.get("role", "")) != "sexton")
	s.w.sexton_suppression_night = -1
	C.role_def("sexton").maybe_confide(s.w, s.n, s.friend)
	check(_heard(s.friend, s.n), "a Sexton whose bell didn't work confides all the same: it can't tell")


## Asked in private about its gift through the game's own question, at trust `trust`.
func _ask(s: Dictionary, trust: float) -> Dictionary:
	s.n.trust = trust
	return Mind.answer_gift(s.w, s.n)

func _bell_lines(a: Dictionary) -> int:
	return a.lines.filter(func(l): return "tolled the church bell" in str(l.get("text", ""))).size()

func _bell_cards(a: Dictionary) -> Array:
	return a.facts.filter(func(f): return "tolled the church bell" in str(f.get("text", "")))

## Once the bell has worn off, asking about its gift gets it, as a reading would be told (Michael, Jan 1).
func _worn_off() -> void:
	for kind in ["real", "broken", "fake"]:
		var s: Dictionary = _deal(kind == "fake")
		if kind == "broken":
			# Injected, as in _broken: a broken toll leaves no reading behind.
			s.n.info_log = s.n.info_log.filter(func(e): return str(e.get("role", "")) != "sexton")
			s.w.sexton_suppression_night = -1
		_talk(s, false)
		check(_bell_lines(_ask(s, 0.95)) == 0, "%s: while the bell holds, asking gets no word of it, with no hanging likely" % kind)
		s.w.day = 4
		s.n.max_tier = 3
		s.n.traits["privacy"] = 0.1   # set, so that trust decides it: a very private one holds back a reading at any trust
		var wary: Dictionary = _ask(s, 0.0)
		check(_bell_lines(wary) == 0 and _bell_cards(wary).is_empty(), "%s: worn off, a Demonologist it doesn't trust hears nothing of it" % kind)
		var a: Dictionary = _ask(s, 0.95)
		check(_bell_lines(a) == 1 and _bell_cards(a).size() == 1, "%s: one it trusts is told, line and card" % kind)
		check(not a.lines.any(func(l): return "hand out readings" in str(l.get("text", ""))), "%s: and not that the gift gives no readings" % kind)
		var again: Dictionary = _ask(s, 0.95)
		check(_bell_lines(again) == 1 and _bell_cards(again).size() == 1 and _bell_cards(again)[0].text == _bell_cards(a)[0].text, "%s: asked again, it's the same card" % kind)
		if kind == "fake":
			check(C.role_def("sexton")._fake_told(s.n) and not Evil.believes_bell(s.w), "fake: its night is settled by telling it")
	# Told to the town first: the town's card.
	var t: Dictionary = _deal(false)
	t.w.day = 4
	var lines: Array = []
	var facts: Array = []
	C.role_def("sexton").on_public_claim(t.w, t.n, lines, facts, Mind)
	var p: Dictionary = _ask(t, 0.95)
	check(_bell_cards(p).size() == 1 and _bell_cards(p)[0].text == facts[0].text, "told to the town already, asking gives that same card")


## In ordinary talk, a bell rung with a broken gift is told of as often, and as late, as a working one (Michael, Dec 7: it can't tell which it was).
func _neighbours() -> void:
	var s: Dictionary = _deal(false)
	s.n.npc_trust[s.friend.id] = 0.95
	s.n.traits["privacy"] = 0.1
	var picks := func(day: int) -> Array:
		s.w.day = day
		var out: Array = []
		for k in range(200):
			s.w.rng.seed = k
			var it = Social._pick_item(s.w, s.n, s.friend)
			out.append(str(it.get("key", "")) if it is Dictionary else "")
		return out
	var is_bell := func(k: String) -> bool: return k.begins_with("reading:") and k.ends_with("sexton")
	var early: Array = picks.call(3)
	var late: Array = picks.call(4)
	# Injected, as in _broken: a broken toll leaves no reading behind.
	s.n.info_log = s.n.info_log.filter(func(e): return str(e.get("role", "")) != "sexton")
	s.w.sexton_suppression_night = -1
	check(not early.any(is_bell) and not picks.call(3).any(is_bell), "neighbours: neither bell is told of in ordinary talk while it holds")
	check(late.any(is_bell) and picks.call(4) == late, "neighbours: worn off, a broken one is told of in just the talks a working one is (%d of 200)" % late.filter(is_bell).size())
	s.n.told_to[s.friend.id + "|" + Gifts.telling_key(C.role_def("sexton")._toll_entry(s.w, s.n, 2))] = true
	check(not picks.call(4).any(is_bell), "neighbours: and not twice to the same person")
