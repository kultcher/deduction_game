## The script editor's deal choice (Michael, Nov 30, item 1): each role on the script is
## Random, In play or (town roles only) Evil bluff, which sets ScriptDef.forced / forced_bluffs
## (Beadle, #669). Choosing one clears the other.
##   godot --headless --path . --script res://tools/test_script_editor_bluffs.gd
extends SceneTree

const ScriptDef = preload("res://sim/script_def.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _deal(ed, id: String) -> OptionButton:
	return ed.find_child("Deal_" + id, true, false)

func _run() -> void:
	var ed = load("res://ui/script_editor.gd").new()
	root.add_child(ed)
	ed.edit(ScriptDef.default_script())
	await process_frame
	var town_id: String = ed.working.town[0]
	var minion_id: String = ed.working.minions[0]
	var d: OptionButton = _deal(ed, town_id)
	check(d != null and d.item_count == 3 and d.get_item_text(d.selected) == ed.DEAL_RANDOM, "a town role offers Random, In play and Evil bluff, starting Random")
	var dm: OptionButton = _deal(ed, minion_id)
	check(dm != null and dm.item_count == 2, "a minion offers only Random and In play")

	d.select(d.get_item_index(2))
	d.item_selected.emit(d.get_item_index(2))
	await process_frame
	check(town_id in ed.working.forced_bluffs and not town_id in ed.working.forced, "Evil bluff sets it as a forced bluff")
	check(ed.working.check().errors.is_empty(), "the script is still valid (%s)" % str(ed.working.check().errors))
	d = _deal(ed, town_id)
	check(d.get_item_text(d.selected) == ed.DEAL_BLUFF, "the row shows Evil bluff after rebuilding")

	d.select(d.get_item_index(1))
	d.item_selected.emit(d.get_item_index(1))
	await process_frame
	check(town_id in ed.working.forced and not town_id in ed.working.forced_bluffs, "In play replaces the bluff")

	_deal(ed, town_id).item_selected.emit(0)
	await process_frame
	check(not town_id in ed.working.forced and not town_id in ed.working.forced_bluffs, "Random clears both")

	ed.set_deal(town_id, 2)
	var round_trip = ScriptDef.from_dict(ed.working.to_dict())
	check(town_id in round_trip.forced_bluffs, "a forced bluff survives saving the script")
	print("Script editor bluffs: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
