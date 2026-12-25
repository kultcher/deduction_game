## Gainsayer role definition and simulation hooks (docs/roles/gainsayer.md; Michael, Dec 24).
##
## Starts knowing three facts, learned together on the first night:
##   data["minion"]  a Minion role on the script that wasn't dealt ("" if none can be named)
##   data["secret"]  a burden on the script that wasn't dealt ("" if none can be named)
##   data["person"]  a living person, never the Gainsayer, who isn't the Demon at case start
## The facts are about case start: the Scion can be named, since it isn't the Demon then.
## The person can be a Minion: the fact clears them of being the Demon, not of being evil.
##
## Holding back (Michael, Dec 24; Beadle's triggers): it sometimes keeps the burden fact, and says it's
## keeping something. The kept fact is in no reading until it's told: it waits in
## dialogue_memory["gainsayer_held"], so no way of sharing a reading can let it out early. Told, it's a
## reading of its own from the same night (`release_held`), which the town weighs as part of the same
## gift's word.
extends "res://sim/role_def.gd"

const EvilFrames = preload("res://sim/evil_frames.gd")
const HELD = "gainsayer_held"
## Someone who has claimed nothing comes after a spent or harmless gift and before any the Demon wants: an order, not a measure.
const UNKNOWN_WORTH = 0.1


func _init() -> void:
	id = "gainsayer"
	display_name = "Gainsayer"
	align = "good"
	kind = "info"
	tags = ["first_night_info"]
	status = "experimental"
	first_night = true
	# Herald's draft, approved (Michael, Dec 24).
	desc = "Starts knowing one minion and one burden that aren't in play, and one person who isn't the Demon."
	shape = "EXCLUSION"


## Of being the Demon only: the person named may still be a Minion (Michael, Dec 24).
func clears(d: Dictionary) -> Array:
	var p: String = str(d.get("person", ""))
	return [p] if p != "" else []


func implicated(_d: Dictionary) -> Array:
	return []


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	var C = content()
	var parts: Array = []
	if str(d.get("minion", "")) != "":
		parts.append("no %s" % C.role_name(str(d["minion"])))
	if str(d.get("secret", "")) != "":
		parts.append("no %s" % C.secret_name(str(d["secret"])))
	var rest: String = ", ".join(PackedStringArray(parts))
	if str(d.get("person", "")) == "":
		return rest
	# The person first, since it's their row the card is on, then the rest: last, it was cut to "Dorian not the …".
	return "%s not the Demon" % nm.call(str(d["person"])) + (", " + rest if rest != "" else "")


## The reading in plain words, as its card and the end-of-case list have it. What's said aloud is voiced_reading.
static func reading_text(w, d: Dictionary, holding: bool = false, late: bool = false) -> String:
	var C = content()
	var parts: Array = []
	if str(d.get("minion", "")) != "":
		parts.append("the %s isn't among us" % C.role_name(str(d["minion"])))
	if str(d.get("secret", "")) != "":
		parts.append("nobody is %s" % C.secret_name(str(d["secret"])))
	if str(d.get("person", "")) != "" and w.by_id.has(str(d["person"])):
		parts.append("%s isn't the Demon" % w.by_id[str(d["person"])].name)
	if parts.is_empty():
		return ""
	var said: String
	if parts.size() == 1:
		said = "I learned that %s" % parts[0]
	elif parts.size() == 2:
		said = "I learned that %s, and that %s" % parts
	else:
		said = "I learned that %s, that %s, and that %s" % parts
	if late:
		return "There was a third thing. " + said
	if holding:
		return said + ". There's a third thing. I'm keeping it for now"
	return said


## The reading as its teller says it (Michael, Dec 24 and 25; docs/design/gainsayer_lines.md), or "" for the plain words. A real one and a
## bluffer use the same lines. To the town, a fact kept back is told with what brought it out; asked in private, it's simply owned up to.
func voiced_reading(w, n, e: Dictionary, audience: String) -> String:
	var C = content()
	var d: Dictionary = e.get("data", {})
	var who: String = str(d.get("person", ""))
	var slots: Dictionary = {"minion": C.role_name(str(d.get("minion", ""))) if str(d.get("minion", "")) != "" else "",
		"burden": C.secret_name(str(d.get("secret", ""))) if str(d.get("secret", "")) != "" else "",
		"person": w.by_id[who].name if w.by_id.has(who) else ""}
	if e.get("late", false):
		if slots.burden == "":
			return ""
		var key: String = "gainsayer_asked"
		if audience == "town":
			var cause: Dictionary = e.get("cause", {})
			key = "gainsayer_" + str(cause.get("key", "few"))
			var by = w.by_id.get(str(cause.get("by", "")))
			if key in ["gainsayer_claimed", "gainsayer_rumour"]:
				if by == null or not by.alive or by.id == n.id:
					key = "gainsayer_few"   # these speak to them, or of what they've just said
				else:
					slots["claimant"] = by.name
					slots["teller"] = by.name
		return _voice(n, key, slots)
	var had: Array = ["minion", "burden", "person"].filter(func(k): return slots[k] != "")
	if had.size() == 3:
		return _voice(n, "gainsayer_all", slots)
	if had == ["minion", "person"] and e.get("holding", false) and holding(n):
		return _voice(n, "gainsayer_hold", slots)
	# A script with nothing to name for one of them, or the two facts told again once the third is out.
	var parts: Array = had.map(func(k): return _voice(n, "gainsayer_" + k, slots))
	return " ".join(PackedStringArray(parts)) if not "" in parts else ""


static func _voice(n, key: String, slots: Dictionary) -> String:
	return load("res://sim/dialogue.gd").voice_line(n.id, key, "", slots)


# ---------------------------------------------------------------- what's in play

## Minion roles on the script that weren't dealt.
static func minions_out(w) -> Array:
	var dealt: Array = dealt_minions(w)
	return w.case_script.minions.filter(func(r): return not (str(r) in dealt))


## Minion roles dealt at case start, whenever it's asked: a Scion that has since risen was dealt as the Scion (Bailiff on #1460).
static func dealt_minions(w) -> Array:
	var out: Array = []
	for id in w.initial_minion_ids:
		if w.by_id.has(id):
			out.append("scion" if id == w.scion_rose else str(w.by_id[id].role))
	return out


## The burden in play ("" if none was dealt).
static func secret_in(w) -> String:
	for m in w.npcs:
		if str(m.secret_mod) != "":
			return str(m.secret_mod)
	return ""


## Burdens on the script that weren't dealt.
static func secrets_out(w) -> Array:
	var live: String = secret_in(w)
	return w.case_script.secrets.filter(func(s): return str(s) != live)


## Who a healthy Gainsayer could name: anyone but itself and the Demon. A Marked soul only when the Mark
## doesn't register as the Demon for this reading, at the Mark's own rates (Quill, Dec 24: about a third as
## often as anyone else on a neutral lean, a fifth leaning evil, half on Friendly).
static func person_pool(w, n, st) -> Array:
	var pool: Array = w.npcs.filter(func(m): return m != n and m.id != w.demon_id)
	var marked: Array = pool.filter(func(m): return str(m.secret_mod) == "marked")
	for m in marked:
		var reads_demon: bool = st.marked_check(w, n, m, "the Demon") if st != null else w.chance(Tuning.Setup.MARKED_CHECK_CHANCE)
		if reads_demon and pool.size() > 1:
			pool.erase(m)
	return pool


## Friendly's weighted draws (Quill, Dec 24): more likely to rule out the Poisoner or Delusional, and to
## clear a good soul than a Minion. A weighted draw, never a certainty.
static func friendly_weight(x) -> float:
	var favoured: bool
	if x is String:
		favoured = str(x) in ["poisoner", "delusional"]
	else:
		favoured = not x.is_evil()
	return float(Tuning.Roles.GAINSAYER.friendly_weight) if favoured else 1.0


# ---------------------------------------------------------------- the reading

func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	if w.day != 0:
		return {}
	var st = w.storyteller
	var active: bool = st != null and st.is_active()
	var broken: bool = n.gift_broken()
	var d: Dictionary
	var wrong: Array = []
	if not broken:
		d = _healthy(w, n, st if active else null)
	elif active and st.lean == st.EVIL:
		var res: Dictionary = _broken_evil_lean(w, n, st)
		d = res.data
		wrong = res.wrong
	else:
		var res: Dictionary = _broken_neutral(w, n, st if active else null)
		d = res.data
		wrong = res.wrong
	if d.get("minion", "") == "" and d.get("secret", "") == "" and d.get("person", "") == "":
		return {}
	if active and not wrong.is_empty():
		st.note_reading(w, st.broken_cause(n), n, [str(d.get("person", ""))], d.duplicate(), "wrong: " + ", ".join(PackedStringArray(wrong)))
	n.dialogue_memory.erase(HELD)
	if _holds_back(w, n, d):
		n.dialogue_memory[HELD] = {"secret": d.secret, "true": not ("secret" in wrong), "cause": st.broken_cause(n) if active else ("delusional" if n.secret_mod == "delusional" and not n.poisoned else "poisoned")}
		w.dlog.think(n.id, "withhold", "Keeps back the burden it learned isn't in play, for now.", {"gainsayer": d.secret})
		d.secret = ""
		wrong.erase("secret")
		return {"data": d, "true": wrong.is_empty(), "text": reading_text(w, d, true), "holding": true}
	return {"data": d, "true": wrong.is_empty(), "text": reading_text(w, d)}


## Whether it keeps the burden fact back (Michael, Dec 24): only with another fact to tell first.
static func _holds_back(w, n, d: Dictionary) -> bool:
	if str(d.get("secret", "")) == "" or (str(d.get("minion", "")) == "" and str(d.get("person", "")) == ""):
		return false
	return w.decision_roll(n, "gainsayer_hold_back", float(Tuning.Roles.GAINSAYER.hold_back_chance), {}, "")


func _healthy(w, n, st) -> Dictionary:
	var mins: Array = minions_out(w)
	var secs: Array = secrets_out(w)
	var pool: Array = person_pool(w, n, st)
	var d: Dictionary = {"minion": "", "secret": "", "person": ""}
	if st != null:
		# Drawn evenly under Balanced and Spiteful, whatever the lean: leaning Minions would teach players to
		# suspect whoever it names (Quill, Dec 24). A zero score lets only Friendly's weighted draw apply.
		var flat := func(_x): return 0.0
		d.minion = str(st.choose(w, "gainsayer_minion", mins, flat, {"for": n.id}, true, false, Callable(), friendly_weight)) if not mins.is_empty() else ""
		d.secret = str(st.choose(w, "gainsayer_secret", secs, flat, {"for": n.id}, true, false, Callable(), friendly_weight)) if not secs.is_empty() else ""
		var p = st.choose(w, "gainsayer_person", pool, flat, {"for": n.id}, true, false, Callable(), friendly_weight)
		d.person = p.id if p != null else ""
	else:
		d.minion = str(w.pick(mins)) if not mins.is_empty() else ""
		d.secret = str(w.pick(secs)) if not secs.is_empty() else ""
		var p = w.pick(pool)
		d.person = p.id if p != null else ""
	return d


## Poisoned or Delusional, not under the evil lean (neutral, Friendly, or the Storyteller off): each fact
## rolled separately, wrong three times in four like the other gifts' broken readings (Michael, Dec 24). A
## wrong fact is false: a dealt Minion, the burden in play, the Demon. Friendly falsely rules out a Minion
## likely to show itself, the Changeling or the Scion, first (Quill, Dec 24). A fact that comes out right is
## drawn as for a healthy Gainsayer, except that the person is never evil's Demon frame (Michael, Dec 12: no
## broken reading clears it).
func _broken_neutral(w, n, st) -> Dictionary:
	var p_wrong: float = Tuning.Storyteller.SEER_BROKEN_WRONG
	var d: Dictionary = _healthy(w, n, st).duplicate()
	var wrong: Array = []
	var dealt: Array = dealt_minions(w)
	if not dealt.is_empty() and _roll(w, st, "gainsayer_broken_minion", p_wrong, n):
		if st != null:
			var shows := func(r): return float(Tuning.Roles.GAINSAYER.friendly_weight) if (st.lean == st.GOOD and str(r) in ["changeling", "scion"]) else 1.0
			d.minion = str(st.choose(w, "gainsayer_mistaken_minion", dealt, Callable(), {"for": n.id}, false, true, shows))
		else:
			d.minion = str(w.pick(dealt))
		wrong.append("minion")
	var live: String = secret_in(w)
	if live != "" and _roll(w, st, "gainsayer_broken_secret", p_wrong, n):
		d.secret = live
		wrong.append("secret")
	if w.demon_id != "" and _roll(w, st, "gainsayer_broken_person", p_wrong, n):
		d.person = w.demon_id
		wrong.append("person")
	elif st != null and d.person != "":
		var df: String = EvilFrames.frame(w, "demon")
		if df != "" and d.person == df:
			var others: Array = person_pool(w, n, st).filter(func(m): return m.id != df)
			if not others.is_empty():
				d.person = st.choose(w, "gainsayer_person", others, Callable(), {"for": n.id}, true).id
	return {"data": d, "wrong": wrong}


func _roll(w, st, kind: String, p: float, n) -> bool:
	if st == null:
		return w.chance(p)
	return st.choose_chance(w, kind, p, true, {"for": n.id}, false, true)


## Whether a broken fact goes evil's way under the evil lean: the lean's share of the time (LEAN_SHARE, 65%),
## otherwise rolled at the neutral rate. On Spiteful too, where other leaned choices hold every time, so that
## broken readings there aren't all alike (Quill, Dec 24; adopted by Michael).
func _lean_roll(w, st, kind: String, p: float, evil_if_true: bool, n) -> bool:
	var leaned: bool = st.rng.randf() < Tuning.Storyteller.LEAN_SHARE
	var result: bool = evil_if_true if leaned else st.rng.randf() < p
	st._count(kind, st.EVIL if leaned else "")
	st._log_choice(w, kind, st.EVIL if leaned else "", 2, result, {"for": n.id})
	return result


## Poisoned or Delusional under the evil lean (Michael, Dec 24): two lies and a truth, or two truths and a
## lie, never all true or all false.
## - The burden is usually true, being the easiest fact to check; but when Delusional is the one in play
##   it's usually false, naming Delusional, which nobody can disprove.
## - The Minion is usually false, naming a dealt Minion that's hard to confirm: the Poisoner and the
##   Revenant first.
## - The person is the Demon (a lie) or a Minion (true), but about one time in four a good soul (true),
##   never evil's Demon frame (Michael, Dec 24: otherwise proving the gift broken would prove the cleared
##   person evil). It's drawn last and settles the count.
func _broken_evil_lean(w, n, st) -> Dictionary:
	var p_wrong: float = Tuning.Storyteller.SEER_BROKEN_WRONG
	var d: Dictionary = _healthy(w, n, st)
	var wrong: Array = []
	var facts: int = 0
	var dealt: Array = dealt_minions(w)
	var live: String = secret_in(w)
	if live != "" and d.secret != "":
		facts += 1
		# evil_if_true: a false burden fact helps evil only when it hides Delusional.
		if _lean_roll(w, st, "gainsayer_broken_secret", p_wrong, live == "delusional", n):
			d.secret = live
			wrong.append("secret")
	elif live != "":
		# No burden left to name truly: the only fact there is would be a lie.
		d.secret = live
		facts += 1
		wrong.append("secret")
	elif d.secret != "":
		facts += 1  # no burden was dealt: the fact can only be true
	if not dealt.is_empty():
		facts += 1
		if d.minion == "" or _lean_roll(w, st, "gainsayer_broken_minion", p_wrong, true, n):
			d.minion = str(st.choose(w, "gainsayer_mistaken_minion", dealt, func(r): return hard_to_confirm(str(r)), {"for": n.id}, false, true))
			wrong.append("minion")
	elif d.minion != "":
		facts += 1
	var minions: Array = w.npcs.filter(func(m): return m.id in w.initial_minion_ids and m.id != n.id)
	var lie: bool
	if facts == 0:
		lie = true
	elif wrong.size() == facts:
		lie = false  # the others all lie: the person must be true
	elif wrong.is_empty():
		lie = true   # the others are all true: the person must lie
	else:
		lie = st.rng.randf() < 0.5
	var df: String = EvilFrames.frame(w, "demon")
	var goods: Array = person_pool(w, n, st).filter(func(m): return not m.is_evil() and m.id != df)
	# A good soul is a true fact: allowed unless the other facts are all true, when the person must lie.
	var truth_allowed: bool = not (facts > 0 and wrong.is_empty())
	if truth_allowed and not goods.is_empty() and st.rng.randf() < float(Tuning.Roles.GAINSAYER.broken_person_good_share):
		d.person = st.choose(w, "gainsayer_mistaken_person", goods, Callable(), {"for": n.id}, false, true).id
	elif lie or minions.is_empty():
		d.person = w.demon_id
		wrong.append("person")
	else:
		d.person = st.choose(w, "gainsayer_mistaken_person", minions, Callable(), {"for": n.id}, false, true).id
	return {"data": d, "wrong": wrong}


## How much naming this dealt Minion as absent helps evil: one whose presence is hard to confirm.
## A Poisoner leaves no sign of itself, and a Revenant shows only if it's hanged with a totem
## hidden; a Changeling's stolen faces or a Scion's rising would give it away sooner (Michael, Dec 24).
static func hard_to_confirm(role: String) -> float:
	return 1.0 if role in ["poisoner", "revenant"] else 0.0


# ---------------------------------------------------------------- holding back, and telling it

## Whether it still keeps a fact back.
static func holding(n) -> bool:
	return n.dialogue_memory.has(HELD)


## Whether the town has heard it say it's keeping something: its two-fact reading told before the town.
static func held_known(n) -> bool:
	return holding(n) and n.info_log.any(func(e): return str(e.get("role", "")) == "gainsayer" and bool(e.get("shared", false)))


func keeps_back(n) -> bool:
	return held_known(n)


## `key`: the line it calls for, "asked" or "last" (docs/design/gainsayer_lines.md), unless something else has brought it out already.
func tell_kept(w, n, why: String, key: String = "asked") -> void:
	if holding(n):
		var cause: Dictionary = release_cause(w, n)
		release_held(w, n, why, cause if not cause.is_empty() else {"key": key, "by": ""})


func drop_kept(n) -> void:
	n.dialogue_memory.erase(HELD)


## Why it would tell the kept fact now, or "" (Beadle, Dec 24): someone has claimed that burden before the
## town, or a Rumormonger's shared pair names it; it's up for hanging; four or fewer are alive. Asked outright (the
## podium, a Call on, the player in private), defending itself, and its last words come through tell_kept.
static func release_reason(w, n) -> String:
	return str(release_cause(w, n).get("why", ""))


## The same with which of the lines it calls for and whoever brought it on: {key, by, why}, or {}.
static func release_cause(w, n) -> Dictionary:
	if not holding(n) or not n.alive:
		return {}
	var kept: String = str(n.dialogue_memory[HELD].get("secret", ""))
	var claimants: Array = w.burden_claims.get(kept + ":public", [])
	if not claimants.is_empty():
		return {"key": "claimed", "by": str(claimants[-1]), "why": "someone claimed %s" % kept}
	for m in w.npcs:
		if m.claim_public and m.claimed_role == "rumormonger":
			for e in m.info_log:
				if str(e.get("role", "")) == "rumormonger" and bool(e.get("shared", false)) and str(e.get("data", {}).get("secret", "")) == kept:
					return {"key": "rumour", "by": m.id, "why": "a Rumormonger named %s" % kept}
	if w.meeting is Dictionary and str(w.meeting.get("pending", {}).get("nominee", "")) == n.id:
		return {"key": "last", "by": "", "why": "it's up for hanging"}
	if w.living().size() <= 4:
		return {"key": "few", "by": "", "why": "four or fewer are left"}
	return {}


## Tell the kept fact. Nobody has heard the first two yet: it joins them, and all three are told at once (nothing to say it's
## keeping). Otherwise it's a reading of its own, from the first night, shared by the usual ways from now on.
static func release_held(w, n, why: String, cause: Dictionary = {}) -> void:
	var held: Dictionary = n.dialogue_memory.get(HELD, {})
	n.dialogue_memory.erase(HELD)
	if str(held.get("secret", "")) == "":
		return
	var lie: bool = bool(held.get("fake", false))
	var at: int = first_untold(n)
	if at >= 0:
		var first: Dictionary = n.info_log[at]
		_change_own(w, n, at, func():
			first.data["secret"] = str(held.secret)
			first["text"] = reading_text(w, first.data)
			first.erase("holding")
			if not lie and not bool(held.get("true", true)):
				first["true"] = false
				first["why"] = str(held.get("cause", "poisoned")))
		w.dlog.think(n.id, "withhold", "Will tell all three facts at once, since %s." % why, {"gainsayer": first.data.secret, "lie": lie})
		return
	var d: Dictionary = {"minion": "", "secret": str(held.secret), "person": ""}
	var e: Dictionary = {"data": d, "text": reading_text(w, d, false, true), "day": 0, "role": "gainsayer", "shared": false,
		"true": bool(held.get("true", true)), "late": true, "cause": {"key": str(cause.get("key", "few")), "by": str(cause.get("by", ""))}}
	if lie:
		e["fake"] = true
		e["true"] = false
		e["why"] = "evil fabrication: " + str(held.get("why", "kept back, as a real Gainsayer might"))
	elif not e["true"]:
		e["why"] = str(held.get("cause", "poisoned"))
	n.info_log.append(e)
	# Logged as any reading is, so the end-of-case list of lies and false readings has it (game_screens._lies).
	if lie:
		w.dlog.add("fake_info", n.id, "", e, "%s (evil, bluffing gainsayer) tells what it kept back: %s [%s]" % [n.name, e.text, e.why])
	else:
		w.dlog.add("info", n.id, "", e, "%s (%s) tells what it kept back: %s%s" % [n.name, n.role, e.text, "" if e["true"] else "  [FALSE: %s]" % e.why])
	w.dlog.think(n.id, "withhold", "Tells the burden it kept back, since %s." % why, {"gainsayer": d.secret, "lie": lie})


## Where its first reading is in its log while nobody at all has heard it, or -1.
static func first_untold(n) -> int:
	for i in range(n.info_log.size()):
		var e: Dictionary = n.info_log[i]
		if str(e.get("role", "")) != "gainsayer" or e.get("late", false) or e.get("disowned", false):
			continue
		var key: String = "|" + load("res://sim/gifts.gd").telling_key(e)
		if e.get("shared", false) or load("res://sim/mind_answers.gd").told_privately(n, i) or n.told_to.keys().any(func(k): return str(k).ends_with(key)):
			return -1
		return i
	return -1


## Change its own untold reading, and what it (or a bluffer's good self) makes of it.
static func _change_own(w, n, at: int, change: Callable) -> void:
	var mind = load("res://sim/mind.gd")
	var e: Dictionary = n.info_log[at]
	if e.get("fake", false):
		var quiet: bool = e.get("quiet", false) and not e.get("heard", false)
		mind.shadow_hold_own_info(w, n, e, false)
		change.call()
		_relist(w, n, e)
		if not quiet:
			mind.shadow_hold_own_info(w, n, e, true)
		return
	var known: bool = n.applied_info > at
	if known:
		n.ledger.erase(mind.info_eid(n.id, e))
	change.call()
	_relist(w, n, e)
	if known:
		mind.apply_info(w, n, n, e, 1.0)


## The log keeps its own copy of a reading, and the end-of-case list of lies and false readings goes by that: it follows the version told, as
## Evil._rework_untold's does (Bailiff on #1460).
static func _relist(w, n, e: Dictionary) -> void:
	for le in w.dlog.entries:
		if le["type"] in ["info", "fake_info"] and le["actor"] == n.id and str(le["data"].get("role", "")) == "gainsayer" and not le["data"].get("late", false):
			le["data"] = e.duplicate(true)
			le["reason"] = "%s (evil, bluffing gainsayer) prepares: %s [%s]" % [n.name, e.text, str(e.get("why", "")).trim_prefix("evil fabrication: ")] if le["type"] == "fake_info" \
				else "%s (%s) learns: %s%s" % [n.name, n.role, e.text, "" if e.get("true", true) else "  [FALSE: %s]" % str(e.get("why", ""))]


## Each morning, for every living holder and bluffer (World._day_gifts).
static func check_all(w) -> void:
	for n in w.living():
		if holding(n):
			var cause: Dictionary = release_cause(w, n)
			if not cause.is_empty():
				release_held(w, n, cause.why, cause)


## At the meeting, before it tells its readings: the kept fact goes with them when a reason has come up.
func on_public_update(w, n, _lines: Array, _facts: Array, _mind) -> void:
	var cause: Dictionary = release_cause(w, n)
	if not cause.is_empty():
		release_held(w, n, cause.why, cause)


func on_public_claim(w, n, lines: Array, facts: Array, mind) -> void:
	on_public_update(w, n, lines, facts, mind)


func on_bluff_public(w, n, lines: Array, facts: Array, mind) -> void:
	_clear_someone_lesser(w, n)
	on_public_update(w, n, lines, facts, mind)


## The player, already told the first two, asks again: that's asking outright.
func answer_gift_custom(w, n, first_time: bool, tier: int, _lines: Array, _facts: Array, _mind, _night_name: Callable, _block_name: Callable) -> Dictionary:
	if not first_time and tier >= 4 and holding(n) and first_untold(n) < 0:
		release_held(w, n, "the Demonologist asked again", {"key": "asked"})
	return {}


## A bluffer coming out with its gift names, where it cleared someone good, one of little worth to the Demon: whoever is known
## to hold a spent or harmless gift first, then someone who has claimed nothing (Michael, Dec 24). Chosen now, since on the
## first night nobody had claimed.
static func _clear_someone_lesser(w, n) -> void:
	var at: int = first_untold(n)
	if at < 0 or not n.info_log[at].get("clears_good", false):
		return
	var e: Dictionary = n.info_log[at]
	var ids: Array = _bystanders_by_worth(w, n)
	if ids.is_empty() or _worth(w, n, str(e.data.person)) <= _worth(w, n, ids[0]):
		return
	var was: String = str(e.data.person)
	_change_own(w, n, at, func():
		e.data["person"] = ids[0]
		e["text"] = reading_text(w, e.data, holding(n))
		e["why"] = "evil fabrication: named %s, a good soul the Demon has little reason to kill, to look honest" % ids[0])
	w.dlog.think(n.id, "lie", "Clears %s instead of %s: a good soul worth less to the Demon." % [w.by_id[ids[0]].name, w.by_id[was].name], {"lie": true, "why": e["why"]})


## The good souls it could clear, those worth least to the Demon first; never evil's Demon frame.
static func _bystanders_by_worth(w, n) -> Array:
	var df: String = EvilFrames.frame(w, "demon")
	var ids: Array = w.living_good().filter(func(m): return m != n and m.id != df).map(func(m): return m.id)
	ids = w.shuffled(ids)
	var worth: Dictionary = {}
	for i in range(ids.size()):
		worth[ids[i]] = [_worth(w, n, ids[i]), i]
	ids.sort_custom(func(x, y): return worth[x] < worth[y])
	return ids


## What clearing this good soul would cost evil, by what the bluffer knows of their gift.
static func _worth(w, n, id: String) -> float:
	var Ev = load("res://sim/evil.gd")
	var role: String = Ev.known_role(n, w.by_id[id])
	return UNKNOWN_WORTH if role in ["", "none"] else Ev.public_claim_value(role, w.day)


## The kept fact keeps a claimed Gainsayer worth something to the Demon, once it has heard there's more
## (Beadle, Dec 24; adopted by Michael): Evil.kill_parts.
func kill_claim_spent(_w, n) -> bool:
	return not held_known(n)


# ---------------------------------------------------------------- evil's bluff

## Made on the first night, from what evil knows (Beadle, Dec 24; adopted by Michael). The Minion fact is
## always true: evil knows which Minions are in play. The burden is true when the Ill-Omened is in play, since evil
## knows who holds it; when it's on the script but not in play, "nobody is Ill-Omened" about half the time (Michael, Dec 25);
## otherwise a guess, Delusional about half the time (always would give bluffers away), and never a burden a teammate has claimed or means to claim. The person is mostly a
## good soul, only sometimes the Demon (a Demon bluffing it can't name itself), never evil's Demon frame (no
## evil bluff clears it; Michael, Dec 12). One the town trusts at first; when it comes out, one the Demon has little reason to kill
## (_clear_someone_lesser). It holds the burden back as often as a real one would.
func generate_bluff_reading(w, n, _plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	if w.day != 0:
		return {}
	var mins: Array = minions_out(w)
	var d: Dictionary = {"minion": str(w.pick(mins)) if not mins.is_empty() else "", "secret": _bluff_secret(w, n), "person": ""}
	var T: Dictionary = Tuning.Roles.GAINSAYER
	var df: String = EvilFrames.frame(w, "demon")
	var why: String = ""
	var r: float = w.rng.randf()
	var mates: Array = w.living().filter(func(m): return m != n and m.is_evil() and m.id != w.demon_id)
	if n.id != w.demon_id and w.by_id.has(w.demon_id) and r < float(T.bluff_demon_share):
		d.person = w.demon_id
		why = "cleared the Demon, %s, of being the Demon" % w.demon_id
	elif not mates.is_empty() and r < float(T.bluff_demon_share) + float(T.bluff_mate_share):
		var mate = w.pick(mates)
		d.person = mate.id
		why = "cleared %s, a fellow evil, of being the Demon" % mate.id
	else:
		var goods: Array = bluff_bystanders(w, n).filter(func(id): return id != df)
		if goods.is_empty():
			return {}
		var ST = load("res://sim/storyteller.gd")
		var rank: Array = ST.town_rank(w)
		var trusted: Array = goods.filter(func(id): return ST.is_trusted(rank, id))
		d.person = str(w.pick(trusted if not trusted.is_empty() else goods))
		why = "named %s, a good soul %s, to look honest" % [d.person, "the town trusts" if not trusted.is_empty() else "of the town"]
	n.dialogue_memory.erase(HELD)
	var clears_good: bool = d.person != "" and not w.by_id[d.person].is_evil()
	if _holds_back(w, n, d):
		n.dialogue_memory[HELD] = {"secret": d.secret, "fake": true, "why": "kept back the burden it claimed to learn, as a real Gainsayer might"}
		d.secret = ""
		return {"entry": {"data": d, "text": reading_text(w, d, true), "holding": true, "clears_good": clears_good}, "why": why}
	return {"entry": {"data": d, "text": reading_text(w, d), "clears_good": clears_good}, "why": why}


## The burden a bluffer names: see generate_bluff_reading.
static func _bluff_secret(w, n) -> String:
	var taken: Array = []
	for k in w.burden_claims:
		if str(k).ends_with(":public") and w.burden_claims[k].any(func(id): return w.by_id.has(id) and w.by_id[id].is_evil()):
			taken.append(str(k).trim_suffix(":public"))
	for id in w.evil_plan.get("burden_bluffs", {}):
		if id != n.id:
			taken.append(str(w.evil_plan["burden_bluffs"][id]))
	var secs: Array = w.case_script.secrets.filter(func(s): return not (str(s) in taken))
	if secs.is_empty():
		return ""
	if "ill_omened" in w.case_script.secrets:
		var live: String = secret_in(w)
		if live == "ill_omened":
			var others: Array = secs.filter(func(s): return s != "ill_omened")
			return str(w.pick(others)) if not others.is_empty() else ""
		# On the script but not in play, evil knows it: named about half the time, or always saying so would give the bluffer away
		# (Michael, Dec 25). Otherwise a guess, at the risk of being wrong.
		if "ill_omened" in secs:
			if secs.size() == 1 or w.chance(float(Tuning.Roles.GAINSAYER.bluff_omen_share)):
				return "ill_omened"
			secs = secs.filter(func(s): return s != "ill_omened")
	if "delusional" in secs and w.chance(float(Tuning.Roles.GAINSAYER.bluff_delusional_share)):
		return "delusional"
	var rest: Array = secs.filter(func(s): return s != "delusional")
	return str(w.pick(rest if not rest.is_empty() else secs))


## The same facts with a different good bystander named (FabricationCheck: a better lie).
func bluff_alternatives(w, n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var df: String = EvilFrames.frame(w, "demon")
	var holding_now: bool = holding(n)
	var out: Array = []
	var ids: Array = bluff_bystanders(w, n)
	var worth: Dictionary = {}
	for i in range(ids.size()):
		worth[ids[i]] = [_worth(w, n, ids[i]), i]
	ids.sort_custom(func(x, y): return worth[x] < worth[y])  # the least worth to the Demon first, as when it comes out
	for b in ids:
		if b == str(d.get("person", "")) or b == df:
			continue
		var d2: Dictionary = d.duplicate()
		d2["person"] = b
		var alt: Dictionary = {"data": d2, "text": reading_text(w, d2, holding_now), "clears_good": true}
		if holding_now:
			alt["holding"] = true
		out.append({"entry": alt, "why": "names %s instead" % b})
	return out.slice(0, 6)  # few, as cap_alternatives, but in that order
