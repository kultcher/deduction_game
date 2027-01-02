## Contesting a relayed dead reading (Michael, Dec 21): when someone tells the town, at the meeting's
## late relay, a reading a dead soul gave them, a living soul the dead told something different for
## that night answers before the town ("That isn't what they told me"), and the town weighs the two
## accounts against each other.
##   - Good side: a living good soul the dead told a different reading in that gift for that night
##     (its own firsthand hearsay, as Social.dead_reading_swap checks) always answers, unless
##     silenced. Usually it catches a reading evil invented for the dead (smarter evil 3.3), but an
##     honest relay that clashes with what it was told is answered too.
##   - Evil side: when the relay is true, speaks against evil, and an evil soul could believably
##     have talked with the dead (as Evil.dead_invention requires), that soul may answer with a
##     reading the dead "told it" instead. Drawn once per evil soul, dead soul and night, at the
##     chance Michael set for inventing a reading for the dead (DEAD_INVENTION_CHANCE; the same act,
##     told as an answer; small call, Dec 21).
##   - Both answers use the same line, card and weighing, so nothing the player sees sets them apart;
##     only the log's lie and its reason differ.
## At most one answer per relay; a good soul answers before evil is considered.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Gifts = preload("res://sim/gifts.gd")

## The reading `src` (dead) told `l` itself that `e` should match: the same night, gift and telling (Gifts.night_key).
## Firsthand hearsay, not passed on, not anonymous; or null.
static func firsthand(l, src_id: String, e: Dictionary):
	for h in l.hearsay:
		if str(h.get("kind", "")) != "reading" or str(h.get("from", "")) != src_id or str(h.get("via", "")) != src_id or h.get("anon", false):
			continue
		var o: Dictionary = h.get("entry", {})
		if Gifts.night_key(o) == Gifts.night_key(e):
			return o
	return null

## The same content, with list order ignored (Social.reading_data_key, as dead_reading_swap uses).
static func same_data(a: Dictionary, b: Dictionary) -> bool:
	var Social = load("res://sim/social.gd")
	return Social.reading_data_key(a.get("data", {})) == Social.reading_data_key(b.get("data", {}))

## Who answers teller's late relay of src's reading e, and with what: {who, entry, evil, why}, or {}
## for nobody. `relay_true`: the teller told what the dead really said (false for evil's invention).
static func find(w, teller, src, e: Dictionary, relay_true: bool) -> Dictionary:
	if src.alive:
		return {}
	var night: int = int(e.get("day", -1))
	var role: String = str(e.get("role", ""))
	for l in w.living():
		if l == teller or l.is_evil() or l.silenced:
			continue
		var fh = firsthand(l, src.id, e)
		if fh != null and not same_data(fh, e):
			return {"who": l.id, "entry": fh, "evil": false, "why": ""}
	if not relay_true or teller.is_evil():
		return {}  # evil doesn't undercut its own team's telling
	var Evil = load("res://sim/evil.gd")
	if not Evil.info_implicates(w, e) or w.evil_plan.is_empty():
		return {}
	var plan: Dictionary = w.evil_plan
	if not plan.has("relay_contests"):
		plan["relay_contests"] = {}
	var recs: Dictionary = plan["relay_contests"]
	for m in w.living():
		if not m.is_evil() or m == teller or m.silenced:
			continue
		var talked: int = int(m.talked_with.get(src.id, -1))
		# A reading of that night needs a talk after it, by the dead's last day: the same timing
		# Evil.invention_night allows (Codex on #1234: talked on day N tells nothing of night N).
		if talked < 0 or talked > int(src.death_day) or night > Evil.invention_night(src, talked, role):
			continue  # it couldn't say the dead told it anything about that night
		var key: String = "%s:%s:%d:%s" % [m.id, src.id, night, role]
		if recs.has(key):
			# Not once the Demon frame has moved to someone it clears (the stand-in review of #1291).
			if bool(recs[key].get("on", false)) and not load("res://sim/evil_frames.gd").clears_demon_frame(w, recs[key]["entry"]) \
					and not load("res://sim/heard_records.gd").contradicts(w, m, recs[key]["entry"], src.id):
				return {"who": m.id, "entry": recs[key]["entry"], "evil": true, "why": str(recs[key].get("why", ""))}
			continue
		var alt: Dictionary = _evil_version(w, m, src, role, night)
		if alt.is_empty() or same_data(alt["entry"], e):
			continue
		var rec := {"entry": alt["entry"], "why": str(alt.get("why", "")), "drawn": w.day,
			"on": w.decision_roll(m, "relay_contest", Tuning.Evil.DEAD_INVENTION_CHANCE, {"dead": src.id, "teller": teller.id}, src.id)}
		recs[key] = rec
		w.dlog.think(m.id, "relay_contest", ("Will answer %s's telling of the late %s's reading with another: %s." if rec["on"] else "Could answer %s's telling of the late %s's reading with another (%s), but won't.") % [teller.name, src.name, rec["why"]],
			{"dead": src.id, "teller": teller.id, "on": rec["on"], "night": night})
		if rec["on"]:
			return {"who": m.id, "entry": rec["entry"], "evil": true, "why": rec["why"]}
	return {}

## The reading evil's soul m says the dead told it instead: one it already committed to for that
## dead soul and night (Evil.dead_invention), else a fresh one in the dead's gift pointing where
## evil's frames point. {entry, why} or {}.
static func _evil_version(w, m, src, role: String, night: int) -> Dictionary:
	var Evil = load("res://sim/evil.gd")
	var EvilFrames = load("res://sim/evil_frames.gd")
	var inv: Dictionary = w.evil_plan.get("dead_inventions", {}).get("%s:%s" % [m.id, src.id], {})
	if bool(inv.get("on", false)) and int(inv.get("night", -2)) == night and str(inv.get("entry", {}).get("role", "")) == role:
		# One that clears the Demon frame now is kept quiet; a different one would contradict it if it's been
		# told (the stand-in review of #1291).
		return {} if EvilFrames.clears_demon_frame(w, inv["entry"]) or load("res://sim/heard_records.gd").contradicts(w, m, inv["entry"], src.id) else {"entry": inv["entry"], "why": str(inv.get("why", ""))}
	var s_read: String = EvilFrames.bluff_target(w, role, false, m.id)
	if s_read == "":
		s_read = str(w.evil_plan.get("scapegoat", ""))
	if s_read == "" or not w.by_id.has(s_read):
		return {}
	var r: Dictionary = Evil._fake_dead_reading(w, m, src, role, s_read, night, true)
	if r.is_empty() or (bool(r.get("frames", false)) and EvilFrames.all_braked(w, m.id)):
		return {}
	# Some factories pick their own date (the Coroner's, by a death): only an answer about the
	# contested night (Codex on #1234, as Evil.dead_invention checks).
	if int(r.get("entry", {}).get("day", -1)) != night:
		return {}
	# No evil plant clears the Demon frame (Michael, Dec 12).
	if EvilFrames.clears_demon_frame(w, r["entry"]) or load("res://sim/heard_records.gd").contradicts(w, m, r["entry"], src.id):
		return {}
	return {"entry": r["entry"], "why": "the true reading pointed at us; " + str(r.get("why", ""))}

## How listener l takes the two accounts, once the answer is given. Returns "teller", "contester"
## or "neither", and applies the version it takes at the weight a single late relay lands with.
## Lantern's review (Dec 21): only one version per listener, since two from the same dead soul,
## night and gift would read as the dead contradicting themselves.
##   - A listener the dead told that night's reading itself keeps its own and takes the version that
##     matches it, if any (Social.dead_reading_swap doubts the teller whose version clashes).
##   - A listener that already holds a version, heard second-hand before, keeps it: first impressions
##     stick (Lantern's option b). Nothing new is applied; it counts with the side it holds.
##   - Otherwise it sides with the teller it trusts more, and takes neither on a tie.
## Neither teller loses trust with it: it can't tell who lied (a new mechanic if ever wanted).
static func weigh(w, l, teller, contester, src, e: Dictionary, alt: Dictionary) -> String:
	var Social = load("res://sim/social.gd")
	var Mind = load("res://sim/mind.gd")
	var clash_teller: bool = Social.dead_reading_swap(w, l, teller.id, src, e)
	var clash_contester: bool = Social.dead_reading_swap(w, l, contester.id, src, alt)
	var side: String = "neither"
	var held: Array = held_versions(l, src.id, int(e.get("day", -1)), str(e.get("role", "")))
	# Not the other telling of that night, which this one doesn't contradict: a Gainsayer's fact told late (Bailiff on #1460).
	for o in src.info_log:
		if str(o.get("role", "")) == str(e.get("role", "")) and int(o.get("day", -1)) == int(e.get("day", -1)) and Gifts.night_key(o) != Gifts.night_key(e):
			held.erase(version_key(src.id, o))
	if not (clash_teller or clash_contester) and not held.is_empty():
		var ke: String = version_key(src.id, e)
		var ka: String = version_key(src.id, alt)
		# The version it keeps has now been said before the town: its receipts say so, as a late
		# relay's would, so it cites it as public grounds (Codex on #1234). No weight is added.
		if ke in held and not (ka in held):
			_mark_public(l, ke)
			return "teller"
		if ka in held and not (ke in held):
			_mark_public(l, ka)
			return "contester"
		return "neither"
	if clash_teller or clash_contester:
		if clash_teller and not clash_contester:
			side = "contester"
		elif clash_contester and not clash_teller:
			side = "teller"
	else:
		var tt: float = float(l.npc_trust.get(teller.id, 0.5))
		var tc: float = float(l.npc_trust.get(contester.id, 0.5))
		side = "teller" if tt > tc else ("contester" if tc > tt else "neither")
	if side == "teller":
		Mind.apply_info(w, l, src, e, C.RELAY_WEIGHT * Mind.heard_weight(l, teller), teller.id, false, true)
	elif side == "contester":
		Mind.apply_info(w, l, src, alt, C.RELAY_WEIGHT * Mind.heard_weight(l, contester), contester.id, false, true)
	return side

## Mark every receipt of ledger entry `eid` as heard in public (an evil listener's good self too).
static func _mark_public(l, eid: String) -> void:
	for mind in [l, l.get("shadow")]:
		if mind == null or not mind.ledger.has(eid):
			continue
		for r in mind.ledger[eid].get("meta", {}).get("workshop_receipts", {}).values():
			if r is Dictionary:
				r["heard_in_public"] = true

## The ledger keys of the versions of src's reading for that night in that gift that l already holds
## (the key names the reading, not who told it: info:<source>:<night>:<gift>:<content>).
static func held_versions(l, src_id: String, night: int, role: String) -> Array:
	var prefix: String = "info:%s:%d:%s:" % [src_id, night, role]
	return l.ledger.keys().filter(func(k): return str(k).begins_with(prefix))

static func version_key(src_id: String, entry: Dictionary) -> String:
	var Ledger = load("res://workshop/shared_ledger.gd")
	return Ledger.reading_key(Ledger.reading(src_id, entry))
