## "Talk to <person>" from their profile, before you've chosen where to spend the phase
## (Michael, Nov 29): it walks you to their block, so it asks first, like "Travel to <block>".
## A "Don't show again" tick skips the question from then on, kept in this viewer's settings.
extends RefCounted

const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const TravelConfirm = preload("res://ui/travel_confirm.gd")

const SETTINGS_PATH = "user://settings.cfg"
const SECTION = "talk"
const KEY = "skip_confirm"

## Where the walk ends: the block they're seen on, or the one an approach named.
static func destination_block(g, id: String) -> String:
	var n = g.w.by_id.get(id)
	if n == null:
		return ""
	var loc: String = str(n.loc) if g.can_see(n) else str(g.approached_loc)
	return g.w.loc_block(loc)

## Michael's wording (Nov 29), with the phase named as the travel question names it.
static func message(g, id: String) -> String:
	var n = g.w.by_id[id]
	var block: String = C.block_name(destination_block(g, id))
	return ("You will travel to %s and start a conversation with %s. If you leave the conversation before asking a question, "
		+ "you can talk to other NPCs or search locations at %s, but you can't travel to a different block during the %s.") % [
		block, n.name, block, g.w.phase_name().to_lower()]

static func skip_confirm() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return false
	return bool(cfg.get_value(SECTION, KEY, false))

static func set_skip_confirm(on: bool) -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value(SECTION, KEY, on)
	cfg.save(SETTINGS_PATH)

## Ask before the walk, unless the player said not to, or there's no walk (already on a block).
static func request(host: Control, g, id: String, go: Callable) -> void:
	if g.moved or skip_confirm() or destination_block(g, id) == "":
		go.call()
		return
	var n = g.w.by_id[id]
	var popup := PopupPanel.new()
	popup.name = "TalkConfirm"
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.custom_minimum_size.x = 440
	popup.add_child(box)
	var head := RichTextLabel.new()
	head.bbcode_enabled = true
	head.fit_content = true
	head.scroll_active = false
	head.custom_minimum_size.x = 420
	head.add_theme_font_size_override("normal_font_size", 19)
	head.add_theme_color_override("default_color", UITheme.color("accent"))
	head.text = "Talk to %s?" % TravelConfirm.colour_names(g, n.name)
	box.add_child(head)
	var body := RichTextLabel.new()
	body.name = "Message"
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = 420
	body.text = TravelConfirm.colour_names(g, message(g, id).replace("[", "[lb]"))
	box.add_child(body)
	var skip := CheckBox.new()
	skip.name = "DontShow"
	skip.text = "Don't show again"
	skip.tooltip_text = preload("res://ui/term_defs.gd").TIPS.dont_ask
	box.add_child(skip)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var stay := Button.new()
	stay.name = "Stay"
	stay.text = "Stay"
	row.add_child(stay)
	var talk := Button.new()
	talk.name = "Talk"
	talk.text = "Talk"
	row.add_child(talk)
	host.add_child(popup)
	stay.pressed.connect(func(): popup.hide())
	talk.pressed.connect(func():
		if skip.button_pressed:
			set_skip_confirm(true)
		popup.hide()
		go.call())
	popup.popup_hide.connect(popup.queue_free, CONNECT_ONE_SHOT)
	popup.popup_centered()
	talk.grab_focus()
