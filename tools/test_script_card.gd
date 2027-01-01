## A Script Select card (Michael, Dec 26; ui/script_card.gd, ui/fx/lift_card.gd): it lifts and lights for the pointer or
## the keyboard, one that's still to come does neither, and nothing runs while every card is down.
extends SceneTree

const ScriptCard = preload("res://ui/script_card.gd")
const LiftCard = preload("res://ui/fx/lift_card.gd")
const GameSettings = preload("res://ui/game_settings.gd")

var _checks := 0
var _fails := 0

func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails += 1
		print("FAIL: " + msg)

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	GameSettings._test_settings_path = "user://test_script_card.cfg"
	GameSettings.set_reduced_motion(false)
	var card = ScriptCard.new()
	card.setup("The Usual Sinners", "The classic case. A fixed script of fifteen gifts, four minions and one Demon, and the best place to start.", Color("2fb39c"))
	card.size = Vector2(170, 260)
	root.add_child(card)
	await process_frame
	await process_frame
	var lift = card._lift
	_check(not lift.visible and not lift.is_processing() and card.offset_transform_scale == Vector2.ONE, "at rest it lies flat, unlit, with nothing running")
	var fs: int = card._name.get_theme_font_size("font_size")
	_check(card._name.get_theme_font("font").get_string_size(card.title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= 170 * 0.84 + 1.0, "a long name is made to fit")
	var words: Label = card._words
	await process_frame
	_check(words.position.y + words.get_combined_minimum_size().y < card.size.y, "and so are the words under it")

	for way in ["pointer", "keyboard"]:
		if way == "pointer":
			card.mouse_entered.emit()
		else:
			card.grab_focus()
		_check(lift.is_processing(), "%s: it starts up" % way)
		for i in range(4):
			lift._process(LiftCard.UP_SECONDS / 2.0)
		_check(lift.level == 1.0 and lift.visible and card.offset_transform_position.y < 0.0 and card.offset_transform_scale.x > 1.0, "%s: up, and lit" % way)
		var over: Vector2 = card.size * (card.offset_transform_scale - Vector2.ONE) / 2.0
		_check(over.x <= ScriptCard.ROOM.x and over.y - card.offset_transform_position.y <= ScriptCard.ROOM.y, "%s: it stays within the room it asks for" % way)
		if way == "pointer":
			card.mouse_exited.emit()
		else:
			card.release_focus()
		for i in range(4):
			lift._process(LiftCard.DOWN_SECONDS / 2.0)
		_check(lift.level == 0.0 and not lift.visible and not lift.is_processing() and not card.offset_transform_enabled, "%s: down again, and nothing runs" % way)

	GameSettings.set_reduced_motion(true)
	card.mouse_entered.emit()
	_check(lift.visible and not lift.is_processing() and not card.offset_transform_enabled, "reduced motion: lit at once, without moving")
	card.hide()
	_check(not lift.visible, "hiding its screen puts it down")
	card.show()
	GameSettings.set_reduced_motion(false)

	card.enabled = false
	card.mouse_entered.emit()
	_check(card.disabled and card.focus_mode == Control.FOCUS_NONE, "a script still to come can't be chosen or focused")
	_check(not lift.visible and lift._want == 0.0, "and doesn't lift or light")
	# The ribbon ("Recommended"): on and off at any time, on the card at its smallest, clear of the name.
	card.enabled = true
	card.size = Vector2(160, 240)
	_check(not card._ribbon.visible and not card._ribbon_words.visible, "no ribbon until it's given one")
	card.badge = "Recommended"
	await process_frame
	var tag := Rect2(card._ribbon.position, card._ribbon.size)
	_check(card._ribbon.visible and card._ribbon_words.text == "Recommended", "a ribbon when it is")
	_check(tag.position.x > 0.0 and tag.end.x < 160.0 and card._ribbon_words.get_combined_minimum_size().x <= tag.size.x, "it fits the smallest card (%s)" % tag)
	_check(tag.end.y < card._name.position.y and -tag.position.y < ScriptCard.ROOM.y, "clear of the name, and within the card's room above")
	card.badge = ""
	_check(not card._ribbon.visible and not card._ribbon_words.visible, "and it comes off again")
	# The foot (Michael, Dec 26): town sizes and role counts, on the smallest card and a large one.
	var counts := [["15 gifts", "good"], ["4 burdens", "secret"], ["4 minions", "evil"], ["1 demon", "evil"]]
	for wide in [160.0, 330.0]:
		card.size = Vector2(wide, wide * 1.5)
		card.foot = {"sizes": "Townsfolk: 7 or 10", "roles": counts}
		await process_frame
		var said := []
		var inside := true
		for row in card._foot_rows:
			inside = inside and row.y + row.size * 0.3 < card.size.y - 8.0
			for part in row.parts:
				said.append(part[0])
				inside = inside and part[2] >= 8.0 and part[2] + ScriptCard._wide(words.get_theme_font("font"), part[0], row.size) <= wide - 8.0
		_check(said == ["Townsfolk: 7 or 10", "Possible roles:", "15 gifts", "4 burdens", "4 minions", "1 demon"], "%d: the lines in order, no count broken (%s)" % [wide, said])
		_check(inside, "%d: all of it within the card" % wide)
		_check(card._words.position.y + card._words.get_combined_minimum_size().y <= card._foot_top, "%d: the description stops above it" % wide)
		var starts: float = card._foot_top
		card.foot = {"sizes": "Townsfolk: 7 or 10", "note": "Possible roles: up to you"}
		_check(card._foot_rows.size() == 2 and card._foot_top == starts, "%d: a note in place of the counts, starting level with the others" % wide)
		card.foot = {}
		_check(card._foot_rows.is_empty(), "%d: and none" % wide)
	card.queue_free()
	DirAccess.remove_absolute("user://test_script_card.cfg")
	GameSettings._test_settings_path = ""
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
