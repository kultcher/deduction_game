## A compact right-hand column in The town. All detail stays inside its scroll.
## The vote comparisons can still be running when the reveal opens. Then only what reads them
## waits, the votes swayed and the stories, in space held for them so the charts below don't
## move; fill() puts them in when they're ready (Michael, Dec 21).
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
var waiting := false
var _votes: VBoxContainer
var _note: Label
var _stories: VBoxContainer
var _toggle: Button
var _ledger: VBoxContainer

const WEIGHING = "Still being weighed…"
const WEIGHING_STORIES = "Working out what the town would have done without you…"
const WEIGHING_DETAILS = "Ready once the votes are weighed."
## Room for the usual three stories, two of them running to a second line.
const STORIES_HELD = 140.0
const FADE = 0.35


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
	waiting = data.get("waiting", false)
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
	_votes = VBoxContainer.new()
	_votes.name = "VotesSwayed"
	var minds := VBoxContainer.new()
	for column in [_votes, minds]:
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		totals.add_child(column)
	label(minds, "%d minds changed" % data.people if data.people != 1 else "1 mind changed", 20, MINT)
	label(minds, "%d %s toward the truth\n%d away from it" % [data.closer, "shift" if data.closer == 1 else "shifts", data.moves - data.closer])
	_note = label(box, "", 14, UITheme.color("heard"))
	_stories = VBoxContainer.new()
	_stories.name = "InfluenceStories"
	_stories.add_theme_constant_override("separation", 9)
	if waiting:
		_stories.custom_minimum_size.y = STORIES_HELD
	box.add_child(_stories)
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
	_toggle = Button.new()
	_toggle.name = "InfluenceDetails"
	_toggle.text = "Show the details"
	_toggle.toggle_mode = true
	box.add_child(_toggle)
	_ledger = VBoxContainer.new()
	_ledger.name = "InfluenceLedger"
	_ledger.visible = false
	_ledger.add_theme_constant_override("separation", 7)
	box.add_child(_ledger)
	_toggle.toggled.connect(func(on):
		_ledger.visible = on
		_toggle.text = "Hide the details" if on else "Show the details")
	_write_votes(data)


## The finished report, into a panel that opened while the votes were still being weighed. The
## charts, the chosen day and the scroll stay as the player left them.
func fill(data: Dictionary, fade := true) -> void:
	if not waiting:
		return
	waiting = false
	_write_votes(data)
	if not fade or not is_inside_tree():
		return
	for part in [_votes, _stories]:
		part.modulate.a = 0.0
		create_tween().tween_property(part, "modulate:a", 1.0, FADE)


## The parts that read the vote comparisons.
func _write_votes(data: Dictionary) -> void:
	for part in [_votes, _stories, _ledger]:
		for old in part.get_children():
			part.remove_child(old)
			old.queue_free()
	_toggle.disabled = waiting
	_toggle.tooltip_text = WEIGHING_DETAILS if waiting else preload("res://ui/term_defs.gd").TIPS.reveal_details
	_note.text = "Vote changes are estimates for good voters."
	# Space held while waiting stays held, even with no story to tell.
	_stories.visible = _stories.custom_minimum_size.y > 0.0 or not data.stories.is_empty()
	_stories.add_child(HSeparator.new())
	if waiting:
		label(_votes, "Votes swayed", 20, GOLD)
		label(_votes, WEIGHING, 16, UITheme.color("heard"))
		label(_stories, WEIGHING_STORIES, 16, UITheme.color("heard"))
		return
	if data.eligible == data.unknown:
		label(_votes, "Votes swayed", 20, GOLD)
		label(_votes, "No votes to compare." if data.eligible == 0 else "Too little evidence to tell.")
	else:
		label(_votes, "%d votes swayed" % data.votes if data.votes != 1 else "1 vote swayed", 20, GOLD)
		label(_votes, "To hang   %d evil, %d innocent\nTo spare   %d evil, %d innocent" % data.counts)
	if data.unknown > 0:
		_note.text += " %d %s excluded." % [data.unknown, "vote was" if data.unknown == 1 else "votes were"]
	for story in data.stories:
		label(_stories, story)
	label(_ledger, data.questions, 15, MINT)
	label(_ledger, "The estimate keeps the same nominations and compares each vote without your vote signal, arguments and evidence that only reached the voter through you. A change of mind counts once per listener, subject and day.", 15, UITheme.color("heard"))
	for line in data.details:
		label(_ledger, line, 15)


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
