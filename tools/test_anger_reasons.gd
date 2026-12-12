## Anger reasons (Michael, Nov 19). When distrust makes an NPC refuse, it says why: the
## grievance the player has repaired least, in its own voice (anger_<id>), in place of the
## generic refusal line. An apologised incident is passed over; with no grievance a line
## covers, the old refusal line stays.
extends SceneTree
const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const Voices = preload("res://sim/dialogue_voices.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	_ids()
	_voiced()
	print("Anger reasons: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _ids() -> void:
	var cases = {
		"the Demonologist nominated me": "nominated_me",
		"the Demonologist voted to hang me": "voted_to_hang_me",
		"the Demonologist overruled my nomination": "overruled_my_nomination",
		"the Demonologist spared ab, whom I suspect": "spared_my_suspect",
		"the Demonologist pressed me with evidence": "pressed_with_evidence",
		"the Demonologist pressed me before the town without cause": "pressed_before_town",
		"pressed with 4 questions today": "too_many_questions",
		"the Demonologist guessed my gift wrong (clerk; 2 wrong so far)": "guessed_my_gift_wrong",
		"the Demonologist broke my confidence (card #3) at the meeting": "broke_my_confidence",
		"the Demonologist spread my secret": "spread_my_secret",
		"the Demonologist broke their word (ward)": "broke_your_word",
		"the presented reports argue against the claim": "argued_against_me",
		"the doubted reading holds up": "argued_against_me",
		"the Demonologist padded a case with thin circumstantial smears": "padded_case",
		"grief: the Demonologist nominated ab": "nominated_my_friend",
		"grief: the Demonologist voted to hang ab": "hanged_my_friend",
		"player accused ab": "accused_my_friend",
		"the Demonologist backed hanging ab, an innocent friend": "backed_hanging",
		"the Demonologist spared ab, whom I trust": "",
		"a civil conversation with the Demonologist": ""}
	var seen: Dictionary = {}
	var ok: bool = true
	for why in cases:
		var got: String = Mind.anger_id(why)
		if got != cases[why]:
			ok = false
			print("  %s -> %s (expected %s)" % [why, got, cases[why]])
		if got != "":
			seen[got] = true
	_check(ok, "each known player action maps to its anger reason, and nothing else does")
	_check(seen.size() == 17, "all 17 reasons are reachable (%d)" % seen.size())
	var missing: Array = []
	for id in seen:
		for v in Voices.VOICES:
			if not Voices.VOICES[v].has("anger_" + id):
				missing.append("%s/%s" % [v, id])
	_check(missing.is_empty(), "every voice has a line for every reason %s" % [missing])
	_check(Mind.ANGER_FALLBACKS.size() == 18 and seen.keys().all(func(k): return Mind.ANGER_FALLBACKS.has(k)), "and every reason has its approved plain form")

func _case():
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(54875, 10)
	g.w.day = 2
	return g

func _refusal(w, n) -> Dictionary:
	n.distrust_explained_day = -1
	var lines: Array = []
	Mind._append_distrust(w, n, lines)
	return lines[0] if lines.size() == 1 else {}

func _voiced() -> void:
	var g = _case()
	var w = g.w
	var n = w.living_good()[0]
	var friend = w.living_good()[1]
	n.trust = 0.9
	Mind.set_trust(w, n, n.trust - 0.3, "the Demonologist nominated me")
	w.day = 3
	Mind.set_trust(w, n, n.trust - 0.15, "the Demonologist pressed me with evidence")
	n.trust = 0.05
	var line: Dictionary = _refusal(w, n)
	var want: String = Voices.VOICES[n.id]["anger_nominated_me"].replace("{day}", "second day")
	_check(line.get("text", "") == want or line.get("text", "").begins_with(want.substr(0, 12)), "the refusal names the grievance repaired least, in the NPC's voice (\"%s\")" % line.get("text", ""))
	_check("{" not in str(line.get("text", "")), "every slot in the line is filled")
	_check(str(line.get("statement", "")) == "You put me up for hanging on the second day. I haven't forgotten.", "its statement is the approved plain form, filled the same way")
	n.grievances[0]["repaired"] = 0.2
	line = _refusal(w, n)
	_check(str(line.get("statement", "")) == Mind.ANGER_FALLBACKS["pressed_with_evidence"], "once the nomination is mostly repaired, the larger standing grievance speaks")
	n.grievances[1]["apologised"] = true
	line = _refusal(w, n)
	_check(str(line.get("statement", "")) == "You put me up for hanging on the second day. I haven't forgotten.", "an apologised incident is passed over")
	# A line that names someone names them.
	n.grievances.clear()
	w.day = 2
	Mind.set_trust(w, n, 0.9, "test")
	Mind.set_trust(w, n, 0.5, "the Demonologist overruled my nomination")
	Mind.tag_grievance(w, n, "the Demonologist overruled my nomination", {"subject": friend.id})
	n.trust = 0.05
	line = _refusal(w, n)
	_check(friend.name in str(line.get("text", "")), "an overruled nomination names the nominee (\"%s\")" % line.get("text", ""))
	n.grievances.clear()
	Mind.set_trust(w, n, 0.9, "test")
	Mind.set_trust(w, n, 0.5, "the Demonologist broke their word (vigil)")
	n.trust = 0.05
	line = _refusal(w, n)
	# A vigil is a Lookout to the player (#692): the line says "lookout", never "vigil" (Seneschal, Dec 11).
	_check("lookout" in str(line.get("text", "")) and not ("vigil" in str(line.get("text", ""))) and "{" not in str(line.get("text", "")), "a broken promise names what was promised, as the player knows it (\"%s\")" % line.get("text", ""))
	# With its block remembered, a broken Lookout has one line naming the block, whatever the
	# player did instead (Michael, Dec 12).
	Mind.tag_grievance(w, n, "the Demonologist broke their word (vigil)", {"block": "docks"})
	n.distrust_memory = {}
	line = _refusal(w, n)
	var lk: String = str(line.get("text", ""))
	_check("watch the Docks" in lk and "{" not in lk, "a broken Lookout names the block it was promised on (\"%s\")" % lk)
	_check(Mind.anger_reason(w, n).get("id", "") == "broke_lookout", "and speaks as broke_lookout")
	var missing_lk: Array = Voices.VOICES.keys().filter(func(v): return not Voices.VOICES[v].has("anger_broke_lookout"))
	_check(missing_lk.is_empty() and Mind.ANGER_FALLBACKS.has("broke_lookout"), "every voice and the plain form have the Lookout line %s" % [missing_lk])
	# A fully repaid incident no longer speaks.
	n.grievances[0]["repaired"] = n.grievances[0]["drop"]
	n.distrust_memory = {}
	line = _refusal(w, n)
	_check(str(line.get("statement", "")) == "You're an outsider, I'm not sure I can trust you.", "a grievance fully repaid by fading no longer speaks")
	# Question fatigue speaks only on its own day.
	n.grievances.clear()
	Mind.set_trust(w, n, 0.9, "test")
	Mind.set_trust(w, n, 0.5, "pressed with 4 questions today")
	n.trust = 0.05
	line = _refusal(w, n)
	_check(str(line.get("statement", "")) == Mind.ANGER_FALLBACKS["too_many_questions"], "too many questions today speaks today")
	w.day += 1
	line = _refusal(w, n)
	_check(str(line.get("statement", "")) != Mind.ANGER_FALLBACKS["too_many_questions"], "but not the next day")
	w.day -= 1
	# No grievance a line covers: the old refusal.
	n.grievances.clear()
	n.distrust_memory = {}
	n.trust = 0.05
	line = _refusal(w, n)
	_check(str(line.get("statement", "")) == "You're an outsider, I'm not sure I can trust you.", "with no grievance, the outsider line stays")
	# Above the threshold nothing is said.
	n.trust = Tuning.Trust.DISTRUST_EXPLAIN_THRESHOLD + 0.1
	_check(_refusal(w, n).is_empty(), "a trusting NPC says no distrust line at all")
