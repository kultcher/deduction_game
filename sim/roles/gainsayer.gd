## Gainsayer role definition and simulation hooks (docs/roles/gainsayer.md; Michael, Dec 24).
##
## Starts knowing three facts, learned together on the first night:
##   data["minion"]  a Minion role on the script that wasn't dealt ("" if none can be named)
##   data["secret"]  a burden on the script that wasn't dealt ("" if none can be named)
##   data["person"]  a living person, never the Gainsayer, who isn't the Demon at case start
## The facts are about case start: the Scion can be named, since it isn't the Demon then.
## The person can be a Minion: the fact clears them of being the Demon, not of being evil.
extends "res://sim/role_def.gd"

const EvilFrames = preload("res://sim/evil_frames.gd")


func _init() -> void:
	id = "gainsayer"
	display_name = "Gainsayer"
	align = "good"
	kind = "info"
	tags = ["first_night_info"]
	status = "experimental"
	first_night = true
	desc = "Starts knowing one Minion and one burden that aren't in play, and one person who isn't the Demon."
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
	if str(d.get("person", "")) != "":
		parts.append("%s not the Demon" % nm.call(str(d["person"])))
	return ", ".join(PackedStringArray(parts))


## The spoken reading. Draft wording, for Michael (player-facing wording is his).
static func reading_text(w, d: Dictionary) -> String:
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
	if parts.size() == 1:
		return "I learned that %s" % parts[0]
	if parts.size() == 2:
		return "I learned that %s, and that %s" % parts
	return "I learned that %s, that %s, and that %s" % parts


# ---------------------------------------------------------------- what's in play

## Minion roles on the script that weren't dealt.
static func minions_out(w) -> Array:
	var dealt: Array = dealt_minions(w)
	return w.case_script.minions.filter(func(r): return not (str(r) in dealt))


## Minion roles dealt at case start. Read on the first night, before any Scion could rise.
static func dealt_minions(w) -> Array:
	var out: Array = []
	for id in w.initial_minion_ids:
		if w.by_id.has(id):
			out.append(str(w.by_id[id].role))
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


## Who a healthy Gainsayer could name: anyone but itself and the Demon.
static func person_pool(w, n) -> Array:
	return w.npcs.filter(func(m): return m != n and m.id != w.demon_id)


## A Marked soul is weighted against (Michael, Dec 24): it "may register as the Demon".
static func person_weight(m) -> float:
	return float(Tuning.Roles.GAINSAYER.marked_weight) if str(m.secret_mod) == "marked" else 1.0


func _weighted_pick(w, pool: Array):
	var total: float = 0.0
	for m in pool:
		total += person_weight(m)
	if total <= 0.0:
		return w.pick(pool)
	var r: float = w.rng.randf() * total
	for m in pool:
		r -= person_weight(m)
		if r < 0.0:
			return m
	return pool[-1]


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
	return {"data": d, "true": wrong.is_empty(), "text": reading_text(w, d)}


func _healthy(w, n, st) -> Dictionary:
	var mins: Array = minions_out(w)
	var secs: Array = secrets_out(w)
	var pool: Array = person_pool(w, n)
	var d: Dictionary = {"minion": "", "secret": "", "person": ""}
	if st != null:
		d.minion = str(st.choose(w, "gainsayer_minion", mins, Callable(), {"for": n.id}, true)) if not mins.is_empty() else ""
		d.secret = str(st.choose(w, "gainsayer_secret", secs, Callable(), {"for": n.id}, true)) if not secs.is_empty() else ""
		var p = st.choose(w, "gainsayer_person", pool, Callable(), {"for": n.id}, true, false, func(m): return person_weight(m))
		d.person = p.id if p != null else ""
	else:
		d.minion = str(w.pick(mins)) if not mins.is_empty() else ""
		d.secret = str(w.pick(secs)) if not secs.is_empty() else ""
		var p = _weighted_pick(w, pool) if not pool.is_empty() else null
		d.person = p.id if p != null else ""
	return d


## Poisoned or Delusional, not under the evil lean: each fact rolled separately, wrong three
## times in four like the other gifts' broken readings (Michael, Dec 24). A wrong fact is false:
## a dealt Minion, the burden in play, the Demon. A fact that comes out right is drawn as for a
## healthy Gainsayer, except that the person is never evil's Demon frame (Michael, Dec 12: no
## broken reading clears it).
func _broken_neutral(w, n, st) -> Dictionary:
	var p_wrong: float = Tuning.Storyteller.SEER_BROKEN_WRONG
	var healthy: Dictionary = _healthy(w, n, st)
	var d: Dictionary = healthy.duplicate()
	var wrong: Array = []
	var dealt: Array = dealt_minions(w)
	if not dealt.is_empty() and _roll(w, st, "gainsayer_broken_minion", p_wrong, n):
		d.minion = str(st.choose(w, "gainsayer_mistaken_minion", dealt, Callable(), {"for": n.id}, false, true)) if st != null else str(w.pick(dealt))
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
			var others: Array = person_pool(w, n).filter(func(m): return m.id != df)
			if not others.is_empty():
				var p = st.choose(w, "gainsayer_person", others, Callable(), {"for": n.id}, true, false, func(m): return person_weight(m))
				d.person = p.id
	return {"data": d, "wrong": wrong}


func _roll(w, st, kind: String, p: float, n) -> bool:
	if st == null:
		return w.chance(p)
	return st.choose_chance(w, kind, p, true, {"for": n.id}, false, true)


## Poisoned or Delusional under the evil lean (Michael, Dec 24): two lies and a truth, or two
## truths and a lie, never all true or all false.
## - The burden is usually true, being the easiest fact to check; but when Delusional is the one
##   in play it's usually false, naming Delusional, which nobody can disprove.
## - The Minion is usually false, naming a dealt Minion that's hard to confirm: the Poisoner and
##   the Revenant first.
## - The person is the Demon (a lie) or a Minion (true), so it clears evil either way. It's drawn
##   last and settles the count.
## "Usually" is the lean's share (Storyteller.choose_chance leaning evil); the rest is drawn at the
## neutral rate. Never a good soul, so it never clears evil's Demon frame.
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
		if st.choose_chance(w, "gainsayer_broken_secret", p_wrong, live == "delusional", {"for": n.id}, false, true):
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
		if d.minion == "" or st.choose_chance(w, "gainsayer_broken_minion", p_wrong, true, {"for": n.id}, false, true):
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
	if lie or minions.is_empty():
		d.person = w.demon_id
		wrong.append("person")
	else:
		var m = st.choose(w, "gainsayer_mistaken_person", minions, Callable(), {"for": n.id}, false, true)
		d.person = m.id
	return {"data": d, "wrong": wrong}


## How much naming this dealt Minion as absent helps evil: one whose presence is hard to confirm.
## A Poisoner leaves no sign of itself, and a Revenant shows only if it's hanged with a totem
## hidden; a Changeling's stolen faces or a Scion's rising would give it away sooner (Michael, Dec 24).
static func hard_to_confirm(role: String) -> float:
	return 1.0 if role in ["poisoner", "revenant"] else 0.0


# ---------------------------------------------------------------- evil's bluff

## Made on the first night, from what evil knows. The Minion fact is always true: evil knows
## which Minions are in play. The burden is true whenever the Ill-Omened is on the script, since
## evil knows who holds it: if it's in play, any other burden; if not, the Ill-Omened itself.
## Otherwise it's a guess, and Delusional is the safest one, since its holder doesn't know they
## carry it. The person is the prize: the Demon, a teammate, or a good bystander, never evil's
## Demon frame (no evil bluff clears it; Michael, Dec 12).
func generate_bluff_reading(w, n, _plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	if w.day != 0:
		return {}
	var mins: Array = minions_out(w)
	var d: Dictionary = {"minion": str(w.pick(mins)) if not mins.is_empty() else "", "secret": _bluff_secret(w), "person": ""}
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
		d.person = str(w.pick(goods))
		why = "named %s, a good soul, to look honest" % d.person
	return {"entry": {"data": d, "text": reading_text(w, d)}, "why": why}


static func _bluff_secret(w) -> String:
	var secs: Array = w.case_script.secrets
	if secs.is_empty():
		return ""
	if "ill_omened" in secs:
		var live: String = secret_in(w)
		if live == "ill_omened":
			var others: Array = secs.filter(func(s): return s != "ill_omened")
			return str(w.pick(others)) if not others.is_empty() else ""
		return "ill_omened"
	if "delusional" in secs:
		return "delusional"
	return str(w.pick(secs))


## The same facts with a different good bystander named (FabricationCheck: a better lie).
func bluff_alternatives(w, n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var df: String = EvilFrames.frame(w, "demon")
	var out: Array = []
	for b in bluff_bystanders(w, n):
		if b == str(d.get("person", "")) or b == df:
			continue
		var d2: Dictionary = d.duplicate()
		d2["person"] = b
		out.append({"entry": {"data": d2, "text": reading_text(w, d2)}, "why": "names %s instead" % b})
	return cap_alternatives(w, out)
