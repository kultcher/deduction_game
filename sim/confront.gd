## Confronting a secret (D20; Michael, Dec 12): the player presses someone in private with a card
## that a hidden burden would explain, and they answer by what they are. Beadle's response options,
## approved with Herald's seven confront_* lines (Michael, Dec 12, part 4).
##
## - **A reading that calls them evil:**
##   - a good soul that knows it's Marked mostly owns it (the forced reveal's words, or
##     `confront_bluff_marked`'s): when it's already told anyone, or isn't wholly closed today (its
##     disclosure tier above the floor, which rises with trust in the player and falls with
##     Privacy). Otherwise a plain denial. Never "the reader is lying": it knows the reading fits;
##   - evil bluffs Marked on the usual draw (`Burdens.evil_marked_bluff`), in the same words a real
##     holder uses; else "the reader is lying", "their gift is turned", or a plain denial, each a
##     logged lie;
##   - any other good soul (Drunk, Delusional, or simply wrongly read) knows only that the reading is
##     wrong, and may take the reader for a liar: the same three answers as evil, drawn as evenly, so
##     none of them is a tell (Michael, Dec 21; it was evil's alone; Steward, Dec 14, A1). A reading over a
##     pair or a group adds "it isn't me, look at the other" where it fits (Michael, Dec 23; `_denied`);
##   - pressed at the podium, `town_reading` below.
## - **A sighting out at night, answered with "I was home"** (the existing "the witness is lying"
##   rebuttal, `MindPress._witness_lying`): where the script allows it, the answer may instead be
##   "if a Changeling is about, it wore my face" or "perhaps the Confessor summoned me" (the
##   Confessor's own gate, `ConfessorExcuse.excuse_place`). Evil's is a logged lie; a good soul home
##   that night is guessing honestly. The Unrequited's own answers (owning the visit by its
##   disclosure tier, evil's Unrequited bluff) are unchanged.
##
## A denial, an accusation or a guess leads into the usual answer about their gift, so neither
## the line nor what follows tells good from evil. Choices among fitting answers are an even,
## seeded draw (no new constant). Speech only: no card beyond what an admission already gives.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const ValueTally = preload("res://sim/value_tally.gd")  # the sweep's source tracker (log-only)

static func _mind():
	return load("res://sim/mind.gd")

static func _burdens():
	return load("res://sim/burdens.gd")

static func _cx():
	return load("res://sim/confessor_excuse.gd")

## An even, seeded pick among `opts`: its own stream, so a confrontation never moves the world's.
static func _pick(w, n, opts: Array, salt: Array):
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, w.day, n.id, "confront"] + salt)
	return opts[r.randi_range(0, opts.size() - 1)]

## Pressed with a reading `rd` ({role, data, day}) that calls them evil, told by `reader` (a name,
## or ""). {line, fact, done}: done when the answer stands alone (an admission, real or bluffed);
## otherwise the line leads into the usual gift answer. {} when the reading doesn't call them evil.
static func reading(w, n, rd: Dictionary, reader: String, reader_id: String = "") -> Dictionary:
	var B = _burdens()
	if n.silenced or not B.calls_evil(rd, n.id):
		return {}
	var nd: int = int(rd.get("day", -1))
	# A night only for a night gift's reading: a day gift's (a Dowser's, an Augur's) was made by day,
	# and the plain denial is used (Herald, Dec 12).
	var rrole: String = str(rd.get("role", ""))
	var by_night: bool = nd >= 0 and C.has_role_def(rrole) and not C.role_def(rrole).day
	var slots: Dictionary = {"reader": reader, "night": C.ordinal_night(nd) if by_night else ""}
	if B.holds_known(n, "marked"):
		var told: bool = n.secret_known or n.id in B.claimants(w, "marked") or bool(n.dialogue_memory.get("burden_told_player", false))
		var tier: int = _mind()._target_tier(w, n)
		var owns: bool = told or tier >= 2
		w.dlog.decision(n.id, "confront_marked", "own_it", owns, {"told": told, "tier": tier})
		if owns:
			var ba: Dictionary = B.answer_evil_reading(w, n, rd, false, "player", reader)
			if not ba.is_empty():
				return _owned(w, n, ba, reader, reader_id)
		w.dlog.think(n.id, "confront", "Confronted with %s's reading that names me evil: I keep the mark to myself and deny it." % (reader if reader != "" else "a"))
		return {"line": _line(n, "deny", slots), "fact": {}, "done": false}
	if n.is_evil():
		var bluff: Dictionary = B.answer_evil_reading(w, n, rd, false, "player", reader)
		if not bluff.is_empty():
			return _owned(w, n, bluff, reader, reader_id)
	return _denied(w, n, rd, reader, reader_id, slots, "Confronted")

## The answer of someone who doesn't own the Mark: "the reader is lying", "their gift is turned", a plain
## denial, or, for a reading over a pair or a group, "it isn't me, look at the other" when that fits
## (MindDefence.look_elsewhere; Michael, Dec 23). Drawn evenly, that one included: evil can nearly always point
## elsewhere and good only when it suspects the other, so saying it whenever it fits would mark evil out.
## At the podium, a Seer who has found them twice draws "I'm the Red Herring" in place of "their gift is
## turned", as in a defence. In private that waits for words checked for it.
static func _denied(w, n, rd: Dictionary, reader: String, reader_id: String, slots: Dictionary, how: String) -> Dictionary:
	var D = load("res://sim/mind_defence.gd")
	var public: bool = bool(slots.get("public", false))
	var opts: Array = ["reader_lying", "gift_turned", "deny"] if str(slots.reader) != "" else ["deny"]
	var away: Dictionary = D.look_elsewhere(w, n, rd, reader_id) if opts.size() > 1 and w.by_id.has(reader_id) and w.by_id[reader_id].alive else {}
	if not away.is_empty():
		opts.append("look_elsewhere")
	# Drawn by who they are, never by their shown name: renaming someone mustn't change an answer (Michael's new names, Dec 26).
	var pick: String = _pick(w, n, opts, ["reading", reader_id, int(rd.get("day", -1))])
	var who: String = reader if reader != "" else "a"
	if n.is_evil():
		w.dlog.think(n.id, "lie", "%s with %s's reading that names it evil: answers '%s'." % [how, who, pick], {"lie": true, "why": "denying a reading that names it evil", "answer": pick})
	else:
		w.dlog.think(n.id, "confront", "%s with %s's reading that names me evil, and I know of no reason: answers '%s'." % [how, who, pick])
	var line: Dictionary = {}
	if pick == "look_elsewhere":
		line = D.say_elsewhere(w, n, away, not public)
	elif pick == "gift_turned" and public and str(rd.get("role", "")) == "seer":
		line = C.role_def("seer").try_reading_defence(w, n, w.by_id[reader_id], reader_id, rd, _mind(), load("res://workshop/shared_ledger.gd")).get("line", {})
	return {"line": line if not line.is_empty() else _line(n, pick, slots), "fact": {}, "done": false, "pick": pick}

## The same, pressed at the podium before the whole town (Michael, Dec 23): answered even by someone who has
## told everything. {line, fact, done} as above; {} when the reading doesn't call them evil.
##   - The Mark, real or bluffed, comes out as it does in a defence (Burdens.answer_evil_reading), and counts.
##   - Anything else is words only: no weight on the town. The answer is drawn as in private, so someone asked
##     both ways in a day says the same thing. Someone who knows they're Marked never denies it here.
##   - Calling the reader a liar costs the speaker the reader's trust, as a public accusation does. It isn't
##     logged as one, since that would weigh on the town.
##   - A dead reader is only denied, unnamed: the other answers speak of them as living (Herald, Dec 24).
static func town_reading(w, n, rd: Dictionary, reader_id: String) -> Dictionary:
	var B = _burdens()
	if n.silenced or not B.calls_evil(rd, n.id):
		return {}
	var src = w.by_id.get(reader_id)
	var reader: String = src.name if src != null else ""
	var owned: Dictionary = B.answer_evil_reading(w, n, rd, true, "town", reader)
	if not owned.is_empty():
		owned["done"] = true
		return owned
	var living: bool = src != null and src.alive
	var nd: int = int(rd.get("day", -1))
	var rrole: String = str(rd.get("role", ""))
	var by_night: bool = nd >= 0 and C.has_role_def(rrole) and not C.role_def(rrole).day
	var slots: Dictionary = {"reader": reader if living else "", "night": C.ordinal_night(nd) if by_night else "", "public": true}
	var res: Dictionary = _denied(w, n, rd, reader, reader_id if living else "", slots, "Pressed before the town")
	if res.pick == "reader_lying":
		ValueTally.set_npc(src, n.id, clampf(float(src.npc_trust.get(n.id, 0.5)) - Tuning.Social.TRUST_ACCUSED_ME, 0.0, 1.0), "called me a liar before the town")
	return res

## An admission, real or bluffed, in one of two sets of words drawn the same way for both, so the
## words never tell a bluff from the truth.
static func _owned(w, n, ba: Dictionary, reader: String, reader_id: String) -> Dictionary:
	if reader != "" and _pick(w, n, [true, false], ["marked_words", reader_id]):   # by id, as in _denied
		ba["line"] = _mind().say_voiced(n, "confront_bluff_marked", "Yes, %s's reading is true. I carry the Mark. I'm good, but your gifts see me as evil." % reader, {"reader": reader})
	ba["done"] = true
	return ba

## Whether "something wore my face" can explain a townsperson's sighting of `n` out on `block` on night
## `nd`: a Changeling on the script, no Sexton's toll `n` knows of (it walks as itself while the bell holds),
## and `n` doesn't know the Changeling was dead by then.
static func changeling_fits(w, n, nd: int, block: String) -> bool:
	return w.case_script != null and "changeling" in w.case_script.minions and block != "" \
		and not load("res://sim/borrowed_face.gd").known_toll(w, n, nd) and not knows_changeling_dead(w, n, nd) \
		and (blamed_face(n, nd) or not load("res://sim/denied_excuse.gd").avoids(w, n, "changeling", nd))   # it keeps to a story it has told

## Whether `n` really knows the Changeling was dead by night `nd` (Michael, Dec 22): from its own Gravedigger's
## or Coroner's reading, or one it has heard from someone publicly proven innocent (a Martyr's save,
## the Demon's victim). No one else's word is enough
## (Lantern's test, as the judge has it). Hanged on day D it's gone from night D; killed in the night, from the
## next.
static func knows_changeling_dead(w, n, nd: int) -> bool:
	var known: Array = n.info_log.duplicate()
	var BorrowedFace = load("res://sim/borrowed_face.gd")
	# Heard from the reader itself, before the town or in private: both land in the ledger (Codex on #1322). Evil
	# hears through its good self.
	var ledger: Dictionary = (n.shadow if n.is_evil() and n.shadow != null else n).ledger
	for src in w.npcs:
		if src == n or not BorrowedFace.proven(w, src.id):
			continue
		for e in src.info_log:
			if not (str(e.get("role", "")) in ["gravedigger", "coroner"]):
				continue
			for r in ledger.get(_mind().info_eid(src.id, e), {}).get("meta", {}).get("workshop_receipts", {}).values():
				# Heard only from others so far: it may be the passer's invention, even said before the town (Michael,
				# Dec 23; the ledger's `passed_on`, #1376).
				if r.has("passed_on"):
					continue
				var paths: Array = r.get("provenance_paths", [])
				if paths.is_empty() or bool(r.get("heard_in_public", false)) or paths.any(func(p): return str(p.get("via", "")) == src.id):
					known.append(e)
	return known.any(func(e):
		if not (e is Dictionary) or not (str(e.get("role", "")) in ["gravedigger", "coroner"]) or str(e.get("data", {}).get("role", "")) != "changeling":
			return false
		var dead = w.by_id.get(str(e.data.get("executed", e.data.get("target", ""))))
		return dead != null and not dead.alive and (int(dead.death_day) < nd or (int(dead.death_day) == nd and str(dead.death_cause) == "executed")))

## Whether `n` has blamed a stolen face for being seen on night `nd`. It keeps to that: it doesn't call a
## witness of the same night a liar afterwards.
static func blamed_face(n, nd: int) -> bool:
	return bool(n.dialogue_memory.get("face_blamed", {}).get(str(nd), false))

## What `n` settled on for that night (true: a stolen face; false: some other answer), kept from then on, so
## it never calls the witness a liar one day and blames the Changeling for the same sighting the next.
static func _settle(n, nd: int, blamed: bool) -> void:
	var told: Dictionary = n.dialogue_memory.get("face_blamed", {})
	told[str(nd)] = blamed
	n.dialogue_memory["face_blamed"] = told

static func _settled(n, nd: int) -> bool:
	return n.dialogue_memory.get("face_blamed", {}).has(str(nd))

static func _blame(w, n, nd: int, slots: Dictionary, public: bool) -> Dictionary:
	_settle(n, nd, true)
	var to: String = " (told the town)" if public else ""
	var data: Dictionary = {"answer": "changeling", "public": public}
	if n.is_evil() and str(n.history.get(w.time_key(nd, C.NIGHT), "home")).begins_with("night:"):
		data.merge({"lie": true, "why": "denying a true sighting of its night's work"})
		w.dlog.think(n.id, "lie", "Seen out on night %d: says it was home and blames the Changeling%s." % [nd, to], data)
	else:
		w.dlog.think(n.id, "confront", "Seen out on night %d, when I was home: perhaps the Changeling wore my face%s." % [nd, to], data)
	if not public:
		return _line(n, "suggest_changeling", slots)
	# The same answer for the same night twice at one meeting comes in other words (Michael, Dec 23): "I've told
	# you once". Another night's is new to the town, so it's said the first way.
	var told: Dictionary = n.dialogue_memory.get("face_blamed_town", {})
	var again: bool = int(told.get(str(nd), -1)) == int(w.day)
	told[str(nd)] = int(w.day)
	n.dialogue_memory["face_blamed_town"] = told
	return _line(n, "suggest_changeling_public_again" if again else "suggest_changeling_public", slots)

## One who met its own stolen face that night doesn't guess: it says so, every time (Michael, Dec 22). Before the
## town, only where telling it gives nothing away (OwnFace). {} for anyone else.
static func _own_face(w, n, nd: int, block: String, public: bool) -> Dictionary:
	var OwnFace = load("res://sim/own_face.gd")
	var b: Dictionary = OwnFace.of_night(n, nd)
	if b.is_empty() or block == "" or (public and not OwnFace.can_say(w, n, b)):
		return {}
	_settle(n, nd, true)
	OwnFace.note_answer(w, n, nd, public)
	var when: String = C.spoken_when(nd, w.day)
	if b.get("fake", false):
		w.dlog.think(n.id, "lie", "Seen out on night %d: says it saw a Changeling in its face that night, though it was out itself." % nd,
			{"lie": true, "why": "keeping to its made-up story", "answer": "own_face", "public": public})
	else:
		w.dlog.think(n.id, "confront", "Seen out on night %d: it was the Changeling, whom it met in its own face." % nd, {"answer": "own_face", "public": public})
	return _mind().say_voiced(n, "own_face_answer", "That wasn't me on %s %s. It was a Changeling. I saw it wearing my face that night." % [C.block_name(block), when],
		{"block": C.block_name(block), "when": C.public_nights(when) if public else when})

## Before the town, denying `witness`'s sighting of it on night `nd` or defending itself against one: the
## stolen-face guess, or {} to say what it would have said (Michael, Dec 22: beside "you're lying" at the
## meeting and the Confessor's summons at a nomination). An even draw where it fits, on its own seeded stream
## as in private, so it takes no new constant and moves nothing else. Speech only: no card, no extra relief.
## Never against the player's own lookout, which a stolen face can't fool: the caller sees to it.
static func town_blames_face(w, n, nd: int, block: String, witness: String) -> Dictionary:
	var sure: Dictionary = _own_face(w, n, nd, block, true)
	if not sure.is_empty():
		return sure
	if not changeling_fits(w, n, nd, block):
		return {}
	if not _settled(n, nd):
		_settle(n, nd, _pick(w, n, [true, false], ["town_sighting", nd]))
	if not blamed_face(n, nd):
		return {}
	return _blame(w, n, nd, {"night": C.public_nights(C.ordinal_night(nd)), "block": C.block_name(block), "reader": witness}, true)

## Pressed with a sighting of them out on `block` on night `nd`, which they've answered with "I
## was home", told by `witness` (a name; `witness_id` seeds the draw): a Changeling or Confessor guess in place of "the witness
## is lying", where the script allows one and the draw picks it. {} to keep "the witness is lying".
static func sighting(w, n, nd: int, block: String, witness: String, witness_id: String) -> Dictionary:
	var sure: Dictionary = _own_face(w, n, nd, block, false)
	if not sure.is_empty():
		return sure
	var opts: Array = ["lying"]
	if changeling_fits(w, n, nd, block) and (blamed_face(n, nd) or not _settled(n, nd)):
		opts.append("changeling")
	var loc: String = _cx().excuse_place(w, n, nd, block)
	if loc != "":
		opts.append("confessor")
	if opts.size() == 1:
		_settle(n, nd, false)
		return {}
	var pick: String = _pick(w, n, opts, ["sighting", witness_id, nd, block])   # by id, as in _denied
	if "changeling" in opts and blamed_face(n, nd):
		pick = "changeling"  # its story so far
	if pick != "changeling":
		_settle(n, nd, false)
	if pick == "lying":
		return {}
	var slots: Dictionary = {"night": C.ordinal_night(nd), "block": C.block_name(block), "reader": witness}
	if pick == "changeling":
		return _blame(w, n, nd, slots, false)
	if n.is_evil():
		w.dlog.think(n.id, "lie", "Seen out on night %d: says it was home and blames the Confessor's summons." % nd, {"lie": true, "why": "denying a true sighting of its night's work", "answer": pick})
	else:
		w.dlog.think(n.id, "confront", "Seen out on night %d, when I was home: perhaps the Confessor summoned me." % nd)
	return _line(n, "suggest_" + pick, slots)

## The approved lines and plain forms (Michael, Dec 12; Herald's drafts).
static func _line(n, kind: String, slots: Dictionary) -> Dictionary:
	var M = _mind()
	var reader: String = str(slots.get("reader", ""))
	var night: String = str(slots.get("night", ""))
	# Before the town, a voice whose private words speak to one person has its own (Herald, Dec 24).
	var key := func(k: String) -> String:
		return k + "_to_town" if bool(slots.get("public", false)) and load("res://sim/dialogue.gd").Voices.VOICES.get(n.id, {}).has(k + "_to_town") else k
	match kind:
		"reader_lying":
			return M.say_voiced(n, key.call("confront_reader_lying"), "%s is lying about that reading. Ask yourself why." % reader, slots)
		"gift_turned":
			return M.say_voiced(n, key.call("confront_gift_turned"), "I don't doubt %s believes it, but their gift has been turned against them." % reader, slots)
		"suggest_changeling":
			return M.say_voiced(n, "confront_suggest_changeling", "It wasn't me on %s on %s. Could something have worn my face?" % [slots.get("block", ""), night], slots)
		"suggest_changeling_public":
			# Sure of being home, only wondering about the Changeling (Michael, Dec 22). It says "I was home", so
			# no home alibi goes with it.
			return M.say_voiced(n, "suggest_changeling_public", "I was home on %s. Could something have worn my face on %s?" % [night, slots.get("block", "")], slots)
		"suggest_changeling_public_again":
			return M.say_voiced(n, "suggest_changeling_public_again", "I've said I was home on %s. Could something have worn my face on %s?" % [night, slots.get("block", "")], slots)
		"suggest_confessor":
			return M.say_voiced(n, "confront_suggest_confessor", "If someone saw me out on %s, they saw the Confessor's work, not mine." % night, slots)
	# The denial names the reader and the night; without both it can't, so it says less
	# rather than leave a gap, in each voice (Michael, Dec 12).
	if reader == "" or night == "":
		return M.say_voiced(n, key.call("confront_deny_plain"), "That reading is wrong. I'm not evil.", slots)
	return M.say_voiced(n, key.call("confront_deny"), "No. Whatever %s says about %s, it isn't so." % [reader, night], slots)
