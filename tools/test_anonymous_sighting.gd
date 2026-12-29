## An unnamed night sighting, or daytime meeting (Michael, Nov 28: passing information on hides its source). When
## an NPC tells the player "someone saw X on the Docks last night" without naming the witness,
## the card is the teller's account:
## - the fact keeps who told it, never who saw it;
## - the Workshop weighs it as the teller's testimony at relay weight, without placing the
##   teller there;
## - the board draws it as "someone told you", not as the player's own sighting;
## - a case on it is ready (how it compares with a named witness's is Lantern's to settle).
##   godot --headless --path . --script res://tools/test_anonymous_sighting.gd
extends SceneTree
const Game = preload("res://game/game.gd")
const GameBoard = preload("res://game/game_board.gd")
const CardModel = preload("res://game/card_model.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const C = preload("res://sim/content.gd")
const Activity = preload("res://workshop/live_activity.gd")
const Mind = preload("res://sim/mind.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Shared = preload("res://workshop/shared_ledger.gd")
const DayPresence = preload("res://workshop/day_presence.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: " + label)

func _init() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(1, 10)
	g.w.day = 2
	# The cast by what the checks need, not by seat: good townsfolk without a burden, and no
	# Night Watch (a sighting a watcher passes on reads as its own watch).
	var goods: Array = g.w.living_good().filter(func(n): return n.secret_mod == "" and n.role != "nightwatch")
	var subject = goods[0]
	var teller = goods[1]
	var witness = goods[2]
	var block: String = "docks" if subject.home_block != "docks" else "market"
	var anon_n: int = GameBoard.add_card(g, {"kind": "sighting", "subject": [subject.id], "block": block, "source": "", "via": teller.id, "anonymous": true,
		"day": 1, "phase": C.NIGHT, "text": "%s says someone saw %s on the %s on night 1." % [teller.name, subject.name, block]})
	var anon: Dictionary = g.board[anon_n - 1]
	var norm: Dictionary = Evidence.normalize_card(anon)
	check(str(norm.content.get("source", "x")) == "" and norm.content.get("anonymous", false) and str(norm.content.get("teller", "")) == teller.id,
		"the fact keeps the teller and no witness (%s)" % str(norm.content))
	# The board: someone told you, not your own sighting.
	var marks: Array = CardModel.place_markers(anon)
	check(not marks.is_empty() and marks.all(func(m): return str(m.get("mark", "")) == "hollow"), "the board draws it as told to you (%s)" % str(marks.map(func(m): return m.get("mark", ""))))
	# The Workshop: the teller's testimony, at relay weight.
	var view: Dictionary = Live.view(g)
	var model = CanvasModel.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var p_anon: String = model.add_premise(subject.id, "evil", Vector2(400, 40))
	_link(model, view, p_anon, anon.text)
	var value_anon: Dictionary = model.compile(p_anon)
	var r_anon: Dictionary = Live.test_juror(g, value_anon)
	check(r_anon.get("ready", false), "a case on the unnamed sighting is ready (%s)" % str(r_anon.get("issues", [])))
	var told: Dictionary = {}
	for e in Live.view(g).get("cards", []):
		if str(e.get("text", "")) == anon.text:
			told = e
	check(not told.is_empty() and str(told.get("source", "")) == teller.id and told.get("testimony_only", false), "the Workshop card is the teller's testimony (%s)" % str({"source": told.get("source", ""), "testimony_only": told.get("testimony_only", false)}))
	check(not told.get("private_relay", false) and is_equal_approx(float(told.get("hearing_weight", 1.0)), C.RELAY_WEIGHT), "told at the meeting, it's heard at relay weight, not as a private relay (%s)" % str(told.get("hearing_weight", "none")))
	# Passed on in private (hearing: "private"): the ledger's private hearsay weight stands,
	# so the card is marked a private relay (Lantern's listener skips its relay discount).
	# A different block from the meeting's sighting: the same person, place and night would be
	# one observation, merged with it.
	var block2: String = "hill" if block != "hill" and subject.home_block != "hill" else "square"
	var priv_n: int = GameBoard.add_card(g, {"kind": "sighting", "subject": [subject.id], "block": block2, "source": "", "via": teller.id, "anonymous": true, "hearing": "private",
		"day": 1, "phase": C.NIGHT, "text": "%s tells you privately someone saw %s on the %s on night 1." % [teller.name, subject.name, block2]})
	var priv_read_n: int = GameBoard.add_card(g, {"kind": "info", "role": "seer", "source": witness.id, "via": teller.id, "anonymous": true, "hearing": "private",
		"day": 1, "phase": C.NIGHT, "data": {"pair": [subject.id, witness.id], "yes": true}, "text": "%s tells you privately that someone's Seer saw the Demon in %s or %s." % [teller.name, subject.name, witness.name]})
	var pv: Dictionary = Live.view(g)
	var p_sight: Dictionary = {}
	var p_read: Dictionary = {}
	for e in pv.get("cards", []):
		if str(e.get("text", "")) == g.board[priv_n - 1].text:
			p_sight = e
		if str(e.get("text", "")) == g.board[priv_read_n - 1].text:
			p_read = e
	check(p_sight.get("private_relay", false) and not p_sight.has("hearing_weight"), "a sighting passed on in private is a private relay, with no relay weight of its own (%s)" % str(p_sight.keys()))
	check(p_read.get("private_relay", false) and str(p_read.get("source", "")) == teller.id, "and so is a reading passed on in private, told by the teller (%s)" % str({"source": p_read.get("source", ""), "private_relay": p_read.get("private_relay", false)}))
	# A daytime meeting passed on unnamed ("X told me they saw A and B talking at the well";
	# Beadle's "ask about"): the same treatment.
	var other = goods[3]
	var convo_n: int = GameBoard.add_card(g, {"kind": "conversation", "subject": [subject.id, other.id], "block": block, "loc": "", "source": witness.id, "via": teller.id, "anonymous": true,
		"day": 1, "phase": C.AFTERNOON, "text": "%s says someone saw %s and %s talking on the %s on day 1." % [teller.name, subject.name, other.name, block]})
	var convo: Dictionary = g.board[convo_n - 1]
	var cnorm: Dictionary = Evidence.normalize_card(convo)
	check(str(cnorm.content.get("source", "x")) == "" and str(cnorm.content.get("teller", "")) == teller.id, "an unnamed meeting keeps the teller and no witness (%s)" % str(cnorm.content))
	check(CardModel.place_markers(convo).all(func(m): return str(m.get("mark", "")) == "hollow"), "and is drawn as told to you, not as a meeting you saw")
	var c_card: Dictionary = {}
	for e in Live.view(g).get("cards", []):
		if str(e.get("text", "")) == convo.text:
			c_card = e
	check(not c_card.is_empty() and str(c_card.get("source", "")) == teller.id and c_card.get("testimony_only", false), "the Workshop card is the teller's testimony (%s)" % str({"source": c_card.get("source", ""), "testimony_only": c_card.get("testimony_only", false)}))
	# An unnamed meeting seen in the evening is an evening card for DayPresence (retired from
	# night movement), softened by relay weight (Codex on #602).
	var eve_n: int = GameBoard.add_card(g, {"kind": "conversation", "subject": [subject.id, other.id], "block": block, "loc": "", "source": witness.id, "via": teller.id, "anonymous": true,
		"day": 1, "phase": C.EVENING, "text": "%s says someone saw %s and %s talking on the %s on the first evening." % [teller.name, subject.name, other.name, block]})
	var e_card: Dictionary = {}
	for e in Live.view(g).get("cards", []):
		if str(e.get("text", "")) == g.board[eve_n - 1].text:
			e_card = e
	check(str(e_card.get("kind", "")) == "evening" and is_equal_approx(float(e_card.get("hearing_weight", 1.0)), C.RELAY_WEIGHT), "an unnamed evening meeting is an evening card heard at relay weight (%s)" % str({"kind": e_card.get("kind", ""), "hearing_weight": e_card.get("hearing_weight", "none")}))
	# Through the movement kernel: the subject's column with the evening card alone is its
	# column with nothing at all.
	var mv: Dictionary = Live.view(g)
	var sp: Dictionary = mv.people.filter(func(p): return str(p.id) == subject.id)[0]
	var lk: float = Activity._likelihood(mv, [e_card], sp, "good") / maxf(Activity._likelihood(mv, [], sp, "good"), 1e-300)
	check(is_equal_approx(lk, 1.0), "evening cards are retired from night movement (x%.2f)" % lk)
	var eve_share_at = func(card: Dictionary) -> float:
		var uniform := PackedFloat64Array()
		uniform.resize(DayPresence.SLOTS)
		uniform.fill(1.0 / DayPresence.SLOTS)
		var key: String = "1:%d" % DayPresence.phase_index("evening")
		var out: Dictionary = {subject.id: {key: uniform}}
		DayPresence._apply_evidence({}, [card], out)
		var t: float = 0.0
		for i in range(DayPresence.HOME):
			if DayPresence.place_block(i) == block:
				t += out[subject.id][key][i]
		return t
	var e_full: Dictionary = e_card.duplicate(true)
	e_full.erase("hearing_weight")
	check(eve_share_at.call(e_card) < eve_share_at.call(e_full) - 1e-6, "and moves DayPresence evening table less at relay weight (%.3f vs %.3f)" % [eve_share_at.call(e_card), eve_share_at.call(e_full)])
	# The same sighting from a named witness, on a fresh deal, counts for more.
	var g2 = Game.new()
	g2.log_dir = "user://test_logs"
	g2.new_case(1, 10)
	g2.w.day = 2
	var named_n: int = GameBoard.add_card(g2, {"kind": "sighting", "subject": [subject.id], "block": block, "source": witness.id,
		"day": 1, "phase": C.NIGHT, "text": "Night 1: %s saw %s on the %s." % [witness.name, subject.name, block]})
	var view2: Dictionary = Live.view(g2)
	var model2 = CanvasModel.new(view2)
	model2.contradiction_links = true
	model2.marked_answers = false
	var p_named: String = model2.add_premise(subject.id, "evil", Vector2(400, 40))
	_link(model2, view2, p_named, g2.board[named_n - 1].text)
	var r_named: Dictionary = Live.test_juror(g2, model2.compile(p_named))
	print("unnamed x%.3f, named x%.3f" % [float(r_anon.get("lr", 0.0)), float(r_named.get("lr", 0.0))])
	# How the two compare is Lantern's to settle (asked Nov 28): a named witness's sighting also
	# places the witness out that night, which weakens it, and an unnamed one places no one. This
	# only checks both are weighed.
	check(r_named.get("ready", false) and float(r_anon.get("lr", 0.0)) > 0.0 and float(r_named.get("lr", 0.0)) > 0.0, "both the named and the unnamed sighting are weighed (x%.3f, x%.3f)" % [float(r_anon.get("lr", 0.0)), float(r_named.get("lr", 0.0))])
	# A Night Watch account passed on in private, heard by an NPC: the movement model reads its
	# hearing weight, so the ledger's hearsay weight has to reach it (Codex on #602). It used to
	# count as certain.
	var listener = goods[4]
	var nw_card: Dictionary = {"kind": "info", "role": "nightwatch", "source": witness.id, "via": teller.id, "anonymous": true, "hearing": "private",
		"day": 1, "phase": C.NIGHT, "data": {"who": subject.id, "out": true, "block": block}, "text": "NWPRIVATE"}
	var nw_receipt: Dictionary = Evidence.normalize_card(nw_card)
	Mind.ledger_hear(g.w, listener, "heard:" + nw_receipt.id, [], 0.4, [teller.id, 1, "report"],
		{"kind": "tell", "workshop_card": nw_receipt, "workshop_teller": teller.id, "workshop_origin": teller.id, "workshop_public": false})
	var plan: Dictionary = Shared.prepare(Bridge.capture(g, [], listener.id, "private", listener), {}, listener.ledger, {})
	var nw_got: Dictionary = {}
	for c in plan.get("prepared", {}).get("view", {}).get("cards", []):
		if str(c.get("text", "")) == "NWPRIVATE":
			nw_got = c
	check(str(nw_got.get("kind", "")) == "sighting" and nw_got.get("private_relay", false) and float(nw_got.get("hearing_weight", 1.0)) <= 0.4 + 1e-6,
		"a Night Watch account passed on in private and heard at 0.4 moves whereabouts at most that much (%s)" % str({"kind": nw_got.get("kind", ""), "hearing_weight": nw_got.get("hearing_weight", "none")}))
	# Doubt about the relayer's own gift that night says nothing of someone else's sighting
	# (Lantern, Nov 28): the doubt pass leaves both forms' hearing weight alone.
	# A block none of the subject's other night-1 sightings used (the same person, place and
	# night would merge into one observation) and not their home.
	var free_block: String = ["market", "hill", "square", "docks"].filter(func(b): return b != block and b != block2 and b != subject.home_block)[0]
	var told_n: int = GameBoard.add_card(g, {"kind": "sighting", "subject": [subject.id], "block": free_block, "source": "", "via": teller.id, "anonymous": true,
		"day": 1, "phase": C.NIGHT, "text": "NWMEETING"})
	Mind.ledger_hear(g.w, listener, "heard:" + Evidence.normalize_card(g.board[told_n - 1]).id, [], 1.0, [teller.id, 1, "report"],
		{"kind": "tell", "workshop_card": Evidence.normalize_card(g.board[told_n - 1]), "workshop_teller": teller.id, "workshop_origin": teller.id, "workshop_public": true})
	var plan2: Dictionary = Shared.prepare(Bridge.capture(g, [], listener.id, "private", listener), {}, listener.ledger, {})
	var doubt: Dictionary = {"%s:1" % teller.id: 0.9, "%s:*" % teller.id: 0.9}
	# Gift doubt is honest-error doubt (derive's "honest" map carries it too); only doubt of
	# the relayer's honesty reaches its accounts (#607).
	var adjusted: Dictionary = Shared._doubt_adjusted(plan2, {}, doubt, doubt, doubt)
	var before_hw: Dictionary = {}
	var after_hw: Dictionary = {}
	for c in plan2.prepared.view.cards:
		if str(c.get("text", "")) in ["NWPRIVATE", "NWMEETING"]:
			before_hw[c.text] = float(c.get("hearing_weight", 1.0))
	for c in adjusted.view.cards:
		if str(c.get("text", "")) in ["NWPRIVATE", "NWMEETING"]:
			after_hw[c.text] = float(c.get("hearing_weight", 1.0))
	check(is_equal_approx(float(before_hw.get("NWMEETING", -1.0)), C.RELAY_WEIGHT), "an unnamed sighting heard at the meeting at full weight still counts only at relay weight (%s)" % str(before_hw.get("NWMEETING", "none")))
	check(before_hw.size() == 2 and before_hw.keys().all(func(k): return is_equal_approx(before_hw[k], float(after_hw.get(k, -1.0)))),
		"doubt of the relayer's own gift leaves both forms' hearing weight alone (%s -> %s)" % [str(before_hw), str(after_hw)])
	# An unnamed evening meeting passed on in private, heard at 0.4: the movement model weighs
	# it by its hearing weight, so the ledger's has to reach it (Codex on #602).
	var em_card: Dictionary = {"kind": "conversation", "subject": [subject.id, other.id], "block": block, "loc": "", "source": "", "via": teller.id, "anonymous": true, "hearing": "private",
		"day": 1, "phase": C.EVENING, "text": "EMPRIVATE"}
	var em_receipt: Dictionary = Evidence.normalize_card(em_card)
	Mind.ledger_hear(g.w, listener, "heard:" + em_receipt.id, [], 0.4, [teller.id, 1, "report"],
		{"kind": "tell", "workshop_card": em_receipt, "workshop_teller": teller.id, "workshop_origin": teller.id, "workshop_public": false})
	var plan3: Dictionary = Shared.prepare(Bridge.capture(g, [], listener.id, "private", listener), {}, listener.ledger, {})
	var em_got: Dictionary = {}
	for c in plan3.get("prepared", {}).get("view", {}).get("cards", []):
		if str(c.get("text", "")) == "EMPRIVATE":
			em_got = c
	check(str(em_got.get("kind", "")) == "evening" and float(em_got.get("hearing_weight", 1.0)) <= 0.4 + 1e-6,
		"an unnamed evening meeting passed on in private and heard at 0.4 counts at most that much (%s)" % str({"kind": em_got.get("kind", ""), "hearing_weight": em_got.get("hearing_weight", "none")}))
	# Trusted as far as its teller is (Codex on #602): the witness is hidden, the teller isn't.
	var rt: Dictionary = Shared._card_route_trust(em_receipt, {}, ["learned"], {}, listener.id, {teller.id: 0.1}, 0.5)
	check(is_equal_approx(float(rt.trust), 0.1), "an unnamed account is trusted as far as its teller (%.2f)" % float(rt.trust))
	# By day, an unnamed account is an ordinary daytime sighting, softened by its hearing weight
	# (Codex on #602): at relay weight, it moves the day table less than one heard in full.
	var day_card: Dictionary = {}
	for e in Live.view(g).get("cards", []):
		if str(e.get("text", "")) == convo.text:
			day_card = e
	var share_at = func(card: Dictionary) -> float:
		var uniform := PackedFloat64Array()
		uniform.resize(DayPresence.SLOTS)
		uniform.fill(1.0 / DayPresence.SLOTS)
		var key: String = "1:%d" % DayPresence.phase_index("afternoon")
		var out: Dictionary = {subject.id: {key: uniform}}
		DayPresence._apply_evidence({}, [card], out)
		var t: float = 0.0
		for i in range(DayPresence.HOME):
			if DayPresence.place_block(i) == block:
				t += out[subject.id][key][i]
		return t
	var full: Dictionary = day_card.duplicate(true)
	full.erase("hearing_weight")
	var at_relay: float = share_at.call(day_card)
	var at_full: float = share_at.call(full)
	check(str(day_card.get("kind", "")) == "location" and at_relay < at_full - 1e-6 and at_relay > 2.0 / DayPresence.SLOTS - 1e-6,
		"an unnamed daytime meeting moves the day table less at relay weight (%.3f) than in full (%.3f)" % [at_relay, at_full])
	# The Hexer factor reads the day table, so its cache must tell an unnamed daytime account
	# heard at relay weight from one heard in full (Codex on #602).
	var hv: Dictionary = Live.view(g)
	hv["declared_demon_type"] = "hexer"
	var night_obs: Array = hv.get("cards", []).filter(func(c): return str(c.get("kind", "")) == "sighting")
	LiveActivity.cache.clear()
	LiveActivity.factors(hv, night_obs + [day_card], {})
	LiveActivity.factors(hv, night_obs + [full], {})
	check(not night_obs.is_empty() and LiveActivity.cache.size() == 2, "the movement cache tells an unnamed daytime account at relay weight from one in full (%d entries)" % LiveActivity.cache.size())
	print("Anonymous sighting: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _link(model, view: Dictionary, premise: String, text: String) -> void:
	for id in model.nodes:
		var nd = model.nodes[id]
		if nd.kind == "evidence":
			for c in view.cards:
				if c.id == nd.card and str(c.get("text", "")) == text:
					model.connect_cards(id, premise)
