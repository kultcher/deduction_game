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
##     none of them is a tell (Michael, Dec 21; it was evil's alone; Steward, Dec 14, A1).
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
static func reading(w, n, rd: Dictionary, reader: String) -> Dictionary:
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
				return _owned(w, n, ba, reader)
		w.dlog.think(n.id, "confront", "Confronted with %s's reading that names me evil: I keep the mark to myself and deny it." % (reader if reader != "" else "a"))
		return {"line": _line(n, "deny", slots), "fact": {}, "done": false}
	if n.is_evil():
		var bluff: Dictionary = B.answer_evil_reading(w, n, rd, false, "player", reader)
		if not bluff.is_empty():
			return _owned(w, n, bluff, reader)
		var opts: Array = ["reader_lying", "gift_turned", "deny"] if reader != "" else ["deny"]
		var pick: String = _pick(w, n, opts, ["reading", reader, nd])
		w.dlog.think(n.id, "lie", "Confronted with %s's reading that names it evil: answers '%s'." % [reader if reader != "" else "a", pick], {"lie": true, "why": "denying a reading that names it evil", "answer": pick})
		return {"line": _line(n, pick, slots), "fact": {}, "done": false}
	var pick_g: String = _pick(w, n, ["reader_lying", "gift_turned", "deny"] if reader != "" else ["deny"], ["reading", reader, nd])
	w.dlog.think(n.id, "confront", "Confronted with %s's reading that names me evil, and I know of no reason: answers '%s'." % [reader if reader != "" else "a", pick_g])
	return {"line": _line(n, pick_g, slots), "fact": {}, "done": false}

## An admission, real or bluffed, in one of two sets of words drawn the same way for both, so the
## words never tell a bluff from the truth.
static func _owned(w, n, ba: Dictionary, reader: String) -> Dictionary:
	if reader != "" and _pick(w, n, [true, false], ["marked_words", reader]):
		ba["line"] = _mind().say_voiced(n, "confront_bluff_marked", "Yes, %s's reading is true. I carry the Mark. I'm good, but your gifts see me as evil." % reader, {"reader": reader})
	ba["done"] = true
	return ba

## Pressed with a sighting of them out on `block` on night `nd`, which they've answered with "I
## was home", told by `witness` (a name): a Changeling or Confessor guess in place of "the witness
## is lying", where the script allows one and the draw picks it. {} to keep "the witness is lying".
static func sighting(w, n, nd: int, block: String, witness: String) -> Dictionary:
	var opts: Array = ["lying"]
	if w.case_script != null and "changeling" in w.case_script.minions and block != "":
		opts.append("changeling")
	var loc: String = _cx().excuse_place(w, n, nd, block)
	if loc != "":
		opts.append("confessor")
	if opts.size() == 1:
		return {}
	var pick: String = _pick(w, n, opts, ["sighting", witness, nd, block])
	if pick == "lying":
		return {}
	var slots: Dictionary = {"night": C.ordinal_night(nd), "block": C.block_name(block), "reader": witness}
	if n.is_evil():
		w.dlog.think(n.id, "lie", "Seen out on night %d: says it was home and blames the %s." % [nd, "Changeling" if pick == "changeling" else "Confessor's summons"], {"lie": true, "why": "denying a true sighting of its night's work", "answer": pick})
	else:
		w.dlog.think(n.id, "confront", "Seen out on night %d, when I was home: perhaps the %s." % [nd, "Changeling wore my face" if pick == "changeling" else "Confessor summoned me"])
	return _line(n, "suggest_" + pick, slots)

## The approved lines and plain forms (Michael, Dec 12; Herald's drafts).
static func _line(n, kind: String, slots: Dictionary) -> Dictionary:
	var M = _mind()
	var reader: String = str(slots.get("reader", ""))
	var night: String = str(slots.get("night", ""))
	match kind:
		"reader_lying":
			return M.say_voiced(n, "confront_reader_lying", "%s is lying about that reading. Ask yourself why." % reader, slots)
		"gift_turned":
			return M.say_voiced(n, "confront_gift_turned", "I don't doubt %s believes it, but their gift has been turned against them." % reader, slots)
		"suggest_changeling":
			return M.say_voiced(n, "confront_suggest_changeling", "Whoever was on %s on %s, it wasn't me. Something wore my face." % [slots.get("block", ""), night], slots)
		"suggest_confessor":
			return M.say_voiced(n, "confront_suggest_confessor", "If someone saw me out on %s, they saw the Confessor's work, not mine." % night, slots)
	# The denial names the reader and the night; without both it can't, so it says less
	# rather than leave a gap, in each voice (Michael, Dec 12).
	if reader == "" or night == "":
		return M.say_voiced(n, "confront_deny_plain", "That reading is wrong. I'm not evil.", slots)
	return M.say_voiced(n, "confront_deny", "No. Whatever %s says about %s, it isn't so." % [reader, night], slots)
