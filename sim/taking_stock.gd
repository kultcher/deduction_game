## Taking stock, stage 2a (docs/design/npc_questions.md section 1; Michael, Dec 11 and 17): what an NPC
## makes of the town's hangings, said in private. For each person hanged, how sure it is they were
## evil or innocent, how many of the evil that makes dead against the deal's public count, and what
## that means now, always with doubt.
##
## A good soul says what it believes: its acting suspicion of the dead, so the town disagrees as its
## beliefs do. An evil soul speaks from its cover mind and chooses, by the blend-or-disrupt rule its
## other lies follow (Evil.blend_chance; Michael, Nov 18 and Dec 17): to blend, it says what the town
## publicly seems to think (Evil.town_view); to disrupt, it calls a hanged innocent one of them (the lull)
## or a hanged teammate innocent (doubt). It keeps to a reading it has said aloud
## (`stated`), so it doesn't contradict itself, and every lie is logged with its reason.
##
## The dead killed by the Demon get no opinion here (the Nov 10 rule stands for them): only the
## executed are taken stock of.

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const S = Tuning.TakingStock

const BANDS = ["evil_sure", "evil", "unsure", "good", "good_sure"]
const NUMBER_WORDS = ["none", "one", "two", "three", "four", "five", "six"]

static func _mind():
	return load("res://sim/mind.gd")

static func _evil():
	return load("res://sim/evil.gd")

static func _questions():
	return load("res://sim/npc_questions.gd")


## The executed dead, earliest first.
static func executed(w) -> Array:
	var out: Array = w.npcs.filter(func(d): return not d.alive and str(d.death_cause) == "executed")
	out.sort_custom(func(a, b): return int(a.death_day) < int(b.death_day) or (int(a.death_day) == int(b.death_day) and a.id < b.id))
	return out


## Whether the town knows the hanged soul `id` was evil for certain: a Revenant whose curse fell at
## its hanging names it before everyone (the public "curse" event). Neither the private question nor
## the public beat asks "did we hang the right one?" about it (Michael, Dec 21; playtest 73956).
## A Revenant hanged with no curse (no totem hidden, poisoned, or under the bell) isn't revealed, so
## it can still be asked about.
static func revealed_evil(w, id: String) -> bool:
	return w.public_log.any(func(e): return str(e.get("kind", "")) == "curse" and id in e.get("subjects", []))


## How many of the town are evil, as everyone knows from the deal: the Demon and its Minions.
static func evil_total(w) -> int:
	return 1 + int(C.SETUPS.get(w.n_npcs, {"minions": 1}).get("minions", 1))


static func band(v: float) -> String:
	if v >= S.SURE_EVIL:
		return "evil_sure"
	if v >= S.EVIL:
		return "evil"
	if v >= S.GOOD:
		return "unsure"
	if v >= S.SURE_GOOD:
		return "good"
	return "good_sure"


static func is_evil_band(b: String) -> bool:
	return b in ["evil_sure", "evil"]


static func is_good_band(b: String) -> bool:
	return b in ["good", "good_sure"]


## What the town publicly seems to think of t (Evil.town_view / public_heat): the view an evil soul
## blends into, matching how evil gauges the town elsewhere without reading private minds (Muse review on #1072; Michael, Dec 17).
static func town_band(w, t_id: String) -> String:
	if not w.by_id.has(t_id):
		return "unsure"
	return band(_evil().town_view(w, w.by_id[t_id]))


## What n says t was: {"band", "lie", "why"}. A good soul says what it believes; evil blends or
## disrupts. Evil keeps to the first answer it gives aloud, as its verdict flipping from day to day was
## close to a tell, unless the town's view has since crossed from one side to the other (Michael, Dec 21;
## Steward A6). Talk of them merely fading isn't a crossing: something new has to be said (review of
## #1248). One it has only settled for itself holds for the day.
## `aloud`: n says it now. Otherwise the caller only wants to know where n stands, and no lie is logged
## (Steward A7).
static func stated(w, n, t, aloud: bool = false) -> Dictionary:
	if w.proven_good(t.id):
		return {"band": "good_sure", "lie": false, "why": "proved good"}  # nobody argues with a proof
	# Nor with a Revenant's curse that fell before everyone (playtest 38229, finding 2: Kiran, Isolde and Jory each
	# counted none of the evil hanged after Merrin's, which gave all three away).
	if revealed_evil(w, t.id):
		return {"band": "evil_sure", "lie": false, "why": "its curse named it before the town"}
	if not n.is_evil():
		return {"band": band(_questions().level(w, n, t.id)), "lie": false, "why": ""}
	var said: Dictionary = w.evil_plan.get("stock_said", {}).get(n.id, {})
	if said.has(t.id) and _holds(w, t, said[t.id]):
		if aloud:
			_say(w, n, t, said[t.id])
		return said[t.id]
	var first: bool = said.is_empty()
	var p_blend: float = _evil().blend_chance(w, n, first)
	var draw: float = _questions()._draw(w, n, "stock_blend:" + t.id, 0x5E11 ^ t.id.hash())
	var truth_evil: bool = t.is_evil()
	var b: String
	var why: String
	if draw < p_blend:
		b = town_band(w, t.id)
		why = "blending with the town's view"
	elif truth_evil:
		b = "good"
		why = "doubt: casting the hanged %s as innocent, so the town thinks it erred" % ("Demon" if C.is_demon(t.role) else "teammate")
	else:
		b = "evil"
		why = "lull: calling a hanged innocent one of us, so the town thinks the evil thinned"
	var lie: bool = (is_evil_band(b) and not truth_evil) or (is_good_band(b) and truth_evil)
	var entry: Dictionary = {"band": b, "lie": lie, "why": why, "day": int(w.day), "town": town_band(w, t.id), "heat": _evil().heat_since(w, t, 0), "heard": w.public_log.size(), "aloud": false, "logged": false}
	if not w.evil_plan.has("stock_said"):
		w.evil_plan["stock_said"] = {}
	if not w.evil_plan["stock_said"].has(n.id):
		w.evil_plan["stock_said"][n.id] = {}
	w.evil_plan["stock_said"][n.id][t.id] = entry
	if aloud:
		_say(w, n, t, entry)
	return entry


## Whether evil's settled answer about t still stands (stated).
static func _holds(w, t, e: Dictionary) -> bool:
	if int(w.day) in [int(e.get("day", -1)), int(e.get("said_day", -1))]:
		return true  # settled today, or said again today
	if not bool(e.get("aloud", false)):
		return false
	var was: String = str(e.get("town", "unsure"))
	# The town's mood kept from then, plus what's been said since: neither old talk fading nor a speaker
	# turning evil since can move it (review of #1248).
	var now: String = band(clampf(Tuning.Evil.PUBLIC_HEAT_BASE + float(e.get("heat", 0.0)) + _evil().heat_since(w, t, int(e.get("heard", 0))), 0.0, 1.0))
	return not ((is_evil_band(was) and is_good_band(now)) or (is_good_band(was) and is_evil_band(now)))


## Evil's answer given aloud: kept from now on, and logged the first time.
static func _say(w, n, t, e: Dictionary) -> void:
	e["aloud"] = true
	e["said_day"] = int(w.day)
	if bool(e.get("logged", false)):
		return
	e["logged"] = true
	var b: String = str(e.band)
	var why: String = str(e.why)
	var truth_evil: bool = t.is_evil()
	if bool(e.lie):
		w.dlog.think(n.id, "lie", "Says %s was %s: %s." % [t.name, "one of the evil" if is_evil_band(b) else "innocent", why],
			{"use": "taking_stock", "target": t.id, "band": b})
	elif truth_evil and is_evil_band(b):
		w.dlog.think(n.id, "evil_use", "Agrees %s was rightly hanged, as the town thinks: it makes me look like one of them." % t.name,
			{"use": "stock_credibility", "target": t.id, "band": b})


## Evil's count given aloud rests on what it makes of each one hanged: it keeps to those from now on, and
## the lies in it are logged once, together.
static func say_count(w, n) -> void:
	if not n.is_evil():
		return
	var names: PackedStringArray = []
	for d in executed(w):
		var e: Dictionary = stated(w, n, d)
		if not e.has("aloud"):
			continue  # proven good: no choice of its own
		e["aloud"] = true
		e["said_day"] = int(w.day)
		if bool(e.lie) and not bool(e.logged) and not bool(e.get("counted", false)):
			e["counted"] = true
			names.append("%s %s" % [d.name, "one of the evil" if is_evil_band(str(e.band)) else "innocent"])
	if not names.is_empty():
		w.dlog.think(n.id, "lie", "Its count of the evil hanged takes %s, which it knows is false." % ", ".join(names),
			{"lie": true, "use": "stock_count", "why": "keeping its count in step with what it says of the hanged"})


## n's count of the evil hanged: {"low", "high", "total"}. Sure ones count in low; the ones it can't
## call add to high.
static func count(w, n) -> Dictionary:
	var low: int = 0
	var maybe: int = 0
	for d in executed(w):
		var b: String = str(stated(w, n, d).band)
		if is_evil_band(b):
			low += 1
		elif b == "unsure":
			maybe += 1
	var total: int = evil_total(w)
	var cap: int = maxi(0, total - 1)  # at least one evil (the living Demon) is still alive while the game runs
	return {"low": mini(low, cap), "high": mini(low + maybe, cap), "total": total}


static func number_word(k: int) -> String:
	return NUMBER_WORDS[k] if k >= 0 and k < NUMBER_WORDS.size() else str(k)


static func range_words(low: int, high: int) -> String:
	if low == high:
		return number_word(low)
	if high == low + 1:
		return "%s or %s" % [number_word(low), number_word(high)]
	return "%s to %s" % [number_word(low), number_word(high)]


static func verdict_line(w, n, t) -> Dictionary:
	var b: String = str(stated(w, n, t, true).band)
	var fallback: String = {
		"evil_sure": "%s was one of them. I'm near certain of it.",
		"evil": "I think %s was one of them.",
		"unsure": "I still can't say what %s was.",
		"good": "I fear %s was innocent.",
		"good_sure": "%s was innocent, I'm near certain. That's on all of us.",
	}[b] % t.name
	return _mind().say_voiced(n, "stock_" + b, fallback, {"subject": t.name})


## "By my count, we've hanged one of the three evil, maybe two. If I'm right, the Demon's Minions
## are thinned." Always with a doubt in it: the count is n's, not the truth.
static func count_lines(w, n) -> Array:
	var c: Dictionary = count(w, n)
	say_count(w, n)
	var total: String = number_word(int(c.total))
	var lines: Array = []
	if int(c.high) == 0:
		lines.append(_mind().say_voiced(n, "stock_count_none", "By my count, we've not hanged one of the %s evil yet." % total, {"total": total}))
	elif int(c.low) == int(c.high):
		lines.append(_mind().say_voiced(n, "stock_count", "By my count, we've hanged %s of the %s evil." % [number_word(int(c.low)), total],
			{"count": number_word(int(c.low)), "total": total}))
	else:
		lines.append(_mind().say_voiced(n, "stock_count_range", "By my count, we've hanged %s of the %s evil, maybe %s." % [number_word(int(c.low)), total, number_word(int(c.high))],
			{"count": number_word(int(c.low)), "most": number_word(int(c.high)), "total": total}))
	if int(c.high) == 0:
		lines.append(_mind().say_voiced(n, "stock_meaning_full", "If that's so, evil is still at full strength."))
	elif int(c.low) == 0:
		lines.append(_mind().say_voiced(n, "stock_meaning_uncertain", "If we've missed them, evil may still be at full strength."))
	elif int(c.high) >= int(c.total) - 1:
		lines.append(_mind().say_voiced(n, "stock_meaning_alone", "If I'm right, the Demon may be alone now."))
	else:
		lines.append(_mind().say_voiced(n, "stock_meaning_thinned", "If I'm right, the Demon's Minions are thinned."))
	return lines


## Asked about someone who was hanged: what n makes of them, and its count (Michael, Dec 17: the Nov 10
## "no opinion of the dead" is lifted for the executed only).
static func private_take(w, n, t) -> Dictionary:
	var st: Dictionary = stated(w, n, t)
	var lines: Array = [verdict_line(w, n, t)]
	lines.append_array(count_lines(w, n))
	var facts: Array = []
	if is_evil_band(str(st.band)):
		facts.append({"kind": "opinion", "subject": [t.id], "source": n.id, "text": "%s thinks %s was one of the evil." % [n.name, t.name]})
	elif is_good_band(str(st.band)):
		facts.append({"kind": "opinion", "subject": [t.id], "source": n.id, "text": "%s thinks %s was innocent." % [n.name, t.name]})
	if not n.is_evil():
		w.dlog.think(n.id, "opinion", "Takes stock of %s: %s (%.2f)." % [t.id, st.band, _questions().level(w, n, t.id)])
	return {"lines": lines, "facts": facts}


# ------------------------------------------------------------------ the meeting beat (stage 2b)

## The meeting beat (Michael, Dec 11 and 17): from the meeting after the second hanging, the town may
## take stock of the latest hanged before nominations open. One to three speak: the clearest views
## first, and a dissenting one when the town is split. It stands apart from the meeting's flow of
## talk, so it doesn't count toward who fades into the background. It happens at most once a game, with
## a chance on each day it could (Michael, Dec 18: less scripted).

## The hanged person the town takes stock of at today's meeting, or null: the latest hanging, if it
## was yesterday's and at least the second, the beat hasn't happened yet this game, and today's draw
## falls under BEAT_CHANCE (Michael, Dec 18). Every reader (the beat, its room strip and trust, the
## player's agree/disagree prompt, the autoplay bot) goes through here. The beat happening today keeps
## it open for the rest of today's meeting.
static func beat_target(w):
	var ex: Array = executed(w)
	if ex.size() < 2:
		return null
	var latest = ex[ex.size() - 1]
	if int(latest.death_day) != int(w.day) - 1:
		return null
	if revealed_evil(w, latest.id):
		return null  # a revealed Revenant: no question whether we hanged the right one (Michael, Dec 21)
	if w.stock_beat_day >= 0 and w.stock_beat_day != int(w.day):
		return null  # once a game (Michael, Dec 18)
	if w.stock_beat_day < 0 and beat_draw(w) >= S.BEAT_CHANCE:
		return null
	return latest


## Today's draw for the beat: the town's, not any one NPC's, seeded by the case and the day as
## NpcQuestions._draw is, and steerable through `w.decision_draw_override` (id "town", topic
## "stock_beat") for tests (#1016).
static func beat_draw(w) -> float:
	var d: float = load("res://sim/mind_dialogue.gd")._day_roll("%d:town" % int(w.seed_value), w.day, 0x5E22)
	if w.decision_draw_override.is_valid():
		d = float(w.decision_draw_override.call(w.day, w.phase, "town", "stock_beat", "", "", d, 0))
	return d


## How clear n's view of t is: 2 near certain either way, 1 leaning, 0 can't say.
static func clarity(b: String) -> int:
	return 2 if b in ["evil_sure", "good_sure"] else (1 if b in ["evil", "good"] else 0)


## Who speaks: the clearest first (ties by a fixed draw), then the clearest who says the opposite, then
## one more only if near certain. Those who can't say don't speak; nor do the silenced.
static func beat_speakers(w, t) -> Array:
	var cand: Array = []
	for n in w.living():
		if n.silenced:
			continue
		var b: String = str(stated(w, n, t).band)
		var c: int = clarity(b)
		if c == 0:
			continue
		cand.append({"n": n, "band": b, "c": c, "draw": _questions()._draw(w, n, "stock_beat_speaker", 0x5E21)})
	cand.sort_custom(func(a, b): return a.c > b.c or (a.c == b.c and a.draw < b.draw))
	if cand.is_empty():
		return []
	var out: Array = [cand[0]]
	var first_evil: bool = is_evil_band(str(cand[0].band))
	for e in cand:
		if is_evil_band(str(e.band)) != first_evil:
			out.append(e)
			break
	for e in cand:
		if out.size() >= 3:
			break
		if not out.has(e) and int(e.c) == 2:
			out.append(e)
	return out


## Where each listener stands on "t was one of them", for the room strip: "already" (agrees),
## "partly" (can't say), "unconvinced" (thinks them innocent).
static func room_kind(b: String) -> String:
	return "already" if is_evil_band(b) else ("unconvinced" if is_good_band(b) else "partly")


static func room_text(n, b: String) -> String:
	match room_kind(b):
		"already":
			return str(_mind().say_voiced(n, "stock_room_evil", "One of them, I'd say.").get("text", ""))
		"unconvinced":
			return str(_mind().say_voiced(n, "stock_room_good", "Innocent, I fear.").get("text", ""))
	return str(_mind().say_voiced(n, "stock_room_unsure", "Hard to say.").get("text", ""))


## The beat: {"target", "lines" (speech, the room strip on the first), "speakers"}, or {} when there's
## nothing to take stock of. Saying it works as an accusation does on trust (Michael, Dec 17): a
## listener who reads t the same way as a speaker warms to them (Social.agreement_trust).
static func beat(w, heading: String) -> Dictionary:
	var t = beat_target(w)
	if t == null:
		return {}
	var speakers: Array = beat_speakers(w, t)
	if speakers.is_empty():
		return {}
	var lines: Array = []
	var spoken_by: Array = []
	for i in speakers.size():
		var s = speakers[i].n
		spoken_by.append(s.id)
		lines.append(verdict_line(w, s, t))
		var cl: Array = count_lines(w, s)
		lines.append(cl[0])
		if i == 0:
			lines.append(cl[1])  # what it means: the first speaker only, so the beat stays short
	var people: Array = []
	for n in w.living():
		if n.silenced or n.id in spoken_by:  # silenced folk have no voice in the room strip (Muse review on #1073)
			continue
		var b: String = str(stated(w, n, t, true).band)
		var said: String = room_text(n, b)
		people.append({"speaker": n.id, "name": n.name, "text": said, "own": said, "kind": room_kind(b)})
	var ordered: Array = []
	for k in ["convinced", "already", "partly", "unconvinced"]:
		ordered.append_array(people.filter(func(p): return p.kind == k))
	if not ordered.is_empty():
		for i in lines.size():
			var line: Dictionary = lines[i].duplicate()
			if i == 0:
				line["room"] = {"heading": heading, "people": ordered}
			else:
				line["room_hold"] = true
			lines[i] = line
	var Social = load("res://sim/social.gd")
	for sp in speakers:
		var dir_evil: bool = is_evil_band(str(sp.band))
		for l in w.living():
			if l == sp.n:
				continue
			var lb: String = str(stated(w, l, t).band)
			if (dir_evil and is_evil_band(lb)) or (not dir_evil and is_good_band(lb)):
				Social.agreement_trust(w, l, sp.n.id, "took stock of %s as I do" % t.id)
	w.stock_beat_day = int(w.day)  # once a game (Michael, Dec 18)
	w.dlog.add("stock_beat", "town", t.id, {"speakers": spoken_by, "bands": speakers.map(func(e): return e.band)})
	return {"target": t.id, "lines": lines, "speakers": spoken_by}
