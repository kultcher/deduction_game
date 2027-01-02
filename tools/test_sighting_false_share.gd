## SourceDoubt.sighting_false_share: a heard sighting the listener's own knowledge contradicts,
## split by why an honest teller might have told it (Beadle's "caught lying about others" beside
## "lied about me"; Michael, Dec 12). The listener saw Y on one block on a night; an evil member's
## made-up sighting puts Y on another block that night.
##   godot --headless --path . --script res://tools/test_sighting_false_share.gd
## The deal and the listener's own sighting are real (searched for, tools/fixture_seeds.gd). The
## made-up sighting is added to the listener's view by hand: an evil member can invent one of
## anyone in play (Evil.fake_night_sighting), but which person and block it picks is the plan's,
## and the check needs one naming the person the listener saw, elsewhere.
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const C = preload("res://sim/content.gd")
const Caches = preload("res://workshop/caches.gd")
const LieGuilt = preload("res://sim/lie_guilt.gd")

const VOUCH_FROM := 100119

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	# The judge's own helper on chosen numbers: the acting layer (Michael, Dec 15 and 16) changes the
	# listener's suspicion that feeds these priors, and has its own checks.
	preload("res://workshop/connections.gd").acting_layer = false
	_main()
	_vouch()
	print("Sighting false share: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## Whether the listener has heard `who` claim a gift that walks at night, which would explain being in two places.
static func _claims_a_walk(plan: Dictionary, who: String) -> bool:
	return plan.prepared.view.cards.any(func(c): return str(c.get("kind", "")) == "claim" and str(c.get("source", "")) == who and bool(C.ROLES.get(str(c.get("role", "")), {}).get("night_walk", false)))


func _main() -> void:
	# A good listener holding its own sighting of a living good Y, and a living evil member to lie.
	var found: Dictionary = Seeds.search(2, func(g):
		var w = g.w
		for n in w.living_good():
			var plan: Dictionary = g._workshop_plans.get(n.id + ":good", {})
			if plan.is_empty() or not plan.get("ready", false):
				continue
			for c in plan.prepared.view.cards:
				if str(c.get("kind", "")) != "sighting" or str(c.get("source", "")) != n.id or bool(c.get("quoted", false)) or c.has("relay_source"):
					continue
				var who: String = str(c.get("subjects", [c.get("subject", "")])[0])
				var y = w.by_id.get(who)
				var block: String = str(c.get("block", ""))
				# Off Y's own block: seen leaving home, Y could have gone on to wherever the lie puts it, so
				# nothing would need a stolen face to explain it (#1238; the vouch below asks the same).
				if y == null or not y.alive or y.is_evil() or block == "" or block == str(y.home_block) or _claims_a_walk(plan, who):
					continue
				var liars: Array = w.evil_team().filter(func(m): return m.alive and m.id != who and m.id != n.id)
				if liars.is_empty():
					continue
				return {"listener": n.id, "who": who, "block": block, "night": int(c.get("night", -1)), "liar": liars[0].id}
		return {})
	check(not found.is_empty(), "found a listener holding its own sighting of a good soul, and an evil member to lie")
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	var n = w.by_id[found.listener]
	Mind.flush_beliefs(w)
	var plan: Dictionary = g._workshop_plans.get(n.id + ":good", {})
	var other: String = ""
	for b in C.BLOCKS:
		if str(b) != found.block and str(b) != str(w.by_id[found.who].home_block):
			other = str(b)
			break
	var lie: Dictionary = {"id": "test_lie", "kind": "sighting", "source": found.liar, "subject": found.who, "subjects": [found.who],
		"block": other, "night": found.night, "observed_at": {"day": found.night, "phase": "night"}, "hearing_weight": 1.0}
	var view: Dictionary = plan.prepared.view.duplicate()
	view["cards"] = plan.prepared.view.cards.duplicate() + [lie]
	var listener: Dictionary = plan.prepared.listener
	var known: Dictionary = {"kind": "seen", "who": found.who, "block": found.block}
	var label: String = "seed %d: %s saw %s on %s on night %d; %s says %s" % [found.seed, n.id, found.who, found.block, found.night, found.liar, other]
	var r: Dictionary = SourceDoubt.sighting_false_share(view, lie, listener, known)
	print("%s: %s" % [label, r])
	check(not r.is_empty() and ["p_false", "honest_share", "face_share", "walker_share", "mistake_share"].all(func(k): return r.has(k)), "%s: scored, with every share" % label)
	if r.is_empty():
		return
	check(absf(float(r.p_false) - 0.998) < 1e-9, "%s: false but for the listener's own error (%.3f)" % [label, float(r.p_false)])
	check(float(r.face_share) >= 0.0 and float(r.face_share) <= float(r.honest_share) and absf(float(r.mistake_share) - (float(r.honest_share) - float(r.face_share))) < 1e-9,
		"%s: the stolen face is part of the honest share, and the rest is the teller's mistake (%s)" % [label, r])
	check(float(r.walker_share) == 0.0, "%s: no gift claimed that walks past both places" % label)
	# With no Changeling on the script, no stolen face explains it.
	var no_face: Dictionary = view.duplicate()
	no_face["script_minions"] = view.get("script_minions", []).filter(func(x): return x != "changeling")
	Caches.clear_all()
	var r0: Dictionary = SourceDoubt.sighting_false_share(no_face, lie, listener, known)
	check(not r0.is_empty() and float(r0.face_share) == 0.0, "%s: no Changeling on the script, no stolen face (%s)" % [label, r0])
	if "changeling" in view.get("script_minions", []):
		check(float(r.face_share) > 0.0, "%s: with a Changeling on the script, a stolen face explains part of it (%.3f)" % [label, float(r.face_share)])
	# Y's claimed Lamplighter round passes both blocks: no catch (Michael, Dec 12).
	var lamp: Dictionary = view.duplicate()
	lamp["cards"] = view.cards.duplicate() + [{"id": "test_lamp", "kind": "claim", "source": found.who, "role": "lamplighter"}]
	Caches.clear_all()
	var rl: Dictionary = SourceDoubt.sighting_false_share(lamp, lie, listener, known)
	check(not rl.is_empty() and float(rl.walker_share) == 1.0, "%s: Y claims the Lamplighter: it may have walked past both (%s)" % [label, rl])
	# Not contradicted: the same block, or a fact about someone else.
	check(SourceDoubt.sighting_false_share(view, lie, listener, {"kind": "seen", "who": found.who, "block": other}).is_empty(), "%s: seen where the teller says, nothing to score" % label)
	check(SourceDoubt.sighting_false_share(view, lie, listener, {"kind": "home"}).is_empty(), "%s: a sighting of someone else isn't one of the listener at home" % label)
	check(SourceDoubt.sighting_false_share(view, lie, listener, {"kind": "nonsense"}).is_empty(), "%s: an unknown kind of fact, nothing" % label)
	# Through the game's hook, as behaviour asks it (LieGuilt.reading_false, Beadle's "caught lying
	# about others"): the card is built into the listener's own plan, its source doubt applied.
	Caches.clear_all()
	var entry: Dictionary = {"kind": "sighting", "day": found.night, "block": other, "who": found.who, "known": known}
	var hooked: Dictionary = LieGuilt.reading_false(w, n, found.liar, entry)
	print("%s, through the hook: %s" % [label, hooked])
	check(not hooked.is_empty() and hooked.has("walker_share") and hooked.has("face_share") and float(hooked.p_false) > 0.99 and float(hooked.honest_share) < 0.5,
		"%s: through the hook, scored from the listener's own plan (%s)" % [label, hooked])
	var hooked_home: Dictionary = LieGuilt.reading_false(w, n, found.liar, {"kind": "sighting", "day": found.night, "block": other})
	check(hooked_home.is_empty() or not hooked_home.has("walker_share"), "%s: without a known fact, the hook asks the old question (a sighting of the listener)" % label)


## A vouch (Beadle's; Michael, Dec 12): an evil member says Y was home on a night the listener saw
## Y out, off Y's own block. Made up by hand, as the sighting above: an evil member can vouch for
## anyone (a made-up alibi), but whom and when is its plan's.
func _vouch() -> void:
	# An uncommon sight: once the Dowser changed (#1771), one town in the first 150 had it. So the search starts at that one, and plays only towns dealt a
	# good soul whose gift walks. If play moves it, widen the search to find another.
	var walks := func(g) -> bool: return g.w.npcs.any(func(m): return not m.is_evil() and bool(C.ROLES.get(str(m.role), {}).get("night_walk", false)))
	var found: Dictionary = Seeds.search(2, func(g):
		var w = g.w
		for n in w.living_good():
			var plan: Dictionary = g._workshop_plans.get(n.id + ":good", {})
			if plan.is_empty() or not plan.get("ready", false):
				continue
			for c in plan.prepared.view.cards:
				if str(c.get("kind", "")) != "sighting" or str(c.get("source", "")) != n.id or bool(c.get("quoted", false)) or c.has("relay_source"):
					continue
				var who: String = str(c.get("subjects", [c.get("subject", "")])[0])
				var y = w.by_id.get(who)
				var block: String = str(c.get("block", ""))
				if y == null or not y.alive or y.is_evil() or block == "" or block == str(y.home_block):
					continue
				# A soul whose gift takes it out at night: a glimpse of a good soul with no such gift is
				# best read as the Changeling's face (good souls don't walk unless a gift or burden sends
				# them), which leaves the vouch honest. A found deal moved with #1224's trust cut onto one
				# (face share 0.34); main's had a Night Watch.
				# On a night it works (no gift walks before the first: a Warden or Confessor has none on night 0).
				if not bool(C.ROLES.get(str(y.role), {}).get("night_walk", false)) or int(c.get("night", -1)) < 1:
					continue
				var liars: Array = w.evil_team().filter(func(m): return m.alive and m.id != who and m.id != n.id)
				# One the listener isn't already sure is evil, so there's trust left to lose.
				liars = liars.filter(func(m): return float(SourceDoubt._honest_and_face(plan.prepared.view, plan.prepared.listener, m.id).get("honest_share", 0.0)) > 0.01)
				if liars.is_empty() or _claims_a_walk(plan, who):
					continue
				return {"listener": n.id, "who": who, "block": block, "night": int(c.get("night", -1)), "liar": liars[0].id, "home": str(y.home_block)}
		return {}, 7, VOUCH_FROM, 60, null, walks)
	check(not found.is_empty(), "vouch: found a listener that saw a good soul out off its own block, and an evil member to vouch")
	if found.is_empty():
		return
	var w = found.g.w
	var n = w.by_id[found.listener]
	Mind.flush_beliefs(w)
	var plan: Dictionary = found.g._workshop_plans.get(n.id + ":good", {})
	var vouch: Dictionary = {"id": "test_vouch", "kind": "alibi", "source": found.liar, "subject": found.who, "subjects": [found.who],
		"block": found.home, "night": found.night, "observed_at": {"day": found.night, "phase": "night"}, "hearing_weight": 1.0}
	var view: Dictionary = plan.prepared.view.duplicate()
	view["cards"] = plan.prepared.view.cards.duplicate() + [vouch]
	var known: Dictionary = {"kind": "seen", "who": found.who, "block": found.block}
	var label: String = "seed %d: %s saw %s on %s on night %d; %s says they were home (%s)" % [found.seed, n.id, found.who, found.block, found.night, found.liar, found.home]
	Caches.clear_all()
	var before: Dictionary = SourceDoubt._honest_and_face(plan.prepared.view, plan.prepared.listener, found.liar)
	Caches.clear_all()
	var r: Dictionary = SourceDoubt.sighting_false_share(view, vouch, plan.prepared.listener, known)
	print("%s: %s" % [label, r])
	check(not r.is_empty() and float(r.walker_share) == 0.0 and float(r.face_share) <= float(r.honest_share),
		"%s: scored, no walker (%s)" % [label, r])
	# The liar loses by it, however trusted they were: the listener's own glimpse stays out of how
	# often a liar would tell this story (LiveActivity._disproved_vouches; Michael, Dec 22). Counted
	# in, this pair went from 0.80 to 0.83. Asked as a share of the trust there was, not a fixed drop: a
	# found deal's teller may have little left to lose (0.047 to 0.011, once the Storyteller chose whom a
	# rumour names, Dec 27).
	check(not before.is_empty() and float(r.honest_share) < float(before.honest_share) * 0.9,
		"%s: a disproved vouch lowers trust in its teller (%.3f to %.3f)" % [label, float(before.get("honest_share", -1.0)), float(r.get("honest_share", -1.0))])
	# The vouch is contested by its teller (Codex on #993): in a world where they're evil it may be
	# invented. Checked on the movement model itself: how far a vouch then moves its teller depends on
	# the deal (on main at 6d1a2f22, between x0.6 and x700 on the evil odds over eight such pairs in
	# seeds 100000-100039), so a size asked of whichever deal the search finds broke when play moved (#1238).
	Caches.clear_all()
	var ids: Array = view.people.map(func(p): return str(p.id))
	var f: Array = preload("res://workshop/live_activity.gd").factors(view, view.cards, {})
	check(not f.is_empty() and f[0].get("contests", []).any(func(ct): return int(ct.person) == ids.find(found.who) and ids.find(found.liar) in ct.sighters),
		"%s: the vouch is contested by its teller" % label)
	if "changeling" in view.get("script_minions", []):
		check(float(r.face_share) > 0.0, "%s: with a Changeling on the script, part of the honest share is the glimpse being its face (%.4f)" % [label, float(r.face_share)])
	check(SourceDoubt.sighting_false_share(view, vouch, plan.prepared.listener, {"kind": "seen", "who": found.who, "block": found.home}).is_empty(),
		"%s: seen on Y's own block (leaving home), the vouch isn't contradicted" % label)
	Caches.clear_all()
	var hooked: Dictionary = LieGuilt.reading_false(w, n, found.liar, {"kind": "alibi", "day": found.night, "who": found.who, "home": true, "known": known})
	print("%s, through the hook: %s" % [label, hooked])
	check(not hooked.is_empty() and hooked.has("face_share") and float(hooked.walker_share) == 0.0, "%s: through the hook, scored from the listener's own plan (%s)" % [label, hooked])
