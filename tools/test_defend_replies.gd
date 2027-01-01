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

## A reply on a named route, from a hand-built assessment as above.
func _route(w, listener, subject, stance: String, status: String, extra: Dictionary) -> String:
	var rivals: Array = [{"id": extra.rival, "shift": 0.4, "posterior": 0.8}] if extra.has("rival") else []
	var a: Dictionary = {"agreement": -0.5 if extra.has("rival") else 0.4, "stance": stance, "path_kind": "reading", "assessment": {"status": "ok"},
		"case_eval": {"consistent": true, "impossible": false, "posterior": 0.5, "movement": extra.get("movement", []), "rivals": rivals},
		"reasoning": {"status": status, "support_exhausted": extra.has("rival"), "considered": ["c1"], "ignored": [], "ignored_lines": [],
			"private_checks": {"fatal": extra.get("fatal", false), "objections": [], "rejected": []}}}
	return str(Presentations.render_workshop_reply(w, listener, {"type": extra.get("ctype", "good"), "a": subject.id, "cause": extra.get("cause", ""), "at": "Original alignment"},
		[subject.id], a, {"people": [], "listener": {}}, {"selected": ["c1"]}, stance, extra.get("already", false), false, "canonical", {}, null, "", extra.get("reason", {})).get("text", ""))

## What `listener` says of a claim about itself, on its good route and its evil one.
func _about_self(w, listener, ctype: String, cause: String, key: String) -> void:
	var conclusion: Dictionary = {"type": ctype, "a": listener.id, "cause": cause}
	var good: String = _route(w, listener, listener, "partial", "provisional", {"ctype": ctype, "cause": cause})
	# The same when the case also holds something they know is wrong.
	var known_wrong: String = _route(w, listener, listener, "reject", "provisional", {"ctype": ctype, "cause": cause, "fatal": true})
	var evil: String = str(Presentations.render_evil_override(w, listener, conclusion, "partial", false, false, "town", "canonical", {}).get("text", ""))
	check(good == evil and good == known_wrong and good == str(Voices.VOICES[listener.id][key]) and not (listener.name in good), "%s, told '%s%s': %s" % [listener.id, ctype, " (%s)" % cause if cause != "" else "", good])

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
		# Every other route a clearing case can take (playtest 32927): the voice's clearing line where
		# it has one, and never its accusing twin.
		for route in [["present_accept_open", "accept", "provisional", {}], ["present_accept_solid", "accept", "entailed_in_attention", {}],
				["present_defend_partial", "partial", "provisional", {}], ["present_already", "reject", "provisional", {"already": true}],
				["present_points_elsewhere", "reject", "counterexample_found", {"rival": suspect.id}]]:
			var said: String = _route(w, listener, subject, route[1], route[2], route[3])
			var want_key: String = Presentations.clear_key(listener.id, route[0])
			# A line can have more than one wording (Kiran's; Michael, Dec 29): any of them will do.
			var says := func(k: String) -> bool:
				var wordings: Array = v.get(k, "@none") if v.get(k) is Array else [v.get(k, "@none")]
				return wordings.any(func(x): return str(x).replace("{target}", subject.name).replace("{rival}", suspect.name) in said)
			check(says.call(want_key) and (want_key == route[0] or not says.call(route[0])), "%s, %s for a clearing case: %s" % [listener.id, route[0], said])
		# "The movements lean your way" never follows "those point away from that", whatever the
		# case argues; after a reply that isn't against it, it's still said (Michael, Dec 22).
		var moved := ["Movement / trace: near the scene"]
		for ctype in ["good", "evil"]:
			var lean: String = str(v[Presentations.clear_key(listener.id, "present_move_trace_lean") if ctype == "good" else "present_move_trace_lean"])
			var cause: Dictionary = {"kind": "movement", "cards": [], "up": ctype == "evil"}
			var against: String = _route(w, listener, subject, "reject", "counterexample_found", {"rival": suspect.id, "movement": moved, "ctype": ctype, "reason": cause})
			var agreed: String = _route(w, listener, subject, "accept", "provisional", {"movement": moved, "ctype": ctype, "reason": cause})
			# Nor when movements weren't what moved them, however many the case holds (Michael, Dec 23).
			var minor: String = _route(w, listener, subject, "accept", "provisional", {"movement": moved, "ctype": ctype})
			check(not (lean in minor), "%s, %s: a case's movements go unsaid when they moved nobody" % [listener.id, ctype])
			check(not (lean in against) and lean in agreed, "%s, %s: movements lean only when the evidence does: %s" % [listener.id, ctype, against])
		# Told before the town that they're good, they thank the player, good or evil alike.
		var mine: String = _route(w, listener, listener, "reject", "provisional", {"already": true})
		var evil_mine: String = str(Presentations.render_evil_override(w, listener, {"type": "good", "a": listener.id}, "partial", false, false, "town", "canonical", {}).get("text", ""))
		check(mine == evil_mine and str(v["self_support_thanks"]) in mine and not (listener.name in mine), "%s, hearing they're good: %s" % [listener.id, mine])
		# Called evil, they deny it alike, and nothing but a case that speaks for them earns thanks
		# (Codex on #1274).
		var denied: String = _route(w, listener, listener, "reject", "provisional", {"ctype": "evil", "fatal": true})
		check(denied == str(Presentations.render_evil_override(w, listener, {"type": "evil", "a": listener.id}, "reject", false, false, "town", "canonical", {}).get("text", "")) and str(v["present_false_self"]) in denied, "%s, told they're evil: %s" % [listener.id, denied])
		# Any other claim about them: good and evil answer alike, never by their own name (Michael, Dec 22).
		# From someone with no burden they know of, then a holder, whatever this deal gave them.
		var held: String = listener.secret_mod
		var known: bool = listener.burden_self_known
		var claims: Dictionary = w.burden_claims.duplicate(true)
		listener.secret_mod = ""
		listener.burden_self_known = false
		w.burden_claims = {}
		for told in [["turned", "", "present_false_self"], ["secret_mod", "", "present_self_unsure"], ["inconsistent", "any", "present_self_unsure"], ["inconsistent", "lying", "present_false_self"]]:
			_about_self(w, listener, told[0], told[1], told[2])
		# One burden to a soul: someone who knows theirs, or has claimed one, knows it isn't a hidden one.
		listener.secret_mod = "marked"
		listener.burden_self_known = true
		_about_self(w, listener, "secret_mod", "", "present_false_self")
		listener.secret_mod = "delusional"   # they don't know they carry it
		listener.burden_self_known = false
		_about_self(w, listener, "secret_mod", "", "present_self_unsure")
		listener.secret_mod = ""
		w.burden_claims = {"unrequited": [listener.id]}
		_about_self(w, listener, "secret_mod", "", "present_false_self")
		w.burden_claims = claims
		listener.secret_mod = held
		listener.burden_self_known = known
		# Evil speaking over its good self uses the same clearing lines.
		var ev_part: String = str(Presentations.render_evil_override(w, listener, {"type": "good", "a": subject.id}, "partial", false, false, "town", "canonical", {}).get("text", ""))
		check(line.call("present_defend_partial", subject) in ev_part, "%s, evil and partly moved: %s" % [listener.id, ev_part])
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
