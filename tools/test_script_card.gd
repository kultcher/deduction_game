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
	var card = ScriptCard.make("The Usual Sinners", "The classic case. A fixed script of fifteen gifts, four minions and one Demon, and the best place to start.", Color("2fb39c"))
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

	var chosen := [0]
	card.chosen.connect(func(): chosen[0] += 1)
	card.pressed.emit()
	_check(chosen[0] == 1, "choosing it says so")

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
	card.queue_free()
	DirAccess.remove_absolute("user://test_script_card.cfg")
	GameSettings._test_settings_path = ""
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
