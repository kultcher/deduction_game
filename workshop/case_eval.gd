## Case evaluation (docs/CASE_REASONING.md, foundation pass).
##
## One pass over the world universe instead of the old 2^u credibility mixture. Each
## world gets a weight: the listener's prior times, for every report card, its likelihood
## in that world:
##   source can't give a healthy reading in this world (evil, impaired): q
##   otherwise: (1 - err) * [content holds] + err * q
## q is the chance of that particular content arising by chance (a false report), and err
## the chance a healthy reading from a good source is still wrong anyway (unmodelled
## impairment). Evil sources are part of the world, so a liar's several readings are wrong
## together without a separate honesty factor, and with independent errors this sum is
## exactly what enumerating every "which cards are true" combination would give.
##
## Chosen answers are the player's theory: they're scored for fit, never added as facts.
## Hard constraints that aren't reports (movement, alibis, claims, roles) stay with the
## solver's existing checks for now.
##
## Speed: compile() groups the universe once per presentation into classes that every
## listener weighs alike (same evil team, role-check mask, card states and premise), so
## each listener's work is per class (a few hundred), not per world (15,120 live).
## Report tables are per reading and cached, so they're built once, when a reading first
## appears in a case. tools/profile_case_eval_town.gd measures the town.
##
## Split across a chain (`case_eval_base` <- `case_eval_content` <- `case_eval_classes` <-
## this file): this file keeps the public face (evaluate, shift, category, strength) and the
## people, rivals and theory-fit readouts; every CaseEval.<fn> and static var still resolves here.
extends "res://workshop/case_eval_classes.gd"

## How far the evidence moved a probability toward certainty (+1: from p0 all the way
## to yes; -1: all the way to no; 0: no change).
static func shift(p0: float, p1: float) -> float:
	if p1 >= p0:
		return (p1 - p0) / (1.0 - p0) if p0 < 1.0 else 0.0
	return (p1 - p0) / p0 if p0 > 0.0 else 0.0

static func _odds(p: float) -> float:
	p = clampf(p, 1e-9, 1.0 - 1e-9)
	return p / (1.0 - p)

## Strength category from a likelihood ratio on the premise. With `chance`, the premise's
## chance after the case for the listener the badge speaks for, the top tier ("damning")
## applies at LR_DAMNING_CHANCE or above (Michael, Nov 19), whatever the strength.
static func category(lr: float, chance: float = -1.0) -> String:
	if chance >= LR_DAMNING_CHANCE:
		return "damning"
	if lr < 1.0 / LR_WEAK:
		return "contradicts"
	if lr < LR_WEAK:
		return "none"
	if lr < LR_MODERATE:
		return "weak"
	if lr < LR_STRONG:
		return "moderate"
	return "strong"

static func category_text(cat: String) -> String:
	match cat:
		"contradicts": return "The linked evidence argues against this premise."
		"none": return "The linked evidence doesn't support this premise."
		"weak": return "This case weakly supports the premise."
		"moderate": return "This case moderately supports the premise."
		"strong": return "This case strongly supports the premise."
		"damning": return "This case strongly supports the premise."  # Herald's wording to come
	return ""

## Evaluate a case for one listener. Returns:
##   prior, posterior    P(premise) before and after the case's evidence
##   lr, category        likelihood ratio on the premise and its category
##   people              per person {prior, posterior} probability of being evil
##   rivals              the people (other than the target) most likely evil after the case
##   theory_fit          how much of the posterior agrees with the player's answers/positions
##   pivotal             card ids whose removal would drop the category (reference listener)
##   impossible          no world survives the case's hard facts
## Developer inspection only (tools/belief_views.gd): when set, every evaluation also
## appends {"worlds": per-world posterior weights (universe order, unnormalised),
## "people": per-person odds} to captured, one entry per evaluation. Off in play; it
## changes no result.
static var capture_worlds: bool = false
static var captured: Array = []

static func evaluate(view: Dictionary, case_data: Dictionary, listener: Dictionary = {}) -> Dictionary:
	case_data = Solver.with_hanged_refuters(view, case_data)
	if not SolverBackend.profiling_enabled:
		return _evaluate_impl(view, case_data, listener)
	var _st: int = SolverBackend.begin_stage("channel_sum_product")
	var _res: Dictionary = _evaluate_impl(view, case_data, listener)
	SolverBackend.end_stage(_st)
	return _res

static func _evaluate_impl(view: Dictionary, case_data: Dictionary, listener: Dictionary = {}) -> Dictionary:
	if listener.is_empty():
		listener = neutral_listener(view)
	# An already-compiled (attended) case has its lines folded away: keep its factors.
	var supplied: Array = case_data.get("test_factors", [])
	case_data = Graph.compile_case(view, case_data)
	if case_data.test_factors.is_empty() and not supplied.is_empty():
		case_data.test_factors = supplied.duplicate(true)
	var cards: Array = Solver.selected(view, case_data)
	var conclusion: Dictionary = case_data.conclusion
	var knowledge: Dictionary = listener.get("knowledge", {})
	var own_ids: Array = knowledge.get("own_reports", [])
	var own: Array = own_ids.map(func(id): return Solver.card_by_id(view, id)).filter(func(c): return not c.is_empty() and not (c in cards) and c.kind == "report" and Solver.tabled(c))
	var corroborated_days: Dictionary = {}
	for p_c in cards:
		if p_c.kind == "report" and p_c.get("role", "") == "psychologist" and not p_c.get("quoted", false) and not case_data.get("reading_challenges", {}).has(p_c.id):
			if str(p_c.get("data", {}).get("mode", "")) == "none_false":
				corroborated_days[int(p_c.get("data", {}).get("day_heard", -1))] = p_c
	# A reading the listener doubts (its hearing, its route, the trust in its tellers, poison
	# or Delusion) fades toward saying nothing as a whole: the doubt goes to the role check
	# (_doubted_role_fits, rescored by _said_nothing_at_chance) and the honest branch keeps only
	# the gift's own error, so a doubted reading never counts against its teller (Michael,
	# Dec 4, the Test juror fix).
	var routed: Dictionary = {}
	if doubted_role_check and view.get("world_options", {}).get("roles", false):
		listener = _with_reading_doubt(view, listener, cards, own_ids)
		routed = listener.get("reading_teller_rel", {})
	var err_for = func(card: Dictionary) -> float:
		var base_e: float = reading_error_gift(card, listener, own_ids) if routed.has(card.get("id", "")) else reading_error(view, card, listener, own_ids)
		if not corroborated_days.is_empty() and card.kind == "report" and card.get("role", "") != "psychologist" and not case_data.get("reading_challenges", {}).has(card.id):
			for d_ok in corroborated_days:
				if Graph.is_day_statement(card, int(d_ok)):
					var p_err: float = reading_error(view, corroborated_days[d_ok], listener, own_ids)
					var boost: float = clampf(1.0 - p_err, 0.0, 1.0)
					base_e = clampf(OWN_ERR + (base_e - OWN_ERR) * (1.0 - 0.55 * boost), OWN_ERR, 1.0)
					break
		return base_e
	# The Psychologist pair's factor at this listener's own error for the reading, so its doubt
	# fades the pair everywhere the compiled movement is read (the fits and the content chances
	# alike; Codex on #961). Keyed into the compile, so listeners who doubt it differently don't
	# share one table.
	var psych_err: Dictionary = _psych_errors(cards, listener, routed, err_for)
	if not psych_err.is_empty():
		case_data = case_data.duplicate()
		case_data["psych_err"] = psych_err
	var cc = compile(view, _list_broken(view, _route_trusted(cards, listener), listener), case_data, own)
	var oc = _own_counts(view, cc, own, knowledge)
	# Per class: prior (team odds, role fits) and the case's likelihood.
	var team_prior = _team_prior(view, listener)
	# The "before" side of the case: role knowledge without the case's own cards. Role-
	# based readings (Seer, Archivist, Clerk...) act through the role check; applied to
	# both sides they cancel, and the reading never moved anyone (playtest 37291).
	# Public role claims are public record (Michael, Dec 7): every juror heard them, so the role
	# check reads each person's latest public claim on both sides of the case, as background,
	# unless the case cites that claim itself. They're never the case's own evidence.
	# The "before" side reads every public claim, cited or not: citing public knowledge adds no
	# evidence (Codex on #814). The case side reads the ones it doesn't cite itself.
	var claims_on: bool = PublicEvidence.claims_public and view.get("world_options", {}).get("roles", false)
	var public_all: Array = PublicEvidence.claim_cards(view, []) if claims_on else []
	var public_claims: Array = PublicEvidence.claim_cards(view, cards) if claims_on else []
	var reuse_before: bool = cache_enabled and Domain.live(view) and not _has_role_card(cards)
	var fits_before = _class_fits(view, cc, public_all, knowledge)
	var fits = fits_before if reuse_before else _class_fits(view, cc, cards + public_claims, knowledge)
	var broken_parts: Array = []
	fits = _doubted_role_fits(view, cc, cards + public_claims, knowledge, fits, listener, broken_parts)
	fits_before = _good_liar_fits(view, cc, public_all, knowledge, fits_before)
	# Reuse fits_before for fits under the same cache/live/no-role-card guard (plus no doubted
	# readings); with cache off, compute both separately so cache_verify checks both (Lantern).
	fits = fits_before if (good_liar_opt_enabled and reuse_before and broken_parts.is_empty()) else _good_liar_fits(view, cc, cards + public_claims, knowledge, fits)
	fits = _vouched_fits(view, cc, cards, knowledge, fits, broken_parts)
	_ensure_cc_epoch()
	var cc_h: int = _handle_for(cc)
	var has_delusion_odds: bool = not case_data.get("delusion_odds", {}).is_empty() and Domain.live(view)
	var has_curse: bool = view.get("chronology", {}).has("curse")
	var curse_masks := Vector2i.ZERO
	if has_curse:
		curse_masks = _curse_knowledge_masks(view, knowledge)
	var post_fits_mult := PackedFloat64Array()
	# An argued Delusion premise multiplies its factors into the fits one at a time; a
	# precomputed product (fits * (f1 * f2)) can differ in the last bit from that, so those
	# cases keep the GDScript path (Lantern, on #790).
	if cc_h >= 0 and not broken_parts.is_empty() and not has_delusion_odds:
		# Move _said_nothing_at_chance (and its _listener_q_gd dependency) into
		# CaseEvalEvaluatePosterior so eff_q is computed once in C#. Curse filtering
		# also runs in C# via curse_masks (case 58715).
		pass
	else:
		if not broken_parts.is_empty():
			# The content's chance as the posterior weighs it for this listener (_listener_q_gd,
			# as CaseEvalKernel.EvaluatePosterior), so the rescoring cancels the factor the
			# posterior applies (Codex on #756).
			var own_like_q = _state_like(view, own, own.map(func(c): return err_for.call(c)), oc.codes)
			var own_w_q: PackedFloat64Array = oc.get("weights", PackedFloat64Array())
			if own_w_q.size() == int(oc.states):
				for o in range(int(oc.states)):
					own_like_q[o] *= own_w_q[o]
			var eff_q: PackedFloat64Array = _listener_q_gd(cc, team_prior, fits_before, oc.counts, own_like_q, _test_like(view, cc, listener, own_ids), int(oc.states))
			fits = _said_nothing_at_chance(cc, fits, broken_parts, err_for, eff_q)
			broken_parts = []
		fits = delusion_odds_fits(view, cc, case_data, fits)
		if cc_h < 0 and (curse_masks.x != 0 or curse_masks.y != 0):
			fits = fits.duplicate() # Never modify a cached role table.
			var worlds: Array = Solver.universe(view)
			for c in range(fits.size()):
				var world: Dictionary = worlds[cc.rep[c]]
				if ((int(world.evil) & curse_masks.x) != 0) or (world.has("converted") and int(world.converted) >= 0 and ((curse_masks.y & (1 << int(world.converted))) != 0)):
					fits[c] = 0.0

	var nc_check: int = cc.team.size()
	assert(fits.size() == nc_check and fits_before.size() == nc_check, "CaseEval.evaluate: per-class fits size mismatch (nc=%d, fits=%d, fits_before=%d)" % [nc_check, fits.size(), fits_before.size()])
	if cc_h >= 0:
		return _evaluate_posterior_cs(view, case_data, cards, conclusion, listener, own_ids, own, err_for, cc, cc_h, oc, team_prior, fits, fits_before, broken_parts, post_fits_mult, curse_masks.x, curse_masks.y)
	# No compiled C# class table for this case (not registered): the GDScript posterior.
	return _evaluate_posterior_gd(view, case_data, cards, conclusion, listener, own_ids, own, err_for, cc, oc, team_prior, fits, fits_before)

## Each unchallenged Psychologist pair's error for this listener (Michael, Dec 4: doubt fades a
## reading toward saying nothing as a whole; Codex on #961): its reliability as err_for reads it,
## and for a reading whose doubt was routed to the role check, that doubt too (the teller's trust
## is already in err_for). Only cards whose error differs from the usual one, so an undoubted
## pair compiles as before.
static func _psych_errors(cards: Array, listener: Dictionary, routed: Dictionary, err_for: Callable) -> Dictionary:
	var out: Dictionary = {}
	var doubts: Dictionary = listener.get("reading_doubt", {})
	for card in cards:
		if card.get("kind", "") != "report" or card.get("role", "") != "psychologist" or card.get("quoted", false) or card.get("testimony_only", false):
			continue
		var e_l: float = clampf(float(err_for.call(card)), 0.0, 1.0)
		if routed.has(card.id):
			e_l = 1.0 - (1.0 - e_l) * (1.0 - clampf(float(doubts.get(card.id, 0.0)), 0.0, 1.0))
		if absf(e_l - DEFAULT_ERR) >= 1e-12:
			out[str(card.id)] = e_l
	return out

## The listener with each case report's doubt in reading_doubt: 1 - (1 - honest doubt) x
## hearing, the honest doubt its poison or Delusion (the "honest" map) and the hearing its
## route and relay (reading_hearing). The trust put in its teller (a caught lie, a teller in
## doubt: the reliability at `accuracy_origin`) stays out, as in SharedLedger._doubt_adjusted:
## the role check already lets an evil teller lie where they are evil. It goes to the honest
## branch alone ("reading_teller_rel", with the honest share divided out so it isn't charged
## twice). A reading the listener's own knowledge disowns or disbelieves outright, and own
## readings, keep the ordinary path (CaseEvalContent.reading_error).
static func _with_reading_doubt(view: Dictionary, listener: Dictionary, cards: Array, own_ids: Array) -> Dictionary:
	var doubts: Dictionary = listener.get("reading_doubt", {})
	var rel: Dictionary = listener.get("reading_reliability", {})
	var merged: Dictionary = doubts.duplicate()
	var teller_rel: Dictionary = {}
	var routes: Dictionary = listener.get("reading_route", {})
	var sources: Dictionary = listener.get("reading_source_doubt", {})
	var me: String = str(listener.get("id", ""))
	for card in cards:
		# Own readings, by own_reports or by source: the connections judge's listener may not
		# carry own_reports (Codex on #756 found the route maps missing; this showed with them).
		if card.get("kind", "") != "report" or card.get("quoted", false) or card.get("testimony_only", false) or card.id in own_ids \
				or (me != "" and str(card.get("source", "")) == me):
			continue
		if TimeModel.disowned(view, card, listener.get("knowledge", {}).get("known_events", [])):
			continue
		var honest: float = clampf(float(doubts.get(card.id, 0.0)), 0.0, 1.0)
		var acc: String = str(card.get("accuracy_origin", ""))
		var hearing: float = reading_hearing(card, listener)
		var teller: float = 1.0
		if routes.has(card.id):
			# A reading told straight to the listener: its reliability is route x (1 - source
			# doubt), kept apart by SharedLedger._doubt_adjusted.
			hearing = clampf(float(routes[card.id]), 0.0, 1.0)
			teller = 1.0 - clampf(float(sources.get(card.id, 0.0)), 0.0, 1.0)
		elif acc != "" and rel.has(acc):
			teller = clampf(float(rel[acc]), 0.0, 1.0)
		hearing *= save_share(card)  # what else could explain a Warden's quiet night
		# The teller's own discredit, the honest share divided out.
		var teller_own: float = 1.0 if honest >= 1.0 - 1e-9 else clampf(teller / (1.0 - honest), 0.0, 1.0)
		if hearing <= 0.000001 or teller_own <= 0.000001:
			# Disbelieved outright (a teller caught lying, a hearing the listener rejects): like
			# a disowned reading, it stays on the ordinary path, where a known lie still counts
			# against its teller. The teller is checked apart from the route too, now that a
			# direct reading keeps them apart (Codex on #756).
			continue
		var d: float = 1.0 - (1.0 - honest) * hearing
		if d <= 0.000001:
			continue
		merged[card.id] = d
		teller_rel[card.id] = teller_own
	if teller_rel.is_empty():
		return listener
	var out: Dictionary = listener.duplicate()
	out["gift_doubt"] = doubts  # the gift's own doubt, before the hearing joined it (SourceDoubt._argued_doubt)
	out["reading_doubt"] = merged
	out["reading_teller_rel"] = teller_rel
	return out

## Where a doubted reading says nothing (its own "alone broken" share from
## _doubted_role_fits), its likelihood is the content's chance alone (q) in every world, not
## the honest branch the kernel applies to the class (err and q by the content's state): each
## reading's share is rescored by its own q / factor, so the whole reading fades toward saying
## nothing, whatever the order of the cards.
static func _said_nothing_at_chance(cc: Dictionary, fits: PackedFloat64Array, parts: Array, err_for: Callable, eff_q: PackedFloat64Array = PackedFloat64Array()) -> PackedFloat64Array:
	if parts.is_empty():
		return fits
	var k: int = int(cc.k)
	var out: PackedFloat64Array = fits
	var copied: bool = false
	for pt in parts:
		var j: int = -1
		for r in range(k):
			if str(cc.reports[r].get("id", "")) == str(pt[0]):
				j = r
				break
		if j < 0:
			continue
		if not copied:
			out = fits.duplicate()
			copied = true
		var card: Dictionary = cc.reports[j]
		var share: PackedFloat64Array = pt[1]
		var e: float = clampf(float(err_for.call(card)), 1e-9, 1.0)
		var q: float = clampf(float(eff_q[j] if eff_q.size() == k else cc.q[j]), Tuning.Workshop.CHANCE_CONTENT_FLOOR, 1.0)
		for x in range(out.size()):
			if share[x] <= 0.0:
				continue
			var st: int = int(cc.states[x * k + j])
			var factor: float = ((1.0 - e) + e * q) if st == 0 else (e * q if st == 1 else q)
			out[x] = maxf(out[x] + share[x] * (q / maxf(factor, 1e-12) - 1.0), 0.0)
	return out

static func _evaluate_posterior_gd(view: Dictionary, case_data: Dictionary, cards: Array, conclusion: Dictionary, listener: Dictionary, own_ids: Array, own: Array, err_for: Callable, cc: Dictionary, oc: Dictionary, team_prior: PackedFloat64Array, fits: PackedFloat64Array, fits_before: PackedFloat64Array) -> Dictionary:
	var nc: int = cc.team.size()
	var ns: int = oc.states
	var own_like = _state_like(view, own, own.map(func(c): return err_for.call(c)), oc.codes)
	var own_w: PackedFloat64Array = oc.get("weights", PackedFloat64Array())
	if own_w.size() == ns:
		for o in range(ns):
			own_like[o] *= own_w[o]
	var test_like = _test_like(view, cc, listener, own_ids)
	var eff_q: PackedFloat64Array = _listener_q_gd(cc, team_prior, fits_before, oc.counts, own_like, test_like, ns)
	var case_like = _class_like_gd(cc, cc.reports.map(func(c): return err_for.call(c)), -1, eff_q)
	# Live role uniqueness is checked per world in Roles.fits, where an evil claimant may
	# bluff; a global "two people claimed one gift" gate would void every world.
	var compatible: bool = true
	var base = PackedFloat64Array()
	var post = PackedFloat64Array()
	base.resize(nc * ns)
	post.resize(nc * ns)
	var counts: PackedFloat64Array = oc.counts
	var team: PackedInt32Array = cc.team
	var move: PackedFloat64Array = cc.move if cc.movement_ok else PackedFloat64Array()
	if not cc.movement_ok:
		move.resize(nc)
		move.fill(0.0)
	for c in range(nc):
		var w0: float = team_prior[team[c]] * fits[c] if compatible else 0.0
		for o in range(ns):
			var k = c * ns + o
			var b: float = counts[k] * w0 * own_like[o]
			base[k] = counts[k] * team_prior[team[c]] * fits_before[c] * own_like[o] if compatible else 0.0
			post[k] = b * case_like[c] * move[c] * test_like[c]
	# A listener holding a theory reads the evidence through it (Theory bias): worlds
	# that fit their theory count for more after the case.
	var bias: Dictionary = listener.get("theory_bias", {})
	if not bias.is_empty():
		var universe: Array = Solver.universe(view)
		var rep_of: PackedInt32Array = cc.rep
		for c in range(nc):
			if Solver.position_holds(view, universe[rep_of[c]], bias.target, bias.position, conclusion.get("at", "")):
				for o in range(ns):
					post[c * ns + o] *= float(bias.factor)
	var b2 = _class_share(cc, base, ns)
	var a2 = _class_share(cc, post, ns)
	var p0 = b2[0] / b2[1] if b2[1] > 0.0 else 0.0
	var p1 = a2[0] / a2[1] if a2[1] > 0.0 else 0.0
	var lr = _odds(p1) / _odds(p0) if p0 > 0.0 and p0 < 1.0 else 1.0
	var result = {"prior": p0, "posterior": p1, "lr": lr, "category": category(lr),
		"impossible": a2[1] <= 0.0}
	result["people"] = _people(view, cc, base, post, ns)
	var test_used: Array = cc.tests.filter(func(f): return _route_credit(view, f, listener, own_ids) > 0.0)
	var joint = _joint(view, cc, oc, own, base, post, ns, err_for, eff_q)
	result["consistent"] = joint.consistent
	result["acceptance"] = joint.acceptance
	result["credence"] = joint.credence
	result["movement"] = cc.movement + test_used.map(func(f): return f.label)
	result["factors"] = cc.factors + test_used
	result["rivals"] = _rivals(view, result.people, conclusion)
	result["theory_fit"] = 1.0
	if capture_worlds:
		captured.append({"worlds": _expand(cc, oc, post), "people": result.people.duplicate(true)})
	if not case_data.get("positions", {}).is_empty() or case_data.get("answers", {}).values().any(func(a): return not a.get("positive", []).is_empty() or not a.get("blocks", []).is_empty() or str(a.get("in_play_role", "")) != "" or str(a.get("false_slot", "")) != ""):
		result["theory_fit"] = _theory_fit(view, case_data, cards, _expand(cc, oc, post), listener.get("knowledge", {}))
	if listener.get("id", "") == "":
		# Only the board's strength label needs it: the reference listener.
		result["pivotal"] = _pivotal(cc, base, ns, err_for, p0, result.category, eff_q)
	return result

## Precompute (evil_mask, conv_mask) for Chronology.evil_index over listener's known-good facts (case 58715).
static func _curse_knowledge_masks(view: Dictionary, knowledge: Dictionary) -> Vector2i:
	var good: Array = knowledge.get("good", [])
	var timed: Array = knowledge.get("timed_good", [])
	if good.is_empty() and timed.is_empty():
		return Vector2i.ZERO
	var chron: Dictionary = view.chronology
	var curse: Dictionary = chron.curse
	var epochs: Dictionary = chron.get("epochs", {})
	var evil_mask := 0
	var conv_mask := 0
	var good_at = knowledge.get("good_epoch", view.alignment_epoch)
	var good_time: int = TimeModel.tick(good_at) if good_at is Dictionary else int(epochs.get(good_at, -1))
	var good_in_curse: bool = good_time >= curse.from and good_time < curse.until
	for person in good:
		var idx: int = TimeModel._person_index(view, person)
		if idx < 0:
			continue
		var bit: int = 1 << idx
		evil_mask |= bit
		if good_in_curse:
			conv_mask |= bit
	for fact in timed:
		var idx: int = TimeModel._person_index(view, fact.person)
		if idx < 0:
			continue
		var bit: int = 1 << idx
		evil_mask |= bit
		var t: int = TimeModel.tick(fact.at) if fact.at is Dictionary else int(epochs.get(fact.at, -1))
		if t >= curse.from and t < curse.until:
			conv_mask |= bit
	return Vector2i(evil_mask, conv_mask)

static func _evaluate_posterior_cs(view: Dictionary, case_data: Dictionary, cards: Array, conclusion: Dictionary, listener: Dictionary, own_ids: Array, own: Array, err_for: Callable, cc: Dictionary, cc_h: int, oc: Dictionary, team_prior: PackedFloat64Array, fits: PackedFloat64Array, fits_before: PackedFloat64Array, broken_parts: Array = [], post_fits_mult: PackedFloat64Array = PackedFloat64Array(), curse_evil_mask: int = 0, curse_conv_mask: int = 0) -> Dictionary:
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var u_key: String = Solver._universe_key(view)
	var universe: Array = Solver.universe(view)
	var u_handle: int = SolverBackend.get_universe_handle(u_key, universe)
	var fallback: PackedInt64Array = SolverBackend.pack_worlds(universe) if u_handle < 0 else PackedInt64Array()

	var k: int = cc.k
	var ko: int = own.size()
	var ns: int = int(oc.states)

	var case_errs := PackedFloat64Array()
	case_errs.resize(k)
	for i in range(k):
		case_errs[i] = float(err_for.call(cc.reports[i]))

	var own_errs := PackedFloat64Array()
	var own_qs := PackedFloat64Array()
	own_errs.resize(ko)
	own_qs.resize(ko)
	for i in range(ko):
		own_errs[i] = float(err_for.call(own[i]))
		own_qs[i] = own_chance_content(view, own[i])

	var flat_own_codes := PackedByteArray()
	if ko > 0:
		if oc.has("_flat_codes"):
			flat_own_codes = oc["_flat_codes"]
		else:
			for code_arr in oc.codes:
				flat_own_codes.append_array(code_arr)

	var tests: Array = cc.tests
	var m_tests: int = tests.size()
	var route_credits := PackedFloat64Array()
	var test_lrs := PackedFloat64Array()
	route_credits.resize(m_tests)
	test_lrs.resize(m_tests)
	var test_used: Array = []
	for j in range(m_tests):
		var rc: float = _route_credit(view, tests[j], listener, own_ids)
		route_credits[j] = rc
		test_lrs[j] = float(tests[j].log2_ratio)
		if rc > 0.0:
			test_used.append(tests[j])

	var bias: Dictionary = listener.get("theory_bias", {})
	var has_bias: bool = not bias.is_empty()
	var bias_t_idx: int = -1
	var bias_pos_code: int = 0
	var bias_conv: bool = false
	var bias_factor: float = 1.0
	if has_bias:
		bias_t_idx = Solver.person_index(view, str(bias.target))
		bias_pos_code = Solver._position_code(str(bias.position))
		var b_ep = view.get("alignment_epoch", "") if str(conclusion.get("at", "")) == "" else conclusion.get("at", "")
		bias_conv = Solver._curse_active_at(view, b_ep)
		bias_factor = float(bias.factor)

	var compute_piv: bool = listener.get("id", "") == ""
	var theory_needed: bool = not case_data.get("positions", {}).is_empty() or case_data.get("answers", {}).values().any(func(a): return not a.get("positive", []).is_empty() or not a.get("blocks", []).is_empty() or str(a.get("in_play_role", "")) != "" or str(a.get("false_slot", "")) != "")
	var need_expand: bool = theory_needed or capture_worlds

	var eval_ints := PackedInt32Array([
		ns,
		ko,
		1 if has_bias else 0,
		bias_t_idx,
		bias_pos_code,
		1 if bias_conv else 0,
		1 if compute_piv else 0,
		1 if need_expand else 0,
		cc.team.size(),
		curse_evil_mask,
		curse_conv_mask,
	])
	var tuning_doubles := PackedFloat64Array([DEFAULT_ERR, LR_WEAK, LR_MODERATE, LR_STRONG, Tuning.Workshop.CHANCE_CONTENT_FLOOR])
	var broken_part_indices := PackedInt32Array()
	var broken_part_shares := PackedFloat64Array()
	if not broken_parts.is_empty():
		var reports_k: Array = cc.reports
		for pt in broken_parts:
			var pt_id: String = str(pt[0])
			var j: int = -1
			for r in range(k):
				if str(reports_k[r].get("id", "")) == pt_id:
					j = r
					break
			if j < 0:
				continue
			broken_part_indices.append(j)
			broken_part_shares.append_array(pt[1])

	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("CaseEval.evaluate_posterior", pack_u)
	var raw: PackedFloat64Array = SolverBackend._bridge().CaseEvalEvaluatePosterior(
		cc_h, u_handle, fallback, eval_ints, tuning_doubles,
		team_prior, fits, fits_before, case_errs, own_errs, own_qs,
		oc.counts, oc.of, flat_own_codes, route_credits, test_lrs, bias_factor,
		oc.get("weights", PackedFloat64Array()),
		broken_part_indices, broken_part_shares, post_fits_mult
	)

	var p: int = 0
	var p0: float = raw[p]; p += 1
	var p1: float = raw[p]; p += 1
	var lr: float = raw[p]; p += 1
	var impossible: bool = raw[p] != 0.0; p += 1
	var consistent: bool = raw[p] != 0.0; p += 1
	var credence: float = raw[p]; p += 1

	var ids: Array = Solver.person_ids(view)
	var n_people: int = ids.size()
	var people_dict: Dictionary = {}
	for j in range(n_people):
		var pr_j: float = raw[p]; p += 1
		var po_j: float = raw[p]; p += 1
		people_dict[ids[j]] = {"prior": pr_j, "posterior": po_j}

	var all_cards: Array = cc.reports + own
	var acceptance: Dictionary = {}
	for j in range(k + ko):
		acceptance[all_cards[j].id] = raw[p]; p += 1

	var piv_count: int = int(raw[p]); p += 1
	var piv_ids: Array = []
	for s in range(piv_count):
		var rep_idx: int = int(raw[p]); p += 1
		piv_ids.append(cc.reports[rep_idx].id)

	var result: Dictionary = {
		"prior": p0,
		"posterior": p1,
		"lr": lr,
		"category": category(lr),
		"impossible": impossible,
		"people": people_dict,
		"consistent": consistent,
		"acceptance": acceptance,
		"credence": credence,
		"movement": cc.movement + test_used.map(func(f): return f.label),
		"factors": cc.factors + test_used,
		"rivals": _rivals(view, people_dict, conclusion),
		"theory_fit": 1.0,
	}
	if need_expand:
		var exp_post: PackedFloat64Array = raw.slice(p, p + universe.size())
		if capture_worlds:
			captured.append({"worlds": exp_post, "people": people_dict.duplicate(true)})
		if theory_needed:
			result["theory_fit"] = _theory_fit(view, case_data, cards, exp_post, listener.get("knowledge", {}))
	if compute_piv:
		result["pivotal"] = piv_ids
	return result

static func _people(view: Dictionary, cc: Dictionary, base: PackedFloat64Array, post: PackedFloat64Array, ns: int) -> Dictionary:
	var ids: Array = Solver.person_ids(view)
	var nt: int = cc.group_bits.size()
	var tb = PackedFloat64Array()
	var ta = PackedFloat64Array()
	tb.resize(nt)
	ta.resize(nt)
	tb.fill(0.0)
	ta.fill(0.0)
	var team: PackedInt32Array = cc.group
	for k in range(base.size()):
		var t: int = team[k / ns]
		tb[t] += base[k]
		ta[t] += post[k]
	var sb = 0.0
	var sa = 0.0
	for t in range(nt):
		sb += tb[t]
		sa += ta[t]
	var teams: Array = cc.group_bits
	var pbs = PackedFloat64Array()
	var pas = PackedFloat64Array()
	pbs.resize(ids.size())
	pas.resize(ids.size())
	pbs.fill(0.0)
	pas.fill(0.0)
	for t in range(nt):
		var evil: int = teams[t]
		var j = 0
		while evil:
			if evil & 1:
				pbs[j] += tb[t]
				pas[j] += ta[t]
			evil >>= 1
			j += 1
	var out = {}
	for j in range(ids.size()):
		var pb: float = pbs[j]
		var pa: float = pas[j]
		out[ids[j]] = {"prior": pb / sb if sb > 0.0 else 0.0, "posterior": pa / sa if sa > 0.0 else 0.0}
	return out

static func _rivals(view: Dictionary, people: Dictionary, conclusion: Dictionary, limit: int = 3) -> Array:
	var ids: Array = people.keys().filter(func(id): return id != conclusion.get("target", conclusion.get("a", "")))
	ids.sort_custom(func(x, y): return people[x].posterior > people[y].posterior)
	return ids.slice(0, limit).map(func(id): return {"id": id, "posterior": people[id].posterior, "shift": people[id].posterior - people[id].prior})

## The player's answers and positions as a theory: the share of the posterior consistent
## with them. 1.0 when the player left everything open.
static func _theory_fit(view: Dictionary, case_data: Dictionary, cards: Array, post: PackedFloat64Array, knowledge: Dictionary = {}) -> float:
	var universe: Array = Solver.universe(view)
	var masks: Array = []
	var has_th_answer: bool = false
	for card in cards:
		var positive: Array = case_data.get("answers", {}).get(card.id, {}).get("positive", [])
		var blocks: Array = case_data.get("answers", {}).get(card.id, {}).get("blocks", [])
		var marked: Array = case_data.get("answers", {}).get(card.id, {}).get("marked", [])
		if Solver.tabled(card) and (not positive.is_empty() or not blocks.is_empty()):
			masks.append(Solver.report_table(view, card, positive, blocks, marked))
		elif card.kind == "town_hall" and str(case_data.get("answers", {}).get(card.id, {}).get("in_play_role", "")) != "":
			has_th_answer = true
	if has_th_answer and view.get("world_options", {}).get("roles", false):
		var live_th: bool = Domain.live(view)
		var th_fit: PackedByteArray = Solver.Roles.fits_table(view, universe, cards, knowledge, case_data.get("answers", {}), live_th)
		if live_th and th_fit.has(0) and cards.any(func(card): return card.kind == "report"):
			var decl_cards: Array = []
			for card in cards:
				var decl: Dictionary = card
				if card.kind == "report":
					decl = card.duplicate()
					decl.kind = "claim"
					decl.data = {}
				decl_cards.append(decl)
			var decl_fit: PackedByteArray = Solver.Roles.fits_table(view, universe, decl_cards, knowledge, case_data.get("answers", {}), true)
			th_fit = th_fit.duplicate()
			for idx_f in range(th_fit.size()):
				if th_fit[idx_f] == 0 and decl_fit[idx_f] != 0:
					th_fit[idx_f] = 1
		masks.append(th_fit)
	var positions: Dictionary = case_data.get("positions", {}).duplicate(true)
	for pcard in cards:
		if pcard.get("kind") == "report" and pcard.get("role", "") == "psychologist" and not case_data.get("reading_challenges", {}).has(pcard.id):
			var pdata_t: Dictionary = pcard.get("data", {}) if pcard.get("data") is Dictionary else {}
			if str(pdata_t.get("mode", "")) == "pair" and pdata_t.get("statements") is Array and pdata_t.statements.size() == 2:
				var pans_t: Dictionary = case_data.get("answers", {}).get(pcard.id, {})
				var fslot_t: String = str(pans_t.get("false_slot", ""))
				var fwhy_t: String = str(pans_t.get("false_reason", ""))
				if fslot_t in ["0", "1"] and fwhy_t in ["lying", "misled"]:
					var st_t: Dictionary = pdata_t.statements[int(fslot_t)]
					var t_src_t: String = str(st_t.get("source", ""))
					if t_src_t != "" and not positions.has(t_src_t):
						positions[t_src_t] = "evil" if fwhy_t == "lying" else "good"
	if masks.is_empty() and positions.is_empty():
		return 1.0
	var fit = 0.0
	var total = 0.0
	for i in range(universe.size()):
		total += post[i]
		if post[i] == 0.0:
			continue
		var ok = true
		for m in masks:
			if m[i] == 0:
				ok = false
				break
		if ok:
			for id in positions:
				if not Solver.position_holds(view, universe[i], id, positions[id], case_data.conclusion.get("at", "")):
					ok = false
					break
		if ok:
			fit += post[i]
	return fit / total if total > 0.0 else 0.0

## Cards the case rests on: removing any one of them would drop the strength category.
static func _pivotal(cc: Dictionary, base: PackedFloat64Array, ns: int, err_for: Callable, p0: float, cat: String, eff_q = null) -> Array:
	if cat in ["none", "contradicts"]:
		return []
	var reports: Array = cc.reports
	if reports.size() < 2:
		return reports.map(func(c): return c.id)
	var errs: Array = reports.map(func(c): return err_for.call(c))
	var out: Array = []
	for skip in range(reports.size()):
		var like = _class_like_gd(cc, errs, skip, eff_q)
		var w = base.duplicate()
		for k in range(w.size()):
			w[k] *= like[k / ns]
		var a = _class_share(cc, w, ns)
		var p1 = a[0] / a[1] if a[1] > 0.0 else 0.0
		var lr = _odds(p1) / _odds(p0) if p0 > 0.0 and p0 < 1.0 else 1.0
		if _rank(category(lr)) < _rank(cat):
			out.append(reports[skip].id)
	return out

static func _rank(cat: String) -> int:
	return ["contradicts", "none", "weak", "moderate", "strong", "damning"].find(cat)

## The case-strength label for the board: the neutral reference listener's category plus a
## one-line reason. Describes the case, not any particular NPC.
static func strength(view: Dictionary, case_data: Dictionary) -> Dictionary:
	return strength_from(evaluate(view, case_data))

## strength() from an evaluation already in hand.
static func strength_from(r: Dictionary) -> Dictionary:
	var reason = ""
	if r.impossible:
		reason = "These cards can't all be true together; something here is false."
	elif r.category in ["weak", "moderate", "strong", "damning"]:
		if r.pivotal.size() == 1:
			reason = "It rests on one card."
		elif r.pivotal.is_empty():
			reason = "Several lines of evidence agree."
		# Several pivotal cards: no reason line. "It rests on N cards together" was cut
		# (Michael, Nov 27, case #136): a Moderate case already draws votes, and needs no excuse.
	return {"category": r.category, "text": category_text(r.category), "reason": reason, "lr": r.lr}
