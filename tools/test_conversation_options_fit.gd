## A conversation's options stay inside its panel at the Steam Deck's size, at every UI scale (Michael, Dec 24: the longest
## option pushed the others off the edge at the default 125%), with the usual options and with the most one can offer.
##   godot --headless --path . --script res://tools/test_conversation_options_fit.gd
extends SceneTree
const View = preload("res://ui/day_conversation_view.gd")
const FreeTag = preload("res://ui/free_tag.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _options(m) -> Array:
	return m.conversation_view.controls.get_children().filter(func(c): return c is Button)

func _inside(m, what: String) -> void:
	await _frames(6)
	var v = m.conversation_view
	var edge: float = v.get_global_rect().end.x
	var out: Array = _options(m).filter(func(b): return b.get_global_rect().end.x > edge + 0.5)
	check(_options(m).size() >= 2 and out.is_empty(), "%s: all %d options inside the panel%s" % [what, _options(m).size(), "" if out.is_empty() else ", but not " + str(out.map(func(b): return b.text))])
	check(v.paper.get_global_rect().end.y <= v.options_scroll.get_global_rect().position.y and v.paper.size.y >= v.size.y * 0.35, "%s: below the paper, which keeps its share" % what)

## Many of the panel heights a dragged window edge might stop at, not only the Deck's: the options once flickered between two
## heights for good and crashed the game (Claude-Bailiff on #1434). The view alone, with copies of the game's own options,
## at the panel widths a 1280 window gives at 150% and 100%.
func _sweep(mixes: Dictionary, theme: Theme) -> void:
	var holder := Control.new()
	holder.theme = theme
	holder.size = Vector2(974, 721)
	root.add_child(holder)
	var v = View.new()
	holder.add_child(v)
	for mix in mixes:
		for b in v.controls.get_children():
			b.free()
		for b in mixes[mix]:
			v.controls.add_child(b)
		for wide in [500, 974]:
			var unsettled: Array = []
			var needless: Array = []
			var past: Array = []
			# Nine at a time: the crash took a jump about that big (from 560 to 569 tall, at 500 wide); smaller steps missed it.
			for h in range(380, 1010, 9 if wide == 500 else 18):
				holder.size = Vector2(wide, h)
				await _frames(1)
				var scroll: ScrollContainer = v.options_scroll
				var at: Rect2 = scroll.get_global_rect()
				await _frames(1)
				if scroll.get_global_rect() != at:
					unsettled.append(h)
				if scroll.get_v_scroll_bar().visible and v.size.y * v.OPTIONS_SHARE_MOST > scroll.size.y + 1.0:
					needless.append(h)
				if v.controls.get_children().any(func(b): return b.get_global_rect().end.x > float(wide) + 0.5):
					past.append(h)
			check(unsettled.is_empty() and needless.is_empty() and past.is_empty(), "a panel %d wide, 380 to 1000 tall, %s: settled, no needless scrollbar, nothing past the edge (unsettled %s, needless %s, past %s)" % [wide, mix, unsettled, needless, past])
	holder.queue_free()

func _copies(m) -> Array:
	return _options(m).map(func(b): return b.duplicate())

func _run() -> void:
	root.size = Vector2i(1280, 800)
	var m = load("res://ui/main.tscn").instantiate()
	m.reduced_motion = true
	root.add_child(m)
	await _frames(6)
	m.title_screen.hide()
	m.seed_box.value = 3   # any case will do: only the options' words and widths matter
	m._new_case()
	await _frames(4)
	if m.g.state == "approach":
		m._run("decline")
	# Drawn aside where they are: whoever isn't at home and will talk.
	for n in m.g.w.living():
		if m.g.state == "talk" or n.at_home():
			continue
		m._run("go " + str(n.loc))
		m.finish_streaming()
		m._run("talk " + n.id)
	check(m.g.state == "talk", "a conversation")
	if m.g.state != "talk":
		_done()
		return
	var n = m.g.talk_with
	var other: String = m.g.w.living().filter(func(p): return p != n)[0].id
	var mixes := {}
	for scale in [1.0, 1.25, 1.5]:
		# Taller, then shorter, with the scale changing at once: a wrapped option once kept its old width here.
		m.g.pending_request = {}
		n.claim_public = false
		n.claimed_role = ""
		n.max_tier = 0
		n.hints = {}
		root.content_scale_factor = 1.0
		root.size = Vector2i(1280, 1080)
		m.refresh_actions()
		await _frames(4)
		root.size = Vector2i(1280, 720)
		root.content_scale_factor = scale
		await _inside(m, "%d%% on a 720 screen, the options" % roundi(scale * 100))
		root.size = Vector2i(1280, 800)
		var at: String = "%d%%" % roundi(scale * 100)
		m.g.pending_request = {}
		n.claim_public = false
		n.claimed_role = ""
		n.max_tier = 0
		n.hints = {}
		m.refresh_actions()
		await _inside(m, "%s, the usual options" % at)
		if scale == 1.0:
			mixes["the usual options"] = _copies(m)
		var v = m.conversation_view
		if scale <= 1.25:
			check(_options(m)[-1].get_global_rect().end.y <= v.options_scroll.get_global_rect().end.y + 0.5, "%s: Leave shows without scrolling" % at)
		# Set by hand: the most a talk offers at once, a gift in the open that can be used tonight, and a hint owed.
		n.claim_public = true
		n.claimed_role = "registrar"
		n.max_tier = 4
		n.hints = {other: true}
		m.refresh_actions()
		await _inside(m, "%s, the most options" % at)
		if scale == 1.0:
			mixes["the most options"] = _copies(m)
		m.g.pending_request = {"kind": "favour", "what": "ward"}
		m.refresh_actions()
		await _inside(m, "%s, a promise asked for" % at)
		if scale == 1.0:
			mixes["a promise asked for"] = _copies(m)
		var promise: Button = _options(m)[0]
		if promise.autowrap_mode != TextServer.AUTOWRAP_OFF:
			var tag: Control = promise.get_node(FreeTag.NAME)
			check(promise.get_theme_stylebox("normal").get_margin(SIDE_RIGHT) >= tag.size.x, "%s: its wrapped words stop short of the free tag" % at)
	root.content_scale_factor = 1.0
	m.g.pending_request = {}
	n.claim_public = false
	n.max_tier = 0
	n.hints = {}
	m.refresh_actions()
	await _frames(6)
	var wide: Array = _options(m)
	check(wide.any(func(b): return b.autowrap_mode == TextServer.AUTOWRAP_OFF), "with room again, options go back to one line")
	var theme: Theme = m.theme
	root.remove_child(m)
	m.queue_free()
	await _sweep(mixes, theme)
	_done()

func _done() -> void:
	print("Conversation options fit: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
