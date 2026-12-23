## "I couldn't follow this case" (Michael, Dec 22; playtest 38229, said of a 3-report case by two who then
## agreed with it). A listener who runs out of tries at fitting everything they hold together says it only
## of a case with more reports than they can take in at once, and only when it left them unmoved. Good and
## evil answer alike: evil speaks through its good self, on this same route.
##   godot --headless --path . --script res://tools/test_lost_thread.gd
extends SceneTree
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
const Reasoner = preload("res://workshop/reasoner.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## The reply to a case of `size` reports from a listener whose search ran out. The assessment is hand-built
## in the shape workshop/jury_target.gd returns (as test_defend_replies does): the wording is under test,
## not the search.
func _reply(w, listener, subject, ctype: String, size: int, stance: String, already: bool = false) -> Dictionary:
	var ids: Array = range(size).map(func(i): return "c%d" % i)
	var a: Dictionary = {"agreement": 0.1, "stance": stance, "path_kind": "reading", "assessment": {"status": "ok"},
		"case_eval": {"consistent": true, "impossible": false, "posterior": 0.5, "movement": [], "rivals": []},
		"reasoning": {"status": "unresolved", "support_exhausted": false, "support_tested": 24, "limits": Reasoner.profile(listener.traits.get("insight", 0.5)),
			"considered": ids, "ignored": [], "ignored_lines": ["l"], "private_checks": {"fatal": false, "objections": [], "rejected": []}}}
	return Presentations.render_workshop_reply(w, listener, {"type": ctype, "a": subject.id, "at": "Original alignment"},
		[subject.id], a, {"people": [], "listener": {}}, {"selected": ids}, stance, already, false, "canonical", {})

func _init() -> void:
	# Any 10-person deal: the check needs a cast, not a scenario.
	var w = FixtureSeeds.search_deal(func(_g): return {"any": true}, 10)["g"].w
	var voiced: Array = w.npcs.filter(func(n): return Dialogue.has_voice(n.id))
	check(voiced.size() >= 3, "the deal has voiced listeners")
	for listener in voiced:
		var subject = w.npcs.filter(func(n): return n != listener)[0]
		var v: Dictionary = Voices.VOICES[listener.id]
		var lost: String = str(v.present_lost_thread)
		var fits: int = int(Reasoner.profile(listener.traits.get("insight", 0.5)).cards)
		var big: Dictionary = _reply(w, listener, subject, "evil", fits + 1, "reject")
		check(lost in str(big.text) and big.reply_key == "present_lost_thread", "%s, unmoved by %d reports (takes in %d): couldn't follow it: %s" % [listener.id, fits + 1, fits, big.text])
		var full: Dictionary = _reply(w, listener, subject, "evil", fits, "reject")
		check(str(full.text) == str(v.present_unmoved).replace("{target}", subject.name), "%s, unmoved by %d: it doesn't change their mind, and nothing more: %s" % [listener.id, fits, full.text])
		var knew: Dictionary = _reply(w, listener, subject, "evil", 3, "reject", true)
		check(knew.reply_key == "present_already", "%s, who thought so already, says that: %s" % [listener.id, knew.text])
		for stance in ["accept", "partial"]:
			for size in [3, fits + 1]:
				var moved: Dictionary = _reply(w, listener, subject, "evil", size, stance)
				var own: String = "present_accept_open" if stance == "accept" else "present_partial"
				check(str(moved.text) == str(v[own]).replace("{target}", subject.name), "%s, %s by %d reports: just the usual line: %s" % [listener.id, "convinced" if stance == "accept" else "partly convinced", size, moved.text])
		# A case that clears someone gets that kind of line.
		var clears: Dictionary = _reply(w, listener, subject, "good", 3, "reject")
		check(not (lost in str(clears.text)) and str(clears.text) == str(v[Presentations.clear_key(listener.id, "present_unmoved")]).replace("{target}", subject.name), "%s, unmoved by a case that clears %s: %s" % [listener.id, subject.name, clears.text])
	print("Lost thread: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
