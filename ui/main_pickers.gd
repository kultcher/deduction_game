## The menus the action pane opens (ui/main.gd): choosing a card, a person, a block or a
## question, the nomination and podium menus, and the confirmations that spend a ward or take
## back a case. `m` is the main control.
extends RefCounted

const Sfx = preload("res://ui/sfx.gd")
const LiveWorkshopFields = preload("res://ui/live_workshop_fields.gd")
const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const MindPodium = preload("res://sim/mind_podium.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const CardList = preload("res://ui/card_list.gd")
const EvidenceContext = preload("res://ui/evidence_context.gd")
const OptionBadge = preload("res://ui/option_badge.gd")
const ColumnMenus = preload("res://ui/column_menus.gd")
const TermDefs = preload("res://ui/term_defs.gd")

## The card pickers' size, and their tallest.
const CARD_PICKER := Vector2(560, 420)

static func show(m, content: Control, anchor: Control) -> void:
	# Clicking the same button again closes its menu, and that click doesn't open it again. A
	# picker with no anchor (the card pickers) was opened by the button just clicked, which has
	# the focus.
	var opener = anchor if anchor != null else m.get_viewport().gui_get_focus_owner()
	if opener is BaseButton and ColumnMenus.reopening(m.popup, opener.get_instance_id()):
		m._popup_anchor = null
		content.queue_free()
		return
	if m.popup.visible and anchor != null and anchor == m._popup_anchor:
		m.popup.hide()
		m._popup_anchor = null
		content.queue_free()
		return
	m._popup_anchor = anchor
	if opener is BaseButton:
		ColumnMenus.opened_by(m.popup, opener)
	var original_content = content
	content = preload("res://ui/column_menus.gd").balance(content)
	if content != original_content:
		original_content.queue_free()
	for ch in m.popup.get_children():
		m.popup.remove_child(ch)
		ch.queue_free()
	# Every menu gets its own close button (Esc works too).
	var wrap = VBoxContainer.new()
	var bar = HBoxContainer.new()
	var sp = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(sp)
	var x = Button.new()
	x.text = "✕ Close"
	Sfx.mark(x, "none")   # the menu's closing page is the sound
	x.pressed.connect(func():
		m.popup.hide()
		m._popup_anchor = null)
	bar.add_child(x)
	wrap.add_child(bar)
	wrap.add_child(content)
	content = wrap
	var pos = Vector2i(m.get_viewport_rect().size / 2.0)
	if anchor != null:
		# Embedded popup positions are in logical viewport units, not screen pixels.
		var origin = anchor.global_position if anchor.get_window().gui_embed_subwindows else anchor.get_screen_position()
		pos = Vector2i(origin) + Vector2i(0, int(anchor.size.y))
	if m.get("tutorial") != null and m.tutorial.active():
		m.tutorial.decorate_popup(content)
	preload("res://ui/column_menus.gd").fit_picker(m.popup, content, pos)

## Meeting plan M2a: nominate on the case on deck (your latest case naming them), update it
## first, pick another, file one, or nominate on your word alone.
static func nomination_menu(m, anchor: Control, id: String) -> void:
	var who = m.g.w.by_id[id]
	var deck: Dictionary = m.g.on_deck_case(id)
	var v = column("Nominate %s" % who.name)
	var public_tip: String = "This case is already public knowledge: citing it again doesn't sway the town further, but it stands on its own merits."
	if not deck.is_empty():
		var go = m._button(v, "Nominate on case #%d: %s" % [deck.n, deck.text], func():
			m.popup.hide()
			m._run("nominate %s #%d" % [id, deck.n]))
		Sfx.mark(go, "none")   # the nomination's staff strike carries it (sfx catalog §6; Michael, Dec 20)
		# Its own line, not the general Nominate one (Michael, Dec 20 and 22); a case the town has
		# already heard says that instead.
		if m.g.already_public(deck):
			go.tooltip_text = public_tip
		m._button(v, "Update case #%d in the Workshop first" % deck.n, func():
			m.popup.hide()
			m._open_live_workshop(deck.n))
	var others: Array = m.g.cases_naming(id).filter(func(c): return deck.is_empty() or c.n != deck.n).map(func(c): return c.n)
	if not others.is_empty():
		m._button(v, "Nominate on another case…", func():
			m.popup.hide()
			card(m, "Nominate %s on which case?" % who.name, func(c): return c.n in others, func(num, _x): m._run("nominate %s #%d" % [id, num]), false))
	if deck.is_empty():
		m._button(v, "File a case against %s in the Workshop" % who.name, func():
			m.popup.hide()
			m._open_live_workshop()
			LiveWorkshopFields.prefill_premise(m.case_view.workshop.editor, id, "evil"))
	var raw = m._button(v, "Nominate without a case", func():
		m.popup.hide()
		m._run("nominate %s raw" % id))
	Sfx.mark(raw, "none")
	raw.tooltip_text = "Rests on your word alone: the town will want more, and a wrong call costs your credibility."
	show(m, v, anchor)

## The podium press (Step 3): their gift, a night's account, or a card about them. Cards
## from the case on the floor come first.
static func press_menu(m, anchor: Control, id: String) -> void:
	var t = m.g.w.by_id[id]
	var opts: Dictionary = MindPodium.options(m.g.w, t)
	var v = column("Press %s before the town" % t.name)
	if opts.gift != "":
		m._button(v, "Ask what their gift has shown them" if opts.gift == "readings" else "Press them on their gift", func():
			m.popup.hide()
			m._run("press role"))
	var nights: Array = opts.nights.duplicate()
	nights.reverse()
	if not nights.is_empty():
		m._button(v, "Press their account of a night…", func():
			m.popup.hide()
			list(m, anchor, "Which night?", nights.map(func(nd): return [C.spoken_night(nd, m.g.w.day).capitalize(), "press night %d" % nd, null])))
	var case_n: int = int(m.g.w.meeting["pending"].get("case_card", 0))
	var case_cards: Array = []
	if case_n > 0:
		case_cards = Array(m.g.board[case_n - 1].get("supports", [])).map(func(x): return int(x))
	var fits = func(c): return MindPodium.card_fits(m.g.w, t, c)
	var just = func(c): return GameMeeting.press_refusal(m.g, c)
	if case_cards.any(func(n): return n >= 1 and n <= m.g.board.size() and fits.call(m.g.board[n - 1])):
		m._button(v, "Press a card from case #%d…" % case_n, func():
			m.popup.hide()
			card(m, "Press %s with which card from the case?" % t.name, func(c): return int(c.n) in case_cards and fits.call(c), func(num, _x): m._run("press card %d" % num), false, false, "", false, just))
	var press_card_btn = m._button(v, "Press them with a card…", func():
		m.popup.hide()
		card(m, "Press %s with which card?" % t.name, fits, func(num, _x): m._run("press card %d" % num), false, false, "", false, just))
	if not m.g.board.any(fits):
		press_card_btn.disabled = true
		press_card_btn.tooltip_text = "No cards on the board give %s something specific to answer." % t.name
	show(m, v, anchor)

## A role named in a picker shows its own description, as the script editor does (Michael, Dec 22).
static func role_tip(role: String) -> String:
	return str(C.ROLES.get(role, {}).get("desc", ""))

static func column(title: String) -> VBoxContainer:
	var v = VBoxContainer.new()
	var l = Label.new()
	l.text = title
	l.add_theme_color_override("font_color", Color(0.95, 0.88, 0.6))
	v.add_child(l)
	return v

## "Ask about <them>'s gift…": what their gift is, or whether they hold a particular one.
static func ask_gift(m, anchor: Control) -> void:
	var n = m.g.talk_with
	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	var qs = column("Ask %s…" % n.name)
	m._button(qs, "about their readings" if n.max_tier >= 3 or n.claim_public else "about their gift", func():
		m.popup.hide()
		m._run("ask gift"))
	h.add_child(qs)
	var gifts = column("…if they are the")
	for r in m.g.w.case_script.town:
		m._button(gifts, C.role_name(r), func():
			m.popup.hide()
			m._run("ask are " + C.role_name(r).to_lower())).tooltip_text = role_tip(r)
	h.add_child(gifts)
	show(m, h, anchor)

## A filed case that can still be taken back: live, not replaced, not already withdrawn.
static func withdrawable(c: Dictionary) -> bool:
	return c.get("kind", "") == "deduction" and not c.get("deleted", false) and not c.get("withdrawn", false) and int(c.get("superseded_by", 0)) == 0

## A case the Take back button offers: one anyone has heard (Michael, playtest 73881, note 2).
static func can_take_back(g, c: Dictionary) -> bool:
	return withdrawable(c) and load("res://game/game_presentation.gd").case_presented(g, int(c.get("n", 0)))

static func confirm_withdraw(m, num: int) -> ConfirmationDialog:
	var dialog = ConfirmationDialog.new()
	Sfx.mark(dialog.get_ok_button(), "commit")
	dialog.dialog_text = "Take back case #%d in public? If the town still thinks it was wrong at dawn, it may cost you some of their trust." % num
	m.add_child(dialog)
	dialog.confirmed.connect(func():
		m._run("withdraw %d" % num)
		dialog.queue_free(), CONNECT_ONE_SHOT)
	dialog.canceled.connect(dialog.queue_free, CONNECT_ONE_SHOT)
	dialog.popup_centered()
	return dialog

static func confirm_ward(m, id: String) -> ConfirmationDialog:
	var dialog = ConfirmationDialog.new()
	Sfx.mark(dialog.get_ok_button(), "none")   # the chalk plays instead (sfx catalog §5; Michael, Dec 19)
	dialog.dialog_text = "This spends your only ward. Ward %s?" % m.g.w.by_id[id].name
	m.add_child(dialog)
	dialog.confirmed.connect(func():
		Sfx.cue(m, "ward")
		m._run("ward " + id)
		dialog.queue_free(), CONNECT_ONE_SHOT)
	dialog.canceled.connect(dialog.queue_free, CONNECT_ONE_SHOT)
	dialog.popup_centered()
	return dialog

static func offer(m, anchor: Control) -> void:
	var n = m.g.talk_with
	var v = column("Offer %s…" % n.name)
	var wb = m._button(v, "my ward on your door tonight (%s; promise only)" % ward_remaining(m), func():
		m.popup.hide()
		m._run("offer ward"))
	wb.tooltip_text = "Promising does not spend your ward; keeping the promise does."
	wb.disabled = m.g.w.tools["ward"] <= 0 or m.g.offer.has("ward")
	if m.g.w.tools["ward"] <= 0:
		wb.tooltip_text = "Your ward is spent (once per case)."
	# They name someone they suspect, or no one (Michael, Nov 29: "Offer to keep a Lookout on
	# someone they suspect", the Lookout rename applied).
	var vb = m._button(v, "a lookout on someone you suspect", func():
		m.popup.hide()
		m._run("offer lookout"))
	vb.disabled = m.g.offer.get("vigil", {}).has(n.id)
	if not m.g.offer.is_empty():
		hint_into(v, "You've promised tonight: %s." % m.g.offer_text())
	var open: Array = Mind.open_grievances(n)
	if not open.is_empty():
		var col = column("Apologise for… (uses a question)")
		for i in range(open.size()):
			var idx: int = i + 1
			# Only there while an apology is owed (Michael, Dec 18: mark contextual options).
			var sorry = m._button(col, Game.grievance_text(open[i]), func():
				m.popup.hide()
				m._run("apologise %d" % idx))
			sorry.tooltip_text = TermDefs.TIPS.apologise
			OptionBadge.mark(sorry)
		var h = HBoxContainer.new()
		h.add_theme_constant_override("separation", 16)
		h.add_child(v)
		h.add_child(col)
		show(m, h, anchor)
		return
	show(m, v, anchor)

## "Ask them to use their gift tonight…": whom a Seer looks at (one or two), whom a Warden
## guards, which block a Night Watch watches. Costs a question.
static func gift_request(m, anchor: Control, role: String, verb: String) -> void:
	var n = m.g.talk_with
	var items: Array = []
	if role == "nightwatch":
		for b in C.BLOCKS.keys():
			items.append([C.block_name(b), "ask watch " + b, null])
	elif role == "seer":
		# A Seer can look at one or two: the second pick is offered after the first, so a pair
		# needs no typing (playtest release, Nov 29: the command line is hidden there).
		for other in m.g.w.living():
			if other != n:
				var first = other
				items.append([other.name, func(): seer_second(m, anchor, verb, first), C.npc_color(other.id)])
	else:
		for other in m.g.w.living():
			if other != n:
				items.append([other.name, "ask %s %s" % [verb, other.id], C.npc_color(other.id)])
	var title = {"seer": "Ask %s to look at… (a question)", "registrar": "Ask %s to check against their register…", "warden": "Ask %s to guard…", "nightwatch": "Ask %s to watch…"}[role] % n.name
	list(m, anchor, title, items)

## The Seer's second pick: just the first person, or a pair.
static func seer_second(m, anchor: Control, verb: String, first) -> void:
	var n = m.g.talk_with
	var items: Array = [["Just %s" % first.name, "ask %s %s" % [verb, first.id], C.npc_color(first.id)]]
	for other in m.g.w.living():
		if other != n and other != first:
			items.append(["%s and %s" % [first.name, other.name], "ask %s %s, %s" % [verb, first.id, other.id], C.npc_color(other.id)])
	list(m, anchor, "…and anyone beside %s? (still one question)" % first.name, items)

## "Ask where they were and who they saw…": a time to ask about.
static func ask_when(m, anchor: Control) -> void:
	# Not this phase: you can see who's around for yourself.
	var items: Array = [["…last night", "ask night", null]]
	if m.g.w.phase > 0:
		items.push_front(["…earlier today", "ask seen today", null])
	if m.g.w.day > 1:
		for ph in [2, 1, 0]:
			items.append(["…yesterday %s" % C.PHASES[ph].to_lower(), "ask seen yesterday " + C.PHASES[ph].to_lower(), null])
	list(m, anchor, "Ask where they were and who they saw…", items)

static func hint_into(box: Control, t: String) -> void:
	var l = Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(260, 0)
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Color(0.75, 0.75, 0.8))
	box.add_child(l)

## The vibe-check button (approved by Michael, Dec 28).
const THIS_CASE := "This case"

## "Ask about others…": opinion on a person, or whether they've heard of anyone holding a gift.
static func ask_about(m, anchor: Control) -> void:
	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	var people = column("Opinion on…")
	# "This case" (Michael, Dec 6): how they think it's going, at the top of the column.
	m._button(people, THIS_CASE, func():
		m.popup.hide()
		m._run("ask case"))
	for n in m.g.w.npcs:
		if n == m.g.talk_with:
			continue
		m._button(people, n.name + ("" if n.alive else " †"), func():
			m.popup.hide()
			m._run("ask about " + n.id), C.npc_color(n.id))
	h.add_child(people)
	var gifts = column("Heard of a…")
	for r in m.g.w.case_script.town:
		m._button(gifts, C.role_name(r), func():
			m.popup.hide()
			m._run("ask about " + C.role_name(r).to_lower())).tooltip_text = role_tip(r)
	h.add_child(gifts)
	show(m, h, anchor)

## `refusal`: why someone can't be chosen, or "" if they can. The reason is their tooltip, in the
## words the game refuses the typed command with (Michael, Dec 22).
static func people(m, anchor: Control, title: String, cb: Callable, refusal: Callable) -> void:
	var v = column(title)
	for n in m.g.w.living():
		var b = m._button(v, n.name, func():
			m.popup.hide()
			cb.call(n.id), C.npc_color(n.id))
		b.tooltip_text = str(refusal.call(n))
		b.disabled = b.tooltip_text != ""
	show(m, v, anchor)

static func list(m, anchor: Control, title: String, items: Array) -> void:
	var v = column(title)
	for it in items:
		m._button(v, it[0], func():
			m.popup.hide()
			if it[1] is Callable:
				it[1].call()   # a further pick (the Seer's second person)
			else:
				m._run(it[1]), it[2])
	show(m, v, anchor)

## Pick a card from the board. allow_none: offer "without a card". with_target: offer the
## optional for/against override for 'present'.
## `note`: a line under the title, such as why the list is empty.
## `workshop` adds a button that opens the Case Workshop, for the case pickers: a case can be
## built there and then presented from the picker (playtest 35941, U10).
static func card(m, title: String, keep: Callable, cb: Callable, allow_none: bool, with_target: bool = false, note: String = "", workshop: bool = false, refusal: Callable = Callable()) -> void:
	var v = VBoxContainer.new()
	v.custom_minimum_size = CARD_PICKER
	var t = Label.new()
	t.text = title
	t.add_theme_color_override("font_color", Color(0.95, 0.88, 0.6))
	v.add_child(t)
	if note != "":
		var note_label = Label.new()
		note_label.name = "PickerNote"
		note_label.text = note
		note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Its width, or it measures as a column of single words and stretches the window to the
		# height of the screen (Michael, Dec 22; playtest 32927).
		note_label.custom_minimum_size.x = CARD_PICKER.x
		v.add_child(note_label)
	var f = LineEdit.new()
	f.placeholder_text = "filter: person, place, kind, d2, n1, text; join with + (greta+night)"
	v.add_child(f)
	var lst = CardList.new()
	lst.card_context_requested.connect(func(n, at):
		m.popup.hide()
		m.case_view.show_card_menu(n, at))
	lst.select_mode = Tree.SELECT_ROW
	lst.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lst.readable(14)
	v.add_child(lst)
	var fill = func():
		lst.reset()
		lst.context_numbers = EvidenceContext.numbers(m.g)
		# Hiding tidies the board; it doesn't take a filed case back. Hidden cases stay in the
		# pickers, marked as the case board marks them, while other hidden cards stay out
		# (playtest 35941, U12: a hidden case was listed in the Workshop but missing here).
		var was_showing: bool = m.g.show_hidden
		m.g.show_hidden = true
		var cs: Array = m.g.filter_cards(f.text)
		m.g.show_hidden = was_showing
		cs.reverse()  # newest first
		for c in cs:
			var hidden: bool = c.get("hidden", false)
			if hidden and not was_showing and c["kind"] != "deduction":
				continue
			if with_target and not m.show_day_sightings and m.is_day_sighting(c):
				continue
			if keep.call(c):
				# Greyed out with its reason: about them, but not to be used (Michael, Dec 23).
				var why_not: String = refusal.call(c) if refusal.is_valid() else ""
				if why_not != "":
					var off = lst.add(CardList.line_for(c, m.g.w) + "\n" + why_not, c["n"], why_not, Color(0.55, 0.55, 0.55))
					off.set_selectable(0, false)
					continue
				lst.add(("[hidden] " if hidden else "") + CardList.line_for(c, m.g.w), c["n"], c["text"], CardList.color_for(c, Color(0.95, 0.8, 0.45) if c["kind"] == "deduction" else CardList.tint_for(c)))
	fill.call()
	# Compact when there's little to list; searching doesn't change its height.
	var rows: int = lst.get_root().get_child_count() if lst.get_root() != null else 0
	v.custom_minimum_size.y = clampf(170.0 + rows * 46.0, 260.0, CARD_PICKER.y)
	f.text_changed.connect(func(_x): fill.call())
	if with_target:
		var sight_check: CheckBox = m._day_sightings_check(func(): fill.call())
		v.add_child(sight_check)
		v.move_child(sight_check, f.get_index() + 1)
	var mode: OptionButton = null
	var who: OptionButton = null
	if with_target:
		var row = HBoxContainer.new()
		v.add_child(row)
		mode = OptionButton.new()
		for choice in ["Let them read it", "Speak for…", "Speak against…"]:
			mode.add_item(choice)
		mode.tooltip_text = TermDefs.TIPS.card_stance
		row.add_child(mode)
		who = OptionButton.new()
		for n in m.g.w.living():
			who.add_item(n.name)
			who.set_item_metadata(who.item_count - 1, n.id)
		row.add_child(who)
		# Whom to speak for or against only matters once you pick one of those.
		who.visible = false
		mode.item_selected.connect(func(i): who.visible = i > 0)
	var extra = func() -> String:
		if mode == null or mode.selected == 0 or who.selected < 0:
			return ""
		return (" for " if mode.selected == 1 else " against ") + str(who.get_item_metadata(who.selected))
	var go = func():
		var sel: Array = lst.selected_metas()
		if sel.is_empty():
			return
		m.popup.hide()
		cb.call(sel[0], extra.call())
	lst.card_activated.connect(func(_n): go.call())
	var row2 = HBoxContainer.new()
	v.add_child(row2)
	m._button(row2, "Use this card", func(): go.call())
	if allow_none:
		m._button(row2, "Without a card", func():
			m.popup.hide()
			cb.call(0, ""))
	if workshop:
		# Wording approved (Michael, Dec 21; playtest 35941, U10).
		var open_ws = m._button(row2, "Open the Case Workshop", func():
			m.popup.hide()
			m._open_live_workshop())
		open_ws.name = "PickerWorkshop"
	m._button(row2, "Cancel", func(): m.popup.hide())
	show(m, v, null)

## How much of the ward is left, for the buttons that promise or spend it.
static func ward_remaining(m) -> String:
	return "%d left, once per case" % m.g.w.tools["ward"]

## Presenting to one person (Michael, Dec 6): every case, and otherwise only the cards that are
## about them and get a set reaction (Beadle, Dec 6, sim/mind_press.gd). Those are:
## - a night sighting or secret of them from someone else (they account for the night);
## - a reading that names them, pairs them, or reads their home block (about their gift);
## - someone else's claim to the gift they've publicly claimed (a counter-claim);
## - a crime-scene trace (whether it fits them is the sim's to say, so all are offered).
## Day sightings, alibis, votes, rumours and deaths naming them get only the generic answer, so
## they're left out; tavern gossip and unpressable cards were already.
static func reacts_to(n, c: Dictionary) -> bool:
	if c.get("tavern_gossip", false) or not c.get("pressable", true) or not c.get("workshop_usable", true):
		return false
	var kind: String = str(c.get("kind", ""))
	# Deductions, and a ward receipt, which has its own effect when shown
	# (GamePresentation._show_ward_context; Codex on #807).
	if kind in ["deduction", "ward"]:
		return true
	# Not the scorched sigil of a ward that held: the warded one announces it at the meeting, and
	# shown in a talk it drew a blank answer (playtest 58715; Michael, Dec 20; "a ward is announced,
	# not shown", Nov 29).
	if kind == "scorched_sigil":
		return false
	var subj: Array = c.get("subject", [])
	match kind:
		"sighting", "secret":
			return n.id in subj and int(c.get("phase", -1)) == C.NIGHT and str(c.get("source", "")) != n.id
		"info", "report":
			var d: Dictionary = c.get("data", {})
			if n.id in subj or n.id in Array(d.get("pair", [])):
				return true
			var role: String = str(c.get("role", ""))
			if C.has_role_def(role):
				var blk: String = C.role_def(role).residents_block(d)
				return blk != "" and blk == n.home_block
			return false
		"claim":
			return str(c.get("source", "")) != n.id and n.claim_public and str(c.get("role", "")) == str(n.claimed_role)
		"trace":
			return str(c.get("trace_family", "")) != ""
	return false

