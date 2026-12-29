## "I saw my own face" (Michael, Dec 22): meeting the Changeling in one's own stolen face, telling of it, and
## evil's made-up one. The judge's side is test_own_face_judge's.
##   godot --headless --path . --script res://tools/test_own_face.gd
extends SceneTree

const Mind = preload("res://sim/mind.gd")
const OwnFace = preload("res://sim/own_face.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_night()
	_watch()
	_telling()
	_answer()
	_on_trial()
	_fake()
	_not_a_liar()
	print("Own face: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A real 10-NPC deal with a Changeling dealt (or only on the script), a living good soul `n` living off the
## Changeling's block with no secret or walking gift, and a Night Watch when `watch`.
func _deal(dealt: bool, watch: bool = false) -> Dictionary:
	var f: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var cl = w.living_with_role("changeling")
		if not ("changeling" in w.case_script.minions) or (cl != null) != dealt or (watch and w.living_with_role("nightwatch") == null):
			return {}
		var pool: Array = w.living_good().filter(func(m): return m.secret.is_empty() and m.secret_mod == "" and not C.ROLES[m.role].get("night_walk", false) and m.role != "monitor" and (cl == null or m.home_block != cl.home_block))
		return {} if pool.is_empty() else {"n": pool[0], "cl": cl, "nw": w.living_with_role("nightwatch")}, 10)
	check(not f.is_empty(), "found a deal (%s)" % ("Changeling dealt" if dealt else "Changeling only on the script"))
	if not f.is_empty():
		f["w"] = f.g.w
	return f

func _own(n) -> Array:
	return n.beliefs.filter(func(b): return str(b.get("kind", "")) == "own_face")

func _night() -> void:
	var f: Dictionary = _deal(true)
	if f.is_empty():
		return
	var w = f.w
	var met: int = 0
	var other: int = 0
	for day in range(1, 41):
		w.day = day  # its draw is seeded by the night
		for x in w.npcs:
			x.beliefs = []
		w._night_movement("", "", null, "")
		w.changeling_face = f.n.id  # the face is its choice; whose is set here
		f.n.out_last_night = false
		w._night_sightings()
		met += _own(f.n).size()
		for x in w.npcs:
			if x != f.n:
				other += _own(x).size()
		if _own(f.n).size() == 1:
			var b: Dictionary = _own(f.n)[0]
			check(b.block == f.n.home_block and b.how == "window" and b.day == day, "seen from its own window that night") if met == 1 else null
	check(met > 0 and met < 40, "at home, it sometimes meets its own face (%d of 40 nights)" % met)
	check(other == 0, "nobody else does")

func _watch() -> void:
	var f: Dictionary = _deal(true, true)
	if f.is_empty():
		return
	var w = f.w
	var nw = f.nw
	w.day = 1
	var blk: String = C.BLOCKS.keys().filter(func(b): return b != f.cl.home_block)[0]
	w.night_walkers = [{"id": f.cl.id, "block": blk, "path": C.BLOCKS.keys()}]
	w.changeling_id = f.cl.id
	w.changeling_face = nw.id
	nw.poisoned = false
	nw.beliefs = []
	var def = C.role_def("nightwatch")
	var st = w.storyteller
	st.mode = "auto"
	st.lean = st.GOOD
	# Its own face is the night's one report (Michael, Dec 28).
	var rd: Dictionary = def.generate_reading(w, nw, {"watch_block": blk}, Mind)
	check(rd.data == {"block": blk, "own_face": true} and rd["true"] and _own(nw).size() == 1 and _own(nw)[0].how == "watch", "a Night Watch who meets its own face reports that, and names nobody (%s)" % rd.text)
	# Injected: who else walked there, and where the kill was.
	var good = w.living_good().filter(func(m): return m != nw)[0]
	w.night_walkers.append({"id": good.id, "block": blk, "path": [blk]})
	nw.beliefs = []
	check(def.generate_reading(w, nw, {"watch_block": blk}, Mind).data.has("own_face"), "ahead of someone good out there")
	w.night_walkers.append({"id": w.demon_id, "block": blk, "path": [blk]})
	nw.beliefs = []
	var at_kill: Dictionary = def.generate_reading(w, nw, {"watch_block": blk}, Mind)
	check(at_kill.data.get("out", false) and w.by_id[at_kill.data.who].is_evil() and _own(nw).is_empty(), "but not of someone evil out at the murder, and then it says nothing of its face (%s)" % at_kill.text)
	w.night_walkers.pop_back()
	st.lean = st.EVIL
	var kinds: Dictionary = {}
	for i in range(40):
		nw.beliefs = []
		kinds["own" if def.generate_reading(w, nw, {"watch_block": blk}, Mind).data.has("own_face") else "name"] = true
	check(kinds.size() == 2, "leaning evil, it's one sighting among the rest (%s)" % str(kinds.keys()))
	st.lean = st.GOOD
	nw.poisoned = true
	nw.beliefs = []
	check(nw.gift_broken() and range(20).all(func(_i): return not def.generate_reading(w, nw, {"watch_block": blk}, Mind).data.has("own_face")) and _own(nw).is_empty(), "a broken Night Watch never reports it")
	nw.poisoned = false
	# In the street on its round it doesn't meet its face a second way: that's the gift's to say.
	w.night_walkers = [{"id": f.cl.id, "block": blk, "path": C.BLOCKS.keys()}]
	nw.out_last_night = true
	nw.night_block = blk
	for d in range(1, 41):
		w.day = d
		w._night_sightings()
	check(_own(nw).is_empty(), "nor does it glimpse its own face besides its report")
	# Telling of it.
	w.day = 1
	nw.beliefs = []
	rd = def.generate_reading(w, nw, {"watch_block": blk}, Mind)
	nw.info_log = [{"role": "nightwatch", "day": 1, "data": rd.data, "text": rd.text, "true": true, "shared": false}]
	nw.history[w.time_key(1, C.NIGHT)] = "night:" + blk
	w.day = 2
	var lines: Array = []
	var facts: Array = []
	OwnFace.tell_town(w, nw, lines, facts)
	check(lines.is_empty() and facts.is_empty(), "with its gift unclaimed, it says nothing before the town")
	check(not OwnFace.answer(w, nw, 1, "", false, [], []), "nor in private, while its report is untold")
	nw.claimed_role = "nightwatch"
	var asked: Dictionary = Mind.answer_night(w, nw, 1)
	check(not asked.facts.any(func(x): return x.kind == "own_face") and not "Changeling" in str(asked.lines), "asked about that night, it holds its report back without giving it away")
	var told: Array = Mind.info_lines(w, nw, nw.info_log, "player")
	check(told.size() == 1 and "Changeling" in str(told[0].text), "told, it's in its own words (%s)" % str(told[0].text))
	check(load("res://sim/roles/psychologist.gd").companion_facts(w, nw, nw.info_log[0]).map(func(x): return x.kind) == ["own_face"], "and the Changeling's card goes with it")
	Seeds.inject_claim(nw, "nightwatch")
	Mind._public_disclosure(w, nw, lines, facts)
	check(facts.filter(func(x): return x.kind == "own_face").size() == 1 and facts.filter(func(x): return x.kind == "info").size() == 1, "before the town, one report and one card for the face")
	check(str(lines.map(func(l): return l.text)).count("Changeling") == 1, "said once (%s)" % str(lines.map(func(l): return l.text)))
	var knows: Array = w.living_good().filter(func(o): return o != nw and o.ledger.keys().any(func(k): return str(k).begins_with("podium:%s:" % nw.id)))
	check(knows.size() == w.living_good().size() - 1, "and everyone weighs it")
	check(def.may_tell_sighting(nw, {"day": 1, "who": good.id, "block": blk}, Mind), "the report denies nobody")

func _belief(n, nd: int, how: String, block: String) -> Dictionary:
	return {"kind": "own_face", "who": n.id, "loc": "", "block": block, "day": nd, "phase": C.NIGHT, "how": how}

func _telling() -> void:
	var f: Dictionary = _deal(true)
	if f.is_empty():
		return
	var w = f.w
	var n = f.n
	w.day = 2
	n.beliefs = [_belief(n, 1, "window", n.home_block)]
	n.history[w.time_key(1, C.NIGHT)] = "home:" + n.home_block
	var lines: Array = []
	var facts: Array = []
	OwnFace.tell_town(w, n, lines, facts)
	check(lines.size() == 1 and facts.size() == 1 and facts[0].kind == "own_face" and bool(facts[0].get("public", false)), "seen from the window, it's told at the next meeting (%s)" % str(lines.map(func(l): return l.text)))
	var deaf: Array = w.living().filter(func(o): return o != n and not [o, o.shadow].any(func(m): return m != null and m.ledger.keys().any(func(k): return str(k).begins_with("podium:%s:" % n.id))))
	check(deaf.is_empty(), "everyone hears it, evil through its good self (%s)" % str(deaf.map(func(o): return o.id)))
	OwnFace.tell_town(w, n, lines, facts)
	check(lines.size() == 1, "once")
	# Out of doors: only once the walk is owned.
	var blk: String = C.BLOCKS.keys().filter(func(b): return b != n.home_block)[0]
	n.beliefs = [_belief(n, 1, "street", blk)]
	n.told_to = {}
	n.history[w.time_key(1, C.NIGHT)] = "night:" + blk
	var l2: Array = []
	OwnFace.tell_town(w, n, l2, [])
	check(l2.is_empty(), "met out of doors, it isn't told before the walk is owned")
	var l3: Array = []
	var f3: Array = []
	check(OwnFace.answer(w, n, 1, blk, false, l3, f3) and l3.size() == 1 and f3[0].kind == "own_face", "asked in private, owning the walk, it tells")
	check(not OwnFace.answer(w, n, 1, n.home_block, false, [], []), "but not while saying it was home")

## Reported seen out that night, it answers with what it saw, every time, before the town and in private.
func _answer() -> void:
	const Confront = preload("res://sim/confront.gd")
	var f: Dictionary = _deal(true)
	if f.is_empty():
		return
	var w = f.w
	var n = f.n
	w.day = 2
	n.beliefs = [_belief(n, 1, "window", n.home_block)]
	n.history[w.time_key(1, C.NIGHT)] = "home:" + n.home_block
	n.dialogue_memory["face_blamed"] = {"1": false}  # even having answered otherwise before
	var blk: String = C.BLOCKS.keys().filter(func(b): return b != n.home_block)[0]
	for public in [true, false]:
		var a: Dictionary = Confront.town_blames_face(w, n, 1, blk, "x") if public else Confront.sighting(w, n, 1, blk, "x", "x")
		check("I saw it wearing my face" in str(a.get("statement", a.get("text", ""))), "seen out that night, it says it saw the Changeling (%s)" % ("before the town" if public else "in private"))
	var lines: Array = []
	var facts: Array = []
	OwnFace.tell_town(w, n, lines, facts)
	check(lines.is_empty() and facts.size() == 1, "and its telling then adds the card without saying it twice")
	check(Confront.town_blames_face(w, n, 0, blk, "x").is_empty() or Confront._settled(n, 0), "another night's sighting is still only a guess")

## On trial its turn to speak may be past, and it may hang: once it owns the walk there, it tells at once (Codex on #1340).
func _on_trial() -> void:
	var f: Dictionary = _deal(true)
	if f.is_empty():
		return
	var w = f.w
	var n = f.n
	w.day = 2
	var blk: String = C.BLOCKS.keys().filter(func(b): return b != n.home_block)[0]
	n.beliefs = [_belief(n, 1, "street", blk)]
	n.history[w.time_key(1, C.NIGHT)] = "night:" + blk
	var r: Dictionary = preload("res://sim/mind_podium.gd").press_night(w, n, 1, true, true)
	OwnFace.tell_now(w, n, r.lines, r.facts)
	check(r.outcome == "admitted" and r.facts.filter(func(x): return x.kind == "own_face").size() == 1 and "my own face" in str(r.lines.back().get("statement", r.lines.back().text)), "owning the walk on trial, it says it met its own face (%s)" % str(r.lines.map(func(l): return l.text)))
	# Evil hears through its good self.
	check(w.living().all(func(o): return o == n or [o, o.shadow].any(func(m): return m != null and m.ledger.keys().filter(func(k): return str(m.ledger[k].get("meta", {}).get("podium", "")) == "own_face").size() == 1)), "and everyone hears it, once")
	var again: Dictionary = preload("res://sim/mind_podium.gd").press_night(w, n, 1, true, true)
	OwnFace.tell_now(w, n, again.lines, again.facts)
	check(not again.facts.any(func(x): return x.kind == "own_face"), "but not a second time")
	# Owned only in private, or kept to itself, it stays untold.
	n.told_to = {}
	n.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "home": false, "block": blk, "day": 1, "source": n.id}}
	var l1: Array = []
	OwnFace.tell_now(w, n, l1, [])
	check(l1.is_empty(), "having owned the walk only in private, it says nothing before the town")
	n.told_to = {}
	n.dialogue_memory["night_accounts"] = {"1": {"kind": "refusal", "day": 1, "source": n.id}}
	var l2: Array = []
	OwnFace.tell_now(w, n, l2, [])
	check(l2.is_empty(), "still refusing to say where it was, it doesn't")
	# Its answer to a sighting in its defence puts the card on record then too, though its turn is past.
	n.told_to = {}
	n.beliefs = [_belief(n, 1, "window", n.home_block)]
	n.history[w.time_key(1, C.NIGHT)] = "home:" + n.home_block
	n.dialogue_memory["night_accounts"] = {}
	var wit = w.living_good().filter(func(o): return o != n)[0]
	var df: Dictionary = Mind.defend_self(w, n, wit.id, [{"kind": "sighting", "source": wit.id, "subject": [n.id], "block": blk, "day": 1, "phase": C.NIGHT}])
	check(df.lines.filter(func(l): return "my own face" in str(l.get("statement", l.text)) or "wearing my face" in str(l.get("statement", l.text))).size() == 1, "and says it once")
	check(df.facts.filter(func(x): return x.kind == "own_face").size() == 1, "defending against a sighting with it, the card goes on record (%s)" % str(df.lines.map(func(l): return l.text)))

func _fake() -> void:
	var f: Dictionary = _deal(false)
	if f.is_empty():
		return
	var w = f.w
	w.day = 2
	var ev = w.evil_team().filter(func(m): return not C.ROLES.get(str(w.evil_plan["bluffs"].get(m.id, "")), {}).get("night_walk", false) and str(w.evil_plan["bluffs"].get(m.id, "")) != "monitor")
	if ev.is_empty():
		check(false, "an evil soul with a bluff that stays home")
		return
	var d = ev[0]
	d.beliefs = []
	d.history[w.time_key(1, C.NIGHT)] = "night:" + C.BLOCKS.keys().filter(func(b): return b != d.home_block)[0]
	check(OwnFace.fake_pays(w, d, 1), "evil that was out on its work, with no Changeling of its own, could say it")
	var home: String = str(d.history[w.time_key(1, C.NIGHT)])
	d.history[w.time_key(1, C.NIGHT)] = "home:" + d.home_block
	check(not OwnFace.fake_pays(w, d, 1), "not on a night it stayed home")
	d.history[w.time_key(1, C.NIGHT)] = home
	var mate = w.evil_team().filter(func(m): return m != d)[0]
	var was: String = mate.role
	mate.role = "changeling"
	check(not OwnFace.fake_pays(w, d, 1), "never with a Changeling of its own alive")
	mate.role = was
	w.case_script.minions.erase("changeling")
	check(not OwnFace.fake_pays(w, d, 1), "nor with none on the script")
	w.case_script.minions.append("changeling")
	var roll := {"v": Tuning.Evil.OWN_FACE_FAKE_CHANCE + 0.01}
	w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, dr, _size): return roll.v if topic == "own_face_fake" else dr
	var lines: Array = []
	var facts: Array = []
	OwnFace.tell_town(w, d, lines, facts)
	check(lines.is_empty(), "three nights in four it doesn't")
	roll.v = Tuning.Evil.OWN_FACE_FAKE_CHANCE - 0.01
	OwnFace.tell_town(w, d, lines, facts)
	check(lines.size() == 1 and facts[0].block == d.home_block, "one in four it does, from its own window")
	check(w.dlog.entries.any(func(e): return e.get("type", "") == "think" and e.get("actor", "") == d.id and bool(e.get("data", {}).get("lie", false)) and str(e.data.get("use", "")) == "own_face" and e.data.has("reported")), "a logged lie, with whether it had been reported out")
	check(load("res://sim/mind_meeting.gd").says_home(w, d, 1), "and it says it was home that night from then on")
	d.beliefs = []
	d.told_to = {}
	w.day = 3
	d.history[w.time_key(2, C.NIGHT)] = home
	var again: Array = []
	OwnFace.tell_town(w, d, again, [])
	check(again.is_empty(), "once a game")

## Someone who met their own face doesn't take a report of it for a lie (Michael, Dec 26; playtest 70821: Edda and Agnes). Placed: the meeting of it, that
## they were home, and a teller at whom they'd surely set a stolen face aside (as sure of themselves and as little trusting as can be).
func _not_a_liar() -> void:
	const LieGuilt = preload("res://sim/lie_guilt.gd")
	const Social = preload("res://sim/social.gd")
	var f: Dictionary = _deal(true)
	if f.is_empty():
		return
	var w = f.w
	var n = f.n
	var teller = w.living_good().filter(func(m): return m != n)[0]
	w.day = 3
	for nd in [1, 2]:
		n.history[w.time_key(nd, C.NIGHT)] = "home:" + n.home_block
	n.traits["confidence"] = 1.0
	n.npc_trust[teller.id] = 0.3
	n.beliefs = [_belief(n, 1, "window", n.home_block)]
	var other: String = C.BLOCKS.keys().filter(func(b): return b != n.home_block)[0]
	check(not Social.caught_lying(w, n, teller.id, "sighting", {"day": 1, "block": other}) and is_equal_approx(n.npc_trust[teller.id], 0.3), "having met its own face, it thinks no worse of someone who saw it out that night, on whatever block")
	check(not Social.caught_lying(w, n, teller.id, "sighting", {"day": 1, "block": other, "watch": true}) and LieGuilt.guilt(w, n, teller.id, {"kind": "nightwatch", "night": 1, "block": other}) < 0.0, "nor of a watch's report of it")
	check(Social.caught_lying(w, n, teller.id, "sighting", {"day": 2, "block": other}) and n.npc_trust[teller.id] < 0.3, "another night it's a lie as before")
	# Someone who never met it still goes by the roll (Michael, Dec 6 and 7).
	n.beliefs = []
	n.npc_trust[teller.id] = 0.3
	check(Social.caught_lying(w, n, teller.id, "sighting", {"day": 1, "block": other}) and n.npc_trust[teller.id] < 0.3, "and so it is to someone who never met it")
	# Evil's made-up meeting: once the town has been told of it.
	var e = w.evil_team().filter(func(m): return m.role != "changeling")[0]
	var b: Dictionary = _belief(e, 1, "window", e.home_block)
	b["fake"] = true
	e.beliefs = [b]
	check(not LieGuilt.met_own_face(e, 1), "evil's made-up meeting counts for nothing while it's untold")
	e.told_to["town|own_face:1"] = true
	check(LieGuilt.met_own_face(e, 1) and LieGuilt.guilt(w, e, teller.id, {"kind": "sighting", "night": 1, "block": other}) < 0.0, "told to the town, it calls nobody who saw it that night a liar")
