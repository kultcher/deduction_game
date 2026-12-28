## A Night Watch who says they saw the listener out, on a night the listener knows they were home (Michael, Nov 18; one name since Dec 28).
## The listener keeps the report and weighs it as a lie, or a gift that failed: it counts against its watcher, whether or not anything on the
## script can break a gift. A report about somebody else counts for or against them.
## The deal is a real one, with a good Night Watch, on the Default script without the Changeling (whose stolen face would excuse the false word).
## The report is set by hand: a sound Night Watch is never told this, so it's what a broken one, or a bluffer, says. The listener can't tell which.
##   godot --headless --path . --script res://tools/test_nightwatch_false_word.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _script(breaks: bool):
	var sc = ScriptDef.default_script()
	sc.minions = sc.minions.filter(func(r): return r != "changeling" and (breaks or r != "poisoner"))
	if not breaks:
		sc.secrets = sc.secrets.filter(func(b): return b != "delusional")
	sc.forced = sc.forced.filter(func(r): return r != "changeling") + ["nightwatch"]
	return sc


## Day 2: the watch tells a good listener who was home on night 1 of `who` ("me", "other", or "": nobody), seen out or not. Returns how evil the
## listener thinks the watcher and the other are.
func _town(breaks: bool, who: String, out: bool = true) -> Dictionary:
	var f: Dictionary = Seeds.search_deal(func(g):
		var nw = g.w.living_with_role("nightwatch")
		return {"nw": nw} if nw != null and not nw.is_evil() else {}, 7, Seeds.SEEDS_FROM, 30, func(): return _script(breaks))
	if f.is_empty():
		return {}
	var g = f.g
	var w = g.w
	var others: Array = w.living_good().filter(func(n): return n != f.nw)
	var me = others[0]
	var other = others[1]
	w.day = 2
	me.history[w.time_key(1, 3)] = "home:" + me.home_block
	if who != "":
		var named = me if who == "me" else other
		var entry: Dictionary = {"day": 1, "phase": 3, "role": "nightwatch", "shared": true, "data": {"block": named.home_block, "who": named.id, "out": out},
			"text": ("I watched %s: I saw %s out" if out else "I watched %s: I didn't see %s out") % [C.block_name(named.home_block), named.name]}
		f.nw.info_log.append(entry)
		Mind.apply_info(w, me, f.nw, entry, 0.8)
	g._workshop_evaluations.erase(me.id + ":good")
	w.defer_beliefs = false
	Mind.refresh_beliefs(w, me, " (test)")
	var fx: Dictionary = g._workshop_evaluations[me.id + ":good"].proposal.effects
	var plan: Dictionary = g._workshop_plans[me.id + ":good"]
	var held: Array = plan.prepared.view.cards.filter(func(c): return str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "nightwatch" and str(c.get("source", "")) == f.nw.id)
	return {"watcher": float(fx[f.nw.id].posterior), "other": float(fx[other.id].posterior), "held": held.size(), "void": float(SourceDoubt.derive(plan, me.ledger, {}).honest.get("%s:1" % f.nw.id, 0.0))}


func _init() -> void:
	for breaks in [true, false]:
		var on: String = "with a Poisoner and Delusional on the script" if breaks else "with nothing on the script to break a gift"
		var none: Dictionary = _town(breaks, "")
		check(not none.is_empty(), "%s: a deal with a good Night Watch" % on)
		if none.is_empty():
			continue
		var wrong: Dictionary = _town(breaks, "me")
		var saw: Dictionary = _town(breaks, "other")
		var missed: Dictionary = _town(breaks, "other", false)
		print("  watcher %.2f, and %.2f after a false word about me; other %.2f, seen out %.2f, not seen out %.2f" % [none.watcher, wrong.watcher, none.other, saw.other, missed.other])
		check(wrong.held == 1 and wrong.void < 1.0, "%s: the false word is kept and weighed (night's doubt %.2f)" % [on, wrong.void])
		check(wrong.watcher > none.watcher + 0.02, "%s: it counts against its watcher (%.2f to %.2f)" % [on, none.watcher, wrong.watcher])
		check(saw.other > none.other and missed.other < none.other, "%s: a word about somebody else counts against them if seen, for them if not" % on)
	print("Night Watch, a false word: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
