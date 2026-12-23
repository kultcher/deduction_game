## One person's circumstantial record, for the Workshop's Circumstantial Evidence panel (Michael, Dec 22;
## playtest 32927): everything on the board about how they've behaved, in one list. It only gathers. What
## a card is worth is workshop/circumstantial.gd's (extract_hub_incidents), and depends on each listener's
## own opinions, so an item here can count, not will.
extends RefCounted

const C = preload("res://sim/content.gd")
const Live = preload("res://game/workshop_canvas.gd")

## The kinds, in the panel's order. "accusation" is listed for reference only: a case that cites one
## can't be judged ("An accusation is not evidence"; Quill, Dec 22).
const KINDS = ["vote", "nomination", "accusation", "talk", "refusal", "tie", "trait"]

## Items for `person`, oldest first: {id, kind, day, when, before, name, after, toward, counts}.
## The words are `before` + the name of `name` + `after`; `toward` is whom it was toward ("" for
## no one); `counts` is false for what's shown for reference only. `view` is the Workshop's library.
static func gather(g, view: Dictionary, person: String) -> Array:
	var out: Array = []
	var victims: Array = []
	for e in view.get("timeline", {}).get("events", []):
		if e.get("kind", "") == "demon_death":
			victims.append_array(e.get("subjects", []))
	for c in view.get("cards", []):
		if c.get("unweighable", false) or c.get("quoted", false):
			continue
		var kind: String = str(c.get("kind", ""))
		var ctx: String = str(c.get("context_kind", "")) if kind == "context" else ""
		var subjects: Array = c.get("subjects", [c.get("subject", "")])
		var at: Dictionary = c.get("observed_at", {})
		var item: Dictionary = {"id": str(c.id), "kind": "", "day": int(at.get("day", 0)), "when": "Day %d" % int(at.get("day", 0)),
			"before": "", "name": "", "after": "", "toward": "", "counts": true}
		if ctx == "vote":
			var d: Dictionary = c.get("data", {})
			var nominee: String = str(d.get("nominee", ""))
			var named: bool = str(d.get("nominator", "")) == person
			var yes: bool = person in d.get("yes", [])
			if nominee in ["", person] or not (named or yes or person in d.get("no", [])):
				continue   # how someone voted on themselves says nothing
			item.kind = "nomination" if named else "vote"
			item.before = "Nominated" if named else ("Voted to hang" if yes else "Voted to spare")
			item.name = nominee
			item.toward = nominee
		elif kind in ["location", "evening"] and str(c.get("orig_kind", "")) == "conversation" and subjects.size() == 2 and person in subjects:
			item.kind = "talk"
			item.before = "Seen talking with"
			item.name = subjects[0] if subjects[1] == person else subjects[1]
			item.toward = item.name
		elif ctx == "bond" and subjects.size() == 2 and person in subjects:
			var other: String = subjects[0] if subjects[1] == person else subjects[1]
			var friend: bool = str(c.get("data", {}).get("bond_kind", "")) == "friend"
			if not friend and not other in victims:
				continue   # a rivalry counts only with someone the Demon killed
			item.kind = "tie"
			item.when = ""
			item.before = "Friends with" if friend else "At odds with"
			item.after = "" if friend else "(killed by the Demon)"
			item.name = other
			item.toward = other
		elif kind == "refusal" and str(c.get("subject", "")) == person:
			item.kind = "refusal"
			item.before = str(c.get("short", c.get("text", "")))
		elif ctx == "trait" and str(c.get("subject", "")) == person:
			var trait_key: String = "%s:%s" % [c.get("data", {}).get("trait", ""), c.get("data", {}).get("tier", "")]
			if not trait_key in ["composure:low", "privacy:high"]:
				continue
			item.kind = "trait"
			item.when = ""
			item.before = "Easily rattled" if trait_key == "composure:low" else "Keeps to themselves"
		else:
			continue
		out.append(item)
	# For reference only, and read from the board: the Workshop's library leaves out a nomination
	# Clemency struck, which had no vote to weigh (`workshop_usable`; Codex on #818 and #1286).
	for c in g.board:
		if c.get("deleted", false):
			continue
		var whom: String = ""
		var item: Dictionary = {"id": "", "kind": str(c.get("kind", "")), "day": int(c.get("day", 0)),
			"when": "Day %d" % int(c.get("day", 0)), "before": "", "name": "", "after": "", "toward": "", "counts": false}
		if item.kind == "nomination" and str(c.get("vote_outcome", "")) == "struck" and str(c.get("nominator", "")) == person:
			whom = str(c.nominee)
			item.before = "Nominated"
			item.after = "(struck by Clemency)"
		elif item.kind == "accusation" and str(c.get("source", "")) == person and not c.get("relay", false) \
				and not str(c.get("text", "")).contains("'s claim of the ") and not c.get("subject", []).is_empty():
			whom = str(c.subject[0])   # a relayed reading and a counter-claim share the kind (CardModel.short_text)
			item.before = "Accused"
		if whom in ["", person]:
			continue
		item.id = Live.Evidence.normalize_card(c).id   # not cheap, so only once a card is wanted
		item.name = whom
		item.toward = whom
		out.append(item)
	var order := func(i: Dictionary) -> int: return KINDS.find(i.kind)
	out.sort_custom(func(a, b): return [a.day, order.call(a), a.id] < [b.day, order.call(b), b.id])
	return out

## The card's few lines: like acts toward the same person together, "2 votes to hang Merrin (days 2, 3)".
static func summary(items: Array, name_of: Callable) -> Array:
	var groups: Dictionary = {}
	for i in items:
		var key: String = "%s|%s|%s" % [i.before, i.name, i.after]
		if not groups.has(key):
			groups[key] = []
		groups[key].append(i)
	var out: Array = []
	for key in groups:
		var first: Dictionary = groups[key][0]
		var days: Array = groups[key].filter(func(i): return i.when != "").map(func(i): return str(i.day))
		var text: String = " ".join(PackedStringArray([first.before, name_of.call(first.name) if first.name != "" else "", first.after].filter(func(s): return s != "")))
		if days.size() == 1:
			text += " (day %s)" % days[0]
		elif days.size() > 1:
			text += " (days %s)" % ", ".join(PackedStringArray(days))
		out.append(text)
	return out
