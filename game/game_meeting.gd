## Town meeting lifecycle, streamed opening testimony, floor commands,
## nominations, defences, voting, and execution resolution for `Game`.
##
## Extracted from `game/game.gd`; `Game` retains thin forwarding methods so all
## UI panels (`ui/`) and test suites can continue calling `g.<fn>(...)` unchanged.
extends RefCounted

const GameScreens = preload("res://game/game_screens.gd")
const GameDayNight = preload("res://game/game_day_night.gd")
const GameBoard = preload("res://game/game_board.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")
const Social = preload("res://sim/social.gd")
const Credibility = preload("res://game/credibility.gd")
const Declaration = preload("res://game/demon_declaration.gd")
const CardModel = preload("res://game/card_model.gd")
const Deduction = preload("res://sim/deduction.gd")
const MindPodium = preload("res://sim/mind_podium.gd")
const MindSupport = preload("res://sim/mind_support.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const MindCallOn = preload("res://sim/mind_call_on.gd")
const WardThanks = preload("res://sim/ward_thanks.gd")
const Stock = preload("res://sim/taking_stock.gd")
const PlayerWords = preload("res://sim/player_words.gd")


static func _start_meeting(g) -> void:
	g.state = "meeting"
	g.town_quiet = false
	g.nothing_since_quiet = false
	g.presented_today = false
	g._hdr("Day %d: the town meeting" % g.w.day)
	g.w.open_meeting()
	for sid in g.w.meeting.get("silenced", []):
		var sn = g.w.by_id[sid]
		g._narr("%s rises to speak, but no sound comes. Their voice has been stolen; they can still vote." % sn.name)
		if not g.board.any(func(c): return not c.get("deleted", false) and c.get("kind", "") == "silenced" and int(c.get("day", -1)) == g.w.day and sid in c.get("subject", [])):
			GameBoard._facts(g, [{"kind": "silenced", "subject": [sid], "source": "player", "day": g.w.day, "phase": C.EVENING,
				"text": "Day %d: %s could not speak at the meeting (silenced; can still vote)." % [g.w.day, sn.name]}])
	_ward_thanks(g)
	g._testimony = Mind.testimony_start(g.w)
	g._testimony["spoken"] = 0
	if g.stream_meeting:
		return  # the UI calls testimony_step() until it's done
	while not g._testimony.is_empty():
		_testimony_turn(g)


## Last night's warded NPC thanks the Demonologist before the town (Michael, Nov 29; the sim's
## WardThanks): the ward, or the scorched sigil of a stopped attack, is then known to the town,
## as showing its card was, and can't be shown again for more trust.
static func _ward_thanks(g) -> void:
	# Whoever the Demonologist already showed that night's scorched sigil to had its trust then.
	var rewarded: Array = []
	for card in g.board:
		if not card.get("deleted", false) and card.get("kind", "") == "scorched_sigil" and int(card.get("night", -1)) == g.w.day - 1:
			rewarded.append_array(g.sigil_heard.get(card.n, []))
	var wt: Dictionary = WardThanks.announce(g.w, rewarded)
	if wt.is_empty():
		return
	if wt["attacked"] and not wt["lines"].is_empty():
		# The scorched sigil announced: every living listener takes the ward as a claim proven
		# right (Michael, Dec 12). Recorded once per listener, so one shown it already is unchanged.
		# Only when the warded one spoke: silenced or dead, nothing was announced (Codex on #959).
		for l in g.w.living():
			Credibility.record_sigil(l, str(wt["who"]), g.w.day)
	g._lines(wt["lines"])
	for card in g.board:
		if card.get("deleted", false) or not (card.get("kind", "") in ["ward", "scorched_sigil"]):
			continue
		if str(card.get("target", "")) != str(wt["who"]) or int(card.get("night", card.get("day", -1))) != int(wt["night"]):
			continue
		g.shown_protection[int(card.n)] = true
		if card.kind == "scorched_sigil":
			g.sigil_heard[card.n] = g.w.living().map(func(x): return x.id)
		if not wt["lines"].is_empty():
			card["private"] = false
			g._disclose(card, GameBoard._disclosure(g, card))


## The meeting's testimony, streamed: true while the town is still speaking.
static func meeting_streaming(g) -> bool:
	return not g._testimony.is_empty()


## Streamed meeting: the next speaker (or a waiting belief refresh), as rendered text.
## Same order of work as an unstreamed meeting, so the outcome is identical.
static func testimony_step(g) -> String:
	if g._testimony.is_empty():
		return ""
	g.events = []
	g.w.set_log_time()
	g.w.dlog.begin_action("meeting_testimony", {"speaker": g._testimony["i"]})
	_testimony_turn(g)
	return g._finish_command("testimony", "testimony")


## Everyone living hears the night sightings just told before the town, whichever way they came to be said: in testimony, called on,
## as a reason to nominate, in a defence, for or against a nominee, or as last words. Only testimony and the podium's press used to be
## heard, so the rest was on the player's board and in nobody's memory (Michael, Dec 27; playtest 54667). Claims, readings and accounts
## of a night reach the town where they're said. `speaker`: only what they saw themselves; otherwise each card's own witness.
static func _town_told(g, facts: Array, speaker = null) -> void:
	for fact in facts:
		var who = speaker if speaker != null else g.w.by_id.get(str(fact.get("source", "")))
		if who != null and (speaker != null or not fact.has("via")):
			Social.deliver_public_sighting(g.w, who, fact)


const SILENCE = "There's a moment of uneasy silence…"   # (Michael, Jan 1)

static func _testimony_turn(g) -> void:
	var t: Dictionary = Mind.testimony_step(g.w, g._testimony)
	if g._testimony.get("second_pass", false) and not g._testimony.get("silence_told", false):
		# Nobody had much to say, and the speaking order is about to run again: the silence is shown (Michael, Jan 1; playtest 79944).
		g._testimony["silence_told"] = true
		g._ev({"k": "narration", "text": SILENCE, "aside": true})
	if not t.get("lines", []).is_empty():
		g._testimony["spoken"] += 1
		# Board cards are player knowledge. Give listeners the spoken report before
		# the next speaker reacts; both streamed and immediate meetings use this turn.
		var speaker = g.w.by_id[t.who]
		_town_told(g, t.get("facts", []), speaker)
		g._lines(t["lines"])
		GameBoard._facts(g, t["facts"])
	if not g._testimony["done"]:
		return
	var spoken: int = g._testimony["spoken"]
	g._testimony = {}
	if spoken == 0:
		g._narr("Nobody has much to say tonight.")
	_stock_beat(g)
	_meeting_opened(g)


## The player moved to hang t: each soul they told t was good holds them to it, as a broken promise
## (NPC questions stage 3; Michael, Dec 17).
static func _held_to_word(g, t_id: String, how: String) -> void:
	for n in PlayerWords.acted_against(g.w, t_id, how):
		g._narr("%s remembers you vouched for %s." % [n.name, g.w.by_id[t_id].name])


## What the room strip says the town is weighing at the stock-taking beat (Michael, Dec 17).
const STOCK_HEADING = "What the town makes of %s's hanging:"

## Taking stock at the meeting (docs/design/npc_questions.md; Michael, Dec 11 and 17): after the
## testimony, before nominations, the town says what it makes of yesterday's hanging, from the second
## hanging on, at most once a game and by chance on each such day (Michael, Dec 18; the gate is
## Stock.beat_target). The player may then agree or disagree before the town; anything else keeps quiet.
static func _stock_beat(g) -> void:
	g.stock_beat = {}
	var t = Stock.beat_target(g.w)
	if t == null:
		return
	var r: Dictionary = Stock.beat(g.w, STOCK_HEADING % t.name)
	if r.is_empty():
		return
	g._narr("The talk turns to %s's hanging." % t.name)
	g._lines(r["lines"])
	g.stock_beat = {"target": t.id, "day": int(g.w.day)}
	g._prompt("Say where you stand: 'agree' if %s was one of them, 'disagree' if %s was innocent. Anything else, and you keep your counsel." % [t.name, t.name])


## The player answers the town's stock-taking: before every listener, a statement on the credibility
## record, and rapport by whether it matches that listener's own reading (Michael, Dec 17: the shift
## follows each listener's belief, not the truth, which nobody knows yet).
static func _stock_answer(g, agree: bool) -> void:
	var t = g.w.by_id[str(g.stock_beat["target"])]
	g.stock_beat = {}
	var direction: String = "evil" if agree else "good"
	var Q = Tuning.Questions
	for l in g.w.living():
		Credibility.record(l, direction, t.id, g.w.day, Tuning.Trust.CRED_WEIGHT_STATEMENT, 0, true, {}, "took stock at the meeting")
		var b: String = str(Stock.stated(g.w, l, t).band)
		var theirs: String = "evil" if Stock.is_evil_band(b) else ("good" if Stock.is_good_band(b) else "")
		if theirs == direction:
			Mind.set_trust(g.w, l, l.trust + Q.AGREE_BONUS, "the Demonologist took stock of %s as I do" % t.id)
		elif theirs != "":
			Mind.set_trust(g.w, l, l.trust - Q.CONTRADICT_DROP, "the Demonologist took stock of %s otherwise" % t.id)
	g.w.dlog.add("player_stock", "player", t.id, {"direction": direction})
	g._narr("You tell the town you believe %s %s." % [t.name, "was one of them" if agree else "was innocent"])


static func _meeting_opened(g) -> void:
	g._narr("")
	g._narr(g.theory_status())
	g._prompt("Before voting, record or update your private demon guess in a profile or with 'guess <name> demon'. A case can end at this meeting; guessing is optional and costs no time.")
	g._prompt("Nominations are open (%d votes needed of %d). 'present <deduction#>' to take the floor (once), 'nominate <name>', or 'wait' to let the town speak." %
		[g.w.vote_threshold(), g.w.voter_count()])
	if Declaration.blocked(g.w) == "":
		var now: String = "The town takes it as %s. " % Declaration.LABEL[g.w.declared_demon_type] if g.w.declared_demon_type != "" else ""
		g._prompt("%s'declare walker' or 'declare hexer' tells the town which kind of Demon it faces (once a day; changing your mind costs credibility)." % now)


static func _meeting_command(g, verb: String, rest: String) -> void:
	if not g.stock_beat.is_empty():
		if verb in ["agree", "disagree"]:
			_stock_answer(g, verb == "agree")
			return
		g.stock_beat = {}  # anything else keeps quiet on it
	match verb:
		"present":
			GamePresentation._present_deduction(g, rest)
		"nominate", "nom":
			_player_nomination(g, rest)
		"call":
			call_on(g, rest)
		"declare":
			var err: String = Declaration.declare(g, rest)
			if err != "":
				g._err(err)
			else:
				g.nothing_since_quiet = false
		"wait":
			if not _next_npc_nomination(g):
				g.town_quiet = true
				g.nothing_since_quiet = true
				g._narr("No one else rises to nominate.")
				var pres = "" if g.presented_today else "'present <deduction#>', "
				if "player" in g.w.meeting["nominators"]:
					g._prompt("%s'done' to close the meeting." % pres)
				else:
					g._prompt("%s'nominate <name>', or 'done' to close the meeting." % pres)
		"done", "pass", "close":
			if not g.town_quiet:
				g._err("Let the town have its say first ('wait').")
				return
			_close_meeting(g)
		_:
			g._err("At the meeting: present <deduction#> (once) | call <name> (once) | nominate <name> | declare walker|hexer | wait | done")


## Why the Demonologist can't call on `n` now, or "" (docs/design/withheld_readings.md):
## once per meeting, someone living who can speak.
const CALLED_ALREADY = "You've called on someone already at this meeting."

static func called_on_today(g) -> bool:
	return str(g.w.meeting.get("called_on", "")) != ""

static func call_on_rejection(g, n) -> String:
	if called_on_today(g):
		return CALLED_ALREADY
	if n == null:
		return "Call on whom?"
	if n.silenced:
		return "%s's voice has been stolen; they can't answer." % n.name
	return ""

## 'call <name>': ask one person to share anything they haven't told the town (a reading, a
## night sighting, something they heard). Not an accusation. What they say is MindCallOn's.
static func call_on(g, rest: String) -> void:
	var n = g.find_npc(rest)
	var why: String = call_on_rejection(g, n)
	if why != "":
		g._err(why)
		return
	g.w.meeting["called_on"] = n.id
	g.nothing_since_quiet = false
	g._narr("You call on %s to share anything they haven't yet told the town." % n.name)
	var res: Dictionary = MindCallOn.respond(g.w, n)
	load("res://sim/stayed_in.gd").answer_now(g.w, n, res.get("lines", []), res.get("facts", []))
	g._lines(res.get("lines", []))
	_town_told(g, res.get("facts", []))
	GameBoard._facts(g, res.get("facts", []))

## The player's nomination (meeting plan M2a). 'nominate <name>' rests on the on-deck case
## (your latest filed case accusing them) when there is one; 'nominate <name> #N' picks
## another case, 'nominate <name> raw' rests on your word alone. The UI offers the same
## choices (and updating the case) before it sends the command.
static func _player_nomination(g, rest: String, progress: Callable = Callable()) -> void:
	var words: PackedStringArray = rest.strip_edges().split(" ", false)
	var choice: String = ""
	if words.size() > 1 and (words[-1].to_lower() == "raw" or words[-1].trim_prefix("#").is_valid_int()):
		choice = words[-1].to_lower()
		words = words.slice(0, words.size() - 1)
	var n = g.find_npc(" ".join(words))
	if n == null:
		g._err("Nominate whom?")
		return
	var why = g.w.can_nominate("player", n.id)
	if why != "":
		g._err(why)
		return
	var card: Dictionary = {}
	if choice == "":
		card = on_deck_case(g, n.id)
	elif choice != "raw":
		var num: int = choice.trim_prefix("#").to_int()
		if num < 1 or num > g.board.size() or g.board[num - 1].get("kind", "") != "deduction" or g.board[num - 1].get("deleted", false):
			g._err("Card #%d isn't one of your filed cases. ('nominate %s', 'nominate %s #<case>' or 'nominate %s raw')" % [num, n.name.to_lower(), n.name.to_lower(), n.name.to_lower()])
			return
		card = g.board[num - 1]
		if not _case_names(card, n.id):
			g._err("Case #%d doesn't name %s as one to suspect." % [num, n.name])
			return
	if not card.is_empty() and not GamePresentation._presentation_gate(g, card, g.w.living().filter(func(v): return v != n), [n.id], "deduction", "nomination"):
		return
	g._nom_from = g.board.size() + 1
	g.w.open_nomination("player", n.id)
	g.influence.nomination(g.w, "player", n.id, [], [], int(card.get("n", 0)))
	Credibility.record_public(g, "evil", n.id, Tuning.Trust.CRED_WEIGHT_FORMAL if not card.is_empty() else Tuning.Trust.CRED_WEIGHT_BARE_NOMINATION, "nomination" if not card.is_empty() else "bare nomination")
	_held_to_word(g, n.id, "nominated")
	g.town_quiet = false
	if card.is_empty():
		g._narr("You stand and nominate %s." % n.name)
		if choice == "" :
			g._ev({"k": "note", "text": "No case of yours names %s yet, so this nomination rests on your word. File a case in the Case Workshop to nominate on its strength." % n.name})
	else:
		g._narr("You stand and nominate %s on the strength of your case (#%d)." % [n.name, card.n])
		var repeat: bool = g.public_presentations.has(int(card.n))
		g.w.meeting["pending"]["case_card"] = int(card.n)
		g.w.meeting["pending"]["case_facts"] = Array(card.get("supports", [])).filter(func(x): return int(x) >= 1 and int(x) <= g.board.size()).map(func(x): return g.board[int(x) - 1])
		GameBoard._break_confidences(g, [card.n] + Array(card.get("supports", [])))
		GamePresentation._secrets_used(g, card)
		if repeat and not preload("res://game/workshop_presentation.gd").faded(g, card):
			note_already_public(g, true, false)
		else:
			g.public_presentations[int(card.n)] = int(g.w.day)
			# The town answers aloud, summarised, as it does for 'case <#>' (Michael, Nov 19;
			# playtest 52102: nominating on a case weighed it in silence).
			await GamePresentation.hear_town(g, g.w.living().filter(func(v): return v != n), card, Tuning.Workshop.VENUE_MULTS.nomination, "nomination", progress)
	g.w.dlog.add("player_nomination", "player", n.id, {"case": int(card.get("n", 0)), "raw": card.is_empty()})
	_defend_pending(g)
	_show_nomination(g)
	# A nomination on a case is the player's one case on it: 'case <#>' isn't offered again
	# (playtest 52102, seq 613).
	if not card.is_empty():
		g.statement_used = true


## Does this filed case name `id` as one to suspect (its conclusion accuses them)?
static func _case_names(card: Dictionary, id: String) -> bool:
	var c: Dictionary = card.get("conclusion", {})
	return str(c.get("a", "")) == id and str(c.get("type", "")) in Deduction.ACCUSING


## The case on deck against `id`: the latest live (not deleted, withdrawn or superseded) filed case
## whose conclusion accuses them. {} when none.
static func on_deck_case(g, id: String) -> Dictionary:
	for i in range(g.board.size() - 1, -1, -1):
		var c: Dictionary = g.board[i]
		if c.get("kind", "") != "deduction" or c.get("deleted", false) or c.get("withdrawn", false) or int(c.get("superseded_by", 0)) > 0:
			continue
		if _case_names(c, id):
			return c
	return {}


## Has the town already heard exactly this card or case from you (or, for a plain card,
## at a meeting)? Then citing it again only adds your voice.
static func already_public(g, card: Dictionary) -> bool:
	if card.is_empty():
		return false
	if card.get("kind", "") == "deduction":
		return g.public_presentations.has(int(card.get("n", 0)))
	return g.public_citations.has(int(card.get("n", 0))) or CardModel.disclosure_scope(card) == "public"


## Is this filed case about `id`: does its headline name them, for or against?
static func case_about(card: Dictionary, id: String) -> bool:
	var c: Dictionary = card.get("conclusion", {})
	return str(c.get("a", "")) == id or str(c.get("b", "")) == id


## Which way a case about `id` speaks at their nomination: "defend" when its headline clears
## them (the same split the Test juror reads), otherwise "accuse".
static func case_direction(card: Dictionary, id: String) -> String:
	var c: Dictionary = card.get("conclusion", {})
	var clears: bool = str(c.get("type", "")) in preload("res://game/workshop_canvas.gd").PREMISE_CLEARS
	return "defend" if clears and str(c.get("a", "")) == id else "accuse"


## Why this card can't be put to the town on `id`'s nomination, or "" if it can.
static func nomination_case_rejection(g, card: Dictionary, id: String) -> String:
	if card.get("kind", "") != "deduction":
		var press_open: bool = g.w.meeting.get("pending", {}).get("press", "") == "open"
		return "Only a filed case can be put to the town on a nomination." + (" To put a card to them, press them with it." if press_open else "")
	if card.get("deleted", false) or card.get("withdrawn", false) or int(card.get("superseded_by", 0)) > 0:
		return "Case #%d is no longer live." % int(card.get("n", 0))
	if not case_about(card, id):
		return "Case #%d isn't about %s." % [int(card.get("n", 0)), g.w.by_id[id].name]
	return ""


## Every live case that could be put to the town on `id`'s nomination.
static func nomination_cases(g, id: String) -> Array:
	return g.board.filter(func(c): return nomination_case_rejection(g, c, id) == "")


## Informational only (never a confirmation): the town already has this.
static func note_already_public(g, is_case: bool, with_voice: bool) -> void:
	var what: String = "case" if is_case else "card"
	var tail: String = ", and your voice still carries weight." if with_voice else "."
	g._ev({"k": "note", "text": "This %s is already public knowledge: citing it again doesn't sway the town further, but it stands on its own merits%s" % [what, tail]})


static func _next_npc_nomination(g) -> bool:
	var nm = Mind.next_nomination(g.w)
	if nm == null:
		# Held back by the Revenant's curse, with nobody else nominating (Michael, Dec 15).
		var cursed: Dictionary = Mind.curse_remark(g.w)
		if not cursed.is_empty():
			g._line(cursed)
		var settled: Dictionary = Mind.settled_remark(g.w)
		if not settled.is_empty():
			g._line(settled)
		return false
	# "I would nominate X, but I fear they are the Revenant", before naming its next suspect.
	var cursed_by: Dictionary = Mind.curse_remark(g.w, str(nm["by"]))
	if not cursed_by.is_empty():
		g._line(cursed_by)
	g._nom_from = g.board.size() + 1
	g.w.open_nomination(nm["by"], nm["nominee"], nm["reason"])
	g.influence.nomination(g.w, nm.by, nm.nominee, nm.get("case_facts", []), nm.get("spoken_facts", []))
	g.w.meeting["pending"]["case_facts"] = nm.get("case_facts", []).duplicate(true)
	if not nm.get("spoken_facts", []).is_empty():
		g.w.meeting["pending"]["spoken_facts"] = nm.spoken_facts.duplicate(true)
	g.town_quiet = false
	g._line(nm["speech"])
	for l in nm.get("case_lines", []):
		g._line(l)
	_town_told(g, nm.get("case_facts", []))
	GameBoard._facts(g, nm.get("case_facts", []))
	_defend_pending(g)
	_show_nomination(g)
	return true


## The nominee's defence (meeting-flow step 2), once per nomination.
static func _defend_pending(g) -> void:
	var nm: Dictionary = g.w.meeting["pending"]
	# Step 3 (podium press) opens once the defence is heard; a silenced nominee can't answer.
	nm["press"] = "silenced" if g.w.by_id[nm["nominee"]].silenced else "open"
	g.answered_reading = ""
	if not C.DEFENCE_MOVES:
		g._line(Mind.defence_line(g.w, g.w.by_id[nm["nominee"]]))
		return
	# What the defence answers: the case's new cards, plus a sighting the nominator spoke
	# again that the town already had (not a new card, still the accusation; 89077).
	var df = Mind.defend_self(g.w, g.w.by_id[nm["nominee"]], nm["by"], nm.get("case_facts", []) + nm.get("spoken_facts", []))
	load("res://sim/stayed_in.gd").answer_now(g.w, g.w.by_id[nm["nominee"]], df["lines"], df["facts"])
	for l in df["lines"]:
		g._line(l)
	_town_told(g, df["facts"])
	GameBoard._facts(g, df["facts"])
	g.answered_reading = str(df.get("answered", ""))


## Why `card` can't be pressed on the nominee though it's about them, or "": a reading that calls them evil, which
## their defence has just answered. Pressing it would spend the one press on nothing new (Michael, Dec 23).
static func press_refusal(g, card: Dictionary) -> String:
	var t = g.w.by_id.get(str(g.w.meeting.get("pending", {}).get("nominee", "")))
	if t == null or g.answered_reading == "" or not (str(card.get("kind", "")) in ["info", "report"]) or not load("res://sim/burdens.gd").calls_evil(card, t.id):
		return ""
	return "They've just answered this reading." if Mind.info_eid(str(card.get("source", "")), card) == g.answered_reading else ""


## Presentation only: describe the existing threshold/high-water rules without changing voting.
static func vote_requirement_text(g) -> String:
	var minimum = g.w.vote_threshold()
	var high: int = g.w.meeting.get("block_count", 0)
	if high < minimum:
		return "%d votes needed to put the nominee on the block." % minimum
	var nominee: String = g.w.meeting.get("pending", {}).get("nominee", "")
	var name: String = g.w.by_id[nominee].name if g.w.by_id.has(nominee) else "the nominee"
	var block: String = g.w.meeting.get("block", "")
	var replacement = " instead of " + g.w.by_id[block].name if g.w.by_id.has(block) else " (the block is empty after a tie)"
	return "%d to put %s on the block%s; %d to tie (no one will be executed)." % [maxi(minimum, high + 1), name, replacement, high]


## The nomination opens (meeting plan M2, reworked Dec 1): Present, Press and Proceed
## are offered from the start; the vote waits until the player Proceeds ('hear'), puts
## a case on the nomination, or auto-Proceeds by pressing with a case already on it.
## `proceeded` lives on the pending nomination: it is set by 'hear', by a case put on
## the nomination, and by a press (or skip) while a case is already on it. It also
## marks the nomination as shown, so a later 'look' re-displays the prompt without
## clearing the player's one case on it.
static func _show_nomination(g) -> void:
	g.state = "nomination"
	var nm: Dictionary = g.w.meeting["pending"]
	if not nm.has("proceeded"):
		g.statement_used = false
		nm["proceeded"] = false
	var t = g.w.by_id[nm["nominee"]]
	g._headline("nomination", ("You nominate %s" % t.name) if nm["by"] == "player" else ("%s nominates %s" % [g.w.by_id[nm["by"]].name, t.name]))
	var blk = ""
	if g.w.meeting["block"] != "":
		blk = " %s is on the block with %d votes." % [g.w.by_id[g.w.meeting["block"]].name, g.w.meeting["block_count"]]
	var opts: String = ""
	if nm.get("proceeded", false):
		opts = "%s'vote yes' / 'vote no'" % ("'case <case#>', " if _case_waits(g, nm) else "")
	else:
		var bits: Array = []
		if not g.statement_used and int(nm.get("case_card", 0)) == 0:
			bits.append("'case <case#>' to put a filed case about them to the town")
		if nm.get("press", "") == "open":
			bits.append("press them before the town ('press role', 'press night [N]' or 'press card <#>', once)")
		bits.append("'hear' the town, then vote")
		opts = ", ".join(PackedStringArray(bits))
	# Clemency works from the start of a nomination (Michael, Nov 27: approved wording).
	if g.w.tools["clemency"] > 0 and nm["by"] != "player":
		opts += ", or 'clemency' to spare them"
	g._prompt("Vote on %s. %s%s %s." % [t.name, vote_requirement_text(g), blk, opts])


static func _nomination_command(g, verb: String, rest: String, progress: Callable = Callable()) -> void:
	var nm: Dictionary = g.w.meeting["pending"]
	var t = g.w.by_id[nm["nominee"]]
	var r = rest.strip_edges().to_lower()
	match verb:
		"case":
			# Option (b), Michael, Nov 19: the player's one word on a nomination is a filed case
			# about the nominee, judged as at the podium. No free nudge to the vote, no trust
			# change for speaking, and it doesn't spend the meeting's Present.
			if g.statement_used:
				g._err("You've already put a case on this nomination.")
				return
			var num = r.trim_prefix("#").to_int()
			if num < 1 or num > g.board.size():
				g._err("Which case? ('case <case#>')")
				return
			var card: Dictionary = g.board[num - 1]
			var why: String = nomination_case_rejection(g, card, t.id)
			if why != "":
				g._err(why)
				return
			_run_supporters(g)
			if not GamePresentation._presentation_gate(g, card, g.w.living().filter(func(v): return v != t), [t.id], "deduction", "nomination"):
				return
			# The supporters and the gate can replace the pending dict (a dry vote
			# snapshots w.meeting and restores it): rebind before writing, or
			# Proceed is lost and the vote stays gated.
			nm = g.w.meeting["pending"]
			g.statement_used = true
			nm["proceeded"] = true  # a case on the nomination goes straight to the vote
			if nm.get("press", "") == "open":
				nm["press"] = "closed"  # the case is Step 5; the press (Step 3) is behind it
			if already_public(g, card):
				note_already_public(g, true, true)
			g.public_presentations[int(card.n)] = int(g.w.day)
			var direction: String = case_direction(card, t.id)
			Credibility.record_public(g, "evil" if direction == "accuse" else "good", t.id, Tuning.Trust.CRED_WEIGHT_FORMAL, "spoke for or against a nominee")
			g._narr("You lay case #%d before the town: %s" % [card["n"], card["text"]])
			GameBoard._break_confidences(g, [card["n"]] + Array(card.get("supports", [])))
			GamePresentation._secrets_used(g, card)
			# The town answers aloud, summarised as at the meeting's floor (Michael, Nov 19).
			await GamePresentation.hear_town(g, g.w.living().filter(func(v): return v != t), card, Tuning.Workshop.VENUE_MULTS.nomination, "nomination", progress)
			g.w.dlog.add("player_statement", "player", t.id, {"statement": direction, "card": int(card.n), "case": true})
			g._prompt("'vote yes' or 'vote no'%s." % (", or 'clemency'" if g.w.tools["clemency"] > 0 and nm["by"] != "player" else ""))
		"press":
			_press(g, t, r)
		"hear", "listen":
			# Proceed: the town speaks if it hasn't, then the vote opens. After a press
			# the town has already spoken, so this just moves on to the vote.
			if nm.get("proceeded", false):
				g._err("You've already proceeded to the vote on %s." % t.name)
				return
			_run_supporters(g)
			# _run_supporters can replace the pending dict (dry-vote restore): rebind
			# before writing, or Proceed is lost and the vote stays gated.
			nm = g.w.meeting["pending"]
			nm["proceeded"] = true
			_player_turn_prompt(g)
		"clemency":
			if g.w.tools["clemency"] <= 0:
				g._err("You have no Clemency left.")
				return
			if nm["by"] == "player":
				g._err("You can't spare someone from your own nomination.")
				return
			_run_supporters(g)
			var by_c: String = str(nm["by"])
			g.w.clemency()
			g.influence.add(g.w, "clemency", {"by": by_c, "nominee": t.id})
			g._narr("You raise your hand and invoke Clemency. %s is spared; the nomination is struck." % t.name)
			var struck: Dictionary = nomination_card(g, t.id, by_c, [], [], "none", 0, 0, "struck")
			struck["outcome"] = "spared"
			struck["workshop_usable"] = false  # no vote to weigh (Codex on #818): off the canvas and the record
			GameBoard._facts(g, [struck])
			_after_vote(g)
		"vote", "yes", "no", "y", "n":
			var yes = verb in ["yes", "y"] or (verb == "vote" and r in ["yes", "y", "aye"])
			var no = verb in ["no", "n"] or (verb == "vote" and r in ["no", "n", "nay"])
			if not yes and not no:
				g._err("'vote yes' or 'vote no'.")
				return
			# The vote waits until Proceed: press them, put a case about them, or hear
			# the town first (text follows the UI, Dec 1).
			if not nm.get("proceeded", false):
				var ways: Array = []
				if not g.statement_used:
					ways.append("put a case about them ('case <case#>')")
				if nm.get("press", "") == "open":
					ways.append("press them")
				ways.append("'hear' the town")
				g._err("The vote isn't open yet — %s first." % " or ".join(PackedStringArray(ways)))
				return
			_run_supporters(g)
			GameScreens.capture_prediction(g, "before_vote", {"nominee": t.id, "player_yes": yes})
			var comparisons := {}
			var picks := {}
			var observe := func(v, nominee, by, actual):
				comparisons[v.id] = g.influence.compare(g, v, nominee, by, actual)
				var effect: String = preload("res://game/influence_attribution.gd").picks_effect(g, v, nominee, by, actual)
				if effect != "":
					picks[v.id] = effect
			var res: Dictionary = g.w.vote_pending(yes, observe)
			g.influence.ballot(g.w, res, g.prediction_snapshots[-1].id, comparisons, picks)
			# A yes is a weak public claim that the nominee is evil, for the track record (Michael,
			# Nov 19). A no claims nothing: it's the default. Your own nominee is already on record.
			if res["player_yes"] and res["by"] != "player":
				Credibility.record_public(g, "evil", t.id, Tuning.Trust.CRED_WEIGHT_STATEMENT, "voted to hang")
				_held_to_word(g, t.id, "voted to hang")
			# Promises to vote to hang them, made when someone asked (docs/design/npc_questions.md).
			preload("res://game/game_questions.gd").settle_vote(g, t.id, res["player_yes"])
			var yes_names: Array = res["yes"].map(func(i): return g.w.by_id[i].name)
			if res["player_yes"]:
				yes_names.append("you")
			g._narr("Votes to execute %s: %d of %d (%s)." % [t.name, res["count"], g.w.voter_count(),
				", ".join(PackedStringArray(yes_names)) if not yes_names.is_empty() else "nobody"])
			GameBoard._facts(g, [nomination_card(g, t.id, res["by"], res["yes"], res["no"], "yes" if res["player_yes"] else "no",
				res["count"], res["threshold"], res["outcome"])])
			match res["outcome"]:
				"on_block":
					g._narr("%s is now on the block." % t.name)
					g._headline("block", "%s is now on the block" % t.name)
				"tie":
					g._narr("That ties the count on the block. Nobody is on the block now.")
				"short_of_block":
					if res["block"] != "":
						g._narr("Not enough to take the block from %s." % g.w.by_id[res["block"]].name)
					else:
						g._narr("Not enough to beat the earlier tie (%d votes)." % res["block_count"])
				_:
					g._narr("The nomination fails.")
			# Step 6: a voter or two who might surprise you say why (meeting plan M2d).
			# Tagged so the meeting view can bubble them by the voters as the count reaches them
			# (Michael, Dec 21). The text and order are unchanged.
			var vote_lines: Array = Mind.vote_resistance_lines(g.w, res)
			for vl in vote_lines:
				if vl is Dictionary:
					vl["vote_line"] = true
			g._lines(vote_lines)
			GameBoard._facts(g, res.get("resistance_facts", []))  # "their readings agree with what I know" cards
			_after_vote(g)
		_:
			var bits: Array = []
			if nm.get("press", "") == "open":
				bits.append("press role | press night [N] | press card <#>")
			if not g.statement_used:
				bits.append("case <case#>")
			if g.w.tools["clemency"] > 0 and nm["by"] != "player":
				bits.append("clemency")
			if nm.get("proceeded", false):
				bits.append("vote yes | vote no")
			else:
				bits.append("hear (proceed to the vote)")
			g._err("On this nomination: %s." % " | ".join(PackedStringArray(bits)))


## Step 3, the podium press: one public question to the nominee before the town weighs in.
## 'press role' (or 'press readings' once they've claimed), 'press night [N]', 'press card <#>',
## 'press skip'. Voting or putting a case without pressing simply skips it.
static func _press(g, t, r: String) -> void:
	var nm: Dictionary = g.w.meeting["pending"]
	match nm.get("press", ""):
		"silenced":
			g._err("%s can't answer: the Breathstealer has taken their voice." % t.name)
			return
		"open":
			pass
		_:
			g._err("You've already had your chance to press %s on this nomination." % t.name)
			return
	var words: PackedStringArray = r.split(" ", false)
	var mode: String = words[0] if not words.is_empty() else ""
	var arg: String = " ".join(words.slice(1)) if words.size() > 1 else ""
	if mode.begins_with("#") or mode.is_valid_int():
		arg = mode
		mode = "card"
	var opts: Dictionary = MindPodium.options(g.w, t)
	var grounds: bool = not nm.get("case_facts", []).is_empty() or g.w.meeting.get("accusations", []).any(func(a): return a.get("target", "") == t.id)
	var res: Dictionary = {}
	var card: Dictionary = {}
	match mode:
		"skip":
			nm["press"] = "skipped"
			g._narr("You hold your peace.")
			_run_supporters(g)
			_auto_proceed(g)
			_player_turn_prompt(g)
			return
		"role", "gift", "readings":
			if opts.gift == "":
				g._err("%s has already told the town their gift and everything it showed them. Press a night or a card instead." % t.name)
				return
			g._narr("You turn to %s before the town: %s" % [t.name, "what has your gift shown you that we haven't heard?" if opts.gift == "readings" else "what gift do you hold?"])
			res = MindPodium.press_readings(g.w, t) if opts.gift == "readings" else MindPodium.press_role(g.w, t, grounds)
		"night":
			var nd: int = _press_night_default(g, nm)
			if arg != "":
				nd = arg.trim_prefix("n").to_int() if arg.trim_prefix("n").is_valid_int() else -1
			if not (nd in opts.nights):
				g._err("Press them on which night? Nights 0 to %d so far ('press night <N>')." % (g.w.day - 1))
				return
			g._narr("You turn to %s before the town: where were you %s?" % [t.name, C.spoken_when(nd, g.w.day)])
			res = MindPodium.press_night(g.w, t, nd, grounds)
		"card":
			var num: int = arg.trim_prefix("#").to_int()
			if num < 1 or num > g.board.size():
				g._err("Press them with which card? ('press card <#>')")
				return
			card = g.board[num - 1]
			if not MindPodium.card_fits(g.w, t, card):
				g._err("Card #%d isn't about %s, so there's nothing to press them on." % [num, t.name])
				return
			var refusal: String = press_refusal(g, card)
			if refusal != "":
				g._err(refusal)
				return
			g._narr("You hold up card #%d and turn to %s: %s" % [num, t.name, card.get("text", "")])
			GameBoard._break_confidences(g, [num])
			var news: bool = not already_public(g, card)
			g.public_citations[num] = int(g.w.day)   # the day the town last had it held up to them (case_news.gd)
			if news:
				Mind.public_case(g.w, t, card, "accuse")
			res = MindPodium.press_card(g.w, t, card, true)
		_:
			g._err("Press them on what? 'press role', 'press night [N]', 'press card <#>' or 'press skip'.")
			return
	# It may have just owned the walk, or told its watch's list, that lets it tell of meeting its own face (Codex on #1340).
	load("res://sim/own_face.gd").tell_now(g.w, t, res.get("lines", []), res.get("facts", []))
	load("res://sim/gainsayer_callout.gd").after(g.w, res.get("lines", []), res.get("facts", []))
	# And a neighbour who noticed them stay in may answer an account of having been out (Michael, Dec 24).
	load("res://sim/stayed_in.gd").answer_now(g.w, t, res.get("lines", []), res.get("facts", []))
	# The podium call can replace the pending dict (a dry vote snapshots
	# w.meeting and restores it): rebind before writing, or the press is lost.
	nm = g.w.meeting["pending"]
	nm["press"] = "done"
	nm["press_mode"] = res.get("mode", mode)
	g._lines(res.get("lines", []))
	GameBoard._facts(g, res.get("facts", []))
	var cf: Array = nm.get("case_facts", [])
	cf.append_array(res.get("facts", []).map(func(f): return f.duplicate(true)))
	nm["case_facts"] = cf
	g.w.dlog.add("podium_press", "player", t.id, {"mode": nm["press_mode"], "card": int(card.get("n", 0)), "night": int(res.get("night", -1)), "outcome": res.get("outcome", "")},
		"The Demonologist presses %s (%s): %s." % [t.name, nm["press_mode"], res.get("outcome", "")])
	_run_supporters(g)
	_auto_proceed(g)
	_player_turn_prompt(g)


## After a press (or a skip): a case already on this nomination means the player's
## word is in, so the press flows straight to the vote (auto-Proceed).
static func _auto_proceed(g) -> void:
	if g.statement_used:
		g.w.meeting["pending"]["proceeded"] = true


## Whether the player has a filed case about the nominee and hasn't put one on this nomination.
static func _case_waits(g, nm: Dictionary) -> bool:
	return not g.statement_used and not nomination_cases(g, nm["nominee"]).is_empty()

## Step 5, the player's turn: once the town has spoken, a filed case about the nominee
## (once), Clemency, or the vote.
static func _player_turn_prompt(g) -> void:
	var nm: Dictionary = g.w.meeting["pending"]
	var opts: Array = []
	if nm.get("proceeded", false):
		# After Proceed (or auto-Proceed): a case, if one can still be put (Michael, Dec 26; playtest 70821), the
		# vote, and Clemency.
		if _case_waits(g, nm):
			opts.append("'case <case#>' (put a filed case about them to the town; once)")
		if g.w.tools["clemency"] > 0 and nm["by"] != "player":
			opts.append("'clemency'")
		opts.append("'vote yes' or 'vote no'")
	else:
		# After a press that hasn't proceeded: a case, Clemency, or Proceed.
		# The vote itself isn't offered until Proceed.
		if _case_waits(g, nm):
			opts.append("'case <case#>' (put a filed case about them to the town; once)")
		if g.w.tools["clemency"] > 0 and nm["by"] != "player":
			opts.append("'clemency'")
		opts.append("'hear' to proceed to the vote")
	g._prompt("Your turn: %s." % ", ".join(PackedStringArray(opts)))


## Step 4, supporters (sim/mind_support.gd): once per nomination, after the press and before
## the player's statement, Clemency or the vote (whichever comes first). The player's word
## comes after the town's (meeting plan M2c/M2d).
static func _run_supporters(g) -> void:
	var nm: Dictionary = g.w.meeting["pending"]
	if nm.get("supporters_done", false):
		return
	nm["supporters_done"] = true
	if nm.get("press", "") == "open":
		nm["press"] = "closed"
	var res: Dictionary = MindSupport.run(g.w, nm["nominee"], nm["by"])
	# The supporters' speeches flush beliefs, and a flush can run a dry vote
	# (would_vote / dry_margin), which snapshots w.meeting and restores it —
	# replacing the pending dict. Rebind, or the speakers list lands on a dead dict.
	nm = g.w.meeting["pending"]
	nm["supporters"] = res.get("speakers", [])
	if res.get("lines", []).is_empty():
		# Say so, rather than nothing (Michael, Nov 27: approved wording; playtest 52102).
		g._narr("No one rises to speak for or against %s." % g.w.by_id[nm["nominee"]].name)
		return
	g._lines(res.lines)
	_town_told(g, res.get("facts", []))
	GameBoard._facts(g, res.get("facts", []))


## The night a 'press night' with no number asks about: the latest night the case on the
## floor cites, else last night.
static func _press_night_default(g, nm: Dictionary) -> int:
	var best: int = -1
	for f in nm.get("case_facts", []):
		if f is Dictionary and int(f.get("phase", -1)) == C.NIGHT:
			best = maxi(best, int(f.get("day", -1)))
	return best if best >= 0 and best < g.w.day else g.w.day - 1


## One card per nomination (Michael, Dec 7; BACKLOG "Show the no votes on the vote card"; shape
## agreed by Quill and Herald): who nominated whom, who voted for and against by name, and the
## player's own vote (carried, not counted by the judge). Its subjects are the nominee, the
## nominator and every voter, so a search by person finds a no vote too. `vote_outcome` is the
## count at the vote (on_block, tie, short_of_block, fails; "struck" for Clemency); `outcome`
## (hanged, failed, spared) is filled when the meeting closes and is left out of the card's
## evidence identity, so a case citing the card still finds it. `order`: the nomination's place
## in the day. Its wording is approved (Michael, Dec 28).
static func nomination_card(g, nominee: String, by: String, yes: Array, no: Array, player_vote: String,
		count: int, threshold: int, vote_outcome: String) -> Dictionary:
	var nm := func(id: String) -> String: return "you" if id == "player" else str(g.w.by_id[id].name)
	var subj: Array = [nominee]
	for p in ([by] if by != "player" else []) + yes + no:
		if p not in subj:
			subj.append(p)
	var order: int = 1 + g.board.filter(func(c): return str(c.get("kind", "")) == "nomination" and int(c.get("day", -1)) == g.w.day).size()
	var for_names: Array = yes.map(nm)
	var against: Array = no.map(nm)
	if player_vote == "yes":
		for_names.append("you")
	elif player_vote == "no":
		against.append("you")
	var text: String = "Day %d: %s nominated %s." % [g.w.day, nm.call(by), nm.call(nominee)]
	if vote_outcome == "struck":
		text += " You granted Clemency."
	else:
		text += " For: %s. Against: %s." % [", ".join(PackedStringArray(for_names)) if not for_names.is_empty() else "nobody",
			", ".join(PackedStringArray(against)) if not against.is_empty() else "nobody"]
	return {"kind": "nomination", "subject": subj, "source": "player", "day": g.w.day, "phase": C.EVENING,
		"nominee": nominee, "nominator": by, "yes": yes.duplicate(), "no": no.duplicate(), "player_vote": player_vote,
		"count": count, "threshold": threshold, "vote_outcome": vote_outcome, "outcome": "", "order": order, "text": text}


## When the meeting closes, each of the day's nomination cards says how it ended: hanged (the
## nominee was hanged), spared (struck by Clemency, or a Martyr died in the nominee's place) or
## failed.
static func _settle_nominations(g, hanged: String, saved: String) -> void:
	for c in g.board:
		if str(c.get("kind", "")) != "nomination" or int(c.get("day", -1)) != g.w.day or str(c.get("outcome", "")) != "":
			continue
		var who: String = str(c.get("nominee", ""))
		c["outcome"] = "hanged" if who == hanged and hanged != "" else ("spared" if who == saved and saved != "" else "failed")


## What was filed from card `from` on belongs to a nomination: the day's last one, or the last on `who`. Kept beside the
## cards, never on them, so it's no part of the evidence (Michael, Dec 26).
static func _file_under_nomination(g, from: int, who: String = "") -> void:
	var noms: Array = g.board.filter(func(c): return str(c.get("kind", "")) == "nomination" and int(c.get("day", -1)) == g.w.day and (who == "" or str(c.get("nominee", "")) == who))
	if noms.is_empty() or from < 1:
		return
	var n: int = int(noms.back()["n"])
	var inside: Array = g.nomination_cards.get(n, [])
	for k in range(from, g.board.size() + 1):
		if k != n and str(g.board[k - 1].get("kind", "")) != "nomination":
			inside.append(k)
	g.nomination_cards[n] = inside

static func _after_vote(g) -> void:
	_file_under_nomination(g, g._nom_from)
	g._nom_from = 0
	g.state = "meeting"
	var pres = "" if g.presented_today else "'present <deduction#>', "
	g._prompt("%s%s'wait' for the town." % [pres, "" if "player" in g.w.meeting["nominators"] else "'nominate <name>', or "])


static func _last_words(g, n) -> void:
	var response = Mind.last_words(g.w, n)
	g._lines(response.lines)
	_town_told(g, response.facts)
	GameBoard._facts(g, response.facts)


## The Ill-Omened board marker (Michael, Nov 21): when a claimed Ill-Omened is hanged, real
## or bluffed, the board says the omen may have fallen. Worded as a possibility; its tooltip
## (the "omen" term) is the burden's rules text. It covers the night after the hanging and
## the next day.
const OMEN_MARKER = "The omen claimed by {name} may have fallen, poisoning the town's gifts."

static func _omen_marker(g, n) -> void:
	var hanged: bool = g.w.public_log.any(func(e): return e.get("kind", "") == "omen_hanged" and n.id in e.get("subjects", []) and int(e.get("day", -1)) == g.w.day)
	if not hanged:
		return
	var text: String = OMEN_MARKER.replace("{name}", n.name)
	g._narr(text)
	GameBoard._facts(g, [{"kind": "omen", "subject": [n.id], "source": "player", "day": g.w.day, "phase": C.EVENING,
		"from_night": g.w.day, "until_day": g.w.day + 1, "text": text}])

## A Martyr's declaration, made as the hanging was decided (sim/martyr_declare.gd): its words
## before the town, before anyone's last words, and its claim (and, if nothing happened, its word
## on the condemned). Shown once.
static func _show_martyr_declaration(g) -> void:
	var decl: Dictionary = g.w.meeting.get("martyr_declared", {})
	if decl.is_empty() or decl.get("shown", false):
		return
	decl["shown"] = true
	g._lines(decl.get("lines", []))
	_town_told(g, decl.get("facts", []))
	GameBoard._facts(g, decl.get("facts", []))


static func _close_meeting(g) -> void:
	if g.w.meeting.get("closed", false): return
	var frozen = GameScreens.capture_prediction(g, "before_execution", {"on_block": g.w.meeting["block"]})
	g.influence.snapshot(g.w, "meeting_close", frozen.id)
	if g.w.meeting["block"] != "":
		g.w.dlog.add("player_execution_context", "player", g.w.meeting["block"], {"prediction_id": frozen["id"],
			"known_cards": g.board.filter(func(c): return not c.get("deleted", false)).map(func(c): return c["n"])},
			"Evidence and private theory available before execution; no automatic judgement of whether a mistake was reasonable.")
	var closing_from: int = g.board.size() + 1
	var ex = g.w.end_meeting(func(n): _show_martyr_declaration(g); _last_words(g, n))
	g.influence.resolution(g.w, ex, g.w.meeting.get("martyr", {}))
	_show_martyr_declaration(g)
	var martyred: bool = ex != "" and g.w.meeting.has("martyr")
	_settle_nominations(g, "" if martyred else str(ex), str(g.w.meeting["martyr"]["saved"]) if martyred else "")
	if ex != "" and g.w.meeting.has("martyr"):
		var mt = g.w.by_id[g.w.meeting["martyr"]["martyr"]]
		var sv = g.w.by_id[g.w.meeting["martyr"]["saved"]]
		g._narr("The meeting closes. As the noose tightens on %s, %s cries out and falls dead. %s is cut down alive: the Martyr has died in their place." % [sv.name, mt.name, sv.name])
		g._headline("martyr", "%s dies in %s's place" % [mt.name, sv.name])
		GameBoard._facts(g, [{"kind": "martyr", "subject": [mt.id, sv.id], "martyr": mt.id, "saved": sv.id, "source": "player", "day": g.w.day, "phase": C.EVENING,
			"text": "Day %d: %s died in %s's place at the gallows. Both are proven good." % [g.w.day, mt.name, sv.name]}])
		_file_under_nomination(g, closing_from, sv.id)
	elif ex != "":
		var n = g.w.by_id[ex]
		# A Martyr declared for them and nothing came of it (Michael, Dec 7): said the same
		# whether the condemned was evil, the declaration a bluff, or the gift failed.
		var failed: Dictionary = g.w.meeting.get("martyr_failed", {})
		var failed_by: String = str(failed.get("by", "")) if str(failed.get("condemned", "")) == ex and g.w.by_id.has(str(failed.get("by", ""))) else ""
		var exec_card: Dictionary = {"kind": "execution", "subject": [ex], "source": "player", "day": g.w.day, "phase": C.EVENING, "alive_before": g.w.living().size() + 1,
			"text": "%s was executed on day %d." % [n.name, g.w.day]}
		if failed_by != "":
			var fb = g.w.by_id[failed_by]
			g._narr("The meeting closes. %s steps forward to take the rope, but nothing comes of it: %s is hanged at dusk." % [fb.name, n.name])
			g._headline("execution", "%s is hanged; %s's sacrifice is refused" % [n.name, fb.name])
			exec_card["martyr_failed"] = failed_by
		else:
			g._narr("The meeting closes. %s is hanged at dusk." % n.name)
			g._headline("execution", "%s is hanged at dusk" % n.name)
		# How many were alive at the hanging: with five or more, a Scion could have taken over.
		GameBoard._facts(g, [exec_card])
		if g.w.meeting.get("curse", false):
			g._narr("As %s swings, a cold wind moans through Vesper's Cross. A Revenant's curse has taken one of those who voted to hang them: someone among you has turned." % n.name)
			g._headline("curse", "A Revenant's curse takes hold", "One of the voters has turned.")
			GameBoard._facts(g, [{"kind": "curse", "subject": [ex], "source": "player", "day": g.w.day, "phase": C.EVENING,
				"text": "Day %d: as %s was hanged, a Revenant's curse turned one of those who voted for it. Find its totem to break the curse." % [g.w.day, n.name]}])
		_file_under_nomination(g, closing_from, str(ex))
		_omen_marker(g, n)
	else:
		g._narr("The meeting closes with nobody on the block. Nobody is executed.")
	if g.w.game_over:
		return
	for m in g.w.living():
		if g.w.decision_roll(m, "post_meeting_trait", 0.35 * (1.0 - m.traits["composure"]), {"composure": m.traits["composure"]}):
			var t = Mind.reveal_trait(g.w, m)
			if t != "":
				g._narr(t)
	g.state = "night"
	g._hdr("Night %d" % g.w.day)
	g._narr(GameDayNight._night_homes(g))
	if g.w.day == 1: g._narr(C.DEMON_NIGHT_RULE)
	var opts = "'lookout <block>' (watch who goes out from a block at night)"
	if g.w.tools["ward"] > 0:
		opts = "'ward <name>' (shield them from the Demon, once per case), " + opts
	# A promised vigil, as the ward's "Keep your word" button reminds (Michael, Nov 27: approved).
	var promised: Dictionary = g.offer.get("vigil", {})
	for pid in promised:
		if g.w.by_id.has(pid):
			g._narr("You promised %s a lookout on %s tonight." % [g.w.by_id[pid].name, C.block_name(promised[pid])])
	g._prompt("Choose your night work: %s, or 'sleep'." % opts)
