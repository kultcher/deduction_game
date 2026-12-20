## The More menu rework (Michael, Dec 20):
##   - Settings asks about every skippable question, so a "Don't show again" can be undone;
##   - the Diabologue's contents page offers the tutorial again.
##   godot --headless --path . --script res://tools/test_more_menu.gd
extends SceneTree

const SettingsPanel = preload("res://ui/settings_panel.gd")
const GameSettings = preload("res://ui/game_settings.gd")
const TalkConfirm = preload("res://ui/talk_confirm.gd")
const TravelConfirm = preload("res://ui/travel_confirm.gd")
const FieldManual = preload("res://ui/wiki/field_manual.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## A stand-in for the game screen: the case in play and its "Don't ask again this case".
class _Host extends Control:
	var g = null
	var daily_guess_off_for = null

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var host := Control.new()
	host.size = Vector2(1600, 900)
	root.add_child(host)
	await process_frame
	var test_cfg := "user://test_more_menu.cfg"
	GameSettings._test_settings_path = test_cfg
	var was_talk: bool = TalkConfirm.skip_confirm()
	var was_travel: bool = TravelConfirm.skip_confirm()
	TalkConfirm.set_skip_confirm(true)   # as if "Don't show again" had been ticked
	TravelConfirm.set_skip_confirm(false)
	var panel = SettingsPanel.open(host)
	await process_frame
	var talk: CheckBox = panel.find_child("AskTalk", true, false)
	var travel: CheckBox = panel.find_child("AskTravel", true, false)
	var guess: CheckBox = panel.find_child("AskSuspicions", true, false)
	check(talk != null and travel != null and guess != null and panel.find_child("ReducedMotion", true, false) != null, "Settings has reduced motion and the three questions")
	check(not talk.button_pressed and travel.button_pressed and guess.button_pressed, "each shows whether it's asked now")
	talk.button_pressed = true
	check(not TalkConfirm.skip_confirm(), "ticking it brings back a question turned off with \"Don't show again\"")
	guess.button_pressed = false
	check(not GameSettings.ask_suspicions(), "and the suspicions question can be turned off for good")
	guess.button_pressed = true
	panel.hide()
	# "Don't ask again this case" shows unticked here, and ticking it asks again (Codex on #1138).
	var game_host = _Host.new()
	game_host.size = Vector2(1600, 900)
	root.add_child(game_host)
	game_host.g = RefCounted.new()
	game_host.daily_guess_off_for = game_host.g
	var p2 = SettingsPanel.open(game_host)
	await process_frame
	var guess2: CheckBox = p2.find_child("AskSuspicions", true, false)
	check(not guess2.button_pressed, "turned off for this case, the suspicions box shows unticked")
	guess2.button_pressed = true
	check(game_host.daily_guess_off_for == null and GameSettings.ask_suspicions(), "and ticking it asks again this case")
	p2.hide()
	game_host.queue_free()
	TalkConfirm.set_skip_confirm(was_talk)
	TravelConfirm.set_skip_confirm(was_travel)
	GameSettings._test_settings_path = ""
	if FileAccess.file_exists(test_cfg):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_cfg))

	# The Diabologue's contents page: Replay tutorial (it was in More).
	var started := [0]
	FieldManual.open(host, [], "", false, func(): started[0] += 1)
	await process_frame
	var manual = host.get_node_or_null("FieldManual")
	var button: Button = manual.find_child("ReplayTutorial", true, false) if manual != null else null
	check(button != null and button.is_visible_in_tree(), "the contents page offers Replay tutorial")
	if button != null:
		button.pressed.emit()
		await process_frame
		await process_frame
	check(started[0] == 1 and (manual == null or not is_instance_valid(manual) or manual.is_queued_for_deletion()), "which closes the Diabologue and starts it")
	FieldManual.open(host, [], "", false)
	await process_frame
	var plain = host.get_node_or_null("FieldManual")
	check(plain != null and plain.find_child("ReplayTutorial", true, false) == null, "with no way to start it, there's no button")
	host.queue_free()
	await process_frame
	print("More menu: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
