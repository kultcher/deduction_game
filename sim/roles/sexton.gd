## Sexton role definition and simulation hooks.
##
## Shape: NIGHT_EVENT (once per case on Night 1 or later, may toll the church bell
## at the start of night: performs a Lamplighter walk through all blocks and completely
## suppresses all minion powers until the next night begins). Silent announcement,
## but claimable in dialogue.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "sexton"
	display_name = "Sexton"
	align = "good"
	kind = "protect"
	tags = ["protection"]  # not a night_walker for the deal's band: it walks once per case, on the toll night
	night_walk = false # only walks on the night the bell is tolled
	walks_some_nights = true
	desc = "Once per case (not Night 0), at the start of a night, may choose to use their ability. If they do, they walk every block that night. Minions lose all abilities until the next night."
	shape = "NIGHT_EVENT"
	evening_or_night = true
	min_gift_day = 1


func gift_live_tonight(_w, _n) -> bool:
	return false


## What weighs on tolling tonight: the same for a real Sexton and an evil one faking it.
static func _toll_parts(w) -> Dictionary:
	return toll_parts_for(w.living().size(), w.npcs.filter(func(m): return not m.alive).size(), w.executed_today != "")

## The same weighing from the public record alone (living, dead, a hanging that day), which is
## also how the town expects a real Sexton to toll (RoleConstraints.sexton_silence_factors).
static func toll_parts_for(living: int, dead: int, executed_today: bool) -> Dictionary:
	return {
		"few_left": Tuning.Roles.SEXTON.toll_few_left if living <= 4 else 0.0,
		"deaths": Tuning.Roles.SEXTON.toll_per_dead * dead,
		"executed_today": 0.35 if executed_today else 0.0,
		"base": -0.2,
	}


## What weighs on tolling tonight for the real Sexton `sx` (Michael, Dec 31): it waits for a night that matters, though each death
## hurries it. Two matter: the night before a likely hanging, with a Scion or Revenant possible, and a night when somebody it
## trusts has a reading to come, with a Poisoner possible. It goes by what it could know: the script, the town's talk, and what
## it has been told. A dull one rings by _toll_parts, and so does any with none of those Minions possible.
static func tonight_parts(w, sx) -> Dictionary:
	if not _holds_on(w, sx):
		return _toll_parts(w)
	var minions: Array = _script_minions(w)
	var living: int = w.living().size()
	return _waiting_parts(living, w.npcs.size() - living, _spoilers(minions) and hanging_ahead(w, sx) != "", "poisoner" in minions and reading_ahead(w, sx) != "")


static func _script_minions(w) -> Array:
	return w.case_script.minions if w.case_script != null else load("res://sim/script_def.gd").default_minions()


## Whether `n`, a real Sexton or an evil one faking it, waits for its night: one that thinks, on a script with something to wait for. The
## same test for both, or the fake's silence would give it away (Beadle on #1781).
static func _holds_on(w, n) -> bool:
	var minions: Array = _script_minions(w)
	return float(n.traits.get("insight", 0.5)) >= Tuning.Roles.SEER.sharp_insight_threshold and (_spoilers(minions) or "poisoner" in minions)


## Whether one of `minions` can spoil a hanging.
static func _spoilers(minions: Array) -> bool:
	return "scion" in minions or "revenant" in minions


static func _waiting_parts(living: int, dead: int, hanging: bool, reading: bool) -> Dictionary:
	var T: Dictionary = Tuning.Roles.SEXTON
	return {
		"waits": -T.toll_waits,
		"deaths": T.toll_per_dead * dead,
		"few_left": T.toll_few_left if living <= 4 else 0.0,
		"hanging": T.toll_hanging if hanging else 0.0,
		"reading": T.toll_reading if reading else 0.0,
	}


## The chance that a real Sexton has rung on one of `nights`, each {living, dead, executed_today}, as the town would reckon it: the average of a
## dull one and one that waits, from the public record and the script's `minions` ([] when unknown). Whom that Sexton trusts or suspects
## stays out of it, so the average of such nights stands in. Never quite sure, so an honest late ringer isn't damned (Lantern).
static func rung_by(nights: Array, minions: Array) -> float:
	var T: Dictionary = Tuning.Roles.SEXTON
	var spoil: float = T.toll_hanging_nights if minions.is_empty() or _spoilers(minions) else 0.0
	var poison: float = T.toll_reading_nights if minions.is_empty() or "poisoner" in minions else 0.0
	var dull: float = 1.0
	var waits: float = 1.0
	for nt in nights:
		var d: float = _odds(toll_parts_for(int(nt.living), int(nt.dead), bool(nt.executed_today)))
		dull *= 1.0 - d
		if spoil + poison <= 0.0:
			waits *= 1.0 - d
			continue
		var p: float = 0.0
		for h in [true, false]:
			for r in [true, false]:
				p += (spoil if h else 1.0 - spoil) * (poison if r else 1.0 - poison) * _odds(_waiting_parts(int(nt.living), int(nt.dead), h, r))
		waits *= 1.0 - p
	return minf(1.0 - lerpf(dull, waits, T.toll_sharp_share), T.toll_sure_at_most)


static func _odds(parts: Dictionary) -> float:
	return 1.0 / (1.0 + exp(-parts.values().reduce(func(a, b): return a + b, 0.0) * Tuning.Mind.SIGMOID_SLOPE))


## Somebody the town has been talking against, evil's talk included since it can't tell, whom it also suspects itself: if they hang
## tomorrow, a Scion could rise or a Revenant curse. "" for nobody. Hangings come most days, so the town's talk alone says little (Michael, Jan 1).
static func hanging_ahead(w, sx) -> String:
	var Evil = load("res://sim/evil.gd")
	var T: Dictionary = Tuning.Roles.SEXTON
	for x in w.living():
		if x.id == sx.id or load("res://sim/mind.gd").susp(sx, x.id) < T.toll_suspects:  # by id: evil weighs it with its good self (_bell_to_confide)
			continue
		var talk: float = 0.0
		for e in w.public_log:
			if x.id in e["subjects"]:
				talk += Evil._heat_of(e, x.id) * pow(Evil.HEAT_FADE, w.day - e["day"])
		if talk >= T.toll_talked_of:
			return x.id
	return ""


## Whether `role` has a reading to come tonight by the rules everyone knows: a Chronicler only on the second night (Codex on #1781), a
## Gravedigger only on a night after a hanging (Beadle, Jan 1).
static func _reads_tonight(w, role: String) -> bool:
	if not content().has_role_def(role):
		return false
	var def = content().role_def(role)
	return (def.is_ongoing_info() or (def.kind == "info" and def.requires_execution and w.executed_today != "")) and w.day >= def.min_gift_day and not def.public_claim_spent(w.day)


## Somebody it trusts, and doesn't suspect, whose gift it has heard of and will read again tonight. "" for nobody.
static func reading_ahead(w, sx) -> String:
	for x in w.living():
		var role: String = str(x.claimed_role) if x.claim_public else str(sx.known_claims.get(x.id, {}).get("role", ""))
		if x != sx and _reads_tonight(w, role) \
				and float(sx.npc_trust.get(x.id, 0.5)) >= Tuning.Roles.SEXTON.toll_trust and load("res://sim/mind.gd").susp(sx, x.id) < 0.5:
			return x.id
	return ""


func try_toll(w, sx, mind) -> bool:
	if sx == null or sx.is_evil() or sx.gift_used or w.day < 1:
		return false
	var toll: bool = mind.decide(w, sx, "sexton_toll", tonight_parts(w, sx), "Toll the church bell tonight to suppress all minions?")
	if not toll:
		return false
	sx.gift_used = true
	w.sexton_tolled_night = w.day
	# The walk itself happens in World._night_movement (which resets the night's walkers),
	# on any toll night, whether or not a broken gift makes the bell work.
	if sx.gift_broken():
		w.dlog.add("sexton_toll", sx.id, "", {"works": false}, "%s tolls the church bell, but their gift is broken: minions are not suppressed." % sx.name)
		# No lean (Michael, Dec 7: the Sexton can't tell whether the bell worked either way); kept
		# for the reveal.
		if w.storyteller != null and w.storyteller.is_active():
			w.storyteller.note(w, "sexton_broken", {"reader": sx.id, "role": "sexton", "cause": w.storyteller.broken_cause(sx), "night": w.day})
		return false
	w.sexton_suppression_night = w.day
	w.dlog.add("sexton_toll", sx.id, "", {"works": true}, "%s tolls the church bell: all minion abilities are suppressed until next night." % sx.name)
	# No time in the text: whoever speaks it adds when (C.spoken_when), relative to the day.
	w._add_info(sx, {"data": {"night": w.day}, "true": true, "text": "I tolled the church bell"})
	return true


# ------------------------------------------------------------ telling of the toll
# The toll is not public knowledge. The Sexton keeps it to themself while the bell holds
# (the toll night and the day after), and is open about it from the morning after that.
# Under pressure (pressed with a sighting, nominated, called to the podium) they tell early.

## True once the toll night's suppression has run its course (from the morning of the
## second day after the toll).
static func toll_window_over(w) -> bool:
	return w.sexton_tolled_night >= 0 and w.day >= w.sexton_tolled_night + 2


## Whether `n` really rang it, since turned evil or not. One turned afterwards keeps that toll as its story, and fakes no second (Beadle on #1781).
static func _really_rang(w, n) -> bool:
	return n != null and n.role == "sexton" and n.gift_used and w.sexton_tolled_night >= 0


func _tolled_on(w, n, nd: int) -> bool:
	return _really_rang(w, n) and nd == w.sexton_tolled_night


## Evil bluffing the Sexton fakes one toll (Michael, Nov 30; playtest 90470). The bell isn't rung: no minion is suppressed
## and it doesn't walk; it only says it did. The fake does a job (Michael, Dec 31): it explains a walk somebody saw (_settle_on),
## or covers a night its Poisoner struck, so that the town trusts the poisoned reading. With neither it holds on as a real one
## would, under the same hurry, so neither its timing nor its silence is a tell. A dull one goes by a dull Sexton's weighing.
func generate_bluff_reading(w, n, _plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	if _really_rang(w, n):
		return {}
	on_taken_as_cover(w, n)
	if w.day < 1 or int(n.dialogue_memory.get("fake_toll_night", -1)) >= 0:
		return {}
	var mind = load("res://sim/mind.gd")
	var parts: Dictionary = _fake_parts(w, n)
	if not mind.decide(w, n, "sexton_toll", parts, "Bluffing the Sexton: say it tolled the church bell tonight, as a real Sexton might?"):
		return {}
	n.dialogue_memory["fake_toll_night"] = w.day
	return {"entry": {"data": {"night": w.day}, "text": "I tolled the church bell"},
		"why": "said it tolled the church bell on a night its Poisoner struck a reader, so the reading would be trusted" if float(parts.get("covers", 0.0)) > 0.0 \
			else "said it tolled the church bell on a night a real Sexton might have, to fit its Sexton bluff"}


## Its toll falls on the night it was seen out, if it has one to explain, so that it's told with the claim (Beadle on #1781).
func on_taken_as_cover(w, n) -> void:
	var walked: int = _walk_to_cover(w, n)
	if walked >= 0:
		_settle_on(w, n, walked)


## What weighs on evil `n` faking its toll tonight.
static func _fake_parts(w, n) -> Dictionary:
	if not _holds_on(w, n):
		return _toll_parts(w)
	var living: int = w.living().size()
	var parts: Dictionary = _waiting_parts(living, w.npcs.size() - living, false, false)
	# Never for the first night, which a real one that thinks seldom rings (Michael, Jan 1: "Hold back first night"). A walk then that
	# the town has heard of can still be explained by it (_settle_on).
	parts["covers"] = Tuning.Roles.SEXTON.toll_hanging if w.day > 1 and _poisoned_reader(w, n) else 0.0
	return parts


## Whether evil's Poisoner struck somebody tonight whom it knows to have a reading to come.
static func _poisoned_reader(w, n) -> bool:
	var E = load("res://sim/evil.gd")
	return w.living().any(func(x): return E.poisoned_tonight(w, x.id) and _reads_tonight(w, E.known_role(n, x)))


## Whether evil `n` has told anyone of its fake toll, the player or one neighbour in private included (Codex on #1781), so the night is settled for good.
static func _fake_told(n) -> bool:
	var i: int = _fake_at(n)
	return n.dialogue_memory.get("toll_told_public", false) or n.dialogue_memory.has("toll_story_told") \
		or (i >= 0 and (n.info_log[i].get("shared", false) or load("res://sim/evil.gd")._lie_committed(n, i)))


## Where `n`'s fake toll stands among its readings. -1 for none.
static func _fake_at(n) -> int:
	return n.info_log.find_custom(func(e): return str(e.get("role", "")) == "sexton" and e.get("fake", false) and not e.get("disowned", false))


## It has told the town it was home that night, so a toll it chose for it goes, if nobody has heard of it, and it can choose another. One it has
## told somebody of stays: a liar that contradicts itself can be caught (Beadle on #1781). Kept in place, as readings are known by theirs.
func on_home_told(w, n, night: int) -> void:
	if _really_rang(w, n) or int(n.dialogue_memory.get("fake_toll_night", -1)) != night or _fake_told(n):
		return
	n.dialogue_memory.erase("fake_toll_night")
	var at: int = _fake_at(n)
	if at < 0:
		return
	var gone: Dictionary = n.info_log[at]
	load("res://sim/mind_shadow.gd").shadow_hold_own_info(w, n, gone, false)
	_unlist(w, n, gone)
	gone["disowned"] = true
	gone["withdrawn_day"] = w.day
	w.dlog.think(n.id, "lie", "Told the town it was home on night %d, so it drops the toll it meant to claim for that night." % night, {"lie": true})


## A toll nobody heard of isn't a lie told, so it leaves the end-of-case list, as a dropped bluff's readings do (MindMeeting._change_bluff).
static func _unlist(w, n, toll: Dictionary) -> void:
	for le in w.dlog.entries:
		if le["type"] == "fake_info" and le["actor"] == n.id and str(le["data"].get("role", "")) == "sexton" and int(le["data"].get("day", -1)) == int(toll.get("day", -1)):
			le["type"] = "fake_info_dropped"


## The night out a fake toll should explain: the latest that evil `n` knows it was seen on. -1 for none, before the bell
## could ring, or once its toll is told. Never one it told the town it was home: a real Sexton asked of its toll tells or refuses, and
## never says that (Beadle on #1781). "I was home" said in private doesn't bind it, as when it switches gifts (CaughtOut).
static func _walk_to_cover(w, n) -> int:
	if not n.is_evil() or _really_rang(w, n) or _fake_told(n):
		return -1
	var caught = load("res://sim/caught_out.gd")
	var out: Array = caught.nights(w, n).filter(func(nd): return nd >= 1 and not caught.home_told_town(n, nd))
	return out.max() if not out.is_empty() else -1


## Evil `n`'s fake toll falls on `nd`, a night it was seen out, in place of any it had chosen but not told of.
func _settle_on(w, n, nd: int) -> void:
	if int(n.dialogue_memory.get("fake_toll_night", -1)) == nd:
		return
	var at: int = _fake_at(n)
	n.dialogue_memory["fake_toll_night"] = nd
	load("res://sim/evil.gd").add_late_story(w, n, id, {"entry": {"data": {"night": nd}, "text": "I tolled the church bell"},
		"why": "somebody saw it out on night %d, so it said it was tolling the church bell" % nd}, nd)
	# In the old one's place: what the player has been told goes by a reading's place in the list.
	if at >= 0:
		_unlist(w, n, n.info_log[at])
		load("res://sim/mind_shadow.gd").shadow_replace_own_info(w, n, n.info_log[at], n.info_log[-1])
		n.info_log[at] = n.info_log.pop_back()


func _fake_tolled_on(n, nd: int) -> bool:
	return n != null and n.is_evil() and int(n.dialogue_memory.get("fake_toll_night", -1)) == nd


## While the bell holds, it can confide in one person it trusts, so that the bell is used: on the day after, if a hanging that a Scion or Revenant
## could spoil still looks likely (Michael, Dec 31). One in all, the Demonologist included (Beadle, Jan 1). Evil's fake does the same by the same
## test, or its silence would give it away. The night it would tell of, or -1. Whether the bell worked doesn't come into it: it can't know.
func _bell_to_confide(w, n, l_id: String = "") -> int:
	if w.phase == content().NIGHT or n.dialogue_memory.has("toll_confided") or n.dialogue_memory.get("toll_told_public", false) \
			or str(load("res://sim/social.gd")._my_role(w, n)) != id or (n.claim_public and n.claimed_role != id):
		return -1
	var nd: int = w.sexton_tolled_night if _really_rang(w, n) else (int(n.dialogue_memory.get("fake_toll_night", -1)) if n.is_evil() else -1)
	if nd < 0 or w.day != nd + 1 or not _spoilers(_script_minions(w)):
		return -1
	var who = load("res://sim/mind_shadow.gd").shadow_eval(w, n, func(s): return hanging_ahead(w, s)) if n.is_evil() else hanging_ahead(w, n)
	return nd if who is String and who != "" and who != l_id else -1


## The toll as it tells it. One rung with a broken gift isn't among its readings, but it tells of it all the same: it thinks it rang.
func _toll_entry(w, n, nd: int) -> Dictionary:
	for e in n.info_log:
		if str(e.get("role", "")) == id and int(e.get("data", {}).get("night", -1)) == nd and not e.get("disowned", false):
			return e
	return {"role": id, "day": nd, "shared": false, "true": true, "data": {"night": nd}, "text": "I tolled the church bell"}


## A bell rung with a broken gift is told to neighbours as a working one is: it can't tell which it was (Michael, Dec 7).
func unlogged(w, n) -> Array:
	if n.is_evil() or not _really_rang(w, n):
		return []
	var e: Dictionary = _toll_entry(w, n, w.sexton_tolled_night)
	return [] if e in n.info_log else [e]


## Talking with a friend, it confides. The friend keeps it quiet while the bell holds (may_pass_on); if the friend is evil, evil knows.
func maybe_confide(w, n, l) -> void:
	if (l.is_evil() and n.is_evil()) or (n.protect_lock and not n.claim_public) or float(n.npc_trust.get(l.id, 0.5)) < Tuning.Social.SEED_TRUST_MIN:
		return
	var nd: int = _bell_to_confide(w, n, l.id)
	if nd < 0:
		return
	var fake: bool = n.is_evil() and not _really_rang(w, n)
	_confided(w, n, l.id, nd, fake)
	var e: Dictionary = _toll_entry(w, n, nd)
	load("res://sim/social.gd")._deliver(w, n, l, {"kind": "reading", "entry": e, "about": "", "from": n.id, "key": load("res://sim/gifts.gd").telling_key(e), "lie": fake})
	if l.is_evil():
		w.evil_plan["bell_believed"] = nd


func _confided(w, n, to: String, nd: int, fake: bool) -> void:
	n.dialogue_memory["toll_confided"] = {"to": to, "day": w.day, "night": nd}
	if fake:
		n.dialogue_memory["toll_story_told"] = nd
	var whom: String = "the Demonologist" if to == "player" else w.by_id[to].name
	w.dlog.think(n.id, "lie" if fake else "sexton_confide", "Confides in %s that it rang the bell, so that a hanging today can use it." % whom, {"to": to, "lie": true} if fake else {"to": to})


## Asked by the Demonologist about its gift while the bell holds, they can be the one it tells, trusted as far as a friend would have to be. The line
## is Michael's (Jan 1). Asked again the same day, it says so again.
func answer_gift_custom(w, n, _first_time: bool, tier: int, lines: Array, facts: Array, mind, _night_name: Callable, _block_name: Callable) -> Dictionary:
	var told: Dictionary = n.dialogue_memory.get("toll_confided", {})
	var nd: int = int(told.get("night", -1)) if str(told.get("to", "")) == "player" and int(told.get("day", -1)) == w.day and w.phase != content().NIGHT else -1
	if nd < 0:
		nd = _bell_to_confide(w, n)
		if nd < 0 or tier < 4 or n.trust < Tuning.Social.SEED_TRUST_MIN:
			return {}
		_confided(w, n, "player", nd, n.is_evil() and not _really_rang(w, n))
	var e: Dictionary = _toll_entry(w, n, nd)
	lines.append(mind.say_voiced(n, "sexton_confide_bell", "I rang the church bell last night. If it held, the Minions' gifts are stopped until nightfall. If we mean to hang someone, today is the day."))
	facts.append(mind.info_fact(w, n, e))
	if e in n.info_log:
		n.dialogue_memory.get_or_add("told_player_readings", {})[str(n.info_log.find(e))] = true
	n.max_tier = maxi(n.max_tier, tier)
	return {"lines": lines, "facts": facts}


## Whoever it told keeps it to themselves while the bell holds (Beadle, Jan 1).
func may_pass_on(w, e: Dictionary) -> bool:
	return w.day >= int(e.get("data", {}).get("night", -2)) + 2


## Asked where they were on a night they were out: "reveal" (tell of the toll and the
## gift), "withhold" (refuse to say; never a lie) or "" (not this role's business).
func honest_outing(w, n, nd: int, mind, public: bool) -> String:
	if n.is_evil() or not _tolled_on(w, n, nd):
		return ""
	if toll_window_over(w) or n.claimed_role == "sexton":
		return "reveal"
	var T: Dictionary = Tuning.Roles.SEXTON
	var parts: Dictionary = {"base": T.reveal_early_base, "pressure": n.pressure * T.reveal_early_pressure}
	if n.id in w.meeting.get("nominated", []) or str(w.meeting.get("block", "")) == n.id:
		parts["nominated"] = T.reveal_early_nominated
	if public:
		parts["podium"] = T.reveal_early_podium
	else:
		parts["trust"] = (n.trust - 0.5) * T.reveal_early_trust
	var tell: bool = mind.decide(w, n, "sexton_reveal_early", parts,
		"Asked about the toll night while the bell still holds: tell of the toll now?")
	return "reveal" if tell else "withhold"


func uses_night_duty_alibi(w, n, nd: int, was_out: bool) -> bool:
	if n.claimed_role != "sexton":
		return false
	# A faked toll's night gets the same story, wherever the bluffer really was.
	return (was_out and _tolled_on(w, n, nd)) or _fake_tolled_on(n, nd) or (was_out and nd >= 0 and _walk_to_cover(w, n) == nd)


func night_duty_alibi(w, n, nd: int, was_out: bool, block: String, mind, block_name_fn: Callable) -> Dictionary:
	if not uses_night_duty_alibi(w, n, nd, was_out):
		return {}
	if n.is_evil() and not _really_rang(w, n):
		_settle_on(w, n, nd)
		n.dialogue_memory["toll_story_told"] = nd
	var C = content()
	var when: String = C.spoken_when(nd, w.day)
	return {
		"handled": true,
		"line": mind.say_voiced(n, "duty_sexton", "I was out %s. I tolled the church bell and walked every parish after it." % when, {"when": when}),
		"fact": {
			"kind": "sighting",
			"subject": [n.id],
			"block": block,
			"day": nd,
			"phase": 3,
			"source": n.id,
			"duty_claim": true,
			"duty": "sexton",
			"text": "%s says they tolled the church bell on night %d and walked every parish (they were out)." % [n.name, nd],
		},
		"vantage": block,
		"how": "street",
	}


func pressed_night_line(_w, _n, _fact: Dictionary, _night: int, when: String, alternate: bool, _block_name_fn: Callable) -> String:
	return ("The bell still accounts for my being out %s." if alternate else "I was out tolling the bell %s. That hasn't changed.") % when


func pressed_night_slots(_w, _n, _fact: Dictionary, _night: int, when: String, _block_name_fn: Callable) -> Dictionary:
	return {"when": when}


## Going public, the Sexton tells of the toll. Evil now believes the bell rang that night
## (whether or not a broken gift made it work), and plays the suppression accordingly.
func on_public_claim(w, n, lines: Array, facts: Array, mind) -> void:
	_tell_toll(w, n, lines, facts, mind)


## Already out as the Sexton when the bell was tolled: tell of it once it has worn off
## (the same timing as going public after a toll). Codex review of PR #69.
func may_share_reading(w, n, entry: Dictionary) -> bool:
	# A faked toll is told on the real one's timing: once the bell would have worn off.
	if n.is_evil():
		return w.day >= int(entry.get("day", w.day)) + 2
	return n.dialogue_memory.get("toll_told_public", false) or toll_window_over(w)


func on_public_update(w, n, lines: Array, facts: Array, mind) -> void:
	if toll_window_over(w):
		_tell_toll(w, n, lines, facts, mind)


## Evil out as the Sexton tells the town of its faked toll as a real Sexton tells of its own:
## once the bell would have worn off (Codex on #741). The same words and card.
func on_bluff_public(w, n, lines: Array, facts: Array, mind) -> void:
	if _really_rang(w, n):
		on_public_update(w, n, lines, facts, mind)  # turned since: it tells of its own toll
		return
	var nd: int = int(n.dialogue_memory.get("fake_toll_night", -1))
	if nd < 0 or n.dialogue_memory.get("toll_told_public", false) or w.day < nd + 2:
		return
	n.dialogue_memory["toll_told_public"] = true
	for e in n.info_log:
		if e.get("fake", false) and int(e.get("day", -1)) == nd and str(e.get("text", "")) == "I tolled the church bell":
			e["shared"] = true
	var C = content()
	var when: String = C.spoken_when(nd, w.day)
	w.dlog.think(n.id, "lie", "Told the town it tolled the church bell %s, as its Sexton bluff." % when, {"lie": true})
	lines.append(_toll_line(w, n, nd, mind))
	facts.append(_town_fact(w, n, nd))


func on_public_duty_account(w, n, nd: int) -> void:
	if _tolled_on(w, n, nd):
		w.evil_plan["bell_believed"] = w.sexton_tolled_night
		n.dialogue_memory["toll_told_public"] = true


func _tell_toll(w, n, lines: Array, facts: Array, mind) -> void:
	if not _really_rang(w, n):
		return
	w.evil_plan["bell_believed"] = w.sexton_tolled_night
	if n.dialogue_memory.get("toll_told_public", false):
		return
	n.dialogue_memory["toll_told_public"] = true
	var nd: int = w.sexton_tolled_night
	lines.append(_toll_line(w, n, nd, mind))
	facts.append(_town_fact(w, n, nd))


static func _toll_line(w, n, nd: int, mind) -> Dictionary:
	var when: String = content().spoken_when(nd, w.day)
	return mind.say_voiced(n, "sexton_toll_public", "I tolled the church bell %s. No minion's work held from then until the next nightfall." % when, {"when": when})


## The card of its telling the town.
static func _town_fact(w, n, nd: int) -> Dictionary:
	var where: String = n.history.get(w.time_key(nd, content().NIGHT), "home:" + n.home_block) if _really_rang(w, n) else "home:" + n.home_block
	return {"kind": "sighting", "subject": [n.id], "block": where.substr(where.find(":") + 1), "day": nd, "phase": 3,
		"source": n.id, "duty_claim": true, "duty": "sexton", "public": true,
		"text": "%s says they tolled the church bell on night %d: minion powers suppressed until the next night." % [n.name, nd]}


## Once the bell has worn off, it tells the Demonologist of it when asked about its gift, where it would tell a reading, in the words it has for the
## town (Michael, Jan 1: "Yes, go ahead with the Sexton fix"). One rung with a broken gift is told of the same, since it can't tell whether the
## bell worked (Michael, Dec 7), and so is evil's fake. Told already, it says so again, and that's the same card.
func tell_done(w, n, open: bool, lines: Array, facts: Array, mind) -> bool:
	var fake: bool = n.is_evil() and not _really_rang(w, n)
	var nd: int = int(n.dialogue_memory.get("fake_toll_night", -1)) if fake else (w.sexton_tolled_night if _really_rang(w, n) else -1)
	if nd < 0 or w.day < nd + 2:
		return false
	var town: bool = n.dialogue_memory.get("toll_told_public", false)
	var told: bool = int(n.dialogue_memory.get("toll_told_player", -1)) == nd or str(n.dialogue_memory.get("toll_confided", {}).get("to", "")) == "player"
	if not (open or town or told):
		return false
	lines.append(_toll_line(w, n, nd, mind))
	if town and not told:
		var f: Dictionary = _town_fact(w, n, nd)
		f.erase("public")   # the town's card, said again in private
		facts.append(f)
		return true
	var e: Dictionary = _toll_entry(w, n, nd)
	facts.append(mind.info_fact(w, n, e))
	if e in n.info_log:
		n.dialogue_memory.get_or_add("told_player_readings", {})[str(n.info_log.find(e))] = true
	if not told:
		n.dialogue_memory["toll_told_player"] = nd
		if fake:
			n.dialogue_memory["toll_story_told"] = nd
			w.dlog.think(n.id, "lie", "Told you it tolled the church bell on night %d, as its Sexton bluff." % nd, {"lie": true, "night": nd})
	return true
