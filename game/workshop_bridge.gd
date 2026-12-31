## Read-only boundary between simulation state and the portable evidence contract.
## Never pass the World, real evil mind, hidden gift causes or developer log onward.
extends RefCounted
const GameBoard = preload("res://game/game_board.gd")
const ScriptDef = preload("res://sim/script_def.gd")

const Evidence = preload("res://workshop/live_evidence.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const CardModel = preload("res://game/card_model.gd")

## The roles the solver considers possibly in play: every known role, except experimental
## ones that aren't on this case's script (they are never dealt otherwise, and an extra
## possible minion type would dilute every minion reading in every game).
static func possible_roles(g) -> Array:
	var sc = g.w.case_script
	return C.ROLES.keys().filter(func(r): return ScriptDef.status_of(r) != "experimental" or (sc != null and sc.has(r)))


## The town roles this case's script may deal (null deals the Default script's).
static func script_town(g) -> Array:
	var sc = g.w.case_script
	return (sc.town if sc != null and not sc.town.is_empty() else ScriptDef.DEFAULT_TOWN).duplicate()


## The minions this case's script may deal (null deals the Default script's). Not
## possible_roles, which keeps every ready role for the solver whatever the script.
static func script_minions(g) -> Array:
	var sc = g.w.case_script
	return (sc.minions if sc != null else ScriptDef.default_minions()).duplicate()


## The chance this case deals a Confessor (the Confessor rework).
static func confessor_share(g) -> float:
	return gift_share(g, "confessor")

## The chance this case deals a town role: the town roles a town of its size draws, over the
## script's town list; 0 when the list has none. Public: the script.
static func gift_share(g, role: String) -> float:
	var sc = g.w.case_script
	var town: Array = sc.town if sc != null else ScriptDef.DEFAULT_TOWN
	if town.is_empty() or not role in town:
		return 0.0
	var cfg: Dictionary = C.SETUPS.get(g.w.n_npcs, {})
	return clampf(float(cfg.get("town", town.size())) / float(town.size()), 0.0, 1.0)


## The demon types this case's script may deal: the solver mixes over them where they
## behave differently (docs/demon_types_plan.md). The Default script deals the Demon only.
static func script_demons(g) -> Array:
	var sc = g.w.case_script
	return (sc.demons if sc != null and not sc.demons.is_empty() else ["demon"]).duplicate()


static func capture(g, selected: Array, listener_id: String = "", venue: String = "private", cover_mind = null) -> Dictionary:
	var now = {"day": g.w.day, "phase": GameBoard._phase_now(g)}
	var input = {"case_id": "case:%d:%d" % [g.w.seed_value, g.w.n_npcs], "now": now, "venue": venue,
		"people": [], "receipts": [], "selected": [], "arguments": [], "root": 0, "issues": [],
		"public_events": [], "rules": {"initial_evil_count": 1 + C.SETUPS.get(g.w.n_npcs, {"minions": 1}).minions,
			"modifier_options": g.w.case_script.secrets.duplicate() if g.w.case_script != null else C.SECRET_MOD_LIST.duplicate(), "one_modifier_kind": true,
			"other_modifier_holders": 1, "roles": possible_roles(g),
			"town": script_town(g), "minions": script_minions(g), "demons": script_demons(g), "confessor_share": confessor_share(g), "veteran_share": gift_share(g, "veteran"),
			"declared_demon": g.w.declared_demon_type},
		# Only the Demonologist's own view holds the raw watch record. A listener hears it
		# through day-log receipts cited in a case (watch_log, workshop/location_solver.gd).
		"watched": g.watched.duplicate(true) if "watched" in g and listener_id == "" else []}
	# While the case goes on, the Demon is alive: hanging it would have ended it, or a Scion rose (Michael, Dec 27; Solver.demon_lives).
	input.rules["demon_lives"] = not (g.w.game_over and g.w.winner == "good")
	if g.w.good_lies:
		input.rules["good_lies"] = true  # everyone knows the switch is on (docs/design/good_lies.md, section 12)
	if venue not in ["private", "meeting", "nomination"]:
		input.issues.append({"code": "invalid_venue", "fact": "", "detail": venue})
	for n in g.w.npcs:
		# Occupations are public (the town board), so day presence knows who works where.
		input.people.append({"id": n.id, "name": n.name, "home": n.home_block, "alive": n.alive, "work": n.work, "work_phases": n.work_phases.duplicate(), "haunt_count": n.haunts.size()})
	for event in g.w.public_log:
		input.public_events.append({"kind": event.kind, "subjects": event.get("subjects", []).duplicate(),
			"by": event.get("by", ""), "at": {"day": event.day, "phase": "night" if event.kind == "demon_death" else ("evening" if event.kind in ["silenced", "vote", "nomination", "meeting"] else "unknown")}})
		if event.kind in ["curse", "curse_lifted", "omen_hanged"] and event.has("phase"):
			input.public_events[-1].at = Evidence.stamp({"day": event.day, "phase": event.phase})
		if event.kind == "ward_announced":
			# A warded soul's "the Demon came for me" at the meeting: the attack's night rides
			# along, for the Demon's visit in the movement model (workshop/live_assessment.gd).
			input.public_events[-1]["data"] = {"night": int(event.get("data", {}).get("night", -1))}
		if event.kind == "martyr_declared":
			# The Martyr rework (docs/design/martyr_rework.md): a declaration at the meeting's
			# end, after the hanging is decided. Listeners weigh what they heard of it (the
			# declarer's claim and its outcome statement); this is its public record.
			input.public_events[-1].at = {"day": event.day, "phase": "evening"}
			input.public_events[-1]["data"] = {"condemned": str(event.get("condemned", "")), "saved": bool(event.get("saved", false))}
		if event.kind == "vote":
			input.public_events[-1]["data"] = preload("res://workshop/public_evidence.gd").vote_record(event.get("data", {}))
	# Public role claims are public record for a presented case (Michael, Dec 7): each person's
	# latest. Kept beside the public events, not among them: only a case put to a juror reads
	# them (PublicEvidence.presented), never an NPC's own refresh.
	input["public_claim_events"] = preload("res://workshop/public_evidence.gd").claim_events(g.w.public_claims)
	# Native death announcements are player-observed process cards, not a query of
	# the referee's death_cause field. A public death is strong, finite evidence.
	for card in g.board:
		if card.get("kind") == "death" and card.get("source") == "player":
			input.public_events.append({"kind": "demon_death", "subjects": card.get("subject", []).duplicate(),
				"by": "town", "at": Evidence.stamp(card.get("when", {}))})
		elif card.get("kind") == "execution" and card.get("source") == "player":
			input.public_events.append({"kind": "execution", "subjects": card.get("subject", []).duplicate(),
				"by": "town", "at": Evidence.stamp(card.get("when", {}))})
		elif card.get("kind") == "martyr" and card.get("source") == "player" and card.get("subject", []).size() == 2:
			input.public_events.append({"kind": "martyr", "subjects": card.subject.duplicate(), "by": card.get("martyr", card.subject[0]), "at": Evidence.stamp(card.get("when", {}))})
	var numbers: Array = []
	for number in selected:
		_collect(g, number, numbers, input.arguments, input.issues, [])
		if input.root == 0:
			input.root = number
	for number in numbers:
		var card: Dictionary = GameBoard.receipt_by_number(g, number)
		if not card.is_empty() and card.get("kind") != "deduction":
			input.selected.append(number)
			input.receipts.append({"card": card, "private": false})
	if listener_id != "":
		var real = g.w.by_id.get(listener_id)
		if real == null:
			input.issues.append({"code": "unknown_listener", "fact": "", "detail": listener_id})
		else:
			# Selecting an existing cover mind is routing, not an inference from evil truth.
			# Do not create/sync it: that would mutate the simulation or advance an RNG.
			var n = cover_mind if cover_mind != null else (real.shadow if real.is_evil() else real)
			if n == null:
				input.issues.append({"code": "cover_unavailable", "fact": "", "detail": listener_id})
			else:
				_listener(input, n, now, g.w)
				_town_profile(g, input)
				input.listener["recency"] = preload("res://sim/recency.gd").snapshot(g.w, n)
				# Each stored nomination carries the badge of the nominator's claim, for its lift
				# (Michael, Dec 16: nominations graded; game/case_lift.gd).
				if input.listener.has("connections"):
					for e in input.listener.connections.get("nominations", []):
						e["lift_cat"] = preload("res://game/case_lift.gd").nomination_cat(g, e)
	return Evidence.normalize(input)

static func _collect(g, number, numbers: Array, arguments: Array, issues: Array, path: Array) -> void:
	if path.size() >= 64:
		issues.append({"code": "argument_depth", "fact": str(number), "detail": "The live adapter's deduction-depth limit was reached."})
		return
	if not number is int or number == 0:
		issues.append({"code": "missing_card", "fact": str(number), "detail": "Selected evidence is absent or deleted."})
		return
	var card: Dictionary = GameBoard.receipt_by_number(g, number)
	if card.is_empty() or card.get("deleted", false):
		issues.append({"code": "missing_card", "fact": str(number), "detail": "Selected evidence is absent or deleted."})
		return
	if number in path:
		issues.append({"code": "cyclic_argument", "fact": str(number), "detail": "Circular deduction support."})
		return
	if number in numbers:
		return
	numbers.append(number)
	if card.get("kind") == "deduction":
		var conclusion = {}
		for key in ["type", "a", "b", "role", "night", "mod", "card", "holds"]:
			if card.get("conclusion", {}).has(key):
				var value = card.conclusion[key]
				conclusion[key] = value.duplicate(true) if value is Array or value is Dictionary else value
		arguments.append({"board_number": number, "conclusion": conclusion, "supports": card.get("supports", []).duplicate()})
		if card.has("workshop_case"):
			arguments[-1]["workshop_case"] = card.workshop_case.duplicate(true)
		for support in card.get("supports", []):
			_collect(g, support, numbers, arguments, issues, path + [number])

## The listener's hunches as of the end of the previous day (state.committed_lean, set by
## Game before each night), centred on their average: + leans evil, - leans good.
## Confidence resists moves against it. Frozen for the day so refreshes stay idempotent
## (a refresh never depends on its own last output). Day 1: no hunches yet.
static func _lean(n) -> Dictionary:
	var committed: Dictionary = n.workshop_state.get("committed_lean", {})
	var belief = {}
	var total := 0.0
	for id in committed:
		belief[id] = clampf(float(committed[id]), 0.0, 1.5)
		total += belief[id]
	var mean: float = total / maxf(belief.size(), 1)
	for id in belief:
		belief[id] = belief[id] - mean
	return belief

## Common knowledge (Michael, Dec 15: NPCs know common knowledge from the start): every mind
## holds the town's home and work cards (GameBoard._home_cards) from setup, as its own receipts,
## so a reading about a block or a workplace can be paired with who lives or works there
## without a case bringing the card. Bonds are not included (who knows which relationships is
## still open).
## Built from each person's home and workplace as they stand now, in the same form as the player's
## setup receipts (so the two are one fact), not copied from those receipts: a home that changes
## after setup must not leave a stale card the judge rejects.
static func _town_profile(g, input: Dictionary) -> void:
	for p in g.w.npcs:
		for card in GameBoard.town_profile_cards(g, p):
			input.receipts.append({"card": card, "private": true})

static func _listener(input: Dictionary, n, now: Dictionary, w = null) -> void:
	# "trust" is how far the shared model takes the player's word: credibility, not rapport.
	input["listener"] = {"id": n.id, "name": n.name, "trust": n.credibility, "rapport": n.trust, "lean": _lean(n),
		"committed_requested": n.workshop_state.get("committed_requested", {}).duplicate(true), "own_gift": n.role,
		"suspicion": preload("res://sim/mind.gd").suspicion_view(n), "npc_trust": n.npc_trust.duplicate(true),
		"confidence": n.traits.get("confidence", 0.5), "insight": n.traits.get("insight", 0.5),
		"reasoning_mode": n.workshop_state.get("reasoning_mode", "bounded"),
		"confidence_mode": n.workshop_state.get("confidence_mode", "scale"),
		"theories": n.workshop_state.get("theories", {}).duplicate(true),
		"source_doubt": n.workshop_state.get("source_doubt", {}).duplicate(true),
		"known_claims": {}, "own_outings": {}, "role_beliefs": n.believed_roles.duplicate(true)}
	# The connections model: the day, what this mind's core held at its last refresh (so
	# the core is rebuilt at dawn and otherwise only tests newly held cards), and the cards
	# NPC nominators cited to it (stored cases; Shared.prepare adds the player's
	# presentations).
	var remembered: Dictionary = n.workshop_state.get("connections", {})
	input.listener["connections"] = {"day": int(now.get("day", -1)), "core": remembered.get("core", {}).duplicate(true),
		"nominations": remembered.get("nominations", []).duplicate(true)}
	# The player's answers to this mind's questions, for the acting layer (Connections.words_push;
	# docs/design/npc_questions.md). Absent when the player has said nothing to it.
	if not n.player_words.is_empty():
		input.listener.connections["words"] = n.player_words.duplicate(true)
	if not n.case_merit.is_empty():
		input.listener.connections["words"] = preload("res://game/card_picks.gd").with_words(n, n.player_words, int(now.get("day", -1)))
	input.listener["disowned_reports"] = []
	for key in n.history:
		if str(key).ends_with(":3"):
			input.listener.own_outings[str(key).trim_suffix(":3")] = not str(n.history[key]).begins_with("home")
	for e in n.info_log:
		if preload("res://sim/safety_lie.gd").is_made_up(e):
			continue   # made up to stay safe: they know it shows nothing
		var card = _reading(n.id, e)
		if e.get("disowned", false):
			input.listener.disowned_reports.append(Evidence.normalize_card(card).id)
			continue # Their own withdrawn memory is not firsthand support.
		input.receipts.append({"card": card, "private": true})
	for source in n.known_claims:
		var claim: Dictionary = n.known_claims[source]
		input.listener.known_claims[source] = {"role": claim.get("role", ""), "via": claim.get("via", "")}
		for e in claim.get("readings", []):
			var card = _reading(source, e)
			card["via"] = claim.get("via", "")
			input.receipts.append({"card": card, "private": true})
	if w != null:
		input["regular_haunts"] = known_haunts(w, n)
		input["own_home"] = own_home(w, n, input.listener.own_outings)
		if not n.is_evil():
			# An evil NPC's good self (its shadow) knows the burden its real self holds: the shadow
			# carries no burden fields, so it read as holding none, ruling itself out as the Marked
			# and leaving the Mark free for someone else (playtest 58715, note 8: Dorian, turned by
			# the curse, claimed the only Mark and then weighed Isolde being Marked).
			input["own_burden"] = own_burden(n, w.by_id.get(n.id, n) if n.is_shadow else n)
			input.listener["withheld"] = withheld_seen(w, n)
		# The Demon's kill nights as the town saw them, for spared suspicion (Connections.spared;
		# Michael, Dec 13): public deaths and public claims only, the same for every listener.
		input.listener["spared"] = spared_nights(w)
		var style: Dictionary = preload("res://sim/reasoning_style.gd").of(w, n)
		if not style.is_empty():
			input.listener["reasoning_style"] = style   # how they weigh each kind of clue (Connections.styled_share)
	for belief in n.beliefs:
		# A neighbour it saw go in and not come out: its own eyes, weighed as everyone it tells weighs
		# it, in the form it's told (MindAnswers.sighting_report), so telling it adds nothing twice.
		# Never the alibi evil made up for its Demon. Before, the witness alone ignored it, and
		# believed a lie its own window disproved (playtest 38229, Lian on Nisha; Michael, Dec 22).
		if belief.get("kind") == "stayed_in" and not belief.get("fake", false):
			var alibi = {"kind": "alibi", "source": n.id, "subject": [belief.who], "home": true, "witness": true,
				"day": belief.day, "phase": belief.phase, "block": belief.get("block", ""), "text": "I saw them go in for the night and not come out."}
			alibi["when"] = CardModel.when(alibi, now.day, now.phase)
			input.receipts.append({"card": alibi, "private": true})
		# The Changeling, met wearing its own face (Michael, Dec 22): certain, for the one who saw it.
		# Never a made-up one.
		if belief.get("kind") == "own_face" and not belief.get("fake", false):
			var face = {"kind": "own_face", "source": n.id, "subject": [n.id], "day": belief.day, "phase": belief.phase,
				"block": belief.get("block", ""), "text": "I saw my own face out there."}
			face["when"] = CardModel.when(face, now.day, now.phase)
			input.receipts.append({"card": face, "private": true})
		if belief.get("kind") != "saw":
			continue
		var card = {"kind": "sighting", "source": n.id, "subject": [belief.who],
			"day": belief.day, "phase": belief.phase, "block": belief.get("block", ""), "loc": belief.get("loc", "")}
		card["when"] = CardModel.when(card, now.day, now.phase)
		input.receipts.append({"card": card, "private": true})
	for key in n.warden_log:
		var target: String = n.warden_log[key]
		var night: int = int(key)
		var residents: Array = input.people.filter(func(p): return p.id == target)
		if night < 1 or night > now.day or residents.is_empty():
			continue
		var own_guard = {"kind": "sighting", "source": n.id, "subject": [n.id], "guard_claim": target,
			"block": residents[0].home, "day": night, "phase": C.NIGHT, "text": "My own guard statement."}
		if n.warden_saves.get(key, {}).get("target", "") == target:
			own_guard["save_claim"] = true
		input.receipts.append({"private": true, "card": own_guard})
	# No role/alignment certainty is manufactured from truth or inferred from a gift.
	input.issues.append({"code": "listener_history_partial", "fact": "", "detail": "Legacy knowledge lacks complete report/learning times and withdrawal receipts; own and known readings are retained."})

## The refusals to share a reading that `n` saw (sim/mind_withheld.gd's record): the ones it
## asked for in private, and every one before the town. For Connections.withheld.
static func withheld_seen(w, n) -> Array:
	var out: Array = []
	for r in w.withheld_refusals:
		var seen_by: Array = r.get("known_to", [])
		if str(r.get("claimant", "")) == n.id or not (n.id in seen_by or "public" in seen_by):
			continue
		var claim: Dictionary = r.get("claim", {})
		# The earliest the reading reached this listener: told before the town, or to it alone
		# (shared_to) on an earlier day, which a later public telling mustn't undo (Codex on #592).
		var shared_tick: int = int(r.shared_at) if r.has("shared_at") else -1
		if r.get("shared_to", {}).has(n.id) and (shared_tick < 0 or int(r.shared_to[n.id]) < shared_tick):
			shared_tick = int(r.shared_to[n.id])
		out.append({"claimant": str(r.claimant), "role": str(claim.get("role", "")), "night": int(claim.get("day", -1)),
			"day": int(r.get("day", 0)), "kind": str(r.get("kind", "")), "shared_day": shared_tick / 4 if shared_tick >= 0 else -1})
	return out

## The nights the Demon killed, each with what every soul alive that night was worth to its kill:
## [{"night", "values": {id: value}}]. For Connections.spared (Michael, Dec 13). The worth is
## Evil.public_claim_value of the gift the soul had claimed in public by that day (its latest
## claim then; 0 without one): the role and the night only, so a past night never changes later
## and no private state leaks in (Codex on #1012). A night with no Demon death (a ward, a failed
## kill) says nothing about whom it chose, and is left out. Alive that night: still living, or
## died later, or the night's own victim; a hanging on day n comes before night n.
static func spared_nights(w) -> Array:
	var Evil = load("res://sim/evil.gd")
	var out: Array = []
	# A Maniac may have been choosing instead (Michael, Dec 24: it picks more at random), so whom the Demon spared says
	# only as much as the Demon may have been: the chance that none of the Minions dealt is one.
	var minions: Array = w.case_script.minions if w.case_script != null else []
	var chose: float = maxf(0.0, 1.0 - float(w.initial_evil_ids.size() - 1) / float(minions.size())) if "maniac" in minions else 1.0
	for night in range(0, w.day + 1):
		var victims: Array = w.npcs.filter(func(n): return not n.alive and str(n.death_cause) == "demon" and int(n.death_day) == night)
		if victims.is_empty():
			continue
		var claimed: Dictionary = {}
		for pc in w.public_claims:  # in the order made, so a later claim replaces an earlier one
			if int(pc.get("day", 0)) <= night:
				claimed[str(pc.get("who", ""))] = str(pc.get("role", ""))
		var values: Dictionary = {}
		for n in w.npcs:
			var d: int = int(n.death_day)
			if not (n.alive or d > night or (d == night and str(n.death_cause) == "demon")):
				continue
			values[n.id] = float(Evil.public_claim_value(claimed[n.id], night)) if claimed.has(n.id) else 0.0
		out.append({"night": night, "values": values})
		if chose < 1.0:
			out[-1]["chose"] = chose
	return out

static func _reading(source: String, e: Dictionary) -> Dictionary:
	var card = {"kind": "info", "source": source, "subject": [], "role": e.get("role", ""),
		"day": e.get("day", -1), "data": e.get("data", {}), "text": e.get("text", "")}
	if e.has("phase"):
		card["phase"] = e.phase
	card["when"] = CardModel.when(card, card.day, -1)
	return card


## What a good NPC knows of its own burden (view.own_burden; Michael's design, Nov 21 via
## Seneschal): {"self", "kind"}. A burden is known to its holder unless it's hidden
## (ScriptDef.HIDDEN_SECRETS: the Delusional), so "kind" is the burden it holds and knows,
## or "" for none it would know of. An evil NPC passes none: its view is its good self's.
## `holder`: whose burden it is, the real self for a cover mind (playtest 58715, note 8); the
## Delusion eligibility stays the mind's own gift, a cover's being the gift it claims (Codex on
## #1169: an evil soul's real gift isn't what its good self reasons from).
static func own_burden(n, holder = null) -> Dictionary:
	var h = holder if holder != null else n
	var held: String = str(h.secret_mod)
	# delusional_ok: whether its gift could be the Delusional one (the deal's placement rules),
	# for its own Delusion prior (CaseEval.own_delusion_prior; shared Delusion doubt, Nov 22).
	return {"self": n.id, "kind": held if held != "" and bool(h.burden_self_known) and held not in ScriptDef.HIDDEN_SECRETS else "",
		"delusional_ok": preload("res://workshop/source_doubt.gd").could_hold_secret(str(n.role), "delusional")}

## The nights an NPC knows it spent at home, for its movement model (view.own_home):
## {"self", "block", "nights": {night: self-doubt}}. Knowledge, like known_haunts, not
## evidence: it never enters the ledger, ownership, citations or the world domain. Each night
## carries only the tiny own-reading error (burdens prototype: Sleepwalker 1.0 retired).
## "out_nights": the nights it was out, with the blocks it walked (reading-note gap 2, Nov 21:
## everyone knows their own whereabouts), as WorldNight._walk walks them: the road from home
## to the destination (C.route), except the Lamplighter's round and the Sexton's toll, which
## tour every block. A same-block outing (a Warden guarding a neighbour) is its home alone.
static func own_home(_w, n, outings: Dictionary) -> Dictionary:
	var nights: Dictionary = {}
	var out_nights: Dictionary = {}
	for k in outings:
		if not bool(outings[k]):
			nights[str(k)] = Tuning.Workshop.OWN_ERR
		else:
			var dest: String = str(n.history.get(str(k) + ":3", "")).trim_prefix("night:")
			if dest in C.BLOCKS:
				var tours: bool = dest == n.home_block and str(n.role) in ["lamplighter", "sexton"]
				out_nights[str(k)] = C.BLOCKS.keys() if tours else C.route(n.home_block, dest)
	return {"self": n.id, "block": n.home_block, "nights": nights, "out_nights": out_nights}


## The haunts an NPC knows without being told (regulars know regulars): their own, anyone's
## haunt that is their own workplace or one of their own haunts, and all of their friends'
## haunts (npc.friends; Michael, Nov 29: NPCs know the haunts it makes sense for them to know).
## Everything else
## the town says about haunts in conversation stays out of their reasoning until the
## Demonologist shows it to them (a haunt card in a case).
## It's knowledge for the trace and presence models (view.regular_haunts), not evidence: it
## never enters the ledger, ownership or citations.
static func known_haunts(w, n) -> Dictionary:
	return preload("res://sim/mind.gd").known_haunts(w, n)
