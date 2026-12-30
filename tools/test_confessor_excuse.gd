## "Perhaps the Confessor called me" and the Confessor's answer (docs/design/confessor_rework.md;
## Michael, Nov 22 and 28), and a bluffing Confessor's readings naming a place.
##   - it fits only with a Confessor on the script, for a sighting on the block of one of the
##     defender's own places, and not once the Confessor has said it called someone else that night, or somewhere else;
##   - a good soul sure it was home says it as an honest guess, after its account; one who knows
##     it was out doesn't;
##   - an evil soul seen out says it was home and blames the summons (a lie, logged);
##   - the Confessor answers: it called them, or someone else, or someone it can't name came to it
##     there, or elsewhere; a bluffing Confessor confirms a teammate, but never against its own
##     reading for that night;
##   - a bluffer's made-up readings name a place too.
##   godot --headless --path . --script res://tools/test_confessor_excuse.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const MindDefence = preload("res://sim/mind_defence.gd")
const ConfessorExcuse = preload("res://sim/confessor_excuse.gd")
const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	_fits()
	_already_said()
	_good_guess()
	_answers()
	_evil_excuse()
	_bluffer_answers()
	_bluff_places()
	print("Confessor excuse: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A deal on day 4 with nobody knowing anything, a Confessor on the script, and no burdens that
## would answer a sighting first.
func _game(sd: int):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	var w = g.w
	w.day = 4
	for n in w.npcs:
		for listener in [n, n.shadow]:
			if listener == null:
				continue
			listener.info_log = []
			listener.ledger = {}
			listener.beliefs = []
			listener.known_claims = {}
			listener.cleared = {}
			for id in listener.suspicion:
				listener.suspicion[id] = 0.1
		if n.role == "confessor":
			n.role = "clerk"
		n.secret = {}
		n.secret_mod = ""
		n.silenced = false
	if not ("confessor" in w.case_script.town):
		w.case_script.town.append("confessor")
	w.case_script.secrets = []
	# Nobody blames a Changeling for it, so the summons is the only excuse to give (test_blame_changeling has
	# the choice between them).
	for n in w.npcs:
		n.dialogue_memory["face_blamed"] = {"1": false}
	return g

func _place_of(n) -> String:
	return str(n.work) if C.LOCATIONS.has(str(n.work)) else (str(n.haunts[0]) if not n.haunts.is_empty() else "")

## A block holding none of n's places.
func _other_block(n) -> String:
	var mine: Array = [C.loc_block(str(n.work))] + n.haunts.map(func(h): return C.loc_block(str(h)))
	for b in C.BLOCKS.keys():
		if not (b in mine):
			return b
	return ""

## Each line as spoken, then its plain statement: the checks below look for the plain wording,
## which holds whichever voice says it (the voices are Herald's, Nov 29).
func _text(res: Dictionary) -> String:
	return " | ".join(PackedStringArray(res.lines.map(func(l): return "%s {%s}" % [str(l.get("text", "")), str(l.get("statement", ""))])))

func _speakers(res: Dictionary) -> Array:
	return res.lines.map(func(l): return str(l.get("speaker", "")))

func _fits() -> void:
	var g = _game(7350)
	var w = g.w
	var d = w.living_good()[0]
	var loc: String = _place_of(d)
	var blk: String = C.loc_block(loc)
	check(loc != "" and ConfessorExcuse.excuse_place(w, d, 1, blk) != "", "it fits on the block of one of the defender's places")
	check(ConfessorExcuse.excuse_place(w, d, 1, _other_block(d)) == "", "it doesn't fit on a block holding none of its places")
	check(ConfessorExcuse.excuse_place(w, d, w.day, blk) == "", "nor for a night not yet past")
	# Playtest 90470: no "the Confessor called me" once every Confessor claimant was dead by that night.
	var c = w.living_good().filter(func(m): return m != d)[0]
	c.claim_public = true
	c.claimed_role = "confessor"
	c.alive = false
	c.death_day = 1
	w.executions.append({"day": 1, "id": c.id})
	check(ConfessorExcuse.excuse_place(w, d, 1, blk) == "", "not for a night after the Confessor claimant was hanged that day")
	w.executions.pop_back()
	c.death_cause = "demon"
	check(ConfessorExcuse.excuse_place(w, d, 1, blk) != "", "but a claimant killed that night could still have called them")
	check(ConfessorExcuse.excuse_place(w, d, 2, blk) == "", "and not for a later night")
	var c2 = w.living_good().filter(func(m): return m != d and m != c)[0]
	c2.claim_public = true
	c2.claimed_role = "confessor"
	check(ConfessorExcuse.excuse_place(w, d, 2, blk) != "", "while another claimant lives, it still fits")
	c2.claim_public = false
	c2.claimed_role = ""
	c.alive = true
	c.death_day = -1
	c.claim_public = false
	c.claimed_role = ""
	w.case_script.town.erase("confessor")
	check(ConfessorExcuse.excuse_place(w, d, 1, blk) == "", "nor when no Confessor is on the script")

## A good defender sighted at its workplace's block on a night it spent at home.
func _setup_good(sd: int, was_out: bool) -> Dictionary:
	var g = _game(sd)
	var w = g.w
	var goods: Array = w.living_good()
	var d = goods[0]
	var accuser = goods[1]
	var cf = goods[2]
	d.role = "clerk"
	d.claimed_role = "clerk"
	d.claim_public = true
	var loc: String = _place_of(d)
	var blk: String = C.loc_block(loc)
	d.history[w.time_key(1, C.NIGHT)] = ("night:" + blk) if was_out else ("home:" + d.home_block)
	var spoken: Array = [{"kind": "sighting", "source": accuser.id, "subject": [d.id], "block": blk, "day": 1, "phase": C.NIGHT}]
	return {"g": g, "w": w, "d": d, "accuser": accuser, "cf": cf, "loc": loc, "blk": blk, "spoken": spoken}

func _good_guess() -> void:
	var s: Dictionary = _setup_good(7350, false)
	var res: Dictionary = Mind.defend_self(s.w, s.d, s.accuser.id, s.spoken)
	var t: String = _text(res)
	check("dispute_night" in res.moves and "perhaps the Confessor called me" in t and C.loc_name(s.loc) in t, "a good soul sure it was home guesses the Confessor called it, naming the place (%s)" % t)
	check(not ("confessor_answer" in res.moves), "with no Confessor to answer, no one answers")
	var o: Dictionary = _setup_good(7350, true)
	var res2: Dictionary = Mind.defend_self(o.w, o.d, o.accuser.id, o.spoken)
	check(not ("perhaps the Confessor called me" in _text(res2)), "one that knows it was out doesn't guess")

func _answers() -> void:
	var cases: Array = [
		["confirm", "I called"],
		["deny_other", "It was"],
		["came_here", "Someone did come to me"],
		["came_elsewhere", "Whoever came to me"],
	]
	for c in cases:
		var s: Dictionary = _setup_good(7350, false)
		var w = s.w
		var cf = s.cf
		cf.role = "confessor"
		cf.claimed_role = "confessor"
		cf.claim_public = true
		var data: Dictionary
		match c[0]:
			"confirm":
				data = {"target": s.d.id, "good": true, "loc": s.loc}
			"deny_other":
				data = {"target": s.accuser.id, "good": true, "loc": _place_of(s.accuser)}
			"came_here":
				data = {"forgot": true, "loc": s.loc}
			_:
				var far: String = ""
				for l in C.LOCATIONS.keys():
					if C.loc_block(l) != s.blk:
						far = l
						break
				data = {"forgot": true, "loc": far}
		# Told already, one that names someone or somewhere else would stop the guess (_already_said): only an untold one can still answer so.
		var told: bool = c[0] in ["confirm", "came_here"]
		cf.info_log = [{"role": "confessor", "day": 1, "data": data, "true": true, "shared": told, "text": "test"}]
		var res: Dictionary = Mind.defend_self(w, s.d, s.accuser.id, s.spoken)
		var t: String = _text(res)
		check("confessor_answer" in res.moves and cf.id in _speakers(res) and c[1] in t, "the public Confessor answers: %s (%s)" % [c[0], t])
	# Public, with that night's reading still untold: it tells it with its answer (Codex on #643).
	var u: Dictionary = _setup_good(7350, false)
	u.cf.role = "confessor"
	u.cf.claimed_role = "confessor"
	u.cf.claim_public = true
	var ue: Dictionary = {"role": "confessor", "day": 1, "data": {"target": u.d.id, "good": true, "loc": u.loc}, "true": true, "shared": false, "text": "test"}
	u.cf.info_log = [ue]
	var ures: Dictionary = Mind.defend_self(u.w, u.d, u.accuser.id, u.spoken)
	check(bool(ue.get("shared", false)) and ures.facts.any(func(f): return str(f.get("source", "")) == u.cf.id), "a public Confessor with that night's reading untold tells it with its answer")
	# Hidden, it never comes forward to deny; it may come forward to confirm.
	var denies := 0
	var confirms := 0
	var tries := 0
	var claimed_first := true
	for sd in range(7350, 7380):
		for kind in ["confirm", "deny_other"]:
			var s: Dictionary = _setup_good(sd, false)
			var cf = s.cf
			cf.role = "confessor"
			cf.claimed_role = ""
			cf.claim_public = false
			var data: Dictionary = {"target": s.d.id, "good": true, "loc": s.loc} if kind == "confirm" else {"target": s.accuser.id, "good": true, "loc": _place_of(s.accuser)}
			cf.info_log = [{"role": "confessor", "day": 1, "data": data, "true": true, "shared": false, "text": "test"}]
			var res: Dictionary = Mind.defend_self(s.w, s.d, s.accuser.id, s.spoken)
			if kind == "confirm":
				tries += 1
				if cf.id in _speakers(res):
					confirms += 1
					claimed_first = claimed_first and cf.claim_public and _text(res).find("Confessor") < _text(res).find("I called")
			elif cf.id in _speakers(res):
				denies += 1
	print("hidden Confessor: confirmed %d of %d; denied %d" % [confirms, tries, denies])
	check(denies == 0, "a hidden Confessor never comes forward just to deny")
	check(confirms > 0, "a hidden Confessor sometimes comes forward to confirm (%d of %d)" % [confirms, tries])
	check(claimed_first, "when it does, it claims the Confessor before it confirms")
	# More withholding early (Michael, Nov 29): the vouch rate by day, 40 deals each.
	var by_day: Array = []
	for day in [1, 2, 3, 4]:
		var got := 0
		for sd in range(7400, 7440):
			var s: Dictionary = _setup_good(sd, false)
			s.w.day = day
			var cf = s.cf
			cf.role = "confessor"
			cf.claimed_role = ""
			cf.claim_public = false
			cf.info_log = [{"role": "confessor", "day": 1, "data": {"target": s.d.id, "good": true, "loc": s.loc}, "true": true, "shared": false, "text": "test"}]
			var res: Dictionary = Mind.defend_self(s.w, s.d, s.accuser.id, s.spoken)
			got += int(cf.id in _speakers(res))
		by_day.append(got)
	print("hidden Confessor vouches, by day (of 40): %s" % str(by_day))
	# The first day has no past summons night, so the second is the earliest it can vouch.
	check(by_day[0] == 0 and by_day[1] <= 24 and by_day[1] < by_day[2] and by_day[2] <= by_day[3], "a hidden Confessor holds back most on the second day, less on the third, not from the fourth (%s of 40)" % str(by_day))
	# With someone else firmly on the block, the rope isn't theirs: it stays hidden more often.
	var safe := 0
	var unsafe := 0
	for sd in range(7400, 7440):
		for blocked in [false, true]:
			var s: Dictionary = _setup_good(sd, false)
			s.w.day = 2
			var cf = s.cf
			cf.role = "confessor"
			cf.claimed_role = ""
			cf.claim_public = false
			cf.info_log = [{"role": "confessor", "day": 1, "data": {"target": s.d.id, "good": true, "loc": s.loc}, "true": true, "shared": false, "text": "test"}]
			if blocked:
				var other = s.w.living().filter(func(m): return m != s.d and m != cf and m != s.accuser)[0]
				s.w.meeting["block"] = other.id
				s.w.meeting["block_count"] = s.w.vote_threshold() + 3
			var res: Dictionary = Mind.defend_self(s.w, s.d, s.accuser.id, s.spoken)
			if cf.id in _speakers(res):
				if blocked:
					safe += 1
				else:
					unsafe += 1
	print("hidden Confessor on the second day: vouches %d of 40 in danger, %d of 40 with another firmly on the block" % [unsafe, safe])
	check(safe < unsafe, "with someone else firmly on the block, a hidden Confessor comes forward less often")

## An evil defender sighted out on its own errand.
func _setup_evil(sd: int, own_place: bool) -> Dictionary:
	var g = _game(sd)
	var w = g.w
	var d = w.evil_team()[0]
	var accuser = w.living_good()[0]
	w.evil_plan["bluffs"][d.id] = "clerk"
	d.claimed_role = "clerk"
	d.claim_public = true
	var blk: String = C.loc_block(_place_of(d)) if own_place else _other_block(d)
	d.history[w.time_key(1, C.NIGHT)] = "night:" + blk
	var spoken: Array = [{"kind": "sighting", "source": accuser.id, "subject": [d.id], "block": blk, "day": 1, "phase": C.NIGHT}]
	return {"g": g, "w": w, "d": d, "accuser": accuser, "blk": blk, "spoken": spoken}

func _evil_excuse() -> void:
	var s: Dictionary = _setup_evil(7350, true)
	var res: Dictionary = Mind.defend_self(s.w, s.d, s.accuser.id, s.spoken)
	var acct: Dictionary = s.d.dialogue_memory.get("night_accounts", {}).get("1", {})
	check("summons_excuse" in res.moves and "perhaps the Confessor called me" in _text(res), "evil seen out at one of its places blames the summons (%s)" % _text(res))
	check(bool(acct.get("home", false)) and 1 in s.d.lied_nights, "its account of that night is now home, a lie it remembers")
	var heard: bool = s.w.living().any(func(l): return l != s.d and l.ledger.keys().any(func(k): return str(k).begins_with("podium:%s:" % s.d.id)))
	check(heard, "the town hears its home account (Codex on #643)")
	check(s.w.dlog.entries.any(func(e): return e.get("type", "") == "think" and e.get("actor", "") == s.d.id and bool(e.get("data", {}).get("lie", false)) and "blames the Confessor" in str(e.get("reason", ""))), "the lie is logged, with its reason")
	# Having already owned that outing, it doesn't now claim home (Codex on #643).
	var a: Dictionary = _setup_evil(7350, true)
	a.d.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "subject": [a.d.id], "home": false, "day": 1, "phase": C.NIGHT, "source": a.d.id, "block": a.blk}}
	var ares: Dictionary = Mind.defend_self(a.w, a.d, a.accuser.id, a.spoken)
	check(not ("summons_excuse" in ares.moves) and not bool(a.d.dialogue_memory["night_accounts"]["1"].get("home", true)), "having owned that outing already, it doesn't claim home now")
	var o: Dictionary = _setup_evil(7350, false)
	var res2: Dictionary = Mind.defend_self(o.w, o.d, o.accuser.id, o.spoken)
	check(not ("summons_excuse" in res2.moves), "seen elsewhere, it doesn't (no summons meets there)")
	var n: Dictionary = _setup_evil(7350, true)
	n.w.case_script.town.erase("confessor")
	var res3: Dictionary = Mind.defend_self(n.w, n.d, n.accuser.id, n.spoken)
	check(not ("summons_excuse" in res3.moves), "with no Confessor on the script, it doesn't")
	# Steward A5: a non-walking evil NPC genuinely summoned (history says "home:") offers the honest
	# Confessor guess instead of evil_excuse, without logging a lie or appending lied_nights.
	# The deal is found, not named (Codex on #826): any with a Confessor on the script and an evil
	# defender with a place of its own that night.
	var h_ev: Dictionary = {}
	for sd in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + FixtureSeeds.SEEDS_COUNT):
		var cand: Dictionary = _setup_evil(sd, true)
		if "confessor" in cand.w.case_script.town and cand.blk != "":
			h_ev = cand
			break
	if h_ev.is_empty():
		check(false, "a deal with a Confessor on the script")
		return
	h_ev.d.history[h_ev.w.time_key(1, C.NIGHT)] = "home:" + h_ev.d.home_block
	var h_log_before: int = h_ev.w.dlog.entries.size()
	var h_res: Dictionary = Mind.defend_self(h_ev.w, h_ev.d, h_ev.accuser.id, h_ev.spoken)
	var h_summons_lied: bool = h_ev.w.dlog.entries.slice(h_log_before).any(func(x): return x["type"] == "think" and x["actor"] == h_ev.d.id and bool(x["data"].get("lie", false)) and "blames the Confessor" in str(x.get("reason", "")))
	check(not ("summons_excuse" in h_res.moves) and "dispute_night" in h_res.moves and "perhaps the Confessor called me" in _text(h_res) and not (1 in h_ev.d.lied_nights) and not h_summons_lied, "summoned non-walking evil takes honest Confessor guess without logging a summons lie")

## The first deal, by setup alone, that a bluffing Confessor's answers can be tried on: a Confessor on the
## script, a defender (evil or good) with a place of their own, and two evil. -1 if none (Codex on #1389).
func _deal_for(evil: bool) -> int:
	for sd in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + FixtureSeeds.SEEDS_COUNT):
		var c: Dictionary = _setup_evil(sd, true) if evil else _setup_good(sd, false)
		if "confessor" in c.w.case_script.town and _place_of(c.d) != "" and _place_of(c.accuser) != "" and c.w.evil_team().size() >= 2:
			return sd
	return -1

func _bluffer_answers() -> void:
	# A teammate claiming the Confessor confirms the evil defender's excuse.
	var sd_ev: int = _deal_for(true)
	var sd_good: int = _deal_for(false)
	if sd_ev < 0 or sd_good < 0:
		check(false, "deals with a Confessor on the script, a pair of evil and a defender with a place of their own")
		return
	var s: Dictionary = _setup_evil(sd_ev, true)
	var w = s.w
	var mates: Array = w.evil_team().filter(func(e): return e != s.d)
	var b = mates[0]
	w.evil_plan["bluffs"][b.id] = "confessor"
	b.claimed_role = "confessor"
	b.claim_public = true
	b.info_log = [{"role": "confessor", "day": 1, "fake": true, "shared": true, "data": {"target": s.d.id, "good": true, "loc": _place_of(s.d)}, "text": "test"}]
	var res: Dictionary = Mind.defend_self(w, s.d, s.accuser.id, s.spoken)
	check(b.id in _speakers(res) and "I called" in _text(res), "a bluffing Confessor confirms a teammate's excuse (%s)" % _text(res))
	# Its reading for that night says otherwise (it named someone else, or forgot who came): it says
	# nothing, rather than contradict itself (found checking docs/roles/confessor.md, #1387).
	for kind in ["another", "forgot"]:
		var c: Dictionary = _setup_evil(sd_ev, true)
		var cb = c.w.evil_team().filter(func(e): return e != c.d)[0]
		c.w.evil_plan["bluffs"][cb.id] = "confessor"
		cb.claimed_role = "confessor"
		cb.claim_public = true
		var told: Dictionary = {"target": c.accuser.id, "good": true, "loc": _place_of(c.accuser)} if kind == "another" else {"forgot": true, "loc": _place_of(c.d)}
		# Made up and not told yet, and the two haven't talked since: otherwise the excuse isn't offered at all (_already_said).
		c.d.talked_with.erase(cb.id)
		cb.info_log = [{"role": "confessor", "day": 1, "fake": true, "shared": false, "data": told, "text": "test"}]
		var cres: Dictionary = Mind.defend_self(c.w, c.d, c.accuser.id, c.spoken)
		check("summons_excuse" in cres.moves and not (cb.id in _speakers(cres)), "a bluffing Confessor whose reading that night says otherwise (%s) doesn't confirm a teammate (%s)" % [kind, _text(cres)])
	# Against a good soul's excuse, it says it called someone else.
	var g: Dictionary = _setup_good(sd_good, false)
	var w2 = g.w
	var b2 = w2.evil_team()[0]
	w2.evil_plan["bluffs"][b2.id] = "confessor"
	b2.claimed_role = "confessor"
	b2.claim_public = true
	b2.info_log = [{"role": "confessor", "day": 1, "fake": true, "shared": false, "data": {"target": g.accuser.id, "good": true, "loc": _place_of(g.accuser)}, "text": "test"}]
	var res2: Dictionary = Mind.defend_self(w2, g.d, g.accuser.id, g.spoken)
	check(b2.id in _speakers(res2) and "It was" in _text(res2), "against a good soul's excuse it names another (%s)" % _text(res2))
	# Having "forgotten" who came to that very place, it says someone did, as a real one would; it
	# doesn't say they went elsewhere (same source).
	var h: Dictionary = _setup_good(sd_good, false)
	var b3 = h.w.evil_team()[0]
	h.w.evil_plan["bluffs"][b3.id] = "confessor"
	b3.claimed_role = "confessor"
	b3.claim_public = true
	b3.info_log = [{"role": "confessor", "day": 1, "fake": true, "shared": true, "data": {"forgot": true, "loc": h.loc}, "text": "test"}]
	var res3: Dictionary = Mind.defend_self(h.w, h.d, h.accuser.id, h.spoken)
	check(b3.id in _speakers(res3) and "Someone did come" in _text(res3) and not ("not there" in _text(res3)), "with a forgotten visitor at that very place, it says someone came there (%s)" % _text(res3))

func _bluff_places() -> void:
	var ok := true
	var n_cases := 0
	for sd in range(7400, 7440):
		var g = _game(sd)
		var w = g.w
		var b = w.evil_team()[0]
		w.evil_plan["bluffs"][b.id] = "confessor"
		var s: String = str(w.evil_plan.get("scapegoat", ""))
		var gen: Dictionary = C.role_def("confessor").generate_bluff_reading(w, b, w.evil_plan, s, null, [])
		if gen.is_empty():
			continue
		n_cases += 1
		var data: Dictionary = gen["entry"]["data"]
		var placed = w.by_id.get(str(data.get("target", s)))
		var loc: String = str(data.get("loc", ""))
		var places: Array = ([str(placed.work)] + placed.haunts.map(func(h): return str(h))) if placed != null else []
		ok = ok and (placed == null or loc in places) and (loc == "" or C.loc_name(loc) in str(gen["entry"]["text"]))
	check(n_cases >= 20 and ok, "a bluffer's made-up reading names one of the named soul's places, or the scapegoat's (%d cases)" % n_cases)

## Not once the Confessor has told the town it called someone else that night (Michael, Dec 30; playtest 57096: Lian had called Edda, and Finnegan blamed a
## summons for the same night). Who claims, what they said and what anyone thinks of them are placed.
func _already_said() -> void:
	const Doubt = preload("res://workshop/own_gift_doubt.gd")
	var w = _game(FixtureSeeds.SEEDS_FROM).w
	if not "confessor" in w.case_script.town:
		w.case_script.town.append("confessor")   # as _fits has it on the script
	for m in w.npcs:
		m.claim_public = false
		m.claimed_role = ""
	w.evil_plan["bluffs"] = {}
	var goods: Array = w.living_good()
	var d = goods.filter(func(n): return C.LOCATIONS.has(str(n.work)))[0]
	var c = goods.filter(func(n): return n != d)[0]
	var c2 = goods.filter(func(n): return n != d and n != c)[0]
	var other = goods.filter(func(n): return not n in [d, c, c2])[0]
	var loc: String = str(d.work)
	var blk: String = C.loc_block(loc)
	var elsewhere: String = C.LOCATIONS.keys().filter(func(l): return C.loc_block(l) != blk)[0]
	var fits := func(who = d) -> bool: return ConfessorExcuse.excuse_place(w, who, 1, blk) != ""
	var says := func(who, data: Dictionary, shared: bool = true) -> void:
		who.info_log = [{"role": "confessor", "day": 1, "shared": shared, "text": "test", "data": data}]
	var claims := func(who) -> void: FixtureSeeds.inject_claim(who, "confessor", true, "only that it claims to be the Confessor matters")
	claims.call(c)
	check(fits.call(), "a Confessor who hasn't told of that night: it still may have called them")
	says.call(c, {"target": other.id, "good": true, "loc": elsewhere}, false)
	check(fits.call(), "nor does what it has kept to itself stop them")
	says.call(c, {"target": other.id, "good": true, "loc": elsewhere})
	check(not fits.call(), "it has told the town it called someone else: no")
	c.info_log[0]["day"] = 2
	check(fits.call(), "on another night, that says nothing")
	c.info_log[0]["day"] = 1
	c.info_log[0]["disowned"] = true
	check(fits.call(), "nor once it has taken that back")
	says.call(c, {"target": d.id, "good": true, "loc": loc})
	check(fits.call(), "it called them, there: yes")
	says.call(c, {"forgot": true, "loc": elsewhere})
	check(not fits.call(), "it forgot who came, somewhere else: no")
	says.call(c, {"forgot": true, "loc": loc})
	check(fits.call(), "it forgot who came, at one of their own places: yes")
	says.call(c, {"target": other.id, "good": true, "loc": elsewhere})
	claims.call(c2)
	check(fits.call(), "a second Confessor who hasn't spoken of that night may be the real one")
	says.call(c2, {"target": other.id, "good": true, "loc": elsewhere})
	check(not fits.call(), "both have ruled it out: no")
	Doubt.stage(d, {}, {}, [], {})
	d.get_meta(Doubt.META).posterior[c.id] = 0.9
	d.get_meta(Doubt.META).posterior[c2.id] = 0.9
	check(fits.call(), "someone who takes them for liars isn't bound by their word")
	# Evil, and what a teammate has made up.
	for m in [c, c2]:
		m.claim_public = false
		m.claimed_role = ""
		m.info_log = []
	var e = w.evil_team()[0]
	var mate = w.evil_team()[1]
	e.work = loc
	w.evil_plan["bluffs"] = {mate.id: "confessor"}
	says.call(mate, {"target": other.id, "good": true, "loc": elsewhere}, false)
	e.talked_with.erase(mate.id)
	check(fits.call(e), "evil who hasn't talked with a bluffing teammate since doesn't know")
	e.talked_with[mate.id] = 2
	check(not fits.call(e), "one who has keeps clear of its story, told or not")
	e.talked_with.erase(mate.id)
	claims.call(mate)
	mate.info_log[0]["shared"] = true
	check(not fits.call(e), "and of one the town has heard, like anyone")
