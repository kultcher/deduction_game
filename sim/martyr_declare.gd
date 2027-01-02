## The Martyr's public declaration (docs/design/martyr_rework.md; Michael, Nov 22 and 28).
##   - At the meeting's end, once a hanging is decided, a Martyr may declare, once per case: "hang
##     me in their place". If the condemned is good (and doesn't register as evil, a Marked soul
##     may) and the Martyr's gift is whole, the Martyr hangs instead: both are proven good.
##   - Poison or Delusion at the moment of declaring makes it fail; so does an evil condemned. The
##     condemned hangs, and the declarer says they must have been evil or its gift failed.
##   - It can't declare for a hanging it voted yes on, nor one it nominated, nor while silenced
##     (it's speech).
##   - A good Martyr declares when it trusts the condemned and is sure enough they're good, the bar
##     falling as the town shrinks and moving with the worth of the condemned's gift (Tuning.Roles.
##     MARTYR, approved by Michael Nov 29).
##   - Never for one of its top two suspects it thinks at least as likely evil as not (top_suspect;
##     Michael, Dec 10).
##   - Evil may bluff it on a good condemned: nothing happens, and the town reads the condemned as
##     evil. Once per case for the team; never on a teammate. Only one whose bluff is the Martyr, and
##     the Martyr is only ever a bluff when it's in evil's own pool (may_bluff; Michael, Dec 31, ending
##     the grab on the spot of Nov 29). It plans it at the vote and votes no so it still can.
##   - It chooses its moment (Michael, Dec 31): always for one of its frames, else only a close vote, and
##     rarely with a claimed Gravedigger alive. A careless one doesn't stop to think (_plan).
##   - Nor once it has heard that somebody saw it out at night, since a Martyr has no reason to walk (spotted; Michael, Dec 31).
##   - One that means to declare votes no (holds_vote; Michael's lever (b), Nov 29).
##   - Nor does it speak against anyone it would die for (spares; Michael, Dec 10).
##   - Public: `martyr_declared` {by, condemned, saved} (Lantern's judge), and the meeting's
##     martyr_declared / martyr_failed with the spoken lines (Herald).
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

static func _mind():
	return load("res://sim/mind.gd")

static func _can_declare(w, m, condemned, res: Dictionary) -> bool:
	# Nor the one who nominated them: dying for the one you put up is no declaration.
	return m != null and m.alive and m != condemned and not m.silenced and not m.gift_used and not (m.id in res.get("yes", [])) and m.id != str(res.get("by", ""))

## The bar a good Martyr's belief that the condemned is good must clear.
static func sure_bar(w, condemned) -> float:
	var T: Dictionary = Tuning.Roles.MARTYR
	var start_n: int = maxi(5, w.npcs.size())
	var living: int = w.living().size()
	var t: float = clampf(float(start_n - living) / float(maxi(1, start_n - 4)), 0.0, 1.0)
	var bar: float = lerpf(float(T.sure_start), float(T.sure_end), t)
	if condemned.claim_public and C.ROLES.has(condemned.claimed_role):
		if C.ROLES[condemned.claimed_role].get("first_night", false):
			bar += float(T.spent_gift)
		elif C.has_role_def(condemned.claimed_role) and C.role_def(condemned.claimed_role).is_ongoing_info():
			bar -= float(T.spent_gift)
	return bar

## Bar reduction when the player voted no on the nomination, scaled to the Martyr's view of
## player credibility: player_no_base (0.03) at starting credibility (0.5), rising linearly to
## player_no_max (0.12) at max credibility (0.9), and clamped to 0 for a discredited player.
static func player_no_bump(m) -> float:
	if m == null:
		return 0.0
	var T: Dictionary = Tuning.Roles.MARTYR
	var t_cred: float = (float(m.credibility) - float(Tuning.Trust.CREDIBILITY_START)) / float(Tuning.Trust.CRED_SPAN)
	return clampf(lerpf(float(T.player_no_base), float(T.player_no_max), t_cred), 0.0, float(T.player_no_max))

## Whether `id` is one of the `top_suspects` people `m` suspects most, and at least suspect_from likely
## evil in its eyes (Michael, Dec 10): it won't die for them, whatever its bar has fallen to.
static func top_suspect(w, m, id: String) -> bool:
	var T: Dictionary = Tuning.Roles.MARTYR
	var s: float = float(_mind().susp(m, id))
	if s < float(T.suspect_from):
		return false
	var above: Array = w.living().filter(func(o): return o != m and o.id != id and float(_mind().susp(m, o.id)) > s)
	return above.size() < int(T.top_suspects)

static func _good_would(w, m, condemned, player_no: bool = false) -> bool:
	var trust: float = float(m.npc_trust.get(condemned.id, 0.5))
	var good: float = 1.0 - float(_mind().susp(m, condemned.id))
	var bar: float = sure_bar(w, condemned) - (player_no_bump(m) if player_no else 0.0)
	return trust >= float(Tuning.Roles.MARTYR.trust_min) and good >= bar and not top_suspect(w, m, condemned.id)

## Whether the good Martyr `m` declares for `condemned`, logged as a decision.
static func good_declares(w, m, condemned, res: Dictionary = {}) -> bool:
	var trust: float = float(m.npc_trust.get(condemned.id, 0.5))
	var good: float = 1.0 - float(_mind().susp(m, condemned.id))
	var player_no: bool = res.has("player_yes") and not bool(res.get("player_yes", false))
	var bump: float = player_no_bump(m) if player_no else 0.0
	var bar: float = sure_bar(w, condemned) - bump
	var yes: bool = _good_would(w, m, condemned, player_no)
	w.observe_decision(m, "martyr_declare", yes, {"trust": snappedf(trust, 0.01), "believes_good": snappedf(good, 0.01), "bar": snappedf(bar, 0.01), "player_no_bump": snappedf(bump, 0.001), "trust_min": Tuning.Roles.MARTYR.trust_min, "top_suspect": top_suspect(w, m, condemned.id)}, condemned.id)
	return yes

## Lever (b) (Michael, Nov 29): one that means to declare for `nominee` votes no, so that it
## still can. Returns "good" for a good Martyr that would declare for them now, "bluff" for an
## evil NPC given the Martyr as its bluff that means to bluff it on them (settled once per
## nominee and day, _plan), else "". A good soul's shadow is never a declarer here.
## `yes_so_far`: hands up when its turn comes, the player's included; -1 when that isn't known yet, and
## then one that may still want to declare counts as holding.
static func holds_vote(w, v, nominee_id: String, nominator: String = "", yes_so_far: int = -1) -> String:
	if not w.by_id.has(nominee_id) or v.gift_used or v.silenced or v.id == nominator:
		return ""
	var nominee = w.by_id[nominee_id]
	if not v.is_evil():
		if v.role != "martyr" or w.living_with_role("martyr") != v:
			return ""
		var player_no: bool = bool(w.meeting.get("player_votes_no", false))
		return "good" if _good_would(w, v, nominee, player_no) else ""
	if nominee.is_evil() or w.evil_plan.get("martyr_bluffed", false):
		return ""
	if str(w.evil_plan.get("bluffs", {}).get(v.id, "")) != "martyr":
		return ""
	if v.claim_public and v.claimed_role != "martyr":
		return ""
	var intents: Dictionary = w.evil_plan.get("martyr_intent", {})
	var key: String = "%d:%s" % [w.day, nominee_id]
	if not intents.has(key):
		intents[key] = _plan(w, v, nominee_id)
		w.evil_plan["martyr_intent"] = intents
	var it: Dictionary = intents[key]
	if not bool(it.yes) or str(it.by) != v.id:
		return ""
	if _put_off(w, v, nominee_id, it):
		return ""
	return "bluff" if _worth_holding(w, v, nominee_id, str(it.get("when", "")), yes_so_far) else ""

## Whether `role` is open to evil as a bluff: any but the Martyr, which it only takes from its own pool
## (Michael, Dec 31: "have evil never bluff Martyr unless it's in their bluffs"). A turned Martyr keeps its
## own gift as its cover, and never comes through here.
static func may_bluff(w, role: String) -> bool:
	return role != "martyr" or role in w.bluffs

## What evil `v` makes of bluffing the Martyr on `nominee_id` (Michael, Dec 31): {by, yes, when}, `when` being
## what it waits for: "frame", "close", or "" for a careless one, which goes by bluff_chance alone. In test games it
## mostly drew suspicion to the bluffer instead; Michael approved it as it is (Dec 31, #1763).
static func _plan(w, v, nominee_id: String) -> Dictionary:
	var T: Dictionary = Tuning.Roles.MARTYR
	# It thinks as often as evil checks its other lies.
	var insight: float = float(v.traits.get("insight", 0.5))
	if not w.decision_roll(v, "martyr_bluff_thinks", Tuning.Evil.FABRICATION_NOTICE_BASE + Tuning.Evil.FABRICATION_NOTICE_INSIGHT * insight, {"insight": insight}, nominee_id):
		return {"by": v.id, "yes": w.decision_roll(v, "martyr_bluff_intent", float(T.bluff_chance), {}, nominee_id), "when": ""}
	var when: String = "frame" if load("res://sim/evil_frames.gd").is_frame(w, nominee_id) else "close"
	# That night's reading of the condemned could give it away.
	if gravedigger_about(w, v, nominee_id) and not w.decision_roll(v, "martyr_bluff_gravedigger", gravedigger_chance(v), {"confidence": v.traits.get("confidence", 0.5)}, nominee_id):
		return {"by": v.id, "yes": false, "when": when}
	return {"by": v.id, "yes": true, "when": when}

## Whether `v` has heard that somebody saw it out at night: said before the town, told to it, or shown to it by the Demonologist.
## Michael, Dec 31: "only if the sighting has been public. If a night-walking Martyr-bluff thinks they haven't been spotted
## yet, they can still go for it." So it goes by what it has heard, never by a sighting nobody has told it of: being caught
## out that way is fair.
static func spotted(w, v) -> bool:
	if not load("res://sim/take_back.gd").seen_out(w, v).is_empty() or not v.dialogue_memory.get("sightings_shown", {}).is_empty() \
			or not v.dialogue_memory.get("shown_out", {}).is_empty():
		return true
	# Somebody has told it so themselves, or said so where it could hear. A teammate's word gives nothing away.
	var told: Array = ["%s|sighting:%s:" % [v.id, v.id], "%s|relay:sighting:%s:" % [v.id, v.id]]
	return w.npcs.any(func(p): return p != v and not load("res://sim/evil.gd").is_teammate(w, v, p.id) \
		and p.told_to.keys().any(func(k): return told.any(func(pre): return str(k).begins_with(pre))))

## Whether one that thinks gives up its offer for `nominee_id` because it has been spotted. Logged once per nominee and day; a
## careless one goes ahead regardless. Looked at again at the hanging, since a sighting can come out during the trial.
static func _put_off(w, v, nominee_id: String, intent: Dictionary) -> bool:
	if str(intent.get("when", "")) == "" or not spotted(w, v):
		return false
	if not intent.get("spotted", false):
		intent["spotted"] = true
		w.dlog.think(v.id, "evil_plan", "Won't bluff the Martyr for %s: it has heard it was seen out at night, and a Martyr has no reason to walk." % w.by_id[nominee_id].name, {"gate": "martyr_bluff_spotted"})
	return true

## Whether evil `v` knows of someone alive, not of its team, who claims the Gravedigger. The nominee
## doesn't count: hanged, they read nobody.
static func gravedigger_about(w, v, nominee_id: String) -> bool:
	var E = load("res://sim/evil.gd")
	return w.living().any(func(g): return g != v and g.id != nominee_id and not E.is_teammate(w, v, g.id) and E.known_role(v, g) == "gravedigger")

## The chance it bluffs anyway with a claimed Gravedigger alive: a straight line in its Confidence, through
## bluff_gravedigger at the average (Michael, Dec 31: "aim for like 20% chance for an average confidence NPC").
static func gravedigger_chance(v) -> float:
	var T: Dictionary = Tuning.Roles.MARTYR
	return clampf(float(T.bluff_gravedigger) + float(T.bluff_gravedigger_confidence) * (float(v.traits.get("confidence", 0.5)) - float(T.average_confidence)), 0.0, 1.0)

## A close vote: exactly enough, or up to close_over more (Michael, Dec 31: "if 5 votes are needed, 5 or 6").
static func close_vote(w, count: int) -> bool:
	var need: int = w.vote_threshold()
	return count >= need and count <= need + int(Tuning.Roles.MARTYR.close_over)

## Whether voting no still keeps its chance open. A careless one doesn't count hands. One that thinks lets it go
## once they can't be hanged without its own yes, or, waiting for a close vote, once too many are up.
static func _worth_holding(w, v, nominee_id: String, when: String, yes_so_far: int) -> bool:
	if when == "" or yes_so_far < 0:
		return true
	var order: Array = w.vote_order(nominee_id)
	var after: Array = order.slice(order.find(v.id) + 1).filter(func(id): return id != nominee_id and id != "player")
	var need: int = w.vote_threshold()
	if yes_so_far + after.size() < need:
		return false
	return when != "close" or yes_so_far <= need + int(Tuning.Roles.MARTYR.close_over)

## Whether the good Martyr `n` would die for `id`, so it doesn't speak against them: no accusation,
## nomination, speech against them at their trial or talk of distrusting them (Michael, Dec 10;
## playtest 73881, where Agnes accused Odette, then voted no so as to be able to die for them).
## Once its gift is used there's nothing to hold back for: it speaks, as it votes (holds_vote), like
## anyone else. The bar is the one without the player's no, which can still change its mind.
static func spares(w, n, id: String) -> bool:
	# A silenced Martyr can't declare tonight's hanging, so it has nothing to hold back for (Argon on #913).
	if n.role != "martyr" or n.gift_used or n.is_evil() or n.silenced or not w.by_id.has(id) or w.living_with_role("martyr") != n:
		return false
	return _good_would(w, n, w.by_id[id])

## Decide the declaration for this hanging. Returns {} when no one declares, else {by, condemned,
## saved, bluff, lines}; also sets w.meeting["martyr_declared"] (and ["martyr_failed"]).
static func decide(w, condemned, res: Dictionary) -> Dictionary:
	var by = null
	var bluff: bool = false
	var mart = w.living_with_role("martyr")
	if mart != null and not mart.is_evil() and _can_declare(w, mart, condemned, res) and good_declares(w, mart, condemned, res):
		by = mart
	elif not condemned.is_evil() and not w.evil_plan.get("martyr_bluffed", false):
		# One given the Martyr as its bluff declares as it planned at the vote (holds_vote).
		var intent = w.evil_plan.get("martyr_intent", {}).get("%d:%s" % [w.day, condemned.id], {})
		if not intent.is_empty() and bool(intent.yes) and str(w.evil_plan.get("bluffs", {}).get(str(intent.by), "")) == "martyr" and _can_declare(w, w.by_id.get(str(intent.by)), condemned, res) \
				and not _put_off(w, w.by_id[str(intent.by)], condemned.id, intent):
			var count: int = res.get("yes", []).size() + int(bool(res.get("player_yes", false)))
			if str(intent.get("when", "")) != "close" or close_vote(w, count):
				by = w.by_id[str(intent.by)]
		if by != null:
			bluff = true
			w.evil_plan["martyr_bluffed"] = true
	if by == null:
		return {}
	# A Marked condemned may read as evil: the Storyteller's per-lean rate (batch 5), or the world's
	# own MARKED_EVIL_CHANCE with it off.
	var st = w.storyteller
	var saved: bool = (not bluff) and not condemned.is_evil() \
		and not (st.registers_evil(w, by, condemned) if st != null else w.registers_evil(condemned)) and not by.gift_broken()
	if not bluff:
		load("res://sim/ability_log.gd").note(w, by, [condemned.id])  # its offer, whatever comes of it
	by.gift_used = true
	var M = _mind()
	var MM = load("res://sim/mind_meeting.gd")
	var lines: Array = [M.say_voiced(by, "martyr_declare", "Stop! I am the Martyr. If %s is good, take me in their place." % condemned.name, {"name": condemned.name})]
	var facts: Array = []
	# The declaration is its claim before the town, heard by everyone as any public claim (its
	# own line stands for the claim line).
	if not by.claim_public:
		MM._go_public(w, by, [], facts, false)
	w.public_event("martyr_declared", [by.id, condemned.id], by.id, {"saved": saved})
	if saved:
		load("res://sim/evil.gd").on_proven_innocent(w, condemned.id)
	var rec: Dictionary = {"by": by.id, "condemned": condemned.id, "saved": saved, "lines": lines, "facts": facts}
	w.meeting["martyr_declared"] = rec
	if not saved:
		lines.append(M.say_voiced(by, "martyr_declare_failed", "It didn't take. I don't understand it.", {"name": condemned.name}))
		# Its word, before the town: the condemned was evil (or its gift failed). A real Martyr's
		# is true when they were evil; a bluffer's is made up.
		var entry: Dictionary = {"day": w.day, "phase": C.EVENING, "role": "martyr", "shared": false,
			"data": {"target": condemned.id, "evil": true},
			"text": "I declared for %s and still stand: they must have been evil, or my gift failed" % condemned.name}
		if bluff:
			entry["fake"] = true
			entry["true"] = false
			entry["why"] = "evil fabrication: bluffed the Martyr on %s, good, so the town reads them as evil" % condemned.id
			by.info_log.append(entry)
		else:
			entry["true"] = condemned.is_evil()
			if not condemned.is_evil():
				entry["why"] = "a Marked soul reads as evil" if not by.gift_broken() else "its gift was broken"
			w._add_info(by, entry)
		# Told to the town at once, as a public reading.
		MM._go_public(w, by, [], facts, true)
		w.meeting["martyr_failed"] = rec
	w.dlog.add("martyr_declared", by.id, condemned.id, {"saved": saved, "bluff": bluff, "lie": bluff},
		"%s declares as the Martyr for %s%s." % [by.name, condemned.name, ": it works, and both are proven good" if saved else (": a bluff, nothing happens" if bluff else ": nothing happens")])
	return rec
