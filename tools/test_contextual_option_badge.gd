## Contextual dialogue options carry a badge (Michael, Dec 18): an option that's only there
## because something happened (an apology owed, a hint at the meeting, a gift in the open) is
## marked with a small gold dot, and so is the option that opens a menu holding one. Ordinary
## options, and the relabelled gift question, are not.
extends SceneTree
const MainActions = preload("res://ui/main_actions.gd")
const Pickers = preload("res://ui/main_pickers.gd")
const OptionBadge = preload("res://ui/option_badge.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")

var _checks = 0
var _fails = 0

func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		_fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _buttons(box: Node) -> Array:
	var out: Array = []
	for c in box.find_children("*", "Button", true, false):
		if not c.is_queued_for_deletion():  # a refresh frees the old row at the frame's end
			out.append(c)
	return out

func _named(box: Node, prefix: String) -> Button:
	for b in _buttons(box):
		if b.text.begins_with(prefix):
			return b
	return null

func _run() -> void:
	# A deal with a living good soul to talk to, and someone else alive (setup-only search).
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var good: Array = g.w.living_good()
		return {"ok": true} if good.size() >= 2 else {}, 10)
	_check(not found.is_empty(), "found a deal")
	if found.is_empty():
		_finish()
		return
	var scene = load("res://ui/main.tscn").instantiate()
	root.add_child(scene)
	scene.show_script_at_start = false
	scene.seed_box.value = found.seed
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	var g = scene.g
	var n = g.w.living_good()[0]
	var other = g.w.living_good()[1]
	n.loc = "chapel"
	n.working = true
	n.busy_with = ""
	g.moved = false
	MainActions.talk_to_person(scene, n.id)
	await process_frame
	# A conversation's options are built in the conversation view's own row.
	var box: Node = scene.conversation_view.controls
	_check(g.state == "talk", "talking")
	_check(_named(box, "Offer") != null and _named(box, "Leave") != null, "the conversation's options are on show")
	_check(_buttons(box).all(func(b): return not OptionBadge.marked(b)), "nothing owed or hinted: no option is marked")
	_check(not OptionBadge.marked(_named(box, "Ask about")), "the gift or readings question is never marked, whichever its label")

	# An apology owed, through the game's own record of a trust-costing incident.
	Mind._record_grievance(g.w, n, 0.2, "pressed before the town")
	MainActions.refresh(scene)
	await process_frame
	box = scene.conversation_view.controls
	var offer: Button = _named(box, "Offer")
	_check(offer != null and OptionBadge.marked(offer), "an apology owed marks the Offer menu that holds it")
	Pickers.offer(scene, offer)
	await process_frame
	var apologies: Array = _buttons(scene.popup).filter(func(b): return OptionBadge.marked(b))
	_check(apologies.size() == Mind.open_grievances(n).size() and apologies.size() >= 1, "and each apology inside it is marked")
	_check(_buttons(scene.popup).any(func(b): return not OptionBadge.marked(b)), "while the ordinary offers are not")
	scene.popup.hide()

	# A private reason hinted at the meeting. Set directly: the hint itself comes from the meeting
	# (MindMeeting / MindNomination), which this display check doesn't need to play out.
	n.hints[other.id] = {"day": g.w.day, "src": ""}
	MainActions.refresh(scene)
	await process_frame
	_check(OptionBadge.marked(_named(scene.conversation_view.controls, "Ask why they suspect")), "the hint's follow-up question is marked")

	# A gift in the open: asking them to use it tonight appears, marked. Set directly as a public
	# claim of an askable gift: the claim's route through the day isn't what's under test.
	n.claimed_role = "seer"
	n.claim_public = true
	MainActions.refresh(scene)
	await process_frame
	var gift: Button = _named(scene.conversation_view.controls, "Ask them to use their gift")
	_check(g.w.phase != C.NIGHT and gift != null and OptionBadge.marked(gift), "asking them to use a claimed gift is offered by day, and marked")
	var dot: Node = _named(scene.conversation_view.controls, "Ask why they suspect").get_node(OptionBadge.NAME)
	_check(dot is Control and (dot as Control).mouse_filter == Control.MOUSE_FILTER_IGNORE, "the dot never takes the click")
	_finish()

func _finish() -> void:
	print("\n%d checks, %d failures" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
