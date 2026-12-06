## Draft player-facing labels are listed in docs/field_manual.md.
extends Window

const Pages = preload("res://ui/wiki/wiki_pages.gd")
const UITheme = preload("res://ui/theme.gd")
const Tuning = preload("res://sim/tuning.gd")
## The gifts of the dead read a Marked soul as an evil role this often (Michael, Dec 6, from
## Lantern's audit): the sim's and the judge's GRAVEDIGGER_MARKED_EVIL_CHANCE. DRAFT wording,
## for Michael's end-of-project pass.
const DEAD_READS_MARKED = ["gravedigger", "executor"]
static func marked_dead_line() -> String:
	return "To the [Gravedigger](role:gravedigger) and the [Executor](role:executor), a [Marked](secret:marked) soul reads as an evil role %d%% of the time." % roundi(Tuning.Setup.GRAVEDIGGER_MARKED_EVIL_CHANCE * 100.0)

const KIND_NAMES = {"info": "Information", "protect": "Protection", "passive": "Passive", "evil": "Evil"}
const CATEGORY_NAMES = {"role": "Role", "secret": "Burden", "mechanic": "Mechanic",
	"basics": "Basics", "people": "People", "evidence": "Evidence",
	"roles_evil": "Roles & Evil", "progress": "Progress"}

var current_id: String = ""
var _pages
var _overview: String
var _history: Array[String] = []
var _search: LineEdit
var _topics: ItemList
var _article: RichTextLabel
var _back: Button

## One entry point for Help and tutorial callers. An unknown ID leaves the screen alone.
static func open(host: Control, script_roles: Array, overview: String, page_id: String = "", include_drafts: bool = false) -> bool:
	var manual = host.get_node_or_null("FieldManual")
	if manual != null and not manual.is_queued_for_deletion():
		return manual.show_page(page_id)
	var pages := Pages.new(script_roles, include_drafts)
	if not page_id.is_empty() and pages.page(page_id).is_empty():
		return false
	manual = new()
	manual.name = "FieldManual"
	manual.hide()
	manual.title = "Field Manual"
	manual.theme = host.theme
	manual.transient = true
	manual.exclusive = true
	manual._pages = pages
	manual._overview = overview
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
	var overview := Button.new()
	overview.text = "How to play"
	overview.pressed.connect(func(): show_page(""))
	toolbar.add_child(overview)
	_search = LineEdit.new()
	_search.placeholder_text = "Search the manual"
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
	_topics = ItemList.new()
	_topics.custom_minimum_size.x = 320
	var ink := UITheme.color("ink")
	var edge := UITheme.color("border")
	_topics.add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("paper"), edge, 1, 4, 10))
	_topics.add_theme_stylebox_override("hovered", UITheme.flat(UITheme.color("paper_dim"), edge, 1, 3, 3))
	var selected := UITheme.flat(UITheme.color("accent"), edge, 1, 3, 3)
	for style in ["selected", "selected_focus", "hovered_selected", "hovered_selected_focus"]:
		_topics.add_theme_stylebox_override(style, selected)
	for color in ["font_color", "font_hovered_color", "font_selected_color", "font_hovered_selected_color"]:
		_topics.add_theme_color_override(color, ink)
	_topics.item_selected.connect(func(index: int): show_page(_topics.get_item_metadata(index)))
	columns.add_child(_topics)
	_article = RichTextLabel.new()
	_article.add_theme_color_override("default_color", UITheme.color("ink"))
	_article.add_theme_font_size_override("normal_font_size", 20)
	UITheme.rich_text_fonts(_article, UITheme.serif())
	_article.selection_enabled = true
	_article.meta_clicked.connect(func(id): show_page(str(id)))
	columns.add_child(_article)
	_search.text_changed.connect(_fill_topics)
	_fill_topics("")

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
	_topics.clear()
	for entry in _pages.search(query):
		var index := _topics.add_item(entry.title)
		_topics.set_item_metadata(index, entry.id)
	if _topics.item_count == 0:
		var index := _topics.add_item("No matching topics")
		_topics.set_item_selectable(index, false)
	_select_topic()

func _select_topic() -> void:
	_topics.deselect_all()
	for index in range(_topics.item_count):
		if _topics.get_item_metadata(index) == current_id:
			_topics.select(index)
			_topics.ensure_current_is_visible()
			break

func _display(id: String, entry: Dictionary) -> void:
	current_id = id
	_back.disabled = _history.is_empty()
	_select_topic()
	_article.clear()
	if id.is_empty():
		_article.add_text(_overview)
	else:
		if not entry.icon_path.is_empty():
			_article.add_image(load(entry.icon_path), 32, 32)
			_article.add_text(" ")
		_heading(entry.title, 30)
		var details := PackedStringArray([CATEGORY_NAMES[entry.category]])
		if entry.category == "role":
			details.append(entry.team)
			details.append(KIND_NAMES.get(entry.kind, entry.kind))
			if entry.on_script:
				details.append("May be in play")
		_article.add_text(" · ".join(details) + "\n\n" + entry.description + "\n")
		if not entry.tags.is_empty():
			_article.add_text("\n" + " · ".join(entry.tags) + "\n")
		if entry.marked:
			_article.add_text("\n")
			if id.trim_prefix("role:") in DEAD_READS_MARKED:
				_append_links("[Marked](secret:marked) can affect this gift's readings: a Marked soul reads as an evil role %d%% of the time.\n" % roundi(Tuning.Setup.GRAVEDIGGER_MARKED_EVIL_CHANCE * 100.0))
			else:
				_append_links("[Marked](secret:marked) can affect this gift's readings.\n")
		if id == "secret:marked":
			_article.add_text("\n")
			_append_links(marked_dead_line() + "\n")
		if entry.red_herring:
			_article.add_text("A red herring can affect this gift's readings.\n")
		if not entry.prose.is_empty():
			_article.add_text("\n")
			for line in entry.prose.split("\n"):
				if line.begins_with("# "):
					_heading(line.substr(2), 23)
				elif line.strip_edges() == "---":
					_article.add_hr(90, 2, UITheme.color("border"))
					_article.add_text("\n")
				else:
					_append_links("• " + line.substr(2) if line.begins_with("- ") else line)
					_article.add_text("\n")
	_article.scroll_to_line(0)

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