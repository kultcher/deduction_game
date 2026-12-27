## Asking someone about the same person again (Michael, Dec 27; playtest 54667): with nothing new to add, it uses the
## conversation's one free repeat; when it turns up something more, it costs a question. The "back to them again"
## lead-in plays at any point in the same conversation.
##   godot --headless --path . --script res://tools/test_ask_again.gd
extends SceneTree
const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const GameConversation = preload("res://game/game_conversation.gd")
const Voices = preload("res://sim/dialogue_voices.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var found: Dictionary = Seeds.search_deal(func(g):
		if g.state == "approach":
			g.command("decline")
		var good: Array = g.w.living_good().filter(func(n): return n.loc not in ["home", ""] and Dialogue.has_voice(n.id))
		return {"n": good[0], "t": g.w.living_good().filter(func(x): return x != good[0])[0]} if not good.is_empty() else {}, 10)
	check(not found.is_empty(), "a deal with a good soul out in town (setup only)")
	if not found.is_empty():
		_talk(found.g, found.n, found.t)
		_reason(found.g, found.n, found.t)
	print("Ask again: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _said(g, n) -> String:
	return " ".join(PackedStringArray(g.last_events.filter(func(e): return e.get("k", "") == "speech" and e.get("speaker", "") == n.id).map(func(e): return str(e.text))))

## Everything that could come up about `t` besides the opinion is known already or never seen, so only what a check
## adds is new.
func _quiet(g, n, t) -> void:
	g.known_haunts[t.id] = t.haunts.duplicate()
	for k in C.TRAITS:
		t.revealed_traits[k] = "mid"
	for bond in g.w.town_relationships:
		g.known_relationships["%s:%s" % [bond.kind, ":".join(PackedStringArray(bond.people))]] = true
	n.beliefs = n.beliefs.filter(func(b): return b.get("who", "") != t.id and b.get("with", "") != t.id)
	n.hearsay = []
	n.known_claims.erase(t.id)
	n.suspicion[t.id] = 0.05   # sure of them, so the opinion doesn't waver between askings

func _talk(g, n, t) -> void:
	_quiet(g, n, t)
	g.command("go " + n.loc)
	if g.state == "approach":
		g.command("decline")
	g.command("talk " + n.name)
	check(g.state == "talk", "you talk to %s" % n.name)
	var again: String = str(Voices.VOICES[n.id]["conversation_opinion_again"]).replace("{subject}", t.name)
	g.command("ask about " + t.name)
	check(g.questions_left == 2 and not (again in _said(g, n)), "asking about %s costs a question: %s" % [t.name, _said(g, n)])
	g.talk_npc_asked = true
	g.command("ask case")
	check(g.questions_left == 1, "something else in between costs one")
	g.command("ask about " + t.name)
	check(g.questions_left == 1 and g.free_repeats == 1, "asked again with nothing new, it's free (%d left)" % g.questions_left)
	check(again in _said(g, n), "and they notice: %s" % _said(g, n))
	g.command("ask about " + t.name)
	check(g.state != "talk" or g.questions_left == 0, "a second repeat costs a question")
	if g.state == "talk":
		g.command("bye")

	# Another conversation: what comes up the second time is worth a question.
	Dialogue.begin_conversation(n.dialogue_memory)
	g.state = "talk"
	g.talk_with = n
	g.questions_left = 3
	g.free_repeats = 0
	g.talk_npc_asked = true
	g.command("ask about " + t.name)
	check(not (again in _said(g, n)), "a new conversation starts afresh")
	g.known_haunts[t.id] = []   # their haunts can come up now
	var costs: bool = false
	for i in 12:
		g.questions_left = 3
		g.free_repeats = 0
		var known: int = g.known_haunts[t.id].size()
		g.command("ask about " + t.name)
		var told: bool = g.known_haunts[t.id].size() > known
		if (g.questions_left == 2) != told or (g.free_repeats == 0) != told:
			check(false, "asked again: %s (%d left, %d free)" % [_said(g, n), g.questions_left, g.free_repeats])
		costs = costs or told
	check(costs, "asked again until a haunt came up: that cost a question, and nothing else did")

## Whether a speaker gives its reason is drawn afresh each time (Evil.cite): leaving it out the second time is nothing
## new, but giving it for the first time then is (stand-in review of #1548).
func _reason(g, n, t) -> void:
	for first in [true, false]:
		Dialogue.begin_conversation(n.dialogue_memory)
		var free: Array = []
		for gives in [first, not first]:
			var points: Array = ["I have my doubts about %s." % t.name] + (["Jory's sight said one of them is the Demon"] if gives else [])
			var r: Dictionary = {"lines": [{"speaker": n.id, "text": "", "statement": " ".join(PackedStringArray(points)), "points": points}], "facts": []}
			GameConversation._repeat_opinion(g, n, "ask", "about " + t.name, r)
			free.append(r.get("repeated", false))
		check(free == [false, first], "a reason %s the second time %s" % ["left out" if first else "first given", "is free" if first else "costs a question"])
	n.suspicion[t.id] = 0.9
	var said: Dictionary = preload("res://sim/mind.gd").answer_opinion(g.w, n, t).lines[0]
	check(said.points[0] in said.statement and said.points.size() >= 1, "and an opinion says which part is which (%s)" % [said.points])
