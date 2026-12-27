## The case-board card model: what time a card belongs to, which board view it lives in,
## which rows it appears on, and the markers it puts on the Places & sightings view.
## Pure functions over card dictionaries, so the board layout can be tested headless.
##
## Times:
##   card["when"]    = {day, phase}: the canonical time, when the thing happened (a Seer
##                     reading on night 1 sits at N1 however late you heard of it). Things
##                     that are themselves acts of speech (a claim, an opinion) happened
##                     when they were said.
##   card["learned"] = [{day, phase, via, public}]: every time you heard of it, in order
##                     (the same fact told privately and then to the whole town is one card
##                     with two disclosures).
extends RefCounted

const Gifts = preload("res://sim/gifts.gd")

const C = preload("res://sim/content.gd")

## Board views. "theory" (your deductions) lives in the tray and can be pinned to any view.
const VIEWS = ["places", "statements"]
const VIEW_NAMES = {"places": "Places & sightings", "statements": "Statements", "all": "All cards"}

## Kinds the filter menus offer in each view.
const VIEW_KINDS = {
	"places": ["sighting", "conversation", "vigil", "alibi", "trace", "totem", "ward", "scorched_sigil"],
	"statements": ["home", "haunt", "info", "claim", "claim_withdrawn", "town_hall", "hint", "refusal", "opinion", "accusation", "secret", "case",
		"nomination", "execution", "death", "quiet", "martyr", "curse", "curse_lifted", "omen", "silenced", "knell"],
	"all": ["home", "haunt", "sighting", "conversation", "vigil", "alibi", "trace", "totem", "ward", "scorched_sigil", "info", "claim", "claim_withdrawn", "town_hall", "hint", "refusal",
		"opinion", "accusation", "secret", "nomination", "execution", "death", "quiet", "martyr", "curse", "curse_lifted", "omen", "silenced", "knell", "deduction"],
}

const PROCESS_KINDS = ["nomination", "execution", "death", "quiet", "martyr", "curse", "curse_lifted", "omen", "silenced", "knell"]

## Kinds with no filter of their own: they show under another's. A scorched sigil is what a ward
## leaves when someone is attacked, so "ward" shows both (Michael, Dec 22).
## A claim taken back shows with the claims (sim/take_back.gd).
const FILED_UNDER = {"scorched_sigil": "ward", "claim_withdrawn": "claim"}

## Facts that can reach you more than once (told privately, then publicly; relayed by
## someone else): repeats add a disclosure to the existing card instead of a new card.
const MERGE_KINDS = ["claim", "info", "town_hall", "sighting", "alibi", "home", "work", "haunt", "trait", "bond"]

## How what a card says reached you, for the case-board visuals rework. Scaffolding only:
## no view reads it yet (BACKLOG.md "Case board visuals"; the badge layout comes first).
##   "private": told to you one-to-one (a conversation, an approach); nobody has said it
##              to the town yet, as far as you've heard.
##   "public":  you heard it at a meeting (said to everyone), at least once.
##   "":        your own observations and setup facts (nobody told you).
static func disclosure_scope(card: Dictionary) -> String:
	var told: Array = card.get("learned", []).filter(func(d): return d.get("via", "") not in ["", "player", "town"])
	if told.is_empty():
		return ""
	return "public" if told.any(func(d): return d.get("public", false)) else "private"

static func shared_privately(card: Dictionary) -> bool:
	return disclosure_scope(card) == "private"

## Badge ids a card would carry, in display order. confidential: card numbers you
## promised to keep quiet (Game.confidences). Tavern gossip leads: it is the badge that
## says the card can't go in the Case Workshop (Michael, Dec 16).
static func badges(card: Dictionary, confidential: Dictionary = {}) -> Array:
	var out: Array = []
	if _rumour(card):
		out.append("tavern_gossip")
	if shared_privately(card):
		out.append("private")
	if confidential.has(card.get("n", 0)):
		out.append("confidential")
	return out

static func view_of(card: Dictionary) -> String:
	var k: String = card.get("kind", "")
	if k == "deduction":
		return "theory"
	if k in PROCESS_KINDS:
		return "process"
	for v in VIEWS:
		if k in VIEW_KINDS[v]:
			return v
	return "statements"

## The view that shows a card. Cards still record "process" for the town's business, as they did when that was a view of its
## own; Statements shows it now (Michael, Dec 26).
static func shown_in(card: Dictionary) -> String:
	var v: String = str(card.get("view", view_of(card)))
	return "statements" if v == "process" else v

## The canonical time: when it happened.
static func when(card: Dictionary, learned_day: int, learned_phase: int) -> Dictionary:
	var k: String = card.get("kind", "")
	if k == "death":
		return {"day": card.get("night", card.get("day", learned_day) - 1), "phase": C.NIGHT}
	if k in ["info", "quiet"] and not (k == "info" and card.has("phase")):
		return {"day": card.get("night", card.get("day", learned_day)), "phase": C.NIGHT}
	if card.has("phase") and card.get("phase", -1) >= 0 and card.has("day"):
		return {"day": card["day"], "phase": card["phase"]}
	return {"day": learned_day, "phase": learned_phase}

## The board's Meeting column, between Evening and Night (Michael, Dec 26). Only a place on the board: the simulation has
## no such phase, and no card stores it.
const MEETING = 4
const MEETING_KINDS = ["nomination", "execution", "martyr", "curse", "silenced"]
const NIGHT_KINDS = ["omen", "knell"]

## Where Statements shows a card that happened at `t`: what was said or done at the town meeting goes in the Meeting column.
static func board_time(card: Dictionary, t: Dictionary) -> Dictionary:
	var k: String = str(card.get("kind", ""))
	if k in NIGHT_KINDS:
		return {"day": int(card.get("from_night", card.get("day", t["day"]))), "phase": C.NIGHT}
	if k in MEETING_KINDS and int(t["phase"]) == C.EVENING:   # someone found silenced on waking stays in the morning (Codex on #1530)
		return {"day": card.get("day", t["day"]), "phase": MEETING}
	if int(t["phase"]) != C.EVENING:
		return t
	# Told in private that evening and again at the meeting, it stays with the evening.
	for d in card.get("learned", []):
		if int(d.get("day", -1)) == int(t["day"]) and int(d.get("phase", -1)) == C.EVENING:
			return {"day": t["day"], "phase": MEETING} if d.get("public", false) else t
	return t

## Sort key / column key for a time.
static func time_key(t: Dictionary) -> String:
	return "%d:%d" % [t["day"], t["phase"]]

static func time_order(t: Dictionary) -> int:
	return t["day"] * 10 + t["phase"]

static func time_label(t: Dictionary) -> String:
	if t["phase"] == C.NIGHT:
		return "N%d" % t["day"]
	if t["phase"] == MEETING:
		return "D%d Mtg" % t["day"]
	return "D%d%s" % [t["day"], ["M", "A", "E"][clampi(t["phase"], 0, 2)]]

## People a card is about (not who said it): subjects, plus everyone a reading names.
## Presentation only: each person's home block, set by Game.new_case, so a reading about a
## block's residents counts as about them (52102 finding 5). The simulation never reads it.
static var homes: Dictionary = {}

static func about(card: Dictionary) -> Array:
	var out: Array = card.get("subject", []).duplicate()
	if str(card.get("kind", "")) in ["info", "report"] and C.has_role_def(str(card.get("role", ""))):
		var rdef = C.role_def(str(card.get("role", "")))
		var blk: String = rdef.residents_block(card.get("data", {})) if rdef != null else ""
		if blk != "":
			for id in homes:
				if homes[id] == blk and not (id in out):
					out.append(id)
	var d: Dictionary = card.get("data", {})
	for key in ["pair", "nbrs", "seen", "trio"]:
		for x in d.get(key, []):
			if not (x in out):
				out.append(x)
	if str(card.get("role", "")) == "wakeman" and str(d.get("who", "")) != "" and not (d["who"] in out):
		out.append(d["who"])   # seen out or not, it's about them
	for key2 in ["executed", "nominator", "nominee", "person"]:
		if d.has(key2) and str(d[key2]) != "" and not (d[key2] in out):
			out.append(d[key2])
	if card.has("nominee") and not (card["nominee"] in out):
		out.append(card["nominee"])
	return out

## Where people were, as markers for the Places & sightings view:
## [{who, block, loc, time, mark}] with mark "solid" (you saw it), "hollow" (someone told
## you), "ability" (a gift's report: a Night Watch's list of who passed), "trace" (physical
## evidence, no person).
static func place_markers(card: Dictionary, learned_day: int = -1, learned_phase: int = -1) -> Array:
	var k: String = card.get("kind", "")
	var t: Dictionary = card.get("when", when(card, learned_day, learned_phase))
	var src: String = card.get("source", "")
	var out: Array = []
	# An unnamed relay has no source, yet someone told you (Michael, Nov 28): never firsthand.
	var firsthand = src in ["player", "evidence", ""] and not card.get("anonymous", false)
	var is_rumour = card.get("tavern_gossip", false) or src == "rumour"
	var witness_mark: String = "solid" if firsthand else ("dotted" if is_rumour else "hollow")
	match k:
		"sighting", "conversation":
			# A conversation is drawn as a small node bridging the two people's own sightings
			# (ui/board_view.gd), not as two more full dots (Nov 10).
			for who in card.get("subject", []):
				out.append({"who": who, "block": card.get("block", ""), "loc": card.get("loc", ""), "time": t,
					"mark": "convo" if k == "conversation" and not is_rumour and not card.get("anonymous", false) else witness_mark})
		"alibi":
			# Someone says they were home: a square, not a sighting's circle.
			var who2: String = card.get("subject", [""])[0]
			out.append({"who": who2, "block": card.get("block", ""), "loc": "home_" + who2, "time": t, "mark": "dotted" if is_rumour else "home", "home": true})
		"vigil":
			out.append({"who": "", "block": card.get("block", ""), "loc": "", "time": t, "mark": "solid"})
		"trace", "totem", "ward", "scorched_sigil":
			out.append({"who": "", "block": card.get("block", ""), "loc": card.get("loc", ""), "time": t, "mark": "trace"})
		"info":
			var d: Dictionary = card.get("data", {})
			if card.get("role", "") == "nightwatch" and d.has("block"):
				for who3 in d.get("seen", []):
					out.append({"who": who3, "block": d["block"], "loc": "", "time": t, "mark": "dotted" if is_rumour else "ability"})
			elif card.get("role", "") == "wakeman" and d.has("block"):
				if d.get("out", false):   # someone not seen out is placed nowhere
					out.append({"who": str(d.get("who", "")), "block": d["block"], "loc": "", "time": t, "mark": "dotted" if is_rumour else "ability"})
			elif card.get("role", "") in ["dowser", "diviner"] and d.has("block"):
				# One node for the reading, on the Dowser (their icon and "evil / scanned");
				# the tooltip names the group. Not a dot per person: those read as a crowd.
				out.append({"who": src if src != "rumour" else "", "block": d["block"], "loc": "", "time": t, "mark": "dotted" if is_rumour else "dowser"})
	return out

## The rows a card appears on in a view (row ids: person ids, or block ids in Places
## when rows are places). "town" = a row for events about nobody in particular.
static func rows_for(card: Dictionary, view: String, rows_by: String = "place") -> Array:
	match view:
		"places":
			var out: Array = []
			for m in place_markers(card):
				var r: String = m["who"] if rows_by == "person" else m["block"]
				if r != "" and not (r in out):
					out.append(r)
			if out.is_empty() and rows_by == "person":
				out.append("town")
			return out
		"statements":
			# A nomination and its vote are one card, on the nominee's row (Michael, Dec 26; replaces his Dec 7 choice to
			# show it on the nominator's and every voter's row too).
			if card.get("kind", "") == "nomination" and card.get("nominee", "") != "":
				return [card["nominee"]]
			if card.get("kind", "") == "omen":
				return ["town"]
			var ab: Array = about(card)
			if ab.is_empty():
				ab = card.get("beside", [])   # a fact told late sits with the first of that reading
			return ab if not ab.is_empty() else ["town"]
	return []

## Cards with each fact told late moved to just after the first card from its reading (Michael, Dec 25).
static func with_late_beside(cards: Array) -> Array:
	if not cards.any(func(c): return c.has("late_of")):
		return cards
	var late: Dictionary = {}
	var here: Array = cards.map(func(c): return c.get("n", 0))
	for c in cards:
		if c.has("late_of") and c["late_of"] in here:
			late[c["late_of"]] = c
	var out: Array = []
	for c in cards:
		if c.has("late_of") and c["late_of"] in here:
			continue
		out.append(c)
		if late.has(c.get("n", 0)):
			out.append(late[c["n"]])
	return out

## What ties the two cards of one reading together, for tooltips, lists and the profile; "" for any other card.
## Wording approved by Michael, Dec 25.
const LATE_TAB = "kept back"
static func late_note(card: Dictionary) -> String:
	if card.get("late", false):
		return "Kept back from the first night" + ("; goes with #%d" % card["late_of"] if card.has("late_of") else "")
	if card.has("late_card"):
		return "They kept something back: see #%d" % card["late_card"]
	return ""

## A one-line summary for the board's day-level zoom.
static func short_text(card: Dictionary, names: Dictionary) -> String:
	var k: String = card.get("kind", "")
	var nm = func(id): return names.get(id, id)
	var src: String = nm.call(card.get("source", ""))
	match k:
		"info":
			return Gifts.short_text(card.get("role", ""), card.get("data", {}), src, nm)
		"claim":
			if card.get("source", "") == "rumour" or card.get("tavern_gossip", false):
				return "Rumour: %s in town" % C.role_name(card.get("role", ""))
			return "%s claims %s" % [src, C.role_name(card.get("role", ""))]
		"town_hall":
			var th_rs: Array = card.get("roles", [])
			if th_rs.size() == 2:
				return "Town Hall: %s or %s" % [C.role_name(th_rs[0]), C.role_name(th_rs[1])]
		"nomination":
			return nomination_text(card, nm)
		# Board-card wording (Michael, Nov 18): the fewest words that carry the fact. The
		# card's column already says when, so these leave the time out.
		"accusation":
			# Two kinds of card share the kind but aren't accusations (Steward, Nov 19): a
			# relayed reading, and a counter-claim to someone's gift.
			if card.get("relay", false):
				return "%s relays a %s reading: %s" % [src, C.role_name(card.get("role", "")), _subjects(card, nm)]
			if str(card.get("text", "")).contains("'s claim of the ") and str(card.get("text", "")).contains(" is false"):
				return "%s: %s's claim is false" % [src, _subjects(card, nm)]
			return "%s accused %s" % [src, _subjects(card, nm)]
		"opinion":
			# Only a known stance is shortened: "distrusts" and "warned you about" cards carry
			# no stance, and their own text is already short (Codex on #250).
			if str(card.get("text", "")).contains("vouches"):
				return "%s vouches for %s" % [src, _subjects(card, nm)]
			if card.get("stance", "") in ["for", "against"]:
				return "%s %s %s" % [src, "speaks up for" if card.stance == "for" else "speaks against", _subjects(card, nm)]
		"alibi":
			if card.has("block"):
				# Who it's about, not who said it: an admitted outing says "out", and a
				# witness's word for someone else names the witness (Codex on #256).
				var about: String = _subjects(card, nm)
				var said: String = "" if str(card.get("source", "")) in card.get("subject", []) else ", says %s" % src
				if not card.get("home", true) and not C.BLOCKS.has(str(card.block)):
					# An admission that names no place ("Fine, I was out"; the caught-out ladder).
					return "%s: out that night%s" % [about, said]
				if not card.get("home", true):
					# An excuse that names no place ("Fine, I was out"; Beadle's caught-out ladder).
					if str(card.block) == "":
						return "%s: out%s" % [about, said]
					return "%s: out on %s%s" % [about, C.block_name(card.block), said]
				return "%s: home, %s%s" % [about, C.block_name(card.block), said]
		"sighting":
			if card.has("loc"):
				return "%s %sat %s" % [_subjects(card, nm), "working " if card.get("work_sighting", false) else "", C.loc_name(card.loc)]
		"conversation":
			if card.has("loc"):
				return "%s talking at %s" % [_subjects(card, nm), C.loc_name(card.loc)]
		"death":
			return "%s killed%s" % [_subjects(card, nm), (", %s" % C.block_name(card.block)) if card.has("block") else ""]
		"execution":
			return "%s executed" % _subjects(card, nm)
		"quiet":
			return "Nobody died"
		"hint":
			var pkg: String = str(card.get("package", ""))
			# The family's card form (Michael's names, Nov 18; sim/content.gd HINT_PACKAGES).
			var gist: String = str(C.HINT_PACKAGES.get(pkg, {}).get("card", ""))
			if gist != "":
				# Tavern gossip isn't the person's own hint, so it keeps its "Rumour:" (Codex on #256).
				return ("Rumour: %s, %s" if _rumour(card) else "%s hints: %s") % [_subjects(card, nm), gist]
		# Burden cards keep their full text: the flavour secrets' short forms retired with the
		# Burdens rework (insomnia, smuggling, debt).
	# No short form: the full text, which the card cuts to fit and ends in "…".
	return card.get("text", "")

## Whether a card came from tavern gossip rather than from the person it's about.
static func _rumour(card: Dictionary) -> bool:
	return str(card.get("source", "")) == "rumour" or card.get("tavern_gossip", false)

## A card's subjects by name: "Greta", "Merrin and Isolde".
static func _subjects(card: Dictionary, nm: Callable) -> String:
	var subs = card.get("subject", [])
	if subs is String:
		return nm.call(subs)
	var named: Array = subs.map(func(x): return nm.call(x))
	if named.size() == 2:
		return "%s and %s" % named
	return ", ".join(PackedStringArray(named))


## A nomination card's face (wording approved, Michael, Dec 7). Who nominated whom, the count for and
## against (the player's own vote counted in, as the town saw it), and how it ended: the day's
## outcome once the meeting closes, the vote's until then.
const NOMINATION_OUTCOME = {"hanged": "hanged", "failed": "not hanged", "spared": "on the block; a Martyr died instead",
	"on_block": "on the block", "tie": "tied", "short_of_block": "short of the block", "fails": "too few votes",
	"struck": "granted Clemency"}

## "Edda nominated Nisha", with how it ended as the small second line.
static func nomination_head(card: Dictionary, nm: Callable) -> String:
	var by: String = str(card.get("nominator", ""))
	var out: String = str(card.get("outcome", ""))
	var end: String = NOMINATION_OUTCOME.get("struck" if str(card.get("vote_outcome", "")) == "struck" else out if out != "" else str(card.get("vote_outcome", "")), "")
	return "%s nominated %s" % ["You" if by == "player" else str(nm.call(by)), nm.call(card.get("nominee", ""))] + ("\n(%s)" % end if end != "" else "")

static func nomination_text(card: Dictionary, nm: Callable) -> String:
	var by: String = str(card.get("nominator", ""))
	var who: String = "You" if by == "player" else str(nm.call(by))
	var pv: String = str(card.get("player_vote", ""))
	var yes: int = card.get("yes", []).size() + (1 if pv == "yes" else 0)
	var no: int = card.get("no", []).size() + (1 if pv == "no" else 0)
	# Clemency first: its card is also settled as "spared", which otherwise reads as the Martyr
	# case (Codex on #825).
	if str(card.get("vote_outcome", "")) == "struck":
		return "%s nominated %s: %s" % [who, nm.call(card.get("nominee", "")), NOMINATION_OUTCOME["struck"]]
	var out: String = str(card.get("outcome", ""))
	var end: String = NOMINATION_OUTCOME.get(out if out != "" else str(card.get("vote_outcome", "")), "")
	return "%s nominated %s: %d for, %d against%s" % [who, nm.call(card.get("nominee", "")), yes, no, (" (%s)" % end) if end != "" else ""]
