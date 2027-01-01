extends SceneTree

const GameScript = preload("res://game/game.gd")
const MainActions = preload("res://ui/main_actions.gd")
const FreeTag = preload("res://ui/free_tag.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const PuppetPortrait = preload("res://ui/puppet_portrait.gd")

## Counted checks, not bare assert(): a failure prints a FAIL line instead of hanging the
## run (Steward, Nov 19).
var _checks = 0
var _fails = 0

func _check(ok: bool, label: String) -> void:
	_checks += 1
	if not ok:
		_fails += 1
		print("FAIL: " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	root.add_child(scene)
	scene.show_script_at_start = false
	scene.seed_box.value = 25923
	scene._new_case()
	scene.roles_win.hide()
	await process_frame
	# The speaker's name: centred, in the header face, over a short gold rule; no rule when
	# there's no name, as for an approach's opening line (Michael, Dec 19).
	var cv0 = scene.conversation_view
	cv0.begin("greta", "Greta")
	_check(cv0.speaker.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER and cv0.speaker.get_theme_font("font") == preload("res://ui/theme.gd").headline_font() and cv0.name_rule.visible, "the name is centred in the header face, with its rule")
	cv0.show_item("", null, "Someone wants a word.")
	_check(not cv0.name_rule.visible, "no rule under an empty name")
	# Several reports in one answer are set apart like separate lines, in the same words (Michael, Dec 31). The first is put in by hand; the
	# game's own answers follow.
	cv0.begin("greta", "Greta")
	var two: Dictionary = Mind.say_all({"id": "greta", "name": "Greta"}, ["I saw Kiran at the well.", "I saw Howell at the mill.", "There were others."])
	_check(two.text == "I saw Kiran at the well. I saw Howell at the mill. There were others." and " ".join(PackedStringArray(two.parts)) == two.text and two.parts.size() == 3, "the words are the same, cut where each report begins: %s" % [two])
	_check(not Mind.say_all({"id": "greta", "name": "Greta"}, ["I saw Kiran."]).has("parts"), "one report is one line")
	cv0.consume([two.merged({"k": "speech"})])
	_check("well.\n\nI saw Howell at the mill.\n\nThere were others." in cv0.speech.get_parsed_text(), "the window leaves a gap before each: %s" % cv0.speech.get_parsed_text())
	# A good soul under no spell, who saw somebody this morning and is open with you, asked that evening.
	var found: Dictionary = preload("res://tools/fixture_seeds.gd").search_deal(func(g2):
		for who in g2.w.living_good():
			if who.secret_mod == "" and who.beliefs.any(func(b): return b.kind == "saw" and b.day == g2.w.day and b.phase == C.MORNING and b.who != who.id):
				return {"n": who.id}
		return {})
	_check(not found.is_empty(), "a town where someone good saw somebody on the first morning")
	if not found.is_empty():
		var teller = found.g.w.by_id[found.n]
		found.g.w.phase = C.EVENING
		teller.dialogue_memory["conversation"] = {"opened_up": true}
		var day_line: Dictionary = Mind.MindAnswers.answer_today(found.g.w, teller).lines[0]
		_check(day_line.get("parts", []).size() >= 2 and " ".join(PackedStringArray(day_line.get("parts", []))) == day_line.text, "asked about their day, they set where they were apart from whom they saw, in the same words: %s" % [day_line])
	# Every playable townsperson resolves to their own large portrait.
	for cast_member in C.CAST:
		var id: String = cast_member.id
		scene.conversation_view.begin(id, cast_member.name)
		var texture: Texture2D = scene.conversation_view.portrait.texture
		if PuppetPortrait.has(id):
			# A rigged character shows their paper puppet (Limner, Dec 6); their still portraits,
			# which the rest of the game uses, are checked below all the same.
			_check(texture is ViewportTexture, "line 21 (puppet)")
			texture = scene.conversation_view._expression_texture(id, "neutral")
		_check(texture != null and texture.get_size() == Vector2(1024, 1536), "line 21")
		_check(texture == scene.conversation_view._expression_texture(id, "neutral"), "line 22")
		# The portrait stands on the bottom edge, flush with the window below (Michael, Dec 19).
		var v = scene.conversation_view
		var pr: Rect2 = v.portrait.get_rect()
		var shown: Texture2D = v.portrait.texture
		var art_h: float = shown.get_size().y * minf(pr.size.x / shown.get_size().x, (v.size.y * (1.0 - v.PORTRAIT_FRAME[1])) / shown.get_size().y)
		_check(v.size.y <= 0.0 or (is_equal_approx(pr.end.y, v.size.y) and absf(pr.size.y - art_h) < 1.0), "%s's portrait fills its box and stands on the bottom edge (%s in %s)" % [id, str(pr), str(v.size)])
		for expression in ["warm", "harsh", "concerned", "sorrowful"]:
			var variant: Texture2D = scene.conversation_view._expression_texture(id, expression)
			_check(variant == texture, "line 25 (expression switching disconnected)")
			_check(variant.get_size() == Vector2(1024, 1536), "line 26")
		_check(scene.conversation_view._expression_texture(id, "invalid") == texture, "line 27")
	var g = scene.g
	var n = g.w.living_good()[0]
	n.loc = "chapel"
	n.working = true
	n.busy_with = ""
	g.moved = false
	MainActions.talk_to_person(scene, n.id)
	_check(g.state == "talk", "line 35")
	_check(scene.conversation_view.visible, "line 36")
	_check(scene.conversation_view.person_id == n.id, "line 37")
	_check(scene.conversation_view.portrait.texture != null, "line 38")
	# Pending requests must not place a wrapping hint in a row of choice buttons.
	g.pending_request = {"kind": "confidence"}
	MainActions.refresh(scene)
	await process_frame
	await process_frame
	var choice_view = scene.conversation_view
	_check(choice_view.action_hint.visible and choice_view.action_hint.text == "Anything else you do counts as no.", "line 45")
	_check(choice_view.action_hint.get_parent() != choice_view.controls, "line 46")
	_check(choice_view.action_hint.size.x > 150, "line 47")
	var choice_buttons = choice_view.controls.get_children().filter(func(c): return c is Button)
	_check(choice_buttons.size() >= 2, "line 49")
	for button in choice_buttons:
		_check(button.size.y < 100, "line 51")
	# An NPC's question hides the conversation's other options until it's answered or declined
	# (playtest 73956; Michael, Dec 21). The request is set by hand for the UI check, in the shape
	# game/game_questions.gd gives a "vote" question.
	var other = g.w.living().filter(func(x): return x != n)[0]
	g.pending_request = {"kind": "question", "q": "vote", "answers": "yesno", "target": other.id}
	MainActions.refresh(scene)
	await process_frame
	var q_labels: Array = choice_view.controls.get_children().filter(func(c): return c is Button and c.visible).map(func(c): return c.text)
	_check(q_labels.size() == 4 and q_labels.back() == "I'd rather not say", "an open question shows only its answers and decline (%s)" % str(q_labels))
	# Each answer carries the "free" tag and its tooltip, not "(free)" in the label (Michael,
	# Dec 21; playtest 35941, U8).
	var q_buttons: Array = choice_view.controls.get_children().filter(func(c): return c is Button and c.visible)
	_check(q_buttons.all(func(b): return FreeTag.tagged(b) and b.tooltip_text == FreeTag.TIP), "every answer carries the free tag and its tooltip")
	_check(q_buttons.all(func(b): return b.get_node(FreeTag.NAME).get_global_rect().position.x >= b.get_global_rect().position.x + b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x), "and the tag sits clear of the words")
	_check(not q_labels.any(func(t): return t.begins_with("Leave") or t.begins_with("Offer") or t.begins_with("Present")), "no Leave, Offer or Present while the question is open")
	_check(not choice_view.action_hint.visible, "no 'anything else counts as no' hint under a question")
	g.pending_request = {}
	MainActions.refresh(scene)
	_check(not choice_view.action_hint.visible, "line 54")
	_check(choice_view.controls.get_children().any(func(c): return c is Button and c.visible and c.text == "Leave"), "the other options come back once it's answered")
	var view = scene.conversation_view
	var neutral: Texture2D = view.portrait.texture
	# Expression switching is temporarily disconnected (Michael, Dec 8): cues arrive, but
	# the portrait stays neutral and no crossfade starts.
	view.set_expression("warm")
	_check(view.portrait.texture == neutral and not view.previous_portrait.visible, "line 58")
	view.set_expression("harsh")
	_check(view.portrait.texture == neutral and not view.previous_portrait.visible, "line 61")
	view.begin(n.id, n.name)
	_check(view.portrait.texture == neutral and not view.previous_portrait.visible, "line 65")
	_check(view.speech.visible_characters == -1 and not view.reveal_hint.visible, "line 66")
	# A fresh response reveals at the lab pace, pauses over the map, and can be skipped.
	view.consume([{"k": "speech", "speaker": n.id, "text": "A long enough response for the reveal to be observed clearly."}])
	_check(view.speech.visible_characters == 0 and view.reveal_hint.visible, "line 69")
	view._process(0.1)
	_check(view.speech.visible_characters == 9, "line 71")
	view.hide()
	view._process(1.0)
	_check(view.speech.visible_characters == 9, "line 74")
	view.show()
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	view._on_dialogue_input(click)
	_check(view.speech.visible_characters == -1 and not view.reveal_hint.visible, "line 80")
	view.consume([{"k": "speech", "speaker": n.id, "text": "A different answer arrives."}])
	_check(view.speech.visible_characters == 0 and view.reveal_hint.visible, "line 82")
	view._process(10.0)
	_check(view.speech.visible_characters == view.reveal_total and not view.reveal_hint.visible, "line 84")
	# The card a line files sits on the paper's corner once the line is all shown (Michael, Dec 20,
	# option A). The card is a real one from the deal's board; the game emits {"k": "card"} beside
	# the line that filed it (GameBoard._facts), which this pairs by hand.
	var real: Dictionary = g.board.filter(func(c): return c.get("kind", "") != "deduction")[0]
	view.consume([{"k": "speech", "speaker": n.id, "text": "That I will tell you, and no more."}, {"k": "card", "n": int(real.n)}])
	_check(not view.card_tag.visible, "the card waits while the line is revealed")
	view._process(10.0)
	_check(view.card_tag.visible and view.card_tag.find_child("Number", true, false).text == "#%d" % int(real.n), "then shows on the paper with its number (#%d)" % int(real.n))
	_check(view.card_tag.find_child("Kind", true, false).text != "" and view.card_tag.tooltip_text.contains(str(real.get("text", "")).left(12)), "its kind, and the card's own line as its tooltip")
	_check(view.card_tag.get_node("Sheet0").visible and not view.card_tag.get_node("Sheet1").visible, "one card, no fan")
	view.consume([{"k": "speech", "speaker": n.id, "text": "Nothing more."}])
	view.reveal_all()
	_check(not view.card_tag.visible, "a line that files nothing shows no card")
	# Codex on #1160: an item page (a trace, the records) after a line that filed a card shows none.
	view.consume([{"k": "speech", "speaker": n.id, "text": "Take this."}, {"k": "card", "n": int(real.n)}])
	view.reveal_all()
	view.show_item("Records", null, "The parish records.")
	view.reveal_all()
	_check(not view.card_tag.visible, "an item page doesn't carry the last line's card")
	view.begin(n.id, n.name)   # back to the conversation
	# Playtest 35941 (U11): accepting an approach moved the player, and the sightings filed on
	# arriving joined the speaker's row. Only cards right after their own line are theirs.
	var other_card: Dictionary = g.board.filter(func(c): return c.get("kind", "") != "deduction")[-1]
	view.consume([{"k": "speech", "speaker": n.id, "text": "Walk with me."}, {"k": "card", "n": int(real.n)},
		{"k": "narration", "text": "You arrive at the Drowned Lamb."}, {"k": "card", "n": int(other_card.n)}])
	view.reveal_all()
	_check(view.card_tag.visible and view.card_tag.find_child("Number", true, false).text == "#%d" % int(real.n) and not view.card_tag.get_node("Sheet1").visible,
		"a card filed after something else happened isn't pulled into the speaker's row")
	view.consume([{"k": "narration", "text": "You arrive at the Drowned Lamb."}, {"k": "card", "n": int(other_card.n)}, {"k": "speech", "speaker": n.id, "text": "Here we are."}])
	view.reveal_all()
	_check(not view.card_tag.visible, "nor one filed before they spoke")
	# Playtest 58715 (Michael, Dec 20): the burden's word sits inside the line itself, styled as the
	# burden, not in a tag beside it. Every voice's Unrequited and Marked lines say it.
	var Voices = load("res://sim/dialogue_voices.gd")
	var lacking: Array = []
	for vid in Voices.VOICES:
		for key in ["burden_unrequited_reveal", "burden_unrequited_grave", "burden_unrequited_spell_breaks", "burden_unrequited_counterclaim"]:
			if not "Unrequited" in str(Voices.VOICES[vid].get(key, "Unrequited")):
				lacking.append("%s/%s" % [vid, key])
		for key in ["burden_marked_since_birth", "burden_marked_counterclaim", "burden_marked_private", "burden_marked_public"]:
			if not "Marked" in str(Voices.VOICES[vid].get(key, "Marked")):
				lacking.append("%s/%s" % [vid, key])
	_check(lacking.is_empty(), "every voice's Unrequited and Marked line names the burden (%s)" % str(lacking))
	var mark_from: int = g.events.size()
	g._line({"speaker": n.id, "name": n.name, "text": "My love for them is Unrequited.", "statement": "x", "burden": "unrequited"})
	_check(GameScript.render(g.events.slice(mark_from)) == "%s: \"My love for them is Unrequited.\"" % n.name, "and the log adds no tag beside it")
	view.begin(n.id, n.name)
	# Curated cues follow spoken delivery, including through the real event boundary.
	var speaker_data = {"id": "isolde", "name": "Isobel"}
	var fearful: Dictionary = Mind.say_voiced(speaker_data, "fear_gift_refusal", "fallback")
	var practical: Dictionary = Mind.say_voiced({"id": "hollis", "name": "Howell"}, "fear_gift_refusal", "fallback")
	_check(fearful.get("expression") == "concerned", "line 90")
	var same_words_other_alignment: Dictionary = Mind.say_voiced({"id": "isolde", "name": "Isobel", "alignment": "evil"}, "fear_gift_refusal", "fallback")
	_check(same_words_other_alignment.text == fearful.text and same_words_other_alignment.expression == fearful.expression, "line 92")
	_check(not practical.has("expression"), "line 93")
	_check(not Mind.say_voiced(speaker_data, "request_confidence", "fallback").has("expression"), "line 94")
	var before_events: Array = g.events.duplicate()
	g.events.clear()
	g._line(fearful)
	_check(g.events.size() == 1 and g.events[0].get("expression") == "concerned", "line 98")
	view.begin("isolde", "Isobel")
	view.consume(g.events)
	# Her puppet, or her neutral portrait without one; expression cues leave either alone.
	var isolde: Texture2D = view.portrait.texture
	_check(isolde is ViewportTexture or isolde == view._expression_texture("isolde", "neutral"), "line 101")
	view.consume([{"k": "speech", "speaker": "isolde", "text": "Thank you.", "expression": "warm", "expression_strength": 1},
		{"k": "speech", "speaker": "isolde", "text": "I'm frightened.", "expression": "concerned", "expression_strength": 2},
		{"k": "speech", "speaker": "bart", "text": "Other speaker", "expression": "harsh", "expression_strength": 9}])
	_check(view.portrait.texture == isolde, "line 105")
	view.consume([{"k": "speech", "speaker": "isolde", "text": "I was afraid.", "expression": "concerned", "expression_strength": 2},
		{"k": "speech", "speaker": "isolde", "text": "I won't stand for it.", "expression": "harsh", "expression_strength": 2}])
	_check(view.portrait.texture == isolde, "line 108")
	view.consume([{"k": "narration", "text": "No speech"}])
	_check(view.portrait.texture == isolde, "line 110")
	view.consume([{"k": "speech", "speaker": "isolde", "text": "That's not for me to say."}])
	_check(view.portrait.texture == isolde, "line 112")
	g.events = before_events
	view.begin(n.id, n.name)
	_check(scene.conversation_view.controls.get_children().any(func(c): return c is Button and c.text == "Leave"), "line 115")
	# The breadcrumb row moves between the map and the conversation (Michael, Nov 28).
	var Crumbs = preload("res://ui/nav_crumbs.gd")
	var town: Array = Crumbs.crumbs(scene).filter(func(c): return c.label == "Town")
	_check(town.size() == 1 and town[0].go.is_valid(), "line 117")
	town[0].go.call()
	_check(not scene.conversation_view.visible and g.state == "talk", "line 119")
	_check(Crumbs.crumbs(scene).back().label == n.name, "line 120")
	# The conversation's options wait while the map is up (Michael, Nov 17).
	_check(not scene.actions.get_children().any(func(c): return c is Button and c.text == "Leave"), "line 122")
	_check(not scene.actions.get_children().any(func(c): return c is Button and c.text in ["Look at the map", "Look at conversation"]), "line 123")
	Crumbs.crumbs(scene).back().go.call()
	_check(scene.conversation_view.visible, "line 125")
	scene._run("ask gift")
	var said: Array = g.last_events.filter(func(e): return e.get("k") == "speech" and e.get("speaker") == n.id)
	if not said.is_empty() and g.state == "talk":
		_check(scene.conversation_view.lines == said.map(func(e): return e.text), "line 129")
	var before = scene.conversation_view.lines.duplicate()
	scene._run("help")
	if g.state == "talk":
		_check(scene.conversation_view.lines == before, "line 133")
		scene._run("bye")
	# Leaving closes the view, unless someone steps up to the player as the next phase
	# begins: the approach plays in the same view (triage 2.8).
	_check(not scene.conversation_view.visible or (g.state == "approach" and scene.approach_stage != ""), "line 137")
	# An automatically exhausted conversation keeps its last response on screen.
	scene._new_case()
	n = scene.g.w.living_good()[0]
	n.loc = "chapel"
	n.working = true
	n.busy_with = ""
	scene.g.moved = false
	MainActions.talk_to_person(scene, n.id)
	scene.g.questions_left = 1
	scene._run("ask night")
	_check(scene.g.state != "talk", "line 148")
	_check(scene.conversation_finished and scene.conversation_view.visible, "line 149")
	var final_speech: Array = scene.g.last_events.filter(func(e): return e.get("k") == "speech" and e.get("speaker") == n.id)
	_check(not final_speech.is_empty(), "line 151")
	_check(scene.conversation_view.lines == final_speech.map(func(e): return e.text), "line 152")
	var final_buttons: Array = scene.conversation_view.controls.get_children().filter(func(c): return c is Button)
	_check(final_buttons.size() == 1 and final_buttons[0].text == "Leave conversation", "line 154")
	_check(scene.actions.get_child_count() == 0 and not scene.input.editable, "line 155")
	var phase_before = scene.g.w.phase
	scene._run("wait")
	_check(scene.g.w.phase == phase_before and scene.conversation_finished, "line 158")
	final_buttons[0].pressed.emit()
	_check(not scene.conversation_finished and scene.input.editable, "line 160")
	_check(not scene.conversation_view.visible or (scene.g.state == "approach" and scene.approach_stage != ""), "line 161")
	# Evening can start a streamed meeting; its speakers wait until dismissal.
	scene._new_case()
	n = scene.g.w.living_good()[0]
	n.loc = "chapel"
	n.working = true
	n.busy_with = ""
	scene.g.moved = false
	MainActions.talk_to_person(scene, n.id)
	scene.g.w.phase = C.EVENING
	scene.g.questions_left = 1
	scene._run("ask night")
	_check(scene.conversation_finished and scene.conversation_view.visible, "line 173")
	_check(scene.g.state == "meeting" and scene.g.meeting_streaming(), "line 174")
	_check(not scene.meeting_view.visible, "line 175")
	var progress_before: int = scene.g._testimony.get("i", 0)
	await process_frame
	_check(scene.g._testimony.get("i", 0) == progress_before, "line 178")
	scene.conversation_view.controls.get_children().filter(func(c): return c is Button)[0].pressed.emit()
	_check(not scene.conversation_finished and scene.meeting_view.visible, "line 180")
	scene.finish_streaming()
	await process_frame
	print("Day conversation view: %d checks, %d failures" % [_checks, _fails])
	scene.queue_free()
	await process_frame
	quit(1 if _fails else 0)
