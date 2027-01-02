## Three of the four things from playtest 11604 (the fourth reworded a log line) (Michael, Jan 2):
##   - someone with a reading they'd come out before the town for doesn't keep it from the Demonologist for fear, nor haggle for secrecy; evil bluffing the
##     same gift does the same;
##   - the real Marked person, answering a claim from an earlier meeting for the first time, doesn't answer as if they'd just said it;
##   - the reveal's list of lies says "Meeting" for what was said at the meeting.
## Real deals found by their cast. Claims, the Clerk's pair and fear are set here, and say so.
##   godot --headless --path . --script res://tools/test_playtest_11604.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const MindDialogue = preload("res://sim/mind_dialogue.gd")
const RevealTiming = preload("res://sim/reveal_timing.gd")
const Burdens = preload("res://sim/burdens.gd")
const Evil = preload("res://sim/evil.gd")
const GameScreens = preload("res://game/game_screens.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_key_reading(false)
	_key_reading(true)
	_secrecy(false)
	_secrecy(true)
	_burdens()
	_log()
	print("playtest 11604: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A real Clerk, or an evil soul bluffing one, sure to be afraid, whose pair is settled by a claim only when `settled`.
func _clerk(evil: bool, settled: bool) -> Dictionary:
	var f: Dictionary = Seeds.search_deal(func(g): return {"ok": true} if g.w.living_with_role("clerk") != null and not g.w.living_with_role("clerk").is_evil() else {}, 10)
	var w = f.g.w
	var n = w.living_with_role("clerk")
	var goods: Array = w.living_good().filter(func(m): return m != n)
	if evil:
		n = w.evil_team().filter(func(m): return m.id != w.demon_id)[0]
		w.evil_plan["bluffs"][n.id] = "clerk"
	w.day = 2
	n.info_log = [{"role": "clerk", "day": 0, "shared": false, "fake": evil, "true": not evil, "data": {"pair": [goods[0].id, goods[1].id], "role": "gainsayer"}, "text": "I learned that one of them is the Gainsayer"}]
	if settled:
		Seeds.inject_claim(goods[0], "gainsayer", true, "the claim is what settles the pair")
	n.pressure = 0.0
	n.traits["composure"] = 0.0
	n.fear_eased = 0.0
	n.trust = 0.2   # neither so trusting nor so open that it would tell all it has read whatever it feared
	n.traits["privacy"] = 1.0
	for d in range(2, 60):   # a day it's afraid, by its own daily draw
		w.day = d
		if MindDialogue._afraid(w, n):
			break
	return {"w": w, "n": n}

func _key_reading(evil: bool) -> void:
	var who: String = "evil bluffing it" if evil else "a real Clerk"
	for settled in [false, true]:
		var f: Dictionary = _clerk(evil, settled)
		check(MindDialogue._afraid(f.w, f.n), "%s: afraid that day (setup only)" % who)
		var out: Dictionary = Mind.answer_gift(f.w, f.n, 3)
		var told: bool = out.facts.any(func(x): return x.kind == "info")
		if settled:
			check(told and not out.facts.any(func(x): return x.kind == "refusal"), "%s: with the pair settled, it tells the Demonologist what it read" % who)
		else:
			check(not told and (out.has("request") or out.facts.any(func(x): return x.kind == "refusal" and x.get("fear", false))), "%s: otherwise fear still keeps it back" % who)

## The secrecy the gifts the Demon wants most ask for: a Seer with a "yes" would come out for it, so it doesn't.
func _secrecy(evil: bool) -> void:
	var f: Dictionary = Seeds.search_deal(func(g): return {"ok": true} if g.w.living_with_role("seer") != null and not g.w.living_with_role("seer").is_evil() else {}, 10)
	var w = f.g.w
	var n = w.living_with_role("seer")
	if evil:
		n = w.evil_team().filter(func(m): return m.id != w.demon_id)[0]
		w.evil_plan["bluffs"][n.id] = "seer"
	w.day = 2
	n.pressure = 0.0
	var others: Array = w.living_good().filter(func(m): return m != n)
	for yes in [false, true]:
		n.info_log = [{"role": "seer", "day": 1, "shared": false, "fake": evil, "true": not evil, "data": {"pair": [others[0].id, others[1].id], "yes": yes}, "text": "a reading set here"}]
		var share: float = RevealTiming.secrecy(w, n, "seer")
		check(share == 0.0 if yes else share > 0.0, "%s: with a \"%s\" it would%s ask for secrecy" % ["evil bluffing the Seer" if evil else "a real Seer", "yes" if yes else "no", "n't" if yes else ""])

## The real Marked person answers a claim made at this meeting, one made the day before, and one made the day before that they have already spoken against.
func _burdens() -> void:
	for how in ["just now", "the day before", "the day before, and answered then"]:
		var f: Dictionary = Seeds.search_deal(func(g): return {"ok": true} if g.w.living_good().size() >= 7 else {}, 10)
		var w = f.g.w
		var n = w.living_good()[0]
		for m in w.npcs:
			m.secret_mod = ""
		n.secret_mod = "marked"   # set by hand: who really has it
		n.burden_self_known = true
		w.day = 3
		Burdens.claim(w, w.evil_team()[0], "marked", true, "test", "town", {})
		if how.ends_with("then"):
			Burdens.counterclaim(w, n)
		if how != "just now":
			w.day += 1
		var said: String = str((Burdens.claim(w, n, "marked", true, "test") if how.ends_with("then") else Burdens.counterclaim(w, n)).get("line", {}).get("text", ""))
		check(said != "" and ("has said" in said) == (how == "the day before"), "Marked, claimed %s: answered \"%s\"" % [how, said])

func _log() -> void:
	var f: Dictionary = Seeds.search_deal(func(g): return {"ok": true} if g.w.evil_team().size() >= 2 else {}, 10)
	var g = f.g
	var w = g.w
	var m = w.evil_team()[0]
	w.day = 2
	w.phase = C.EVENING
	w.set_log_time()
	w.dlog.think(m.id, "lie", "before it")
	w.begin_meeting()
	w.dlog.think(m.id, "lie", "during it")
	w.end_meeting()
	w.dlog.think(m.id, "lie", "after it")
	var listed: Array = Array(GameScreens._lies(g).split("\n"))
	var when := func(s: String) -> String: return str(listed.filter(func(l): return s in l)[0])
	check("Evening" in when.call("before it") and "Meeting" in when.call("during it") and "Evening" in when.call("after it"), "the list of lies says which were told at the meeting")
