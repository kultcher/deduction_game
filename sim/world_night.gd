## The night: kills, movement, sightings and traces, gifts and abilities, day gifts
## (split from `sim/world.gd`; part of World's inheritance chain).
extends "res://sim/world_meeting.gd"
const Gifts = preload("res://sim/gifts.gd")
const FabricationCheck = preload("res://sim/fabrication_check.gd")
const AbilityLog = preload("res://sim/ability_log.gd")


# ---------------------------------------------------------------- night

func resolve_night() -> void:
	phase = C.NIGHT
	set_log_time()
	var first = day == 0
	# The Storyteller reads the town once, before any choice tonight (sim/storyteller.gd).
	if storyteller != null:
		storyteller.read_town(self)
	for n in npcs:
		if n.poisoned:
			dlog.add("poison_wears_off", "world", n.id)
		n.poisoned = false
		n.pressed_today = 0
		n.busy_with = ""
		n.pressure = n.pressure * Tuning.Setup.NIGHT_PRESSURE_DECAY
	_settle_dark()
	Mind.end_of_day_trust(self)
	load("res://sim/burdens.gd").lift_omen(self)  # a fallen Ill-Omened's poison (burdens prototype)

	# The Sexton's bell (start of night, once per case from night 1): suppresses all minions
	var sexton = living_with_role("sexton")
	if sexton and not sexton.is_evil() and not first:
		C.role_def("sexton").try_toll(self, sexton, Mind)

	var maniac = living_with_role("maniac")
	var maniac_active: bool = maniac != null and night_killer() == maniac
	if maniac_active and not evil_plan.is_empty():
		evil_plan["maniac_nights"] = evil_plan.get("maniac_nights", []) + [day]   # the Demon was home: Evil.back_walking_claim

	# The Poisoner strikes first, on every script and every night, then the Augur learns how close it came to evil that
	# day, then the Demon chooses (Michael, Dec 23 and 24; the official night order, DESIGN.md "Night order"). So tonight's
	# poison can break the Augur's reading, the Demon still hears of a Hot in time, and it passes over whoever was poisoned
	# (Evil.choose_kill_target) where the Poisoner used to steer around its victim.
	var poisoner = living_with_role("poisoner")
	var poison_t = ""
	if poisoner != null:
		poison_t = _poison_choice()
		_land_poison(poisoner, poison_t)
	var augur = living_with_role("augur")
	if augur != null:
		C.role_def("augur").run_night_start(self, augur, Mind)

	var kill_t = ""
	# A Hexer (day-killing demon) kills from today's hex, without walking, unless an active
	# Maniac hunts in its place. A delayed Demon (Breathstealer) visits from Night 0 onward.
	var hexer_kills: bool = C.is_day_demon(demon().role) and not maniac_active
	var delayed_demon: bool = demon() != null and C.is_delayed_demon(demon().role) and not maniac_active
	if (not first or delayed_demon) and demon() != null and demon().alive:
		kill_t = C.role_def(demon().role).night_victim(self, demon()) if hexer_kills else Evil.choose_kill_target(self)
		var s_kill: String = ScriptedCase.night_choice(self, "kills")
		if s_kill != "" and by_id.has(s_kill) and by_id[s_kill].alive:
			kill_t = s_kill
	# A faked quiet night (Michael, Dec 22; smarter evil 3.4): behind a teammate's (or its own) Warden
	# or Veteran bluff, the Demon walks to a dead soul's home instead, and nobody dies.
	var feint_t: String = Evil.fake_quiet_target(self, kill_t, poison_t) if kill_t != "" and not first and not maniac_active and ScriptedCase.night_choice(self, "kills") == "" else ""
	if feint_t != "":
		kill_t = ""
	var warden = living_with_role("warden")
	var warden_t = ""
	if warden and not warden.is_evil():
		warden_t = Mind.warden_target(self, warden)
		var s_guard: String = ScriptedCase.night_choice(self, "guard")
		if s_guard == "none":
			warden_t = ""
		elif s_guard != "" and by_id.has(s_guard):
			warden_t = s_guard
		# No guard on night 0: there's no kill to stop yet (Michael, Nov 13; triage 7.1).
		# The pick still runs so the random stream doesn't shift.
		# Night 0 opens with the script, not the hidden deal (Warden.first_guard_night), so the
		# gift matches what the Warden may claim and the judge accepts (Codex on #804).
		if first and C.role_def("warden").first_guard_night(self) > 0:
			warden_t = ""
	var watch = living_with_role("nightwatch")
	var watch_block = ""
	if watch and not watch.is_evil():
		watch_block = Mind.watch_block(self, watch)
		var s_watch: String = ScriptedCase.night_choice(self, "watch")
		if s_watch != "":
			watch_block = s_watch
	var medium = living_with_role("medium")
	var medium_t = ""
	if medium and not medium.is_evil():
		medium_t = _medium_choice(medium)
	var lamp = living_with_role("lamplighter")
	if lamp != null and lamp.is_evil():
		lamp = null
	var confessor = living_with_role("confessor")
	var confessor_t = ""
	if confessor and not confessor.is_evil() and not first:
		confessor_t = _confessor_choice(confessor)

	_night_movement(poison_t, kill_t, watch, watch_block, warden, warden_t, medium, medium_t, lamp, confessor, confessor_t, maniac, maniac_active, feint_t)

	var protected = {}
	if warden_t != "":
		AbilityLog.note(self, warden, [warden_t])
		if warden.gift_broken():
			dlog.add("protect_failed", warden.id, warden_t, {}, "Warden's gift is broken (%s); protection does nothing." % ("poisoned" if warden.poisoned else "delusional"))
			# No lean (Michael, Dec 7): the guard just fails; the Warden still knows whose door it kept.
			if storyteller != null and storyteller.is_active():
				storyteller.note(self, "warden_broken", {"reader": warden.id, "role": "warden", "cause": storyteller.broken_cause(warden), "subjects": [warden_t], "night": day})
		else:
			protected[warden_t] = "warden"
			dlog.add("protect", warden.id, warden_t)
	if player_ward != "":
		protected[player_ward] = "player"
		ward_nights[day] = player_ward
		dlog.add("protect", "player", player_ward, {}, "Demonologist's ward.")

	deaths_last_night = []
	# The night's readings come before the kill (unlike BotC: our dead can't speak, so a
	# victim's last reading only reaches the town through a Medium).
	if C.INFO_BEFORE_KILL:
		for n in living_good():
			if C.ROLES[n.role]["kind"] == "info":
				_receive_info(n, watch_block, medium_t, lamp, confessor_t)
	var was_defer: bool = defer_beliefs
	defer_beliefs = true
	# A mark dies the night after the visit even if the Breathstealer has since been hanged (and a
	# Scion took over) or a Maniac hunts tonight (Michael, Dec 4): the doom was sealed at the visit.
	if not first:
		for prev_v in living().duplicate():
			if prev_v.breath_doom_night == day - 1:
				prev_v.breath_doom_night = -1
				prev_v.silenced = false
				# The scene is the visitor's, from the night of the visit, not tonight's killer's (a
				# Maniac hunting, or a Scion who took over): the death comes from that walk (Codex on #734).
				var visit: Dictionary = breath_visitors.get(prev_v.id, {})
				_kill(prev_v, by_id.get(str(visit.get("by", "")), null), int(visit.get("night", -1)))
	var kill_outcome = ""
	if kill_t != "":
		var v = by_id[kill_t]
		var outcome = attack_outcome(v, protected)
		# Whoever came for them, whether or not it was stopped (Michael, Dec 25): the Breathstealer on its visit, and
		# the one the hex fell on rather than all it might have.
		AbilityLog.note(self, maniac if maniac_active else demon(), [kill_t])
		kill_outcome = outcome
		# A Veteran whose gift has failed dies of its first attack (Michael, Dec 7); kept for the reveal.
		if outcome == "killed" and v.role == "veteran" and not v.is_evil() and not v.vet_used and v.gift_broken() \
				and storyteller != null and storyteller.is_active():
			storyteller.note(self, "veteran_broken", {"reader": v.id, "role": "veteran", "cause": storyteller.broken_cause(v), "night": day})
		if outcome == "killed":
			if delayed_demon:
				v.breath_doom_night = day
				breath_marks[str(day)] = v.id
				breath_visitors[v.id] = {"by": demon_id, "night": day}
				v.silenced = true
				v.silence_day = day + 1
				dlog.add("breath", demon_id, kill_t, {"night": day, "day": day + 1},
					"%s steals %s's breath in the night: silenced on day %d and doomed on night %d." % [demon().name, v.name, day + 1, day + 1])
			else:
				_kill(v)
		else:
			if outcome == "protected_player":
				ward_saves.append({"target": kill_t, "night": day})
			dlog.add("kill_failed", demon_id, kill_t, {"why": outcome}, "The Demon's attack on %s failed (%s)." % [v.name, outcome])
			if C.has_role_def(outcome):
				C.role_def(outcome).on_survive_attack(self, v)

	if day >= 1 and deaths_last_night.is_empty():
		# Which guard the quiet night speaks to: last night's under the delayed Demon, tonight's
		# otherwise (a Maniac hunting in its place included). Recorded per night, so testimony and
		# evil's made-up saves follow each night's own timing (Codex on #874).
		# The Maniac killed last night and the Demon hunts tonight: its first victim is only marked, so nobody was due to
		# die, and no guard is to thank (review of #1478).
		var handed_over: bool = delayed_demon and not maniac_scene(day - 1).is_empty()
		_quiet_night(day - 1 if delayed_demon else day, not handed_over)
		if handed_over:
			pass
		elif delayed_demon:
			credit_last_night_guard(warden)
		elif warden_t != "" and demon() != null and demon().alive:
			_warden_credit(warden, warden_t)
	if not C.INFO_BEFORE_KILL:
		for n in living_good():
			if C.ROLES[n.role]["kind"] == "info":
				_receive_info(n, watch_block, medium_t, lamp, confessor_t)

	_night_sightings()
	if kill_t != "":
		Evil.note_kill_result(self, kill_t, kill_outcome)
	Evil.gather_night_intel(self)
	Evil.make_fake_info(self)
	Mind.update_from_own_info(self)
	Mind.flush_beliefs(self)
	defer_beliefs = was_defer
	player_ward = ""
	snapshot("night_end")
	_check_parity()

## Whom the Poisoner goes for tonight.
func _poison_choice() -> String:
	var s_poison: String = ScriptedCase.night_choice(self, "poison")
	var target: String = Evil.choose_poison_target(self)
	return s_poison if s_poison != "" and by_id.has(s_poison) else target

func _land_poison(poisoner, poison_t: String) -> void:
	if poison_t == "":
		return
	AbilityLog.note(self, poisoner, [poison_t], "bell" if is_minion_suppressed() else "")
	if is_minion_suppressed():
		dlog.add("poison_suppressed", poisoner.id, poison_t, {}, "The Poisoner targets %s, but their ability is suppressed by the church bell." % by_id[poison_t].name)
	else:
		by_id[poison_t].poisoned = true
		Evil.note_poisoned(self, poison_t)
		dlog.add("poison", poisoner.id, poison_t, {}, "%s's gift will fail until next night." % by_id[poison_t].name)

## What happens when the demon attacks someone: a guarded door holds; else the Veteran survives
## their first attack. The guard comes first (Michael, Dec 6), so a guarded Veteran keeps its one
## survival for a later night and the guard gets the save.
func attack_outcome(v, protected: Dictionary) -> String:
	if protected.has(v.id):
		return "protected_" + protected[v.id]
	if C.role_def(v.role).survives_demon_attack(v):
		return v.role
	return "killed"


func _sexton_knell() -> bool:
	var sx = living_with_role("sexton")
	return C.role_def("sexton").try_knell(self, sx, Mind)

## The Veteran survives their one attack and learns the block the attacker came from (its home).
func _veteran_survives(v) -> void:
	C.role_def("veteran").on_survive_attack(self, v)

## The Martyr chooses once, only someone they trust well.
func _confessor_choice(conf) -> String:
	return C.role_def("confessor").pick_targets(self, conf, Mind)


## Public hearth eligibility: Demon victims only; revisit the latest after all are visited.
func _medium_choice(m) -> String:
	return C.role_def("medium").pick_targets(self, m, Mind)

## Nobody died: a point in favour of whoever publicly claims to protect (Warden) or to be
## unkillable (Veteran). Evil can claim these too, so it's evidence, not proof.
## A quiet night while a good Warden stood at someone's door (Oct 30, phase 3 of
## docs/social_trust_pass.md). The Demon kills every night from night 1, so the Warden takes
## the quiet as their save, discounted by the other explanations they know of (a living
## public Veteran claim each). They don't know whether their gift actually worked. Above
## WARDEN_SAVE_BELIEF_MIN they believe it: they warm to the person the Demon went for (the
## Demon picks the good), and, if they trust that person, tell them.
func warden_knows_ward(warden, night: int) -> bool:
	if warden == null:
		return false
	if night == day and player_ward == warden.id:
		return true
	if dlog.entries.any(func(e): return e["type"] == "protect" and e["day"] == night and e["actor"] == "player" and e["target"] == warden.id):
		return true
	return dlog.entries.any(func(e): return e["type"] == "player_ward_context" and int(e["data"].get("night", -1)) == night and (e["data"].get("public", false) or warden.id in e["data"].get("listeners", [])))

func reweigh_warden_credit_for_ward(warden, night: int, card_kind: String, ward_target: String) -> void:
	if warden == null or warden.is_evil() or not warden.warden_saves.has(str(night)):
		return
	var prev: Dictionary = warden.warden_saves[str(night)]
	var prot_id: String = str(prev.get("target", ""))
	var old_belief: float = float(prev.get("belief", 0.0))
	if card_kind == "scorched_sigil" and ward_target != "" and ward_target != prot_id:
		warden.warden_saves.erase(str(night))
		if by_id.has(prot_id):
			ValueTally.set_npc(warden, prot_id, clampf(warden.npc_trust.get(prot_id, 0.5) - Tuning.Roles.WARDEN_SAVE_TRUST * old_belief, 0.0, 1.0), "warden save (withdrawn)")
		return
	var alternatives: int = standing_claims().filter(func(pc): return pc["role"] == "veteran" and pc["who"] != warden.id and by_id[pc["who"]].alive).size()
	if warden_knows_ward(warden, night):
		alternatives += 1
	var new_belief: float = 1.0 / float(1 + alternatives)
	if new_belief >= old_belief:
		return
	if by_id.has(prot_id):
		ValueTally.set_npc(warden, prot_id, clampf(warden.npc_trust.get(prot_id, 0.5) + Tuning.Roles.WARDEN_SAVE_TRUST * (new_belief - old_belief), 0.0, 1.0), "warden save (doubted)")
	if new_belief < Tuning.Roles.WARDEN_SAVE_BELIEF_MIN:
		warden.warden_saves.erase(str(night))
	else:
		warden.warden_saves[str(night)]["belief"] = new_belief

## Under the delayed Demon a quiet night means last night's visit failed: the guard that earns the
## credit is last night's, at last night's door (#804; Steward Dec 7 A2). Not a guard already
## credited: a Maniac's hunt that night credited it the same night, and its trust and telling
## aren't repeated (Codex on #874).
func credit_last_night_guard(warden) -> void:
	if warden == null or demon() == null or not demon().alive:
		return
	var prev_t: String = str(warden.warden_log.get(str(day - 1), ""))
	if prev_t != "" and not warden.warden_saves.has(str(day - 1)):
		_warden_credit(warden, prev_t, day - 1)


## `night` is the night the guard stood (tonight, or last night under the delayed Demon).
func _warden_credit(warden, target: String, night: int = -1) -> void:
	if night < 0:
		night = day
	if warden == null or warden.is_evil() or not by_id.has(target) or not by_id[target].alive:
		return
	# Player Ward > Warden > Veteran (Michael, Dec 12): the player's ward stopped the Demon at this
	# same door that night, so the save is the ward's. The Warden earns nothing, not even in its
	# own record, whether or not it ever hears of the ward.
	if ward_saves.any(func(s): return str(s.get("target", "")) == target and int(s.get("night", -1)) == night):
		return
	# Proof already in hand that the Demon came to another door that night (a scorched sigil the
	# Warden saw or heard of): no save to believe in. Under the delayed Demon the ward is announced
	# before the quiet night that would credit the guard (Codex on #874).
	if dlog.entries.any(func(e): return e["type"] == "player_ward_context" and int(e["data"].get("night", -1)) == night \
			and str(e["data"].get("kind", "")) == "scorched_sigil" and str(e.get("target", "")) != target \
			and (e["data"].get("public", false) or warden.id in e["data"].get("listeners", []))):
		return
	var alternatives: int = standing_claims().filter(func(pc): return pc["role"] == "veteran" and pc["who"] != warden.id and by_id[pc["who"]].alive).size()
	if warden_knows_ward(warden, night):
		alternatives += 1
	var belief: float = 1.0 / float(1 + alternatives)
	if belief < Tuning.Roles.WARDEN_SAVE_BELIEF_MIN:
		return
	var protectee = by_id[target]
	warden.warden_saves[str(night)] = {"target": target, "belief": belief, "quiet": day}
	ValueTally.set_npc(warden, target, clampf(warden.npc_trust.get(target, 0.5) + Tuning.Roles.WARDEN_SAVE_TRUST * belief, 0.0, 1.0), "warden save (warden)")
	dlog.add("warden_save_belief", warden.id, target, {"night": night, "belief": belief, "alternatives": alternatives},
		"%s believes their watch turned the Demon from %s's door." % [warden.name, protectee.name])
	if warden.npc_trust.get(target, 0.5) >= Tuning.Roles.WARDEN_TELL_TRUST:
		Mind.tell_save(self, warden, protectee, night, belief)

func _quiet_night(credits_night: int = -1, guarded: bool = true) -> void:
	dlog.add("quiet_night", "world", "", {"night": day, "credits": credits_night if credits_night >= 0 else day}, "Nobody died on night %d." % day)
	if not guarded:
		return
	for pc in standing_claims():
		var qdef = C.role_def(pc["role"])
		if qdef == null or not qdef.can_cause_quiet_night or not by_id[pc["who"]].alive:
			continue
		for l in living_good():
			if l.id == pc["who"]:
				continue
			Mind.ledger_hear(self, l, "quiet:%d>%s" % [day, pc["who"]], [], 1.0, [pc["who"], -1, "report"], {"kind": "quiet_night", "night": day, "claimant": pc["who"], "role": pc["role"]})

func _night_movement(poison_t: String, kill_t: String, watch, watch_block: String, warden = null, warden_t: String = "",
		medium = null, medium_t: String = "", lamp = null, confessor = null, confessor_t: String = "", maniac = null, maniac_active: bool = false, feint_t: String = "") -> void:
	night_walkers = []
	changeling_id = ""
	changeling_face = ""
	for n in living():
		n.out_last_night = false
		n.night_block = n.home_block
		n.night_path = []
		n.loc = "home"
	if kill_t != "":
		if maniac_active and maniac != null:
			_walk(maniac, by_id[kill_t].home_block, "hunting %s (as Maniac)" % by_id[kill_t].name)
		elif not C.is_day_demon(demon().role):
			_walk(demon(), by_id[kill_t].home_block, "hunting %s" % by_id[kill_t].name)
		# (A Hexer kills from where it sleeps: no walk, never seen in the streets.)
	elif feint_t != "":
		# A real walk, seen like any other, but no kill and no trace (Michael, Dec 20 and 22).
		_walk(demon(), by_id[feint_t].home_block, "faking a quiet night: at the home of %s, already dead" % by_id[feint_t].name)
	if poison_t != "":
		var m = living_with_role("poisoner")
		if m != null:
			_walk(m, by_id[poison_t].home_block, "poisoning %s" % by_id[poison_t].name)
	if watch and watch_block != "":
		_walk(watch, watch_block, "keeping the night watch")
	if warden and warden_t != "":
		# The Warden stands guard at the door, so it can be seen (and hunted).
		_walk(warden, by_id[warden_t].home_block, "guarding %s" % by_id[warden_t].name)
		warden.warden_log[str(day)] = warden_t
	if medium and medium_t != "":
		_walk(medium, by_id[medium_t].home_block, "visiting the home of the dead %s" % by_id[medium_t].name)
	if lamp:
		# The lamp route runs through every block; they finish where they started.
		_walk(lamp, lamp.home_block, "walking the lamp route", C.BLOCKS.keys())
	# The Confessor's summons (docs/design/confessor_rework.md): it and the one it calls meet at
	# the summoned's workplace or a haunt. The summoned goes in a trance; one out on its own
	# night's work goes there first, then on (so its walk runs home, the summons, its errand).
	confessor_loc = ""
	var summoned = null
	var summons_blk: String = ""
	if confessor and confessor_t != "" and by_id.has(confessor_t):
		summoned = by_id[confessor_t]
		confessor_loc = C.role_def("confessor").summons_place(self, summoned)
		summons_blk = C.loc_block(confessor_loc) if confessor_loc != "" else summoned.home_block
		_walk(confessor, summons_blk, "hearing a confession at %s" % (C.loc_name(confessor_loc) if confessor_loc != "" else C.block_name(summons_blk)))
	var sx_walk = living_with_role("sexton")
	if sx_walk and sexton_tolled_night == day:
		_walk(sx_walk, sx_walk.home_block, "tolling the church bell through every parish", C.BLOCKS.keys())
	# The Unrequited visits the beloved's door, or their grave once they're gone (burdens prototype).
	for n in living():
		var visit: String = load("res://sim/burdens.gd").unrequited_visit(self, n)
		if visit != "":
			_walk(n, visit, "secret: unrequited (%s)" % ("the beloved's grave" if visit == "hill" and not by_id[n.beloved].alive else "the beloved's door"))
	_changeling_tour()
	# The summons joins the summoned's walk once every walk of its own is known (Codex on #642:
	# a Sexton's toll or an Unrequited's visit comes after the Confessor's own walk).
	if summoned != null:
		_summon(summoned, summons_blk)
	for n in living():
		# One summoned and out for nothing else believes it stayed home, and its record is what it
		# believes (the walk itself is in night_walkers, where others may see it).
		if n.summoned_nights.has(day) and not _walked_on_own(n):
			n.history[time_key(day, C.NIGHT)] = "home:" + n.home_block
		else:
			n.history[time_key(day, C.NIGHT)] = ("night:" if n.out_last_night else "home:") + n.night_block
	dlog.add("night_movement", "world", "", {"walkers": night_walkers})

## Taken out by the Confessor's summons, in a trance. One already out on its own errand (evil's
## night work, a Night Watch's round) goes to the summons first, then on: its path runs home,
## the summons, its errand. A walk with a route of its own (the lamp route, the Sexton's toll)
## keeps all of it, after a detour to the summons and back home (Codex on #642).
func _summon(t, block: String) -> void:
	t.summoned_nights[day] = block
	var own: Array = night_walkers.filter(func(wk): return wk["id"] == t.id)
	if own.is_empty():
		_walk(t, block, "summoned by the Confessor, in a trance")
		return
	var wk: Dictionary = own[0]
	var to_summons: Array = C.route(t.home_block, block)
	var walked: Array = wk.get("path", [])
	var path: Array
	if walked == C.route(t.home_block, str(wk["block"])):
		# An errand straight there: from the summons, on to it.
		path = to_summons + _tail(C.route(block, str(wk["block"])), block)
	else:
		path = to_summons + _tail(C.route(block, t.home_block), block)
		path += _tail(walked, t.home_block)
	wk["own_path"] = walked   # the way it remembers going: nobody remembers a summons (_evil_faces_on)
	wk["path"] = path
	wk["why"] = str(wk.get("why", "")) + "; summoned by the Confessor first, in a trance"
	if t.night_block == str(wk["block"]):
		t.night_path = path.duplicate()

## A route without its first block when that's where the walk already stands.
static func _tail(r: Array, at: String) -> Array:
	return r.slice(1) if not r.is_empty() and r[0] == at else r

## Out on an errand of its own tonight, besides any summons.
func _walked_on_own(n) -> bool:
	return night_walkers.any(func(wk): return wk["id"] == n.id and not str(wk.get("why", "")).begins_with("summoned by the Confessor"))

func _walk(n, block: String, why: String, path: Array = []) -> void:
	n.out_last_night = true
	n.night_block = block
	n.night_path = C.route(n.home_block, block) if path.is_empty() else path.duplicate()
	n.loc = "night:" + block
	night_walkers.append({"id": n.id, "block": block, "path": n.night_path, "why": why})

## The Changeling walks every block in one stolen face (sim/roles/changeling.gd), chosen with a
## reason (Michael, Dec 6). On a night the Sexton's bell suppresses minions it still walks, in its
## own face. An errand it already had that night (an Unrequited visit, a secret errand) is kept:
## the tour joins that walk rather than replacing it.
func _changeling_tour() -> void:
	var cl = living_with_role("changeling")
	if cl == null:
		return
	var pick: Dictionary = {"face": "", "why": "the bell holds: in its own face"} if is_minion_suppressed() else C.role_def("changeling").pick_face(self, cl)
	var face: String = str(pick.get("face", ""))
	if face != "":
		AbilityLog.note(self, cl, [face])
		changeling_id = cl.id
		changeling_face = face
		# Kept for the end-of-game reveal, night by night; nothing in the simulation reads it
		# (Michael, Dec 12). A night in its own face isn't recorded.
		var worn: Dictionary = evil_plan.get("faces_worn", {})
		worn[day] = face
		evil_plan["faces_worn"] = worn
	var desc: String = ("walking every block in %s's face" % by_id[face].name) if face != "" else "walking every block in its own face"
	var own: Array = night_walkers.filter(func(wk): return wk["id"] == cl.id)
	if own.is_empty():
		_walk(cl, cl.home_block, desc, C.BLOCKS.keys())
	else:
		var wk: Dictionary = own[0]
		wk["path"] = C.BLOCKS.keys()
		wk["why"] = "%s; and %s" % [str(wk.get("why", "")), desc]
		cl.night_path = wk["path"].duplicate()
	var why: String = str(pick.get("why", "")) if str(pick.get("why", "")) != "" else "no good soul left to wear"
	if face != "":
		dlog.add("changeling_tour", cl.id, face, {"why": why}, "%s walked every block wearing %s's face (%s)." % [cl.name, by_id[face].name, why])
	else:
		dlog.add("changeling_tour", cl.id, "", {"why": why}, "%s walked every block in its own face (%s)." % [cl.name, why])

## Who a walker looks like tonight: itself, or the Changeling's stolen face. On its own block the
## Changeling walks as itself and puts the stolen face on as it leaves its street, so its
## neighbours can see it leave home (Michael, Dec 12). `block` is where it's seen; "" when the
## caller doesn't know (the stolen face).
func night_face_of(id: String, block: String = "") -> String:
	if id != changeling_id or changeling_face == "":
		return id
	if block != "" and by_id.has(id) and block == by_id[id].home_block:
		return id
	return changeling_face

## `o` met the Changeling in o's own face on `block` tonight (Michael, Dec 22). Certain, for the one who saw
## it: it knows a Changeling walks, and that a sighting of itself that night may be the Changeling's. One a
## night; `how` is "window" or "street".
func note_own_face(o, walker_id: String, block: String, how: String) -> void:
	for b in o.beliefs:
		if b.get("kind", "") == "own_face" and int(b.get("day", -1)) == day:
			return
	o.beliefs.append({"kind": "own_face", "who": o.id, "loc": "", "block": block, "day": day, "phase": C.NIGHT, "how": how, "really": walker_id})
	dlog.add("own_face", o.id, walker_id, {"block": block, "how": how}, "%s met the Changeling on %s in its own face." % [o.name, C.block_name(block)])

## Whether the Demon can't be seen out tonight: the Vindictus's, on the day a Minion was hanged (vindictus.gd).
func _settle_dark() -> void:
	# The Demon as it stands: living_with_role would find a hanged Vindictus before the Scion that took its place.
	var vi = demon()
	if vi == null or not vi.alive or vi.role != "vindictus":
		return
	var dark: Dictionary = C.role_def("vindictus").dark_tonight(self, vi)
	if dark.is_empty():
		return
	dark["demon"] = vi.id   # who was hidden, as another may be the Demon by the time anyone looks back
	dark_nights[day] = dark
	dlog.add("dark_night", vi.id, str(dark.hanged), dark.duplicate(), "%s can't be seen out tonight: %s was hanged today%s." % [vi.name, by_id[dark.hanged].name,
		", a Marked soul who registered as a Minion" if dark.marked else ", a Minion"])

func is_dark(night: int) -> bool:
	return dark_nights.has(night)

## Whether `id` was the Demon the Vindictus's rule hid that night: "let's hide only the demon" (Michael, Dec 29, in place of hiding everyone;
## it was too easy to confirm). Minions, good walkers and a Changeling's faces are seen as on any night.
func hidden_on(night: int, id: String) -> bool:
	return is_dark(night) and str(dark_nights[night].get("demon", demon_id)) == id

## The walkers a watcher could see that night (tonight unless told): not a Demon hidden then. For gifts that see (the Night Watch); one
## that learns without seeing (the Lamplighter, the Monitor) reads night_walkers (Michael, Dec 24).
func visible_walkers(night: int = day) -> Array:
	return night_walkers.filter(func(wk): return not hidden_on(night, str(wk["id"])))

func _night_sightings() -> void:
	player_vigil_seen = []
	# A hidden Demon: no glimpse of it, from a window or in the street, and nothing of it for the lookout. Nor does anyone take it to have
	# stayed in: that's seen only of people who did (below).
	for wk in visible_walkers():
		var wn = by_id[wk["id"]]
		var path: Array = wk.get("path", [wk["block"]])
		for o in living():
			if o == wn:
				continue
			# In a trance on the Confessor's summons, it remembers nothing of the night.
			if o.summoned_nights.has(day) and not _walked_on_own(o):
				continue
			# Where o would see it, before any draw. Where the Changeling wears o's own face, o meets itself
			# (Michael, Dec 22); on its own block it walks as itself, so o can see it leave home (Codex on #971).
			var where = ""
			var p_saw: float = 0.0
			if o.out_last_night and o.night_block in path:
				where = o.night_block
				p_saw = Tuning.Setup.NIGHT_SIGHTING_STREET_CHANCE
			elif not o.out_last_night and o.home_block in path:
				var is_mon: bool = (o.role == "monitor") or (o.is_evil() and evil_plan.get("bluffs", {}).get(o.id, "") == "monitor")
				if not is_mon and not (o.breath_doom_night == day and wn == demon()):
					where = o.home_block
					p_saw = Tuning.Setup.NIGHT_SIGHTING_WINDOW_CHANCE
			if where == "":
				continue
			var forgetful: bool = o.role == "confessor" and C.role_def("confessor").saw_nobody(o, day)
			if night_face_of(wn.id, where) == o.id:
				# On its watch, whether it meets its own face is the gift's to say, as that night's one report (Michael, Dec 28).
				# Evil knows its own Changeling when the Demon meets itself, and has nothing to tell (Michael, Jan 1).
				if forgetful or o.is_evil() or (o.role == "nightwatch" and o.out_last_night):
					continue
				# As likely as any glimpse, on a draw of its own, so nobody else's night moves with it.
				var fr := RandomNumberGenerator.new()
				fr.seed = hash([seed_value, "own_face", day, o.id])
				if fr.randf() < p_saw:
					note_own_face(o, wn.id, where, "street" if o.out_last_night else "window")
				continue
			var saw = chance(p_saw)
			if saw:
				# The face it shows where it's seen: its own on its own block (Michael, Dec 12).
				var shown = by_id[night_face_of(wn.id, where)]
				# The Confessor meets the one it calls; it doesn't glimpse them besides. Told as a sighting, the
				# summons looked like a lie to the one it named (playtest 84166). A Changeling in their face there
				# looks no different to it: it called them, and there they are.
				# One that forgot who came saw nobody at all that night (Michael, Jan 1; playtest 79944).
				if forgetful or (o.role == "confessor" and str(o.confessor_last) == shown.id and shown.summoned_nights.has(day)):
					continue
				# From home you see the street from your window; out, you see them in passing.
				var how = "street" if o.out_last_night else "window"
				var detail = "leaving_home" if (how == "window" and where == wn.home_block and shown == wn) else "street"
				var glimpse: Dictionary = {"kind": "saw", "who": shown.id, "loc": "", "block": where, "day": day, "phase": C.NIGHT, "how": how, "detail": detail}
				var seen_data: Dictionary = {"block": where}
				if shown != wn:
					seen_data["really"] = wn.id  # the grimoire's truth: a stolen face
					glimpse["really"] = wn.id  # so evil can tell its own Changeling from the real person (Michael, PR 896 review)
				o.beliefs.append(glimpse)
				dlog.add("night_sighting", o.id, shown.id, seen_data, "%s glimpsed %s on %s at night." % [o.name, shown.name, C.block_name(where)])
		# Someone killed out there that night was still seen leaving, as a neighbour would have seen them (Michael, Dec 29: "Yes, definitely";
		# playtest 90566: Jory, the Warden, was listed as unseen and looked like a liar). It replaces that part of the Dec 24 rule.
		if player_vigil != "" and C.vigil_sees_path(player_vigil, path, wn.home_block):
			player_vigil_seen.append(wn.id)
	# Neighbours at home sometimes notice each other going in for the night and not coming
	# out again: a (true, if weak) alibi for those who stayed in.
	for o in living():
		# A Monitor sees nothing from its window, nor does evil bluffing one (as above).
		if o.out_last_night or o.role == "monitor" or (o.is_evil() and evil_plan.get("bluffs", {}).get(o.id, "") == "monitor"):
			continue
		for m in living():
			if m != o and m.home_block == o.home_block and not m.out_last_night and chance(Tuning.Setup.NIGHT_NEIGHBOUR_ALIBI_CHANCE):
				o.beliefs.append({"kind": "stayed_in", "who": m.id, "loc": "", "block": m.home_block, "day": day, "phase": C.NIGHT, "how": "window"})
				dlog.add("night_alibi", o.id, m.id, {"block": m.home_block}, "%s saw %s go in for the night and not come out." % [o.name, m.name])
	# Evil's alibi lie for its Demon (Michael, Dec 12): a made-up one of these, where plausible.
	load("res://sim/evil.gd").alibi_lies(self, day)
	if player_vigil != "":
		dlog.add("player_vigil", "player", "", {"block": player_vigil, "seen": player_vigil_seen})

func _has_public_bond(a_id: String, b_id: String) -> bool:
	for rel in town_relationships:
		if a_id in rel.get("people", []) and b_id in rel.get("people", []):
			return true
	return false

func _shared_daytime_loc(a, b, check_day: int) -> bool:
	for ph in [C.MORNING, C.AFTERNOON, C.EVENING]:
		var la: String = str(a.history.get(time_key(check_day, ph), ""))
		var lb: String = str(b.history.get(time_key(check_day, ph), ""))
		if la != "" and la == lb and not la.begins_with("home:"):
			return true
	return false

func actor_fits_trace_truth(actor, tr: Dictionary) -> bool:
	match tr.get("trace_family", ""):
		"locations":
			var locs: Array = tr.get("locs", [])
			if actor.work in locs:
				return true
			return actor.haunts.any(func(h): return h in locs)
		"connection":
			var v_id: String = tr.get("victim", "")
			var v = by_id.get(v_id)
			if v == null:
				return false
			return actor.home_block == v.home_block or _has_public_bond(actor.id, v_id) or _shared_daytime_loc(actor, v, int(tr.get("day", day)))
	return false

func _loc_subsets_of_size(all_locs: Array, k: int) -> Array:
	var out: Array = []
	var m: int = all_locs.size()
	if k == 2:
		for i in range(m):
			for j in range(i + 1, m):
				out.append([all_locs[i], all_locs[j]])
	elif k == 3:
		for i in range(m):
			for j in range(i + 1, m):
				for r in range(j + 1, m):
					out.append([all_locs[i], all_locs[j], all_locs[r]])
	return out

func _is_subset_or_superset(a: Array, b: Array) -> bool:
	return a.all(func(x): return x in b) or b.all(func(x): return x in a)

func _build_locations_trace(actor, v, slot: int, used_keys: Dictionary, prev_loc_sets: Array) -> Dictionary:
	var all_locs: Array = C.LOCATIONS.keys()
	all_locs.sort()
	var actor_spots: Array = [actor.work] + actor.haunts
	var want_scent: bool = not chance(Tuning.Setup.TRACE_TOKEN_PROB)
	var k: int = 3 if want_scent else 2
	var candidates: Array = []
	for comb in _loc_subsets_of_size(all_locs, k):
		if not comb.any(func(l): return l in actor_spots):
			continue
		var tkey: String = "locations:" + ":".join(PackedStringArray(comb))
		if used_keys.has(tkey):
			continue
		candidates.append(comb)
	if candidates.is_empty():
		var alt_k: int = 2 if k == 3 else 3
		for comb in _loc_subsets_of_size(all_locs, alt_k):
			if comb.any(func(l): return l in actor_spots):
				candidates.append(comb)
	var non_subset: Array = candidates.filter(func(comb): return prev_loc_sets.all(func(prev): return not _is_subset_or_superset(comb, prev)))
	var pool: Array = non_subset if not non_subset.is_empty() else candidates
	var low_overlap: Array = pool.filter(func(comb): return prev_loc_sets.all(func(prev): return comb.filter(func(x): return x in prev).size() <= 1))
	if not low_overlap.is_empty():
		pool = low_overlap
	# Prefer candidates whose cast match count lands near ~70% of the town (6..8 of 10, 4..6 of 7).
	var target_lo: int = maxi(3, int(floor(npcs.size() * Tuning.Setup.TRACE_CAST_BAND_LO)))
	var target_hi: int = maxi(target_lo + 1, int(ceil(npcs.size() * Tuning.Setup.TRACE_CAST_BAND_HI)))
	var in_band: Array = pool.filter(func(comb):
		var cnt: int = npcs.filter(func(p): return p.work in comb or p.haunts.any(func(h): return h in comb)).size()
		return cnt >= target_lo and cnt <= target_hi)
	var chosen: Array = pick(in_band if not in_band.is_empty() else pool)
	var is_scent: bool = chosen.size() == 3
	var label: String = C.trace_scent_label(chosen) if is_scent else C.trace_token_label(chosen)
	var places: String = C.loc_list_or(chosen)
	var scene_prose: String
	var card_text: String
	if is_scent:
		scene_prose = "Near the body, a distinct scent of %s clings to the threshold; you smell that on folk who frequent %s." % [label, places]
		card_text = "At %s's scene: scent of %s (%s)." % [v.name, label, places]
	else:
		scene_prose = "Near the body, caught by the threshold, lies %s; folk carry those around %s." % [label, places]
		card_text = "At %s's scene: %s (%s)." % [v.name, label, places]
	return {
		"trace_family": "locations",
		"trace_subtype": "scent" if is_scent else "token",
		"trace_key": "locations:" + ":".join(PackedStringArray(chosen)),
		"trace_slot": slot,
		"scene_trace_count": 1,
		"day": day,
		"victim": v.id,
		"locs": chosen.duplicate(),
		"item_label": label,
		"scene_prose": scene_prose,
		"card_text": card_text,
		"actor": actor.id,
	}

func _build_connection_trace(actor, v, slot: int) -> Dictionary:
	return {
		"trace_family": "connection",
		"trace_subtype": "victim_tie",
		"trace_key": "connection:%s:%d" % [v.id, day],
		"trace_slot": slot,
		"scene_trace_count": 1,
		"day": day,
		"victim": v.id,
		"victim_block": v.home_block,
		"item_label": "two pewter cups and an unforced bolt",
		"scene_prose": "Near the body, two pewter cups sit by the hearth and the door-bolt was drawn from within, pointing to a %s neighbour, a bond with %s, or day-%d company." % [C.block_name(v.home_block), v.name, day],
		"card_text": "At %s's scene: unforced bolt & two cups (%s resident, bond, or D%d company)." % [v.name, C.block_name(v.home_block), day],
		"actor": actor.id,
	}

func build_actor_trace(actor, v, slot: int = 0) -> Dictionary:
	var used_keys = {}
	var seen_families = {}
	var prev_loc_sets: Array = []
	for prev in case_traces:
		used_keys[prev.get("trace_key", "")] = true
		seen_families[prev.get("trace_family", "")] = true
		if prev.get("trace_family", "") == "locations":
			prev_loc_sets.append(prev.get("locs", []))
	var family_options: Array = []
	var loc_w: float = Tuning.Setup.TRACE_LOCATIONS_BASE_WEIGHT * (Tuning.Setup.TRACE_FRESH_FAMILY_WEIGHT if not seen_families.has("locations") else 1.0)
	family_options.append({"family": "locations", "weight": loc_w})
	var conn_key: String = "connection:%s:%d" % [v.id, day]
	if not used_keys.has(conn_key) and (actor.home_block == v.home_block or _has_public_bond(actor.id, v.id) or _shared_daytime_loc(actor, v, day)):
		var c_w: float = Tuning.Setup.TRACE_CONNECTION_BASE_WEIGHT * (Tuning.Setup.TRACE_FRESH_FAMILY_WEIGHT if not seen_families.has("connection") else 1.0)
		if c_w > 0.0:
			family_options.append({"family": "connection", "weight": c_w})
	var total_w = 0.0
	for opt in family_options:
		total_w += float(opt.weight)
	var roll: float = rng.randf() * total_w
	var chosen_family: String = family_options[-1].family
	var acc = 0.0
	for opt in family_options:
		acc += float(opt.weight)
		if roll <= acc:
			chosen_family = opt.family
			break
	match chosen_family:
		"connection":
			return _build_connection_trace(actor, v, slot)
		_:
			return _build_locations_trace(actor, v, slot, used_keys, prev_loc_sets)

## The scene of a killing on night `nd` that came at once, beside a Demon whose victims die a night after its visit: the Maniac's, as
## anyone can tell, since that victim never woke silenced. {} when there was none.
func maniac_scene(nd: int) -> Dictionary:
	if demon() == null or not C.is_delayed_demon(demon().role):
		return {}
	for sid in scenes:
		if int(scenes[sid].get("day", -2)) == nd and int(scenes[sid].get("trace_day", nd)) == nd:
			return scenes[sid]
	return {}


## Who hunts tonight, asked here and nowhere else: an active Maniac (alive, unbroken, not under the Sexton's bell)
## hunts in the Demon's place; otherwise the Demon.
func night_killer():
	var maniac = living_with_role("maniac")
	if maniac != null and C.role_def("maniac").is_active_hunter(self, maniac):
		return maniac
	return demon()

## `by` and `trace_night`: a delayed death's scene, read from the visitor's walk on the visit
## night (the Breathstealer prototype); otherwise tonight's killer, tonight.
func _kill(v, by = null, trace_night: int = -1) -> void:
	v.alive = false
	v.death_day = day
	v.death_cause = "demon"
	v.loc = "dead"
	deaths_last_night.append(v.id)
	var killer = by if by != null else night_killer()
	var maniac_killed: bool = killer.role == "maniac"
	var tn: int = trace_night if trace_night >= 0 else day
	var ev_loc: String = killer.history.get(time_key(tn, C.EVENING), "home:" + killer.home_block)
	var true_block: String = loc_block(ev_loc)
	# The trace builders read `day` (the evening route, the day's haunts): the visit night's.
	var tonight: int = day
	day = tn
	var killer_trace: Dictionary = build_actor_trace(killer, v, 0)
	day = tonight
	# The day whose company and evening the trace describes, which a delayed death's scene
	# (dated by the death) must carry to the card (Codex on #804).
	killer_trace["trace_day"] = tn
	case_traces.append(killer_trace.duplicate(true))
	var traces: Array = [killer_trace]
	var passer_actor_id: String = ""
	var passers: Array = []
	if maniac_killed:
		var maniac_second_trace: Dictionary = build_actor_trace(killer, v, 1)
		case_traces.append(maniac_second_trace.duplicate(true))
		traces.append(maniac_second_trace)
	# A passer's trace is tonight's walk; a delayed death's scene speaks of the visit night,
	# whose walkers aren't kept, so it gets none (one crossing night per scene; Codex on #804).
	if tn == day:
		passers = night_walkers.filter(func(wk): return wk["id"] != killer.id and wk["id"] != v.id and v.home_block in wk.get("path", [wk["block"]]))
	if not passers.is_empty() and chance(Tuning.Setup.EXTRA_TRACE_CHANCE):
		var wk: Dictionary = pick(passers)
		var passer = by_id[wk["id"]]
		passer_actor_id = passer.id
		var passer_trace: Dictionary = build_actor_trace(passer, v, traces.size())
		case_traces.append(passer_trace.duplicate(true))
		if maniac_killed:
			# At a Maniac's scene too (Michael, Dec 24), so it can hold three, in any order: nothing gives the pair away.
			traces = shuffled(traces + [passer_trace])
		elif chance(0.5):
			traces = [passer_trace, killer_trace]
		else:
			traces = [killer_trace, passer_trace]
	for idx in range(traces.size()):
		traces[idx]["trace_slot"] = idx
		traces[idx]["scene_trace_count"] = traces.size()
		if idx >= 1:
			# The third's opening is Michael's (Dec 24): "And there's a third: ...".
			var opening: String = "A second detail catches your eye: " if idx == 1 else "And there's a third: "
			var ptxt: String = str(traces[idx].get("scene_prose", ""))
			if ptxt.begins_with("Near the body, "):
				traces[idx]["scene_prose"] = opening + ptxt.trim_prefix("Near the body, ")
			elif ptxt.begins_with("Near the body "):
				traces[idx]["scene_prose"] = opening + "you also notice " + ptxt.trim_prefix("Near the body ")
	var why = "Scene trace (%s / %s) generated from %s." % [killer_trace.trace_family, killer_trace.trace_subtype, killer.name]
	if passer_actor_id != "":
		why += " Extra trace added by passing night-walker %s." % by_id[passer_actor_id].name
	var sid = "scene_" + v.id
	scenes[sid] = {"name": "%s's cottage" % v.name, "block": v.home_block, "victim": v.id, "day": day,
		"trace_block": true_block, "trace_true": true, "trace_day": tn, "traces": traces, "trace": killer_trace,
		"passer_ids": passers.map(func(wk): return wk["id"]), "passer_trace_actor": passer_actor_id,
		"why": why, "searched": false}
	dlog.add("kill", demon_id, v.id, {"role": v.role, "scene": sid, "trace_family": killer_trace.trace_family,
		"trace_subtype": killer_trace.trace_subtype, "trace_key": killer_trace.trace_key,
		"trace_count": traces.size(), "passer_trace_actor": passer_actor_id, "trace_true": true}, why)
	public_event("demon_death", [v.id], "town")
	for n in npcs:
		if not n.alive:
			continue
		var listener = n.shadow if n.is_evil() else n
		if listener == null:
			continue
		Mind.ledger_hear(self, listener, "demon_death:" + v.id, [], 1.0, [], {"kind": "demon_death", "victim": v.id})

# ---------------------------------------------------------------- abilities

## Evil's team as it stood when a reading was taken, among the souls it reads (smarter evil 3.1; Codex
## on #1180): who was evil, who was the Demon, and their gifts. Evil knew its own team at that
## moment, so it can judge the reading later by it, though a curse has since turned or freed someone
## or a Scion has taken the Demon's place (FabricationCheck.believed_true, as_taken). A Magistrate
## reads at the day's nomination, before that day's hanging turned anyone.
func _note_team_then(n, entry: Dictionary) -> void:
	if evil_plan.is_empty() or not (str(entry.get("role", "")) in ["seer", "dowser", "diviner", "archivist", "magistrate", "nightwatch", "confessor", "gainsayer"]):
		return
	var evil_ids: Array = []
	var roles: Dictionary = {}
	for id in Gifts.subjects(entry):
		if not by_id.has(id):
			continue
		var o = by_id[id]
		roles[id] = str(o.role)
		var ev: bool = o.is_evil()
		if ev and str(entry["role"]) == "magistrate" and bool(o.turned) and int(o.turned_day) >= day:
			ev = false
		if ev:
			evil_ids.append(id)
	# Kept in evil's plan, not on the reading: evil's knowledge, not the reader's.
	if not evil_plan.has("team_then"):
		evil_plan["team_then"] = {}
	var note: Dictionary = {"evil": evil_ids, "demon": demon_id, "roles": roles}
	# What evil knows of its own that night, to hold a watch's list or a Confessor's place against
	# (FabricationCheck.keep_true; Michael, Dec 23).
	match str(entry["role"]):
		"nightwatch":
			note["faces"] = _evil_faces_on(str(entry.get("data", {}).get("block", "")))
		"confessor":
			var loc: String = str(entry.get("data", {}).get("loc", ""))
			note["ours_use_it"] = evil_team().any(func(o): return o.alive and loc != "" and (str(o.work) == loc or loc in o.haunts))
	evil_plan["team_then"][FabricationCheck.team_key(n.id, entry)] = note

## The faces evil's own showed on `block` tonight, as evil knows them: who of its team went there, and in
## whose face its Changeling did. One taken out by a Confessor's summons believes it stayed home,
## and one called aside on its own errand remembers only the errand (Codex on #1403).
func _evil_faces_on(block: String) -> Array:
	var out: Array = []
	# After its own Minion's hanging, evil knows a sound watch couldn't see its Demon. It isn't told of a night a Marked
	# soul's hanging brought, and takes the Demon's absence for a wrong report.
	var dark: bool = load("res://sim/evil.gd").knows_dark(self, day)
	for wk in night_walkers:
		if not by_id.has(wk["id"]) or not by_id[wk["id"]].is_evil() or (dark and hidden_on(day, wk["id"])):
			continue
		if str(wk.get("why", "")).begins_with("summoned by the Confessor"):
			continue
		if block in wk.get("own_path", wk.get("path", [wk["block"]])):
			out.append(night_face_of(wk["id"], block))
	return out

## Record a gift result in an NPC's info log (and the dev log). quiet: not a reading to
## pass on (the knell is public anyway).
func _add_info(n, entry: Dictionary, quiet: bool = false) -> void:
	entry["day"] = day
	entry["role"] = n.role
	entry["shared"] = quiet
	if not entry.has("true"):
		entry["true"] = true
	if n.gift_broken() and entry.get("why", "") == "":
		entry["why"] = ("poisoned" if (n.poisoned or n.omen_poisoned_day >= 0) else "delusional")
	if not entry["true"]:
		entry["why"] = false_reading_reason(entry)
	if phase != C.NIGHT:
		entry["phase"] = phase
	_note_team_then(n, entry)
	n.info_log.append(entry)
	AbilityLog.note_reading(self, n, entry)
	dlog.add("info", n.id, "", entry, "%s (%s) learns: %s%s" % [n.name, n.role, entry["text"],
		"" if entry["true"] else "  [FALSE: %s]" % false_reading_reason(entry)])

## Diagnostic provenance only: never infer a cause from today's role/health for an
## old reading. Keep explicit causes; identify a known fabricated relay or be honest
## that the producing path failed to record its cause.
static func false_reading_reason(entry: Dictionary) -> String:
	var recorded = str(entry.get("why", "")).strip_edges()
	if recorded != "" and recorded != "?": return recorded
	if entry.get("fake", false): return "evil fabrication"
	var rdef_fr = C.role_def(entry.get("role", ""))
	if rdef_fr != null and rdef_fr.shape == "ROLE_AT_SITE" and rdef_fr.site_mode == "hearth_relay":
		var item: Dictionary = entry.get("data", {}).get("item", {})
		var inner: Dictionary = item.get("entry", {})
		if inner.get("fake", false):
			return "evil fabrication relayed from the dead: " + false_reading_reason(inner)
		if item.get("lie", false): return "evil fabrication relayed from the dead"
	return "fallback: false reading; cause was not recorded"

## Arbitrary result for a broken gift: any value in range other than the true one.
func _other_than(true_v: int, lo: int, hi: int) -> int:
	var opts: Array = range(lo, hi + 1).filter(func(x): return x != true_v)
	return pick(opts) if not opts.is_empty() else true_v

## Fabricated/impaired Surveyor counts favor ordinary layouts, retaining tails.
func surveyor_result(exclude: int = -1) -> int:
	var options: Array = []
	for count in range(1, C.BLOCKS.size() + 1):
		if count == exclude:
			continue
		for _i in range(12 if count in [2, 3] else 1):
			options.append(count)
	return pick(options)

func _receive_info(n, watch_block: String, medium_t: String = "", lamp = null, confessor_t: String = "") -> void:
	var r: String = n.role
	var first = day == 0
	if C.ROLES[r].get("first_night", false) and not first:
		return
	if C.ROLES[r].get("day", false):
		return
	var broken: bool = n.gift_broken()
	var entry = {}
	var rdef = C.role_def(r)
	if rdef == null:
		return
	entry = rdef.generate_reading(self, n, {"watch_block": watch_block, "medium_t": medium_t, "lamp": lamp, "confessor_t": confessor_t, "confessor_loc": confessor_loc}, Mind)
	if entry.is_empty():
		return
	var s_read: Dictionary = ScriptedCase.reading(self, n)
	if not s_read.is_empty():
		entry = ScriptedCase.overlay(self, r, entry, s_read)
	if broken:
		entry["why"] = "%s" % ("poisoned" if (n.poisoned or n.omen_poisoned_day >= 0) else "delusional")
	_add_info(n, entry)

static func _secret_phrase(k: String) -> String:
	match k:
		"delusional":
			return "Delusional, their gift a fancy"
		"marked":
			return "Marked, and may read as evil"
		# Michael's (Nov 21, docs/design/burdens_wording.md).
		"unrequited":
			return "Unrequited, and walks out at night for love"
		"ill_omened":
			return "Ill-Omened, and their hanging would bring a cost"
	return k

## Whom someone trusts and suspects most. Evil keep their team close and point at their
## scapegoat (or whoever threatens them).
func _psych_read(subj) -> Dictionary:
	var others: Array = living().filter(func(m): return m != subj)
	var trusts = ""
	var suspects = ""
	if subj.is_evil():
		var mates: Array = others.filter(func(m): return m.is_evil())
		if not mates.is_empty() and chance(Tuning.Setup.PSYCH_EVIL_TEAMMATE_TRUST_PROB):
			trusts = pick(mates).id
		var sg: String = Evil.EvilFrames.push_target(self, false, subj.id)
		if sg != "" and by_id[sg].alive and sg != subj.id:
			suspects = sg
	if trusts == "":
		var bt = -1.0
		for m in others:
			var t: float = subj.npc_trust.get(m.id, 0.5)
			if t > bt:
				bt = t
				trusts = m.id
	if suspects == "":
		var bsu = -1.0
		for m in others:
			if subj.is_evil() and m.is_evil():
				continue
			var su: float = Mind.susp(subj, m.id)
			if su > bsu and m.id != trusts:
				bsu = su
				suspects = m.id
	if trusts == "":
		trusts = pick(others).id
	if suspects == "":
		suspects = pick(others.filter(func(m): return m.id != trusts)).id if others.size() > 1 else trusts
	return {"trusts": trusts, "suspects": suspects}

## What the Medium hears from the dead: something they knew and never said in public.
## Priority: unshared readings, then night sightings they kept to themselves, then their
## strongest suspicion; else where they were their last night. The evil dead give what
## their cover story would have said.
func _medium_item(m, dead, broken: bool) -> Dictionary:
	return C.role_def("medium").medium_item(self, m, dead, broken, Mind)

func _medium_text(dead, it: Dictionary) -> String:
	return C.role_def("medium").medium_text(self, dead, it)

# ---------------------------------------------------------------- day gifts

## Gifts that work in the daytime: the Dowser reads a crowd; the Breathstealer silences;
## the Revenant hides a totem.
func _morning_coroner_gifts() -> void:
	var ex_def = C.role_def("coroner")
	if ex_def == null:
		return
	var fired = false
	var holder = living_with_role("coroner")
	if holder != null:
		fired = ex_def.run_morning_gift(self, holder) or fired
	for n in evil_team():
		fired = ex_def.run_morning_bluff(self, n) or fired
	if fired:
		Mind.update_from_own_info(self)

func _day_gifts() -> void:
	for role_id in ["dowser", "diviner", "breathstealer", "revenant"] + C.DAY_DEMONS:
		var holder = living_with_role(role_id)
		if holder != null:
			C.role_def(role_id).run_day_gift(self, holder, Mind, Evil)
	# A Gainsayer's kept fact, told once a reason has come up (docs/roles/gainsayer.md; Michael, Dec 24).
	load("res://sim/roles/gainsayer.gd").check_all(self)
	if day >= 1:
		Evil.make_day_fake_info(self)
		Mind.update_from_own_info(self)

## The player searches a location: a hidden totem is found and destroyed. Returns the
## totem (with "freed": id of anyone released from the curse), or {}.
func find_totem(l: String) -> Dictionary:
	if totem.is_empty() or totem["loc"] != l:
		return {}
	var t = totem.duplicate()
	totem = {}
	dlog.add("totem_found", "player", t["owner"], t, "The Demonologist finds and burns the totem at %s." % C.loc_name(l))
	totem_burned_day = day
	var freed = free_turned()
	t["freed"] = freed
	return t
