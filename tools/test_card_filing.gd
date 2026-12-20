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
	# The path (Michael, Dec 20): out to the right, a tight turn up early, then a long, nearly
	# straight run to the button up and to the left.
	var from := Vector2(900, 700)
	var to := Vector2(400, 40)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var path: Array = CardFiling.flight_path(from, to, rng)
	_check(CardFiling.pose_at(path, 0.0) == from and CardFiling.pose_at(path, 1.0).distance_to(to) < 0.01, "the flight starts at the card and ends at the button")
	var early: Vector2 = CardFiling.pose_at(path, 0.2)
	_check(early.x > from.x, "it swings out to the right first (%.0f px)" % (early.x - from.x))
	var side := func(p: Vector2) -> float:
		return absf((to - from).normalized().orthogonal().dot(p - from))
	var off_early: float = maxf(side.call(CardFiling.pose_at(path, 0.15)), side.call(CardFiling.pose_at(path, 0.3)))
	var off_late: float = maxf(side.call(CardFiling.pose_at(path, 0.8)), side.call(CardFiling.pose_at(path, 0.9)))
	_check(off_early > 2.5 * off_late, "the bend comes early and the run in is nearly straight (%.0f px off the line early, %.0f late)" % [off_early, off_late])
	var paths: Array = []
	for i in 6:
		paths.append(CardFiling.flight_path(from, to, rng))
	var distinct := {}
	var widest := 0.0
	for p in paths:
		distinct[str(CardFiling.pose_at(p, 0.25).round())] = true
		widest = maxf(widest, CardFiling.pose_at(p, 0.2).x - from.x)
	_check(distinct.size() == 6, "no two flights take quite the same path")
	_check(widest < from.distance_to(to) * 0.45, "and none swings wild (%.0f px at most)" % widest)
	var fan0: Array = CardFiling.flight_path(from, to, rng, 0)
	var fan2: Array = CardFiling.flight_path(from, to, rng, 2)
	_check(CardFiling.pose_at(fan2, 0.25).x > CardFiling.pose_at(fan0, 0.25).x, "a card behind in the fan swings wider, off the front card's path")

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
	_check(ghost.find_child("Number", true, false).text == "#%d" % int(real.n) and ghost.find_child("Number", true, false).visible, "the copy is the same card (#%d)" % int(real.n))
	await _wait(0.4)
	if is_instance_valid(ghost):
		var mid: Vector2 = ghost.position + ghost.size / 2.0
		_check(mid.distance_to(goal) < start.distance_to(goal) * 0.8 and ghost.scale.x < 0.9, "partway, it's nearer the button and smaller")
	else:
		_check(false, "partway, the copy is still flying")
	await _wait(0.6)
	_check(_ghosts(view).is_empty(), "and it's gone once it arrives")

	# A fan of three files as three cards, each on its own path, the front one on top.
	var three: Array = g.board.filter(func(card): return card.get("kind", "") != "deduction").slice(0, 3)
	var evs: Array = [{"k": "speech", "speaker": n.id, "text": "Three things, then."}]
	for card in three:
		evs.append({"k": "card", "n": int(card.n)})
	view.consume(evs)
	view.reveal_all()
	await _wait(0.3)
	view.consume([{"k": "speech", "speaker": n.id, "text": "That's the lot."}])
	var trio: Array = _ghosts(view)
	_check(trio.size() == 3 and trio[-1].name == "FiledCard0", "a fan of three files as three cards, the front one on top")
	await _wait(0.35)
	var spots: Array = trio.filter(func(x): return is_instance_valid(x)).map(func(x): return x.position)
	var apart := true
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			apart = apart and spots[i].distance_to(spots[j]) > 6.0
	_check(spots.size() == 3 and apart, "in flight they don't overlap on one path")
	await _wait(0.9)
	_check(_ghosts(view).is_empty(), "and all three arrive")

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
