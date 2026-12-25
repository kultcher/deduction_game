## Withheld readings, NPC side (docs/design/withheld_readings.md; Michael, Nov 22 and 28):
##   - asking in private: a good NPC that heard someone claim an information gift a day or more
##     ago, with no reading heard since, sometimes asks for it (Tuning.Social.ASK_PRIVATE_*),
##     once per pair per day; never for a claim made today, a reading already heard, or a gift
##     that reads only after a hanging; never an evil asker;
##   - the answer goes to the asker alone: shared, or held back (deferred with a reason, or
##     deflected); a bluffer with a made-up reading answers;
##   - pressing at the meeting: a confident good NPC presses a suspected public claimant that
##     has gone a day without a reading (Tuning.Meeting.PRESS_WITHHELD_*), once per meeting;
##   - every refusal, the Demonologist's "Call on" included, is on w.withheld_refusals in the
##     shape agreed with Lantern, and gets shared_at when the reading comes out.
##   godot --headless --path . --script res://tools/test_withheld_asks.gd
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const DEAL_LIMIT = 12
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Withheld = preload("res://sim/mind_withheld.gd")
const MindCallOn = preload("res://sim/mind_call_on.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Gifts = preload("res://sim/gifts.gd")

const Draw = preload("res://tools/fixtures/decision_draw.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Social = preload("res://sim/social.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


func _private_reading(n) -> bool:
	if n.claim_public or n.info_log.size() != 1:
		return false
	var e: Dictionary = n.info_log[0]
	return e.role == n.role and e.day == 0 and not e.get("shared", false) and not e.get("disowned", false)


# Codex on #1020. Inspect only initial roles, readings and prior knowledge.
# The first match is final even if the action or its delivery later fails.
func _cast(g, scenario: Callable) -> Dictionary:
	var w = g.w
	var a = w.living_with_role("gravedigger")
	var c = w.living_with_role("clerk")
	var other = w.living_with_role("archivist")
	if a == null or c == null or other == null or not _private_reading(c):
		return {}
	if not a.info_log.is_empty() or w.evil_plan.bluffs.get(w.demon().id) != "seer":
		return {}
	if scenario in [_answers, _asks, _late]:
		var key := "reading:%d:%s" % [c.info_log[0].day, c.role]
		if Social._told(c, a, key) or Social._told(c, other, key):
			return {}
		if w.living().any(func(n): return not n.known_claims.get(c.id, {}).get("readings", []).is_empty()):
			return {}
	if scenario == _bluff:
		var d = w.demon()
		var ready := func(e):
			return e.role == "seer" and e.get("fake", false) and not e.get("shared", false) \
				and not e.get("disowned", false) and not Social._told(d, a, "reading:%d:seer" % e.day)
		if d.claim_public or not d.info_log.any(ready):
			return {}
	if scenario in [_press, _beloved] and not _private_reading(other):
		return {}
	if scenario == _beloved:
		var who := Gifts.implicated(other.info_log[0])
		if who.is_empty() or who.size() > 2 or other.id in who or not w.by_id.has(who[0]):
			return {}
		if w.living_good().filter(func(n): return n.secret_mod == "unrequited").size() != 1:
			return {}
	return {"asker": a, "clerk": c, "archivist": other}


# #627 moved the old refusal sample when morning approaches changed. Check the
# actual closed-claimant probability and both outcomes, independent of that sample.
func _init() -> void:
	for scenario in [_asks, _answers, _bluff, _press, _beloved, _call_on, _sightings, _late]:
		var sc = ScriptDef.default_script()
		sc.forced = ["clerk", "archivist", "gravedigger"]
		if scenario == _beloved:
			sc.forced.append("unrequited")
		else:
			sc.secrets.erase("unrequited")
		sc.forced_bluffs = ["seer"]
		if not sc.ok(7):
			_check(false, str(sc.check(7).errors))
			break
		var deal := FixtureSeeds.search_deal(_cast.bind(scenario), 7, FixtureSeeds.SEEDS_FROM, DEAL_LIMIT, sc)
		if deal.is_empty():
			_check(false, "%s: no eligible cast and private readings in %d deals" % [scenario.get_method(), DEAL_LIMIT])
			continue
		var w = deal.g.w
		w.day = 2
		w.phase = C.EVENING
		w.dlog.live_feed.enabled = true
		var c = deal.clerk
		var a = deal.asker
		# Each scenario supplies its own observations and claims.
		for n in [a, c, deal.archivist]:
			n.beliefs = n.beliefs.filter(func(b): return b.get("kind") != "saw")
			n.known_claims.clear()
		w.meeting = {"pending": {}, "nominated": [], "results": [], "nominators": [], "block": "", "block_count": 0}
		print("Scenario ", scenario.get_method(), " deal ", deal.seed)
		scenario.call(w, a, c, deal.archivist)
	print("Withheld asks: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _claim(a, c, role: String) -> void:
	a.known_claims[c.id] = {"role": role, "readings": [], "via": c.id, "first_claimed_day": 1}


func _probability(w, topic: String, expected: float) -> void:
	var rolls = w.dlog.trace_events().filter(func(ev): return ev.type == "decision" and ev.data.kind == topic)
	_check(rolls.size() == 1 and is_equal_approx(rolls[0].data.details.probability, expected), "%s probability %.4f" % [topic, expected])


func _blocked(w, a, c, label: String) -> void:
	var draw := Draw.new(w, a.id, "ask_withheld_private", null, c.id, "", -1, false)
	var asked := Withheld.maybe_ask_private(w, a, c)
	_check(draw.finish(w) and not asked, label)


func _asks(w, a, c, other) -> void:
	_claim(a, c, c.role)
	a.known_claims[c.id].first_claimed_day = w.day
	_blocked(w, a, c, "today's claim")
	a.known_claims[c.id].first_claimed_day = 1
	a.known_claims[c.id].readings = [c.info_log[0]]
	_blocked(w, a, c, "already heard")
	_claim(a, c, "gravedigger")
	_blocked(w, a, c, "no hanging")
	_claim(w.demon(), c, c.role)
	_blocked(w, w.demon(), c, "evil asker")
	_claim(a, c, c.role)
	a.traits.insight = 0.75
	a.suspicion[c.id] = 0.4
	var p: float = Tuning.Social.ASK_PRIVATE_BASE + 0.4 * Tuning.Social.ASK_PRIVATE_WARY + 0.75 * Tuning.Social.ASK_PRIVATE_INSIGHT
	w.dlog.configure_trace(true)
	var draw := Draw.new(w, a.id, "ask_withheld_private", p, c.id)
	var asked := Withheld.maybe_ask_private(w, a, c)
	_check(draw.finish(w) and not asked, "ask rejects equality")
	_probability(w, "ask_withheld_private", p)
	draw = Draw.new(w, a.id, "ask_withheld_private", p - 0.001, c.id)
	Social.converse(w, a, c, "evening")
	_check(draw.finish(w) and a.dialogue_memory.get("withheld_asked", {}).get(c.id) == w.day, "conversation asks below threshold")
	# Hold knowledge constant so hearing the answer cannot mask a missing pair guard.
	_claim(a, c, c.role)
	_blocked(w, a, c, "same pair cannot ask twice")
	_claim(other, c, c.role)
	_check(not Withheld.private_claim(w, other, c).is_empty(), "another asker still eligible")
	w.day += 1
	_check(not Withheld.private_claim(w, a, c).is_empty(), "pair eligible tomorrow")


func _record(w, asker: String, c, role: String, day: int, venue: String) -> Dictionary:
	if w.withheld_refusals.size() != 1:
		_check(false, "expected one %s refusal" % venue)
		return {}
	var r: Dictionary = w.withheld_refusals[0]
	_check(r.claimant == c.id and r.asker == asker and r.claim == {"day": day, "role": role}
		and r.day == w.day and r.tick == Withheld.tick(w) and r.venue == venue
		and r.known_to == ([asker] if venue == "private" else ["public"]) and r.tick is int and not r.has("shared_at")
		and ((r.kind == "deferred" and r.reason in ["distrust", "friend", "burden"]) or (r.kind == "deflected" and r.reason == "")), "refusal identity, reason and audience")
	return r


func _answers(w, a, c, other) -> void:
	_claim(a, c, c.role)
	c.traits.privacy = 1.0
	c.npc_trust[a.id] = 0.0
	c.pressure = 0.0
	var claim := Withheld.private_claim(w, a, c)
	var weight: float = Tuning.Social.SHARE_READING_PRESSURE_SCALE * Tuning.Meeting.CALL_ON_PRESSURE_BUMP
	var p: float = weight / (weight + Tuning.Social.IDLE_CHAT_WEIGHT)
	_check(p <= 0.4, "closed claimant refuses at least three times in five")
	w.dlog.configure_trace(true)
	var draw := Draw.new(w, c.id, "answer_withheld_private", p, a.id)
	var answer := Withheld.answer_private(w, c, a, claim)
	_check(draw.finish(w) and answer.outcome == "deferred" and answer.reason == "distrust", "closed claimant defers at equality")
	_probability(w, "answer_withheld_private", p)
	var rec := _record(w, a.id, c, c.role, c.info_log[0].day, "private")
	_check(a.known_claims[c.id].readings.is_empty() and c.pressure == 0.0, "no delivery or lingering pressure")
	c.traits.privacy = 0.0
	c.npc_trust[a.id] = 1.0
	c.pressure = 1.0
	draw = Draw.new(w, c.id, "answer_withheld_private", 0.0, a.id)
	answer = Withheld.answer_private(w, c, a, claim)
	_check(draw.finish(w) and answer.outcome == "shared" and rec.get("shared_at") is int, "later answer closes refusal")
	_check(a.known_claims[c.id].readings.size() == 1 and w.living().all(func(n): return n == a or n == c or n.known_claims.get(c.id, {}).get("readings", []).is_empty()), "only asker hears it")
	_claim(other, c, c.role)
	c.npc_trust[other.id] = 1.0
	draw = Draw.new(w, c.id, "answer_withheld_private", 1.0, other.id)
	answer = Withheld.answer_private(w, c, other, Withheld.private_claim(w, other, c))
	_check(draw.finish(w) and answer.outcome == "deflected" and answer.reason == "", "no excuse for trusted asker")


func _bluff(w, a, _c, _other) -> void:
	var d = w.demon()
	_claim(a, d, "seer")
	var draw := Draw.new(w, d.id, "answer_withheld_private", null, a.id, "", -1, false)
	var answer := Withheld.answer_private(w, d, a, Withheld.private_claim(w, a, d))
	_check(draw.finish(w) and answer.outcome == "shared" and a.known_claims[d.id].readings.size() == 1
		and a.known_claims[d.id].readings[0].role == "seer" and d.info_log.any(func(e): return e.role == "seer" and e.get("fake", false)), "bluffer gives its fabricated reading without willingness roll")


func _public(w, a, c) -> void:
	c.claim_public = true
	c.claimed_role = c.role
	w.public_claims.append({"day": 1, "who": c.id, "role": c.role})
	a.traits.confidence = Tuning.Meeting.PRESS_WITHHELD_CONFIDENCE_MIN
	a.suspicion[c.id] = Tuning.Meeting.GOOD_ACCUSE_MIN_SUSP


func _window(w, n) -> void:
	n.beliefs.append({"kind": "saw", "day": 1, "phase": C.NIGHT, "who": w.demon().id,
		"block": n.home_block, "loc": "", "how": "window", "detail": "leaving_home"})


func _no_press(w, a, c, label: String) -> void:
	var draw := Draw.new(w, a.id, "press_withheld", null, c.id, "", -1, false)
	var pressed := Withheld.meeting_press(w, a, [], [])
	_check(draw.finish(w) and not pressed, label)


func _press(w, a, c, other) -> void:
	_public(w, a, c)
	a.traits.confidence -= 0.01
	_no_press(w, a, c, "below confidence floor")
	a.traits.confidence = Tuning.Meeting.PRESS_WITHHELD_CONFIDENCE_MIN
	a.suspicion[c.id] -= 0.01
	_no_press(w, a, c, "below suspicion floor")
	a.suspicion[c.id] = Tuning.Meeting.GOOD_ACCUSE_MIN_SUSP
	w.public_claims[-1].day = w.day
	_no_press(w, a, c, "no press on day of claim")
	w.public_claims[-1].day = 1
	var p: float = Tuning.Meeting.PRESS_WITHHELD_SCALE * a.traits.confidence
	w.dlog.configure_trace(true)
	var draw := Draw.new(w, a.id, "press_withheld", p, c.id)
	var pressed := Withheld.meeting_press(w, a, [], [])
	_check(draw.finish(w) and not pressed, "press rejects equality")
	_probability(w, "press_withheld", p)
	_window(w, c)
	c.traits.discretion = 0.0
	c.traits.confidence = 1.0
	_check(not other.heard.has("sighting:%s:1" % w.demon().id), "fresh sighting")
	var lines := []
	var facts := []
	draw = Draw.new(w, a.id, "press_withheld", p - 0.001, c.id)
	pressed = Withheld.meeting_press(w, a, lines, facts)
	_check(draw.finish(w) and pressed and w.meeting.get("withheld_pressed") == a.id, "press at both eligibility floors")
	_check(lines.size() >= 2 and lines[0].speaker == a.id and lines.slice(1).all(func(l): return l.speaker == c.id), "presser and claimant speak in order")
	# #588. A bystander must hear it from the claimant, not the presser.
	var key := "sighting:%s:1" % w.demon().id
	_check(facts.any(func(f): return f.get("kind") == "sighting" and f.source == c.id and f.subject == [w.demon().id] and f.day == 1)
		and other.heard.has(key), "claimant's sighting reaches a bystander")
	# Use a second, still-owing claimant so disclosure cannot mask a broken cap.
	_public(w, c, other)
	_no_press(w, c, other, "no second press, even from another speaker")
	w.meeting.erase("withheld_pressed")
	draw = Draw.new(w, c.id, "press_withheld", 1.0, other.id)
	pressed = Withheld.meeting_press(w, c, [], [])
	_check(draw.finish(w) and not pressed, "same candidate eligible after meeting reset")


func _beloved(w, a, _clerk, c) -> void:
	if c.info_log.size() != 1 or c.info_log[0].role != c.role or c.info_log[0].get("shared", false):
		_check(false, "expected one private Archivist reading")
		return
	var implicated := Gifts.implicated(c.info_log[0])
	var carriers = w.living_good().filter(func(n): return n.secret_mod == "unrequited")
	if carriers.size() != 1 or implicated.is_empty() or implicated.size() > 2 or c.id in implicated:
		_check(false, "need one Unrequited and a narrow Archivist reading")
		return
	# Keep one burden in play. Place it on the Archivist with a named beloved.
	carriers[0].secret_mod = ""
	carriers[0].beloved = ""
	c.secret_mod = "unrequited"
	c.beloved = implicated[0]
	_public(w, a, c)
	var draw := Draw.new(w, a.id, "press_withheld", 0.0, c.id)
	var pressed := Withheld.meeting_press(w, a, [], [])
	_check(draw.finish(w) and pressed and not c.info_log[0].shared, "Unrequited protects the beloved")
	_record(w, a.id, c, c.role, c.info_log[0].day, "meeting")


func _quiet(n) -> void:
	n.traits.privacy = 1.0
	n.traits.composure = 1.0
	n.traits.confidence = 0.0
	n.traits.discretion = 1.0
	n.trust = 0.0
	n.pressure = 0.0


func _call_on(w, _a, c, _other) -> void:
	_quiet(c)
	var draw := Draw.new(w, c.id, "claim", 1.0)
	var answer := MindCallOn.respond(w, c)
	_check(draw.finish(w) and answer.outcome in ["deferred", "deflected"], "declines player's Call on")
	var rec := _record(w, "player", c, c.role, c.info_log[0].day, "meeting")
	MindMeeting._public_disclosure(w, c, [], [])
	_check(c.info_log[0].shared and rec.get("shared_at") is int, "public disclosure closes the player's refusal")


func _sightings(w, a, _c, _other) -> void:
	_quiet(a)
	_window(w, a)
	var answer := MindCallOn.respond(w, a)
	_check(answer.outcome in ["deferred", "deflected"], "holds back a window sighting")
	var rec := _record(w, "player", a, "", 1, "meeting")
	a.traits.discretion = 0.0
	a.traits.confidence = 1.0
	var facts := []
	MindMeeting._volunteer_night_sightings(w, a, [], facts)
	_check(facts.size() == 1 and facts[0].kind == "sighting" and rec.get("shared_at") is int, "volunteering closes the sighting refusal")


func _late(w, a, c, _other) -> void:
	_claim(a, c, c.role)
	var e: Dictionary = c.info_log[0]
	a.known_claims[c.id].readings = [e]
	c.alive = false
	_quiet(a)
	var draw := Draw.new(w, a.id, "late_relay", 1.0)
	var answer := MindCallOn.respond(w, a)
	_check(draw.finish(w) and answer.outcome in ["deferred", "deflected"], "holds back a dead reader's report")
	var rec := _record(w, "player", a, c.role, e.day, "meeting")
	draw = Draw.new(w, a.id, "late_relay", 0.0)
	var facts := []
	MindMeeting._late_relay(w, a, [], facts)
	_check(draw.finish(w) and facts.size() == 1 and facts[0].via == a.id and rec.get("shared_at") is int, "relay closes the dead reader's refusal")
