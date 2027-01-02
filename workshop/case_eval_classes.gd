## compile() and the class machinery: grouping the universe into classes every listener
## weighs alike, and each listener's per-class likelihoods and fits (split from
## `workshop/case_eval.gd`; part of CaseEval's inheritance chain).
extends "res://workshop/case_eval_content.gd"
const GoodLiars = preload("res://workshop/good_liars.gd")

const CoronerList = preload("res://workshop/coroner_list.gd")
const Maniac = preload("res://workshop/maniac.gd")
const ScriptDefRef = preload("res://sim/script_def.gd")

static var _cc_handles: Dictionary = {}
static var _cc_handles_epoch: int = -1
static var _cc_movement_epoch: int = -1
## Bumped whenever the C# compiled cases are dropped (context epoch, movement epoch, or cache cap).
## Each compiled case carries its own handle and the generation it was made in, so a case
## held across a clear, or one whose key collides with another's, can never
## reach a different case's C# entry (seed 101032: IndexOutOfRange in ComputeClassLikeCore).
static var _cc_generation: int = 0

static func _ensure_cc_epoch() -> void:
	var b = SolverBackend._bridge()
	if b == null:
		return
	var ep: int = int(b.GetContextEpoch())
	var mep: int = int(b.GetMovementEpoch())
	if ep != _cc_handles_epoch or mep != _cc_movement_epoch:
		if mep != _cc_movement_epoch and ep == _cc_handles_epoch:
			# MovementFactors cleared mid-case: existing _compiled entries hold stale MoveFactorSpecs handles.
			_compiled.clear()
		_cc_handles.clear()
		_cc_generation += 1
		_cc_handles_epoch = ep
		_cc_movement_epoch = mep

## The C# handle for this compiled case, or -1 when it isn't (or no longer) registered.
static func _handle_for(cc: Dictionary) -> int:
	if int(cc.get("cs_gen", -1)) != _cc_generation:
		return -1
	return int(cc.get("cs_handle", -1))

static var cache_enabled: bool = true
static var _compiled: Dictionary = {}
const SOFT_EVENTS: Array = ["nomination", "meeting", "vote", "vote_yes", "accusation", "reading", "clear"]

## Per presentation: the universe grouped into classes that every listener weighs alike.
## A class shares the evil team, what the role check reads, each report card's state
## (holds / healthy but wrong / source can't read healthily), the hard event facts and
## the premise. Listener-specific work is then per class, not per world.
## known: the listener's own readings, which can complete a test factor's route.
static func compile(view: Dictionary, cards: Array, case_data: Dictionary, known: Array = []) -> Dictionary:
	case_data = Solver.with_hanged_refuters(view, case_data, cards, true)
	if not SolverBackend.profiling_enabled:
		return _compile_impl(view, cards, case_data, known)
	var _st: int = SolverBackend.begin_stage("case_eval_compile")
	var _res: Dictionary = _compile_impl(view, cards, case_data, known)
	SolverBackend.end_stage(_st)
	return _res

static func _compile_impl(view: Dictionary, cards: Array, case_data: Dictionary, known: Array = []) -> Dictionary:
	var conclusion: Dictionary = case_data.conclusion
	var timeline: Dictionary = view.get("timeline", {})
	if timeline.has("events") and not (cards + known).any(func(c): return str(c.get("role", "")) == "magistrate"):
		timeline = timeline.duplicate(false)
		timeline["events"] = timeline.events.filter(func(e): return str(e.get("kind", "")) not in SOFT_EVENTS)
	var key_input = [view.get("trace_assessments", []), Solver._universe_key(view), timeline, view.people, conclusion, case_data.get("citations", {}), case_data.get("test_factors", []),
		known.map(func(c): return c.get("fact_id", c.id)) if not case_data.get("test_factors", []).is_empty() else [],
		cards.map(func(c): return [c.get("fact_id", c.id), c.kind, c.get("source", ""), c.get("role", ""), c.get("observed_at", {}), c.get("data", {}), c.get("event", ""), c.has("relay_source"), c.get("quoted", false), c.get("block", ""), c.get("night", -1), c.get("subject", ""), c.get("subjects", []), c.get("duty_only", false)])]
	if cards.any(func(c): return c.has("hearing_weight")):
		key_input.append(cards.map(func(c): return c.get("hearing_weight", 1.0)))
	if cards.any(func(c): return c.has("two_stories")):
		key_input.append(["two_stories", cards.map(func(c): return c.get("two_stories", 1.0))])  # Withdrawn.factors
	if cards.any(func(c): return c.has("passed_by")):
		key_input.append(["passed_by", cards.map(func(c): return c.get("passed_by", {}))])
	if cards.any(func(c): return c.has("relay_source")):
		key_input.append(["relay", cards.map(func(c): return [c.get("relay_source", ""), c.get("relay_observed_at", {})])])
	if cards.any(func(c): return c.has("route_trust")):
		key_input.append(cards.map(func(c): return c.get("route_trust", 1.0)))
	if cards.any(func(c): return c.has("guard_share") or c.has("save_credit")):
		key_input.append(["guards", cards.map(func(c): return [c.get("guard_share", -1.0), c.get("save_credit", 1.0)])])
	if cards.any(func(c): return c.has("out_rate")):
		# An excused caught lie's softer out-rate (LiveAssessment._mark_excuses) is scored by the
		# movement factor, so it must be in the key (found by test_caught_lie_softening).
		key_input.append(cards.map(func(c): return c.get("out_rate", -1.0)))
	if cards.any(func(c): return c.has("report_error")):
		key_input.append(cards.map(func(c): return c.get("report_error", -1.0)))  # an unmixed list's doubt (_list_broken)
	if cards.any(func(c): return c.get("count_rest", false)):
		key_input.append(["count_rest", cards.map(func(c): return c.get("count_rest", false))])
	if cards.any(func(c): return c.has("broken_chance")):
		# A count mixed with no broken chance is still mixed (its evil teller says nothing).
		key_input.append(cards.map(func(c): return [c.get("broken_chance", 0.0), c.get("count_mix", false)]))
		if cards.any(func(c): return c.get("count_mix", false)):
			# Whether a count is impossible reads the listener's own sightings (certain_for_count;
			# Codex on #346), even for a listener with no home nights to key on below.
			key_input.append(str(view.get("own_home", {}).get("self", "")))
	if cards.any(func(c): return c.get("kind", "") == "sighting" or (c.get("kind", "") == "report" and str(c.get("role", "")) in ["nightwatch"])):
		# So do the sighting contests, and which list is the listener's own (LiveActivity._disproved_vouches).
		key_input.append(["listener", str(view.get("own_home", {}).get("self", ""))])
	if cards.any(func(c): return c.get("testimony_only", false)):
		key_input.append(cards.map(func(c): return [c.get("testimony_only", false), c.get("reported_at")]))
	elif view.get("chronology", {}).has("curse"):
		# Under a curse, when something was said decides whether its teller was still good.
		key_input.append(cards.map(func(c): return c.get("reported_at")))
	var told_when: Array = Movement.Live.told_when(cards)
	if not told_when.is_empty():
		key_input.append(["told_when", told_when])  # whether a walk was told before a neighbour denied it (LiveActivity._answered_walks)
	if cards.any(func(c): return c.get("role", "") in ["augur", "psychologist"]) and not case_data.get("reading_challenges", {}).is_empty():
		# A challenged Augur or Psychologist reading drops its factor (_augur_factors, _psych_factors).
		key_input.append(case_data.get("reading_challenges", {}).keys())
	if not case_data.get("psych_err", {}).is_empty():
		key_input.append(["psych_err", case_data.psych_err])
	if cards.any(func(c): return c.get("role", "") == "psychologist"):
		# So does a Psychologist reading whose false slot and reason the player answered (_psych_factors).
		key_input.append(cards.filter(func(c): return c.get("role", "") == "psychologist").map(func(c): return [str(case_data.get("answers", {}).get(c.id, {}).get("false_slot", "")), str(case_data.get("answers", {}).get(c.id, {}).get("false_reason", ""))]))
		# And each named statement's broken-gift chance, which reads the script's minions and the
		# deal's Delusion share (_psych_statement_broken): a Poisoner-weighted factor must not be
		# reused under a script without one (Codex on #961).
		key_input.append(["psych_broken", cards.filter(func(c): return c.get("role", "") == "psychologist").map(func(c): return (c.get("data", {}).get("statements", []) as Array).map(func(st): return _psych_statement_broken(view, st) if st is Dictionary else 0.0))])
	# The town's demon mix (the demon-type declaration, game/demon_declaration.gd) changes the
	# movement factor: without it in the key, a declaration kept the old movement scores.
	var share: float = Movement.Live.day_demon_share(view)
	var is_live_view: bool = Domain.live(view)
	var has_rel_move: bool = Movement.Live.available(view) and not Movement.Live.observed(view, cards).is_empty()
	var has_move_factor: bool = has_rel_move or (Movement.Live.available(view) and share > 0.0 and Movement.Live.hex_factor_enabled and Movement.Live.has_day_evidence(cards))
	var has_silenced: bool = view.get("timeline", {}).get("events", []).any(func(e): return e.get("kind", "") == "silenced")
	var reads_watch: bool = cards.any(func(c): return str(c.get("role", "")) == "augur")  # Augur levels read DayPresence (Codex on #609)
	var has_confessor: bool = cards.any(func(c): return str(c.get("role", "")) == "confessor")
	if not view.get("regular_haunts", {}).is_empty() and (has_move_factor or reads_watch or has_silenced or has_confessor or not is_live_view):
		key_input.append(view.regular_haunts)  # traces, presence, and Confessor read regular knowledge
	if known.any(func(c): return _is_forgot_place(c)):
		key_input.append("own_forgot_place")  # an own forgotten reading splits classes by Marked holder
	if "changeling" in view.get("script_minions", []):
		key_input.append(["changeling", view.script_minions, view.get("evil_count", 2), bool(view.get("face_off", false)), view.get("faces_end"), view.get("faces_after")])  # stolen faces in the movement model
	if GoodLiars.on(view):
		key_input.append("good_lies")  # a modest claim says nothing of where they spend their nights (GoodLiars.for_walks)
	var hunts: Dictionary = Maniac.hunted(view)
	if int(hunts.maniac) | int(hunts.demon) != 0:
		key_input.append(["hunted", hunts, Maniac.kinds(view), view.get("evil_count", 2)])  # PublicEvidence.factors, with no card about a night too
	if float(view.get("confessor_share", 0.0)) > 0.0:
		key_input.append(["confessor_share", view.confessor_share, view.get("confessor_open"), view.get("confessor_told")])  # the summons in the movement model
	if (not view.get("own_home", {}).get("nights", {}).is_empty() or not view.get("own_home", {}).get("out_nights", {}).is_empty()) and (has_rel_move or not is_live_view):
		key_input.append(view.own_home)  # the movement model reads the listener's known home nights
	# Augur levels and the Hexer factor's day presence (LiveActivity.hex_kills) both read the
	# watch record (Codex on #609 and #832).
	if reads_watch or (share > 0.0 and Movement.Live.hex_factor_enabled):
		key_input.append(view.get("watched", []))
	if share > 0.0 or view.has("declared_demon_type"):
		key_input.append(share)
	if share > 0.0 and not Movement.Live.hex_factor_enabled:
		# The Hexer factor can be switched off for a judgement (diagnostics, and the
		# connections model, which reads the day evidence in one place): movement scores
		# compiled without it must not be reused with it on. In play it is on, and the key
		# is as it always was.
		key_input.append("hex_off")
	if not Movement.Live.quiet_guards_enabled or not Movement.Live.quiet_guards_skip.is_empty():
		# The same for the quiet-night Warden guards (tests and tools that weigh a case without them).
		key_input.append(["quiet_guards_off", Movement.Live.quiet_guards_enabled, Movement.Live.quiet_guards_skip.duplicate()])
	# The listener's own readings (known) are read in its worlds as the Delusional holder too
	# (shared Delusion doubt, Michael, Nov 22). When live own_burden is present, CompileOwnCountsWeighted
	# already splits own-states on ListenerDeluded, so only keyless test views need own_tellers here
	# (keeping CaseEval.compile shared across listeners in town presentations).
	var own_tellers: int = Solver.Roles.relay_mediums(Solver.person_ids(view), known) & 0xFFFF if Domain.live(view) and not known.is_empty() and view.get("own_burden", {}).is_empty() else 0
	# An argued "X is the Delusional" premise (case_data.delusion_odds) weighs X's holder
	# worlds on the after side (CaseEval.delusion_odds_fits), so X's holding splits the
	# classes as a teller's does. The odds themselves act after compile; the mask keys it.
	if Domain.live(view):
		own_tellers |= delusion_odds_mask(view, case_data)
	if own_tellers != 0:
		key_input.append(["own_tellers", own_tellers])
	# The listener's own burden rules worlds out (_own_burden_dead, and the compile's own counts),
	# so it splits the classes: without it in the key, one listener reused another's compile
	# (test_connections_cache on #799: the bare compile, cards none, cached vs fresh).
	if not view.get("own_burden", {}).is_empty():
		key_input.append(["own_burden", view.own_burden])
	# Flush any deferred movement-arena clear at compile entry, before any compiled-case
	# or factor handles are taken (Bailiff on #1047).
	var flushed: bool = Movement.Live.flush_pending_factor_clear()
	if cache_enabled or flushed:
		_ensure_cc_epoch()
	var key: String = SolverBackend.cache_key(key_input)
	if cache_enabled and _compiled.has(key):
		var cc_hit: Dictionary = _compiled[key]
		SolverBackend.lru_touch(_compiled, key, cc_hit)
		return cc_hit
	# A single 10-NPC dawn runs ~1,300 compiles; 768 wiped the working set mid-command (case 58715).
	if _compiled.size() >= 2048:
		_compiled.clear()
		_cc_handles.clear()
		_cc_generation += 1
		var b_clr = SolverBackend._bridge()
		if b_clr != null:
			b_clr.ClearCompiledCases()

	var universe: Array = Solver.universe(view)
	var n: int = universe.size()
	var reports: Array = []
	var tables: Array = []
	var valids: Array = []
	var dead = PackedByteArray()
	dead.resize(n)
	dead.fill(0)
	for card in cards:
		if not Solver.tabled(card):
			continue
		var table: PackedByteArray = Solver.report_table(view, card)
		if card.kind != "report":
			# A public event (the curse) is a fact, not a fallible reading.
			for i in range(n):
				if table[i] == 0:
					dead[i] = 1
			continue
		reports.append(card)
		tables.append(table)
		valids.append(_valid_table(view, card))
	var premise = _premise_mask(view, conclusion)
	var live: bool = Domain.live(view)
	# A presented case's movement model reads the town's public claims too (Michael, Dec 7): a
	# public claimant's gift says whether they walk, as a cited claim's does.
	var move_cards: Array = cards + (PublicEvidence.claim_cards(view, cards) if PublicEvidence.claims_public else [])
	var movement: Array = Movement.factors(view, move_cards, case_data).duplicate()
	movement.append_array(PublicEvidence.factors(view))
	movement.append_array(SpeechEvidence.factors(cards))
	movement.append_array(Withdrawn.factors(cards))
	movement.append_array(_augur_factors(view, cards, case_data, live))
	movement.append_array(_psych_factors(view, cards, case_data, live))
	movement.append_array(_save_factors(view, cards, live))

	var semantic = {}
	for card in cards + known:
		semantic[Solver.semantic_key(card)] = true
	var tests: Array = []
	for factor in case_data.get("test_factors", []):
		if is_zero_approx(float(factor.log2_ratio)):
			continue
		var routes: Array = factor.routes.filter(func(route): return route.all(func(id): return semantic.has(Solver.semantic_key(Solver.card_by_id(view, id)))))
		if not routes.is_empty():
			var f: Dictionary = factor.duplicate(true)
			f["epoch"] = conclusion.get("at", "")
			f.routes = routes
			tests.append(f)

	var movement_ok: bool = _movement_ok(view, cards, live)
	var q_arr: Array = reports.map(func(c): return chance_content(view, c))
	var out: Dictionary = _compile_classes_cs(view, universe, key, key, conclusion, cards, reports, tables, valids, dead, premise, live, movement, movement_ok, tests, q_arr, own_tellers, known.any(func(c): return _is_forgot_place(c)))
	if cache_enabled:
		_compiled[key] = out
	return out

static func _compile_classes_cs(view: Dictionary, universe: Array, key_fp: String, key: String, conclusion: Dictionary, cards: Array, reports: Array, tables: Array, valids: Array, dead: PackedByteArray, premise: PackedByteArray, live: bool, movement: Array, movement_ok: bool, tests: Array, q_arr: Array, own_tellers: int = 0, own_forgot: bool = false) -> Dictionary:
	_ensure_cc_epoch()
	var u_key: String = Solver._universe_key(view)
	var u_handle: int = SolverBackend.get_universe_handle(u_key, universe)
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(universe) if u_handle < 0 else PackedInt64Array()
	var ids: Array = Solver.person_ids(view)
	var n_people: int = ids.size()
	var roles_on: bool = bool(view.get("world_options", {}).get("roles", false))
	var chrono: Dictionary = view.get("chronology", {})
	var has_curse: bool = chrono.has("curse")
	var curse_from: int = int(chrono.curse.get("from", 0)) if has_curse else 0
	var curse_until: int = int(chrono.curse.get("until", 0)) if has_curse else 0
	var marked_m: int = Solver.Roles.marked_mask(ids, cards)
	if own_forgot:
		marked_m |= (1 << n_people) - 1  # an own forgotten reading's place weight reads the Marked soul too
	for card in cards:
		if card.get("quoted", false):
			continue
		var cdata: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
		if card.get("kind", "") == "report" and str(card.get("role", "")) == "seer" and card.get("testimony_only", false):
			for person in cdata.get("pair", []):
				var pi: int = ids.find(str(person))
				if pi >= 0:
					marked_m |= 1 << pi
		if _is_forgot_place(card):
			# Its place weight reads who the Marked soul is (and counts it among those who can
			# register evil), so worlds with different Marked holders mustn't share a class
			# (Codex on #659).
			marked_m |= (1 << n_people) - 1
		if Solver.marked_counts(card):
			var role_s: String = str(card.get("role", ""))
			if role_s == "magistrate":
				# A Magistrate's two are its nominator and nominee (Codex, #547).
				for person in [cdata.get("nominator", ""), cdata.get("nominee", "")] + cdata.get("group", cdata.get("pair", [])):
					var pi: int = ids.find(str(person))
					if pi >= 0:
						marked_m |= 1 << pi
			elif role_s == "surveyor":
				if cdata.has("block") and cdata.has("same"):
					var blk_s: String = str(cdata.get("block", ""))
					for p_i in range(n_people):
						if str(view.people[p_i].get("home", "")) == blk_s:
							marked_m |= 1 << p_i
				else:
					marked_m |= (1 << n_people) - 1
			else:
				var rdef = Solver.C.role_def(role_s)
				if rdef != null and rdef.shape == "ROLE_AT_SITE" and rdef.site_mode in ["group_count", "group_minion"]:
					for person in cdata.get(rdef.site_group_key, []):
						var pi: int = ids.find(str(person))
						if pi >= 0:
							marked_m |= 1 << pi
				else:
					marked_m |= (1 << n_people) - 1
	var mediums: int = Solver.Roles.relay_mediums(ids, cards) | own_tellers
	# Public claims bind their claimants' burdens too (the role check reads them on both sides),
	# so the classes split on them as on a cited claim (Codex on #814): separately on the
	# baseline's (every public claim) and the case's (its cards plus the public claims it doesn't
	# cite), behind a marker quad CaseEvalKernel reads. With none, the case's alone, as before.
	var spec_cards: Array = cards + (PublicEvidence.claim_cards(view, cards) if PublicEvidence.claims_public else [])
	var forbidden_specs: PackedInt32Array = Solver.Roles.forbidden_specs(view, ids, spec_cards) if (live and roles_on) else PackedInt32Array()
	if live and roles_on:
		var bg_specs: PackedInt32Array = Solver.Roles.forbidden_specs(view, ids, PublicEvidence.claim_cards(view, [])) if PublicEvidence.claims_public else PackedInt32Array()
		# A reading whose content fails is read again as a bare claim of its gift (_fits_over), which the
		# placement table can rule out: a Rumormonger holds no lone burden, a night walker isn't the
		# Unrequited. Classes split on that too, or a legal world stood for an impossible one and gave it a
		# small weight (Astra, #1245; Michael, Dec 22). A bit of its own: failing it mustn't touch a
		# reading whose content holds.
		var told_specs: PackedInt32Array = Solver.Roles.forbidden_specs(view, ids, declared_cards(cards.filter(func(card): return card.kind == "report")))
		if not bg_specs.is_empty() or not told_specs.is_empty():
			var marked := PackedInt32Array([-2, -2, bg_specs.size() / Solver.Roles.FORBIDDEN_STRIDE, told_specs.size() / Solver.Roles.FORBIDDEN_STRIDE])
			marked.append_array(bg_specs)
			marked.append_array(told_specs)
			marked.append_array(forbidden_specs)
			forbidden_specs = marked
	var curr_conv: bool = Solver._curse_active_at(view, "Current alignment")
	var concl_at = conclusion.get("at", view.get("alignment_epoch", ""))
	var concl_conv: bool = Solver._curse_active_at(view, concl_at)
	var k: int = reports.size()

	var flat_tables := PackedByteArray()
	var flat_valids := PackedByteArray()
	if k == 1:
		flat_tables = tables[0]
		flat_valids = valids[0]
	elif k > 1:
		for i in range(k):
			flat_tables.append_array(tables[i])
			flat_valids.append_array(valids[i])

	var q_packed := PackedFloat64Array()
	q_packed.resize(k)
	for i in range(k):
		q_packed[i] = float(q_arr[i])

	var test_specs := PackedInt32Array()
	test_specs.resize(tests.size() * 2)
	for j in range(tests.size()):
		test_specs[j * 2] = Solver.person_index(view, str(tests[j].target))
		test_specs[j * 2 + 1] = 1 if Solver._curse_active_at(view, tests[j].epoch) else 0

	var move_specs := PackedInt32Array()
	var move_doubles := PackedFloat64Array()
	move_specs.resize(movement.size() * 5)
	move_doubles.resize(movement.size() * 2)
	for fi in range(movement.size()):
		var f: Dictionary = movement[fi]
		var m_off: int = fi * 5
		move_specs[m_off + 4] = int(f.get("passed", 0))  # who passed the reading on (RoleConstraints.PassersEvil)
		if f.get("joint_live", false):
			move_specs[m_off] = 0
			move_specs[m_off + 1] = Movement.Live._ensure_factor_handle(f)
			move_specs[m_off + 2] = 0
			move_specs[m_off + 3] = 0
			move_doubles[fi * 2] = 0.0
			move_doubles[fi * 2 + 1] = 1.0
		elif f.get("psych_pair", false):
			# Kind 3: the Psychologist's index in bits 0-7, the two speakers' in 8-15 and 16-23,
			# then the curse and live flags; the untrusted rate in millionths in the third slot.
			move_specs[m_off] = 3
			move_specs[m_off + 1] = (int(f.src_idx) & 0xFF) | ((int(f.a_idx) & 0xFF) << 8) | ((int(f.b_idx) & 0xFF) << 16) | ((1 if bool(f.conv_evil) else 0) << 24) | ((1 if bool(f.is_live) else 0) << 25) \
				| ((1 if bool(f.get("a_conv", false)) else 0) << 26) | ((1 if bool(f.get("b_conv", false)) else 0) << 27) | ((1 if bool(f.get("relay_conv", false)) else 0) << 28)
			# The untrusted rate in millionths (low 20 bits), the relaying Medium's index + 1 above
			# (0 for none).
			move_specs[m_off + 2] = int(roundf(Tuning.Workshop.PSYCH_UNTRUSTED_TRUE * 1000000.0)) | ((int(f.get("relay_idx", -1)) + 1) << 20)
			# Each good speaker's broken-gift chance in ten-thousandths, A low, B high (option (b)).
			# The usual error folds in here, so the second double can carry the listener's own error
			# for the reading as a whole.
			var fail_a: float = 1.0 - (1.0 - DEFAULT_ERR) * (1.0 - float(f.get("broken_a", 0.0)))
			var fail_b: float = 1.0 - (1.0 - DEFAULT_ERR) * (1.0 - float(f.get("broken_b", 0.0)))
			move_specs[m_off + 3] = int(roundf(fail_a * 10000.0)) | (int(roundf(fail_b * 10000.0)) << 16)
			move_doubles[fi * 2] = float(f.p_ref)
			move_doubles[fi * 2 + 1] = float(f.get("err", DEFAULT_ERR))
		elif f.get("augur_crossing", false):
			# The level in bits 16-17; the spec's numbers go over as one registered array:
			# [n, r, later count, (hanged, alive mask) per hanging, then (at, near) per person].
			var packed_af: int = (int(f.src_idx) & 0xFFFF) | ((int(f.level) & 3) << 16) | ((1 if bool(f.conv_evil) else 0) << 18) | ((1 if bool(f.is_live) else 0) << 19)
			var spec_af: Dictionary = f.spec
			var later_af: Array = spec_af.get("later", [])
			var n_af: int = int(spec_af.pres.size() / 2)
			var roles_af: int = int(spec_af.get("minion_roles", 0))
			var blob := PackedFloat64Array([float(n_af), float(roles_af), float(later_af.size())])
			for lh in later_af:
				blob.append(float(lh[0]))
				blob.append(float(lh[1]))
			blob.append_array(spec_af.pres)
			move_specs[m_off] = 2
			move_specs[m_off + 1] = packed_af
			move_specs[m_off + 2] = int(SolverBackend._bridge().CaseEvalRegisterPresenceWeights(blob))
			move_specs[m_off + 3] = 0
			move_doubles[fi * 2] = float(f.p_ref)
			move_doubles[fi * 2 + 1] = DEFAULT_ERR
		else:
			var t_idx: int = Solver.person_index(view, str(f.target))
			var f_ep = f.get("epoch", view.get("alignment_epoch", ""))
			var is_mm: bool = f.get("origin", "") == "movement_model"
			move_specs[m_off] = 1
			move_specs[m_off + 1] = t_idx
			move_specs[m_off + 2] = 1 if Solver._curse_active_at(view, f_ep) else 0
			move_specs[m_off + 3] = 1 if is_mm else 0
			move_doubles[fi * 2] = float(f.log2_ratio)
			move_doubles[fi * 2 + 1] = (maxf(float(f.good_marked_likelihood), 1e-12) / maxf(float(f.good_likelihood), 1e-12)) if is_mm else 1.0

	var header := PackedInt32Array([
		n_people,
		1 if live else 0,
		1 if roles_on else 0,
		1 if has_curse else 0,
		marked_m,
		mediums,
		1 if movement.any(func(f): return f.get("joint_live", false) and not f.get("profiles", []).is_empty() and f.profiles[0].has("unrequited")) else 0,  # Unrequited holders' own column
		1 if curr_conv else 0,
		1 if concl_conv else 0,
		k,
		1 if movement_ok else 0,
		curse_from,
		curse_until,
	])

	var q_dyn := PackedByteArray()
	q_dyn.resize(k)
	for j in range(k):
		q_dyn[j] = 1 if uses_table_chance_content(reports[j]) else 0

	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("CaseEval.compile", pack_u)
	var b = SolverBackend._bridge()
	var cc_h: int = int(b.CaseEvalCompile(u_handle, fallback, header, dead, premise, flat_tables, flat_valids, q_packed, q_dyn, test_specs, move_specs, move_doubles, forbidden_specs))
	_cc_handles[key] = cc_h

	var raw_ints: PackedInt32Array = b.CaseEvalGetCompiledInts(cc_h)
	var raw_bytes: PackedByteArray = b.CaseEvalGetCompiledBytes(cc_h)
	var raw_doubles: PackedFloat64Array = b.CaseEvalGetCompiledDoubles(cc_h)

	var nc: int = raw_ints[0]
	var n_worlds: int = raw_ints[1]
	var n_gbits: int = raw_ints[2]
	var p: int = 3
	var team: PackedInt32Array = raw_ints.slice(p, p + nc); p += nc
	var rep: PackedInt32Array = raw_ints.slice(p, p + nc); p += nc
	var group: PackedInt32Array = raw_ints.slice(p, p + nc); p += nc
	var group_bits: Array = []
	group_bits.resize(n_gbits)
	for gi in range(n_gbits):
		group_bits[gi] = int(raw_ints[p + gi])
	p += n_gbits
	var class_of: PackedInt32Array = raw_ints.slice(p, p + n_worlds)

	var bp: int = 0
	var prem: PackedByteArray = raw_bytes.slice(bp, bp + nc); bp += nc
	var is_dead: PackedByteArray = raw_bytes.slice(bp, bp + nc); bp += nc
	var s_len: int = nc * k
	var states: PackedByteArray = raw_bytes.slice(bp, bp + s_len); bp += s_len
	var t_len: int = nc * tests.size()
	var test_hold: PackedByteArray = raw_bytes.slice(bp, bp + t_len)

	var count: PackedFloat64Array = raw_doubles.slice(0, nc)
	var move: PackedFloat64Array = raw_doubles.slice(nc, 2 * nc)

	var out = {"input": key_fp, "key": key, "reports": reports, "tables": tables, "valids": valids, "move": move,
		"movement": movement.map(func(f): return f.label), "factors": movement, "tests": tests, "test_hold": test_hold, "group": group, "group_bits": group_bits, "movement_ok": movement_ok,
		"q": q_arr, "q_dyn": q_dyn, "team": team, "rep": rep, "_rep_key": SolverBackend.cache_key(rep), "count": count,
		"premise": prem, "dead": is_dead, "states": states, "class_of": class_of, "k": k,
		"cs_handle": cc_h, "cs_gen": _cc_generation}
	for factor in movement:
		out.movement.append_array(factor.get("relationships", []))
	return out

static var _coarse_cache: Dictionary = {}

## A good listener knows its own burden unless it's hidden (WorkshopBridge.own_burden;
## ScriptDef.HIDDEN_SECRETS), so its worlds where it holds a burden it would know of, other
## than the one it knows, are impossible: it can't be Marked unaware, and, one burden to a
## game, a known holder rules out every other. Marks those worlds dead (dead is in the class
## key, so classes split by it). A hidden burden on the listener stays possible.
static func _own_burden_dead(view: Dictionary, universe: Array, dead: PackedByteArray) -> void:
	var ob: Dictionary = view.get("own_burden", {})
	if ob.is_empty():
		return
	var me: int = Solver.person_index(view, str(ob.get("self", "")))
	if me < 0:
		return
	for i in range(universe.size()):
		if not _own_burden_ok(ob, me, universe[i]):
			dead[i] = 1

## Whether a world fits what the listener knows of its own burden (see _own_burden_dead).
static func _own_burden_ok(ob: Dictionary, me: int, w: Dictionary) -> bool:
	var known: String = str(ob.get("kind", ""))
	var mine: String = ""
	if int(w.get("marked", -1)) == me:
		mine = "marked"
	elif int(w.get("holders", 0)) & (1 << me):
		mine = str(w.get("modifier", ""))
	return mine == known or (mine in ScriptDefRef.HIDDEN_SECRETS and known == "")

## Knowledge, not evidence: zero the classes it rules out on both sides of the case (the
## role fits before and after), as the listener's known-good people are, so a case with no
## burden evidence moves nobody (test_workshop_secrets, test_workshop_votes on bc9a742d).
## The classes split by it already (dead, in the class key), so each class's rep speaks for it.
static func _own_burden_fits(view: Dictionary, cc: Dictionary, fits: PackedFloat64Array) -> PackedFloat64Array:
	var ob: Dictionary = view.get("own_burden", {})
	if ob.is_empty() or not Domain.live(view):
		return fits
	var me: int = Solver.person_index(view, str(ob.get("self", "")))
	if me < 0:
		return fits
	var worlds: Array = Solver.universe(view)
	var out: PackedFloat64Array = fits.duplicate() # never modify a cached role table
	for c in range(out.size()):
		if not _own_burden_ok(ob, me, worlds[cc.rep[c]]):
			out[c] = 0.0
	return out

## Who passed on a reading heard only second-hand, packed as the role check's card slot is. An Augur's and a
## Psychologist's factor counts for nothing where they're all evil (Codex on #1376).
static func _passed_packed(view: Dictionary, card: Dictionary) -> int:
	var passed: PackedInt32Array = Solver.Roles.inventors(view, card)
	return passed[0] | (passed[1] << 16)

## A world's movement/trace likelihood ratio (good everywhere = 1), as the support
## model's world_score without its prior ranks.
static func _augur_factors(view: Dictionary, cards: Array, case_data: Dictionary, live: bool) -> Array:
	var result: Array = []
	var challenges: Dictionary = case_data.get("reading_challenges", {})
	for card in cards:
		if card.kind != "report" or card.get("role", "") != "augur" or card.get("quoted", false) or card.get("testimony_only", false):
			continue
		if challenges.has(card.id):
			continue
		var src: String = str(card.get("source", ""))
		var src_idx: int = Solver.person_index(view, src)
		if src_idx < 0:
			continue
		if live and (not Domain._gift_time_gd(card) or not Solver.History.observer_alive(view, src, Solver.History.learned_at(card))):
			continue
		var spec: Dictionary = Solver.augur_day_spec(view, cards, card)
		if not spec.has_day_evidence:
			continue
		result.append({
			"origin": "augur_crossing",
			"augur_crossing": true,
			"target": "",
			"log2_ratio": 1.0,
			"label": "Day %d: how close evil came to Augur %s" % [int(spec.day), Solver.person_name(view, src)],
			"cards": [card.id],
			"src": src,
			"src_idx": src_idx,
			"level": int(spec.level),
			"conv_evil": Solver._curse_active_at(view, card.get("observed_at", {})),
			"is_live": live,
			"spec": spec,
			"p_ref": float(spec.p_ref),
			"passed": _passed_packed(view, card),
		})
	return result

## The Psychologist's pair (F25; Michael, Dec 12): "one of A's and B's statements was false". In
## each world where the Psychologist reads soundly, its chance is 1 - tA x tB: a good soul's
## statement holds but for the usual error, while an evil one's holds only
## Tuning.Workshop.PSYCH_UNTRUSTED_TRUE of the time (by alignment alone: see the kernel's
## PsychStatementTrue). So the pair mostly points at
## whichever of the two is likelier evil, and a pair of two trusted souls doubts the Psychologist
## itself. Its own soundness is the usual source check, as for the Augur. This replaces the hard
## rule that a pair of two cited statements ruled out every sound-Psychologist world.
## Reference chance p_ref: the pair's chance with each speaker evil at the town's evil share (and
## a good one's gift broken at its own chance), so a reading weighs relative to what such a pair
## usually says, as the Augur's p_ref does.
static func _psych_factors(view: Dictionary, cards: Array, case_data: Dictionary, live: bool) -> Array:
	var result: Array = []
	var challenges: Dictionary = case_data.get("reading_challenges", {})
	var n_people: int = view.get("people", []).size()
	var share: float = clampf(float(view.get("evil_count", 2)) / float(maxi(1, n_people - 1)), 0.0, 1.0)
	for card in cards:
		if card.kind != "report" or card.get("role", "") != "psychologist" or card.get("quoted", false) or card.get("testimony_only", false):
			continue
		if challenges.has(card.id):
			continue
		# An answer naming the false slot as a lie brings its own factor (case_graph.gd's
		# psychologist_lie), which this one would double (Quill on #961). Any other answer (a slot
		# alone, or "misled", which the theory fit scores but the posterior doesn't) adds no
		# evidence of its own, so the pair keeps weighing (Codex on #961).
		var ans: Dictionary = case_data.get("answers", {}).get(card.id, {})
		if str(ans.get("false_slot", "")) in ["0", "1"] and str(ans.get("false_reason", "")) == "lying":
			continue
		var data: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
		if str(data.get("mode", "")) != "pair" or not (data.get("statements") is Array) or data.statements.size() != 2:
			continue
		var src: String = str(card.get("source", ""))
		var src_idx: int = Solver.person_index(view, src)
		var a_idx: int = Solver.person_index(view, str(data.statements[0].get("source", "")))
		var b_idx: int = Solver.person_index(view, str(data.statements[1].get("source", "")))
		if src_idx < 0 or a_idx < 0 or b_idx < 0:
			continue
		if live and (not Domain._gift_time_gd(card) or not Solver.History.observer_alive(view, src, card.get("observed_at", {}))):
			continue
		var broken_a: float = _psych_statement_broken(view, data.statements[0])
		var broken_b: float = _psych_statement_broken(view, data.statements[1])
		# A relayed pair (a Medium passing on a dead Psychologist's reading) says nothing where the
		# Medium is evil or broken at the relay, as the role check lets such a relay be made up
		# (Codex on #961).
		var relayer: String = str(card.get("relay_source", ""))
		var relay_idx: int = Solver.person_index(view, relayer) if relayer != "" else -1
		var relay_at = card.get("relay_observed_at", card.get("observed_at", {}))
		result.append({
			"origin": "psych_pair",
			"psych_pair": true,
			"target": "",
			"log2_ratio": 1.0,
			"label": "Psychologist %s: one of two statements was false" % Solver.person_name(view, src),
			"cards": [card.id],
			"src": src,
			"src_idx": src_idx,
			"a_idx": a_idx,
			"b_idx": b_idx,
			"conv_evil": Solver._curse_active_at(view, card.get("observed_at", {})),
			"is_live": live,
			"p_ref": 1.0 - ((1.0 - share) * (1.0 - DEFAULT_ERR) * (1.0 - broken_a) + share * Tuning.Workshop.PSYCH_UNTRUSTED_TRUE) * ((1.0 - share) * (1.0 - DEFAULT_ERR) * (1.0 - broken_b) + share * Tuning.Workshop.PSYCH_UNTRUSTED_TRUE),
			"broken_a": broken_a,
			"broken_b": broken_b,
			"err": float(case_data.get("psych_err", {}).get(str(card.id), DEFAULT_ERR)),
			# Each speaker's alignment at the time of their own statement, not the reading's: a
			# speaker turned by the curse after speaking spoke as good (Codex on #961).
			"a_at": preload("res://workshop/live_evidence.gd").stamp(data.statements[0]),
			"b_at": preload("res://workshop/live_evidence.gd").stamp(data.statements[1]),
			"a_conv": Solver._curse_active_at(view, preload("res://workshop/live_evidence.gd").stamp(data.statements[0])),
			"b_conv": Solver._curse_active_at(view, preload("res://workshop/live_evidence.gd").stamp(data.statements[1])),
			"passed": _passed_packed(view, card),
			"relay_idx": relay_idx,
			"relayer": relayer,
			"relay_at": relay_at,
			"relay_conv": Solver._curse_active_at(view, relay_at) if relay_idx >= 0 else false,
		})
	return result

## A good speaker's named statement can be false without a lie when it's a gift reading and the
## gift was broken that night (option (b), Michael, Dec 12): the deal's own chances, poisoned
## (ReadingChallenges.poison_chance, one good soul a night) or Delusional (the deal's share),
## combined as independent ways the gift fails, as a Lamplighter's count's are
## (SourceDoubt.count_broken_chance). No new number. 0 for a sighting or an alibi, which no gift
## breaks. Listener-free, as the factor is compiled for every listener alike.
static func _psych_statement_broken(view: Dictionary, st: Dictionary) -> float:
	var role: String = str(st.get("role", ""))
	if role == "" or not (str(st.get("kind", "")) in ["info", "report"]):
		return 0.0
	var SourceDoubt = preload("res://workshop/source_doubt.gd")
	var src: String = str(st.get("source", ""))
	var poison: float = preload("res://workshop/reading_challenges.gd").poison_chance(view, {}, int(st.get("day", -1)))
	var delusional: float = SourceDoubt._deal_delusion(view, src) if SourceDoubt.could_hold_secret(role, "delusional") else 0.0
	return clampf(1.0 - (1.0 - poison) * (1.0 - delusional) * (1.0 - GoodLiars.reading_doubt(view, role)), 0.0, 1.0)

## Fixture views: sightings and alibis that can't all be true leave no consistent world.
## (Live views check routes inside the role check.)
static func _movement_ok(view: Dictionary, cards: Array, live: bool) -> bool:
	if live:
		return true
	return Solver.solve(view, cards).get("movement_ok", true)

## How far the listener credits a test factor's best route: the product over its cards
## of each reading's reliability (0 when they reject one outright).
static func _route_credit(view: Dictionary, factor: Dictionary, listener: Dictionary, own_ids: Array) -> float:
	var best = 0.0
	for route in factor.routes:
		var credit = 1.0
		for id in route:
			var card: Dictionary = Solver.card_by_id(view, id)
			if card.kind == "report":
				credit *= (1.0 - reading_error(view, card, listener, own_ids)) / (1.0 - (OWN_ERR if id in own_ids else DEFAULT_ERR))
			elif listener.get("reading_reliability", {}).has(Solver.semantic_key(card)):
				credit *= float(listener.reading_reliability[Solver.semantic_key(card)])
		best = maxf(best, clampf(credit, 0.0, 1.0))
	return best

## Test factors per class: 2^log2_ratio where the target is evil, mixed with no
## effect by how far the listener credits the route.
static func _test_like(view: Dictionary, cc: Dictionary, listener: Dictionary, own_ids: Array) -> PackedFloat64Array:
	var nc: int = cc.team.size()
	var out = PackedFloat64Array()
	out.resize(nc)
	out.fill(1.0)
	var tests: Array = cc.tests
	var m: int = tests.size()
	if m == 0:
		return out
	var hold: PackedByteArray = cc.test_hold
	for j in range(m):
		var w: float = _route_credit(view, tests[j], listener, own_ids)
		var ratio: float = pow(2.0, float(tests[j].log2_ratio))
		for c in range(nc):
			if hold[c * m + j] == 1:
				out[c] *= (1.0 - w) + w * ratio
	return out

static var _own_cache: Dictionary = {}

## Class counts refined by the listener's own private readings' states (3^own states).
## Helper: world modifier code (0..3) for a burden name, or -1 for none.
static func _own_burden_mod(kind: String) -> int:
	return int(Solver.Roles.BURDEN_CODES.get(kind, 0)) - 1

static func _own_burden_hidden_mask() -> int:
	var m: int = 0
	for h in ScriptDefRef.HIDDEN_SECRETS:
		var code: int = _own_burden_mod(str(h))
		if code >= 0:
			m |= 1 << code
	return m

## The listener's chance of being the Delusional before any evidence, for its own worlds' weight
## (shared Delusion doubt, Michael, Nov 22): Tuning.Workshop.OWN_DELUSION_PRIOR for a good
## listener with the secret on the script, 0 for one whose gift the deal never makes Delusional
## (SourceDoubt.could_hold_secret) or that knows it isn't, -1 (the deal's share stands) otherwise.
## What it knows of its own burden rules the worlds out in the kernel (CaseEvalKernel.OwnBurdenOk).
static func own_delusion_prior(view: Dictionary, knowledge: Dictionary) -> float:
	if not Domain.live(view) or view.get("own_burden", {}).is_empty():
		return -1.0
	if not "delusional" in view.get("world_options", {}).get("modifiers", []):
		return -1.0
	var ob: Dictionary = view.own_burden
	var can: bool = bool(ob.delusional_ok) if ob.has("delusional_ok") else preload("res://workshop/source_doubt.gd").could_hold_secret(str(knowledge.get("own_role", "")), "delusional")
	if knowledge.get("not_delusional", false) or not can:
		return 0.0
	return Tuning.Workshop.OWN_DELUSION_PRIOR

static var _own_delusion_weight_cache: Dictionary = {}

## The weight on the listener's own Delusional-holder worlds (CaseEvalKernel.OwnDelusionWeight,
## in GDScript): over the worlds its own-burden knowledge allows with it good, the odds of
## `prior` over those worlds' own odds. 1 for a negative prior or none or every world held.
static func own_delusion_weight(view: Dictionary, prior: float) -> float:
	var ob: Dictionary = view.get("own_burden", {})
	var me: int = Solver.person_index(view, str(ob.get("self", ""))) if not ob.is_empty() else -1
	if prior < 0.0 or me < 0:
		return 1.0
	var key: String = str([Solver._universe_key(view), me, str(ob.get("kind", "")), prior])
	if not _own_delusion_weight_cache.has(key):
		var good: int = 0
		var held: int = 0
		for w in Domain.worlds(view):
			if int(w.evil) & (1 << me) or not _own_burden_ok(ob, me, w):
				continue
			good += 1
			if _listener_deluded(w, me):
				held += 1
		var f: float = 1.0
		if held > 0 and held < good:
			var sh: float = float(held) / float(good)
			f = 0.0 if prior <= 0.0 else (prior / (1.0 - prior)) * ((1.0 - sh) / sh)
		if _own_delusion_weight_cache.size() > 256:
			_own_delusion_weight_cache.clear()
		_own_delusion_weight_cache[key] = f
	return float(_own_delusion_weight_cache[key])

## Whether `me` is the world's Delusional holder (CaseEvalKernel.ListenerDeluded).
## case_data.delusion_odds = {person id: odds factor > 0}: the argued premise that a person is
## the Delusional. The people it names (bitmask over Solver.person_ids), skipping factor 1.
static func delusion_odds_mask(view: Dictionary, case_data: Dictionary) -> int:
	var odds: Dictionary = case_data.get("delusion_odds", {})
	var m: int = 0
	for pid in odds:
		var pi: int = Solver.person_index(view, str(pid))
		if pi >= 0 and pi < 16 and float(odds[pid]) > 0.0 and not is_equal_approx(float(odds[pid]), 1.0):
			m |= 1 << pi
	return m

## The after side's per-class role fits with case_data.delusion_odds applied: each class whose
## worlds have that person as the Delusional holder is multiplied by the factor. The before side
## is left alone, so the argued premise is what moves belief. It composes with the shared
## Delusion core: the listener's own-prior weight (own counts) and the uniform draw are unchanged.
## Classes split by the person's holding (delusion_odds_mask in compile), so the rep decides.
static func delusion_odds_fits(view: Dictionary, cc: Dictionary, case_data: Dictionary, fits: PackedFloat64Array) -> PackedFloat64Array:
	var odds: Dictionary = case_data.get("delusion_odds", {})
	if odds.is_empty() or not Domain.live(view):
		return fits
	var factors: Array = []
	for pid in odds:
		var pi: int = Solver.person_index(view, str(pid))
		var f: float = float(odds[pid])
		if pi >= 0 and pi < 16 and f > 0.0 and not is_equal_approx(f, 1.0):
			factors.append([pi, f])
	if factors.is_empty():
		return fits
	var out: PackedFloat64Array = fits.duplicate() # Never modify a cached role table.
	var universe: Array = Solver.universe(view)
	var rep: PackedInt32Array = cc.rep
	for c in range(out.size()):
		var w: Dictionary = universe[rep[c]]
		for e in factors:
			if _listener_deluded(w, int(e[0])):
				out[c] *= float(e[1])
	return out

static func _listener_deluded(w: Dictionary, me: int) -> bool:
	return int(w.get("marked", -1)) != me and str(w.get("modifier", "")) == "delusional" and (int(w.get("holders", 0)) & (1 << me)) != 0

## Depends only on which own cards there are (and any live listener's own_burden filter and own
## Delusion prior), so listeners sharing the same compiled case share it without breaking
## CaseEval.compile reuse. "weights": each state's own Delusion weight (1 off its Delusional worlds).
static func _own_counts(view: Dictionary, cc: Dictionary, own: Array, knowledge: Dictionary = {}) -> Dictionary:
	var ob: Dictionary = view.get("own_burden", {}) if Domain.live(view) else {}
	var ob_me: int = Solver.person_index(view, str(ob.get("self", ""))) if not ob.is_empty() else -1
	var ob_mod: int = _own_burden_mod(str(ob.get("kind", ""))) if ob_me >= 0 else -1
	var d_prior: float = own_delusion_prior(view, knowledge) if ob_me >= 0 else -1.0
	if own.is_empty() and ob_me < 0:
		return {"states": 1, "counts": cc.count, "of": PackedInt32Array(), "codes": [PackedByteArray()], "weights": PackedFloat64Array([1.0])}
	var ref: Array = [cc.input, cc.get("cs_gen", -1), cc.get("cs_handle", -1), own.map(func(c): return c.get("fact_id", c.id)), ob_me, ob_mod, d_prior]
	var key: String = SolverBackend.cache_key(ref)
	if cache_enabled and _own_cache.has(key):
		var own_hit: Dictionary = _own_cache[key]
		SolverBackend.lru_touch(_own_cache, key, own_hit)
		return own_hit
	if _own_cache.size() >= 256:
		SolverBackend.evict_half(_own_cache)
	var tables: Array = own.map(func(c): return Solver.report_table(view, c))
	var valids: Array = own.map(func(c): return _valid_table(view, c))
	var out: Dictionary = _own_counts_cs(view, cc, own, tables, valids, ob_me, ob_mod, d_prior)
	if cache_enabled:
		_own_cache[key] = out
	return out

static func _own_counts_cs(view: Dictionary, cc: Dictionary, own: Array, tables: Array, valids: Array, ob_me: int = -1, ob_mod: int = -1, d_prior: float = -1.0) -> Dictionary:
	_ensure_cc_epoch()
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var cc_h: int = _handle_for(cc)
	var k_own: int = own.size()
	var flat_tables := PackedByteArray()
	var flat_valids := PackedByteArray()
	if k_own == 1:
		flat_tables = tables[0]
		flat_valids = valids[0]
	elif k_own > 1:
		for i in range(k_own):
			flat_tables.append_array(tables[i])
			flat_valids.append_array(valids[i])
	var fb_class_of: PackedInt32Array = cc.class_of if cc_h < 0 else PackedInt32Array()
	var u_handle: int = -1
	var fb_worlds := PackedInt64Array()
	if ob_me >= 0:
		var u_key: String = Solver._universe_key(view)
		var universe: Array = Solver.universe(view)
		u_handle = SolverBackend.get_universe_handle(u_key, universe)
		if u_handle < 0:
			fb_worlds = SolverBackend.pack_worlds(universe)
	var hidden_mask: int = _own_burden_hidden_mask() if ob_me >= 0 else 0
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("CaseEval._own_counts", pack_u)
	var b = SolverBackend._bridge()
	var ns: int = int(b.CaseEvalCompileOwnCounts(cc_h, fb_class_of, cc.team.size(), k_own, flat_tables, flat_valids, u_handle, fb_worlds, ob_me, ob_mod, hidden_mask, d_prior))
	var of: PackedInt32Array = b.CaseEvalGetLastOwnOf()
	var weights: PackedFloat64Array = b.CaseEvalGetLastOwnWeights()
	var flat_codes: PackedByteArray = b.CaseEvalGetLastOwnFlatCodes()
	var counts: PackedFloat64Array = b.CaseEvalGetLastOwnCounts()
	var codes: Array = []
	codes.resize(ns)
	for s in range(ns):
		codes[s] = flat_codes.slice(s * k_own, (s + 1) * k_own) if k_own > 0 else PackedByteArray()
	return {"states": ns, "counts": counts, "of": of, "codes": codes, "_flat_codes": flat_codes, "weights": weights}

## Likelihood factor of one state for a card: holds, healthy but wrong, or no healthy reading.
static func _factor(st: int, err: float, q: float) -> float:
	match st:
		0: return (1.0 - err) + err * q
		1: return err * q
	return q

## The case's likelihood per class. skip >= 0 leaves that report card out (pivotal check).
static func _class_like(cc: Dictionary, errs: Array, skip: int) -> PackedFloat64Array:
	return _class_like_cs(cc, errs, skip)

static func _listener_q_gd(cc: Dictionary, team_prior: PackedFloat64Array, fits_before: PackedFloat64Array, counts: PackedFloat64Array, own_like: PackedFloat64Array, test_like: PackedFloat64Array, ns: int) -> PackedFloat64Array:
	var k: int = cc.k
	var out := PackedFloat64Array()
	out.resize(k)
	var q_dyn: PackedByteArray = cc.get("q_dyn", PackedByteArray())
	var any_dyn: bool = false
	if q_dyn.size() == k:
		for j in range(k):
			if q_dyn[j] != 0:
				any_dyn = true
				break
	if not any_dyn:
		for j in range(k):
			out[j] = float(cc.q[j])
		return out
	var nc: int = cc.team.size()
	var dead: PackedByteArray = cc.dead
	var team: PackedInt32Array = cc.team
	var move: PackedFloat64Array = cc.move
	var states: PackedByteArray = cc.states
	var move_ok: bool = cc.movement_ok
	var pre_weight := PackedFloat64Array()
	pre_weight.resize(nc)
	for c in range(nc):
		if dead[c] != 0:
			continue
		var move_c: float = move[c] if move_ok else 0.0
		var base_c: float = team_prior[team[c]] * fits_before[c] * move_c * test_like[c]
		if base_c <= 0.0:
			continue
		var own_w: float = 0.0
		var row_base: int = c * ns
		for o in range(ns):
			own_w += counts[row_base + o] * own_like[o]
		pre_weight[c] = base_c * own_w
	var q_floor: float = Tuning.Workshop.CHANCE_CONTENT_FLOOR
	for j in range(k):
		if q_dyn[j] != 0:
			var w_valid: float = 0.0
			var w_hold: float = 0.0
			for c in range(nc):
				var st: int = states[c * k + j]
				if st == 2:
					continue
				var wc: float = pre_weight[c]
				w_valid += wc
				if st == 0:
					w_hold += wc
			out[j] = clampf(w_hold / w_valid, q_floor, 1.0) if w_valid > 0.0 else float(cc.q[j])
		else:
			out[j] = float(cc.q[j])
	return out

static func _class_like_gd(cc: Dictionary, errs: Array, skip: int, q_override = null) -> PackedFloat64Array:
	var nc: int = cc.team.size()
	var k: int = cc.k
	var like = PackedFloat64Array()
	like.resize(nc)
	var states: PackedByteArray = cc.states
	var dead: PackedByteArray = cc.dead
	var q = cc.q if q_override == null else q_override
	var f = PackedFloat64Array()
	f.resize(3 * k)
	for c in range(k):
		for st in range(3):
			f[3 * c + st] = 1.0 if c == skip else _factor(st, errs[c], q[c])
	for x in range(nc):
		if dead[x] == 1:
			like[x] = 0.0
			continue
		var v = 1.0
		var at: int = x * k
		for c in range(k):
			v *= f[3 * c + states[at + c]]
		like[x] = v
	return like

static func _class_like_cs(cc: Dictionary, errs: Array, skip: int) -> PackedFloat64Array:
	_ensure_cc_epoch()
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var cc_h: int = _handle_for(cc)
	var k: int = int(cc.k)
	var errs_p := PackedFloat64Array()
	errs_p.resize(k)
	for i in range(k):
		errs_p[i] = float(errs[i])
	var fb_states: PackedByteArray = cc.states if cc_h < 0 else PackedByteArray()
	var fb_dead: PackedByteArray = cc.dead if cc_h < 0 else PackedByteArray()
	var fb_q := PackedFloat64Array()
	if cc_h < 0:
		fb_q.resize(k)
		for i in range(k):
			fb_q[i] = float(cc.q[i])
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("CaseEval._class_like", pack_u)
	return SolverBackend._bridge().CaseEvalClassLike(cc_h, cc.team.size(), k, fb_states, fb_dead, fb_q, errs_p, skip)

## The likelihood of each own-reading state (decoded from base 3).
static func _state_like(view: Dictionary, own: Array, errs: Array, codes: Array) -> PackedFloat64Array:
	var out = PackedFloat64Array()
	out.resize(codes.size())
	var qs: Array = own.map(func(c): return own_chance_content(view, c))
	for o in range(codes.size()):
		var v = 1.0
		for c in range(own.size() - 1, -1, -1):
			v *= _factor(codes[o][c], errs[c], qs[c])
		out[o] = v
	return out

## chance_content for one of the listener's own readings held outside the case (the own
## states): where its table checks its content, the gift's draw; where it doesn't (a role-checked
## reading, a Seer's, whose content only the role check reads, and the role check reads case
## cards), 1, so a world where the listener is the Delusional is neither helped nor hurt by a
## reading nothing weighs in its healthy worlds (shared Delusion doubt, Nov 22).
static func own_chance_content(view: Dictionary, card: Dictionary) -> float:
	var ref: Array = [Solver._universe_key(view), view.people, view.get("timeline", {}), card.kind, card.get("source", ""), card.get("role", ""), card.get("observed_at", {}), card.get("data", {}), card.get("duty_only", false), card.get("testimony_only", false)]
	var key: int = hash(ref)
	if not (cache_enabled and _own_checked_cache.has(key) and _own_checked_cache[key].ref == ref):
		if _own_checked_cache.size() > 1024:
			_own_checked_cache.clear()
		var t: PackedByteArray = Solver.report_table(view, card)
		var v: PackedByteArray = _valid_table(view, card)
		var checked: bool = false
		for i in range(mini(t.size(), v.size())):
			if v[i] == 1 and t[i] == 0:
				checked = true
				break
		_own_checked_cache[key] = {"ref": ref, "checked": checked}
	return chance_content(view, card) if _own_checked_cache[key].checked else 1.0

static var _own_checked_cache: Dictionary = {}

static var _team_prior_cache: Dictionary = {}

## Per team: the listener's odds that exactly this team is evil (known-good people zero).
static func _team_prior(view: Dictionary, listener: Dictionary) -> PackedFloat64Array:
	return _team_prior_cs(view, listener)

static func _team_prior_cs(view: Dictionary, listener: Dictionary) -> PackedFloat64Array:
	var u_key: String = Solver._universe_key(view)
	var ids: Array = Solver.person_ids(view)
	var n_people: int = ids.size()
	var raw_susp := PackedFloat64Array()
	var npc_trust := PackedFloat64Array()
	raw_susp.resize(n_people)
	npc_trust.resize(n_people)
	var susp_map: Dictionary = listener.get("suspicion", {})
	var trust_map: Dictionary = listener.get("npc_trust", {})
	for j in range(n_people):
		var pid: String = ids[j]
		raw_susp[j] = float(susp_map.get(pid, 0.3))
		npc_trust[j] = float(trust_map.get(pid, 0.5))
	var good_mask: int = 0
	for gid in listener.get("knowledge", {}).get("good", []):
		var idx: int = Solver.person_index(view, str(gid))
		if idx >= 0:
			good_mask |= (1 << idx)
	var curr_conv: bool = Solver._curse_active_at(view, "Current alignment")
	var ref: Array = [u_key, curr_conv, raw_susp, npc_trust, good_mask, prior_k]
	var key: int = hash(ref)
	if cache_enabled and _team_prior_cache.has(key) and _team_prior_cache[key].ref == ref:
		return _team_prior_cache[key].out
	var universe: Array = Solver.universe(view)
	var u_handle: int = SolverBackend.get_universe_handle(u_key, universe)
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(universe) if u_handle < 0 else PackedInt64Array()
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("CaseEval._team_prior", pack_u)
	var out: PackedFloat64Array = SolverBackend._bridge().CaseEvalTeamPrior(u_handle, fallback, curr_conv, raw_susp, npc_trust, good_mask, prior_k)
	if cache_enabled:
		if _team_prior_cache.size() >= 256:
			_team_prior_cache.clear()
		_team_prior_cache[key] = {"ref": ref, "out": out}
	return out

static var _fits_cache: Dictionary = {}
static var _bare_fits_cache: Dictionary = {}
## Prior odds = exp(prior_k * suspicion) (Tuning.Workshop.PRIOR_K). Probes may override it;
## a negative value restores the old mapping (suspicion read as a probability) for comparison.
static var prior_k: float = Tuning.Workshop.PRIOR_K

const _MOVEMENT_ROLE_KINDS: Array = ["sighting", "evening", "trace", "coverage", "alibi", "own_face"]

static func _is_role_card(card: Dictionary) -> bool:
	var k: String = str(card.get("kind", ""))
	return k in ["report", "claim", "secret_claim", "totem", "town_hall", "sighting", "evening", "trace", "coverage", "alibi", "own_face"] or Movement.Live.is_night_refusal(card) or (k == "event" and card.get("event") == "martyr") or card.has("relay_source") or str(card.get("role", "")) != ""

static func _is_movement_role_card(card: Dictionary) -> bool:
	var k: String = str(card.get("kind", ""))
	return k in _MOVEMENT_ROLE_KINDS or Movement.Live.is_night_refusal(card) or card.has("relay_source") or (k in ["report", "claim"] and str(card.get("role", "")) in ["nightwatch", "warden", "lamplighter", "veteran", "medium", "monitor", "confessor"])

## Doubted readings in the role check: the one place that handles a reading the listener
## doubts honestly (a poisoned or misled night: listener.reading_doubt, from source doubt).
## Role-checked readings (a Seer's Red Herring, an Archivist's or Clerk's role, a
## Gravedigger's verdict...) act through the role check, which never saw the doubt, so a
## reading the listener thought was misled still moved its pair (playtest fixture 5110,
## Nov 17). Each doubted reading is read as genuine with the listener's trust and as a bare
## claim of the gift otherwise: fits = trust x (fits with it) + doubt x (the chance a
## broken reading says this) x (fits with only its claim). Without that chance a broken
## reading counted as certain to say what it said, and doubt weighed double (Nov 17).
## Several doubted readings are weighed symmetrically (Michael, Nov 19, Steward A3): all
## genuine with chance prod(1 - d), or exactly one broken (each against the others read in
## full) with chance d_i x prod_{j != i}(1 - d_j), renormalised over those cases, so the
## order of the cards doesn't matter. Exact for one doubted reading; with several, the worlds
## where two or more broke at once are left out and the rest share their weight. (Before,
## each reading mixed in turn against the others in full, which depended on card order and
## under-doubted the earlier ones.) Trust in the teller is not here: the role check already
## lets an evil teller lie in the worlds where they are evil.
## Measuring switch (tools and tests): off, doubt doesn't reach the role check (before Nov 17).
static var doubted_role_check: bool = true
static var _doubted_fits_cache: Dictionary = {}

## parts, when given, is filled with each doubted reading's own "alone broken" share of the
## result ([card id, PackedFloat64Array], after normalising): what CaseEval rescores as saying
## nothing (_said_nothing_at_chance).
## When true (or under Connections.cache_verify), _doubted_role_fits still computes the swapped
## _class_fits on skipped cards and logs an error if it differs from fits (Lantern on #1174).
static var verify_shortcuts: bool = false
static var shortcut_mismatches: int = 0
## Doubted-reading swaps taken by the batch, and those the exact route guard sent down the old
## path (RoleConstraints.batch_routes_match), since the caches were last cleared;
## with_route_reports counts the batched swaps whose cards hold a route report (the blanket bar
## before Dec 20 kept those out).
static var batch_swaps: Dictionary = {"batched": 0, "routed_out": 0, "with_route_reports": 0}

static func _report_content_affects_fits(card: Dictionary, cards: Array) -> bool:
	var r: String = str(card.get("role", ""))
	if r in ["gainsayer", "seer", "gravedigger", "coroner", "registrar", "martyr", "sexton", "veteran", "lamplighter", "magistrate"] or MediumTold.gift(card) != "":
		return true
	if r in CoronerList.NAMES and cards.any(func(c): return not c.get("quoted", false) and CoronerList.told(c) and CoronerList.whole(c.data)):
		return true   # it may be missing from the list
	if r == "nightwatch":
		var nw_seen = card.get("data", {}).get("seen", []) if card.get("data") is Dictionary else []
		if nw_seen is Array:
			var nw_u: Dictionary = {}
			for nw_p in nw_seen:
				nw_u[str(nw_p)] = true
			if nw_u.size() < nw_seen.size():
				return true
	var rdef = Solver.C.role_def(r)
	if rdef != null and rdef.shape == "ROLE_IN_GROUP":
		return true
	if Solver.marked_counts(card) or _is_forgot_place(card):
		return true
	var claimed: Dictionary = card.duplicate()
	claimed.kind = "claim"
	if Solver.Roles.forbidden_burdens(claimed) != 0:
		return true
	var cid: String = str(card.get("id", ""))
	if not cards.any(func(c): return str(c.get("id", "")) != cid and c.get("kind", "") == "report"):
		return true
	if r in ["nightwatch", "warden", "medium", "monitor", "confessor"]:
		var ng: int = int(card.get("night", -1))
		if ng >= 0:
			var covered: bool = false
			for oc in cards:
				if str(oc.get("id", "")) == cid or bool(oc.get("quoted", false)):
					continue
				if int(oc.get("night", -1)) != ng:
					continue
				var ok: String = str(oc.get("kind", ""))
				if ok in ["sighting", "coverage", "alibi"] or Movement.Live.is_night_refusal(oc) or (ok == "report" and str(oc.get("role", "")) in ["nightwatch", "warden", "lamplighter", "veteran", "medium", "monitor", "confessor"]):
					covered = true
					break
			if not covered:
				return true
	return false

static func _doubted_role_fits(view: Dictionary, cc: Dictionary, cards: Array, knowledge: Dictionary, fits: PackedFloat64Array, listener: Dictionary, parts: Array = []) -> PackedFloat64Array:
	var doubts: Dictionary = listener.get("reading_doubt", {})
	if not doubted_role_check or doubts.is_empty() or not view.get("world_options", {}).get("roles", false):
		return fits
	var doubted: Array = []
	for card in cards:
		if card.get("kind", "") != "report" or card.get("quoted", false) or card.get("testimony_only", false):
			continue
		var doubt: float = clampf(float(doubts.get(card.id, 0.0)), 0.0, 1.0)
		if doubt > 0.000001:
			doubted.append([card, doubt])
	if doubted.is_empty():
		return fits
	if doubted.size() > 1:
		# Kept short of certain, so "every one broke" never leaves nothing to weigh: with one
		# reading the weights are exact whatever its doubt.
		for e in doubted:
			e[1] = minf(float(e[1]), 1.0 - 1e-6)
	var drf_key: String = ""
	if cache_enabled:
		var live: bool = Domain.live(view)
		var own_forgot_sig: Array = []
		for oid in knowledge.get("own_reports", []):
			var oc: Dictionary = Solver.card_by_id(view, str(oid))
			if not oc.is_empty() and _is_forgot_place(oc):
				own_forgot_sig.append(oc)
		var personal_sig: Array = [
			knowledge.get("self", ""),
			knowledge.get("own_role", ""),
			knowledge.get("own_outings", {}),
			knowledge.get("public_roles", {}),
			own_forgot_sig,
		]
		var drf_tl: Dictionary = view.get("timeline", {})
		if drf_tl.has("events") and not cards.any(func(c): return str(c.get("role", "")) == "magistrate"):
			drf_tl = drf_tl.duplicate(false)
			drf_tl["events"] = drf_tl.events.filter(func(e): return str(e.get("kind", "")) not in SOFT_EVENTS)
		var needs_haunts: bool = not own_forgot_sig.is_empty() or cards.any(func(c): return _is_forgot_place(c))
		var doubted_sig: Array = doubted.map(func(e): return [e[0].id, e[1]])
		var drf_ref: Array = [
			cc.key, cc.get("_rep_key", cc.rep),
			Solver._universe_key(view), view.people, drf_tl,
			view.get("live_activity", false), live, view.get("world_options", {}),
			view.get("regular_haunts", {}) if needs_haunts else {}, view.get("chronology", {}),
			Solver.Roles.burden_claim_factors(view, cards) if live else [],
			Solver.Roles.missed_triggers(view, cards) if live else [],
			cards, personal_sig, doubted_sig, fits,
			Movement.Live.summon_reach(view),
		]
		drf_key = SolverBackend.cache_key(drf_ref)
		if _doubted_fits_cache.has(drf_key):
			var drf_hit: Dictionary = _doubted_fits_cache[drf_key]
			SolverBackend.lru_touch(_doubted_fits_cache, drf_key, drf_hit)
			parts.append_array(drf_hit.parts)
			return drf_hit.out
	# The chance that every doubted reading is genuine, and each one's chance of being the
	# only broken one.
	var all_sound: float = 1.0
	for e in doubted:
		all_sound *= 1.0 - float(e[1])
	var total: float = all_sound
	var own_parts: Array = []
	_ensure_cc_epoch()
	var cc_h: int = _handle_for(cc)
	var nc: int = fits.size()
	if cc_h >= 0:
		var live_r: bool = Domain.live(view)
		var role_cards_b: Array = cards.filter(_is_role_card) if (cache_enabled and live_r and not cards.is_empty()) else cards
		var self_id_b: String = str(knowledge.get("self", ""))
		var counting_b: Array = role_cards_b.filter(func(card): return Solver.marked_counts(card)) if (live_r and Solver.marked_count_weighting) else []
		var forgot_b: Array = role_cards_b.filter(func(card): return _is_forgot_place(card)) if live_r else []
		# Route reports no longer bar the batch outright (Lantern, Dec 20, on #1175): each swap's
		# routes are checked exactly below (RoleConstraints.batch_routes_match).
		# Counting cards (Dowser/Surveyor, own counting cards) and Lamplighter are batched too
		# (per-card mc_pack/self handling inside FitsWeightsBatch).
		var batch_view_ok: bool = live_r and not role_cards_b.is_empty() \
			and not (counting_b + forgot_b).any(func(c): return c.has("passed_by") or c.has("relay_source")) \
			and not forgot_b.any(func(c): return str(c.get("source", "")) == self_id_b)
		var role_card_ids: Dictionary = {}
		if batch_view_ok:
			for rc in role_cards_b:
				role_card_ids[str(rc.get("id", ""))] = true
		var alts_by_d: Array = []
		alts_by_d.resize(doubted.size())
		var batch_swap_ids: Array = []
		var batch_swap_d: Array = []
		var alone_list: Array = []
		for d_i in range(doubted.size()):
			var e = doubted[d_i]
			var card: Dictionary = e[0]
			var doubt: float = e[1]
			var alone_broken: float = doubt
			for o in doubted:
				if o[0].id != card.id:
					alone_broken *= 1.0 - float(o[1])
			total += alone_broken
			alone_list.append(alone_broken)
			var c_role: String = str(card.get("role", ""))
			var indiv_excl: bool = _is_forgot_place(card) \
				or (card.get("kind", "") == "report" and c_role == "seer" and bool(card.get("testimony_only", false)) and not bool(card.get("quoted", false)))
			if live_r and not _report_content_affects_fits(card, cards):
				alts_by_d[d_i] = fits
				if verify_shortcuts:
					var v_claimed: Dictionary = card.duplicate()
					v_claimed.kind = "claim"
					v_claimed.data = {}
					var v_swapped: Array = cards.map(func(c): return v_claimed if c.id == card.id else c)
					var check_alt: PackedFloat64Array = _class_fits(view, cc, v_swapped, knowledge)
					var diff: bool = check_alt.size() != fits.size()
					if not diff:
						for vi in range(fits.size()):
							if absf(fits[vi] - check_alt[vi]) > 1e-12:
								diff = true
								break
					if diff:
						shortcut_mismatches += 1
						push_error("FAIL CaseEval: _report_content_affects_fits skipped card %s (role=%s) whose swapped fits differ" % [str(card.get("id", "")), str(card.get("role", ""))])
			elif batch_view_ok and not indiv_excl and role_card_ids.has(str(card.get("id", ""))) and not bool(card.get("testimony_only", false)):
				batch_swap_ids.append(str(card.get("id", "")))
				batch_swap_d.append(d_i)
		var personal_b: Dictionary = {}
		if batch_swap_ids.size() >= 2:
			personal_b = {"self": knowledge.get("self", ""), "own_role": knowledge.get("own_role", ""), "own_outings": knowledge.get("own_outings", {})}
			if not knowledge.get("public_roles", {}).is_empty():
				personal_b["public_roles"] = knowledge.public_roles
			if personal_b.own_role == "" and personal_b.own_outings.is_empty() and personal_b.get("public_roles", {}).is_empty():
				personal_b = {}
			# The exact route guard (Lantern, Dec 20, on #1175): a swap whose own routes, neutral or
			# personal, or whose declaration routes differ from the ones the batch reads takes the
			# old path instead. This replaces the blanket bar on route reports and the sole-route
			# heuristic.
			var route_ok: PackedByteArray = Solver.Roles.batch_routes_match(view, role_cards_b, personal_b, batch_swap_ids)
			var kept_ids: Array = []
			var kept_d: Array = []
			for bi in range(batch_swap_ids.size()):
				if route_ok[bi] != 0:
					kept_ids.append(batch_swap_ids[bi])
					kept_d.append(batch_swap_d[bi])
			batch_swaps.routed_out += batch_swap_ids.size() - kept_ids.size()
			batch_swap_ids = kept_ids
			batch_swap_d = kept_d
		if batch_swap_ids.size() >= 2:
			var u_key_b: String = Solver._universe_key(view)
			var universe_b: Array = Solver.universe(view)
			var cc_reps_h: int = _cc_reps_handle(u_key_b, universe_b, cc.rep)
			if cc_reps_h >= 0:
				var w_all_b := PackedFloat64Array()
				if _has_bluff_card(role_cards_b):
					w_all_b = Solver.Roles.bluff_weights(view, [], role_cards_b, cc_reps_h, PackedInt32Array())
				var relayed_seers_b: Array = role_cards_b.filter(func(card): return card.kind == "report" and card.get("role", "") == "seer" and card.get("testimony_only", false) and not card.get("quoted", false))
				var rs_w_b: PackedFloat64Array = _relayed_seer_weights_cs(view, [], relayed_seers_b, cc_reps_h, PackedInt32Array()) if not relayed_seers_b.is_empty() else PackedFloat64Array()
				var mc_pack_b: Dictionary = _pack_marked_count_specs(view, counting_b, "", live_r) if not counting_b.is_empty() else {}
				var cf_w_b: PackedFloat64Array = _confessor_forgot_weights_cs(view, [], forgot_b, self_id_b, live_r, cc_reps_h, PackedInt32Array()) if not forgot_b.is_empty() else PackedFloat64Array()
				var batch_flat: PackedFloat64Array = Solver.Roles.fits_weights_batch(view, cc_reps_h, role_cards_b, personal_b, batch_swap_ids, DEFAULT_ERR, w_all_b, rs_w_b, mc_pack_b, cf_w_b)
				if batch_flat.size() == batch_swap_ids.size() * nc:
					batch_swaps.batched += batch_swap_ids.size()
					if role_cards_b.any(func(rc): return rc.get("kind", "") == "report" and not bool(rc.get("quoted", false)) and str(rc.get("role", "")) in ["sexton", "lamplighter", "nightwatch", "warden", "medium", "monitor", "veteran", "confessor"]):
						batch_swaps.with_route_reports += batch_swap_ids.size()
					var in_case_ids: Dictionary = {}
					for c in cards:
						in_case_ids[str(c.get("id", ""))] = true
					var own_forgot_b: Array = []
					for oid in knowledge.get("own_reports", []):
						var os: String = str(oid)
						if in_case_ids.has(os):
							continue
						var oc: Dictionary = Solver.card_by_id(view, os)
						if not oc.is_empty() and _is_forgot_place(oc):
							own_forgot_b.append(oc)
					var own_cf_b: PackedFloat64Array = _confessor_forgot_weights_cs(view, [], own_forgot_b, self_id_b, live_r, cc_reps_h, PackedInt32Array()) if not own_forgot_b.is_empty() else PackedFloat64Array()
					for bi in range(batch_swap_ids.size()):
						var alt_slice: PackedFloat64Array = batch_flat.slice(bi * nc, (bi + 1) * nc)
						if not own_cf_b.is_empty():
							for x in range(alt_slice.size()):
								if alt_slice[x] > 0.0:
									alt_slice[x] *= own_cf_b[x]
						alts_by_d[batch_swap_d[bi]] = alt_slice
						# cache_verify checks each batched swap against the old path (Lantern, Dec 20).
						if verify_shortcuts:
							var b_card: Dictionary = doubted[batch_swap_d[bi]][0]
							var b_claimed: Dictionary = b_card.duplicate()
							b_claimed.kind = "claim"
							b_claimed.data = {}
							var b_swapped: Array = cards.map(func(c): return b_claimed if c.id == b_card.id else c)
							var b_check: PackedFloat64Array = _class_fits(view, cc, b_swapped, knowledge)
							var b_diff: bool = b_check.size() != alt_slice.size()
							if not b_diff:
								for vi in range(alt_slice.size()):
									if alt_slice[vi] != b_check[vi]:
										b_diff = true
										break
							if b_diff:
								shortcut_mismatches += 1
								push_error("FAIL CaseEval: the batched doubted fit for card %s (role=%s) differs from the old path" % [str(b_card.get("id", "")), str(b_card.get("role", ""))])
		var alone_brokens := PackedFloat64Array()
		var content_ps := PackedFloat64Array()
		var r_indices := PackedInt32Array()
		var flat_alts := PackedFloat64Array()
		var card_ids: Array = []
		for d_i in range(doubted.size()):
			var card: Dictionary = doubted[d_i][0]
			var alt: PackedFloat64Array
			if alts_by_d[d_i] is PackedFloat64Array:
				alt = alts_by_d[d_i]
			else:
				var claimed: Dictionary = card.duplicate()
				claimed.kind = "claim"
				claimed.data = {}
				var swapped: Array = cards.map(func(c): return claimed if c.id == card.id else c)
				alt = _class_fits(view, cc, swapped, knowledge)
			# A broken reading says these words only by chance (CaseEval.chance_content).
			var content_p: float = chance_content(view, card)
			# If this reading's content is also checked by the report table (st == 1), case_like
			# already applies err * q on failing classes; avoid double-counting err * q here.
			var r_idx: int = -1
			if uses_table_chance_content(card):
				var cid: String = str(card.get("id", ""))
				for ri in range(cc.reports.size()):
					if str(cc.reports[ri].get("id", "")) == cid:
						r_idx = ri
						break
			card_ids.append(card.id)
			alone_brokens.append(alone_list[d_i])
			content_ps.append(content_p)
			r_indices.append(r_idx)
			flat_alts.append_array(alt)
		var blended: PackedFloat64Array = SolverBackend._bridge().CaseEvalBlendDoubtedFits(
			cc_h, fits, all_sound, alone_brokens, content_ps, r_indices, flat_alts, total
		)
		var out: PackedFloat64Array = blended.slice(0, nc)
		for d in range(card_ids.size()):
			own_parts.append([card_ids[d], blended.slice((1 + d) * nc, (2 + d) * nc)])
		parts.append_array(own_parts)
		if cache_enabled:
			if _doubted_fits_cache.size() >= 1024:
				SolverBackend.evict_half(_doubted_fits_cache)
			_doubted_fits_cache[drf_key] = {"out": out, "parts": own_parts}
		return out

	var out := PackedFloat64Array()
	out.resize(nc)
	for c in range(nc):
		out[c] = all_sound * fits[c]
	for e in doubted:
		var card: Dictionary = e[0]
		var doubt: float = e[1]
		var alone_broken: float = doubt
		for o in doubted:
			if o[0].id != card.id:
				alone_broken *= 1.0 - float(o[1])
		total += alone_broken
		var claimed: Dictionary = card.duplicate()
		claimed.kind = "claim"
		claimed.data = {}
		var swapped: Array = cards.map(func(c): return claimed if c.id == card.id else c)
		var alt: PackedFloat64Array = _class_fits(view, cc, swapped, knowledge)
		# A broken reading says these words only by chance (CaseEval.chance_content).
		var content_p: float = chance_content(view, card)
		# If this reading's content is also checked by the report table (st == 1), case_like
		# already applies err * q on failing classes; avoid double-counting err * q here.
		var r_idx: int = -1
		if uses_table_chance_content(card):
			var cid: String = str(card.get("id", ""))
			for ri in range(cc.reports.size()):
				if str(cc.reports[ri].get("id", "")) == cid:
					r_idx = ri
					break
		var cc_states: PackedByteArray = cc.states
		var cc_k: int = cc.k
		var share := PackedFloat64Array()
		share.resize(out.size())
		for c in range(out.size()):
			share[c] = alone_broken * content_p * alt[c]
			if r_idx >= 0 and fits[c] == 0.0 and cc_states[c * cc_k + r_idx] == 1:
				out[c] += all_sound * alt[c] + share[c]
			else:
				out[c] += share[c]
		own_parts.append([card.id, share])
	if total < 1.0 - 1e-12 and total > 0.0:
		for c in range(out.size()):
			out[c] /= total
		for pt in own_parts:
			var sh: PackedFloat64Array = pt[1]
			for c in range(sh.size()):
				sh[c] /= total
			pt[1] = sh
	parts.append_array(own_parts)
	if cache_enabled:
		if _doubted_fits_cache.size() >= 1024:
			SolverBackend.evict_half(_doubted_fits_cache)
		_doubted_fits_cache[drf_key] = {"out": out, "parts": own_parts}
	return out

## A Warden's guard on a quiet night sets the Demon's route only as far as the listener
## trusts the reading (Michael, Nov 18): copies of the Warden reports carry "route_trust",
## 1 less the listener's honest doubt of it (reading_doubt: a poisoned or misled night),
## times any challenge that holds against the report or its teller. The route reads it
## (LiveActivity.quiet_guard_cards); the role check has its own doubt (_doubted_role_fits). A
## claimed save carries "save_credit" too, what it's worth to its teller (_save_factors).
static func _route_trusted(cards: Array, listener: Dictionary) -> Array:
	var doubts: Dictionary = listener.get("reading_doubt", {})
	var by_card: Dictionary = listener.get("challenge_reports", {})
	var by_source: Dictionary = listener.get("challenge_sources", {})
	var tellers: Dictionary = listener.get("reading_teller_rel", {})
	var out: Array = []
	var changed: bool = false
	for card in cards:
		if card.get("kind", "") == "report" and str(card.get("role", "")) == "warden":
			var routed: bool = tellers.has(card.id)
			# Once CaseEval._with_reading_doubt has routed a save's doubt, what else could explain the
			# quiet is in it; the route has its own share of that ("guard_share").
			var heard: float = 1.0 - clampf(float(doubts.get(card.id, 0.0)), 0.0, 1.0)
			var share: float = save_share(card)
			var trust: float = (heard / share if routed and share > 0.0 else heard) * float(by_card.get(card.id, 1.0)) * float(by_source.get(str(card.get("source", "")), 1.0))
			var copy: Dictionary = card
			if trust < 1.0 - 1e-12:
				copy = card.duplicate()
				copy["route_trust"] = clampf(trust, 0.0, 1.0)
			if is_save(card) and not card.get("quoted", false) and not card.get("testimony_only", false) and card.get("save_best", true):
				var told: float = float(tellers[card.id]) if routed else reading_hearing(card, listener)
				if is_same(copy, card):
					copy = card.duplicate()
				copy["save_credit"] = 1.0 + (Tuning.Roles.WARDEN_SAVE_CREDIT - 1.0) * clampf(trust * share * told, 0.0, 1.0)
			if not is_same(copy, card):
				changed = true
				out.append(copy)
				continue
		out.append(card)
	return out if changed else cards

## What a claimed save says for its teller (Michael, Dec 22): at most Tuning.Roles.WARDEN_SAVE_CREDIT
## times as likely to be real, scaled by how much the save counts for (_route_trusted). Evil seldom
## fakes a quiet night. Once per Warden, from their best save, so telling of more doesn't pile up:
## the listener's view names that save ("save_best"), and `best` covers a view built by hand.
static func _save_factors(view: Dictionary, cards: Array, live: bool) -> Array:
	var best: Dictionary = {}
	for card in cards:
		var credit: float = float(card.get("save_credit", 1.0))
		var src: String = str(card.get("source", ""))
		if credit <= 1.0 or card.has("relay_source") or card.has("passed_by") or Solver.person_index(view, src) < 0:
			continue
		if live and (not Domain._gift_time_gd(card) or not Solver.History.observer_alive(view, src, card.get("observed_at", {}))):
			continue
		if not best.has(src) or credit > float(best[src].save_credit):
			best[src] = card
	var result: Array = []
	for src in best:
		result.append({"target": src, "log2_ratio": -log(float(best[src].save_credit)) / log(2.0),
			"epoch": best[src].get("observed_at", view.get("alignment_epoch", "")), "origin": "warden_save",
			"label": "A quiet night at the door %s guarded" % Solver.person_name(view, src), "cards": [best[src].id]})
	return result

## A Night Watch report the listener has been argued out of is sound or broken as a whole: copies carry
## "broken_chance", how far the argument went. Any other carries its watcher's poison and Delusional
## chance as an error (SourceDoubt.unmixed_error), as it names one person (#1642). The movement model mixes the two (LiveActivity._list_mix).
static func _list_broken(view: Dictionary, cards: Array, listener: Dictionary) -> Array:
	var SourceDoubt = preload("res://workshop/source_doubt.gd")
	var by_card: Dictionary = listener.get("challenge_reports", {})
	var nw_argued := func(c: Dictionary) -> float:
		return 1.0 - clampf(float(by_card.get(c.id, 1.0)), 0.0, 1.0)
	var nw_doubted: Array = cards.filter(func(c): return c.get("kind", "") == "report" and str(c.get("role", "")) == "nightwatch" and not c.get("quoted", false) and not c.get("duty_only", false) and nw_argued.call(c) > 0.0)
	var by_latest_night := func(a, b2): return int(a.get("night", -1)) > int(b2.get("night", -1)) or (int(a.get("night", -1)) == int(b2.get("night", -1)) and str(a.get("id", "")) < str(b2.get("id", "")))
	nw_doubted.sort_custom(by_latest_night)
	var nw_ids: Array = nw_doubted.slice(0, SourceDoubt.LIST_MIX_MAX).map(func(c): return str(c.get("id", "")))
	var out: Array = []
	# Counts take the mix slots the lists leave (SourceDoubt.LIST_MIX_MAX, shared), the latest
	# nights first, chosen among these judged cards only.
	var lists_mixed: int = nw_ids.size()
	var counts: Array = cards.filter(func(c): return c.get("kind", "") == "report" and str(c.get("role", "")) == "lamplighter" and SourceDoubt.count_mixable(view, listener, c))
	counts.sort_custom(by_latest_night)
	var count_ids: Array = counts.slice(0, maxi(0, SourceDoubt.LIST_MIX_MAX - lists_mixed)).map(func(c): return str(c.get("id", "")))
	for card in cards:
		if str(card.get("id", "")) in count_ids:
			var mixed: Dictionary = card.duplicate()
			mixed["broken_chance"] = SourceDoubt.count_broken_chance(view, listener, card)
			mixed["count_mix"] = true
			out.append(mixed)
			continue
		if counts.any(func(c): return str(c.get("id", "")) == str(card.get("id", ""))):
			var spare: Dictionary = card.duplicate()
			spare["count_rest"] = true   # past the cap: only its evil teller is allowed for (_spare_counts)
			out.append(spare)
			continue
		if str(card.get("id", "")) in nw_ids:
			var copy: Dictionary = card.duplicate()
			copy["broken_chance"] = nw_argued.call(card)
			out.append(copy)
			continue
		var err: float = SourceDoubt.unmixed_error(view, listener, card)
		if err > 0.0:
			var told: Dictionary = card.duplicate()
			told["report_error"] = err
			out.append(told)
			continue
		out.append(card)
	return out

static func _has_role_card(cards: Array) -> bool:
	for card in cards:
		if _is_role_card(card):
			return true
	return false

static func _has_bluff_card(cards: Array) -> bool:
	for card in cards:
		if card.get("kind", "") in ["report", "claim"] and not card.get("quoted", false) and not card.get("inferred", false) and not card.get("testimony_only", false):
			return true
		if Solver.Roles.burden_code(card) > 0:
			return true
	return false

static func _bare_world_fits(view: Dictionary, personal: Dictionary, u_neutral: PackedFloat64Array = PackedFloat64Array()) -> PackedFloat64Array:
	var u_key: String = Solver._universe_key(view)
	var live: bool = Domain.live(view)
	var route_tl: Dictionary = view.get("timeline", {}) if not live else {}
	var ref: Array = [u_key, view.people, route_tl, view.get("live_activity", false), live, personal]
	var key: String = SolverBackend.cache_key(ref)
	if cache_enabled and _bare_fits_cache.has(key):
		var bare_hit: PackedFloat64Array = _bare_fits_cache[key]
		SolverBackend.lru_touch(_bare_fits_cache, key, bare_hit)
		return bare_hit
	var universe: Array = Solver.universe(view)
	var base_u_handle: int = SolverBackend.get_universe_handle(u_key, universe)
	var out: PackedFloat64Array
	if personal.is_empty():
		out = Solver.Roles.fits_weights(view, universe, [], {}, {}, live, base_u_handle)
	else:
		var n_u: int = universe.size()
		out = PackedFloat64Array()
		out.resize(n_u)
		out.fill(0.0)
		var open_worlds: Array = []
		var open_u := PackedInt32Array()
		for i in range(n_u):
			if u_neutral[i] > 0.0:
				open_worlds.append(universe[i])
				open_u.append(i)
		if not open_worlds.is_empty():
			var sub_t: PackedFloat64Array = Solver.Roles.fits_weights(view, open_worlds, [], personal, {}, live, base_u_handle, open_u)
			for x in range(open_u.size()):
				out[open_u[x]] = sub_t[x]
	if cache_enabled:
		if _bare_fits_cache.size() >= 512:
			SolverBackend.evict_half(_bare_fits_cache)
		_bare_fits_cache[key] = out
	return out

static func _slice_by_rep(u_arr: PackedFloat64Array, rep: PackedInt32Array) -> PackedFloat64Array:
	var nc: int = rep.size()
	var out := PackedFloat64Array()
	out.resize(nc)
	for c in range(nc):
		out[c] = u_arr[rep[c]]
	return out

## `fits`, and each doubted reading's share of them, where a friend backs up a Coroner's list (CoronerList.vouched): the Coroner is less likely
## evil in a town where any such friend is good. An evil friend's word is worth nothing.
static func _vouched_fits(view: Dictionary, cc: Dictionary, cards: Array, knowledge: Dictionary, fits: PackedFloat64Array, parts: Array) -> PackedFloat64Array:
	if not view.get("world_options", {}).get("roles", false):
		return fits
	for v in CoronerList.vouched(cards, str(knowledge.get("self", ""))):
		var ids: Array = Solver.person_ids(view)
		var teller: int = ids.find(v[0])
		var friends: int = 0
		for f in v[1]:
			if ids.find(f) >= 0:
				friends |= 1 << ids.find(f)
		if teller < 0 or friends == 0:
			continue
		var worlds: Array = Solver.universe(view)
		fits = fits.duplicate()  # never modify a cached table
		for p in range(parts.size()):
			parts[p] = [parts[p][0], parts[p][1].duplicate()]
		for c in range(fits.size()):
			var evil: int = int(worlds[cc.rep[c]].evil)
			if evil & (1 << teller) != 0 and friends & ~evil != 0:
				fits[c] *= vouched_odds
				for pt in parts:
					pt[1][c] *= vouched_odds
	return fits

## Tests and tools only: another value to try.
static var vouched_odds: float = Tuning.Workshop.VOUCHED_LIST_ODDS

## Speed-only toggle for exact _good_liar_fits optimizations (items 3, 4, (a)); tests/tools only.
static var good_liar_opt_enabled: bool = true

## `fits`, allowing in each town for one good person having told a safety lie (workshop/good_liars.gd).
static func _good_liar_fits(view: Dictionary, cc: Dictionary, cards: Array, knowledge: Dictionary, fits: PackedFloat64Array) -> PackedFloat64Array:
	if not GoodLiars.on(view) or not view.get("world_options", {}).get("roles", false):
		return fits
	var susp: Array = GoodLiars.suspects(view, cards, str(knowledge.get("self", "")))
	if susp.is_empty():
		return fits
	if not good_liar_opt_enabled:
		var out_slow: PackedFloat64Array = fits
		for pair in susp:
			var bit_s: int = 1 << Solver.person_ids(view).find(pair[0])
			var lied_s: PackedFloat64Array = _class_fits(view, cc, GoodLiars.without(cards, pair), knowledge)
			var worlds: Array = Solver.universe(view)
			if out_slow == fits:
				out_slow = fits.duplicate()  # never modify a cached table
			for c in range(out_slow.size()):
				if int(worlds[cc.rep[c]].evil) & bit_s == 0:
					out_slow[c] = maxf(out_slow[c], lied_s[c] * Tuning.Workshop.BLUFF_WEIGHT / GoodLiars.odds_of(pair[1]))
		return out_slow
	var out: PackedFloat64Array = fits
	var ids: Array = Solver.person_ids(view)
	var u_key: String = Solver._universe_key(view)
	var universe: Array = Solver.universe(view)
	var cc_reps_handle: int = _cc_reps_handle(u_key, universe, cc.rep)
	var fallback_worlds := PackedInt64Array()
	if cc_reps_handle < 0:
		var reps_all: Array = []
		reps_all.resize(cc.rep.size())
		for c in range(cc.rep.size()):
			reps_all[c] = universe[cc.rep[c]]
		fallback_worlds = SolverBackend.pack_worlds(reps_all)
	var bridge = SolverBackend._bridge()
	for pair in susp:
		var p_idx: int = ids.find(pair[0])
		if p_idx < 0:
			continue
		var bit: int = 1 << p_idx
		var lied: PackedFloat64Array = _class_fits(view, cc, GoodLiars.without(cards, pair), knowledge, bit)
		out = bridge.CaseEvalMergeGoodLiarFits(cc_reps_handle, fallback_worlds, out, lied, bit, Tuning.Workshop.BLUFF_WEIGHT, GoodLiars.odds_of(pair[1]))
	return out

## Role assignment per class (live views): one check per class representative, since
## a class shares everything the role check reads. A listener's own role and outings only
## add constraints, so only the classes the knowledge-free check allows are re-checked.
## When `only_good_bit` != 0, only classes where `(evil & only_good_bit) == 0` are guaranteed exact
## (used by _good_liar_fits item (a); Lantern on #1800 speed follow-up).
static func _class_fits(view: Dictionary, cc: Dictionary, cards: Array, knowledge: Dictionary, only_good_bit: int = 0) -> PackedFloat64Array:
	var fits: PackedFloat64Array = _class_fits_base(view, cc, cards, knowledge, only_good_bit)
	# The listener's own forgotten Confessor readings weigh their place on both sides of a
	# case (before and after), as own evidence does; one also cited in the case weighs once,
	# through the case's cards (Codex on #659).
	var in_case: Array = cards.map(func(c): return c.get("id", ""))
	var own_forgot: Array = []
	for oid in knowledge.get("own_reports", []):
		if oid in in_case:
			continue
		var oc: Dictionary = Solver.card_by_id(view, str(oid))
		if not oc.is_empty() and _is_forgot_place(oc):
			own_forgot.append(oc)
	if own_forgot.is_empty():
		return fits
	fits = fits.duplicate() # never modify a cached table
	var u_key: String = Solver._universe_key(view)
	var universe: Array = Solver.universe(view)
	var cc_reps_handle: int = _cc_reps_handle(u_key, universe, cc.rep)
	var reps: Array = []
	if cc_reps_handle < 0:
		for c in range(cc.rep.size()):
			reps.append(universe[cc.rep[c]])
	var self_id: String = str(knowledge.get("self", ""))
	var cf_weights: PackedFloat64Array = _confessor_forgot_weights_cs(view, reps, own_forgot, self_id, Domain.live(view), cc_reps_handle, PackedInt32Array())
	if not cf_weights.is_empty():
		for x in range(fits.size()):
			if fits[x] > 0.0:
				fits[x] *= cf_weights[x]
	return fits

static func _good_classes_for_bit(view: Dictionary, cc: Dictionary, only_good_bit: int) -> PackedInt32Array:
	var u_key: String = Solver._universe_key(view)
	var universe: Array = Solver.universe(view)
	var cc_reps_handle: int = _cc_reps_handle(u_key, universe, cc.rep)
	var fallback_worlds := PackedInt64Array()
	if cc_reps_handle < 0:
		var reps_all: Array = []
		reps_all.resize(cc.rep.size())
		for c in range(cc.rep.size()):
			reps_all[c] = universe[cc.rep[c]]
		fallback_worlds = SolverBackend.pack_worlds(reps_all)
	return SolverBackend._bridge().CaseEvalGoodClassesForBit(cc_reps_handle, fallback_worlds, only_good_bit)

static func _class_fits_base(view: Dictionary, cc: Dictionary, cards: Array, knowledge: Dictionary, only_good_bit: int = 0) -> PackedFloat64Array:
	var nc: int = cc.team.size()
	if not view.get("world_options", {}).get("roles", false):
		var ones = PackedFloat64Array()
		ones.resize(nc)
		ones.fill(1.0)
		return ones
	var live: bool = Domain.live(view)
	var role_cards: Array = cards.filter(_is_role_card) if (cache_enabled and live and not cards.is_empty()) else cards
	var personal = {"self": knowledge.get("self", ""), "own_role": knowledge.get("own_role", ""), "own_outings": knowledge.get("own_outings", {})}
	if not knowledge.get("public_roles", {}).is_empty():
		personal["public_roles"] = knowledge.public_roles
	var bare: bool = role_cards.is_empty() # the "before" side: no role-constraining case cards (see evaluate)
	var use_good_only: bool = only_good_bit != 0 and not bare
	var u_key: String = Solver._universe_key(view)
	var base_fit_ref: Array
	var rep_key = cc.get("_rep_key", cc.rep)
	if bare:
		var route_tl: Dictionary = view.get("timeline", {}) if not live else {}
		base_fit_ref = [u_key, view.people, route_tl, view.get("live_activity", false), live, rep_key, "bare"]
	else:
		var tl: Dictionary = view.get("timeline", {})
		if tl.has("events") and not role_cards.any(func(c): return str(c.get("role", "")) == "magistrate"):
			tl = tl.duplicate(false)
			tl["events"] = tl.events.filter(func(e): return str(e.get("kind", "")) not in SOFT_EVENTS)
		# A claimed burden's weight reads the listener's other cards (its timing), so it keys too.
		base_fit_ref = [u_key, view.people, tl, view.get("live_activity", false), live, rep_key, role_cards,
			Solver.Roles.burden_claim_factors(view, role_cards) if live else [],
			Solver.Roles.missed_triggers(view, role_cards) if live else [],  # reads nominations, a soft event
			Movement.Live.summon_reach(view),  # the routes the role fit is built on (Codex on #914)
			Movement.Live.changeling_share(view) > 0.0]  # and whether a stolen face can explain one: SourceDoubt asks with faces off (Argon, #1373)
	# A forgotten Confessor reading's place weight reads the listener's haunt knowledge, which
	# can differ while the meeting mask (in the class representatives) doesn't (Codex on #659).
	if cards.any(func(c): return _is_forgot_place(c)):
		base_fit_ref.append(view.get("regular_haunts", {}))
	var base_fit_fp: String = SolverBackend.cache_key(base_fit_ref)
	var full_neutral_key: String = base_fit_fp + "|N"
	var ng_neutral_key: String = (base_fit_fp + "|NG:" + str(only_good_bit)) if use_good_only else ""
	var neutral_key: String = ng_neutral_key if use_good_only else full_neutral_key
	var w_all := PackedFloat64Array()
	var neutral: PackedFloat64Array
	var neutral_is_full: bool = true
	var u_neutral := PackedFloat64Array()
	var good_classes := PackedInt32Array()
	if bare:
		u_neutral = _bare_world_fits(view, {})
	if cache_enabled and _fits_cache.has(full_neutral_key):
		var n_hit: Dictionary = _fits_cache[full_neutral_key]
		SolverBackend.lru_touch(_fits_cache, full_neutral_key, n_hit)
		neutral = n_hit.out
		w_all = n_hit.get("w_all", PackedFloat64Array())
		neutral_key = full_neutral_key
		neutral_is_full = true
	elif cache_enabled and use_good_only and _fits_cache.has(ng_neutral_key):
		var ng_hit: Dictionary = _fits_cache[ng_neutral_key]
		SolverBackend.lru_touch(_fits_cache, ng_neutral_key, ng_hit)
		neutral = ng_hit.out
		w_all = ng_hit.get("w_all", PackedFloat64Array())
		neutral_is_full = false
	else:
		if bare:
			neutral = _slice_by_rep(u_neutral, cc.rep)
		elif use_good_only:
			neutral_is_full = false
			good_classes = _good_classes_for_bit(view, cc, only_good_bit)
			if live and _has_bluff_card(role_cards) and not good_classes.is_empty():
				var universe_g: Array = Solver.universe(view)
				var cc_reps_h_g: int = _cc_reps_handle(u_key, universe_g, cc.rep)
				var reps_g: Array = []
				if cc_reps_h_g < 0:
					reps_g.resize(good_classes.size())
					for gi in range(good_classes.size()):
						reps_g[gi] = universe_g[cc.rep[int(good_classes[gi])]]
				var sub_w: PackedFloat64Array = Solver.Roles.bluff_weights(view, reps_g, role_cards, cc_reps_h_g, good_classes)
				w_all = PackedFloat64Array()
				w_all.resize(nc)
				for gi in range(good_classes.size()):
					w_all[int(good_classes[gi])] = sub_w[gi]
			neutral = _fits_over(view, cc, role_cards, {}, good_classes, w_all)
		else:
			if live and _has_bluff_card(role_cards):
				var universe: Array = Solver.universe(view)
				var cc_reps_handle: int = _cc_reps_handle(u_key, universe, cc.rep)
				var reps: Array = []
				if cc_reps_handle < 0:
					for c in range(nc):
						reps.append(universe[cc.rep[c]])
				w_all = Solver.Roles.bluff_weights(view, reps, role_cards, cc_reps_handle, PackedInt32Array())
			neutral = _fits_over(view, cc, role_cards, {}, range(nc), w_all)
		if cache_enabled:
			if _fits_cache.size() >= 2048:
				SolverBackend.evict_half(_fits_cache)
			_fits_cache[neutral_key] = {"out": neutral, "w_all": w_all}
	if personal.own_role == "" and personal.own_outings.is_empty() and personal.get("public_roles", {}).is_empty():
		return neutral
	var fits: PackedFloat64Array = _personal_fits(view, cc, role_cards, personal, neutral, neutral_key, bare, base_fit_fp, u_neutral, w_all, only_good_bit if use_good_only else 0, neutral_is_full, good_classes)
	return fits

static var use_cc_reps_handle: bool = true

static func _cc_reps_handle(u_key: String, universe: Array, rep: PackedInt32Array) -> int:
	if not use_cc_reps_handle:
		return -1
	var base_u_handle: int = SolverBackend.get_universe_handle(u_key, universe)
	var sub_key: String = "cc_reps:%d:%d" % [rep.size(), hash([u_key, rep])]
	return SolverBackend.get_sub_universe_handle(sub_key, base_u_handle, rep)

static func _personal_fits(view: Dictionary, cc: Dictionary, cards: Array, personal: Dictionary, neutral: PackedFloat64Array, neutral_key: String, bare: bool, base_fit_fp: String, u_neutral: PackedFloat64Array = PackedFloat64Array(), w_all: PackedFloat64Array = PackedFloat64Array(), only_good_bit: int = 0, neutral_is_full: bool = true, pre_good_classes: PackedInt32Array = PackedInt32Array()) -> PackedFloat64Array:
	var live: bool = Domain.live(view)
	var full_key: String = SolverBackend.cache_key([base_fit_fp, personal, live, bare])
	if cache_enabled and _fits_cache.has(full_key):
		var p_hit: PackedFloat64Array = _fits_cache[full_key]
		SolverBackend.lru_touch(_fits_cache, full_key, p_hit)
		return p_hit
	var key: String = SolverBackend.cache_key([base_fit_fp, personal, live, bare, only_good_bit]) if (only_good_bit != 0 and not bare) else full_key
	if key != full_key and cache_enabled and _fits_cache.has(key):
		var pg_hit: PackedFloat64Array = _fits_cache[key]
		SolverBackend.lru_touch(_fits_cache, key, pg_hit)
		return pg_hit
	var out: PackedFloat64Array
	if bare:
		var u_pers: PackedFloat64Array = _bare_world_fits(view, personal, u_neutral)
		out = _slice_by_rep(u_pers, cc.rep)
	else:
		var open: Array = []
		if only_good_bit != 0 and neutral_is_full:
			var good_list: PackedInt32Array = pre_good_classes if not pre_good_classes.is_empty() else _good_classes_for_bit(view, cc, only_good_bit)
			for ci in good_list:
				var c_g: int = int(ci)
				if neutral[c_g] > 0.0:
					open.append(c_g)
		else:
			for c in range(cc.team.size()):
				if neutral[c] > 0.0:
					open.append(c)
		if live and _has_bluff_card(cards) and w_all.is_empty():
			var u_key: String = Solver._universe_key(view)
			var universe: Array = Solver.universe(view)
			var cc_reps_handle: int = _cc_reps_handle(u_key, universe, cc.rep)
			var reps: Array = []
			if cc_reps_handle < 0:
				for c in range(cc.team.size()):
					reps.append(universe[cc.rep[c]])
			w_all = Solver.Roles.bluff_weights(view, reps, cards, cc_reps_handle, PackedInt32Array())
		out = _fits_over(view, cc, cards, personal, open, w_all)
	if cache_enabled:
		if _fits_cache.size() >= 2048:
			SolverBackend.evict_half(_fits_cache)
			if not _fits_cache.has(neutral_key):
				_fits_cache[neutral_key] = {"out": neutral, "w_all": w_all}
		_fits_cache[key] = out
	return out

## `cards` with every report read as a bare claim of its gift, for the declaration-only check.
static func declared_cards(cards: Array) -> Array:
	var claims: Array = []
	for card in cards:
		var claim: Dictionary = card
		if card.kind == "report":
			claim = card.duplicate()
			claim.kind = "claim"
			claim.data = {}
		claims.append(claim)
	return claims

## `weigh` over `cards`, one weight per class in `which`. A reading heard only second-hand (`passed_by`) is weighed
## by itself and counts for nothing where everyone who passed it on is evil: there it was made up (Michael,
## Dec 23; SharedLedger.passers). So does a dead person's, where the Medium who told it is evil (Michael, Dec 28).
static func _weigh_heard(view: Dictionary, cc: Dictionary, which: Array, cards: Array, weigh: Callable) -> PackedFloat64Array:
	var second_hand: Array = cards.filter(func(c): return c.has("passed_by") or c.has("relay_source"))
	if second_hand.is_empty():
		return weigh.call(cards)
	var direct: Array = cards.filter(func(c): return not c in second_hand)
	var out: PackedFloat64Array = weigh.call(direct) if not direct.is_empty() else PackedFloat64Array()
	var universe: Array = Solver.universe(view)
	for c in second_hand:
		var w: PackedFloat64Array = weigh.call([c])
		if w.is_empty():
			continue
		if out.is_empty():
			out.resize(w.size())
			out.fill(1.0)
		var passed: PackedInt32Array = Solver.Roles.passed_masks(view, c)
		var relay: PackedInt32Array = Solver.Roles.relay_masks(view, c)
		for x in range(w.size()):
			var town: Dictionary = universe[cc.rep[which[x]]]
			if not Solver.Roles.passers_evil(town, passed) and not Solver.Roles.passers_evil(town, relay):
				out[x] *= w[x]
	return out

static func _fits_over(view: Dictionary, cc: Dictionary, cards: Array, knowledge: Dictionary, classes, w_all: PackedFloat64Array = PackedFloat64Array()) -> PackedFloat64Array:
	var out = PackedFloat64Array()
	out.resize(cc.team.size())
	out.fill(0.0)
	if classes.is_empty():
		return out
	var u_key: String = Solver._universe_key(view)
	var universe: Array = Solver.universe(view)
	var cc_reps_handle: int = _cc_reps_handle(u_key, universe, cc.rep)
	var reps: Array = []
	var which: Array = []
	var sub_idx := PackedInt32Array()
	var n_classes: int = classes.size()
	var full_cc: bool = n_classes == cc.rep.size()
	for k_i in range(n_classes):
		var c: int = int(classes[k_i])
		if cc_reps_handle < 0:
			reps.append(universe[cc.rep[c]])
		which.append(c)
		if full_cc and c != k_i:
			full_cc = false
	if not full_cc and cc_reps_handle >= 0:
		sub_idx.resize(n_classes)
		for k_i in range(n_classes):
			sub_idx[k_i] = int(which[k_i])
	var live: bool = Domain.live(view)
	var t: PackedFloat64Array = Solver.Roles.fits_weights(view, reps, cards, knowledge, {}, live, cc_reps_handle, sub_idx)
	# Only classes that fail the content check need the declaration-only check.
	var declarations = PackedByteArray()
	if live and t.has(0.0) and cards.any(func(card): return card.kind == "report"):
		var claims: Array = declared_cards(cards)
		var failed: Array = []
		var at: PackedInt32Array = PackedInt32Array()
		var failed_cc_idx := PackedInt32Array()
		for x in range(n_classes):
			if t[x] == 0.0:
				if cc_reps_handle < 0:
					failed.append(reps[x])
				at.append(x)
				if cc_reps_handle >= 0:
					failed_cc_idx.append(int(which[x]))
		var sub: PackedByteArray = Solver.Roles.fits_table(view, failed, claims, knowledge, {}, true, cc_reps_handle, failed_cc_idx)
		declarations.resize(n_classes)
		declarations.fill(0)
		for y in range(at.size()):
			declarations[at[y]] = sub[y]
	var has_w_all: bool = not w_all.is_empty()
	var weights: PackedFloat64Array = PackedFloat64Array()
	if live and not has_w_all and _has_bluff_card(cards):
		weights = Solver.Roles.bluff_weights(view, reps, cards, cc_reps_handle, sub_idx)
	var has_weights: bool = not weights.is_empty()
	var relayed_seers: Array = cards.filter(func(card): return card.kind == "report" and card.get("role", "") == "seer" and card.get("testimony_only", false) and not card.get("quoted", false))
	var rs_weights: PackedFloat64Array = _relayed_seer_weights_cs(view, reps, relayed_seers, cc_reps_handle, sub_idx) if not relayed_seers.is_empty() else PackedFloat64Array()
	# Counting readings a Marked person can sway (Solver.marked_counts): weighed in one
	# vectorised C# pass over the class representatives (Argon, Nov 22).
	var counting: Array = cards.filter(func(card): return Solver.marked_counts(card))
	var self_id: String = str(knowledge.get("self", ""))
	var mc_weights := PackedFloat64Array()
	if not counting.is_empty() and Solver.marked_count_weighting:
		mc_weights = _weigh_heard(view, cc, which, counting, func(cs): return _marked_count_weights_cs(view, reps, cs, self_id, live, cc_reps_handle, sub_idx))
	# A forgotten Confessor reading names the place: worlds whose evil souls are tied to it fit
	# better (Solver.confessor_forgot_weight; Michael, Nov 29). Vectorized in C# to avoid per-class GDScript loops.
	var forgot_cards: Array = cards.filter(func(card): return _is_forgot_place(card))
	var cf_weights: PackedFloat64Array = _weigh_heard(view, cc, which, forgot_cards, func(cs): return _confessor_forgot_weights_cs(view, reps, cs, self_id, live, cc_reps_handle, sub_idx)) if not forgot_cards.is_empty() else PackedFloat64Array()
	var which_packed := PackedInt32Array()
	which_packed.resize(n_classes)
	for k_i in range(n_classes):
		which_packed[k_i] = int(which[k_i])
	return SolverBackend._bridge().CaseEvalCombineFits(cc.team.size(), which_packed, t, declarations, DEFAULT_ERR, rs_weights, mc_weights, cf_weights, w_all, weights)

## Joint facts about the reports, for one listener:
##   consistent   every report could hold together in a world the listener allows
##   acceptance   per report (case and own), the posterior chance the reading is accurate
##   credence     the prior chance every case report's source could read healthily, times
##                each reading's own accuracy: how far a listener who looks for no rival
##                explanation takes the reports on trust
static func _joint(view: Dictionary, cc: Dictionary, oc: Dictionary, own: Array, base: PackedFloat64Array, post: PackedFloat64Array, ns: int, err_for: Callable, eff_q = null) -> Dictionary:
	var k: int = cc.k
	var ko: int = own.size()
	var states: PackedByteArray = cc.states
	var dead: PackedByteArray = cc.dead
	var move: PackedFloat64Array = cc.move
	# A reading that holds was accurate with chance (1 - err) / ((1 - err) + err q).
	var accurate = PackedFloat64Array()
	var cards: Array = cc.reports + own
	for j in range(cards.size()):
		var card: Dictionary = cards[j]
		var err: float = err_for.call(card)
		var q: float = float(eff_q[j]) if (eff_q != null and j < k) else (own_chance_content(view, card) if j >= k else chance_content(view, card))
		accurate.append((1.0 - err) / maxf((1.0 - err) + err * q, 1e-12))
	var held = PackedFloat64Array()
	held.resize(k + ko)
	held.fill(0.0)
	var total = 0.0
	var base_total = 0.0
	var readable = 0.0
	var consistent = false
	for x in range(base.size()):
		var c: int = x / ns
		var all_hold = dead[c] == 0 and move[c] > 0.0 and cc.movement_ok
		var all_valid = true
		for j in range(k):
			var st: int = states[c * k + j]
			if st == 0:
				held[j] += post[x]
			else:
				all_hold = false
			if st == 2:
				all_valid = false
		if ko > 0:
			var digits: PackedByteArray = oc.codes[x % ns]
			for j in range(ko):
				if digits[j] == 0:
					held[k + j] += post[x]
		total += post[x]
		base_total += base[x]
		if all_valid:
			readable += base[x]
		if all_hold and base[x] > 0.0:
			consistent = true
	var acceptance = {}
	for j in range(k + ko):
		acceptance[cards[j].id] = held[j] / total * accurate[j] if total > 0.0 else 0.0
	var credence: float = readable / base_total if base_total > 0.0 else 0.0
	for card in cc.reports:
		credence *= minf(1.0, (1.0 - err_for.call(card)) / (1.0 - DEFAULT_ERR))
	return {"consistent": consistent, "acceptance": acceptance, "credence": credence}

static func _class_share(cc: Dictionary, w: PackedFloat64Array, ns: int) -> Array:
	var yes = 0.0
	var total = 0.0
	var prem: PackedByteArray = cc.premise
	for k in range(w.size()):
		total += w[k]
		if prem[k / ns] == 1:
			yes += w[k]
	return [yes, total]

## Per-world weights from class weights (only for checks that read individual worlds).
static func _expand(cc: Dictionary, oc: Dictionary, w: PackedFloat64Array) -> PackedFloat64Array:
	var class_of: PackedInt32Array = cc.class_of
	var ns: int = oc.states
	var counts: PackedFloat64Array = oc.counts
	var of: PackedInt32Array = oc.of
	var out = PackedFloat64Array()
	out.resize(class_of.size())
	var has_of: bool = of.size() == class_of.size()
	for i in range(class_of.size()):
		var o: int = of[i] if has_of else 0
		if o < 0:
			out[i] = 0.0
			continue
		var k: int = class_of[i] * ns + o
		out[i] = w[k] / counts[k] if counts[k] > 0.0 else 0.0
	return out


## A counting reading's Marked weight in one world (Solver.marked_count_weight), only where its
## content is read: a good reader (Solver.source_valid), not the world's Delusional holder
## (unless it's the listener's own reading), and not under a fallen omen.
static func _marked_count_weight(view: Dictionary, world: Dictionary, card: Dictionary, self_id: String) -> float:
	if not Solver.source_valid(view, world, card):
		return 1.0
	var src: int = Solver.person_index(view, str(card.get("source", "")))
	var mod: String = str(world.get("modifier", ""))
	var holders: int = int(world.get("holders", 0))
	if src >= 0 and mod == "delusional" and (holders & (1 << src)) and str(card.get("source", "")) != self_id:
		return 1.0
	if mod == "ill_omened":
		for cid in card.get("omen_claimants", []):
			var ci: int = Solver.person_index(view, str(cid))
			if ci >= 0 and (holders & (1 << ci)):
				return 1.0
	return Solver.marked_count_weight(view, world, card)

## A forgotten Confessor reading that names its place: the ones the place weight reads.
static func _is_forgot_place(card: Dictionary) -> bool:
	return card.get("kind", "") == "report" and str(card.get("role", "")) == "confessor" and not card.get("quoted", false) \
		and bool(card.get("data", {}).get("forgot", false)) and str(card.get("data", {}).get("loc", "")) != ""

## A forgotten Confessor reading's place weight in one world (Solver.confessor_forgot_weight),
## only where its content is read, as for the Marked counting weight: a good reader, not the
## world's Delusional holder (unless it's the listener's own reading), not under a fallen omen.
## Otherwise 1: a lying or broken reader's place says nothing.
static func _confessor_weight(view: Dictionary, world: Dictionary, card: Dictionary, self_id: String, shares: PackedFloat64Array) -> float:
	if not Solver.source_valid(view, world, card):
		return 1.0
	var src: int = Solver.person_index(view, str(card.get("source", "")))
	var mod: String = str(world.get("modifier", ""))
	var holders: int = int(world.get("holders", 0))
	if src >= 0 and mod == "delusional" and (holders & (1 << src)) and str(card.get("source", "")) != self_id:
		return 1.0
	if mod == "ill_omened":
		for cid in card.get("omen_claimants", []):
			var ci: int = Solver.person_index(view, str(cid))
			if ci >= 0 and (holders & (1 << ci)):
				return 1.0
	# A Medium relaying a dead Confessor's reading: where the Medium is evil it invented the
	# relay, and where it's the Delusional holder the relay is broken, so the place says nothing
	# (as RoleConstraints skips an evil relayer's constraints; Codex on #659).
	# Only where the reading holds as said: where it doesn't, the error model already gives
	# the world its chance of an honest mistake, and the place mustn't erase it (Codex on #659).
	if not Solver._report_content(view, world, card, {}):
		return 1.0
	if card.has("relay_source") and not card.get("quoted", false):
		var rel: int = Solver.person_index(view, str(card.relay_source))
		if rel >= 0:
			if (int(world.get("evil", 0)) & (1 << rel)) != 0:
				return 1.0
			if mod == "delusional" and (holders & (1 << rel)) and str(card.relay_source) != self_id:
				return 1.0
	return Solver.confessor_forgot_weight(view, world, card, shares)

## Vectorised forgotten-Confessor place weight pass (RoleConstraintsKernel.ConfessorForgotWeights)
## over `cc_reps_handle` (`sub_indices`) or fallback `reps`: mirrors `_confessor_weight` in one C# call.
static func _confessor_forgot_weights_cs(view: Dictionary, reps: Array, forgot_cards: Array, self_id: String, live: bool, u_handle: int, sub_indices: PackedInt32Array) -> PackedFloat64Array:
	var ids: Array = Solver.person_ids(view)
	var card_specs := PackedInt32Array()
	var shares_buf := PackedFloat64Array()
	var n_locs: int = Solver.C.LOCATIONS.size()

	for card in forgot_cards:
		var src_str: String = str(card.get("source", ""))
		var src_idx: int = ids.find(src_str)
		var testimony_only: bool = bool(card.get("testimony_only", false))
		var obs_at: Dictionary = card.get("observed_at", {}) if card.get("observed_at") is Dictionary else {}
		if live and not testimony_only:
			if src_idx < 0 or not Domain._gift_time_gd(card) or not Solver.History.observer_alive(view, src_str, obs_at):
				continue
		var shares: PackedFloat64Array = Solver.confessor_place_shares(view, card)
		if shares.is_empty():
			continue
		var rel_str: String = str(card.get("relay_source", "")) if card.has("relay_source") else ""
		var rel_idx: int = ids.find(rel_str) if rel_str != "" else -1
		var meet_mask: int = Solver.confessor_meet_mask(view, card)
		var flags: int = 0
		if testimony_only:
			flags |= 1
		if Solver._curse_active_at(view, obs_at):
			flags |= 2
		if src_str == self_id:
			flags |= 4
		if rel_str != "" and rel_str == self_id:
			flags |= 8
		if meet_mask >= 0:
			flags |= 16
		if live:
			flags |= 32
		if testimony_only and Solver._curse_active_at(view, TimeModel.statement_time(card)):
			flags |= 64
		var omen_mask: int = 0
		for cid in card.get("omen_claimants", []):
			var ci: int = ids.find(str(cid))
			if ci >= 0:
				omen_mask |= 1 << ci
		var s_off: int = shares_buf.size()
		shares_buf.append_array(shares)
		card_specs.append(src_idx)
		card_specs.append(rel_idx)
		card_specs.append(flags)
		card_specs.append(omen_mask)
		card_specs.append(meet_mask if meet_mask >= 0 else 0)
		card_specs.append(s_off)
		card_specs.append(shares.size())
		card_specs.append(n_locs)

	if card_specs.is_empty():
		return PackedFloat64Array()
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(reps) if u_handle < 0 else PackedInt64Array()
	return SolverBackend._bridge().RoleConfessorForgotWeightsByHandle(
		u_handle, sub_indices, fallback, card_specs, shares_buf, Tuning.Setup.MARKED_CHECK_CHANCE
	)

## Vectorised relayed Seer Red Herring consistency pass (RoleConstraintsKernel.RelayedSeerWeights)
## over `cc_reps_handle` (`sub_indices`) or fallback `reps` (Audit Item 7, Argon).
static func _relayed_seer_weights_cs(view: Dictionary, reps: Array, relayed_seers: Array, u_handle: int, sub_indices: PackedInt32Array) -> PackedFloat64Array:
	var ids: Array = Solver.person_ids(view)
	var all_mask: int = (1 << ids.size()) - 1
	var card_specs := PackedInt32Array()
	for rc in relayed_seers:
		var src_idx: int = ids.find(str(rc.get("source", "")))
		var conv_evil: int = 1 if Solver._curse_active_at(view, TimeModel.statement_time(rc)) else 0
		var rd: Dictionary = rc.get("data", {}) if rc.get("data") is Dictionary else {}
		var yes_int: int = 1 if bool(rd.get("yes", false)) else 0
		var p_mask: int = 0
		for person in rd.get("pair", []):
			var idx: int = ids.find(person)
			if idx >= 0:
				p_mask |= 1 << idx
		card_specs.append(src_idx)
		card_specs.append(conv_evil)
		card_specs.append(yes_int)
		card_specs.append(p_mask)
	var st: int = SolverBackend.begin_stage("world_domain") if SolverBackend.profiling_enabled else -1
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(reps) if u_handle < 0 else PackedInt64Array()
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("RoleConstraints.relayed_seer_weights", pack_u)
	var out: PackedFloat64Array = SolverBackend._bridge().RoleRelayedSeerWeightsByHandle(u_handle, sub_indices, fallback, card_specs, all_mask, DEFAULT_ERR)
	if st >= 0:
		SolverBackend.end_stage(st)
	return out

## Vectorised counting pass (RoleConstraintsKernel.MarkedCountWeights) over `cc_reps_handle`
## (`sub_indices`) or fallback `reps`: evaluates `source_valid` (pre-checking world-independent
## gift_time / observer_alive once per card), Delusional / omen skips, and as-evil/as-good
## content checks in one C# call with zero per-world boundary crossings.
static func _pack_marked_count_specs(view: Dictionary, counting: Array, self_id: String, live: bool) -> Dictionary:
	var ids: Array = Solver.person_ids(view)
	var card_specs := PackedInt32Array()
	var block_masks := PackedInt32Array()
	var card_ids: Array = []
	var need_blocks: bool = false

	for card in counting:
		if str(card.get("kind", "")) != "report":
			continue
		var src_str: String = str(card.get("source", ""))
		var src_idx: int = ids.find(src_str)
		var testimony_only: bool = bool(card.get("testimony_only", false))
		var obs_at: Dictionary = card.get("observed_at", {}) if card.get("observed_at") is Dictionary else {}
		if live and not testimony_only:
			if src_idx < 0 or not Domain._gift_time_gd(card) or not Solver.History.observer_alive(view, src_str, obs_at):
				continue

		var d: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
		var role_str: String = str(card.get("role", ""))
		var mode: int = -1
		var group_mask: int = 0
		var target_or_same: int = 0
		var group_size: int = 0
		var content_stamp = obs_at

		if role_str == "magistrate":
			if not Solver._magistrate_nomination_ok(view, card, true):
				continue
			var ma_i: int = ids.find(str(d.get("nominator", "")))
			var mb_i: int = ids.find(str(d.get("nominee", "")))
			if ma_i < 0 or mb_i < 0 or ma_i == mb_i:
				continue
			mode = 1
			group_mask = (1 << ma_i) | (1 << mb_i)
			group_size = 2
			target_or_same = 1 if bool(d.get("same", false)) else 0
			content_stamp = {"day": int(obs_at.get("day", -1)), "phase": "afternoon"}
		elif role_str == "surveyor" and d.has("block") and d.has("same"):
			var blk_id: String = str(d.get("block", ""))
			for p_i in range(view.people.size()):
				if str(view.people[p_i].get("home", "")) == blk_id:
					group_mask |= (1 << p_i)
					group_size += 1
			if group_size < 2 or (src_idx >= 0 and (group_mask & (1 << src_idx)) != 0):
				continue
			mode = 1
			target_or_same = 1 if bool(d.get("same", false)) else 0
		else:
			var rdef = Solver.C.role_def(role_str)
			var is_site_group: bool = rdef != null and rdef.shape == "ROLE_AT_SITE" and rdef.site_mode == "group_count" and rdef.site_group_key == "group"
			var is_surveyor: bool = rdef != null and rdef.shape == "GROUP_COUNT" and rdef.count_mode == "blocks"
			if Solver.is_minion_group(role_str):
				mode = 3
				for pid in d.get(rdef.site_group_key, []):
					var g_i: int = ids.find(str(pid))
					if g_i >= 0:
						group_mask |= (1 << g_i)
				target_or_same = 1 if bool(d.get("yes", false)) else 0
				group_size = Solver.augur_later_hanged_mask(view, int(obs_at.get("day", -1)))  # slot 6: those hanged since
			elif is_site_group:
				mode = 0
				for pid in d.get(rdef.site_group_key, []):
					var p_i: int = ids.find(str(pid))
					if p_i >= 0:
						group_mask |= (1 << p_i)
				target_or_same = int(d.get("count", 0))
			elif is_surveyor:
				mode = 2
				need_blocks = true
				target_or_same = int(d.get("count", 0))
			else:
				continue

		var src_stamp = TimeModel.statement_time(card) if testimony_only else obs_at
		var src_conv: bool = Solver._curse_active_at(view, src_stamp)
		var content_conv: bool = Solver._curse_active_at(view, content_stamp)
		var skip_deluded: bool = (live and not testimony_only) or (src_str != self_id)
		# Bit 8 tells FitsWeightsBatch this card clears skip_deluded on the personal side when src == listener.
		var deluded_by_self: bool = not (live and not testimony_only)
		var flags: int = (1 if src_conv else 0) | (2 if content_conv else 0) | (4 if skip_deluded else 0) | (8 if deluded_by_self else 0)
		var omen_m: int = Solver.Roles.omen_mask(ids, card)

		card_specs.append(mode)
		card_specs.append(src_idx)
		card_specs.append(flags)
		card_specs.append(omen_m)
		card_specs.append(group_mask)
		card_specs.append(target_or_same)
		card_specs.append(group_size)
		card_ids.append(str(card.get("id", "")))

	if card_specs.is_empty():
		return {}

	if need_blocks:
		var blk_dict: Dictionary = {}
		for p_i in range(view.people.size()):
			var home_s: String = str(view.people[p_i].get("home", ""))
			blk_dict[home_s] = int(blk_dict.get(home_s, 0)) | (1 << p_i)
		for bm in blk_dict.values():
			block_masks.append(int(bm))

	return {"card_specs": card_specs, "block_masks": block_masks, "card_ids": card_ids}

static func _marked_count_weights_cs(view: Dictionary, reps: Array, counting: Array, self_id: String, live: bool, u_handle: int, sub_indices: PackedInt32Array) -> PackedFloat64Array:
	var mc_pack: Dictionary = _pack_marked_count_specs(view, counting, self_id, live)
	if mc_pack.is_empty():
		return PackedFloat64Array()
	var st: int = SolverBackend.begin_stage("world_domain") if SolverBackend.profiling_enabled else -1
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(reps) if u_handle < 0 else PackedInt64Array()
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("RoleConstraints.marked_count_weights", pack_u)
	var out: PackedFloat64Array = SolverBackend._bridge().RoleMarkedCountWeightsByHandle(u_handle, sub_indices, fallback, mc_pack.card_specs, mc_pack.block_masks, float(Tuning.Setup.MARKED_CHECK_CHANCE))
	if st >= 0:
		SolverBackend.end_stage(st)
	return out
