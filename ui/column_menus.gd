## Presentation-only column layout; native menu indices, IDs and callbacks survive.
extends RefCounted
const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const NameColours = preload("res://ui/name_colours.gd")
const LIMIT = 8
## How soon after its panel closes a press on the menu's button counts as the same click.
const RECLICK_MS = 250
## How long a close made by clicking the menu's own button waits for that click to arrive at
## the button (a held click's release can come well after the panel closed).
const RECLICK_HOLD_MS = 1500

## For a menu opened from code rather than by a MenuButton or dropdown of its own. A click on what
## opened it closes it (the click outside), then arrives as a fresh press and used to open it again
## (Michael, Dec 22; playtest 32927: the menus in a conversation, after #1212 fixed only the
## dropdowns). Call `reopening` before opening: true means this press only closed the menu, so
## stop. Then `opened`: `key` says what opened it, and `over` whether the pointer is on it.
static func reopening(menu: Window, key) -> bool:
	# Still up when the press arrives: this press closes it.
	var opener: Array = menu.get_meta("opener", [])
	if opener.size() == 2 and str(opener[0]) == str(key) and (is_open(menu) if menu is PopupMenu else menu.visible):
		if menu is PopupMenu:
			close(menu)
		else:
			menu.hide()
		if menu.has_meta("closed_by_opener"):
			menu.remove_meta("closed_by_opener")
		return true
	var closed: Array = menu.get_meta("closed_by_opener", [])
	if menu.has_meta("closed_by_opener"):
		menu.remove_meta("closed_by_opener")
	return closed.size() == 2 and str(closed[0]) == str(key) and Time.get_ticks_msec() - int(closed[1]) < RECLICK_HOLD_MS

static func opened(menu: Window, key, over: Callable) -> void:
	menu.set_meta("opener", [key, over])
	if menu is PopupMenu:
		return   # its panel of buttons reports the close (show_columns)
	if not menu.has_meta("opener_watched"):
		menu.set_meta("opener_watched", true)
		menu.popup_hide.connect(func(): note_closed(menu))

## A button, or any control, that opens a menu.
static func opened_by(menu: Window, opener: Control) -> void:
	var held = weakref(opener)
	opened(menu, opener.get_instance_id(), func():
		var o = held.get_ref()
		return o != null and o.is_visible_in_tree() and o.get_global_rect().has_point(o.get_global_mouse_position()))

static func note_closed(menu: Window) -> void:
	var opener: Array = menu.get_meta("opener", [])
	if opener.size() == 2 and mouse_down() and opener[1].call():
		menu.set_meta("closed_by_opener", [opener[0], Time.get_ticks_msec()])

static func watch(node: Node) -> void:
	var tree = node.get_tree()
	if tree.has_meta("column_menus_installed"):
		return
	tree.set_meta("column_menus_installed", true)
	tree.node_added.connect(func(added):
		if added is PopupMenu: bind(added))
	for menu in tree.root.find_children("*", "PopupMenu", true, false):
		bind(menu)

static func bind(menu: PopupMenu) -> void:
	if menu.has_meta("column_menu_bound"):
		return
	menu.set_meta("column_menu_bound", true)
	menu.about_to_popup.connect(func():
		# A click on the menu's own button while its panel is open closes the panel (the
		# click outside it), then reaches the button, which opened it again: a flicker.
		# That click now just closes it (Michael, Dec 19).
		# Not by timing alone: a slow or held click lands long after the panel closed, and
		# reopened it (playtest 35941, U1/U2). If the closing click was on the button itself,
		# that click only closes it, however long it took.
		# And the press can arrive before the panel closes: a MenuButton or dropdown opens on the
		# press itself, while its panel is still up. That press closes it (playtest 32927; the two
		# marks below cover the other order).
		var panel = menu.get_meta("column_popup") if menu.has_meta("column_popup") else null
		if _owned_by_button(menu) and is_instance_valid(panel) and panel.visible:
			(func():
				close(menu)
				# This press has done its closing: the next one opens the menu.
				menu.set_meta("column_closed_at", -RECLICK_MS)
				menu.set_meta("column_closed_on_button", -RECLICK_HOLD_MS)).call_deferred()
			return
		var closed_by_button: bool = Time.get_ticks_msec() - int(menu.get_meta("column_closed_on_button", -RECLICK_HOLD_MS)) < RECLICK_HOLD_MS
		if _owned_by_button(menu) and (closed_by_button or Time.get_ticks_msec() - int(menu.get_meta("column_closed_at", -RECLICK_MS)) < RECLICK_MS):
			menu.set_meta("column_closed_at", -RECLICK_MS)
			menu.set_meta("column_closed_on_button", -RECLICK_HOLD_MS)
			menu.hide.call_deferred()
			return
		var count = 0
		for i in range(menu.item_count):
			if not menu.is_item_separator(i): count += 1
		# Every menu opens as a panel of plaque buttons like the dialogue options (Michael,
		# Nov 28: "More ▾" and the board's filters were bare text on a grey box); past
		# eight entries it splits into balanced columns.
		if count > 0:
			_open_if_shown.call_deferred(menu))

## The panel opens a frame after the menu; a menu closed in between stays closed.
static func _open_if_shown(menu: PopupMenu) -> void:
	if is_instance_valid(menu) and menu.visible:
		show_columns(menu)

static func groups(menu: PopupMenu) -> Array:
	var titles: Array = []
	var indices = {}
	var section = ""
	for i in range(menu.item_count):
		if menu.is_item_separator(i):
			section = menu.get_item_text(i)
			continue
		var category: String = section
		if category == "":
			var role = menu.get_item_metadata(i)
			if not role is String or role not in C.ROLES:
				for key in C.ROLES:
					if menu.get_item_text(i) == C.role_name(key):
						role = key
						break
			if role is String and role in C.ROLES:
				category = "Gifts of the town" if C.ROLES[role].align == "good" else "The Demon's side"
		if not indices.has(category):
			titles.append(category)
			indices[category] = []
		indices[category].append(i)
	var result: Array = []
	for title in titles:
		var items: Array = indices[title]
		var columns = ceili(items.size() / float(LIMIT))
		var offset = 0
		for col in range(columns):
			var count = ceili((items.size() - offset) / float(columns - col))
			result.append({"title": title, "indices": items.slice(offset, offset + count)})
			offset += count
	return result

static func show_columns(menu: PopupMenu) -> void:
	if not is_instance_valid(menu) or not menu.is_inside_tree(): return
	var at = menu.position
	var focused = menu.get_focused_item()
	menu.hide()
	var old = menu.get_meta("column_popup") if menu.has_meta("column_popup") else null
	if is_instance_valid(old): old.queue_free()
	var owner = menu.get_parent().get_window()
	var popup = PopupPanel.new()
	popup.name = "ColumnMenu"
	# It stands in for a dropdown, so it ticks for the item chosen but plays no page as it
	# opens and closes (ui/sfx.gd META_WINDOW; Codex on #1124). Set before it enters the tree.
	popup.set_meta("sfx_window", "none")
	# A window added to the root doesn't inherit the screen's theme: carry it over, or the
	# buttons come out as the engine's grey boxes.
	popup.theme = theme_for(menu)
	# A gold edge and room inside, to sit with the plaques (Limner).
	popup.add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("popup"), UITheme.color("accent").darkened(0.15), 2, 6, 10))
	owner.add_child(popup)
	menu.set_meta("column_popup", popup)
	popup.popup_hide.connect(popup.queue_free, CONNECT_ONE_SHOT)
	popup.popup_hide.connect(func():
		if is_instance_valid(menu): note_closed(menu), CONNECT_ONE_SHOT)
	popup.popup_hide.connect(func():
		if is_instance_valid(menu) and _owned_by_button(menu):
			menu.set_meta("column_closed_at", Time.get_ticks_msec())
			if closed_on_button(menu):
				menu.set_meta("column_closed_on_button", Time.get_ticks_msec()), CONNECT_ONE_SHOT)
	var weak_popup = weakref(popup)
	menu.tree_exiting.connect(func():
		var window = weak_popup.get_ref()
		if window != null: window.queue_free(), CONNECT_ONE_SHOT)
	var scroll = ScrollContainer.new()
	scroll.follow_focus = true
	popup.add_child(scroll)
	var content = VBoxContainer.new()
	scroll.add_child(content)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	content.add_child(row)
	var columns: Array = []
	var all: Array = []
	var section_rows = {}
	for group in groups(menu):
		var column = VBoxContainer.new()
		column.name = "Options"
		# A section heading spans its columns, rather than repeating above each.
		if not section_rows.has(group.title):
			var section = VBoxContainer.new()
			row.add_child(section)
			if group.title != "":
				var label = Label.new()
				label.text = group.title
				label.add_theme_color_override("font_color", UITheme.color("accent"))
				section.add_child(label)
			var options = HBoxContainer.new()
			options.add_theme_constant_override("separation", 12)
			section.add_child(options)
			section_rows[group.title] = options
		section_rows[group.title].add_child(column)
		var buttons: Array = []
		for index in group.indices:
			var button = Button.new()
			button.text = menu.get_item_text(index)
			button.icon = menu.get_item_icon(index)
			# Each entry is as wide as its text (Michael, Nov 29: the town-size options were cut to
			# "7 townsfolk (5 gifts"), up to a cap; only text past the cap is clipped.
			var text_w: float = _text_width(menu, button.text) + 40.0 + (24.0 if button.icon != null else 0.0)
			button.clip_text = text_w > MAX_ENTRY_WIDTH
			button.custom_minimum_size = Vector2(clampf(text_w, 200.0, MAX_ENTRY_WIDTH), 30)
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			# The entry's own tooltip. The label is repeated only when it's cut short (Michael, Dec 22:
			# no tooltip that just says the label again).
			var tip_lines: Array = [menu.get_item_tooltip(index), menu.get_item_text(index) if button.clip_text else ""]
			button.tooltip_text = "\n".join(PackedStringArray(tip_lines.filter(func(t): return t != "")))
			button.disabled = menu.is_item_disabled(index)
			NameColours.ink(button, NameColours.person_in(menu.get_item_text(index)))   # (Michael, Dec 22)
			button.set_meta("menu_index", index)
			if menu.is_item_checkable(index) or menu.is_item_radio_checkable(index):
				# A box, ticked or not, says "this is a setting" before it's on (Limner).
				button.text = ("☑ " if menu.is_item_checked(index) else "☐ ") + button.text
				# A ticked entry shows as a pressed (red) plaque, like the board's active tabs.
				button.toggle_mode = true
				button.set_pressed_no_signal(menu.is_item_checked(index))
			button.pressed.connect(func(): activate(menu, index, popup, button))
			# An untitled separator keeps its entries apart with a gap (the dev log and Exit
			# in More; Limner).
			if index > 0 and menu.is_item_separator(index - 1) and menu.get_item_text(index - 1) == "" and column.get_child_count() > 0:
				var gap := Control.new()
				gap.custom_minimum_size.y = 10
				column.add_child(gap)
			column.add_child(button)
			if not button.disabled:
				buttons.append(button)
				all.append(button)
		columns.append(buttons)
	# Explicit neighbours keep arrows and tab useful across separate VBoxes.
	for ci in range(columns.size()):
		var column: Array = columns[ci]
		for ri in range(column.size()):
			var button: Button = column[ri]
			button.focus_neighbor_top = button.get_path_to(column[posmod(ri - 1, column.size())])
			button.focus_neighbor_bottom = button.get_path_to(column[(ri + 1) % column.size()])
			for pair in [[SIDE_LEFT, -1], [SIDE_RIGHT, 1]]:
				for step in range(1, columns.size() + 1):
					var other: Array = columns[posmod(ci + pair[1] * step, columns.size())]
					if not other.is_empty():
						button.set_focus_neighbor(pair[0], button.get_path_to(other[mini(ri, other.size() - 1)]))
						break
	for i in range(all.size()):
		all[i].focus_next = all[i].get_path_to(all[(i + 1) % all.size()])
		all[i].focus_previous = all[i].get_path_to(all[posmod(i - 1, all.size())])
	popup.window_input.connect(func(event):
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			popup.hide())
	# A footnote under the entries, at the bottom right (the build, in More; Michael, Dec 20).
	if menu.has_meta("column_footnote") and str(menu.get_meta("column_footnote")) != "":
		var note := Label.new()
		note.name = "Footnote"
		note.text = str(menu.get_meta("column_footnote"))
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		note.add_theme_font_size_override("font_size", 13)
		note.add_theme_color_override("font_color", UITheme.color("muted"))
		content.add_child(note)
	_fit_popup(popup, scroll, content, at)
	for button in all:
		if button.get_meta("menu_index") == focused:
			button.grab_focus()
			return
	if not all.is_empty(): all[0].grab_focus()

## Whether a button opens the menu (a MenuButton or OptionButton). Only its press can open
## the menu right after the panel closes, and a click elsewhere closes the panel without one;
## a context menu, popped up from code at a new spot, isn't held back.
## Whether the pointer is on the menu's own button as its panel closes: the click that closed
## it is a click on the button, which would otherwise open it again.
static func closed_on_button(menu: PopupMenu) -> bool:
	var button = menu.get_parent()
	if not (button is Control) or not button.is_visible_in_tree():
		return false
	# A click closed it, not Escape with the pointer resting on the button (Codex on #1212).
	if not mouse_down():
		return false
	return button.get_global_rect().has_point(button.get_global_mouse_position())

## Whether a mouse button is held as the panel closes: the close came from a click.
static func mouse_down() -> bool:
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)

static func _owned_by_button(menu: PopupMenu) -> bool:
	var button = menu.get_parent()
	return button is MenuButton or button is OptionButton

## Whether the menu is showing, as itself or as its panel of buttons.
static func is_open(menu: PopupMenu) -> bool:
	if menu.visible:
		return true
	var panel = menu.get_meta("column_popup") if menu.has_meta("column_popup") else null
	return is_instance_valid(panel) and panel.visible

## Close the menu from code, panel included (PopupMenu.hide() alone leaves the panel up).
static func close(menu: PopupMenu) -> void:
	menu.hide()
	var panel = menu.get_meta("column_popup") if menu.has_meta("column_popup") else null
	if is_instance_valid(panel):
		panel.hide()

## The theme of the nearest themed control the menu belongs to (or its window's), so the
## column panel matches the screen it opened from.
## The widest an entry grows before its text is clipped.
const MAX_ENTRY_WIDTH := 620.0

## The width of an entry's text in the theme its plaque will use.
static func _text_width(menu: PopupMenu, text: String) -> float:
	var th: Theme = theme_for(menu)
	var font: Font = th.default_font if th != null and th.default_font != null else ThemeDB.fallback_font
	var fs: int = th.default_font_size if th != null and th.default_font_size > 0 else 16
	if th != null and th.has_font_size("font_size", "Button"):
		fs = th.get_font_size("font_size", "Button")
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x

static func theme_for(menu: PopupMenu) -> Theme:
	var node: Node = menu.get_parent()
	while node != null:
		if (node is Control or node is Window) and node.theme != null:
			return node.theme
		node = node.get_parent()
	return null

static func activate(menu: PopupMenu, index: int, popup: PopupPanel, button: Button) -> void:
	if menu.is_item_disabled(index): return
	var submenu = menu.get_item_submenu(index)
	if submenu != "":
		var child = menu.get_node_or_null(NodePath(submenu))
		if child is PopupMenu:
			child.position = popup.position + Vector2i(button.position + Vector2(button.size.x, 0))
			child.popup()
		return
	var keep = not menu.hide_on_checkable_item_selection and (menu.is_item_checkable(index) or menu.is_item_radio_checkable(index))
	menu.id_pressed.emit(menu.get_item_id(index))
	menu.index_pressed.emit(index)
	if keep:
		button.text = ("☑ " if menu.is_item_checked(index) else "☐ ") + menu.get_item_text(index)
		button.set_pressed_no_signal(menu.is_item_checked(index))
	else:
		popup.hide()

## The game's handcrafted Button pickers use the same balanced eight-item rule.
static func balance(content: Control) -> Control:
	for child in content.get_children():
		if child is Control:
			var balanced = balance(child)
			if balanced != child:
				var at = child.get_index()
				content.remove_child(child)
				content.add_child(balanced)
				content.move_child(balanced, at)
				child.queue_free()
	if not content is VBoxContainer: return content
	var buttons: Array = content.get_children().filter(func(n): return n is Button)
	var others: Array = content.get_children().filter(func(n): return not n is Button)
	if buttons.size() <= LIMIT or others.size() > 1 or (others.size() == 1 and not others[0] is Label): return content
	var section = VBoxContainer.new()
	if not others.is_empty():
		content.remove_child(others[0])
		section.add_child(others[0])
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	section.add_child(row)
	var count = ceili(buttons.size() / float(LIMIT))
	var offset = 0
	for col in range(count):
		var box = VBoxContainer.new()
		row.add_child(box)
		var size = ceili((buttons.size() - offset) / float(count - col))
		for button in buttons.slice(offset, offset + size):
			content.remove_child(button)
			box.add_child(button)
		offset += size
	return section

## Where a popup should open for a point in `ctrl`'s own coordinates. Embedded popups (the
## default) take logical viewport units, not OS screen pixels; the two only agree at 1080p,
## 100% scale, fullscreen (release audit, Nov 27). Same rule as main_pickers.gd's anchor.
static func popup_point(ctrl: Control, local: Vector2) -> Vector2i:
	if ctrl.get_window().gui_embed_subwindows:
		return Vector2i(ctrl.get_global_transform_with_canvas() * local)
	return Vector2i(ctrl.get_screen_transform() * local)

static func fit_picker(popup: PopupPanel, content: Control, at: Vector2i) -> void:
	var scroll = ScrollContainer.new()
	scroll.follow_focus = true
	popup.add_child(scroll)
	scroll.add_child(content)
	_fit_popup(popup, scroll, content, at)

static func _fit_popup(popup: PopupPanel, scroll: ScrollContainer, content: Control, at: Vector2i) -> void:
	# Measure after joining the tree: theme and nested-container minimums settle
	# asynchronously. A previous picker must not constrain this one's window.
	var fit = func():
		if not is_instance_valid(popup) or not is_instance_valid(content): return
		var owner = popup.get_parent().get_window()
		var bounds = Rect2i(Vector2i.ZERO, Vector2i(owner.get_visible_rect().size)) if owner.gui_embed_subwindows else Rect2i(owner.position, owner.size)
		var margin = popup.get_theme_stylebox("panel").get_minimum_size()
		var wanted = content.get_combined_minimum_size() + margin + Vector2(16, 16)
		var limit = Vector2i(maxi(40, bounds.size.x - 24), maxi(40, bounds.size.y - 24))
		var extent = Vector2i(mini(ceili(wanted.x), limit.x), mini(ceili(wanted.y), limit.y))
		popup.min_size = Vector2i.ZERO
		scroll.custom_minimum_size = Vector2(extent) - margin
		popup.max_size = limit
		var position = Vector2i(clampi(at.x, bounds.position.x + 12, maxi(bounds.position.x + 12, bounds.end.x - extent.x - 12)),
			clampi(at.y, bounds.position.y + 12, maxi(bounds.position.y + 12, bounds.end.y - extent.y - 12)))
		popup.popup(Rect2i(position, extent))
	fit.call_deferred()
