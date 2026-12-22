## Draft player-facing labels are listed in docs/field_manual.md.
extends Window

const Pages = preload("res://ui/wiki/wiki_pages.gd")
const UITheme = preload("res://ui/theme.gd")

const KIND_NAMES = {"info": "Information", "protect": "Protection", "passive": "Passive", "evil": "Evil"}
const CATEGORY_NAMES = {"role": "Role", "secret": "Burden", "mechanic": "Mechanic"}
const THUMB_HEIGHT = 112
const LANDING_COLUMNS = 3
const ARTICLE_IMAGE_WIDTH = 820
const HOME_META = "home"

var current_id: String = ""
var _pages
var _history: Array[String] = []
var _search: LineEdit
var _topics: Tree
var _article: RichTextLabel
var _landing: ScrollContainer
var _landing_cards: Array[Button] = []
var _syncing_topics := false
var _back: Button
## Starts the tutorial again, from the contents page (Michael, Dec 20; it was in More). Empty
## where the tutorial can't start.
var replay_tutorial: Callable = Callable()

## One entry point for Help and tutorial callers. An unknown ID leaves the screen alone.
static func open(host: Control, script_roles: Array, page_id: String = "", include_drafts: bool = false, replay_tutorial: Callable = Callable()) -> bool:
	var manual = host.get_node_or_null("FieldManual")
	if manual != null and not manual.is_queued_for_deletion():
		return manual.show_page(page_id)
	var pages := Pages.new(script_roles, include_drafts)
	if not page_id.is_empty() and pages.page(page_id).is_empty():
		return false
	manual = new()
	manual.name = "FieldManual"
	manual.hide()
	manual.title = "Diabologue"
	manual.theme = host.theme
	manual.transient = true
	manual.exclusive = true
	manual._pages = pages
	manual.replay_tutorial = replay_tutorial
	host.add_child(manual)
	manual.show_page(page_id)
	## The embedded window uses the host's logical coordinates under canvas stretching.
	var bounds := host.get_viewport_rect()
	var target_size := Vector2i(bounds.size * 0.92)
	if manual.is_embedded():
		manual.size = target_size
		manual.position = Vector2i(bounds.get_center() - Vector2(target_size) / 2.0)
		manual.show()
	else:
		manual.popup_centered(target_size)
	manual._search.grab_focus()
	return true

func _ready() -> void:
	close_requested.connect(queue_free)

	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", UITheme.panel("paper"))
	add_child(paper)
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layout := VBoxContainer.new()
	paper.add_child(layout)

	var toolbar := HBoxContainer.new()
	layout.add_child(toolbar)
	_back = Button.new()
	_back.text = "Back"
	_back.pressed.connect(_go_back)
	toolbar.add_child(_back)
	var home := Button.new()
	home.text = "Contents"
	home.pressed.connect(func(): show_page(""))
	toolbar.add_child(home)
	_search = LineEdit.new()
	_search.placeholder_text = "Search the Diabologue"
	_search.clear_button_enabled = true
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toolbar.add_child(_search)
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(queue_free)
	toolbar.add_child(close)

	var columns := HSplitContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(columns)
	_topics = _make_topics()
	columns.add_child(_topics)
	var reading := Control.new()
	reading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(reading)
	_article = RichTextLabel.new()
	_article.add_theme_color_override("default_color", UITheme.color("ink"))
	_article.add_theme_font_size_override("normal_font_size", 20)
	UITheme.rich_text_fonts(_article, UITheme.serif())
	_article.selection_enabled = true
	_article.meta_clicked.connect(_open_meta)
	_article.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	reading.add_child(_article)
	_landing = _make_landing()
	_landing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	reading.add_child(_landing)
	_search.text_changed.connect(_fill_topics)
	_fill_topics("")

## The table of contents. Its rows use the book's own numbering; while searching, it
## shows the flat list of matches instead.
func _make_topics() -> Tree:
	var tree := Tree.new()
	tree.custom_minimum_size.x = 380
	tree.hide_root = true
	tree.select_mode = Tree.SELECT_ROW
	tree.allow_search = false
	tree.auto_tooltip = false   # rows would repeat their own words (Michael, Dec 22)
	var ink := UITheme.color("ink")
	var edge := UITheme.color("border")
	tree.add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("paper"), edge, 1, 4, 10))
	tree.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	tree.add_theme_stylebox_override("hovered", UITheme.flat(UITheme.color("paper_dim"), edge, 0, 3, 3))
	var selected := UITheme.flat(UITheme.color("accent"), edge, 1, 3, 3)
	for style in ["selected", "selected_focus", "hovered_selected", "hovered_selected_focus"]:
		tree.add_theme_stylebox_override(style, selected)
	for color in ["font_color", "font_hovered_color", "font_selected_color", "font_hovered_selected_color"]:
		tree.add_theme_color_override(color, ink)
	tree.add_theme_font_override("font", UITheme.serif())
	tree.add_theme_font_size_override("font_size", 19)
	tree.add_theme_constant_override("draw_relationship_lines", 0)
	tree.add_theme_constant_override("draw_guides", 0)
	# The default fold arrows are drawn for dark panels and vanish on paper.
	tree.add_theme_icon_override("arrow", _fold_arrow(true))
	tree.add_theme_icon_override("arrow_collapsed", _fold_arrow(false))
	tree.item_selected.connect(_on_topic_selected)
	return tree

## A small ink triangle: pointing down when open, right when folded.
func _fold_arrow(open_section: bool) -> ImageTexture:
	const SIZE_PX = 13
	var image := Image.create(SIZE_PX, SIZE_PX, false, Image.FORMAT_RGBA8)
	var half := SIZE_PX / 2
	for along in range(half + 1):
		for across in range(along, SIZE_PX - along):
			var at := Vector2i(across, along + 3) if open_section else Vector2i(along + 3, across)
			image.set_pixelv(at, UITheme.color("ink_soft"))
	return ImageTexture.create_from_image(image)

## The landing page: the manual's main sections, each a card with a picture.
func _make_landing() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var page := MarginContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		page.add_theme_constant_override(side, 16)
	scroll.add_child(page)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 14)
	page.add_child(stack)
	var heading := Label.new()
	heading.text = "The Diabologue"
	heading.add_theme_font_override("font", UITheme.font_face(UITheme.serif(), true))
	heading.add_theme_font_size_override("font_size", 36)
	heading.add_theme_color_override("font_color", UITheme.color("ink"))
	stack.add_child(heading)
	if replay_tutorial.is_valid():
		var tutorial := Button.new()
		tutorial.name = "ReplayTutorial"
		tutorial.text = "Replay tutorial"
		tutorial.tooltip_text = preload("res://ui/term_defs.gd").TIPS.replay_tutorial
		tutorial.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		tutorial.pressed.connect(func():
			var start: Callable = replay_tutorial
			queue_free()
			start.call_deferred())
		stack.add_child(tutorial)
	var grid := GridContainer.new()
	grid.columns = LANDING_COLUMNS
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	stack.add_child(grid)
	for section in _pages.toc():
		if section.landing:
			grid.add_child(_make_card(section))
	return scroll

## Text and picture sit under a flat button that fills the card, so the card takes its
## height from its contents and still clicks and focuses as one control.
func _make_card(section: Dictionary) -> Control:
	var entry: Dictionary = _pages.page(section.id)
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("paper_dim"), UITheme.color("border"), 1, 4, 12))
	var body := VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 6)
	card.add_child(body)
	var thumb := TextureRect.new()
	thumb.custom_minimum_size.y = THUMB_HEIGHT
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(section.thumb):
		thumb.texture = load(section.thumb)
	body.add_child(thumb)
	body.add_child(_card_label(section.title, UITheme.font_face(UITheme.serif(), true), 22, "ink"))
	body.add_child(_card_label(entry.get("description", ""), UITheme.serif(), 17, "ink_soft"))
	var press := Button.new()
	press.flat = true
	press.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var over := UITheme.flat(Color(UITheme.color("accent"), 0.3), UITheme.color("red"), 2, 4, 0)
	for style in ["normal", "disabled"]:
		press.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	for style in ["hover", "pressed", "focus"]:
		press.add_theme_stylebox_override(style, over)
	press.pressed.connect(show_page.bind(section.id))
	press.set_meta("page_id", section.id)
	card.add_child(press)
	_landing_cards.append(press)
	return card

func _card_label(text: String, font: Font, size_px: int, color_name: String) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", UITheme.color(color_name))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		queue_free()

func show_page(id: String) -> bool:
	var entry: Dictionary = _pages.page(id)
	if not id.is_empty() and entry.is_empty():
		return false
	if current_id != id:
		_history.append(current_id)
	_display(id, entry)
	return true

func _go_back() -> void:
	if not _history.is_empty():
		var id: String = _history.pop_back()
		_display(id, _pages.page(id))

func _fill_topics(query: String) -> void:
	_syncing_topics = true
	_topics.clear()
	var root := _topics.create_item()
	if query.strip_edges().is_empty():
		for section in _pages.toc():
			_add_topic(root, section, 0)
	else:
		var matches: Array[Dictionary] = _pages.search(query)
		for entry in matches:
			var item := _topics.create_item(root)
			item.set_text(0, entry.title)
			item.set_metadata(0, entry.id)
		if matches.is_empty():
			var item := _topics.create_item(root)
			item.set_text(0, "No matching topics")
			item.set_selectable(0, false)
	_syncing_topics = false
	_select_topic()

func _add_topic(parent: TreeItem, node: Dictionary, depth: int) -> void:
	var item := _topics.create_item(parent)
	item.set_text(0, ("%s  %s" % [node.number, node.title]) if not node.number.is_empty() else node.title)
	item.set_metadata(0, node.id)
	if depth == 0:
		item.set_custom_font(0, UITheme.font_face(UITheme.serif(), true))
	for child in node.children:
		_add_topic(item, child, depth + 1)
	item.collapsed = true

func _on_topic_selected() -> void:
	if _syncing_topics:
		return
	var item := _topics.get_selected()
	if item != null:
		show_page(item.get_metadata(0))

## Shows where the current page sits: its row is selected and every section above it open.
func _select_topic() -> void:
	_syncing_topics = true
	_topics.deselect_all()
	var item := _find_topic(_topics.get_root(), current_id)
	if item != null:
		var above := item.get_parent()
		while above != null:
			above.collapsed = false
			above = above.get_parent()
		item.collapsed = false
		item.select(0)
		_topics.scroll_to_item(item)
	_syncing_topics = false

func _find_topic(item: TreeItem, id: String) -> TreeItem:
	if item == null:
		return null
	if item != _topics.get_root() and item.get_metadata(0) == id:
		return item
	for child in item.get_children():
		var found := _find_topic(child, id)
		if found != null:
			return found
	return null

func _open_meta(meta) -> void:
	show_page("" if str(meta) == HOME_META else str(meta))

func _display(id: String, entry: Dictionary) -> void:
	current_id = id
	_back.disabled = _history.is_empty()
	_select_topic()
	_landing.visible = id.is_empty()
	_article.visible = not id.is_empty()
	_article.clear()
	if not id.is_empty():
		_add_trail(id)
		if not entry.icon_path.is_empty():
			_article.add_image(load(entry.icon_path), 32, 32)
			_article.add_text(" ")
		_heading(entry.title, 30)
		if not id.begins_with("guide:"):
			var details := PackedStringArray([CATEGORY_NAMES[entry.category]])
			if entry.category == "role":
				details.append("Gifted" if entry.team == "Townsfolk" else entry.team)
				details.append(KIND_NAMES.get(entry.kind, entry.kind))
				if entry.on_script:
					details.append("May be in play")
			_article.add_text(" · ".join(details) + "\n\n" + entry.description + "\n")
		if not entry.tags.is_empty():
			_article.add_text("\n" + " · ".join(entry.tags) + "\n")
		if entry.marked:
			_article.add_text("\n")
			_append_links("[Marked](secret:marked) can affect this Gift's readings.\n")
		if entry.red_herring:
			_article.add_text("A red herring can affect this Gift's readings.\n")
		if not entry.prose.is_empty():
			_article.add_text("\n")
			for line in entry.prose.split("\n"):
				if line.begins_with("# "):
					_heading(line.substr(2), 23)
				elif line.strip_edges() == "---":
					_article.add_hr(90, 2, UITheme.color("border"))
					_article.add_text("\n")
				elif line.begins_with("{{image:") and line.ends_with("}}"):
					_add_article_image(line.substr(8, line.length() - 10))
				else:
					_append_links("• " + line.substr(2) if line.begins_with("- ") else line)
					_article.add_text("\n")
		_add_section_list(id)
	_article.scroll_to_line(0)

## A breadcrumb back through the contents, starting from the landing page.
func _add_trail(id: String) -> void:
	_article.push_font_size(16)
	_article.push_meta(HOME_META)
	_article.add_text("Diabologue")
	_article.pop()
	for step in _pages.trail(id):
		_article.add_text("  ›  ")
		_article.push_meta(step.id)
		_article.add_text(step.title)
		_article.pop()
	_article.pop()
	_article.add_text("\n")

## What a section holds, so a page with nothing of its own still leads somewhere.
func _add_section_list(id: String) -> void:
	var children: Array = _pages.children_of(id)
	if children.is_empty():
		return
	_article.add_text("\n")
	_heading("In this section", 23)
	for child in children:
		var entry: Dictionary = _pages.page(child.id)
		if not entry.icon_path.is_empty():
			_article.add_image(load(entry.icon_path), 24, 24)
			_article.add_text(" ")
		_article.push_meta(child.id)
		_add_run(entry.title, true, false, false)
		_article.pop()
		_article.add_text(": " + entry.description + "\n")

func _add_article_image(path: String) -> void:
	if ResourceLoader.exists(path):
		_article.add_image(load(path), ARTICLE_IMAGE_WIDTH)
		_article.add_text("\n")

func _heading(text: String, size_px: int) -> void:
	_article.push_font_size(size_px)
	_article.push_bold()
	_add_formatted(text + "\n")
	_article.pop()
	_article.pop()

func _append_links(text: String) -> void:
	_add_formatted(text, _pages.link_matches(text))

## Inline emphasis in prose: **bold**, *italic*, __underline__. A marker only
## counts when a matching closer follows it on the same line (or, once open, this
## marker is its closer); otherwise the marker is literal text. Single
## underscores are never emphasis: snake_case IDs would false-trigger.
## Emphasis may wrap a link: the scan is a single pass, so a marker opened
## before a link still applies to the link's label and closes after it, instead
## of leaking out as literal text on either side.
func _add_formatted(text: String, links: Array[RegExMatch] = []) -> void:
	var bold := false
	var italic := false
	var underline := false
	var link_idx := 0
	var i := 0
	while i < text.length():
		var link: RegExMatch = null
		var link_start := -1
		if link_idx < links.size():
			link = links[link_idx]
			link_start = link.get_start()
		var next := _next_marker(text, i)
		if link != null and link_start >= i and (next == -1 or link_start < next):
			if link_start > i:
				_add_run(text.substr(i, link_start - i), bold, italic, underline)
			var target: String = link.get_string(2)
			var exists: bool = not _pages.page(target).is_empty()
			if exists:
				_article.push_meta(target)
			_add_run(link.get_string(1), bold, italic, underline)
			if exists:
				_article.pop()
			i = link.get_end()
			link_idx += 1
		elif next == -1:
			_add_run(text.substr(i), bold, italic, underline)
			break
		else:
			if next > i:
				_add_run(text.substr(i, next - i), bold, italic, underline)
			if text.substr(next, 2) == "**":
				if bold or _has_closer(text, next + 2, "**"):
					bold = not bold
				else:
					_add_run("**", bold, italic, underline)
				i = next + 2
			elif text.substr(next, 2) == "__":
				if underline or _has_closer(text, next + 2, "__"):
					underline = not underline
				else:
					_add_run("__", bold, italic, underline)
				i = next + 2
			else:  # Single "*".
				if italic or _has_closer(text, next + 1, "*"):
					italic = not italic
				else:
					_add_run("*", bold, italic, underline)
				i = next + 1

func _add_run(text: String, bold: bool, italic: bool, underline: bool) -> void:
	if text.is_empty():
		return
	if bold:
		_article.push_bold()
	if italic:
		_article.push_italics()
	if underline:
		_article.push_underline()
	_article.add_text(text)
	if underline:
		_article.pop()
	if italic:
		_article.pop()
	if bold:
		_article.pop()

func _next_marker(text: String, from: int) -> int:
	var best := -1
	for marker in ["**", "__", "*"]:
		var at := text.find(marker, from)
		if at != -1 and (best == -1 or at < best):
			best = at
	return best

func _has_closer(text: String, from: int, marker: String) -> bool:
	return text.find(marker, from) != -1