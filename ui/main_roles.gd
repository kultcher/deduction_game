## The script sheet (ui/main.gd's Roles window): the town's gifts, the secrets, the minions and
## the demons, each with its icon, what it does and who has claimed it. It opens as a window,
## or pinned beside the profile. `m` is the main control.
extends RefCounted

const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const TermDefs = preload("res://ui/term_defs.gd")
const FormattedLabel = preload("res://ui/formatted_text_label.gd")

## Team colours on the script sheet: blue gifts, violet secrets, red for the demon's side.
const ROLE_TEAM_COLOR = {"good": "role_good_ink", "secret": "role_secret_ink", "evil": "role_evil_ink"}

## Recolours a role icon's dark ink to its team colour, keeping the gold and paper fills.
static var _icon_shader: Shader = null

## The roles list (the script, as in Clocktower): the town's gifts on the left; the demon's
## side and the secrets on the right. Each with its icon, what it does, and who has claimed it.
## `no_burdens`: a script with no burdens (the tutorial) leaves the burden count out.
## The town's make-up, each count with its side, as on the Script Select cards: [["7 gifted townsfolk", "good"], …].
static func setup_counts(count: int, no_burdens: bool = false) -> Array:
	# Setup rules count burdens (code: secrets), not holders.
	var rules: Dictionary = C.SETUPS.get(count, {"town": count - 2, "minions": 1, "secrets": 1})
	var out: Array = [["%d gifted townsfolk" % rules.town, "good"]]
	if not no_burdens:
		out.append(["%d burden%s" % [rules.secrets, "" if rules.secrets == 1 else "s"], "secret"])
	out.append(["%d minion%s" % [rules.minions, "" if rules.minions == 1 else "s"], "evil"])
	out.append(["1 demon", "evil"])
	return out

static func setup_summary(count: int, no_burdens: bool = false) -> String:
	return " / ".join(PackedStringArray(setup_counts(count, no_burdens).map(func(c): return c[0])))

## The sheet's heading: the script, the case number and the town's size, as in "The Usual Sinners #13809 (10 townsfolk)" (Michael, Dec 19
## and Jan 1). A dynamic script's name already carries its number, and the tutorial's case has none to give (`case_seed` below 0).
static func heading(script_name: String, case_seed: int, town: int) -> String:
	var numbered: String = script_name if "#" in script_name or case_seed < 0 else "%s #%d" % [script_name, case_seed]
	return "%s (%d townsfolk)" % [numbered, town]

static func set_pinned(m, on: bool) -> void:
	m.roles_pinned = on
	m.roles_pin.set_pressed_no_signal(on)
	open(m)

static func hide(m) -> void:
	m.roles_showing = false
	m.roles_win.hide()
	if m.roles_pinned and m.roles_content.get_parent() != m.roles_dock:
		m.roles_content.reparent(m.roles_dock)
		build(m, true)
	m.roles_dock.hide()

## The Roles button: a second click while Roles is showing puts it away again.
static func toggle(m) -> void:
	if m.roles_showing and (m.roles_win.visible or m.roles_dock.visible):
		hide(m)
	else:
		open(m)

static func open(m) -> void:
	m.roles_showing = true
	var embedded: bool = m.roles_pinned and not m.case_view.visible and dock_fits(m)
	var host = m.roles_dock if embedded else m.roles_window_box
	if m.roles_content.get_parent() != host: m.roles_content.reparent(host)
	build(m, embedded)
	m.roles_dock.visible = embedded
	if embedded:
		m.roles_win.hide()
	elif not m.roles_win.visible:
		load("res://ui/main_layout.gd").popup_fitted(m.roles_win)

static func state_key(m) -> String:
	return JSON.stringify([m.g.w.n_npcs, m.g.w.minion_ids.size(), m.g.w.npcs.map(func(n): return [n.id, n.claimed_role, n.max_tier >= 3, n.claim_public]),
		m.g.w.burden_claims, m.g.w.burden_told.keys()])

static func build(m, embedded: bool) -> void:
	m._roles_signature = state_key(m)
	for ch in m.roles_box.get_children():
		m.roles_box.remove_child(ch)
		ch.queue_free()
	build_sheet(m.roles_box, m.g.w.case_script, m.g.w.n_npcs, m.g.w.minion_ids.size(), m.g.w, embedded, m.g.w.good_lies,
		m.g.w.seed_value if m.g.w.scripted.is_empty() else -1, m.open_field_manual)

## The "good people may lie" switch: its name (a draft) and what it means (Michael, Dec 24).
const GOOD_LIES_NAME = "Good townsfolk may lie"
const GOOD_LIES_TIP = "Good people may claim a gift they don't hold, to tempt the Demon or to stay safe, and take it back later. Evil can also fake this behavior, so it doesn't prove anyone's alignment."

## The script sheet for any script, in play or not (the New Case screen's Preview, Michael,
## Dec 7). `w` is the case in play, for who has claimed what; null before a case is dealt. `open_page` opens a page of the Diabologue, for the
## linked words.
static func build_sheet(box: Container, sc, n_npcs: int, minions: int, w, embedded: bool, good_lies: bool = false, case_seed: int = -1,
		open_page: Callable = Callable()) -> void:
	# Every script sheet opens with the script's name in the headline face (Michael, Dec 7).
	var title = Label.new()
	title.name = "ScriptName"
	title.text = heading(str(sc.name), case_seed, n_npcs)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.set_headline(title, 26)
	title.add_theme_color_override("font_color", UITheme.color("red"))
	box.add_child(title)
	# What's in play, under the heading, each count in its side's colour (Michael, Jan 1).
	var counts = RichTextLabel.new()
	counts.name = "SetupSummary"
	counts.bbcode_enabled = true
	counts.fit_content = true
	counts.scroll_active = false
	counts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.rich_text_fonts(counts, UITheme.serif())
	for size_name in ["normal_font_size", "bold_font_size"]:
		counts.add_theme_font_size_override(size_name, 16)
	counts.add_theme_color_override("default_color", UITheme.color("ink_soft"))
	counts.text = "[center]%s[/center]" % " / ".join(PackedStringArray(setup_counts(n_npcs, sc.secrets.is_empty()).map(func(c):
		return "[color=#%s]%s[/color]" % [UITheme.color(ROLE_TEAM_COLOR[c[1]]).to_html(false), c[0]])))
	box.add_child(counts)
	# The case's rule about good people lying, where the player can see it at any time: it changes what a claim is worth
	# (docs/design/good_lies.md, section 12; Michael, Dec 24).
	if good_lies:
		var rule = Label.new()
		rule.name = "GoodLiesRule"
		rule.text = GOOD_LIES_NAME
		rule.tooltip_text = GOOD_LIES_TIP
		rule.mouse_filter = Control.MOUSE_FILTER_STOP
		rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rule.add_theme_color_override("font_color", UITheme.color("ink"))
		box.add_child(rule)
	# Four stacked sections, as on a Clocktower script sheet: gifts, secrets, minions, demons.
	# Each lays its roles out in two columns in the window, one when pinned beside the profile.
	var sections = VBoxContainer.new()
	sections.name = "ScriptSections"
	sections.add_theme_constant_override("separation", 14)
	sections.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(sections)
	# The gifted-townsfolk count comes from the same setup table as setup_summary
	# (C.SETUPS): 5 in a 7-person town, 7 in a 10-person one. The fallback is the
	# same count as n_npcs - minions - 1, so it holds at both call sites, in play
	# and in the New Case preview (where w is null).
	var gifts: int = int(C.SETUPS.get(n_npcs, {"town": n_npcs - minions - 1}).town)
	group(w, sections, "Gifts of the town: %d in play" % gifts, sc.town, "good", embedded, open_page)
	if not sc.secrets.is_empty():
		group(w, sections, burden_heading(sc.secrets_in_play), sc.secrets, "secret", embedded, open_page)
	group(w, sections, "Minions: %d in play" % minions, sc.minions, "evil", embedded, open_page)
	# Exactly one Demon is in play in every game; sc.demons lists the possible
	# demons on the script, not the count in play, so it is never counted here.
	group(w, sections, "Demon: 1 in play", sc.demons, "evil", embedded, open_page)
	var bottom_pad = Control.new()
	bottom_pad.custom_minimum_size = Vector2(0, 12)
	box.add_child(bottom_pad)

## The burdens section's heading (Michael, Nov 21: "secret" becomes "burden" on the sheet).
const BURDEN_TIP = "Burden: something that weighs on a townsperson, on top of their gift. The script lists the possible burdens and how many are in play. A hidden burden's holder doesn't know they carry it."

static func burden_heading(in_play: int) -> String:
	# Numeral, like the Minions heading ("Minions: %d in play"): the word form
	# ("one") was the odd one out once every heading carries its count (Dec 7).
	return "Burdens: %d in play, on top of a gift" % in_play

## Who the player knows has claimed burden `kind`: before the town, or to the player alone
## (as gifts are shown, so a double claim stands out; Michael, Q21).
static func burden_claimers(w, kind: String) -> Array:
	var out: Array = []
	var public: Array = w.burden_claims.get(kind + ":public", [])
	for id in w.burden_claims.get(kind, []):
		if id in public:
			out.append("%s (to the town)" % w.by_id[id].name)
		elif w.burden_told.has("%s|player" % id):
			out.append("%s (told you)" % w.by_id[id].name)
	return out

## A role's text, its keyword in bold, with a tooltip on the first mention of each word that means something exact (TermDefs.SCRIPT_TERMS)
## and, where there's a way to open the Diabologue, a link to its page.
const TERM_INK := Color("8a5216")   # so they show even where the small type loses a hint's dotted line

static func write_rules(label: RichTextLabel, r: String, linked: bool) -> void:
	label.clear()
	var lead: String = ScriptDef.keyword(r)
	var text: String = ScriptDef.rules_text(r)
	var at: int = 0
	for hit in script_terms(text):
		_plain(label, text, at, hit.start, lead.length())
		label.push_hint(hit.tip)
		if linked and hit.page != "":
			label.push_meta({"manual_id": hit.page}, RichTextLabel.META_UNDERLINE_ON_HOVER, hit.tip)
		label.push_color(TERM_INK)
		_plain(label, text, hit.start, hit.end, lead.length())
		label.pop()
		if linked and hit.page != "":
			label.pop()
		label.pop()
		at = hit.end
	_plain(label, text, at, text.length(), lead.length())

static func _plain(label: RichTextLabel, text: String, from: int, to: int, bold_to: int) -> void:
	if from < mini(to, bold_to):
		label.push_bold()
		label.add_text(text.substr(from, mini(to, bold_to) - from))
		label.pop()
		from = mini(to, bold_to)
	if from < to:
		label.add_text(text.substr(from, to - from))

## The first mention of each term in `text`, in order: [{start, end, tip, page}].
static var _term_rx: Dictionary = {}
static func script_terms(text: String) -> Array:
	var out: Array = []
	for term in TermDefs.SCRIPT_TERMS:
		if not _term_rx.has(term.words):
			_term_rx[term.words] = RegEx.create_from_string("\\b(?:%s)\\b" % term.words)
		var m: RegExMatch = _term_rx[term.words].search(text)
		if m != null and not out.any(func(o): return m.get_start() < o.end and m.get_end() > o.start):
			out.append({"start": m.get_start(), "end": m.get_end(), "tip": term.tip, "page": term.page})
	out.sort_custom(func(a, b): return a.start < b.start)
	return out

static func team_icon_material(team_color: Color) -> ShaderMaterial:
	if _icon_shader == null:
		_icon_shader = Shader.new()
		_icon_shader.code = """shader_type canvas_item;
uniform vec4 tint : source_color;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	float ink = 1.0 - smoothstep(0.18, 0.42, lum);
	COLOR = vec4(mix(c.rgb, tint.rgb, ink), c.a);
}"""
	var mat = ShaderMaterial.new()
	mat.shader = _icon_shader
	mat.set_shader_parameter("tint", team_color)
	return mat

## One section: its heading, then its roles in a grid. Returns the section box.
static func group(w, parent: Container, title: String, roles: Array, team: String, embedded: bool, open_page: Callable = Callable()) -> VBoxContainer:
	var team_color: Color = UITheme.color(ROLE_TEAM_COLOR[team])
	var box = VBoxContainer.new()
	box.name = "Section_" + team
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	parent.add_child(box)
	var h = Label.new()
	h.text = title
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_theme_font_size_override("font_size", 18)
	h.add_theme_color_override("font_color", team_color)
	if team == "secret":
		# The Burden term's tooltip on the section heading (Limner's shots).
		h.mouse_filter = Control.MOUSE_FILTER_STOP
		h.tooltip_text = BURDEN_TIP
	box.add_child(h)
	var rule = ColorRect.new()
	rule.color = Color(team_color, 0.45)
	rule.custom_minimum_size = Vector2(0, 2)
	box.add_child(rule)
	var grid = GridContainer.new()
	grid.columns = 1 if embedded else 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 10)
	box.add_child(grid)
	var icon_material := team_icon_material(team_color)
	for r in roles:
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(row)
		var ic = TextureRect.new()
		var rt = UITheme.tex("ui/roles/" + r, 0.1)
		ic.texture = rt if rt != null else UITheme.tex("ui/roles/unknown", 0.1)  # icons for new gifts still to come
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.custom_minimum_size = Vector2(34, 34)
		ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		ic.material = icon_material
		row.add_child(ic)
		var col = VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 0)
		row.add_child(col)
		var nm = Label.new()
		nm.text = C.role_name(r) if C.ROLES.has(r) else C.secret_name(r)
		nm.add_theme_font_size_override("font_size", 16)
		nm.add_theme_color_override("font_color", team_color)
		col.add_child(nm)
		var d = FormattedLabel.new()
		d.name = "Desc_" + r
		d.bbcode_enabled = true
		d.fit_content = true
		d.scroll_active = false
		d.mouse_filter = Control.MOUSE_FILTER_PASS   # for its words' tooltips; the wheel still scrolls the page
		if open_page.is_valid():
			d.manual_requested.connect(func(page_id): open_page.call(page_id))
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UITheme.rich_text_fonts(d, UITheme.serif())
		for size_name in ["normal_font_size", "bold_font_size"]:
			d.add_theme_font_size_override(size_name, 14)
		d.add_theme_color_override("default_color", UITheme.color("ink_soft"))
		write_rules(d, r, open_page.is_valid())
		col.add_child(d)
		var who: Array = []
		if w == null:
			pass   # no case yet: nobody has claimed anything
		elif team == "secret":
			who = burden_claimers(w, r)
		else:
			for n in w.npcs:
				if n.claimed_role == r and (n.claim_public or n.max_tier >= 3):
					who.append("%s (%s)" % [n.name, "to the town" if n.claim_public else "told you"])
		if not who.is_empty():
			var c2 = Label.new()
			c2.name = "Claims_" + r
			c2.text = "Claimed by: " + ", ".join(PackedStringArray(who))
			c2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			c2.add_theme_font_size_override("font_size", 13)
			c2.add_theme_color_override("font_color", UITheme.color("red").darkened(0.2))
			col.add_child(c2)
	return box

## Whether the pinned side panel fits beside the map, the townsfolk and the profile. At a larger
## UI scale the logical screen can be too narrow (1808 px wanted, 1536 at 125%), and the script
## shows as its window instead, though it stays pinned (Michael, Dec 11, larger UI scales).
static func dock_fits(m) -> bool:
	var upper: Control = m.roles_dock.get_parent()
	var sep: int = upper.get_theme_constant("separation")
	var need: float = m.roles_dock.get_combined_minimum_size().x
	for c in upper.get_children():
		if c is Control and c != m.roles_dock and c.visible:
			need += c.get_combined_minimum_size().x + sep
	return need + 16.0 <= m.get_viewport_rect().size.x
