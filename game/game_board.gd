## Case-board card management, corroboration, filtering, timeline assembly, and
## deduction linking/filing/deletion for `Game`.
##
## Extracted from `game/game.gd`; `Game` retains thin forwarding methods so all
## UI panels (`ui/`) and test suites can continue calling `g.<fn>(...)` unchanged.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Deduction = preload("res://sim/deduction.gd")
const CardModel = preload("res://game/card_model.gd")


## Using a confidential card at the meeting breaks your word to whoever told you: a trust
## blow (like a broken offer), unless they've since gone public themselves. A second or later
## break with the same person costs CONFIDENCE_BROKEN_REPEAT_MULT of it (Michael, Dec 12; D18).
static func _break_confidences(g, nums: Array) -> void:
	for num in nums:
		if not g.confidences.has(num):
			continue
		var n = g.w.by_id[g.confidences[num]]
		g.confidences.erase(num)
		if not n.alive or not load("res://sim/safety_lie.gd").hidden(n):
			continue
		# 0.05 for the open, 0.15 typical, 0.25 for the very private.
		var loss: float = Tuning.Trust.CONFIDENCE_BROKEN_BASE + Tuning.Trust.CONFIDENCE_BROKEN_PRIVACY * n.traits.get("privacy", 0.5)
		if g.w.dlog.entries.any(func(e): return e["type"] == "player_confidence_broken" and e["target"] == n.id):
			loss *= Tuning.Trust.CONFIDENCE_BROKEN_REPEAT_MULT
		Mind.set_trust(g.w, n, n.trust - loss, "the Demonologist broke my confidence (card #%d) at the meeting" % num)
		g.w.dlog.add("player_confidence_broken", "player", n.id, {"card": num})
		g._narr("%s stiffens. You promised to keep that between you." % n.name)


static func _facts(g, facts: Array) -> void:
	for f in facts:
		if f.get("silent", false):
			_silent_corroboration(g, f)
			continue
		var num: int = add_card(g, f)
		if f.get("confidential", "") != "":
			g.confidences[num] = f["confidential"]
		g._ev({"k": "card", "n": num})


## Public setup facts (where everyone lives and works) mint hidden profile receipts
## rather than main-board cards, keeping the Case Board uncluttered while Workshop
## Profile Info nodes cite exact normalized original receipts.
static func _home_cards(g) -> void:
	var people: Array = g.w.npcs.duplicate()
	people.sort_custom(func(a, b): return a.name < b.name)
	for n in people:
		for card in town_profile_cards(g, n):
			add_profile_receipt(g, card)

## The town's home and work cards for one person, as they stand now: the player's setup receipts,
## and every mind's common knowledge (WorkshopBridge._town_profile; Michael, Dec 15).
static func town_profile_cards(g, n) -> Array:
	var cards: Array = []
	# A home or workplace that isn't part of this town (a hand-set fixture) gives no card rather
	# than a card no one can read: the judge would reject it, and naming it would crash.
	var home_ok: bool = str(n.home_block) in C.BLOCKS
	var work_ok: bool = str(n.work) in C.LOCATIONS and C.loc_block(str(n.work)) in C.BLOCKS
	var both: Array = [{
			"kind": "home",
			"subject": [n.id],
			"block": n.home_block,
			"day": 0,
			"phase": 0,
			"source": "town",
			"class": "concrete",
			"text": "%s lives on %s." % [n.name, C.block_name(n.home_block)] if home_ok else "",
		}, {
			"kind": "work",
			"subject": [n.id],
			"loc": n.work,
			"block": g.w.loc_block(n.work) if work_ok else "",
			"work_phases": n.work_phases.duplicate(),
			"occupation": n.occupation,
			"day": 0,
			"phase": 0,
			"source": "town",
			"class": "concrete",
			"text": "%s works %s at %s." % [n.name, C.phase_list(n.work_phases), g.w.loc_name(n.work)] if work_ok else "",
		}]
	if home_ok:
		cards.append(both[0])
	if work_ok:
		cards.append(both[1])
	return cards


static func add_profile_receipt(g, fact: Dictionary) -> int:
	if fact.has("text"):
		fact = fact.duplicate()
		fact["text"] = C.natural_nights(fact["text"])
	var key: String = fact.get("text", "")
	var disc: Dictionary = _disclosure(g, fact)
	if fact.get("source", "") == "town":
		disc = {"day": 0, "phase": 0, "via": "town", "public": true}
	const PROFILE_RECEIPT_BASE = 10000
	if g._profile_card_keys.has(key):
		var existing_num: int = g._profile_card_keys[key]
		_disclose(g.profile_receipts[-existing_num - PROFILE_RECEIPT_BASE - 1], disc)
		return existing_num
	var fk: String = Mind.fact_id(fact) if fact.get("kind", "") in CardModel.MERGE_KINDS else ""
	if fk != "" and g._profile_fact_keys.has(fk):
		var n0: int = g._profile_fact_keys[fk]
		_disclose(g.profile_receipts[-n0 - PROFILE_RECEIPT_BASE - 1], disc)
		g._profile_card_keys[key] = n0
		return n0
	var card: Dictionary = fact.duplicate()
	card["n"] = -(PROFILE_RECEIPT_BASE + g.profile_receipts.size() + 1)
	if not card.has("day"):
		card["day"] = g.w.day
	if not card.has("class"):
		card["class"] = Mind.evidence_class(card)
	card["when"] = CardModel.when(card, g.w.day, _phase_now(g))
	card["learned"] = [disc]
	card["view"] = "profile"
	card["profile_receipt"] = true
	g.profile_receipts.append(card)
	g._profile_card_keys[key] = card["n"]
	if fk != "":
		g._profile_fact_keys[fk] = card["n"]
	return card["n"]


static func receipt_by_number(g, num: int) -> Dictionary:
	const PROFILE_RECEIPT_BASE = 10000
	if num >= 1 and num <= g.board.size():
		return g.board[num - 1]
	var idx: int = -num - PROFILE_RECEIPT_BASE - 1
	if idx >= 0 and idx < g.profile_receipts.size():
		return g.profile_receipts[idx]
	return {}


static func all_receipts(g) -> Array:
	return g.board + g.profile_receipts


static func profile_receipts_for(g, id: String, facet: String = "") -> Array:
	var allowed_kinds: Array = {
		"": ["home", "work", "haunt", "trait", "bond"],
		"home_work": ["home", "work"],
		"haunts": ["haunt"],
		"personality": ["trait"],
		"bonds": ["bond"],
	}.get(facet, [])
	return g.profile_receipts.filter(func(c): return c.get("kind", "") in allowed_kinds and id in c.get("subject", []))


static func add_card(g, fact: Dictionary) -> int:
	if fact.has("text"):
		fact = fact.duplicate()
		fact["text"] = C.natural_nights(fact["text"])
	var key: String = fact.get("text", "")
	var disc: Dictionary = _disclosure(g, fact)
	if g._card_keys.has(key):
		_disclose(g.board[g._card_keys[key] - 1], disc)
		return g._card_keys[key]
	# The same fact reaching you again (told privately, then publicly; relayed by someone
	# else) is one card with another disclosure, not a second card.
	var fk: String = Mind.fact_id(fact) if fact.get("kind", "") in CardModel.MERGE_KINDS else ""
	if fk != "" and g._fact_keys.has(fk):
		var n0: int = g._fact_keys[fk]
		_disclose(g.board[n0 - 1], disc)
		g._card_keys[key] = n0
		return n0
	# One reading is one card, whether its reader was named (Michael, Nov 28: passing on hides
	# the source; Codex on #613). Heard unnamed and later with its reader, the card is upgraded
	# in place; heard by name and later unnamed, it's another disclosure of the same card.
	var rk: String = reading_identity(fact)
	# Joined whenever either card is unnamed (two tellers' unnamed copies are one account too,
	# Codex on #613); two named readers who read alike are two readings, and the key is then
	# ambiguous (-1): an unnamed copy joins neither (Herald).
	if rk != "" and int(g._reading_keys.get(rk, -1)) > 0 and (bool(g.board[g._reading_keys[rk] - 1].get("anonymous", false)) or bool(fact.get("anonymous", false))):
		var n1: int = g._reading_keys[rk]
		var old: Dictionary = g.board[n1 - 1]
		if old.get("anonymous", false) and not fact.get("anonymous", false):
			var learned: Array = old.get("learned", []).duplicate(true)
			var up: Dictionary = fact.duplicate()
			up["n"] = n1
			if not up.has("day"):
				up["day"] = old.get("day", g.w.day)
			up["class"] = Mind.evidence_class(up)
			up["when"] = CardModel.when(up, g.w.day, _phase_now(g))
			up["learned"] = learned
			up["view"] = CardModel.view_of(up)
			for k in old.keys():
				if not up.has(k) and k not in ["anonymous", "via", "source", "text", "tavern_gossip", "workshop_usable", "pressable"]:
					up[k] = old[k]
			# A case filed on the unnamed card still finds it (Codex on #613): its old evidence id
			# stays an alias of the card (workshop_canvas.gd supports()).
			var aliases: Array = old.get("alias_ids", []).duplicate()
			var old_id: String = str(Mind.WorkshopLedger.Evidence.normalize_card(old).id)
			if old_id not in aliases:
				aliases.append(old_id)
			up["alias_ids"] = aliases
			g.board[n1 - 1] = up
			_disclose(up, disc)
			_link_corroboration(g, up)  # named, it may back up what the unnamed card couldn't (Herald)
		else:
			_disclose(old, disc)
		g._card_keys[key] = n1
		if fk != "":
			g._fact_keys[fk] = n1
		return n1
	var card: Dictionary = fact.duplicate()
	card["n"] = g.board.size() + 1
	if not card.has("day"):
		card["day"] = g.w.day
	if not card.has("class"):
		card["class"] = Mind.evidence_class(card)
	card["when"] = CardModel.when(card, g.w.day, _phase_now(g))
	card["learned"] = [disc]
	card["view"] = CardModel.view_of(card)
	g.board.append(card)
	g._card_keys[key] = card["n"]
	if fk != "":
		g._fact_keys[fk] = card["n"]
	if rk != "":
		if not g._reading_keys.has(rk):
			g._reading_keys[rk] = card["n"]
		elif not card.get("anonymous", false) and int(g._reading_keys[rk]) > 0 and not g.board[g._reading_keys[rk] - 1].get("anonymous", false):
			g._reading_keys[rk] = -1  # a second named reader read alike
	_link_corroboration(g, card)
	_link_late(g, card)
	return card["n"]

## A fact kept back and told later is its own card, tied to the first one from that reading, whichever you heard first
## (Michael, Dec 25): "late_of" on the later card, "late_card" on the first. "beside" is whose rows it sits in: it names nobody
## itself, so it goes where the first one is.
static func _link_late(g, card: Dictionary) -> void:
	if card.get("kind", "") != "info" or str(card.get("source", "")) == "" or card.get("anonymous", false):
		return
	for other in g.board:
		if other == card or other.get("kind", "") != "info" or other.get("anonymous", false) or other.get("source", "") != card.source \
				or other.get("role", "") != card.get("role", "") or other.get("day", -1) != card.get("day", -1) or other.get("late", false) == card.get("late", false):
			continue
		var late: Dictionary = card if card.get("late", false) else other
		var first: Dictionary = other if card.get("late", false) else card
		if str(first.get("data", {}).get("secret", "")) != "":
			continue   # one that kept nothing back
		late["late_of"] = first["n"]
		late["beside"] = CardModel.about(first)
		first["late_card"] = late["n"]
		return

## A reading's content, apart from who read it: its gift, day and what it showed. "" for
## anything else.
static func reading_identity(fact: Dictionary) -> String:
	if str(fact.get("kind", "")) != "info" or str(fact.get("role", "")) == "":
		return ""
	return "%s:%d:%d:%s" % [str(fact.get("role", "")), int(fact.get("day", -1)), int(fact.get("phase", -1)), JSON.stringify(fact.get("data", {}), "", true)]


# ---------------------------------------------------------------- corroboration

## What a card says happened, independent of who said it: "who was where, when" for each
## person it places, and "these two talked" for a conversation. Two cards from different
## sources that share a key back each other up.
static func core_keys(card: Dictionary) -> Array:
	var k: String = card.get("kind", "")
	if not (k in ["sighting", "conversation"]):
		return []
	var out: Array = []
	var subj: Array = card.get("subject", [])
	for who in subj:
		out.append("at:%s|%d|%d|%s" % [who, card.get("day", -1), card.get("phase", -1), card.get("block", "")])
	if k == "conversation" and subj.size() == 2:
		var pr: Array = subj.duplicate()
		pr.sort()
		out.append("talk:%s|%d|%d" % [",".join(PackedStringArray(pr)), card.get("day", -1), card.get("phase", -1)])
	return out


static func _corroborate(card: Dictionary, src: String) -> void:
	if src in ["", "rumour"] or card.get("tavern_gossip", false) or src == card.get("source", "") or src in card.get("subject", []):
		return
	var cb: Array = card.get("corroborated_by", [])
	if not (src in cb):
		cb.append(src)
	card["corroborated_by"] = cb


static func _link_corroboration(g, card: Dictionary) -> void:
	var mine: Array = core_keys(card)
	if mine.is_empty():
		return
	for other in g.board:
		if other == card or other.get("deleted", false) or other.get("source", "") == card.get("source", ""):
			continue
		var theirs: Array = core_keys(other)
		if theirs.any(func(x): return x in mine):
			_corroborate(other, card.get("source", ""))
			_corroborate(card, other.get("source", ""))


## Cards you've already got for a conversation (for "don't tell me what I saw myself").
static func seen_pairs(g) -> Dictionary:
	var out = {}
	for c in g.board:
		if c.get("kind", "") == "conversation" and c.get("source", "") == "player":
			for k in core_keys(c):
				if k.begins_with("talk:"):
					out[k] = c["n"]
		elif c.get("kind", "") == "sighting" and c.get("source", "") == "player" and not c.get("deleted", false):
			# People you saw yourself: NPCs leave them out of what they tell you.
			for who in c.get("subject", []):
				out[seen_key(str(who), int(c.get("day", -1)), int(c.get("phase", -1)), str(c.get("block", "")))] = c["n"]
	return out

static func seen_key(who: String, day: int, phase: int, block: String) -> String:
	return "saw:%s|%d|%d|%s" % [who, day, phase, block]


## A fact an NPC passes over in silence because you saw it yourself: no new card, they're
## just recorded as backing yours.
static func _silent_corroboration(g, f: Dictionary) -> void:
	var keys: Array = core_keys(f)
	for c in g.board:
		if c.get("deleted", false):
			continue
		if core_keys(c).any(func(x): return x in keys):
			_corroborate(c, f.get("source", ""))


## The current time slot as the board counts it (the meeting and the night belong to the
## evening and night of the day they're in).
static func _phase_now(g) -> int:
	return C.NIGHT if g.state == "night" else g.w.phase


## When, how and from whom you heard this fact (public = at a town meeting).
static func _disclosure(g, fact: Dictionary) -> Dictionary:
	var via: String = fact.get("via", fact.get("source", ""))
	return {"day": g.w.day, "phase": _phase_now(g), "via": via, "public": g.state in ["meeting", "nomination"]}


static func _disclose(card: Dictionary, disc: Dictionary) -> void:
	var ls: Array = card.get("learned", [])
	for d in ls:
		if d["day"] == disc["day"] and d["phase"] == disc["phase"] and d["via"] == disc["via"] and d["public"] == disc["public"]:
			return
	ls.append(disc)
	card["learned"] = ls


# ---------------------------------------------------------------- case work (stage 3)

## Filter the board by a text query. Terms joined with "+" must all match ("greta+night"):
## a person (by, about or via), a block or place, a kind or class, d2 / n1 (a day or a
## night), "night" / "day", or any text.
static func filter_cards(g, filter: String) -> Array:
	var f = filter.strip_edges().to_lower()
	var base: Array = g.board.filter(func(c): return not c.get("deleted", false) and (g.show_hidden or not c.get("hidden", false)))
	if f == "":
		return base
	var terms: Array = Array(f.split("+", false)).map(func(x): return x.strip_edges()).filter(func(x): return x != "")
	var out: Array = base
	for t in terms:
		out = _filter_term(g, out, t)
	return out


static func _filter_term(g, cards: Array, f: String) -> Array:
	# "-sighting" (or any term with a leading minus) leaves those cards out.
	if f.begins_with("-") and f.length() > 1:
		var drop: Array = _filter_term(g, cards, f.substr(1)).map(func(c): return c["n"])
		return cards.filter(func(c): return not (c["n"] in drop))
	var blk: String = g.find_block(f)
	var lc: String = g.find_location(f) if blk == "" else ""
	var person = g.find_npc(f, true)
	var out: Array = []
	for c in cards:
		var ok = false
		var is_night: bool = c.get("phase", -1) == C.NIGHT or c["kind"] in ["vigil", "alibi"] or (c.get("when", {}).get("phase", -1) == C.NIGHT)
		if c["kind"] == f or c.get("class", "") == f:
			ok = true
		elif f in ["night", "nights"]:
			ok = is_night
		elif f in ["day", "daytime"]:
			ok = not is_night and c.get("phase", -1) >= 0
		elif person != null and (person.id in c.get("subject", []) or c.get("source", "") == person.id or c.get("via", "") == person.id or person.id in CardModel.about(c)):
			ok = true
		elif blk != "" and (c.get("block", "") == blk or g.w.loc_block(c.get("loc", "")) == blk):
			ok = true
		elif lc != "" and c.get("loc", "") == lc:
			ok = true
		elif f.length() >= 2 and f[0] in ["d", "n"] and f.substr(1).is_valid_int():
			var num: int = f.substr(1).to_int()
			ok = c.get("day", -99) == num and ((f[0] == "n") == is_night)
		elif f in c["text"].to_lower():
			ok = true
		if ok:
			out.append(c)
	return out


## File a deduction card (the Case Workshop files its cases through this).
## conclusion: {type, a, role?, night?, card?}. Returns the card number, or -1 if
## refused (reason in last_error).
static func file_deduction(g, conclusion: Dictionary, supports: Array, workshop_filing: bool = false) -> int:
	conclusion = Deduction.normalize(conclusion.duplicate())
	var pool: Array = all_receipts(g)
	var cards: Array = pool.filter(func(x): return x["n"] in supports and not x.get("deleted", false))
	g.last_error = Deduction.filing_problem(g.w, conclusion, supports, pool, false)
	if g.last_error != "":
		g.w.dlog.add("deduction_refused", "player", conclusion.get("a", ""), {"conclusion": conclusion, "supports": supports}, g.last_error)
		return -1
	var rank = {"speech": 0, "circumstantial": 1, "concrete": 2}
	var cls = "concrete"
	for x in supports:
		var rec: Dictionary = receipt_by_number(g, x)
		var cc: String = rec.get("class", "circumstantial")
		if rank.get(cc, 1) < rank[cls]:
			cls = cc
	if rank[cls] > 1:
		cls = "circumstantial" # an inference is never stronger than circumstantial on its own
	# Unfounded = the cards don't actually bear on the person.
	var active_pool: Array = pool.filter(func(x): return not x.get("deleted", false))
	var unfounded: bool = not Deduction.bears_on(g.w, conclusion, cards, active_pool)
	var labels: Array = supports.map(func(x): return ("P%d" % (-x - 10000)) if x <= -10000 else ("#%d" % x))
	var basis = " (because %s%s)" % [", ".join(PackedStringArray(labels)), "; unfounded" if unfounded else "; your inference"]
	var subj: Array = [conclusion["a"]] if conclusion.has("a") else []
	var card = {
		"kind": "deduction",
		"subject": subj,
		"source": "player",
		"class": cls,
		"conclusion": conclusion,
		"supports": supports.duplicate(),
		"unfounded": unfounded,
		"text": "Deduction: %s%s [basis: %s]." % [Deduction.conclusion_text(g.w, conclusion), basis, cls],
	}
	if workshop_filing:
		card.text += " [Workshop filing %d]" % (g.board.size() + 1)
	var n: int = add_card(g, card)
	g.w.dlog.add("deduction", "player", conclusion.get("a", ""), {"card": n, "conclusion": conclusion, "supports": supports,
		"unfounded": unfounded, "class": cls}, card["text"])
	return n


## Hide a card from views (any card), or delete one of your own deductions.
static func hide_card(g, num: int, on: bool) -> String:
	if num < 1 or num > g.board.size() or g.board[num - 1].get("deleted", false):
		return "No such card."
	var c: Dictionary = g.board[num - 1]
	# Logged so a playtest review can tell when a case or card was put away (Michael, Dec 21; playtest 35941). The entry's
	# own day and phase say when.
	if bool(c.get("hidden", false)) != on:
		g.w.dlog.add("card_hidden" if on else "card_unhidden", "player", "", {"card": num, "kind": str(c.get("kind", ""))}, str(c.get("text", "")))
	c["hidden"] = on
	return "Card #%d %s." % [num, "hidden ('showhidden' to see hidden cards)" if on else "shown again"]


static func delete_deduction(g, num: int) -> String:
	if num < 1 or num > g.board.size() or g.board[num - 1]["kind"] != "deduction" or g.board[num - 1].get("deleted", false):
		return "You can only delete your own deductions."
	g.board[num - 1]["deleted"] = true
	g.w.dlog.add("deduction_deleted", "player", "", {"card": num})
	return "Deduction #%d deleted." % num
