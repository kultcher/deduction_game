## BACKLOG "A Delusional teller's false reading is charged twice by the judge" (Codex on
## #183; Michael, Nov 17). In play a world where the teller is the Delusional holder no
## longer checks their reading's content in the role check, as for an evil teller: the
## false-report likelihood already prices it. "They were Delusional" then stands next to
## "they lied" on equal terms, weighed by how likely each is, not one hundred times weaker.
extends SceneTree
const Solver = preload("res://workshop/solver.gd")
const Ghost = preload("res://workshop/ghost_juror.gd")
const Challenges = preload("res://workshop/reading_challenges.gd")
var checks = 0
var fails = 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: ", message)

func _view() -> Dictionary:
	var people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": "square"})
	return {"people": people, "cards": [], "day": 2, "evil_count": 2, "alignment_epoch": "Original alignment", "live_activity": true,
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}},
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked", "delusional"]}}

func _reading() -> Dictionary:
	# a's Archivist reading: "one of c and d is the Poisoner".
	return {"id": "arch", "fact_id": "arch", "kind": "report", "source": "a", "role": "archivist", "night": 1,
		"data": {"pair": ["c", "d"], "role": "poisoner"}, "observed_at": {"day": 1, "phase": "night"}}

func _assess(view: Dictionary, card: Dictionary, challenge: Dictionary, listener: Dictionary) -> Dictionary:
	view.cards = [card]
	var value = Solver.empty_case()
	value.conclusion.at = view.alignment_epoch
	value.cards = [card.id]
	value.reading_challenges = {card.id: challenge}
	var r: Dictionary = Challenges.assess(view, value, listener, [card])
	return r.results[0] if not r.results.is_empty() else {}

func _init() -> void:
	var view: Dictionary = _view()
	var card: Dictionary = _reading()
	view.cards = [card]
	# World: f the Demon, g the Poisoner; c and d good, so the reading is false.
	var world: Dictionary = {"evil": (1 << 5) | (1 << 6), "demon": 5, "marked": -1, "modifier": "delusional", "holders": 1 << 0}
	check(Solver.Roles.fit_weight(view, world, [card], {}, {}, true) > 0.0, "a Delusional Archivist's false reading leaves the world standing (in play)")
	var bystander: Dictionary = world.duplicate(true)
	bystander.holders = 1 << 1
	check(Solver.Roles.fit_weight(view, bystander, [card], {}, {}, true) == 0.0, "a Delusional bystander doesn't excuse a healthy Archivist")
	# Shared Delusion doubt: a listener can now be its own Delusional holder (at the deal's
	# share, OWN_DELUSION_PRIOR), so its own wrong reading is excused in that world, the same
	# way as anyone else's.
	check(Solver.Roles.fit_weight(view, world, [card], {"self": "a", "own_role": "archivist"}, {}, true) > 0.0, "a listener's own wrong reading is excused in the world where they're the Delusional one")
	var co: Dictionary = card.duplicate(true)
	co["content_only"] = true
	check(Solver.Roles.fit_weight(view, world, [co], {}, {}, true) == 0.0, "the content-only mask still judges the reading's content")
	# The town's view: a listener who knows c and d are good, so the reading is wrong.
	var listener = Ghost.profile(view.people)
	listener.knowledge = {"good": ["c", "d"], "evil": []}
	var lying: Dictionary = _assess(view.duplicate(true), card, {"mode": "lying", "supports": []}, listener)
	var deluded: Dictionary = _assess(view.duplicate(true), card, {"mode": "delusional", "supports": [], "group": ["arch"]}, listener)
	var lie_a: float = float(lying.get("agreement", 0.0))
	var del_a: float = float(deluded.get("agreement", 0.0))
	var lie_share: float = float(lying.get("graded", {}).get("cause", 0.0))
	var del_share: float = float(deluded.get("graded", {}).get("cause", 0.0))
	print("wrong Archivist reading explained: by a lie %.3f, by a Delusional reader %.3f" % [lie_share, del_share])
	# Before the fix: 0.984 and 0.002 (the Delusional world took a 1%% error on top of q).
	check(del_share > 0.05, "'they were Delusional' is a live explanation of a wrong reading (%.3f)" % del_share)
	check(lie_share < 0.95, "'they lied' no longer takes nearly all of it (%.3f)" % lie_share)
	check(lie_share + del_share <= 1.0 + 1e-6, "the explanations share one wrongness")
	# "Delusional all along" (Michael, Nov 22): a Mistaken call naming Delusion on one reading
	# covers all of that reader's readings in the case, and needs Delusional on the script.
	var second: Dictionary = card.duplicate(true)
	second.id = "arch2"
	second.fact_id = "arch2"
	second.night = 2
	second.observed_at = {"day": 2, "phase": "night"}
	var other: Dictionary = card.duplicate(true)
	other.id = "barch"
	other.fact_id = "barch"
	other.source = "b"
	var all_cards: Array = [card, second, other]
	var v2: Dictionary = _view()
	v2.cards = all_cards.duplicate(true)
	check(Challenges.valid(v2, "arch", {"mode": "delusional", "supports": []}), "a Delusional call stands on one reading, without a group")
	var no_del: Dictionary = v2.duplicate(true)
	no_del.world_options.modifiers = ["marked"]
	check(not Challenges.valid(no_del, "arch", {"mode": "delusional", "supports": []}), "but not where the script can't deal Delusional")
	check(Challenges.reader_group(all_cards, "arch", "a") == ["arch", "arch2"], "it covers the same reader's readings, not another's (%s)" % str(Challenges.reader_group(all_cards, "arch", "a")))
	# A Registrar's night-0 register is always a valid slate (#729): Delusion can't reach it, so a
	# "Delusional all along" call on the same reader's later check leaves it out (Michael, Dec 4).
	var reg0: Dictionary = {"id": "reg0", "kind": "report", "role": "registrar", "source": "r", "observed_at": {"day": 0, "phase": "night"}}
	var reg1: Dictionary = {"id": "reg1", "kind": "report", "role": "registrar", "source": "r", "observed_at": {"day": 1, "phase": "night"}}
	var reg2: Dictionary = {"id": "reg2", "kind": "report", "role": "registrar", "source": "r", "observed_at": {"day": 2, "phase": "night"}}
	check(Challenges.reader_group([reg0, reg1, reg2], "reg1", "r") == ["reg1", "reg2"],
		"a Delusional call on a Registrar's check leaves out its night-0 register (%s)" % str(Challenges.reader_group([reg0, reg1, reg2], "reg1", "r")))
	var value2 = Solver.empty_case()
	value2.conclusion.at = v2.alignment_epoch
	value2.cards = ["arch", "arch2", "barch"]
	value2.reading_challenges = {"arch": {"mode": "delusional", "supports": []}}
	var r2: Dictionary = Challenges.assess(v2, value2, listener, all_cards)
	var hit: Dictionary = r2.results[0] if not r2.results.is_empty() else {}
	check(hit.get("group", []) == ["arch", "arch2"] and not r2.reports.has("barch"), "assessed as one call on both of a's readings, leaving b's alone (%s, %s)" % [str(hit.get("group", [])), str(r2.reports.keys())])
	if r2.reports.has("arch"):
		check(is_equal_approx(float(r2.reports.get("arch", 1.0)), float(r2.reports.get("arch2", 1.0))), "both readings take the same discount (%.3f, %.3f)" % [float(r2.reports.get("arch", 1.0)), float(r2.reports.get("arch2", 1.0))])
	# A Delusional Registrar's night-0 slate is still always one valid slate (#729): only its
	# night-1+ checks can be wrong, so the judge keeps the slate (Michael, Dec 4). Two different
	# slates from one Registrar can't both stand, broken or not; its wrong check is excused.
	var slate0: Dictionary = {"id": "slate0", "kind": "report", "source": "a", "role": "registrar", "night": 0,
		"data": {"roles": ["seer", "clerk", "warden"]}, "observed_at": {"day": 0, "phase": "night"}}
	var slate1: Dictionary = {"id": "slate1", "kind": "report", "source": "a", "role": "registrar", "night": 1,
		"data": {"roles": ["medium", "dowser", "sexton"], "target": "c", "yes": true}, "observed_at": {"day": 1, "phase": "night"}}
	var slate_ok: Dictionary = slate1.duplicate(true)
	slate_ok.data.roles = ["seer", "clerk", "warden"]
	view.cards = [slate0, slate1]
	check(Solver.Roles.fit_weight(view, world, [slate0, slate1], {}, {}, true) == 0.0, "a Delusional Registrar's two different slates can't both stand")
	view.cards = [slate0, slate_ok]
	check(Solver.Roles.fit_weight(view, world, [slate0, slate_ok], {}, {}, true) > 0.0, "a Delusional Registrar's one slate stands, its check excused")
	print("delusional reading: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
