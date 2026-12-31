## NPCs approaching the player, and the player asking about a role (split from
## `sim/social.gd`; part of Social's inheritance chain).
extends "res://sim/social_base.gd"


# ---------------------------------------------------------------- approaches

## Pick an NPC who wants a word with the player at the start of a phase, or null.
## `skip_id`: whoever you talked with last phase doesn't come straight back to you (playtest
## triage 1.8). Their noise draw still happens so the RNG stream doesn't shift.
## `heard`: called with (someone, a piece of their gossip), whether the player has heard it already (game/heard_gossip.gd). Nobody comes with that alone.
static func approach_candidate(w, skip_id: String = "", heard: Callable = Callable()):
	var scripted: Dictionary = load("res://sim/scripted_case.gd").approach(w)
	if not scripted.is_empty():
		return scripted
	if w.scripted.has("approaches"):
		return null  # a scripted case with approaches has only those (the tutorial's forced beats)
	if not w.decision_roll(null, "approach_this_phase", Tuning.Social.APPROACH_PHASE_CHANCE):
		return null
	var best = null
	var best_s = 0.0
	var agenda = ""
	for n in w.living():
		if not n.available() or n.working or n.silenced:
			continue
		var s = 0.0
		var a = ""
		var gos = indiscretion(n)   # Discretion turned over (Michael, Dec 18)
		if n.is_evil():
			# Same conditions as a good NPC with news: unshared (fake) readings and some trust.
			var sg: String = Evil.EvilFrames.push_target(w, false, n.id)
			var fresh = 0
			Evil.recheck_lies(w, n)
			for i in range(n.told_readings, Mind.volunteer_until(n)):
				if not n.info_log[i]["shared"] and not Gifts.withdrawn(n.info_log[i]) and not n.told_to.has("player|approached:%d" % i) and not n.dialogue_memory.get("told_player_readings", {}).has(str(i)):
					fresh += 1
			if fresh > 0 and n.trust >= Tuning.Social.APPROACH_NEWS_MIN_TRUST and sg != "" and w.by_id[sg].alive:
				s = (1.0 - trait_of(n, "privacy")) + n.trust - Tuning.Social.APPROACH_NEWS_OFFSET
				a = "frame"
		else:
			var unshared = n.info_log.size() - n.told_readings
			var hidden_new = 0
			for i in range(n.told_readings, n.info_log.size()):
				if not n.info_log[i]["shared"] and not Gifts.withdrawn(n.info_log[i]) and not n.told_to.has("player|approached:%d" % i) and not n.dialogue_memory.get("told_player_readings", {}).has(str(i)):
					hidden_new += 1
			if hidden_new > 0 and n.trust >= Tuning.Social.APPROACH_NEWS_MIN_TRUST and unshared > 0:
				s = (1.0 - trait_of(n, "privacy")) + n.trust - Tuning.Social.APPROACH_NEWS_OFFSET
				a = "news"
		if gos >= Tuning.Social.APPROACH_GOSSIP_INDISCRETION_MIN and has_gossip(w, n, heard):
			var gs = gos - Tuning.Social.APPROACH_GOSSIP_INDISCRETION_OFFSET
			if gs > s:
				s = gs
				a = "gossip"
		if wants_protection(w, n):
			var ps = n.trust + Tuning.Social.APPROACH_PROTECT_COMPOSURE_SCALE * (1.0 - trait_of(n, "composure")) - Tuning.Social.APPROACH_PROTECT_OFFSET
			if ps > s:
				s = ps
				a = "protect"
		var noise_draw = w.rng.randf()
		var noise: float = noise_draw * Tuning.Social.APPROACH_NOISE
		s += noise
		if n.id == skip_id:
			s = 0.0
			a = "just talked"
		w.observe_decision(n, "approach_score", s >= Tuning.Social.APPROACH_SCORE_THRESHOLD, {"inputs": {"discretion": trait_of(n, "discretion"), "privacy": trait_of(n, "privacy"), "trust": n.trust, "composure": trait_of(n, "composure")}, "score": s, "threshold": Tuning.Social.APPROACH_SCORE_THRESHOLD, "comparison": ">=", "draw": noise_draw, "noise": noise, "noise_min": 0.0, "noise_max": Tuning.Social.APPROACH_NOISE, "agenda": a, "note": "Threshold chance excludes competing NPCs; highest score chooses the approach"})
		if s > best_s:
			best_s = s
			best = n
			agenda = a
	if best == null or best_s < Tuning.Social.APPROACH_SCORE_THRESHOLD:
		w.observe_decision(best, "approach_selection", false, {"gate": "no eligible NPC cleared the approach threshold", "score": best_s, "threshold": Tuning.Social.APPROACH_SCORE_THRESHOLD, "comparison": ">="})
		return null
	w.observe_decision(best, "approach_selection", agenda, {"score": best_s, "threshold": Tuning.Social.APPROACH_SCORE_THRESHOLD, "comparison": ">=", "gate": "highest eligible score selected; no extra draw"})
	w.dlog.think(best.id, "approach", "Seeks out the Demonologist (agenda: %s, score %.2f)." % [agenda, best_s], {"agenda": agenda})
	return {"npc": best, "agenda": agenda}

## Afraid, trusting the player enough, and the player doesn't yet know their gift: they may
## come asking for a ward or a vigil (see Mind.protection_kind for who asks for which).
static func wants_protection(w, n) -> bool:
	if n.claim_public or n.max_tier >= 3 or n.protect_lock or n.request_day == w.day or n.trust < Tuning.Social.PROTECTION_MIN_TRUST:
		return false
	if Mind.protection_kind(w, n) == "":
		return false
	return Mind._afraid(w, n)

## A free line as they approach, naming what they want to talk about.
static func approach_teaser(w, n, agenda: String) -> Dictionary:
	match agenda:
		"news", "frame":
			return Mind.say_voiced(n, "approach_teaser_gift", "It's about my gift. I've learned something you should hear.")
		"gossip":
			return Mind.say_voiced(n, "approach_teaser_gossip", "I've heard something about one of our neighbours.")
		"protect":
			return Mind.protection_line(n, Mind.protection_kind(w, n), w)
	return Mind.say_voiced(n, "approach_word", "Demonologist, a word?")

## What they open with once the player accepts. Returns {lines, facts}.
static func approach_open(w, n, agenda: String, heard: Callable = Callable()) -> Dictionary:
	var lines: Array = []
	var facts: Array = []
	match agenda:
		"news", "frame":
			# Never twice for the same reading (Michael, Nov 19): every reading this approach was
			# about is marked, so a reading held back from the answer (the disclosure gate kept it,
			# and told_readings didn't move) can't bring them back with the same news.
			# One it's keeping quiet, and any past it, isn't what it came about.
			Evil.recheck_lies(w, n)
			for i in range(n.told_readings, Mind.volunteer_until(n)):
				n.told_to["player|approached:%d" % i] = true
			var r: Dictionary = Mind.answer_gift(w, n, 4, true, true)
			n.pressed_today -= 1
			lines.append(Mind.say_voiced(n, "approach_open_gift", "I've been meaning to find you."))
			lines += r["lines"]
			facts += r["facts"]
			var sg = w.by_id.get(Evil.EvilFrames.push_target(w, false, n.id)) if agenda == "frame" else null
			if sg != null:
				var why = Evil.cite(w, n, Evil.bluff_reason(w, n, sg))
				w.dlog.think(n.id, "lie", "Sought you out to push %s, evil's scapegoat." % sg.name)
				var reason_s: String = ((why[0].to_upper() + why.substr(1)).trim_suffix(".") + ".") if why != "" else "Something's off about them."
				var canonical_warn: String = "And keep an eye on %s. %s" % [sg.name, reason_s]
				lines.append(Mind.say_voiced(n, "approach_frame_warn", canonical_warn, {"subject": sg.name, "reason": reason_s}))
				facts.append({"kind": "opinion", "subject": [sg.id], "source": n.id, "text": "%s warned you about %s." % [n.name, sg.name]})
		"gossip":
			var g = gossip_item(w, n, heard)
			if g.get("none", false):
				return {"lines": [], "facts": [], "no_gossip": true}   # gone stale since they offered: the game finds something small (game/small_talk.gd)
			lines.append(Mind.say_voiced(n, "approach_open_gossip", "You'll want to hear this."))
			lines += g["lines"]
			facts += g["facts"]
	return {"lines": lines, "facts": facts}

## Gossip the player hasn't heard from them, and that the whole town didn't already hear:
## a known secret, or a relayed reading or sighting. Returns [kind, owner/index] or [].
static func _gossip_items(w, n) -> Array:
	var out: Array = []
	for owner in n.known_secrets:
		if owner != n.id and w.by_id[owner].alive and not n.told_to.has("player|secret:" + owner):
			out.append(["secret", owner])
	for i in range(n.hearsay.size() - 1, -1, -1):
		var h: Dictionary = n.hearsay[i]
		if n.told_to.has("player|hs:%d" % i) or h.get("public", false) or Gifts.withdrawn(h.get("entry", {})) or not Gifts.may_pass_on(w, h.get("entry")) or h.get("about", "") == n.id:
			continue
		# Under the spell, nothing against the beloved, to the Demonologist either (Codex on #654).
		if n.secret_mod == "unrequited" and h["kind"] in ["reading", "sighting"]:
			var as_relay: Dictionary = h.duplicate()
			as_relay["relay"] = true
			if Burdens.gossip_against_beloved(w, n, as_relay):
				continue
		if h["kind"] == "reading" and w.by_id.has(h["from"]) and not h["entry"].get("shared", false):
			var src = w.by_id[h["from"]]
			if Mind.reading_disclosed(src, h["entry"]):
				continue
			out.append(["hearsay", i])
		elif h["kind"] in ["role_claim", "role_hint"] and w.by_id.has(h["from"]) and w.by_id[h["from"]].alive and not w.by_id[h["from"]].claim_public:
			if n.told_to.has("player|%s:%s" % [h["kind"], h["from"]]):
				continue
			out.append(["hearsay", i])
		elif h["kind"] == "sighting" and w.by_id.has(h["about"]):
			var src = w.by_id.get(h["from"])
			var town_key = "town|sighting:%s:%s:%d:%d:%s" % [h.get("from", ""), h["about"], h.get("day", -1), C.NIGHT, h.get("block", "")]
			var player_key = "player|saw:%s:%d" % [h["about"], h.get("day", -1)]
			if (src != null and (src.told_to.has(town_key) or src.told_to.has(player_key))) or n.told_to.has(player_key):
				continue
			out.append(["hearsay", i])
	return out

## What n could tell that the player hasn't heard from anyone (`heard`, as in approach_candidate).
static func _news(w, n, heard: Callable) -> Array:
	return _gossip_items(w, n).filter(func(it): return not (heard.is_valid() and heard.call(n, it)))

## Whether n has gossip it can really tell. A hinted gift whose source it hides isn't: tell_hearsay gives nothing
## for one, and the player would spend the phase on "I thought I had something" (playtest 84166, finding 1).
static func has_gossip(w, n, heard: Callable = Callable()) -> bool:
	return _news(w, n, heard).any(func(it): return it[0] == "secret" or _can_tell(w, n, int(it[1])))

static func _can_tell(w, n, i: int) -> bool:
	var h: Dictionary = n.hearsay[i]
	return not (h["kind"] == "role_hint" and w.by_id.has(h["from"]) and hides_source(w, n, h))

## A busybody's best bit of news for the player: a secret, a relayed reading or sighting,
## never one they've already told you or one the whole town heard at a meeting.
## A secret takes a roll, which leaves the way open to other news. With no other, having come to the player with
## it, n tells it (playtest 84166, finding 1).
static func gossip_item(w, n, heard: Callable = Callable()) -> Dictionary:
	var items: Array = _news(w, n, heard)
	var other_news: bool = items.any(func(it): return it[0] == "hearsay" and _can_tell(w, n, int(it[1])))
	var last_secret: String = ""
	for it in items:
		if it[0] == "secret":
			last_secret = it[1]
	for it in items:
		if it[0] != "secret":
			continue
		var owner: String = it[1]
		var o = w.by_id[owner]
		if w.decision_roll(n, "approach_gossip_direct", Tuning.Social.APPROACH_SECRET_DIRECT_BASE + Tuning.Social.APPROACH_SECRET_DIRECT_INDISCRETION_SCALE * indiscretion(n), {"discretion": trait_of(n, "discretion")}) or (not other_news and owner == last_secret):
			n.told_to["player|secret:" + owner] = true
			w.dlog.think(n.id, "gossip", "Tells the player %s's secret (heard via %s)." % [owner, n.known_secrets[owner]])
			o.secret_spread_by_npc = true
			var said: String = Burdens.phrase(o)
			var gossip_line: Dictionary
			if o.secret.is_empty():
				# A burden, not an errand (burdens prototype): nothing to do with being out at night.
				gossip_line = Mind.say_voiced(n, "gossip_burden", "Between you and me, %s %s." % [o.name, said], {"subject": o.name, "secret": said})
			else:
				gossip_line = Mind.say_voiced(n, "gossip_secret", "Between you and me, %s %s. That's why they're about at night." % [o.name, said], {"subject": o.name, "secret": said})
			if o.secret.is_empty():
				return {"lines": [gossip_line], "facts": [Burdens.relay_fact(w, n, o, said)]}
			return {"lines": [gossip_line],
				"facts": [Burdens.with_errand(w, o, {"kind": "secret", "subject": [owner], "owner": owner, "source": n.id, "via": n.known_secrets[owner],
					"secret_kind": o.secret.get("kind", o.secret_mod), "burden": o.secret.is_empty(), "text": "%s told you %s's secret: %s %s." % [n.name, o.name, o.name, said]})]}
	for it in items:
		if it[0] != "hearsay":
			continue
		var told: Dictionary = tell_hearsay(w, n, int(it[1]))
		if not told.is_empty():
			return told
	return {"lines": [], "facts": [], "none": true}


## Tells the player hearsay item i of n's ({lines, facts}), marking it told; {} when it isn't one to
## tell (a hinted gift with its source hidden). Shared by gossip_item and the answer disclosures
## (sim/answer_disclosure.gd).
static func tell_hearsay(w, n, i: int) -> Dictionary:
	var h: Dictionary = n.hearsay[i]
	var src = w.by_id.get(h["from"])
	n.told_to["player|hs:%d" % i] = true
	if h["kind"] == "reading" and src != null and hides_source(w, n, h):
		var ea: Dictionary = h["entry"]
		var role_a: String = C.role_name(ea["role"])
		var rd_a: String = reading_clause(w, ea)
		return {"lines": [Mind.say_voiced(n, "gossip_reading_anon", "Word reached me of a %s's reading: %s." % [role_a, rd_a], {"role": role_a, "reading": rd_a})],
			"facts": [anon_reading_fact(w, n, src, ea)]}
	if h["kind"] == "reading" and src != null:
		var e: Dictionary = h["entry"]
		var f = Mind.info_fact(w, src, e)
		f["via"] = n.id
		f["text"] = "Via %s: " % n.name + f["text"]
		var out_facts_r: Array = [f] + PsychologistRole.companion_facts(w, src, e, n.id)
		var role_s: String = C.role_name(e["role"])
		var report_s: String = reading_clause(w, e)
		var reading_fallback: String = "%s told me their gift is %s, and that %s." % [src.name, role_s, report_s]
		return {"lines": [Mind.say_voiced(n, "gossip_reading", reading_fallback, {"source": src.name, "role": role_s, "report": report_s})], "facts": out_facts_r}
	if h["kind"] in ["role_claim", "role_hint"] and src != null and hides_source(w, n, h):
		# A private claim or hint is about its source: hidden, it names no one (Beadle's default,
		# Nov 28): "Someone's told me they're the Seer. It isn't mine to say who."
		if h["kind"] == "role_hint":
			return {}
		n.told_to["player|role_claim:" + src.id] = true
		var arn: String = C.role_name(h["role"])
		return {"lines": [Mind.say_voiced(n, "role_query_claim_anon", "Someone's told me they're the %s. It isn't mine to say who." % arn, {"role": arn})],
			"facts": [{"kind": "claim", "role": h["role"], "subject": [], "source": "rumour", "anonymous": true, "via": n.id,
				"text": "Via %s: someone privately claims to be the %s." % [n.name, arn]}]}
	if h["kind"] == "role_claim" and src != null:
		n.told_to["player|role_claim:" + src.id] = true
		var crn: String = C.role_name(h["role"])
		var claim_fb: String = "Between us, %s told me they're the %s." % [src.name, crn]
		return {"lines": [Mind.say_voiced(n, "role_query_private_direct", claim_fb, {"who": src.name, "role": crn})],
			"facts": [{"kind": "claim", "subject": [src.id], "role": h["role"], "source": src.id, "via": n.id, "private": true,
				"text": "Via %s: %s privately claims to be the %s." % [n.name, src.name, crn]}]}
	if h["kind"] == "role_hint" and src != null:
		n.told_to["player|role_hint:" + src.id] = true
		var hp: String = h["package"]
		var hint_fb: String = "Between us, %s hinted their gift is %s." % [src.name, C.HINT_PACKAGES[hp]["name"]]
		return {"lines": [Mind.say(n, hint_fb)],
			"facts": [{"kind": "hint", "subject": [src.id], "source": src.id, "via": n.id, "private": true, "package": hp,
				"roles": C.HINT_PACKAGES[hp]["roles"].duplicate(),
				"text": "Via %s: %s hinted at %s (%s)." % [n.name, src.name, C.HINT_PACKAGES[hp]["name"],
					C.package_roles_text(hp, w.case_script)]}]}
	if h["kind"] == "sighting" and hides_source(w, n, h):
		var who_a = w.by_id[h["about"]]
		var blk_a: String = C.block_name(h["block"])
		var when_a: String = C.spoken_when(int(h["day"]), w.day)
		return {"lines": [Mind.say_voiced(n, "gossip_sighting_anon", "I heard %s was out on %s %s." % [who_a.name, blk_a, when_a], {"who": who_a.name, "block": blk_a, "when": when_a})],
			"facts": [{"kind": "sighting", "subject": [who_a.id], "block": h["block"], "day": h["day"], "phase": C.NIGHT, "source": "", "anonymous": true, "via": n.id,
				"text": "Via %s: someone saw %s on %s on night %d." % [n.name, who_a.name, blk_a, h["day"]]}]}
	if h["kind"] == "sighting":
		var mh_s: Dictionary = h  # (the item as heard; the Muddler hook is gone)
		var who = w.by_id[mh_s["about"]]
		var by = w.by_id[mh_s["from"]].name if w.by_id.has(mh_s["from"]) else "someone"
		var block_s: String = C.block_name(mh_s["block"])
		var night_s: String = C.spoken_when(int(mh_s["day"]), w.day)  # spoken: "last night", "on the second night"
		var sighting_fallback: String = "%s says %s was out on %s %s." % [by, who.name, block_s, night_s]
		var s_fact_out: Dictionary = {"kind": "sighting", "subject": [who.id], "block": mh_s["block"], "day": mh_s["day"], "phase": C.NIGHT, "source": mh_s["from"], "via": n.id,
			"text": "Via %s: %s saw %s on %s on night %d." % [n.name, by, who.name, block_s, mh_s["day"]]}
		return {"lines": [Mind.say_voiced(n, "gossip_sighting", sighting_fallback, {"source": by, "subject": who.name, "block": block_s, "night": night_s})],
			"facts": [s_fact_out]}
	return {}

# ---------------------------------------------------------------- asking about a role

static func answer_about_role(w, n, role: String) -> Dictionary:
	Mind.on_question(w, n)
	var lines: Array = []
	var facts: Array = []
	var rn = C.role_name(role)
	var mine: String = w.evil_plan["bluffs"][n.id] if n.is_evil() else n.role
	var lie: String = load("res://sim/safety_lie.gd").standing(n)
	if mine == role and load("res://sim/safety_lie.gd").player_knows(n):
		lines.append(Mind.say_voiced(n, "role_query_self", "That would be me."))
		return {"lines": lines, "facts": facts}
	# A general question about the town, but it touches their own gift: a small chance they
	# own up (likelier the more they trust you). Otherwise they answer like anyone else.
	if mine == role:
		var p = Tuning.Social.ROLE_OWN_UP_BASE + Tuning.Social.ROLE_OWN_UP_TRUST_SCALE * n.trust
		var out = w.decision_roll(n, "own_up_to_gift", p, {"trust": n.trust})
		w.dlog.think(n.id, "about_role", "Asked who holds their own gift (%s): owns up? -> %s (p=%.2f)." % [role, "yes" if out else "no", p])
		# Caught out at night, it doesn't own up to a gift that stays home: that would be a refusal nobody else gives here, or
		# another gift's name. It answers as someone who won't say, or as someone else once it has taken another (Bailiff on #1540).
		if out and n.is_evil() and not load("res://sim/caught_out.gd").asked_gift(w, n).is_empty():
			out = false
			mine = w.evil_plan["bluffs"][n.id]
		if out and (lie == "" or Mind._target_tier(w, n) >= 3):   # lying to the town, it owns up only to someone it would trust with the truth
			n.pressed_today -= 1  # answer_gift counts the question again
			return Mind.answer_gift(w, n, maxi(2, Mind._target_tier(w, n)))
	var public: Array = w.standing_claims().filter(func(c): return c["role"] == role and w.by_id[c["who"]].alive).map(func(c): return w.by_id[c["who"]].name)
	var text = ""
	var voiced_chunks: Array = []
	if not public.is_empty():
		var pub_names: String = " and ".join(PackedStringArray(public))
		var pub_fb: String = "Everyone heard %s claim the %s." % [pub_names, rn]
		text = pub_fb
		voiced_chunks.append(Dialogue.voice_line(n.id, "role_query_public", pub_fb, {"names": pub_names, "role": rn}))
	var th: Dictionary = tiered_heard(w, n, role)
	var willing: bool = int(th["tier"]) >= 1
	var told: bool = th["told"]
	voiced_chunks.append_array(th["voiced"])
	facts.append_array(th["facts"])
	if not th["parts"].is_empty():
		text += (" " if text != "" else "") + " ".join(PackedStringArray(th["parts"]))
	if text == "":
		if mine == role:
			lines.append(Mind.say_voiced(n, "role_query_refuse", "That's not for me to say."))
		else:
			lines.append(Mind.say_voiced(n, "role_query_unknown", "I couldn't tell you who the %s is." % rn, {"role": rn}))
	else:
		var line_dict: Dictionary = Mind.say(n, " ".join(PackedStringArray(voiced_chunks)))
		line_dict["statement"] = text
		lines.append(line_dict)
	return {"lines": lines, "facts": facts}

## "Are you the <gift>?": a direct guess at the listener's own gift. Right, they own up a
## little more readily than usual (only for the first guess you put to them, so going down
## the list doesn't pay). Wrong, or unwilling, they give the same non-answer either way, so
## a guess never eliminates anyone, and each wrong guess costs a little more trust.
static func answer_is_role(w, n, role: String) -> Dictionary:
	# Route before on_question: gift answers own both fatigue and disclosure.
	if (n.claim_public or n.max_tier >= 3) and (n.claimed_role == role or (load("res://sim/safety_lie.gd").standing(n) != "" and n.role == role and load("res://sim/safety_lie.gd").player_knows(n))):
		return Mind.answer_gift(w, n)
	Mind.on_question(w, n)
	var mine: String = w.evil_plan["bluffs"][n.id] if n.is_evil() else n.role
	var said: bool = n.claim_public or n.max_tier >= 3
	if said:
		var claimed: String = n.claimed_role
		if C.ROLES.has(claimed):
			var c_name: String = C.role_name(claimed)
			return {"lines": [Mind.say_voiced(n, "role_already_claimed", "No. I told you: I'm the %s." % c_name, {"role": c_name})], "facts": []}
		return {"lines": [Mind.say_voiced(n, "role_already_claimed_none", "No.")], "facts": []}
	var right: bool = mine == role
	if right:
		var first = n.role_guesses == 0
		var tier: int = Mind._target_tier(w, n) + (1 if first and w.decision_roll(n, "correct_role_guess_bonus", Tuning.Social.CORRECT_ROLE_GUESS_BONUS_PROB) else 0)
		w.dlog.think(n.id, "about_role", "Asked if they are the %s (right): disclosure tier %d%s." % [role, tier,
			"" if first else " (no bonus: you guessed wrong before)"])
		# Willing, it owns up. Short of that, the same deflection as a wrong guess, not a hint
		# that tells a right guess from a wrong one (playtest 52102, Michael, Nov 27).
		# Nor does someone caught out at night whose gift stays home: refusing in other words would tell the player the guess was right,
		# as nobody good who'd been guessed right would (Bailiff on #1540).
		if tier >= 3 and (not n.is_evil() or load("res://sim/caught_out.gd").asked_gift(w, n).is_empty()):
			n.pressed_today -= 1  # answer_gift counts the question again
			return Mind.answer_gift(w, n, mini(tier, 4))
	else:
		n.role_guesses += 1
		var cost = Tuning.Trust.WRONG_ROLE_GUESS_STEP * n.role_guesses
		Mind.set_trust(w, n, n.trust - cost, "the Demonologist guessed my gift wrong (%s; %d wrong so far)" % [role, n.role_guesses])
		w.dlog.think(n.id, "about_role", "Asked if they are the %s (wrong): gives the usual non-answer." % role)
		# A wrong guess gets the same plain deflection as a right one, even when word of that gift
		# reached them: "I'm not the <gift> myself" and what they heard (Nov 28) set a wrong guess
		# apart from a right one, which a closed NPC deflects. What they heard of a gift comes out
		# only through "have you heard of a <gift>?" (Michael, Dec 12, option 2).
	var line = "Why do you keep asking me that?" if n.role_guesses >= 3 else "What my gift is, I'll keep to myself."
	var guess_key = "guess_3" if n.role_guesses >= 3 else "guess_1"
	if n.role_guesses == 2:
		line = "You're grasping at straws, and I'm running out of patience."
		guess_key = "guess_2"
	# How many questions they've had today picks between a voice's two wordings. It goes up on a right guess and a wrong one alike, so the
	# choice tells nothing, as the count of wrong guesses would (Desmond's third guess: Michael, Dec 28).
	var lines: Array = [Mind.say_voiced(n, guess_key, line, {"asked": n.pressed_today})]
	# A rattled NPC may show the press's nervous tell: likelier on a right guess, never proof
	# (Michael, Nov 27).
	var comp: float = trait_of(n, "composure")
	var p_nerves: float = (Tuning.Dialogue.PRESS_NERVES_HIDING if right else Tuning.Dialogue.PRESS_NERVES_HONEST) * (1.0 - comp) * Tuning.Dialogue.GUESS_NERVES_STRENGTH
	# Its own seeded draw, so a guess never moves the world's stream (a wrong guess introduces
	# no random choice, test_conversation_gifts).
	var nr := RandomNumberGenerator.new()
	nr.seed = hash([w.seed_value, w.day, n.id, "guess_nerves", role, n.role_guesses, n.pressed_today])
	var draw: float = nr.randf()
	w.dlog.decision(n.id, "guess_nerves", "nervous", draw < p_nerves, {"p": p_nerves, "draw": draw, "composure": comp, "right": right})
	if draw < p_nerves:
		lines.append("%s %s" % [n.name, ["looks away a moment too quickly.", "shifts uneasily.", "goes a little pale.", "fumbles for an answer."][nr.randi_range(0, 3)]])
		w.dlog.think(n.id, "nerves", "Asked if they are the %s: a nervous tell shows (p=%.2f)." % [role, p_nerves], {"right": right, "p": p_nerves})
	return {"lines": lines, "facts": [], "refusal_line": 0}


## What `n` heard of `role` from others (Michael, Nov 28), for answering "have you heard of
## a <gift>?": {living: [{who (or null for an unnamed account), src, readings}], dead: [{who,
## readings}], keys}. Not what the town already heard. An evil NPC passes things on only now and
## then (Tuning.Social.EVIL_RELAY_SURFACE, its own seeded draw), and never a reading pointing at
## the Demon.
static func heard_about_role(w, n, role: String) -> Dictionary:
	var out := {"living": [], "dead": [], "keys": []}
	if n.is_evil():
		var er := RandomNumberGenerator.new()
		er.seed = hash([w.seed_value, w.day, n.id, "evil_relay_surface", role])
		var ed: float = er.randf()
		w.dlog.decision(n.id, "evil_relay_surface", "tell", ed < Tuning.Social.EVIL_RELAY_SURFACE, {"p": Tuning.Social.EVIL_RELAY_SURFACE, "draw": ed, "role": role})
		if ed >= Tuning.Social.EVIL_RELAY_SURFACE:
			return out
	var by_src := {}
	var order: Array = []
	var bucket := func(src, named: bool) -> Dictionary:
		var k: String = (src.id if named else "anon:" + src.id)
		if not by_src.has(k):
			by_src[k] = {"who": src if named else null, "src": src, "readings": [], "rkeys": [], "ckey": "", "dead": not src.alive}
			order.append(k)
		return by_src[k]
	# Readings heard, first or second hand. What an evil NPC is told goes to its (pooled) intel,
	# and it passes on only what it could have heard (Evil.plausibly_heard). Its own hearsay is
	# what it heard itself before it turned evil (a Revenant's convert, Codex on #632): kept too.
	var heard_list: Array = n.hearsay
	var evil_claims: Array = []
	if n.is_evil():
		heard_list = n.hearsay.duplicate()
		var held: Dictionary = {}
		for h0 in heard_list:
			if h0.get("entry") is Dictionary:
				held[Mind.info_eid(str(h0.get("from", "")), h0["entry"])] = true
		for ik in n.intel:
			var it: Dictionary = n.intel[ik]
			if not Evil.plausibly_heard(n, it):
				continue
			if str(it.get("kind", "")) == "heard_reading":
				if held.has(Mind.info_eid(str(it["about"]), it["entry"])):
					continue
				heard_list.append({"kind": "reading", "entry": it["entry"], "from": str(it["about"]), "anon": it.get("anon", false)})
			elif str(it.get("kind", "")) == "heard_claim":
				evil_claims.append([str(it["about"]), str(it.get("role", ""))])
	for h in heard_list:
		if str(h.get("kind", "")) != "reading" or not (h.get("entry") is Dictionary) or h.get("public", false) or Gifts.withdrawn(h["entry"]) or not Gifts.may_pass_on(w, h["entry"]):
			continue
		var e: Dictionary = h["entry"]
		var src = w.by_id.get(str(h.get("from", "")))
		if str(e.get("role", "")) != role or src == null or src == n or src.claim_public or e.get("shared", false):
			continue
		if n.is_evil() and str(w.demon_id) in Gifts.implicated(e):
			continue
		if Burdens.relay_against_beloved(w, n, e):
			continue
		var key: String = "player|heard_reading:%s" % Mind.info_eid(src.id, e)
		# Skipped only once told in full (who and what): a fainter answer leaves the rest to tell.
		if told_level(n, key) >= 3 or out["keys"].has(key):
			continue
		out["keys"].append(key)
		# The strongest attribution it holds (Codex on #613): heard unnamed first, then from the
		# reader by name (the ledger folded the two), it's the reader's reading, named.
		var knows_reader: bool = not h.get("anon", false) or n.ledger.has(Mind.info_eid(src.id, e))
		var b: Dictionary = bucket.call(src, knows_reader)
		b["readings"].append(e)
		b["rkeys"].append(key)
	# Claims told to them (directly, or passed on by name before Nov 28).
	for sid in n.known_claims:
		var kc: Dictionary = n.known_claims[sid]
		var who = w.by_id.get(sid)
		if who == null or who == n or str(kc.get("role", "")) != role or who.claim_public:
			continue
		var ck: String = "player|heard_claim:%s:%s" % [sid, role]
		if told_level(n, ck) >= 2:
			continue
		out["keys"].append(ck)
		bucket.call(who, true)["ckey"] = ck
	for pair in evil_claims:
		var ew = w.by_id.get(pair[0])
		if ew == null or ew == n or pair[1] != role or ew.claim_public:
			continue
		var eck: String = "player|heard_claim:%s:%s" % [pair[0], role]
		if told_level(n, eck) >= 2 or out["keys"].has(eck):
			continue
		out["keys"].append(eck)
		bucket.call(ew, true)["ckey"] = eck
	for k in order:
		var item: Dictionary = by_src[k]
		if item["dead"] and item["who"] != null:
			out["dead"].append(item)
		else:
			out["living"].append(item)
	return out

## How much of what `n` heard it has told the Demonologist under `key`: 1 unnamed, 2 who, 3 who
## and what (Codex on #613: a fainter answer doesn't use up the rest). An older `true` is in full.
static func told_level(n, key: String) -> int:
	var v = n.told_to.get(key, 0)
	if v is bool:
		return 9 if v else 0
	return int(v)

static func _mark_told(n, key: String, level: int) -> void:
	if key != "" and level > told_level(n, key):
		n.told_to[key] = level

## What `n` passes on, asked about `role`, of what others told it, by tiers (Michael, Nov 28;
## see answer_about_role). Returns {parts, voiced, facts, told, heard_any, tier}; marks what it
## told. Used for "have you heard of a <gift>?" only; a wrong "are you the <gift>?" gets the
## plain deflection (Michael, Dec 12).
static func tiered_heard(w, n, role: String) -> Dictionary:
	var rn: String = C.role_name(role)
	var voiced_chunks: Array = []
	var facts: Array = []
	# What they heard of this gift from others, told by tiers of openness to the Demonologist
	# (Michael, Nov 28): indiscretion (the reverse of Discretion) and trust in you (and pressure) against RELAY_TIER_*. Tier 1 the
	# reading, its reader unnamed (a private claim: "someone's told me"); tier 2 who, without the
	# reading; tier 3 both. Below tier 1, having heard something, a plain "I've heard of them".
	# The dead are told in full whatever the tier.
	var score: float = indiscretion(n) * Tuning.Social.ROLE_WILLING_INDISCRETION_SCALE + n.trust * Tuning.Social.ROLE_WILLING_TRUST_SCALE + n.pressure * Tuning.Social.ROLE_WILLING_PRESSURE_SCALE
	var tier: int = 0
	if score > Tuning.Social.RELAY_TIER_BOTH:
		tier = 3
	elif score > Tuning.Social.RELAY_TIER_SOURCE:
		tier = 2
	elif score > Tuning.Social.ROLE_WILLING_THRESHOLD:
		tier = 1
	var willing: bool = tier >= 1
	var heard: Dictionary = heard_about_role(w, n, role)
	var told: bool = false
	var heard_any: bool = not heard["living"].is_empty() or not heard["dead"].is_empty()
	var said_parts: Array = []
	var add := func(fb: String, key: String, slots: Dictionary) -> void:
		said_parts.append(fb)
		voiced_chunks.append(Dialogue.voice_line(n.id, key, fb, slots))
	# The living, by tier. One entry per reader: their claim (if told to this NPC) and the
	# readings heard of theirs; an unnamed account has no reader to name.
	for item in heard["living"]:
		if tier == 0:
			break
		var who = item["who"]
		var named_ok: bool = who != null and tier >= 2
		if named_ok:
			told = true
			_mark_told(n, item["ckey"], 2)
			# Tier 2 with a reading heard: who, not what it showed. A bare claim, or tier 3: who.
			var source_only: bool = tier == 2 and not item["readings"].is_empty()
			if source_only:
				add.call("Between us, %s is the %s. What it showed them, I couldn't say." % [who.name, rn], "role_query_source_only", {"who": who.name, "role": rn})
			else:
				add.call("Between us, %s told me they're the %s." % [who.name, rn], "role_query_private_direct", {"who": who.name, "role": rn})
			facts.append({"kind": "claim", "subject": [who.id], "role": role, "source": who.id, "via": n.id, "private": true,
				"text": "Via %s: %s privately claims to be the %s." % [n.name, who.name, rn]})
			if tier >= 3:
				for rk in item["rkeys"]:
					_mark_told(n, rk, 3)
				for e in item["readings"]:
					var said_rd: String = reading_clause(w, e)
					add.call("They said %s." % said_rd, "role_query_reading", {"reading": said_rd})
					var f = Mind.info_fact(w, who, e)
					f["via"] = n.id
					f["text"] = "Via %s: " % n.name + f["text"]
					facts.append(f)
					facts.append_array(PsychologistRole.companion_facts(w, who, e, n.id))
			continue
		# Tier 1 (or an unnamed account): the readings, their reader unnamed; a bare claim, "someone".
		told = true
		_mark_told(n, item["ckey"], 1)
		for rk in item["rkeys"]:
			_mark_told(n, rk, 1)
		if item["readings"].is_empty():
			add.call("Someone's told me they're the %s. It isn't mine to say who." % rn, "role_query_claim_anon", {"role": rn})
			facts.append({"kind": "claim", "role": role, "subject": [], "source": "rumour", "anonymous": true, "via": n.id,
				"text": "Via %s: someone privately claims to be the %s." % [n.name, rn]})
		for e in item["readings"]:
			var clause: String = reading_clause(w, e)
			add.call("I've not met the %s myself, but word of its reading reached me: %s." % [rn, clause], "role_query_reading_anon", {"role": rn, "reading": clause})
			facts.append(anon_reading_fact(w, n, item["src"], e))
	# The dead: named, in full, whatever the tier.
	for item in heard["dead"]:
		var dw = item["who"]
		told = true
		_mark_told(n, item["ckey"], 2)
		for rk in item["rkeys"]:
			_mark_told(n, rk, 3)
		add.call("Between us, %s told me they're the %s." % [dw.name, rn], "role_query_private_direct", {"who": dw.name, "role": rn})
		facts.append({"kind": "claim", "subject": [dw.id], "role": role, "source": dw.id, "via": n.id, "private": true,
			"text": "Via %s: the late %s claimed to be the %s." % [n.name, dw.name, rn]})
		for e in item["readings"]:
			var said_d: String = reading_clause(w, e)
			add.call("They said %s." % said_d, "role_query_reading", {"reading": said_d})
			var fd = Mind.info_fact(w, dw, e)
			fd["via"] = n.id
			fd["text"] = "Via %s: " % n.name + fd["text"]
			facts.append(fd)
	if heard_any and not told:
		add.call("I've heard of them, but it's not my place to say.", "role_query_heard_tier0", {"role": rn})
		told = true  # said, but nothing given away: marks nothing
	w.dlog.think(n.id, "about_role", "Asked about the %s (tier %d, openness %.2f): %s." % [role, tier, score, "tells what they heard" if told else "knows nothing private"], {"tier": tier})
	return {"parts": said_parts, "voiced": voiced_chunks, "facts": facts, "told": told, "heard_any": heard_any, "tier": tier}

