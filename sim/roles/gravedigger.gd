## Gravedigger role definition and simulation hooks.
##
## Shape: ROLE_IN_GROUP ({executed, role}) — each night after an execution, learns the
## true role of the executed (a Marked executed townsfolk reads as an evil role 30% of the time).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "gravedigger"
	display_name = "Gravedigger"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "evil_id", "role_id", "targeted_role_id", "execution"]
	desc = "Each night after an execution, learns the true role of the executed."
	shape = "ROLE_IN_GROUP"
	reads_the_dead = true
	names_a_gift = true
	role_group_key = "executed"
	role_target_pool = "any"
	marked_registers = true
	requires_execution = true


## The Gravedigger's gift reads the hanged, so it is at its best when someone is hanged every
## day. A good Gravedigger always leans a little toward a hanging, as a hidden motive (Michael,
## Nov 17 and Nov 21): logged with its reason, never said. These are real people, so the lean
## is small. It doesn't depend on whether the gift is broken, which the Gravedigger can't know.
func _wants_a_hanging(n) -> bool:
	return n.role == "gravedigger" and not n.is_evil()


func nomination_lean(_w, n) -> float:
	return Tuning.Roles.GRAVEDIGGER.hanging_lean if _wants_a_hanging(n) else 0.0


func score_vote_reluctance(_w, v, _nominee: String, _base: float, _panic: float, parts: Dictionary) -> void:
	if _wants_a_hanging(v):
		parts["gravedigger_wants_hanging"] = Tuning.Roles.GRAVEDIGGER.hanging_lean


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	return "Hanged %s = %s" % [nm.call(d.get("executed", "")), content().role_name(d.get("role", ""))]


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	if w.executed_today == "":
		return {}
	var broken: bool = n.gift_broken()
	var C = content()
	var ex = w.by_id[w.executed_today]
	var role: String = ex.role
	var entry: Dictionary = {}
	var st = w.storyteller
	var marked_reg: bool = false
	if ex.secret_mod == "marked":
		# The Storyteller's call (Phase 2): the judge's rate under a neutral lean.
		var reg: bool = st.marked_check(w, n, ex, "evil", Tuning.Roles.GRAVEDIGGER.marked_evil_chance) if st != null else w.chance(Tuning.Roles.GRAVEDIGGER.marked_evil_chance)
		if reg:
			marked_reg = true
			var evil_roles: Array = demon_roles(w, ex) + w.case_script.minions
			# Leaning evil, a Minion role that's really in play fits what the town may know.
			role = st.choose(w, "gravedigger_marked_role", evil_roles, func(r): return 1.0 if r in minion_roles_in_play(w) else 0.0,
				{"for": n.id, "subject": ex.id}) if st != null else w.pick(evil_roles)
			entry["why"] = "a Marked soul reads as evil"
	if broken:
		var pool: Array = (w.case_script.town + w.case_script.minions).filter(func(x): return x != ex.role and x != "hearthwitch")
		if pool.is_empty():
			pool = (w.case_script.town + w.case_script.minions + demon_roles(w, ex)).filter(func(x): return x != ex.role)
		# One the town saw proven good never reads as evil (Michael, Dec 11): the pool and the options
		# keep to good roles.
		if never_reads_evil(w, ex):
			pool = pool.filter(func(x): return not (x in w.case_script.minions or x in w.case_script.demons))
			if pool.is_empty():
				pool = w.case_script.town.filter(func(x): return x != ex.role)
		# A Martyr who died in someone's place reads as the Martyr, mostly, even to a broken gift
		# (Michael, Dec 11); else a wrong, good role.
		if proven_martyr(ex) and not martyr_reads_wrong(w, n, ex):
			role = str(ex.role)
		# Off: the old draw among every other role (Steward A18, Michael Dec 7).
		elif st != null and st.is_active():
			var opts: Dictionary = good_only(w, ex, mistaken_options(w, ex)) if never_reads_evil(w, ex) else mistaken_options(w, ex)
			var pick = st.choose_mistaken(w, "gravedigger_mistaken", opts.plausible, opts.arbitrary, {"for": n.id, "subject": ex.id})
			role = str(pick) if pick != null else w.pick(pool)
			st.note_reading(w, st.broken_cause(n), n, [ex.id], role, ex.role)
		else:
			role = w.pick(pool)
	elif marked_reg and st != null:
		# Kept for the reveal only when the reading heard is the Marked one (Codex on #799).
		st.note_reading(w, "marked", n, [ex.id], role, ex.role)
	entry["data"] = {"executed": ex.id, "role": role}
	entry["true"] = role == ex.role
	entry["text"] = "I learned that %s, whom we hanged, was the %s" % [ex.name, C.role_name(role)]
	return entry


## The Demon roles a hanged `ex` can be read as, when they weren't the Demon: the script's, but only where a Scion could have risen after them, being
## on the script with five or more alive before the hanging. Otherwise the game would be over, so everyone could tell the reading was wrong (Michael,
## Dec 28; docs/roles/gravedigger.md, Part 3, row 1).
static func demon_roles(w, ex) -> Array:
	if not "scion" in w.case_script.minions:
		return []
	# Alive before the hanging: those alive now, whoever was hanged, and anyone killed since. Every kill comes after that day's hanging, a Hexer's too
	# (Codex on #1657).
	var alive: int = w.npcs.filter(func(m): return m.alive or m == ex or (int(m.death_day) == int(ex.death_day) and str(m.death_cause) == "demon")).size()
	return w.case_script.demons if alive >= 5 else []


## The Minion roles dealt this case.
static func minion_roles_in_play(w) -> Array:
	return w.npcs.filter(func(m): return m.id in w.initial_minion_ids).map(func(m): return str(m.role))


## A mistaken reading of the hanged `ex` (Michael, Dec 6). Plausible: for a hanged evil soul,
## the good role it claimed or was to bluff (what evil's world says); for a good soul, the Minion a reading
## the town heard has already tied to them (Michael, Dec 28), else a
## plausible Minion: on the script, rarely the Revenant, never the Changeling once the lack of
## odd night sightings has likely ruled it out, never a Breathstealer that isn't in play (its
## silences would be missing). Arbitrary, wrong but not wildly so: another evil role for an
## evil soul (the wrong Minion, or the Demon where a Scion could have risen: demon_roles); for a good one, a good role that makes
## them look like they lied for good reasons (good_liar_roles), else a Minion, the Revenant among them. Never the true role.
static func mistaken_options(w, ex) -> Dictionary:
	var sc = w.case_script
	var truth: String = str(ex.role)
	var in_play: Array = minion_roles_in_play(w)
	var ok := func(r): return r != truth and r != "hearthwitch" and (r != "breathstealer" or "breathstealer" in in_play)
	var plausible: Array = []
	var arbitrary: Array = []
	if ex.id in w.initial_evil_ids:
		var claim: String = str(ex.claimed_role)
		if claim == "" or claim == "none":
			claim = str(w.evil_plan.get("bluffs", {}).get(ex.id, ""))
		if claim != "" and claim in sc.town and ok.call(claim):
			plausible.append(claim)
		for r in sc.minions + demon_roles(w, ex):
			if ok.call(r) and not r in arbitrary:
				arbitrary.append(r)
	else:
		for r in sc.minions:
			if not ok.call(r):
				continue
			if r == "changeling" and w.day >= Tuning.Storyteller.CHANGELING_IMPLAUSIBLE_FROM_DAY:
				continue
			if r != "revenant":
				plausible.append(r)
		var tied: Array = load("res://sim/false_minion.gd").tied_before_town(w, ex.id).filter(ok)
		if not tied.is_empty():
			plausible = [tied[0]]
		arbitrary = good_liar_roles(w, ex).filter(ok)
		if arbitrary.is_empty():
			arbitrary = plausible + (["revenant"] if tied.is_empty() and "revenant" in sc.minions else [])
	return {"plausible": plausible, "arbitrary": arbitrary}


## The good roles a broken reading may give a hanged good person, so that they seem to have lied for good reasons (Michael, Dec 28;
## docs/roles/gravedigger.md): "if they've already claimed a low-value role, show a higher-value one, preferring unclaimed. If they've claimed a
## high value role, show the Veteran (or later, some other 'wants to be targeted' role)". One who claimed nothing shows a valuable gift nobody
## has claimed, as if kept back. Valuable is what a good person would hide from the Demon (SafetyLie.worth_hiding). [] if none fits.
static func good_liar_roles(w, ex) -> Array:
	var worth: Callable = load("res://sim/safety_lie.gd").worth_hiding
	var others: Array = w.standing_claims().filter(func(pc): return str(pc.who) != ex.id)
	var claimed: String = str(ex.claimed_role) if ex.claim_public else ""
	if claimed != "" and worth.call(claimed):
		var living: bool = others.any(func(pc): return str(pc.role) == "veteran" and w.by_id.has(pc.who) and w.by_id[pc.who].alive)
		return ["veteran"] if "veteran" in w.case_script.town and str(ex.role) != "veteran" and not living else []
	var valuable: Array = w.case_script.town.filter(func(r): return worth.call(r) and r != str(ex.role) and r != "gravedigger")   # its reader knows who has that one
	var free: Array = valuable.filter(func(r): return not others.any(func(pc): return str(pc.role) == r))
	return free if claimed == "" or not free.is_empty() else valuable


## Whether `ex` must never read as evil to a mistaken or lying reader (Michael, Dec 11): killed by
## the Demon (it doesn't kill its own), or proven good before the town by a Martyr's save,
## the Martyr itself among them.
static func never_reads_evil(w, ex) -> bool:
	return str(ex.death_cause) in ["demon", "martyr"] or w.proven_good(ex.id)


## A Martyr who died in someone's place: proven before the whole town.
static func proven_martyr(ex) -> bool:
	return str(ex.role) == "martyr" and str(ex.death_cause) == "martyr"


## Whether a broken reader reads a proven Martyr wrongly: MARTYR_BROKEN_WRONG under a neutral or
## good lean (the Storyteller's draw, kept for the reveal), or the Storyteller off (the world's own);
## never under an evil lean, and no draw then (Michael, Dec 11).
static func martyr_reads_wrong(w, reader, ex) -> bool:
	var p: float = Tuning.Storyteller.MARTYR_BROKEN_WRONG
	var st = w.storyteller
	if st == null or not st.is_active():
		return w.chance(p)
	if st.lean == st.EVIL:
		return false
	return st.choose_chance(w, "martyr_broken_wrong", p, true, {"for": reader.id, "subject": ex.id}, false, true, p)


## `opts` (mistaken_options) without an evil role, with the script's other good roles to fall back
## on when none is left: for one who must never read as evil.
static func good_only(w, ex, opts: Dictionary) -> Dictionary:
	var evil: Array = w.case_script.minions + w.case_script.demons
	var plaus: Array = opts.plausible.filter(func(r): return not (r in evil))
	var arb: Array = opts.arbitrary.filter(func(r): return not (r in evil))
	if plaus.is_empty() and arb.is_empty():
		arb = w.case_script.town.filter(func(r): return r != str(ex.role) and r != "hearthwitch")
	return {"plausible": plaus, "arbitrary": arb}


## How sure the town was that `id` was evil, from the vote that hanged them: 0 at a bare
## majority of the votes cast, 1 at unanimity. Votes are public, so evil can read them.
static func town_certainty(w, id: String) -> float:
	for i in range(w.executions.size() - 1, -1, -1):
		var ex: Dictionary = w.executions[i]
		if str(ex.get("id", "")) != id:
			continue
		# The player always votes (World.vote_pending): player_yes false is a no.
		var player_yes: bool = bool(ex.get("player_yes", false))
		var yes: int = ex.get("yes", []).size() + (1 if player_yes else 0)
		var no: int = ex.get("no", []).filter(func(v): return v != id).size() + (0 if player_yes else 1)
		if yes + no <= 0:
			return 0.5
		return clampf((float(yes) / float(yes + no) - 0.5) * 2.0, 0.0, 1.0)
	return 0.5


## The good roles evil could guess for someone hanged: nobody it knows of has claimed them, alive or dead, and no teammate means to (Michael,
## Dec 28). Any but its own, if that leaves none.
static func _unclaimed_gifts(w, n, plan: Dictionary) -> Array:
	var Evil = load("res://sim/evil.gd")
	var town: Array = w.case_script.town.filter(func(r): return r != "gravedigger")
	var taken: Array = plan.get("bluffs", {}).values() + w.npcs.filter(func(m): return not m.is_evil()).map(func(m): return Evil.known_role(n, m)) \
		+ w.standing_claims().map(func(pc): return str(pc["role"]))
	var free: Array = town.filter(func(r): return not r in taken)
	return free if not free.is_empty() else (town if not town.is_empty() else w.case_script.town)


func generate_bluff_reading(w, _n, plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	if w.executed_today == "":
		return {}
	var C = content()
	var ex = w.by_id[w.executed_today]
	var role = ""
	var why = ""
	# A hanged teammate: blending in or disruption (Michael, Nov 18; Evil.blend_chance).
	# Blending names the teammate's true role, as an honest Gravedigger would; disruption
	# covers its false claim. A hanged good soul keeps the frame roll below.
	if ex.is_evil():
		var Evil = load("res://sim/evil.gd")
		var first: bool = not _n.info_log.any(func(e): return e.get("fake", false) and e.get("role", "") == "gravedigger")
		if w.chance(Evil.blend_chance(w, _n, first)):
			role = ex.role
			why = "named their hanged fellow evil %s as the %s, to pass as an honest Gravedigger" % [ex.id, content().role_name(role)]
		else:
			role = plan["bluffs"][ex.id]
			why = "covered for their hanged fellow evil as the %s they had claimed" % content().role_name(role)
	elif proven_martyr(ex):
		# A Martyr who died in someone's place: every evil reader names it truly (Michael, Dec 11).
		role = str(ex.role)
		why = "named the hanged %s the Martyr, as the whole town saw" % ex.id
	else:
		# What the town believed of them, from the vote that hanged them (public).
		var sure: float = town_certainty(w, ex.id)
		var conf: float = _n.traits.get("confidence", 0.5)
		var p_frame: float = clampf(Tuning.Evil.GRAVEDIGGER_FRAME_BASE + Tuning.Evil.GRAVEDIGGER_FRAME_CONF * conf + Tuning.Evil.GRAVEDIGGER_FRAME_SURE * sure, 0.0, 1.0)
		# No frame on one the town saw proven good (Michael, Dec 11): it would give the lie away.
		if not w.case_script.minions.is_empty() and not never_reads_evil(w, ex) and w.decision_roll(_n, "gravedigger_frame", p_frame, {"town_certainty": sure, "confidence": conf}, ex.id):
			# The Minion a reading has already tied to them, if any; rarely the Changeling (Michael, Dec 28). "" when only that was left.
			role = load("res://sim/false_minion.gd").for_hanged(w, _n, ex, w.day)
		if role != "":
			why = "named %s, hanged and good, as a Minion" % ex.id
		elif _claim_known(_n, ex) != "":
			role = _claim_known(_n, ex)
			why = "confirmed the hanged %s's true claim, to seem honest" % ex.id
		else:
			role = w.pick(_unclaimed_gifts(w, _n, plan))
			why = "guessed a good gift nobody has claimed for the hanged %s" % ex.id
	var entry: Dictionary = {
		"data": {"executed": ex.id, "role": role},
		"text": "I learned that %s, whom we hanged, was the %s" % [ex.name, C.role_name(role)],
	}
	return {"entry": entry, "why": why}


func fake_medium_reading(w, _n, dd, _s: String, _sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	# Whoever was hanged on the day this reading is about, never someone hanged later, after the Gravedigger had died
	# (Michael, Dec 27; playtest 54667). Evil._untold_night picks the day.
	var hanged: Array = w.npcs.filter(func(x): return not x.alive and x.death_cause == "executed" and int(x.death_day) == int(e.get("day", -1)) and x != dd)
	if hanged.is_empty():
		return {}
	var C = content()
	var ex = hanged[0]
	var rl = ""
	if ex.is_evil():
		rl = w.evil_plan["bluffs"].get(ex.id, "")  # a hanged teammate was who they claimed
		if rl == "":
			return {}
	else:
		# A good hanged soul "was a minion", chosen as a bluffed Gravedigger chooses (Michael, Dec 28): sometimes one that isn't even in the game.
		rl = load("res://sim/false_minion.gd").for_hanged(w, _n, ex, int(e.get("day", w.day)))
		if rl == "":
			return {}
	e["data"] = {"executed": ex.id, "role": rl}
	e["text"] = "I learned that %s, whom we hanged, was the %s" % [ex.name, C.role_name(rl)]
	return {"entry": e, "why": "made up a reading from the late Gravedigger %s that %s was the %s" % [dd.id, ex.id, content().role_name(rl)], "frames": not ex.is_evil()}


## The gift the hanged claimed, as evil `n` knows of it: before the town, or to evil in private. Never one they told only the player: "what the player knows should never directly affect NPC-to-NPC interactions" (Michael, Dec 31).
static func _claim_known(n, ex) -> String:
	var role: String = load("res://sim/evil.gd").known_role(n if n != null and n.is_evil() else null, ex)
	return "" if role == "none" else role


## Another role for the hanged: their own claim, or a good role on the script
## (FabricationCheck: a better lie).
func bluff_alternatives(w, _n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var ex_id: String = str(d.get("executed", ""))
	if not w.by_id.has(ex_id):
		return []
	var ex = w.by_id[ex_id]
	var cur: String = str(d.get("role", ""))
	var roles: Array = []
	var own: String = _claim_known(_n, ex)
	if own != "" and own != cur:
		roles.append(own)
	for r in _unclaimed_gifts(w, _n, _plan):
		if r != cur and not (r in roles):
			roles.append(r)
	var out: Array = []
	for r in roles:
		out.append({"entry": {"data": {"executed": ex_id, "role": r}, "text": "I learned that %s, whom we hanged, was the %s" % [ex.name, content().role_name(r)]},
			"why": ("confirms %s's own claim, %s" if r == own else "names %s the %s") % [ex_id, r]})
	# Their own claim first, if they made one; then a few good roles.
	var claim: Array = out.slice(0, 1) if (own != "" and own != cur) else []
	return claim + cap_alternatives(w, out.slice(claim.size()), 6 - claim.size())
