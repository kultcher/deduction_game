## One person's profile, the same component on the town screen and the case board.
## Header: portrait, name, occupation, status; what they claim (their word) and your guess
## (your theory, styled so it can never pass for a confirmed role). Tabs: About | Their
## claims (what they've told you or the town) | About them (what others say of them). Card
## entries are links: clicking one selects that card (and shows it on the board). Your guess
## saves as you change it. (Case notes live in their own window.)
extends VBoxContainer

signal changed                # guess or notes saved
signal manual_requested(id: String)
signal card_clicked(num)
signal card_context_requested(num, at)
signal profile_workshop_requested(person_id: String, facet: String)
signal person_changed(id)

const C = preload("res://sim/content.gd")
const CardModel = preload("res://game/card_model.gd")
const UITheme = preload("res://ui/theme.gd")
const Formatter = preload("res://ui/text_formatter.gd")
const Renderer = preload("res://ui/rich_text_renderer.gd")
const FormattedTextLabel = preload("res://ui/formatted_text_label.gd")
const TermDefs = preload("res://ui/term_defs.gd")

const TABS = ["About", "Their claims", "About them"]
const EMPTY_PROMPT = "Choose someone"   # the name list, before anyone is chosen
const TraitBars = preload("res://ui/trait_bars.gd")
const PlaceStrip = preload("res://ui/place_strip.gd")
const TakenBack = preload("res://ui/taken_back.gd")

var g
var state
var person_opt: OptionButton
var portrait: TextureRect
var name_label: Label
var sub_label: Label
var claim_icon: TextureRect
var claim_label: RichTextLabel
var places: Control   # ui/place_strip.gd: workplace and haunts as you know them
var guess_opt: OptionButton
var conf_opt: OptionButton      # confidence in the role guess: Flimsy, Maybe, Likely, Confirmed
var secret_opt: OptionButton
var secret_conf_opt: OptionButton
var tab_buttons: Array = []
var body: FormattedTextLabel
var _page: PanelContainer
var _shown: Array = []   # everything below the name list: hidden until someone is chosen
var bars
var tab = 0
var _setting = false
var compact = false   # the town screen's narrower column: smaller portrait
var _hovered_card = 0
var _hovered_profile: Dictionary = {}   # {person, facet}
var _profile_menu: PopupMenu
var _menu_profile: Dictionary = {}
var formatter = Formatter.new()
var renderer = Renderer.new()

func _init(is_compact: bool = false) -> void:
	compact = is_compact
	add_theme_constant_override("separation", 6)

func _ready() -> void:
	if person_opt == null:
		build()

func build() -> void:
	person_opt = OptionButton.new()
	person_opt.clip_text = true
	person_opt.item_selected.connect(func(_i):
		if _setting:
			return
		var id = current()
		if state != null:
			state.select_person(id)
		person_changed.emit(id)
		refresh())
	add_child(person_opt)

	# Header on framed paper: portrait beside name, claim and guess.
	var head = PanelContainer.new()
	head.add_theme_stylebox_override("panel", UITheme.panel("paper"))
	add_child(head)
	_shown.append(head)
	var hv = VBoxContainer.new()
	hv.add_theme_constant_override("separation", 6)
	head.add_child(hv)
	var hb = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	hv.add_child(hb)
	portrait = TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(78, 92) if compact else Vector2(112, 132)
	hb.add_child(portrait)
	var info = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	hb.add_child(info)
	name_label = Label.new()
	# Pirata One, two steps under the other headlines: at the old sizes it was the loudest thing on
	# the parchment (Limner; Michael, Dec 19). Was 22 / 26 (Michael, Nov 29).
	UITheme.set_headline(name_label, 20 if compact else 24)
	info.add_child(name_label)
	sub_label = Label.new()
	sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_label.add_theme_font_size_override("font_size", 15)
	sub_label.add_theme_color_override("font_color", UITheme.color("ink_soft"))
	info.add_child(sub_label)
	var crow = HBoxContainer.new()
	info.add_child(crow)
	claim_icon = TextureRect.new()
	claim_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	claim_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	claim_icon.custom_minimum_size = Vector2(22, 22)
	crow.add_child(claim_icon)
	claim_label = FormattedTextLabel.new()
	claim_label.connect("manual_requested", manual_requested.emit)
	claim_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	claim_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	claim_label.fit_content = true
	claim_label.scroll_active = false
	claim_label.hint_underlined = false
	UITheme.rich_text_fonts(claim_label, UITheme.serif())
	crow.add_child(claim_label)
	places = PlaceStrip.new()
	if compact:
		places.side = 30.0
		places.gap = 8.0
		places.custom_minimum_size = Vector2(3 * places.side + 2 * places.gap, places.side + 16)
	var prow = HBoxContainer.new()
	prow.add_child(places)
	info.add_child(prow)
	# Your guesses: pencilled notes, visibly yours, not facts. A role and a secret, each
	# with how sure you are.
	var gl = Label.new()
	gl.text = "Your guesses:"
	gl.add_theme_font_size_override("font_size", 15)
	gl.add_theme_color_override("font_color", UITheme.color("red"))
	hv.add_child(gl)
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	var gpad = MarginContainer.new()
	gpad.add_theme_constant_override("margin_left", 14)
	gpad.add_theme_constant_override("margin_bottom", 6)
	gpad.add_child(grid)
	hv.add_child(gpad)
	guess_opt = OptionButton.new()
	_fill_guess_options(null)
	guess_opt.tooltip_text = "Your private theory about this person's role. Nobody else sees it."
	guess_opt.item_selected.connect(func(_i): _save_guess())
	secret_opt = OptionButton.new()
	_fill_secret_options(null)
	secret_opt.tooltip_text = "Your guess at whether they carry the secret in play, and which."
	secret_opt.item_selected.connect(func(_i): _save_secret())
	conf_opt = _conf_menu()
	conf_opt.item_selected.connect(func(_i): _save_guess())
	secret_conf_opt = _conf_menu()
	secret_conf_opt.item_selected.connect(func(_i): _save_secret())
	for row in [["Role:", guess_opt, conf_opt], ["Burden:", secret_opt, secret_conf_opt]]:
		var l1 = Label.new()
		l1.text = row[0]
		l1.add_theme_font_size_override("font_size", 15)
		l1.add_theme_color_override("font_color", UITheme.color("ink_soft"))
		grid.add_child(l1)
		row[1].add_theme_font_size_override("font_size", 15)
		row[1].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(row[1])
		var l2 = Label.new()
		l2.text = "Confidence:"
		l2.add_theme_font_size_override("font_size", 15)
		l2.add_theme_color_override("font_color", UITheme.color("ink_soft"))
		grid.add_child(l2)
		grid.add_child(row[2])

	# Tabs.
	var tabs = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	add_child(tabs)
	_shown.append(tabs)
	for i in range(TABS.size()):
		var k = i
		var b = Button.new()
		b.text = TABS[i]
		b.tooltip_text = ["", TermDefs.TIPS.tab_claims, TermDefs.TIPS.tab_about_them][i]
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", 15)
		b.pressed.connect(func():
			tab = k
			refresh())
		tabs.add_child(b)
		tab_buttons.append(b)
	var page = PanelContainer.new()
	_page = page
	page.add_theme_stylebox_override("panel", UITheme.flat(UITheme.color("paper"), UITheme.color("border"), 1, 4, 10))
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(page)
	_shown.append(page)
	var pv = VBoxContainer.new()
	pv.add_theme_constant_override("separation", 6)
	page.add_child(pv)
	_profile_menu = PopupMenu.new()
	_profile_menu.id_pressed.connect(func(_id):
		if not _menu_profile.is_empty():
			profile_workshop_requested.emit(_menu_profile.person, _menu_profile.facet))
	add_child(_profile_menu)
	bars = TraitBars.new()
	bars.workshop_requested.connect(func(at_pos: Vector2i, as_menu: bool):
		if current() == "":
			return
		if as_menu:
			_open_profile_menu({"person": current(), "facet": "personality"}, at_pos)
		else:
			profile_workshop_requested.emit(current(), "personality"))
	pv.add_child(bars)
	body = FormattedTextLabel.new()
	body.card_links_require_modifier = true
	body.card_link_tip = TermDefs.TIPS.profile_card_link
	body.connect("manual_requested", manual_requested.emit)
	body.bbcode_enabled = true
	body.hint_underlined = false
	UITheme.rich_text_fonts(body, UITheme.serif())
	body.context_menu_enabled = false
	body.meta_hover_started.connect(func(meta):
		var value = str(meta)
		_hovered_card = int(meta.get("card", 0)) if meta is Dictionary else (
			value.substr(5).to_int() if value.begins_with("card:") else 0)
		if value.begins_with("profile:"):
			var parts = value.split(":")
			if parts.size() >= 3:
				_hovered_profile = {"person": parts[1], "facet": parts[2]}
		else:
			_hovered_profile = {})
	body.meta_hover_ended.connect(func(_meta):
		_hovered_card = 0
		_hovered_profile = {})
	body.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed:
			if ev.button_index == MOUSE_BUTTON_RIGHT and _hovered_card > 0:
				card_context_requested.emit(_hovered_card, preload("res://ui/column_menus.gd").popup_point(body, ev.position))
				body.accept_event()
			elif ev.button_index == MOUSE_BUTTON_RIGHT and not _hovered_profile.is_empty():
				_open_profile_menu(_hovered_profile.duplicate(), preload("res://ui/column_menus.gd").popup_point(body, ev.position))
				body.accept_event()
			elif ev.button_index == MOUSE_BUTTON_LEFT and ev.double_click and not _hovered_profile.is_empty():
				profile_workshop_requested.emit(_hovered_profile.person, _hovered_profile.facet)
				body.accept_event())
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.custom_minimum_size = Vector2(0, 140 if compact else 200)
	body.add_theme_font_size_override("normal_font_size", 16)
	body.add_theme_color_override("default_color", UITheme.color("ink"))
	body.meta_clicked.connect(func(meta):
		var s = str(meta)
		var n := int(meta.get("card", 0)) if meta is Dictionary else (
			s.substr(5).to_int() if s.begins_with("card:") else 0)
		if n > 0 and not body.opens_manual(meta):
			if state != null:
				state.select_card(n)
			card_clicked.emit(n))
	pv.add_child(body)

## Guess lists follow the case's script: only what may be in play.
func _fill_guess_options(sc) -> void:
	guess_opt.clear()
	var roles: Array = (sc.town + sc.demons + sc.minions) if sc != null else C.GOOD_ROLES + C.EVIL_ROLES
	for x in ["?", "good", "evil"] + roles:
		guess_opt.add_item((x if not C.ROLES.has(x) else C.role_name(x)) + ("" if x == "?" else " ?"))
		guess_opt.set_item_metadata(guess_opt.item_count - 1, x)

func _fill_secret_options(sc) -> void:
	secret_opt.clear()
	for x in ["?", "none"] + (sc.secrets if sc != null else C.SECRET_MOD_LIST):
		secret_opt.add_item("?" if x == "?" else ("None" if x == "none" else C.secret_name(x)) + " ?")
		secret_opt.set_item_metadata(secret_opt.item_count - 1, x)

func setup(game, st) -> void:
	g = game
	state = st
	if person_opt == null:
		build()
	if guess_opt != null:
		_fill_guess_options(g.w.case_script)
		_fill_secret_options(g.w.case_script)
	bars.reset_observations()
	_setting = true
	person_opt.clear()
	for n in g.w.npcs:
		person_opt.add_item(n.name)
		person_opt.set_item_metadata(person_opt.item_count - 1, n.id)
		person_opt.set_item_icon(person_opt.item_count - 1, _swatch(C.npc_color(n.id)))
	# The first person in town is chosen at the start of a case (Michael, Dec 20, undoing
	# Nov 29's empty pane), the first living one if the first has died.
	var first: int = 0
	for i in range(g.w.npcs.size()):
		if g.w.npcs[i].alive:
			first = i
			break
	person_opt.select(first if person_opt.item_count > 0 else -1)
	_setting = false
	refresh()

func _swatch(c: Color) -> Texture2D:
	var img = Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(c)
	return ImageTexture.create_from_image(img)

func current() -> String:
	if person_opt == null or person_opt.selected < 0:
		return ""
	return person_opt.get_item_metadata(person_opt.selected)

func show_person(id: String) -> void:
	if person_opt == null:
		return
	_setting = true
	for i in range(person_opt.item_count):
		if person_opt.get_item_metadata(i) == id:
			person_opt.select(i)
	_setting = false
	refresh()

func _conf_menu() -> OptionButton:
	var o = OptionButton.new()
	for i in range(C.CONFIDENCE.size()):
		o.add_item(C.CONFIDENCE[i])
		o.set_item_metadata(i, i + 1)
	o.select(1)
	o.add_theme_font_size_override("font_size", 15)
	o.tooltip_text = "How sure you are."
	return o

func _conf_of(o: OptionButton) -> int:
	return int(o.get_item_metadata(o.selected)) if o.selected >= 0 else 2

func _save_secret() -> void:
	if _setting or g == null or current() == "" or g.w.game_over:
		return
	g.set_secret_guess(current(), secret_opt.get_item_metadata(secret_opt.selected), _conf_of(secret_conf_opt))
	preload("res://ui/tutorial.gd").note(g, "secret_guess", [current(), secret_opt.get_item_metadata(secret_opt.selected), _conf_of(secret_conf_opt)])
	changed.emit()

## Save the guess (and notes) now; used by the case board's banner shortcut and tests.
func save() -> void:
	var id = current()
	if id == "" or g == null:
		return
	if not g.w.game_over:
		g.set_guess(id, guess_opt.get_item_metadata(guess_opt.selected), _conf_of(conf_opt), "profile_save")
		preload("res://ui/tutorial.gd").note(g, "guess", [id, guess_opt.get_item_metadata(guess_opt.selected), _conf_of(conf_opt), "profile_save"])
	changed.emit()

func _save_guess() -> void:
	if _setting or g == null or current() == "" or g.w.game_over:
		return
	g.set_guess(current(), guess_opt.get_item_metadata(guess_opt.selected), _conf_of(conf_opt), "profile_menu")
	preload("res://ui/tutorial.gd").note(g, "guess", [current(), guess_opt.get_item_metadata(guess_opt.selected), _conf_of(conf_opt), "profile_menu"])
	changed.emit()

func _open_profile_menu(target: Dictionary, at: Vector2i) -> void:
	_menu_profile = target
	var label: String = {"home_work": "Home & Work", "haunts": "Haunts", "personality": "Personality", "bonds": "Bonds"}.get(target.get("facet", ""), "Profile")
	_profile_menu.clear()
	_profile_menu.add_item("Add to Case Workshop (%s)" % label, 1)
	_profile_menu.popup(Rect2i(at, Vector2i.ZERO))

func refresh() -> void:
	_hovered_card = 0
	_hovered_profile = {}
	if g == null or person_opt == null:
		return
	var id = current()
	for c in _shown:
		c.visible = id != ""
	if id == "":
		person_opt.text = EMPTY_PROMPT
		return
	var n = g.w.by_id[id]
	var p: Dictionary = g.profile_data(id)
	_setting = true
	var tex = UITheme.tex("art/portraits/" + id, 0.5)
	portrait.texture = tex
	portrait.modulate = Color(1, 1, 1) if n.alive else Color(0.45, 0.42, 0.42, 0.85)
	name_label.text = p["name"] + ("" if n.alive else "  †")
	name_label.add_theme_color_override("font_color", UITheme.ink_of(C.npc_color(id)))
	var st: String = p["status"]
	sub_label.text = "%s · %s" % [p["occupation"].capitalize(), st[0].to_upper() + st.substr(1)]
	# What they claim, in their words.
	var role = ""
	var claim_txt = "No claim yet."
	if n.claim_public:
		role = n.claimed_role
		claim_txt = "Claims: %s (to the town)" % C.role_name(role)
	elif n.max_tier >= 3 and C.ROLES.has(n.claimed_role):
		role = n.claimed_role
		claim_txt = "Claims: %s (told you privately)" % C.role_name(role)
	elif n.claimed_role == "none":
		role = "none"
		claim_txt = "Says they have no gift."
	elif n.max_tier == 2:
		var pk: String = C.hint_package(g.w, g.w.evil_plan["bluffs"][id] if n.is_evil() else n.role)
		claim_txt = "Hinted at %s." % C.HINT_PACKAGES[pk]["name"] if C.HINT_PACKAGES.has(pk) else "Hinted at a gift."
		role = "unknown"
	claim_label.clear()
	renderer.append_to(claim_label, formatter.format_text(claim_txt, {"surface": "paper", "icons": false, "role_context": true}))
	claim_icon.texture = UITheme.tex("ui/roles/" + role, 0.07) if role != "" else null
	places.show_person(g, n)
	var gs: Dictionary = p["guess"]
	guess_opt.select(0)
	for i in range(guess_opt.item_count):
		if gs.get("guess", "?") == guess_opt.get_item_metadata(i):
			guess_opt.select(i)
	conf_opt.select(clampi(int(gs.get("confidence", 2)), 1, 4) - 1)
	secret_opt.select(0)
	for i in range(secret_opt.item_count):
		if gs.get("secret", "?") == secret_opt.get_item_metadata(i):
			secret_opt.select(i)
	secret_conf_opt.select(clampi(int(gs.get("secret_conf", 2)), 1, 4) - 1)
	for o in [guess_opt, conf_opt, secret_opt, secret_conf_opt]:
		o.disabled = g.w.game_over
	for i in range(tab_buttons.size()):
		tab_buttons[i].set_pressed_no_signal(i == tab)
	_setting = false
	_render_page(id, p)
	bars.visible = tab == 0
	bars.show_traits(p["traits"], id)
	if tab == 0:
		_hold_page_size.call_deferred()
	_hold_panel_size.call_deferred()

## The page keeps at least the size it has on the About tab (the traits view), so switching to
## "Their claims" or "About them" doesn't shrink it and shift the screen (Michael, Nov 29).
func _hold_page_size() -> void:
	if _page == null or not _page.is_inside_tree() or tab != 0:
		return
	_page.custom_minimum_size = _page.custom_minimum_size.max(_page.get_combined_minimum_size())

## The panel keeps at least the size it has once someone is shown, so the empty "Choose
## someone" state reserves the same footprint and the column doesn't jump when a person is
## clicked (Michael, Dec 1). Town screen only (compact): the case-board instance is
## untouched. Mirrors _hold_page_size, one level up; the layout floor in main_layout.gd
## covers the first paint, before anyone has been viewed.
func _hold_panel_size() -> void:
	if not compact or not is_inside_tree():
		return
	custom_minimum_size = custom_minimum_size.max(get_combined_minimum_size())

func _append_profile(text: String, context: Dictionary = {}, card_number: int = 0) -> void:
	var style = {"surface": "paper", "icon_size": 18}
	style.merge(context, true)
	renderer.append_to(body, formatter.format_text(text, style), card_number)

func _render_page(id: String, p: Dictionary) -> void:
	body.clear()
	match tab:
		0:
			var bl: String = p["blurb"]
			body.push_italics()
			_append_profile("%s." % (bl[0].to_upper() + bl.substr(1)), {"kinds": ["person"]})
			body.pop()
			body.append_text("\n")
			body.push_meta("profile:%s:home_work" % id)
			_append_profile("Works %s; lives on %s." % [p["work"], p["home"]], {"kinds": ["person"]})
			body.pop()
			if p.get("haunts", "") != "":
				body.append_text("\n")
				body.push_meta("profile:%s:haunts" % id)
				_append_profile("Off work, often at %s." % p["haunts"], {"kinds": ["person"]})
				body.pop()
			else:
				_append_profile("\nWhere they go off work: nobody's told you yet. Ask around.")
			for relationship in p.get("relationships", []):
				body.append_text("\n")
				body.push_meta("profile:%s:bonds" % id)
				_append_profile(relationship, {"kinds": ["person"]})
				body.pop()
			for x in p["named"]:
				_append_profile("\nReadings say: " + x)
			if g.debug_overlay:
				_append_profile("\n\n" + g.debug_npc_text(id), {"enabled": false, "base_color": Color("2f6b3a")})
		1:
			var said: Array = g.board.filter(func(c): return not c.get("deleted", false) and c.get("kind", "") != "deduction" and \
				(c.get("source", "") == id or c.get("via", "") == id or c.get("learned", []).any(func(d): return d.get("via", "") == id)))
			_append_profile("What %s has said" % p["name"], {"bold": true}) if not said.is_empty() else _append_profile("%s hasn't told you anything yet." % p["name"])
			if not said.is_empty():
				_append_profile(" (to you, or to the town)")
			_render_entries(said, id)
		2:
			var about: Array = g.board.filter(func(c): return not c.get("deleted", false) and c.get("source", "") != id and (id in CardModel.about(c) or id in c.get("not_seen", [])))   # a Lookout that didn't see them leave, too
			_append_profile("What's been said or seen of %s" % p["name"], {"bold": true}) if not about.is_empty() else _append_profile("Nothing on your board about %s yet." % p["name"])
			_render_entries(about, id)

## Card links, oldest first, each with when it happened and how you heard it.
func _render_entries(cards: Array, id: String) -> void:
	var sorted = cards.duplicate()
	sorted.sort_custom(func(a, b): return CardModel.time_order(a.get("when", {"day": a.get("day", 0), "phase": 0})) < CardModel.time_order(b.get("when", {"day": b.get("day", 0), "phase": 0})))
	for c in CardModel.with_late_beside(sorted):
		var t: Dictionary = c.get("when", {"day": c.get("day", 0), "phase": 0})
		var heard: Array = []
		for d in c.get("learned", []):
			var who: String = d.get("via", "")
			var how = "public" if d.get("public", false) else ("private" if who == id or who == c.get("source", "") else "via " + (g.w.by_id[who].name if g.w.by_id.has(who) else "you"))
			if who in ["player", "evidence", ""]:
				how = "you saw" if not d.get("public", false) else "public"
			# First time heard each way only (asking again doesn't need listing).
			if not heard.any(func(x): return x.ends_with(" " + how)):
				heard.append("%s %s" % [CardModel.time_label({"day": d["day"], "phase": d["phase"]}), how])
		var cb: Array = c.get("corroborated_by", [])
		if not cb.is_empty():
			heard.append("also seen by " + ", ".join(PackedStringArray(cb.map(func(x): return "you" if x == "player" else (g.w.by_id[x].name if g.w.by_id.has(x) else x)))))
		var late: String = CardModel.late_note(c)
		if late != "":
			heard.append(late[0].to_lower() + late.substr(1))
		var opacity = UITheme.HIDDEN_CARD_ALPHA if c.get("hidden", false) else 1.0
		# One bullet per entry, so each card reads as its own item (playtest 73956; Michael, Dec 21).
		_append_profile("\n• %s " % CardModel.time_label(t), {"base_color": Color("8a7a5a"), "opacity": opacity})
		body.push_meta("card:%d" % c["n"])
		_append_profile("#%d %s%s" % [c["n"], c.get("text", ""), TakenBack.note(g.w, c)], {"base_color": Color("7a1f1a") if c.get("kind", "") == "deduction" else UITheme.color("ink"),
			"opacity": opacity, "role_context": c.get("kind", "") in ["claim", "claim_withdrawn"]}, c["n"])
		body.pop()
		_append_profile(" (%s)" % ", ".join(PackedStringArray(heard)), {"base_color": Color("8a7a5a"), "font_size": 14, "opacity": opacity})
