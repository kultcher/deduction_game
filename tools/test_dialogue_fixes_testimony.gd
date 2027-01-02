## Dialogue fixes from playtest 13910 (docs/handoff_log.md, 2026-11-05 Claude-Tally).
## Named test_playtest_13910_dialogue until Nov 19 (renamed by what it guards; the provenance above stays).
extends SceneTree
const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const MindDialogue = preload("res://sim/mind_dialogue.gd")
const MindPress = preload("res://sim/mind_press.gd")
const MindAnswers = preload("res://sim/mind_answers.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Social = preload("res://sim/social.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const RecentSightings = preload("res://game/recent_sightings.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error(label)
		print("FAIL: " + label)

func _init() -> void:
	_owned_nights()
	_caught_out_opener()
	_ask_why_free()
	_reading_clause()
	_retold_confessions()
	_saw_nobody_markers()
	_public_sighting_subject()
	_own_standouts()
	_meeting_echo()
	_own_sightings_left_out()
	_minion_spares_demon()
	print("Playtest 13910 dialogue: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _game(seed_v: int = 13910, size: int = 10):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, size)
	return g

func _statements(r: Dictionary) -> Array:
	return r.get("lines", []).map(func(l): return str(l.get("statement", l.get("text", ""))) if l is Dictionary else str(l))

## 1: owning a night out follows what they actually said about it.
func _owned_nights() -> void:
	for said in ["refusal", "alibi", ""]:
		var g = _game()
		var w = g.w
		var n = w.living_good()[0]
		n.role = "warden"
		n.claimed_role = "none"
		n.claim_public = false
		n.max_tier = 0
		n.lied_nights = [0]
		n.dialogue_memory["night_accounts"] = {} if said == "" else {"0": {"kind": said}}
		w.day = 2
		var st: Array = _statements(MindAnswers.answer_gift(w, n, 3))
		var joined: String = " ".join(PackedStringArray(st))
		_check(("whatever I told you" in joined) == (said == "alibi"), "owned-lie line only after a false alibi (%s): %s" % [said, joined])
		_check(("wouldn't say where I was" in joined) == (said == "refusal"), "refusal owned as a refusal (%s)" % said)
		_check(("That's the gift's work" in joined) == (said == ""), "an unasked night is just owned (%s)" % said)
		_check(n.lied_nights.is_empty(), "owned nights are cleared (%s)" % said)

## 2: pressed with a night sighting into a gift reveal, no "you doubt what I saw" opener.
func _caught_out_opener() -> void:
	var g = _game()
	var w = g.w
	var n = w.living_good()[0]
	n.role = "warden"
	n.claimed_role = "none"
	n.claim_public = false
	n.max_tier = 0
	n.secret = {}
	n.secret_mod = ""
	w.day = 2
	n.history[w.time_key(0, C.NIGHT)] = "night:docks"
	n.info_log.append({"role": "warden", "day": 0, "data": {"target": w.living_good()[1].id}, "text": "I stood guard", "shared": false, "true": true})
	var card = {"kind": "sighting", "phase": C.NIGHT, "day": 0, "source": "player", "subject": [n.id], "block": "docks", "text": "You saw them on the Docks."}
	# The first press only owns the night and keeps the gift (the caught-out ladder, Michael,
	# Nov 19); the second names it.
	var soft: Array = _statements(MindPress.press(w, n, card))
	_check(not soft.is_empty() and soft[0].begins_with("Fine, I was out") and not soft.has("All right, you saw me. Here's why I was out."), "first pressed, the soft tier: %s" % str(soft))
	var st: Array = _statements(MindPress.press(w, n, card))
	_check(not st.is_empty() and st[0] == "All right, you saw me. Here's why I was out.", "gift reveal under a night card opens caught out: %s" % str(st))
	var doubted: Array = Voices.VOICES.get(n.id, {}).get("doubted_visual", [])
	_check(not st.any(func(x): return x in doubted), "no doubted-visual stem before a reveal")

## 3: "ask why" with no live hint is free and says so.
func _ask_why_free() -> void:
	var g = _game()
	var w = g.w
	var n = w.living_good()[0]
	n.hints = {}
	_check(not Mind.has_live_hint(w, n), "no hint on record")
	var victim = w.living_good()[1]
	n.hints = {victim.id: {"day": 1, "src": ""}}
	w._kill(victim)
	_check(not Mind.has_live_hint(w, n), "a dead target's hint is not live")
	# Asking about it in a real conversation spends no question (the check used to read a
	# counter nothing had touched).
	if g.state == "approach":
		g.command("decline")
	var t = null
	for x in w.living():
		if x != victim and not x.at_home() and x.busy_with == "" and g.can_see(x):
			t = x
			break
	if t == null:
		_check(false, "someone to talk to")
		return
	t.hints = {victim.id: {"day": 1, "src": ""}}
	g.command("go " + t.id)
	g.command("talk " + t.id)
	var q_before: int = g.questions_left
	var pressed_before: int = t.pressed_today
	g.command("ask why")
	_check(g.state == "talk" and g.questions_left == q_before and t.pressed_today == pressed_before,
		"asking why about a dead target's hint costs no question (%d -> %d left)" % [q_before, g.questions_left])
	t.hints = {w.living_good().filter(func(x): return x != t)[0].id: {"day": w.day, "src": ""}}
	_check(Mind.has_live_hint(w, t), "precondition: the living-target hint counts as live")
	if Mind.has_live_hint(w, t):
		g.command("ask why")
		_check(g.questions_left == q_before - 1, "while a live hint does cost one (%d -> %d left)" % [q_before, g.questions_left])

## 6a: a reading's own time words and full stop aren't doubled by the spoken lead.
func _reading_clause() -> void:
	var g = _game()
	var w = g.w
	var n = w.living_good()[0]
	w.day = 2
	var e = {"day": 1, "role": "monitor", "data": {"block": "square", "walked": true, "role": "surveyor"},
		"text": "I learned that a Surveyor was abroad on the Square last night."}
	var st: String = MindMeeting._info_intent(w, n, e)["statement"]
	_check(st == "Last night, I learned that a Surveyor was abroad on the Square.", "one time phrase, one full stop: %s" % st)
	_check(MindMeeting.reading_body("on Chapel Hill I sensed 1 evil..") == "on Chapel Hill I sensed 1 evil", "reading_body strips closing punctuation")

## 6c: a Confessor's reading is kept in their own voice. Passed on, it carries only what was read
## (playtests 84166, note 2, and 38229, note 3).
func _retold_confessions() -> void:
	var w = _game().w
	var role = load("res://sim/content.gd").role_def("confessor")
	var nm = func(id: String) -> String: return w.by_id[id].name
	var who = w.living_good()[0]
	var bad: Array = []
	var lines: Array = []
	var lines_led: int = 0
	for data in [{"target": who.id, "good": true, "loc": "smithy"}, {"forgot": true, "loc": "chapel"}]:
		for speaker in w.npcs:
			# Built as the role builds it: its own voiced text beside its data.
			var e: Dictionary = {"role": "confessor", "day": 1, "data": data, "text": role._spoken_text(data, nm, speaker.id)}
			var body: String = Social._anonymize_reading_text(w, speaker.id, e) if speaker != who else ""
			for said in [Social.reading_clause(w, e), body, role.content().role_def("medium").medium_text(w, speaker, {"type": "reading", "entry": e}).get_slice("never told us: ", 1)]:
				# A Medium says which night as well, in place of the "in the dark hours" (Michael, Jan 2; playtest 11604).
				if said.begins_with("on the first night, "):
					lines_led += 1
					said = said.trim_prefix("on the first night, ")
					if data.has("forgot"):
						said = said.replace("at the chapel,", "at the chapel in the dark hours,")
				if said == "":
					continue
				if not lines.has(said):
					lines.append(said)
				if ". " in said or said[0] != said[0].to_lower() or "Disappointingly" in said:
					bad.append(said)
	_check(bad.is_empty() and lines.size() == 2 and lines_led == 2 * w.npcs.size(), "every speaker's confession is retold the same plain way: %s %s" % [lines, bad.slice(0, 3)])

## 6b: an alibi that already says "didn't see a soul" isn't followed by "saw nobody".
func _saw_nobody_markers() -> void:
	var jory_alibi: Array = Voices.VOICES.get("jory", {}).get("alibi", [])
	var marked: bool = jory_alibi.any(func(l): return MindDialogue.SAW_NOBODY_MARKERS.any(func(m): return m in str(l).to_lower()))
	_check(marked, "Jory's 'didn't see a soul' alibi is recognised as already answering")

## 7: a public sighting isn't delivered to the person seen.
func _public_sighting_subject() -> void:
	var g = _game()
	var w = g.w
	var goods: Array = w.living_good()
	var speaker = goods[0]
	var subject = goods[1]
	var other = goods[2]
	var fact = {"kind": "sighting", "phase": C.NIGHT, "source": speaker.id, "subject": [subject.id], "block": "market", "day": 1}
	Social.deliver_public_sighting(w, speaker, fact)
	var shares: Array = w.dlog.entries.filter(func(e): return e["type"] == "npc_share" and e["actor"] == speaker.id)
	_check(not shares.any(func(e): return e["target"] == subject.id), "no share line telling the subject about themselves")
	_check(shares.any(func(e): return e["target"] == other.id), "everyone else is told")

## 10: "my stronger suspicion" names only real standouts.
func _own_standouts() -> void:
	var g = _game()
	var w = g.w
	var me = w.living_good()[0]
	var flat := {}
	for p in w.living():
		flat[p.id] = 0.2
	_check(Presentations._own_standouts(w, me.id, flat)["demon_id"] == "", "flat suspicion names nobody")
	var others: Array = w.living().filter(func(p): return p != me)
	var sharp: Dictionary = flat.duplicate()
	sharp[others[0].id] = 0.5
	var pick: Dictionary = Presentations._own_standouts(w, me.id, sharp)
	_check(pick["demon_id"] == others[0].id and pick["accomplice_id"] == "", "a clear standout is named alone")
	sharp[others[1].id] = 0.42
	pick = Presentations._own_standouts(w, me.id, sharp)
	_check(pick["demon_id"] == others[0].id and pick["accomplice_id"] == others[1].id, "two clear standouts are named")
	_check(Presentations._own_standouts(w, me.id, sharp, [others[0].id])["demon_id"] == others[1].id, "the case's own subject is excluded")
	_check(Presentations._standout_exclusions(w, me.id, "x") == ["x"], "a good listener excludes only the case's subject")

## Michael, Dec 15: in a case reply, a Minion never names its own Demon among its standouts;
## the Demon may still name its Minions (bussing is fine).
func _minion_spares_demon() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var minions: Array = w.evil_team().filter(func(m): return m.id != w.demon_id)
		return {"minion": minions[0]} if not minions.is_empty() and w.by_id.has(w.demon_id) else {}, 10)
	_check(not found.is_empty(), "a deal with a Minion and a Demon")
	if found.is_empty():
		return
	var w = found.g.w
	var minion = found.minion
	var demon = w.by_id[w.demon_id]
	var excl: Array = Presentations._standout_exclusions(w, minion.id, "x")
	_check(demon.id in excl and "x" in excl, "a Minion leaves its Demon out (seed %d)" % found.seed)
	var hot := {}
	for p in w.living():
		hot[p.id] = 0.2
	hot[demon.id] = 0.7
	_check(Presentations._own_standouts(w, minion.id, hot, excl)["demon_id"] != demon.id, "a Minion never offers its Demon, even as its hottest suspicion")
	_check(not minion.id in Presentations._standout_exclusions(w, demon.id, "x"), "the Demon may still name its Minion")

## 15: a reason or "X is lying" already said at this meeting is pointed back to.
func _meeting_echo() -> void:
	var g = _game()
	var w = g.w
	var a = w.living_good()[0]
	var b = w.living_good()[1]
	_check(MindMeeting._said_by_other(w, b, "lying:merrin") == "", "nothing said yet")
	MindMeeting._note_said(w, a, "lying:merrin")
	_check(MindMeeting._said_by_other(w, b, "lying:merrin") == a.id, "a second speaker sees the first")
	_check(MindMeeting._said_by_other(w, a, "lying:merrin") == "", "the first speaker isn't their own echo")
	MindMeeting._note_said(w, b, "lying:merrin")
	_check(MindMeeting._said_by_other(w, b, "lying:merrin") == a.id, "the first speaker stays on record")

## 18: "ask about" leaves out sightings you made yourself.
func _own_sightings_left_out() -> void:
	var g = _game()
	var w = g.w
	var speaker = w.living_good()[0]
	var target = w.living_good()[1]
	speaker.traits.discretion = 0.0
	speaker.silenced = false
	w.day = 1
	w.phase = 2
	speaker.beliefs = [{"kind": "saw", "who": target.id, "loc": "", "block": "square", "day": 1, "phase": 1}]
	var mine = [{"kind": "sighting", "source": "player", "subject": [target.id], "day": 1, "phase": 1, "block": "square", "n": 1}]
	var r = {"lines": [], "facts": []}
	RecentSightings.append_to(w, speaker, target, r, mine)
	_check(r.facts.is_empty(), "your own sighting isn't repeated back")
	var r2 = {"lines": [], "facts": []}
	RecentSightings.append_to(w, speaker, target, r2, [])
	_check(not r2.facts.is_empty(), "without your card it is told")
