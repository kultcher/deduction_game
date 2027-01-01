## The look and the place of the game's note window: the tutorial's (ui/tutorial.gd) and the first real case's notes (ui/first_case.gd). A gold frame and
## title bar, at the bottom right of the map beside the profile (Michael, Dec 26).
extends RefCounted

const UITheme = preload("res://ui/theme.gd")
const WIDTH := 560.0
const MARGIN := 8.0
const CLEAR := 14.0     # the gap kept from what mustn't be covered
const GLOW := Color(1.0, 0.56, 0.08)

static func frame() -> StyleBoxFlat:
	var f: StyleBoxFlat = UITheme.flat(UITheme.color("popup"), UITheme.color("accent"), 3, 10, 0)
	f.shadow_color = Color(GLOW, 0.0)
	f.shadow_size = 18
	return f

## The title bar, an HBox with the title already in it, and the padded box under it: {"band", "bar", "body", "col"}.
static func fill(panel: PanelContainer, title: String) -> Dictionary:
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 0)
	panel.add_child(outer)
	var band := PanelContainer.new()
	var gold: StyleBoxFlat = UITheme.flat(UITheme.color("accent"), Color.TRANSPARENT, 0, 0, 0)
	gold.corner_radius_top_left = 7
	gold.corner_radius_top_right = 7
	gold.content_margin_left = 14
	gold.content_margin_right = 14
	gold.content_margin_top = 2
	gold.content_margin_bottom = 3
	band.add_theme_stylebox_override("panel", gold)
	band.mouse_filter = Control.MOUSE_FILTER_PASS
	outer.add_child(band)
	var bar := HBoxContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_PASS
	band.add_child(bar)
	var tag := Label.new()
	tag.name = "NoteTitle"
	tag.text = title
	tag.add_theme_font_override("font", UITheme.headline_font())
	tag.add_theme_font_size_override("font_size", 26)
	tag.add_theme_color_override("font_color", UITheme.color("red"))
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(tag)
	var body := MarginContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_PASS
	for side in ["left", "right"]:
		body.add_theme_constant_override("margin_" + side, 14)
	body.add_theme_constant_override("margin_top", 8)
	body.add_theme_constant_override("margin_bottom", 10)
	outer.add_child(body)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_theme_constant_override("separation", 8)
	body.add_child(col)
	return {"band": band, "bar": bar, "body": body, "col": col}

static func note_text() -> RichTextLabel:
	var t := RichTextLabel.new()
	t.fit_content = true
	t.scroll_active = false
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = WIDTH - 34.0
	t.add_theme_font_override("normal_font", UITheme.serif())
	t.add_theme_font_size_override("normal_font_size", 18)
	return t

## A new note: the frame glows for a moment, so the eye goes to it. With reduced motion it keeps a steady, fainter glow. Returns the tween, or null.
static func light_up(panel: Control, style: StyleBoxFlat, still: bool) -> Tween:
	if still:
		style.shadow_color = Color(GLOW, 0.35)
		return null
	style.shadow_color = Color(GLOW, 0.85)
	var tw := panel.create_tween()
	tw.tween_property(style, "shadow_color", Color(GLOW, 0.3), 1.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	return tw

## The bottom right of the map in town, or INF anywhere else (the Case Board).
static func town_corner(m, sz: Vector2) -> Vector2:
	if m == null or m.get("profile") == null or m.get("map_stage") == null or not m.profile.is_visible_in_tree():
		return Vector2.INF
	if m.get("case_view") != null and m.case_view.is_visible_in_tree():
		return Vector2.INF
	return Vector2(m.profile.get_global_rect().position.x, m.map_stage.get_global_rect().end.y) - sz - Vector2(4, 4)

## `home`, or as near to it as the window can go straight up or down without covering any of `taken`.
static func clear_of(home: Vector2, sz: Vector2, taken: Array, vp: Vector2) -> Vector2:
	var tries: Array = [home]
	for r in taken:
		tries.append(Vector2(home.x, r.end.y + CLEAR))
		tries.append(Vector2(home.x, r.position.y - sz.y - CLEAR))
	var screen := Rect2(MARGIN, MARGIN, vp.x - MARGIN * 2.0, vp.y - MARGIN * 2.0)
	tries = tries.filter(func(p): return screen.encloses(Rect2(p, sz)) and not taken.any(func(r): return r.intersects(Rect2(p, sz))))
	tries.sort_custom(func(p, q): return absf(p.y - home.y) < absf(q.y - home.y))
	return tries[0] if not tries.is_empty() else home

## The buttons the player may need while a note is up: a talk's and a meeting's stand in the middle of the screen.
static func live_buttons(m) -> Array:
	var out: Array = []
	for parent in [m.get("actions"), m.conversation_view.controls if m.get("conversation_view") != null else null, m.get("travel_row")]:
		if parent == null or not parent.is_visible_in_tree():
			continue
		for b in parent.find_children("*", "Button", true, false):
			if b.is_visible_in_tree() and not b.is_queued_for_deletion():
				out.append(b.get_global_rect())
	return out

## Whether whoever is talking is still mid-line.
static func speaking(m) -> bool:
	var cv = m.get("conversation_view") if m != null else null
	return cv != null and cv.is_visible_in_tree() and cv.speech != null and cv.speech.visible_characters >= 0 and cv.speech.visible_characters < cv.reveal_total
