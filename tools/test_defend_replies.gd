## Replies to a case that clears someone ("X is good"), from a listener it doesn't fully
## persuade, speak about clearing them, not with the listener's own Demon suspect (Michael,
## Dec 21; playtest 35941, B1: "Moves Odette up slightly, though my top read still puts Hollis
## as the Demon…" read as if the player had accused Odette). An accusing case keeps its lines.
##   godot --headless --path . --script res://tools/test_defend_replies.gd
extends SceneTree
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## The reply a listener gives when its rival search found another version of events. The
## assessment is hand-built in the shape workshop/jury.gd returns for a rival_found reasoning
## (as test_wording_23973 does): the reply wording is what's under test, not the search.
func _reply(w, listener, ctype: String, subject, stance: String) -> String:
	var a: Dictionary = {"agreement": 0.4, "stance": stance, "path_kind": "reading", "assessment": {"status": "ok"},
		"case_eval": {"consistent": true, "impossible": false, "posterior": 0.5, "movement": [], "rivals": []},
		"reasoning": {"status": "rival_found", "rival": {"marked": -1}, "considered": ["c1"], "ignored": [], "ignored_lines": [],
			"private_checks": {"fatal": false, "objections": [], "rejected": []}}}
	var r: Dictionary = Presentations.render_workshop_reply(w, listener, {"type": ctype, "a": subject.id, "at": "Original alignment"},
		[subject.id], a, {"people": [], "listener": {}}, {"selected": ["c1"]}, stance, false, false, "canonical", {})
	return str(r.get("text", ""))

func _init() -> void:
	# Any 10-person deal: the check needs a cast, not a scenario.
	var found: Dictionary = FixtureSeeds.search_deal(func(_g): return {"any": true}, 10)
	var w = found["g"].w
	var voiced: Array = w.npcs.filter(func(n): return Dialogue.has_voice(n.id))
	check(voiced.size() >= 3, "the deal has voiced listeners")
	for listener in voiced:
		var subject = w.npcs.filter(func(n): return n != listener)[0]
		var suspect = w.npcs.filter(func(n): return n != listener and n != subject)[0]
		var v: Dictionary = Voices.VOICES[listener.id]
		var line := func(k: String, who) -> String: return str(v.get(k, "")).replace("{target}", who.name)
		# Someone stands out to them: the defence lines, never their Demon suspect.
		for id in listener.suspicion:
			listener.suspicion[id] = 0.05
		listener.suspicion[suspect.id] = 0.9
		var partial: String = _reply(w, listener, "good", subject, "partial")
		check(line.call("present_defend_partial", subject) in partial and not (suspect.name in partial), "%s, partly moved by a defence: %s" % [listener.id, partial])
		var reject: String = _reply(w, listener, "good", subject, "reject")
		check(line.call("present_defend_reject", subject) in reject and not (suspect.name in reject), "%s, unmoved by a defence: %s" % [listener.id, reject])
		var notdemon: String = _reply(w, listener, "notdemon", subject, "partial")
		check(line.call("present_defend_partial", subject) in notdemon, "%s, the same for 'isn't the Demon'" % listener.id)
		# An accusing case still names their own suspect, as before.
		var accuse: String = _reply(w, listener, "evil", subject, "partial")
		check(suspect.name in accuse and not (line.call("present_defend_partial", subject) in accuse), "%s, an accusation keeps its line: %s" % [listener.id, accuse])
		# Nobody stands out: other accounts fit, about clearing them.
		for id in listener.suspicion:
			listener.suspicion[id] = 0.1
		var open: String = _reply(w, listener, "good", subject, "reject")
		check(line.call("present_defend_open", subject) in open, "%s, other accounts fit: %s" % [listener.id, open])
	print("Defend replies: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
