## Smarter evil 3.1, Spare the Delusional (Michael, Dec 20; docs/design/smarter_evil.md): evil
## takes a good soul to be Delusional when a shared reading evil knows is false has no other
## explanation (Evil.inferred_delusional), and the Demon's kill spares it
## (KILL_INFERRED_DELUSIONAL). Checks the reasoning steps:
##   - a false shared reading, unexplained: inferred, and the kill part is there;
##   - an unshared one, or a true one: not;
##   - one its own Poisoner broke that night (Evil.note_poisoned), or from the night a claimed
##     Ill-Omened soul was hanged: not;
##   - once a good soul has claimed a burden (the one burden in play is theirs), or the reading's
##     error is explained by a soul who has claimed the Mark: not; an evil soul's bluffed burden
##     claim changes nothing;
##   - an Archivist, while Marked is on the script: not;
##   - a script without the Delusional: not.
##   godot --headless --path . --script res://tools/test_spare_delusional.gd
extends SceneTree

const Evil = preload("res://sim/evil.gd")
const Burdens = preload("res://sim/burdens.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("Spare the Delusional: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A 10-soul deal (setup only) with a good Delusional Seer, a living Demon, a living Minion and at
## least two other living good souls besides.
func _deal() -> Dictionary:
	return FixtureSeeds.search_deal(func(g):
		var w = g.w
		if w.demon() == null or not w.living().any(func(x): return x.is_evil() and x != w.demon()):
			return {}
		for n in w.living_good():
			if n.role == "seer" and n.secret_mod == "delusional" and w.living_good().size() >= 4:
				return {"ok": true, "holder": n.id}
		return {}, 10, FixtureSeeds.SEEDS_FROM, 400)


func _kill_parts(w, id: String) -> Dictionary:
	Evil.choose_kill_target(w)
	for i in range(w.dlog.entries.size() - 1, -1, -1):
		var e: Dictionary = w.dlog.entries[i]
		if e.get("type", "") == "think" and e.get("data", {}).get("topic", "") == "kill_choice":
			return e["data"]["scores"].get(id, {}).get("parts", {})
	return {}


## A Seer reading as the holder's broken gift could give it: a "no" on the Demon and a good soul (a
## false one), or a "no" on two good souls (a true one); or a "yes" on two good souls, false, but
## what a healthy Seer's red herring could give too. Injected into its log rather than waiting for
## the storyteller's draw to give one, so the check doesn't depend on that draw.
func _reading(w, n, kind: String, night: int, shared: bool) -> Dictionary:
	var others: Array = w.living_good().filter(func(x): return x != n).map(func(x): return x.id)
	var pair: Array = [w.demon_id, others[0]] if kind == "false_no" else [others[0], others[1]]
	var e := {"role": "seer", "day": night, "data": {"pair": pair, "yes": kind == "false_yes"},
		"text": "", "shared": shared, "true": kind == "true_no", "why": "delusional"}
	n.info_log.append(e)
	return e


func _run() -> void:
	var found: Dictionary = _deal()
	if found.is_empty():
		check(false, "a deal with a good Delusional Seer, a living Demon and Minion")
		return
	var g = found["g"]
	var w = g.w
	var n = w.by_id[found["holder"]]
	check("delusional" in w.case_script.secrets and int(w.case_script.secrets_in_play) == 1, "the script holds the Delusional, one burden in play")
	check(not Evil.inferred_delusional(w, n), "no readings yet: nothing to infer from")

	var e: Dictionary = _reading(w, n, "true_no", 1, true)
	check(not Evil.inferred_delusional(w, n), "a true shared reading: not taken for Delusional")
	n.info_log.erase(e)
	e = _reading(w, n, "false_yes", 1, true)
	check(not Evil.inferred_delusional(w, n), "a false 'yes': its red herring may explain it (Codex on #1180)")
	n.info_log.erase(e)

	e = _reading(w, n, "false_no", 1, false)
	check(not Evil.inferred_delusional(w, n), "a false reading never shared: evil hasn't heard it")
	e["shared"] = true
	check(Evil.inferred_delusional(w, n), "a false shared reading, nothing else to explain it: taken for Delusional")
	var parts: Dictionary = _kill_parts(w, n.id)
	check(is_equal_approx(float(parts.get("inferred_delusional", 0.0)), Tuning.Evil.KILL_INFERRED_DELUSIONAL), "the Demon's kill spares it: %s" % str(parts))

	# Its own Poisoner broke that night's reading: no inference.
	Evil.note_poisoned(w, n.id)  # tonight, w.day
	e["day"] = w.day
	check(not Evil.inferred_delusional(w, n), "a false reading from a night its own Poisoner poisoned them: explained")
	e["day"] = w.day + 2
	check(Evil.inferred_delusional(w, n), "the poison was another night: still unexplained")

	# A claimed Ill-Omened soul hanged that day: every good gift may have failed that night.
	var omen := {"day": w.day + 2, "kind": "omen_hanged", "subjects": ["x"], "by": "world"}
	w.public_log.append(omen)
	check(not Evil.inferred_delusional(w, n), "a false reading from the night after a claimed Ill-Omened hanging: explained")
	w.public_log.erase(omen)

	# An evil soul's bluffed burden doesn't settle which burden is in play.
	var minion = w.living().filter(func(x): return x.is_evil() and x != w.demon())[0]
	Burdens.claim(w, minion, "marked", true, "test: an evil bluff of the Mark")
	check(Evil.inferred_delusional(w, n), "an evil soul's bluffed Mark explains nothing: still taken for Delusional")

	# A good soul claims the Mark: with one burden in play, that's the burden dealt, so no one is
	# Delusional. In a real deal only the Marked holder claims it; this soul isn't, which the check
	# doesn't need (injected for the test).
	var marked_soul = w.by_id[e["data"]["pair"][1]]
	Burdens.claim(w, marked_soul, "marked", true, "test: the Mark, claimed")
	check(not Evil.inferred_delusional(w, n), "a good soul has claimed the one burden in play: no one is Delusional")
	parts = _kill_parts(w, n.id)
	check(not parts.has("inferred_delusional"), "the spare is gone from the kill choice")

	# With two burdens in play, the claimed Mark explains only an error toward evil with the Marked
	# soul in it; this false "no" leans away from evil. (A script setting; no ready script has two yet.)
	w.case_script.secrets_in_play = 2
	check(Evil.inferred_delusional(w, n), "two burdens in play: a claimed Mark doesn't explain a false 'no'")
	var crowd_m: Array = [marked_soul.id] + w.living_good().filter(func(x): return x != n and x != marked_soul).slice(0, 2).map(func(x): return x.id)
	check(Evil._false_toward_evil(w, {"role": "dowser", "day": 1, "data": {"group": crowd_m, "yes": true, "block": "market"}}), "a Dowser's wrong \"a Minion\" leans toward evil: the Mark could explain it")
	check(not Evil._false_toward_evil(w, e), "a Seer's false 'no' doesn't")
	w.case_script.secrets_in_play = 1

	# A reading true when taken stays true when one it read is turned later (seed 54875: the first
	# Dowser's empty crowd, one of whom the Revenant's curse turned two days on). A bare Magistrate entry, whose gift reads
	# alignment, judged alone; the turning is set by hand, as turn_evil would leave it.
	var FabricationCheck = load("res://sim/fabrication_check.gd")
	var crowd: Array = w.living_good().filter(func(x): return x != n).slice(0, 3)
	var dz := {"role": "magistrate", "day": 1, "phase": 2, "data": {"nominator": crowd[0].id, "nominee": crowd[1].id, "same": true}}
	var tv = crowd[0]
	tv.alignment = "evil"
	tv.turned = true
	tv.turned_day = 2
	check(FabricationCheck.believed_true(w, dz) == 0 and FabricationCheck.believed_true(w, dz, true) == 1, "a soul turned since the reading: false by today's alignment, true as taken")
	# The Dowser reads only Minions, and a soul the curse turned isn't one.
	var dow := {"role": "dowser", "day": 1, "data": {"group": crowd.map(func(x): return x.id), "yes": false, "block": "market"}}
	check(FabricationCheck.believed_true(w, dow) == 1 and FabricationCheck.believed_true(w, dow, true) == 1, "a Dowser's 'no Minion' is true of it either way")
	tv.alignment = "good"
	tv.turned = false
	tv.turned_day = -1
	# Turned at the day-1 hanging, so evil at the next day's nomination, then freed at that day's meeting
	# (Codex on #1180): a Magistrate's "they don't share an alignment" was true as taken.
	var dz1 := {"role": "magistrate", "day": 2, "phase": 2, "data": {"nominator": crowd[0].id, "nominee": crowd[1].id, "same": false}}
	tv.turned_day = 1
	tv.freed_day = 2
	check(FabricationCheck.believed_true(w, dz1, true) == 1, "a soul cursed then freed: evil while the curse held, so the reading was true as taken")
	# A Magistrate reads at the day's nomination, before that day's hanging turned anyone (Codex on #1180).
	tv.turned_day = 2
	tv.freed_day = -1
	check(not FabricationCheck.evil_as_taken(tv, {"role": "magistrate", "day": 2}) and FabricationCheck.evil_as_taken(tv, {"role": "seer", "day": 2}),
		"turned at the day-2 hanging: good at that day's nomination, evil for that night's reading")
	tv.turned_day = -1
	tv.freed_day = -1

	# Day D comes before night D (Codex on #1180): a day reading on day 3 is broken by the night-2
	# poison, not by poison laid on night 3 after it.
	var day_read := {"role": "magistrate", "day": 3, "phase": 1}
	w.evil_plan["poisoned"][n.id] = [3]
	check(not Evil.evil_poisoned_reading(w, n.id, day_read), "a day reading, then that night's poison: not explained by it")
	w.evil_plan["poisoned"][n.id] = [2]
	check(Evil.evil_poisoned_reading(w, n.id, day_read), "a day reading after the night-2 poison: explained")
	w.evil_plan["poisoned"].erase(n.id)

	# A claimed Ill-Omened soul hanged on day 3 can't explain a day reading taken earlier that day.
	var omen3 := {"day": 3, "kind": "omen_hanged", "subjects": ["x"], "by": "world"}
	w.public_log.append(omen3)
	check(not Evil._omen_may_have_broken(w, day_read), "a day reading before that day's omen hanging: not explained")
	check(Evil._omen_may_have_broken(w, {"day": 3}) and Evil._omen_may_have_broken(w, {"day": 4, "phase": 1}), "that night and the next day: explained")
	w.public_log.erase(omen3)

	# Evil's team as it stood when the reading was taken, noted with it (Codex on #1180: a curse
	# lifted by day, a Scion become the Demon): judged by that, not by today's team.
	var snap := {"role": "magistrate", "day": 1, "data": {"nominator": crowd[0].id, "nominee": crowd[1].id, "same": true}}
	w._note_team_then(n, snap)
	var noted: Dictionary = FabricationCheck.team_then(w, n.id, snap)
	check(not noted.is_empty() and noted["evil"].is_empty() and not snap.has("team_then"), "evil notes its team among a reading's subjects as it stood, in its plan, not on the reading: %s" % str(noted))
	crowd[0].alignment = "evil"  # turned or promoted since (set by hand for the check)
	check(FabricationCheck.believed_true(w, snap) == 0 and FabricationCheck.believed_true(w, snap, true, n.id) == 1, "judged as taken by the noted team, not today's")
	crowd[0].alignment = "good"
	var arch := {"role": "archivist", "day": 0, "data": {"pair": [crowd[1].id, crowd[2].id], "role": str(crowd[1].role)}}
	w._note_team_then(n, arch)
	var was_role: String = str(crowd[1].role)
	crowd[1].role = "demon"  # as a Scion's promotion would change it (set by hand)
	check(FabricationCheck.believed_true(w, arch) == 0 and FabricationCheck.believed_true(w, arch, true, n.id) == 1, "an Archivist reading judged by the gifts as they stood")
	crowd[1].role = was_role

	# An Archivist's false reading, with Marked on the script or not (Michael, Dec 22): a Marked soul shown as a
	# Minion would read the same. Placed directly on a good soul: what's checked is the inference alone.
	var ar = w.living_good().filter(func(x): return x != n and x.secret_mod == "")[0]
	var ar_log: Array = ar.info_log
	var scr: Array = w.case_script.secrets.duplicate()
	w.burden_claims.clear()
	ar.info_log = [{"role": "archivist", "day": 0, "data": {"pair": [crowd[1].id, crowd[2].id], "role": "poisoner"}, "text": "", "shared": true}]
	if not ("marked" in w.case_script.secrets):
		w.case_script.secrets.append("marked")
	check(not Evil.inferred_delusional(w, ar), "an Archivist's false reading, Marked on the script: not taken for Delusional")
	w.case_script.secrets.erase("marked")
	check(Evil.inferred_delusional(w, ar), "Marked not on the script: taken for Delusional")
	w.case_script.secrets = scr
	ar.info_log = ar_log

	# A script without the Delusional: nothing to infer (changed for the test).
	w.burden_claims.clear()
	check(Evil.inferred_delusional(w, n), "claims cleared: taken for Delusional again")
	w.case_script.secrets.erase("delusional")
	check(not Evil.inferred_delusional(w, n), "no Delusional on the script: never inferred")
