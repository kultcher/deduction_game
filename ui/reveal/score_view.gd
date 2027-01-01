## The score: one sheet between the grim reveal's last card and its final screen (Michael, Dec 24; docs/design/scoring.md).
## It draws what it's given ({"total", "groups"}) and knows no points or rules: those are
## game/score.gd's. The wording is approved (Michael, Dec 24).
extends PanelContainer

const UITheme = preload("res://ui/theme.gd")

const TITLE := "The reckoning"
const WHY_TITLE := "Why you lost"
const WHY_MISSING := "True evidence that never reached your board:"   # (Michael, Dec 27)
const COUNT_SECONDS := 1.1
const WIDE := 1240.0
const NARROW := 860.0   # below this the two columns become one

var _total: Label
var _why: VBoxContainer


func build(score: Dictionary, reduced: bool = false, room: float = WIDE) -> void:
	var wide: float = minf(WIDE, room)
	name = "Score"
	var sb := StyleBoxFlat.new()
	sb.bg_color = UITheme.color("paper")
	sb.border_color = UITheme.color("border")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(30)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 18
	add_theme_stylebox_override("panel", sb)
	custom_minimum_size.x = wide
	var box := _box(self, true, 14)
	_label(box, TITLE, 46, "red", UITheme.headline_font()).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_total = _label(box, str(score.total), 88, "ink", UITheme.plaque_font())
	_total.name = "Total"
	_total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_why = VBoxContainer.new()
	_why.name = "WhyLost"
	_why.visible = false
	_why.add_theme_constant_override("separation", 9)
	box.add_child(_why)
	_rule(box)
	var columns := _box(box, wide < NARROW, 48 if wide >= NARROW else 22)
	var sides: Array = [_box(columns, true, 22), _box(columns, true, 22)]
	for side in sides:
		side.size_flags_horizontal = SIZE_EXPAND_FILL
		side.custom_minimum_size.x = (wide - 60.0 - 48.0) / 2.0 if wide >= NARROW else 0.0
	for i in score.groups.size():
		_group(sides[int(score.groups[i].get("right", false))], score.groups[i])
	if not reduced:
		_count_up(int(score.total))


## "Why you lost" (Michael, Dec 26; docs/design/scoring.md, section 6), as game/why_lost.gd gives it: {} shows nothing.
## It takes a while to work out, so it can come after the sheet is up.
func show_why(why: Dictionary, fade: bool = false) -> void:
	for c in _why.get_children():
		_why.remove_child(c)
		c.queue_free()
	_why.visible = not why.is_empty()
	if why.is_empty():
		return
	_rule(_why)
	_label(_why, WHY_TITLE, 24, "red", UITheme.plaque_font()).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wrapped(_why, why.line, 21, "ink").name = "Line"
	for c in why.cards:
		_quote(str(c.text))
	for group in why.get("away", []):   # whom the board ruled out (Michael, Dec 30); a case saved before then has none
		var gap := Control.new()   # so the heading sits nearer its own cards than the last person's (Herald on #1718)
		gap.custom_minimum_size.y = 4
		_why.add_child(gap)
		_wrapped(_why, group.line, 19, "ink")
		for c in group.cards:
			_quote(str(c.text), str(c.get("why", "")))
	if not why.missing.is_empty():
		_wrapped(_why, WHY_MISSING, 19, "ink")
		for m in why.missing:
			_quote(str(m)[0].to_upper() + str(m).substr(1))
	_wrapped(_why, why.caveat, 15, "ink_soft").name = "Caveat"
	if fade:
		_why.modulate.a = 0.0
		create_tween().tween_property(_why, "modulate:a", 1.0, 0.6)


func _wrapped(parent: Node, words: String, points: int, tint: String) -> Label:
	var l := _label(parent, words, points, tint)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## A card's words, set off on a paler slip, with why it pointed away from them in small type below, where there's a reason to give (Michael, Dec 31).
func _quote(words: String, why: String = "") -> void:
	var slip := PanelContainer.new()
	slip.name = "Card"
	slip.size_flags_horizontal = SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = UITheme.color("paper").lightened(0.35)
	sb.border_color = UITheme.color("border")
	sb.border_width_left = 4
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	slip.add_theme_stylebox_override("panel", sb)
	_why.add_child(slip)
	var lines := _box(slip, true, 2)
	for x in [[words, 17, "ink"]] + ([[why, 15, "ink_soft"]] if why != "" else []):
		var l := _label(lines, x[0], x[1], x[2])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = minf(760.0, custom_minimum_size.x - 100.0)


func _count_up(to: int) -> void:
	_total.text = "0"
	if not is_node_ready():
		await ready
	create_tween().tween_method(func(v): _total.text = str(roundi(v)), 0.0, float(to), COUNT_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _group(parent: Node, g: Dictionary) -> void:
	var b := _box(parent, true, 6)
	var head := _box(b, false)
	_label(head, g.title, 24, "red", UITheme.plaque_font()).size_flags_horizontal = SIZE_EXPAND_FILL
	_label(head, str(g.got), 24, "ink", UITheme.plaque_font()).size_flags_vertical = SIZE_SHRINK_END
	_rule(b)
	for r in g.rows:
		var line := _box(b, false, 12)
		var words := _box(line, true, -3)
		words.size_flags_horizontal = SIZE_EXPAND_FILL
		_label(words, r.what, 19, "ink")
		if str(r.get("how", "")) != "":
			_label(words, r.how, 15, "ink_soft").autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_label(line, "+%d" % r.points, 21, "ink_soft", UITheme.plaque_font()).size_flags_vertical = SIZE_SHRINK_CENTER


func _box(parent: Node, vertical: bool, sep: int = 8) -> BoxContainer:
	var b := BoxContainer.new()
	b.vertical = vertical
	b.add_theme_constant_override("separation", sep)
	parent.add_child(b)
	return b


func _label(parent: Node, words: String, points: int, tint: String, font: Font = null) -> Label:
	var l := Label.new()
	l.text = words
	l.add_theme_font_size_override("font_size", points)
	l.add_theme_color_override("font_color", UITheme.color(tint))
	if font != null:
		l.add_theme_font_override("font", font)
	parent.add_child(l)
	return l


func _rule(parent: Node) -> void:
	var r := ColorRect.new()
	r.color = Color(UITheme.color("border"), 0.6)
	r.custom_minimum_size = Vector2(0, 1)
	parent.add_child(r)
