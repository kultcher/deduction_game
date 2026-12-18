## Asking for a Lookout on a suspect (sim/vigil_suspect.gd; BACKLOG "Vigil redesign", Michael,
## Nov 29): whom an NPC names, evil's safe targets, the daily ask, the player's offer, the
## trade's new block, scripted asks, and how the promise settles.
##   godot --headless --path . --script res://tools/test_vigil_suspect.gd
extends SceneTree

const GameConversation = preload("res://game/game_conversation.gd")
const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const VigilSuspect = preload("res://sim/vigil_suspect.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Burdens = preload("res://sim/burdens.gd")

var fails = 0
var checks = 0

func _init() -> void:
	_good_names_its_suspect()
	_unrequited_spares_beloved()
	_evil_safe_targets()
	_daily_ask_rate()
	_offer_threshold()
	_offer_flow()
	_offer_declined_when_no_suspect()
	_scripted_ask()
	_trade_names_suspect_block()
	_evil_ask_deterministic_and_logged()
	print("Vigil suspect: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _game(sd: int, size: int = 10):
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(sd, size)
	return g

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _talk_to(g, n) -> void:
	g.state = "talk"
	g.talk_with = n
	g.questions_left = 3
	g.free_repeats = 0
	g.talk_offered = false
	g.talk_approached = false
	g.pending_request = {}
	g.loc = n.loc if C.LOCATIONS.has(n.loc) else "tavern"

## Tonight's promises settle against a vigil on this block ("" for none).
func _settle(g, block: String) -> void:
	g.w.player_vigil = block
	GameConversation._settle_offers(g)

## Clear n's suspicions, then suspect t at level s. True if it took (not cleared by the model).
func _suspect(n, t, s: float) -> bool:
	for id in n.suspicion.keys():
		n.suspicion[id] = 0.0
	n.suspicion[t.id] = s
	return absf(Mind.susp(n, t.id) - s) < 0.001

## A good asker and a good suspect it can hold suspicion of.
func _pair(w):
	for n in w.living_good():
		for t in w.living_good():
			if t != n and _suspect(n, t, 0.6):
				return [n, t]
	return []

func _good_names_its_suspect() -> void:
	var named = 0
	var below = 0
	var deals = 0
	for sd in range(9100, 9130):
		var w = _game(sd).w
		var p = _pair(w)
		if p.is_empty():
			continue
		deals += 1
		var n = p[0]
		var t = p[1]
		var got = VigilSuspect.suspect_for(w, n, Tuning.Dialogue.VIGIL_SUSPECT_MIN_SUSP)
		named += int(got == t)
		_suspect(n, t, 0.4)
		below += int(VigilSuspect.suspect_for(w, n, Tuning.Dialogue.VIGIL_SUSPECT_MIN_SUSP) == null)
	_check(deals >= 20 and named == deals, "a good soul names the one it suspects (%d of %d deals)" % [named, deals])
	_check(below == deals, "and no one below the threshold (%d of %d)" % [below, deals])

func _unrequited_spares_beloved() -> void:
	var w = _game(9140).w
	var p = _pair(w)
	var n = p[0]
	var t = p[1]
	n.secret_mod = "unrequited"
	n.beloved = t.id
	n.dialogue_memory.erase("unrequited_spell_broken")
	_check(VigilSuspect.suspect_for(w, n, 0.45) == null, "under the spell, an Unrequited never names its beloved")
	n.dialogue_memory["unrequited_spell_broken"] = true
	_check(VigilSuspect.suspect_for(w, n, 0.45) == t, "once the spell breaks, it would")

func _evil_safe_targets() -> void:
	var bad = 0
	var asked = 0
	var scapegoat_first = 0
	var sg_deals = 0
	for sd in range(9150, 9190):
		var w = _game(sd).w
		for e in w.evil_team():
			# Make every good soul a plausible suspect, to test only the safety rules.
			if e.shadow != null:
				for t in w.living_good():
					e.shadow.suspicion[t.id] = 0.7
			var got = VigilSuspect.suspect_for(w, e, 0.45)
			if got == null:
				continue
			asked += 1
			if got.is_evil() or not VigilSuspect.block_safe_for_evil(w, got.home_block):
				bad += 1
			var sg: String = str(w.evil_plan.get("scapegoat", ""))
			if sg != "" and w.by_id[sg].alive and VigilSuspect.block_safe_for_evil(w, w.by_id[sg].home_block):
				sg_deals += 1
				scapegoat_first += int(got.id == sg)
	_check(asked >= 30 and bad == 0, "evil never names a teammate or a block a walking teammate lives on (%d bad of %d)" % [bad, asked])
	_check(sg_deals > 0 and scapegoat_first == sg_deals, "evil names the scapegoat first when it's safe (%d of %d)" % [scapegoat_first, sg_deals])
	# Asking isn't a tell: with no one its good self suspects enough, evil doesn't ask, even
	# with a safe scapegoat to hand.
	var quiet = 0
	var quiet_deals = 0
	for sd in range(9150, 9170):
		var w3 = _game(sd).w
		for e in w3.evil_team():
			if e.shadow == null:
				continue
			for t in w3.living():
				e.shadow.suspicion[t.id] = 0.0
			quiet_deals += 1
			quiet += int(VigilSuspect.suspect_for(w3, e, 0.45) == null)
	_check(quiet_deals >= 20 and quiet == quiet_deals, "evil with no suspicion its good self holds names no one, scapegoat or not (%d of %d)" % [quiet, quiet_deals])
	_bus()
	# No safe target: everyone good lives on the walking Demon's block.
	var w2 = _game(9150).w
	var demon = w2.by_id[w2.demon_id]
	if VigilSuspect.walks(demon):
		for m in w2.living_good():
			m.home_block = demon.home_block
		_check(VigilSuspect.suspect_for(w2, demon, 0.0) == null, "with no safe target, evil names no one")

func _daily_ask_rate() -> void:
	var asks = 0
	var tries = 0
	for sd in range(9200, 9230):
		var w = _game(sd).w
		var p = _pair(w)
		if p.is_empty():
			continue
		var n = p[0]
		n.trust = 0.7
		for d in range(1, 7):
			w.day = d
			n.request_day = -1
			n.dialogue_memory.erase("lookout_day")
			tries += 1
			asks += int(not VigilSuspect.ask(w, n).is_empty())
	var rate: float = float(asks) / maxf(1.0, float(tries))
	_check(tries >= 120 and rate > 0.04 and rate < 0.22, "a trusting NPC with a suspect asks on about one day in eight (%d of %d; Michael, Dec 12)" % [asks, tries])
	var w3 = _game(9200).w
	var p3 = _pair(w3)
	var n3 = p3[0]
	n3.trust = 0.2
	var low = 0
	for d in range(1, 30):
		w3.day = d
		n3.request_day = -1
		n3.dialogue_memory.erase("lookout_day")
		low += int(not VigilSuspect.ask(w3, n3).is_empty())
	_check(low == 0, "and never without trust in the Demonologist")
	# An ask offers no gift in trade, so it doesn't hold back their public claim (Codex, #662).
	var w4 = _game(9210).w
	var p4 = _pair(w4)
	var n4 = p4[0]
	n4.trust = 0.7
	var asked_day: int = -1
	for d in range(1, 30):
		w4.day = d
		n4.request_day = -1
		n4.dialogue_memory.erase("lookout_day")
		if not VigilSuspect.ask(w4, n4).is_empty():
			asked_day = d
			break
	_check(asked_day > 0 and n4.request_day != asked_day, "an ask isn't a disclosure deal: it leaves request_day alone")
	_check(VigilSuspect.ask(w4, n4).is_empty(), "and still asks only once that day")

func _offer_threshold() -> void:
	var w = _game(9240).w
	var p = _pair(w)
	var n = p[0]
	var t = p[1]
	_suspect(n, t, 0.5)
	n.traits["confidence"] = 0.8
	_check(absf(VigilSuspect.offer_threshold(n) - Tuning.Dialogue.VIGIL_SUSPECT_MIN_SUSP) < 0.001, "a confident NPC needs the usual suspicion")
	_check(not VigilSuspect.offer_suspect(w, n).is_empty(), "and names a suspect it doubts moderately")
	n.traits["confidence"] = 0.15
	_check(VigilSuspect.offer_threshold(n) > 0.6, "an unconfident one needs more (%.2f)" % VigilSuspect.offer_threshold(n))
	_check(VigilSuspect.offer_suspect(w, n).is_empty(), "so it declines on the same doubt")
	_suspect(n, t, 0.8)
	_check(not VigilSuspect.offer_suspect(w, n).is_empty(), "but names someone it strongly suspects")

func _offer_flow() -> void:
	var g = _game(9250)
	var w = g.w
	var p = _pair(w)
	var n = p[0]
	var t = p[1]
	n.traits["confidence"] = 0.8
	_talk_to(g, n)
	g.command("offer vigil")
	_check(g.pending_request.get("kind", "") == "lookout" and g.pending_request.get("suspect", "") == t.id, "offered a Lookout, they name their suspect")
	_check(g.questions_left == 3 and g.offer.get("vigil", {}).is_empty(), "naming costs no question, and promises nothing yet")
	var tr: float = n.trust
	g.command("yes")
	_check(g.offer.get("vigil", {}).get(n.id, "") == t.home_block, "agreeing promises a vigil on the suspect's block")
	_check(g.questions_left == 3 and n.trust > tr, "free, with the usual small trust for the offer")
	var before: float = n.trust
	_settle(g, "")
	_check(absf((before - n.trust) - Tuning.Trust.SUSPECT_VIGIL_BROKEN_DROP) < 0.001, "broken, it costs the smaller Lookout drop (%.2f)" % (before - n.trust))
	_check(not n.fear_eased, "and has nothing to do with their fear")
	# Kept.
	var g2 = _game(9250)
	var p2 = _pair(g2.w)
	var n2 = p2[0]
	var t2 = p2[1]
	n2.traits["confidence"] = 0.8
	_talk_to(g2, n2)
	g2.command("offer vigil")
	g2.command("yes")
	var b2: float = n2.trust
	_settle(g2, t2.home_block)
	_check(absf((n2.trust - b2) - Tuning.Trust.LOOKOUT_KEPT_BONUS) < 0.001, "kept, the smaller Lookout rapport (Michael, Dec 12; %.3f)" % (n2.trust - b2))
	# Said no.
	var g3 = _game(9250)
	var p3 = _pair(g3.w)
	var n3 = p3[0]
	n3.traits["confidence"] = 0.8
	_talk_to(g3, n3)
	var tr3: float = n3.trust
	g3.command("offer vigil")
	g3.command("no")
	_check(g3.offer.get("vigil", {}).is_empty() and g3.questions_left == 3 and n3.trust == tr3, "declining their suspect is free and promises nothing")

func _offer_declined_when_no_suspect() -> void:
	var g = _game(9260)
	var n = g.w.living_good()[0]
	for id in n.suspicion.keys():
		n.suspicion[id] = 0.0
	_talk_to(g, n)
	var tr: float = n.trust
	g.command("offer vigil")
	_check(g.pending_request.is_empty() and g.offer.get("vigil", {}).is_empty(), "with no one in mind, they decline the offer")
	_check(g.questions_left == 3 and n.trust == tr, "at no cost to either side")

func _scripted_ask() -> void:
	var g = _game(9270)
	var w = g.w
	var goods: Array = w.living_good()
	var n = goods[0]
	var t = goods[1]
	for id in n.suspicion.keys():
		n.suspicion[id] = 0.0
	n.trust = 0.1
	w.scripted = {"lookouts": [{"day": w.day, "asker": n.id, "suspect": t.id}]}
	_talk_to(g, n)
	GameConversation._maybe_lookout_ask(g, n)
	_check(g.pending_request.get("kind", "") == "lookout" and g.pending_request.get("suspect", "") == t.id, "a scripted ask comes up for certain, whatever they believe")
	var g2 = _game(9270)
	var n2 = g2.w.living_good()[0]
	for id in n2.suspicion.keys():
		n2.suspicion[id] = 0.0
	g2.w.scripted = {"lookouts": [{"day": g2.w.day + 1, "asker": n2.id, "suspect": g2.w.living_good()[1].id}]}
	_talk_to(g2, n2)
	GameConversation._maybe_lookout_ask(g2, n2)
	_check(g2.pending_request.is_empty(), "and only on its day")
	# One NPC-initiated ask a conversation (Michael, Dec 16 and 17; Codex on #1073): one that has
	# already asked the player its question doesn't ask for a lookout too, even a scripted one. The
	# deal is any with two living good townsfolk, found with tools/fixture_seeds.gd (Codex on #1085).
	var found4: Dictionary = FixtureSeeds.search_deal(func(gg): return {"ok": true} if gg.w.living_good().size() >= 2 else {}, 10)
	if found4.is_empty():
		_check(false, "a deal with two good townsfolk")
	else:
		var g4 = found4.g
		var n4 = g4.w.living_good()[0]
		g4.w.scripted = {"lookouts": [{"day": g4.w.day, "asker": n4.id, "suspect": g4.w.living_good()[1].id}]}
		_talk_to(g4, n4)
		g4.talk_npc_asked = true
		GameConversation._maybe_lookout_ask(g4, n4)
		_check(g4.pending_request.is_empty(), "an NPC that already asked its question this talk doesn't ask for a lookout too")
		_terms_are_not_an_ask(found4.seed if found4.has("seed") else -1)
	# Any deal with two living good townsfolk will do: found with tools/fixture_seeds.gd, and the
	# talk is run until its questions are spent, whatever each question costs (Codex on #876).
	var found: Dictionary = FixtureSeeds.search_deal(func(gg): return {"ok": true} if gg.w.living_good().size() >= 2 else {}, 10)
	if found.is_empty():
		_check(false, "a deal with two good townsfolk")
		return
	var g3 = found.g
	var n3 = g3.w.living_good()[0]
	var t3 = g3.w.living_good()[1]
	g3.w.scripted = {"lookouts": [{"day": g3.w.day, "asker": n3.id, "suspect": t3.id, "when": "end"}]}
	_talk_to(g3, n3)
	GameConversation._maybe_lookout_ask(g3, n3, "start")
	_check(g3.pending_request.is_empty(), "an end-of-talk scripted ask stays quiet as the talk opens")
	var asks: Array = ["ask gift", "ask night", "ask case", "ask gift", "ask night", "ask case"]
	for q in asks:
		if g3.state != "talk" or g3.questions_left <= 0 or not g3.pending_request.is_empty():
			break
		g3.command(q)
	_check(g3.state == "talk" and g3.questions_left == 0 and g3.pending_request.get("kind", "") == "lookout" and g3.pending_request.get("suspect", "") == t3.id, "and comes up at 0 questions, holding the talk open")
	g3.command("yes")
	_check(g3.state in ["day", "approach"] and g3.talk_with == null and g3.offer.get("vigil", {}).get(n3.id, "") == t3.home_block, "answering it closes the talk and records the lookout")

func _trade_names_suspect_block() -> void:
	var g = _game(9280)
	var w = g.w
	var p = _pair(w)
	var n = p[0]
	var t = p[1]
	n.trust = 0.6
	n.claim_public = false
	n.max_tier = 0
	var line: Dictionary = Mind.protection_line(n, "vigil", w)
	_check(str(line.get("statement", line.get("text", ""))).contains(t.name) and str(line.get("text", "")).contains(t.name), "the trade's ask names the suspect in both text and statement")
	for cid in Dialogue.Voices.VOICES:
		var tmpl: String = str(Dialogue.Voices.VOICES[cid].get("request_vigil", ""))
		_check("{name}" in tmpl and "{block}" in tmpl, "%s request_vigil names both {name} and {block}" % cid)
	_talk_to(g, n)
	g.pending_request = {"kind": "protect", "npc": n.id, "what": "vigil", "decline": {"lines": [], "facts": []}}
	g.command("yes")
	_check(g.offer.get("vigil", {}).get(n.id, "") == t.home_block, "and the promise is a vigil on the suspect's block, not their own")
	_check(g.offer.get("vigil_kind", {}).get(n.id, "") == "trade", "kept as a trade")
	_check(g.events.any(func(e): return t.name in str(e.get("text", ""))), "granting the fear-trade Lookout names the suspect in the narration")
	var before: float = n.trust
	_settle(g, "")
	_check(absf((before - n.trust) - Tuning.Trust.PROMISE_BROKEN_DROP) < 0.001, "broken, it costs the full broken-promise drop")
	# The anger line names the block the Lookout was promised on (Michael, Dec 12).
	var ar: Dictionary = Mind.anger_reason(g.w, n)
	_check(ar.get("id", "") == "broke_lookout" and str(ar.get("slots", {}).get("block", "")) == C.block_name(t.home_block),
		"the broken Lookout's anger line names %s (%s)" % [C.block_name(t.home_block), ar])


## Michael, Nov 29: the Demon may give up a walking teammate with a Lookout ask, from day 4 in a
## 10-NPC town (day 3 in a 7-NPC one), when its good self suspects them most.
func _bus() -> void:
	var found: Dictionary = {}
	for sd in range(9300, 9400):
		for size in [10, 7]:
			if found.has(size):
				continue
			var w = _game(sd, size).w
			var demon = w.by_id[w.demon_id]
			if demon.shadow == null:
				continue
			var mate = null
			for m in w.evil_team():
				if m != demon and m.alive and VigilSuspect.walks(m) and m.home_block != demon.home_block:
					mate = m
			if mate == null:
				continue
			# The mate's block holds no other walking evil, and the Demon's good self suspects it most.
			var clear: bool = true
			for m in w.evil_team():
				if m != mate and m.alive and VigilSuspect.walks(m) and m.home_block == mate.home_block:
					clear = false
			if not clear:
				continue
			for t in w.living():
				demon.shadow.suspicion[t.id] = 0.0
			demon.shadow.suspicion[mate.id] = 0.9
			var bus_day: int = 3 if size == 7 else 4
			w.day = bus_day - 1
			var early = VigilSuspect.suspect_for(w, demon, 0.45)
			w.day = bus_day
			var late = VigilSuspect.suspect_for(w, demon, 0.45)
			_check(early != mate, "%d-NPC town: before day %d the Demon never names its teammate" % [size, bus_day])
			_check(late == mate, "%d-NPC town: from day %d it may give up a walking teammate it suspects most" % [size, bus_day])
			# A Minion never gives up a teammate.
			for t in w.living():
				if mate.shadow != null:
					mate.shadow.suspicion[t.id] = 0.0
			if mate.shadow != null:
				mate.shadow.suspicion[demon.id] = 0.9
				var m_pick = VigilSuspect.suspect_for(w, mate, 0.45)
				_check(m_pick == null or not m_pick.is_evil(), "%d-NPC town: a Minion never names a teammate" % size)
			found[size] = true
		if found.size() == 2:
			break
	_check(found.size() == 2, "found deals with a walking teammate to give up, in both town sizes")


## Steward A3: evil's Lookout ask why_for never draws from w.rng, and _request logs a lie when
## swapping in the scapegoat or citing a fabricated reason.
func _evil_ask_deterministic_and_logged() -> void:
	# The deal is found, not named (Codex on #826): a Minion with a cover mind, and two good
	# people on blocks no walking teammate lives on (suspect_for names only those), neither one
	# the Minion would shield, plus a third good person for the fabricated reading.
	var g = null
	var e = null
	var safe: Array = []
	var goods: Array = []
	for sd in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + FixtureSeeds.SEEDS_COUNT):
		g = _game(sd)
		g.w.day = 2
		e = g.w.minion()
		if e == null or e.shadow == null:
			continue
		goods = g.w.living_good()
		safe = goods.filter(func(m): return VigilSuspect.block_safe_for_evil(g.w, m.home_block) and not Burdens.shields_beloved(e, m.id))
		if safe.size() >= 2 and goods.size() >= 3:
			break
		safe = []
	if safe.size() < 2:
		_check(false, "a deal with a Minion and two safe good Lookout targets")
		return
	var w = g.w
	var real_susp = safe[0]
	var sg = safe[1]
	goods = goods.filter(func(m): return m != real_susp and m != sg)
	goods.push_front(sg)
	goods.push_front(real_susp)
	if e.shadow != null:
		for x in w.living():
			e.shadow.suspicion[x.id] = 0.0
		e.shadow.suspicion[real_susp.id] = 0.85
		e.shadow.suspicion[sg.id] = 0.5
	w.evil_plan["scapegoat"] = sg.id
	w.evil_plan["fake_sightings"][e.id + ":1"] = {"who": sg.id, "day": 1, "block": sg.home_block, "how": "window"}
	e.info_log.append({"role": "seer", "day": 1, "fake": true, "shared": true, "data": {"a": sg.id, "b": goods[2].id, "yes": true}})
	var picked = VigilSuspect.suspect_for(w, e, Tuning.Dialogue.VIGIL_SUSPECT_MIN_SUSP)
	_check(picked == sg, "evil swaps its top shadow suspect for safe scapegoat in suspect_for")
	var rng_before: int = w.rng.state
	var r1: String = VigilSuspect.why_for(w, e, sg)
	var r2: String = VigilSuspect.why_for(w, e, sg)
	var dlog_before: int = w.dlog.entries.size()
	var req: Dictionary = VigilSuspect._request(w, e, sg, "hunch")
	_check(w.rng.state == rng_before and r1 != "" and r1 == r2, "evil why_for does not draw world RNG and is stable across repeated calls")
	var added: Array = w.dlog.entries.slice(dlog_before)
	var has_lie: bool = added.any(func(x): return x["type"] == "think" and x["actor"] == e.id and bool(x["data"].get("lie", false)) and "Lookout ask" in x["reason"])
	var ask_lie: bool = added.any(func(x): return x["type"] == "think" and x["data"].get("topic", "") == "lookout_ask" and x["actor"] == e.id and bool(x["data"].get("lie", false)))
	_check(has_lie and ask_lie and req.get("suspect", "") == sg.id, "evil Lookout scapegoat/bluff-reason ask logs a lie with its reason")


## "Yes" to setting terms on a disclosure (confidence_request) only; every other draw passes through
## (Codex on #1085).
func _always(_day, _phase, _id, topic, _target, _event, draw, _count):
	return 0.0 if topic == "confidence_request" else draw

## The terms an NPC sets on a disclosure the player asked for aren't its ask (Michael, Dec 17; Codex
## on #1085): after a confidence request, an end-of-talk lookout can still come up. The player asks
## for a gift a good soul holds back on, and the draw for setting terms is steered to "yes" (#1016).
func _terms_are_not_an_ask(_sd: int) -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(gg): return {"ok": true} if gg.w.living_good().size() >= 2 else {}, 10)
	if found.is_empty():
		_check(false, "a deal with two good townsfolk for the terms case")
		return
	var g = found.g
	var w = g.w
	w.decision_draw_override = Callable(self, "_always")
	var asker = null
	for n in w.living_good():
		if n.claim_public or n == w.living_good()[-1]:
			continue
		n.trust = 0.45
		n.max_tier = 0
		_talk_to(g, n)
		g.command("ask gift")
		if g.pending_request.get("kind", "") == "confidence":
			asker = n
			break
	w.decision_draw_override = Callable()
	_check(asker != null, "a townsperson asked for their gift sets terms (keep it quiet)")
	if asker == null:
		return
	_check(not g.talk_npc_asked, "setting terms on a disclosure doesn't use up the NPC's one ask")
	g.command("yes")
	var t = w.living_good()[-1]
	w.scripted = {"lookouts": [{"day": w.day, "asker": asker.id, "suspect": t.id, "when": "end"}]}
	g.pending_request = {}
	GameConversation._maybe_lookout_ask(g, asker, "end")
	_check(g.pending_request.get("kind", "") == "lookout", "so an end-of-talk lookout can still come up after it")

