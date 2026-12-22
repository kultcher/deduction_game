## The public view built from the world (ReasonAttribution.public_view_from_world) knows the
## town's hangings. The world keeps them in `w.executions` and never publishes an "execution"
## event, so the view once had none in play: a Gravedigger reading could never be honest to it,
## and a curse had no execution (playtest 94541, Coroner, Nov 29). Tests that added hangings by
## hand missed it, so this one plays a game until the town hangs someone.
##   godot --headless --path . --script res://tools/test_public_view_hangings.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const ReasonAttribution = preload("res://workshop/reason_attribution.gd")
const History = preload("res://workshop/live_history.gd")

var checks = 0
var fails = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


## What a passive player does in each state (tools/autoplay.gd --passive).
func _passive(g) -> String:
	match g.state:
		"approach":
			return "decline"
		"talk":
			return "bye"
		"meeting":
			return "done" if g.town_quiet else "wait"
		"nomination":
			return "vote no" if g.w.meeting.pending.get("proceeded", false) else "hear"
		"night":
			return "sleep"
	return "wait"


## A Revenant's curse at that hanging proves the hanged was evil, and that one of those who voted for it
## has turned (Beadle, Dec 22): the view needs the vote's record to accept it. The hanging and its vote
## are the game's own; the curse is injected, in the shape Revenant.trigger_curse publishes, since which
## soul a passive town hangs isn't something to search for.
func _curse(g, hanged: Dictionary) -> void:
	var FC = preload("res://sim/fabrication_check.gd")
	var id: String = str(hanged.id)
	var ids: Array = [id]
	var before: Dictionary = FC._posteriors(ReasonAttribution.public_view_from_world(g.w), FC.public_cards(g.w), ids)
	var e: Dictionary = {"day": int(hanged.day), "kind": "curse", "subjects": [id], "by": id, "phase": preload("res://sim/content.gd").EVENING}
	g.w.public_log.append(e)
	var view: Dictionary = ReasonAttribution.public_view_from_world(g.w)
	var curse: Dictionary = view.chronology.get("curse", {})
	var after: Dictionary = FC._posteriors(view, FC.public_cards(g.w), ids)
	g.w.public_log.erase(e)
	var vote: Array = g.w.public_log.filter(func(v): return v.kind == "vote" and int(v.day) == int(hanged.day) and v.get("data", {}).get("nominee") == id)
	check(vote.size() > 0 and str(curse.get("executed", "")) == id and not curse.get("yes_voters", []).is_empty()
		and curse.get("yes_voters", []).all(func(y): return y in vote[-1].data.yes), "a curse at that hanging is in the view, with those who voted for it (%s)" % str(curse))
	check(float(after.get(id, 0.0)) > 0.99 and float(before.get(id, 1.0)) < 0.99, "and the town is taken to know the hanged was evil (%.3f, before the curse %.3f)" % [float(after.get(id, -1.0)), float(before.get(id, -1.0))])


func _init() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(692, 7)
	var guard: int = 0
	while g.state != "over" and g.w.executions.is_empty() and guard < 400:
		guard += 1
		g.command(_passive(g))
	check(not g.w.executions.is_empty(), "(fixture) the town hangs someone with the player passive (%d commands)" % guard)
	if g.w.executions.is_empty():
		print("Public view hangings: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	check(not g.w.public_log.any(func(e): return e.kind == "execution"), "(fixture) the world publishes no execution event, which is why the view reads w.executions")
	var view: Dictionary = ReasonAttribution.public_view_from_world(g.w)
	var all_known: bool = true
	for ex in g.w.executions:
		all_known = all_known and History.executed(view, str(ex.id), int(ex.day))
		all_known = all_known and not History.alive_at_night(view, str(ex.id), int(ex.day))
	check(all_known, "every hanging is in the public view: hanged that day, and not alive that night (%s)" % str(g.w.executions.map(func(e): return [e.id, e.day])))
	var first: Dictionary = g.w.executions[0]
	check(History.alive_at_night(view, str(first.id), int(first.day) - 1), "the hanged was alive the night before its hanging")
	var not_hanged: bool = true
	for p in g.w.npcs:
		if p.alive:
			not_hanged = not_hanged and not History.executed(view, p.id, int(first.day))
	check(not_hanged, "no one alive is taken as hanged")
	# A Martyr dying in someone's place is in w.executions too, marked "martyr", with its own
	# public "martyr" event: not a hanging (Codex on #630). One living soul stands in for it.
	var m = g.w.living()[0]
	var entry: Dictionary = {"day": g.w.day, "id": m.id, "saved": g.w.living()[1].id, "martyr": true}
	g.w.executions.append(entry)
	var mview: Dictionary = ReasonAttribution.public_view_from_world(g.w)
	g.w.executions.erase(entry)
	check(not History.executed(mview, m.id, g.w.day), "a Martyr's death in someone's place isn't taken as a hanging")
	_curse(g, first)
	# Steward A12: public_view_from_world includes script role lists so Monitor tables match the script.
	check(not view.get("script_town", []).is_empty() and view.script_town == (g.w.case_script.town if g.w.case_script != null else load("res://sim/script_def.gd").DEFAULT_TOWN), "public_view_from_world populates script_town")
	check(view.has("script_minions") and view.has("script_demons") and not view.script_demons.is_empty(), "public_view_from_world populates script_minions and script_demons")
	print("Public view hangings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
