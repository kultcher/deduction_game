## Warden role definition and simulation hooks.
##
## Shape: NIGHT_EVENT (protective night walker; guards one door each night, logs
## guarded targets in `n.warden_log`, and reports guarded doors when asked about its gift
## or night whereabouts).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "warden"
	display_name = "Warden"
	align = "good"
	kind = "protect"
	tags = ["protection", "night_walker", "kill_protection"]
	night_walk = true
	desc = "Each night (not Night 0), chooses one person and walks to their block. That person is safe from the Demon that night."
	shape = "NIGHT_EVENT"
	can_cause_quiet_night = true
	quiet_night_effect = Tuning.Roles.WARDEN.quiet_night_effect
	quiet_night_claim_weight = Tuning.Roles.WARDEN.quiet_night_claim_weight
	min_gift_day = 1
	hard_to_kill = true
	request_agree_line = "Very well. I'll stand at %s's door tonight."
	request_agree_voice_key = "gift_req_agree_warden"
	request_agree_slot = "target"


## Pick whom the Warden guards tonight: trusted people, and those whose reading gift, claimed before the town or
## confided to it, still has something to learn (Michael, Dec 31), so a Seer before a Clerk whose reading is spent.
func pick_targets(w, n, mind):
	var asked: Array = mind.requested_targets(w, n, "warden")
	if not asked.is_empty() and w.by_id[asked[0]].alive:
		w.dlog.think(n.id, "warden_pick", "Guards whom the Demonologist asked.", {"pick": asked[0]})
		return asked[0]
	var best = ""
	var best_s = -99.0
	var scores = {}
	var observed = {}
	for m in w.living():
		if m == n:
			continue
		var noise_draw: float = w.rng.randf()
		var noise: float = noise_draw * Tuning.Roles.WARDEN.pick_noise
		var s: float = noise
		var worth: float = _gift_worth(w, n, m)
		s += worth * (1.0 - mind.susp(n, m.id))
		s += (n.npc_trust.get(m.id, 0.5) - 0.5) * Tuning.Roles.WARDEN.pick_trust_scale
		s -= mind.susp(n, m.id) * Tuning.Roles.WARDEN.pick_susp_scale
		s += n.protect_pref.get(m.id, 0.0) * Tuning.Roles.WARDEN.pick_pref_scale
		if w.dlog.live_feed != null and w.dlog.live_feed.enabled:
			observed[m.id] = {
				"score": s,
				"raw_draw": noise_draw,
				"noise": noise,
				"parts": {"target_score_before_noise": s - noise},
				"inputs": {
					"target_trust": n.npc_trust.get(m.id, 0.5),
					"target_suspicion": mind.susp(n, m.id),
					"protection_preference": n.protect_pref.get(m.id, 0.0),
					"target_gift_worth": worth,
				},
			}
		scores[m.id] = snappedf(s, 0.01)
		if s > best_s:
			best_s = s
			best = m.id
	w.observe_ranked(n, "warden_target", observed, best, Tuning.Roles.WARDEN.pick_noise)
	w.dlog.think(n.id, "warden_pick", "Protects whoever scores highest (trusted info claimants, trusted people).", {"scores": scores, "pick": best})
	return best


## What the reading gift `n` knows `m` to claim is still worth to the town (MindSupport.protect_value, as the Coroner
## reckons it): 1 with readings still to come, on any day, and a share of that for a spent or one-off gift; 0 for any
## other gift, or none it knows of.
func _gift_worth(w, n, m) -> float:
	var role: String = str(m.claimed_role) if m.claim_public else str(n.known_claims.get(m.id, {}).get("role", ""))
	if not role in content().INFO_ROLES:
		return 0.0
	var parts: Dictionary = load("res://sim/mind_support.gd").protect_value(w, n, m)
	if parts.has("readings_to_come"):
		return 1.0
	return parts.values().reduce(func(a, b): return a + b, 0.0) / float(Tuning.Meeting.PROTECT_VALUE_ONGOING)


func score_gift_request(_w, n, targets: Array, _top: String, parts: Dictionary, mind) -> void:
	var t: String = targets[0]
	parts["cares_for_them"] = (n.npc_trust.get(t, 0.5) - 0.5) * Tuning.Roles.WARDEN.req_trust_scale
	parts["suspects_them"] = -mind.susp(n, t) * Tuning.Roles.WARDEN.req_susp_scale


func on_evil_agreed_request(w, n, asked: Array) -> void:
	if not asked.is_empty():
		n.warden_log[str(w.day)] = asked[0]


func has_gift_outing(n, night: int) -> bool:
	return n.warden_log.has(str(night))


func public_sighting_allowed(w, n, b: Dictionary) -> bool:
	var guarded: String = n.warden_log.get(str(b.day), "")
	return w.by_id.has(guarded) and w.by_id[guarded].home_block == b.block


## The first night a Warden stands guard: night 1, as on every ordinary script, or night 0 when
## the script holds a Demon that visits by night and kills the night after (the experimental
## Breathstealer Demon), whose night-0 visit is a threat worth guarding against. The night's
## own guard is gated the same way in World._resolve_night (`delayed_demon`).
func first_guard_night(w) -> int:
	var sc = w.case_script if w != null else null
	if sc != null and sc.demons.any(func(d): return content().is_delayed_demon(str(d))):
		return 0
	return min_gift_day

## Whose door a Warden (or an evil Warden bluff) says they guarded on night `nd`.
## A bluff invents one on the block they were really on (or anyone, if they stayed in),
## once per night, so the story stays the same however often they're asked.
func warden_door(w, n, nd: int) -> String:
	if n.warden_log.has(str(nd)) or not n.is_evil() or nd < first_guard_night(w):
		return n.warden_log.get(str(nd), "")
	if _claims_lost(w, n, nd):
		return n.warden_log[str(nd)]
	var hist: String = n.history.get(w.time_key(nd, 3), "home:" + n.home_block)
	var was_out: bool = hist.begins_with("night:")
	var block: String = hist.split(":")[1] if ":" in hist else n.home_block
	var cands: Array = w.living().filter(func(m): return m != n and (not was_out or m.home_block == block))
	# On a night the Demon faked for it (Michael, Dec 22), not a door on the block the Demon really
	# walked to: a sighting of the Demon there would then fit the story.
	var fq: Dictionary = w.evil_plan.get("fake_quiet", {})
	if int(fq.get("night", -1)) == nd and str(fq.get("who", "")) == n.id and n.id != w.demon_id and w.by_id.has(fq.get("dead", "")):
		cands = cands.filter(func(m): return m.home_block != w.by_id[fq.dead].home_block)
		if cands.is_empty():
			cands = w.living().filter(func(m): return m != n and m.home_block != w.by_id[fq.dead].home_block)
	if cands.is_empty():
		cands = w.living().filter(func(m): return m != n)
	if _was_quiet(w, nd):
		cands = _worth_saving(w, n, cands, nd)
	var guarded: String = w.decision_pick(n, "bluffed_guard_door", cands).id if not cands.is_empty() else ""
	n.warden_log[str(nd)] = guarded
	w.dlog.think(n.id, "lie", "Claimed to have guarded %s %s, as the Warden." % [w.by_id[guarded].name if w.by_id.has(guarded) else "no one", content().spoken_when(nd, -1)], {"lie": true})
	return guarded


## Whether nobody died on the night a guard on night `nd` speaks to, as far as the town knows yet.
static func _was_quiet(w, nd: int) -> bool:
	return w.dlog.entries.any(func(e): return e["type"] == "quiet_night" and int(e["data"].get("credits", e["data"].get("night", -1))) == nd)


## Of the doors its story fits on a quiet night, those evil would claim a save at (Michael, Dec 31): a teammate the town
## suspects, 1 time in 4; otherwise a good person, whoever the town has talked against least, whose thanks help the bluff.
## Never one of its frames, since a save speaks for the person guarded: if nobody else fits, the door is told without a
## save (_keeps_quiet).
static func _worth_saving(w, n, cands: Array, nd: int) -> Array:
	var Evil = load("res://sim/evil.gd")
	var fits: Array = cands.filter(func(m): return not Evil.EvilFrames.is_frame(w, m.id))  # evil can frame its own, too
	var hot: Array = fits.filter(func(m): return Evil.is_teammate(w, n, m.id) and Evil.public_heat(w, m) >= float(Tuning.Roles.DOWSER.ally_hot_heat))
	if not hot.is_empty() and w.decision_roll(n, "warden_saves_mate", float(Tuning.Roles.WARDEN.bluff_save_mate)):
		return _by_heat(w, hot, true)
	var good: Array = fits.filter(func(m): return not Evil.is_teammate(w, n, m.id))
	if good.is_empty():
		n.dialogue_memory.get_or_add("saves_kept_quiet", {})[str(nd)] = true
		return cands
	return _by_heat(w, good, false)


## Those of `who` the town has talked against most, or least.
static func _by_heat(w, who: Array, most: bool) -> Array:
	var heats: Array = who.map(func(m): return load("res://sim/evil.gd").public_heat(w, m))
	var edge: float = heats.max() if most else heats.min()
	return range(who.size()).filter(func(i): return is_equal_approx(heats[i], edge)).map(func(i): return who[i])


## Whether evil `n` claims no save at `door` for night `nd`: it's one of its frames (the player can have asked it to guard
## one), or nobody worth speaking for fitted (_worth_saving). Settled the first time it's weighed, so a story once told doesn't change when its frame does.
static func _keeps_quiet(w, n, door: String, nd: int) -> bool:
	var Evil = load("res://sim/evil.gd")
	var settled: Dictionary = n.dialogue_memory.get_or_add("saves_kept_quiet", {})
	if not settled.has(str(nd)):
		settled[str(nd)] = Evil.EvilFrames.is_frame(w, door)
	return settled[str(nd)]


## The saves a Warden tells of, night -> {target, belief}. A good Warden's are its own
## (`World._warden_credit`). An evil Warden bluff takes each quiet night as a save at the door
## it says it guarded, believed as a real Warden would believe it: discounted by the other
## public explanations (a living Veteran claim each) and dropped below WARDEN_SAVE_BELIEF_MIN
## (Michael, Nov 20: evil Wardens fake saves).
## The night a save's quiet night fell: its own guard night, or the night after under the
## delayed Demon (each quiet night records the guard it speaks to; Codex on #874).
static func quiet_night_of(sv: Dictionary, nd: int) -> int:
	return int(sv.get("quiet", nd))


func told_saves(w, n) -> Dictionary:
	if not n.is_evil():
		return n.warden_saves
	var out: Dictionary = {}
	# Each quiet night records the guard night it speaks to: the night before under the delayed
	# Demon, its own otherwise (#804; Steward Dec 7 A2; Codex on #874). Evil's made-up saves follow it.
	for e in w.dlog.entries:
		if e["type"] != "quiet_night":
			continue
		var qn: int = int(e["data"].get("night", -1))
		var nd: int = int(e["data"].get("credits", qn))
		if nd < first_guard_night(w) or nd >= w.day or out.has(str(nd)):
			continue  # a guard night is told of once, with its first quiet night (Codex on #874)
		var door: String = warden_door(w, n, nd)
		if door == "" or not w.by_id.has(door):
			continue
		if _ward_rules_out(w, n, door, nd) or _keeps_quiet(w, n, door, nd):
			continue
		var alternatives: int = w.standing_claims().filter(func(pc): return pc["role"] == "veteran" and pc["who"] != n.id and w.by_id[pc["who"]].alive).size()
		var belief: float = 1.0 / float(1 + alternatives)
		if belief < Tuning.Roles.WARDEN_SAVE_BELIEF_MIN:
			continue
		out[str(nd)] = {"target": door, "belief": belief, "fake": true, "quiet": qn}
	return out


## Whether what n has heard of the player's ward that night leaves no save at `door` (Michael, Dec 22;
## smarter evil 3.4: an evil Warden drops a save at the warded door). A ward on that same door settles
## what happened there: nothing came, or the ward stopped it. A scorched one elsewhere shows where the
## Demon went instead, as a real Warden withdraws its save (World.reweigh_warden_credit_for_ward).
static func _ward_rules_out(w, n, door: String, nd: int) -> bool:
	return w.dlog.entries.any(func(e): return e["type"] == "player_ward_context" and int(e["data"].get("night", -1)) == nd \
		and (e["data"].get("public", false) or n.id in e["data"].get("listeners", [])) \
		and (str(e.get("target", "")) == door or str(e["data"].get("kind", "")) == "scorched_sigil"))


## A good Warden with a save it believes in has more reason to come out: the town would
## want to know the Demon came to that door (Michael, Nov 20).
func score_public_claim(w, n, parts: Dictionary) -> void:
	super.score_public_claim(w, n, parts)
	if not n.is_evil() and not n.warden_saves.is_empty():
		parts["save_to_tell"] = Tuning.Roles.WARDEN.save_claim_bonus


## The people `n` says it guarded who were killed all the same, night -> who. It knows they died, never why its guard failed. Under a
## Demon that kills the night after its visit, the night after the guard counts too (first_guard_night).
func losses(w, n) -> Dictionary:
	var out: Dictionary = {}
	for nd in range(first_guard_night(w), w.day):
		if n.is_evil():
			_claims_lost(w, n, nd)
		var who: String = str(n.warden_log.get(str(nd), ""))
		if w.by_id.has(who) and not who in out.values() and _killed_after(w, w.by_id[who], nd):
			out[str(nd)] = who
	return out


## Whether `who` was killed in the night on night `nd`, or the night after where a Demon may kill late.
static func _killed_after(w, who, nd: int) -> bool:
	return not who.alive and str(who.death_cause) == "demon" and (int(who.death_day) == nd or (_kills_late(w) and int(who.death_day) == nd + 1))


static func _kills_late(w) -> bool:
	var C = load("res://sim/content.gd")
	return w.case_script != null and w.case_script.demons.any(func(d): return C.is_delayed_demon(str(d)))


## Whether evil `n` says the door it guarded on night `nd` was the victim's: 1 time in 30 (Michael, Jan 1), or owning up to it would prove a
## Warden real. Only where that door fits where it was, never on a quiet night, and never once it has told of another door. One roll a night and a
## victim, remembered, or under a Demon that kills late the same victim would be weighed on two nights (Beadle on
## #1801). The draw is its own, so a night it comes to nothing changes nothing else.
func _claims_lost(w, n, nd: int) -> bool:
	if n.warden_log.has(str(nd)) or nd < first_guard_night(w) or nd >= w.day or _was_quiet(w, nd):
		return false
	var rolled: Dictionary = n.dialogue_memory.get_or_add("lost_doors_weighed", {})
	if rolled.has(str(nd)):
		return false
	var hist: String = n.history.get(w.time_key(nd, 3), "home:" + n.home_block)
	var block: String = hist.split(":")[1] if hist.begins_with("night:") else ""
	var lost: Array = w.npcs.filter(func(m): return m != n and not m.id in rolled.values() and _killed_after(w, m, nd) and (block == "" or m.home_block == block))
	if lost.is_empty():
		return false
	rolled[str(nd)] = lost[0].id
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, "warden_lost_door", n.id, nd])
	var draw: float = r.randf()
	if w.decision_draw_override.is_valid():
		draw = w.decision_draw_override.call(w.day, w.phase, n.id, "warden_lost_door", lost[0].id, "", draw, 0)
	if draw >= float(Tuning.Roles.WARDEN.bluff_lost_door):
		return false
	n.warden_log[str(nd)] = lost[0].id
	w.dlog.think(n.id, "lie", "Will say it guarded %s %s, as the Warden, and that they were killed all the same." % [lost[0].name, content().spoken_when(nd, -1)],
		{"lie": true, "use": "warden_lost_door", "why": "a real Warden's guard can fail, and a liar has little reason to own up to it"})
	return true


## "It keeps quiet at first, since saying so makes it look like a liar. It owns up in private to someone it trusts, or before the town if it's
## under pressure" (Michael, Dec 31). Asked outright, it has always told the truth (answer_gift_custom).
## In private: once in all, to one person, and not on the first day. The trust is WARDEN_TELL_TRUST, shared with telling somebody it saved them.
func maybe_own_up(w, n, l) -> void:
	var evil: bool = n.is_evil()
	if (str(w.evil_plan.get("bluffs", {}).get(n.id, "")) if evil else str(n.role)) != id or (evil and l.is_evil()):
		return
	if n.dialogue_memory.has("loss_confided") or n.npc_trust.get(l.id, 0.5) < Tuning.Roles.WARDEN_TELL_TRUST:
		return
	if (n.claim_public and n.claimed_role != id) or (n.protect_lock and not n.claim_public):
		return  # going by another gift, or promised to tell the Demonologist first
	var told: Dictionary = n.dialogue_memory.get("losses_told_town", {})
	var lost: Dictionary = losses(w, n)
	for k in lost:
		var who = w.by_id[lost[k]]
		if told.has(k) or w.day < int(who.death_day) + 2:
			continue
		n.dialogue_memory["loss_confided"] = l.id
		var mind = load("res://sim/mind.gd")
		if not n.claim_public and str(l.known_claims.get(n.id, {}).get("role", "")) != id:
			load("res://sim/social.gd")._deliver(w, n, l, {"kind": "role_claim", "about": n.id, "from": n.id, "role": id, "key": "role_claim:" + n.id, "lie": evil, "confide": not n.confided})
		w.dlog.add("warden_owns_up", n.id, l.id, {"night": int(k), "lost": who.id, "lie": evil}, "%s owns up to %s: it guarded %s, who was killed all the same.%s" % [n.name, l.name, who.name, "  [LIE]" if evil else ""])
		if evil:
			w.dlog.think(n.id, "lie", "Told %s it guarded %s, who was killed all the same." % [l.name, who.name], {"lie": true, "use": "warden_lost_door"})
		if not l.is_evil():
			_hears(w, n, l, guard_fact(w, n, int(k), who.id, content().block_name), mind, false)
		return


## Before the town: only once it's nominated, or as pressed as it takes to break a promise to tell the Demonologist first (the 0.7 in
## MindMeeting._public_claim_decision: change one and weigh the other).
func _tell_losses(w, n, lines: Array, facts: Array, mind, nominated: bool = false) -> void:
	if not (nominated or n.id in w.meeting.get("nominated", []) or str(w.meeting.get("block", "")) == n.id or n.pressure >= 0.7):
		return
	var told: Dictionary = n.dialogue_memory.get_or_add("losses_told_town", {})
	var lost: Dictionary = losses(w, n)
	var said: Array = []
	for k in lost:
		if told.has(k):
			continue
		told[k] = lost[k]
		var fact: Dictionary = guard_fact(w, n, int(k), lost[k], content().block_name)
		_town_hears_save(w, n, fact, mind)
		fact["public"] = true
		facts.append(fact)
		said.append("%s %s" % [w.by_id[lost[k]].name, content().spoken_when(int(k), w.day)])
	if said.is_empty():
		return
	var s: String = " and ".join(PackedStringArray(said))
	if n.is_evil():
		w.dlog.think(n.id, "lie", "Told the town it guarded %s, killed all the same, as the Warden." % s, {"lie": true, "use": "warden_lost_door"})
	lines.append(mind.say_voiced(n, "warden_loss_town", "There's something I've kept back. I guarded %s, and they were killed all the same. I don't know why my watch failed." % s, {"lost": s}))


func guard_fact(w, n, nd: int, guarded: String, block_name_fn: Callable) -> Dictionary:
	var gb: String = w.by_id[guarded].home_block
	# A quiet night they take as their save (World._warden_credit): "the Demon came for them".
	var saved: bool = told_saves(w, n).get(str(nd), {}).get("target", "") == guarded
	var fact = {
		"kind": "sighting",
		"subject": [n.id],
		"block": gb,
		"day": nd,
		"phase": 3,
		"source": n.id,
		"guard_claim": guarded,
		"text": "%s says they guarded %s's door (on %s) on night %d." % [n.name, w.by_id[guarded].name, block_name_fn.call(gb), nd],
	}
	if saved:
		fact["save_claim"] = true
		# Under the delayed Demon the quiet night is the one after the guard (Codex on #874).
		# Wording approved by Michael (Dec 8).
		var quiet_when: String = "the night after" if quiet_night_of(told_saves(w, n).get(str(nd), {}), nd) != nd else "that night"
		fact["text"] += " Nobody died %s: they believe the Demon came for %s and their watch turned it away." % [quiet_when, w.by_id[guarded].name]
	return fact


## Coming out before the town, a Warden tells of its saves, and one already out tells each new one at the next
## meeting (Michael, Dec 22). It only ever told the person guarded and the Demonologist when asked, though a save
## is a reason to come out because "the town would want to know the Demon came to that door" (score_public_claim).
## An evil Warden bluff tells its made-up ones the same way, with the same line and card.
func on_public_claim(w, n, lines: Array, facts: Array, mind) -> void:
	_tell_saves(w, n, lines, facts, mind)
	_tell_losses(w, n, lines, facts, mind)


func on_public_update(w, n, lines: Array, facts: Array, mind) -> void:
	_tell_saves(w, n, lines, facts, mind)
	_tell_losses(w, n, lines, facts, mind)


func on_nominated(w, n, lines: Array, facts: Array, mind) -> void:
	_tell_losses(w, n, lines, facts, mind, true)


func on_bluff_public(w, n, lines: Array, facts: Array, mind) -> void:
	_tell_saves(w, n, lines, facts, mind)
	_tell_losses(w, n, lines, facts, mind)


func _tell_saves(w, n, lines: Array, facts: Array, mind) -> void:
	var C = content()
	var told: Dictionary = n.dialogue_memory.get("saves_told_town", {})
	var saves: Dictionary = told_saves(w, n)
	var same_night: Array = []
	var night_after: Array = []
	for nd in range(0, w.day):
		var sv: Dictionary = saves.get(str(nd), {})
		if sv.is_empty() or told.has(str(nd)) or not w.by_id.has(sv.target):
			continue
		told[str(nd)] = sv.target
		var fact: Dictionary = guard_fact(w, n, nd, sv.target, C.block_name)
		_town_hears_save(w, n, fact, mind)
		fact["public"] = true
		facts.append(fact)
		(night_after if quiet_night_of(sv, nd) != nd else same_night).append("%s %s" % [w.by_id[sv.target].name, C.spoken_when(nd, w.day)])
	if same_night.is_empty() and night_after.is_empty():
		return
	n.dialogue_memory["saves_told_town"] = told
	if n.is_evil():
		w.dlog.think(n.id, "lie", "Told the town of %s as its saves, as the Warden: quiet nights it had nothing to do with." % ", ".join(PackedStringArray(same_night + night_after)),
			{"lie": true, "use": "town_saves", "why": "a Warden with saves to its name is believed, and draws the town's trust"})
	if not same_night.is_empty():
		var s: String = " and ".join(PackedStringArray(same_night))
		lines.append(mind.say_voiced(n, "warden_saves_claim", "Nobody died the nights I kept %s safe. I believe the Demon came for them and my watch turned it away." % s, {"saves": s}))
	if not night_after.is_empty():
		var a: String = " and ".join(PackedStringArray(night_after))
		lines.append(mind.say_voiced(n, "warden_saves_claim_delayed", "Nobody died the night after I kept %s safe. I believe the Demon came for them and my watch turned it away." % a, {"saves": a}))


## Every listener holds the save as the one guarded does when told in private (Mind.tell_save): the same card, so
## someone told already hears it once, weighed by their trust in the teller as the podium's receipts are. The
## meeting's own delivery passes on only sightings of other people (Codex on #1304).
func _town_hears_save(w, n, fact: Dictionary, mind) -> void:
	for l in w.living():
		if l != n:
			_hears(w, n, l, fact, mind, true)


func _hears(w, n, l, fact: Dictionary, mind, public: bool) -> void:
	var card: Dictionary = fact.duplicate(true)
	card["learned"] = [{"day": w.day, "phase": w.phase, "via": n.id}]
	var receipt: Dictionary = mind.WorkshopLedger.Evidence.normalize_card(card)
	mind.ledger_hear(w, l, "heard:" + receipt.id, [], 0.5 + 0.5 * l.npc_trust.get(n.id, 0.5), [n.id, int(fact["day"]), "report"],
		{"kind": "tell", "workshop_card": receipt, "workshop_teller": n.id, "workshop_public": public})


func answer_gift_custom(w, n, first_time: bool, tier: int, lines: Array, facts: Array, mind, night_name_fn: Callable, block_name_fn: Callable) -> Dictionary:
	var doors: Array = []
	for nd in range(0, w.day):
		var gd: String = warden_door(w, n, nd)
		if gd != "" and w.by_id.has(gd):
			# Spoken, so nights as ordinals ("the first night"), not the card's "night 1" (89077).
			doors.append("%s at %s's door" % [content().spoken_night(nd, w.day), w.by_id[gd].name])
			facts.append(guard_fact(w, n, nd, gd, block_name_fn))
	if not doors.is_empty():
		if not first_time:
			lines.pop_front() # Skip reconfirmation when there is work to report.
		var said: String = "; ".join(PackedStringArray(doors))
		# Every wording puts the list after a colon, so no capital ("each night: the first night at...").
		var doors_cap: String = said
		lines.append(mind.say_voiced(n, "warden_doors_report", "I keep watch over one door each night: %s." % doors_cap, {"doors": doors_cap}))
		var saves: Array = []
		var saves_after: Array = []
		for nd in range(0, w.day):
			var sv: Dictionary = told_saves(w, n).get(str(nd), {})
			if not sv.is_empty() and w.by_id.has(sv.target):
				var entry: String = "%s %s" % [w.by_id[sv.target].name, content().spoken_when(nd, w.day)]
				# Under the delayed Demon the quiet night came after the guard (Codex on #874).
				if quiet_night_of(sv, nd) != nd:
					saves_after.append(entry)
				else:
					saves.append(entry)
		if not (saves.is_empty() and saves_after.is_empty()):
			if n.is_evil():
				w.dlog.think(n.id, "lie", "Told of %s as their saves, as the Warden: quiet nights they had nothing to do with." % ", ".join(PackedStringArray(saves + saves_after)),
					{"lie": true, "why": "a Warden with saves to its name is believed, and draws the town's trust"})
			if not saves.is_empty():
				var saves_str: String = " and ".join(PackedStringArray(saves))
				lines.append(mind.say_voiced(n, "warden_saves_claim", "Nobody died the nights I kept %s safe. I believe the Demon came for them and my watch turned it away." % saves_str, {"saves": saves_str}))
			if not saves_after.is_empty():
				# Wording approved by Michael (Dec 8).
				var after_str: String = " and ".join(PackedStringArray(saves_after))
				lines.append(mind.say_voiced(n, "warden_saves_claim_delayed", "Nobody died the night after I kept %s safe. I believe the Demon came for them and my watch turned it away." % after_str, {"saves": after_str}))
		n.max_tier = maxi(n.max_tier, tier)
		return {"lines": lines, "facts": facts}
	return {}


func uses_night_duty_alibi(_w, n, _nd: int, was_out: bool) -> bool:
	return (n.claim_public or n.max_tier >= 3) and ((n.role == "warden" and was_out) or n.is_evil())


## No door before the gift's first night (or none on record for a real Warden): the duty
## story is "home" then, so it doesn't explain being out.
func duty_explains_outing(w, n, nd: int) -> bool:
	if not uses_night_duty_alibi(w, n, nd, true) or nd < first_guard_night(w):
		return false
	return n.is_evil() or n.warden_log.get(str(nd), "") != ""


func night_duty_alibi(w, n, nd: int, was_out: bool, _block: String, mind, block_name_fn: Callable) -> Dictionary:
	if not uses_night_duty_alibi(w, n, nd, was_out):
		return {}
	var guarded: String = warden_door(w, n, nd)
	if guarded != "" and w.by_id.has(guarded):
		var gb: String = w.by_id[guarded].home_block
		var fact: Dictionary = guard_fact(w, n, nd, guarded, block_name_fn)
		# Logged once per night: the podium and every private answer about that night tell the same save.
		if n.is_evil() and bool(fact.get("save_claim", false)) and not n.dialogue_memory.has("save_lie:%d" % nd):
			n.dialogue_memory["save_lie:%d" % nd] = true
			w.dlog.think(n.id, "lie", "Claimed a save of %s on night %d, as the Warden: a quiet night they had nothing to do with." % [w.by_id[guarded].name, nd],
				{"lie": true, "why": "a Warden with saves to its name is believed, and draws the town's trust"})
		return {
			"handled": true,
			"line": mind.say_voiced(n, "duty_warden", "Standing guard at %s's door, as my gift asks." % w.by_id[guarded].name, {"target": w.by_id[guarded].name}),
			"fact": fact,
			"vantage": gb,
			"how": "street",
		}
	return {
		"handled": true,
		"line": mind.home_alibi(w, n, nd),
		"fact": mind._alibi_home(n, nd),
		"vantage": n.home_block,
		"how": "window",
	}


func pressed_night_line(w, _n, fact: Dictionary, _night: int, when: String, alternate: bool, _block_name_fn: Callable) -> String:
	var door: String = fact.get("data", {}).get("target", fact.get("guard_claim", ""))
	if door != "" and w.by_id.has(door):
		return ("I stand by it: I guarded %s's door %s." if alternate else "My duty was at %s's door %s. That is still my account.") % [w.by_id[door].name, when]
	return ""


func pressed_night_slots(w, _n, fact: Dictionary, _night: int, when: String, _block_name_fn: Callable) -> Dictionary:
	var door: String = fact.get("data", {}).get("target", fact.get("guard_claim", ""))
	if door != "" and w.by_id.has(door):
		return {"target": w.by_id[door].name, "when": when}
	return {}
