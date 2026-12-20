## Repeated answers marked as such (Michael, Dec 20, via Herald; playtest 58715; wording approved Dec 20).
## - The same secret confessed for a second night says "Again, I ...", not the first confession again.
## - A home alibi for a night after one it also answered for at home says "The same as the night
##   before, I'm afraid: ...".
## - A confession that answers for a night keeps the night in its card's words, so two nights are
##   two cards (Merrin's Night 3 confession rejoined her Night 2 card in 58715).
##   godot --headless --path . --script res://tools/test_repeat_answers.gd
## The deal (an Unrequited good soul with its errand) is found with FixtureSeeds, setup only.
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const MindAnswers = preload("res://sim/mind_answers.gd")
const Burdens = preload("res://sim/burdens.gd")
const C = preload("res://sim/content.gd")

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
	_check(str(c2.text) != str(c3.text) and str(c3.text).contains("night 3"), "two nights' confessions are two cards (%s / %s)" % [c2.text, c3.text])
	var undated: Dictionary = Burdens.with_errand(w, n, {"kind": "secret", "subject": [n.id], "owner": n.id, "source": n.id, "text": "x"})
	_check(not str(undated.text).contains("night"), "a confession for no night keeps the plain words (%s)" % undated.text)
	_done()

func _done() -> void:
	print("Repeat answers: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
