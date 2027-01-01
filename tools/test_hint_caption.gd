## A role hint names its family's gifts in a small grey caption under the line, in the
## conversation and the log, never inside the spoken line (Michael, Dec 21; playtest 35941, U3).
##   godot --headless --path . --script res://tools/test_hint_caption.gd
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const HintCaption = preload("res://ui/hint_caption.gd")
const LogText = preload("res://ui/log_text.gd")
const ConversationView = preload("res://ui/day_conversation_view.gd")

var _checks: int = 0
var _fails: int = 0

func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)

## Text as read, the gift icons' spacing aside (each gift name carries its icon).
func _plain(t: String) -> String:
	var re := RegEx.new()
	re.compile("[^A-Za-z0-9]")
	return re.sub(t, "", true)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# A deal with a good soul whose gift hints from a family on its script, found by a
	# setup-only search (Codex on #1216): the hint card is built as MindAnswers files it at
	# the second tier (sim/mind_answers.gd).
	var found: Dictionary = FixtureSeeds.search_deal(func(dg):
		for n in dg.w.living_good():
			var p: String = C.hint_package(dg.w, n.role)
			if p != "":
				return {"holder": n, "pk": p}
		return {}, 10)
	_check(not found.is_empty(), "a deal with a soul whose gift hints")
	if found.is_empty():
		_finish()
		return
	var g = found["g"]
	var w = g.w
	var holder = found["holder"]
	var pk: String = found["pk"]
	var card: Dictionary = {"kind": "hint", "subject": [holder.id], "source": holder.id, "private": true, "package": pk,
		"roles": C.HINT_PACKAGES[pk]["roles"], "n": 999, "text": "%s hinted at %s." % [holder.name, C.HINT_PACKAGES[pk]["name"]]}
	var cap: String = HintCaption.caption(card, w.case_script)
	_check(cap.begins_with(HintCaption.LEAD) and C.role_name(holder.role) in cap, "the caption lists the family's gifts, the holder's among them (%s)" % cap)
	var on_script: Array = C.HINT_PACKAGES[pk]["roles"].filter(func(r): return r in w.case_script.town or r in w.case_script.minions or r in w.case_script.demons)
	_check(on_script.all(func(r): return C.role_name(r) in cap), "every gift of the family on the script is named")
	_check(HintCaption.caption({"kind": "sighting"}, w.case_script) == "", "other cards get no caption")
	var lookup := func(k): return card if int(k) == 999 else {}

	# A reading about everyone on a block names them, living or dead (Michael, Jan 1; playtest 79944).
	var block: String = C.BLOCKS.keys().filter(func(b): return w.npcs.filter(func(x): return x.home_block == b).size() >= 2)[0]
	var near: Array = w.npcs.filter(func(x): return x.home_block == block).map(func(x): return x.name)
	var parity: Dictionary = {"kind": "info", "role": "surveyor", "source": holder.id, "data": {"block": block, "same": true}}
	var who: String = HintCaption.caption(parity, w.case_script)
	_check(near.all(func(x): return x in who) and who.ends_with("live on %s." % C.block_name(block)) and w.npcs.all(func(x): return (x.name in who) == (x.name in near)), "a reading about a block names who lives there: %s" % who)
	_check(HintCaption.caption({"kind": "info", "role": "surveyor", "data": {"count": 2}}, w.case_script) == "" and HintCaption.caption({"kind": "info", "role": "seer", "data": {}}, w.case_script) == "", "a reading that names no block has none")
	var stage = preload("res://ui/courtroom_stage.gd").new()
	stage.size = Vector2(1000, 700)
	root.add_child(stage)
	stage.card_info = func(k): return parity if int(k) == 7 else {}
	stage.push([{"k": "speech", "speaker": holder.id, "name": holder.name, "text": "They share the same alignment."}, {"k": "card", "n": 7}, {"k": "speech", "speaker": holder.id, "name": holder.name, "text": "That's all."}])
	_check(_plain(who) in _plain(stage.speech.get_parsed_text()), "the town meeting's window has it under the line")
	stage.queue_free()

	# The log: the line, then the caption under it.
	var log = LogText.new()
	log.card_info = lookup
	log.case_script = func(): return w.case_script
	var label := RichTextLabel.new()
	root.add_child(label)
	log.append_to(label, "%s: \"%s\"  [case board: #999]" % [holder.name, C.HINT_PACKAGES[pk]["text"]])
	var shown: String = label.get_parsed_text()
	_check(_plain(cap) in _plain(shown) and _plain(shown).find(_plain(cap)) > _plain(shown).find(_plain(C.HINT_PACKAGES[pk]["text"].left(10))), "the log shows the caption under the line")
	_check(not ("(" + C.role_name(holder.role)) in shown.split("\n")[0], "the spoken line itself carries no bracket")

	# The conversation: the caption under the speech.
	var view = ConversationView.new()
	view.size = Vector2(900, 500)
	root.add_child(view)
	view.card_info = lookup
	view.case_script = func(): return w.case_script
	view.begin(holder.id, holder.name)
	view.consume([{"k": "speech", "speaker": holder.id, "text": C.HINT_PACKAGES[pk]["text"]}, {"k": "card", "n": 999}])
	view.reveal_all()
	var said: String = view.speech.get_parsed_text()
	_check(_plain(cap) in _plain(said) and _plain(said).find(_plain(cap)) > _plain(said).find(_plain(C.HINT_PACKAGES[pk]["text"].left(10))), "the conversation shows it under the line")
	# Something else said after the hint: the caption stays with the hint (Michael, Dec 26; playtest 70821).
	view.consume([{"k": "speech", "speaker": holder.id, "text": C.HINT_PACKAGES[pk]["text"]}, {"k": "card", "n": 999},
		{"k": "narration", "text": "(1 question left)"}, {"k": "speech", "speaker": holder.id, "text": "Whom do you trust here?"}])
	view.reveal_all()
	said = _plain(view.speech.get_parsed_text())
	_check(said.count(_plain(cap)) == 1 and said.find(_plain(C.HINT_PACKAGES[pk]["text"].left(10))) < said.find(_plain(cap)) and said.find(_plain(cap)) < said.find(_plain("Whom do you trust here?")),
		"a question after the hint comes after the caption")
	view.consume([{"k": "speech", "speaker": holder.id, "text": "Nothing more."}])
	view.reveal_all()
	_check(not (HintCaption.LEAD in view.speech.get_parsed_text()), "a line without a hint has no caption")
	_finish()

func _finish() -> void:
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
