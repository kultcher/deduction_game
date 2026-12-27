## "Why you lost" (Michael, Dec 26; docs/design/scoring.md, section 6): what the player's own board pointed to when the town fell, and
## the cards that told the most. Only on a loss, only once the game is over, and it changes nothing in the game.
##
## It's an estimate and says so: the average listener weighs everything on the board, and nobody can say a card would have won.
## The first of these that fits is the reason:
##   knew        the last locked guess, or a case put to the town, named the Demon
##   unclear     nobody stood out
##   missed      the Demon stood out: the cards that pointed there most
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
const Picks = preload("res://game/card_picks.gd")
const ProfileJudge = preload("res://game/profile_judge.gd")
const Live = preload("res://game/workshop_canvas.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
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
const CAVEAT := "This is only an estimate. Showing the town these cards might not have changed the ending."


## A job to step. Its `result` is {} for a win, or when the board can't be judged; otherwise plain data, safe to save:
## {"reason", "who" (an id, "" for knew and unclear), "chance", "line", "cards": [{"id", "text"}], "missing" (for unclear: true evidence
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
	for c in job.view.cards:
		if c.id in job.board.cards and falsehood(g.w, c) != "":
			job.untrue[c.id] = falsehood(g.w, c)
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
	job["none"] = _chances(job, []).get(job.who, 1.0 / job.people.size())
	job["moved"] = []
	job.todo = cards


## How far a card moved the chance: the average of what it says alone and what's undone without it. Taking cards out one at a time isn't
## enough, since each of three that agree looks worthless.
static func _weigh_card(job: Dictionary, card: Dictionary) -> void:
	var without: Dictionary = _chances(job, job.board.cards.filter(func(id): return id != card.id))
	var alone: Dictionary = _chances(job, [card.id])
	var moved: float = (job.odds[job.who] - without.get(job.who, job.odds[job.who]) + alone.get(job.who, job.none) - job.none) / 2.0
	if moved >= Tuning.WhyLost.CARD_MIN:
		job.moved.append({"card": card, "moved": moved})


static func _show(job: Dictionary) -> void:
	job.moved.sort_custom(func(a, b): return a.moved > b.moved)
	var cards: Array = job.moved.map(func(m): return m.card)
	if job.who == str(job.g.w.demon_id):
		_finish(job, "missed", cards.slice(0, Tuning.WhyLost.CARDS_SHOWN))
	elif cards.is_empty():
		_finish(job, "luck")   # several small lies did it together: no one of them was to blame
	else:
		_finish(job, job.untrue[cards[0].id], cards.slice(0, 1))


static func _finish(job: Dictionary, reason: String, cards: Array = []) -> void:
	var w = job.g.w
	var who: String = "" if reason in ["knew", "unclear"] else str(job.who)
	var line: String = LINES[reason] % w.by_id[who].name if who != "" else LINES[reason]
	if reason == "missed" and not cards.is_empty():
		line += MISSED_CARDS
	job.result = {"reason": reason, "who": who, "chance": snappedf(job.odds[who], 0.01) if who != "" else 0.0, "line": line,
		"cards": cards.map(func(c): return {"id": str(c.id), "text": str(c.text)}),
		"missing": CaseMetrics.demon_evidence_unheard(w, job.g.board).slice(0, Tuning.WhyLost.CARDS_SHOWN) if reason == "unclear" else [], "caveat": CAVEAT}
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


## Whether the player had the Demon: the one there is now, so naming a Demon the town hanged before a Scion rose doesn't count. A case
## only filed doesn't either (Michael, Dec 26), nor one taken back. "X is evil" counts, unless their last guess was someone else.
static func knew(g) -> bool:
	var demon: String = str(g.w.demon_id)
	var locked: Array = load("res://ui/daily_guess.gd").locked(g) if not g.prediction_spoiled else []
	var guess: String = str(locked[0].get("id", "")) if not locked.is_empty() else ""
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


## "lie", "broken" or "": whether what this card says was made up, or came from a gift that wasn't working. Readings, a Medium's
## included, and night sightings. A true reading of someone who registers wrong is neither.
static func falsehood(w, card: Dictionary) -> String:
	if card.has("relay_source"):
		var medium = w.by_id.get(str(card.relay_source))
		var told: Dictionary = _entry(medium, "medium", card.id) if medium != null else {}
		var item: Dictionary = told.get("data", {}).get("item", {})
		var original: Dictionary = item.get("entry", {})
		if (told.get("fake", false) and item.get("lie", true)) or original.get("fake", false):
			return "lie"   # a lying Medium can still pass on something true
		return "" if told.get("fake", false) or (told.get("true", true) and original.get("true", true)) else "broken"
	if card.kind == "report":
		var teller = w.by_id.get(str(card.source))
		var e: Dictionary = _entry(teller, str(card.get("role", "")), card.id) if teller != null else {}
		return "lie" if e.get("fake", false) else "" if e.get("true", true) else "broken"
	var n = w.by_id.get(str(card.source))
	# Owning to an outing ("I was out on Chapel Hill") is on a sighting's card too, but it isn't one.
	if card.kind != "sighting" or n == null or str(card.subject) == str(card.source) or str(card.get("role", "")) != "" or card.get("testimony_only", false) or str(card.get("observed_at", {}).get("phase", "")) != "night":
		return ""
	var saw: bool = n.beliefs.any(func(b): return str(b.get("kind", "")) == "saw" and not b.get("fake", false) and int(b.get("phase", -1)) == C.NIGHT \
		and int(b.get("day", -1)) == int(card.observed_at.day) and str(b.get("who", "")) == str(card.subject) and str(b.get("block", "")) == str(card.block))
	return "" if saw else "lie"


static func _entry(n, role: String, id: String) -> Dictionary:
	var Bridge = preload("res://game/workshop_bridge.gd")
	for e in n.info_log:
		if str(e.get("role", "")) == role and Evidence.normalize_card(Bridge._reading(n.id, e)).id == id:
			return e
	return {}
