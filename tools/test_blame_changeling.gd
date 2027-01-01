## Blaming a Changeling in public for being seen out at night (Michael, Dec 22): denying a townsperson's
## sighting at the meeting, and defending against one when nominated.
##   - good and evil alike, when they say they were home; for evil that was out, a logged lie;
##   - only with a Changeling on the script, on a night with no toll they know of, and not once they really
##     know the Changeling was dead by then (the same in private);
##   - never against the player's own lookout;
##   - speech only: a plain denial's relief, and the witness isn't called a liar for that night too;
##   - the answer for a night, once given, stays the answer.
##   godot --headless --path . --script res://tools/test_blame_changeling.gd
extends SceneTree

const Mind = preload("res://sim/mind.gd")
const MM = preload("res://sim/mind_meeting.gd")
const Confront = preload("res://sim/confront.gd")
const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

const PLAIN: String = "Could something have worn my face"

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _text(lines: Array) -> String:
	return " | ".join(PackedStringArray(lines.map(func(l): return "%s {%s}" % [str(l.get("text", "")), str(l.get("statement", ""))])))

## A real deal with a Changeling on the script and no Confessor (its excuse is test_confessor_excuse's), on
## day 3. The defender `d` (good: home on night 1, no secret or walking gift; evil: out that night, which is
## set by hand, as an errand of its own would) is seen out on night 1 by a good townsperson. A Changeling in
## d's face gives a good soul exactly that sighting. `holders`: gifts and evil roles someone else must really hold.
var _from: Dictionary = {}  # where each kind's deal was found: searched once, then dealt afresh

func _scene(evil: bool, holders: Array = []) -> Dictionary:
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		if not ("changeling" in w.case_script.minions) or "confessor" in w.case_script.town:
			return {}
		if holders.any(func(r): return w.living_with_role(r) == null):
			return {}
		var pool: Array = w.evil_team().filter(func(n): return n.role != "changeling") if evil else w.living_good().filter(func(n): return n.secret.is_empty() and n.secret_mod == "")
		pool = pool.filter(func(n): return not C.ROLES.get(str(w.evil_plan["bluffs"].get(n.id, "")) if evil else n.role, {}).get("night_walk", false))
		pool = pool.filter(func(n): return not (n.role in holders))
		if pool.is_empty():
			return {}
		return {"d": pool[0]}, 10, _from.get(str([evil, holders]), FixtureSeeds.SEEDS_FROM))
	_from[str([evil, holders])] = f["seed"]
	var w = f.g.w
	var d = f.d
	w.day = 3
	var blk: String = "docks" if d.home_block != "docks" else "square"
	d.history[w.time_key(1, C.NIGHT)] = ("night:" + blk) if evil else ("home:" + d.home_block)
	var wit = w.living_good().filter(func(n): return n != d)[0]
	f.merge({"w": w, "blk": blk, "wit": wit, "spoken": [{"kind": "sighting", "source": wit.id, "subject": [d.id], "block": blk, "day": 1, "phase": C.NIGHT}]})
	return f

func _defend(s: Dictionary) -> Dictionary:
	return Mind.defend_self(s.w, s.d, s.wit.id, s.spoken)

func _rebut(s: Dictionary) -> Dictionary:
	var st: Dictionary = {"rebut": {s.d.id: [{"liar": s.wit.id, "night": 1, "block": s.blk}]}}
	var lines: Array = []
	var facts: Array = []
	MM._rebut_lies(s.w, st, s.d, lines, facts)
	return {"lines": lines, "facts": facts}

func _settle(s: Dictionary, blames: bool) -> void:
	s.d.dialogue_memory["face_blamed"] = {"1": blames}

func _lie_logged(s: Dictionary) -> bool:
	return s.w.dlog.entries.any(func(e): return e.get("type", "") == "think" and e.get("actor", "") == s.d.id and bool(e.get("data", {}).get("lie", false)) and "blames the Changeling" in str(e.get("reason", "")))

func _init() -> void:
	_draws()
	_defence()
	_night_watch()
	_meeting()
	_gates()
	_again()
	print("Blame a Changeling: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## An even draw: over ten nights for each of several souls, both answers come up, for good and for evil.
func _draws() -> void:
	for evil in [false, true]:
		var s: Dictionary = _scene(evil)
		s.w.day = 12
		var said: int = 0
		var asked: int = 0
		for n in (s.w.evil_team() if evil else s.w.living_good()):
			for nd in range(1, 11):
				asked += 1
				if not Confront.town_blames_face(s.w, n, nd, s.blk, s.wit.name).is_empty():
					said += 1
		check(asked >= 20 and said >= asked * 0.25 and said <= asked * 0.75, "%s blames a stolen face about half the time it could (%d of %d)" % ["evil" if evil else "good", said, asked])

func _defence() -> void:
	for evil in [false, true]:
		var who: String = "evil" if evil else "a good soul"
		var s: Dictionary = _scene(evil)
		_settle(s, true)
		var r: Dictionary = _defend(s)
		check(PLAIN in _text(r.lines) and "dispute_night" in r.moves, "%s seen out says something wore its face (%s)" % [who, _text(r.lines)])
		check(not ("lying" in r.moves) and not ("misled" in r.moves), "%s doesn't also call the witness wrong (%s)" % [who, str(r.moves)])
		check(r.facts.any(func(f): return f.get("kind", "") == "alibi" and bool(f.get("home", false)) and int(f.get("day", -1)) == 1), "%s tells the town it was home" % who)
		check(not r.facts.any(func(f): return "face" in str(f.get("text", ""))), "%s gives no card for the guess" % who)
		var acct: Dictionary = s.d.dialogue_memory.get("night_accounts", {}).get("1", {})
		check(bool(acct.get("home", false)), "home is now %s's account of that night" % who)
		check(_lie_logged(s) == evil and (1 in s.d.lied_nights) == evil, "a logged lie for evil, an honest guess for good (%s)" % who)
		var t: Dictionary = _scene(evil)
		_settle(t, false)
		check(not (PLAIN in _text(_defend(t).lines)), "%s that answered otherwise before doesn't change its story" % who)
		# The player's own lookout saw it too: a stolen face can't fool that.
		var p: Dictionary = _scene(evil)
		_settle(p, true)
		p.spoken.append({"kind": "sighting", "source": "player", "subject": [p.d.id], "block": p.blk, "day": 1, "phase": C.NIGHT})
		check(not (PLAIN in _text(_defend(p).lines)), "%s never says it against the player's own lookout" % who)
	var o: Dictionary = _scene(true)
	_settle(o, true)
	o.d.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "subject": [o.d.id], "home": false, "day": 1, "phase": C.NIGHT, "source": o.d.id, "block": o.blk}}
	check(not (PLAIN in _text(_defend(o).lines)), "evil that already owned the walk doesn't blame a stolen face")

## A Night Watch's list names it: the same answer, in place of "they're lying".
func _night_watch() -> void:
	for blames in [true, false]:
		var s: Dictionary = _scene(false, ["nightwatch"])
		s.wit = s.w.living_with_role("nightwatch")
		var e: Dictionary = {"role": "nightwatch", "day": 1, "true": true, "shared": true, "text": "I watched.", "data": {"block": s.blk, "who": s.d.id, "out": true}}
		s.wit.info_log = [e]
		s.spoken = [{"kind": "info", "role": "nightwatch", "source": s.wit.id, "subject": [s.d.id], "day": 1, "phase": C.NIGHT, "data": e.data, "text": e.text}]
		_settle(s, blames)
		var r: Dictionary = _defend(s)
		check((PLAIN in _text(r.lines)) == blames, "a Night Watch's list, %s: %s" % ["blames a stolen face" if blames else "answers otherwise", _text(r.lines)])
		if blames:
			check(r.facts.any(func(f): return f.get("kind", "") == "alibi" and bool(f.get("home", false))), "and the town hears it was home")
			check(not ("lying" in r.moves) and not ("misled" in r.moves), "and doesn't call the watcher wrong as well (%s)" % str(r.moves))

func _meeting() -> void:
	for evil in [false, true]:
		var who: String = "evil" if evil else "a good soul"
		var s: Dictionary = _scene(evil)
		_settle(s, true)
		var r: Dictionary = _rebut(s)
		check(r.lines.size() == 1 and PLAIN in _text(r.lines), "%s denies the sighting with a stolen face (%s)" % [who, _text(r.lines)])
		check(r.facts.any(func(f): return f.get("kind", "") == "alibi" and not f.has("rebuts") and not ("lied" in str(f.get("text", "")))), "%s's home account doesn't call the witness a liar" % who)
		check(_lie_logged(s) == evil and (1 in s.d.lied_nights) == evil, "logged as a lie only for evil (%s)" % who)
		var t: Dictionary = _scene(evil)
		_settle(t, false)
		var rt: Dictionary = _rebut(t)
		check(not (PLAIN in _text(rt.lines)) and rt.facts.any(func(f): return str(f.get("rebuts", "")) == t.wit.id), "%s that answers otherwise says the witness is wrong, as before" % who)

## Denied at the meeting, then nominated over the same sighting: the second time comes in other words (Michael,
## Dec 23). Another night, or another day's meeting, is said the first way.
func _again() -> void:
	const AGAIN: String = "I've said I was home"
	for evil in [false, true]:
		var who: String = "evil" if evil else "a good soul"
		var s: Dictionary = _scene(evil)
		_settle(s, true)
		check(not (AGAIN in _text(_rebut(s).lines)), "%s denies it the first way" % who)
		var r: Dictionary = _defend(s)
		check(AGAIN in _text(r.lines) and PLAIN in _text(r.lines), "then, nominated at the same meeting, says it in other words (%s)" % _text(r.lines))
		s.d.dialogue_memory["face_blamed"]["2"] = true
		check(not (AGAIN in _text([Confront.town_blames_face(s.w, s.d, 2, s.blk, s.wit.name)])), "%s, on another night: the first way" % who)
		s.w.day += 1
		check(not (AGAIN in _text([Confront.town_blames_face(s.w, s.d, 1, s.blk, s.wit.name)])), "%s, the next day: the first way again" % who)
		check(Confront._line(s.d, "suggest_changeling_public_again", {"night": "the first night", "block": "the Mill"}).text != Confront._line(s.d, "suggest_changeling_public", {"night": "the first night", "block": "the Mill"}).text, "%s's voice has its own words for it (%s)" % [who, s.d.name])

func _gates() -> void:
	# A deal really holding a Changeling and a Gravedigger, whose reading of the hanged Changeling is its own.
	var s: Dictionary = _scene(false, ["changeling", "gravedigger"])
	var w = s.w
	var d = s.d
	check(Confront.changeling_fits(w, d, 1, s.blk), "it fits with a Changeling on the script")
	w.case_script.minions.erase("changeling")
	check(not Confront.changeling_fits(w, d, 1, s.blk), "and not without one")
	w.case_script.minions.append("changeling")
	# The Changeling hanged on day 2: only a reading of the body tells anyone.
	var ch = w.living_with_role("changeling")
	ch.alive = false
	ch.death_day = 2
	ch.death_cause = "executed"
	check(Confront.changeling_fits(w, d, 2, s.blk), "a hanging alone tells nobody it was the Changeling")
	var gd = w.living_with_role("gravedigger")
	var e: Dictionary = {"role": "gravedigger", "day": 2, "true": true, "data": {"executed": ch.id, "role": "changeling"}, "text": "x"}
	gd.info_log = [e]
	check(not Confront.changeling_fits(w, gd, 2, s.blk), "the Gravedigger who read the body knows")
	check(Confront.changeling_fits(w, gd, 1, s.blk), "but the night before the hanging it still walked")
	var evil_l = w.evil_team().filter(func(m): return m.alive and m.shadow != null)[0]
	for l in [d, evil_l]:
		Mind.apply_info(w, l, gd, e, 1.0, "", false, true)  # as _go_public tells the town a reading (Codex on #1322)
	check(Confront.changeling_fits(w, d, 2, s.blk), "a Gravedigger's word alone doesn't settle it for another")
	# What the town has seen of the Gravedigger is set by hand, one proof at a time: no game shows them all.
	w.public_event("martyr_declared", [gd.id], "town", {"saved": false})
	check(Confront.changeling_fits(w, d, 2, s.blk), "nor a declaration that saved no one")
	w.public_event("martyr_declared", [gd.id], "town", {"saved": true})
	check(not Confront.changeling_fits(w, d, 2, s.blk) and not Confront.changeling_fits(w, evil_l, 2, s.blk), "one proven good does, for good and evil alike")
	var far = w.living_good().filter(func(n): return n != d and n != gd)[1]
	check(Confront.changeling_fits(w, far, 2, s.blk), "but not for someone who never heard it")
	Mind.apply_info(w, far, gd, e, 1.0, d.id)
	check(Confront.changeling_fits(w, far, 2, s.blk), "nor on someone else's word that it said so")
	# Even said before the town: the ledger marks it heard in public, but still only as passed on (#1376).
	Mind.apply_info(w, far, gd, e, 1.0, d.id, false, true)
	check(Confront.changeling_fits(w, far, 2, s.blk), "even when it's passed on before the town")
	Mind.apply_info(w, far, gd, e, 1.0)
	check(not Confront.changeling_fits(w, far, 2, s.blk), "until they hear it from the reader")
	check(Confront.sighting(w, d, 2, s.blk, s.wit.name, s.wit.id).is_empty(), "nor is it said in private then")
	w.public_log = w.public_log.filter(func(e): return e["kind"] != "martyr_declared")
	check(Confront.changeling_fits(w, d, 2, s.blk), "without that proof, it fits again")
	w.public_event("demon_death", [gd.id], "town")
	check(not Confront.changeling_fits(w, d, 2, s.blk), "and the word of one the Demon killed settles it too")
	# Private and public keep to one story.
	var p: Dictionary = _scene(false)
	_settle(p, true)
	check(PLAIN in _text([Confront.sighting(p.w, p.d, 1, p.blk, p.wit.name, p.wit.id)]), "having blamed it before the town, it says the same in private")
