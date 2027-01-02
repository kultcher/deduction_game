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
const Questions = preload("res://sim/npc_questions.gd")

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
		_who_was_out(g, found)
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
	# With no gift claimed by anybody there; what they say to those claimed is in _who_was_out.
	var claims: Array = g.w.public_claims.duplicate()
	g.w.public_claims.clear()
	var nobody: String = str(g.command("answer #%d" % empty))
	g.w.public_claims.assign(claims)
	check(voice.question_reply_neutral in nobody, "one that saw nobody gets the short answer: %s" % nobody)
	var again: String = str(g.command("present %d" % num))
	check("trying to prove" in again, "typed with nothing asked, it still says it proves nothing")

## A Lookout that saw people go out, shown to answer "Did you see anyone?": they say what they make of one of them, by what that person has told the
## town, and never "your pieces" or "you make your case" (Michael, Jan 1; playtest 54238). Who was seen is put on the card by hand.
func _who_was_out(g, found: Dictionary) -> void:
	var n = g.w.by_id[found.n]
	var voice: Dictionary = preload("res://sim/dialogue_voices.gd").VOICES[n.id]
	g.w.public_claims.clear()
	var seen: Array = g.w.living().filter(func(x): return x != n and x.secret_mod != "unrequited").slice(0, 3)
	check(seen.size() == 3, "three others living to be seen")
	if seen.size() < 3:
		return
	var tell := func(x, role: String) -> void:
		# What a claim would explain is the same whether or not it's true, so each says what the case needs.
		preload("res://tools/fixture_seeds.gd").inject_claim(x, role, role != "", "the reply goes by what's claimed, true or not")
		g.w.public_claims = g.w.public_claims.filter(func(c): return c.who != x.id)
		if role != "":
			g.w.public_claims.append({"day": 1, "who": x.id, "role": role})
	var day: int = 0
	var show := func(who: Array) -> String:
		day += 1
		var num: int = GB.add_card(g, {"kind": "sighting", "vigil": true, "source": "player", "subject": who.map(func(x): return x.id), "day": 1, "phase": C.NIGHT, "block": "docks", "text": "Lookout %d: you saw %s leave home." % [g.board.size(), str(who.map(func(x): return x.name))]})
		g.state = "talk"
		g.talk_with = n
		g.questions_left = 3
		g.pending_request = {"kind": "question", "q": "seen", "answers": "card", "target": "", "cards": [{"n": num, "text": ""}]}
		return str(g.command("answer #%d" % num))
	var line := func(kind: String, x, role: String = "") -> String: return str(voice["question_seen_" + kind]).format({"subject": x.name, "role": C.role_name(role) if role != "" else ""})
	var a = seen[0]
	var b = seen[1]
	var c = seen[2]
	tell.call(a, "lamplighter")
	var said: String = show.call([a])
	check(line.call("fits", a, "lamplighter") in said and not "your case" in said and g.questions_left == 3, "a gift that takes them out fits: %s" % said)
	tell.call(a, "clerk")
	said = show.call([a])
	check(line.call("clash", a, "clerk") in said, "one that doesn't, clashes: %s" % said)
	tell.call(a, "")
	said = show.call([a])
	check(line.call("unclaimed", a) in said, "no claim, not sure yet: %s" % said)
	tell.call(a, "lamplighter")
	tell.call(b, "")
	tell.call(c, "clerk")
	check(line.call("clash", c, "clerk") in show.call([a, b, c]), "of several, the clash comes first")
	check(line.call("unclaimed", b) in show.call([a, b]), "then whoever hasn't claimed a gift")
	tell.call(b, "clerk")
	for most in [b, c]:
		var mind = n.shadow if n.is_evil() and n.shadow != null else n
		mind.suspicion[b.id] = 0.1
		mind.suspicion[c.id] = 0.1
		mind.suspicion[most.id] = 0.9
		check(Questions.seen_reply(g.w, n, {"source": "player", "kind": "sighting", "vigil": true, "day": 1, "subject": [b.id, c.id]}).text.contains(line.call("clash", most, "clerk")), "of two alike, the one they suspect more: %s" % most.name)
	# Several who all claim a gift that goes out: one answer for the lot (Michael, Jan 1).
	tell.call(a, "lamplighter")
	tell.call(b, "nightwatch")
	said = show.call([a, b])
	check(str(voice.question_seen_fits_all) in said and not a.name + "?" in said, "two seen and both explained get the answer for all of them: %s" % said)
	check(not str(voice.question_seen_fits_all) in show.call([a]), "one alone is named")
	tell.call(c, "clerk")
	check(not str(voice.question_seen_fits_all) in show.call([a, b, c]) and line.call("clash", c, "clerk") in show.call([a, b, c]), "not with one it doesn't explain")
	var with_self: String = Questions.seen_reply(g.w, n, {"source": "player", "kind": "sighting", "vigil": true, "day": 1, "subject": [a.id, b.id, n.id]}).text
	check(with_self != str(voice.question_seen_fits_all), "nor when they were seen too: %s" % with_self)
	# Nobody seen out (Michael, Jan 1): against what those who live there have claimed. The card is put in by hand, as above.
	for x in seen:
		tell.call(x, "")
	var none := func(night: int) -> String: return str(Questions.seen_reply(g.w, n, {"source": "player", "kind": "vigil", "day": night, "subject": [], "block": a.home_block}).get("text", ""))
	check(none.call(1) == "", "with no gift claimed there, nothing of their own to say")
	tell.call(a, "clerk")
	check(str(voice.question_seen_none_fits) in none.call(1), "a gift that stays in fits nobody going out: %s" % none.call(1))
	tell.call(a, "lamplighter")
	check(line.call("none_clash", a, "lamplighter") in none.call(1), "one that goes out every night doesn't: %s" % none.call(1))
	var empty_num: int = GB.add_card(g, {"kind": "vigil", "source": "player", "subject": [], "day": 1, "phase": C.NIGHT, "block": a.home_block, "text": "Lookout: you saw nobody go out."})
	g.pending_request = {"kind": "question", "q": "seen", "answers": "card", "target": "", "cards": [{"n": empty_num, "text": ""}]}
	var in_play: String = str(g.command("answer #%d" % empty_num))
	check(line.call("none_clash", a, "lamplighter") in in_play and g.questions_left == 3, "and it's what they answer with in play: %s" % in_play)
	tell.call(a, "confessor")
	check(str(voice.question_seen_none_fits) in none.call(0) and line.call("none_clash", a, "confessor") in none.call(1), "by the nights the gift goes out")
	tell.call(a, "sexton")
	check(str(voice.question_seen_none_fits) in none.call(1), "a Sexton walks only the night it rings, so staying in fits")
	tell.call(a, "clerk")
	g.w.burden_claims["unrequited:public"] = g.w.burden_claims.get("unrequited:public", []) + [a.id]   # by hand: this town may hold no such love
	check(none.call(1) == "", "an Unrequited should have been out, so they don't say it fits")
	g.w.burden_claims["unrequited:public"] = g.w.burden_claims["unrequited:public"].filter(func(x): return x != a.id)
	tell.call(a, "medium")
	var early: Dictionary = {"source": "player", "kind": "sighting", "vigil": true, "day": 0, "subject": [a.id]}
	check(line.call("clash", a, "medium") in Questions.seen_reply(g.w, n, early).text, "a Medium has nowhere to go before the Demon has killed")
	# The nights a gift keeps in by the town's rules (Claude-Bailiff on #1778).
	var on := func(night: int) -> String: return Questions.seen_reply(g.w, n, {"source": "player", "kind": "sighting", "vigil": true, "day": night, "subject": [a.id]}).text
	tell.call(a, "confessor")
	check(line.call("clash", a, "confessor") in on.call(0), "a Confessor stays in on the first night: %s" % on.call(0))
	check(line.call("fits", a, "confessor") in on.call(1), "and goes out from the next")
	tell.call(a, "warden")
	var guards: int = C.role_def("warden").first_guard_night(g.w)
	check(line.call("fits", a, "warden") in on.call(guards), "a Warden's out from its first guard (night %d)" % guards)
	if guards > 0:
		check(line.call("clash", a, "warden") in on.call(guards - 1), "and not before it")
	check(guards > 0, "this town's Warden starts after the first night, so that was tried")
	# An Unrequited claimed to the town explains it, until the spell breaks before the town. The claim is put in by hand: this town may hold no such love.
	tell.call(a, "clerk")
	g.w.burden_claims["unrequited:public"] = g.w.burden_claims.get("unrequited:public", []) + [a.id]
	check(voice.question_seen_fits.format({"subject": a.name, "role": C.secret_name("unrequited")}) in on.call(2), "an Unrequited goes out every night")
	a.dialogue_memory["unrequited_spell_broken"] = true
	a.dialogue_memory["unrequited_spell_broken_day"] = 2
	check(line.call("clash", a, "clerk") in on.call(2), "until the spell breaks")
	a.dialogue_memory.erase("unrequited_spell_broken")
	a.dialogue_memory.erase("unrequited_spell_broken_day")
	g.w.burden_claims["unrequited:public"] = g.w.burden_claims["unrequited:public"].filter(func(x): return x != a.id)
	check(Questions.seen_reply(g.w, n, {"source": "player", "kind": "sighting", "vigil": true, "day": 1, "subject": [n.id]}).is_empty(), "nothing to say of themselves this way: it's put to them, as before")
	check(Questions.seen_reply(g.w, n, {"source": a.id, "kind": "sighting", "day": 1, "subject": [b.id]}).is_empty(), "nor of anyone else's sighting")


func _frames() -> void:
	var th: Theme = UITheme.make(null)
	for what in ["embedded_border", "embedded_unfocused_border"]:
		var sb = th.get_stylebox(what, "AcceptDialog") if th.has_stylebox(what, "AcceptDialog") else null
		check(sb is StyleBoxFlat and sb.border_width_left > 0 and sb.border_color == UITheme.color("border"), "a confirmation window has its gold edge (%s)" % what)
	check(th.has_stylebox("panel", "AcceptDialog"), "and the game's own ground, not the engine's grey")
