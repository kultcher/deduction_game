## The tooltip on a case's grade in the Workshop (Michael, Dec 27; playtest 54667): the grade in words, the cards that pull
## it hardest each way (game/case_pulls.gd, a moment after the grade), then what else there is to know about it. One
## plain text, so it reads the same wherever it's shown; `build` colours it for the screen.
extends RefCounted
const Live = preload("res://game/workshop_canvas.gd")
const UITheme = preload("res://ui/theme.gd")
const CaseNews = preload("res://game/case_news.gd")

const FOR := "▲ Pulls hardest for it"
const AGAINST := "▼ Pulls hardest against it"
const TOGETHER := "These two only count together."
const CLASH := " The clashing cards are outlined in red."
const BELIEVED := "If the town believes %s lied: %s"   # who, and the grade it would have then (Michael, Dec 27)
const WIDTH := 430.0
const TINTS := {FOR: "4f8a3f", AGAINST: "b0402f"}
const NUMBER := "8a5a1c"


## Its lines, "" for a gap. `says` is the grade in words; `name_of` turns an id into a name; `elsewhere` is the line for a
## case that points more at someone else, or "". `believed`: the grade's word if the town took the case's lie calls as settled
## (WorkshopCanvas.if_believed), "" when it calls nobody a liar.
static func lines(badge: Dictionary, says: String, name_of: Callable, elsewhere: String, believed: String = "") -> Array:
	var out: Array = []
	if badge.get("headline", "") != "":
		out.append(badge.headline + CLASH)
	out.append(says)
	if believed != "":
		var liars: Array = badge.if_believed.tellers.map(name_of)
		var who: String = str(liars.back()) if liars.size() < 2 else "%s and %s" % [", ".join(PackedStringArray(liars.slice(0, -1))), liars.back()]
		out.append(BELIEVED % [who, believed])
	if badge.get("category", "") == "empty":
		out.append(badge.get("reason", ""))
	for c in badge.get("listener", {}).get("challenges", []):
		out.append(Live.lie_call_line(c, name_of))
	var pulls: Dictionary = badge.get("pulls", {})
	for side in [[FOR, pulls.get("for", [])], [AGAINST, pulls.get("against", [])]]:
		if side[1].is_empty():
			continue
		out.append_array(["", side[0]])
		for c in side[1]:
			out.append(("#%d  " % c.n if int(c.n) > 0 else "") + c.text)
		if side[1].size() > 1:
			out.append(TOGETHER)
	var old: bool = int(badge.get("old_news", -1)) > 0
	var also: Array = [elsewhere, CaseNews.TIP if old else "", CaseNews.TIP_AGAINST if old and badge.get("category", "") == "contradicts" else "", badge.get("town_note", ""), badge.get("raises_text", "") if badge.has("against") else ""].filter(func(t): return t != "")
	if not also.is_empty():
		out.append_array([""] + also)
	return out


static func plain(said: Array) -> String:
	return "\n".join(PackedStringArray(said))


static func build(text: String) -> Control:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = WIDTH
	l.add_theme_color_override("default_color", UITheme.color("ink"))
	l.add_theme_font_size_override("normal_font_size", 15)
	say(l, text)
	return l


static func say(l: RichTextLabel, text: String) -> void:
	var number := RegEx.create_from_string("^#\\d+(?=  )")
	var said: Array = []
	for line in text.split("\n"):
		var safe: String = line.replace("[", "[lb]")
		if TINTS.has(line):
			safe = "[color=#%s]%s[/color]" % [TINTS[line], line]
		else:
			safe = number.sub(safe, "[color=#%s]$0[/color]" % NUMBER)
		said.append(safe)
	l.text = "\n".join(PackedStringArray(said))
