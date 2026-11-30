## Developer inspector for live evidence. Proposed effects are never applied.
extends Control
var g
var cases: OptionButton
var listeners: OptionButton
var automatic: CheckBox
var inspect_button: Button
var preview_button: Button
var output: RichTextLabel
var heading: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	var column = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.add_theme_constant_override("separation", 12)
	add_child(column)
	heading = Label.new()
	heading.text = "Live Workshop comparison"
	heading.add_theme_font_size_override("font_size", 25)
	column.add_child(heading)
	var explanation = Label.new()
	explanation.text = "Compare a filed deduction against the new reading model. Proposed belief changes are not applied. Surveyor, Rumormonger, Dowser, Clerk, Archivist and Seer readings, role claims, positive night sightings and home-alibi challenges are supported; other mechanics are flagged."
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(explanation)
	automatic = CheckBox.new()
	automatic.text = "Record comparisons when I present deductions (may add a pause)"
	automatic.toggled.connect(func(on): g.workshop_compare = on)
	column.add_child(automatic)
	var row = HBoxContainer.new()
	column.add_child(row)
	cases = OptionButton.new()
	cases.clip_text = true
	cases.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cases.custom_minimum_size.x = 400
	row.add_child(cases)
	listeners = OptionButton.new()
	listeners.custom_minimum_size.x = 150
	row.add_child(listeners)
	inspect_button = Button.new()
	inspect_button.text = "Inspect now"
	inspect_button.pressed.connect(_inspect)
	row.add_child(inspect_button)
	var actions = HBoxContainer.new()
	column.add_child(actions)
	var refresh_button = Button.new()
	refresh_button.text = "Refresh cases"
	refresh_button.pressed.connect(refresh)
	actions.add_child(refresh_button)
	preview_button = Button.new()
	preview_button.text = "Preview effectiveness"
	preview_button.pressed.connect(_preview)
	actions.add_child(preview_button)
	var retract_button = Button.new()
	retract_button.text = "Withdraw selected endorsement"
	retract_button.pressed.connect(func():
		if not g.debug_overlay or cases.item_count == 0 or listeners.item_count == 0:
			return
		var id: String = listeners.get_item_metadata(listeners.selected)
		g.workshop_retract(cases.get_item_metadata(cases.selected), id)
		preload("res://ui/tutorial.gd").note(g, "retract", [cases.get_item_metadata(cases.selected), id])
		output.text = "Case endorsement withdrawn for %s. Independently learned reports remain.\n%s" % [id.capitalize(), _ownership(id)])
	actions.add_child(retract_button)
	var records_button = Button.new()
	records_button.text = "Recorded presentations"
	records_button.pressed.connect(_records)
	actions.add_child(records_button)
	output = RichTextLabel.new()
	output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	output.selection_enabled = true
	output.add_theme_font_size_override("normal_font_size", 17)
	column.add_child(output)
	refresh()

func refresh() -> void:
	cases.clear()
	listeners.clear()
	for card in g.board:
		if card.get("kind") == "deduction" and not card.get("deleted", false):
			cases.add_item("#%d · %s" % [card.n, card.text])
			cases.set_item_metadata(cases.item_count - 1, card.n)
	for n in g.w.living():
		listeners.add_item(n.name)
		listeners.set_item_metadata(listeners.item_count - 1, n.id)
	automatic.set_pressed_no_signal(g.workshop_compare)
	preview_button.disabled = cases.item_count == 0
	inspect_button.disabled = cases.item_count == 0 or listeners.item_count == 0 or not g.debug_overlay
	output.text = "Enable Debug in the main window to inspect private NPC responses. Debug inspection leaves identification unscored." if not g.debug_overlay else "Choose a filed deduction and a listener. Inspection costs no game time. Recorded presentations keep the original response alongside the new proposal."
	if cases.item_count == 0:
		output.text += "\n\nThere are no filed deductions in this case yet."
	else:
		output.text += "\n\nPreview effectiveness uses a neutral ghost with player-held evidence only; Debug is not required."

func _preview() -> void:
	if cases.item_count == 0:
		return
	var number: int = cases.get_item_metadata(cases.selected)
	var captured_game = g
	preview_button.disabled = true
	output.text = "Calculating neutral reference response…"
	await get_tree().process_frame
	if g != captured_game:
		return
	output.text = "Effectiveness preview · neutral ghost\n\n" + describe(g.workshop_ghost_preview(number))
	preview_button.disabled = false

func _ownership(id: String) -> String:
	var real = g.w.by_id[id]
	var n = real.shadow if real.is_evil() else real
	if n == null or n.workshop_state.is_empty():
		return "Shared reading ownership is inactive."
	var state: Dictionary = n.workshop_state
	return "Shared owner active: %s. %d endorsed facts; %d quoted reports; %d replaced entries.\n%s" % [str(state.get("active", false)), state.get("facts", []).size(), state.get("quoted", []).size(), state.get("owned", {}).size(), "\n".join(PackedStringArray(state.get("issues", [])))]

func _inspect() -> void:
	if not g.debug_overlay or cases.item_count == 0 or listeners.item_count == 0:
		return
	var number: int = cases.get_item_metadata(cases.selected)
	var listener: String = listeners.get_item_metadata(listeners.selected)
	var captured_game = g
	inspect_button.disabled = true
	output.text = "Assessing the selected evidence…"
	await get_tree().process_frame
	if g != captured_game:
		return # A new case replaced the selected game while the status was rendering.
	var result = g.workshop_preview(number, listener)
	output.text = "Card #%d · %s\n\n%s" % [number, g.w.by_id[listener].name, describe(result)]
	output.text += "\n\n" + _ownership(listener)
	inspect_button.disabled = false

func _records() -> void:
	if not g.debug_overlay:
		output.text = "Enable Debug to inspect private comparisons."
		return
	var lines = PackedStringArray()
	for result in g.workshop_comparisons:
		var actual: Dictionary = result.get("actual", {})
		var label = "Applied shared assessment"  # the only route since Nov 20
		lines.append("Card #%d · %s · %s\n%s %.3f\n%s" % [result.card,
			g.w.by_id[result.listener].name if g.w.by_id.has(result.listener) else result.listener,
			result.venue, label, actual.get("agreement", 0.0), describe(result)])
	output.text = "\n\n————————————————\n\n".join(lines) if not lines.is_empty() else "No presentations recorded. Enable recording, then present a deduction in a conversation or meeting."

## The text the comparison panel shows for one recorded presentation, in reading order:
## the new model's stance and words, the conditional worlds, the reasoning and working theory
## when there are any, then the evidence strength (not applied to the game) line by line.
static func describe(result: Dictionary) -> String:
	if not result.ready:
		return "No numeric comparison:\n• " + "\n• ".join(PackedStringArray(result.issues))
	var proposal: Dictionary = result.proposal
	var assessment: Dictionary = proposal.assessment
	var reasoning: Dictionary = proposal.get("reasoning", {})
	var persistent: bool = proposal.get("theory", {}).get("mode") == "persistence"
	var lines = PackedStringArray([
		"New model: %s · agreement %.3f · %d ms" % [proposal.stance, proposal.agreement, result.elapsed_ms],
		proposal.response,
		"Conditional worlds: %d compatible; %d fit your answers. These are assignments, not odds of guilt." % [assessment.compatible, assessment.proposed]])
	if not reasoning.is_empty():
		lines.append("Reasoning: %s · %d reports considered, %d set aside · %d support checks, %d alternative checks · %s." % [reasoning.profile, reasoning.considered.size(), reasoning.ignored.size(), reasoning.support_tested, reasoning.rivals_tested, reasoning.status])
	# The working theory sits with the reasoning, or just after the blank line without it.
	var theory_line: String = "Working theory: %s. %s" % [proposal.theory.status, proposal.theory.note] if persistent else ""
	if persistent and not reasoning.is_empty():
		lines.append(theory_line)
	lines.append("")
	if persistent and reasoning.is_empty():
		lines.append(theory_line)
	lines.append("Evidence strength (not applied to the game):")
	if result.has("audience"):
		lines.append("Every current listener can evaluate this case." if result.audience.ready else "Some listeners cannot evaluate this case:\n• " + "\n• ".join(PackedStringArray(result.audience.issues)))
	for error in assessment.errors:
		lines.append("Explanation issue: " + error)
	if assessment.proposed == 0 and assessment.compatible > 0:
		lines.append("Answer validity: the selected explanation does not fit. The underlying reports may still have the effects listed above.")
	if not assessment.get("hypothetically_released", []).is_empty():
		lines.append("Conditional explanation: fits only after setting aside challenged report contents. This does not establish why those reports are wrong.")
	for person in proposal.effects:
		var effect: Dictionary = proposal.effects[person]
		if not is_zero_approx(effect.requested):
			var clamped = " (clamped change %+.3f)" % effect.delta if not is_equal_approx(effect.delta, effect.requested) else ""
			lines.append("%s: %+.3f%s" % [person.capitalize(), effect.requested, clamped])
	for claim in proposal.claims:
		lines.append("Claim about %s: %s. %s" % [claim.conclusion.target.capitalize(), claim.stance, claim.note])
	for challenge in proposal.get("reading_challenges", []):
		lines.append("%s challenge: %s (agreement %.3f)." % [challenge.mode.capitalize(), challenge.note, challenge.agreement])
	lines.append("\n" + result.scope)
	return "\n".join(lines)
