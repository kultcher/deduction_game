## The player's answer draws out what the asker holds about the person named (Michael, Dec 17;
## sim/answer_disclosure.gd): its own sighting or reading, or hearsay, framed as backing the player's
## word or cutting against it; never what the town or the player already has; once a day.
##   godot --headless --path . --script res://tools/test_answer_disclosure.gd
## One passive 7-NPC deal at its second meeting, found with FixtureSeeds (setup only: a good soul saw
## someone out on the first night and hasn't told it). Openness is a controlled input: the asker's
## trust in the player is raised with Mind.set_trust, as rapport would raise it. The answers go through
## NpcQuestions.answer, the function the game's answer command calls.
extends SceneTree
const MindAnswers = preload("res://sim/mind_answers.gd")

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")
const Social = preload("res://sim/social.gd")
const NpcQuestions = preload("res://sim/npc_questions.gd")
const AnswerDisclosure = preload("res://sim/answer_disclosure.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var fails = 0
var checks = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## An untold night sighting of someone living, from a good soul: {"n", "b"}.
static func _untold_sighting(w) -> Dictionary:
	for n in w.living_good():
		for b in n.beliefs:
			if str(b.get("kind", "")) == "saw" and int(b.get("phase", -1)) == C.NIGHT and int(b.get("day", -1)) < int(w.day) \
					and w.by_id.has(str(b.get("who", ""))) and w.by_id[str(b.who)].alive and str(b.who) != n.id \
					and not n.told_to.has("player|saw:%s:%d" % [b.who, int(b.day)]) and not n.told_to.has(Mind.MindMeeting._town_sighting_key(n, b)) \
					and Mind.MindMeeting._public_sighting_allowed(w, n, b):
				return {"n": n, "b": b}
	return {}

func _init() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var s: Dictionary = _untold_sighting(g.w)
		return s if not s.is_empty() and g.w.living_good().size() >= 3 else {})
	_check(not found.is_empty(), "a passive 7-NPC deal has a good soul with an untold night sighting at its second meeting")
	if not found.is_empty():
		var w = found.g.w
		var n = found.n
		var b: Dictionary = found.b
		var x = w.by_id[str(b.who)]
		_open(w, n)
		_finds(w, n, x)
		_hearsay(w, n, x, b)   # before the asker tells the player itself: then the player has it
		_guards_and_reading(w, n, x, b)
		_tells(w, n, x, b)
		_evil_rule(w)
		_lie_reason(w)
		_alibi_drawn_out()
	print("Answer disclosure: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## Rapport raised: open enough to tell a sighting with the bonus.
func _open(w, n) -> void:
	Mind.set_trust(w, n, 1.0, "test: rapport built up")
	var tier: int = Mind.MindDialogue._target_tier(w, n, 0, Tuning.Questions.ANSWER_DISCLOSURE_OPENNESS)
	_check(tier >= 3, "%s, trusting the player, is open enough with the bonus (tier %d)" % [n.name, tier])


## The framing follows the asker's own view, as its reply gave it: a sighting of someone out at night
## backs a view that they're evil and cuts against one that they're good, or no view at all.
func _finds(w, n, x) -> void:
	var view: String = AnswerDisclosure._view(w, n, x.id, "evil")
	var d: Dictionary = AnswerDisclosure.find(w, n, [["evil", x.id]])
	_check(str(d.get("kind", "")) == "sighting", "naming %s a suspect draws out %s's sighting" % [x.name, n.name])
	_check(bool(d.get("backs", false)) == (view == "evil"), "framed by %s's own view of %s (%s): %s" % [n.name, x.name, view if view != "" else "none", "why" if d.get("backs", false) else "still"])
	var d2: Dictionary = AnswerDisclosure.find(w, n, [["good", x.id]])
	_check(bool(d2.get("backs", false)) == (AnswerDisclosure._view(w, n, x.id, "good") == "evil"), "and the same view frames it whichever way the player named them")
	var other = w.living().filter(func(p): return p != n and p != x)[0]
	_check(AnswerDisclosure.find(w, n, [["evil", other.id]]).is_empty() or str(AnswerDisclosure.find(w, n, [["evil", other.id]]).get("target", "")) == other.id,
		"naming someone else draws out only what it holds of them")


## Told through the answer: the framing and the sighting, on the board, marked told; once a day.
func _tells(w, n, x, b: Dictionary) -> void:
	var r: Dictionary = NpcQuestions.answer(w, n, {"q": "suspect", "target": "", "answers": "person"}, {"id": x.id})
	var said: String = " | ".join(PackedStringArray(r.lines.map(func(l): return str(l.get("statement", l.get("text", ""))))))
	var frame: String = "And I'll tell you why." if AnswerDisclosure._view(w, n, x.id, "evil") == "evil" else "Still, there's something you should know."
	_check(said.contains(frame) and said.contains(x.name), "answering that %s is the top suspect, %s tells what it saw (%s)" % [x.name, n.name, said])
	_check(r.facts.any(func(f): return str(f.get("kind", "")) == "sighting" and x.id in f.get("subject", [])), "and it goes on the board")
	_check(n.told_to.has("player|saw:%s:%d" % [x.id, int(b.day)]), "marked told to the player")
	_check(w.dlog.entries.any(func(e): return str(e.get("type", "")) == "answer_disclosure" and str(e.get("actor", "")) == n.id), "and logged")
	var again: Dictionary = NpcQuestions.answer(w, n, {"q": "sure_good", "target": "", "answers": "person"}, {"id": x.id})
	_check(again.facts.is_empty(), "once a day: a second answer draws out nothing more")


## Hearsay counts too: a listener told of the sighting may pass it to the player, by the same rule.
func _hearsay(w, n, x, b: Dictionary) -> void:
	var l = w.living_good().filter(func(p): return p != n and p != x)[0]
	Social._deliver(w, n, l, {"kind": "sighting", "about": x.id, "block": b.block, "day": int(b.day), "from": n.id, "key": "sighting:%s:%d" % [x.id, int(b.day)]})
	Mind.set_trust(w, l, 1.0, "test: rapport built up")
	var tier: int = Mind.MindDialogue._target_tier(w, l, 0, Tuning.Questions.ANSWER_DISCLOSURE_OPENNESS)
	var d: Dictionary = AnswerDisclosure.find(w, l, [["good", x.id]])
	if tier < 3:
		_check(d.is_empty(), "%s, not open enough (tier %d), keeps it" % [l.name, tier])
		return
	_check(str(d.get("kind", "")) == "hearsay", "%s, told of the sighting, may pass it to the player when they vouch for %s (%s)" % [l.name, x.name, d.get("kind", "")])
	# Once the town has it, it isn't drawn out.
	l.dialogue_memory["answer_disclosed_day"] = -1
	for h in l.hearsay:
		if str(h.get("about", "")) == x.id:
			h["public"] = true
	var d2: Dictionary = AnswerDisclosure.find(w, l, [["good", x.id]])
	_check(str(d2.get("kind", "")) != "hearsay", "hearsay the town already heard isn't drawn out")


## Evil tells only what misleads: a good soul made out evil, one of its own made out good.
func _evil_rule(w) -> void:
	var evil: Array = w.living().filter(func(p): return p.is_evil())
	var ev = evil[0]
	var good = w.living_good()[0]
	_check(AnswerDisclosure._evil_tells(w, ev, good.id, "evil") and not AnswerDisclosure._evil_tells(w, ev, good.id, "good"),
		"%s (evil) would tell what makes %s out evil, never what clears them" % [ev.name, good.name])
	var mates: Array = evil.filter(func(p): return p != ev)
	if not mates.is_empty():
		_check(AnswerDisclosure._evil_tells(w, ev, mates[0].id, "good") and not AnswerDisclosure._evil_tells(w, ev, mates[0].id, "evil"),
			"and what clears its teammate %s, never what tells against them" % mates[0].name)
	_check(AnswerDisclosure._evil_tells(w, good, ev.id, "evil") and AnswerDisclosure._evil_tells(w, good, ev.id, "good"), "a good soul tells either way")


## Review fixes: Unrequited withholding on sightings, contradiction gating, vote view, and told_readings sync.
func _guards_and_reading(w, n, x, b: Dictionary) -> void:
	# Unrequited under the spell never reveals a beloved's outing via answer disclosure.
	var prev_mod = n.secret_mod
	var prev_bel = n.beloved
	n.secret_mod = "unrequited"
	n.beloved = x.id
	_check(AnswerDisclosure._sighting(w, n, x.id).is_empty(), "an Unrequited %s withholds a sighting of their beloved %s" % [n.name, x.name])
	n.secret_mod = prev_mod
	n.beloved = prev_bel
	_check(not AnswerDisclosure._sighting(w, n, x.id).is_empty(), "and restores the sighting once outside the spell")
	# Vote yes framing stays backing even below AGREE_MIN_SUSP.
	_check(AnswerDisclosure._view(w, n, x.id, "evil", "vote") == "evil", "vote yes keeps backing view regardless of suspicion floor")
	# Going back on an earlier word does not draw out private evidence.
	var saver: Array = n.player_answers.duplicate(true)
	var trust_save: float = n.trust
	var grieves_save: Array = n.grievances.duplicate(true)
	n.player_answers.append({"day": int(w.day), "kind": "sure_good", "target": x.id})
	var r_contra: Dictionary = NpcQuestions.answer(w, n, {"q": "suspect", "target": "", "answers": "person"}, {"id": x.id})
	_check(r_contra.facts.is_empty() and int(n.dialogue_memory.get("answer_disclosed_day", -1)) != int(w.day),
		"contradicting %s on %s does not draw out a disclosure" % [n.name, x.name])
	n.player_answers = saver
	n.player_words.erase(x.id)
	Mind.set_trust(w, n, trust_save, "test restore")
	n.grievances = grieves_save
	n.told_to.erase("player|saw:%s:%d" % [x.id, int(b.day)])
	# Disclosing info_log[0] via AnswerDisclosure advances told_readings and max_tier.
	for h in w.living_good():
		if h != n and not h.info_log.is_empty():
			var e: Dictionary = h.info_log[0]
			var orig_tr: int = h.told_readings
			var orig_mt: int = h.max_tier
			var orig_mem: Dictionary = h.dialogue_memory.get("told_player_readings", {}).duplicate(true)
			h.told_readings = 0
			h.max_tier = 3
			h.dialogue_memory["told_player_readings"] = {}
			AnswerDisclosure.tell(w, h, {"kind": "reading", "i": 0, "e": e, "direction": "evil", "target": x.id, "backs": true})
			_check(h.told_readings >= 1 and h.max_tier >= 4, "disclosing a reading advances told_readings (%d) and max_tier (%d)" % [h.told_readings, h.max_tier])
			h.told_readings = orig_tr
			h.max_tier = orig_mt
			h.dialogue_memory["told_player_readings"] = orig_mem
			h.dialogue_memory.erase("answer_disclosed_day")
			break


## A made-up reading told this way is logged as a lie with its reason on the entry (every lie has a
## logged reason; Beadle on #1077). Uses a made-up reading an evil soul in the deal already carries.
func _lie_reason(w) -> void:
	var teller = null
	var idx: int = -1
	# Prefer one past the first entry, so telling it is out of order (Codex on #1077).
	for p in w.living().filter(func(q): return q.is_evil()):
		for i in p.info_log.size():
			if p.info_log[i].get("fake", false) and (teller == null or (idx == 0 and i > 0)):
				teller = p
				idx = i
	if teller == null:
		print("SKIP no evil soul in this deal carries a made-up reading yet")
		return
	var e: Dictionary = teller.info_log[idx]
	var t = w.living_good()[0]
	# Held back and off the reveal list, as a lie the liar was keeping quiet is (Evil.tell_quiet's
	# states), and out of order: told before the readings ahead of it (Codex on #1077).
	e["quiet"] = true
	e["unlisted"] = true
	e.erase("heard")
	teller.told_readings = 0
	var told_before: int = teller.told_readings
	AnswerDisclosure.tell(w, teller, {"kind": "reading", "i": idx, "e": e, "direction": "evil", "target": t.id, "backs": false})
	_check(e.get("heard", false) and not e.has("unlisted"), "a held-back made-up reading drawn out is marked heard and goes on the reveal")
	_check(w.dlog.entries.any(func(x): return str(x).contains("fake_info") and str(x).contains(teller.id)), "with its fake_info event")
	_check(MindAnswers.reading_disclosed(teller, e) and MindAnswers.told_privately(teller, idx), "told out of order (from index %d, none told before), it counts as told to the player" % idx)
	if idx > 0:
		_check(not MindAnswers.told_privately(teller, 0) or teller.dialogue_memory.get("told_player_readings", {}).has("0"), "while the readings ahead of it stay untold")
	var lies: Array = w.dlog.entries.filter(func(x): return str(x).contains("made-up") and str(x).contains("Told the Demonologist"))
	_check(not lies.is_empty() and str(lies.back()).contains("to mislead"), "the made-up reading is logged as a lie with its reason (%s)" % (str(lies.back()) if not lies.is_empty() else "none"))


## A Minion's made-up window alibi for its Demon can come out through an answer, logged as the lie it
## is (Codex on #1077). The belief is the one Evil.alibi_lies writes, placed directly: the point is the
## drawing out, not the roll that makes it. Its own deal with a living Minion and Demon (FixtureSeeds).
func _alibi_drawn_out() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var d = g.w.demon()
		var ms: Array = g.w.living().filter(func(x): return x.is_evil() and not C.is_demon(x.role))
		return {"ok": true} if d != null and d.alive and not ms.is_empty() else {})
	_check(not found.is_empty(), "a deal with a living Minion and Demon")
	if found.is_empty():
		return
	var w = found.g.w
	var d = w.demon()
	var m = w.living().filter(func(x): return x.is_evil() and not C.is_demon(x.role))[0]
	var nd: int = w.day - 1
	m.beliefs.append({"kind": "stayed_in", "who": d.id, "loc": "", "block": d.home_block, "day": nd, "phase": C.NIGHT, "how": "window", "fake": true})
	var s: Dictionary = AnswerDisclosure._sighting(w, m, d.id)
	_check(str(s.get("kind", "")) == "sighting" and str(s.get("direction", "")) == "good" and s.get("fake", false), "%s's made-up alibi for its Demon %s can be drawn out (%s)" % [m.name, d.name, str(s)])
	m.beliefs.back()["day"] = 0
	_check(AnswerDisclosure._sighting(w, m, d.id).is_empty(), "but not one for the night before the Demonologist came, when no Demon walked (playtest 79944)")
	m.beliefs.back()["day"] = nd
	if s.is_empty():
		return
	s["target"] = d.id
	s["backs"] = false
	var r: Dictionary = AnswerDisclosure.tell(w, m, s)
	_check(not r.get("lines", []).is_empty(), "and it says it")
	var lies: Array = w.dlog.entries.filter(func(x): return str(x).contains("never come out") and str(x).contains("cover for its Demon"))
	_check(not lies.is_empty(), "logged as a lie with its reason")

