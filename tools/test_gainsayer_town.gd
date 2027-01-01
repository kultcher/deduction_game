## The Gainsayer among the town (experimental; Michael, Dec 24 and 25; docs/roles/gainsayer.md): when its third fact comes out, and evil's bluff of it.
##   - nobody has heard the first two: a reason to tell the third puts all three in one telling;
##   - otherwise it comes out when it's asked outright, up for hanging, or in its last words, before the town, once;
##   - a late fact can be told in private to someone who heard the first two;
##   - a bluffer who takes another gift never tells it;
##   - coming out, a bluffer clears someone the Demon has little reason to kill;
##   - after a Scion rises, evil still knows a true "not the Demon" about it was true;
##   - after a Scion rises, a bluff doesn't say no Scion was dealt;
##   - a dead one's late fact, passed on, isn't taken for a different version of its first two;
##   - the end-of-case list has the version told;
##   - "not the Demon" doesn't stop evil framing someone as a Minion.
## A real deal with a real Gainsayer. What it holds back, and the claims, are set by hand, and say so.
##   godot --headless --path . --script res://tools/test_gainsayer_town.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const MindPodium = preload("res://sim/mind_podium.gd")
const Social = preload("res://sim/social.gd")
const Gifts = preload("res://sim/gifts.gd")
const Evil = preload("res://sim/evil.gd")
const Gainsayer = preload("res://sim/roles/gainsayer.gd")
const FabricationCheck = preload("res://sim/fabrication_check.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

static func dealt_from():
	var s = ScriptDef.default_script()
	s.name = "Gainsayer test"
	s.town = s.town.map(func(r): return "gainsayer" if r == "surveyor" else r)
	s.forced = ["gainsayer"]
	return s

func _init() -> void:
	_run.call_deferred()

## A fresh deal each time, at a meeting on day 2, with a sound Gainsayer keeping its burden back. Injected: that it keeps it (a
## draw, 35% of the time), and `told`, its claim and first two facts before the town.
func _town(at: int, told: bool) -> Dictionary:
	var f: Dictionary = Seeds.search_deal(func(g):
		var x = g.w.living_with_role("gainsayer")
		return {"gs": x} if x != null and x.secret_mod == "" and not x.gift_broken() else {}, 7, at, 40, dealt_from)
	if f.is_empty():
		return f
	var w = f.g.w
	var gs = f.gs
	w.day = 0
	w.phase = C.NIGHT
	w.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.0 if topic == "gainsayer_hold_back" else draw
	var e: Dictionary = C.role_def("gainsayer").generate_reading(w, gs, {}, Mind)
	e.merge({"day": 0, "role": "gainsayer", "shared": false})
	gs.info_log = [e]
	gs.applied_info = 0
	w.day = 1   # before the day it tells it anyway (Day 2 with seven people)
	w.phase = C.EVENING
	w.meeting = {"nominated": [], "block": "", "accusations": [], "pending": {}}
	f["kept"] = str(gs.dialogue_memory[Gainsayer.HELD].secret)
	if told:
		MindMeeting._go_public(w, gs, [], [], true, true, false)
	return f

func _late_public(gs, kept: String) -> bool:
	return gs.info_log.filter(func(e): return e.get("late", false) and e.get("shared", false) and str(e.data.secret) == kept).size() == 1

func _run() -> void:
	var f: Dictionary = _town(Seeds.SEEDS_FROM, true)
	check(not f.is_empty(), "a sound Gainsayer, keeping its burden back")
	if f.is_empty():
		return _done()
	var at: int = f.seed
	var w = f.g.w
	var gs = f.gs
	check(gs.claim_public and gs.info_log.size() == 1 and gs.info_log[0].shared and Gainsayer.held_known(gs), "it has told the town two facts, and that there's a third: \"%s\"" % gs.info_log[0].text)
	check(MindPodium.options(w, gs).gift == "readings", "the podium can press it for the third")
	var res: Dictionary = MindPodium.press_readings(w, gs)
	check(_late_public(gs, f.kept) and gs.info_log[-1].cause.key == "asked" and res.outcome == "readings" and not Gainsayer.holding(gs), "asked outright there, it tells it: \"%s\"" % gs.info_log[-1].text)
	check(MindPodium.options(w, gs).gift == "" and MindPodium.press_readings(w, gs).outcome == "nothing_new", "once")

	f = _town(at, true)
	res = load("res://sim/mind_call_on.gd").respond(f.g.w, f.gs)
	check(_late_public(f.gs, f.kept) and res.outcome == "shared", "called on, it tells it")

	f = _town(at, true)
	var accuser = f.g.w.living_good().filter(func(n): return n != f.gs)[0]
	Mind.defend_self(f.g.w, f.gs, accuser.id)
	check(_late_public(f.gs, f.kept) and f.gs.info_log[-1].cause.key == "last", "up for hanging, it tells it in its defence, with the line for that")

	f = _town(at, true)
	var said: Dictionary = MindMeeting.last_words(f.g.w, f.gs)
	check(_late_public(f.gs, f.kept) and said.facts.any(func(x): return str(x.get("kind", "")) == "info"), "or in its last words")

	# Nobody has heard anything yet, and someone has claimed that burden (injected): all three at once.
	f = _town(at, false)
	w = f.g.w
	gs = f.gs
	w.burden_claims[f.kept + ":public"] = [w.living_good().filter(func(n): return n != gs)[0].id]
	var lines: Array = []
	MindMeeting._go_public(w, gs, lines, [], true, true, false)
	check(gs.info_log.size() == 1 and str(gs.info_log[0].data.secret) == f.kept and gs.info_log[0].shared, "with a reason before it first speaks, it tells all three at once")
	check(not "third thing" in str(gs.info_log[0].text) and gs.info_log[0]["true"], "and says nothing about keeping one: \"%s\"" % gs.info_log[0].text)
	check(not Gainsayer.holding(gs), "with nothing left to keep")

	# In its last words even with another reason about (injected: someone has claimed that burden since).
	f = _town(at, true)
	w = f.g.w
	w.burden_claims[f.kept + ":public"] = [w.living_good().filter(func(n): return n != f.gs)[0].id]
	MindMeeting.last_words(w, f.gs)
	check(_late_public(f.gs, f.kept), "in its last words too when something else had already called for it")

	# The end-of-case list goes by the log's copy, which follows the version told. Injected: a poisoned one, whose kept burden is false.
	f = _town(at, false)
	w = f.g.w
	gs = f.gs
	w.dlog.add("info", gs.id, "", gs.info_log[0], "learns")
	gs.dialogue_memory[Gainsayer.HELD]["true"] = false
	gs.dialogue_memory[Gainsayer.HELD]["cause"] = "poisoned"
	Gainsayer.release_held(w, gs, "test")
	var logged: Array = w.dlog.entries.filter(func(x): return x.type == "info" and x.actor == gs.id and str(x.data.get("role", "")) == "gainsayer")
	check(not logged.is_empty() and logged.all(func(x): return str(x.data.data.secret) == f.kept and not x.data["true"]), "a false burden told with the first two is on the end-of-case list")

	_relayed(at)

	# In private: someone who heard the first two can be told the late one.
	f = _town(at, true)
	w = f.g.w
	gs = f.gs
	var friend = w.living_good().filter(func(n): return n != gs)[0]
	Social._mark(gs, friend, Gifts.telling_key(gs.info_log[0]))
	Gainsayer.release_held(w, gs, "test")
	check(not Social._told(gs, friend, Gifts.telling_key(gs.info_log[-1])), "a late fact isn't taken for the one a friend already heard")
	check(Gifts.follows_on(gs, friend, gs.info_log[-1]), "and can be told to them")
	gs.info_log[0].shared = false   # injected: as if the first two had been told in private only
	var stranger = w.living_good().filter(func(n): return n != gs and n != friend)[0]
	check(Gifts.follows_on(gs, friend, gs.info_log[-1]) and not Gifts.follows_on(gs, stranger, gs.info_log[-1]), "but not to someone who hasn't heard the first two")
	gs.info_log[0].shared = true

	# The Scion rises: what evil noted of its team that night still holds (injected: a true reading naming the Scion, and its rise).
	var sc = w.living().filter(func(n): return n.is_evil() and n.id != w.demon_id)[0]
	var named: Dictionary = {"role": "gainsayer", "day": 0, "data": {"minion": "", "secret": "", "person": sc.id}}
	w._note_team_then(gs, named)
	var before: String = w.demon_id
	w.demon_id = sc.id
	check(FabricationCheck.believed_true(w, named, true, gs.id) == 1, "after a Minion becomes the Demon, evil still knows \"not the Demon\" was true of it")
	w.demon_id = before
	var was: Array = [sc.role, w.scion_rose]
	sc.role = "wraith"
	w.scion_rose = sc.id
	check("scion" in Gainsayer.dealt_minions(w) and not "scion" in Gainsayer.minions_out(w), "nor does a bluff made after the rise say no Scion was dealt")
	check(FabricationCheck.believed_true(w, {"role": "gainsayer", "day": 0, "data": {"minion": "scion", "secret": "", "person": ""}}, true, gs.id) == 0, "and evil knows that would be false")
	sc.role = was[0]
	w.scion_rose = was[1]

	# "Not the Demon" clears nobody of being a Minion.
	var ev: Array = w.public_log.filter(func(e): return e.kind == "clear" and e.by == gs.id)
	check(ev.size() == 1 and ev[0].get("data", {}).get("demon_only", false), "the town's record says it cleared them of being the Demon only")

	_bluff(at)
	_done()

## The Gainsayer tells one listener everything and another only its first two facts, then dies; the first passes both on at the meeting.
## Injected: the private tellings, through the delivery gossip uses, and its death.
func _relayed(at: int) -> void:
	var f: Dictionary = _town(at, false)
	var w = f.g.w
	var gs = f.gs
	var goods: Array = w.living_good().filter(func(n): return n != gs)
	var bart = goods[0]
	var constance = goods[1]
	for l in [bart, constance]:
		Social._deliver(w, gs, l, {"kind": "reading", "entry": gs.info_log[0], "about": "", "from": gs.id, "key": Gifts.telling_key(gs.info_log[0])})
		Social._mark(gs, l, Gifts.telling_key(gs.info_log[0]))
	Gainsayer.release_held(w, gs, "test")
	Social._deliver(w, gs, bart, {"kind": "reading", "entry": gs.info_log[-1], "about": "", "from": gs.id, "key": Gifts.telling_key(gs.info_log[-1])})
	gs.alive = false
	gs.death_day = 2
	w.decision_draw_override = func(_d, _p, _w, _t, _g, _e, _draw, _n): return 0.0
	var trust: float = float(constance.npc_trust.get(bart.id, 0.5))
	var late: Dictionary = gs.info_log[-1]
	check(load("res://sim/relay_contest.gd").find(w, bart, gs, late, true).is_empty(), "someone told only the first two doesn't answer the third as a lie")
	var lines: Array = []
	check(MindMeeting._offer_late(w, bart, gs, gs.info_log[0], lines, []) and MindMeeting._offer_late(w, bart, gs, late, lines, []), "both can be passed on")
	check(is_equal_approx(float(constance.npc_trust.get(bart.id, 0.5)), trust), "and nobody trusts the teller less for it")
	# The first two told differently are still answered (injected: evil's version of them).
	var other: Dictionary = gs.info_log[0].duplicate(true)
	other.data.person = constance.id if str(other.data.person) != constance.id else bart.id
	check(str(load("res://sim/relay_contest.gd").find(w, bart, gs, other, false).get("who", "")) != "", "but a changed version of the first two is still answered")

func _bluff(at: int) -> void:
	var f: Dictionary = _town(at, false)
	var w = f.g.w
	# Injected: a Minion bluffing the Gainsayer instead of its dealt bluff, with a first night's reading that keeps the burden back.
	# The real one is out of the way, as evil's bluffs are never dealt to anyone good.
	f.gs.alive = false
	var m = w.living().filter(func(n): return n.is_evil() and n.id != w.demon_id)[0]
	m.info_log = []
	m.shadow = null
	m.shadow_seen = {}
	w.evil_plan.bluffs[m.id] = "gainsayer"
	var tries := 0
	while tries < 40 and not (m.info_log.size() == 1 and m.info_log[0].get("clears_good", false)):
		tries += 1
		m.info_log = []
		Evil.backfill_start_reading(w, m, "gainsayer")
	check(m.info_log.size() == 1 and Gainsayer.holding(m), "a bluffer clears someone good, and keeps the burden back as a real one might")
	# Injected: what others have claimed. One a gift already spent, one the Demon wants; the bluffer had named the second.
	var goods: Array = w.living_good().filter(func(n): return n.id != Evil.EvilFrames.frame(w, "demon"))
	Seeds.inject_claim(goods[0], "clerk", true, "a claim for its worth to the Demon alone")
	Seeds.inject_claim(goods[1], "seer", true, "a claim for its worth to the Demon alone")
	m.info_log[0].data.person = goods[1].id
	MindMeeting._go_public(w, m, [], [], true, true, false)
	var told: Array = m.info_log.filter(func(e): return e.get("shared", false))
	var listed: Array = w.dlog.entries.filter(func(x): return x.type == "fake_info" and x.actor == m.id and str(x.data.get("role", "")) == "gainsayer")
	check(not listed.is_empty() and listed.all(func(x): return str(x.data.data.person) == goods[0].id and goods[0].id in str(x.data.why)), "the end-of-case list names whom it told the town about")
	check(told.size() == 1 and str(told[0].data.person) == goods[0].id and w.by_id[goods[0].id].name in str(told[0].text), "coming out, it clears the one with the spent gift instead")
	MindMeeting._change_bluff(w, m, "gainsayer", "martyr", true)
	check(not Gainsayer.holding(m), "taking another gift, it has nothing kept back to tell")

func _done() -> void:
	print("Gainsayer in town: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
