## The town talking to itself (stage 2): what NPCs tell each other, evil meetings and
## whispers, NPCs approaching the player, questions about roles, and paranoia.
##
## Every exchange is logged ("npc_share", "evil_share", "approach") with what was said,
## whether it was true, and who it came from originally.
##
## Approaches and role questions are in `social_approaches.gd` and the evening tavern in
## `social_tavern.gd`, one inheritance chain over `social_base.gd`, so every `Social.<fn>`
## is unchanged for callers.
extends "res://sim/social_tavern.gd"

const RevealTiming = preload("res://sim/reveal_timing.gd")
const PlayerWords = preload("res://sim/player_words.gd")
const ValueTally = preload("res://sim/value_tally.gd")  # the sweep's source tracker (log-only)


# ---------------------------------------------------------------- news (drives who seeks whom out)

## Does this NPC have something they'd want to tell someone today?
static func has_news(w, n) -> bool:
	if n.is_evil():
		var sg_id: String = Evil.EvilFrames.plant_target(w, false, n.id)
		if n.id == str(w.evil_plan.get("daily_planter", "")) and int(w.evil_plan.get("plants_today", 0)) < Tuning.Evil.MAX_DIRECT_PLANTS and sg_id != "" and w.by_id.has(sg_id) and w.by_id[sg_id].alive:
			return true
		for mate in Evil.mates(w, n):
			if Evil.unshared_intel(n, mate) > 0:
				return true
		return false
	for e in n.info_log:
		if not e["shared"] and not Gifts.withdrawn(e):
			return true
	# Early on, an unclaimed gift no trusted friend has heard about is news too (M1).
	if w.day <= Tuning.Social.ROLE_NEWS_LAST_DAY and not n.claim_public and _my_role(w, n) != "" and not _gift_told_a_friend(w, n):
		for l in w.living():
			if l != n and n.npc_trust.get(l.id, 0.5) >= Tuning.Social.GOOD_NEWS_TRUST_MIN:
				return true
	return false

## Extra pairing weight for someone with news and the person they'd tell.
static func news_bonus(w, a, b) -> float:
	var bonus = 0.0
	for p in [[a, b], [b, a]]:
		var x = p[0]
		var y = p[1]
		if not has_news(w, x):
			continue
		if x.is_evil():
			if y.is_evil():
				bonus += Tuning.Social.NEWS_BONUS_EVIL
			elif x.id == str(w.evil_plan.get("daily_planter", "")) and int(w.evil_plan.get("plants_today", 0)) < Tuning.Evil.MAX_DIRECT_PLANTS and y.id != Evil.EvilFrames.plant_target(w, false, x.id) and indiscretion(y) >= Tuning.Social.PLANTER_TARGET_INDISCRETION_MIN and y.npc_trust.get(x.id, 0.5) >= Tuning.Social.PLANTER_TARGET_TRUST_MIN:
				bonus += Tuning.Social.PLANTER_WHISPER_BONUS
		elif x.npc_trust.get(y.id, 0.5) > Tuning.Social.GOOD_NEWS_TRUST_MIN:
			bonus += Tuning.Social.NEWS_BONUS_GOOD
	return bonus

# ---------------------------------------------------------------- NPC-to-NPC exchanges

static func converse(w, a, b, when: String) -> void:
	if a.silenced or b.silenced:
		return  # one of them can't speak
	if a.is_evil() and b.is_evil():
		Evil.share_intel(w, a, b, "meeting (%s)" % when)
		return
	# Asking for a reading someone's claimed gift owes (withheld readings, Michael, Nov 28).
	for p in [[a, b], [b, a]]:
		MindWithheld.maybe_ask_private(w, p[0], p[1])
	# Deliberate seeding (Michael, Nov 28): a holder passes a reading through someone it trusts,
	# and the one seeded passes it on, its source hidden.
	for p in [[a, b], [b, a]]:
		SocialSeed.maybe_seed(w, p[0], p[1])
		SocialSeed.maybe_pass_seed(w, p[0], p[1])
		if str(p[0].role) == "coroner":
			C.role_def("coroner").maybe_confide(w, p[0], p[1])
		C.role_def("clerk").maybe_tell_pair(w, p[0], p[1])
		C.role_def("warden").maybe_own_up(w, p[0], p[1])
		C.role_def("sexton").maybe_confide(w, p[0], p[1])
	# Each side can pass on several things; every further item needs more trust, and each
	# pick keeps the idle-chat chance, so a conversation can trail off (Nov 5).
	for p in [[a, b], [b, a]]:
		var bond: float = p[0].npc_trust.get(p[1].id, 0.5)
		for k in range(Tuning.Social.SHARE_EXTRA_ITEM_BOND.size()):
			if bond < float(Tuning.Social.SHARE_EXTRA_ITEM_BOND[k]):
				break
			var item = _pick_item(w, p[0], p[1])
			if item == null:
				break
			_deliver(w, p[0], p[1], item)

## How willing s is to tell a peer one of their readings: openness times bond above the floor,
## plus pressure, plus a steep extra for listeners they trust.
static func _reading_weight(s, priv: float, bond: float) -> float:
	return (1.0 - priv) * Tuning.Social.SHARE_READING_OPENNESS_SCALE * maxf(0.0, bond - Tuning.Social.SHARE_READING_BOND_FLOOR) * Tuning.Social.SHARE_READING_BOND_SLOPE \
		+ Tuning.Social.SHARE_READING_PRESSURE_SCALE * s.pressure \
		+ Tuning.Social.SHARE_READING_TRUSTED_SLOPE * maxf(0.0, bond - Tuning.Social.SHARE_READING_TRUSTED_PIVOT)

## The night the killer walked to a scene's door: under the delayed Demon (the Breathstealer) the
## visit came the night before the death (#804's trace_day; Steward Dec 7 A3), so gossip weighs
## the sightings of that night, not the death night's.
static func scene_walk_night(scene: Dictionary) -> int:
	return int(scene.get("trace_day", scene.get("day", -2)))


## Whether evil `s` saw `b` from somewhere it has said it wasn't: it has told `l`, the Demonologist or the town that it was home that night. Telling
## it would give the lie away, so it keeps it back, as it does at the meeting (MindMeeting._public_sighting_allowed). In private nothing stopped it
## (playtest 97629: Lian told Kiran they'd stayed home, and in the same talk that Merritt was out on the Market; Kiran went from 26 to 81 on them).
## Nor does evil tell of anyone it saw on a night it says it forgot who confessed to it (Confessor.saw_nobody; Michael, Jan 1).
static func _away_from_story(s, l, b: Dictionary) -> bool:
	if s.is_evil() and C.role_def("confessor").saw_nobody(s, int(b["day"])):
		return true
	if not s.is_evil() or b["block"] == s.home_block:
		return false
	var account: Dictionary = s.dialogue_memory.get("night_accounts", {}).get(str(b["day"]), {})
	return _told(s, l, "alibi:%s:%d" % [s.id, b["day"]]) or (str(account.get("kind", "")) == "alibi" and bool(account.get("home", false)))


static func _pick_item(w, s, l):
	var cands: Array = []
	var priv = trait_of(s, "privacy")
	var gos = indiscretion(s)   # Discretion turned over (Michael, Dec 18)
	var bond: float = s.npc_trust.get(l.id, 0.5)
	# Unclaimed NPCs share their gift and readings privately a little more each day (Nov 19).
	var unclaimed_mult: float = 1.0 if s.claim_public else 1.0 + Tuning.Social.SHARE_UNCLAIMED_DAY_BOOST * maxf(0.0, float(w.day - 1))
	if s.is_evil():
		# Whispered sightings are the day's plant (the Demon frame's); opinions go to the frame evil is
		# pushing (two frames, section 3).
		var sg: String = Evil.EvilFrames.plant_target(w, false, s.id)
		var sg_op: String = Evil.EvilFrames.push_target(w, false, s.id)
		Evil.recheck_lies(w, s)
		for e in s.info_log:
			if e.get("fake", false) and not e["shared"] and not Gifts.withdrawn(e) and not e.get("quiet", false) and not _told(s, l, Gifts.telling_key(e)) and Gifts.follows_on(s, l, e):
				# On the gift's own timing, as a real holder would tell it (a faked Sexton toll waits
				# for the bell to wear off; Codex on #741). Every other gift may tell at once.
				var rr: String = str(e.get("role", ""))
				if C.has_role_def(rr) and not C.role_def(rr).may_share_reading(w, s, e):
					continue
				# Same willingness formula as a good NPC sharing a real reading.
				var wgt = _reading_weight(s, priv, bond) * unclaimed_mult
				cands.append([wgt, {"kind": "reading", "entry": e, "about": "", "from": s.id, "key": Gifts.telling_key(e), "lie": true}])
		var planter_id: String = str(w.evil_plan.get("daily_planter", ""))
		# With a planter today, only the planter frames the scapegoat (anti-collusion). With no
		# planter (no murder scene, or no clean cover), the ordinary scapegoat whispers stand.
		var can_plant_sg: bool = planter_id == "" or (s.id == planter_id and int(w.evil_plan.get("plants_today", 0)) < Tuning.Evil.MAX_DIRECT_PLANTS)
		if sg != "" and can_plant_sg:
			var fs = Evil.fake_night_sighting(w, s, w.day - 1)
			# Whom the made-up sighting names: the plant, or whoever this liar's own made-up watch
			# report already put out that night (one story per night; Codex on #955).
			var who: String = str(fs.get("who", sg)) if fs != null else ""
			if fs != null and who != "" and who != l.id and w.by_id.has(who) and w.by_id[who].alive and not _told(s, l, "sighting:%s:%d" % [who, fs["day"]]):
				var p_scene: float = Tuning.Evil.PLANTER_SCENE_WEIGHT if s.id == planter_id else 0.0
				cands.append([gos * Tuning.Social.SHARE_SIGHTING_INDISCRETION_SCALE + p_scene, {"kind": "sighting", "about": who, "block": fs["block"], "day": fs["day"],
					"from": s.id, "key": "sighting:%s:%d" % [who, fs["day"]], "lie": true}])
		if sg_op != "" and sg_op != l.id and w.by_id[sg_op].alive and can_plant_sg:
			if not _told(s, l, "opinion:" + sg_op) and Evil.public_heat(w, w.by_id[sg_op]) >= 0.3:
				cands.append([gos * Tuning.Social.SHARE_OPINION_INDISCRETION_SCALE + (trait_of(s, "confidence") - 0.5) * Tuning.Social.SHARE_OPINION_CONF_SCALE, {"kind": "opinion", "about": sg_op, "why": Evil.bluff_reason(w, s, w.by_id[sg_op]), "from": s.id,
					"key": "opinion:" + sg_op, "lie": true}])
	else:
		var own = C.role_def(s.role)
		for e in s.info_log + (own.unlogged(w, s) if own != null else []):
			var key = Gifts.telling_key(e)
			if C.has_role_def(str(e.get("role", ""))) and not C.role_def(str(e.get("role", ""))).may_share_reading(w, s, e):
				continue
			# Lying about its gift to stay safe, it tells its readings only to someone who already knows the truth.
			if load("res://sim/safety_lie.gd").standing(s) != "" and not load("res://sim/safety_lie.gd").keeps_secret(s, l):
				continue
			if not e["shared"] and not Gifts.withdrawn(e) and not load("res://sim/safety_lie.gd").is_made_up(e) and not _told(s, l, key) and Gifts.follows_on(s, l, e) and not Burdens.withholds_for_beloved(w, s, e) and not load("res://sim/scripted_case.gd").holds_readings(w, s):
				var wgt = _reading_weight(s, priv, bond) * unclaimed_mult
				cands.append([wgt, {"kind": "reading", "entry": e, "about": "", "from": s.id, "key": key}])
		if not s.secret.is_empty() and not l.known_secrets.has(s.id):
			cands.append([(1.0 - priv) * maxf(0.0, bond - Tuning.Social.SHARE_SECRET_BOND_FLOOR) * Tuning.Social.SHARE_SECRET_SLOPE, {"kind": "secret", "about": s.id, "from": s.id, "key": "secret:" + s.id}])
		# A known burden, shared privately as trust allows (burdens prototype).
		var burden_w: float = Burdens.private_share_weight(w, s, bond)
		if burden_w > 0.0 and not l.known_secrets.has(s.id):
			cands.append([burden_w, {"kind": "secret", "about": s.id, "from": s.id, "key": "secret:" + s.id, "burden": s.secret_mod}])
		# Its next suspect stands in for a beloved it won't speak against (Codex on #654), or for
		# someone a Martyr would die for (Michael, Dec 10).
		var ranked = Mind.ranked_suspects(w, s).filter(func(m): return m != l and not Burdens.shields_beloved(s, m.id) and not MartyrDeclare.spares(w, s, m.id))
		if not ranked.is_empty() and Mind.susp(s, ranked[0].id) >= Tuning.Social.SHARE_OPINION_MIN_SUSP and not _told(s, l, "opinion:" + ranked[0].id):
			var t = ranked[0]
			cands.append([gos * Tuning.Social.SHARE_OPINION_INDISCRETION_SCALE + (trait_of(s, "confidence") - 0.5) * Tuning.Social.SHARE_OPINION_CONF_SCALE, {"kind": "opinion", "about": t.id,
				"why": Mind.citable_reason(w, s, t.id, "town"), "from": s.id, "key": "opinion:" + t.id}])
		for c in s.player_cases.slice(-2):
			var about: String = c["suspect"]
			var key: String = "case:" + str(c.card.get("n", c.card.text))
			if about != l.id and not _told(s, l, key):
				cands.append([gos * Tuning.Social.SHARE_CASE_INDISCRETION_SCALE, {"kind": "case", "about": about, "card": c["card"], "from": "player", "key": key}])
	# Their own gift, told privately (M1; one roll since Nov 8). "Their gift" is one topic in
	# the draw; when it comes up, a single openness score (the same formula as answering the
	# Demonologist, `MindDialogue._target_tier`, with trust in this listener) picks what they
	# say: nothing, a hint at its family, or the gift itself. Evil uses its agreed bluff with
	# the same formula, so a private claim is a social clue, never an alignment test.
	var my_role: String = _my_role(w, s)
	if my_role != "" and not s.claim_public:
		var pkg: String = C.hint_package(w, my_role)
		var hint_key: String = "role_hint:" + s.id
		var claim_key: String = "role_claim:" + s.id
		var can_hint: bool = pkg != "" and not _told(s, l, hint_key) and not l.known_claims.has(s.id)
		var can_claim: bool = not s.protect_lock and not _told(s, l, claim_key) and str(l.known_claims.get(s.id, {}).get("role", "")) != my_role
		if can_hint or can_claim:
			var topic_w: float = (Tuning.Social.SHARE_GIFT_TOPIC_BASE + (1.0 - priv) * Tuning.Social.SHARE_GIFT_TOPIC_OPENNESS + gos * Tuning.Social.SHARE_GIFT_TOPIC_INDISCRETION) * unclaimed_mult
			cands.append([topic_w, {"kind": "gift_topic", "about": s.id, "from": s.id, "role": my_role, "package": pkg, "key": "gift_topic:" + s.id,
				"can_hint": can_hint, "can_claim": can_claim, "lie": s.is_evil()}])
	# Lied about to its face (lied_about_me.md §4): it tells those it trusts, in the kinds that
	# already exist: its "home" for that night, and its distrust of the liar with the lie as the
	# reason. The usual share weights; the listener weighs it by its trust in the teller.
	if bond >= Tuning.Social.SEED_TRUST_MIN:
		for r in s.dialogue_memory.get("lied_about_me", []):
			var liar_id: String = str(r.get("liar", ""))
			var nd_r: int = int(r.get("night", -1))
			if liar_id == l.id or not w.by_id.has(liar_id) or not w.by_id[liar_id].alive or nd_r < 0:
				continue
			# Its cover first, as at the meeting (Codex on #762): evil whose account or claimed
			# walking duty says it was out that night doesn't say home in private either.
			if s.is_evil() and not load("res://sim/mind_meeting.gd").says_home(w, s, nd_r):
				continue
			var lw: float = gos * Tuning.Social.SHARE_OPINION_INDISCRETION_SCALE + (trait_of(s, "confidence") - 0.5) * Tuning.Social.SHARE_OPINION_CONF_SCALE
			var akey_r: String = "alibi:%s:%d" % [s.id, nd_r]
			var of_reading: bool = str(r.get("kind", "night")) == "reading"
			if not of_reading and not _told(s, l, akey_r):
				cands.append([lw, {"kind": "alibi", "about": s.id, "block": s.home_block, "day": nd_r, "from": s.id, "key": akey_r, "lied_about_me": liar_id}])
			# Having put it down to a stolen face, it doesn't go on to call the witness a liar for it (Michael, Dec 22).
			if not of_reading and load("res://sim/confront.gd").blamed_face(s, nd_r):
				continue
			if not _told(s, l, "opinion:" + liar_id):
				var why_r: String = "claimed a reading about me that I know is false" if of_reading else "said I was out on night %d, and I was home" % nd_r
				cands.append([lw, {"kind": "opinion", "about": liar_id, "why": why_r, "from": s.id,
					"key": "opinion:" + liar_id, "lied_about_me": liar_id}])
	# Things anyone might pass on: what they saw at night, what they've heard, others' secrets.
	var has_recent_night_sighting: bool = false
	for b in s.beliefs:
		if b["kind"] == "saw" and b["phase"] == C.NIGHT and b["day"] >= w.day - 2 and b["who"] != l.id and w.by_id[b["who"]].alive:
			if s.is_evil() and w.by_id[b["who"]].is_evil():
				continue
			if _away_from_story(s, l, b):
				continue
			# Held for the beloved: not counted as a recent night sighting either, so day gossip
			# still comes up (Codex on #654).
			if Burdens.withholds_info_on_beloved(w, s, [str(b["who"])], "a sighting"):
				continue
			var key2 = "sighting:%s:%d" % [b["who"], b["day"]]
			if _told(s, l, key2):
				continue
			has_recent_night_sighting = true
			var scene = 0.0
			for sid in w.scenes:
				if scene_walk_night(w.scenes[sid]) == int(b["day"]) and w.scenes[sid]["block"] == b["block"]:
					scene = Tuning.Social.SHARE_SIGHTING_SCENE_BONUS
			cands.append([gos * Tuning.Social.SHARE_SIGHTING_INDISCRETION_SCALE + scene, {"kind": "sighting", "about": b["who"], "block": b["block"], "day": b["day"], "from": s.id, "key": key2}])
	# Peer night-home alibis: townsfolk (and evil bluffers) occasionally mention
	# having stayed home last night so alibis circulate naturally in 1-on-1 conversations.
	if w.day >= 1:
		var nd_alibi: int = w.day - 1
		var akey: String = "alibi:%s:%d" % [s.id, nd_alibi]
		if not _told(s, l, akey):
			var where_a: String = str(s.history.get(w.time_key(nd_alibi, C.NIGHT), "home:" + s.home_block))
			var claims_walk_duty: bool = C.has_role_def(s.claimed_role) and C.role_def(s.claimed_role).uses_night_duty_alibi(w, s, nd_alibi, where_a.begins_with("night:"))
			var claims_home: bool = not claims_walk_duty and (not where_a.begins_with("night:") or s.is_evil())
			# Nor, having told them of someone it saw from elsewhere that night (as below).
			if claims_home and s.is_evil() and s.beliefs.any(func(b): return b["kind"] == "saw" and b["phase"] == C.NIGHT and int(b["day"]) == nd_alibi and b["block"] != s.home_block and _told(s, l, "sighting:%s:%d" % [b["who"], b["day"]])):
				claims_home = false
			if claims_home:
				cands.append([gos * Tuning.Social.SHARE_ALIBI_WEIGHT, {"kind": "alibi", "about": s.id, "block": s.home_block, "day": nd_alibi, "from": s.id, "key": akey, "lie": where_a.begins_with("night:") and s.is_evil()}])
	# Low-walker daytime rumor fuel (Phase 4.1): when `s` holds no recent untold night sightings,
	# share daytime work/haunt sightings/alibis and mild unease so social chatter and gossip_bond
	# stay alive in Revenant + Scion setups without fabricating night evidence.
	if not has_recent_night_sighting:
		for idx in range(s.beliefs.size() - 1, -1, -1):
			var db: Dictionary = s.beliefs[idx]
			if db.get("kind", "") != "saw" or db.get("phase", C.NIGHT) == C.NIGHT:
				continue
			var who_id: String = str(db.get("who", ""))
			if who_id == "" or who_id == l.id or who_id == s.id or not w.by_id.has(who_id) or not w.by_id[who_id].alive:
				continue
			if int(db.get("day", -1)) < maxi(1, w.day - 1):
				continue
			var dkey: String = "day_sighting:%s:%d:%d" % [who_id, int(db["day"]), int(db["phase"])]
			if _told(s, l, dkey):
				continue
			# Skipped here, so an older sighting of someone else can still come up (Codex on #654).
			if Burdens.withholds_info_on_beloved(w, s, [who_id], "a sighting"):
				continue
			var dloc: String = str(db.get("loc", ""))
			cands.append([gos * Tuning.Social.DAY_RUMOR_WEIGHT, {
				"kind": "day_sighting", "about": who_id, "loc": dloc, "block": str(db.get("block", "")),
				"day": int(db["day"]), "phase": int(db["phase"]), "from": s.id, "key": dkey,
			}])
			break
		# With no eligible observation, there is no daytime sighting to share.
		# Workplaces and haunts describe routines, not witnessed visits.
		if not s.is_evil():
			var uneasy_pool: Array = Mind.ranked_suspects(w, s).filter(func(m): return m != l and not Burdens.shields_beloved(s, m.id) and not MartyrDeclare.spares(w, s, m.id))
			if not uneasy_pool.is_empty():
				var ut = uneasy_pool[0]
				var ususp: float = Mind.susp(s, ut.id)
				var ukey: String = "unease:" + ut.id
				if ususp >= Tuning.Social.UNEASE_SUSP_MIN and ususp < Tuning.Social.SHARE_OPINION_MIN_SUSP and not _told(s, l, ukey) and not _told(s, l, "opinion:" + ut.id):
					cands.append([gos * Tuning.Social.DAY_RUMOR_WEIGHT, {
						"kind": "unease", "about": ut.id, "why": Mind.citable_reason(w, s, ut.id, "town"),
						"from": s.id, "key": ukey,
					}])
	# Who they saw talking with whom by day (BACKLOG item 3, Michael, Nov 18: meetings feed
	# the gossip network): the latest such meeting the listener isn't part of, passed on as
	# "X and Y were talking at Z". Evil keeps its teammates' meetings to itself.
	for idx in range(s.beliefs.size() - 1, -1, -1):
		var mb: Dictionary = s.beliefs[idx]
		if mb.get("kind", "") != "saw" or mb.get("phase", C.NIGHT) == C.NIGHT or str(mb.get("with", "")) == "" or str(mb.get("loc", "")) == "":
			continue
		if int(mb.get("day", -1)) < maxi(1, w.day - 1):
			continue
		var m_a: String = str(mb.get("who", ""))
		var m_b: String = str(mb["with"])
		if l.id in [m_a, m_b] or s.id in [m_a, m_b] or not w.by_id.has(m_a) or not w.by_id.has(m_b):
			continue
		if s.is_evil() and (Evil.is_teammate(w, s, m_a) or Evil.is_teammate(w, s, m_b)):
			continue
		if Burdens.withholds_info_on_beloved(w, s, [m_a, m_b], "a sighting"):
			continue
		var m_pair: Array = [m_a, m_b]
		m_pair.sort()
		var mkey: String = "meeting:%s:%s:%d:%d" % [m_pair[0], m_pair[1], int(mb["day"]), int(mb["phase"])]
		if _told(s, l, mkey):
			continue
		cands.append([gos * Tuning.Social.DAY_RUMOR_WEIGHT, {
			"kind": "meeting", "about": m_a, "with": m_b, "loc": str(mb["loc"]), "block": str(mb.get("block", "")),
			"day": int(mb["day"]), "phase": int(mb["phase"]), "from": s.id, "witness": s.id, "key": mkey,
			"after": bool(mb.get("after", false)),
		}])
		break
	# What a dead person told them is no longer someone else's to keep: readings from the
	# dead are passed on readily, the more so the more they trusted the dead (Nov 5).
	if not s.is_evil():
		var dead_keys := {}
		for h in s.hearsay:
			if h.get("public", false) or h.get("anon", false) or str(h.get("kind", "")) != "reading" or Gifts.withdrawn(h.get("entry", {})) or not Gifts.may_pass_on(w, h.get("entry")) or not w.by_id.has(str(h.get("from", ""))):
				continue
			var src = w.by_id[str(h["from"])]
			if src.alive or src.id == l.id or dead_keys.has(h["key"]):
				continue
			dead_keys[h["key"]] = true
			var dkey3: String = "relay:" + str(h["key"])
			if _told(s, l, dkey3):
				continue
			var dr = h.duplicate()
			dr["key"] = dkey3
			dr["relay"] = true
			dr["late"] = true
			cands.append([gos * Tuning.Social.SHARE_RELAY_INDISCRETION_SCALE + Tuning.Social.SHARE_DEAD_RELAY_SLOPE * s.npc_trust.get(src.id, 0.5), dr])
	else:
		# Evil's version (Michael, Dec 20; smarter evil 3.3): a reading the dead never gave, offered
		# exactly as a good soul offers one the dead did (Evil.dead_invention).
		var inv: Dictionary = Evil.dead_invention(w, s, func(r): return _told(s, l, "relay:reading:%d:%s" % [int(r["entry"].get("day", -1)), str(r["entry"].get("role", ""))]) or str(r["dead"]) == l.id)
		if not inv.is_empty() and w.by_id.has(str(inv["dead"])) and str(inv["dead"]) != l.id:
			var ie: Dictionary = inv["entry"]
			var ikey: String = "relay:reading:%d:%s" % [int(ie.get("day", -1)), str(ie.get("role", ""))]
			if not _told(s, l, ikey):
				var dsrc = w.by_id[str(inv["dead"])]
				cands.append([gos * Tuning.Social.SHARE_RELAY_INDISCRETION_SCALE + Tuning.Social.SHARE_DEAD_RELAY_SLOPE * s.npc_trust.get(dsrc.id, 0.5),
					{"kind": "reading", "entry": ie, "about": "", "from": dsrc.id, "key": ikey, "relay": true, "late": true, "lie": true,
						"via": dsrc.id, "day_heard": int(inv.get("drawn", w.day)), "public": false}])
	for h in s.hearsay.slice(-4):
		if h.get("public", false) or h["from"] == l.id or Gifts.withdrawn(h.get("entry", {})) or not Gifts.may_pass_on(w, h.get("entry")) or h.get("about", "") in [s.id, l.id] or h["kind"] in ["secret", "day_sighting", "meeting", "unease", "role_hint", "role_claim"]:
			continue
		if str(h.get("kind", "")) == "player_word" and str(h.get("via", "")) == l.id:
			continue
		if not s.is_evil() and not h.get("anon", false) and str(h.get("kind", "")) == "reading" and w.by_id.has(str(h.get("from", ""))) and not w.by_id[str(h["from"])].alive:
			continue # offered above (an unnamed account isn't known to be the dead's)
		if s.is_evil() and h.get("about", "") != "" and w.by_id[h["about"]].is_evil():
			continue
		var key3 = "relay:" + h["key"]
		if _told(s, l, key3):
			continue
		var r = h.duplicate()
		r["key"] = key3
		r["relay"] = true
		var relay_scene: float = 0.0
		if not s.is_evil() and str(h.get("kind", "")) == "sighting":
			for sid in w.scenes:
				if scene_walk_night(w.scenes[sid]) == int(h.get("day", -1)) and str(w.scenes[sid].get("block", "")) == str(h.get("block", "")):
					relay_scene = Tuning.Social.MURDER_RELAY_BONUS
					break
		cands.append([gos * Tuning.Social.SHARE_RELAY_INDISCRETION_SCALE + relay_scene, r])
	# What the player told them, passed on (NPC questions stage 3, sim/player_words.gd; Michael, Dec 17).
	for pw in PlayerWords.share_items(w, s, l, gos):
		if not _told(s, l, pw[1]["key"]):
			cands.append(pw)
	for owner in s.known_secrets:
		if owner == l.id or owner == s.id or l.known_secrets.has(owner):
			continue
		cands.append([gos * Tuning.Social.SHARE_RELAY_SECRET_INDISCRETION_SCALE * (Tuning.Social.SHARE_RELAY_SECRET_COMPOSURE_BASE - trait_of(s, "composure")), {"kind": "secret", "about": owner, "from": owner, "key": "secret:" + owner, "relay": true}])
	# Under the spell, nothing that tells against the beloved (Michael, Nov 29).
	if s.secret_mod == "unrequited" and not s.is_evil():
		cands = cands.filter(func(c): return not Burdens.gossip_against_beloved(w, s, c[1]))
	if cands.is_empty():
		return null
	var total = Tuning.Social.IDLE_CHAT_WEIGHT  # chance they just talk about the weather
	for c in cands:
		total += maxf(c[0], 0.0)
	var r2 = w.rng.randf() * total
	var observed_draw = r2
	for c in cands:
		r2 -= maxf(c[0], 0.0)
		if r2 <= 0:
			w.observe_weighted(s, "npc_share", cands, c[1]["key"], observed_draw, {"privacy": priv, "discretion": trait_of(s, "discretion"), "trust_in_listener": bond, "pressure": s.pressure}, l.id, Tuning.Social.IDLE_CHAT_WEIGHT)
			if c[1]["kind"] == "gift_topic":
				return _gift_disclosure(w, s, l, c[1], bond)
			return c[1]
	w.observe_weighted(s, "npc_share", cands, "nothing", observed_draw, {"privacy": priv, "discretion": trait_of(s, "discretion"), "trust_in_listener": bond, "pressure": s.pressure}, l.id, Tuning.Social.IDLE_CHAT_WEIGHT)
	return null

## The gift topic came up: one openness score picks the tier, as with the Demonologist
## (`MindDialogue._target_tier`): below TIER_VAGUE nothing, then a hint, then the gift (a
## full-tier answer is the gift too; their readings travel as their own items). The score
## uses trust in this listener and a random draw in place of the daily mood. Until
## they've told someone, the need to tell one person is added: "The longer someone goes without revealing in public, the more they look for one person
## to tell in private" (Michael, Dec 29; docs/design/reveal_timing.md). A confided claim warms the pair (see `_deliver`).
static func _gift_disclosure(w, s, l, topic: Dictionary, bond: float):
	var role: String = str(topic.role)
	var jitter: float = (w.rng.randf() - 0.5) * 2.0 * Tuning.Social.SHARE_GIFT_JITTER
	var parts: Dictionary = {
		"privacy": (1.0 - trait_of(s, "privacy")) * Tuning.Dialogue.OPENNESS_PRIVACY_WEIGHT,
		"trust": bond * Tuning.Dialogue.OPENNESS_TRUST_WEIGHT,
		"pressure": s.pressure * Tuning.Dialogue.OPENNESS_PRESSURE_WEIGHT * (1.0 - Tuning.Dialogue.OPENNESS_COMPOSURE_DAMP * trait_of(s, "composure")),
		"day": Tuning.Dialogue.OPENNESS_DAY_SLOPE * (w.day - 1), "base": Tuning.Dialogue.OPENNESS_BASE_OFFSET + Tuning.Social.SHARE_GIFT_PEER_OFFSET, "roll": jitter}
	if C.has_role_def(role):
		C.role_def(role).score_disclosure_tier(w, s, parts)
	var need: float = RevealTiming.need_to_tell(w, s)
	if need > 0.0:
		parts["confidant"] = need
	# The first neighbour told warms to them, whether or not the player already knows the gift: "it shouldn't be dependent on what the player
	# knows" (Michael, Dec 31, through Seneschal). The need above does look at the player. A gift the town knows never comes up here (_pick_item).
	var confide: bool = not s.confided
	var openness: float = 0.0
	for v in parts.values():
		openness += float(v)
	var tier: int = 1
	if openness > Tuning.Dialogue.TIER_PARTIAL:
		tier = 3
	elif openness > Tuning.Dialogue.TIER_VAGUE:
		tier = 2
	if tier == 3 and not topic.can_claim:
		tier = 2
	if tier == 2 and not topic.can_hint:
		tier = 1
	w.observe_decision(s, "npc_gift_disclosure", tier, {"openness": openness, "parts": parts,
		"thresholds": [{"above": Tuning.Dialogue.TIER_PARTIAL, "tier": 3}, {"above": Tuning.Dialogue.TIER_VAGUE, "tier": 2}, {"otherwise": 1}]}, l.id)
	if tier == 3:
		return {"kind": "role_claim", "about": s.id, "from": s.id, "role": role, "key": "role_claim:" + s.id, "lie": s.is_evil(), "confide": confide}
	if tier == 2:
		return {"kind": "role_hint", "about": s.id, "from": s.id, "package": str(topic.package), "key": "role_hint:" + s.id, "lie": s.is_evil()}
	return null

## Public ordinary sightings use the same hearing/receipt path as private shares.
## The speaker has already chosen what to say; delivery adds no decision or RNG.
static func deliver_public_sighting(w, speaker, fact: Dictionary) -> void:
	if fact.get("kind", "") != "sighting" or fact.get("phase", -1) != C.NIGHT or fact.get("source", "") != speaker.id or fact.get("subject", []).size() != 1:
		return
	var who: String = fact.subject[0]
	if who == speaker.id or not w.by_id.has(who): return
	if _heard_today(w, speaker, fact): return
	# An evil speaker's sighting it never saw is a planted one: a lie, logged as such on each
	# hearing as a private telling is (playtest 94541: Hollis's window sighting of Lian was
	# logged as true to every listener, and read as true by a Psychologist).
	var saw: bool = speaker.beliefs.any(func(b): return b.get("kind") == "saw" and not b.get("fake", false) and b.get("phase") == C.NIGHT and str(b.get("who", "")) == who and str(b.get("block", "")) == str(fact.get("block", "")) and int(b.get("day", -1)) == int(fact.get("day", -1)))
	var item = {"kind": "sighting", "about": who, "block": fact.get("block", ""), "day": fact.get("day", -1),
		"from": speaker.id, "key": "sighting:%s:%d" % [who, fact.get("day", -1)]}
	if speaker.is_evil() and not saw:
		item["lie"] = true
		w.dlog.think(speaker.id, "lie", "Told the town it saw %s on %s on night %d, though it never did." % [w.by_id[who].name, C.block_name(str(fact.get("block", ""))), int(fact.get("day", -1))], {"lie": true})
	for listener in w.living():
		if listener == speaker: continue
		_deliver(w, speaker, listener, item, true, fact)
		# The real evil mind receives its usual intel; its good self must hear the
		# public evidence too, through the same receipt path and its own ledger.
		if listener.is_evil():
			Mind.shadow_run(w, listener, func(sh): _deliver(w, speaker, sh, item, true, fact))

## Whether everyone here already heard this same telling before the town today: some of what's said at a meeting is delivered where it's
## said, and comes round again with the rest of that turn's cards (Beadle, Dec 27).
static func _heard_today(w, speaker, fact: Dictionary) -> bool:
	var eid: String = "heard:" + Mind.WorkshopLedger.Evidence.normalize_card(fact).id
	var any: bool = false
	for l in w.living():
		if l == speaker: continue
		var meta: Dictionary = (l.shadow if l.is_evil() and l.shadow != null else l).ledger.get(eid, {}).get("meta", {})
		if not meta.get("workshop_public", false) or int(meta.get("workshop_card", {}).get("learned_at", {}).get("day", -1)) != int(w.day):
			return false
		any = true
	return any

static func _record_direct_statement_for_listener(w, s, l, item: Dictionary, original: Dictionary = {}) -> void:
	if l == null or l.is_shadow or item.get("relay", false) or str(item.get("from", s.id)) != s.id:
		return
	var ik: String = str(item.get("kind", ""))
	if ik == "reading" and item.get("entry") is Dictionary:
		var e: Dictionary = item["entry"]
		var r_fact: Dictionary = Mind.info_fact(w, s, e)
		var is_f: bool = not bool(e.get("true", not e.get("fake", false)))
		var f_why: String = ("lying" if s.is_evil() else "misled") if is_f else ""
		PsychologistRole.record_heard(w, l, s.id, r_fact, is_f, f_why)
	elif ik == "sighting":
		var who_id: String = str(item.get("about", ""))
		if not w.by_id.has(who_id):
			return
		var s_fact: Dictionary = original.duplicate(true) if not original.is_empty() else {"kind": "sighting", "source": s.id, "subject": [who_id], "block": str(item.get("block", "")), "day": int(item.get("day", -1)), "phase": C.NIGHT,
			"text": "%s says they saw %s on %s on night %d." % [s.name, w.by_id[who_id].name, C.block_name(str(item.get("block", ""))), int(item.get("day", -1))]}
		var is_s_false: bool = bool(item.get("lie", false))
		if not is_s_false and not s.is_evil():
			is_s_false = not s.beliefs.any(func(b): return b.get("kind") == "saw" and b.get("phase") == C.NIGHT and str(b.get("who", "")) == who_id and str(b.get("block", "")) == str(item.get("block", "")) and int(b.get("day", -1)) == int(item.get("day", -1)))
		PsychologistRole.record_heard(w, l, s.id, s_fact, is_s_false, "lying" if is_s_false else "")
	elif ik == "alibi":
		var nd_a: int = int(item.get("day", w.day - 1))
		var a_fact: Dictionary = {"kind": "alibi", "source": s.id, "subject": [s.id], "home": true, "block": s.home_block, "day": nd_a, "phase": C.NIGHT,
			"text": "%s says they were home (on %s) on night %d." % [s.name, C.block_name(s.home_block), nd_a]}
		var where_n: String = str(s.history.get(w.time_key(nd_a, C.NIGHT), "home:" + s.home_block))
		var a_false: bool = where_n.begins_with("night:")
		var a_why: String = "lying" if a_false else ""
		PsychologistRole.record_heard(w, l, s.id, a_fact, a_false, a_why)

## Does passing on this item hide its original source (Michael, Nov 28)? Anything someone
## else first said, retold, hides them: unless they're dead (their late reading is named), or
## they've since told the town that very reading. An item heard anonymously stays anonymous.
static func relay_hides_source(src, teller, item: Dictionary) -> bool:
	if src == null or src == teller or not item.get("relay", false):
		return false
	if item.get("anon", false):
		return true
	if not src.alive or item.get("late", false):
		return false
	var e = item.get("entry", null)
	return not (e is Dictionary and e.get("shared", false))

static func _deliver(w, s, l, item: Dictionary, public: bool = false, original: Dictionary = {}) -> void:
	_mark(s, l, item["key"])
	_record_direct_statement_for_listener(w, s, l, item, original)
	# A relay carries the original teller's "lie" flag (the listener's hearsay keeps it, so
	# the item stays what the source said). Passing it on is the relayer's lie only if they
	# are evil and know it: a good relayer repeating Edda's fabrication isn't lying
	# (playtest 26532: Greta was logged as lying for passing on Edda's fake Clerk reading).
	var relayed: bool = item.get("relay", false) and str(item.get("from", s.id)) != s.id
	var relayed_lie: bool = relayed and item.get("lie", false)
	var lie: bool = item.get("lie", false) and (not relayed or s.is_evil())
	if not public and not (s.is_evil() and l.is_evil()):
		w.daily_npc_shares.append({"day": w.day, "phase": w.phase, "loc": s.loc, "speaker": s.id, "listener": l.id, "item": item.duplicate(true)})
	var desc = _describe(w, s, item)
	# A public statement about the listener reaches them as a public receipt (every living
	# mind holds the same public record), but it isn't something told *to* them: no share line.
	var about_self: bool = public and str(item.get("about", "")) == l.id
	if not about_self:
		w.dlog.add("npc_share", s.id, l.id, {"kind": item["kind"], "about": item.get("about", ""), "from": item.get("from", ""),
			"relay": item.get("relay", false), "lie": lie, "relayed_lie": relayed_lie}, "%s tells %s: %s%s" % [s.name, l.name, desc, "  [LIE]" if lie else ""])
	# A telling before the town is one lie, logged once by its caller, not once per hearer.
	if lie and not public:
		var inv_why: String = ""
		if relayed and item.get("late", false) and s.is_evil():
			inv_why = str(w.evil_plan.get("dead_inventions", {}).get("%s:%s" % [s.id, str(item.get("from", ""))], {}).get("why", ""))
		if inv_why != "":
			w.dlog.think(s.id, "lie", "Told %s %s, which the late %s never gave: %s." % [l.name, desc, w.by_id[str(item["from"])].name, inv_why],
				{"lie": true, "use": "dead_invention", "route": "gossip", "dead": str(item["from"])})
		else:
			w.dlog.think(s.id, "lie", "Told %s %s." % [l.name, desc], {"lie": true})
		if not public and s.is_evil() and not l.is_evil() and item.get("kind", "") in ["sighting", "opinion"] and s.id == str(w.evil_plan.get("daily_planter", "")):
			w.evil_plan["plants_today"] = int(w.evil_plan.get("plants_today", 0)) + 1
	var trust_before: Dictionary = l.npc_trust.duplicate()
	# An evil listener knows its own nights too (Codex on #506): checked before its branch below.
	_check_caught_lying(w, l, item, s)
	# A lie it knows is false costs the teller nearly all its trust (caught_lying, #760), but is
	# heard as before #760: at most the old flat loss below the trust it held, so the collapse
	# never discounts the lie as evidence of the teller's guilt (test_own_night_knowledge).
	var heard_trust := func(id: String) -> float:
		var was: float = float(trust_before.get(id, 0.5))
		return maxf(float(l.npc_trust.get(id, 0.5)), was - Tuning.Social.TRUST_ACCUSED_ME)
	var trust_heard: float = heard_trust.call(s.id)
	if s.is_evil() and item["kind"] == "player_word" and not item.get("relay", false):
		w.dlog.think(s.id, "evil_use", "Told %s %s: it helps us." % [l.name, desc], {"use": "player_word", "target": item.get("about", "")})
	if l.is_evil():
		if item["kind"] == "player_word":
			PlayerWords.hear(w, s, l, item, PlayerWords.relay_weight(l, s.id))  # its good self heard it too
		Evil.intel_from_share(w, l, s, item)
		if item["kind"] == "secret":
			l.known_secrets[item["about"]] = s.id
			if item["about"] == s.id and str(item.get("burden", "")) != "":
				Burdens.claim(w, s, str(item["burden"]), false, "trusting %s" % l.name, l.id)
		return
	# Repeats are handled by the listener's ledger (same reading never stacks).
	# The teller's credibility is applied live by the listener's ledger (rel = the source).
	var wgt = clampf(Tuning.Social.HEARSAY_TRUST_SCALE * trust_heard, 0.0, Tuning.Social.HEARSAY_WEIGHT_CAP)
	var times: int = l.heard.get(item["key"].trim_prefix("relay:"), 0)
	l.heard[item["key"].trim_prefix("relay:")] = times + 1
	var hs = item.duplicate()
	hs.erase("seed")  # only the holder's own telling seeds (SocialSeed.maybe_seed sets it); a relay never does (Codex on #622)
	hs["via"] = s.id
	hs["day_heard"] = w.day
	hs["key"] = item["key"].trim_prefix("relay:")
	hs["public"] = public
	match item["kind"]:
		"reading":
			var e: Dictionary = item["entry"]
			var src = w.by_id[item["from"]]
			# A dead soul's reading that clashes with what they told this listener themselves: it
			# notices the swap and doesn't take it (Michael, Dec 20; smarter evil 3.3).
			if relayed and not src.alive and dead_reading_swap(w, l, s.id, src, e):
				return
			# Passed on, it hides its source (Michael, Nov 28): the listener hears an unnamed
			# account and learns nothing of who holds the gift. Not a dead reader's reading, nor
			# one its reader has told the town: those stay named.
			if relay_hides_source(src, s, item):
				hs["anon"] = true
				var a_wgt: float = clampf(Tuning.Social.RELAY_PRIVATE_SCALE * trust_heard, 0.0, Tuning.Social.HEARSAY_WEIGHT_CAP)
				Mind.apply_info(w, l, src, e, a_wgt, s.id, true, false, "private")
			else:
				Mind.apply_info(w, l, src, e, wgt, s.id)
				if not l.known_claims.has(src.id):
					l.known_claims[src.id] = {"role": e["role"], "readings": [], "via": s.id, "first_claimed_day": w.day}
				Mind.hear_claim(w, l, src.id, e["role"], wgt, "relayed", Mind.WorkshopLedger.reading(src.id, e, s.id))
				if not (e in l.known_claims[src.id]["readings"]):
					l.known_claims[src.id]["readings"].append(e)
			if src == s and not relayed:
				MindWithheld.note_shared(w, s, e, l.id)
			l.hearsay.append(hs)
		"sighting":
			var orig_src_id: String = str(item.get("from", s.id))
			var sight_wgt: float = wgt
			# Passed on, it hides its source (Michael, Nov 28): weighed by trust in the teller alone.
			var sight_anon: bool = relay_hides_source(w.by_id.get(orig_src_id), s, item)
			var card = {"kind": "sighting", "source": orig_src_id, "via": s.id, "subject": [item["about"]], "block": item.get("block", ""), "day": item.get("day", -1), "phase": C.NIGHT,
				"learned": [{"day": w.day, "phase": w.phase, "via": s.id}], "text": desc}
			if not original.is_empty():
				card = original.duplicate(true)
				card["via"] = s.id
				card["learned"] = [{"day": w.day, "phase": w.phase, "via": s.id, "public": public}]
			# Already heard from the one who saw it: recognised as that same account, not a
			# second, unnamed one (as for readings, Mind.apply_info).
			if sight_anon and l.ledger.has("heard:" + Mind.WorkshopLedger.Evidence.normalize_card(card).id):
				sight_anon = false
			if sight_anon:
				hs["anon"] = true
				sight_wgt = clampf(Tuning.Social.RELAY_PRIVATE_SCALE * trust_heard, 0.0, Tuning.Social.HEARSAY_WEIGHT_CAP)
			if orig_src_id != s.id and not sight_anon:
				var chain_trust: float = minf(trust_heard, heard_trust.call(orig_src_id))
				sight_wgt = clampf(Tuning.Social.HEARSAY_TRUST_SCALE * chain_trust, 0.0, Tuning.Social.HEARSAY_WEIGHT_CAP)
			if sight_anon:
				card["source"] = ""  # the board's and Workshop's own reading of the card (Quill, #602)
				card["anonymous"] = true
				card["hearing"] = "private"
			var receipt = Mind.WorkshopLedger.Evidence.normalize_card(card)
			var known_origin: String = "" if sight_anon else orig_src_id
			# Unnamed, one observation however many pass it on: kept under what was seen, never who.
			var a_key: String = "heard:anon:%s:%s:%d" % [str(item["about"]), str(item.get("block", "")), int(item.get("day", -1))]
			var s_eid: String = a_key if sight_anon else "heard:" + receipt.id
			# From its witness, a sighting told in private is held at twice its hearsay weight. Passed on
			# unnamed it isn't: at the same trust it counts for less than the witness's word (Michael, Dec 10).
			var held_wgt: float = sight_wgt if sight_anon else sight_wgt * 2.0
			if not sight_anon and l.ledger.has(a_key):
				# Heard unnamed first, now from the one who saw it: one account, now named (as a
				# reading folds, Mind.apply_info).
				held_wgt = maxf(held_wgt, float(l.ledger[a_key].get("weight", 0.0)))
				l.ledger.erase(a_key)
			Mind.ledger_hear(w, l, s_eid, [], held_wgt, [s.id if sight_anon else orig_src_id, item.get("day", -1), "report"],
				{"kind": "tell", "workshop_card": receipt, "workshop_teller": s.id, "workshop_origin": known_origin, "workshop_public": public})
			l.hearsay.append(hs)
		"role_hint":
			# Only the gift's family: remembered, no claim on record yet.
			l.hearsay.append(hs)
		"role_claim":
			var prev: Dictionary = l.known_claims.get(s.id, {})
			l.known_claims[s.id] = {"role": item["role"], "readings": prev.get("readings", []) if prev.get("role", "") == item["role"] else [],
				"via": s.id, "first_claimed_day": mini(int(prev.get("first_claimed_day", w.day)), w.day)}
			Mind.hear_claim(w, l, s.id, item["role"], wgt, "relayed")
			l.hearsay.append(hs)
			if not public and not item.get("relay", false) and item.get("about", "") == s.id:
				s.confided = true
				if item.get("confide", false):
					# Trusted with a secret, the listener warms to them; the confider a little too.
					ValueTally.set_npc(l, s.id, clampf(l.npc_trust.get(s.id, 0.5) + Tuning.Social.CONFIDE_TRUST_LISTENER, 0.0, 1.0), "confided in (listener)")
					ValueTally.set_npc(s, l.id, clampf(s.npc_trust.get(l.id, 0.5) + Tuning.Social.CONFIDE_TRUST_TELLER, 0.0, 1.0), "confided in (teller)")
					w.dlog.add("confide", s.id, l.id, {"role": item["role"], "lie": item.get("lie", false)}, "%s confides their gift to %s." % [s.name, l.name])
		"opinion", "unease":
			# Remember the conversation and teller, without turning their conclusion
			# into evidence about its target (Q4).
			l.hearsay.append(hs)
		"alibi":
			var nd_al: int = int(item.get("day", w.day - 1))
			var al_card = {"kind": "alibi", "source": s.id, "via": s.id, "subject": [s.id], "home": true, "block": s.home_block, "day": nd_al, "phase": C.NIGHT,
				"learned": [{"day": w.day, "phase": w.phase, "via": s.id}], "text": desc}
			var al_rec = Mind.WorkshopLedger.Evidence.normalize_card(al_card)
			Mind.ledger_hear(w, l, "heard:" + al_rec.id, [], wgt * 2.0, [s.id, nd_al, "report"],
				{"kind": "tell", "workshop_card": al_rec, "workshop_teller": s.id, "workshop_origin": s.id, "workshop_public": public})
			l.hearsay.append(hs)
		"day_sighting":
			# Witnessed daytime visits build social fabric and context
			# without manufacturing night-movement suspicion in the listener's ledger.
			l.hearsay.append(hs)
		"meeting":
			# Who was talking with whom: remembered, to pass on when asked about either of
			# them (MindDialogue._meeting_note). Not evidence in the listener's ledger.
			l.hearsay.append(hs)
		"player_word":
			PlayerWords.hear(w, s, l, item, wgt)
			hs["push"] = float(item.get("push", 0.0)) * wgt
			l.hearsay.append(hs)
		"case":
			var proof = w.workshop_roots.call(item["card"]) if w.workshop_roots.is_valid() else {"complete": false, "receipts": {}}
			for receipt in proof.receipts.values():
				var path = {"via": s.id, "kind": "npc_case", "at": {"day": w.day, "phase": w.phase}}
				if not receipt.has("provenance_paths"):
					receipt["provenance_paths"] = []
				receipt.provenance_paths.append(path)
			Mind.ledger_hear(w, l, "relayed-case:%s>%s" % [str(item.card.get("n", Mind.fact_id(item.card))), item["about"]], [], wgt * 2.0, [],
				{"kind": "shared_case", "workshop_receipts": proof.receipts, "workshop_complete": proof.complete, "workshop_teller": s.id})
			if not proof.complete:
				w.dlog.add("evidence_excluded", l.id, item["about"], {"via": s.id}, "Relayed case excluded from shared evidence: its original roots are missing or unsupported.")
			l.hearsay.append(hs)
		"secret":
			var owner = w.by_id[item["about"]]
			l.known_secrets[owner.id] = s.id
			if owner == s:
				Burdens.reveal_cost(w, s, [l])  # an Unrequited confiding its love (burdens prototype)
			if owner != s:
				owner.secret_spread_by_npc = true
			elif str(item.get("burden", "")) != "":
				Burdens.claim(w, s, str(item["burden"]), false, "trusting %s" % l.name, l.id)
	if not public:
		ValueTally.set_npc(l, s.id, clampf(l.npc_trust.get(s.id, 0.5) + gossip_bond(l, s, item), 0.0, 1.0), "private share (gossip bond)")

## How a private share changes the listener's trust in the teller (Oct 30): a small gain
## when the listener believes them (they don't suspect the teller), nothing otherwise, and
## a small loss when it runs down someone the listener trusts.
## "Caught lying about me" (Michael, Nov 21; social trust pass Oct 30): told something about
## itself that its own knowledge proves false, the listener trusts the teller less, by the
## public-accusation loss. Only the teller (the original source), never a relayer. A share item
## carries the claim; see caught_lying for what counts.
static func _check_caught_lying(w, l, item: Dictionary, teller = null) -> void:
	# Passed on with its source hidden, the falsehood has no one to pin it on that the listener
	# was told of (Codex on #613): it never turns against the unnamed source.
	if teller != null and relay_hides_source(w.by_id.get(str(item.get("from", ""))), teller, item):
		return
	var firsthand: bool = not item.get("relay", false)
	if str(item.get("about", "")) == l.id and item.get("kind", "") == "sighting":
		caught_lying(w, l, str(item.get("from", "")), "sighting", {"day": int(item.get("day", -1)), "block": str(item.get("block", ""))}, firsthand)
	elif item.get("kind", "") == "sighting" and str(item.get("about", "")) != "":
		# About someone else that it saw elsewhere that night (Michael, Dec 12).
		caught_lying_about_other(w, l, str(item.get("from", "")), str(item.get("about", "")), int(item.get("day", -1)), str(item.get("block", "")), firsthand)
	elif item.get("kind", "") == "reading" and item.get("entry") is Dictionary:
		caught_lying(w, l, str(item.get("from", "")), "reading", {"entry": item["entry"]}, firsthand)

## Caught lying about someone else (BACKLOG Priority 4; Michael, Dec 11-12). `l` hears that
## `subject_id` was out on `block` on night `nd`, and saw them somewhere else that night itself. A
## night is one place, so one of the two is wrong; how sure it is that the teller lied, not erred,
## is the judge's (SourceDoubt.sighting_false_share, Lantern), split by cause:
## - a Lamplighter or Sexton (real or claimed) walks every block: no catch at all;
## - a Changeling on the script could have worn the subject's face: the same roll as a lie about
##   itself decides whether it sets the face aside (LieGuilt.sets_face_aside); if not, no catch;
## - else the teller's own honest error: the cost scales by how sure it is, as "lied about me".
## A catch costs what a lie about itself would. Evil doesn't catch a teammate, nor a lie about a
## teammate it saw (its cover never saw them). Tests set `other_share_override`.
static var other_share_override = null

## Whether a walk from `subject_id`'s home could pass both blocks: one lies on the way from home to
## the other (WorldNight._walk follows C.route), so both sightings can be true (Codex on #981).
static func route_fits(w, subject_id: String, a: String, b: String) -> bool:
	if not w.by_id.has(subject_id) or a == "" or b == "":
		return false
	var home: String = str(w.by_id[subject_id].home_block)
	return a in C.route(home, b) or b in C.route(home, a)

## What `l` saw of `subject_id` on night `nd` somewhere other than `block`: the belief, or {}.
static func seen_elsewhere(l, subject_id: String, nd: int, block: String) -> Dictionary:
	for b in l.beliefs:
		if str(b.get("kind", "")) == "saw" and str(b.get("who", "")) == subject_id and int(b.get("day", -1)) == nd \
				and int(b.get("phase", -1)) == C.NIGHT and str(b.get("block", "")) != "" and str(b.get("block", "")) != block:
			return b
	return {}

static func _other_share(w, l, teller_id: String, subject_id: String, nd: int, block: String, seen: Dictionary) -> Dictionary:
	if other_share_override != null:
		return other_share_override.call(w, l, teller_id, subject_id, nd, block, seen)
	var SD = load("res://workshop/source_doubt.gd")
	if not SD.get_script_method_list().any(func(m): return str(m.get("name", "")) == "sighting_false_share"):
		return {}  # Lantern's entry point (#982) not yet on main: no catch
	# Through the listener's own judge and plan, as "lied about me" asks it (Lantern, #982); evil
	# through its cover mind, as its good self would (Codex on #981).
	var judge = l.shadow if l.is_evil() and l.shadow != null else l
	return load("res://sim/lie_guilt.gd").reading_false(w, judge, teller_id, {"kind": "sighting", "day": nd, "block": block, "who": subject_id,
		"known": {"kind": "seen", "who": subject_id, "block": str(seen.get("block", ""))}})

## How sure `l` is that the teller lied about `subject_id` ({"guilt", "seen_block"}), or {}.
static func other_lie_guilt(w, l, teller_id: String, subject_id: String, nd: int, block: String) -> Dictionary:
	if l == null or not l.alive or teller_id in ["", "player", l.id] or subject_id in ["", l.id, teller_id] \
			or not w.by_id.has(teller_id) or not w.by_id.has(subject_id) or nd < 0:
		return {}
	if l.is_evil() and (w.by_id[subject_id].is_evil() or w.by_id[teller_id].is_evil()):
		return {}
	# A real Lamplighter or Sexton walks every block, so it may truly have been both places: no
	# catch (Michael, Dec 12). The judge's walker share covers a claimed one; the truth is the sim's.
	if str(w.by_id[subject_id].role) in ["lamplighter", "sexton"]:
		return {}
	var seen: Dictionary = seen_elsewhere(l, subject_id, nd, block)
	if seen.is_empty() or route_fits(w, subject_id, str(seen.get("block", "")), block):
		return {}
	var share: Dictionary = _other_share(w, l, teller_id, subject_id, nd, block, seen)
	if share.is_empty() or float(share.get("walker_share", 0.0)) > 0.0:
		return {}
	return _guilt_from_share(w, l, teller_id, subject_id, nd, share, seen)

## The vouch (Michael, Dec 12): `l` hears `teller_id` say `subject_id` stayed home on night `nd`,
## and saw them out that night itself. The judge (SourceDoubt.sighting_false_share through
## LieGuilt.reading_false, Lantern #993) says how sure it is the teller lied rather than erred; a
## glimpse on the subject's own block may only have been them leaving home, and the judge finds
## nothing then. Its face share is the chance its own glimpse was the Changeling in their face,
## which would make the vouch true: the same seeded roll decides whether it sets that aside.
## {"guilt", "seen_block", "seen"} or {}.
static func vouch_lie_guilt(w, l, teller_id: String, subject_id: String, nd: int) -> Dictionary:
	if l == null or not l.alive or teller_id in ["", "player", l.id] or subject_id in ["", l.id, teller_id] \
			or not w.by_id.has(teller_id) or not w.by_id.has(subject_id) or nd < 0:
		return {}
	if l.is_evil() and (w.by_id[subject_id].is_evil() or w.by_id[teller_id].is_evil()):
		return {}
	var seen: Dictionary = seen_out(w, l, subject_id, nd)
	if seen.is_empty():
		return {}
	var share: Dictionary
	if other_share_override != null:
		share = other_share_override.call(w, l, teller_id, subject_id, nd, "", seen)
	else:
		var judge = l.shadow if l.is_evil() and l.shadow != null else l
		share = load("res://sim/lie_guilt.gd").reading_false(w, judge, teller_id, {"kind": "alibi", "day": nd, "who": subject_id, "home": true,
			"known": {"kind": "seen", "who": subject_id, "block": str(seen.get("block", ""))}})
	if share.is_empty():
		return {}
	return _guilt_from_share(w, l, teller_id, subject_id, nd, share, seen)

## What `l` saw of `subject_id` out on night `nd` (a glimpse with a block), preferring one off their
## own block, which can't be them merely leaving home; {} if none.
static func seen_out(w, l, subject_id: String, nd: int) -> Dictionary:
	var home: String = str(w.by_id[subject_id].home_block) if w.by_id.has(subject_id) else ""
	var best: Dictionary = {}
	for b in l.beliefs:
		if str(b.get("kind", "")) == "saw" and str(b.get("who", "")) == subject_id and int(b.get("day", -1)) == nd \
				and int(b.get("phase", -1)) == C.NIGHT and str(b.get("block", "")) != "":
			if best.is_empty() or (str(best.get("block", "")) == home and str(b.get("block", "")) != home):
				best = b
	return best

## Guilt from the judge's split: the face share set aside or not by the seeded roll, then 1 - the
## honest share. Shared by a sighting about someone else and a vouch.
static func _guilt_from_share(w, l, teller_id: String, subject_id: String, nd: int, share: Dictionary, seen: Dictionary) -> Dictionary:
	var honest: float = float(share.get("honest_share", 1.0))
	if float(share.get("face_share", 0.0)) > 0.0:
		# The roll a lie about itself uses (LieGuilt.face_aside_chance: Confidence and distrust of the
		# teller), decided once per teller, subject and night, from its own seeded draw.
		var fkey: String = "face_aside_other:%s:%s:%d" % [teller_id, subject_id, nd]
		if not l.dialogue_memory.has(fkey):
			var r := RandomNumberGenerator.new()
			r.seed = hash([w.seed_value, l.id, teller_id, subject_id, nd, "face_aside_other"])
			l.dialogue_memory[fkey] = load("res://sim/lie_guilt.gd").face_aside_chance(l, teller_id) > r.randf()
		if not bool(l.dialogue_memory[fkey]):
			return {}
		honest -= float(share.get("face_share", 0.0))  # the stolen face set aside
	var guilt: float = clampf(1.0 - honest, 0.0, 1.0)
	if guilt <= 0.0:
		return {}
	return {"guilt": guilt, "seen_block": str(seen.get("block", "")), "seen": seen}

## The catch itself: trust in the teller drops as for a lie about itself, once per teller, subject
## and night (hearsay first, upgraded when heard firsthand), and it's remembered. Returns the
## verdict, or {} when nothing was caught.
static func caught_lying_about_other(w, l, teller_id: String, subject_id: String, nd: int, block: String, firsthand: bool = true, vouch: bool = false) -> Dictionary:
	var v: Dictionary = vouch_lie_guilt(w, l, teller_id, subject_id, nd) if vouch else other_lie_guilt(w, l, teller_id, subject_id, nd, block)
	if v.is_empty():
		return {}
	var key: String = "caught_other:%s:%s:%d" % [teller_id, subject_id, nd]
	var prior = l.dialogue_memory.get(key, null)
	var upgrade: bool = firsthand and str(prior) == "hearsay"
	if prior != null and not upgrade:
		return v
	l.dialogue_memory[key] = "firsthand" if firsthand else "hearsay"
	var before: float = float(l.npc_trust.get(teller_id, 0.5))
	var after: float = before if upgrade else before - Tuning.Social.TRUST_ACCUSED_ME
	if firsthand:
		after = minf(after, before * (1.0 - Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE * float(v.guilt)))
		var lied: Array = l.dialogue_memory.get("lied_about_other", [])
		lied.append({"liar": teller_id, "subject": subject_id, "night": nd, "day": int(w.day), "claim_block": block, "seen_block": str(v.seen_block), "vouch": vouch})
		l.dialogue_memory["lied_about_other"] = lied
	ValueTally.set_npc(l, teller_id, clampf(after, 0.0, 1.0), "caught lying about another")
	w.dlog.add("npc_trust", l.id, teller_id, {"from": snappedf(before, 0.01), "to": snappedf(l.npc_trust[teller_id], 0.01), "why": "caught_lying_about_other",
		"subject": subject_id, "night": nd, "guilt": snappedf(float(v.guilt), 0.001), "firsthand": firsthand, "vouch": vouch},
		("%s trusts %s less: %s said %s stayed home on night %d, and %s saw them out by %s." % [l.name, w.by_id[teller_id].name, w.by_id[teller_id].name,
		w.by_id[subject_id].name, nd, l.name, C.block_name(str(v.seen_block))]) if vouch else
		("%s trusts %s less: %s put %s out by %s on night %d, and %s saw them by %s." % [l.name, w.by_id[teller_id].name, w.by_id[teller_id].name,
		w.by_id[subject_id].name, C.block_name(block), nd, l.name, C.block_name(str(v.seen_block))]))
	return v

## What `target` knows to be false about itself, said by `teller_id`:
## - "sighting": out on night `day`, when it spent that night at home;
## - "reading": a reading that names it alone as evil, when it is good.
## It can't tell a lie from a mistake (a poisoned reader, say), so it reacts to the falsehood
## itself. Once per teller and claim. Returns whether it reacted.
const EVIL_ASSERTING_SHAPES = ["PING", "GROUP_COUNT", "ROLE_AT_SITE", "ROLE_IN_GROUP"]
const EVIL_ASSERTING_GIFTS = ["martyr", "coroner"]

static func _asserts_evil(e: Dictionary) -> bool:
	var role: String = str(e.get("role", ""))
	if role in EVIL_ASSERTING_GIFTS:
		return true
	if not C.has_role_def(role):
		return false
	var rdef = C.role_def(role)
	var shape: String = str(rdef.get("shape"))
	# ROLE_AT_SITE counts only when it reads for evil (Dowser, Hearthwitch, Diviner); the Medium's
	# hearth relay passes on what it heard, asserting nothing itself (Codex on #506).
	if shape == "ROLE_AT_SITE" and str(rdef.get("site_mode")) not in ["group_count", "group_minion"]:
		return false
	return shape in EVIL_ASSERTING_SHAPES

## How many times a listener's own knowledge lifts a reading's odds of being false over a blank
## view's (LieGuilt.reading_false's p_false against its p_false_prior). 0 when there is no prior
## to compare. A blank view that already finds it certainly false means no world it allows makes
## the reading true, by what it knows of itself (a Registrar listing roles it doesn't hold) or by
## the gift's own rule against what has happened (a Martyr's "evil" needs its target hanged, and
## it lives): proof all the same (INF; Lantern).
static func _proof_lift(rf: Dictionary) -> float:
	if not rf.has("p_false_prior"):
		return 0.0
	var p: float = float(rf.get("p_false", 0.0))
	var q: float = float(rf.get("p_false_prior", 1.0))
	if q >= 1.0 or p >= 1.0:
		return INF
	if q <= 0.0:
		return INF if p > 0.0 else 0.0
	return (p / (1.0 - p)) / (q / (1.0 - q))


## A firsthand lie (told to it directly, or a real receipt the player shows it) costs nearly all
## its trust in the teller, as sure as it is that it wasn't an honest slip (LieGuilt; Michael,
## Nov 30): trust *= 1 - TRUST_LIED_ABOUT_ME_SHARE * guilt, never less than the old flat
## TRUST_ACCUSED_ME. Hearsay ("Agnes says Bart saw you out") keeps the flat loss: the relayer
## could have made up "Bart said" (as the judge's knowledge.evil, Lantern).
static func caught_lying(w, target, teller_id: String, kind: String, data: Dictionary, firsthand: bool = true) -> bool:
	if target == null or not target.alive or teller_id == "" or teller_id == target.id or teller_id == "player" or not w.by_id.has(teller_id):
		return false
	var key: String = ""
	var what: String = ""
	var reading_guilt: float = -1.0
	if kind == "sighting":
		var nd: int = int(data.get("day", -1))
		if nd < 0 or not str(target.history.get(w.time_key(nd, C.NIGHT), "")).begins_with("home:"):
			return false
		if load("res://sim/lie_guilt.gd").met_own_face(target, nd):
			return false   # it met that face itself: the teller saw the Changeling
		key = "caught:%s:sighting:%d" % [teller_id, nd]
		what = "said I was out on night %d, and I was home" % nd
	elif kind == "reading":
		var e: Dictionary = data.get("entry", {})
		# A movement report (a Night Watch's) names who was out, not who is evil: it's a
		# sighting, false only if it puts them out on a night they spent at home (Codex on #506).
		var rdef = C.role_def(str(e.get("role", ""))) if C.has_role_def(str(e.get("role", ""))) else null
		if rdef != null and str(rdef.get("shape")) == "NIGHT_SPOT":
			if not target.id in load("res://sim/gifts.gd").seen_out(e):
				return false
			return caught_lying(w, target, teller_id, "sighting", {"day": int(e.get("day", -1)), "block": str(e.get("data", {}).get("block", "")), "watch": true}, firsthand)
		# Only a reading that asserts evil counts (Codex and Bailiff on #506): an allow-list of
		# the shapes whose implicated() means "evil among these", plus the bespoke gifts that say
		# so outright. A Medium relays what it heard; a Registrar's yes says it holds one of the
		# listed roles, good ones included; any new gift stays out until it's added here.
		if not (target.id in Gifts.subjects(e)):
			return _caught_reading_about_others(w, target, teller_id, e, firsthand)
		if target.is_evil():
			return false
		# Heard firsthand, it asks its own judge (Michael, Dec 6; LieGuilt.reading_false, Lantern's
		# #771): how likely the reading is false in the worlds it still believes, the reading left
		# out, and how likely the teller is good all the same (a broken gift, a Marked name). It
		# reacts only when the reading is all but proven false (LIE_PROVEN_MIN) and what it knows,
		# not the base rate, made it so (LIE_PROVEN_LIFT, _proof_lift). With no judge to
		# ask (hearsay, a sim-only world), the old rule: an evil-asserting reading naming it alone.
		var rf: Dictionary = load("res://sim/lie_guilt.gd").reading_false(w, target, teller_id, e) if firsthand else {}
		if not rf.is_empty():
			if float(rf.get("p_false", 0.0)) < Tuning.Social.LIE_PROVEN_MIN:
				return false
			if _proof_lift(rf) < Tuning.Social.LIE_PROVEN_LIFT:
				return false
			reading_guilt = clampf(float(rf.get("p_false", 0.0)) * (1.0 - float(rf.get("honest_share", 1.0))), 0.0, 1.0)
		elif not _asserts_evil(e) or Gifts.implicated(e) != [target.id]:
			return false
		key = "caught:%s:reading:%d:%s" % [teller_id, int(e.get("day", -1)), str(e.get("role", ""))]
		what = "claimed a reading about me that I know is false"
	else:
		return false
	# Once per teller and claim, at the strength it came: heard as hearsay first, the same lie
	# shown firsthand later (the player's real receipt) still takes the full loss, without the
	# hearsay's floor charged again (Codex on #760). An older record of `true` was firsthand.
	var prior = target.dialogue_memory.get(key, null)
	var upgrade: bool = firsthand and str(prior) == "hearsay"
	if prior != null and not upgrade:
		return false
	target.dialogue_memory[key] = "firsthand" if firsthand else "hearsay"
	var before: float = float(target.npc_trust.get(teller_id, 0.5))
	var guilt: float = -1.0
	if firsthand and kind == "sighting":
		# The block it named (a glimpse's, or the block the watch kept) places the teller there, so
		# the judge weighs where an honest teller would have had to be (Codex on #780).
		var claim: Dictionary = {"kind": "sighting", "night": int(data.get("day", -1)), "block": str(data.get("block", ""))}
		if data.get("watch", false):
			claim = {"kind": "nightwatch", "night": int(data.get("day", -1)), "block": str(data.get("block", ""))}
		guilt = load("res://sim/lie_guilt.gd").guilt(w, target, teller_id, claim)
	elif kind == "reading":
		guilt = reading_guilt
	if upgrade and guilt <= 0.0:
		return false  # nothing firsthand adds: the hearsay loss stands
	var after: float = before if upgrade else before - Tuning.Social.TRUST_ACCUSED_ME
	if guilt > 0.0:
		after = minf(after, before * (1.0 - Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE * guilt))
	ValueTally.set_npc(target, teller_id, clampf(after, 0.0, 1.0), "accused me (%s)" % kind)
	if guilt > 0.0:
		# Remembered, to tell those it trusts (lied_about_me.md §4).
		var lied: Array = target.dialogue_memory.get("lied_about_me", [])
		var lie_kind: String = "reading" if kind == "reading" else "night"
		var nd_l: int = int(data.get("entry", {}).get("day", -1)) if kind == "reading" else int(data.get("day", -1))
		if not lied.any(func(r): return str(r.get("liar", "")) == teller_id and int(r.get("night", -1)) == nd_l and str(r.get("kind", "night")) == lie_kind):
			lied.append({"liar": teller_id, "night": nd_l, "day": int(w.day), "kind": lie_kind})
		target.dialogue_memory["lied_about_me"] = lied
	w.dlog.add("npc_trust", target.id, teller_id, {"from": snappedf(before, 0.01), "to": snappedf(target.npc_trust[teller_id], 0.01), "why": "caught_lying", "claim": kind, "guilt": snappedf(guilt, 0.001), "firsthand": firsthand},
		"%s trusts %s less: %s %s." % [target.name, w.by_id[teller_id].name, w.by_id[teller_id].name, what])
	return true

## Readings about others (BACKLOG Priority 4; Michael, Dec 12; Lantern's #985): a reading heard
## firsthand that names only others is weighed only where the listener's own readings speak to
## someone it names too (SourceDoubt.reading_clash_people); then the judge, as for a reading about
## itself (LieGuilt.reading_false, which already holds its doubt in its own readings: a poisoned or
## turned gift), with the same proof gates (LIE_PROVEN_MIN, LIE_PROVEN_LIFT). No extra discount.
## Evil judges through its cover mind (its readings without the made-up ones), never a teammate's
## reading. Trust only: no meeting rebuttal (none was approved for readings about others).
static func _caught_reading_about_others(w, target, teller_id: String, e: Dictionary, firsthand: bool) -> bool:
	if not firsthand:
		return false
	if target.is_evil() and w.by_id[teller_id].is_evil():
		return false
	var judge = target.shadow if target.is_evil() and target.shadow != null else target
	if judge.is_evil() and not judge.is_shadow:
		return false
	# A real mind's own readings, its made-up ones left out; a cover mind's whole log, since the
	# made-up readings it took as its own are its knowledge (Codex on #1000).
	var own: Array = judge.info_log.filter(func(x): return x is Dictionary and (judge.is_shadow or not x.get("fake", false)))
	var clash: Array = load("res://workshop/source_doubt.gd").reading_clash_people(own, e, target.id)
	if clash.is_empty():
		return false
	var rf: Dictionary = load("res://sim/lie_guilt.gd").reading_false(w, judge, teller_id, e)
	if rf.is_empty() or float(rf.get("p_false", 0.0)) < Tuning.Social.LIE_PROVEN_MIN or _proof_lift(rf) < Tuning.Social.LIE_PROVEN_LIFT:
		return false
	var guilt: float = clampf(float(rf.get("p_false", 0.0)) * (1.0 - float(rf.get("honest_share", 1.0))), 0.0, 1.0)
	var key: String = "caught:%s:reading_other:%d:%s" % [teller_id, int(e.get("day", -1)), str(e.get("role", ""))]
	if target.dialogue_memory.has(key):
		return false
	target.dialogue_memory[key] = "firsthand"
	var before: float = float(target.npc_trust.get(teller_id, 0.5))
	var after: float = before - Tuning.Social.TRUST_ACCUSED_ME
	if guilt > 0.0:
		after = minf(after, before * (1.0 - Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE * guilt))
		var lied: Array = target.dialogue_memory.get("lied_about_other", [])
		lied.append({"liar": teller_id, "subjects": clash.duplicate(), "night": int(e.get("day", -1)), "day": int(w.day), "kind": "reading", "role": str(e.get("role", ""))})
		target.dialogue_memory["lied_about_other"] = lied
	ValueTally.set_npc(target, teller_id, clampf(after, 0.0, 1.0), "reading about others clashed with mine")
	var names: String = ", ".join(PackedStringArray(clash.map(func(x): return w.by_id[x].name if w.by_id.has(x) else str(x))))
	w.dlog.add("npc_trust", target.id, teller_id, {"from": snappedf(before, 0.01), "to": snappedf(target.npc_trust[teller_id], 0.01), "why": "caught_lying_reading_other",
		"subjects": clash, "guilt": snappedf(guilt, 0.001), "p_false": snappedf(float(rf.get("p_false", 0.0)), 0.001)},
		"%s trusts %s less: %s claimed a reading about %s that its own readings say is false." % [target.name, w.by_id[teller_id].name, w.by_id[teller_id].name, names])
	return true

## A dead soul's reading passed on (by gossip or the meeting's late relay) that clashes with the one
## that soul told this listener itself, for the same night in the same gift: the listener notices
## the swap (Michael, Dec 20; smarter evil 3.3; Quill's analysis). It keeps the version it heard
## firsthand, takes nothing from this one, and trusts the teller less, as for a reading it knows is
## false (caught_lying's TRUST_ACCUSED_ME and TRUST_LIED_ABOUT_ME_SHARE). Once per teller and
## reading. Evil listeners know better and aren't fooled either way. Returns whether it noticed.
## A reading's data as a comparable key, with unordered lists of names sorted: "one of A and B" and
## "one of B and A" say the same (Codex on #1209).
static func reading_data_key(d) -> String:
	if not d is Dictionary:
		return JSON.stringify(d, "", true)
	var c: Dictionary = {}
	for k in d:
		var v = d[k]
		if v is Array and v.all(func(x): return x is String):
			var sv: Array = v.duplicate()
			sv.sort()
			c[k] = sv
		else:
			c[k] = v
	return JSON.stringify(c, "", true)

static func dead_reading_swap(w, l, teller_id: String, src, e: Dictionary) -> bool:
	if l.is_evil() or src.alive or teller_id == src.id or l.id == src.id:
		return false
	var nd: int = int(e.get("day", -1))
	var nk: String = Gifts.night_key(e)
	var firsthand = null
	for h in l.hearsay:
		if str(h.get("kind", "")) != "reading" or str(h.get("from", "")) != src.id or str(h.get("via", "")) != src.id or h.get("anon", false):
			continue
		var o: Dictionary = h.get("entry", {})
		if Gifts.night_key(o) == nk:
			firsthand = o
			break
	if firsthand == null or reading_data_key(firsthand.get("data", {})) == reading_data_key(e.get("data", {})):
		return false
	var key: String = "caught:%s:dead_swap:%s:%s" % [teller_id, src.id, nk]
	if l.dialogue_memory.has(key):
		return true
	l.dialogue_memory[key] = true
	var before: float = float(l.npc_trust.get(teller_id, 0.5))
	var after: float = minf(before - Tuning.Social.TRUST_ACCUSED_ME, before * (1.0 - Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE))
	ValueTally.set_npc(l, teller_id, clampf(after, 0.0, 1.0), "passed on a dead soul's reading that clashed with what they told me")
	w.dlog.add("npc_trust", l.id, teller_id, {"from": snappedf(before, 0.01), "to": snappedf(float(l.npc_trust[teller_id]), 0.01), "why": "caught_dead_reading_swap",
		"dead": src.id, "night": nd, "role": str(e.get("role", ""))},
		"%s trusts %s less: the late %s told %s otherwise about %s." % [l.name, w.by_id[teller_id].name, src.name, l.name, C.ordinal_night(nd)])
	return true

static func gossip_bond(l, s, item: Dictionary) -> float:
	var about: String = item.get("about", "")
	var against: bool = item["kind"] in ["opinion", "unease", "case", "sighting"] or (item["kind"] == "reading" and _implicates(item))
	if against and about != "" and about != s.id and l.npc_trust.get(about, 0.5) >= Tuning.Social.GOSSIP_SMEAR_TRUST:
		return -Tuning.Social.GOSSIP_BOND
	if Mind.susp(l, s.id) < Tuning.Social.GOSSIP_BELIEVED_BELOW:
		return Tuning.Social.GOSSIP_BOND
	return 0.0

## A relayed reading that speaks against someone (a "yes", a pair with an evil role, a
## positive count) rather than clearing them.
static func _implicates(item: Dictionary) -> bool:
	var data = item.get("entry", {}).get("data", {})
	if not data is Dictionary:
		return false
	return data.get("yes", false) or int(data.get("count", 0)) > 0 or (data.has("role") and C.ROLES.get(data.role, {}).get("align", "good") == "evil")

static func _describe(w, s, item: Dictionary) -> String:
	var src = item.get("from", "")
	var via = ""
	if item.get("relay", false) and src != s.id and w.by_id.has(src):
		via = " (heard from %s)" % w.by_id[src].name
	match item["kind"]:
		"reading":
			return "their %s reading: %s%s" % [C.role_name(item["entry"]["role"]), item["entry"]["text"], via]
		"sighting":
			return "%s was out on %s on night %d%s" % [w.by_id[item["about"]].name, C.block_name(item["block"]), item["day"], via]
		"alibi":
			return "%s stayed home on %s on night %d%s" % [w.by_id[item["about"]].name, C.block_name(item["block"]), item["day"], via]
		"opinion":
			return "they distrust %s%s" % [w.by_id[item["about"]].name, via]
		"unease":
			return "they feel uneasy about %s%s" % [w.by_id[item["about"]].name, via]
		"meeting":
			return "%s and %s were talking at %s%s" % [w.by_id[item["about"]].name, w.by_id[item["with"]].name, w.loc_name(str(item["loc"])), via]
		"day_sighting":
			var dname: String = w.by_id[item["about"]].name
			var dloc: String = str(item.get("loc", ""))
			if dloc != "":
				var lname: String = w.loc_name(dloc)
				return "%s was seen at %s%s" % [dname, lname, via]
			return "%s was seen on %s during the day%s" % [dname, C.block_name(str(item.get("block", ""))), via]
		"case":
			return "the Demonologist's case against %s" % w.by_id[item["about"]].name
		"player_word":
			return PlayerWords.describe(w, item)
		"role_hint":
			return "their gift is %s" % C.HINT_PACKAGES[item["package"]]["name"]
		"role_claim":
			return "they are the %s" % C.role_name(item["role"])
		"secret":
			var o = w.by_id[item["about"]]
			return "%s's secret: %s %s" % [o.name, o.name, Burdens.phrase(o)]
	return item["kind"]

## Evil members in the same crowded tavern can pass word unobserved (slow, partial).
static func tavern_whispers(w) -> void:
	if w.npcs_at("tavern").size() < Tuning.Social.TAVERN_WHISPER_MIN_CROWD:
		return
	# A silenced member can't whisper either (Michael, Nov 27: a silenced NPC shares nothing,
	# in private too).
	var here: Array = w.evil_team().filter(func(x): return x.loc == "tavern" and x.busy_with == "" and not x.silenced)
	for i in range(here.size()):
		for j in range(i + 1, here.size()):
			var d = here[i]
			var m = here[j]
			if Evil.unshared_intel(d, m) + Evil.unshared_intel(m, d) > 0 and w.decision_roll(d, "whisper_intelligence", Tuning.Social.TAVERN_WHISPER_CHANCE, {}, m.id):
				d.talked_with[m.id] = w.day
				m.talked_with[d.id] = w.day
				Evil.share_intel(w, d, m, "whisper in the crowded tavern")

# ---------------------------------------------------------------- agreement

## Backing a case builds trust (BACKLOG, Michael, Nov 18): a good NPC warms a little to
## someone who agrees with it (Trust.AGREEMENT_STEP, rebalanced Nov 19 so that confirming
## readings carry more of how trust builds), at most once a day for each ally: a day of
## agreeing votes is one agreement, not one per ballot. Evil NPCs' own trust isn't moved (their shadow copies it).
static func agreement_trust(w, l, ally_id: String, why: String) -> void:
	if l == null or not l.alive or l.is_evil() or ally_id == l.id or not w.by_id.has(ally_id):
		return
	var agreed: Dictionary = l.dialogue_memory.get("agreed_on_day", {})
	if int(agreed.get(ally_id, -1)) == w.day:
		return
	agreed[ally_id] = w.day
	l.dialogue_memory["agreed_on_day"] = agreed
	ValueTally.set_npc(l, ally_id, clampf(l.npc_trust.get(ally_id, 0.5) + Tuning.Trust.AGREEMENT_STEP, 0.0, 1.0), "agreement")
	w.dlog.add("npc_trust", l.id, ally_id, {"to": snappedf(l.npc_trust[ally_id], 0.001), "agreement": why}, "%s %s" % [ally_id, why])

## Someone nominated or accused `target_id` in front of the town: every good NPC who already
## suspects them enough to name them (Meeting.SUSPECT_NAMING_FLOOR) agrees.
static func backing_trust(w, target_id: String, backer_id: String, why: String) -> void:
	for l in w.living():
		if l.id == target_id or l.id == backer_id:
			continue
		if Mind.susp(l, target_id) >= Tuning.Meeting.SUSPECT_NAMING_FLOOR:
			agreement_trust(w, l, backer_id, why)

## After a vote: each good voter warms to those who voted the same way (a no vote is how one
## NPC stands up for another, so this covers defences too).
static func vote_agreement_trust(w, nominee_id: String, yes: Array, no: Array) -> void:
	for side in [[yes, "voted with me to hang %s" % nominee_id], [no, "voted with me to spare %s" % nominee_id]]:
		var ids: Array = side[0]
		for a in ids:
			if a == nominee_id or not w.by_id.has(a):
				continue
			for b in ids:
				if b != a and b != nominee_id:
					agreement_trust(w, w.by_id[a], b, side[1])

# ---------------------------------------------------------------- paranoia

## Paranoia drift (a nightly flat rise in everyone's suspicion) was removed Oct 30: under the
## relative listener prior it carried no information. Urgency now lowers the vote bar
## (Tuning.Meeting.VOTE_URGENCY_PER_DEATH).

# ---------------------------------------------------------------- confirming readings

## Trust from a reading that confirms what I know or strongly believe (BACKLOG, Michael, Nov 19,
## set R3): each reading a good listener holds is judged once (ReadingConfirm.assess, on the
## listener's chances before it heard it), and a confirmation raises its trust in the teller by
## the tier's size. A reading a Martyr's save later proves before the town is judged again, once,
## since it was always heard before the save, and earns what's left up to that tier's size
## (playtest 73881; Michael, Dec 10). The record (`workshop_state.confirmed_readings`: teller -> its best
## confirmation; kept with the NPC's beliefs, not `dialogue_memory`, which holds only speech) is kept for
## what the NPC says (MindDialogue / MindMeeting: "their readings agree with what I know"). An
## evil NPC's good self keeps the record too, so it can say so honestly; its own trust doesn't
## move (the shadow copies the real NPC's). Returns whether any trust moved, so the refresh can
## capture again and solve with the new trust (a repeated refresh then changes nothing).
static func reading_confirm_trust(w, n, view: Dictionary, listener: Dictionary, chances: Dictionary) -> bool:
	var moved: bool = false
	var RC = load("res://workshop/reading_confirm.gd")
	var seen: Dictionary = n.workshop_state.get("confirm_seen", {})
	# Readings first judged after a save that proves them, which it never judges again.
	var late: Dictionary = n.workshop_state.get("confirm_late", {})
	var record: Dictionary = n.workshop_state.get("confirmed_readings", {})
	var rank: Dictionary = {"small": 1, "moderate": 2, "known": 3}
	var size: Dictionary = {"small": Tuning.Trust.READING_TRUST_SMALL, "moderate": Tuning.Trust.READING_TRUST_MODERATE, "known": Tuning.Trust.READING_TRUST_KNOWN}
	for c in view.get("cards", []):
		var src: String = str(c.get("source", ""))
		var cid: String = str(c.get("id", ""))
		# Once for each reading: a Medium's relay of a reading already heard is the same reading
		# (its logical origin), though its receipt has an id of its own (Codex on #319).
		var origin: String = str(c.get("logical_origin", cid))
		if str(c.get("kind", "")) != "report" or src == n.id or not w.by_id.has(src):
			continue
		var before: String = str(seen.get(origin, ""))
		if seen.has(origin) and (before == "known" or late.has(origin) or not RC.proved_in_public(c, listener)):
			continue
		# A reading first judged after the save that proves it repeats what the whole town already
		# knows, which anyone could, evil too: it's judged as if there were no save (Lantern on #908).
		var judge_as: Dictionary = listener
		if not seen.has(origin) and RC.proved_in_public(c, listener):
			late[origin] = true
			judge_as = listener.duplicate()
			var bare: Dictionary = listener.get("knowledge", {}).duplicate()
			bare.erase("public_roles")
			judge_as["knowledge"] = bare
		var r: Dictionary = RC.assess(view, c, judge_as, chances)
		var tier: String = str(r.get("tier", "none"))
		# The highest tier reached stays: a later judgement lower than it changes nothing, so the
		# step to a higher one is only what's left (Lantern on #908).
		if seen.has(origin) and int(rank.get(tier, 0)) <= int(rank.get(before, 0)):
			continue
		seen[origin] = tier
		if not rank.has(tier):
			continue
		var best: Dictionary = record.get(src, {})
		# A reading about only me confirms what I know of myself, not something to cite for the
		# reader (playtest 51795): it still moves trust, but isn't kept to speak of.
		var self_only: bool = Gifts.subjects({"role": str(c.get("role", "")), "data": c.get("data", {})}) == [n.id]
		if not self_only and (best.is_empty() or int(rank[tier]) > int(rank.get(str(best.get("tier", "")), 0))):
			record[src] = {"tier": tier, "card": cid, "day": w.day, "source": str(r.get("source", "")), "agreement": snappedf(float(r.get("agreement", 0.0)), 0.001)}
		if n.is_shadow or n.is_evil():
			continue
		var was: float = n.npc_trust.get(src, 0.5)
		var step: float = float(size[tier]) - float(size.get(before, 0.0))
		ValueTally.set_npc(n, src, clampf(was + step, 0.0, 1.0), "reading confirmed (%s)" % tier)
		moved = moved or not is_equal_approx(was, n.npc_trust[src])
		w.dlog.add("npc_trust", n.id, src, {"to": snappedf(n.npc_trust[src], 0.001), "step": step, "confirmation": tier, "source": str(r.get("source", "")), "card": cid},
			"%s's reading confirms what %s %s (%s)" % [src, n.id, "knows" if tier == "known" else "believes", tier])
	n.workshop_state["confirm_seen"] = seen
	if not late.is_empty():
		n.workshop_state["confirm_late"] = late
	n.workshop_state["confirmed_readings"] = record
	return moved

## "Their readings agree with what I know" (Michael, Nov 19): the speaker's best confirmation of
## `t_id`'s readings, when it's moderate or known, else {}. An evil speaker answers from its good
## self's record, so it only ever says this when it's true from that view.
static func readings_agree_record(n, t_id: String) -> Dictionary:
	var mind = n.shadow if n.is_evil() and n.shadow != null else n
	var rec: Dictionary = mind.workshop_state.get("confirmed_readings", {}).get(t_id, {})
	if str(rec.get("tier", "")) in ["moderate", "known"]:
		return rec
	return {}

## The player's card for it: the speaker speaks up for `t`, citing the reading.
static func readings_agree_fact(n, t, rec: Dictionary) -> Dictionary:
	return {"kind": "opinion", "subject": [t.id], "source": n.id, "stance": "for", "reason": "readings_agree", "cites": str(rec.get("card", "")),
		"text": "%s says %s's readings agree with what they know." % [n.name, t.name]}
