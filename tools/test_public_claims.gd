## Public role claims are public record (Michael, Dec 7, option (a)): every juror heard them, so
## each person's latest public claim is read by the role check on both sides of every case, as
## background, never as the case's own evidence, and never twice when the case cites it too.
## Built by hand on a 7-person town.
##   godot --headless --path . --script res://tools/test_public_claims.gd
extends SceneTree

const CaseEval = preload("res://workshop/case_eval.gd")
const Solver = preload("res://workshop/solver.gd")
const History = preload("res://workshop/live_history.gd")
const PublicEvidence = preload("res://workshop/public_evidence.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _view(events: Array, cards: Array = []) -> Dictionary:
	var people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id.to_upper(), "home": "square", "alive": true})
	return {"people": people, "cards": cards, "evil_count": 2, "alignment_epoch": "Original alignment",
		"timeline": History.from_events(events), "world_options": {"roles": true, "identities": true, "modifiers": []}}

func _case(cards: Array, target: String) -> Dictionary:
	var c: Dictionary = Solver.empty_case()
	c.cards = cards.map(func(x): return x.id)
	c.conclusion = {"type": "evil", "target": target, "at": "Original alignment"}
	return c

func _init() -> void:
	# Only the latest public claim per person is public record; an earlier one stays card-only.
	var evs: Array = PublicEvidence.claim_events([{"day": 1, "who": "b", "role": "seer"}, {"day": 1, "who": "c", "role": "seer"}, {"day": 2, "who": "b", "role": "dowser"}])
	check(evs.size() == 2 and evs[0].data.role == "dowser" and evs[1].data.role == "seer", "each person's latest public claim (%s)" % str(evs.map(func(e): return [e.subjects[0], e.data.role])))

	# Two public Seer claims, b and c: one of them must be lying, and every case knows it.
	var double: Array = PublicEvidence.claim_events([{"day": 1, "who": "b", "role": "seer"}, {"day": 1, "who": "c", "role": "seer"}])
	var plain: Dictionary = CaseEval.evaluate(_view([]), _case([], "b"))
	var known: Dictionary = CaseEval.evaluate(_view(double), _case([], "b"))
	var pb_plain: float = float(plain.people.get("b", {}).get("prior", -1.0))
	var pb_known: float = float(known.people.get("b", {}).get("prior", -1.0))
	check(pb_known > pb_plain + 0.1, "a public double claim raises each claimant's chance of evil with no card cited (%.3f from %.3f)" % [pb_known, pb_plain])
	check(is_equal_approx(float(known.lr), 1.0), "a case citing nothing still proves nothing: the claims are background on both sides (LR %.3f)" % float(known.lr))

	# Citing the same claim adds nothing: it replaces the public one.
	var claim_b: Dictionary = {"id": "cl_b", "fact_id": "cl_b", "kind": "claim", "source": "b", "subject": "b", "role": "seer", "data": {}, "observed_at": {"day": 1, "phase": "evening"}}
	var cited: Dictionary = CaseEval.evaluate(_view(double, [claim_b]), _case([claim_b], "b"))
	check(absf(float(cited.people.b.posterior) - float(known.people.b.posterior)) < 1e-9,
		"citing a public claim doesn't count it twice (%.4f against %.4f)" % [float(cited.people.b.posterior), float(known.people.b.posterior)])
	check(is_equal_approx(float(cited.lr), 1.0) and absf(float(cited.people.b.prior) - float(known.people.b.prior)) < 1e-9,
		"citing a public claim is no evidence: the case's prior and LR are as uncited (LR %.3f; prior %.4f against %.4f; Codex on #814)" % [float(cited.lr), float(cited.people.b.prior), float(known.people.b.prior)])

	# A reading only lines up with a claim when the claim is known (Michael's example): c's
	# Seer reading "one of d, e is the Demon: no" from a public Seer claimant needs no claim card.
	var reading: Dictionary = {"id": "r_c", "fact_id": "r_c", "kind": "report", "source": "c", "role": "seer", "night": 1,
		"data": {"pair": ["d", "e"], "yes": false}, "observed_at": {"day": 1, "phase": "night"}, "subject": "", "subjects": ["d", "e"]}
	var with_public: Dictionary = CaseEval.evaluate(_view(double, [reading]), _case([reading], "b"))
	var with_card: Dictionary = CaseEval.evaluate(_view([], [reading, claim_b, {"id": "cl_c", "fact_id": "cl_c", "kind": "claim", "source": "c", "subject": "c", "role": "seer", "data": {}, "observed_at": {"day": 1, "phase": "evening"}}]),
		_case([reading, claim_b, {"id": "cl_c", "fact_id": "cl_c", "kind": "claim", "source": "c", "subject": "c", "role": "seer", "data": {}, "observed_at": {"day": 1, "phase": "evening"}}], "b"))
	check(absf(float(with_public.people.b.posterior) - float(with_card.people.b.posterior)) < 1e-6,
		"the public claims read as if their cards were cited (%.4f against %.4f)" % [float(with_public.people.b.posterior), float(with_card.people.b.posterior)])

	# A cited reading already says its teller holds the gift (Quill on #814): with the same
	# teller's public claim of that gift beside it, the two are one assertion, never a double
	# claim. c alone claims the Seer and the case cites c's Seer reading: c reads as it does with
	# the reading and c's claim card cited, far from a double claimant.
	var lone: Array = PublicEvidence.claim_events([{"day": 1, "who": "c", "role": "seer"}])
	var claim_c: Dictionary = {"id": "cl_c", "fact_id": "cl_c", "kind": "claim", "source": "c", "subject": "c", "role": "seer", "data": {}, "observed_at": {"day": 1, "phase": "evening"}}
	var own_public: Dictionary = CaseEval.evaluate(_view(lone, [reading]), _case([reading], "c"))
	var own_cited: Dictionary = CaseEval.evaluate(_view([], [reading, claim_c]), _case([reading, claim_c], "c"))
	var pc_public: float = float(own_public.people.c.posterior)
	var pc_cited: float = float(own_cited.people.c.posterior)
	check(absf(pc_public - pc_cited) < 1e-6 and pc_public < pb_known - 0.1,
		"a cited reading and its teller's public claim are one assertion (%.4f against %.4f cited; a double claimant %.4f)" % [pc_public, pc_cited, pb_known])

	# A quoted claim (a Psychologist's false statement) asserts nothing: the public claim stays.
	var quoted_b: Dictionary = claim_b.duplicate()
	quoted_b["quoted"] = true
	var kept: Array = PublicEvidence.claim_cards(_view(double, [quoted_b]), [quoted_b])
	check(kept.size() == 2 and PublicEvidence.claim_cards(_view(double, [claim_b]), [claim_b]).size() == 1,
		"a quoted claim leaves the public claim in place; an asserting one replaces it (%d kept)" % kept.size())

	# A claim is only a claim: never a known role.
	check(not known.has("public_roles") and PublicEvidence.claim_cards(_view(double), []).all(func(c): return c.get("public_claim", false) and c.kind == "claim"),
		"public claims enter as marked claim cards, not known roles")
	_scoped()
	_roles_on()
	_partition()
	print("Public claims: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A presented view turns the role check on (Codex on #814): a case citing no role card (a
## Dowser count, say) still reads a public double claim.
func _roles_on() -> void:
	var double: Array = PublicEvidence.claim_events([{"day": 1, "who": "b", "role": "seer"}, {"day": 1, "who": "c", "role": "seer"}])
	var bare: Dictionary = _view([])
	bare.world_options["roles"] = false
	var plain: Dictionary = CaseEval.evaluate(bare, _case([], "b"))
	var beside: Dictionary = bare.duplicate(true)
	beside["public_claim_events"] = double
	var shown: Dictionary = PublicEvidence.presented(beside)
	var pb: float = float(CaseEval.evaluate(shown, _case([], "b")).people.b.prior)
	check(bool(shown.world_options.roles) and not bool(beside.world_options.roles) and pb > float(plain.people.b.prior) + 0.1,
		"a presented view turns the role check on for its public claims (%.3f from %.3f), leaving the listener's view as it was" % [pb, float(plain.people.b.prior)])

## Scoped to presented cases (Michael, Dec 7: "the intent was just to lower player busywork"):
## a listener's own view carries the town's public claims beside its timeline, never in it, so
## an NPC's own refresh is as before; a presented snapshot and Jury.evaluate's view read them.
func _scoped() -> void:
	var Seeds = load("res://tools/fixture_seeds.gd")
	var Bridge = load("res://game/workshop_bridge.gd")
	var Assess = load("res://workshop/live_assessment.gd")
	var g = null
	for s in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + 10):
		g = Seeds.play_to_meeting(s, 2, 7)
		if g != null and not g.w.public_claims.is_empty():
			break
	check(g != null and not g.w.public_claims.is_empty(), "a game with public claims by the second meeting")
	if g == null or g.w.public_claims.is_empty():
		return
	var in_timeline := func(view: Dictionary) -> int:
		return view.get("timeline", {}).get("events", []).filter(func(e): return str(e.get("kind", "")) == PublicEvidence.PUBLIC_CLAIM).size()
	var n = g.w.living_good()[0]
	var own: Dictionary = Assess.prepare(Bridge.capture(g, [], n.id, "private", n))
	check(in_timeline.call(own.view) == 0 and not own.view.get("public_claim_events", []).is_empty(),
		"a listener's own view carries the public claims beside its timeline, not in it (%d beside)" % own.view.get("public_claim_events", []).size())
	var snap: Dictionary = Bridge.capture(g, [], n.id, "private", n)
	snap["presented"] = true
	var shown: Dictionary = Assess.prepare(snap)
	check(in_timeline.call(shown.view) == own.view.public_claim_events.size(), "a presented snapshot reads them into its timeline")
	var put: Dictionary = PublicEvidence.presented(own.view)
	check(in_timeline.call(put) == own.view.public_claim_events.size() and in_timeline.call(own.view) == 0 and PublicEvidence.presented(put) == put,
		"PublicEvidence.presented reads them for a case put to a juror, leaves the listener's own view alone, and is idempotent")


## The classes split on the baseline's burden rules and the case's separately (Codex on #814):
## a public claim's rule binds the baseline, a cited private claim's only the case. With A's
## claim public and the case citing B's, the case's prior is P(evil | A's claim): exactly the
## posterior of a case citing A's claim card alone.
func _partition() -> void:
	var SD = load("res://sim/script_def.gd")
	var RCons = load("res://workshop/role_constraints.gd")
	var kind: String = ""
	var roles: Array = []
	for k in RCons.BURDEN_CODES:
		roles = load("res://sim/content.gd").GOOD_ROLES.filter(func(r): return not SD.placement_allows(k, r))
		if roles.size() >= 2:
			kind = k
			break
	check(kind != "", "two good roles the deal never gives one burden (%s: %s)" % [kind, roles])
	if kind == "":
		return
	var live := func(events: Array, cards: Array) -> Dictionary:
		var v: Dictionary = _view(events, cards)
		v["live"] = true
		v.world_options["modifiers"] = [kind]
		return v
	var a_pub: Array = PublicEvidence.claim_events([{"day": 1, "who": "a", "role": roles[0]}])
	var cl_a: Dictionary = {"id": "cl_a", "fact_id": "cl_a", "kind": "claim", "source": "a", "subject": "a", "role": roles[0], "data": {}, "observed_at": {"day": 1, "phase": "evening"}}
	var cl_b: Dictionary = {"id": "cl_b2", "fact_id": "cl_b2", "kind": "claim", "source": "b", "subject": "b", "role": roles[1], "data": {}, "observed_at": {"day": 1, "phase": "evening"}}
	var with_public: Dictionary = CaseEval.evaluate(live.call(a_pub, [cl_b]), _case([cl_b], "a"))
	var cited_a: Dictionary = CaseEval.evaluate(live.call([], [cl_a]), _case([cl_a], "a"))
	var pa: float = float(with_public.people.a.prior)
	var qa: float = float(cited_a.people.a.posterior)
	check(absf(pa - qa) < 1e-9, "the baseline reads the public claim's burden rule alone, whatever the case cites (prior %.6f against %.6f)" % [pa, qa])
