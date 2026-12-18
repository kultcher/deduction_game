## Taking stock, stage 2a (docs/design/npc_questions.md section 1; Michael, Dec 11 and 17): what an NPC
## makes of the town's hangings, said in private. For each person hanged, how sure it is they were
## evil or innocent, how many of the evil that makes dead against the deal's public count, and what
## that means now, always with doubt.
##
## A good soul says what it believes: its acting suspicion of the dead, so the town disagrees as its
## beliefs do. An evil soul speaks from its cover mind and chooses, by the blend-or-disrupt rule its
## other lies follow (Evil.blend_chance; Michael, Nov 18 and Dec 17): to blend, it says what the town
## publicly seems to think (Evil.town_view); to disrupt, it calls a hanged innocent one of them (the lull)
## or a hanged teammate innocent (doubt). Once said, its reading of that person holds for the day, so it doesn't
## contradict itself, and every lie is logged with its reason.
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
## disrupts, and holds to what it said for the day.
static func stated(w, n, t) -> Dictionary:
	if w.proven_good(t.id):
		return {"band": "good_sure", "lie": false, "why": "proved good"}  # nobody argues with a proof
	if not n.is_evil():
		return {"band": band(_questions().level(w, n, t.id)), "lie": false, "why": ""}
	var said: Dictionary = w.evil_plan.get("stock_said", {}).get(n.id, {})
	if said.has(t.id) and int(said[t.id].get("day", -1)) == int(w.day):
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
	var entry: Dictionary = {"band": b, "lie": lie, "why": why, "day": int(w.day)}
	if not w.evil_plan.has("stock_said"):
		w.evil_plan["stock_said"] = {}
	if not w.evil_plan["stock_said"].has(n.id):
		w.evil_plan["stock_said"][n.id] = {}
	w.evil_plan["stock_said"][n.id][t.id] = entry
	if lie:
		w.dlog.think(n.id, "lie", "Says %s was %s: %s." % [t.name, "one of the evil" if is_evil_band(b) else "innocent", why],
			{"use": "taking_stock", "target": t.id, "band": b})
	elif truth_evil and is_evil_band(b):
		w.dlog.think(n.id, "evil_use", "Agrees %s was rightly hanged, as the town thinks: it makes me look like one of them." % t.name,
			{"use": "stock_credibility", "target": t.id, "band": b})
	return entry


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
	var b: String = str(stated(w, n, t).band)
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
