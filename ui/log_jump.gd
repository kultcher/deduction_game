## The text log's "Scroll to bottom" button (playtest 35941, U6; Michael, Dec 21): it appears
## once the player has scrolled back about two pages, and takes them back to the latest line.
extends RefCounted

const UITheme = preload("res://ui/theme.gd")

const PAGES_BACK = 2.0
const TEXT = "Scroll to bottom"

## Whether the button shows: scrolled back at least PAGES_BACK pages from the end.
static func should_show(value: float, page: float, max_value: float) -> bool:
	if page <= 0.0:
		return false
	return (max_value - page - value) >= page * PAGES_BACK

## Puts the button in the log's bottom-right corner and keeps its visibility up to date.
static func attach(log: RichTextLabel) -> Button:
	var button := Button.new()
	button.name = "ScrollToBottom"
	button.text = TEXT
	button.tooltip_text = "Back to the latest lines"
	button.focus_mode = Control.FOCUS_NONE
	button.visible = false
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	button.offset_right = -18.0   # clear of the scroll bar
	button.offset_bottom = -8.0
	log.add_child(button)
	var bar: VScrollBar = log.get_v_scroll_bar()
	var update := func():
		button.visible = should_show(bar.value, bar.page, bar.max_value)
	bar.value_changed.connect(func(_v): update.call())
	bar.changed.connect(update)
	button.pressed.connect(func():
		bar.value = bar.max_value
		log.scroll_to_line(maxi(0, log.get_line_count() - 1))
		button.visible = false)
	return button
