## Repeated answers marked as such (Michael, Dec 20, via Herald; playtest 58715; wording approved Dec 20).
## - The same secret confessed for a second night says "Again, I ...", not the first confession again.
## - A home alibi for a night after one it also answered for at home says "The same as the night
##   before, I'm afraid: ...".
## - A confession that answers for a night keeps the night in its card's words, so two nights are
##   two cards (Merrin's Night 3 confession rejoined her Night 2 card in 58715).
## - Pressed with a sighting, a home alibi acknowledges it first; an empty lookout on a night-walking
##   claimant's home block can be pressed (58715, notes 5 and 6).
##   godot --headless --path . --script res://tools/test_repeat_answers.gd
## The deal (an Unrequited good soul with its errand) is found with FixtureSeeds, setup only.
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const MindAnswers = preload("res://sim/mind_answers.gd")
const Burdens = preload("res://sim/burdens.gd")
const C = preload("res://sim/content.gd")
const MindPodium = preload("res://sim/mind_podium.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		for n in g.w.npcs:
			if not n.is_evil() and n.secret_mod == "unrequited" and str(n.beloved) != "" and not n.secret.is_empty():
				return {"n": n.id}
		return {}, 10)
	_check(not found.is_empty(), "a 10-NPC deal with a good Unrequited soul")
	if found.is_empty():
		_done()
		return
	var w = found.g.w
	var n = w.by_id[str(found.n)]

	# The secret confessed for night 2, then for night 3.
	var first: Dictionary = MindAnswers.private_secret_line(n, 2)
	var again: Dictionary = MindAnswers.private_secret_line(n, 3)
	_check(not str(first.statement).begins_with("Again"), "the first confession is the plain one (%s)" % first.statement)
	_check(str(again.statement).begins_with("Again, I ") or str(again.statement).begins_with("As before, I "), "the same secret for another night is said as a repeat (%s)" % again.statement)
	_check(not str(MindAnswers.private_secret_line(n, 3).statement).begins_with("The same"), "asked again about the same night, it isn't the home prefix")

	# A home alibi after a home account of the night before. Injected: the night-1 account is set
	# by hand, as answering for night 1 at home would have stored it.
	var accounts: Dictionary = n.dialogue_memory.get("night_accounts", {})
	accounts["1"] = {"kind": "alibi", "subject": [n.id], "home": true, "day": 1, "phase": C.NIGHT, "source": n.id}
	n.dialogue_memory["night_accounts"] = accounts
	var plain: Dictionary = {"speaker": n.id, "name": n.name, "text": "I was home last night.", "statement": "I was home last night."}
	var marked: Dictionary = MindAnswers.same_home_as_before(n, 2, plain)
	_check(str(marked.statement).ends_with("I was home last night.") and (str(marked.statement).begins_with("The same as the night before, I'm afraid:") or str(marked.statement).begins_with("No different from the first night:")), "home again after a home night says so (%s)" % marked.statement)
	_check(MindAnswers.same_home_as_before(n, 4, plain) == plain, "with no account of the night before, the plain alibi")

	# The night stays in the confession card's words.
	var c2: Dictionary = Burdens.with_errand(w, n, {"kind": "secret", "subject": [n.id], "owner": n.id, "source": n.id, "day": 2, "phase": C.NIGHT, "text": "x"})
	var c3: Dictionary = Burdens.with_errand(w, n, {"kind": "secret", "subject": [n.id], "owner": n.id, "source": n.id, "day": 3, "phase": C.NIGHT, "text": "x"})
	_check(str(c2.text) != str(c3.text) and str(c3.text).contains("night 3") and str(c3.text).contains("Unrequited love"), "two nights' confessions are two cards, with the burden's name (%s / %s)" % [c2.text, c3.text])
	var undated: Dictionary = Burdens.with_errand(w, n, {"kind": "secret", "subject": [n.id], "owner": n.id, "source": n.id, "text": "x"})
	_check(not str(undated.text).contains("night"), "a confession for no night keeps the plain words (%s)" % undated.text)

	# An Unrequited confession carries its burden, shown beside the words (Herald, #1166).
	_check(str(again.get("burden", "")) == "unrequited" and str(first.get("burden", "")) == "unrequited", "an Unrequited confession is tagged with its burden")

	# Shown a sighting, a home alibi acknowledges it first (playtest 58715, note 5).
	var alibi: Dictionary = {"speaker": n.id, "name": n.name, "text": "I was home last night.", "statement": "I was home last night."}
	var seen: Dictionary = MindAnswers.seen_but_home(n, alibi)
	_check(str(seen.statement).ends_with("I was home last night.") and str(seen.statement).length() > str(alibi.statement).length() + 10, "pressed with a sighting, the alibi acknowledges it (%s)" % seen.statement)

	# An empty lookout on the nominee's home block presses one who claims a gift that walks by night
	# (playtest 58715, note 6). The claimant is evil, bluffing the Night Watch as Odette did; the
	# lookout card is the one the game files when the player's watch saw nobody.
	var ev = null
	for m in w.living():
		if m.is_evil():
			ev = m
			break
	_check(ev != null, "an evil soul to bluff the Night Watch")
	if ev != null:
		FixtureSeeds.inject_claim(ev, "nightwatch", true, "evil bluffs the Night Watch, as Odette did in 58715")
		w.day = 3
		var empty_look0: Dictionary = {"kind": "vigil", "subject": [], "block": ev.home_block, "source": "player", "day": 2, "phase": C.NIGHT, "text": "x"}
		_check(MindPodium.card_category(w, ev, empty_look0) == "", "with no account of that night putting them out, the lookout agrees with them (Quill)")
		# Injected: the made-up Night Watch reading for night 2 it told the town, as its bluff would.
		ev.info_log.append({"role": "nightwatch", "day": 2, "shared": true, "fake": true, "data": {"block": ev.home_block, "who": ev.id, "out": false}, "text": "kept watch over my block"})
		var empty_look: Dictionary = {"kind": "vigil", "subject": [], "block": ev.home_block, "source": "player", "day": 2, "phase": C.NIGHT,
			"text": "Night 2 lookout on %s: you saw nobody go out." % C.block_name(ev.home_block)}
		_check(MindPodium.card_category(w, ev, empty_look) == "night", "an empty lookout on their block presses a night-walking claimant")
		var other_block: Dictionary = empty_look.duplicate(true)
		other_block["block"] = "nowhere"
		_check(MindPodium.card_category(w, ev, other_block) == "", "but not one on another block")
		FixtureSeeds.inject_claim(ev, "", false, "reset")
		_check(MindPodium.card_category(w, ev, empty_look) == "", "nor for someone who claims no walking gift")
	_done()

func _done() -> void:
	print("Repeat answers: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
