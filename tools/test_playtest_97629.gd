## Playtest 97629, three things people said (the review, docs/playtests/97629.md):
##   - Merritt accused Lian, then spoke up for them at the same meeting: having accused someone, nobody then says they can't believe it of them;
##   - Constance turned down the case for Merritt with "I had already arrived at that assessment": evil never says that of a case it rejects;
##   - Constance's "what my gift showed me on two nights points at them", of readings that never mentioned them: those keep their own words.
## The towns are real deals. Trust, suspicion, the accusation and the reasons are placed.
##   godot --headless --path . --script res://tools/test_playtest_97629.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Support = preload("res://sim/mind_support.gd")
const Nomination = preload("res://sim/mind_nomination.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		var evils: Array = g.w.evil_team().filter(func(n): return Presentations.Dialogue.has_voice(n.id))
		return {"evil": evils[0]} if not evils.is_empty() else {}, 10)
	check(not f.is_empty(), "a town with an evil soul who has a voice (setup only)")
	if not f.is_empty():
		_speaks_for(f.g.w)
		_turns_down(f.g.w, f.evil)
		_own_words(f.g.w)
	print("Playtest 97629: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _speaks_for(w) -> void:
	w.day = 1
	w.begin_meeting()
	var s = w.living_good()[0]
	var d = w.living_good()[1]
	s.npc_trust[d.id] = 1.0
	s.suspicion[d.id] = 0.0
	# Whoever would say something, says it.
	w.decision_draw_override = func(_day, _p, _who, _topic, _t, _e, _draw, _n): return 0.0
	var move := func() -> Dictionary: return Support._choose_good(w, s, d, {"for_ids": [], "accused": 0, "spoken": [], "nominator": "", "case_facts": []})
	var before: Dictionary = move.call()
	check(before.get("move", "") == "vibes" and before.get("side", "") == "for", "someone who trusts them speaks up for them (%s)" % before)
	w.meeting["accusations"] = [{"by": s.id, "target": d.id}]
	check(move.call().is_empty(), "not once they've accused them at this meeting (%s)" % move.call())
	w.meeting["accusations"] = [{"by": w.living_good()[2].id, "target": d.id}]
	check(move.call() == before, "someone else's accusation doesn't stop them")
	w.decision_draw_override = Callable()


func _turns_down(w, evil) -> void:
	var t: String = w.living_good().filter(func(n): return n != evil)[0].id
	var said := func(kind: String, stance: String, already: bool) -> Dictionary: return Presentations.render_evil_override(w, evil, {"type": kind, "a": t}, stance, already, false, "town", "canonical", {})
	for kind in ["good", "evil"]:
		var r: Dictionary = said.call(kind, "reject", true)
		check(str(r.get("reply_key", "")) != "present_already" and r.text == said.call(kind, "reject", false).text, "a case that %s is %s, turned down: never \"I thought so already\" (%s)" % [t, kind, r.text])
		check(str(said.call(kind, "accept", true).get("reply_key", "")) == "present_already", "agreed to, it still may be")


func _own_words(w) -> void:
	var n = w.living_good()[0]
	var item := func(nd: int, why: String) -> Dictionary:
		return {"eid": "info:%s:%d:monitor" % [n.id, nd], "why": why, "kind": "public", "contrib": 0.1, "strength": 0.4, "entry": {"role": "monitor", "day": nd, "data": {}}}
	var others: String = "my reading, taken with the other reports, leaves them among the likeliest"
	check(others in FileAccess.get_file_as_string("res://workshop/reason_attribution_whys.gd"), "those are the words a reading that never mentions them is given")
	var out: Array = Nomination._merge_gift_reasons(w, n, [item.call(2, others), item.call(3, others)])
	check(out.size() == 2 and out.all(func(x): return x.why == others), "two such readings keep them (%s)" % str(out.map(func(x): return x.why)))
	out = Nomination._merge_gift_reasons(w, n, [item.call(1, "a"), item.call(2, "b"), item.call(3, others)])
	check(out.size() == 2 and "on two nights points at them" in out[0].why and out[1].why == others, "beside two that do point at them, it isn't one of those nights (%s)" % str(out.map(func(x): return x.why)))
