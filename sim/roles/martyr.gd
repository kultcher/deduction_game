## Martyr role definition and simulation hooks.
##
## The rework (docs/design/martyr_rework.md; Michael, Nov 22 and 28): once per case, at the end
## of a meeting, once a hanging is decided, the Martyr may publicly declare. If the condemned is
## good, the Martyr hangs instead and both are proven good; poison or Delusion makes it fail.
## The declaration itself is sim/martyr_declare.gd; this file keeps the save at the gallows.
## (The old secret choice, made at night, is retired, with #412's bluff of it.)
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "martyr"
	display_name = "Martyr"
	align = "good"
	kind = "protect"
	tags = ["protection", "execution"]
	desc = "Once per case, at a meeting's end, may publicly declare and offer to die in place of the condemned. If the condemned is good, the Martyr is executed instead. Can't declare for a nomination they voted for."
	shape = "NIGHT_EVENT"
	produces_readings = true
	marked_registers = true
	evening_or_night = true
	min_gift_day = 1
	proves_itself = true


func gift_live_tonight(w, _n) -> bool:
	return w.day >= 1 # poison lasts through tomorrow's hanging


func implicated(d: Dictionary) -> Array:
	return [d["target"]] if d.get("evil", false) else []


## Its only reading is a failed declaration ({target, evil}, sim/martyr_declare.gd): the
## condemned it declared for was still hanged, so evil, or the gift failed. It clears no one.
func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	return "%s: evil" % nm.call(d.get("target", ""))


func on_substitute_execution(w, mart, saved, res: Dictionary, mind) -> void:
	mart.alive = false
	mart.death_day = w.day
	mart.death_cause = "martyr"
	mart.loc = "dead"
	mart.gift_used = true
	# The Martyr's hanging counts as the day's execution, for the Gravedigger and the Sexton
	# alike (Michael, playtest 73881, note 7).
	w.executed_today = mart.id
	w.executions.append({
		"day": w.day,
		"id": mart.id,
		"saved": saved.id,
		"martyr": true,
		"nominator": res.get("by", ""),
		"yes": res.get("yes", []),
		"player_yes": res.get("player_yes", false),
		"player_nominated": res.get("by", "") == "player",
	})
	w.public_event("martyr", [mart.id, saved.id], mart.id)
	w.meeting["martyr"] = {"martyr": mart.id, "saved": saved.id}
	w.dlog.add("martyr", mart.id, saved.id, {}, "%s (Martyr) dies in %s's place at the gallows. Both proven good." % [mart.name, saved.name])
	for real in w.living():
		var l = real.shadow if real.is_evil() else real
		if l == null:
			continue
		for pid in [mart.id, saved.id]:
			if pid != l.id:
				l.cleared[pid] = true
		mind.ledger_hear(w, l, "martyr:%d" % w.day, [], 1.0, [], {"kind": "martyr", "day": w.day})
	w._check_parity()


## Evil's Martyr bluff is the declaration itself (sim/martyr_declare.gd): no made-up readings
## before it.
func generate_bluff_reading(_w, _n, _plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	return {}


func bluff_alternatives(_w, _n, _plan: Dictionary, _s: String, _mate, _entry: Dictionary) -> Array:
	return []
