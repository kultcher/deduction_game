## The score: one sheet between the grim reveal's last card and its final screen (Michael, Dec 24; docs/design/scoring.md).
## It draws what it's given ({"total", "groups", "missed"}) and knows no points or rules: those are
## game/score.gd's. Every line on it is DRAFT wording for Michael.
extends PanelContainer

const UITheme = preload("res://ui/theme.gd")

const TITLE := "The reckoning"
const MISSED := "Still to earn: %s."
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
	# Kept for "Why you lost", which needs a way to tell the reasons apart first (docs/design/scoring.md, section 6).
	_why = VBoxContainer.new()
	_why.name = "WhyLost"
	_why.visible = false
	box.add_child(_why)
	_rule(box)
	var columns := _box(box, wide < NARROW, 48 if wide >= NARROW else 22)
	var sides: Array = [_box(columns, true, 22), _box(columns, true, 22)]
	for side in sides:
		side.size_flags_horizontal = SIZE_EXPAND_FILL
		side.custom_minimum_size.x = (wide - 60.0 - 48.0) / 2.0 if wide >= NARROW else 0.0
	for i in score.groups.size():
		_group(sides[int(score.groups[i].get("right", false))], score.groups[i])
	if not score.missed.is_empty():
		_rule(box)
		var m := _label(box, MISSED % ", ".join(PackedStringArray(score.missed)), 17, "ink_soft")
		m.name = "Missed"
		m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if not reduced:
		_count_up(int(score.total))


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
