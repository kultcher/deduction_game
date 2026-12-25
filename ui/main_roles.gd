## The script sheet (ui/main.gd's Roles window): the town's gifts, the secrets, the minions and
## the demons, each with its icon, what it does and who has claimed it. It opens as a window,
## or pinned beside the profile. `m` is the main control.
extends RefCounted

const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const ScriptDef = preload("res://sim/script_def.gd")

## Team colours on the script sheet: blue gifts, violet secrets, red for the demon's side.
const ROLE_TEAM_COLOR = {"good": "role_good_ink", "secret": "role_secret_ink", "evil": "role_evil_ink"}

## Recolours a role icon's dark ink to its team colour, keeping the gold and paper fills.
static var _icon_shader: Shader = null

## The roles list (the script, as in Clocktower): the town's gifts on the left; the demon's
## side and the secrets on the right. Each with its icon, what it does, and who has claimed it.
## `no_burdens`: a script with no burdens (the tutorial) leaves the burden count out.
static func setup_summary(count: int, no_burdens: bool = false) -> String:
	# Setup rules count burdens (code: secrets), not holders.
	var rules: Dictionary = C.SETUPS.get(count, {"town": count - 2, "minions": 1, "secrets": 1})
	var burdens: String = "" if no_burdens else " / %d burden%s" % [rules.secrets, "" if rules.secrets == 1 else "s"]
	return "Good: %d gifted townsfolk%s · Evil: %d minion%s / 1 demon" % [rules.town, burdens, rules.minions, "" if rules.minions == 1 else "s"]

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
	build_sheet(m.roles_box, m.g.w.case_script, m.g.w.n_npcs, m.g.w.minion_ids.size(), m.g.w, embedded, m.g.w.good_lies)

## The script sheet for any script, in play or not (the New Case screen's Preview, Michael,
## Dec 7). `w` is the case in play, for who has claimed what; null before a case is dealt.
## The "good people may lie" switch: its name and what it means. DRAFT wording, for Michael.
const GOOD_LIES_NAME = "Good townsfolk may lie"
const GOOD_LIES_TIP = "Good people may claim a gift they don't hold, to draw evil out or to stay safe, and take it back later. Evil can take a claim back too, so a changed story doesn't prove anyone guilty."

static func build_sheet(box: Container, sc, n_npcs: int, minions: int, w, embedded: bool, good_lies: bool = false) -> void:
	# Every script sheet opens with the script's name in the headline face (Michael, Dec 7).
	var title = Label.new()
	title.name = "ScriptName"
	title.text = str(sc.name)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.set_headline(title, 26)
	title.add_theme_color_override("font_color", UITheme.color("red"))
	box.add_child(title)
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
	group(w, sections, "Gifts of the town: %d in play" % gifts, sc.town, "good", embedded)
	if not sc.secrets.is_empty():
		group(w, sections, burden_heading(sc.secrets_in_play), sc.secrets, "secret", embedded)
	group(w, sections, "Minions: %d in play" % minions, sc.minions, "evil", embedded)
	# Exactly one Demon is in play in every game; sc.demons lists the possible
	# demons on the script, not the count in play, so it is never counted here.
	var demon_box = group(w, sections, "Demon: 1 in play", sc.demons, "evil", embedded)
	var night_rule = Label.new()
	night_rule.name = "DemonNightRule"
	night_rule.text = C.DEMON_NIGHT_RULE
	night_rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	night_rule.add_theme_color_override("font_color", UITheme.color("ink"))
	demon_box.add_child(night_rule)
	var summary = Label.new()
	summary.name = "SetupSummary"
	summary.text = setup_summary(n_npcs, sc.secrets.is_empty())
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.add_theme_color_override("font_color", UITheme.color("ink"))
	box.add_child(summary)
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

## The bold word a role's text leads with, or "". Night Walker marks whoever goes out at night by gift,
## burden or evil work: those with `night_walk`, and three that walk without it (Michael, Dec 22). The
## Confessor's summoned aren't marked: anyone can be called out. Never the Hexer, which stays in.
const NIGHT_WALKERS = ["demon", "breathstealer", "vindictus", "unrequited"]

static func keyword(r: String) -> String:
	if r in ScriptDef.HIDDEN_SECRETS:
		return "Hidden:"   # a hidden burden's tag (Michael, Nov 21), bold since Dec 22
	if r == "sexton":
		return "Night Walker (one-time)."   # out only on the night its bell tolls
	return "Night Walker." if r in NIGHT_WALKERS or bool(C.ROLES.get(r, {}).get("night_walk", false)) else ""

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
static func group(w, parent: Container, title: String, roles: Array, team: String, embedded: bool) -> VBoxContainer:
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
		var d = RichTextLabel.new()
		d.name = "Desc_" + r
		d.bbcode_enabled = true
		d.fit_content = true
		d.scroll_active = false
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE   # the page scrolls under it, as it did over a Label
		var lead: String = keyword(r)
		d.text = ("[b]%s[/b] " % lead if lead != "" else "") + str(C.ROLES[r]["desc"] if C.ROLES.has(r) else C.SECRET_MODS[r]["desc"])
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UITheme.rich_text_fonts(d, UITheme.serif())
		for size_name in ["normal_font_size", "bold_font_size"]:
			d.add_theme_font_size_override(size_name, 14)
		d.add_theme_color_override("default_color", UITheme.color("ink_soft"))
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
