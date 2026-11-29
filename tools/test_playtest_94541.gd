## Playtest 94541 fixes (Coroner's review, docs/playtests/94541.md):
##   (1. hangings in the public view, so Gravedigger bluffs can pass the fabrication check:
##      Lantern's #630 and test_public_view_hangings)
##   2. a good night-walker framed on a block its gift's walk never crossed says where the gift
##      took it (Lian, the Medium, framed on the Square);
##   3. a public claimant asked "why?" about a hint with nothing behind it declines, rather than
##      answering with an unrelated reading (Merrin on Lian);
##   4. an evil NPC's made-up sighting told before the town is logged as a lie on each hearing.
##   godot --headless --path . --script res://tools/test_playtest_94541.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Social = preload("res://sim/social.gd")
const MindPress = preload("res://sim/mind_press.gd")
const MindDefence = preload("res://sim/mind_defence.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _world(sd: int):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	g.w.day = 2
	return g.w

func _init() -> void:
	_reveal_where()
	_hint_gate()
	_planted_public()
	print("Playtest 94541: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _reveal_where() -> void:
	var cases := 0
	var said := true
	var silent_on_route := true
	var silent_evil := true
	for sd in range(9430, 9460):
		var w = _world(sd)
		var d = w.living_good()[0]
		var blocks: Array = C.BLOCKS.keys()
		var dest: String = ""
		var seen: String = ""
		for b in blocks:
			for o in blocks:
				if b != d.home_block and o not in C.route(d.home_block, b):
					dest = b
					seen = o
		if dest == "":
			continue
		cases += 1
		d.history[w.time_key(1, C.NIGHT)] = "night:" + dest
		var x: Array = [{"eid": "sighting:%s:%s:1:%s" % ["someone", d.id, seen]}]
		var lines: Array = []
		var facts: Array = []
		MindDefence._reveal_where(w, d, x, lines, facts)
		said = said and lines.size() == 1 and facts.size() == 1 and str(facts[0].get("block", "")) == dest and str(facts[0].get("kind", "")) == "alibi" \
			and d.dialogue_memory.get("night_accounts", {}).has("1")
		# Seen on its own route: nothing more to say.
		var l2: Array = []
		MindDefence._reveal_where(w, d, [{"eid": "sighting:someone:%s:1:%s" % [d.id, dest]}], l2, [])
		silent_on_route = silent_on_route and l2.is_empty()
		var ev: Array = w.living().filter(func(m): return m.is_evil())
		if not ev.is_empty():
			ev[0].history[w.time_key(1, C.NIGHT)] = "night:" + dest
			var l3: Array = []
			MindDefence._reveal_where(w, ev[0], [{"eid": "sighting:someone:%s:1:%s" % [ev[0].id, seen]}], l3, [])
			silent_evil = silent_evil and l3.is_empty()
	_check(cases >= 10 and said, "seen off its gift's route, a good night-walker says where the gift took it, and keeps it as its account")
	_check(silent_on_route, "seen on its own route, it adds nothing")
	_check(silent_evil, "an evil defender doesn't tell its true night")
	# A whole-town walk (the Lamplighter's, the Sexton's) ends at home: it went everywhere, so it
	# never denies a sighting (Codex on #635).
	var w2 = _world(9460)
	var lamp = w2.living_good()[0]
	lamp.history[w2.time_key(1, C.NIGHT)] = "night:" + lamp.home_block
	var other_blk: String = C.BLOCKS.keys().filter(func(b): return b != lamp.home_block)[0]
	var l4: Array = []
	MindDefence._reveal_where(w2, lamp, [{"eid": "sighting:someone:%s:1:%s" % [lamp.id, other_blk]}], l4, [])
	_check(l4.is_empty(), "a walk that ends at home (the Lamplighter's round) denies no sighting elsewhere")

func _hint_gate() -> void:
	var cases := 0
	var declined := true
	for sd in range(9460, 9490):
		var w = _world(sd)
		var ev: Array = w.living().filter(func(m): return m.is_evil())
		if ev.is_empty():
			continue
		var n = ev[0]
		var t = w.living_good()[0]
		n.claim_public = true
		n.info_log = n.info_log.filter(func(e): return not (t.id in load("res://sim/gifts.gd").implicated(e)))
		n.hints = {t.id: {"day": w.day, "src": ""}}
		n.trust = 1.0
		n.traits["privacy"] = 0.0
		cases += 1
		var r: Dictionary = MindPress.answer_hint(w, n)
		declined = declined and r.get("facts", []).is_empty() and not JSON.stringify(r.get("lines", [])).contains("here's why I suspect")
	_check(cases >= 10 and declined, "a public claimant with nothing behind its hint declines")

func _planted_public() -> void:
	var cases := 0
	var lie_ok := true
	var true_ok := true
	var once_ok := true
	for sd in range(9490, 9520):
		var w = _world(sd)
		var ev: Array = w.living().filter(func(m): return m.is_evil())
		var goods: Array = w.living_good()
		if ev.is_empty() or goods.size() < 2:
			continue
		var s = ev[0]
		var who = goods[0]
		s.beliefs = s.beliefs.filter(func(b): return not (b.get("kind") == "saw" and str(b.get("who", "")) == who.id))
		cases += 1
		var n0: int = w.dlog.entries.size()
		Social.deliver_public_sighting(w, s, {"kind": "sighting", "phase": C.NIGHT, "source": s.id, "subject": [who.id], "block": who.home_block, "day": 1})
		var shares: Array = w.dlog.entries.slice(n0).filter(func(e): return str(e.get("type", e.get("kind", ""))) == "npc_share")
		lie_ok = lie_ok and not shares.is_empty() and shares.all(func(e): return e.get("data", {}).get("lie", false))
		# One telling before the town is one lie in the log, not one per hearer.
		var lies: Array = w.dlog.entries.slice(n0).filter(func(e): return e["type"] == "think" and e["actor"] == s.id and str(e["data"].get("topic", "")) == "lie")
		once_ok = once_ok and lies.size() == 1
		# A good speaker's true sighting stays true.
		var g = goods[1]
		g.beliefs.append({"kind": "saw", "phase": C.NIGHT, "who": who.id, "block": who.home_block, "day": 1})
		var n1: int = w.dlog.entries.size()
		Social.deliver_public_sighting(w, g, {"kind": "sighting", "phase": C.NIGHT, "source": g.id, "subject": [who.id], "block": who.home_block, "day": 1})
		var s2: Array = w.dlog.entries.slice(n1).filter(func(e): return str(e.get("type", e.get("kind", ""))) == "npc_share")
		true_ok = true_ok and not s2.is_empty() and s2.all(func(e): return not e.get("data", {}).get("lie", false))
	_check(cases >= 10 and lie_ok, "an evil NPC's made-up sighting told before the town is logged as a lie on each hearing")
	_check(true_ok, "a good NPC's true sighting told before the town is not")
	_check(once_ok, "and the lie is logged once for the telling, not once per hearer (the grimoire's lie count)")
