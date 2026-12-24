## The case's score (Michael, Dec 24; docs/design/scoring.md): everything that earns points, and what this case earned.
## Works from the finished game and changes nothing in it. The sheet that shows it is ui/reveal/score_view.gd.
## Only what went right scores, and nothing is ever taken away. The points are placeholders (Michael, Dec 24: "Don't
## worry too much about the numbers for the moment"), and the words are drafts for Michael.
extends RefCounted

const C = preload("res://sim/content.gd")

## Saved with every score. Raise it whenever POINTS or a rule below changes, so an old score is known for what it is:
## Past Cases shows a case's score as it was earned, and never works it out again.
const VERSION := 1

## Each objective: its group on the sheet, and its points (each, where it can be earned more than once).
const POINTS := {
	"demon_hanged": ["town", 100],
	"days_left": ["town", 15],
	"good_alive": ["town", 5],
	"minion_hanged": ["town", 20],
	"named_demon": ["guesses", 30],
	"named_minion": ["guesses", 15],
	"named_evil": ["guesses", 8],       # evil, but not the kind you said
	"changes_unused": ["guesses", 5],
	"ward_held": ["deeds", 15],
	"last_day": ["deeds", 15],
	"eyes_open": ["deeds", 10],
	"man_about_town": ["extras", 5],
	"lay_of_the_land": ["extras", 5],
	"good_judgement": ["extras", 5],
	"well_liked": ["extras", 5],
}
const GROUPS := {"town": "The town", "guesses": "Your guesses", "deeds": "Deeds", "extras": "For the love of it"}
const ON_THE_RIGHT := ["guesses", "extras"]
## Bonuses worth telling a player about when they weren't earned. Never the Demon, a Minion or a guess.
const STILL_TO_EARN := {"ward_held": "A ward that held", "eyes_open": "Eyes still open", "man_about_town": "Man About Town",
	"lay_of_the_land": "Lay of the Land", "good_judgement": "Good Judgement", "well_liked": "Well Liked"}
## The living's average rapport with you that counts as being well liked.
const WELL_LIKED := 0.65


## {"version", "total", "groups": [{"title", "got", "right", "rows": [{"id", "what", "how", "points"}]}], "missed": [names]}.
## `picks` is the last guess locked in the daily window (DailyGuess.locked: the Demon's circle, then the Minions'), and
## `changes_left` how many changes of the Demon were never used, and `locked_day` the day of that last guess.
static func build(g, picks: Array, changes_left: int, locked_day: int) -> Dictionary:
	var rows: Array = _town(g.w) + _deeds(g.w) + _extras(g)
	if not g.prediction_spoiled:   # the hidden grimoire was opened: the guesses prove nothing
		rows += _guesses(g.w, picks, changes_left, locked_day)
	var groups: Array = []
	for key in GROUPS:
		var mine: Array = rows.filter(func(r): return POINTS[r.id][0] == key)
		if not mine.is_empty():
			groups.append({"title": GROUPS[key], "right": key in ON_THE_RIGHT, "rows": mine, "got": mine.reduce(func(n, r): return n + r.points, 0)})
	var earned: Array = rows.map(func(r): return r.id)
	return {"version": VERSION, "total": groups.reduce(func(n, x): return n + x.got, 0), "groups": groups,
		"missed": STILL_TO_EARN.keys().filter(func(id): return not id in earned).map(func(id): return STILL_TO_EARN[id])}


static func _row(id: String, what: String, how: String, times: int = 1) -> Dictionary:
	return {"id": id, "what": what, "how": how, "points": int(POINTS[id][1]) * times}


static func _town(w) -> Array:
	var out: Array = []
	if w.winner == "good":
		out.append(_row("demon_hanged", "The Demon hanged", "%s, on day %d" % [w.demon().name, w.day]))
		var left: int = w.max_days - w.day
		if left > 0:
			out.append(_row("days_left", "A day to spare" if left == 1 else "%d days to spare" % left, "The town had until day %d" % w.max_days, left))
		var living: int = w.living_good().size()
		if living > 0:
			out.append(_row("good_alive", "Good souls living", "%d of %d" % [living, w.npcs.filter(func(n): return not n.is_evil()).size()], living))
	# A Scion hanged as the Demon is the Demon's hanging, not a Minion's.
	var hanged: Array = w.npcs.filter(func(n): return n.id in w.initial_minion_ids and n.id != w.demon_id and not n.alive and n.death_cause == "executed")
	if not hanged.is_empty():
		out.append(_row("minion_hanged", "A Minion hanged" if hanged.size() == 1 else "%d Minions hanged" % hanged.size(), _names(hanged), hanged.size()))
	return out


## The guesses score win or lose (docs/design/scoring.md, principle 4).
static func _guesses(w, picks: Array, changes_left: int, locked_day: int) -> Array:
	var out: Array = []
	for i in picks.size():
		var n = w.by_id.get(str(picks[i].get("id", "")))
		if n == null:
			continue
		var type: String = str(picks[i].get("type", ""))
		# Whoever was the Demon at any time counts, a first Demon already hanged or a risen Scion (the Scion credit rule).
		if i == 0 and n.id in [w.demon_id, w.first_demon_id]:
			out.append(_row("named_demon", "You named the Demon", n.name))
		elif i > 0 and n.id in w.initial_minion_ids and type == _dealt_role(w, n):
			out.append(_row("named_minion", "You named a Minion", "%s, the %s" % [n.name, C.role_name(type)]))
		elif evil_when(n, locked_day):
			var truly: String = "%s was the %s" % [n.name, C.role_name(_dealt_role(w, n))]
			var said: String = type if type != "" else ("demon" if i == 0 else "")
			if n.turned_day >= 0:
				truly = "%s was turned by the Revenant's curse" % n.name
			elif said != "" and said != _dealt_role(w, n):
				truly += ", not the " + C.role_name(said)
			out.append(_row("named_evil", "Evil, but not that kind" if said != "" else "You knew them for evil", truly))
	if changes_left > 0 and not picks.is_empty() and str(picks[0].get("id", "")) != "":
		out.append(_row("changes_unused", "Sure of yourself", "You changed your mind about the Demon only once" if changes_left == 1 else "You never changed your mind about the Demon", changes_left))
	return out


## Whether they were evil when the guess of `day` was locked, after that day's meeting and before its hanging. The
## Revenant turns someone at its own hanging, so a guess that day came first; a totem burned that day came before it.
static func evil_when(n, day: int) -> bool:
	if n.turned_day < 0:
		return n.is_evil()
	return n.turned_day < day and (n.freed_day < 0 or n.freed_day > day)


## The part they were dealt: a risen Scion has the Demon's role by the end.
static func _dealt_role(w, n) -> String:
	return "scion" if n.id == w.scion_rose else str(n.role)


static func _deeds(w) -> Array:
	var out: Array = []
	var saves: int = w.ward_saves.size()
	if saves > 0:
		out.append(_row("ward_held", STILL_TO_EARN.ward_held, "It saved %s" % _names(w.npcs.filter(func(n): return w.ward_saves.any(func(s): return s.target == n.id))), saves))
	if w.winner == "good" and w.living().size() + 1 <= 3:
		out.append(_row("last_day", "Won at the last", "Only three were left"))
	var eyes: Array = w.living_good().filter(func(n): return str(C.ROLES[n.role].get("kind", "")) == "info" and not C.ROLES[n.role].get("first_night", false))
	if not eyes.is_empty():
		out.append(_row("eyes_open", STILL_TO_EARN.eyes_open, ("%s, the %s, lived to the end" % [eyes[0].name, C.role_name(eyes[0].role)]) if eyes.size() == 1 else "%s lived to the end" % _names(eyes)))
	return out


static func _extras(g) -> Array:
	var w = g.w
	var out: Array = []
	if w.npcs.all(func(n): return n.talked_day >= 0):
		out.append(_row("man_about_town", STILL_TO_EARN.man_about_town, "You spoke with everyone in private"))
	if w.npcs.all(func(n): return n.haunts.all(func(l): return l in g.known_haunts.get(n.id, []))):
		out.append(_row("lay_of_the_land", STILL_TO_EARN.lay_of_the_land, "You learned where everyone spends their time"))
	# It takes at least one vote to hang: never voting isn't judgement.
	var hung: Array = g.influence.events.filter(func(e): return e.kind == "ballot" and e.data.player_yes)
	if not hung.is_empty() and hung.all(func(e): return e.data.evil):
		out.append(_row("good_judgement", STILL_TO_EARN.good_judgement, "You never voted to hang a good soul"))
	var living: Array = w.living()
	if not living.is_empty() and living.reduce(func(sum, n): return sum + n.trust, 0.0) / living.size() >= WELL_LIKED:
		out.append(_row("well_liked", STILL_TO_EARN.well_liked, "The town is fond of you"))
	return out


static func _names(people: Array) -> String:
	var names: Array = people.map(func(n): return n.name)
	return names[0] if names.size() == 1 else ", ".join(PackedStringArray(names.slice(0, -1))) + " and " + names[-1]
