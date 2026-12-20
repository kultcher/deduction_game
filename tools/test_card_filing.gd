## The conversation's card tag being set down and filed away (Michael, Dec 20; ui/fx/card_filing.gd):
##   - the tag lands with a shadow and a quick settle;
##   - when the line moves on, a copy flies to the Case board button and the tag hides;
##   - the conversation closing files a card still showing;
##   - reduced motion: the copy fades where it is.
##   godot --headless --path . --script res://tools/test_card_filing.gd
extends SceneTree

const CardFiling = preload("res://ui/fx/card_filing.gd")

var _checks = 0
var _fails = 0

func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout

func _ghosts(view) -> Array:
	return view._flight_layer.get_children() if view._flight_layer != null else []

func _run() -> void:
	# The arc: from the card, to the button.
	var a := Vector2(0, 0)
	var b := Vector2(100, -40)
	var c := Vector2(200, 0)
	_check(CardFiling.pose_at(a, b, c, 0.0) == a and CardFiling.pose_at(a, b, c, 1.0) == c, "the flight starts at the card and ends at the button")

	# Any deal will do: the card is one from its board, filed beside a line as GameBoard._facts
	# emits {"k": "card"} with it.
	var scene = load("res://ui/main.tscn").instantiate()
	root.add_child(scene)
	scene.show_script_at_start = false
	scene.seed_box.value = 25923
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	var g = scene.g
	var view = scene.conversation_view
	var n = g.w.npcs[0]
	var real: Dictionary = g.board.filter(func(card): return card.get("kind", "") != "deduction")[0]
	view.set_reduced_motion(false)
	view.visible = true
	view.begin(n.id, n.name)
	view.consume([{"k": "speech", "speaker": n.id, "text": "That I will tell you."}, {"k": "card", "n": int(real.n)}])
	view.reveal_all()
	_check(view.card_tag.visible and view.card_tag.get_node("Shadow") != null, "the card lands with a shadow under it")
	_check(view.card_tag.scale.x > 1.01, "it settles from a touch larger (%.2f)" % view.card_tag.scale.x)
	await _wait(0.4)
	_check(is_equal_approx(view.card_tag.scale.x, 1.0) and view.card_tag.modulate.a > 0.99, "and is set down")

	# The line moves on: the card flies to the Case board button.
	var target: Control = scene.case_board_button
	_check(target != null and view.file_target.call() == target, "the flight's target is the Case board button")
	var start: Vector2 = view.card_tag.get_global_transform() * (view.card_tag.size / 2.0)
	var goal: Vector2 = target.get_global_rect().get_center()
	view.consume([{"k": "speech", "speaker": n.id, "text": "Nothing more."}])
	_check(not view.card_tag.visible and _ghosts(view).size() == 1, "the next line files it: the tag hides and a copy takes off")
	var ghost: Control = _ghosts(view)[0]
	_check(ghost.find_child("Number", true, false).text == "#%d" % int(real.n), "the copy is the same card (#%d)" % int(real.n))
	await _wait(0.4)
	if is_instance_valid(ghost):
		var mid: Vector2 = ghost.position + ghost.size / 2.0
		_check(mid.distance_to(goal) < start.distance_to(goal) * 0.8 and ghost.scale.x < 0.9, "partway, it's nearer the button and smaller")
	else:
		_check(false, "partway, the copy is still flying")
	await _wait(0.6)
	_check(_ghosts(view).is_empty(), "and it's gone once it arrives")

	# The conversation closing files a card still showing.
	view.consume([{"k": "speech", "speaker": n.id, "text": "One more thing."}, {"k": "card", "n": int(real.n)}])
	view.reveal_all()
	view.visible = false
	_check(not view.card_tag.visible and _ghosts(view).size() == 1, "closing the conversation files the card showing")
	await _wait(1.0)

	# Reduced motion: it fades where it is.
	view.visible = true
	view.set_reduced_motion(true)
	view.consume([{"k": "speech", "speaker": n.id, "text": "Again."}, {"k": "card", "n": int(real.n)}])
	view.reveal_all()
	_check(is_equal_approx(view.card_tag.scale.x, 1.0), "reduced motion: no settle")
	view.consume([{"k": "speech", "speaker": n.id, "text": "Done."}])
	var still: Control = _ghosts(view)[0]
	var at: Vector2 = still.position
	await _wait(0.1)
	_check(is_instance_valid(still) and still.position == at and still.modulate.a < 1.0, "reduced motion: the copy fades where it is")
	await _wait(0.3)
	_check(_ghosts(view).is_empty(), "and is gone")
	print("Card filing: %d checks, %d failures" % [_checks, _fails])
	quit(1 if _fails else 0)
