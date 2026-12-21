## The profile's "Their claims" and "About them" tabs list each card as its own bulleted entry
## (ui/profile_panel.gd; playtest 73956, Michael, Dec 21).
##   godot --headless --path . --script res://tools/test_profile_entries.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const ProfilePanel = preload("res://ui/profile_panel.gd")
const CaseState = preload("res://ui/case_state.gd")
const CardModel = preload("res://game/card_model.gd")

var _checks: int = 0
var _fails: int = 0

func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# Any deal: a morning's waiting puts the people you saw on your board.
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(11, 7)
	for _i in range(3):
		if g.state == "day":
			g.command("wait")
	var subject: String = ""
	var count: int = 0
	for n in g.w.npcs:
		var k: int = g.board.filter(func(c): return not c.get("deleted", false) and c.get("source", "") != n.id and n.id in CardModel.about(c)).size()
		if k > count:
			count = k
			subject = n.id
	_check(subject != "", "the board holds cards about someone")
	if subject == "":
		_finish()
		return
	var panel = ProfilePanel.new()
	root.add_child(panel)
	panel.setup(g, CaseState.new())
	panel.tab = 2
	panel.show_person(subject)
	await process_frame
	var text: String = panel.body.get_parsed_text()
	var bullets: int = text.count("• ")
	_check(bullets == count, "About them: one bullet per card (%d bullets, %d cards)" % [bullets, count])
	_check(text.find("• ") > text.find("What's been said or seen"), "the heading has no bullet; the entries under it do")
	panel.tab = 1
	panel.show_person(subject)
	await process_frame
	var said: Array = g.board.filter(func(c): return not c.get("deleted", false) and c.get("kind", "") != "deduction" and \
		(c.get("source", "") == subject or c.get("via", "") == subject or c.get("learned", []).any(func(d): return d.get("via", "") == subject)))
	_check(panel.body.get_parsed_text().count("• ") == said.size(), "Their claims: one bullet per card (%d)" % said.size())
	panel.queue_free()
	_finish()

func _finish() -> void:
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
