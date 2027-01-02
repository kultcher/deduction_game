## The player's answer draws out what the asker knows (Michael, Dec 17): when the player names
## someone the asker holds something about, the asker has a better chance to tell it, as backing or
## as a caution.
##
## - What it can tell: its own reading (only once it has named its gift to the player: a reading
##   would name it), its own night sighting, or hearsay it would pass on to the player anyway
##   (Social.tell_hearsay). Never what the town already has, nor what it has told the player.
## - Evil tells only what it already has: a made-up reading of its bluffed gift, a sighting it has
##   already made up (evil_plan "fake_sightings"), or something true; and only what misleads, as with
##   the player's words passed on (sim/player_words.gd). Nothing is made up on the spot.
## - The chance: the asker's openness today (MindDialogue._target_tier, a fixed daily mood, no game
##   draw) plus Questions.ANSWER_DISCLOSURE_OPENNESS (the "pressed again" bump, Michael). A reading
##   needs the full tier, as "ask gift" does; a sighting or hearsay the partial one.
## - Said after the asker's reply, as one of two framings (Michael chose two over four). The reply
##   already says whether it agrees with the player; the framing says whether what it tells fits its
##   own view ("And I'll tell you why.") or cuts against it ("Still, there's something you should
##   know."), as Michael's four did ("I knew... when I learned", "I wouldn't have thought..., but").
##   A reply with no view of its own takes the second.
## - Once a day per asker. Nothing, and no framing, when it has nothing to tell.

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Gifts = preload("res://sim/gifts.gd")
const Burdens = preload("res://sim/burdens.gd")

static func _mind():
	return load("res://sim/mind.gd")

static func _social():
	return load("res://sim/social.gd")

static func _evil():
	return load("res://sim/evil.gd")


## Evil tells only what misleads: a good soul made out evil, one of its own made out good.
static func _evil_tells(w, n, t_id: String, direction: String) -> bool:
	return not n.is_evil() or (direction == "evil") != w.by_id[t_id].is_evil()


## Its own unshared, untold reading that names or clears t: {"kind": "reading", "i", "e", "direction"}.
static func _reading(w, n, t_id: String) -> Dictionary:
	if not load("res://sim/safety_lie.gd").player_knows(n) or load("res://sim/scripted_case.gd").holds_readings(w, n):
		return {}
	var told: Dictionary = n.dialogue_memory.get("told_player_readings", {})
	for i in range(n.info_log.size() - 1, -1, -1):
		var e: Dictionary = n.info_log[i]
		if e.get("disowned", false) or e.get("shared", false) or load("res://sim/safety_lie.gd").is_made_up(e) or i < n.told_readings or told.has(str(i)):
			continue
		if n.is_evil() and not e.get("fake", false):
			continue
		var role: String = str(e.get("role", ""))
		if C.has_role_def(role) and not C.role_def(role).may_share_reading(w, n, e):
			continue
		if Burdens.withholds_for_beloved(w, n, e):
			continue
		var dir: String = "evil" if t_id in Gifts.implicated(e) else ("good" if t_id in Gifts.clears(e) else "")
		if dir != "" and _evil_tells(w, n, t_id, dir):
			return {"kind": "reading", "i": i, "e": e, "direction": dir}
	return {}


## Its own night sighting of t (true, or for evil one already made up), untold to the player and the
## town: {"kind": "sighting", "b", "direction", "fake"}.
static func _sighting(w, n, t_id: String) -> Dictionary:
	var MM = _mind().MindMeeting
	var cands: Array = []
	for b in n.beliefs:
		if str(b.get("kind", "")) in ["saw", "stayed_in"] and int(b.get("phase", -1)) == C.NIGHT and str(b.get("who", "")) == t_id and int(b.get("day", -1)) < int(w.day):
			# An alibi evil made up for its Demon is a belief marked fake (Evil.alibi_lies): it may come
			# out here like any lie it already holds, without the public-sighting rule that keeps a true
			# sighting of a teammate quiet (Codex on #1077).
			# Not one made up to frame someone good who says they were out: it would clear them here (Bailiff on #1465).
			if b.get("frame", false):
				continue
			if str(b.kind) == "stayed_in" and load("res://sim/stayed_in.gd").clears_nobody(w, int(b.get("day", -1))):
				continue
			cands.append({"b": b, "fake": bool(b.get("fake", false))})
	if n.is_evil():
		for k in w.evil_plan.get("fake_sightings", {}):
			var fs = w.evil_plan["fake_sightings"][k]
			if fs is Dictionary and str(k).begins_with(n.id + ":") and str(fs.get("who", "")) == t_id and _evil().street_story_fits(n, fs) and load("res://sim/invented_sightings.gd").tells(w, n, fs):
				var b: Dictionary = fs.duplicate(true)
				if not b.has("kind"):
					b["kind"] = "saw"
				cands.append({"b": b, "fake": true})
	for c in cands:
		var b: Dictionary = c.b
		var nd: int = int(b.get("day", -1))
		if n.told_to.has("player|saw:%s:%d" % [t_id, nd]) or n.told_to.has(MM._town_sighting_key(n, b)):
			continue
		if not c.fake and not MM._public_sighting_allowed(w, n, b):
			continue
		if C.has_role_def(n.claimed_role) and C.role_def(n.claimed_role).withholds_night_sightings(n, nd, _mind()) != "":
			continue
		var dir: String = "evil" if str(b.kind) == "saw" else "good"
		if dir == "evil" and Burdens.withholds_info_on_beloved(w, n, [t_id], "a sighting"):
			continue
		if _evil_tells(w, n, t_id, dir):
			return {"kind": "sighting", "b": b, "direction": dir, "fake": c.fake}
	return {}


## Hearsay about t it would pass on to the player anyway (a reading or a sighting):
## {"kind": "hearsay", "i", "direction"}.
static func _hearsay(w, n, t_id: String) -> Dictionary:
	for it in _social()._gossip_items(w, n):
		if it[0] != "hearsay":
			continue
		var h: Dictionary = n.hearsay[int(it[1])]
		var dir: String = ""
		if str(h.get("kind", "")) == "sighting" and str(h.get("about", "")) == t_id:
			dir = "evil"
		elif str(h.get("kind", "")) == "reading" and h.get("entry") is Dictionary:
			dir = "evil" if t_id in Gifts.implicated(h.entry) else ("good" if t_id in Gifts.clears(h.entry) else "")
		if dir != "" and _evil_tells(w, n, t_id, dir):
			return {"kind": "hearsay", "i": int(it[1]), "direction": dir}
	return {}


## The asker's own view of t, as its reply to the player's `direction` put it: "evil", "good", or ""
## when it had none (NpcQuestions.reception, or stock_reception for the hanged).
static func _view(w, n, t_id: String, direction: String, q: String = "") -> String:
	if q == "vote" and direction == "evil":
		return "evil"
	var NQ = load("res://sim/npc_questions.gd")
	var t = w.by_id[t_id]
	var how: String = NQ.reception(w, n, t_id, direction) if t.alive else NQ.stock_reception(w, n, t, direction)
	if how == "agree":
		return direction
	if how == "contradict":
		return "good" if direction == "evil" else "evil"
	return ""


## What n would tell, on its openness today with the bonus: the first person among `claims` (the
## answer's [[direction, person]]) it holds something about, its own reading first, then its own
## sighting, then hearsay. {} when nothing, or not open enough.
static func find(w, n, claims: Array, q: String = "") -> Dictionary:
	if int(n.dialogue_memory.get("answer_disclosed_day", -1)) == int(w.day) or n.silenced:
		return {}
	var MD = _mind().MindDialogue
	var tier: int = MD._target_tier(w, n, 0, Tuning.Questions.ANSWER_DISCLOSURE_OPENNESS)
	var withholding: bool = tier < n.max_tier
	for cl in claims:
		var t_id: String = str(cl[1])
		if t_id == "" or t_id == n.id or not w.by_id.has(t_id):
			continue
		var found: Dictionary = {}
		if tier >= 4 and not withholding and not MD._afraid(w, n):
			found = _reading(w, n, t_id)
		if found.is_empty() and tier >= 3:
			found = _sighting(w, n, t_id)
		if found.is_empty() and tier >= 3:
			found = _hearsay(w, n, t_id)
		if not found.is_empty():
			var view: String = _view(w, n, t_id, str(cl[0]), q)
			found["target"] = t_id
			found["backs"] = view != "" and str(found.direction) == view
			return found
	return {}


## Tells what find() found: {"lines", "facts"}, the first line opening with the framing.
static func tell(w, n, d: Dictionary) -> Dictionary:
	var M = _mind()
	var lines: Array = []
	var facts: Array = []
	var t_id: String = str(d.target)
	match str(d.kind):
		"reading":
			var e: Dictionary = d.e
			var told: Dictionary = n.dialogue_memory.get("told_player_readings", {})
			told[str(int(d.i))] = true
			n.dialogue_memory["told_player_readings"] = told
			while n.told_readings < n.info_log.size() and told.has(str(n.told_readings)):
				n.told_readings += 1
			n.max_tier = maxi(n.max_tier, 4)
			lines.append_array(M.info_lines(w, n, [e], "player", true))
			# A made-up reading it was keeping quiet goes the way any told one does: marked heard, its
			# frame registered, back on the cover mind, and its gift-turned excuse if it has one (Codex
			# on #1077; MindAnswers._quiet_lies_told).
			load("res://sim/mind_answers.gd")._quiet_lies_told(w, n, [e], lines)
			facts.append(M.info_fact(w, n, e))
			facts.append_array(preload("res://sim/roles/psychologist.gd").companion_facts(w, n, e))
			if n.is_evil():
				# Every lie has its reason on the entry (Beadle on #1077): to mislead, after the player named them.
				var why: String = "to mislead: the Demonologist named %s, and this made-up reading %s them" % [w.by_id[t_id].name, "implicates" if str(d.direction) == "evil" else "clears"]
				w.dlog.think(n.id, "lie", "Told the Demonologist its made-up %s reading about %s." % [C.role_name(str(e.role)), w.by_id[t_id].name],
					{"lie": true, "why": why, "made_up": str(e.get("why", ""))})
		"sighting":
			var b: Dictionary = d.b
			var r: Dictionary = M.sighting_report(w, n, b, int(b.day))
			n.told_to["player|saw:%s:%d" % [t_id, int(b.day)]] = true
			lines.append(r.line)
			facts.append(r.fact)
			if d.get("fake", false) and str(b.get("kind", "")) == "stayed_in":
				w.dlog.think(n.id, "lie", "Told the Demonologist it saw %s go in on %s and never come out." % [w.by_id[t_id].name, C.spoken_night(int(b.day), -1)],
					{"lie": true, "why": "cover for its Demon: the alibi it made up, drawn out when the Demonologist named them", "subject": t_id, "night": int(b.day)})
			elif d.get("fake", false):
				_evil().note_told_sighting(w, n, b)
		"hearsay":
			var r: Dictionary = _social().tell_hearsay(w, n, int(d.i))
			lines.append_array(r.get("lines", []))
			facts.append_array(r.get("facts", []))
	if lines.is_empty():
		return {"lines": [], "facts": []}
	n.dialogue_memory["answer_disclosed_day"] = int(w.day)
	var key: String = "answer_evidence_backs" if d.backs else "answer_evidence_against"
	var fallback: String = "And I'll tell you why." if d.backs else "Still, there's something you should know."
	var frame: Dictionary = M.say_voiced(n, key, fallback)
	var first: Dictionary = lines[0].duplicate()
	first["text"] = str(frame.text) + " " + str(first.get("text", ""))
	first["statement"] = str(frame.get("statement", frame.text)) + " " + str(first.get("statement", lines[0].get("text", "")))
	lines[0] = first
	w.dlog.add("answer_disclosure", n.id, t_id, {"kind": d.kind, "direction": d.direction, "backs": d.backs},
		"%s, hearing the Demonologist's answer, tells what it holds of %s (%s, %s)." % [n.name, w.by_id[t_id].name, d.kind, "backing it" if d.backs else "against it"])
	if n.is_evil():
		w.dlog.think(n.id, "evil_use", "The Demonologist named %s; told them what misleads." % w.by_id[t_id].name, {"use": "answer_disclosure", "target": t_id})
	return {"lines": lines, "facts": facts}
