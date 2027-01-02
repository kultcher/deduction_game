## The action pane (ui/main.gd): what you can do now, as buttons, for each state of the game
## (the day, a conversation, an approach, the meeting, a vote, the night, the case closed).
## Every button becomes the same text command the CLI uses. `m` is the main control.
extends RefCounted

const Sfx = preload("res://ui/sfx.gd")
const GameDayNight = preload("res://game/game_day_night.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Declaration = preload("res://game/demon_declaration.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
# Says what to do next, and the picker carries a button to the Workshop (Michael, Dec 21;
# playtest 35941, U10).
const NO_CASE_NOTE = "No case names %s yet. Build one in the Case Workshop, then present it here."   # approved (Michael, Dec 21)
# The floor's picker with nothing filed at all: the note showed only at a nomination (Michael,
# Dec 21; playtest 35941, U10).
const NO_CASES_NOTE = "You haven't filed a case yet. Build one in the Case Workshop, then present it here."
## The vote row ignores clicks this soon after it's built (playtest 58715, the playtester's top
## issue): "hear" runs without a busy overlay, so a second click on Proceed was handled after the
## row was rebuilt and landed on whatever took Proceed's place, spending the once-per-case
## Clemency. Long enough to swallow that queued click, too short for a deliberate one.
const VOTE_SETTLE_MS = 450
const Pickers = preload("res://ui/main_pickers.gd")
const OptionBadge = preload("res://ui/option_badge.gd")
const FreeTag = preload("res://ui/free_tag.gd")
const UITheme = preload("res://ui/theme.gd")
const TermDefs = preload("res://ui/term_defs.gd")
## A Lookout request on a suspect: agree or decline (Michael, Nov 29, approved).
const LOOKOUT_AGREE = "Watch %s tonight"
const LOOKOUT_DECLINE = "Not tonight"
## Above the night buttons: Ward and Lookout exclude each other (Michael, Dec 7).
const NIGHT_HEADING = "Choose one night action"

## The approach's choices: in the VN's controls once the approacher is speaking.
static func approach(m, w) -> void:
	match m.g.approach.get("agenda", ""):
		"protect":
			var pk: String = str(m.g.approach.get("what", ""))
			if pk == "":
				pk = Mind.protection_kind(w, m.g.approach["npc"])
			var lookout_lbl: String = "a lookout tonight"
			if pk == "vigil":
				var psid: String = str(m.g.approach.get("suspect", ""))
				if psid != "" and w.by_id.has(psid):
					var psus = w.by_id[psid]
					lookout_lbl = "a lookout on %s (%s) tonight" % [psus.name, C.block_name(psus.home_block)]
			FreeTag.mark(m._button(m.actions, "Promise it: %s" % ("your ward on their door (%s)" % Pickers.ward_remaining(m) if pk == "ward" else lookout_lbl), func(): m._run("yes")))
			m._button(m.actions, "Say no", func(): m._run("no"))
		"divulge":
			m._button(m.actions, "Keep talking (uses this phase)", func(): m._run("accept"))
			m._button(m.actions, "Go on your way", func(): m._run("decline"))
		_:
			m._button(m.actions, "Hear them out (uses this phase)", func(): m._run("accept"))
			m._button(m.actions, "Wave them off", func(): m._run("decline"))

## Keep the approach's VN in step with the game: a new approach starts at its interstitial;
## leaving the approach (accepted, declined) clears it. It waits behind a finished
## conversation or a reading.
static func sync_approach(m, reading: bool) -> void:
	if m.g.state != "approach" or not m.g.approach.has("npc"):
		m.approach_stage = ""
		m._approach_key = ""
		return
	if m.conversation_finished or reading:
		return
	var n = m.g.approach["npc"]
	# The game's identity too: a new case can open on the same approach (Codex, #162).
	var key: String = "%d:%d:%d:%s:%s" % [m.g.get_instance_id(), m.g.w.day, m.g.w.phase, n.id, str(m.g.approach.get("agenda", ""))]
	if key == m._approach_key:
		return
	m._approach_key = key
	m.approach_stage = "intro"
	m.conversation_view.set_location(n.loc)
	m.conversation_view.show_item("", null, str(m.g.approach.get("intro", "%s wants a word." % n.name)))

static func approach_continue(m) -> void:
	if m.g.state != "approach" or not m.g.approach.has("npc"):
		return
	var n = m.g.approach["npc"]
	m.approach_stage = "speaking"
	m.conversation_view.begin(n.id, n.name)
	m.conversation_view.set_location(n.loc)
	m.conversation_view.consume(m.g.approach.get("events", []))
	m._refresh_all()

static func refresh(m) -> void:
	_build(m)
	# The tutorial greys out what its step doesn't teach (tutorial_beats.md §4).
	if m.get("tutorial") != null and m.tutorial.active():
		m.tutorial.decorate(m)

static func _build(m) -> void:
	m.conversation_view.set_action_hint("")
	for ch in m.actions.get_children():
		m.actions.remove_child(ch)
		ch.queue_free()
	for ch in m.conversation_view.controls.get_children():
		m.conversation_view.controls.remove_child(ch)
		ch.queue_free()
	if m.g == null:
		return
	var w = m.g.w
	if m.conversation_finished:
		m.action_title.text = "Conversation finished"
		m._button(m.conversation_view.controls, "Leave conversation", m._leave_finished_conversation)
		return
	if not m.inspect_pages.is_empty():
		var more: bool = m.inspect_index < m.inspect_pages.size() - 1
		var page_now: Dictionary = m.inspect_pages[m.inspect_index]
		m._button(m.conversation_view.controls, "Next trace" if more else str(page_now.get("button", "Done")), m._inspect_next)
		if page_now.has("action"):
			m.action_title.text = str(page_now.action)
		else:
			m.action_title.text = "Reading the traces" if not page_now.has("loc") else ("Listening to the gossip" if page_now.loc == "tavern" else "Reading the records")
		hint(m, "Finish reading before you move on.")
		return
	if m._presenting():
		m.action_title.text = ("Day %d: the town meeting" % w.day) if m.g.state in ["meeting", "nomination"] or m.g.meeting_streaming() else "The town is speaking"
		if m.meeting_view.stage.busy():
			m._button(m.actions, "Continue", func(): m.meeting_view.stage.advance())
		elif m.meeting_view.animating():
			m._button(m.actions, "Finish the count", func(): m.meeting_view.finish())
		hint(m, "The town is speaking…" if m.g.meeting_streaming() or m.meeting_view.stage.busy() else "The hand goes round…")
		return
	match m.g.state:
		"day":
			day(m, w)
		"approach":
			if m.approach_stage == "intro":
				m.action_title.text = "Someone waves you down"
				m._button(m.conversation_view.controls, "Continue", func(): approach_continue(m))
				return
			m.action_title.text = ("%s wants a word." % m.g.approach["npc"].name) if m.g.approach.has("npc") else "Someone wants a word."
			var lower_actions = m.actions
			if m.approach_stage == "speaking":
				m.actions = m.conversation_view.controls
			approach(m, w)
			m.actions = lower_actions
		"talk":
			# The breadcrumb row moves between the map and the conversation (Michael, Nov 28:
			# it replaces the "Look at the map / Look at conversation" toggle).
			if m.conversation_show_map:
				# The conversation's options wait while the map is up: go back to it to carry on
				# (Michael, Nov 17).
				m.action_title.text = "Talking with %s" % m.g.talk_with.name
			else:
				var lower_actions = m.actions
				m.actions = m.conversation_view.controls
				talk(m, w)
				m.actions = lower_actions
		"meeting":
			m.action_title.text = "Day %d: the town meeting" % w.day
			# No "Show the town" for wards and scorched sigils: the warded one announces it at the
			# meeting and the trust follows from that (Beadle, #639; Michael, Nov 29).
			if not m.g.stock_beat.is_empty():
				# Taking stock of yesterday's hanging: say where you stand before the town, or carry on
				# and keep quiet (docs/design/npc_questions.md, stage 2b; wording Michael, Dec 17).
				var hanged: String = w.by_id[str(m.g.stock_beat["target"])].name
				m._button(m.actions, "Say %s was one of them" % hanged, func(): m._run("agree")).tooltip_text = TermDefs.TIPS.say_evil
				m._button(m.actions, "Say %s was innocent" % hanged, func(): m._run("disagree")).tooltip_text = TermDefs.TIPS.say_good
				# While the town takes stock, only the answers and keeping quiet show: the meeting's
				# other options wait (playtest 35941, U7; as an NPC's private question, #1196).
				m._button(m.actions, "Let the town speak (wait)", func(): m._run("wait"))
				return
			# Nobody rises twice over the same meeting: greyed until something new is said (Michael, Dec 27; playtest 69657).
			var speak = m._button(m.actions, "Let the town speak (wait)", func(): m._run("wait"))
			speak.disabled = m.g.town_quiet and m.g.nothing_since_quiet
			if speak.disabled:
				speak.tooltip_text = "No one else will rise unless something new is said."
			if not m.g.presented_today:
				m._button(m.actions, "Present a case…", func(): Pickers.card(m, "Present a case…",
					func(c): return c["kind"] == "deduction", func(num): m._run("present %d" % num), false,
					"" if m.g.board.any(func(c): return c["kind"] == "deduction" and not c.get("deleted", false)) else NO_CASES_NOTE, true))
			# Call on someone to share what they haven't said (withheld readings, Michael, Nov 22).
			var call = m._button(m.actions, "Call on…", func(): pass)
			call.disabled = GameMeeting.called_on_today(m.g)
			if call.disabled:
				call.tooltip_text = GameMeeting.CALLED_ALREADY
			call.pressed.connect(func(): Pickers.people(m, call, "Call on whom?", func(id): m._run("call " + id), func(n): return GameMeeting.call_on_rejection(m.g, n)))
			# Take back a filed case in public (BACKLOG "Believable public revisions", Nov 18).
			var taking: Callable = func(c): return Pickers.can_take_back(m.g, c)
			var take_back = m._button(m.actions, "Take back a case…", func(): Pickers.card(m, "Take back a case in public",
				taking, func(num): Pickers.confirm_withdraw(m, num), false))
			if not m.g.board.any(taking):
				take_back.disabled = true
				take_back.tooltip_text = "You haven't presented a case yet."
			if Declaration.blocked(w) == "":
				# The demon-type declaration: its own action, once a day (game/demon_declaration.gd).
				for kind in Declaration.TYPES:
					if kind == w.declared_demon_type:
						continue
					var verb: String = "Correct yourself" if w.declared_demon_type != "" else "Declare"
					var b = m._button(m.actions, "%s: it's %s" % [verb, Declaration.LABEL[kind]], func(): m._run("declare " + kind))
					b.tooltip_text = "The whole town weighs the evidence as if this were true. Once a day; changing your mind costs credibility with everyone."
			var nom = m._button(m.actions, "Nominate…", func(): pass)
			nom.disabled = "player" in w.meeting.get("nominators", [])
			if nom.disabled:
				nom.tooltip_text = "No nominations remaining"
			nom.pressed.connect(func(): Pickers.people(m, nom, "Nominate whom?", func(id): Pickers.nomination_menu(m, nom, id), func(n): return w.can_nominate("player", n.id)))
			var done = m._button(m.actions, "Close the meeting", func(): m.close_meeting())
			done.disabled = not m.g.town_quiet
			if not m.g.town_quiet:
				done.tooltip_text = "Let the town speak first (wait) until nobody else rises."
		"nomination":
			var nm: Dictionary = w.meeting["pending"]
			m.action_title.text = "Vote on %s" % w.by_id[nm["nominee"]].name
			m._vote_row_built_ms = Time.get_ticks_msec()
			if nm.get("proceeded", false):
				# After Proceed (or Present, or auto-Proceed): the vote, a case if none is on it yet, and Clemency.
				# A vote, like Clemency below, is spent at once: the weightier commit sound (sfx catalog §2).
				Sfx.mark(m._button(m.actions, "Vote to execute", settled(m, func(): m._run("vote yes"))), "commit")
				Sfx.mark(m._button(m.actions, "Vote to spare", settled(m, func(): m._run("vote no"))), "commit")
				# A case can still be put right up to the vote, one filed since Proceed included, unless one is already on
				# this nomination (Michael, Dec 26; playtest 70821).
				if not m.g.statement_used:
					_present_on_nominee(m, nm["nominee"])
			else:
				# Phase 1 (Dec 1 rework): Present, Press and Proceed from the start; the
				# vote buttons wait until Proceed. Present is always shown but disabled
				# once a case is on this nomination (statement_used); a case presented
				# from the floor today does not disable it (separate budget).
				_present_on_nominee(m, nm["nominee"])
				if nm.get("press", "") == "open":
					var pr = m._button(m.actions, "Press them before the town…", func(): pass)
					pr.tooltip_text = "One public question before the town weighs in."
					pr.pressed.connect(func(): Pickers.press_menu(m, pr, nm["nominee"]))
				# Settled like the votes: a second click meant for the press can't land on it (Michael, Dec 26; playtest 70821).
				var proceed = m._button(m.actions, "Proceed", settled(m, func(): m._run("hear")))
				proceed.tooltip_text = "The town has spoken; move on to the vote." if nm.get("supporters_done", false) else "Let bystanders speak for or against them; then vote."
			# From the start of the nomination, as the prompt says (Michael, Nov 27); it waited for
			# Proceed (playtest, Nov 30).
			if w.tools["clemency"] > 0 and nm["by"] != "player":
				Sfx.mark(m._button(m.actions, "Invoke Clemency (once per case)", settled(m, func(): m._run("clemency"))), "clemency")   # a bell (Michael, Dec 20)
		"night":
			m.action_title.text = "Night %d: your night work" % w.day
			# Ward and Lookout exclude each other (Michael, Dec 7).
			var one := Label.new()
			one.name = "NightActionHeading"
			one.text = NIGHT_HEADING
			m.actions.add_child(one)
			# Tonight's promises first, so keeping your word is one click.
			if m.g.offer.has("ward") and w.tools["ward"] > 0:
				var wid: String = m.g.offer["ward"]
				m._button(m.actions, "Keep your word: ward %s's door (%s)" % [w.by_id[wid].name, Pickers.ward_remaining(m)], func(): Pickers.confirm_ward(m, wid), C.npc_color(wid))
			var vblocks = {}
			for id in m.g.offer.get("vigil", {}):
				vblocks[m.g.offer["vigil"][id]] = true
			for vb in vblocks:
				m._button(m.actions, "Keep your word: lookout on %s" % C.block_name(vb), func(): m._run("lookout " + vb))
			if not m.g.offer.is_empty():
				hint(m, "You promised %s." % m.g.offer_text())
			if m.map.selected_block != "":
				m._button(m.actions, "Keep a lookout on %s" % C.block_name(m.map.selected_block), func(): m._run("lookout " + m.map.selected_block))
			if m._ward_target != "" and w.tools["ward"] > 0 and w.by_id[m._ward_target].alive:
				m._button(m.actions, "Ward %s's door (%s)" % [w.by_id[m._ward_target].name, Pickers.ward_remaining(m)], func(): Pickers.confirm_ward(m, m._ward_target), C.npc_color(m._ward_target))
			var vig = m._button(m.actions, "Keep a lookout on…", func(): pass)
			vig.pressed.connect(func(): Pickers.list(m, vig, "Watch which block?", C.BLOCKS.keys().map(func(b): return [C.block_name(b), "lookout " + b, null])))
			if w.tools["ward"] > 0:
				var wd = m._button(m.actions, "Ward someone… (%s)" % Pickers.ward_remaining(m), func(): pass)
				wd.pressed.connect(func(): Pickers.people(m, wd, "Ward whom?", func(id): Pickers.confirm_ward(m, id), func(_n): return ""))
			m._button(m.actions, "Sleep", func(): m._run("sleep"))
		"over":
			m.action_title.text = "The case is closed."
			if m.reveal_seen_for != m.g:
				m.call_deferred("open_reveal")
			m._button(m.actions, "The grim reveal", func(): m.open_reveal())
			m._button(m.actions, "Show the grimoire", func(): m._run("grimoire"))
			m._button(m.actions, "Show every lie", func(): m._run("grimoire lies"))
			m._button(m.actions, "Show who told whom what", func(): m._run("grimoire talk"))
			m._button(m.actions, "New case", m._open_new_case_screen)

## Portraits inspect; this explicit action owns the existing go/talk sequence.
static func talk_to_person(m, id: String) -> void:
	if m.g.state != "day": return
	var n = m.g.w.by_id.get(id)
	if n == null or not m.g.can_see_ui(n): return
	var cmds: Array = []
	if not m.g.moved:
		# An approach discloses a destination even before ordinary block visibility.
		var destination: String = id if m.g.can_see(n) else m.g.approached_loc
		cmds.append("go " + destination)
	cmds.append("talk " + id)
	m._run_seq(cmds)

static func day(m, w) -> void:
	if not m.g.moved:
		m.action_title.text = "Day %d, %s: where will you go?" % [w.day, C.PHASES[w.phase].to_lower()]
		# The person chosen: the one clicked this phase, or whoever the profile shows (the
		# first in town by default; Michael, Dec 20).
		var picked = w.by_id.get(m._day_pick if m._day_pick != "" else m.profile.current())
		if picked != null and picked.alive and m.g.can_see_ui(picked):
			# Find, then talk (Michael, Dec 20): from the town, "Find <name> at <block>" only
			# looks closer at their block, committing nothing; there, "Talk to <name>" walks you
			# over, asking first as before (Michael, Nov 29).
			var their_block: String = preload("res://ui/talk_confirm.gd").destination_block(m.g, picked.id)
			if their_block != "" and m.map.zoom_block != their_block:
				m._button(m.actions, "Find %s at %s" % [picked.name, C.block_name(their_block)], func():
					m.map.zoom_to(their_block)
					m.map.refresh()
					refresh(m), C.npc_color(picked.id))
			else:
				var talk = m._button(m.actions, "Talk to %s" % picked.name, func():
					preload("res://ui/talk_confirm.gd").request(m, m.g, picked.id, func(): talk_to_person(m, picked.id)), C.npc_color(picked.id))
				talk.disabled = picked.busy_with != ""
				talk.tooltip_text = TermDefs.TIPS.talk_busy if talk.disabled else TermDefs.TIPS.talk_chosen
		if m.map.zoom_block != "" and C.BLOCKS.has(m.map.zoom_block):
			# Zoomed in on a block: go there (its busiest spot; the other is a free step away),
			# to its crime scene, or back out.
			var zb: String = m.map.zoom_block
			# A click on a spot now picks it for a shortcut
			# rather than going straight there (playtest 35941, U4; wording Michael, Dec 21).
			hint(m, "Click a spot on the block for a shortcut there, or a person to inspect their profile.")
			# The shortcut itself sits on the map, beside "Travel to <block>" (Michael, Dec 22):
			# _sync_travel_button in ui/main.gd.
			m._button(m.actions, "Visit %s" % C.block_name(zb), func():
				preload("res://ui/travel_confirm.gd").request(m, m.g, zb, func(): m._run("go " + zb)))
			for sid in w.scenes:
				if w.scenes[sid].get("block", "") == zb:
					var scene_id: String = sid
					m._button(m.actions, "Go to %s (crime scene)" % w.scenes[scene_id]["name"], func(): m._run("go " + scene_id)).tooltip_text = TermDefs.TIPS.go_to_scene
			m._button(m.actions, "Back to town view", func():
				m.map.zoom_to("")
				refresh(m))
		else:
			hint(m, "Examine a block to look closer.")
			for b in C.BLOCKS.keys():
				var blk: String = b
				m._button(m.actions, "Examine %s" % C.block_name(blk), func():
					m.map.zoom_to(blk)
					refresh(m))
		m._button(m.actions, "Wait (let the %s pass)" % C.PHASES[w.phase].to_lower(), func(): m._run("wait"))
		return
	m.action_title.text = "%s, %s" % [w.loc_name(m.g.loc).capitalize(), C.PHASES[w.phase].to_lower()]
	if m.g.loc == "tavern":
		# The gossip leads the tavern's menu (Michael, Nov 29).
		var gos_btn = m._button(m.actions, "Listen to the gossip" if w.phase == C.EVENING else "Listen to the gossip (evening only)", func(): m._run("gossip"))
		gos_btn.disabled = w.phase != C.EVENING
	var here: Array = GameDayNight._present(m.g, m.g.loc)
	for n in here:
		if n.busy_with == "":
			m._button(m.actions, "Talk to %s" % n.name, func(): m._run("talk " + n.id), C.npc_color(n.id)).tooltip_text = TermDefs.TIPS.talk_here
		else:
			var b = m._button(m.actions, "%s is deep in conversation" % n.name, func(): pass, C.npc_color(n.id))
			b.disabled = true
			b.tooltip_text = TermDefs.TIPS.talk_busy_here
	# Moving within the block is always free now (#586), so the rest of the block is a step away.
	for l in w.locations_on(w.loc_block(m.g.loc)):
		if l == m.g.loc or l.begins_with("home_"):
			continue
		var who: Array = GameDayNight._present(m.g, l).filter(func(x): return x.busy_with == "")
		if not who.is_empty():
			for n in who:
				m._button(m.actions, "Talk to %s (at %s)" % [n.name, w.loc_name(l)], func(): m._run("talk " + n.id), C.npc_color(n.id)).tooltip_text = TermDefs.TIPS.talk_across
	if not m.g.loc.begins_with("home_") and not C.is_player_building(m.g.loc):
		# Named for the place (Michael, Dec 21; playtest 35941, U5).
		var search_btn: Button = m._button(m.actions, "Search %s" % w.loc_name(m.g.loc), func(): m._run("search"))
		if GameDayNight.searched_scene(m.g, m.g.loc):   # (Michael, Dec 30)
			search_btn.disabled = true
			search_btn.tooltip_text = GameDayNight.ALREADY_SEARCHED % w.loc_name(m.g.loc)
	if m.g.loc == "town_hall":
		var th_open: bool = w.phase in [C.MORNING, C.AFTERNOON]
		var th_left: int = w.town_hall_uses_left
		var th_lbl: String = ("Check the Town Hall records (%d left)" % th_left) if th_open else "Check the Town Hall records (morning/afternoon only)"
		if th_left <= 0:
			th_lbl = "Check the Town Hall records (0 left)"
		var th_btn = m._button(m.actions, th_lbl, func(): m._run("records"))
		th_btn.disabled = (not th_open) or not w.town_hall_open_today()
		if th_btn.disabled:
			th_btn.tooltip_text = records_refusal(m)
	m._button(m.actions, "Wait", func(): m._run("wait"))
	hint(m, "You can still step to the other spot on this block (click it on the map).")

## Why the Town Hall's records can't be read now, or "": the one reason every records button gives
## (review of #1253: the map's shortcut gave the opening hours when today's visit was used).
static func records_refusal(m) -> String:
	var w = m.g.w
	if w.town_hall_uses_left > 0 and not w.town_hall_open_today():
		return m.TOWN_HALL_READ_TODAY
	if w.town_hall_uses_left <= 0 or not (w.phase in [C.MORNING, C.AFTERNOON]):
		return "The records are open mornings and afternoons, while visits are left."
	return ""

## The shortcut for a building picked on a zoomed block before committing to it (playtest 35941,
## U4): what you'd do there, and the commands that walk there and do it. {} when nothing is
## picked. The Town Hall's records, the tavern's gossip, a crime scene's search; elsewhere, going
## to the spot.
static func place_shortcut(m, loc: String) -> Dictionary:
	if loc == "" or m.g == null:
		return {}
	var w = m.g.w
	if w.scenes.has(loc):
		return {"label": "Search %s" % w.scenes[loc]["name"], "cmds": ["go " + loc, "search"],
			"disabled": GameDayNight.searched_scene(m.g, loc), "tip": GameDayNight.ALREADY_SEARCHED % w.scenes[loc]["name"] if GameDayNight.searched_scene(m.g, loc) else ""}
	match loc:
		"town_hall":
			var shut: String = records_refusal(m)
			return {"label": "Check the Town Hall records", "cmds": ["go town_hall", "records"], "disabled": shut != "", "tip": shut}
		"tavern":
			var evening: bool = w.phase == C.EVENING
			return {"label": "Listen to the gossip", "cmds": ["go tavern", "gossip"], "disabled": not evening,
				"tip": "" if evening else "The gossip is in the evening."}
	return {"label": "Go to %s" % w.loc_name(loc), "cmds": ["go " + loc]}

## The same for a person picked on the block you're looking at (Michael, Jan 2; playtest 11604): "Travel to <block> > Talk to <name>", or {}. Only for
## somebody you can make out there, or whose approach told you where they are, as with "Talk to" in the actions. It asks first, as that does.
static func person_shortcut(m, id: String, block: String) -> Dictionary:
	if id == "" or block == "" or m.g == null:
		return {}
	var n = m.g.w.by_id.get(id)
	if n == null or not n.alive or not m.g.can_see_ui(n) or preload("res://ui/talk_confirm.gd").destination_block(m.g, id) != block:
		return {}
	var busy: bool = str(n.busy_with) != ""
	return {"label": "Talk to %s" % n.name, "talk": id, "disabled": busy, "tip": TermDefs.TIPS.talk_busy if busy else TermDefs.TIPS.talk_chosen}

## The answers to an NPC's question (docs/design/npc_questions.md; game/game_questions.gd). Wording
## approved by Michael, Dec 17.
static func question_buttons(m, n, rq: Dictionary) -> void:
	var by: Dictionary = m.g.w.by_id
	var tid: String = str(rq.get("target", ""))
	var oid: String = str(rq.get("other", ""))
	match str(rq.get("answers", "")):
		"person":
			var title: String = "Your top suspect" if rq.get("q", "") == "suspect" else "Someone you're sure is good"
			var pb = m._button(m.actions, "Name someone…  ▸", func(): pass, C.npc_color(n.id))
			FreeTag.mark(pb)
			pb.pressed.connect(func(): Pickers.people(m, pb, title, func(id): m._run("answer " + id), func(_p): return ""))
		"yesno":
			var yes_lbl: String = "Yes, I'd vote to hang %s" % by[tid].name if rq.get("q", "") == "vote" else "Yes, I believe %s" % by[tid].name
			var no_lbl: String = "No, I wouldn't" if rq.get("q", "") == "vote" else "No, I doubt %s" % by[tid].name
			if rq.get("q", "") == "stock":
				# Taking stock of a hanging (Michael, Dec 17; wording approved the same day).
				yes_lbl = "Yes, %s was one of them" % by[tid].name
				no_lbl = "No, I think %s was innocent" % by[tid].name
			FreeTag.mark(m._button(m.actions, yes_lbl, func(): m._run("answer yes"), C.npc_color(tid)))
			FreeTag.mark(m._button(m.actions, no_lbl, func(): m._run("answer no")))
			FreeTag.mark(m._button(m.actions, "I'm not sure", func(): m._run("answer unsure")))
		"pair":
			FreeTag.mark(m._button(m.actions, "I believe %s" % by[tid].name, func(): m._run("answer " + tid), C.npc_color(tid)))
			FreeTag.mark(m._button(m.actions, "I believe %s" % by[oid].name, func(): m._run("answer " + oid), C.npc_color(oid)))
			FreeTag.mark(m._button(m.actions, "I can't say which", func(): m._run("answer neither")))
		"number":
			for k in range(int(rq.get("most", 0)) + 1):
				var lbl: String = "None of them" if k == 0 else ("%d of them" % k)
				FreeTag.mark(m._button(m.actions, lbl, func(): m._run("answer %d" % k), C.npc_color(n.id)))
			FreeTag.mark(m._button(m.actions, "I'm not sure", func(): m._run("answer unsure")))
		"card":
			for c in rq.get("cards", []):
				var num: int = int(c.n)
				FreeTag.mark(m._button(m.actions, "Tell them what your Lookout saw (#%d)" % num, func(): m._run("answer #%d" % num), C.npc_color(n.id)))
	FreeTag.mark(m._button(m.actions, "I'd rather not say", func(): m._run("decline")))


static func talk(m, w) -> void:
	var n = m.g.talk_with
	var end_request: bool = not m.g.pending_request.is_empty() and m.g.questions_left <= 0
	m.action_title.text = ("Talking with %s" % n.name) if end_request else ("Talking with %s · %d question%s left" % [n.name, m.g.questions_left, "" if m.g.questions_left == 1 else "s"])
	if not m.g.pending_request.is_empty():
		var rq: Dictionary = m.g.pending_request
		var sid: String = str(rq.get("suspect", ""))
		if rq["kind"] == "question":
			# While their question is open, only its answers and "rather not say" show: the
			# conversation's other options wait until you answer or decline (playtest 73956;
			# Michael, Dec 21).
			question_buttons(m, n, rq)
			return
		elif rq["kind"] == "lookout" and m.g.w.by_id.has(sid):
			# A Lookout on someone they suspect (Michael, Nov 29; wording approved).
			m._button(m.actions, LOOKOUT_AGREE % m.g.w.by_id[sid].name, func(): m._run("yes"), C.npc_color(sid))
			m._button(m.actions, LOOKOUT_DECLINE, func(): m._run("no"))
		else:
			var blk_lbl: String = C.block_name(str(rq.get("block", "")) if str(rq.get("block", "")) != "" else n.home_block)
			var vigil_ask: String = "Promise a lookout on %s (%s) tonight" % [m.g.w.by_id[sid].name, blk_lbl] if sid != "" and m.g.w.by_id.has(sid) else "Promise a lookout on %s tonight" % blk_lbl
			var ask: String = "Promise to keep it quiet" if rq["kind"] == "confidence" else (
				"Promise your ward on their door (%s)" % Pickers.ward_remaining(m) if rq.get("what", "") == "ward" else vigil_ask)
			FreeTag.mark(m._button(m.actions, ask, func(): m._run("yes"), C.npc_color(n.id)))
			FreeTag.mark(m._button(m.actions, "Say no", func(): m._run("no")))
		if not end_request:
			hint(m, "Anything else you do counts as no.")
	if end_request:
		return
	# Silenced: they can't answer, so no questions are offered (playtest 52102, seq 747); they
	# can still read a card, take an offer, and be left.
	if n.silenced:
		hint(m, "%s can't speak until tomorrow evening." % n.name)
	else:
		var gb = m._button(m.actions, "Ask about their readings…  ▸" if n.max_tier >= 3 or n.claim_public else "Ask about %s's gift…  ▸" % n.name, func(): pass)
		gb.pressed.connect(func(): Pickers.ask_gift(m, gb))
	var ob = m._button(m.actions, "Offer…  ▸", func(): pass)
	ob.pressed.connect(func(): Pickers.offer(m, ob))
	# An apology is owed: the Offer menu holds it, so mark the way in (Michael, Dec 18).
	if not Mind.open_grievances(n).is_empty():
		OptionBadge.mark(ob)
	if not n.silenced:
		var wb = m._button(m.actions, "Ask where they were and who they saw…  ▸", func(): pass)
		wb.pressed.connect(func(): Pickers.ask_when(m, wb))
		var ab = m._button(m.actions, "Ask about others…  ▸", func(): pass)
		ab.pressed.connect(func(): Pickers.ask_about(m, ab))
	var asks: Dictionary = {"seer": "check", "registrar": "check", "warden": "guard", "nightwatch": "watch"}
	if not n.silenced and (n.max_tier >= 3 or n.claim_public) and asks.has(n.claimed_role) and w.phase != C.NIGHT:
		var rb = m._button(m.actions, "Ask them to use their gift tonight…  ▸", func(): pass)
		rb.pressed.connect(func(): Pickers.gift_request(m, rb, n.claimed_role, asks[n.claimed_role]))
		OptionBadge.mark(rb)  # only there once their gift is in the open (Michael, Dec 18)
	for k in ([] if n.silenced else n.hints):
		if w.by_id[k].alive:
			# They hinted at a private reason at the meeting: ask them for it.
			# Only there after their hint at the meeting (Michael, Dec 18: mark contextual options).
			OptionBadge.mark(m._button(m.actions, "Ask why they suspect %s" % w.by_id[k].name, func(): m._run("ask why"), C.npc_color(k)))
			break
	m._button(m.actions, "Present a card…", func(): Pickers.card(m, "Present a card to %s" % n.name,
		func(c): return Pickers.reacts_to(n, c),
		func(num): m._run("present %d" % num), false,
		# In a talk too, the note and the Workshop button when no case is about them (playtest 35941, U10).
		NO_CASE_NOTE % n.name if GameMeeting.nomination_cases(m.g, n.id).is_empty() else "", true))
	m._button(m.actions, "Leave", func(): m._run("bye"))

static func hint(m, t: String) -> void:
	if m.actions == m.conversation_view.controls:
		m.conversation_view.set_action_hint(t)
		return
	var l = Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", Color(0.65, 0.65, 0.7))
	m.actions.add_child(l)


## Present on a nomination: always the picker, live even with no case filed (Michael, Dec 9, replacing the Workshop
## shortcut of Nov 22: nothing could be presented from there; playtest 73881, note 1).
static func _present_on_nominee(m, nominee: String) -> void:
	var nm_name: String = m.g.w.by_id[nominee].name
	var none: bool = GameMeeting.nomination_cases(m.g, nominee).is_empty()
	var put = m._button(m.actions, "Present a case about them…", settled(m, func():
		Pickers.card(m, "Present a case about %s" % nm_name,
			func(c): return GameMeeting.nomination_case_rejection(m.g, c, nominee) == "", func(num): m._run("case %d" % num), false,
			NO_CASE_NOTE % nm_name if GameMeeting.nomination_cases(m.g, nominee).is_empty() else "", true)))
	if m.g.statement_used:
		put.disabled = true
		put.tooltip_text = "You've already put a case on this nomination."
	else:
		put.tooltip_text = "Put one filed case about them to the town before the vote. It doesn't use your Present." if not none else NO_CASE_NOTE % nm_name

## `cb`, unless the vote row was built under VOTE_SETTLE_MS ago: a click queued before the row was
## rebuilt can't land on a vote, on Clemency (playtest 58715) or on Proceed (playtest 70821).
static func settled(m, cb: Callable) -> Callable:
	return func():
		if Time.get_ticks_msec() - int(m._vote_row_built_ms) < VOTE_SETTLE_MS:
			return
		cb.call()
