## A compact right-hand column in The town. All detail stays inside its scroll.
extends PanelContainer

const UITheme = preload("res://ui/theme.gd")
const Report = preload("res://ui/reveal/influence_report.gd")
const GOLD = Color("#f4ce80")
const MINT = Color("#83dcc6")
const BLUE = Color("#86c4ff")
const RED = Color("#ff726b")
const ROSE = Color("#ffbab1")

var rows: Array
var selected := -1
var plots := []
var day_detail: Label
var buttons := []


static func label(parent: Control, words: String, points := 16, tint := Color("#eee5d2")) -> Label:
	var l := Label.new()
	l.text = words
	l.add_theme_color_override("font_color", tint)
	l.add_theme_font_size_override("font_size", points)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l


func build(data: Dictionary) -> void:
	name = "YourInfluence"
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var paper := StyleBoxFlat.new()
	paper.bg_color = UITheme.color("panel")
	paper.border_color = UITheme.color("border")
	paper.border_width_top = 2
	paper.set_content_margin_all(18)
	add_theme_stylebox_override("panel", paper)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	add_child(box)
	var heading := label(box, "Your hand in it", 27, GOLD)
	heading.add_theme_font_override("font", UITheme.headline_font())
	var totals := HBoxContainer.new()
	totals.add_theme_constant_override("separation", 14)
	box.add_child(totals)
	var votes := VBoxContainer.new()
	var minds := VBoxContainer.new()
	for column in [votes, minds]:
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		totals.add_child(column)
	var estimate := "%d votes swayed" % data.votes if data.votes != 1 else "1 vote swayed"
	if data.eligible == data.unknown:
		label(votes, "Votes swayed", 20, GOLD)
		label(votes, "No votes to compare." if data.eligible == 0 else "Too little evidence to tell.")
	else:
		label(votes, estimate, 20, GOLD)
		label(votes, "To hang   %d evil, %d innocent\nTo spare   %d evil, %d innocent" % data.counts)
	label(minds, "%d minds changed" % data.people if data.people != 1 else "1 mind changed", 20, MINT)
	label(minds, "%d %s toward the truth\n%d away from it" % [data.closer, "shift" if data.closer == 1 else "shifts", data.moves - data.closer])
	var note := "Vote changes are estimates for good voters."
	if data.unknown > 0:
		note += " %d %s excluded." % [data.unknown, "vote was" if data.unknown == 1 else "votes were"]
	label(box, note, 14, UITheme.color("heard"))
	if not data.stories.is_empty():
		box.add_child(HSeparator.new())
		for story in data.stories:
			label(box, story)
	rows = data.days
	if not rows.is_empty():
		box.add_child(HSeparator.new())
		_chart(box, "How the town took you", [["Liked", GOLD], ["Believed", MINT]], true)
		_chart(box, "Whom they suspected", [["Demon", RED], ["Minions", ROSE], ["Most suspected innocent", BLUE]], false)
		var strip := HBoxContainer.new()
		box.add_child(strip)
		for i in rows.size():
			var b := Button.new()
			b.text = ("Day %d" if rows.size() <= 5 else "D%d") % rows[i].day
			if rows[i].get("public_case", false):
				b.text += " *"
			if rows[i].get("death", false):
				b.text += " x"
			b.flat = true
			b.toggle_mode = true
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.tooltip_text = describe_day(rows[i])
			b.pressed.connect(select_day.bind(i))
			strip.add_child(b)
			buttons.append(b)
		if rows.any(func(row): return row.has("death") or row.has("public_case")):
			label(box, "* Public case      x Execution or sacrifice", 14, UITheme.color("muted"))
		day_detail = label(box, "", 15, UITheme.color("heard"))
		day_detail.name = "DayDetail"
		select_day(rows.size() - 1)
	var toggle := Button.new()
	toggle.name = "InfluenceDetails"
	toggle.text = "Show the details"
	toggle.toggle_mode = true
	box.add_child(toggle)
	var more := VBoxContainer.new()
	more.name = "InfluenceLedger"
	more.visible = false
	more.add_theme_constant_override("separation", 7)
	box.add_child(more)
	label(more, data.questions, 15, MINT)
	label(more, "The estimate keeps the same nominations and compares each vote without your vote signal, arguments and evidence that only reached the voter through you. A change of mind counts once per listener, subject and day.", 15, UITheme.color("heard"))
	for line in data.details:
		label(more, line, 15)
	toggle.toggled.connect(func(on):
		more.visible = on
		toggle.text = "Hide the details" if on else "Show the details")


static func describe_day(day: Dictionary) -> String:
	var lines := ["Day %d" % day.day]
	for phase in ["dawn", "meeting_close", "final"]:
		if day.samples.has(phase):
			var point: Dictionary = day.samples[phase]
			lines.append("%s   %d %s" % [{"dawn": "Dawn", "meeting_close": "Meeting close", "final": "End of game"}[phase], point.observers.size(), "good listener" if point.observers.size() == 1 else "good listeners"])
			lines.append_array(point.trust + point.info)
	lines.append_array(day.marks)
	return "\n".join(lines)


func select_day(index: int) -> void:
	selected = index
	for i in buttons.size():
		buttons[i].set_pressed_no_signal(index == i)
	var day: Dictionary = rows[index]
	var lines: Array = day.info + day.marks
	if not day.trust.is_empty():
		lines.push_front(". ".join(day.trust.map(func(t): return t.left(1).to_upper() + t.substr(1))))
	if lines.is_empty():
		lines.append("No living good listeners")
	day_detail.text = "Day %d   " % day.day + "  /  ".join(lines)
	for plot in plots:
		plot.queue_redraw()


func _chart(box: VBoxContainer, title: String, legend: Array, social: bool) -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	box.add_child(header)
	label(header, title, 17)
	for item in legend:
		var key := label(header, item[0], 14, item[1])
		key.autowrap_mode = TextServer.AUTOWRAP_OFF
		key.size_flags_horizontal = Control.SIZE_SHRINK_END
	var plot := Control.new()
	plot.custom_minimum_size.y = 68
	plot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	box.add_child(plot)
	plots.append(plot)
	plot.draw.connect(_draw_chart.bind(plot, social))
	plot.gui_input.connect(func(ev):
		if ev is InputEventMouseMotion or (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed):
			var i := clampi(int(ev.position.x * rows.size() / plot.size.x), 0, rows.size() - 1)
			plot.tooltip_text = describe_day(rows[i])
			if ev is InputEventMouseButton:
				select_day(i))


func _draw_chart(plot: Control, social: bool) -> void:
	var step := plot.size.x / rows.size()
	plot.draw_rect(Rect2(0, 0, plot.size.x, plot.size.y), UITheme.color("panel_alt"))
	plot.draw_rect(Rect2(selected * step, 0, step, plot.size.y), Color(GOLD, 0.08))
	for y in [0.25, 0.5, 0.75]:
		plot.draw_line(Vector2(0, y * plot.size.y), Vector2(plot.size.x, y * plot.size.y), Color(1, 1, 1, 0.1))
	var last := {}
	for i in rows.size():
		var day: Dictionary = rows[i]
		var x := (i + 0.5) * step
		var next := {}
		plot.draw_line(Vector2(x, 0), Vector2(x, plot.size.y), Color(GOLD, 0.4 if i == selected else 0.12))
		for id in day.values:
			if social != (id in ["rapport", "credibility"]):
				continue
			var tint: Color = {"rapport": GOLD, "credibility": MINT, "innocent": BLUE}.get(id, RED if day.roles.get(id) == "Demon" else ROSE)
			var pos := Vector2(x, 6 + (1.0 - clampf(day.values[id], 0, 1)) * (plot.size.y - 12))
			if last.has(id) and rows[i - 1].roles.get(id) == day.roles.get(id):
				if id == "innocent":
					plot.draw_dashed_line(last[id], pos, tint, 2.0, 5.0)
				else:
					plot.draw_line(last[id], pos, tint, 2.0, true)
			plot.draw_circle(pos, 4.0 if i == selected else 3.0, tint, true, -1, true)
			next[id] = pos
		last = next
