## Presenting a card to one person, with no choosing how they take it (Michael, Dec 29; playtest 97629): what the picker offers always
## has something to say to them, and a card shown as the answer to their question is taken as one. And the confirmation windows' frame.
##   godot --headless --path . --script res://tools/test_present_card.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const GB = preload("res://game/game_board.gd")
const GP = preload("res://game/game_presentation.gd")
const Pickers = preload("res://ui/main_pickers.gd")
const UITheme = preload("res://ui/theme.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var found: Dictionary = Seeds.search(2, func(g):
		var n: Array = g.w.living_good().filter(func(x): return not x.silenced)
		var dead: Array = g.w.npcs.filter(func(x): return not x.alive and x.death_cause == "demon")
		return {"n": n[0].id, "dead": dead[0].id} if g.w.minion() != null and g.w.minion().alive and n.size() >= 2 and not dead.is_empty() else {})
	check(not found.is_empty(), "a town on day 2 with somebody murdered (setup only)")
	if not found.is_empty():
		var g = _game(found)
		_offered(g, found)
		_answered(g, found)
	_frames()
	print("Present a card: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _game(found: Dictionary):
	return Seeds.play_to_meeting(int(found.seed), 2)

func _offered(g, found: Dictionary) -> void:
	var n = g.w.by_id[found.n]
	var m = g.w.minion()
	# Two claims to one gift: its holder's, and the Minion's bluff of it.
	Seeds.inject_claim(n, n.role)
	Seeds.inject_claim(m, n.role)
	var num: int = GB.add_card(g, {"kind": "claim", "subject": [m.id], "role": n.role, "source": m.id, "day": 2, "phase": C.EVENING, "text": "%s publicly claims to be the %s." % [m.name, C.role_name(n.role)]})
	check(Pickers.reacts_to(n, g.board[num - 1]), "a rival's claim to their gift is offered for them")
	check(GP._route_present(g, n, "#%d" % num).get("verb", "") == "press", "and it's put to them: %s" % str(GP._route_present(g, n, "#%d" % num)))
	# The same claim from someone who won't say whose it is, as sim/social_approaches.gd passes it on: there's nobody to answer.
	var anon: int = GB.add_card(g, {"kind": "claim", "subject": [], "role": n.role, "source": "rumour", "anonymous": true, "via": m.id, "day": 2, "phase": C.EVENING, "text": "Via %s: someone privately claims to be the %s." % [m.name, C.role_name(n.role)]})
	check(not Pickers.reacts_to(n, g.board[anon - 1]), "a claim with no name to it isn't offered")
	check(GP._route_present(g, n, "#%d" % anon).get("verb", "") == "", "nor put to them")
	g.state = "talk"
	g.talk_with = n
	g.questions_left = 3
	for cmd in ["press %d", "present %d against " + n.id]:
		var refused: String = str(g.command(cmd % anon))
		check("without a named source" in refused and g.questions_left == 3, "and typed, '%s' says why, at no cost: %s" % [cmd, refused])
	# Everything the picker would offer anyone, off the whole board of a played town.
	var offered: int = 0
	var flat: Array = []
	for who in g.w.living():
		for c in g.board:
			if not c.get("deleted", false) and str(c.kind) != "ward" and Pickers.reacts_to(who, c):
				offered += 1
				if GP._route_present(g, who, "#%d" % int(c.n)).get("verb", "") == "":
					flat.append([who.id, c.n, c.kind])
	check(offered > 0 and flat.is_empty(), "none of the %d cards the picker offers falls flat %s" % [offered, str(flat)])

func _answered(g, found: Dictionary) -> void:
	var n = g.w.by_id[found.n]
	var dead = g.w.by_id[found.dead]
	# The player's Lookout, which saw only somebody who's dead now.
	var num: int = GB.add_card(g, {"kind": "sighting", "vigil": true, "source": "player", "subject": [dead.id], "day": 1, "phase": C.NIGHT, "block": dead.home_block, "text": "You saw %s leave home." % dead.name})
	g.state = "talk"
	g.talk_with = n
	g.questions_left = 3
	g.pending_request = {"kind": "question", "q": "seen", "answers": "card", "target": "", "cards": [{"n": num, "text": ""}]}
	var said: String = str(g.command("answer #%d" % num))
	var voice: Dictionary = preload("res://sim/dialogue_voices.gd").VOICES[n.id]
	check(voice.question_reply_killed.format({"name": dead.name}) in said, "a Lookout that saw only whoever was killed that night gets its own answer: %s" % said)
	check(g.questions_left == 3, "and costs no question")
	# One that saw nobody.
	var empty: int = GB.add_card(g, {"kind": "vigil", "source": "player", "subject": [], "day": 1, "phase": C.NIGHT, "block": dead.home_block, "text": "Your Lookout saw nobody."})
	g.pending_request = {"kind": "question", "q": "seen", "answers": "card", "target": "", "cards": [{"n": empty, "text": ""}]}
	var nobody: String = str(g.command("answer #%d" % empty))
	check(voice.question_reply_neutral in nobody, "one that saw nobody gets the short answer: %s" % nobody)
	var again: String = str(g.command("present %d" % num))
	check("trying to prove" in again, "typed with nothing asked, it still says it proves nothing")

func _frames() -> void:
	var th: Theme = UITheme.make(null)
	for what in ["embedded_border", "embedded_unfocused_border"]:
		var sb = th.get_stylebox(what, "AcceptDialog") if th.has_stylebox(what, "AcceptDialog") else null
		check(sb is StyleBoxFlat and sb.border_width_left > 0 and sb.border_color == UITheme.color("border"), "a confirmation window has its gold edge (%s)" % what)
	check(th.has_stylebox("panel", "AcceptDialog"), "and the game's own ground, not the engine's grey")
