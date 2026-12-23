## MOCKUP of the case archive's screen (never merge).
extends Control
const UITheme = preload("res://ui/theme.gd")
const C = preload("res://sim/content.gd")
const Roles = preload("res://ui/main_roles.gd")
const VN = preload("res://ui/portrait_badge.gd")
var cases: Array = []
var open_index := 0

func lab(p: Node, t: String, fs := 16, col := "ink", font: Font = null) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", UITheme.color(col))
	if font != null: l.add_theme_font_override("font", font)
	p.add_child(l)
	return l

func icon(p: Node, role: String, px: float, team: String) -> void:
	var ic := TextureRect.new()
	var t = UITheme.tex("ui/roles/" + role, 0.1)
	ic.texture = t if t != null else UITheme.tex("ui/roles/unknown", 0.1)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(px, px)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic.material = Roles.team_icon_material(UITheme.color(team))
	p.add_child(ic)

func sheet(p: Node, bg: String, pad := 18.0) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = UITheme.color(bg)
	sb.border_color = UITheme.color("border")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(pad)
	pc.add_theme_stylebox_override("panel", sb)
	p.add_child(pc)
	return pc

func box(p: Node, vertical := true, sep := 8) -> BoxContainer:
	var b := BoxContainer.new()
	b.vertical = vertical
	b.add_theme_constant_override("separation", sep)
	p.add_child(b)
	return b

func rule(p: Node) -> void:
	var r := ColorRect.new()
	r.color = Color(UITheme.color("border"), 0.6)
	r.custom_minimum_size = Vector2(0, 1)
	p.add_child(r)

func row(p: Node, a: String, b: String) -> void:
	var h := box(p, false)
	lab(h, a, 16, "ink_soft").size_flags_horizontal = SIZE_EXPAND_FILL
	lab(h, b, 16, "ink")

func build() -> void:
	theme = UITheme.make()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var bg := ColorRect.new(); bg.color = UITheme.color("bg"); bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(bg)
	var m := MarginContainer.new(); m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for s in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + s, 28)
	add_child(m)
	var v := box(m, true, 14)
	var top := box(v, false)
	lab(top, "Past Cases", 44, "accent", UITheme.headline_font()).size_flags_horizontal = SIZE_EXPAND_FILL
	var bk := Button.new(); bk.text = "Back"; bk.size_flags_vertical = SIZE_SHRINK_CENTER; top.add_child(bk)
	var h := box(v, false, 20); h.size_flags_vertical = SIZE_EXPAND_FILL
	_summary(h)
	var right := box(h, true, 10); right.size_flags_horizontal = SIZE_EXPAND_FILL
	var fl := box(right, false, 10)
	for x in ["Any script ▾", "Any result ▾", "Any Storyteller ▾", "☆ Favorites"]:
		var fb := Button.new(); fb.text = x; fl.add_child(fb)
	var n := lab(fl, "25 cases, 2 not counted", 15, "muted"); n.size_flags_horizontal = SIZE_EXPAND_FILL; n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; n.size_flags_vertical = SIZE_SHRINK_CENTER
	var sc := ScrollContainer.new(); sc.size_flags_vertical = SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; right.add_child(sc)
	var list := box(sc, true, 10); list.size_flags_horizontal = SIZE_EXPAND_FILL
	for i in cases.size(): _entry(list, cases[i], i == open_index)

func _face(p: Node, id: String, px: float, alive := true) -> void:
	var f := VN.new(); f.custom_minimum_size = Vector2(px, px); f.size_flags_vertical = SIZE_SHRINK_CENTER; f.show_person(id, alive); p.add_child(f)

func _summary(p: Node) -> void:
	var s := sheet(p, "paper", 20); s.custom_minimum_size.x = 510
	var b := box(s, true, 7)
	lab(b, "Your record", 30, "red", UITheme.headline_font())
	var top := box(b, false, 0)
	for x in [["23", "cases"], ["14", "won"], ["9", "lost"], ["61%", "win rate"], ["5", "best streak"]]:
		var c := box(top, true, -2); c.size_flags_horizontal = SIZE_EXPAND_FILL
		lab(c, x[0], 29, "ink", UITheme.plaque_font()); lab(c, x[1], 15, "ink_soft")
	rule(b)
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 8); b.add_child(g)
	for x in [["Best Ally", "nightwatch", "", "role_good_ink", "Night Watch", "Won 8 of 10 together"], ["", "", "greta", "role_good_ink", "Greta", "Won 7 of 9 together"],
			["Worst Enemy", "poisoner", "", "role_evil_ink", "Poisoner", "Lost 6 of 8 against them"], ["", "", "isolde", "role_evil_ink", "Isolde", "Lost 4 of 5 against them"]]:
		var r := box(g, false, 10); r.size_flags_horizontal = SIZE_EXPAND_FILL
		if x[1] != "": icon(r, x[1], 50, x[3])
		else: _face(r, x[2], 50)
		var c := box(r, true, -2)
		lab(c, x[0] if x[0] != "" else " ", 14, "ink_soft"); lab(c, x[4], 22, x[3], UITheme.plaque_font()); lab(c, x[5], 14, "ink")
	lab(b, "Allies were good in those cases, and enemies evil. At least three cases each.", 13, "ink_soft")
	rule(b)
	lab(b, "At the gallows", 19, "red", UITheme.plaque_font())
	row(b, "You nominated evil / good", "31 / 22")
	row(b, "You voted to hang evil / good", "38 / 27")
	row(b, "You voted to spare evil / good", "11 / 40")
	rule(b)
	lab(b, "Your hand in it", 19, "red", UITheme.plaque_font())
	row(b, "Minds changed", "118")
	row(b, "Shifts toward the truth", "164 of 241")
	row(b, "Votes swayed", "29")
	rule(b)
	lab(b, "For the books", 19, "red", UITheme.plaque_font())
	row(b, "Fastest Catch", "Day 3, The Usual Sinners #51207")
	row(b, "Lookouts that caught the Demon", "7")
	row(b, "The One That Got Away", "4 losses with the Demon named")
	row(b, "Unluckiest Soul", "Hollis, dead in 15 of 21")
	row(b, "Best Liar", "Isolde, 17 lies in one case")
	rule(b)
	lab(b, "By script", 19, "red", UITheme.plaque_font())
	row(b, "The Usual Sinners", "9 won, 4 lost")
	row(b, "Dynamic", "4 won, 5 lost")
	row(b, "Cold Harvest", "1 won")

func _entry(p: Node, c: Dictionary, opened: bool) -> void:
	var s := sheet(p, "paper", 14)
	var b := box(s, true, 10)
	var h := box(b, false, 9)
	var pl := PanelContainer.new(); pl.custom_minimum_size = Vector2(92, 0); pl.size_flags_vertical = SIZE_SHRINK_CENTER
	pl.add_theme_stylebox_override("panel", UITheme.nine("ui/plaque_gold" if c.won else "ui/plaque_red", 38, [12, 10, 12, 10], [12, 6, 12, 6])); h.add_child(pl)
	var rl := lab(pl, "Won" if c.won else "Lost", 19, "ink" if c.won else "paper", UITheme.plaque_font()); rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var t := box(h, true, 1); t.size_flags_horizontal = SIZE_EXPAND_FILL
	var tt := box(t, false, 10)
	lab(tt, "★" if c.get("fav", false) else "☆", 20, "border" if c.get("fav", false) else "ink_soft"); lab(tt, c.title, 21, "ink", UITheme.plaque_font())
	if c.has("tag"): lab(tt, c.tag, 14, "red").size_flags_vertical = SIZE_SHRINK_CENTER
	lab(t, c.how, 16, "ink"); lab(t, c.setup, 14, "ink_soft")
	for x in ["Play again"] + (["See the script"] if c.dynamic else []) + ([] if c.get("old", false) else ["Watch the reveal"]) + ["Details ▴" if opened else "Details ▾"]:
		var bt := Button.new(); bt.text = x; bt.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(bt)
	if not opened: return
	rule(b)
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 26); g.add_theme_constant_override("v_separation", 7); b.add_child(g)
	for n in c.people:
		var r := box(g, false, 10); r.size_flags_horizontal = SIZE_EXPAND_FILL
		var f := VN.new(); f.custom_minimum_size = Vector2(40, 40); f.show_person(n[0], n[3] == ""); r.add_child(f)
		var team: String = "role_evil_ink" if n[2] else "role_good_ink"
		icon(r, n[1], 32, team)
		var tx := box(r, true, -3); tx.size_flags_horizontal = SIZE_EXPAND_FILL
		var nm := box(tx, false, 6)
		lab(nm, C.CAST.filter(func(x): return x.id == n[0])[0].name, 17, "ink"); lab(nm, C.role_name(n[1]) + (" · " + n[4] if n[4] != "" else ""), 17, team)
		lab(tx, n[3] if n[3] != "" else "Lived", 14, "ink_soft")
		if n.size() > 5:
			var gs := lab(r, "You guessed: %s %s" % [n[5], "✓" if n[6] else "✗"], 14, "role_good_ink" if n[6] else "role_evil_ink"); gs.size_flags_vertical = SIZE_SHRINK_CENTER
	rule(b)
	var bl := box(b, false, 22)
	lab(bl, "The Demon's bluffs", 18, "red", UITheme.plaque_font()).size_flags_vertical = SIZE_SHRINK_CENTER
	for x in c.bluffs:
		var r := box(bl, false, 8); icon(r, x[0], 30, "role_good_ink" if x[1] != "" else "muted")
		var tx := box(r, true, -3); lab(tx, C.role_name(x[0]), 16, "ink"); lab(tx, "Claimed by " + x[1] if x[1] != "" else "Never used", 14, "ink_soft")
	rule(b)
	var nt := box(b, false, 18)
	lab(nt, "Your notes", 18, "red", UITheme.plaque_font())
	var body := lab(nt, "Edda claims the second night at home, but Bart saw a light. Isolde has told it two ways now. If it's not Fenwick, it's Isolde.", 15, "ink"); body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; body.size_flags_horizontal = SIZE_EXPAND_FILL
