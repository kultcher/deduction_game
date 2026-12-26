## The Registrar and claims (docs/roles/registrar.md; Michael, Dec 26):
##   - an honest one checks a claim it has heard to a listed role, public or told to it in private, before anyone it merely suspects; the claimant
##     it suspects most first, and nobody twice;
##   - a bluffer asked to check evil's scapegoat says "no" when they claim a listed role, even with a Minion listed. A "yes" would back the claim.
## The deal is found by cast alone. Claims, suspicion and both registers are set here.
##   godot --headless --path . --script res://tools/test_registrar_claims.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run()
	print("Registrar claims: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _run() -> void:
	var script := func():
		var sc = ScriptDef.default_script()
		if not "registrar" in sc.town:
			sc.town.append("registrar")
		sc.forced = ["registrar", "seer"]
		return sc
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var n = g.w.living_with_role("registrar")
		var s = g.w.living_with_role("seer")
		return {} if n == null or s == null or n.is_evil() or s.is_evil() else {"n": n, "s": s}, 10, FixtureSeeds.SEEDS_FROM, 60, script)
	check(not f.is_empty(), "a good Registrar and a good Seer (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var n = f.n
	var s = f.s
	var rdef = C.role_def("registrar")
	w.day = 1
	w.phase = C.NIGHT
	n.registrar_roles = ["seer", "clerk", "scion"]
	var others: Array = w.living().filter(func(m): return not m in [n, s])
	for m in w.npcs:
		n.suspicion[m.id] = 0.1
		n.known_claims.erase(m.id)
	n.suspicion[others[0].id] = 0.9
	n.traits["insight"] = 0.9
	check(rdef.pick_targets(w, n, Mind) == others[0].id, "with no claim heard, it checks whom it suspects")
	n.known_claims[s.id] = {"role": "seer", "readings": []}   # told in private
	check(rdef.pick_targets(w, n, Mind) == s.id, "a listed role claimed to it in private comes first")
	n.known_claims.erase(s.id)
	FixtureSeeds.inject_claim(s, "seer")
	check(rdef.pick_targets(w, n, Mind) == s.id, "and so does one claimed before the town")
	var liar = w.evil_team()[0]
	n.known_claims[liar.id] = {"role": "clerk", "readings": []}
	n.suspicion[liar.id] = 0.6
	check(rdef.pick_targets(w, n, Mind) == liar.id, "of two, the one it suspects more")
	n.info_log.append({"role": "registrar", "day": 1, "data": {"roles": n.registrar_roles, "target": liar.id, "yes": true}, "text": "test", "shared": false, "true": true})
	check(rdef.pick_targets(w, n, Mind) == s.id, "and nobody twice")
	n.known_claims[others[0].id] = {"role": "warden", "readings": []}
	check(rdef.pick_targets(w, n, Mind) == s.id, "a claim that isn't on its register doesn't count")
	# Evil's, asked about the scapegoat.
	var plan: Dictionary = w.evil_plan
	plan["registrar_bluff_roles_" + liar.id] = ["seer", "clerk", "scion"]
	var framed: Dictionary = rdef.generate_bluff_reading(w, liar, plan, s.id, null, [s.id])
	check(framed.entry.data.target == s.id and not framed.entry.data.yes, "a bluffer asked about a scapegoat who claims a listed role says no: %s" % framed.why)
	s.claim_public = false
	s.claimed_role = ""
	framed = rdef.generate_bluff_reading(w, liar, plan, s.id, null, [s.id])
	check(framed.entry.data.yes, "one who has claimed nothing it still frames with the Minion listed")
