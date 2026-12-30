## Evil doesn't claim a Burden the town can already rule out (Michael, Dec 29; playtest 97629: Greta had claimed Ill-Omened, the player's ward stopped the
## Demon at their door in public, and with one Burden in play Constance still claimed to be Unrequited three days later).
##   - Proof is a stopped attack, a Martyr's save, or being killed by the Demon; a claim that's only disputed can still be contested.
##   - With two in play, the other is still open.
## The town is a real deal, found by its cast. The claims are made by those who hold them; the proof is placed as the game records it.
##   godot --headless --path . --script res://tools/test_burden_ruled_out.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Burdens = preload("res://sim/burdens.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var hold: Array = w.living_good().filter(func(n): return Burdens.holds_known(n, "marked"))
		var evils: Array = w.evil_team().filter(func(n): return str(w.evil_plan.get("bluffs", {}).get(n.id, "")) != "")
		return {"o": hold[0], "e": evils[0]} if not hold.is_empty() and not evils.is_empty() and Burdens.on_script(w, "unrequited") and int(w.case_script.secrets_in_play) == 1 else {}, 10)
	check(not f.is_empty(), "a town with someone Marked, the Unrequited on the script, and one Burden in play (setup only)")
	if not f.is_empty():
		_run(f.g.w, f.o, f.e)
	print("Burden ruled out: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## On how many of 60 occasions evil soul `e` would claim `kind`, each a fresh draw.
func _claims(w, e, kind: String) -> int:
	var hits := 0
	for i in 60:
		w.evil_plan.get("burden_bluffs", {}).erase(e.id)
		hits += int(Burdens.evil_burden_bluff(w, e, kind, "occasion %d" % i))
	w.evil_plan.get("burden_bluffs", {}).erase(e.id)
	return hits


func _run(w, o, e) -> void:
	w.day = 3
	check(_claims(w, e, "unrequited") > 0, "before anyone claims a Burden, it may claim to be Unrequited")
	Burdens.claim(w, o, "marked", true, "test")
	var disputed: int = _claims(w, e, "unrequited")
	check(disputed > 0, "someone unproven says they're Marked: it still may (%d of 60)" % disputed)
	# A stopped attack.
	w.public_event("ward_announced", [o.id], o.id)
	check(_claims(w, e, "unrequited") == 0 and Burdens.ruled_out_by_proof(w, e, "unrequited"), "their word proven, the only Burden is theirs: it doesn't")
	check(not Burdens.could_claim(w, e, "unrequited"), "nor does its plan count on it")
	w.evil_plan["burden_bluffs"] = {e.id: "unrequited"}
	check(Burdens.evil_burden_bluff(w, e, "unrequited", "again"), "one it had already claimed it keeps up")
	w.evil_plan["burden_bluffs"].erase(e.id)
	# Two in play: placed on the script as dealt.
	w.case_script.secrets_in_play = 2
	check(_claims(w, e, "unrequited") == disputed and Burdens.ruled_out_by_proof(w, e, "marked"), "with two in play the other is still open, and only the Mark is ruled out")
	w.case_script.secrets_in_play = 1
	w.public_log.pop_back()
	# Killed by the Demon.
	o.alive = false
	o.death_cause = "demon"
	check(_claims(w, e, "unrequited") == 0, "killed by the Demon, they were telling the truth")
	o.death_cause = "executed"
	check(_claims(w, e, "unrequited") == disputed, "hanged, nobody knows")
	o.alive = true
	o.death_cause = ""
	# A love claimed by someone since proven good is no longer one to contest.
	w.burden_claims.clear()
	w.burden_claims["unrequited"] = [o.id]   # injected: this town's own Burden is the Mark
	w.burden_claims["unrequited:public"] = [o.id]
	var rival: int = range(20).reduce(func(t, d):
		w.day = 3 + d
		return t + _claims(w, e, "unrequited"), 0)
	check(rival > 0, "a love that's only disputed can still be contested (%d)" % rival)
	w.public_event("ward_announced", [o.id], o.id)
	check(range(20).all(func(d):
		w.day = 3 + d
		return _claims(w, e, "unrequited") == 0), "not once its holder is proven good")
