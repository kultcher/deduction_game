## Evil team AI: shared plan, bluffs, scapegoat framing, poison and kill choices,
## fabricated info, and evil behaviour in votes and conversations.
## Every decision is logged with its reasoning.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Gifts = preload("res://sim/gifts.gd")
const FabricationCheck = preload("res://sim/fabrication_check.gd")
const Burdens = preload("res://sim/burdens.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const HeardRecords = preload("res://sim/heard_records.gd")
const InventedSightings = preload("res://sim/invented_sightings.gd")
const Teamwork = preload("res://sim/evil_teamwork.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")

static func say(n, text: String) -> Dictionary:
	return {"speaker": n.id, "name": n.name, "text": text}

static func _say_voiced_pres(n, key: String, fallback: String, slots: Dictionary = {}) -> Dictionary:
	var mem: Dictionary = n.get("dialogue_memory", {}) if n is Dictionary else n.dialogue_memory
	var spoken: String = Dialogue.apply_tics(n.id, Dialogue.voice_line(n.id, key, fallback, slots), mem)
	return {"speaker": n.id, "name": n.name, "text": spoken, "statement": fallback}

static func is_teammate(w, n, id: String) -> bool:
	return id != n.id and w.by_id[id].is_evil()

## Living teammates of an evil member.
static func mates(w, n) -> Array:
	return w.evil_team().filter(func(m): return m != n)

## One teammate to lean on (minions look to the demon first), or null.
static func mate(w, n):
	var ms: Array = mates(w, n)
	if ms.is_empty():
		return null
	for m in ms:
		if m.id == w.demon_id:
			return m
	return ms[0]

## Whether this role's work takes it out at night.
static func _walks(role: String) -> bool:
	return bool(C.ROLES.get(role, {}).get("night_walk", false))

static func make_plan(w) -> Dictionary:
	var d = w.demon()
	var mood: String = w.pick(C.DEMON_MOODS)
	# Forced bluffs (custom games) first, so the Demon claims one; then info gifts, as before.
	var forced_b: Array = w.bluffs.filter(func(r): return w.case_script != null and r in w.case_script.forced_bluffs)
	var info_bluffs: Array = w.bluffs.filter(func(r): return r in C.INFO_ROLES and not (r in forced_b))
	var other_bluffs: Array = w.bluffs.filter(func(r): return not (r in C.INFO_ROLES) and not (r in forced_b))
	var ordered: Array = forced_b + info_bluffs + other_bluffs
	var bl = {d.id: ordered[0]}
	var k = 1
	for mid in w.minion_ids:
		bl[mid] = ordered[k % ordered.size()]
		k += 1
	# The Changeling's bluff is chosen as any Minion's, with no lean either way (Michael, Dec 12: this
	# replaces his Dec 10 preference for a gift that stays at home). Instead, when the pool holds
	# only one gift that walks at night, the Demon takes it most of the time (DEMON_LONE_WALK_BLUFF;
	# Michael, Dec 12), whichever gift it was dealt first; otherwise it takes the first gift that
	# stays at home. A forced bluff it was given first is kept.
	var walkers: Array = ordered.filter(func(r): return _walks(str(r)))
	if walkers.size() == 1 and not str(bl[d.id]) in forced_b:
		var walk: String = str(walkers[0])
		var had_d: String = str(bl[d.id])
		var want: String = walk
		if not w.chance(Tuning.Evil.DEMON_LONE_WALK_BLUFF):
			want = ""
			for r in ordered:
				if str(r) != walk:
					want = str(r)
					break
		if want != "" and want != had_d:
			for mid in w.minion_ids:
				if str(bl[mid]) == want:
					bl[mid] = had_d
			bl[d.id] = want
			if want == walk:
				w.dlog.think(d.id, "bluff", "The only gift in the pool that walks at night: the Demon bluffs the %s, not the %s." % [C.role_name(walk), C.role_name(had_d)], {"bluff": walk, "was": had_d})
			else:
				w.dlog.think(d.id, "bluff", "The only gift in the pool that walks at night would be too plain: the Demon bluffs the %s, not the %s." % [C.role_name(want), C.role_name(had_d)], {"bluff": want, "was": had_d})
	var plan = {
		"mood": mood,
		"scapegoat": "",       # the Minion frame (two frames, docs/design/two_frames.md)
		"demon_frame": "",     # the Demon frame
		"bluffs": bl,
		"failed": [],
		"caution": 0.0,        # after an unexplained failed kill: shy away from high-profile targets
		"fake_sightings": {},
		"daily_planter": "",
		"plants_today": 0,
		"planter_sighting": {},
		"spared": [],
		"vet_suspects": [],    # failed kills nobody visibly explained: maybe a Veteran
		"warden_suspects": [], # glimpsed at a door when a kill failed
		"poisoned": {},        # id -> the nights its own Poisoner poisoned them (Michael, Dec 20)
		"poison_keep": {},     # id -> {on, why, night}: a strong gift kept poisoned, not killed (Michael, Dec 20)
	}
	w.evil_plan = plan
	_pick_scapegoat(w, "initial plan")
	_pick_demon_frame(w, "initial plan")
	w.dlog.think(d.id, "evil_plan", "Demon temperament '%s'. Bluffs %s. Scapegoat %s. Demon frame %s." %
		[mood, str(plan["bluffs"]), plan["scapegoat"], plan["demon_frame"]], plan.duplicate(true))
	return plan

static func _pick_scapegoat(w, why: String) -> void:
	# Never the Demon frame, nor someone evil has called the Demon (two frames, section 5).
	var df: String = str(w.evil_plan.get("demon_frame", ""))
	var one: bool = EvilFrames.one_frame(w)
	var goods: Array = w.living_good().filter(func(g): return not proven_innocent(w, g.id) and g.id != df and (one or EvilFrames.called_as(w, g.id) != "demon"))
	if goods.is_empty():
		goods = w.living_good().filter(func(g): return not proven_innocent(w, g.id) and g.id != df)
	if goods.is_empty():
		# The Demon frame is the only good soul left that a frame can hold (Codex on #955): it
		# becomes the scapegoat, and there's no Demon frame until another is possible.
		if df != "" and w.by_id.has(df) and w.by_id[df].alive and not proven_innocent(w, df):
			var was_sg: String = str(w.evil_plan.get("scapegoat", ""))
			w.evil_plan["scapegoat"] = df
			w.evil_plan["demon_frame"] = ""
			_forget_frames(w, was_sg)
			w.dlog.think(w.demon_id, "scapegoat", "Evil makes %s, its Demon frame and the last good soul a frame can hold, its scapegoat (%s)." % [df, why])
			record_frames(w)
		return
	var best = null
	var best_s = -1.0
	for g in goods:
		var s: float = w.rng.randf()
		# Only what the demon itself knows (its own sightings, and whatever the team has pooled).
		for k in w.demon().intel:
			var it: Dictionary = w.demon().intel[k]
			if it["kind"] == "walker" and it["about"] == g.id:
				s += Tuning.Evil.SCAPEGOAT_WALKER_BONUS  # seen out at night: easier to frame
		if w.demon().npc_trust.get(g.id, 0.5) < Tuning.Evil.SCAPEGOAT_DISTRUST_CUTOFF:
			s += Tuning.Evil.SCAPEGOAT_DISTRUST_BONUS
		if g.claim_public and C.has_role_def(g.claimed_role) and C.role_def(g.claimed_role).hard_to_kill:
			s += Tuning.Evil.SCAPEGOAT_HARD_TO_KILL_BONUS  # claims a gift the demon can't kill through: better hanged
		if g.id == str(w.evil_plan.get("omen_holder", "")):
			s += Tuning.Evil.OMEN_KNOWN_SCAPEGOAT_BONUS  # a known Ill-Omened: hanging them poisons the town (Michael, Nov 22)
		if s > best_s:
			best_s = s
			best = g
	var was: String = str(w.evil_plan.get("scapegoat", ""))
	w.evil_plan["scapegoat"] = best.id
	# An empty slot (the first pick, or the frame the Revenant turned, which already forgot them)
	# has nothing to forget; "" would wipe the Demon frame's story too (Codex on #955).
	if was != "" and was != best.id:
		_forget_frames(w, was)
	w.dlog.think(w.demon_id, "scapegoat", "Evil picks %s as scapegoat (%s)." % [best.id, why])
	# Every new frame is recorded the moment it's picked, wherever the pick happens (a hanged
	# frame replaced that night, a frame the Revenant turned): Codex on #992.
	record_frames(w)

## The Demon frame (two frames; Michael, Dec 11-12): someone living and good, not proven innocent,
## not the scapegoat, and not someone evil has called a Minion by role. A claimed night walker
## (Lamplighter, Night Watch, Warden, Medium, Confessor) is preferred, as is someone evil has seen
## out at night, and the scores otherwise follow the scapegoat's. Drawn from its own seeded
## stream, so picking it leaves every other draw where it was. A scripted case that fixes only the
## scapegoat keeps one frame.
static func _pick_demon_frame(w, why: String) -> void:
	if EvilFrames.one_frame(w):
		return
	var sg: String = str(w.evil_plan.get("scapegoat", ""))
	var was: String = str(w.evil_plan.get("demon_frame", ""))
	var goods: Array = w.living_good().filter(func(g): return g.id != sg and not proven_innocent(w, g.id) and EvilFrames.called_as(w, g.id) != "minion")
	if goods.is_empty():
		w.evil_plan["demon_frame"] = ""
		return
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, "demon_frame", w.day, why])
	var best = null
	var best_s = -1.0
	for g in goods:
		var s: float = r.randf() + _demon_frame_lean(w, g)
		if w.demon().npc_trust.get(g.id, 0.5) < Tuning.Evil.SCAPEGOAT_DISTRUST_CUTOFF:
			s += Tuning.Evil.SCAPEGOAT_DISTRUST_BONUS
		if g.id == str(w.evil_plan.get("omen_holder", "")):
			s += Tuning.Evil.OMEN_KNOWN_SCAPEGOAT_BONUS  # a known Ill-Omened is a normal candidate (Michael, Dec 12)
		if s > best_s:
			best_s = s
			best = g
	w.evil_plan["demon_frame"] = best.id
	# An empty slot (the frame turned by the Revenant, which already forgot them) has nothing to
	# forget; "" would wipe the Minion frame's story too (Codex on #955).
	if was != "" and was != best.id:
		_forget_frames(w, was)
	w.dlog.think(w.demon_id, "scapegoat", "Evil picks %s as its Demon frame (%s)." % [best.id, why], {"demon_frame": best.id})
	record_frames(w)

## Spared suspicion, evil's half (docs/design/spared_suspicion.md; Michael, Dec 13): how many kill
## nights (nights the Demon killed someone) `g` has lived through since publicly claiming the gift
## they claim now, at most 2, or 0 if that gift isn't worth killing to the Demon
## (kill_claim_value). The more such nights a strong claimant survives, the more the town wonders
## why the Demon spares them, and the better a Demon frame they make.
static func spared_frame_nights(w, g) -> int:
	if not g.claim_public or kill_claim_value(w, g) <= 0.0:
		return 0
	var since: int = -1
	for pc in w.standing_claims():
		if str(pc.get("who", "")) == g.id and str(pc.get("role", "")) == g.claimed_role:
			since = int(pc.get("day", 0))
			break
	if since < 0:
		return 0
	var nights := {}
	for n in w.npcs:
		var dd: int = int(n.death_day)
		if not n.alive and str(n.death_cause) == "demon" and dd >= since and dd < w.day:
			nights[dd] = true
	return mini(nights.size(), 2)

## The morning lean toward `g` as the Demon frame (spared suspicion; Michael, Dec 13):
## SPARED_FRAME_LEAN x their worth on the kill list / 3.0 x the kill nights they've survived since
## claiming (spared_frame_nights). Nothing for one whose reading evil knows named the Demon
## (intel_threat): sparing them would leave the Demon's accuser alive.
static func spared_frame_lean(w, g) -> float:
	var d = w.demon()
	if d == null or intel_threat(d, g.id) > 0.0:
		return 0.0
	var nights: int = spared_frame_nights(w, g)
	if nights == 0:
		return 0.0
	return Tuning.Evil.SPARED_FRAME_LEAN * kill_claim_value(w, g) / 3.0 * nights

## What makes someone a likely Demon in evil's story: seen out at night by evil, and a claimed
## gift that takes them out at night (Michael, Dec 12: a real claimed night walker where possible).
static func _demon_frame_lean(w, g) -> float:
	var s := 0.0
	for m in w.evil_team():
		if not m.alive:
			continue
		for k in m.intel:
			if m.intel[k]["kind"] == "walker" and m.intel[k]["about"] == g.id:
				s += Tuning.Evil.SCAPEGOAT_WALKER_BONUS
				break
		if s > 0.0:
			break
	if g.claim_public and bool(C.ROLES.get(g.claimed_role, {}).get("night_walk", false)):
		s += Tuning.Evil.SCAPEGOAT_WALKER_BONUS
	return s

## Each morning (from day 2), evil reconsiders its two frames (docs/design/two_frames.md, section
## 5): ride the town's suspect rather than steer it. Score per living good candidate, per frame,
## as named parts:
##   momentum   the town's heat on them, plus how far evil's good selves suspect them;
##   fit        lies already told that point at them (those of that frame's kind, and "either"
##              ones), and being seen out at night;
##   walker     the Demon frame only: seen out by evil, or a claimed night walker (Michael, Dec 12);
##   dead_end   public clears;
##   keep       the current frame's switching cost (more if the team has accused them in
##              public: dropping them cold would look odd).
## Never the same person for both: someone who leads both takes the frame their told lies fit
## better (the Minion frame on a tie), and the other frame goes to the next best. Someone evil has
## called a Minion by role can't be the Demon frame, and the reverse.
static func review_scapegoat(w) -> void:
	_review_scapegoat(w)
	record_frames(w)

## The frames evil holds today, kept for the end-of-game reveal: evil_plan["frame_history"] =
## {day: [{"kind": "demon"|"minion", "id"}...]}, in the order they were held. Written after each
## morning review and again when a frame is replaced the same evening (Evil.on_proven_innocent);
## a replacement is added after the frame it replaced, never over it, so a soul framed only that
## morning keeps its record (Codex on #992). Nothing in the simulation reads it (Michael, Dec 12:
## the reveal shows each soul's last frame, the grimoire the full history). With one frame, only
## the Minion frame is kept.
static func record_frames(w) -> void:
	var fh: Dictionary = w.evil_plan.get("frame_history", {})
	var today: Array = fh.get(w.day, [])
	# While evil pushes its Revenant as the Minion frame, that is the Minion frame it holds (Michael, Dec 18).
	var rv: String = EvilFrames.revenant_frame(w)
	var held: Array = [["minion", rv if rv != "" else EvilFrames.frame(w, "minion")]]
	if not EvilFrames.one_frame(w):
		held.append(["demon", EvilFrames.frame(w, "demon")])
	for h in held:
		if h[1] == "":
			continue
		# Skip only a repeat of this soul's latest frame today: a move back to an earlier frame
		# (Minion, then Demon, then Minion) is a real change and is kept (Codex on #992).
		var latest: String = ""
		for e in today:
			if e.id == h[1]:
				latest = e.kind
		if latest != h[0]:
			today.append({"kind": h[0], "id": h[1]})
	fh[w.day] = today
	w.evil_plan["frame_history"] = fh

static func _review_scapegoat(w) -> void:
	ensure_scapegoat(w)
	var cur: String = w.evil_plan.get("scapegoat", "")
	if w.day < 2 or cur == "":
		return
	var two: bool = not EvilFrames.one_frame(w)
	var cur_d: String = str(w.evil_plan.get("demon_frame", "")) if two else ""
	var mt: Dictionary = _frame_scores(w, "minion", cur)
	var dt: Dictionary = _frame_scores(w, "demon", cur_d) if two else {}
	var best: String = _best_of(mt["raw"], "")
	var best_d: String = _best_of(dt.get("raw", {}), "") if two else ""
	if two and best != "" and best == best_d:
		# Leads both: the frame its told lies fit better keeps it (Minion on a tie).
		if float(dt["fits"].get(best, 0.0)) > float(mt["fits"].get(best, 0.0)):
			best = _best_of(mt["raw"], best_d)
		else:
			best_d = _best_of(dt["raw"], best)
	var table: Dictionary = mt["totals"]
	if best != "" and best != cur:
		w.evil_plan["scapegoat"] = best
		_forget_frames(w, cur)
		w.dlog.think(w.demon_id, "scapegoat", "Evil switches scapegoat %s -> %s (scores %s)." % [cur, best, str(table)], {"scores": table, "from": cur, "to": best})
	else:
		w.dlog.think(w.demon_id, "scapegoat", "Evil keeps scapegoat %s (scores %s)." % [cur, str(table)], {"scores": table})
	if not two:
		return
	# Never the scapegoat evil actually kept, including a fallback kept with no Minion candidate
	# (Codex on #955: a lone good soul under a told Seer "yes" can lead the Demon frame's table).
	var sg_now: String = str(w.evil_plan.get("scapegoat", ""))
	if best_d != "" and best_d == sg_now:
		best_d = _best_of(dt["raw"], sg_now)
	if best_d != "" and best_d != cur_d:
		w.evil_plan["demon_frame"] = best_d
		if cur_d != "":
			_forget_frames(w, cur_d)
		w.dlog.think(w.demon_id, "scapegoat", "Evil switches its Demon frame %s -> %s (scores %s)." % [cur_d, best_d, str(dt["totals"])], {"scores": dt["totals"], "from": cur_d, "to": best_d, "frame": "demon"})
	elif best_d == "" and cur_d != "" and cur_d == str(w.evil_plan.get("scapegoat", "")):
		_pick_demon_frame(w, "the Demon frame became the scapegoat")
	else:
		w.dlog.think(w.demon_id, "scapegoat", "Evil keeps its Demon frame %s (scores %s)." % [cur_d, str(dt["totals"])], {"scores": dt["totals"], "frame": "demon"})

## The highest-scoring id in `totals` other than `skip` ("" if none). Ties go to the first seen,
## in living order, as the single-scapegoat review did.
static func _best_of(totals: Dictionary, skip: String) -> String:
	var best := ""
	var best_s := -99.0
	for id in totals:
		if id == skip:
			continue
		if float(totals[id]) > best_s:
			best_s = float(totals[id])
			best = id
	return best

## One frame's morning scores (review_scapegoat): {"totals": {id: score}, "fits": {id: fit from
## told lies of this frame's kind}}. `kind` is "minion" (the scapegoat) or "demon".
static func _frame_scores(w, kind: String, cur: String) -> Dictionary:
	var team: Array = w.evil_team().filter(func(m): return m.alive)
	var table = {}
	var raw = {}
	var fits = {}
	var other_kind: String = "demon" if kind == "minion" else "minion"
	for g in w.living_good():
		# Proven innocent before the town: no frame can hold (Michael, playtest 73881, note 4).
		if proven_innocent(w, g.id):
			continue
		# Called the other kind by evil's own gift: this frame can't hold them (section 5).
		if not EvilFrames.one_frame(w) and EvilFrames.called_as(w, g.id) == other_kind:
			continue
		var parts = {"momentum": public_heat(w, g)}
		var sh_vals: Array = team.filter(func(m): return m.shadow != null).map(func(m): return clampf(m.shadow.suspicion.get(g.id, 0.1), 0.0, 1.5))
		if not sh_vals.is_empty():
			parts["momentum"] += Tuning.Evil.SCAPEGOAT_SHADOW_WEIGHT * sh_vals.reduce(func(a, b): return a + b) / sh_vals.size()
		var fit = 0.0
		var lie_fit = 0.0
		for m in team:
			for e in m.info_log:
				if e.get("fake", false) and e.get("shared", false) and g.id in Gifts.implicated(e) and not Gifts.withdrawn(e):
					var ek: String = EvilFrames.entry_frame_kind(e)
					if ek == kind or ek == "either":
						fit += Tuning.Evil.SCAPEGOAT_FAKE_INFO_FIT
					if ek == kind:
						lie_fit += Tuning.Evil.SCAPEGOAT_FAKE_INFO_FIT
			for k in m.intel:
				if m.intel[k]["kind"] == "walker" and m.intel[k]["about"] == g.id:
					fit += Tuning.Evil.SCAPEGOAT_WALKER_FIT
		parts["fit"] = minf(fit, Tuning.Evil.SCAPEGOAT_FIT_CAP)
		fits[g.id] = lie_fit
		if kind == "demon" and g.claim_public and bool(C.ROLES.get(g.claimed_role, {}).get("night_walk", false)):
			parts["walker"] = Tuning.Evil.SCAPEGOAT_WALKER_FIT  # a claimed night walker (Michael, Dec 12)
		if kind == "demon":
			var sp: float = spared_frame_lean(w, g)
			if sp > 0.0:
				parts["spared_claimant"] = sp
		var lean: float = _reading_lean(w, g.id, kind)
		if lean > 0.0:
			parts["readings"] = lean
		var clears = 0.0
		for e in w.public_log:
			if e["kind"] == "clear" and g.id in e["subjects"] and not e.get("data", {}).get(("demon" if kind == "minion" else "minion") + "_only", false):  # cleared of the other only
				clears += Tuning.Evil.SCAPEGOAT_CLEAR_PENALTY * pow(HEAT_FADE, w.day - e["day"])
		if clears > 0.0:
			parts["dead_end"] = -clears
		if g.id == str(w.evil_plan.get("omen_holder", "")):
			parts["omen_holder"] = Tuning.Evil.OMEN_KNOWN_SCAPEGOAT_BONUS  # a known Ill-Omened (Michael, Nov 22)
		var flop_cooloff: float = vote_cooloff(w, "", g.id)
		if flop_cooloff > 0.0:
			parts["failed_vote"] = -flop_cooloff
		if g.id == cur:
			var accused = w.public_log.filter(func(e): return e["kind"] == "accusation" and g.id in e["subjects"] and w.by_id.has(e["by"]) and w.by_id[e["by"]].is_evil()).size()
			parts["keep"] = Tuning.Evil.SCAPEGOAT_KEEP_BASE + Tuning.Evil.SCAPEGOAT_KEEP_PER_ACCUSATION * accused
		var total = 0.0
		for k in parts:
			total += parts[k]
		table[g.id] = snappedf(total, 0.01)
		raw[g.id] = total
	return {"totals": table, "raw": raw, "fits": fits}

## Choosing from readings (two frames, step 2; docs/design/two_frames.md, section 4): what the
## town has heard that could mean `id` for this frame. Each true reading of a good soul's that the
## town has heard (from them or relayed) that implicates `id`, of a gift that speaks to this frame's kind (or to either), adds
## FRAME_READING_LEAN, faded by the days since. Evil knows its own team, so a reading that holds
## one of them still points at the innocent beside them. It notices each reading on an Insight
## roll (the Demon's), drawn from its own seeded stream so no other draw moves.
static func _reading_lean(w, id: String, kind: String) -> float:
	var d = w.demon()
	var ins: float = clampf(float(d.traits.get("insight", 0.5)), 0.0, 1.0) if d != null else 0.5
	var lean := 0.0
	for t in w.npcs:
		if t.is_evil():
			continue
		for i in range(t.info_log.size()):
			var e: Dictionary = t.info_log[i]
			if e.get("fake", false) or not id in Gifts.implicated(e):
				continue
			# A Medium's copy of a dead soul's reading is that reading again: counted once, as the
			# original, at its own age (Codex on #972).
			var it: Dictionary = e.get("data", {}).get("item", {})
			if str(e.get("role", "")) == "medium" and str(it.get("type", "")) == "reading":
				continue
			# Heard by the town, whoever told it: its teller, a Medium, or a friend relaying it after
			# a death (which leaves the teller's own entry unshared). The "shared" flag isn't proof:
			# a Medium's retrieval sets it before anything is told (Codex on #972). A public
			# "reading" naming the same people since the reading was made is.
			if not _heard_publicly(w, t.id, e):
				continue
			var ek: String = EvilFrames.entry_frame_kind(e)
			if ek != kind and ek != "either":
				continue
			var r := RandomNumberGenerator.new()
			r.seed = hash([w.seed_value, "frame_reading", w.day, t.id, i, kind])
			if r.randf() >= ins:
				continue
			lean += Tuning.Evil.FRAME_READING_LEAN * pow(HEAT_FADE, maxi(0, w.day - int(e.get("day", w.day))))
	return lean

## Whether the town has heard reading `e` (held by `teller_id`): a public "reading" telling of
## that very reading, by its gift, who learned it and when, however it was told: by its holder,
## through a Medium, or by a friend after a death (Codex on #972: naming the same people isn't
## enough; an Archivist pair told aloud says nothing of a Seer's unspoken "yes" on that pair).
static func _heard_publicly(w, teller_id: String, e: Dictionary) -> bool:
	var want: Dictionary = Gifts.identity(teller_id, e)
	for pe in w.public_log:
		if str(pe.get("kind", "")) != "reading":
			continue
		var got = pe.get("data", {}).get("reading", null)
		if got is Dictionary and str(got.get("role", "")) == want.role and str(got.get("src", "")) == want.src and int(got.get("made", -2)) == want.made \
				and got.get("against", []) == want.against and got.get("for", []) == want.for:
			return true
	return false

## A delayed Demon (the Breathstealer prototype) walks from night 0, and the night that
## incriminates is its visit, the night before the death, at the mark's home (Michael, Dec 4).
## Every other Demon: from night 1, the night of the death, at the scene.
static func _delayed_demon(w) -> bool:
	return w.by_id.has(w.demon_id) and C.is_delayed_demon(w.by_id[w.demon_id].role)

## The first night a made-up sighting can mean anything: the first night the Demon walks.
static func first_walk_night(w) -> int:
	return 0 if _delayed_demon(w) else 1

## The block where the Demon's walk on night nd ended, as evil knows it: the scene of that
## night's death (the first, or with `last` the last, when there were two), or for a delayed
## Demon its mark's home, and on a night the Maniac hunted in its place, the Maniac's scene (review of #1478).
## "" when nobody was struck.
static func strike_block(w, nd: int, last: bool = false) -> String:
	if _delayed_demon(w):
		var mark: String = str(w.breath_marks.get(str(nd), ""))
		if w.by_id.has(mark):
			return w.by_id[mark].home_block
		return str(w.maniac_scene(nd).get("block", ""))
	var out: String = ""
	for sid in w.scenes:
		if int(w.scenes[sid].get("day", -2)) == nd:
			out = str(w.scenes[sid].get("block", ""))
			if not last:
				break
	return out

## Whether evil's Night Watch bluffer `n` says it watched the murder block on night `nd`, rather than its
## frame's home block: drawn once a night from the seed, at WATCH_BLUFF_AT_KILL (Michael, Dec 22). Home
## where there was no kill, in a scripted case, and where no sighting of the Demon frame could hold: proven
## innocent before the town, or having denied the last plant.
static func watches_the_kill(w, n, nd: int) -> bool:
	if not w.evil_plan.has("watch_split"):
		w.evil_plan["watch_split"] = {}
	var key: String = "%s:%d" % [n.id, nd]
	if w.evil_plan["watch_split"].has(key):
		return bool(w.evil_plan["watch_split"][key])
	var df: String = EvilFrames.plant_target(w, false, n.id)
	if not w.scripted.is_empty() or strike_block(w, nd) == "" or df == "" or df == n.id or not w.by_id[df].alive or proven_innocent(w, df) or plant_cooling(w, df, nd + 1):
		return false
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, n.id, nd, "watch_bluff_at_kill"])
	var draw: float = r.randf()
	if w.decision_draw_override.is_valid():
		draw = float(w.decision_draw_override.call(w.day, w.phase, n.id, "watch_bluff_at_kill", df, "", draw, 0))
	var yes: bool = draw < Tuning.Evil.WATCH_BLUFF_AT_KILL
	w.evil_plan["watch_split"][key] = yes
	w.dlog.decision(n.id, "watch_bluff_at_kill", "roll", yes, {"mechanism": "probability", "probability": Tuning.Evil.WATCH_BLUFF_AT_KILL, "draw": draw, "night": nd}, df)
	return yes

## Whether a made-up sighting of the scapegoat `s` on `block`, for night nd, is still worth
## inventing. After the first nights the town has stopped minding who was merely out and looks
## only for the Demon, who is seen at home or at the kill: anywhere else says it wasn't them. So
## once Tuning.Evil.LOOSE_FRAME_NIGHTS nights have passed, evil invents a sighting only there
## (Michael, Dec 10). A night with no kill rules nowhere out. A Confessor's summons can put a
## killer on a third block, but too rarely to build a frame on.
static func frame_fits_kill(w, s: String, nd: int, block: String) -> bool:
	if w.day - 1 <= Tuning.Evil.LOOSE_FRAME_NIGHTS:
		return true
	var struck: String = strike_block(w, nd)
	return struck == "" or block in [struck, strike_block(w, nd, true), w.by_id[s].home_block]

## The frame publicly denied a planted sighting within the cooldown (PLANT_DENIAL_COOLDOWN_DAYS):
## evil makes up no new sighting of them today, planted or on demand (Michael, Dec 21; playtest
## 35941; Codex on #1226: the on-demand route too).
## `day`: as of that day (a night's report is told the day after); -1 for today.
static func plant_cooling(w, sid: String, day: int = -1) -> bool:
	return int(w.evil_plan.get("plant_denied", {}).get(sid, -99)) >= (day if day >= 0 else int(w.day)) - Tuning.Evil.PLANT_DENIAL_COOLDOWN_DAYS

## Whether evil knows its Demon couldn't be seen out that night: its Vindictus lives and a Minion of its own was hanged that
## day. Then it frames nobody by a sighting of that night: whoever was seen out can't have been the Demon, so it would clear them
## (Michael, Dec 29, by way of Seneschal; for its Minion frame too, Beadle's small call). It may still say who else it saw. A Marked soul's
## hanging can bring such a night too, but evil isn't told (Michael, Dec 24).
static func knows_dark(w, night: int) -> bool:
	return w.is_dark(night) and not bool(w.dark_nights[night].marked)

## Phase 4.3: Select at most one daily_planter from Day 2 onward (day 1 for a delayed Demon) to seed a plausible
## murder-block sighting of the scapegoat into town whispers, using ONLY Evil's own intel
## and public log facts (never peeking at the player's private vigil or unshared Good info).
static func plan_daily_frame(w) -> void:
	ensure_scapegoat(w)
	blend_clerk_readings(w)
	var plan: Dictionary = w.evil_plan
	plan["daily_planter"] = ""
	plan["plants_today"] = 0
	plan["planter_sighting"] = {}
	if w.day < first_walk_night(w) + 1:
		return
	# The day's plant is a sighting on the murder block: the Demon frame's (two frames, section 3).
	var sg_id: String = EvilFrames.plant_target(w)
	if sg_id == "" or not w.by_id.has(sg_id) or not w.by_id[sg_id].alive:
		return
	# Proven innocent before the town (a Martyr's save, a ward announced): no frame can hold.
	if proven_innocent(w, sg_id):
		return
	var nd: int = w.day - 1
	if knows_dark(w, nd):
		return
	var death_block: String = strike_block(w, nd)
	if death_block == "":
		return
	# They publicly denied the last plant: wait before planting on them again, so a frame isn't
	# "seen out" day after day while denying each one (Michael, Dec 21; playtest 35941).
	if plant_cooling(w, sg_id):
		w.dlog.think(w.demon_id if w.by_id.has(w.demon_id) else "", "evil_plan", "No planted sighting of %s today: they denied the last one before the town on day %d." % [sg_id, int(plan["plant_denied"][sg_id])],
			{"use": "plant_cooldown", "target": sg_id})
		return
	var sg = w.by_id[sg_id]
	var best_m = null
	var best_sight: Dictionary = {}
	var best_score: float = -999.0
	# A sighting at the kill that its teller could tell now comes before one of the scapegoat
	# leaving home, whoever would tell it (Michael, Dec 10): the kill is where the Demon was.
	var best_at_kill: bool = false
	for m in w.evil_team():
		if not m.alive or m.silenced or m.id == sg_id:
			continue
		# Someone the town would still believe tells it, unless they're cornered (Michael, Dec 29).
		if not InventedSightings.could_plant(w, m) or C.role_def("confessor").saw_nobody(m, nd):
			continue
		var key: String = "%s:%d" % [m.id, nd]
		if plan.get("fake_sightings", {}).has(key):
			var existing = plan["fake_sightings"][key]
			if existing is Dictionary and str(existing.get("who", "")) == sg_id:
				# Discretion turned over on the deal's grid, as Mind.indiscretion (no Mind here; Michael, Dec 18).
				var ex_score: float = (Tuning.Evil.PLANTER_MINION_BONUS if m.id != w.demon_id else 0.0) + Tuning.Evil.PLANTER_INDISCRETION_WEIGHT * snappedf(1.0 - m.traits.get("discretion", 0.5), 0.01) - Tuning.Evil.PLANTER_EXPOSURE_PENALTY * float(exposure(w, m).get("public_talk", 0.0))
				if m.home_block == death_block:
					ex_score += Tuning.Evil.PLANTER_KILL_BLOCK_RESIDENT_BONUS  # as below (Michael, Dec 21)
				var ex_at_kill: bool = str(existing.get("block", "")) == death_block and street_story_fits(m, existing)
				if (ex_at_kill and not best_at_kill) or (ex_at_kill == best_at_kill and ex_score > best_score):
					best_at_kill = ex_at_kill
					best_score = ex_score
					best_m = m
					best_sight = existing
			continue
		var bluff: String = str(plan.get("bluffs", {}).get(m.id, ""))
		var cand: Dictionary = {}
		var watch: Dictionary = _own_fake_reading(m, nd, "nightwatch")
		# A Monitor never sees from its window (monitor.gd), and night-walking roles are out on
		# night `nd` (never home at their window), so neither is given a window sighting to tell.
		var no_window: bool = bluff_forbids_window(bluff, nd)
		if m.home_block == death_block and sg.home_block != death_block and watch.is_empty() and not no_window:
			cand = {"kind": "saw", "who": sg_id, "loc": "", "block": death_block, "day": nd, "phase": C.NIGHT, "how": "window", "detail": "street"}
		elif bluff in ["nightwatch", "warden", "lamplighter"]:
			if bluff == "nightwatch":
				if watch.is_empty():
					cand = {"kind": "saw", "who": sg_id, "loc": "", "block": death_block, "day": nd, "phase": C.NIGHT, "how": "street", "detail": "street"}
				elif str(watch.get("data", {}).get("block", "")) == death_block and sg_id in Gifts.seen_out(watch):
					cand = {"kind": "saw", "who": sg_id, "loc": "", "block": death_block, "day": nd, "phase": C.NIGHT, "how": "street", "detail": "street"}
				elif not _covers_demon(w, watch) and bool(plan.get("watch_split", {}).get(key, true)) and not watch.get("shared", false) and m.told_readings == 0 and not m.told_to.keys().any(func(k): return str(k).ends_with("|reading:%d:nightwatch" % nd)):
					# Its untold watch report would be rewritten to match, but only if it's the
					# one chosen, and not on a night it drew the frame's home block (Michael, Dec 22:
					# what the town hears is split about evenly) (playtest 52102: scoring every candidate rewrote Lian's report
					# though Dorian won the slot).
					cand = {"kind": "saw", "who": sg_id, "loc": "", "block": death_block, "day": nd, "phase": C.NIGHT, "how": "street", "detail": "street", "_rewrite_watch": true}
			elif bluff == "warden":
				if w.living().any(func(p): return p != m and p.home_block == death_block):
					cand = {"kind": "saw", "who": sg_id, "loc": "", "block": death_block, "day": nd, "phase": C.NIGHT, "how": "street", "detail": "street"}
			else:
				# A lamp count of none out can't also have seen the scapegoat out (Michael, Dec 21;
				# playtest 73956, seq 1061 and 1072: Bartholomew planted Merrin out after counting no one).
				var lamp: Dictionary = _own_fake_reading(m, nd, "lamplighter")
				if lamp.is_empty() or int(lamp.get("data", {}).get("count", 1)) > 0:
					cand = {"kind": "saw", "who": sg_id, "loc": "", "block": death_block, "day": nd, "phase": C.NIGHT, "how": "street", "detail": "street"}
		elif m.home_block == sg.home_block and watch.is_empty() and not no_window:
			cand = {"kind": "saw", "who": sg_id, "loc": "", "block": m.home_block, "day": nd, "phase": C.NIGHT, "how": "window", "detail": "leaving_home"}
		if cand.is_empty():
			continue
		var score: float = (Tuning.Evil.PLANTER_MINION_BONUS if m.id != w.demon_id else 0.0) + Tuning.Evil.PLANTER_INDISCRETION_WEIGHT * snappedf(1.0 - m.traits.get("discretion", 0.5), 0.01) - Tuning.Evil.PLANTER_EXPOSURE_PENALTY * float(exposure(w, m).get("public_talk", 0.0)) + Tuning.Evil.PLANTER_OPENNESS_TIEBREAK * (1.0 - m.traits.get("privacy", 0.5))
		# Lean toward the one who lives on the murder block: its sighting comes from the scene, for the
		# most incrimination (Michael, Dec 21; playtest 35941). The Demon may plant as well.
		if m.home_block == death_block:
			score += Tuning.Evil.PLANTER_KILL_BLOCK_RESIDENT_BONUS
		var at_kill: bool = str(cand["block"]) == death_block and street_story_fits(m, cand)
		if (at_kill and not best_at_kill) or (at_kill == best_at_kill and score > best_score):
			best_at_kill = at_kill
			best_score = score
			best_m = m
			best_sight = cand
	if best_m != null and not best_sight.is_empty():
		if best_sight.get("_rewrite_watch", false):
			best_sight.erase("_rewrite_watch")
			var bw: Dictionary = _own_fake_reading(best_m, nd, "nightwatch")
			if not bw.is_empty():
				var was_text: String = str(bw.get("text", ""))
				var old_bw: Dictionary = bw.duplicate(true)
				bw["data"] = {"block": death_block, "who": sg_id, "out": true}
				bw["text"] = "I watched %s: I saw %s out" % [C.block_name(death_block), sg.name]
				# Its good self plays from its readings as its own: give it the rewritten one too, as
				# _rework_untold does. Left alone, it kept the first version and argued from it
				# (playtest 35941, B2: Hollis nominated Nisha on "my own watch saw them out", from a
				# report he'd rewritten to Merrin before telling it).
				if old_bw.get("quiet", false):
					load("res://sim/mind.gd").shadow_hold_own_info(w, best_m, bw, true)
				else:
					load("res://sim/mind.gd").shadow_replace_own_info(w, best_m, old_bw, bw)
					if best_m.shadow != null:
						load("res://sim/mind.gd").flush_beliefs(w, best_m.shadow)
				w.dlog.think(best_m.id, "lie", "Rewrites its untold night-%d watch report to frame %s on %s (was: %s)." % [nd, sg.name, C.block_name(death_block), was_text],
					{"lie": true, "why": "plant a frame on the scapegoat", "rewrite": true, "day": nd})
				# The reveal lists what was told: the night's "prepares" entry becomes the rewritten
				# report, as blend_clerk_readings does (it was never told as first prepared).
				for le in w.dlog.entries:
					if le["type"] == "fake_info" and le["actor"] == best_m.id and str(le["data"].get("role", "")) == "nightwatch" and int(le["data"].get("day", -1)) == nd:
						le["data"] = bw.duplicate(true)
						le["reason"] = "%s (evil, bluffing nightwatch) prepares: %s [plant a frame on the scapegoat]" % [best_m.name, bw["text"]]
				w.dlog.add("fake_info_reworked", best_m.id, "", bw.duplicate(true), "%s (evil, bluffing nightwatch) reworks its untold report: %s [plant a frame on the scapegoat]" % [best_m.name, bw["text"]])
				_note_fake_truth(w, "fake_info_reworked", best_m.id, bw, "nightwatch")
		plan["daily_planter"] = best_m.id
		plan["planter_sighting"] = best_sight.duplicate(true)
		plan["fake_sightings"]["%s:%d" % [best_m.id, nd]] = best_sight.duplicate(true)
		w.dlog.think(best_m.id, "evil_plan", "Daily planter %s prepares night-%d %s frame on scapegoat %s (%s)." % [
			best_m.id, nd, best_sight["how"], sg_id, C.block_name(best_sight["block"])], best_sight.duplicate(true))

## A Scion or Demon bluffing Clerk that chose to blend in (Clerk.generate_bluff_reading):
## each morning, while its made-up Clerk reading is still untold, it turns the reading into
## a "confirmation" of the earliest good townsperson's public claim. Nothing waits on it: a
## reading already told stays the cover it was.
static func blend_clerk_readings(w) -> void:
	for m in w.evil_team():
		if not m.alive or not bool(w.evil_plan.get("clerk_blend_" + m.id, false)):
			continue
		var e: Dictionary = _own_fake_reading(m, 0, "clerk")
		if e.is_empty():
			continue
		if e.get("shared", false) or m.told_readings > 0 or m.told_to.keys().any(func(k): return str(k).ends_with("|reading:0:clerk")):
			w.evil_plan.erase("clerk_blend_" + m.id)
			continue
		var claimer = null
		for pc in w.standing_claims():
			var c = w.by_id.get(str(pc.get("who", "")))
			if c != null and c != m and c.alive and not c.is_evil() and C.ROLES.get(str(pc.get("role", "")), {}).get("align", "") == "good":
				claimer = c
				break
		if claimer == null:
			continue
		var others: Array = w.living().filter(func(x): return x != m and x != claimer)
		if others.is_empty():
			continue
		var pair: Array = w.shuffled([claimer.id, w.pick(others).id])
		var role: String = claimer.claimed_role
		var old_e: Dictionary = e.duplicate(true)
		e["data"] = {"pair": pair, "role": role}
		e["text"] = "I learned that one of %s is the %s" % [w._names(pair), C.role_name(role)]
		e["why"] = "evil fabrication: " + named(w, "confirmed %s's early claim to be the %s, to pass as an honest Clerk" % [claimer.id, C.role_name(role)])
		w.evil_plan.erase("clerk_blend_" + m.id)
		load("res://sim/mind.gd").shadow_replace_own_info(w, m, old_e, e)
		w.dlog.think(m.id, "lie", "Evil: blends in; its untold Clerk reading now confirms %s's claim to be the %s." % [claimer.name, C.role_name(role)], {"lie": true})
		# The reveal lists what was told: the night's "prepares" entry becomes the reworked
		# reading (it was never told as the cover).
		for le in w.dlog.entries:
			if le["type"] == "fake_info" and le["actor"] == m.id and str(le["data"].get("role", "")) == "clerk" and int(le["data"].get("day", -1)) == 0:
				le["data"] = e.duplicate(true)
				le["reason"] = "%s (evil, bluffing clerk) prepares: %s [%s]" % [m.name, e["text"], str(e["why"]).trim_prefix("evil fabrication: ")]
		w.dlog.add("fake_info_reworked", m.id, "", e, "%s (evil, bluffing clerk) reworks its untold reading: %s [%s]" % [m.name, e["text"], e["why"]])
		_note_fake_truth(w, "fake_info_reworked", m.id, e, "clerk")

## A fake Medium reading at dd's hearth. Drawn from the same menu a real Medium's
## readings fall into, so no single kind of answer gives it away:
## - now and then (C.MEDIUM_USELESS_CHANCE) something true-sounding but empty, as a real
##   Medium sometimes gets;
## - a reading in the dead's publicly claimed gift that they "never shared"
##   (_fake_dead_reading): not always the most damning one; it may carry on an earlier
##   suspicion of theirs, or quietly clear the demon;
## - a sighting of the scapegoat near the death (the dead's own block, their last night),
##   unless that's the scapegoat's own block;
## - "nothing they hadn't already told us" (when they had shared readings), their last
##   public stance, or that they were home;
## - a gift or a Burden the town never heard they had (sim/false_dead_secret.gd).
## Framing (anything that points at the good) isn't every night: after the first, about half.
## `raw`: the Storyteller's broken Medium, whose frames aren't braked (Codex on #974).
static func _fake_medium_item(w, n, dd, s: String, raw: bool = false) -> Dictionary:
	if dd.alive or dd.death_cause != "demon":
		return {} # Public hearth eligibility only; fabrication choices below are unchanged.
	if C.INFO_BEFORE_KILL and dd.death_day >= w.day:
		return {} # Real Mediums act before tonight's kill; never read tonight's fresh victim.
	var night = maxi(0, dd.death_day - 1)
	# Each relay aims at the frame of the lie it carries (two frames; Codex on #955): a reading in
	# the dead's gift at that gift's frame, a sighting near the death at the Demon frame (the day's
	# plant). `s`, the Medium bluff's own target, is the fallback.
	# Their gift as evil knows it, not as they told the player alone (Michael, Dec 31: what the player knows never affects what NPCs do among themselves).
	var dd_role: String = known_role(n if n.is_evil() else null, dd)
	var s_read: String = EvilFrames.bluff_target(w, dd_role, raw, n.id) if dd_role != "" else s
	var s_sight: String = EvilFrames.plant_target(w, raw, n.id)
	if s_read == "":
		s_read = s
	if s_sight == "":
		s_sight = s
	if s == "" or not w.by_id.has(s_sight) or not w.by_id.has(s_read):
		return {}
	var sg = w.by_id[s_sight]
	var at_home := func(nt: int) -> bool: return not load("res://sim/take_back.gd").seen_out(w, dd).has(nt)
	if w.chance(C.MEDIUM_USELESS_CHANCE):
		# An empty one names someone harmless: never a frame, whom it would clear. Only a neighbour of the dead's, whom they
		# could have seen out on the street they share (Michael, Dec 27; playtest 54667).
		var gs: Array = w.living_good().filter(func(x): return x.id != s and x.id != s_read and x.id != s_sight and x.home_block == dd.home_block and dead_street(w, dd, night, raw) == dd.home_block \
			and not (raw and really_out(w, x, night)))   # a broken message is false, as below (test_possible_dead_message, Dec 29)
		if not gs.is_empty() and w.chance(0.5):
			var g = w.pick(gs)
			return {"item": {"type": "sighting", "who": g.id, "block": g.home_block, "night": night, "lie": true, "idle": true},
				"why": "passed on a harmless sighting from the late %s: %s out on their own street" % [dd.id, g.id]}
		if not at_home.call(night):
			return {"item": {"type": "nothing", "lie": false}, "why": "said the late %s had nothing new to tell" % dd.id}
		return {"item": {"type": "home", "night": night, "block": dd.home_block, "lie": false},
			"why": "passed on that the late %s was at home, which harmed nobody" % dd.id}
	var frames: int = w.evil_plan.get("medium_frames", 0)
	var frame_ok = frames == 0 or w.chance(0.5)
	# The brakes (two frames, section 6): with both frames suspected plenty, it frames nobody.
	if frame_ok and not raw and EvilFrames.all_braked(w, n.id):
		frame_ok = false
	var opts: Array = []   # [weight, {item, why, frames}]
	if dd.claim_public and dd.claimed_role != "":
		var r = _fake_dead_reading(w, n, dd, dd.claimed_role, s_read, night)
		if not r.is_empty() and (frame_ok or not r["frames"]):
			opts.append([3.0, {"item": {"type": "reading", "entry": r["entry"], "lie": true}, "why": r["why"], "frames": r["frames"]}])
	# Night 0 can't frame: the Demon never walks it, so the scapegoat "out" then reads as
	# innocent. The first victim's frame is told on the night they died instead, when the
	# Demon did walk (BACKLOG, "An evil Medium's relay about the first victim names night 0").
	var frame_night: int = night if night >= 1 else maxi(1, dd.death_day)
	# A delayed Demon's frame is told the day after the visit, never late (Michael, Dec 4): the
	# dead mark's relay would only come two nights after it, so the Medium frames nobody then.
	# The Storyteller's version never has the dead seeing someone who really was out: a broken message is false.
	var street: String = dead_street(w, dd, frame_night, raw)
	if frame_ok and street != "" and sg.home_block != street and not _delayed_demon(w) and not (raw and really_out(w, sg, frame_night)):
		opts.append([1.5, {"item": {"type": "sighting", "who": s_sight, "block": street, "night": frame_night, "lie": true},
			"why": "claimed the late %s saw %s, evil's scapegoat, out near their cottage on their last night" % [dd.id, s_sight], "frames": true}])
	if dd.info_log.any(func(e): return e.get("shared", false)):
		opts.append([0.8, {"item": {"type": "nothing", "lie": false}, "why": "said the late %s had nothing new to tell" % dd.id, "frames": false}])
	var said: String = w.stances.get(dd.id, {}).get("target", "")
	if said != "" and w.by_id.has(said) and w.by_id[said].alive and not w.by_id[said].is_evil():
		opts.append([0.8, {"item": {"type": "suspicion", "about": said, "lie": false},
			"why": "repeated the late %s's open distrust of %s" % [dd.id, said], "frames": false}])
	if at_home.call(night):
		opts.append([0.4, {"item": {"type": "home", "night": night, "block": dd.home_block, "lie": false},
			"why": "said only that the late %s was at home" % dd.id, "frames": false}])
	elif not opts.any(func(o): return str(o[1]["item"]["type"]) == "nothing"):
		opts.append([0.4, {"item": {"type": "nothing", "lie": false}, "why": "said the late %s had nothing new to tell" % dd.id, "frames": false}])
	# Their gift, or a Burden, that the town never heard of (Michael, Dec 29; docs/roles/medium.md, Part 3, row 5), as often as a distrust.
	var DeadSecret = load("res://sim/false_dead_secret.gd")
	var secret: Dictionary = DeadSecret.option(w, n, dd, s_sight if frame_ok else "", raw)
	if not secret.is_empty():
		opts.append([0.8, secret])
	var total = 0.0
	for o in opts:
		total += o[0]
	var r2 = w.rng.randf() * total
	var pick: Dictionary = opts[-1][1]
	for o in opts:
		r2 -= o[0]
		if r2 <= 0.0:
			pick = o[1]
			break
	if pick["frames"]:
		w.evil_plan["medium_frames"] = frames + 1
	if not raw:
		DeadSecret.note(w, dd, pick["item"])
	return pick

## Smarter evil 3.3, A reading invented for the dead (Michael, Dec 20; scope Dec 21): an evil soul that
## really talked with a dead good soul who never claimed a gift publicly may say the dead confided one
## and a reading in it ("Before she died, she told me she was the Seer, and that ..."), by the same two
## routes good souls use: private gossip (Social, readings from the dead) and the meeting's late relay
## (MindMeeting._late_relay). It must look exactly like good's version; only the log's lie and its
## reason differ. Michael chose this scope (Dec 21, option 2) once Codex showed a claimed soul's
## readings leave nothing to invent: claimants tell the town every reading at the next meeting, and
## the last one, never told, they couldn't have told anyone (0 of 52 in 28 games). Conditions:
##   - the dead soul is good and never claimed publicly, and hadn't told this evil soul anything of its
##     gift itself (it might have told others the truth too);
##   - a gift that fits (fitting_dead_gifts): a good gift with readings on the script, not publicly
##     claimed by anyone, not evil's bluffs, as the frame bluffs choose;
##   - the reading is one the dead could have told at their last talk (invention_night);
##   - not with both frames braked, when it points at the good (as the Medium's relays).
## Or its gift is known to evil, which was told it in private (pooled by the team: known_role; Michael, Dec 23): then only
## in that very gift, for a night evil hasn't heard of. At its own chance (DEAD_INVENTION_KNOWN_CHANCE), likelier from a Minion with
## no Scion's part to play (DEAD_INVENTION_KNOWN_MINION): someone else may have been told the truth, and could catch it. A teammate the
## town hanged gets no such reading: built and dropped, as it never came up (Michael, Dec 24).
## The first time they hold for an evil soul and a dead soul, it draws once (DEAD_INVENTION_CHANCE;
## Michael set 0.5) and remembers: committed, every telling carries the same invented reading.
## Returns the record ({dead, entry, why, night}) to tell, or {}.
## `told`: the caller's check that a committed record has already gone out by its route (the meeting's
## town|late key, a listener's gossip key); such a record is passed over so later dead souls still get
## their chance (Codex on #1209).
static func dead_invention(w, n, told: Callable = Callable()) -> Dictionary:
	if not n.is_evil() or w.evil_plan.is_empty():
		return {}
	var plan: Dictionary = w.evil_plan
	if not plan.has("dead_inventions"):
		plan["dead_inventions"] = {}
	var recs: Dictionary = plan["dead_inventions"]
	for dd in w.npcs:
		if dd.alive or dd.is_evil() or dd == n or dd.claim_public:
			continue
		var key: String = "%s:%s" % [n.id, dd.id]
		if recs.has(key):
			# The Demon frame may have moved since it was made, to someone it clears: then it's kept quiet
			# while that lasts (Michael's Dec 12 rule; the stand-in review of #1291).
			if bool(recs[key].get("on", false)) and not (told.is_valid() and bool(told.call(recs[key]))) \
					and not EvilFrames.clears_demon_frame(w, recs[key]["entry"]) and not HeardRecords.contradicts(w, n, recs[key]["entry"], dd.id):
				return recs[key]
			continue
		var talked: int = int(n.talked_with.get(dd.id, -1))
		if talked < 0 or talked > int(dd.death_day):
			continue
		var known: String = known_role(n, dd)
		if known == "" and told_evil_of_gift(n, dd.id):
			continue
		var r: Dictionary = {}
		var night: int = -1
		var said: String = load("res://sim/false_dead_secret.gd").gift_said(w, dd.id)   # its Medium has named their gift: nothing else will do
		var elsewhere: Array = load("res://sim/false_dead_secret.gd").gifts_elsewhere(w, dd.id)   # nor one evil has given another of the dead (Codex on #1737)
		for role in ([known] if known != "" else ([said] if said != "" else fitting_dead_gifts(w, n))):
			if role in elsewhere:
				continue
			night = invention_night(dd, talked, role)
			if known != "":
				# Never one it knows was told: the latest night before that it hasn't heard of.
				if not C.has_readings(role) or role in ["gravedigger", "coroner"] or w.standing_claims().any(func(pc): return str(pc.get("role", "")) == role):
					continue
				# Nor in a gift one of its own claims or means to, which the dead's word would give the lie to (Bailiff on #1425).
				if w.npcs.any(func(x): return x.is_evil() and role in [str(x.claimed_role), str(plan.get("bluffs", {}).get(x.id, ""))]):
					continue
				while night >= 0 and _team_heard(n, dd.id, role, night):
					night = -1 if role in C.START_ROLES else night - 1
			if night < 0:
				continue
			# Not before the gift begins (a Confessor, Monitor or Psychologist starts on the second
			# night; Codex on #1209): the dead couldn't have had that reading.
			var gdef = C.role_def(role)
			if gdef == null or night < int(gdef.min_gift_day) or (gdef.first_night and night != 0):
				continue
			var s_read: String = EvilFrames.bluff_target(w, role, false, n.id)
			if s_read == "" or not w.by_id.has(s_read):
				continue
			r = _fake_dead_reading(w, n, dd, role, s_read, night, true)
			# Only a reading for the night it could have been told (some factories pick their own date).
			# Nor one that clears the Demon frame, as no evil plant does (Michael, Dec 12).
			if not r.is_empty() and int(r.get("entry", {}).get("day", -1)) == night and not (bool(r.get("frames", false)) and EvilFrames.all_braked(w, n.id)) \
					and not EvilFrames.clears_demon_frame(w, r["entry"]) and not HeardRecords.contradicts(w, n, r["entry"], dd.id):
				break
			r = {}
		if r.is_empty():
			continue
		var p: float = Tuning.Evil.DEAD_INVENTION_CHANCE
		if known != "":
			p = Tuning.Evil.DEAD_INVENTION_KNOWN_CHANCE * (Tuning.Evil.DEAD_INVENTION_KNOWN_MINION if n.id != w.demon_id and n.role != "scion" else 1.0)
		var rec := {"dead": dd.id, "entry": r["entry"], "why": str(r.get("why", "")), "night": night, "drawn": w.day,
			"of": "known" if known != "" else "unknown",
			"on": w.decision_roll(n, "dead_invention", p, {"dead": dd.id}, dd.id)}
		recs[key] = rec
		w.dlog.think(n.id, "dead_invention", ("Will say the late %s confided a %s reading they never gave: %s." if rec["on"] else "Could say the late %s confided a %s reading (%s), but won't.") % [dd.name, C.role_name(str(r["entry"].get("role", ""))), rec["why"]],
			{"dead": dd.id, "on": rec["on"], "night": night, "role": str(r["entry"].get("role", ""))})
		if rec["on"] and not (told.is_valid() and bool(told.call(rec))):
			return rec
	return {}

## Whether the dead soul told evil that night's reading: evil's soul m itself, or a teammate who has passed it on.
static func _team_heard(m, src_id: String, role: String, night: int) -> bool:
	if heard_from(m, src_id, role, night):
		return true
	for k in m.intel:
		var it: Dictionary = m.intel[k]
		var e = it.get("entry", {})
		if str(it.get("kind", "")) == "heard_reading" and str(it.get("about", "")) == src_id and str(it.get("teller", "")) == src_id and e is Dictionary \
				and str(e.get("role", "")) == role and int(e.get("day", -2)) == night:
			return true
	return false

## The gifts evil can say an unclaimed dead soul confided (Michael, Dec 21): good gifts with readings on
## the script, that nobody has claimed publicly or to evil, and that aren't evil's bluffs (a teammate may claim
## one), in the script's order. Not a gift whose reading is about a hanging or a death (Codex on #1209).
static func fitting_dead_gifts(w, n) -> Array:
	var sc = w.case_script
	if sc == null:
		return []
	var claimed: Array = w.standing_claims().map(func(pc): return str(pc.get("role", "")))
	var team_bluffs: Array = w.npcs.filter(func(x): return x.is_evil()).map(func(x): return str(x.claimed_role))
	var out: Array = []
	for r in sc.town:
		if str(C.ROLES.get(r, {}).get("align", "")) != "good" or not C.has_readings(r):
			continue
		if r in claimed or r in w.bluffs or r in team_bluffs:
			continue
		# Nor one someone good has told evil in private that they hold, as far as the team has passed it on (Michael, Dec 24).
		if not known_claimants(w, n, r).is_empty():
			continue
		# A reading about a hanging or a death (the Gravedigger's, the Coroner's) is made from the
		# deaths known now, which may postdate the talk with the dead: left out (Codex on #1209).
		if r in ["gravedigger", "coroner"]:
			continue
		out.append(r)
	return out

## Whether the dead soul told evil's soul m anything of its gift itself: a reading or a claim heard
## from it directly (note_heard). Then m knows the truth, and the dead may have told others the same.
static func told_evil_of_gift(m, src_id: String) -> bool:
	for k in m.intel:
		var it: Dictionary = m.intel[k]
		if str(it.get("kind", "")) in ["heard_reading", "heard_claim"] and str(it.get("about", "")) == src_id and str(it.get("teller", "")) == src_id and str(it.get("hearer", "")) == m.id:
			return true
	return m.known_claims.has(src_id)

## The last night whose reading a dead soul had in `role` (its claimed gift if none): the start night
## for a gift that reads only then; for a soul the Demon took, the night of its death (death_day is
## that night's number, and readings resolve before the kill); for a soul the town hanged, the night
## before (the day's night falls after the hanging; Codex on #1209).
static func last_reading_night(dd, role: String = "") -> int:
	if (role if role != "" else str(dd.claimed_role)) in C.START_ROLES:
		return 0
	return int(dd.death_day) - 1 if str(dd.death_cause) == "executed" else int(dd.death_day)

## The night whose reading in `role` the dead could have told when they last talked (day `talked`),
## or -1: a talk on day T comes after night T-1's reading and before night T's (day D, then night D),
## so the latest it could tell is night T-1's, and never one after its last (Codex on #1209). -1 with
## no talk, or a talk after its death.
static func invention_night(dd, talked: int, role: String = "") -> int:
	if talked < 0 or talked > int(dd.death_day):
		return -1
	var night: int = mini(last_reading_night(dd, role), talked - 1)
	if (role if role != "" else str(dd.claimed_role)) in C.START_ROLES:
		night = 0 if talked >= 1 else -1
	return night if night >= 0 else -1

## Whether the dead soul told evil's soul m that night's reading in that gift itself. An evil listener
## keeps what it hears as heard_reading intel (note_heard), not in known_claims (Codex on #1209).
static func heard_from(m, src_id: String, role: String, night: int) -> bool:
	for k in m.intel:
		var it: Dictionary = m.intel[k]
		if str(it.get("kind", "")) != "heard_reading" or str(it.get("about", "")) != src_id or str(it.get("teller", "")) != src_id or str(it.get("hearer", "")) != m.id:
			continue
		var e = it.get("entry", {})
		if e is Dictionary and str(e.get("role", "")) == role and int(e.get("day", -2)) == night:
			return true
	return m.known_claims.get(src_id, {}).get("readings", []).any(func(e): return e is Dictionary and str(e.get("role", "")) == role and int(e.get("day", -1)) == night)

## The town has heard holder's reading for that night in that gift, told by holder or relayed for the
## dead (true or not). Kept in evil's plan, not on the reading, so it stays evil's knowledge alone.
static func note_told_town(w, holder_id: String, e: Dictionary) -> void:
	if w.evil_plan.is_empty():
		return
	if not w.evil_plan.has("told_town"):
		w.evil_plan["told_town"] = {}
	# A Gainsayer's kept third fact has the night and gift of the two it told first, so it's marked apart (Bailiff on #1564).
	w.evil_plan["told_town"]["%s:%d:%s%s" % [holder_id, int(e.get("day", -1)), str(e.get("role", "")), ":late" if e.get("late", false) else ""]] = true

## Evil soul n has told the town a made-up reading of its own that points at `target`.
static func told_town_against(w, n, target: String) -> bool:
	if not n.is_evil() or not n.claim_public:
		return false
	for e in n.info_log:
		if e.get("fake", false) and target in Gifts.implicated(e) and not Gifts.withdrawn(e) and told_town(w, n.id, int(e.get("day", -1)), str(e.get("role", "")), bool(e.get("late", false))):
			return true
	return false

## `late`: a Gainsayer's kept third fact, rather than the two it told first.
static func told_town(w, holder_id: String, night: int, role: String, late: bool = false) -> bool:
	return w.evil_plan.get("told_town", {}).has("%s:%d:%s%s" % [holder_id, night, role, ":late" if late else ""])

## Whether the demon has been named by any public reading (so clearing it is worth a lie).
static func _demon_implicated(w) -> bool:
	return w.public_log.any(func(e): return e["kind"] == "reading" and w.demon_id in e["subjects"])

## A reading the dead (publicly the `role`) supposedly never shared, for their last night
## (or the first night, for gifts that only read then). {} if none fits: the gift has no
## readings, they already shared that night's, or there's nobody to name.
## Returns {entry, why, frames} (frames: it points at the good).
## `own_guard`: the caller has already checked what evil knows the dead told (a reading invented
## for the dead, dead_invention), so this skips its check of every reading they shared.
static func _fake_dead_reading(w, n, dd, role: String, s: String, night: int, own_guard: bool = false) -> Dictionary:
	if not C.has_readings(role):
		return {}
	if role in C.START_ROLES:
		night = 0
	elif not own_guard:
		night = _untold_night(w, dd, role, night)
	if night < 0 or (not own_guard and _shared_reading(dd, role, night)):
		return {}
	var sg = w.by_id[s]
	var goods: Array = w.living_good().filter(func(x): return x != dd)
	var other = func(not_ids: Array): 
		var c = goods.filter(func(x): return not (x.id in not_ids))
		return w.pick(c) if not c.is_empty() else null
	var d = w.by_id[w.demon_id] if w.by_id.has(w.demon_id) else null
	var e = {"role": role, "day": night, "fake": true}
	var rdef = C.role_def(role)
	if rdef != null:
		var r: Dictionary = rdef.fake_medium_reading(w, n, dd, s, sg, d, goods, other, e, _demon_implicated(w))
		# Some gifts pick their own date, so what comes back is checked too.
		if r.is_empty() or not could_have_learned(w, dd, r["entry"]) or (not own_guard and _shared_reading(dd, role, int(r["entry"].get("day", -1)))):
			return {}
		return r
	return {}

static func really_out(w, n, night: int) -> bool:
	return str(n.history.get(w.time_key(night, C.NIGHT), "home")).begins_with("night:")

## The street the dead could have seen someone out on that night, or "" (Michael, Dec 27; playtest 54667; Quill on #1550). Evil goes by
## what the town knows: where they were seen out, else their own street from their window. `raw`: the Storyteller, who knows where they
## were, and names nobody who was out, so a hidden Demon is no matter. Nobody is seen from a Monitor's window. Evil gives no street for a
## night it knows its Demon was hidden, as it would only use one to frame somebody (knows_dark).
static func dead_street(w, dd, night: int, raw: bool = false) -> String:
	if raw:
		if really_out(w, dd, night):
			return str(dd.history[w.time_key(night, C.NIGHT)]).substr(6)
		return "" if dd.role == "monitor" else str(dd.home_block)
	if knows_dark(w, night):
		return ""
	var away: Dictionary = load("res://sim/take_back.gd").seen_out(w, dd)
	if away.has(night):
		return str(away[night])
	return "" if dd.claim_public and dd.claimed_role == "monitor" else str(dd.home_block)

## Whether the dead soul told anyone its reading for that night in that gift.
static func _shared_reading(dd, role: String, night: int) -> bool:
	return dd.info_log.any(func(e): return e.get("shared", false) and str(e.get("role", "")) == role and int(e.get("day", -1)) == night)

## The night a made-up reading from the dead is about, or -1 if there's none. For a gift about a hanging, the latest hanging
## they lived to read and never told of. For the rest it's `night`, or the gift's first night if that comes later and they
## lived to it: someone killed on the first night of a gift had read it before they died (Michael, Dec 27; playtest 54667).
static func _untold_night(w, dd, role: String, night: int) -> int:
	var last: int = last_reading_night(dd, role)
	if role == "gravedigger":
		var days: Array = w.npcs.filter(func(x): return x != dd and not x.alive and x.death_cause == "executed" and int(x.death_day) <= last \
			and not _shared_reading(dd, role, int(x.death_day))).map(func(x): return int(x.death_day))
		return days.max() if not days.is_empty() else -1
	var first: int = int(C.role_def(role).min_gift_day)
	var at: int = maxi(night, first)
	return at if at <= last else -1

## Whether the dead soul could have learned this made-up reading while they lived: their gift works at that time, they were
## alive for it, and any death it's about had happened by then (Michael, Dec 27; playtest 54667: a Gravedigger killed on the
## first night "learned" what someone hanged the next day had been). Every reading made up for the dead passes through it.
static func could_have_learned(w, dd, e: Dictionary) -> bool:
	var role: String = str(e.get("role", ""))
	var def = C.role_def(role)
	if def == null:
		return false
	var day: int = int(e.get("day", -1))
	var phase: int = int(e.get("phase", C.NIGHT))
	var phase_name: String = str({C.MORNING: "morning", C.AFTERNOON: "afternoon", C.EVENING: "evening"}.get(phase, "night"))
	if not def.is_valid_gift_time({"day": day, "phase": phase_name}):
		return false
	if day > (int(dd.death_day) if phase == C.MORNING else last_reading_night(dd, role)):
		return false
	var d: Dictionary = e.get("data", {})
	# A hanging is read the night it happens; a Coroner's list the morning after the one they chose dies.
	if d.has("executed"):
		var h = w.by_id.get(str(d["executed"]))
		return h != null and not h.alive and h.death_cause == "executed" and int(h.death_day) == day
	if role == "coroner" and d.has("align"):
		var c = w.by_id.get(str(d.get("target", "")))
		return c != null and not c.alive and int(c.death_day) == day - 1
	return int(d.get("day_heard", day)) <= day

## Whether the town has seen this soul proven innocent: by a Martyr's save, or by their own "the
## Demon came for me" after a ward held, which is always true (Michael, Nov 29, Dec 10).
static func proven_innocent(w, id: String) -> bool:
	return w.proven_good(id) or w.public_log.any(func(e): return e["kind"] == "ward_announced" and id in e["subjects"])

## Someone was just proven innocent before the town. If they're the scapegoat, evil turns to
## another at once, not at the next morning's review: until then it went on accusing them that
## evening, and the Changeling wore their face that night (playtest 73881; Michael, Dec 10).
static func on_proven_innocent(w, id: String) -> void:
	if not proven_innocent(w, id):
		return
	# Either frame is replaced the same evening (Michael, Dec 11).
	if str(w.evil_plan.get("scapegoat", "")) == id or str(w.evil_plan.get("demon_frame", "")) == id:
		if w.day >= 2:
			review_scapegoat(w)
		else:
			ensure_scapegoat(w)
	# The day's planted sighting was of them: nobody goes on to plant it.
	if str(w.evil_plan.get("planter_sighting", {}).get("who", "")) == id:
		w.evil_plan["daily_planter"] = ""
		w.evil_plan["planter_sighting"] = {}
		w.evil_plan["plants_today"] = 0
	# A frame on them still untold is dropped too, or a planter pressed at the podium or asked
	# the next day would still report it (Argon on #910). One already told stays, as the lie it
	# was; so does one an untold made-up Night Watch reading of the night already carries.
	var fs_map: Dictionary = w.evil_plan.get("fake_sightings", {})
	for k in fs_map.keys():
		var fs = fs_map[k]
		if not fs is Dictionary or str(fs.get("who", "")) != id:
			continue
		var owner_id: String = str(k).get_slice(":", 0)
		var nd: int = int(fs.get("day", -1))
		var m = w.by_id.get(owner_id)
		if m == null or _frame_told(m, id, nd, str(fs.get("block", ""))):
			continue
		if id in Gifts.seen_out(_own_fake_watch(m, nd)):
			continue
		fs_map[k] = false  # "nothing seen that night", not erased: erased, it could be made up anew
		w.dlog.think(owner_id, "evil_plan", "Drops its untold night-%d frame on %s, now proven innocent." % [nd, w.by_id[id].name], {"dropped_frame": id, "day": nd})
	record_frames(w)   # a frame replaced this evening shows in today's history entry

## Whether `m` has told anyone its sighting of `who` on night `nd` (an NPC, the player, the town).
static func _frame_told(m, who: String, nd: int, blk: String) -> bool:
	if m.told_to.has("player|saw:%s:%d" % [who, nd]) or m.told_to.has("town|sighting:%s:%s:%d:%d:%s" % [m.id, who, nd, C.NIGHT, blk]):
		return true
	var npc_suffix: String = "|sighting:%s:%d" % [who, nd]
	return m.told_to.keys().any(func(k): return str(k).ends_with(npc_suffix))

static func ensure_scapegoat(w) -> void:
	var s: String = w.evil_plan.get("scapegoat", "")
	if s == "" or not w.by_id[s].alive:
		_pick_scapegoat(w, "previous scapegoat gone")
	elif proven_innocent(w, s):
		_pick_scapegoat(w, "the last was proven innocent")
	# The Demon frame likewise (two frames): living, not proven innocent, not the scapegoat.
	if EvilFrames.one_frame(w):
		return
	var d: String = str(w.evil_plan.get("demon_frame", ""))
	if d == "" or not w.by_id.has(d) or not w.by_id[d].alive:
		_pick_demon_frame(w, "previous Demon frame gone")
	elif proven_innocent(w, d):
		_pick_demon_frame(w, "the last was proven innocent")
	elif d == str(w.evil_plan.get("scapegoat", "")):
		_pick_demon_frame(w, "the Demon frame became the scapegoat")

# ---------------------------------------------------------------- what evil knows

## Record something an evil member knows. kind: threat | walker | player_suspects | hex, hex_plan (about nobody: the place is `loc`)
static func add_intel(w, m, kind: String, about: String, score: float, why: String, extra: Dictionary = {}) -> void:
	var key = "%s:%s:%s" % [kind, about, why]
	if kind in ["hex", "hex_plan"]:
		key += ":" + m.id   # a risen Scion's hex on the same place isn't the dead Hexer's (Bailiff on #1473)
	if m.intel.has(key) and (kind != "threat" or score <= float(m.intel[key]["score"])):
		return
	var it = {"kind": kind, "about": about, "score": score, "why": why, "day": w.day, "from": m.id}
	for k in extra:
		it[k] = extra[k]
	m.intel[key] = it
	w.dlog.add("evil_intel", m.id, about, it, "%s learns: %s (%s)" % [m.name, why, kind])

## Threat observations keep their strongest known score, including across teammates.
static func _stronger_threat(incoming: Dictionary, existing: Dictionary) -> bool:
	if incoming.get("kind", "") != "threat":
		return false
	var was: float = float(existing.get("score", 0.0))
	var now: float = float(incoming.get("score", 0.0))
	return now > was

## Two evil members pool what they know (a meeting, a whisper, or the first night).
static func share_intel(w, a, b, how: String) -> void:
	for x in [a, b]:
		if C.is_day_demon(str(x.role)):
			C.role_def(str(x.role)).name_plan(w, x, load("res://sim/evil.gd"))   # it says where tomorrow's hex will be
	var gave_a = 0
	var gave_b = 0
	for k in a.intel:
		if not b.intel.has(k) or _stronger_threat(a.intel[k], b.intel[k]):
			b.intel[k] = a.intel[k].duplicate()
			gave_a += 1
	for k in b.intel:
		if not a.intel.has(k) or _stronger_threat(b.intel[k], a.intel[k]):
			a.intel[k] = b.intel[k].duplicate()
			gave_b += 1
	w.dlog.add("evil_share", a.id, b.id, {"how": how, "a_gave": gave_a, "b_gave": gave_b},
		"Evil %s: %s and %s pool what they know (%d + %d items)." % [how, a.name, b.name, gave_a, gave_b])

static func unshared_intel(a, b) -> int:
	var c = 0
	for k in a.intel:
		if not b.intel.has(k) or _stronger_threat(a.intel[k], b.intel[k]):
			c += 1
	return c

## Everything evil `m` has learned of `id` that worries it. The Demon's kill counts less of it (kill_threat).
static func intel_threat(m, id: String) -> float:
	var t = 0.0
	for k in m.intel:
		var it: Dictionary = m.intel[k]
		if it["kind"] == "threat" and it["about"] == id:
			t += it["score"]
	return minf(t, Tuning.Evil.INTEL_THREAT_CAP)

## The gift evil soul `m` knows good soul `n` to claim, or "": the one it has claimed before the town, else the
## last it told evil of in private, naming it or giving one of its readings, to `m` or to a teammate who has
## passed it on since (share_intel). The Poisoner's visit and the Demon's kill weigh one just as the other
## (Michael, Dec 23: "any of the info known in the public section should apply the same whether heard privately or
## publicly, but anything told privately shouldn't have any special treatment"). `m` null: the public claim alone.
static func known_role(m, n) -> String:
	# Where someone has told evil one gift in private and claims another before the town, it goes by the private one (Michael, Dec 24): only a
	# good person's lie to stay safe can differ.
	var lying: bool = load("res://sim/safety_lie.gd").standing(n) != ""
	if n.claim_public and not lying:
		return str(n.claimed_role)
	var role: String = str(n.claimed_role) if lying else ""
	var day: int = -2
	if m != null:
		for k in m.intel:
			var it: Dictionary = m.intel[k]
			if it.get("kind", "") in ["heard_claim", "heard_reading"] and it.get("about", "") == n.id and it.get("teller", "") == n.id and not bool(it.get("anon", false)) and int(it.get("day", -1)) > day:
				role = str(it.get("role", ""))
				day = int(it.get("day", -1))
	return role

## Good souls `m` knows to claim `role`, as known_role has it.
static func known_claimants(w, m, role: String) -> Array:
	return w.npcs.filter(func(n): return not n.is_evil() and (known_role(m, n) == role or w.standing_claims().any(func(pc): return pc["who"] == n.id and pc["role"] == role))).map(func(n): return n.id)

## What the Demon's kill counts of what it has learned of `id` besides a claim: having seen evil out at night, at
## the same worth whoever they told, and what evil saw or felt for itself (a Warden at a door, an Augur's Hot).
## Readings, hints, gifts named and suspicions told in private give nothing here (Michael, Dec 23): the claim
## and public_hostility carry what they're worth.
static func kill_threat(m, id: String) -> float:
	var t: float = 0.0
	for k in m.intel:
		var it: Dictionary = m.intel[k]
		if it["kind"] == "threat" and it["about"] == id and str(it.get("sort", "own")) in ["own", "sighting"]:
			t += it["score"]
	return minf(t, Tuning.Evil.INTEL_THREAT_CAP)

## public_hostility, with each evil soul `n` told evil in private it suspects counted as one more accusation, unless
## it has acted against them before the town already. A vague unease counts for nothing (Michael, Dec 23, and
## Vicar's small call for him).
static func known_hostility(w, m, n) -> float:
	var open: Dictionary = {}
	for e in w.public_log:
		if e["by"] == n.id and e["kind"] != "clear":
			for sid in e["subjects"]:
				open[sid] = true
	var more: Dictionary = {}
	for k in m.intel:
		var it: Dictionary = m.intel[k]
		if it["kind"] == "threat" and it["about"] == n.id and str(it.get("sort", "")) == "suspicion" and not open.has(str(it.get("of", ""))):
			more[str(it.get("of", ""))] = true
	return minf(public_hostility(w, n) + more.size(), Tuning.Evil.PUBLIC_HOSTILITY_CAP)

## The one soul who can be the Augur that read the Demon Hot, still worth going for tonight, or "". The usual
## reasons to spare someone come first (Vicar, Dec 23): the Demon frame, a ward promised tonight, a gift kept
## poisoned, or an attack on them that failed and would again.
## A claim of the Augur made since, before the town or to evil, settles it (Bailiff on #1380): the claimant, if they
## were in that building too, or nobody, if they weren't or have died.
static func augur_target(w) -> String:
	var id: String = str(w.evil_plan.get("augur_target", ""))
	var d = w.demon()
	if d == null:
		return ""
	var claimants: Array = known_claimants(w, d, "augur") if w.evil_plan.has("augur_crowd") else []
	if not claimants.is_empty():
		var there: Array = claimants.filter(func(x): return x in w.evil_plan["augur_crowd"])
		id = str(there[0]) if there.size() == 1 else ""
	if id == "" or not w.by_id.has(id) or not w.by_id[id].alive or w.by_id[id].is_evil() or not known_role(d, w.by_id[id]) in ["", "augur"]:
		return ""
	if id == EvilFrames.frame(w, "demon") or _knows_promised_ward_tonight(d, id, w.day) or kept_poisoned(w, id):
		return ""
	if id in w.evil_plan.get("failed", []) and failed_kill_explained(w, w.by_id[id]):
		return ""
	return id

## An Augur got a Hot on the Demon today (docs/design/augur_rework.md; Michael, Nov 22): the
## Demon learns it the same night, before it chooses its kill, but not who or which part of the
## day. It suspects everyone it shared a building with today, the evening too (Michael, Dec 23), its teammates
## aside: a threat of 1.0 shared among them, as a known accuser's is, or the whole of it on an
## Augur claimant among them, claimed before the town or to evil in private (Michael, Dec 23). Warm and Cold teach it nothing; Minions learn nothing.
static func note_augur_hot(w, day_num: int) -> void:
	var d = w.demon()
	if d == null or not d.alive:
		return
	var crowd: Array = []
	for ph in [C.MORNING, C.AFTERNOON, C.EVENING]:
		var at: String = str(d.history.get(w.time_key(day_num, ph), ""))
		if not C.LOCATIONS.has(at):
			continue
		for m in w.living():
			if m == d or m.is_evil() or m in crowd:
				continue
			if str(m.history.get(w.time_key(day_num, ph), "")) == at:
				crowd.append(m)
	if crowd.is_empty():
		return
	var claimed: Array = crowd.filter(func(m): return known_role(d, m) == "augur")
	var suspects: Array = claimed if not claimed.is_empty() else crowd
	var share: float = snappedf(1.0 / float(suspects.size()), 0.01)
	for m in suspects:
		add_intel(w, d, "threat", m.id, share, "an Augur read me Hot on day %d; %s shared a building with me" % [day_num, m.id])
	# Only one of them can be the Augur, going by the gifts it knows they claim: its first target
	# (docs/roles/augur.md; Michael, Dec 23). Evil takes a claim at its word, so a false one can hide a real Augur.
	w.evil_plan["augur_crowd"] = crowd.map(func(m): return m.id)
	var could_be: Array = claimed if not claimed.is_empty() else crowd.filter(func(m): return known_role(d, m) in ["", "augur"])
	if could_be.size() == 1:
		w.evil_plan["augur_target"] = could_be[0].id
		w.dlog.think(d.id, "augur_hot", "Only %s can be the Augur that read it Hot: its first target." % could_be[0].name, {"augur": could_be[0].id})
	w.dlog.think(d.id, "augur_hot", "Learns an Augur read it Hot today: suspects %s." % ", ".join(PackedStringArray(suspects.map(func(m): return m.name))),
		{"suspects": suspects.map(func(m): return m.id), "share": share, "claimed": not claimed.is_empty()})

## Record a player ward promise made directly to an evil NPC so they (and any teammates they
## later confer with via share_intel) avoid the promised ward. A promised Lookout isn't recorded:
## it only sees people leaving home (Nov 19), so it no longer steers a kill or a poisoning
## (Steward #695, A2).
static func note_player_offer(w, n, what: String, target_or_block: String) -> void:
	if n == null or not n.is_evil():
		return
	if what == "ward":
		add_intel(w, n, "player_ward", target_or_block, 1.0,
			"Demonologist promised %s a ward for night %d" % [n.name, w.day],
			{"who": target_or_block, "night": w.day})

static func _knows_promised_ward_tonight(m, who_id: String, night: int) -> bool:
	for k in m.intel:
		var it: Dictionary = m.intel[k]
		if it.get("kind", "") == "player_ward" and int(it.get("night", -1)) == night and str(it.get("who", "")) == who_id:
			return true
	return false

## After each night: evil members note who they saw out (and who may have seen them).
static func gather_night_intel(w) -> void:
	for m in w.evil_team():
		for b in m.beliefs:
			if b["kind"] == "saw" and b["phase"] == C.NIGHT and b["day"] == w.day and not w.by_id[b["who"]].is_evil():
				add_intel(w, m, "walker", b["who"], 0.0, "saw them out on %s on night %d" % [C.block_name(b["block"]), w.day],
					{"block": b["block"], "night": w.day, "seen": not b.has("really")})
				# A glimpse of its own Changeling saw no one who could have seen them; the real
				# person out that night still counts (Michael and Codex, PR 896 review). The walker
				# note stays, as it's a sighting evil can frame with (playtest 73881).
				if m.out_last_night and m.night_block == b["block"] and not b.has("really"):
					add_intel(w, m, "threat", b["who"], 1.0, "was out near me on night %d; may have seen me" % w.day, {"sort": "near"})
	if w.day == 0:
		var team: Array = w.evil_team()
		for i in range(team.size()):
			for j in range(i + 1, team.size()):
				team[i].talked_with[team[j].id] = w.day
				team[j].talked_with[team[i].id] = w.day
				share_intel(w, team[i], team[j], "first-night conference")

## How hot the public mood is against someone, from public events only (0..1). Evil
## discounts its own team's contributions: it knows those aren't the town's view.
## Readings count by how strongly they point at t (a Seer "yes" more than one of four in a
## Dowser's crowd); public clears cool it; older talk fades (HEAT_FADE a day).
const HEAT_FADE = Tuning.Evil.HEAT_FADE
static func public_heat(w, t) -> float:
	return clampf(Tuning.Evil.PUBLIC_HEAT_BASE + heat_since(w, t, 0), 0.0, 1.0)

## What the public log from entry `from` on adds to t's heat, unclamped (public_heat's own sum).
static func heat_since(w, t, from: int) -> float:
	var h: float = 0.0
	for i in range(from, w.public_log.size()):
		var e: Dictionary = w.public_log[i]
		if w.by_id.has(e["by"]) and w.by_id[e["by"]].is_evil():
			continue
		if t.id in e["subjects"]:
			h += _heat_of(e, t.id) * pow(HEAT_FADE, w.day - e["day"])
	return h

static func _heat_of(e: Dictionary, id: String) -> float:
	if e.get("withdrawn", false):
		return 0.0  # a reading its teller has since taken back (sim/take_back.gd)
	match e["kind"]:
		"accusation":
			return Tuning.Evil.HEAT_ACCUSATION
		"nomination":
			return Tuning.Evil.HEAT_NOMINATION
		"reading":
			var wt = e.get("data", {}).get("weights", {})
			return Tuning.Evil.HEAT_READING_SCALE * wt[id] if wt.has(id) else Tuning.Evil.HEAT_NOMINATION
		"vote_yes":
			return Tuning.Evil.HEAT_VOTE_YES
		"clear":
			return Tuning.Evil.HEAT_CLEAR
	return 0.0

## How exposed an evil member is right now (0..~1.5), as named parts: the town's public
## talk about them (evil's own included: the town can't tell it apart), the player's known
## suspicion, pressure, and being on the block. The cost of breaking cover scales with it.
static func exposure(w, n) -> Dictionary:
	var h = 0.0
	for e in w.public_log:
		if n.id in e["subjects"]:
			h += _heat_of(e, n.id) * pow(HEAT_FADE, w.day - e["day"])
	var parts = {"public_talk": snappedf(clampf(h, 0.0, 1.0), 0.01)}
	for k in n.intel:
		if n.intel[k]["kind"] == "player_suspects" and n.intel[k]["about"] == n.id:
			parts["player_suspects"] = Tuning.Evil.EXPOSURE_PLAYER_SUSPECTS
			break
	if n.pressure > 0.0:
		parts["pressure"] = snappedf(Tuning.Evil.EXPOSURE_PRESSURE_SCALE * n.pressure, 0.01)
	var m: Dictionary = w.meeting
	if m.get("block", "") == n.id or n.id in m.get("nominated", []):
		parts["on_the_block"] = Tuning.Evil.EXPOSURE_ON_BLOCK
	return parts

## How much it takes for an evil member to break cover (stakes beyond exposure must beat
## it). The demon stays careful; minions loosen as the days pass, from self-preservation
## toward sowing chaos (their "evil id").
static func caution(w, n) -> float:
	if n.id == w.demon_id:
		return maxf(Tuning.Evil.DEMON_CAUTION_FLOOR, C.EVIL_CAUTION_DEMON - Tuning.Evil.DEMON_CAUTION_DRIFT * (w.day - 1))
	return maxf(C.MINION_CAUTION_FLOOR, C.EVIL_CAUTION_MINION - C.MINION_ID_DRIFT * maxi(0, w.day - 2))

## Whether this liar leans toward blending in (Michael, Nov 18): the Demon and a Scion want to
## pass as one more honest gift; a Minion leans toward disruption.
static func blends_in(w, n) -> bool:
	return n.id == w.demon_id or C.is_demon(n.role) or n.role == "scion"

## Badly exposed: the town's talk, the player's suspicion and the block weigh more on it
## than its caution (the same test that lets it break cover).
static func badly_exposed(w, n) -> bool:
	var parts: Dictionary = exposure(w, n)
	var total: float = 0.0
	for k in parts:
		total += float(parts[k])
	return total >= caution(w, n)

## The chance this liar blends in on a reading where it could blend or disrupt. A Demon or
## Scion leans toward blending on its first such reading and toward disruption after; a
## Minion leans toward disruption unless badly exposed.
static func blend_chance(w, n, first: bool) -> float:
	var lean_blend: bool = (first if blends_in(w, n) else badly_exposed(w, n))
	return 1.0 - Tuning.Evil.BLUFF_BLEND_PROB if lean_blend else Tuning.Evil.BLUFF_BLEND_PROB

## The living good person the town trusts most (least public heat), or null.
static func most_trusted_good(w, exclude: Array = []):
	var best = null
	var best_h: float = 2.0
	for g in w.shuffled(w.living_good()):
		if g.id in exclude:
			continue
		var h: float = public_heat(w, g)
		if h < best_h:
			best_h = h
			best = g
	return best

## The living good person under the most public heat (the likeliest to hang), or null.
static func hottest_good(w, exclude: Array = []):
	var best = null
	var best_h: float = -1.0
	for g in w.shuffled(w.living_good()):
		if g.id in exclude:
			continue
		var h: float = public_heat(w, g)
		if h > best_h:
			best_h = h
			best = g
	return best

## True when evil believes the Sexton's bell holds right now: a Sexton told the town of
## a toll (`evil_plan.bell_believed`) whose window (that night and the day after) is open.
## Evil goes by what it was told, not by whether a broken gift made the bell work.
static func believes_bell(w) -> bool:
	var nd: int = int(w.evil_plan.get("bell_believed", -1))
	return nd >= 0 and (w.day == nd or (w.day == nd + 1 and w.phase != C.NIGHT))

## True when executing the current Demon would promote a living, unbroken Scion
## rather than ending the case (`alive_before >= 5`), as far as evil knows: a bell they
## have heard of means no Scion will rise today.
static func scion_fallback_active(w) -> bool:
	if believes_bell(w):
		return false
	var sc = w.living_with_role("scion")
	return C.role_def("scion").can_promote_to_demon(sc, w.living().size())

## True when hanging this Revenant would lay its curse, as far as evil knows: a totem is
## hidden, the Revenant isn't known to be poisoned, and no bell is believed to hold.
static func revenant_curse_ready(w, rv) -> bool:
	if rv == null or rv.role != "revenant" or not rv.alive or w.totem.is_empty() or believes_bell(w):
		return false
	return not (rv.poisoned and w.living_with_role("poisoner") != null)

## What a teammate's life is worth to the team: the demon's is the game unless a
## live Scion stands ready to inherit, in which case the Scion's cover matters more.
static func teammate_value(w, id: String) -> float:
	# A Revenant whose curse is ready is worth hanging to the team: the curse turns a
	# good voter. Not if they think the Sexton's bell holds (no curse today).
	if w.by_id.has(id) and revenant_curse_ready(w, w.by_id[id]):
		return Tuning.Evil.TEAMMATE_VALUE_REVENANT_CURSE
	if scion_fallback_active(w):
		if id == w.demon_id:
			return Tuning.Evil.TEAMMATE_VALUE_DEMON_WITH_SCION
		if w.by_id.has(id) and w.by_id[id].role == "scion":
			return Tuning.Evil.TEAMMATE_VALUE_SCION_ACTIVE
		return Tuning.Evil.TEAMMATE_VALUE_MINION
	return Tuning.Evil.TEAMMATE_VALUE_DEMON if id == w.demon_id else Tuning.Evil.TEAMMATE_VALUE_MINION

## How strong the town's case against `id` looks to evil `n`, 0 to 1, by everything said of them before it, evil's own words included: the town can't tell
## those apart. And by what the player has put to it (case_talk).
static func town_case(w, n, id: String) -> float:
	return clampf((float(exposure(w, w.by_id[id]).public_talk) + case_talk(w, n, id) - Tuning.Evil.MATE_CASE_FROM) / (Tuning.Evil.MATE_CASE_FULL - Tuning.Evil.MATE_CASE_FROM), 0.0, 1.0)

## Evil `n` has heard the player's case `card`, which moved its good self's suspicion of each teammate by `rises` (id -> how much). `town`: put to the whole
## town, not to `n` alone. Heard in private first, a case moves its good self little when the town hears it, so it keeps what it did then. Told to the town
## again, it isn't a new case. A revision is another card, and the one it replaces is forgotten (forget_case).
static func note_case(w, n, card: int, rises: Dictionary, town: bool) -> void:
	var cases: Dictionary = n.dialogue_memory.get_or_add("player_cases_on_mates", {})
	var c: Dictionary = cases.get_or_add(card, {"rises": {}, "town": false, "day": -1, "from": 0})
	for id in rises:
		c.rises[id] = maxf(float(rises[id]), float(c.rises.get(id, 0.0)))
	if town and not c.town:
		c.town = true
		c.day = w.day
		c.from = w.public_log.size()

static func forget_case(n, card: int) -> void:
	n.dialogue_memory.get("player_cases_on_mates", {}).erase(card)

## What the player's strongest case before the town adds to the talk against `id`, as `n` judges it: a damning one can bring the town together before anyone
## has accused them. Sized by how far it moved `n`'s good self (Michael, Jan 1, on #1802). Once people speak up, their words count in place of the case, not on
## top of it: only what it says beyond the talk since. It fades as talk does.
static func case_talk(w, n, id: String) -> float:
	var most: float = 0.0
	for c in n.dialogue_memory.get("player_cases_on_mates", {}).values():
		if not c.town or float(c.rises.get(id, 0.0)) <= 0.0:
			continue
		var since: float = 0.0
		for e in w.public_log.slice(int(c.from)):
			if id in e["subjects"]:
				since += _heat_of(e, id) * pow(HEAT_FADE, w.day - e["day"])
		most = maxf(most, Tuning.Evil.PLAYER_CASE_TALK * float(c.rises[id]) * pow(HEAT_FADE, w.day - int(c.day)) - maxf(since, 0.0))
	return most

## What's left of `stakes`, what evil `n` would gain by saving its teammate `mate`, once it has asked how odd that will look and whether it will help (playtest
## 79944: Isobel and Greta each voted to save a Minion the town was hanging anyway; Michael, Jan 1, "Build it as tried"):
##   - it looks odder the stronger the town's case, and the more of those who've voted said yes;
##   - a Minion the town is sure of, or that has the votes already (`passed`), will hang anyway. The Demon loses at most a share of that: it's worth more.
## With no Scion to take over, a vote on the Demon never comes here: evil always tries to save it. `yes` of the `cast` votes so far, which a word said before
## the vote can't know.
static func worth_saving(w, n, mate: String, stakes: float, yes: int = 0, cast: int = 0, passed: bool = false) -> float:
	var against: float = town_case(w, n, mate)
	var alone: float = clampf((float(yes) / cast - 0.5) * 2.0, 0.0, 1.0) if cast >= 2 else 0.0
	var left: float = stakes - Tuning.Evil.ODD_VOTE_COST * (Tuning.Evil.ODD_VOTE_CASE_SHARE * against + (1.0 - Tuning.Evil.ODD_VOTE_CASE_SHARE) * alone)
	if mate == w.demon_id:
		return left * (1.0 - Tuning.Evil.DOOMED_MATE_LOSS * Tuning.Evil.DOOMED_DEMON_SHARE * against)
	return left * (1.0 - Tuning.Evil.DOOMED_MATE_LOSS * (1.0 if passed else against))

## How much someone has publicly acted against the evil team.
static func public_hostility(w, n) -> float:
	var h = 0.0
	for e in w.public_log:
		if e["by"] != n.id or e["kind"] == "clear":
			continue
		for sid in e["subjects"]:
			if w.by_id.has(sid) and w.by_id[sid].is_evil():
				h += Tuning.Evil.PUBLIC_HOSTILITY_VOTE_WEIGHT if e["kind"] == "vote_yes" else 1.0
	return minf(h, Tuning.Evil.PUBLIC_HOSTILITY_CAP)

## Which side evil soul `n` has taken aloud about `target` at this meeting: "for", "against", or "" (Michael,
## Dec 22; playtest 32927: Isolde spoke up for Merrin and rejected the case against her, then voted to
## hang her). The latest counts, so a case it accepts aloud is how it changes its mind. Speaking up,
## answering a case, nominating and voting all look here before they contradict it; each used to weigh
## breaking cover afresh. Kept on the meeting, so it lasts for that meeting alone.
static func said_side(w, n, target: String) -> String:
	return str(w.meeting.get("evil_side", {}).get(n.id, {}).get(target, "")) if n.is_evil() else ""

## `vote`: "yes" when it said aloud that it would vote to hang them, kept until it says anything else of them.
static func note_said(w, n, target: String, side: String, vote: String = "") -> void:
	if not n.is_evil() or side == "" or target in ["", n.id] or not w.meeting.has("nominated"):
		return
	if not w.meeting.has("evil_side"):
		w.meeting["evil_side"] = {}
	if not w.meeting["evil_side"].has(n.id):
		w.meeting["evil_side"][n.id] = {}
	w.meeting["evil_side"][n.id][target] = side
	if vote == "yes":
		w.meeting.get_or_add("evil_vote", {})[n.id + "|" + target] = vote
	elif w.meeting.has("evil_vote"):
		w.meeting["evil_vote"].erase(n.id + "|" + target)

## Whether the last thing evil soul `n` said of `target` at this meeting was that it would vote to hang them.
static func said_yes(w, n, target: String) -> bool:
	return n.is_evil() and str(w.meeting.get("evil_vote", {}).get(n.id + "|" + target, "")) == "yes"

## Its Demon is on the block, and no Scion would take its place: saving it outranks what was said.
static func demon_needs_rescue(w) -> bool:
	var block: String = str(w.meeting.get("block", ""))
	return block != "" and block == w.demon_id and not scion_fallback_active(w)

## True if an info result points toward the evil team.
static func info_implicates(w, e: Dictionary) -> bool:
	for id in Gifts.implicated(e):
		if w.by_id.has(id) and w.by_id[id].is_evil():
			return true
	return false

## `m`: weigh a gift n told evil of in private as if it had claimed it (known_role).
static func _public_threat(w, n, m = null) -> Dictionary:
	var parts = {}
	var role: String = known_role(m, n)
	var claim: float = claim_threat(w, n, m)
	if claim != 0.0:
		parts["info_claim" if role in C.INFO_ROLES else "gift_claim"] = claim
		if role in Tuning.Evil.KILL_IDENTIFIER_ROLES:
			parts["identifier"] = Tuning.Evil.KILL_IDENTIFIER_BONUS
		var cdef = C.role_def(role)
		if cdef != null and cdef.public_threat_bonus != 0.0 and cdef.public_threat_key != "":
			parts[cdef.public_threat_key] = cdef.public_threat_bonus
	for e in n.info_log:
		if e["shared"] and info_implicates(w, e):
			parts["implicates_us"] = Tuning.Evil.KILL_IMPLICATES_US
	return parts

## Whether the town has a public lead on n that could see it hanged rather than killed (Michael,
## Dec 6): it has claimed a burden before the town (each one helps evil while its holder lives:
## a Marked soul reads evil, a Delusional one's readings mislead, an Ill-Omened one courts the
## noose, an Unrequited one shields its beloved), or a Rumormonger's reading shared at the meeting
## names it.
static func _hangable_lead(w, n) -> bool:
	for k in w.burden_claims:
		if str(k).ends_with(":public") and n.id in w.burden_claims[k]:
			return true
	for m in w.npcs:
		if m == n or not (m.claim_public and m.claimed_role == "rumormonger"):
			continue
		for e in m.info_log:
			if e.get("role", "") == "rumormonger" and bool(e.get("shared", false)) and n.id in e.get("data", {}).get("pair", []):
				return true
	return false

## Evil's own record of whom its Poisoner poisoned, by night (Michael, Dec 20: smarter evil 3.1 and
## 3.2). A poisoned gift fails that night and the next day, so a reading from either is one evil
## knows it broke.
static func note_poisoned(w, id: String) -> void:
	if w.evil_plan.is_empty():
		return
	var rec: Dictionary = w.evil_plan.get("poisoned", {})
	if not rec.has(id):
		rec[id] = []
	if not (w.day in rec[id]):
		rec[id].append(w.day)
	w.evil_plan["poisoned"] = rec

## Whether evil knows its own Poisoner broke this reading: poisoned the night it was taken (a day
## gift's reading, the night before).
static func evil_poisoned_reading(w, holder_id: String, e: Dictionary) -> bool:
	var nights: Array = w.evil_plan.get("poisoned", {}).get(holder_id, [])
	var day: int = int(e.get("day", -1))
	# Day D comes before night D: a day reading on day D falls under the night before's poison only
	# (Codex on #1180).
	return ((day - 1) in nights) if e.has("phase") else (day in nights)

## Whether a reading fell while a claimed Ill-Omened soul's hanging might have broken every good
## gift (the night of the hanging and the day after): evil can't tell whether that omen was real, so
## it can't blame the reader.
static func _omen_may_have_broken(w, e: Dictionary) -> bool:
	var day: int = int(e.get("day", -1))
	for pe in w.public_log:
		if str(pe.get("kind", "")) != "omen_hanged":
			continue
		var od: int = int(pe.get("day", -99))
		# The hanging is by day: that night and the next day, not a reading earlier that day (Codex on #1180).
		if (day == od and not e.has("phase")) or (day == od + 1 and e.has("phase")):
			return true
	return false

## Whether a reading evil knows to be false erred toward evil, as a Marked soul among its subjects
## would make it (the Marked reads evil): a Seer's or Diviner's "yes", a Dowser's count too high, a Magistrate's
## answer either way.
static func _false_toward_evil(w, e: Dictionary, holder_id: String = "") -> bool:
	var d: Dictionary = e.get("data", {})
	match str(e.get("role", "")):
		"seer", "diviner":
			return bool(d.get("yes", false))
		"magistrate":
			return true  # a Marked soul in the pair could have tipped "same" or "different" either way
		"dowser":
			var then: Dictionary = FabricationCheck.team_then(w, holder_id, e)
			var evil_there: int = d.get("group", []).filter(func(id): return (str(id) in then.get("evil", [])) if not then.is_empty() else (w.by_id.has(str(id)) and FabricationCheck.evil_as_taken(w.by_id[str(id)], e))).size()
			return int(d.get("count", 0)) > evil_there
	return false

## Smarter evil 3.1, Spare the Delusional (Michael, Dec 20): whether evil takes a good soul to be
## Delusional. Evil knows its team, so it can tell a shared reading that is false
## (FabricationCheck.believed_true: the Seer, Dowser, Diviner, Archivist, Magistrate; sightings never count,
## so its own Changeling's borrowed face can't mislead it; a Seer's false "yes" never does either,
## as its red herring may explain it). It blames the reader's mind when nothing
## else explains the error:
## 1. Not once good souls have claimed as many burdens as are in play: the burden dealt is theirs, so
##    no one is Delusional (one per script today; ScriptDef.secrets_in_play).
## 2. Not a reading its own Poisoner broke that night, nor one from the night or day after a claimed
##    Ill-Omened soul was hanged (evil can't tell whether that omen was real).
## 3. Not an error toward evil with a soul among its subjects who has claimed the Mark: the Mark
##    explains it, and the reader goes back to a normal kill priority.
## 4. Never an Archivist while Marked is on the script (Michael, Dec 22).
static func inferred_delusional(w, n) -> bool:
	if n.is_evil() or w.case_script == null:
		return false
	var sc = w.case_script
	if not ("delusional" in sc.secrets) or int(sc.secrets_in_play) <= 0:
		return false
	# The claims evil has heard: the public ones, and any told privately to the Demon.
	var d = w.demon()
	var claimed: Array = []
	for k in w.burden_claims:
		if str(k).ends_with(":public") or str(k) == "delusional":
			continue
		for id in (Burdens.known_claimants(w, d, str(k)) if d != null else Burdens.public_claimants(w, str(k))):
			if w.by_id.has(id) and not w.by_id[id].is_evil() and not (id in claimed):
				claimed.append(id)
	if claimed.size() >= int(sc.secrets_in_play):
		return false
	# Only a good soul's claimed Mark: a teammate's is a bluff evil knows (Codex on #1180).
	var marked: Array = w.burden_claims.get("marked:public", []).filter(func(id): return w.by_id.has(id) and not w.by_id[id].is_evil())
	for e in n.info_log:
		if not bool(e.get("shared", false)) or bool(e.get("fake", false)):
			continue
		if FabricationCheck.believed_true(w, e, true, n.id) != 0:
			continue
		# A Seer's false "yes" may be its red herring, a good soul that reads as the Demon to a
		# healthy Seer, whom evil can't know: only a false "no" gives it away (Codex on #1180).
		if str(e.get("role", "")) == "seer" and bool(e.get("data", {}).get("yes", false)):
			continue
		# An Archivist shown a Marked soul as a Minion reads the same to evil as a Delusional one, whether or not
		# anyone has claimed the Mark (Michael, Dec 22: never while Marked is on the script).
		if str(e.get("role", "")) == "archivist" and "marked" in sc.secrets:
			continue
		if evil_poisoned_reading(w, n.id, e) or _omen_may_have_broken(w, e):
			continue
		if _false_toward_evil(w, e, n.id) and Gifts.subjects(e).any(func(id): return id in marked):
			continue
		return true
	return false

## Smarter evil 3.2, Poison rather than kill a strong ongoing gift (Michael, Dec 20): a living good
## claimant of a gift that keeps reporting, whose shared readings evil can judge
## (FabricationCheck.keep_true: it knows its team; a Night Watch and a Confessor too, Michael, Dec 23), is
## worth more to evil alive and misleading than dead. Two cases make it worth it:
##   "wrong": a shared reading from a night its own Poisoner poisoned them came out false. The
##     town forgives one wrong night as poison, but from the second it takes the reader for evil or
##     Delusional and weighs their later readings less (Lantern, Dec 20), so more poison compounds it.
##   "clears": at least POISON_KEEP_MIN_CLEARS shared readings, all true and none pointing at evil
##     (a Seer's "no"s, a Dowser's empty crowd, a watch none of evil's crossed): poisoned, its readings start pointing at good souls
##     and away from evil.
## The first night either holds, evil draws once (POISON_KEEP_CHANCE) whether to commit, so it isn't
## predictable, and remembers the answer. Committed, the Poisoner favours them (POISON_KEEP_BONUS,
## after the Veteran combo, before a Warden) and the Demon spares them (KILL_KEEP_POISONED) while a
## Poisoner lives. It breaks off when a reading from a poisoned night still came out true against
## evil, the gift is spent for good, or evil has since taken them for Delusional; a night the gift is
## idle only skips the Poisoner's lean. A soul evil takes for Delusional (3.1) is left alone: poison would
## change nothing. Runs once a night, from whichever of the kill and poison choices comes first.
static func update_poison_keep(w) -> void:
	var plan: Dictionary = w.evil_plan
	if plan.is_empty() or int(plan.get("poison_keep_night", -1)) == w.day:
		return
	plan["poison_keep_night"] = w.day
	var m = w.living_with_role("poisoner")
	if m == null:
		return
	var keep: Dictionary = plan.get("poison_keep", {})
	plan["poison_keep"] = keep
	for n in w.living_good():
		var rdef = C.role_def(n.claimed_role) if n.claim_public else null
		if rdef == null or not rdef.is_ongoing_info():
			continue
		var rec: Dictionary = keep.get(n.id, {})
		if bool(rec.get("on", false)):
			var broke: String = _poison_keep_broken(w, n)
			if broke != "":
				rec["on"] = false
				rec["broken"] = broke
				rec["broken_day"] = w.day
				w.dlog.think(m.id, "poison_keep", "Stops keeping %s poisoned: %s." % [n.name, broke], {"target": n.id, "on": false, "why": broke})
			continue
		if rec.has("drawn"):
			continue
		var why: String = _poison_keep_case(w, n)
		if why == "":
			continue
		rec = {"drawn": w.day, "why": why, "on": w.decision_roll(m, "poison_keep", Tuning.Evil.POISON_KEEP_CHANCE, {"why": why}, n.id)}
		keep[n.id] = rec
		w.dlog.think(m.id, "poison_keep", ("Will keep %s poisoned rather than see them killed: %s." if rec["on"] else "Could keep %s poisoned (%s), but lets the night take its course.") %
			[n.name, "a reading from a night they were poisoned came out wrong, and more will make the town doubt them" if why == "wrong" else "their readings have only cleared good souls; poisoned, they'll start pointing the wrong way"],
			{"target": n.id, "on": rec["on"], "why": why})

## Which case makes keeping n poisoned worth it ("wrong", "clears"), or "".
static func _poison_keep_case(w, n) -> String:
	if not gift_live_tonight(w, n, w.living_with_role("poisoner")) or inferred_delusional(w, n):
		return ""
	# Evidence it would break off on already in hand: no commitment to break tomorrow (Codex on #1187).
	if _poison_keep_broken(w, n) != "":
		return ""
	var judged: int = 0
	var all_clear: bool = true
	for e in n.info_log:
		if not bool(e.get("shared", false)) or bool(e.get("fake", false)):
			continue
		var t: int = FabricationCheck.keep_true(w, e, n.id)
		if t == -1:
			continue
		if t == 0 and evil_poisoned_reading(w, n.id, e):
			return "wrong"
		judged += 1
		if t != 1 or _implicates_then(w, n.id, e):
			all_clear = false
	return "clears" if all_clear and judged >= Tuning.Evil.POISON_KEEP_MIN_CLEARS else ""

## Why evil stops keeping n poisoned, or "": a reading from a poisoned night came out true and
## against evil anyway, the gift is spent for good, or evil now takes them for Delusional.
static func _poison_keep_broken(w, n) -> String:
	# Spent for good, not just idle tonight: a Magistrate with no nomination today reports again
	# tomorrow (Codex on #1187).
	var cdef = C.role_def(str(n.claimed_role))
	if cdef != null and (cdef.kill_claim_spent(w, n) or cdef.public_claim_spent(w.day)):
		return "their gift is spent"
	# Taken for Delusional since: poison would change nothing (3.1; Codex on #1187).
	if inferred_delusional(w, n):
		return "they seem Delusional, so poison would change nothing"
	for e in n.info_log:
		if bool(e.get("shared", false)) and evil_poisoned_reading(w, n.id, e) and FabricationCheck.keep_true(w, e, n.id) == 1 and _implicates_then(w, n.id, e):
			return "a reading from a night they were poisoned still pointed at us"
	return ""

## Whether a reading pointed at evil as its team stood when it was taken (FabricationCheck.team_then),
## else as it stands now.
static func _implicates_then(w, holder_id: String, e: Dictionary) -> bool:
	var then: Dictionary = FabricationCheck.team_then(w, holder_id, e)
	if then.is_empty():
		return info_implicates(w, e)
	return Gifts.implicated(e).any(func(id): return id in then.get("evil", []))

## Whether evil is keeping n poisoned tonight: committed, and a Poisoner lives to do it.
static func kept_poisoned(w, id: String) -> bool:
	return bool(w.evil_plan.get("poison_keep", {}).get(id, {}).get("on", false)) and w.living_with_role("poisoner") != null

## Smarter evil 3.5, Reading an unclaimed walker (Michael, Dec 20): a good soul evil has seen out at
## night (its own glimpse, not its Changeling's borrowed face, nor hearsay) who hasn't claimed a gift
## is likely one of the gifts that walk. Evil weighs it at the average worth of those it could be, as
## public_claim_value scores a claim tonight: the walking good gifts on the script, less evil's bluffs
## (not in play), gifts good souls have claimed, and gifts already spent; plus the Unrequited, the
## burden that walks, worth nothing to a kill and weighed by how likely it is the burden in play. No
## scale-down and no seen-twice rule (Michael, Dec 20: the Night Watch is that dangerous, and games
## are too short to wait for a second sighting). Returns {"value", "gifts"}; value 0 when none fit.
static func walker_gift_value(w, n) -> Dictionary:
	var sc = w.case_script
	if sc == null:
		return {"value": 0.0, "gifts": []}
	var d = w.demon()
	if n.id in (Burdens.known_claimants(w, d, "unrequited") if d != null else Burdens.public_claimants(w, "unrequited")):
		return {"value": 0.0, "gifts": []}  # it has said why it walks
	var claimed: Array = []
	for pc in w.standing_claims():
		if pc["who"] != n.id and w.by_id.has(pc["who"]) and not w.by_id[pc["who"]].is_evil():
			claimed.append(str(pc["role"]))
	for o in w.npcs:
		if o != n and not o.is_evil():
			claimed.append(known_role(d, o))
	var gifts: Array = []
	var total: float = 0.0
	for r in sc.town:
		var rdef = C.role_def(r)
		if rdef == null or not rdef.night_walk or str(C.ROLES.get(r, {}).get("align", "")) != "good":
			continue
		if r in w.bluffs or r in claimed or rdef.public_claim_spent(w.day):
			continue
		gifts.append(r)
		total += public_claim_value(r, w.day)
	var weight: float = float(gifts.size())
	var p_unreq: float = _unrequited_chance(w)
	if p_unreq > 0.0:
		gifts.append("unrequited")
		weight += p_unreq  # worth nothing to a kill: it only dilutes the average
	return {"value": snappedf(total / weight, 0.01) if weight > 0.0 else 0.0, "gifts": gifts}

## What a Clerk's word that "one of A and B is the Warden" makes `n` worth to the Demon `d` (Michael, Dec 26; docs/roles/clerk.md): a bit more, for
## each of the two who could hold a gift it wants dead. A share of what claiming that gift would be worth, halved while the other of the pair could be
## the one instead. Nothing for someone it knows a gift of (`role`), once evil knows somebody good who claims the named gift, or from its own team's Clerk. Only a
## reading it has heard, before the town or in private, and that its Clerk still stands by.
static func clerk_pair_lead(w, d, n, role: String) -> float:
	if role != "":
		return 0.0
	var best: float = 0.0
	for src in w.npcs:
		if src.is_evil():
			continue
		for e in src.info_log:
			var pair: Array = e.get("data", {}).get("pair", [])
			if str(e.get("role", "")) != "clerk" or not n.id in pair or e.get("disowned", false) or Gifts.withdrawn(e):
				continue
			var night: int = int(e.get("day", -1))
			# Heard with no name attached counts too: the Demon still knows both names and the gift (Codex on #1692). It must have heard this very reading.
			if not told_town(w, src.id, night, "clerk") and not d.intel.values().any(func(it): return str(it.get("kind", "")) == "heard_reading" and str(it.get("about", "")) == src.id \
					and str(it.get("role", "")) == "clerk" and it.get("entry") is Dictionary and int(it["entry"].get("day", -1)) == night \
					and it["entry"].get("data", {}).get("pair", []) == pair and plausibly_heard(d, it)):
				continue
			var named: String = str(e.data.get("role", ""))
			if not known_claimants(w, d, named).is_empty():
				continue
			var share: float = Tuning.Evil.KILL_CLERK_PAIR_SHARE
			var other: Array = pair.filter(func(id): return id != n.id and w.by_id.has(id))
			if not other.is_empty() and not other[0] in w.evil_team().map(func(m): return m.id) and known_role(d, w.by_id[other[0]]) == "":
				share *= 0.5
			best = maxf(best, snappedf(public_claim_value(named, w.day) * share, 0.01))
	return best

## How likely the burden in play is the Unrequited, as evil can tell: one of the script's burdens
## nobody good has claimed, each as likely; 0 once good souls have claimed every burden in play, or
## the Unrequited isn't on the script.
static func _unrequited_chance(w) -> float:
	var sc = w.case_script
	if not ("unrequited" in sc.secrets) or int(sc.secrets_in_play) <= 0:
		return 0.0
	var d = w.demon()
	var claimed_kinds: Array = []
	var claimers: Array = []  # good souls who've claimed a burden evil has heard of
	for k in w.burden_claims:
		if str(k).ends_with(":public"):
			continue
		for id in (Burdens.known_claimants(w, d, str(k)) if d != null else Burdens.public_claimants(w, str(k))):
			if w.by_id.has(id) and not w.by_id[id].is_evil():
				if not (str(k) in claimed_kinds):
					claimed_kinds.append(str(k))
				if not (id in claimers):
					claimers.append(id)
	if claimers.size() >= int(sc.secrets_in_play):
		return 0.0  # the burdens in play are all claimed: an Unrequited claimer's walks are explained, and no one else's are
	var open: Array = sc.secrets.filter(func(k): return not (k in claimed_kinds))
	return 1.0 / float(open.size()) if "unrequited" in open else 0.0

## Whether evil has seen n out at night with its own eyes (gather_night_intel's walker notes). A
## teammate's note shared with it (share_intel copies it whole) is hearsay to it: only its own
## counts (Codex on #1206).
static func seen_walking(m, id: String) -> bool:
	for k in m.intel:
		var it: Dictionary = m.intel[k]
		if it.get("kind", "") == "walker" and it.get("about", "") == id and bool(it.get("seen", false)) and str(it.get("from", "")) == m.id:
			return true
	return false

## What a public claim is worth to the Demon, before the first-night drop: KILL_INFO_CLAIM
## for an info gift, or its KILL_CLAIM_BY_ROLE entry; nothing once a one-shot is spent, or
## for a Sexton whose bell evil has heard of (Michael, Nov 20).
static func claim_threat(w, n, m = null) -> float:
	var r: String = known_role(m, n)
	var table: Dictionary = Tuning.Evil.KILL_CLAIM_BY_ROLE
	if not (r in C.INFO_ROLES or table.has(r)):
		return 0.0
	var cdef = C.role_def(r)
	if cdef != null and cdef.kill_claim_spent(w, n):
		return 0.0
	if r == "sexton" and int(w.evil_plan.get("bell_believed", -1)) >= 0:  # what evil has heard, not the truth
		return 0.0
	return float(table.get(r, Tuning.Evil.KILL_INFO_CLAIM))

## What a living soul's public claim is worth to the Demon's kill, as choose_kill_target scores
## it: claim_threat, plus the shared identifier bonus and the gift's own public-threat bonus (the
## Registrar's), and nothing for a first-night gift once its knowledge is out (day 1 on). For
## evil's choice to keep such a claimant as its Demon frame (Beadle; Michael, Dec 13), which may
## read the truth. The judge reads the same list from public facts alone: public_claim_value.
static func kill_claim_value(w, n) -> float:
	var claim: float = claim_threat(w, n)
	if claim == 0.0:
		return 0.0
	if n.claimed_role in C.INFO_ROLES and C.ROLES.get(n.claimed_role, {}).get("first_night", false) and w.day >= 1:
		claim = Tuning.Evil.KILL_SPENT_INFO_CLAIM
	if n.claimed_role in Tuning.Evil.KILL_IDENTIFIER_ROLES:
		claim += Tuning.Evil.KILL_IDENTIFIER_BONUS
	var cdef = C.role_def(n.claimed_role)
	if cdef != null and cdef.public_threat_bonus != 0.0 and cdef.public_threat_key != "":
		claim += cdef.public_threat_bonus
	return claim

## What a public claim of `role` is worth to the Demon's kill on night `night`, as the town can
## tell from the public record alone, for the judge's spared-suspicion reading (Connections.spared;
## Michael, Dec 13). The same list as kill_claim_value, but never the holder's private state (an
## Coroner's assignment) or evil's own beliefs (the Sexton's bell): two equal public accounts get
## equal worth (Codex on #1012). A function of the role and the night only, so a past night's worth
## never changes later (Codex on #1012).
static func public_claim_value(role: String, night: int) -> float:
	var table: Dictionary = Tuning.Evil.KILL_CLAIM_BY_ROLE
	if not (role in C.INFO_ROLES or table.has(role)):
		return 0.0
	if role in C.INFO_ROLES and C.ROLES.get(role, {}).get("first_night", false) and night >= 1:
		return Tuning.Evil.KILL_SPENT_INFO_CLAIM
	var cdef = C.role_def(role)
	if cdef != null and cdef.public_claim_spent(night):
		return 0.0
	var claim: float = float(table.get(role, Tuning.Evil.KILL_INFO_CLAIM))
	if role in Tuning.Evil.KILL_IDENTIFIER_ROLES:
		claim += Tuning.Evil.KILL_IDENTIFIER_BONUS
	if cdef != null and cdef.public_threat_bonus != 0.0 and cdef.public_threat_key != "":
		claim += cdef.public_threat_bonus
	return claim

## Whether evil knows of a living Warden claimant other than its own Demon.
static func _warden_known(w, d) -> bool:
	return w.standing_claims().any(func(pc): return pc["role"] == "warden" and w.by_id[pc["who"]].alive and pc["who"] != d.id) \
		or known_claimants(w, d, "warden").any(func(id): return w.by_id[id].alive)

## What makes `n` worth killing to the Demon, luck aside: the one list every Demon weighs its victims by
## ("the general demon priority should be roughly the same for all demons, unless their specific mechanics demand
## otherwise"; Michael, Dec 23). `by_night` is false for the Hexer's choice of a place by day, which leaves out what
## only a walk to their door brings (living alone) and the hungry mood's luck.
static func kill_parts(w, d, n, warden_claimed: bool, by_night: bool = true) -> Dictionary:
	var plan: Dictionary = w.evil_plan
	# The gift it knows they claim, before the town or in private: weighed the same (known_role; Michael, Dec 23).
	var role: String = known_role(d, n)
	var parts = _public_threat(w, n, d)
	var gs_held: bool = role == "gainsayer" and load("res://sim/roles/gainsayer.gd").held_known(n)
	if parts.has("info_claim") and C.ROLES.get(role, {}).get("first_night", false) and w.day >= 1:
		# Their start knowledge is already out: less of a threat than a gift that keeps reporting,
		# and killing them unsays nothing they've shared.
		parts["info_claim"] = Tuning.Evil.KILL_SPENT_INFO_CLAIM
		# Unless it's a Gainsayer the town has heard is keeping something back (Beadle, adopted by Michael, Dec 24).
		if gs_held:
			parts["info_claim"] = Tuning.Evil.KILL_GAINSAYER_HELD_SHARE * public_claim_value("seer", 0)
	# Having shared a reading that points at evil doesn't count (Michael, Dec 22): the gift they claim covers
	# it, and a murder makes the town believe their old readings more.
	parts.erase("implicates_us")
	if gift_used_up(w, n, d) and not gs_held:
		parts["gift_spent"] = Tuning.Evil.KILL_GIFT_SPENT
	var hostile = known_hostility(w, d, n)
	if hostile > 0.0:
		parts["publicly_against_us"] = snappedf(hostile * Tuning.Evil.KILL_HOSTILITY_SCALE, 0.01)
	var known = intel_threat(d, n.id)
	# Nor does a reading told to evil itself, whether or not they've claimed the gift: this ends the exception
	# #1300 made for one told in private before a claim (Michael, Dec 23).
	var counted: float = kill_threat(d, n.id)
	if counted > 0.0:
		parts["known_threat"] = counted
	var alone: bool = by_night  # nobody sees a Hexer come or go
	for m in w.living():
		if m != n and m.home_block == n.home_block:
			alone = false
	if alone:
		parts["lives_alone"] = Tuning.Evil.KILL_LIVES_ALONE
	match plan["mood"]:
		"vengeful":
			if d.npc_trust.get(n.id, 0.5) < 0.4:
				parts["mood_vengeful"] = Tuning.Evil.KILL_VENGEFUL_BONUS
		"cunning":
			var sg_id: String = str(plan.get("scapegoat", ""))
			if sg_id != "" and w.by_id.has(sg_id) and n.home_block == w.by_id[sg_id].home_block:
				parts["mood_cunning_frame"] = Tuning.Evil.KILL_CUNNING_BONUS
		"hungry" when by_night:
			parts["mood_hungry"] = snappedf(w.rng.randf() * Tuning.Evil.KILL_HUNGRY_MAX, 0.01)
	# Two frames (section 7): the Demon frame is spared as the scapegoat was; the Minion frame
	# (the scapegoat) only MINION_FRAME_KILL_SPARE of that (Michael, Dec 12).
	if w.living().size() > 4:
		if EvilFrames.one_frame(w):
			if n.id == plan["scapegoat"]:
				parts["keep_scapegoat"] = Tuning.Evil.KILL_KEEP_SCAPEGOAT
		elif n.id == str(plan.get("demon_frame", "")):
			# Spared suspicion (Michael, Dec 13): a strong claimant kept as the Demon frame is
			# spared harder each kill night they've survived, unless their reading named the Demon.
			var grow: int = 0 if known > 0.0 else spared_frame_nights(w, n)
			parts["keep_demon_frame"] = Tuning.Evil.KILL_KEEP_SCAPEGOAT * (1.0 + Tuning.Evil.SPARED_FRAME_NIGHT_GROWTH * grow)
		elif n.id == plan["scapegoat"]:
			parts["keep_scapegoat"] = Tuning.Evil.KILL_KEEP_SCAPEGOAT * Tuning.Evil.MINION_FRAME_KILL_SPARE
	if n.id == str(plan.get("omen_holder", "")):
		parts["omen_holder_better_hanged"] = Tuning.Evil.OMEN_KNOWN_KILL_PENALTY  # better hanged than killed (Michael, Nov 22)
	elif _hangable_lead(w, n):
		# A claimed burden or a Rumormonger's naming has the town's eye on them: if the town
		# suspects them enough, a hanging may take them instead (Michael, Dec 6).
		var heat: float = room_heat(w, n)
		if heat >= Tuning.Evil.KILL_BETTER_HANGED_MIN_HEAT:
			parts["better_hanged"] = snappedf(Tuning.Evil.KILL_BETTER_HANGED * heat, 0.01)
	if role == "" and seen_walking(d, n.id):
		# An unclaimed soul seen out at night: likely a walking gift (Michael, Dec 20; smarter evil 3.5).
		var wv: Dictionary = walker_gift_value(w, n)
		if float(wv["value"]) > 0.0:
			parts["unclaimed_walker"] = float(wv["value"])
	var lead: float = clerk_pair_lead(w, d, n, role)
	if lead > 0.0:
		parts["clerk_pair"] = lead
	if kept_poisoned(w, n.id):
		# Kept poisoned: worth more to evil alive and misleading (Michael, Dec 20; smarter evil 3.2).
		parts["kept_poisoned"] = Tuning.Evil.KILL_KEEP_POISONED
	if inferred_delusional(w, n):
		# A Delusional soul's readings mislead the town while it lives: spare it, whatever the town
		# thinks of it (Michael, Dec 20: a flat spare, not the heat-gated better-hanged rule; smarter evil 3.1).
		parts["inferred_delusional"] = Tuning.Evil.KILL_INFERRED_DELUSIONAL
	var fails: int = plan["failed"].filter(func(x): return x == n.id).size()
	var vet = believed_veteran(w, n)
	var poisoner_up = w.living_with_role("poisoner") != null
	if vet and fails >= 1 and n.id in plan.get("vet_suspects", []) + _claimed_vets(w):
		# The Veteran survives only the first attack: that's spent now.
		parts["veteran_spent"] = Tuning.Evil.KILL_VETERAN_SPENT
	elif vet and (poisoned_tonight(w, n.id) if by_night else poisoner_up):
		# Survives the first attack... unless the Poisoner breaks the gift first.
		parts["veteran_with_poison"] = Tuning.Evil.KILL_VETERAN_WITH_POISON
	elif vet:
		parts["veteran_first_attack_wasted"] = Tuning.Evil.KILL_VETERAN_UNPOISONED
	elif fails > 0 and failed_kill_explained(w, n):
		parts["failed_before"] = Tuning.Evil.KILL_FAILED_PENALTY * fails
	elif fails > 0:
		parts["failed_explained_away"] = 0.0  # whoever saved them is gone (Michael, Dec 21; playtest 73956)
	if n.id in plan["spared"] and w.living().size() > 4:
		parts["spared_keep_to_frame"] = Tuning.Evil.KILL_SPARED_KEEP
	if warden_claimed and role in C.INFO_ROLES:
		parts["likely_warded"] = Tuning.Evil.KILL_LIKELY_WARDED
	if _knows_promised_ward_tonight(d, n.id, w.day):
		parts["promised_ward"] = Tuning.Evil.KILL_PROMISED_WARD_PENALTY
	# The Demon asked the player who they're sure is good: killing the one named would point
	# back at the asker (Michael, Dec 16; sim/npc_questions.gd).
	var named_good: float = load("res://sim/npc_questions.gd").kill_part(w, n)
	if named_good != 0.0:
		parts["player_named_good"] = named_good
	var caution: float = plan.get("caution", 0.0)
	if caution > 0.05:
		var profile = 0.0
		var seen_threat: Dictionary = _public_threat(w, n, d)
		seen_threat.erase("implicates_us")
		for k in seen_threat:
			profile += seen_threat[k]
		if profile > 0.0:
			parts["caution_low_profile"] = snappedf(-caution * minf(profile, Tuning.Evil.KILL_CAUTION_PROFILE_CAP) * Tuning.Evil.KILL_CAUTION_SCALE, 0.01)
	# An early claim to find evil may be bait. It goes by the stronger of that and its caution after a failed attack, never both (Michael, Jan 1).
	var wary: float = load("res://sim/bait.gd").wariness(w, d, n, role, float(parts.get("info_claim", 0.0)) + float(parts.get("identifier", 0.0)))
	if wary < float(parts.get("caution_low_profile", 0.0)):
		parts.erase("caution_low_profile")
		parts["maybe_bait"] = snappedf(wary, 0.01)
	return parts

## The same, summed, for the Hexer (above).
static func hex_worth(w, d, n) -> float:
	var total: float = 0.0
	var parts: Dictionary = kill_parts(w, d, n, _warden_known(w, d), false)
	for k in parts:
		total += float(parts[k])
	return total

## Whether the Demon would expect an attack on them tonight to fail: a suspected Veteran whose one save is unspent and
## whose gift isn't broken, or someone the Demonologist has promised to ward.
static func _expects_to_survive(w, d, n) -> bool:
	return (believed_veteran(w, n) and not (n.id in w.evil_plan["failed"]) and not poisoned_tonight(w, n.id)) or _knows_promised_ward_tonight(d, n.id, w.day)

## "The Demon goes for a claimed Coroner before the person it chose, if that Coroner hasn't had its reading and has named them" (Michael, Dec 29;
## docs/design/reveal_timing.md): about to kill `target`, the Coroner it knows to have chosen them, or "". It hears whom only from an evil soul the Coroner told,
## the town being told nothing of the choice. Not one it expects to survive the attack.
static func coroner_first(w, d, target: String) -> String:
	for c in w.living_good():
		if c.id == target or known_role(d, c) != "coroner" or c.info_log.any(func(e): return str(e.get("role", "")) == "coroner" and not e.get("data", {}).get("assigned", false) and told_town(w, c.id, int(e.get("day", -1)), "coroner")) \
				or _expects_to_survive(w, d, c):
			continue
		if d.intel.values().any(func(it): return str(it.get("kind", "")) == "heard_reading" and str(it.get("about", "")) == c.id and it.get("entry") is Dictionary \
				and it.entry.get("data", {}).get("assigned", false) and str(it.entry.data.get("target", "")) == target and plausibly_heard(d, it)):
			return c.id
	return ""

static func choose_kill_target(w) -> String:
	ensure_scapegoat(w)
	update_poison_keep(w)
	var d = w.demon()
	var plan: Dictionary = w.evil_plan
	var scores = {}
	var observed = {}
	var best = ""
	var best_s = -99.0
	var warden_claimed: bool = _warden_known(w, d)
	var augur: String = augur_target(w)
	var pool: Array = w.living_good().filter(func(n): return n.breath_doom_night < 0)
	# The Poisoner has struck, and killing its victim would waste the poison: the Demon passes over them (Michael, Dec 24:
	# "have the Demon avoid killing the Poisoner's target"). Not a suspected Veteran whose one save is unspent, poisoned so as
	# to be killed (one who has survived an attack already is like anyone else: Bailiff's review of #1436); nor the
	# one who can only be the Augur that read it Hot (Michael, Dec 23); nor when nobody else is left to kill.
	# The Maniac doesn't care whom it kills (Michael, Dec 24): it may take someone just poisoned.
	var careful: bool = w.night_killer() == d
	var luck: float = Tuning.Evil.KILL_NOISE if careful else Tuning.Evil.KILL_NOISE_MANIAC   # whom it picks is much more random (Michael, Dec 25)
	var spare: Array = pool.filter(func(n): return careful and n.id != augur and poisoned_tonight(w, n.id) and not (believed_veteran(w, n) and not (n.id in plan["failed"])))
	# If everyone else would survive the attack as far as it knows, it kills the poisoned one after all (Michael, Dec 24).
	var others: Array = pool.filter(func(n): return not (n in spare))
	if not spare.is_empty():
		pool = spare if others.all(func(n): return _expects_to_survive(w, d, n)) else others
	# What the two settled today comes first, unless the poison it rested on never landed, or the Augur is found out (Michael, Dec 24).
	# The bell can stop it (Bailiff on #1476).
	var agreed: Dictionary = Teamwork.agreed(w)
	var settled: String = str(agreed.kill) if augur == "" and agreed.has("kill") and w.by_id[agreed.kill] in pool \
		and (not Teamwork.rests_on_poison(agreed) or poisoned_tonight(w, str(agreed.poison))) else ""
	for n in pool:
		var parts: Dictionary = kill_parts(w, d, n, warden_claimed)
		var noise_draw = w.rng.randf()
		parts["noise"] = snappedf(noise_draw * luck, 0.01)
		var total = 0.0
		for k in parts:
			total += parts[k]
		if w.dlog.live_feed != null and w.dlog.live_feed.enabled:
			observed[n.id] = {"score": total, "raw_draw": noise_draw, "noise": parts["noise"], "parts": parts.duplicate()}
		scores[n.id] = {"total": snappedf(total, 0.01), "parts": parts}
		if total > best_s:
			best_s = total
			best = n.id
	var pick_before_proof: String = best  # for the log only (the sweep's kill-switch count)
	best = _weigh_kill_proof(w, scores, observed, best)
	if best != "":
		best_s = scores[best]["total"]
	if augur != "" and scores.has(augur):
		best = augur
		best_s = scores[augur]["total"]
	else:
		augur = ""
		if settled != "":
			best = settled
			best_s = scores[settled]["total"]
		var first: String = coroner_first(w, d, best) if careful else ""
		if first != "" and scores.has(first):
			w.dlog.think(d.id, "kill_coroner_first", "%s says they chose %s, and has read nothing yet: they go first." % [w.by_id[first].name, w.by_id[best].name], {"coroner": first, "chosen": best})
			best = first
			best_s = scores[first]["total"]
	w.observe_ranked(d, "kill_ranking", observed, best, luck)
	# Now and then the demon does something nobody would predict: it passes over its top
	# three and takes someone else.
	var zag = false
	var weighed_pick: String = best  # for the log only
	if w.decision_roll(d, "unpredictable_kill", Tuning.Evil.KILL_UNPREDICTABLE_CHANCE) and scores.size() > 3 and augur == "":
		var order: Array = scores.keys()
		order.sort_custom(func(x, y): return scores[x]["total"] > scores[y]["total"])
		var rest: Array = order.slice(3).filter(func(x): return scores[x]["total"] > -5.0)
		if not rest.is_empty():
			best = w.decision_pick(d, "unpredictable_kill_target", rest)
			best_s = scores[best]["total"]
			zag = true
	w.dlog.think(d.id, "kill_choice", "Demon targets %s (score %.2f)%s." % [best, best_s, " (an unpredictable choice: skipped its top three)" if zag else (" (the only one who can be the Augur that read it Hot)" if augur != "" else "")], {"scores": scores, "caution": plan.get("caution", 0.0), "zag": zag,
		# The picks before and after weighing what the kill would prove, for the sweep (Codex on #1145;
		# Michael, Dec 20). Log only.
		"pick_before_proof": pick_before_proof, "pick": weighed_pick, "chosen": best, "poisoned": spare.map(func(n): return n.id)})  # chosen: after any unpredictable choice (Codex on #1199)
	plan["caution"] = plan.get("caution", 0.0) * Tuning.Evil.KILL_CAUTION_DECAY  # fades over the next nights
	return best

## What each kill would prove (Michael, Dec 10; playtest 73881, note 8: killing Fenwick made the
## town trust the readings that closed the case). Of its top three targets, those within reach of the
## first (no further behind than this could take off), the Demon asks how likely the town would think
## it is the Demon if that one died tonight (FabricationCheck.demon_after_death: only the readings
## already shared, weighed as the town weighs them, so it knows nothing the town doesn't, not even
## which readings evil broke), and marks each down by how much worse that is than the kindest of them.
## Its own neck first (Michael, Dec 11): a death that clears a Minion but narrows the field onto the
## Demon is a bad one, and one that firms up a reading clearing the Demon is a good one, a Minion's
## exposure counting for nothing. Compared with each other, not with nobody
## dying, since any death narrows the search a little. Returns the best target.
##
## A third target out of reach isn't a kill it would make, so it's no yardstick either: measured
## against a far kinder death, the first two could both lose the most there is to lose, and the
## difference between them would vanish (Codex on #917 asked).
##
## Judged only when it could change the choice: something has been shared, and the runner-up is
## within reach. A Demon that kills by day (the Hexer) doesn't choose its victim this way.
static func _weigh_kill_proof(w, scores: Dictionary, observed: Dictionary, best: String) -> String:
	if scores.size() < 2:
		return best
	var most: float = Tuning.Evil.KILL_PROOF_MAX * (1.0 if str(w.evil_plan.get("mood", "")) == "cunning" else Tuning.Evil.KILL_PROOF_HEEDLESS)
	var order: Array = scores.keys()
	order.sort_custom(func(x, y): return scores[x]["total"] > scores[y]["total"] or (scores[x]["total"] == scores[y]["total"] and x < y))
	var top: Array = order.slice(0, 3).filter(func(x): return scores[x]["total"] > scores[order[0]]["total"] - most)
	if top.size() < 2:
		return best
	var cards: Array = FabricationCheck.public_cards(w)
	if cards.is_empty():
		return best
	var guilt: Dictionary = {}
	for id in top:
		var seen: float = FabricationCheck.demon_after_death(w, id, cards, str(w.demon_id))
		if seen < 0.0:
			return best  # the public record fits no town at all: nothing to compare
		guilt[id] = seen
	var kindest: float = guilt.values().min()
	for id in top:
		var off: float = snappedf(-most * minf((guilt[id] - kindest) / Tuning.Evil.KILL_PROOF_FULL, 1.0), 0.01)
		if off != 0.0:
			scores[id]["parts"]["what_it_proves"] = off
			scores[id]["total"] = snappedf(scores[id]["total"] + off, 0.01)
			if observed.has(id):
				observed[id]["score"] += off
				observed[id]["parts"]["what_it_proves"] = off
	var pick: String = best
	for id in top:
		if scores[id]["total"] > scores[pick]["total"]:
			pick = id
	return pick

static func _claimed_vets(w) -> Array:
	return known_claimants(w, w.demon(), "veteran")

## Whether evil believes this person is the Veteran: they claimed it, before the town or to evil, or an
## attack on them failed with no Warden or ward in sight.
static func believed_veteran(w, n) -> bool:
	var vets: Array = _claimed_vets(w)
	if n.id in vets:
		return true
	# Another soul outside evil's team has claimed the Veteran: there's only one, so a failed kill on
	# this one wasn't that (Michael, Dec 21; playtest 73956).
	if not vets.is_empty():
		return false
	return n.id in w.evil_plan.get("vet_suspects", [])

## Whether a failed kill on n still has a protector who could save them again (Michael, Dec 21;
## playtest 73956: the Demon held its failed-kill penalty against Agnes all game, after the claimed
## Warden died and another soul claimed the Veteran). Evil reasons from what it knows:
## - a living soul glimpsed at a failed kill's door (warden_suspects), or a living soul outside its
##   team who has claimed the Warden: yes;
## - else, room for one nobody has claimed: the Warden on the script, not among evil's bluffs (not
##   in play), and no soul outside evil's team has claimed it, living or dead: yes;
## - else no: whoever saved them is gone, and the penalty lifts.
## A Veteran is weighed apart (believed_veteran), and the player's ward is single-use and never
## counted as a failure.
static func failed_kill_explained(w, n) -> bool:
	for id in w.evil_plan.get("warden_suspects", []):
		if id != n.id and w.by_id.has(id) and w.by_id[id].alive:
			return true
	# The gifts that stop a night kill at someone else's door: the Warden (the Martyr and Sexton
	# protect from the noose and the bell, not the Demon).
	var protect_roles: Array = ["warden"]
	for r in protect_roles:
		if known_claimants(w, w.demon(), r).any(func(id): return id != n.id and w.by_id[id].alive):
			return true
	var sc = w.case_script
	for r in protect_roles:
		if sc != null and not (r in sc.town):
			continue
		if r in w.bluffs:
			continue
		if not known_claimants(w, w.demon(), r).is_empty():
			continue
		return true
	return false

## Whether n's claimed gift is used up for good, not just idle tonight: a first-night gift from day 1 on, or a
## one-shot already spent. Not the Veteran or the Sexton, which the Demon weighs by rules of their own.
static func gift_used_up(w, n, m = null) -> bool:
	var role: String = known_role(m, n)
	if role in ["", "veteran", "sexton"]:
		return false
	var rdef = C.role_def(role)
	return rdef != null and ((rdef.first_night and w.day >= 1) or rdef.kill_claim_spent(w, n))

## Whether poisoning this person tonight would stop anything. Gifts of the first night only
## are spent after it; the Gravedigger only works after an execution; the Veteran only
## matters if attacked. Judged from what evil knows: the gift it knows they claim (known_role; else assume it's live).
static func gift_live_tonight(w, n, m = null) -> bool:
	var role: String = known_role(m, n)
	if role == "":
		return true
	var rdef = C.role_def(role)
	if rdef != null:
		return rdef.gift_live_tonight(w, n)
	return true

## A faked quiet night (Michael, Dec 20 and 22; smarter evil 3.4): the dead soul whose home the Demon
## walks to tonight instead of killing, or "". It backs an evil soul's Warden bluff (every quiet night
## is a save it can claim) or Veteran bluff (it survived the attack: Veteran.generate_bluff_reading).
## `kill_t` is whom it would have killed. Conditions, all approved with the design:
##   - the ordinary Demon, or the Vindictus, which kills as it does (Dec 24): a Hexer never walks, a Breathstealer's kill comes a night late, and a
##     hunting Maniac leaves the Demon at home (World._resolve_night doesn't ask);
##   - once a game, at FAKE_QUIET_CHANCE on each night it could;
##   - night 2 or later with a dead soul to "attack", and five or more alive: below that the kill is
##     worth more than the story;
##   - the bluffer is alive and no good soul has claimed its gift;
##   - nobody evil badly needs dead: no living soul's shared reading points at evil, and none is at the
##     top of the Demon's own scale of threats (several reasons at once; one glimpse or hint isn't), nor known for the Augur that read it Hot.
static func fake_quiet_target(w, kill_t: String, poison_t: String = "") -> String:
	var plan: Dictionary = w.evil_plan
	var d = w.demon()
	if plan.is_empty() or d == null or not d.alive or not str(d.role) in ["demon", "vindictus"] or plan.has("fake_quiet"):
		return ""
	if w.day < 2 or w.living().size() < Tuning.Evil.FAKE_QUIET_MIN_ALIVE:
		return ""
	if w.living_good().any(func(n): return kill_threat(d, n.id) >= Tuning.Evil.INTEL_THREAT_CAP or _public_threat(w, n).has("implicates_us")):
		return ""
	if augur_target(w) != "":
		return ""   # whoever can only be the Augur that read it Hot is the night's first target (docs/roles/augur.md; maintenance report, Dec 28, A11)
	var pick: Dictionary = {}
	for m in w.evil_team():
		var role: String = str(plan["bluffs"].get(m.id, ""))
		if not m.alive or not role in ["warden", "veteran"] or (str(m.claimed_role) != "" and str(m.claimed_role) != role):
			continue
		if w.standing_claims().any(func(pc): return pc["role"] == role and w.by_id.has(pc["who"]) and not w.by_id[pc["who"]].is_evil()):
			continue
		# Nor for a Veteran that has already told of an attack, since a real one survives only one (Codex on #1772).
		if role == "veteran" and (_fake_attack_block(w, m) == "" or C.role_def("veteran").has_attack_story(m)):
			continue
		var homes: Array = _fake_quiet_homes(w, d, m, role)
		if m != d and str(m.role) == "poisoner" and role == "warden" and w.by_id.has(poison_t):
			# A Poisoner bluffing the Warden is out at its target's block, and can only have guarded a door there: a
			# sighting of the Demon on that block would fit the save (Codex on #1243).
			# And somebody there has to be worth a save, or the night is wasted (Michael, Dec 31).
			homes = homes.filter(func(x): return x.home_block != w.by_id[poison_t].home_block and _save_to_claim_on(w, w.by_id[poison_t].home_block))
		if not homes.is_empty():
			pick = {"who": m.id, "role": role, "homes": homes}
			break
	if pick.is_empty():
		return ""
	plan["fake_quiet_chances"] = int(plan.get("fake_quiet_chances", 0)) + 1
	if not w.decision_roll(d, "fake_quiet", Tuning.Evil.FAKE_QUIET_CHANCE, {"bluffer": pick.who, "bluff": pick.role}, kill_t):
		return ""
	var dead = w.decision_pick(d, "fake_quiet_home", pick.homes)
	var st: Dictionary = standing_among_good(w, w.by_id[pick.who])  # for the sweep's before and after only
	plan["fake_quiet"] = {"night": w.day, "who": pick.who, "role": pick.role, "dead": dead.id, "spared": kill_t, "susp": st.susp, "trust": st.trust}
	w.dlog.add("fake_quiet", d.id, dead.id, {"night": w.day, "bluffer": pick.who, "bluff": pick.role, "spared": kill_t},
		"%s fakes a quiet night at the home of %s, already dead, to back %s's bluff as the %s. %s would have died." % [d.name, dead.name,
		"its own" if pick.who == d.id else w.by_id[pick.who].name, C.role_name(pick.role), w.by_id[kill_t].name if w.by_id.has(kill_t) else "Someone"])
	return dead.id

## How the living good see n: their mean suspicion of it and trust in it. Measurement only.
static func standing_among_good(w, n) -> Dictionary:
	var goods: Array = w.living_good().filter(func(l): return l != n)
	var s: float = 0.0
	var t: float = 0.0
	for l in goods:
		s += clampf(float(l.suspicion.get(n.id, 0.0)), 0.0, 1.0)
		t += float(l.npc_trust.get(n.id, 0.5))
	return {"susp": s / maxf(1.0, goods.size()), "trust": t / maxf(1.0, goods.size())}

## Whether anyone living on `block` is good and not one of evil's frames: a save a Warden bluffer would claim (Warden._worth_saving).
static func _save_to_claim_on(w, block: String) -> bool:
	return w.living_good().any(func(l): return l.home_block == block and not EvilFrames.is_frame(w, l.id))

## The dead souls whose homes suit a faked quiet night behind m's bluff. The Demon is really out and may
## be seen there, so: a Demon bluffing the Warden goes where a good person still lives whose save it would claim,
## so as not to give up a kill for a story it won't tell (Michael, Dec 31: never its frame's). That makes the faked night he approved on Dec 20 rarer: possible in 5 of 15 test deals that
## allowed it before (Michael, Dec 31: "Yes, keep it"). Behind a teammate's
## bluff it keeps off that teammate's block, so a sighting of it doesn't fit the attack or the guard they'll tell of; a Demon bluffing the Veteran stays on its own block if it
## can, since it will say it was home.
static func _fake_quiet_homes(w, d, m, role: String) -> Array:
	var dead: Array = w.npcs.filter(func(x): return not x.alive)
	if m == d and role == "warden":
		return dead.filter(func(x): return _save_to_claim_on(w, x.home_block))
	if m == d:
		var near: Array = dead.filter(func(x): return x.home_block == d.home_block)
		return near if not near.is_empty() else dead
	return dead.filter(func(x): return x.home_block != m.home_block)

## The block an evil Veteran bluffer says its attacker came from: the Demon frame's, else its other
## frame's; never the block the Demon really lives on, nor the bluffer's own. "" if neither fits.
static func _fake_attack_block(w, m) -> String:
	for kind in ["demon", "minion"]:
		var f: String = EvilFrames.brake(w, EvilFrames.frame(w, kind), m.id)
		if f != "" and w.by_id.has(f) and f != m.id and not w.by_id[f].home_block in [w.demon().home_block, m.home_block]:
			return w.by_id[f].home_block
	return ""

## Why poisoning n tonight would do nothing, as far as evil knows: "gift_spent" (gift_live_tonight), or
## "seems_delusional" (its readings already mislead; inferred_delusional). "" when it would.
static func poison_wasted_on(w, n, m = null) -> String:
	if not gift_live_tonight(w, n, m):
		return "gift_spent"
	return "seems_delusional" if inferred_delusional(w, n) else ""

## Whether evil's own poison landed on them tonight (note_poisoned).
static func poisoned_tonight(w, id: String) -> bool:
	return w.day in w.evil_plan.get("poisoned", {}).get(id, [])

## Whom the Demon would go for tonight if the Poisoner broke their gift first, when that's a suspected Veteran
## who hasn't been attacked. The Poisoner strikes before the Demon chooses, so it's settled between them
## beforehand. "" otherwise.
static func _veteran_to_break(w) -> String:
	var d = w.demon()
	if d == null or not d.alive or w.day < 1 or not w.living_good().any(func(n): return believed_veteran(w, n)):
		return ""
	# A Hexer's victim is drawn from the regulars of its hexed place, not chosen, unless a Maniac hunts for it (Codex on #1404).
	if C.is_day_demon(d.role) and w.night_killer() == d:
		return ""
	var best: String = ""
	var best_s: float = -5.0
	for n in w.living_good():
		if n.breath_doom_night >= 0:
			continue  # a Breathstealer's already: the Demon won't choose them (choose_kill_target; Bailiff's review of #1436)
		var total: float = 0.0
		var parts: Dictionary = kill_parts(w, d, n, _warden_known(w, d))
		if parts.has("veteran_first_attack_wasted"):
			parts.erase("veteran_first_attack_wasted")
			parts["veteran_with_poison"] = Tuning.Evil.KILL_VETERAN_WITH_POISON
		for k in parts:
			total += float(parts[k])
		if total > best_s:
			best_s = total
			best = n.id
	return best if best != "" and believed_veteran(w, w.by_id[best]) and not (best in w.evil_plan["failed"]) else ""

## Where the Poisoner `m` has been told the Hexer laid today's hex, or else where it said it would, or "" (Michael, Dec 24). Nothing while a Maniac hunts in
## the Hexer's place, as the hex kills nobody then.
static func told_of_hex(w, m) -> String:
	if C.role_def("maniac").is_active_hunter(w, w.living_with_role("maniac")):
		return ""
	var laid: String = laid_and_told(w, m)
	return laid if laid != "" else C.role_def("daykiller").plan_for(w, m, w.day)   # or, unless it's heard better, where it was to be

## Where the Poisoner `m` has heard today's hex really was laid, or "". Only the living Hexer's: one hanged that evening leaves a hex that kills
## nobody, even if a Scion rises in its place (Bailiff on #1473).
static func laid_and_told(w, m) -> String:
	for k in m.intel:
		var it: Dictionary = m.intel[k]
		if str(it.get("kind", "")) == "hex" and int(it.get("day", -1)) == w.day and str(it.get("from", "")) == w.demon_id:
			return str(it.get("loc", ""))
	return ""

## Whether `m` would expect good soul `n` among a place's people, by what it knows itself (Michael, Dec 24): n works there, m
## knows it for n's haunt, or m has seen n there. Never n's true haunts.
static func thinks_regular(m, n, loc: String) -> bool:
	return n.work == loc or loc in load("res://sim/mind_base.gd").known_haunts_of(m, n) \
		or m.beliefs.any(func(b): return str(b.get("kind", "")) == "saw" and str(b.get("who", "")) == n.id and str(b.get("loc", "")) == loc and int(b.get("phase", C.NIGHT)) != C.NIGHT)

## Good souls the Poisoner takes for the Warden: a Warden at the door would spoil tonight's kill.
static func likely_wardens(w, m) -> Array:
	var wardens: Array = []
	for pc in w.standing_claims():
		if pc["role"] == "warden" and w.by_id[pc["who"]].alive and not w.by_id[pc["who"]].is_evil():
			wardens.append(pc["who"])
	for id in known_claimants(w, m, "warden"):
		if w.by_id[id].alive and not (id in wardens):
			wardens.append(id)
	for id in w.evil_plan.get("warden_suspects", []):
		if w.by_id[id].alive and not (id in wardens):
			wardens.append(id)
	return wardens

## What makes n worth poisoning tonight, luck aside. `hexed`: where the Poisoner takes tonight's hex to be, or "".
static func poison_parts(w, m, n, wardens: Array, hexed: String) -> Dictionary:
	var parts = _public_threat(w, n, m)
	if hexed != "" and thinks_regular(m, n, hexed):
		# The hex may kill them tonight, and the poison would be wasted. A preference: a strong target still wins.
		parts["hexed_place"] = Tuning.Evil.POISON_HEXED_PLACE
	parts.erase("implicates_us")  # the Demon's reason, not the Poisoner's (Michael, Dec 22)
	if kept_poisoned(w, n.id) and gift_live_tonight(w, n, m):
		# After the Veteran combo, before a Warden (Michael, Dec 20; smarter evil 3.2).
		# Not on a night the gift is idle (a Magistrate with no nomination): the plan stands for the next.
		parts["keep_poisoned"] = Tuning.Evil.POISON_KEEP_BONUS
	if n.id in wardens and w.day > 0:
		parts["disable_warden"] = Tuning.Evil.POISON_WARDEN_OTHER
	return parts

## Whom the Poisoner visits tonight. It weighs the gift someone claims, before the town or to evil in private alike
## (known_role; Michael, Dec 23: nothing else told in private counts), a claimant evil is keeping poisoned, a Warden who could be in the way of tonight's kill, and chance. It
## strikes before the Demon chooses, so it doesn't know whom that will be (Michael, Dec 24).
## Michael, Dec 22 (playtest 32927, where it spent three nights on Lian's spent gift):
##   - someone it would do nothing to (poison_wasted_on) is chosen only when nobody else is left;
##   - it always walks: "it's not an optional ability". With nobody useful left it still picks someone;
##   - accusing or voting against evil in public, a sighting of evil told to the town, and having shared a
##     reading that points at evil, don't count here: the gift someone claims covers it. The Demon's kill still weighs the first two.
static func choose_poison_target(w) -> String:
	var m = w.living_with_role("poisoner")
	if m == null:
		return ""
	var plan: Dictionary = w.evil_plan
	update_poison_keep(w)
	var agreed: Dictionary = Teamwork.agreed(w)   # what it settled with the Demon today, if they talked (Michael, Dec 24)
	if agreed.has("poison"):
		w.dlog.think(m.id, "poison_choice", "Poisoner targets %s, as it agreed with the Demon today." % agreed.poison, {"agreed": agreed.why})
		return str(agreed.poison)
	var combo: String = _veteran_to_break(w)
	if combo != "" and w.by_id[combo].alive and w.demon().alive:
		w.dlog.think(m.id, "poison_choice", "Poisoner targets %s, as the Demon asked: the Veteran's gift must fail tonight." % combo, {"combo": true})
		return combo
	var wardens: Array = likely_wardens(w, m)
	var hexed: String = told_of_hex(w, m)
	var scores = {}
	var observed = {}
	var best = ""
	var best_s = -99.0
	var best_wasted: bool = true
	for n in w.living_good():
		var parts: Dictionary = poison_parts(w, m, n, wardens, hexed)
		var wasted: String = poison_wasted_on(w, n, m)
		var noise_draw = w.rng.randf()
		parts["noise"] = snappedf(noise_draw * Tuning.Evil.POISON_NOISE, 0.01)
		var total = 0.0
		for k in parts:
			total += parts[k]
		if w.dlog.live_feed != null and w.dlog.live_feed.enabled:
			observed[n.id] = {"score": total, "raw_draw": noise_draw, "noise": parts["noise"], "parts": parts.duplicate()}
		scores[n.id] = {"total": snappedf(total, 0.01), "parts": parts}
		if wasted != "":
			scores[n.id]["wasted"] = wasted
		# Anyone the poison would work on comes before anyone it wouldn't, whatever they score.
		if best == "" or (best_wasted and wasted == "") or (best_wasted == (wasted != "") and total > best_s):
			best_s = total
			best = n.id
			best_wasted = wasted != ""
	for id in observed.keys():
		if scores[id].has("wasted") != best_wasted:
			observed.erase(id)  # never in the running tonight
	w.observe_ranked(m, "poison_ranking", observed, best, Tuning.Evil.POISON_NOISE)
	w.dlog.think(m.id, "poison_choice", "Poisoner targets %s (score %.2f)%s." % [best, best_s,
		" (blind guess on the first night)" if w.day == 0 else ""], {"scores": scores, "hexed": hexed})
	return best

static func note_kill_result(w, target: String, outcome: String) -> void:
	if outcome == "protected_player":
		# The Demonologist's chalk sigil is plain on the door, and a ward is spent once used.
		w.dlog.think(w.demon_id, "kill_failed", "Attack on %s failed: the Demonologist's sigil was on the door. Wards are single-use; no need for caution." % target)
		return
	var spotted = false
	if outcome == "protected_warden":
		# Anyone the demon glimpsed on that block tonight is probably the Warden at the door.
		var d = w.demon()
		var tb: String = w.by_id[target].home_block
		for b in d.beliefs:
			# Its own Changeling at that door is no Warden (as gather_night_intel; PR 896 review).
			if b["kind"] == "saw" and b["day"] == w.day and b["phase"] == C.NIGHT and b["block"] == tb and b["who"] != target and not b.has("really"):
				spotted = true
				add_intel(w, d, "threat", b["who"], 2.0, "was outside %s's door when the attack failed: likely the Warden" % target)
				if not (b["who"] in w.evil_plan["warden_suspects"]):
					w.evil_plan["warden_suspects"].append(b["who"])
	if outcome != "killed":
		w.evil_plan["failed"].append(target)
		if not spotted and not (target in w.evil_plan["vet_suspects"]):
			# Nobody at the door: perhaps they simply can't be killed.
			w.evil_plan["vet_suspects"].append(target)
		w.evil_plan["caution"] = minf(w.evil_plan.get("caution", 0.0) + Tuning.Evil.KILL_FAILED_CAUTION_GAIN, Tuning.Evil.KILL_FAILED_CAUTION_CAP)
		w.dlog.think(w.demon_id, "kill_failed", "Attack on %s failed (%s). Will shy away from high-profile targets for a while (caution %.2f)." %
			[target, "someone was at the door: a Warden" if spotted else "nobody in sight: a Warden unseen, or a Veteran; may try again with poison", w.evil_plan["caution"]])

# ---------------------------------------------------------------- fabricated info

static func make_fake_info(w) -> void:
	_make_fake_info_for_phase(w, false)

static func make_day_fake_info(w) -> void:
	_make_fake_info_for_phase(w, true)

static func _make_fake_info_for_phase(w, day_only: bool) -> void:
	ensure_scapegoat(w)
	_boxed_in_lies(w, day_only)
	var plan: Dictionary = w.evil_plan
	for n in w.evil_team():
		if not plan["bluffs"].has(n.id):
			continue
		var bluff: String = plan["bluffs"][n.id]
		# Each made-up reading aims at its gift's frame (two frames, section 3): a Seer "yes" or an
		# Augur at the Demon frame, an Archivist at the Minion frame, the rest at the frame evil is
		# pushing (the Minion frame until five alive).
		var s: String = EvilFrames.bluff_target(w, bluff, false, n.id)
		var bdef0 = C.role_def(bluff)
		var is_day_role: bool = C.ROLES.get(bluff, {}).get("day", false) and not (bdef0 != null and bdef0.learns_at_night)
		if is_day_role != day_only:
			continue
		var mate = mate(w, n)
		if mate == null:
			mate = n  # alone: "clear a teammate" options fall back to clearing themself
		var entry = {}
		var why = ""
		# An agreed player request for tonight (as Mind.requested_targets; no Mind here).
		var rq: Dictionary = n.gift_request
		var asked: Array = rq.get("targets", []) if rq.get("night", -1) == w.day and rq.get("role", "") == bluff else []
		var bdef = C.role_def(bluff)
		if bdef == null:
			continue
		bdef.on_evil_agreed_request(w, n, asked)
		var s_fake: Dictionary = load("res://sim/scripted_case.gd").fake(w, n)
		if not s_fake.is_empty():
			# A scripted case's lie (the tutorial): told as written, with its logged reason.
			var fe: Dictionary = _stamp_fake(w, load("res://sim/scripted_case.gd").overlay(w, bluff, {}, s_fake), bluff, day_only)
			_mark_fake(fe)
			fe["why"] = "evil fabrication: " + str(s_fake.get("why", "scripted"))
			n.info_log.append(fe)
			_remember_frame(n, fe, s)
			w.dlog.add("fake_info", n.id, "", fe, "%s (evil, bluffing %s) prepares: %s [%s]" % [n.name, bluff, fe.get("text", ""), fe["why"]])
			_note_fake_truth(w, "fake_info", n.id, fe, "")
			continue
		var gen: Dictionary = bdef.generate_bluff_reading(w, n, plan, s, mate, asked)
		if gen.is_empty():
			continue
		entry = _stamp_fake(w, gen["entry"], bluff, day_only)
		why = gen["why"]
		var kept: Dictionary = _keep_frame(w, n, entry, _alternatives(w, n, bdef, plan, mate, entry, day_only), s)
		var kept_note: String = ""
		if not kept.is_empty():
			# Keeps the motive it was made for, and says why it was changed, as the rework path
			# does (Steward Nov 19 A4: the alternative's own reason replaced the motive).
			entry = kept["entry"]
			kept_note = "The first version would have cleared someone its own earlier readings had pointed at, so it changed the story."
		# Checked against what's already public: a self-incriminating one may be noticed,
		# then reworked once or held back a day (sim/fabrication_check.gd). It's judged as
		# told: stamped with its gift and night first.
		# No evil plant clears the Demon frame (Michael, Dec 12): another of the gift's readings that
		# doesn't, or none tonight's to tell (kept quiet). Chosen before the check below, which then
		# vets the reading it will tell, and only reworks it into one that also spares the frame
		# (Codex on #955).
		var alts_df: Callable = _alts_sparing_df(w, n, _alternatives(w, n, bdef, plan, mate, entry, day_only))
		var spares_df: Dictionary = _spare_demon_frame(w, n, entry, alts_df)
		if not spares_df.is_empty():
			entry = spares_df["entry"]
		# The brakes, on the reading it will tell, a Demon-frame swap's too (Codex on #974).
		if not spares_df.get("held", false):
			var braked_alt: Dictionary = _spare_braked(w, n, entry, alts_df)
			if not braked_alt.is_empty():
				entry = braked_alt["entry"]
		# Its rework keeps the brakes too: no alternative that adds to a braked frame (Codex on #974).
		var vetted: Dictionary = FabricationCheck.vet(w, n, entry, _alts_sparing_braked(w, alts_df), s)
		entry = vetted["entry"]
		if spares_df.get("held", false):
			vetted["outcome"] = "held"
			# Held for the Demon frame alone: released once it no longer clears them (Codex on #955).
			entry["frame_held"] = true
		_mark_fake(entry)
		why = named(w, why)
		entry["why"] = "evil fabrication: " + why
		if kept_note != "":
			# Michael's wording (Nov 19), from Herald's draft.
			entry["why"] += ". " + kept_note
		if vetted["outcome"] in ["reworked", "truth"]:
			# Keeps the motive it was made for, and says why it was changed (Steward A2-A3:
			# the alternative's own reason replaced the motive, and named ids); a true one says so
			# (Michael, Dec 18: truth when the lie gains little).
			entry["why"] += "; " + str(vetted.get("note", ""))
		if vetted["outcome"] == "held":
			# Not volunteered, but told if it's asked for, as any reading is (Michael, Dec 11; it used
			# to be kept out of its log, so even asked it had nothing to give for that night).
			entry["quiet"] = true
			entry["hold_until"] = w.day + (0 if day_only else 1)
			# Not yet told, so not on the reveal's list of lies (Steward A2): logged apart.
			entry["unlisted"] = true
			n.info_log.append(entry)
			w.dlog.add("fake_info_held", n.id, "", entry.duplicate(true), "%s (evil, bluffing %s) prepares but holds back: %s [%s]" % [n.name, bluff, entry["text"], why])
			_note_fake_truth(w, "fake_info_held", n.id, entry, "")
			continue
		n.info_log.append(entry)
		_remember_frame(n, entry, s)
		w.dlog.add("fake_info", n.id, "", entry, "%s (evil, bluffing %s) prepares: %s [%s]" % [n.name, bluff, entry["text"], why])
		_note_fake_truth(w, "fake_info", n.id, entry, "")

## Readings made up and kept quiet since a day or more ago, that nobody has heard: looked at again,
## and if there's still no safe telling, a liar that has claimed the gift may drop one for the
## turned-gift excuse (_boxed_in_gift_doubt).
static func _boxed_in_lies(w, day_only: bool) -> void:
	for m in w.evil_team():
		recheck_lies(w, m)
		for i in range(m.info_log.size()):
			var e: Dictionary = m.info_log[i]
			if not e.get("quiet", false) or not e.has("hold_until") or _lie_committed(m, i):
				continue
			# Held through day `hold_until`: a night pass from that night on, or a day pass later.
			var until: int = int(e["hold_until"])
			if not (until < w.day or (not day_only and until <= w.day)):
				continue
			if _boxed_in_gift_doubt(w, m, e):
				e["disowned"] = true
				e.erase("hold_until")
			else:
				e["hold_until"] = w.day + (0 if day_only else 1)

## Someone is about to hear a lie n had been keeping quiet: it joins the reveal's list of lies told,
## the story n keeps straight, and what its good self goes by.
static func tell_quiet(w, n, e: Dictionary) -> void:
	if not e.get("quiet", false) or e.get("heard", false):
		return
	e["heard"] = true
	e.erase("hold_until")
	_list_lie(w, n, e)
	load("res://sim/mind.gd").shadow_hold_own_info(w, n, e, true)

## A lie left off the reveal while nobody was to hear it goes on it (Steward A2).
static func _list_lie(w, n, e: Dictionary) -> void:
	if not e.get("unlisted", false):
		return
	e.erase("unlisted")
	_remember_frame(n, e, _told_frame(w, e, n.id))
	w.dlog.add("fake_info", n.id, "", e.duplicate(true), "%s (evil) tells its held-back reading: %s [%s]" % [n.name, e.get("text", ""), e.get("why", "")])
	_note_fake_truth(w, "fake_info", n.id, e, "")

## Made to tell a lie it was keeping quiet, with nothing better to say, a liar blames its gift half
## the time: "something might have turned my gift" (Michael, Dec 11). At most once a game, and only
## where a turned gift is possible. Sets n.gift_doubt, which MindMeeting._say_gift_doubt speaks.
static func blames_turned_gift(w, n, e: Dictionary) -> bool:
	var role: String = str(e.get("role", ""))
	if e.get("blame_rolled", false) or not n.gift_doubt.is_empty() or n.claimed_role != role or not gift_turn_possible(w):
		return false
	if C.role_def(role) != null and not C.role_def(role).doubt_means_turned(n, -1):
		return false  # nothing can turn a Veteran's gift (Michael, Dec 21; playtest 35941)
	e["blame_rolled"] = true  # one flip for the reading, however often it's asked for
	if not w.decision_roll(n, "blame_turned_gift", Tuning.Evil.QUIET_LIE_BLAME_GIFT):
		return false
	var others: int = n.info_log.filter(func(o): return str(o.get("role", "")) == role and not is_same(o, e) and not o.get("disowned", false) and (o.get("shared", false) or not o.get("quiet", false))).size()
	n.gift_doubt = {"day": w.day, "role": role, "first": others == 0,
		"why": "it was asked for a made-up %s reading that would turn the town on itself or a fellow evil" % C.role_name(role)}
	return true

## BACKLOG "Saying 'my gift may have been turned'", part (b) (Michael, Nov 17-18): a liar
## whose reading has been held back twice running, for a gift it has claimed in public, has
## no telling left that doesn't point at itself or a teammate. Rather than keep holding it,
## it drops the reading and will tell the town its gift may have been turned
## (MindMeeting._say_gift_doubt). Only where a Poisoner or Delusional could be in play, or
## the excuse would make no sense; at most once a game. Returns whether it did.
static func _boxed_in_gift_doubt(w, m, entry: Dictionary) -> bool:
	var role: String = str(entry.get("role", ""))
	if not m.claim_public or m.claimed_role != role or not m.gift_doubt.is_empty() or not gift_turn_possible(w):
		return false
	if C.role_def(role) != null and not C.role_def(role).doubt_means_turned(m, -1):
		return false  # nothing can turn a Veteran's gift (Michael, Dec 21; playtest 35941)
	var why: String = "it had held back its made-up %s reading twice, and every way of telling it would have turned the town on itself or a fellow evil" % C.role_name(role)
	# Whether the held-back reading was its first for this gift: then it speaks of "that reading",
	# not "those readings" (Steward Nov 19; Michael approved the lines).
	var told_before: int = m.info_log.filter(func(e): return str(e.get("role", "")) == role and not is_same(e, entry)).size()
	m.gift_doubt = {"day": w.day, "role": role, "why": why, "first": told_before == 0}
	w.dlog.think(m.id, "plan", "Evil: boxed in on its %s reading; drops it and will say its gift may have been turned (%s)." % [role, why])
	w.dlog.add("gift_doubt_planned", m.id, "", entry, "%s (evil, bluffing %s) drops a reading it can't tell safely and will claim its gift was turned [%s]" % [m.name, role, why])
	return true

## A teammate this liar's "my gift may have been turned" would point the town at (Michael, Dec 18:
## avoid only). The town's Poisoner nudge from a self-doubt falls on whoever was seen arriving on the
## reader's block on a night it read (ReadingChallenges.self_doubt_floors), so evil keeps quiet while
## one of its own went there on such a night. Evil knows where its own team walked (its history),
## not who saw them, so any such walk counts. The teammate's id, or "".
static func doubt_points_at_team(w, n, role: String) -> String:
	var nights: Dictionary = {}
	for e in n.info_log:
		if str(e.get("role", "")) == role and not e.get("disowned", false):
			nights[int(e.get("day", -1))] = true
	for m in w.npcs:
		if m == n or not is_teammate(w, n, m.id):
			continue
		for nd in nights:
			if str(m.history.get(w.time_key(int(nd), C.NIGHT), "")) == "night:" + n.home_block:
				return m.id
	return ""

## Whether a turned gift is possible in this case: a Poisoner among the script's minions or
## Delusional among its secrets (the Default script when there's none).
static func gift_turn_possible(w) -> bool:
	var sc = w.case_script
	var minions: Array = sc.minions if sc != null else ScriptDef.default_minions()
	var secrets: Array = sc.secrets if sc != null else C.SECRET_MOD_LIST
	return "poisoner" in minions or "delusional" in secrets

## A fabrication's motive with people's ids swapped for their names, so the end-of-game
## reveal reads "the dead Seer Lian 'cleared' the demon Merrin", not raw ids (Steward A3,
## Nov 17). Whole words only; the rest of the wording is left as written.
static func named(w, text: String) -> String:
	if text == "":
		return text
	var re := RegEx.new()
	re.compile("\\b[a-z][a-z0-9_]*\\b")
	var out: String = ""
	var cursor: int = 0
	for m in re.search_all(text):
		var tok: String = m.get_string()
		if w.by_id.has(tok) and tok != w.by_id[tok].name:
			out += text.substr(cursor, m.get_start() - cursor) + w.by_id[tok].name
			cursor = m.get_end()
	return out + text.substr(cursor)

## A liar looks again at what it has made up but not told, just before it might tell it (Michael,
## Dec 10: evil made up a lie at night and stuck with it when the morning undermined it). Called
## wherever an evil member is about to share readings. Nothing happens unless the public record
## has moved since the lie was last checked. Then the usual check runs again, with the same
## Insight roll (FabricationCheck.vet): a better lie replaces it, or it's kept quiet, or a careless
## liar misses it, for good.
##
## A lie anyone has heard can't be changed, only kept quiet from then on. "Quiet" is only an
## omission: a liar already out doesn't volunteer it (its meeting turn, gossip, an approach, its
## own argument). Asked for it (Call On, the podium, the player, a neighbour), or coming out with
## its gift, it follows the same disclosure rules as anyone and tells the bad lie: clamming up for
## want of a good one would look strange, and the town couldn't reason about it (Michael, Dec 11).
##
## Scripted lies (the
## tutorial's) were never vetted, and are left alone.
static func recheck_lies(w, n) -> void:
	HeardRecords.weigh_bluff(w, n)
	if not FabricationCheck.enabled or not n.is_evil():
		return
	var record: String = ""
	var plan: Dictionary = w.evil_plan
	for i in range(n.info_log.size()):
		var e: Dictionary = n.info_log[i]
		var role: String = str(e.get("role", ""))
		if not e.get("fake", false) or e.get("shared", false) or e.get("disowned", false):
			continue
		if role in FabricationCheck.SKIP_ROLES:
			# The gifts the assessor skips (a Medium's relay, a Night Watch's list) still never clear
			# the Demon frame (Codex on #955): with no replacement to make, one that would is kept
			# quiet, and spoken again once the frame has moved off whom it clears.
			var clears_df: bool = unfit(w, n, e)
			if clears_df and not e.get("quiet", false):
				e["quiet"] = true
				e["frame_held"] = true
				e["heard"] = _lie_committed(n, i)
				if not e["heard"]:
					load("res://sim/mind.gd").shadow_hold_own_info(w, n, e, false)
			elif not clears_df and e.get("frame_held", false):
				e.erase("frame_held")
				_speak_freely(w, n, e)
			continue
		if not e.has("vet"):
			continue
		# The Demon frame can move at the morning review without the public record changing (the
		# record key holds no frame), so a lie that now clears it is looked at again regardless,
		# a slipped one too (Codex on #955).
		var df_clear: bool = not e.get("quiet", false) and unfit(w, n, e)
		if str(e["vet"].get("outcome", "")) == "slipped" and not df_clear:
			continue
		if record == "":
			record = FabricationCheck.record_key(w)
		var bdef = C.role_def(role)
		if bdef == null or (str(e["vet"].get("record", "")) == record and not df_clear):
			continue
		var m = mate(w, n)
		if m == null:
			m = n
		var alts: Callable = func() -> Array: return []
		if not _lie_committed(n, i):
			# Nor one that adds to a braked frame (two frames, section 6; Codex on #974).
			alts = _alts_sparing_braked(w, _alts_sparing_df(w, n, _alternatives(w, n, bdef, plan, m, e, e.has("phase"))))
		var old_e: Dictionary = e.duplicate(true)
		var known: bool = e.get("quiet", false) or e["vet"].get("pointless", false)
		var r: Dictionary = FabricationCheck.vet(w, n, e, alts, EvilFrames.bluff_target(w, str(e.get("role", "")), false, n.id), true, known)
		# No plant clears the Demon frame, at a recheck too (Codex on #955): a frame that moved onto
		# someone this reading clears. Untold, it's changed for one of the gift's readings that spares
		# them; else (or once heard) it's kept quiet, and never released while it would clear them.
		var told_entry: Dictionary = r["entry"] if str(r["outcome"]) == "reworked" else e
		if str(r["outcome"]) != "held" and unfit(w, n, told_entry):
			var swap: Array = alts.call()
			if not swap.is_empty():
				var r2: Dictionary = FabricationCheck.vet(w, n, swap[0]["entry"], alts, EvilFrames.bluff_target(w, str(e.get("role", "")), false, n.id), true, false)
				if str(r2["outcome"]) == "held":
					r = {"outcome": "held", "entry": e}
				else:
					r = {"outcome": "reworked", "entry": r2["entry"], "note": "it would have cleared %s, evil's Demon frame, so it told another" % EvilFrames.frame(w, "demon") if EvilFrames.clears_demon_frame(w, told_entry) else HeardRecords.NOTE}
			else:
				r = {"outcome": "held", "entry": e}
		match str(r["outcome"]):
			"held":
				if not e.get("quiet", false):
					e["quiet"] = true
					e["heard"] = _lie_committed(n, i)
					if not e["heard"]:
						load("res://sim/mind.gd").shadow_hold_own_info(w, n, e, false)
			"reworked":
				_rework_untold(w, n, e, old_e, r)
			_:
				_speak_freely(w, n, e)
		if n.shadow != null:
			# Its good self, which plays from these readings as its own, keeps the same ones back.
			for se in n.shadow.info_log:
				if se.get("fake", false) and str(se.get("role", "")) == role and se.get("day", -1) == e.get("day", -1):
					if e.get("quiet", false):
						se["quiet"] = true
					else:
						se.erase("quiet")

## A lie kept quiet is safe to volunteer again.
static func _speak_freely(w, n, e: Dictionary) -> void:
	if not e.get("quiet", false):
		return
	var unheard: bool = not e.get("heard", false)
	for k in ["quiet", "heard", "hold_until"]:
		e.erase(k)
	_list_lie(w, n, e)
	if unheard:
		load("res://sim/mind.gd").shadow_hold_own_info(w, n, e, true)

## An untold lie changed where it stands: its place in the log, its motive and its frame memory
## are kept, and its good self and the end-of-game reveal follow the version it will tell.
static func _rework_untold(w, n, e: Dictionary, old_e: Dictionary, r: Dictionary) -> void:
	var out: Dictionary = r["entry"]
	# The motive it was made for, and why it was last changed (not every earlier change).
	out["why"] = str(old_e.get("why", "evil fabrication")).get_slice("; its first version", 0) + "; " + str(r.get("note", ""))
	_mark_fake(out)
	e.clear()
	e.merge(out)
	if old_e.get("quiet", false):
		load("res://sim/mind.gd").shadow_hold_own_info(w, n, e, true)
	else:
		load("res://sim/mind.gd").shadow_replace_own_info(w, n, old_e, e)
		if n.shadow != null:
			load("res://sim/mind.gd").flush_beliefs(w, n.shadow)  # as shadow_hold_own_info does
	if old_e.get("unlisted", false):
		e["unlisted"] = true
		_list_lie(w, n, e)
	# Nobody heard the old version, so whoever only it pointed at is no part of the story.
	for x in Gifts.implicated(old_e):
		if not n.info_log.any(func(o): return o.get("fake", false) and x in Gifts.implicated(o)):
			for f in n.bluff_frame:
				n.bluff_frame[f].erase(x)
	_remember_frame(n, e, _told_frame(w, e, n.id))
	for le in w.dlog.entries:
		if le["type"] == "fake_info" and le["actor"] == n.id and str(le["data"].get("role", "")) == str(e["role"]) and int(le["data"].get("day", -1)) == int(e["day"]):
			le["data"] = e.duplicate(true)
			le["reason"] = "%s (evil, bluffing %s) prepares: %s [%s]" % [n.name, e["role"], e["text"], str(e["why"]).trim_prefix("evil fabrication: ")]
	w.dlog.add("fake_info_reworked", n.id, "", e.duplicate(true), "%s (evil, bluffing %s) reworks its untold reading: %s [%s]" % [n.name, e["role"], e["text"], e["why"]])
	_note_fake_truth(w, "fake_info_reworked", n.id, e, "")

## Whether someone could catch a change to n's made-up reading `i`: a person has heard it, it was
## the reason n hinted at for an accusation or held back when asked about someone, or n has said where it walked that night.
static func _lie_committed(n, i: int) -> bool:
	var e: Dictionary = n.info_log[i]
	if i < n.told_readings or n.dialogue_memory.get("told_player_readings", {}).has(str(i)):
		return true
	var key: String = "|" + Gifts.telling_key(e)
	if n.told_to.keys().any(func(k): return str(k).ends_with(key)):
		return true
	if not n.hints.is_empty() or n.dialogue_memory.has("held_readings"):
		var eid: String = load("res://sim/mind.gd").info_eid(n.id, e)
		if n.dialogue_memory.get("held_readings", {}).has(eid) or n.hints.values().any(func(h): return str(h.get("src", "")) == eid):
			return true
	var account: Dictionary = n.dialogue_memory.get("night_accounts", {}).get(str(int(e.get("day", -1))), {})
	return not e.has("phase") and str(account.get("kind", "")) == "alibi" and not account.get("home", false)

## The bluff rule's other plausible readings for `entry`, stamped as told, for a liar who
## noticed its first one points at itself or a teammate (FabricationCheck.vet).
static func _alternatives(w, n, bdef, plan: Dictionary, mate, entry: Dictionary, day_only: bool) -> Callable:
	return func() -> Array:
		var out: Array = []
		for alt in bdef.bluff_alternatives(w, n, plan, EvilFrames.bluff_target(w, str(entry.get("role", "")), false, n.id), mate, entry):
			var e2: Dictionary = alt.get("entry", {}).duplicate(true)
			if e2.is_empty():
				continue
			e2 = _stamp_fake(w, e2, str(entry.get("role", "")), day_only)
			# A held reading keeps the day and phase it was made for: an alternative is the
			# same observation told differently, so a day reading stays a day reading
			# (Codex P2 on #193: a held Dowser or Augur reworked on the night pass).
			if entry.has("day"):
				e2["day"] = entry["day"]
			if entry.has("phase"):
				e2["phase"] = entry["phase"]
			else:
				e2.erase("phase")
			out.append({"entry": e2, "why": str(alt.get("why", ""))})
		return out

## A bluffer's frame memory (BACKLOG, Michael, Nov 17). Earlier made-up readings told under
## the current scapegoat implicated some people; a fresh one that would clear any of them
## drifts from the story. A liar who keeps its story (chance from Insight and Confidence)
## tells one of the rule's other readings that doesn't, if there is one. The memory is the
## readings told under this scapegoat, so it drops when the team switches. Someone since proven
## innocent drops out of it too: there's no story left to keep about them (Michael, Dec 10).
## Returns {"entry", "why"} for a swap, or {} to tell the fresh one.
static func _keep_frame(w, n, entry: Dictionary, alternatives: Callable, s: String) -> Dictionary:
	var earlier: Array = n.bluff_frame.get(s, []).duplicate() if s != "" else []
	earlier = earlier.filter(func(x): return not FabricationCheck.publicly_innocent(w, str(x)))
	if earlier.is_empty() or not _drifts(entry, earlier):
		return {}
	var traits: float = (float(n.traits.get("insight", 0.5)) + float(n.traits.get("confidence", 0.5))) / 2.0
	var p_keep: float = clampf(Tuning.Evil.FRAME_MEMORY_BASE + Tuning.Evil.FRAME_MEMORY_TRAITS * traits, 0.0, 1.0)
	if not w.decision_roll(n, "keep_frame", p_keep, {"traits": traits, "earlier": earlier}):
		w.dlog.think(n.id, "plan", "Evil: its new made-up reading clears someone its earlier ones implicated; doesn't notice.")
		return {}
	for alt in alternatives.call():
		var e2: Dictionary = alt.get("entry", {})
		if e2.is_empty() or _drifts(e2, earlier):
			continue
		w.dlog.think(n.id, "plan", "Evil: keeps its story; tells a reading that doesn't clear the ones its earlier readings implicated.")
		return {"entry": e2, "why": str(alt.get("why", ""))}
	return {}

## A made-up reading evil won't tell: one that clears its Demon frame (Michael, Dec 12), or names a gift that a record it has heard and somebody's claim rule out
## (Michael, Jan 1; playtest 79944, seq 1093). It tells another of the gift's readings, or keeps this one quiet.
static func unfit(w, n, e: Dictionary) -> bool:
	return EvilFrames.clears_demon_frame(w, e) or HeardRecords.contradicts(w, n, e)

## No evil plant clears the Demon frame (Michael, Dec 12: a Seer "no", a Dowser's 0, a Clerk's word
## never speak for them). Returns {} when the reading doesn't clear it; else {"entry"} for another
## of the gift's readings that doesn't, or {"entry", "held": true} to keep this one quiet.
static func _spare_demon_frame(w, n, entry: Dictionary, alternatives: Callable) -> Dictionary:
	if not unfit(w, n, entry):
		return {}
	var why: String = "clear %s, its Demon frame" % EvilFrames.frame(w, "demon") if EvilFrames.clears_demon_frame(w, entry) else "name a gift the Town Hall's record and somebody's claim rule out"
	for alt in alternatives.call():
		var e2: Dictionary = alt.get("entry", {})
		if not e2.is_empty():
			w.dlog.think(n.id, "plan", "Evil: its made-up reading would %s; tells another instead." % why)
			return {"entry": e2}
	w.dlog.think(n.id, "plan", "Evil: its made-up reading would %s; keeps it quiet." % why)
	return {"entry": entry, "held": true}

## The brakes (two frames, section 6; Michael, Dec 12): a made-up reading that adds to a frame evil
## has noticed the town already suspects plenty is swapped for another of the gift's readings that
## adds to no such frame, which may harm nobody and helps its teller pass as honest. Returns {} when
## it adds to none, or when there's no other (told as it is: careless or cornered, it still slips).
static func _spare_braked(w, n, entry: Dictionary, alternatives: Callable) -> Dictionary:
	var hit: Array = _brake_named(w, entry).filter(func(x): return EvilFrames.braked(w, str(x)))
	if hit.is_empty():
		return {}
	var nm: String = w.by_id[hit[0]].name if w.by_id.has(hit[0]) else str(hit[0])
	for alt in alternatives.call():
		var e2: Dictionary = alt.get("entry", {})
		if e2.is_empty() or _brake_named(w, e2).any(func(x): return EvilFrames.braked(w, str(x))):
			continue
		w.dlog.think(n.id, "lie", "Evil: the town already suspects %s plenty; tells another of its readings instead." % nm, {"lie": true})
		return {"entry": e2}
	var logged: Dictionary = w.evil_plan.get("brake_logged", {})
	var key: String = "%d:%s:noalt:%s" % [w.day, n.id, str(entry.get("role", ""))]
	if not logged.has(key):
		logged[key] = true
		w.evil_plan["brake_logged"] = logged
		w.dlog.think(n.id, "lie", "Evil: the town already suspects %s plenty, but its made-up reading has no other to tell; tells it as it is." % nm, {"lie": true})
	return {}

## The gift's other readings that add to no frame evil has braked (two frames, section 6): what the
## check on made-up readings may rework a reading into, so it can't undo a brake (Codex on #974).
static func _alts_sparing_braked(w, alts: Callable) -> Callable:
	return func() -> Array:
		return alts.call().filter(func(a): return not _brake_named(w, a.get("entry", {})).any(func(x): return EvilFrames.braked(w, str(x))))

## Whom a made-up reading adds to, for the brakes: those it implicates, and for an Augur's Hot or
## Warm (which names a place, not a person) each frame who was at that place (Hot) or on its block
## (Warm) then; a Medium's relay as the reading it relays (Codex on #974).
static func _brake_named(w, e: Dictionary) -> Array:
	var out: Array = Gifts.implicated(e).duplicate()
	var d: Dictionary = e.get("data", {})
	var it: Dictionary = d.get("item", {})
	if str(e.get("role", "")) == "medium" and str(it.get("type", "")) == "reading" and it.get("entry", null) is Dictionary:
		out += _brake_named(w, it["entry"])
	if str(e.get("role", "")) == "augur" and str(d.get("level", "")) in ["hot", "warm"]:
		var loc: String = str(d.get("loc", ""))
		for k in ["demon", "minion"]:
			var f: String = EvilFrames.frame(w, k)
			if f == "" or f in out or not w.by_id.has(f) or loc == "" or not C.LOCATIONS.has(loc):
				continue
			var at: String = str(w.by_id[f].history.get(w.time_key(int(e.get("day", -1)), int(d.get("phase", 0))), ""))
			if not C.LOCATIONS.has(at):
				continue
			if at == loc or (str(d["level"]) == "warm" and w.loc_block(at) == w.loc_block(loc)):
				out.append(f)
	return out

## The gift's other readings that don't clear the Demon frame (two frames; Michael, Dec 12).
static func _alts_sparing_df(w, n, alts: Callable) -> Callable:
	return func() -> Array:
		return alts.call().filter(func(a): return not a.get("entry", {}).is_empty() and not unfit(w, n, a["entry"]))

## The frame a made-up reading of this kind is told for (two frames): its gift's frame, or the
## scapegoat.
static func _told_frame(w, e: Dictionary, speaker: String = "") -> String:
	return EvilFrames.bluff_target(w, str(e.get("role", "")), false, speaker)

## A made-up reading told while framing `s` joins the bluffer's frame memory for that frame. The
## memory is kept per frame (two frames, section 5): {frame id: [ids its told readings
## implicated]}, so changing one frame doesn't lose the other.
static func _remember_frame(n, entry: Dictionary, s: String) -> void:
	if s == "":
		return
	var mem: Array = n.bluff_frame.get(s, [])
	for x in Gifts.implicated(entry):
		if not (x in mem):
			mem.append(x)
	n.bluff_frame[s] = mem

## A frame changed: every bluffer's memory for the old one drops, even one that told nothing under
## it (Codex on #255: a switch A -> B -> A must not bring the old A memory back). With no `was`,
## all of it drops.
static func _forget_frames(w, was: String = "") -> void:
	for m in w.evil_team():
		if was == "":
			m.bluff_frame = {}
		else:
			m.bluff_frame.erase(was)

## Whether a reading clears anyone in `earlier`.
static func _drifts(e: Dictionary, earlier: Array) -> bool:
	return Gifts.clears(e).any(func(x): return x in earlier)

static func _mark_fake(entry: Dictionary) -> void:
	entry["shared"] = false
	entry["true"] = false
	entry["fake"] = true

## A bluff switched after its one-shot reading night (first-night gifts after night 0, or
## Chronicler after night 2) still needs that night's reading, or the bluffer has nothing to
## tell (Michael's playtest, Nov 22; Chronicler follow-up, Nov 29). Made now, as of that
## night, and checked against what's public like any fabrication.
static func backfill_start_reading(w, n, role: String) -> void:
	if not C.has_role_def(role):
		return
	var is_first_night: bool = C.ROLES.get(role, {}).get("first_night", false)
	var target_day: int = -1
	if is_first_night and w.day > 0:
		target_day = 0
	elif role == "chronicler" and w.day > 2:
		target_day = 2
	if target_day < 0:
		return
	if n.info_log.any(func(e): return e.get("fake", false) and str(e.get("role", "")) == role):
		return
	backfill_reading(w, n, role, target_day)

## One made-up reading of `role` as of a night already past. `block`: where the town knows it was that night, for a gift that
## was out there (a claim changed to one that explains it: sim/take_back.gd).
static func backfill_reading(w, n, role: String, target_day: int, block: String = "") -> void:
	var bdef = C.role_def(role)
	var plan: Dictionary = w.evil_plan
	var s: String = EvilFrames.bluff_target(w, role, false, n.id)
	var m = mate(w, n)
	if m == null:
		m = n
	var saved: int = w.day
	w.day = target_day
	var gen: Dictionary = bdef.bluff_reading_at(w, n, block) if block != "" else {}
	if gen.is_empty():
		gen = bdef.generate_bluff_reading(w, n, plan, s, m, [])
	var entry: Dictionary = {} if gen.is_empty() else _stamp_fake(w, gen["entry"], role, false)
	w.day = saved
	if entry.is_empty():
		return
	# No plant clears the Demon frame, a backfilled one too (Codex on #955), as the night's do.
	var alts_df: Callable = _alts_sparing_df(w, n, _alternatives(w, n, bdef, plan, m, entry, false))
	var spares_df: Dictionary = _spare_demon_frame(w, n, entry, alts_df)
	if not spares_df.is_empty():
		entry = spares_df["entry"]
	if not spares_df.get("held", false):
		var braked_alt: Dictionary = _spare_braked(w, n, entry, alts_df)
		if not braked_alt.is_empty():
			entry = braked_alt["entry"]
	var vetted: Dictionary = FabricationCheck.vet(w, n, entry, _alts_sparing_braked(w, alts_df), s)
	entry = vetted["entry"]
	entry["day"] = target_day
	_mark_fake(entry)
	var held: bool = vetted["outcome"] == "held" or spares_df.get("held", false)
	if held:
		entry["quiet"] = true  # told when it comes out with the gift or is asked, not volunteered
		if spares_df.get("held", false):
			entry["frame_held"] = true  # released once it no longer clears the Demon frame (Codex on #955)
	var night_label: String = "the first night's" if target_day == 0 else "night %d's" % target_day
	entry["why"] = "evil fabrication: " + named(w, str(gen["why"])) + " (%s reading for a bluff taken up later)" % night_label
	if vetted["outcome"] == "truth":
		entry["why"] += "; " + str(vetted.get("note", ""))  # Michael, Dec 18: truth when the lie gains little
	if held:
		# As the main path: not yet told, so neither on the reveal's list of lies nor a frame its
		# story-keeping holds to, until it is (Beadle on #916).
		entry["unlisted"] = true
		n.info_log.append(entry)
		w.dlog.add("fake_info_held", n.id, "", entry.duplicate(true), "%s (evil, now bluffing %s) prepares but holds back %s reading: %s [%s]" % [n.name, role, night_label, entry["text"], entry["why"]])
		_note_fake_truth(w, "fake_info_held", n.id, entry, "")
		return
	n.info_log.append(entry)
	_remember_frame(n, entry, s)
	w.dlog.add("fake_info", n.id, "", entry, "%s (evil, now bluffing %s) prepares %s reading: %s [%s]" % [n.name, role, night_label, entry["text"], entry["why"]])
	_note_fake_truth(w, "fake_info", n.id, entry, "")

## Evil `n`'s made-up story for an earlier `night`, as `role`, ready to tell (Veteran.claim_stopped_attack, Sexton._settle_on). Logged as any lie.
static func add_late_story(w, n, role: String, story: Dictionary, night: int) -> void:
	var entry: Dictionary = _stamp_fake(w, story["entry"], role, false)
	entry["day"] = night
	_mark_fake(entry)
	entry["why"] = "evil fabrication: " + str(story["why"])
	n.info_log.append(entry)
	_remember_frame(n, entry, EvilFrames.bluff_target(w, role, false, n.id))
	w.dlog.add("fake_info", n.id, "", entry, "%s (evil, bluffing %s) prepares: %s [%s]" % [n.name, role, entry["text"], entry["why"]])
	_note_fake_truth(w, "fake_info", n.id, entry, "")

## A fabricated reading as it will be told: its gift, its night (or day phase).
## The sweep's watch counter (Michael, Dec 20): whether this made-up reading happens to be true,
## logged beside it as a separate "fake_truth" event (sim/fake_truth.gd). Read-only: nothing in the
## simulation reads it, it draws no roll, and the entry itself is left untouched.
static func _note_fake_truth(w, kind: String, actor: String, entry: Dictionary, role: String = "") -> void:
	var r: String = str(entry.get("role", role))
	var night: int = int(entry.get("day", -1))
	var v: Dictionary = preload("res://sim/fake_truth.gd").judge(w, r, entry.get("data", {}), actor, night)
	w.dlog.add("fake_truth", actor, "", {"kind": kind, "role": r, "night": night,
		"truth": v.get("truth", null), "chance": v.get("chance", -1.0)})

static func _stamp_fake(w, entry: Dictionary, bluff: String, day_only: bool) -> Dictionary:
	entry["day"] = w.day
	if day_only and w.phase != C.NIGHT:
		entry["phase"] = w.phase
	entry["role"] = bluff
	return entry

## Whether `bluff` cannot claim a window sighting on night `nd`: Monitor never sees from
## its window, and night-walking roles are out on night `nd` (never home at their window).
## Evil's alibi lie (BACKLOG section 2, NPC behaviour 11; Michael, Dec 12): a Minion at home on its
## Demon's block, on a night the Demon went out, may say it saw the Demon go in for the night and never
## come out. A made-up window alibi, held as a belief (`fake`) that its cover mind takes as its own,
## so it's told wherever a real one would be (a defence, an answer about the night). Only where it's
## plausible: it shares the Demon's block (Michael, Dec 12), it was home that night, and no bluffed or
## claimed gift of its own would have had it out or blind at its window (bluff_forbids_window, the
## Monitor). Not when it glimpsed the Demon out itself, which would set its cover against itself.
## Gated by its Insight weighted by the pressure on the Demon (town_view; Michael, Dec 12): no new
## constant. A logged lie. Its own seeded draw, so it never moves the world's stream.
static func alibi_lies(w, nd: int) -> void:
	var d = w.demon()
	if d == null or not d.alive or not str(d.history.get(w.time_key(nd, C.NIGHT), "")).begins_with("night:"):
		return
	for m in w.living():
		if not m.is_evil() or m == d or m.silenced or str(m.home_block) != str(d.home_block):
			continue
		if not str(m.history.get(w.time_key(nd, C.NIGHT), "home")).begins_with("home"):
			continue
		var bluff: String = str(w.evil_plan.get("bluffs", {}).get(m.id, ""))
		var claimed: String = str(m.claimed_role)
		if "monitor" in [bluff, claimed] or bluff_forbids_window(bluff, nd) or bluff_forbids_window(claimed, nd):
			continue
		if m.beliefs.any(func(b): return str(b.get("who", "")) == d.id and int(b.get("day", -1)) == nd and int(b.get("phase", -1)) == C.NIGHT):
			continue
		var p: float = clampf(float(m.traits.get("insight", 0.5)) * town_view(w, d), 0.0, 1.0)
		var r := RandomNumberGenerator.new()
		r.seed = hash([w.seed_value, m.id, d.id, nd, "alibi_lie"])
		var draw: float = r.randf()
		w.dlog.decision(m.id, "alibi_lie", "roll", draw < p, {"mechanism": "probability", "probability": p, "draw": draw,
			"insight": float(m.traits.get("insight", 0.5)), "demon_pressure": town_view(w, d)}, d.id)
		if draw >= p:
			continue
		m.beliefs.append({"kind": "stayed_in", "who": d.id, "loc": "", "block": d.home_block, "day": nd, "phase": C.NIGHT, "how": "window", "fake": true})
		w.dlog.think(m.id, "lie", "Makes up seeing %s go in on night %d and never come out, though they were out: covering its Demon under pressure (p=%.2f)." % [d.name, nd, p],
			{"lie": true, "why": "cover for its Demon", "subject": d.id, "night": nd, "p": p})
		w.dlog.add("alibi_lie", m.id, d.id, {"night": nd, "p": snappedf(p, 0.001)}, "%s (evil) will say %s stayed in on night %d. [LIE]" % [m.name, d.name, nd])

## The nights the Demon has told the town a walking story for, {night: block}: a made-up Night Watch
## report it shared, or a watch or a guard it told of at the podium (note_walk_told).
static func told_walks(w, d) -> Dictionary:
	var out: Dictionary = w.evil_plan.get("walk_told", {}).get(d.id, {}).duplicate()
	if d.claim_public and str(d.claimed_role) == "nightwatch":
		for e in d.info_log:
			if str(e.get("role", "")) == str(d.claimed_role) and bool(e.get("shared", false)) and not e.get("disowned", false):
				out[int(e.get("day", -1))] = str(e.get("data", {}).get("block", ""))
	return out

## An evil soul's walking duty told before the town: evil's others know where it says it was.
static func note_walk_told(w, n, f: Dictionary) -> void:
	if w.evil_plan.is_empty() or not n.is_evil() or not (f.get("watch_claim", false) or f.has("guard_claim")):
		return
	if not w.evil_plan.has("walk_told"):
		w.evil_plan["walk_told"] = {}
	var told: Dictionary = w.evil_plan["walk_told"].get(n.id, {})
	told[int(f.get("day", -1))] = str(f.get("block", ""))
	w.evil_plan["walk_told"][n.id] = told

## Evil backs its Demon's walking claim (Michael, Dec 21 and 22; smarter evil 3.6): a Minion who lives on
## the block the Demon says it walked, and was home that night, may say it saw the Demon there. Measured
## first: it lowers the town's suspicion of the Demon, at a small cost to the Minion. For the Demon only.
## The alibi lie's rule (alibi_lies): its Insight weighted by the pressure on the Demon, its own seeded
## draw, once a night, and no new constant. Not when its bluffed or claimed gift would have had it out or
## blind at its window; nor where that night's kill was, which would put the Demon at the murder; nor when
## the Demon has said it was home. It's the Minion's one sighting for that night: it makes up no other, and
## makes none up if it already has one. Held as a made-up belief its cover mind takes as its own, and told
## the town as any sighting is.
static func back_walking_claim(w, m) -> void:
	var d = w.demon()
	if w.evil_plan.is_empty() or d == null or not d.alive or not m.is_evil() or m == d or m.silenced:
		return
	var walks: Dictionary = told_walks(w, d)
	for k in walks:
		var nd: int = int(k)
		if nd in w.evil_plan.get("maniac_nights", []):
			continue   # the Maniac hunted and the Demon really was home: evil's cover is for the true Demon only (Michael, Dec 24)
		# Nor for a night it knows the Demon couldn't be seen (knows_dark).
		if nd < 0 or nd >= w.day or knows_dark(w, nd) or str(walks[k]) != str(m.home_block) or str(walks[k]) in [strike_block(w, nd), strike_block(w, nd, true)]:
			continue
		var key: String = "%s:%d" % [m.id, nd]
		if not w.evil_plan.has("walk_backing"):
			w.evil_plan["walk_backing"] = {}
		if w.evil_plan["walk_backing"].has(key):
			continue
		# A home account the Demon has given the town for that night still counts here, whatever it claims since; one given the player alone
		# doesn't, since the Minion never heard it (Michael, Dec 31: what the player knows never affects what NPCs do among themselves). says_home
		# leaves it out for a claimed Night Watch, whose routine explains a sighting (Michael, Dec 22), but a
		# Minion doesn't back a walk its Demon has denied (Bailiff, Dec 23: main's red suite after #1307).
		if load("res://sim/caught_out.gd").home_told_town(d, nd):
			continue
		if not str(m.history.get(w.time_key(nd, C.NIGHT), "home")).begins_with("home") or load("res://sim/mind_meeting.gd").says_home(w, d, nd, false, true):
			continue
		var bluff: String = str(w.evil_plan.get("bluffs", {}).get(m.id, ""))
		if bluff_forbids_window(bluff, nd) or bluff_forbids_window(str(m.claimed_role), nd):
			continue
		if w.evil_plan["fake_sightings"].get(key) is Dictionary or m.beliefs.any(func(b): return int(b.get("day", -1)) == nd and int(b.get("phase", -1)) == C.NIGHT and str(b.get("who", "")) == d.id):
			continue
		var p: float = clampf(float(m.traits.get("insight", 0.5)) * town_view(w, d), 0.0, 1.0)
		var r := RandomNumberGenerator.new()
		r.seed = hash([w.seed_value, m.id, d.id, nd, "back_walking_claim"])
		var draw: float = r.randf()
		w.dlog.decision(m.id, "back_walking_claim", "roll", draw < p, {"mechanism": "probability", "probability": p, "draw": draw,
			"insight": float(m.traits.get("insight", 0.5)), "demon_pressure": town_view(w, d)}, d.id)
		w.evil_plan["walk_backing"][key] = draw < p
		if draw >= p:
			continue
		w.evil_plan["fake_sightings"][key] = false
		m.beliefs.append({"kind": "saw", "who": d.id, "loc": "", "block": m.home_block, "day": nd, "phase": C.NIGHT, "how": "window", "detail": "street", "fake": true, "backs": true})
		w.dlog.think(m.id, "lie", "Makes up seeing %s on %s on night %d, where they told the town they were: backing its Demon's walking story (p=%.2f)." % [d.name, C.block_name(m.home_block), nd, p],
			{"lie": true, "why": "backs its Demon's walking claim", "use": "walk_backing", "subject": d.id, "night": nd, "p": p})
		w.dlog.add("walk_backing", m.id, d.id, {"night": nd, "block": m.home_block, "p": snappedf(p, 0.001)}, "%s (evil) will say it saw %s on %s on night %d. [LIE]" % [m.name, d.name, C.block_name(m.home_block), nd])

static func bluff_forbids_window(bluff: String, nd: int) -> bool:
	if bluff == "monitor":
		return true
	if bluff != "" and bool(C.ROLES.get(bluff, {}).get("night_walk", false)):
		var min_d: int = C.role_def(bluff).min_gift_day if C.has_role_def(bluff) else 0
		return nd >= min_d
	return false


## Whether `n` has already shared a window sighting (real or fabricated) with anyone or the town,
## which would contradict audibling into a Monitor bluff. Checks all three disclosure key formats:
##   - NPC-to-NPC (`<listener>|sighting:<who>:<day>`)
##   - private player (`player|saw:<who>:<day>`)
##   - public town (`town|sighting:<src>:<who>:<day>:<phase>:<block>`)
static func has_shared_window_sighting(w, n) -> bool:
	if n == null:
		return false
	var told_keys: Array = n.told_to.keys()
	var matches_told := func(who: String, nd: int, blk: String) -> bool:
		var npc_suffix: String = "|sighting:%s:%d" % [who, nd]
		var player_key: String = "player|saw:%s:%d" % [who, nd]
		var town_key: String = "town|sighting:%s:%s:%d:%d:%s" % [n.id, who, nd, C.NIGHT, blk]
		if n.told_to.has(player_key) or n.told_to.has(town_key):
			return true
		return told_keys.any(func(k): return str(k).ends_with(npc_suffix))
	for b in n.beliefs:
		if str(b.get("kind", "")) == "saw" and int(b.get("phase", -1)) == C.NIGHT and str(b.get("how", "street")) == "window":
			if matches_told.call(str(b.get("who", "")), int(b.get("day", -1)), str(b.get("block", ""))):
				return true
	var fs_map: Dictionary = w.evil_plan.get("fake_sightings", {})
	var prefix: String = n.id + ":"
	for k in fs_map:
		if not str(k).begins_with(prefix):
			continue
		var fs = fs_map[k]
		if fs is Dictionary and str(fs.get("how", "window")) == "window":
			if matches_told.call(str(fs.get("who", "")), int(fs.get("day", -1)), str(fs.get("block", ""))) or bool(w.evil_plan.get("planted_lie_logged", {}).get(k, false)):
				return true
	return false


## A made-up sighting of the scapegoat on night nd, told from where this evil member says
## they were (vantage): from their own window at home, or while out on a night-active bluff
## (Night Watch, Warden). One story per night: if the cached one was told from elsewhere, it
## isn't repeated here (it wouldn't fit). "" vantage = their own home.
## `asked`: it's answering a question about that night, the Demonologist's or the podium's in front of them.
static func fake_night_sighting(w, n, nd: int, vantage: String = "", how: String = "window", asked: bool = false):
	# A night its Demon was hidden, it frames nobody by a sighting (knows_dark). It can still repeat its own made-up watch.
	if knows_dark(w, nd) and _own_fake_watch(n, nd).is_empty():
		return null
	# Nor on one its made-up Confessor forgot: a real one sees nobody that night (Michael, Jan 1; playtest 79944).
	if C.role_def("confessor").saw_nobody(n, nd):
		return null
	var planter_id: String = str(w.evil_plan.get("daily_planter", ""))
	if vantage == "":
		var ps: Dictionary = w.evil_plan.get("planter_sighting", {})
		if n.id == planter_id and int(ps.get("day", -2)) == nd and str(ps.get("block", "")) != "":
			vantage = str(ps["block"])
			how = str(ps.get("how", "window"))
		else:
			vantage = n.home_block
			how = "window"
	var bluff_r: String = str(w.evil_plan.get("bluffs", {}).get(n.id, ""))
	var claimed_r: String = str(n.claimed_role)
	# Monitor never gets window sightings (and doesn't walk at night): no sighting to invent.
	if how == "window" and (bluff_r == "monitor" or claimed_r == "monitor"):
		return null
	# A night-walking bluffer isn't home at its window on night `nd`: reword its framing
	# whisper as seen while out on its rounds (`how = "street"`), rather than dropping it.
	if how == "window" and (bluff_forbids_window(bluff_r, nd) or bluff_forbids_window(claimed_r, nd)):
		how = "street"
		var nw_read: Dictionary = _own_fake_watch(n, nd)
		if not nw_read.is_empty() and str(nw_read.get("data", {}).get("block", "")) != "":
			vantage = str(nw_read["data"]["block"])
	var key = "%s:%d" % [n.id, nd]
	var cache: Dictionary = w.evil_plan["fake_sightings"]
	if not cache.has(key):
		if planter_id != "" and nd == w.day - 1 and n.id != planter_id and _own_fake_watch(n, nd).is_empty():
			cache[key] = false
			return null
		# A made-up night sighting is the day's plant: the Demon frame's (two frames, section 3).
		var s: String = EvilFrames.plant_target(w, false, n.id)
		# The scapegoat when there's no frame to plant on; not when the brakes left none (section 6).
		if s == "" and EvilFrames.plant_target(w, true) == "":
			s = str(w.evil_plan["scapegoat"])
		var result = null
		# One story per member per night: a made-up watch report for this night already says
		# who passed where, so a sighting can only repeat it (Constance, 54875: "I saw Isolde"
		# privately, "I saw Jory" in her Night Watch reading for the same night).
		var watch: Dictionary = _own_fake_watch(n, nd)
		# Never a sighting before the Demon's first walk (night 0 for most Demons): it would tell
		# nothing, and a liar's would only make honest night-0 sighters look like liars
		# (Michael, Nov 18). A delayed Demon walks night 0, so night 0 counts there (Dec 4).
		if nd >= first_walk_night(w) and not watch.is_empty():
			var seen: Array = Gifts.seen_out(watch).filter(func(x): return x != n.id and w.by_id.has(x))
			if watch["data"].get("block", "") == vantage and not seen.is_empty():
				var who: String = s if s in seen else seen[0]
				result = {"kind": "saw", "who": who, "loc": "", "block": vantage, "day": nd, "phase": C.NIGHT, "how": how, "detail": "street"}
				w.dlog.think(n.id, "lie", "Told of seeing %s %s, from its made-up watch." % [w.by_id[who].name, C.spoken_when(nd, -1)], {"lie": true})
			cache[key] = result if result != null else false
		elif s != "" and s != n.id and w.by_id[s].alive and not plant_cooling(w, s) and nd >= first_walk_night(w) and frame_fits_kill(w, s, nd, vantage) and w.chance(Tuning.Evil.FAKE_SIGHTING_INVENT_PROB):
			var detail = "leaving_home" if (how == "window" and w.by_id[s].home_block == vantage and w.chance(0.5)) else "street"
			result = {"kind": "saw", "who": s, "loc": "", "block": vantage, "day": nd, "phase": C.NIGHT, "how": how, "detail": detail}
			w.dlog.think(n.id, "lie", "Made up seeing %s, evil's scapegoat, on %s at night, %s." % [w.by_id[s].name, C.block_name(vantage), "from their window" if how == "window" else "while out"], {"lie": true})
		if not cache.has(key):
			cache[key] = result if result != null else false
		if result != null:
			# Logged as a lie just above: don't log it again as a planted one.
			var made: Dictionary = w.evil_plan.get("planted_lie_logged", {})
			made[key] = true
			w.evil_plan["planted_lie_logged"] = made
	var r = cache[key]
	if not (r is Dictionary) or r["block"] != vantage:
		return null
	if not street_story_fits(n, r):
		# Seen "while out" needs a night-walking gift it has claimed to explain being out
		# (Michael, Nov 20): until it has, it holds the sighting back rather than tell it bare.
		var held_key: String = "street_held:" + key
		if not w.evil_plan.has(held_key):
			w.evil_plan[held_key] = true
			w.dlog.think(n.id, "lie", "Holds back its made-up sighting of %s on %s %s: seen while out, and it has claimed no gift that takes it out at night." % [w.by_id[r["who"]].name if w.by_id.has(r["who"]) else r["who"], C.block_name(r["block"]), C.spoken_when(nd, -1)], {"held": true})
		return null
	# Is it worth telling, as things stand now? (Michael, Dec 29) What it has told the Demonologist it stands by when asked again, there or at the
	# podium, rather than say now that it saw nobody (Bailiff's review, Dec 30). Talking to a neighbour it weighs it as ever (Codex on #1706).
	return r if (asked and InventedSightings.told_player(n, str(r.get("who", "")), nd)) or InventedSightings.tells(w, n, r) else null

## A made-up sighting told to the Demonologist (in private or at the podium) is a lie: logged
## once per member and night, at the telling (playtest 52102: the plan's planted frame came from
## the cache and was never logged; Codex on #569: log when told, not when fetched). A sighting
## made up in fake_night_sighting, and logged there, isn't logged again. NPC-to-NPC tellings
## log their own lie (Social._deliver).
static func note_told_sighting(w, n, r: Dictionary) -> void:
	if not n.is_evil() or not w.by_id.has(str(r.get("who", ""))):
		return
	var key: String = "%s:%d" % [n.id, int(r.get("day", -1))]
	var logged: Dictionary = w.evil_plan.get("planted_lie_logged", {})
	if logged.has(key):
		return
	logged[key] = true
	w.evil_plan["planted_lie_logged"] = logged
	w.dlog.think(n.id, "lie", "Told the Demonologist of seeing %s on %s %s: the day's planted frame on evil's scapegoat." % [w.by_id[str(r["who"])].name, C.block_name(str(r.get("block", ""))), C.spoken_when(int(r.get("day", -1)), -1)],
		{"lie": true, "why": "plant a frame on the scapegoat", "planted": true})

## Whether a made-up sighting is one the teller can tell as it stands: a window sighting
## always, one seen "while out" only once it has claimed a night-walking gift that explains
## being out that night (Michael, Nov 20: no street sighting its claimed role can't explain).
static func street_story_fits(n, sighting: Dictionary) -> bool:
	if str(sighting.get("how", "window")) != "street":
		return true
	return C.ROLES.get(str(n.claimed_role), {}).get("night_walk", false)

## This member's own made-up reading of the given gift for night nd ({} if none).
static func _own_fake_reading(n, nd: int, role: String) -> Dictionary:
	for e in n.info_log:
		if e.get("fake", false) and e.get("role", "") == role and e.get("day", -1) == nd and not Gifts.withdrawn(e):
			return e
	return {}

## Whether a made-up watch report says it didn't see the Demon at the murder: a cover it chose, which the day's planter leaves as it is.
static func _covers_demon(w, watch: Dictionary) -> bool:
	return not bool(watch.get("data", {}).get("out", true)) and str(watch.get("data", {}).get("who", "")) == w.demon_id

## Its made-up Night Watch report of that night ({} if none).
static func _own_fake_watch(n, nd: int) -> Dictionary:
	return _own_fake_reading(n, nd, "nightwatch")

# ---------------------------------------------------------------- meeting behaviour

## Whether a speaker states their reason or keeps it vague ("something's off").
## Identical for both alignments, so vagueness is never a tell.
static func cite(w, n, why: String) -> String:
	if why == "":
		return ""
	if why.begins_with("my own") and not n.claim_public:
		return ""  # citing it would give away a gift they haven't claimed
	if w.decision_roll(n, "careless_bluff_reason", Tuning.Evil.CARELESS_BLUFF_INSIGHT_SCALE * (1.0 - n.traits.get("insight", 0.5)), {"insight": n.traits.get("insight", 0.5)}):
		return ""
	return why

const OWN_READING_REASON = "my own reading pointed at them"

## A reason evil can give for distrusting someone, grounded only in an active bluff:
## a fabricated reading (own or teammate's) already shared that names them, or a fake
## sighting of them this NPC has told the player. "" if none (then they stay vague).
static func _bluff_reason_options(w, n, t) -> Array:
	var opts: Array = []
	for e in n.info_log:
		var d: Dictionary = e["data"]
		if e.get("fake", false) and e["shared"] and t.id in Gifts.implicated(e) and not Gifts.withdrawn(e):
			opts.append(OWN_READING_REASON)
	for mt in mates(w, n):
		for e in mt.info_log:
			if e.get("fake", false) and e["shared"] and t.id in Gifts.implicated(e) and not Gifts.withdrawn(e):
				opts.append("%s's reading pointed at them" % mt.name)
	for k in w.evil_plan["fake_sightings"]:
		var fs = w.evil_plan["fake_sightings"][k]
		if fs is Dictionary and fs["who"] == t.id and k.begins_with(n.id + ":") and street_story_fits(n, fs) and InventedSightings.tells(w, n, fs):
			var night: int = int(fs.get("day", k.get_slice(":", 1)))
			var when_s: String = C.spoken_when(night, w.day)
			var walking_claim: bool = C.ROLES.get(n.claimed_role, {}).get("night_walk", false)
			if walking_claim:
				opts.append("I saw them out on %s %s, while I was out on my duty" % [C.block_name(fs["block"]), when_s])
			else:
				opts.append("I saw them out in the street from my window %s" % when_s if fs.get("how", "window") == "window" else "I saw them out on %s %s" % [C.block_name(fs["block"]), when_s])
	return opts

static func bluff_reason(w, n, t) -> String:
	var opts: Array = _bluff_reason_options(w, n, t)
	if opts.is_empty():
		return ""
	return w.pick(opts)

## Deterministic variant of bluff_reason for paths that must not draw from world RNG (e.g. VigilSuspect.ask).
static func bluff_reason_deterministic(w, n, t) -> String:
	var opts: Array = _bluff_reason_options(w, n, t)
	if opts.is_empty():
		return ""
	var draw: float = load("res://sim/mind_dialogue.gd")._day_roll(n.id + ":" + t.id, w.day, 0x100D)
	return str(opts[int(draw * opts.size()) % opts.size()])

## Total public heat in the meeting room, including Evil's own shared readings and accusations
## (the good town cannot distinguish Evil's public setup from genuine town talk).
static func room_heat(w, t) -> float:
	var h = Tuning.Evil.PUBLIC_HEAT_BASE
	for e in w.public_log:
		if t.id in e["subjects"]:
			h += _heat_of(e, t.id) * pow(HEAT_FADE, w.day - e["day"])
	return clampf(h, 0.0, 1.0)

## Failed-vote cooloff from yesterday's tally, matching MindMeeting.nomination_cooloff.
static func vote_cooloff(w, nominator_id: String, target_id: String) -> float:
	if w.day <= 1:
		return 0.0
	var living_count: int = w.living().size()
	if living_count <= 4:
		return 0.0
	var urgency_mult: float = 0.5 if (living_count == 5 or (w.max_days > 0 and w.day >= w.max_days - 1)) else 1.0
	for i in range(w.public_log.size() - 1, -1, -1):
		var ev: Dictionary = w.public_log[i]
		if ev.get("kind", "") != "vote" or int(ev.get("day", -1)) != w.day - 1:
			continue
		var d: Dictionary = ev.get("data", {})
		if str(d.get("nominee", "")) != target_id:
			continue
		var count: int = int(d.get("count", 0))
		var thr: int = maxi(int(d.get("threshold", 1)), 1)
		if count >= thr:
			return 0.0
		var shortfall: float = clampf(float(thr - count) / float(thr), 0.0, 1.0)
		var prev_by: String = str(d.get("nominator", ""))
		var scale: float = Tuning.Meeting.NOMINATION_COOLOFF_SELF if (nominator_id != "" and prev_by == nominator_id) else Tuning.Meeting.NOMINATION_COOLOFF_ROOM
		return scale * shortfall * urgency_mult
	return 0.0

## How ready Evil is to press a nomination on scapegoat `t`: counts all public talk in the room
## (including Evil's own setup), plus unshared fake readings/sightings or walker intel held in
## pocket to drop during `nomination_case`, minus yesterday's failed-vote cooloff.
static func scapegoat_readiness(w, n, t) -> Dictionary:
	var room: float = room_heat(w, t)
	var pocket: float = 0.0
	var has_unshared_fake: bool = n.info_log.any(func(e): return e.get("fake", false) and not e.get("shared", false) and t.id in Gifts.implicated(e) and not Gifts.withdrawn(e))
	var has_fake_sighting: bool = false
	for k in w.evil_plan.get("fake_sightings", {}):
		var fs = w.evil_plan["fake_sightings"][k]
		# One it would keep to itself is nothing to press a nomination with (Bailiff's review, Dec 30).
		if k.begins_with(n.id + ":") and fs is Dictionary and fs.get("who", "") == t.id and InventedSightings.tells(w, n, fs):
			has_fake_sighting = true
			break
	if has_unshared_fake or has_fake_sighting:
		pocket += Tuning.Evil.EVIL_POCKET_FRAME_BONUS
	if n.intel.values().any(func(it): return it.get("kind", "") == "walker" and it.get("about", "") == t.id):
		pocket += Tuning.Evil.EVIL_WALKER_INTEL_BONUS
	var cooloff: float = vote_cooloff(w, n.id, t.id)
	var score: float = clampf(room + pocket - cooloff, 0.0, 1.2)
	return {"score": score, "room_heat": room, "pocket_ammo": pocket, "cooloff": cooloff}

## The heat a push to hang a known Ill-Omened waits for (Michael, Nov 22): the town's own public
## talk about them, plus evil's planted frames that rest on an actual claim (a fabricated reading,
## a made-up sighting, a bluffed burden). Not evil's bare accusations, nominations or votes.
## Less the cool-off after a failed vote. Returns {heat, score}.
static func omen_push_heat(w, n, t) -> Dictionary:
	var h: float = Tuning.Evil.PUBLIC_HEAT_BASE
	for e in w.public_log:
		if not (t.id in e["subjects"]):
			continue
		if w.by_id.has(e["by"]) and w.by_id[e["by"]].is_evil() and str(e["kind"]) in ["accusation", "nomination", "vote_yes"]:
			continue
		h += _heat_of(e, t.id) * pow(HEAT_FADE, w.day - e["day"])
	h = clampf(h, 0.0, 1.0)
	var framed: bool = n.info_log.any(func(e): return e.get("fake", false) and not e.get("shared", false) and t.id in Gifts.implicated(e) and not Gifts.withdrawn(e))
	for k in w.evil_plan.get("fake_sightings", {}):
		var fs = w.evil_plan["fake_sightings"][k]
		var teller = w.by_id.get(str(k).get_slice(":", 0))
		if fs is Dictionary and fs.get("who", "") == t.id and teller != null and InventedSightings.tells(w, teller, fs):
			framed = true
	var heat: float = h + (Tuning.Evil.EVIL_POCKET_FRAME_BONUS if framed else 0.0)
	return {"heat": heat, "score": clampf(heat - vote_cooloff(w, n.id, t.id), 0.0, 1.2)}

## What the town seems to think of someone, judged from public events; evil mimics this.
static func town_view(w, t) -> float:
	return public_heat(w, t)

static func evil_nomination(w, n):
	ensure_scapegoat(w)
	# The frame evil is pushing: the Minion frame early, the Demon frame from five alive.
	var s: String = EvilFrames.push_target(w, false, n.id)
	var m: Dictionary = w.meeting
	if w.day < 2 or s == "" or not w.by_id[s].alive or s in m["nominated"] or m["block"] == s:
		return null
	if m["block"] != "" and not w.by_id[m["block"]].is_evil():
		w.dlog.think(n.id, "nominate", "Evil: a good NPC (%s) is already on the block; no need to nominate." % m["block"])
		return null
	var ready_info: Dictionary = scapegoat_readiness(w, n, w.by_id[s])
	var avg: float = ready_info["score"]
	var bold: float = n.traits.get("confidence", 0.5)
	var thr: float = Tuning.Evil.EVIL_NOMINATION_BASE_HEAT - Tuning.Evil.EVIL_NOMINATION_CONFIDENCE_SCALE * bold
	w.observe_decision(n, "evil_nomination", avg >= thr, {"score": avg, "threshold": thr, "comparison": ">=", "inputs": {"confidence": bold, "room_heat": ready_info["room_heat"], "pocket_ammo": ready_info["pocket_ammo"], "cooloff": ready_info["cooloff"]}}, s)
	if avg >= thr:
		return {"nominee": s, "by": n.id, "score": avg + 0.2,
			"reason": "Evil: scapegoat readiness on %s is %.2f (room %.2f, pocket %.2f, cooloff -%.2f); pushes the nomination." % [s, avg, ready_info["room_heat"], ready_info["pocket_ammo"], ready_info["cooloff"]]}
	w.dlog.think(n.id, "nominate", "Evil: scapegoat readiness on %s only %.2f (need %.2f); waits." % [s, avg, thr])
	return null

static func evil_vote(w, v, nominee: String, yes_so_far: int, player_yes: bool = false) -> bool:
	var thr: int = w.vote_threshold()
	var block: String = w.meeting["block"]
	var bc: int = w.meeting["block_count"]
	var yes = false
	var why = ""
	var nom_n = w.by_id[nominee]
	if C.role_def(nom_n.role).should_evil_vote_to_hang(w, nom_n, v):
		# A hanged Revenant with a totem hidden curses the town: let it hang.
		yes = true
		why = "The Revenant's totem is hidden: its hanging will turn one of the town."
	elif is_teammate(w, v, nominee):
		var have = yes_so_far + (1 if player_yes else 0)  # counted so far, without me
		if v.id == w.demon_id and block == v.id and have + 1 == bc and have + 1 >= thr and w.decision_roll(v, "vote_to_tie", Tuning.Evil.EVIL_VOTE_TIE_BASE + Tuning.Evil.EVIL_VOTE_TIE_CONF_SCALE * v.traits.get("confidence", 0.5), {"confidence": v.traits.get("confidence", 0.5)}, nominee):
			# On the block myself: one more vote ties the count and clears the block.
			yes = true
			why = "Demon on the block votes for own minion: %d votes ties the block's %d and clears it." % [have + 1, bc]
		elif v.id == w.demon_id and have >= thr and have > bc:
			yes = true
			why = "Demon votes to execute own minion: it passes without me (%d of %d), and this looks good." % [have, thr]
		else:
			why = "Protects teammate."
	elif block != "" and w.by_id[block].is_evil() and block != nominee:
		yes = true
		why = "A teammate is on the block; votes to replace them with a good NPC."
	elif load("res://sim/burdens.gd").omen_push(w, v, nominee):
		yes = true
		why = "A real Ill-Omened: hanging them poisons every good gift for a night."
	elif nominee == str(w.evil_plan["scapegoat"]):
		yes = true
		why = "Votes to hang the scapegoat."
	elif EvilFrames.is_frame(w, nominee):
		# If the town turns on the Demon frame early, evil joins in (Michael, Dec 11).
		yes = true
		why = "Votes to hang its Demon frame."
	elif yes_so_far >= thr - 2:
		yes = true
		why = "Joins a likely-winning vote against a good NPC."
	else:
		yes = w.decision_roll(v, "vote_to_look_natural", Tuning.Evil.EVIL_VOTE_NATURAL_BASE + Tuning.Evil.EVIL_VOTE_NATURAL_CONF_SCALE * v.traits.get("confidence", 0.5), {"confidence": v.traits.get("confidence", 0.5)}, nominee)
		why = "Voted on a good person by chance, to look natural."
	w.dlog.think(v.id, "vote", "%s on %s. %s" % ["YES" if yes else "no", nominee, why], {"evil": true})
	return yes

static func evil_hear_accusation(w, n, suspect, card: Dictionary, relevance: float, times: int = 0) -> Dictionary:
	var plan: Dictionary = w.evil_plan
	var lines: Array = []
	var src: String = card.get("source", "")
	var serves = 0.85  # how much evil wants this case to land
	if suspect.is_evil():
		serves = 0.1
		add_intel(w, n, "player_suspects", suspect.id, 0.0, "the Demonologist suspects %s" % suspect.id)
		if src != "" and w.by_id.has(src) and not w.by_id[src].is_evil() and w.by_id[src].alive:
			add_intel(w, n, "threat", src, 2.0, "their evidence is being used against %s" % suspect.id)
		w.dlog.think(n.id, "evil_learns", "Player suspects teammate %s; will try to silence source %s and keep framing %s." %
			[suspect.id, src, plan["scapegoat"]], {"card": card.get("text", "")})
	elif EvilFrames.is_frame(w, suspect.id):
		w.dlog.think(n.id, "evil_learns", "Player already suspects %s, one of evil's frames. Good." % suspect.id)
	else:
		w.dlog.think(n.id, "evil_learns", "Player suspects good NPC %s; evil encourages it." % suspect.id)
	# Replies come from the same set a good listener uses (see mind.gd hear_accusation).
	var r = w.decision_draw(n, "evil_private_case", suspect.id)
	var strength: float = relevance
	var mem: Dictionary = n.get("dialogue_memory", {}) if n is Dictionary else n.dialogue_memory
	if times > 0:
		lines.append(_say_voiced_pres(n, "present_repeat_private", "You've told me that already."))
	elif suspect == n:
		lines.append(Presentations.render_evil_override(w, n, {"type": "evil", "a": n.id}, "reject", false, false, "player", "Me? That's madness.", mem))
	elif relevance < 0.3:
		lines.append(_say_voiced_pres(n, "present_unmoved", "I don't see what that has to do with %s." % suspect.name, {"target": suspect.name}))
	elif serves < 0.5:
		if card.get("kind", "") in ["claim", "hint", "refusal", "opinion", "accusation", "alibi"] and r < 0.5:
			lines.append(_say_voiced_pres(n, "present_unmoved", "That's only talk. Show me something real.", {"target": suspect.name}))
		else:
			lines.append(_say_voiced_pres(n, "present_partial", "Maybe. I'll keep an eye on %s." % suspect.name, {"target": suspect.name}))
			return {"lines": lines, "facts": [], "repeated": false, "stance": "partial"}   # hear_accusation adds why
	elif strength >= 0.9 and r < 0.35:
		lines.append(_say_voiced_pres(n, "present_accept_open", "You're right. I'll not trust %s again." % suspect.name, {"target": suspect.name}))
	elif r < 0.7:
		lines.append(_say_voiced_pres(n, "present_accept_open", "That... does look bad for %s." % suspect.name, {"target": suspect.name}))
	else:
		lines.append(_say_voiced_pres(n, "present_partial", "Maybe. I'll keep an eye on %s." % suspect.name, {"target": suspect.name}))
	return {"lines": lines, "facts": [], "repeated": times > 0}

## An evil NPC learns from what a good NPC told them in conversation.
## Each threat's "sort" says what it was, for the Demon's kill (kill_threat).
static func intel_from_share(w, m, speaker, item: Dictionary) -> void:
	var about: String = item.get("about", "")
	note_heard(w, m, speaker, item)
	match item["kind"]:
		"reading":
			if info_implicates(w, item["entry"]):
				add_intel(w, m, "threat", speaker.id, 2.0, "their %s reading points at us" % item["entry"]["role"], {"sort": "reading"})
		"sighting":
			if about != "" and w.by_id[about].is_evil():
				var saw: String = "says they saw %s out at night" % about
				add_intel(w, m, "threat", speaker.id, 2.0, saw, {"sort": "sighting"})
			elif about != "":
				add_intel(w, m, "walker", about, 0.0, "heard they were out on %s on night %d" % [C.block_name(item["block"]), item["day"]],
					{"block": item["block"], "night": item["day"]})
		"role_hint", "role_claim":
			# A peer naming their gift (or its family): someone worth watching, or killing.
			var r: String = str(item.get("role", ""))
			var gifted: bool = item["kind"] == "role_hint" or (C.ROLES.get(r, {}).get("align", "") == "good")
			if gifted and speaker.id != m.id and not speaker.is_evil():
				var tw: float = Tuning.Social.EVIL_ROLE_CLAIM_THREAT if item["kind"] == "role_claim" else Tuning.Social.EVIL_ROLE_HINT_THREAT
				add_intel(w, m, "threat", speaker.id, tw, ("says they are the %s" % C.role_name(r)) if item["kind"] == "role_claim" else "hinted at their gift",
					{"sort": "gift"})
		"opinion", "case", "unease":
			if about != "" and w.by_id[about].is_evil():
				var threat_w: float = 0.5 if item["kind"] == "unease" else 1.0
				add_intel(w, m, "threat", speaker.id, threat_w, "is suspicious of %s" % about, {"sort": "unease" if item["kind"] == "unease" else "suspicion", "of": about})

## What an evil NPC was told of a gift (a reading, or a claim), kept with who told it, who first
## said it and who heard it, so the team can pool it (share_intel) and one of them can pass it on
## to the Demonologist when it plausibly could have heard it (plausibly_heard; Michael, Nov 28,
## evil's 25% in SocialApproaches.heard_about_role).
static func note_heard(w, m, speaker, item: Dictionary) -> void:
	var kind: String = str(item.get("kind", ""))
	var src_id: String = str(item.get("from", speaker.id))
	if not w.by_id.has(src_id):
		return
	var anon: bool = load("res://sim/social.gd").relay_hides_source(w.by_id[src_id], speaker, item)
	if kind == "reading" and item.get("entry") is Dictionary:
		var e: Dictionary = item["entry"]
		var why: String = "heard a %s reading of night %d (%s)" % [str(e.get("role", "")), int(e.get("day", -1)), str(hash([e.get("text", ""), e.get("data", {})]))]
		var ikey: String = "heard_reading:%s:%s" % [src_id, why]
		# Heard unnamed first, then by name (Codex on #632): it now knows who read it. Only its own
		# hearing names it; a teammate's named hearing, pooled, doesn't (passing the name on would
		# show the team pools what it hears).
		if not anon and m.intel.has(ikey) and m.intel[ikey].get("anon", false):
			var rec: Dictionary = m.intel[ikey]
			rec["anon"] = false
			rec["teller"] = speaker.id
			rec["hearer"] = m.id
			rec["day"] = w.day
			w.dlog.add("evil_intel", m.id, src_id, rec, "%s learns who read it: %s" % [m.name, why])
			return
		add_intel(w, m, "heard_reading", src_id, 0.0, why,
			{"entry": e.duplicate(true), "teller": speaker.id, "hearer": m.id, "anon": anon, "role": str(e.get("role", ""))})
	elif kind == "role_claim" and src_id == speaker.id:
		add_intel(w, m, "heard_claim", src_id, 0.0, "heard them claim the %s" % str(item.get("role", "")),
			{"role": str(item.get("role", "")), "teller": speaker.id, "hearer": m.id, "anon": false})

## Whether `m` could have heard what intel record `it` holds: it heard it itself, or since then
## it has talked with the one who heard it (a teammate it pooled with), the one who told it, or
## the one who first said it (Beadle's access check, Nov 28).
static func plausibly_heard(m, it: Dictionary) -> bool:
	if str(it.get("hearer", "")) == m.id:
		return true
	var since: int = int(it.get("day", -1))
	for pid in [str(it.get("hearer", "")), str(it.get("teller", "")), str(it.get("about", ""))]:
		if pid != "" and pid != m.id and int(m.talked_with.get(pid, -1)) >= since:
			return true
	return false

# ---------------------------------------------------------------- day gifts

## Whether the Revenant hides its totem here and now (it will by evening).
static func place_totem_now(w, rv) -> bool:
	return C.role_def("revenant").place_totem_now(w, rv)
