## The Circumstantial Evidence panel (Michael, Dec 22; playtest 32927): pick a person and see how they've
## behaved, all at once, filtered by whom it was toward and by kind; then add it to the case as one card.
## Opened from the Workshop's Evidence Tools. It changes nothing about what the evidence is worth.
extends VBoxContainer

signal commit_requested(person: String, toward: String, card_ids: Array)

const UITheme = preload("res://ui/theme.gd")
const TermDefs = preload("res://ui/term_defs.gd")
const PortraitBadge = preload("res://ui/portrait_badge.gd")
const NameColours = preload("res://ui/name_colours.gd")
const C = preload("res://sim/content.gd")
const Set = preload("res://game/circumstantial_set.gd")
const Live = preload("res://game/workshop_canvas.gd")

const KIND_NAMES = {"vote": "Votes", "nomination": "Nominations", "accusation": "Accusations", "talk": "Talks", "refusal": "Refusals", "tie": "Ties", "trait": "Manner"}
## The list's sections, in order: [heading, kinds].
const SECTIONS = [["Votes and nominations", ["vote", "nomination"]],
	["Accusations (for your reference; the town won't take one as evidence)", ["accusation"]],
	["Everything else", ["talk", "refusal", "tie", "trait"]]]

var g = null
var person: String = ""
var toward: String = ""           # "" = anyone
var hidden_kinds: Dictionary = {} # kinds switched off
var unticked: Dictionary = {}     # card ids left out; what can count starts ticked (Michael's mockup)
var items: Array = []             # everything on `person`
var faces: HFlowContainer
var filters: HFlowContainer
var toward_btn: MenuButton
var list: VBoxContainer
var summary_label: Label
var tick_btn: Button
var clear_btn: Button
var commit_btn: Button
var _world = null

func _init() -> void:
	add_theme_constant_override("separation", 8)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text(self, "Whose behaviour?", 15, "muted")
	faces = HFlowContainer.new()
	faces.add_theme_constant_override("h_separation", 6)
	add_child(faces)
	filters = HFlowContainer.new()
	filters.add_theme_constant_override("h_separation", 8)
	add_child(filters)
	list = VBoxContainer.new()
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	add_child(list)
	var footer := HFlowContainer.new()
	footer.add_theme_constant_override("h_separation", 10)
	add_child(footer)
	summary_label = _text(footer, "", 15, "accent")
	summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tick_btn = _button(footer, "Tick all shown", _tick_all, TermDefs.TIPS.circ_tick)
	clear_btn = _button(footer, "Clear", _clear, TermDefs.TIPS.circ_clear)
	commit_btn = _button(footer, "Add to Workshop", func(): commit_requested.emit(person, toward, chosen()), TermDefs.TIPS.circ_add)
	commit_btn.name = "CommitCircumstantial"

func _text(parent: Node, value: String, size_value: int, colour: String = "text") -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size", size_value)
	l.add_theme_color_override("font_color", UITheme.color(colour))
	parent.add_child(l)
	return l

func _button(parent: Node, value: String, action: Callable, tip: String) -> Button:
	var b := Button.new()
	b.text = value
	b.tooltip_text = tip
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func set_game(game) -> void:
	g = game
	var world = g.w if g != null else null
	if world != _world:
		_world = world
		person = ""
		toward = ""
		hidden_kinds.clear()
		unticked.clear()
	refresh()

## Open on `who`, with only `ids` ticked when they're given (editing a card already on the Workshop).
func open_on(who: String, whom: String = "", ids: Array = []) -> void:
	if g == null or not g.w.by_id.has(who):
		refresh()
		return
	person = who
	toward = whom
	hidden_kinds.clear()
	unticked.clear()
	if not ids.is_empty():
		for i in Set.gather(g, Live.view(g), person):
			if not i.id in ids:
				unticked[i.id] = true
	refresh()

func _pick(who: String) -> void:
	if who != person:
		open_on(who)

## What the filters let through.
func shown() -> Array:
	return items.filter(func(i): return (toward == "" or i.toward == toward) and not hidden_kinds.has(i.kind))

## The cards Add to Workshop would take: ticked, shown, and able to count.
func chosen() -> Array:
	return shown().filter(func(i): return i.counts and not unticked.has(i.id)).map(func(i): return i.id)

func _tick_all() -> void:
	for i in shown():
		unticked.erase(i.id)
	_rebuild_list()

func _clear() -> void:
	for i in shown():
		unticked[i.id] = true
	_rebuild_list()

func refresh() -> void:
	if g == null:
		return
	items = Set.gather(g, Live.view(g), person) if person != "" else []
	if toward != "" and not items.any(func(i): return i.toward == toward):
		toward = ""
	_rebuild_faces()
	_rebuild_filters()
	_rebuild_list()

func _rebuild_faces() -> void:
	for c in faces.get_children():
		faces.remove_child(c)
		c.queue_free()
	var people: Array = g.w.npcs.duplicate()
	people.sort_custom(func(a, b): return a.name < b.name)
	for n in people:
		var id: String = n.id
		var b := Button.new()
		b.name = "Face_" + id
		b.custom_minimum_size = Vector2(82, 86)
		b.tooltip_text = TermDefs.TIPS.circ_face
		b.focus_mode = Control.FOCUS_NONE
		var on: bool = id == person
		for state in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(state, UITheme.flat(Color(0.2, 0.45, 0.5, 0.45) if on else Color(0, 0, 0, 0), Color("7fe0ea") if on else (UITheme.color("border") if state == "hover" else Color(0, 0, 0, 0)), 2, 8, 0))
		b.pressed.connect(_pick.bind(id))
		faces.add_child(b)   # before the face: a portrait lays itself out when it's sized on screen
		var face = PortraitBadge.new()
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(face)
		face.position = Vector2(16, 5)
		face.size = Vector2(50, 50)
		face.show_person(id, n.alive)
		var l := _text(b, n.name, 12)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.clip_text = true
		l.position = Vector2(0, 60)
		l.size = Vector2(82, 20)
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", _colour(id))

func _colour(id: String) -> Color:
	return C.npc_color(id).lightened(0.15)

func _rebuild_filters() -> void:
	for c in filters.get_children():
		filters.remove_child(c)
		c.queue_free()
	filters.visible = not items.is_empty()
	if items.is_empty():
		return
	_text(filters, "Toward", 16, "muted")
	toward_btn = MenuButton.new()
	toward_btn.flat = false
	toward_btn.text = (g.w.by_id[toward].name if toward != "" else "Anyone") + " ▾"
	toward_btn.tooltip_text = TermDefs.TIPS.circ_toward
	var menu: PopupMenu = toward_btn.get_popup()
	var whom: Array = [""]
	for n in g.w.npcs:
		if items.any(func(i): return i.toward == n.id):
			whom.append(n.id)
	for i in whom.size():
		menu.add_item("Anyone" if whom[i] == "" else g.w.by_id[whom[i]].name, i)
	menu.id_pressed.connect(func(i):
		toward = whom[i]
		_rebuild_filters()
		_rebuild_list())
	filters.add_child(toward_btn)
	for kind in Set.KINDS:
		var count: int = items.filter(func(i): return i.kind == kind and (toward == "" or i.toward == toward)).size()
		if count == 0:
			continue
		var k: String = kind
		var b := Button.new()
		b.name = "Kind_" + k
		b.toggle_mode = true
		b.text = "%s %d" % [KIND_NAMES[k], count]
		b.tooltip_text = TermDefs.TIPS.circ_kind
		b.button_pressed = not hidden_kinds.has(k)
		b.toggled.connect(func(on):
			if on:
				hidden_kinds.erase(k)
			else:
				hidden_kinds[k] = true
			_rebuild_list())
		filters.add_child(b)

func _rebuild_list() -> void:
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	var rows: Array = shown()
	for section in SECTIONS:
		var mine: Array = rows.filter(func(i): return i.kind in section[1])
		if mine.is_empty():
			continue
		var head := _text(list, section[0], 17, "accent")
		head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		for i in mine:
			_row(i)
	var n: int = chosen().size()
	if person == "":
		summary_label.text = "Choose a person above."
	elif items.is_empty():
		summary_label.text = "Nothing on %s yet." % g.w.by_id[person].name
	else:
		summary_label.text = "%d chosen%s." % [n, (", all toward " + g.w.by_id[toward].name) if toward != "" and n > 0 else ""]
	tick_btn.disabled = not rows.any(func(i): return i.counts and unticked.has(i.id))
	clear_btn.disabled = n == 0
	commit_btn.disabled = n == 0

func _row(item: Dictionary) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	list.add_child(h)
	var tick := CheckBox.new()
	tick.name = "Tick"
	tick.button_pressed = item.counts and not unticked.has(item.id)
	tick.tooltip_text = TermDefs.TIPS.circ_item
	h.add_child(tick)
	if item.counts:
		var id: String = item.id
		tick.toggled.connect(func(on):
			if on:
				unticked.erase(id)
			else:
				unticked[id] = true
			_rebuild_list.call_deferred())
	else:
		# For reference: it keeps its place in the list, with nothing to tick.
		tick.disabled = true
		tick.modulate.a = 0.0
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.modulate.a = 0.55
	var when := _text(h, item.when, 14, "muted")
	when.custom_minimum_size.x = 70
	_text(h, item.before, 16)
	if item.name != "":
		_text(h, g.w.by_id[item.name].name if g.w.by_id.has(item.name) else item.name, 16).add_theme_color_override("font_color", _colour(item.name))
	if item.after != "":
		_text(h, item.after, 16)
