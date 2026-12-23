## Townsfolk's names in their own colours, for places that only have text: menus, dropdowns and the
## night's result (Michael, Dec 22; playtest 32927).
extends RefCounted

const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")


## Who a menu entry names, or "": the name alone, or with a note after it ("Agnes (dead)", "Bart †").
static func person_in(text: String) -> String:
	var bare: String = text.strip_edges()
	for p in C.CAST:
		var n: String = str(p["name"])
		if bare == n or bare.begins_with(n + " (") or bare == n + " †":
			return str(p["id"])
	return ""


## A button on parchment with someone's name takes their ink. A pressed one keeps the plaque's own
## light text, which reads on the red.
static func ink(b: Button, id: String) -> void:
	if id == "":
		return
	var c: Color = UITheme.ink_of(C.npc_color(id))
	b.add_theme_color_override("font_color", c)
	b.add_theme_color_override("font_focus_color", c)
	b.add_theme_color_override("font_hover_color", c.darkened(0.2))


## `text` as BBCode with every name in it coloured, for a dark panel.
static func bbcode(text: String) -> String:
	var out: String = text.replace("[", "[lb]")
	for p in C.CAST:
		var rx := RegEx.create_from_string("\\b" + str(p["name"]) + "\\b")
		out = rx.sub(out, "[color=#%s]%s[/color]" % [C.npc_color(str(p["id"])).to_html(false), str(p["name"])], true)
	return out
