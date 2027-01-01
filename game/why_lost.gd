## "Why you lost" (Michael, Dec 26; docs/design/scoring.md, section 6): what the player's own board pointed to when the town fell, and
## the cards that told the most. Only on a loss, only once the game is over, and it changes nothing in the game.
##
## It's an estimate and says so: the average listener weighs everything on the board, and nobody can say a card would have won.
## The first of these that fits is the reason:
##   knew        the last locked guess, or a case put to the town, named the Demon
##   unclear     nobody stood out
##   missed      the Demon stood out: the cards about them that told the most, or, when the board mostly ruled the others out, the cards that
##               pointed away from each, the player's last guess first (Michael, Dec 30; playtest 80217)
##   wrong_evil  someone evil stood out, but not the Demon
##   lie/broken  an innocent stood out, and without the readings and sightings that were really false they wouldn't have
##   luck        an innocent stood out, and no one false card did it
##
## It takes seconds, so it comes in steps, for the reveal to run off the main thread between its other jobs (the solver can only do one
## thing at a time):
##   var job = WhyLost.start(g); while not job.done: WhyLost.step(job); then job.result
extends RefCounted
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const CaseMetrics = preload("res://game/case_metrics.gd")
const WhyAway = preload("res://game/why_away.gd")
const Picks = preload("res://game/card_picks.gd")
const ProfileJudge = preload("res://game/profile_judge.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const Gifts = preload("res://sim/gifts.gd")
const Social = preload("res://sim/social.gd")
const Solver = preload("res://workshop/solver.gd")

## Where people live and work, and who was where by day: never enough to single anyone out, and there are dozens.
const BACKGROUND := ["context", "location", "evening"]
## The words are Michael's (Dec 26).
const LINES := {
	"knew": "You had the Demon, but the town never hanged them.",
	"missed": "Your board pointed to %s, the Demon.",
	"wrong_evil": "Your board pointed to %s, who was evil, but not the Demon.",
	"lie": "Your board pointed to %s, who was innocent. This card told the most, and it was a lie:",
	"broken": "Your board pointed to %s, who was innocent. This card told the most, but the gift behind it was broken:",
	"luck": "Your board pointed to %s, who was innocent. No one lie was to blame.",
	"unclear": "Nothing on your board singled anyone out.",
}
const MISSED_CARDS := " These cards told the most:"
## Never "cleared": someone who isn't the Demon can still be evil (Michael, Dec 30).
const MISSED_AWAY := "Your board pointed to %s, the Demon, mostly by ruling out the others."
const AWAY_CARDS := "These cards pointed away from %s:"
const AWAY_CARD := "This card pointed away from %s:"   # with only one (Michael, Dec 30)
const CAVEAT := "This is only an estimate."   # all of it when no cards are shown (Michael, Dec 27)
const CAVEAT_CARDS := " Showing the town these cards might not have changed the ending."


## A job to step. Its `result` is {} for a win, or when the board can't be judged; otherwise plain data, safe to save:
## {"reason", "who" (an id, "" for knew and unclear), "chance", "line", "cards": [{"id", "text"}], "away" (for missed, when it was mostly the others ruled
## out: [{"who", "line", "cards"}], where each card also has "why", "" for none (why_away.gd), and then "cards" is empty; a case saved before Dec 30 has none), "missing" (for unclear: true evidence
## against the Demon that no card of theirs says, in the case summary's words), "caveat"}.
static func start(g) -> Dictionary:
	var job := {"g": g, "done": false, "result": {}, "todo": []}
	if not g.w.game_over or g.w.winner == "good":
		job.done = true
	elif knew(g):
		_finish(job, "knew")
	return job


## The next piece of work, a second or two at most.
static func step(job: Dictionary) -> void:
	if job.done:
		return
	if not job.has("board"):
		_weigh(job)
	elif job.has("moved"):
		if job.todo.is_empty():
			_show(job)
		else:
			_weigh_card(job, job.todo.pop_front())
	else:
		# An innocent stood out: do they still, without what was really false?
		var honest: Dictionary = _chances(job, job.board.cards.filter(func(id): return not job.untrue.has(id)))
		if honest.get(job.who, 0.0) >= Tuning.WhyLost.STOOD_OUT:
			_finish(job, "luck")
		else:
			_line_up(job, job.view.cards.filter(func(c): return job.untrue.has(c.id)))


static func _weigh(job: Dictionary) -> void:
	var g = job.g
	job["view"] = Live.view(g)
	job["people"] = candidates(g.w)
	job["board"] = Picks.board_heard(g, job.view, str(g.w.demon_id))
	job["odds"] = _chances(job, job.board.cards) if not job.board.is_empty() else {}
	if job.odds.is_empty():
		job.done = true
		return
	job["who"] = _leader(job.odds)
	job["untrue"] = {}
	job["about"] = {}   # the cards about the Demon
	job["raw"] = {}
	for c in g.board + g.profile_receipts:
		var id: String = Evidence.normalize_card(c).id
		job.raw[id] = c
		if _about_demon(g.w, c):
			job.about[id] = true
		if id in job.board.cards and falsehood(g.w, c) != "":
			job.untrue[id] = falsehood(g.w, c)
	if job.odds[job.who] < Tuning.WhyLost.STOOD_OUT:
		_finish(job, "unclear")
	elif job.who == str(g.w.demon_id):
		# A lie that happened to point the right way isn't something the player missed.
		_line_up(job, job.view.cards.filter(func(c): return c.id in job.board.cards and not c.kind in BACKGROUND and not job.untrue.has(c.id)))
	elif g.w.by_id[job.who].is_evil():
		_finish(job, "wrong_evil")
	elif job.untrue.is_empty():
		_finish(job, "luck")


static func _line_up(job: Dictionary, cards: Array) -> void:
	job["none"] = _chances(job, [])
	job["moved"] = []
	job.todo = cards


## How far a card moved everyone's chance: the average of what it says alone and what's undone without it. Taking cards out one at a time isn't
## enough, since each of three that agree looks worthless.
static func _weigh_card(job: Dictionary, card: Dictionary) -> void:
	var without: Dictionary = _chances(job, job.board.cards.filter(func(id): return id != card.id))
	var alone: Dictionary = _chances(job, [card.id])
	var moves: Dictionary = {}
	for id in job.people:
		var none: float = job.none.get(id, 1.0 / job.people.size())
		moves[id] = (job.odds[id] - without.get(id, job.odds[id]) + alone.get(id, none) - none) / 2.0
	# One that points away from somebody else can count for less than that with the Demon, when others rule out the same person (playtest 80217, #118).
	if moves[job.who] >= Tuning.WhyLost.CARD_MIN or (job.who == str(job.g.w.demon_id) and moves[job.who] > 0.0):
		job.moved.append({"card": card, "moved": moves[job.who], "moves": moves})


static func _show(job: Dictionary) -> void:
	job.moved.sort_custom(func(a, b): return a.moved > b.moved)
	if job.who == str(job.g.w.demon_id):
		_missed(job)
	elif job.moved.is_empty():
		_finish(job, "luck")   # several small lies did it together: no one of them was to blame
	else:
		_finish(job, job.untrue[job.moved[0].card.id], [job.moved[0].card])


## The Demon stood out: mostly by the others being ruled out, if they'd have stood out just the same without the cards about them; else by those cards.
## Only that kind is shown.
static func _missed(job: Dictionary) -> void:
	var told: Array = []
	var away: Array = []   # [{"card", "moved", "moves", "from" (whom it moved down most)}]
	for m in job.moved:
		var from: String = _furthest_down(job, m.moves)
		if job.about.has(m.card.id):
			if m.moved >= Tuning.WhyLost.CARD_MIN:
				told.append(m)
		elif from != "" and -m.moves[from] >= Tuning.WhyLost.CARD_MIN:
			away.append(m.merged({"from": from}))
	# Every card about them, not only those that told enough to show: several small ones can do it together (Codex on #1718).
	var rest: Array = job.board.cards.filter(func(id): return not job.about.has(id))
	if away.is_empty() or _chances(job, rest).get(job.who, 0.0) < Tuning.WhyLost.STOOD_OUT:
		_finish(job, "missed", told.slice(0, Tuning.WhyLost.CARDS_SHOWN).map(func(m): return m.card))
		return
	# Whom the player last guessed comes first, with the card that says the most about them; then whatever moved anyone else the most.
	var guess: String = last_guess(job.g)
	var picked: Array = []
	if guess in job.people:
		var best: Dictionary = away.reduce(func(a, b): return b if b.moves[guess] < a.moves[guess] else a)
		if -best.moves[guess] >= Tuning.WhyLost.CARD_MIN:
			picked.append(best.merged({"from": guess}, true))
	away.sort_custom(func(a, b): return a.moves[a.from] < b.moves[b.from])
	for m in away:
		if picked.size() < Tuning.WhyLost.CARDS_SHOWN and not picked.any(func(p): return p.card.id == m.card.id):
			picked.append(m)
	var groups: Array = []
	for m in picked:
		var same: Array = groups.filter(func(x): return x.who == m.from)
		if same.is_empty():
			groups.append({"who": m.from, "line": "", "cards": []})
			same = [groups[-1]]
		same[0].cards.append({"id": str(m.card.id), "text": str(m.card.text), "why": WhyAway.reason(job.g.w, m.from, job.raw.get(m.card.id, {}))})
	for x in groups:
		x.line = (AWAY_CARD if x.cards.size() == 1 else AWAY_CARDS) % job.g.w.by_id[x.who].name
	_finish(job, "missed", [], groups)


## Whether a card says anything about the Demon: it names them, it's a night's watch on the block they live on (whose card names who left in its
## fields, and who stayed in only in its words), or it's a trace they left. One that doesn't can only point to them by ruling others out.
static func _about_demon(w, c: Dictionary) -> bool:
	var named: Array = c.get("subject", []) if c.get("subject", []) is Array else [c.subject]
	return w.demon_id in named or ((c.get("kind", "") == "vigil" or c.get("vigil", false)) and c.get("block", "") == w.by_id[w.demon_id].home_block) or (c.get("kind", "") == "info" and w.demon_id in Gifts.subjects(c)) or CaseMetrics.points_at_demon(w, c)


## Who but the Demon a card moved down the most, "" with nobody else in it.
static func _furthest_down(job: Dictionary, moves: Dictionary) -> String:
	var others: Array = job.people.filter(func(id): return id != job.who)
	return others.reduce(func(a, b): return b if moves[b] < moves[a] else a) if not others.is_empty() else ""


static func _finish(job: Dictionary, reason: String, cards: Array = [], away: Array = []) -> void:
	var w = job.g.w
	var who: String = "" if reason in ["knew", "unclear"] else str(job.who)
	var line: String = LINES[reason] % w.by_id[who].name if who != "" else LINES[reason]
	if reason == "missed" and not cards.is_empty():
		line += MISSED_CARDS
	elif not away.is_empty():
		line = MISSED_AWAY % w.by_id[who].name
	job.result = {"reason": reason, "who": who, "chance": snappedf(job.odds[who], 0.01) if who != "" else 0.0, "line": line,
		"cards": cards.map(func(c): return {"id": str(c.id), "text": str(c.text)}), "away": away,
		"missing": CaseMetrics.demon_evidence_unheard(w, job.g.board).slice(0, Tuning.WhyLost.CARDS_SHOWN) if reason == "unclear" else [], "caveat": CAVEAT + (CAVEAT_CARDS if not cards.is_empty() or not away.is_empty() else "")}
	job.done = true


## Each candidate's chance of being the Demon, weighing only `cards`. {} when nothing fits.
static func _chances(job: Dictionary, cards: Array) -> Dictionary:
	var odds: Dictionary = Picks.board_weighed(job.board, cards)
	if odds.is_empty():
		return {}
	var ids: Array = Solver.person_ids(odds.view)
	var out: Dictionary = {}
	for id in job.people:
		out[id] = 0.0
	var total := 0.0
	for i in mini(odds.weights.size(), odds.worlds.size()):
		var d: int = int(odds.worlds[i].get("demon", -1))
		if d >= 0 and out.has(ids[d]):
			out[ids[d]] += odds.weights[i]
			total += odds.weights[i]
	if total <= 0.0:
		return {}
	for id in out:
		out[id] /= total
	return out


static func _leader(odds: Dictionary) -> String:
	return odds.keys().reduce(func(a, b): return b if odds[b] > odds[a] else a)


## Who could still be the Demon: everyone alive at the last meeting. The game went on past every earlier death, so none of those was. Nor
## was a Demon hanged at the last one, if a Scion rose.
static func candidates(w) -> Array:
	var last: int = mini(int(w.day), int(w.max_days))   # time running out moves the day on with no meeting
	return w.npcs.filter(func(n): return (n.alive or int(n.death_day) >= last) and not (w.scion_rose != "" and n.id == str(w.scion_rose_from))).map(func(n): return n.id)


## Whom the player's last locked guess named as the Demon, or "".
static func last_guess(g) -> String:
	var locked: Array = load("res://ui/daily_guess.gd").locked(g) if not g.prediction_spoiled else []
	return str(locked[0].get("id", "")) if not locked.is_empty() else ""


## Whether the player had the Demon: the one there is now, so naming a Demon the town hanged before a Scion rose doesn't count. A case
## only filed doesn't either (Michael, Dec 26), nor one taken back. "X is evil" counts, unless their last guess was someone else.
static func knew(g) -> bool:
	var demon: String = str(g.w.demon_id)
	var guess: String = last_guess(g)
	if guess != "":
		return guess == demon
	# Taking a case back takes back every version of it, and a revision put to the town replaces the ones before it (Codex on #1533).
	var gone: Dictionary = {}
	for i in g.board.size():
		var c: Dictionary = g.board[i]
		if c.get("kind", "") == "deduction" and (c.get("withdrawn", false) or g.public_presentations.has(i + 1)):
			ProfileJudge._ancestors(g, i + 1 if c.get("withdrawn", false) else int(c.get("revises", 0)), gone)
	return g.public_presentations.keys().any(func(n):
		if int(n) < 1 or int(n) > g.board.size() or gone.has(int(n)):
			return false
		var claim: Dictionary = g.board[int(n) - 1].get("conclusion", {}) if g.board[int(n) - 1].get("kind", "") == "deduction" else {}
		return str(claim.get("type", "")) in ["evil", "demon"] and str(claim.get("a", "")) == demon)


## "lie", "broken" or "": whether what a board card says was made up, came from a gift that wasn't working, or neither. Checked against what the
## game holds as true, for every kind of statement that can be false (Codex and Bailiff on #1533):
##   readings      the reader's own record. One they never had is a lie, whoever put it in their mouth: evil's inventions for the dead, at
##                 the meeting or in talk, and its answers to someone else's (Evil.dead_invention, RelayContest). Taking a claim back
##                 changes nothing: the reading was true or it wasn't.
##   messages      a Medium's own record, and what the message passes on. A broken Medium's false message is broken, whatever it seemed to hear.
##   sightings     at night, by whom they say they saw; a stolen face they really saw isn't a lie
##   homes         "I was home" and "I was out", by where they were; "they stayed in", by whether they watched
##   duties        "I kept watch", "I stood guard", "I was hearing a confession", by whether that was their gift's work that night
##   own faces     by whether they saw it
##   gifts         a claim to one they don't hold, a good soul's safety lie included
##   Burdens       a claim to one they don't hold
## Not counted: opinions, hints and refusals, which state nothing; where people were by day; and a working gift's reading of a Red Herring or a
## Marked soul, which nobody could have known was wrong.
static func falsehood(w, card: Dictionary) -> String:
	var n = w.by_id.get(str(card.get("source", "")))
	var night: int = int(card.get("day", -1)) if int(card.get("phase", -1)) == C.NIGHT else -1
	var who: Array = card.get("subject", []) if card.get("subject", []) is Array else [card.subject]
	match str(card.get("kind", "")):
		"info":
			return _reading(w, n, card)
		"sighting":
			if night < 0 or who.is_empty() or str(card.get("source", "")) == "player":
				return ""
			if n != null and who[0] == n.id:
				return _own_night(w, n, card, night)
			# Passed on unnamed: by whether anyone saw it.
			return "" if ([n] if n != null else w.npcs).any(func(x): return _holds(w, x, "saw", night, str(who[0]), str(card.get("block", "")))) else "lie"
		"alibi":
			if n == null or night < 0 or who.is_empty():
				return ""
			if card.get("witness", false):
				return "" if _holds(w, n, "stayed_in", night, str(who[0])) else "lie"
			if str(card.get("duty", "")) == "confession" and not _on_duty(w, n, "confessor", night):
				return "lie"   # "I was abroad hearing a confession"
			var was: String = str(n.history.get(w.time_key(night, C.NIGHT), ""))
			return "lie" if who[0] == n.id and was != "" and was.begins_with("home:") != bool(card.get("home", false)) else ""
		"own_face":
			return "" if n == null or night < 0 or _holds(w, n, "own_face", night, n.id) else "lie"
		"claim":
			return "lie" if n != null and who == [n.id] and str(card.get("role", "")) not in [str(n.role), Picks._dealt_role(w, n)] else ""
		"secret":
			var owner = w.by_id.get(str(card.get("owner", "")))
			return "lie" if owner != null and card.get("burden", false) and str(card.get("mod", card.get("secret_kind", ""))) != str(owner.secret_mod) else ""
	return ""


## Whether `n` really saw it. By their memory, and by the game's log: someone freed from a Revenant's curse has forgotten what they saw
## while it lasted, but what they said of it is still on the board (stand-in review of #1533).
static func _holds(w, n, kind: String, night: int, who: String, block: String = "") -> bool:
	if n.beliefs.any(func(b): return str(b.get("kind", "")) == kind and not b.get("fake", false) and int(b.get("day", -1)) == night and str(b.get("who", "")) == who \
			and (kind != "saw" or (int(b.get("phase", -1)) == C.NIGHT and str(b.get("block", "")) == block))):
		return true
	var logged: String = {"saw": "night_sighting", "stayed_in": "night_alibi", "own_face": "own_face"}[kind]
	return w.dlog.entries.any(func(x): return x.type == logged and x.actor == n.id and int(x.day) == night and (kind == "own_face" or x.target == who) \
		and (kind != "saw" or str(x.data.get("block", "")) == block))


## Whether `n` had this gift's work that night. Evil has none, nor has a good soul a Revenant has turned, whatever gift they held before.
static func _on_duty(w, n, gift: String, night: int) -> bool:
	return str(n.role) == gift and not Picks._evil_then(w, n.id, {"day": night, "phase": "night"})


static func _reading(w, n, card: Dictionary) -> String:
	# Passed on unnamed, it could be anyone's who read the same: true if any of theirs was, and a lie only if all of them were.
	var found: Array = []
	for x in ([n] if n != null else w.npcs):
		for e in Picks.own_readings(x, str(card.get("role", ""))):
			if str(e.get("role", "")) == str(card.get("role", "")) and int(e.get("day", -1)) == int(card.get("day", -1)) and Social.reading_data_key(e.get("data", {})) == Social.reading_data_key(card.get("data", {})):
				found.append(_entry(w, x, e))
	return "" if "" in found else "broken" if "broken" in found else "lie"


## One reading in its reader's own record (`n`).
static func _entry(w, n, e: Dictionary) -> String:
	var item: Dictionary = e.get("data", {}).get("item", {})
	if e.get("fake", false):
		return "lie" if item.get("lie", true) else ""   # a lying Medium can still pass on something true
	if not e.get("true", true) and _was_broken(w, n, e):
		return "broken"
	if item.get("lie", false):
		return "lie"   # a sound Medium, told a lie by the evil dead
	if item.get("entry", null) is Dictionary:
		var dead = w.by_id.get(str(e.data.get("dead", "")))
		return _entry(w, dead, item.entry) if dead != null else ""
	# False from a working gift: a Red Herring, or a Marked soul registering as evil. Nobody lied, and nothing was broken.
	return ""


## Whether `n`'s gift wasn't working when it took reading `e`. The reason kept on the reading isn't enough: a poisoned Gravedigger's
## reading of a Marked soul keeps the Marked one (stand-in review of #1533). Poison and a fallen omen last from one night to the next.
static func _was_broken(w, n, e: Dictionary) -> bool:
	if n.secret_mod == "delusional" or str(e.get("why", "")).split(" ")[0].trim_suffix(";") in ["poisoned", "delusional"]:
		return true
	var night: int = int(e.get("day", -1)) - (1 if e.has("phase") and int(e.phase) != C.NIGHT else 0)
	return w.omen_nights.any(func(o): return int(o.night) == night) or w.dlog.entries.any(func(x): return x.type == "poison" and x.target == n.id and int(x.day) == night)


## What someone says of their own night. A duty ("I kept watch", "I stood guard", "I walked the lamps") is false from anyone without that
## gift; any other outing is false from someone who was home.
static func _own_night(w, n, card: Dictionary, night: int) -> String:
	var duty: String = "warden" if card.has("guard_claim") else str(card.get("duty", "nightwatch")) if card.get("watch_claim", false) or card.get("duty_claim", false) else ""
	if duty != "":
		return "" if _on_duty(w, n, duty, night) else "lie"
	return "lie" if str(n.history.get(w.time_key(night, C.NIGHT), "")).begins_with("home:") else ""
