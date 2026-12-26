## A Gainsayer against someone claiming a burden it told the town nobody holds (sim/gainsayer_callout.gd; Michael, Dec 25):
##   - it calls them out at once, they object, and it answers; once a claimant; in a claim at the meeting and in a defence;
##   - where the claim came first, the claimant objects and is answered;
##   - it lets it pass when it's silenced or takes its own gift for turned, and before it has told the burden;
##   - a bluffer does the same to someone good, and evil won't claim a burden its own bluffer has ruled out.
## A real deal with a real Gainsayer. Which burden is claimed, and by whom, is set by hand, and says so.
##   godot --headless --path . --script res://tools/test_gainsayer_callout.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Burdens = preload("res://sim/burdens.gd")
const CallOut = preload("res://sim/gainsayer_callout.gd")

var checks := 0
var fails := 0
var at := Seeds.SEEDS_FROM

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

## Day 2's meeting in a real deal, the Gainsayer out with a reading that nobody is Marked, or (`told` false) not out yet. Injected: the
## reading's burden, so that someone can claim it, and a person who claims it (evil, or someone good whom a broken gift would wrong).
func _town(told: bool = true) -> Dictionary:
	var f: Dictionary = Seeds.search_deal(func(g):
		var x = g.w.living_with_role("gainsayer")
		return {"gs": x} if x != null and x.secret_mod == "" and not x.gift_broken() and not g.w.npcs.any(func(n): return n.secret_mod == "marked") else {}, 7, at, 60, dealt_from)
	if f.is_empty():
		return f
	at = f.seed
	var w = f.g.w
	w.day = 2
	w.phase = C.EVENING
	w.meeting = {"nominated": [], "block": "", "accusations": [], "pending": {}}
	var e: Dictionary = f.gs.info_log.filter(func(x): return x.role == "gainsayer")[0]
	f.gs.dialogue_memory.erase("gainsayer_held")
	e.data.secret = "marked"
	e.erase("holding")
	f.gs.info_log = [e]
	if told:
		MindMeeting._go_public(w, f.gs, [], [], true, true, false)
	f["liar"] = w.living().filter(func(n): return n.is_evil())[0]
	return f

func _speakers(lines: Array) -> Array:
	return lines.map(func(l): return str(l.get("speaker", "")))

func _run() -> void:
	var f: Dictionary = _town()
	check(not f.is_empty(), "a real Gainsayer who told the town nobody is Marked")
	if f.is_empty():
		return _done()
	var w = f.g.w
	var gs = f.gs
	var liar = f.liar
	var res: Dictionary = Burdens.claim(w, liar, "marked", true, "test")
	var lines: Array = [res.line]
	CallOut.after(w, lines, [res.fact])
	check(_speakers(lines) == [liar.id, gs.id, liar.id, gs.id], "a claim to be Marked: called out, objected to, and answered")
	for l in lines:
		print("  %s: \"%s\"" % [l.name, l.text])
	check(lines.slice(1).all(func(l): return not "{" in str(l.text)) and "Marked" in str(lines[1].text) and liar.name in str(lines[1].text), "naming them and the burden")
	CallOut.after(w, lines, [res.fact])
	check(lines.size() == 4, "once for each claimant")

	# In a claimant's defence, by the real path. Injected: they've claimed it as they defend, in answer to a reading that names them.
	f = _town()
	w = f.g.w
	var good = w.living_good().filter(func(n): return n != f.gs)[0]
	good.secret_mod = "marked"   # injected: so the reading is wrong, as a broken gift's can be, and the claim honest
	var seer = w.living_good().filter(func(n): return n != f.gs and n != good)[0]
	seer.info_log.append({"role": "seer", "day": 1, "shared": true, "true": false, "data": {"pair": [good.id, f.liar.id], "yes": true}, "text": "one of them reads as the Demon"})
	Seeds.inject_claim(seer, "seer", true, "whose reading draws the Marked claim out")
	var d: Dictionary = Mind.defend_self(w, good, seer.id, [])
	if not d.facts.any(func(x): return x.get("burden", false)):
		var r2: Dictionary = Burdens.claim(w, good, "marked", true, "test")   # the draw didn't bring it out: the same check on the claim itself
		CallOut.after(w, d.lines, [r2.fact])
	var tail: Array = _speakers(d.lines).slice(-3)
	check(tail == [f.gs.id, good.id, f.gs.id], "after someone's defence, someone honest is called out and objects the same way")

	# The claim came first; the Gainsayer comes out at its own turn.
	f = _town(false)
	w = f.g.w
	Burdens.claim(w, f.liar, "marked", true, "test")
	w.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.0 if topic == "claim" else draw
	var st: Dictionary = MindMeeting.testimony_start(w)
	st.speakers = [f.gs]
	f.gs.pressure = 1.0
	f.gs.claim_public = true   # injected: its claim is out and its reading isn't, so this turn tells it
	f.gs.claimed_role = "gainsayer"
	var turn: Dictionary = MindMeeting.testimony_step(w, st)
	var who: Array = _speakers(turn.lines)
	var i: int = who.find(f.liar.id)
	check(i > 0 and who[i + 1] == f.gs.id and who.count(f.liar.id) == 1, "where the claim came first, telling its reading brings the objection and the answer (%s)" % [who])

	# When it lets it pass.
	f = _town(false)
	check(CallOut._tellers(f.g.w, "marked").is_empty(), "not before it has told the town")
	f = _town()
	check(CallOut._tellers(f.g.w, "marked") == [f.gs] and CallOut._tellers(f.g.w, "delusional").is_empty(), "nor over another burden")
	f.gs.silenced = true
	check(CallOut._tellers(f.g.w, "marked").is_empty(), "nor silenced")
	f.gs.silenced = false
	f.gs.gift_doubt = {"day": 2, "role": "gainsayer"}
	check(CallOut._tellers(f.g.w, "marked").is_empty(), "nor when it takes its own gift for turned")

	# A bluffer (injected: a Minion with the Gainsayer as its bluff, the real one out of the way), and its own side.
	f = _town(false)
	w = f.g.w
	f.gs.alive = false
	var m = w.living().filter(func(n): return n.is_evil() and n.id != w.demon_id)[0]
	w.evil_plan.bluffs[m.id] = "gainsayer"
	m.info_log = [{"role": "gainsayer", "day": 0, "shared": true, "fake": true, "true": false, "data": {"minion": "", "secret": "marked", "person": ""}, "text": "nobody is Marked"}]
	m.claim_public = true
	m.claimed_role = "gainsayer"
	var g2 = w.living_good()[0]
	res = Burdens.claim(w, g2, "marked", true, "test")
	lines = []
	CallOut.after(w, lines, [res.fact])
	check(_speakers(lines) == [m.id, g2.id, m.id], "a bluffer calls out someone good in the same way")
	var demon = w.demon()
	res = Burdens.claim(w, demon, "marked", true, "test")
	lines = []
	CallOut.after(w, lines, [res.fact])
	check(lines.is_empty(), "never its own side")
	w.burden_claims.clear()
	var ruled: bool = CallOut.ruled_out_by_team(w, demon, "marked")
	var tries: Array = range(40).map(func(k): return Burdens.evil_burden_bluff(w, demon, "marked", "test %d" % k))
	check(ruled and not tries.any(func(x): return x), "who won't claim a burden it has ruled out")
	_done()

func _done() -> void:
	print("Gainsayer call-out: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
