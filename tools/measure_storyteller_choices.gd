## How many setup choices the Storyteller gets per case (Storyteller Phase 2; Michael, Dec 6:
## "setup choices don't all lean: use thresholds or percentages, sized by how many setup
## choices actually come up on average"). Deals cases the sweep's way (dynamic scripts) and
## counts Storyteller.setup_choices for each: one per good holder of a role whose first-night
## information the Storyteller chooses. Deals only; plays nothing.
##
##   $GODOT --headless --path . --script res://tools/measure_storyteller_choices.gd -- \
##       --npcs 10 --from 100000 --count 300
extends SceneTree

const Game = preload("res://game/game.gd")
const ScriptBuilder = preload("res://sim/script_builder.gd")
const Storyteller = preload("res://sim/storyteller.gd")


func _init() -> void:
	var args: Dictionary = {}
	var a: PackedStringArray = OS.get_cmdline_user_args()
	for i in a.size():
		if a[i].begins_with("--") and i + 1 < a.size():
			args[a[i].trim_prefix("--")] = a[i + 1]
	var npcs: int = int(args.get("npcs", "10"))
	var from: int = int(args.get("from", "100000"))
	var count: int = int(args.get("count", "300"))
	var hist: Dictionary = {}
	var by_role: Dictionary = {}
	var total: int = 0
	for seed_v in range(from, from + count):
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(seed_v, npcs, ScriptBuilder.dynamic({"seed": seed_v, "name": "Sweep #%d" % seed_v}))
		var ch: Array = Storyteller.setup_choices(g.w)
		hist[ch.size()] = int(hist.get(ch.size(), 0)) + 1
		total += ch.size()
		for c in ch:
			by_role[c.role] = int(by_role.get(c.role, 0)) + 1
	print("Storyteller setup choices, %d NPCs, %d dynamic deals from seed %d" % [npcs, count, from])
	print("mean per case: %.2f" % (float(total) / maxf(1.0, float(count))))
	var keys: Array = hist.keys()
	keys.sort()
	for k in keys:
		print("  %d choices: %d cases (%.1f%%)" % [k, hist[k], 100.0 * hist[k] / count])
	var roles: Array = by_role.keys()
	roles.sort()
	for r in roles:
		print("  %s: in %.1f%% of cases" % [r, 100.0 * by_role[r] / count])
	quit(0)
