## Passive observations, independent of detailed logging and of the vote outcome.
extends SceneTree

const Fixtures = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
var failures := 0


func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func _init() -> void:
	var setup: Dictionary = Fixtures.search(1, func(g):
		for n in g.w.living_good():
			if g.w.can_nominate("player", n.id) == "":
				return {"nominee": n}
		return {}, 7, Fixtures.SEEDS_FROM, 3)
	if setup.is_empty():
		print("FAIL no eligible day-one nominee")
		quit(1)
		return
	var g = setup.g
	var n = setup.nominee
	var record = g.influence
	var dawn: Dictionary = record.events[0]
	check(dawn.kind == "dawn" and dawn.day == 1 and dawn.data.cast.size() == 7, "first morning captured")
	check(dawn.data.listeners.size() == g.w.living_good().size()
		and not dawn.data.listeners[n.id].suspicion.has(n.id), "good observers only, no self-rating")
	var before: Dictionary = g.w.state_digest()
	record.snapshot(g.w, "test")
	var listener: Dictionary = record.events[-1].data.listeners[n.id]
	check(before == g.w.state_digest() and listener.rapport == n.trust and listener.credibility == n.credibility
		and listener.suspicion[g.w.demon().id] == Mind.susp(n, g.w.demon().id), "read-only snapshot of bounded suspicion")
	g.command("nominate " + n.id + " raw")
	g.command("hear")
	g.command("vote no")
	var ballots: Array = record.events.filter(func(e): return e.kind == "ballot")
	check(ballots.size() == 1 and ballots[0].data.nominee == n.id and ballots[0].data.by == "player"
		and not ballots[0].data.player_yes and ballots[0].data.prediction_id == g.prediction_snapshots[-1].id
		and ballots[0].data.voter_parts == g.w.meeting.results[-1].voter_parts, "real ballot and matching frozen guess")
	var guard := 0
	while g.state in ["meeting", "nomination"] and guard < 80:
		if g.state == "meeting":
			g.command("done" if g.town_quiet else "wait")
		else:
			g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
		guard += 1
	var stages: Array = record.events.map(func(e): return e.kind)
	check(stages.count("meeting_close") == 1 and stages.find("resolution") == stages.find("meeting_close") + 1,
		"one pre-execution snapshot then a resolution")
	# Exercise the plain receipt separately without forcing a Martyr deal or decision.
	record.resolution(g.w, "a", {"martyr": "b", "saved": "a"})
	check(record.events[-1].data.executed == "b" and record.events[-1].data.saved == "a", "substitution preserves both identities")
	var facts := [{"subject": ["a"]}]
	record.nomination(g.w, "a", "b", facts)
	facts[0].subject.clear()
	check(record.events[-1].data.case_facts[0].subject == ["a"], "nested evidence cannot change retroactively")
	g.new_case(setup.seed, 7)
	check(g.influence != record and g.influence.events.size() == 1 and g.influence.events[0].id == 1, "fresh history on restart")
	quit(1 if failures else 0)
