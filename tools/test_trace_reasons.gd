## A trace at a murder scene is a reason to suspect someone only for what it did to the listener (playtest 69657; Lantern, Dec 29): on the same scale
## as other reasons, and not given at all when it did nothing or spoke for them. It used to count 0.14 whatever it did, so people led with it.
## Checked over a fixed cohort: 7-person towns 100000 to 100009, played passively to the day-3 meeting, taking the first four that get there with
## a scene to search. Injected: the search is made at the meeting, where a player would have made it that morning, and the player then shows the town
## each trace in cases against the first three people it fits (how a trace reaches anyone), all at one meeting.
## Expected: some traces that fit a suspect give a reason, and some are left out.
##   godot --headless --path . --script res://tools/test_trace_reasons.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const DayNight = preload("res://game/game_day_night.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const RA = preload("res://workshop/reason_attribution.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Tuning = preload("res://sim/tuning.gd")
const S = preload("res://tools/agency_scenarios.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")

const TOWNS = 4

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## The player's cases: each cites every trace, and what the board has on where their target works and goes.
func _show(g) -> void:
	var view: Dictionary = WorkshopCanvas.view(g)
	var traces: Array = view.cards.filter(func(c): return str(c.get("kind", "")) == "trace")
	var shown := 0
	for p in g.w.living():
		if shown >= 3 or not traces.any(func(c): return str(LiveActivity.evaluate_trace_for_person(view, view.cards, c, p.id).get("state", "")) == "matches"):
			continue
		var about: Array = view.cards.filter(func(c): return str(c.get("kind", "")) == "context" and str(c.get("subject", "")) == p.id)
		var filed: Dictionary = S.file_case(g, (traces + about).map(func(c): return str(c.id)), p.id)
		if int(filed.num) > 0:
			S.present(g, int(filed.num), p.id, S.listeners(g, [p.id]))
			shown += 1

func _init() -> void:
	var towns := 0
	var given := 0
	var left_out := 0
	var wrong: Array = []
	for s in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + 10):
		if towns >= TOWNS:
			break
		var g = Seeds.play_to_meeting(s, 3)
		if g == null or g.w.scenes.is_empty():
			continue
		towns += 1
		var was: String = g.loc
		for l in g.w.scenes.keys():
			g.loc = l
			DayNight._search(g)
		g.loc = was
		_show(g)
		for n in g.w.living_good():
			g.w.workshop_refresh.call(n)
			g.w.workshop_reasons.call(n)
			var ins: Array = g._workshop_reason_ctx.get(n.id + ":good", {}).get("rctx", {}).get("inputs", [])
			if ins.size() < 10 or not ins[9].get("result", {}).has("posterior"):
				continue
			var cx: Dictionary = ins[9]
			var full: Dictionary = cx.result.get("judge_posterior", cx.result.posterior)
			for t in n.workshop_state.get("reasons", {}):
				var reasons: Array = n.workshop_state.reasons[t].filter(func(r): return str(r.get("channel", "")) == "trace")
				for card in ins[2]:
					if str(card.get("kind", "")) != "trace" or not card.get("data", {}).has("family") \
							or str(LiveActivity.evaluate_trace_for_person(cx.view, ins[2], card, t).get("state", "")) != "matches":
						continue
					var moved: float = float(full.get(t, 0.0)) - float(RA.without_card(cx, str(card.id)).get(t, 0.0))
					var said: Array = reasons.filter(func(r): return str(card.id) in r.get("root_ids", []))
					if said.is_empty():
						left_out += 1
					else:
						given += 1
						if moved <= 0.0 or float(said[0].contrib) < Tuning.Workshop.REASON_MIN_ITEM_CONTRIB:
							wrong.append("town %d, %s on %s: moved %+.3f, given at %.3f" % [s, n.id, t, moved, said[0].contrib])
	print("  %d towns: traces that fit a suspect gave a reason %d times, and were left out %d times" % [towns, given, left_out])
	check(towns == TOWNS, "towns with a scene to search (%d)" % towns)
	check(given > 0 and left_out > 0, "some traces that fit a suspect are given as a reason, and some aren't")
	check(wrong.is_empty(), "none is given that did nothing to the listener, or spoke for them (%d: %s)" % [wrong.size(), str(wrong.slice(0, 2))])
	print("Trace reasons: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
