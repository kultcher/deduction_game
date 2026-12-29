## A heard reading the listener may know is false (SourceDoubt.reading_false_share, Beadle's
## "readings proven false"; Michael, Dec 6), through the sim's LieGuilt.reading_false and the
## game's hook. A good listener X hears A's first-night Archivist reading "one of X and Y is a
## Minion" where Y died to the Demon: X knows it is good, and a Demon victim is good in 95% of
## worlds, so the reading is all but proven false; the honest share is the judge's own broken
## branch for A. The same reading naming X and the soul X suspects most isn't proven.
##   godot --headless --path . --script res://tools/test_reading_false.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const DemonCandidates = preload("res://workshop/demon_candidates.gd")
const Social = preload("res://sim/social.gd")
const Mind = preload("res://sim/mind.gd")
const LieGuilt = preload("res://sim/lie_guilt.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Caches = preload("res://workshop/caches.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Shared = preload("res://workshop/shared_ledger.gd")
const Ownership = preload("res://game/workshop_ownership.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	_main()
	_seer_checks()
	_warden_check()
	print("Reading false: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _main() -> void:
	# The second day's meeting: a good listener X, a Demon victim Y, a living teller A with no
	# gift claimed (so the reading claims no second gift), and a living stranger Z.
	# The control names the soul the listener most suspects of being a Minion (suspected, less its
	# chance of being the Demon), whom a reading naming a Minion may well be right about. Held evil
	# but likelier the Demon, a reading calling them a Minion is rightly all but proven false (seed
	# 100003 on #963: Merrin at 0.55, 0.71 the Demon, 0.98 false as the Poisoner; seed 100002: Jory
	# at 0.27, 0.94 false as the Changeling). The Seer checks search their own case (_seer_checks),
	# so a change to one choice doesn't move the other (Michael, Dec 12, on #963).
	var found: Dictionary = _case(func(x, m) -> float: return maxf(0.0, Mind.susp(x, m.id) - float(DemonCandidates.demon_chances_of_npc(x).get(m.id, 0.0))))
	check(not found.is_empty(), "found a listener, a Demon victim, a teller with no gift claimed, and a suspect")
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	var x = w.by_id[found.x]
	var a = w.by_id[found.a]
	var entry: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [x.id, found.y], "role": found.role}, "text": "test"}
	var stranger: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [x.id, found.z], "role": found.role}, "text": "test"}
	Mind.flush_beliefs(w)
	# Before it's told: the card is built from the entry.
	var pre: Dictionary = LieGuilt.reading_false(w, x, a.id, entry)
	check(not pre.is_empty() and float(pre.p_false) >= 0.9, "naming me and the Demon's victim: all but proven false (%s)" % [pre])
	check(not pre.is_empty() and float(pre.honest_share) > 0.0 and float(pre.honest_share) < 1.0, "an honest share remains: a broken gift, or the victim Marked (%s)" % [pre])
	var open: Dictionary = LieGuilt.reading_false(w, x, a.id, stranger)
	check(not open.is_empty() and float(open.p_false) < 0.9, "naming me and the one I suspect most: not proven (%s)" % [open])
	# A Martyr's "evil" needs its target hanged (Beadle, on #771): one naming the living
	# listener is false by the gift's own rule.
	var martyr: Dictionary = {"day": 1, "phase": 3, "role": "martyr", "data": {"target": x.id, "evil": true}}
	var m_res: Dictionary = LieGuilt.reading_false(w, x, a.id, martyr)
	check(not m_res.is_empty() and float(m_res.p_false) >= 0.9, "a Martyr's \"evil\" naming me, alive: proven false (%s)" % [m_res])
	# A Rumormonger's named secret is checked by the report table, not the role check (Codex on
	# #771): naming me with a secret I know I don't hold is mostly false, not certainly true.
	var secret: String = "delusional" if x.secret_mod != "delusional" else "unrequited"
	var rumour: Dictionary = {"day": 0, "phase": 3, "role": "rumormonger", "data": {"pair": [x.id, found.y], "secret": secret}}
	var r_res: Dictionary = LieGuilt.reading_false(w, x, a.id, rumour)
	check(not r_res.is_empty() and float(r_res.p_false) > 0.3, "a Rumormonger's secret I know I don't hold, on me and another: its content is checked (%s)" % [r_res])
	# A reading observed inside a fallen Ill-Omened window carries its claimants, as
	# LiveAssessment marks the plan's own (Codex on #771): poison can only add an honest
	# explanation, never make the reading more surely false.
	var xplan: Dictionary = g._workshop_plans.get(x.id + ":good", {})
	var had_omens: bool = xplan.prepared.view.has("omen_windows")
	var saved_omens = xplan.prepared.view.get("omen_windows")
	xplan.prepared.view["omen_windows"] = [{"claimant": found.z, "from": 3, "until": 7}]
	xplan.reading_false.clear()
	var o_res: Dictionary = LieGuilt.reading_false(w, x, a.id, entry)
	check(not o_res.is_empty() and float(o_res.p_false) <= float(pre.p_false) + 1e-6, "inside an Ill-Omened window: judged, and no more surely false (%s against %s)" % [o_res, pre])
	if had_omens:
		xplan.prepared.view["omen_windows"] = saved_omens
	else:
		xplan.prepared.view.erase("omen_windows")
	xplan.reading_false.clear()
	# The plan's earlier source doubt about the teller is already folded into a built reading's
	# weight, as into the plan's own (Codex on #771): a stale doubt the refresh has since lifted
	# leaves the reading as it would be without one, not inflated past whole.
	var in_l: Dictionary = xplan.input.listener
	var had_sd: bool = in_l.has("source_doubt")
	var saved_sd = in_l.get("source_doubt")
	in_l["source_doubt"] = (in_l.get("source_doubt", {}) as Dictionary).duplicate()
	in_l.source_doubt[a.id + ":*"] = 0.8
	xplan.reading_false.clear()
	var stale: Dictionary = LieGuilt.reading_false(w, x, a.id, entry)
	if had_sd:
		in_l["source_doubt"] = saved_sd
	else:
		in_l.erase("source_doubt")
	xplan.reading_false.clear()
	check(not stale.is_empty() and absf(float(stale.honest_share) - float(pre.honest_share)) < 1e-6 and absf(float(stale.p_false) - float(pre.p_false)) < 1e-6,
		"a stale doubt about the teller, since lifted, leaves a built reading as it was (%s against %s)" % [stale, pre])
	# The base rate (Michael, Dec 6: the evidence lift, #778): the same content's false chance
	# with nothing but the setup. Naming me and the Demon's victim, the evidence lifts it well
	# past the base rate (a Seer's yes on me and a living soul, which nothing has lifted, is in
	# _seer_checks).
	check(pre.has("p_false_prior") and float(pre.p_false_prior) > 0.0 and float(pre.p_false_prior) < float(pre.p_false) and _lift(pre) >= 3.0,
		"naming me and the Demon's victim: well past the base rate (prior %.3f, lift %.1f)" % [float(pre.get("p_false_prior", -1.0)), _lift(pre)])
	# The blank listener knows only itself (Codex on #782): no one else known good (a Martyr's
	# save is evidence), no learned trust.
	var learned: Dictionary = {"id": x.id, "npc_trust": {a.id: 0.9}, "suspicion": {a.id: 0.8}, "knowledge": {"self": x.id, "good": [x.id, found.z], "own_role": "clerk", "evil": [{"person": a.id}]}}
	var bl: Dictionary = SourceDoubt._blank_listener(learned)
	check(bl.knowledge.good == [x.id] and not bl.has("npc_trust") and not bl.has("suspicion") and not bl.knowledge.has("evil") and bl.knowledge.own_role == "clerk",
		"the base rate's listener knows only itself (%s)" % [bl])
	# The base rate's view keeps no public evidence: no cards, deaths, events, or a Revenant's
	# curse in the chronology, which would pin a role in every world (Codex on #782).
	var cursed: Dictionary = xplan.prepared.view.duplicate()
	cursed["chronology"] = {"curse": {"revenant": found.y}}
	var bv: Dictionary = SourceDoubt._blank_view(cursed)
	check(bv.cards.is_empty() and bv.timeline.deaths.is_empty() and bv.chronology.is_empty() and bv.people.all(func(p): return p.get("alive", true)),
		"the base rate's view holds nothing that happened (cards %d, deaths %d, chronology %s)" % [bv.cards.size(), bv.timeline.deaths.size(), bv.chronology])
	# A plan whose worlds have no identities yet (nobody has told it a reading that names a
	# Demon): a Seer reading built for it opens them, so "the Demon is in the pair" isn't false in
	# every world (Beadle on #782).
	var nw: Dictionary = {"day": 0, "phase": 3, "role": "nightwatch", "data": {"block": "square", "who": x.id, "out": true}}
	check(LieGuilt.reading_false(w, x, a.id, nw).is_empty(), "a Night Watch list stays on the sighting path")
	# Told: the plan's own copy, and the judge's own number for the teller.
	Social._deliver(w, a, x, {"kind": "reading", "entry": entry, "about": "", "from": a.id, "key": "reading:0:archivist:test"})
	Mind.flush_beliefs(w)
	var post: Dictionary = LieGuilt.reading_false(w, x, a.id, entry)
	# p_false only: hearing the reading may change the listener's trust in its teller, and so
	# the weight its copy is heard at (Beadle, on #771); the honest share is checked against
	# the judge below.
	check(not post.is_empty() and absf(float(post.p_false) - float(pre.p_false)) < 0.05,
		"heard, the plan's copy agrees with the built card on p_false (%s against %s)" % [post, pre])
	var plan: Dictionary = g._workshop_plans.get(x.id + ":good", {})
	# The listener's judge as its belief refresh asks it: source doubt applied, from the
	# refresh's independent suspicion baseline.
	var bundle: Dictionary = SourceDoubt.derive(plan, x.ledger, x.workshop_state.get("manual_source_doubt", {}))
	var adjusted: Dictionary = Shared._doubt_adjusted(plan, Ownership._candidate_outside(x, x.workshop_state), bundle.pre_eval, bundle.full, bundle.get("honest", {}), bundle.get("dishonest", null))
	Caches.clear_all()
	var judged: float = float(CaseEval.evaluate(adjusted.view, plan.prepared.case, adjusted.listener).get("people", {}).get(a.id, {}).get("posterior", -1.0))
	var guilt: float = float(post.get("p_false", 0.0)) * (1.0 - float(post.get("honest_share", 1.0)))
	# The honest share is the judge's own: 1 - honest_share is its posterior that the teller is
	# evil, so guilt is that posterior times p_false, on any deal (Quill, #781: a deal where the
	# teller is suspect for other reasons too keeps p_false below 1).
	check(absf(guilt - float(post.get("p_false", 0.0)) * judged) < 0.02, "guilt is the listener's own judge of the teller, times p_false (%.3f against %.3f x %.3f)" % [guilt, judged, float(post.get("p_false", 0.0))])
	check(LieGuilt.reading_false(w, x, a.id, entry) == post, "asked again, the cached answer")
	# The plan keeps a pair sorted (Solver.semantic_key): the same reading told with its pair the
	# other way round is the plan's copy, not a second card vouching for the first (Quill, #781).
	var flipped: Dictionary = entry.duplicate(true)
	flipped.data.pair = [entry.data.pair[1], entry.data.pair[0]]
	var f_res: Dictionary = LieGuilt.reading_false(w, x, a.id, flipped)
	check(not f_res.is_empty() and absf(float(f_res.p_false) - float(post.p_false)) < 1e-6, "the pair either way round is the same reading (%s against %s)" % [f_res, post])
	# An honest doubt about that night's reading (argued poisoned or misled; the refresh's
	# reading_doubt) reaches the helper as it reaches the judge (Codex on #771): with it, guilt
	# still matches the listener's judge of the teller.
	var card: Dictionary = adjusted.view.cards.filter(func(c): return str(c.get("kind", "")) == "report" and str(c.get("source", "")) == a.id and str(c.get("role", "")) == "archivist")[0]
	var doubted: Dictionary = adjusted.listener.duplicate(true)
	doubted["reading_doubt"] = doubted.get("reading_doubt", {}).duplicate()
	doubted.reading_doubt[card.id] = 0.8
	var with_doubt: Dictionary = SourceDoubt.reading_false_share(adjusted.view, card, doubted)
	Caches.clear_all()
	var j_doubt: float = float(CaseEval.evaluate(adjusted.view, plan.prepared.case, doubted).get("people", {}).get(a.id, {}).get("posterior", -1.0))
	var g_doubt: float = float(with_doubt.get("p_false", 0.0)) * (1.0 - float(with_doubt.get("honest_share", 1.0)))
	check(not with_doubt.is_empty() and with_doubt != post and absf(g_doubt - float(with_doubt.get("p_false", 0.0)) * j_doubt) < 0.02,
		"with an honest doubt about its night, guilt still matches the judge (%.3f against %.3f; %s)" % [g_doubt, j_doubt, with_doubt])
	# No judge attached (a bare simulation): nothing to score with.
	var saved: Callable = w.workshop_reading_false
	w.workshop_reading_false = Callable()
	check(LieGuilt.reading_false(w, x, a.id, entry).is_empty(), "without a judge attached: {}")
	w.workshop_reading_false = saved
	print("reading false (seed %d): %s tells %s that one of %s and %s is the %s: %s; naming %s instead: %s; judge %.3f" % [found.seed, a.id, x.id, x.id, found.y, found.role, post, found.z, open, judged])


## The odds the evidence moved a reading's false chance by, from its base rate.
func _lift(r: Dictionary) -> float:
	var p: float = clampf(float(r.get("p_false", 0.0)), 1e-6, 1.0 - 1e-6)
	var q: float = clampf(float(r.get("p_false_prior", 1.0)), 1e-6, 1.0 - 1e-6)
	return (p / (1.0 - p)) / (q / (1.0 - q))


## The second day's meeting: a good listener X, a Demon victim Y, a living teller A with no gift
## claimed (so the reading claims no second one), and the living soul Z that `score` rates highest
## for X (at least 0.2), other than A. {} if no seed has one.
func _case(score: Callable) -> Dictionary:
	return Seeds.search(2, func(g):
		var w = g.w
		var ys: Array = w.npcs.filter(func(m): return not m.alive and m.death_cause == "demon")
		var minions: Array = w.npcs.filter(func(m): return m.is_evil() and m.id != w.demon_id)
		if ys.is_empty() or minions.is_empty():
			return {}
		var goods: Array = w.living_good()
		goods.sort_custom(func(a, b): return a.id < b.id)
		for x in goods:
			var plan: Dictionary = g._workshop_plans.get(x.id + ":good", {})
			if plan.is_empty() or not plan.get("ready", false):
				continue
			# No gift the listener has heard it claim or read: the reading claims no second one.
			var claimed: Array = plan.prepared.view.cards.filter(func(c): return str(c.get("kind", "")) in ["claim", "report"]).map(func(c): return str(c.get("source", "")))
			var cands: Array = w.npcs.filter(func(m): return m.alive and m != x and Mind.susp(x, m.id) < 0.35 and m.role != "archivist" and not m.id in claimed)
			cands.sort_custom(func(a, b): return a.id < b.id)
			var others: Array = w.npcs.filter(func(m): return m.alive and m != x and not cands.slice(0, 1).has(m))
			others.sort_custom(func(a, b): return score.call(x, a) > score.call(x, b) or (score.call(x, a) == score.call(x, b) and a.id < b.id))
			if not cands.is_empty() and not others.is_empty() and score.call(x, others[0]) >= 0.2:
				return {"x": x.id, "y": ys[0].id, "a": cands[0].id, "z": others[0].id, "role": minions[0].role}
		return {})


## A Seer's yes: its own case, naming the soul the listener likeliest holds the Demon, whom a yes
## may well be right about.
func _seer_checks() -> void:
	var found: Dictionary = _case(func(x, m) -> float: return float(DemonCandidates.demon_chances_of_npc(x).get(m.id, 0.0)))
	check(not found.is_empty(), "Seer case: a listener, a Demon victim, a teller with no gift claimed, and a Demon suspect")
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	var x = w.by_id[found.x]
	var a = w.by_id[found.a]
	Mind.flush_beliefs(w)
	var xplan: Dictionary = g._workshop_plans.get(x.id + ":good", {})
	xplan.get("reading_false", {}).clear()
	print("Seer case (seed %d): %s tells %s; the Demon's victim %s; the Demon suspect %s" % [found.seed, a.id, x.id, found.y, found.z])
	# A Seer's "yes" on me and the Demon's victim: the Demon is in neither, so it's false,
	# whoever might be the Red Herring; that stays an honest explanation (Codex on #771).
	var seer: Dictionary = {"day": 0, "phase": 3, "role": "seer", "data": {"pair": [x.id, found.y], "yes": true}}
	var s_res: Dictionary = LieGuilt.reading_false(w, x, a.id, seer)
	check(not s_res.is_empty() and float(s_res.p_false) >= 0.9, "a Seer's yes on me and the Demon's victim: all but proven false, a Red Herring or no (%s)" % [s_res])
	# A yes on me and a living soul, nothing has lifted it past the base rate.
	var seer_open: Dictionary = {"day": 0, "phase": 3, "role": "seer", "data": {"pair": [x.id, found.z], "yes": true}}
	var so_res: Dictionary = LieGuilt.reading_false(w, x, a.id, seer_open)
	check(so_res.has("p_false_prior") and _lift(so_res) < 3.0, "a Seer's yes on me and a living soul: about the base rate (p_false %.3f, prior %.3f, lift %.1f)" % [float(so_res.get("p_false", -1.0)), float(so_res.get("p_false_prior", -1.0)), _lift(so_res)])
	var opts_saved: Dictionary = xplan.prepared.view.world_options.duplicate()
	xplan.prepared.view.world_options["identities"] = false
	xplan.get("reading_false", {}).clear()
	var no_id: Dictionary = LieGuilt.reading_false(w, x, a.id, seer_open)
	xplan.prepared.view["world_options"] = opts_saved
	xplan.get("reading_false", {}).clear()
	check(not no_id.is_empty() and float(no_id.p_false) < 0.99 and no_id.has("p_false_prior") and float(no_id.p_false_prior) < 0.99,
		"a Seer's yes heard before any reading named a Demon: its worlds have one to find (%s)" % [no_id])
	var bare: Dictionary = xplan.prepared.view.duplicate()
	bare["world_options"] = xplan.prepared.view.world_options.duplicate()
	bare.world_options["identities"] = false
	bare["cards"] = [{"id": "sx", "kind": "report", "source": a.id, "role": "seer", "data": {"pair": [x.id, found.z], "yes": true}, "observed_at": {"day": 0, "phase": "night"}}]
	check(SourceDoubt.reading_false_share(bare, bare.cards[0], xplan.prepared.listener).is_empty(), "with no identities in the view, a Seer reading is unscored, never proven false")


## A Warden's guard walks to its target's home (Codex on #771): a built report places it there, so a good
## Warden guarding me remains a fair explanation. Its own case, with a teller the listener doesn't suspect: in the
## case above, the teller came to be the Demon, whom the listener's own readings pointed at, and little honest
## share was left for any claim of theirs (seed 100000, Dec 23).
func _warden_check() -> void:
	var found: Dictionary = Seeds.search(2, func(g):
		var w = g.w
		if not "warden" in w.case_script.town:
			return {}
		for x in w.living_good():
			var plan: Dictionary = g._workshop_plans.get(x.id + ":good", {})
			if plan.is_empty() or not plan.get("ready", false):
				continue
			var claimed: Array = plan.prepared.view.cards.filter(func(c): return str(c.get("kind", "")) in ["claim", "report"]).map(func(c): return str(c.get("source", "")))
			for a in w.npcs:
				# Nor one known to have stayed in on the night of the guard: a Warden walks to whom it guards, so
				# no honest teller would be left (seed 100002: the listener watched its neighbour's door).
				var stayed_in: bool = plan.prepared.view.cards.any(func(c): return str(c.get("kind", "")) == "alibi" and str(c.get("subject", "")) == a.id and int(c.get("night", -1)) == 1)
				if a.alive and a != x and not a.id in claimed and not stayed_in and Mind.susp(x, a.id) < 0.05:
					return {"x": x.id, "a": a.id}
		return {})
	check(not found.is_empty(), "found a listener and an unclaimed teller it doesn't suspect")
	if found.is_empty():
		return
	var w = found.g.w
	Mind.flush_beliefs(w)
	var guard: Dictionary = {"day": 1, "phase": 3, "role": "warden", "data": {"target": found.x, "saved": false}}
	var g_res: Dictionary = LieGuilt.reading_false(w, w.by_id[found.x], found.a, guard)
	check(not g_res.is_empty() and float(g_res.honest_share) > 0.05, "a Warden's guard of me, built from its entry, keeps its honest teller (%s)" % [g_res])
