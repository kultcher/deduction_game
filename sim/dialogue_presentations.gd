## Voiced Workshop case-presentation composer and Good/Evil parity renderer.
## Pure presentation layer: consumes already-resolved Workshop assessments or approved
## Evil stance descriptors, never accesses hidden world truth for Good listeners, and
## never consumes gameplay RNG.
extends RefCounted

const C = preload("res://sim/content.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Solver = preload("res://workshop/solver.gd")
const OwnGiftDoubt = preload("res://workshop/own_gift_doubt.gd")
const Tuning = preload("res://sim/tuning.gd")

const ACCUSING_TYPES = ["evil", "demon", "lied", "notrole", "suspicious", "unreliable"]
## A case that clears someone ("X is good", "X isn't the Demon"). A listener it doesn't fully
## persuade answers about clearing them, not with its own Demon suspect, which read as if the
## player had accused them (Michael, Dec 21; playtest 35941, B1).
const DEFEND_TYPES = ["good", "notdemon"]
const DEFEND_LINES = {
	"present_defend_partial": "You've eased my mind about {target} a little, but I'm not ready to call them good.",
	"present_defend_reject": "That doesn't clear {target} for me.",
	"present_defend_open": "It could be as you say, but other accounts fit too; I won't clear {target} on this alone.",
}
## Every case that speaks for someone. Some voices' replies are written for an accusation ("darkens
## my view of Agnes"); a voice whose line sounds wrong here has a second one under the same key
## with "_clear", and the rest use the ordinary line (playtest 32927; lines approved by Michael, Dec 22).
const CLEARING_TYPES = ["good", "notdemon", "marked", "truthful", "misled"]
## Premises the "seen elsewhere / the traces" movement notes can speak to: whether someone is
## on the killer's side. Role, secret, Marked and misled premises don't.
const MOVEMENT_NOTE_TYPES = ["evil", "demon", "suspicious", "good", "notdemon"]
const MARKED_PING_ROLES = ["seer", "diviner", "dowser", "clerk", "gravedigger", "hearthwitch", "surveyor", "augur", "magistrate", "coroner", "registrar"]

const FALSE_SELF_EXPRESSIONS = {
	"bart": "harsh", "constance": "harsh", "dorian": "concerned", "edda": "harsh",
	"fenwick": "harsh", "greta": "harsh", "hollis": "harsh", "isolde": "concerned",
	"jory": "harsh", "kiran": "harsh", "lian": "harsh", "merrin": "harsh",
	"nisha": "harsh", "odette": "harsh",
}

const SELF_SUPPORT_WARM = {
	"agnes": "warm", "dorian": "warm", "edda": "warm", "fenwick": "warm",
	"isolde": "warm", "jory": "warm", "merrin": "warm",
}


static func _target_label(w, targets: Array, fallback_subject: String) -> String:
	if targets.size() > 1:
		var names: Array = []
		for tid in targets:
			if w.by_id.has(tid):
				names.append(w.by_id[tid].name)
		if not names.is_empty():
			return " and ".join(PackedStringArray(names))
	if targets.size() == 1 and w.by_id.has(targets[0]):
		return w.by_id[targets[0]].name
	if fallback_subject != "" and w.by_id.has(fallback_subject):
		return w.by_id[fallback_subject].name
	return "that"


static func _card_mentions_person(card: Dictionary, pid: String) -> bool:
	for k in ["subject", "subjects", "target", "who"]:
		var v = card.get(k)
		if v is Array and pid in v:
			return true
		if v is String and v == pid:
			return true
	var d = card.get("data", {})
	if d is Dictionary:
		for k in ["pair", "group", "seen", "nbrs", "trio", "target", "chosen", "executed", "guarded", "nominator", "nominee", "person"]:
			var v = d.get(k)
			if v is Array and pid in v:
				return true
			if v is String and v == pid:
				return true
	return false


static func _is_marked_relevant(marked_id: String, root_conclusion: Dictionary, snapshot: Dictionary, reasoning: Dictionary) -> bool:
	if marked_id == "":
		return false
	if str(root_conclusion.get("type", "")) == "marked" or str(root_conclusion.get("a", "")) == marked_id:
		return true
	var considered: Array = reasoning.get("considered", snapshot.get("selected", []))
	for card in snapshot.get("evidence", []):
		if not (card is Dictionary):
			continue
		if str(card.get("id", "")) not in considered:
			continue
		if str(card.get("kind", "")) == "report" and str(card.get("role", "")) in MARKED_PING_ROLES:
			if _card_mentions_person(card, marked_id):
				return true
	return false


## The listener's own standout suspects, if any: the top living suspect (not the listener,
## not `exclude`) when they clear OWN_STANDOUT_MIN and lead the third by OWN_STANDOUT_GAP;
## the second too when it clears the same bar. Empty when suspicion is flat.
const OWN_STANDOUT_MIN = 0.25
const OWN_STANDOUT_GAP = 0.08
static func _own_standouts(w, listener_id: String, suspicion_map: Dictionary, exclude: Array = []) -> Dictionary:
	var ids: Array = []
	for p in w.living():
		if p.id != listener_id and not p.id in exclude:
			ids.append(p.id)
	var sv = func(id): return clampf(float(suspicion_map.get(id, 0.1)), 0.0, 1.5)
	ids.sort_custom(func(a, b): return sv.call(a) > sv.call(b) if not is_equal_approx(sv.call(a), sv.call(b)) else a < b)
	if ids.is_empty():
		return {"demon_id": "", "accomplice_id": ""}
	var third: float = sv.call(ids[2]) if ids.size() > 2 else 0.0
	var second: float = sv.call(ids[1]) if ids.size() > 1 else 0.0
	var top: float = sv.call(ids[0])
	if top < OWN_STANDOUT_MIN or top - maxf(second if second < OWN_STANDOUT_MIN else third, 0.0) < OWN_STANDOUT_GAP:
		return {"demon_id": "", "accomplice_id": ""}
	var acc: String = ids[1] if ids.size() > 1 and second >= OWN_STANDOUT_MIN and second - third >= OWN_STANDOUT_GAP else ""
	return {"demon_id": ids[0], "accomplice_id": acc}

## Who a listener's "my stronger suspicion remains..." reply leaves out: the case's own subject,
## and, for a Minion voicing its good self, its own Demon (Michael, Dec 15: a Demon bussing its
## Minion in a reply is fine; a Minion never names its own Demon here). Evil voices its good
## self's reply when the stances agree, and that self's standouts can include the Demon. The good
## self may still name its next suspect, or nobody.
static func _standout_exclusions(w, listener_id: String, stance_subject: String) -> Array:
	var out: Array = [stance_subject]
	if w.by_id.has(listener_id) and w.by_id[listener_id].is_evil() and listener_id != w.demon_id and w.by_id.has(w.demon_id):
		out.append(w.demon_id)
	return out

## Extract at most two suspects from a rival world (top Demon + single highest-suspicion #2 evil).
## Never names a third evil member; promotes a living evil successor if the starting Demon died.
static func _pick_rival_pair(w, listener_id: String, suspicion_map: Dictionary, alt: Dictionary, epoch: String) -> Dictionary:
	var evil_ids: Array = []
	for eid in alt.get("evil", []):
		var s_id: String = str(eid)
		if s_id != "" and s_id != listener_id and w.by_id.has(s_id):
			evil_ids.append(s_id)
	var demon_id: String = str(alt.get("demon", ""))
	if demon_id == listener_id or not w.by_id.has(demon_id):
		demon_id = ""
	if demon_id != "" and epoch == "now" and not w.by_id[demon_id].alive:
		var living_evil: Array = evil_ids.filter(func(cid): return w.by_id[cid].alive)
		if not living_evil.is_empty():
			living_evil.sort_custom(func(a, b):
				var sa: float = float(suspicion_map.get(a, 0.1))
				var sb: float = float(suspicion_map.get(b, 0.1))
				return sa > sb if not is_equal_approx(sa, sb) else a < b
			)
			demon_id = living_evil[0]
	if demon_id == "" and not evil_ids.is_empty():
		var ranked_all: Array = evil_ids.duplicate()
		ranked_all.sort_custom(func(a, b):
			var sa: float = float(suspicion_map.get(a, 0.1))
			var sb: float = float(suspicion_map.get(b, 0.1))
			return sa > sb if not is_equal_approx(sa, sb) else a < b
		)
		demon_id = ranked_all[0]
	# A "now" claim names living people only: a dead starting Demon is no accomplice.
	var rest_evil: Array = evil_ids.filter(func(cid): return cid != demon_id and (epoch != "now" or w.by_id[cid].alive))
	rest_evil.sort_custom(func(a, b):
		var sa: float = float(suspicion_map.get(a, 0.1))
		var sb: float = float(suspicion_map.get(b, 0.1))
		return sa > sb if not is_equal_approx(sa, sb) else a < b
	)
	var accomplice_id: String = rest_evil[0] if not rest_evil.is_empty() else ""
	return {"demon_id": demon_id, "accomplice_id": accomplice_id}


## Approved with the voiced lines (Michael, Dec 23): what moved a listener, said after its answer. "_against": it moved them away
## from the claim. {cause} and {second} are `_cause_phrase`s.
const REASON_LINES = {
	"reason_cards": "It's {cause} that does it.",
	"reason_two": "It's {cause} and {second}, taken together, that do it.",
	"reason_clash": "It's {cause} and {second}. They don't match.",
	"reason_beside_own": "It's your case set beside something I already knew.",
	"reason_together": "It's how your pieces fit together that does it.",
	"reason_cards_against": "If anything, {cause} points me the other way.",
	"reason_two_against": "If anything, {cause} and {second}, taken together, point me the other way.",
	"reason_beside_own_against": "Set beside something I already knew, it points me the other way.",
	"reason_together_against": "Put together, your pieces point me the other way.",
	"reason_movement_against": "Who went where points me the other way.",
}

static func _reason_line(w, listener_id: String, reason: Dictionary, swayed: bool, said_against: bool = false) -> String:
	var slots: Dictionary = {}
	var kind: String = str(reason.kind)
	var cards: Array = reason.get("about", []).map(func(card): return _cause_phrase(w, listener_id, card))
	if kind in ["cards", "together"] and not cards.is_empty():
		kind = "two" if cards.size() > 1 else "cards"
		slots["cause"] = cards[0]
		if cards.size() > 1:
			slots["second"] = cards[1]
			if reason.get("clash", false) and (swayed or said_against):
				kind = "clash"   # two that contradict each other, never "the two together" (Michael, Dec 30; playtest 57096)
	# An answer that has just said the case points the other way needs only the cause: "If anything, …the other way"
	# would say it twice.
	var plain: bool = swayed or (said_against and kind in ["cards", "two", "clash", "together"])
	var key: String = "reason_" + kind + ("" if plain else "_against")
	return Dialogue.voice_line(listener_id, key, str(REASON_LINES[key]).format(slots), slots)


## The reason an evil soul gives for an answer its good self didn't, or "": logged as part of the lie.
static func override_reason(w, n, ctype: String, stance: String, already: bool, causes: Dictionary) -> String:
	if already or stance not in ["accept", "partial"] or not (ctype in MOVEMENT_NOTE_TYPES or ctype == "marked"):
		return ""
	var reason: Dictionary = causes.get("down" if ctype in CLEARING_TYPES else "up", {})
	if reason.is_empty():
		return ""
	var line: String = _reply_line(n.id, ctype, "present_move_trace_lean", "The movements favor that reading, though as circumstantial support rather than proof.") \
		if reason.kind == "movement" else _reason_line(w, n.id, reason, true)
	w.dlog.think(n.id, "lie", "Gives a reason from the case for an answer its good self didn't give.", {"lie": true, "why": "an answer that never says why would stand out", "reason": reason.kind, "cards": reason.cards})
	return line


## One of the case's cards, as the listener would name it inside a line.
static func _cause_phrase(w, listener_id: String, card: Dictionary) -> String:
	var name_of := func(id: String) -> String: return "me" if id == listener_id else (w.by_id[id].name if w.by_id.has(id) else "them")
	var whose := func(id: String) -> String: return "my" if id == listener_id else ("your" if id == "player" else str(name_of.call(id)) + "'s")
	var teller: String = str(card.get("source", ""))
	var when: String = C.spoken_when(int(card.night), int(w.day)) if int(card.get("night", -1)) >= 0 else ""
	match str(card.get("kind", "")):
		"report":
			if str(card.get("relay_source", "")) != "":
				return "what %s passed on" % ("I" if str(card.relay_source) == listener_id else str(name_of.call(str(card.relay_source))))
			return "%s %s reading" % [whose.call(teller), C.role_name(str(card.role))]
		"town_hall":
			return "the Town Hall's record"
		"sighting", "coverage":
			# A Lookout by its place, not by whom it saw: who stayed in can be what counted (Michael, Jan 1; playtest 54238).
			if teller == "player" and (card.kind == "coverage" or card.get("complete", false)) and str(card.get("block", "")) != "":
				return ("your lookout on %s %s" % [C.block_name(str(card.block)), when]).strip_edges()
			var seen: Array = card.get("subjects", [card.get("subject", "")]).map(func(p): return name_of.call(str(p)))
			return ("%s sighting of %s %s" % [whose.call(teller), " and ".join(PackedStringArray(seen)), when]).strip_edges()
		"alibi":
			var about: String = str(card.get("subject", teller))
			if teller != "" and teller != about:   # a witness's word on someone else (Codex on #1400)
				return ("%s word on where %s %s" % [whose.call(teller), "I was" if about == listener_id else str(name_of.call(about)) + " was", when]).strip_edges()
			return ("%s word on where %s %s" % [whose.call(about), "I was" if about == listener_id else "they were", when]).strip_edges()
		"claim":
			return "%s %sclaim to be the %s" % [whose.call(teller), "false " if thinks_false(w, listener_id, card) else "", C.role_name(str(card.role))]
		"secret_claim":
			# "Constance's burden" took a claim she'd made as true (Michael, Dec 29; playtest 97629).
			return "%s %sclaim to be %s" % [whose.call(str(card.get("subject", teller))), "false " if thinks_false(w, listener_id, card) else "", C.secret_name(str(card.get("data", {}).get("secret_kind", "")))]
		"trace":
			if teller in ["player", "evidence"]:
				return "the trace you found"
	return "that trace"


## Whether a listener takes a claim to a gift or a Burden for a lie, for wording alone (Michael, Dec 29; playtest 97629; the rule is
## Lantern's and Beadle's): the claimant says they have the listener's own, or a Burden when the listener holds the only one,
## or the listener's last judgement has them evil more likely
## than not. That judgement, not suspicion, which runs on a lower scale. Evil answers as its good self would, or it would show what it knows.
static func thinks_false(w, listener_id: String, card: Dictionary) -> bool:
	var claimant: String = str(card.get("subject", card.get("source", "")) if str(card.get("kind", "")) == "secret_claim" else card.get("source", ""))
	var n = w.by_id.get(listener_id)
	if n == null or claimant == listener_id or not w.by_id.has(claimant):
		return false
	var mind = n.shadow if n.is_evil() and n.shadow != null else n
	if str(card.kind) == "claim":
		if str(card.role) == mind.role:
			return true
	else:
		var kind: String = str(card.get("data", {}).get("secret_kind", ""))
		var mine: String = preload("res://sim/burdens.gd").claimed_by(w, n) if n.is_evil() else (n.secret_mod if n.burden_self_known else "")
		# In a town dealt one Burden, whoever knows they hold it knows nobody else has any (Seneschal, Dec 30; Greta in 97629,
		# Ill-Omened, heard Constance claim Unrequited). The Delusional don't know, so they're never this sure.
		if kind != "" and mine != "" and (kind == mine or int(Tuning.Setup.SETUPS.get(w.n_npcs, {}).get("secrets", 0)) == 1):
			return true
	var chances: Dictionary = mind.get_meta(OwnGiftDoubt.META).get("posterior", {}) if mind.has_meta(OwnGiftDoubt.META) else {}
	return float(chances.get(claimant, 0.0)) > 0.5


static func _append_movement_notes(w, listener_id: String, ctype: String, stance_subject: String, ev: Dictionary, parts: Array, used_circumstantial: bool, allow_lean: bool) -> void:
	var mov: Array = ev.get("movement", [])
	if mov.is_empty():
		return
	var has_alibi_challenge: bool = mov.any(func(lbl): return str(lbl).begins_with("Challenged home alibi"))
	var has_move_trace: bool = mov.any(func(lbl): return str(lbl).begins_with("Movement / trace"))
	if has_alibi_challenge and not used_circumstantial:
		parts.append(Dialogue.voice_line(listener_id, "present_circumstantial_only", "If the linked observation is accurate, the home alibi is false; that remains circumstantial."))
	elif allow_lean and has_move_trace and not used_circumstantial:
		parts.append(_reply_line(listener_id, ctype, "present_move_trace_lean", "The movements favor that reading, though as circumstantial support rather than proof."))
	var target_prefix: String = (w.by_id[stance_subject].name + "'s ") if (stance_subject != "" and w.by_id.has(stance_subject)) else ""
	var re_seen := RegEx.new()
	re_seen.compile("^Seen elsewhere:\\s+(.+?)'s sighting on night (\\d+)")
	var re_role := RegEx.new()
	re_role.compile("^Scattered sightings:\\s+(.+?)'s movements fit the claimed (.+?) gift\\.")
	for raw_note in mov:
		var note: String = str(raw_note)
		if note.begins_with("Seen elsewhere:"):
			if target_prefix == "" or note.contains(": " + target_prefix):
				var m_seen: RegExMatch = re_seen.search(note)
				if m_seen != null:
					# Spoken nights are "last night" / "on the second night", never a number.
					parts.append(Dialogue.voice_line(listener_id, "present_seen_elsewhere", note, {
						"subject": m_seen.get_string(1),
						"night": m_seen.get_string(2),
						"when": C.spoken_when(int(m_seen.get_string(2)), int(w.day)),
					}))
		elif note.begins_with("Scattered sightings:"):
			if target_prefix == "" or note.contains(": " + target_prefix):
				var m_role: RegExMatch = re_role.search(note)
				if m_role != null:
					parts.append(Dialogue.voice_line(listener_id, "present_role_fit", note, {
						"subject": m_role.get_string(1),
						"role": m_role.get_string(2),
					}))


static func _attach_expression(listener_id: String, line: Dictionary, cue_key: String) -> Dictionary:
	if not Dialogue.has_voice(listener_id):
		return line
	var expr: String = ""
	if cue_key == "present_false_self":
		expr = str(FALSE_SELF_EXPRESSIONS.get(listener_id, ""))
	elif cue_key == "self_support_thanks":
		expr = str(SELF_SUPPORT_WARM.get(listener_id, ""))
	if expr != "":
		line["expression"] = expr
		line["expression_strength"] = 1 if expr == "warm" else 2
	return line


static func render_repeat(n, from_meeting: bool, canonical: String, tic_memory: Dictionary, ctype: String = "") -> Dictionary:
	var key: String = "present_repeat_meeting" if from_meeting else "present_repeat_private"
	var voiced: String = Dialogue.apply_tics(n.id, _reply_line(n.id, ctype, key, canonical), tic_memory)
	return {"speaker": n.id, "name": n.name, "text": voiced, "statement": canonical}


## How anyone answers a case about themselves that neither speaks for them nor calls them evil:
## "present_false_self" (a flat denial), "present_self_unsure", or "" to answer it as any other case.
## Good and evil answer alike, so the reply doesn't show which they are (Michael, Dec 22):
## - "was turned": a soul knows its own side, so everyone denies it. One turned and since freed
##   remembers nothing of it, so a flat denial could be wrong: it keeps its ordinary answer until that's
##   designed (BACKLOG, Dec 22).
## - "carries a hidden burden" (only Delusional can be argued, which hides from its holder): unsure,
##   unless they know of a burden of their own, or have claimed one: there's one to a soul.
## - "readings that don't fit together": unsure, but told they lied, they deny it.
static func about_self_key(w, n, conclusion: Dictionary) -> String:
	match str(conclusion.get("type", "")):
		"turned":
			return "" if not n.is_evil() and int(n.freed_day) >= 0 else "present_false_self"
		"secret_mod":
			var knows: bool = (n.secret_mod != "" and bool(n.burden_self_known)) or preload("res://sim/burdens.gd").claimed_by(w, n) != ""
			return "present_false_self" if knows else "present_self_unsure"
		"inconsistent":
			return "present_false_self" if str(conclusion.get("cause", "any")) == "lying" else "present_self_unsure"
	return ""

## A filed case's conclusion as it's answered: with the cause its premise named, which the board's plain form leaves
## out, and the type a "holds a Burden" case is answered as (Deduction.spoken_type).
static func with_cause(conclusion: Dictionary, workshop_case) -> Dictionary:
	var cause: String = str(workshop_case.get("conclusion", {}).get("cause", "")) if workshop_case is Dictionary else ""
	var type: String = preload("res://sim/deduction.gd").spoken_type(conclusion)
	if type != str(conclusion.get("type", "")):
		conclusion = conclusion.merged({"type": type}, true)
	return conclusion if cause == "" else conclusion.merged({"cause": cause})

static func render_about_self(n, key: String, canonical: String, tic_memory: Dictionary) -> Dictionary:
	var voiced: String = Dialogue.apply_tics(n.id, Dialogue.voice_line(n.id, key, canonical), tic_memory)
	return _attach_expression(n.id, {"speaker": n.id, "name": n.name, "text": voiced, "statement": canonical}, key)


static func render_self_support(n, variant: String, canonical: String, tic_memory: Dictionary) -> Dictionary:
	var key_map = {
		"thanks": "self_support_thanks",
		"weak": "self_support_weak",
		"repeat": "self_support_repeat",
	}
	var key: String = str(key_map.get(variant, "self_support_thanks"))
	var voiced: String = Dialogue.apply_tics(n.id, Dialogue.voice_line(n.id, key, canonical), tic_memory)
	var line: Dictionary = {"speaker": n.id, "name": n.name, "text": voiced, "statement": canonical}
	return _attach_expression(n.id, line, key)


## Compose the full spoken presentation reaction for a Workshop assessment.
## The line after a clash opener. Some voices' "still, it moves me" leans toward suspicion
## ("it weighs with me against {target}"), so a case for someone's innocence takes the
## neutral line every voice shares (Codex, #219).
## The likeliest other evil a case points at, or "" if none stands out: the first rival
## (CaseEval's, likeliest first) who is living and not in `skip`, if the case raised their
## chance by more than 0.2 and leaves it above a half (Case 12926: Edda named Nisha, hanged
## two days before). A listener names them ("present_points_elsewhere"); the Workshop's
## test juror flags the case without naming anyone ("· points elsewhere").
static func points_elsewhere(w, rivals: Array, skip: Array) -> String:
	for rv in rivals:
		if not rv is Dictionary:
			continue
		var cand: String = str(rv.get("id", ""))
		if cand == "" or cand in skip or not w.by_id.has(cand) or not w.by_id[cand].alive:
			continue
		if float(rv.get("shift", 0.0)) > 0.2 and float(rv.get("posterior", 0.0)) > 0.5:
			return cand
		return ""
	return ""

## A voice's line for this reply: its clearing version, if it has one and the case speaks for someone.
static func clear_key(id: String, key: String) -> String:
	return key + "_clear" if Dialogue.has_voice(id) and Dialogue.Voices.VOICES[id].has(key + "_clear") else key

static func _reply_line(id: String, ctype: String, key: String, fallback: String, slots: Dictionary = {}) -> String:
	return Dialogue.voice_line(id, clear_key(id, key) if ctype in CLEARING_TYPES else key, fallback, slots)

static func _clash_follow(listener, key: String, ctype: String, target_label: String) -> String:
	const NEUTRAL: String = "Still, it changes how I see %s."
	if key != "present_clashes_moved":
		return _reply_line(listener.id, ctype, key, "", {"target": target_label})
	if not (ctype in ACCUSING_TYPES):
		return NEUTRAL % target_label
	return Dialogue.voice_line(listener.id, key, NEUTRAL % target_label, {"target": target_label})

## `vote_gap`: for a listener the case moved only partway, how far it still is from voting to
## hang the case's subject (its dry vote's margin, below zero) right after the case; null when it
## would vote yes or the case isn't an accusation of one person. It turns the partial reply into
## one that says the vote hasn't moved (Michael, Dec 15: the 24% "partial with no vote" mismatch).
## `vote`: how the listener would vote on the case's one subject, where its answer alone would mislead
## (Michael, Dec 22; Lantern found listeners answer a case one way and vote the other): "no_hang" when it
## agrees but still wouldn't hang them, "would_hang" when it turns the case down but meant to hang them
## already, else "" (WorkshopPresentation._vote_beside_answer).
## `reason`: what moved the listener (ReplyReason.of), or {}: said after its answer, and the notes on movements
## only when movements were it (Michael, Dec 23: a minor piece of the case read as what swayed them).
## `unmoved`: it agrees, but the case moved it no further (WorkshopPresentation keeps the agreement).
static func render_workshop_reply(w, listener, root_conclusion: Dictionary, targets: Array, assessment: Dictionary, view: Dictionary, snapshot: Dictionary, believed_stance: String, already_aligned: bool, nothing_new: bool, canonical: String, tic_memory: Dictionary, vote_gap = null, vote: String = "", reason: Dictionary = {}, unmoved: bool = false) -> Dictionary:
	if not Dialogue.has_voice(listener.id):
		return {"speaker": listener.id, "name": listener.name, "text": canonical, "statement": canonical}
	var ctype: String = str(root_conclusion.get("type", ""))
	var stance_subject: String = str(root_conclusion.get("a", ""))
	# Told before the town that they're good, they thank the player, as they do in private and as
	# evil always has. A good soul used to answer about itself by name ("Already had Bartholomew
	# pegged there"), which told the player who was evil (playtest 32927 follow-up). Only for a case
	# that speaks for them: "you were turned" or "you hide a burden" earns no thanks (Codex on #1274).
	if stance_subject == listener.id and ctype in CLEARING_TYPES:
		return render_self_support(listener, "thanks", canonical, tic_memory)
	var self_key: String = about_self_key(w, listener, root_conclusion) if stance_subject == listener.id else ""
	if self_key != "":   # even when the case holds something they know is wrong: evil couldn't match that denial
		return render_about_self(listener, self_key, canonical, tic_memory)
	var target_label: String = _target_label(w, targets, stance_subject)
	var reasoning: Dictionary = assessment.get("reasoning", {})
	var private_checks: Dictionary = reasoning.get("private_checks", {})
	var ev: Dictionary = assessment.get("case_eval", {})
	var status: String = str(reasoning.get("status", ""))
	var path_kind: String = str(assessment.get("path_kind", "reading"))
	var agreement: float = float(assessment.get("agreement", 0.0))
	var bounded: bool = str(view.get("listener", {}).get("reasoning_mode", listener.workshop_state.get("reasoning_mode", "bounded"))) == "bounded"

	# Agreeing with a case that changed nothing for them, they don't say it shifts their read (playtest 54667, case #157
	# put twice): they'd "already come to that" if they already held it, and otherwise had already weighed it all.
	var accept_key: String = "present_accept_open"
	if unmoved:
		accept_key = "present_nothing_new_no_hang" if vote == "no_hang" else ("present_already" if already_aligned else "present_nothing_new")
	var parts: Array = []
	var primary_key: String = ""
	# Whom the reply names as evil besides the target: answers alike in words but naming
	# different people don't agree (response bundles; Codex, #373).
	var named: Array = []
	# The suspects alone, by role (Demon, then accomplice; or the one they point to), so a
	# bundled answer can tell a different suspect from a Marked mention (Codex on #806).
	var suspects: Array = []
	var used_circumstantial: bool = false
	var allow_lean: bool = true
	var ran_out: bool = false   # no "I didn't combine it all" on top of this route

	if bool(private_checks.get("fatal", false)):
		var obj0: String = str(private_checks.get("objections", [""])[0]) if not private_checks.get("objections", []).is_empty() else ""
		# Only about themselves: a case against someone else they know is good gets "present_false_known".
		var about_me: bool = stance_subject == listener.id or (stance_subject == "" and "about me" in obj0)
		primary_key = "present_false_self" if about_me else "present_false_known"
		parts.append(_reply_line(listener.id, ctype, primary_key, canonical))
		allow_lean = false
	elif path_kind == "pattern" and agreement > 0.0:
		primary_key = "present_circumstantial_only"
		parts.append(_reply_line(listener.id, ctype, primary_key, canonical))
		used_circumstantial = true
		allow_lean = false
		if ctype in ["evil", "demon", "good", "marked"] and believed_stance in ["accept", "partial"]:
			var follow_k: String = _accept_key(accept_key, vote) if believed_stance == "accept" else _partial_key(ctype, targets, vote_gap)
			parts.append(_reply_line(listener.id, ctype, follow_k, canonical, {"target": target_label}))
	elif path_kind == "conditional" and believed_stance == "reject":
		# "Your extra guesses" only when the case didn't move them: a listener it moved says
		# so, whatever answers it carried (triage 2.5, playtest 44542).
		primary_key = "present_conditional"
		parts.append(_reply_line(listener.id, ctype, primary_key, canonical))
		allow_lean = false
	elif bool(ev.get("impossible", false)):
		primary_key = "present_false_known"
		parts.append(_reply_line(listener.id, ctype, primary_key, canonical))
		allow_lean = false
	elif (status == "inconsistent") if bounded else ((not bool(ev.get("consistent", true)) or str(assessment.get("assessment", {}).get("status", "")) == "conflicting") and believed_stance == "reject"):
		primary_key = "present_conflict_weighing"
		parts.append(_reply_line(listener.id, ctype, primary_key, canonical))
		allow_lean = false
		if believed_stance in ["accept", "partial"]:
			# After a clash, "Fits what I know" contradicts it: "still, it moves me" (playtest 23973).
			var inc_follow: String = ("present_already" if unmoved else "present_clashes_moved") if believed_stance == "accept" else _partial_key(ctype, targets, vote_gap)
			if not unmoved or already_aligned:   # unmoved and undecided, the clash is all there is to say
				parts.append(_clash_follow(listener, inc_follow, ctype, target_label))
	elif status == "rival_found" and reasoning.get("rival") is Dictionary and not reasoning.rival.is_empty():
		var epoch: String = str(root_conclusion.get("at", "now"))
		var alt: Dictionary = Solver.describe_world(view, reasoning.rival, epoch)
		# These lines say "my stronger suspicion remains...": the names must be the
		# listener's own standouts, not the rival world's (playtest 13910: nine listeners
		# all named the same rival-world Demon from near-flat suspicions).
		var pair: Dictionary = _own_standouts(w, listener.id, listener.suspicion, _standout_exclusions(w, listener.id, stance_subject))
		var demon_id: String = str(pair.get("demon_id", ""))
		var acc_id: String = str(pair.get("accomplice_id", ""))
		if believed_stance == "reject" and already_aligned:
			primary_key = "present_already"
			parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
		elif believed_stance == "accept" and unmoved:   # the "one may still suspect" lines all say it moved them
			primary_key = accept_key
			parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
		elif ctype in DEFEND_TYPES and believed_stance != "accept":
			# A defence case: about clearing its subject (Michael, Dec 21; playtest 35941, B1).
			primary_key = "present_defend_partial" if believed_stance == "partial" else ("present_defend_open" if demon_id == "" else "present_defend_reject")
			parts.append(_reply_line(listener.id, ctype, primary_key, DEFEND_LINES[primary_key].format({"target": target_label}), {"target": target_label}))
		elif demon_id == "":
			# Nobody stands out: the rival only shows the case isn't decisive.
			primary_key = _accept_key(accept_key, vote) if believed_stance == "accept" else (_partial_key(ctype, targets, vote_gap) if believed_stance == "partial" else _reject_key("present_alt_open", vote))
			parts.append(_reply_line(listener.id, ctype, primary_key, "Other explanations fit as well as yours; it doesn't settle it for me." if primary_key == "present_alt_open" else canonical, {"target": target_label}))
		elif demon_id != "" and w.by_id.has(demon_id):
			var d_name: String = w.by_id[demon_id].name
			named.append(demon_id)
			suspects.append(demon_id)
			if acc_id != "" and w.by_id.has(acc_id):
				var a_name: String = w.by_id[acc_id].name
				named.append(acc_id)
				suspects.append(acc_id)
				match believed_stance:
					"accept":
						primary_key = "present_alt_accept"
						parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"demon": d_name, "accomplice": a_name, "target": target_label}))
					"partial":
						primary_key = "present_alt_partial"
						parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"demon": d_name, "accomplice": a_name, "target": target_label}))
					_:
						primary_key = "present_alt_reject"
						parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"demon": d_name, "accomplice": a_name}))
			else:
				match believed_stance:
					"accept":
						primary_key = "present_alt_accept_solo"
						parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"demon": d_name, "target": target_label}))
					"partial":
						primary_key = "present_alt_partial_solo"
						parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"demon": d_name, "target": target_label}))
					_:
						primary_key = "present_alt_reject_solo"
						parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"demon": d_name}))
			var marked_id: String = str(alt.get("marked", ""))
			if marked_id != "" and marked_id != listener.id and w.by_id.has(marked_id) and _is_marked_relevant(marked_id, root_conclusion, snapshot, reasoning):
				named.append(marked_id)
				parts.append(_reply_line(listener.id, ctype, "present_alt_marked", "", {"marked": w.by_id[marked_id].name}))
		else:
			primary_key = _accept_key(accept_key, vote) if believed_stance == "accept" else (_partial_key(ctype, targets, vote_gap) if believed_stance == "partial" else _reject_key("present_unmoved", vote))
			parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
	elif bounded and status not in ["provisional", "entailed_in_attention", "rival_found", "inconsistent", "counterexample_found", ""]:
		# No version of events fits the case and what they already hold (support search
		# empty from the start): it clashes with their own beliefs, not "too many pieces"
		# (Case 12926: 3-report case, 9-12 accepted cards of their own).
		var clashes: bool = status == "unresolved" and bool(reasoning.get("support_exhausted", false)) and int(reasoning.get("support_tested", 0)) == 0
		if clashes:
			primary_key = "present_clashes_own"
			parts.append(_reply_line(listener.id, ctype, primary_key, "That doesn't square with what I already know; I can't make it all fit together, though I'm not saying you're wrong."))
			if believed_stance in ["accept", "partial"] and not unmoved:
				# The case still moved them: after "it clashes with what I know", not "Fits what I
				# know" (playtest 23973: Bart).
				var b_key: String = "present_clashes_moved" if believed_stance == "accept" else _partial_key(ctype, targets, vote_gap)
				parts.append(_clash_follow(listener, b_key, ctype, target_label))
		else:
			# They ran out of tries at fitting everything they hold together, usually two dozen cards or
			# more, whatever the size of the case. "Too many pieces to follow" blames the case, so it's
			# said only when the case has more reports than they can take in at once (their Insight's
			# attention), and never by someone it convinced or partly convinced (Michael, Dec 22, "Approve
			# Quill's fix"; playtest 38229: said of a 3-report case by two who then agreed with it).
			ran_out = true
			var too_big: bool = snapshot.get("selected", []).size() > int(reasoning.get("limits", {}).get("cards", 1 << 30))
			if believed_stance == "accept":
				primary_key = _accept_key(accept_key, vote)
			elif believed_stance == "partial":
				primary_key = _partial_key(ctype, targets, vote_gap)
			elif too_big:
				primary_key = "present_lost_thread"
			else:
				primary_key = "present_already" if already_aligned else _reject_key("present_unmoved", vote)
			parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
	elif agreement <= -0.2 or (status == "counterexample_found" and bool(reasoning.get("support_exhausted", false))):
		var rival_id: String = ""
		if believed_stance != "accept":
			rival_id = points_elsewhere(w, ev.get("rivals", []), [listener.id, stance_subject])
		if rival_id != "":
			primary_key = "present_points_elsewhere"
			named.append(rival_id)
			suspects.append(rival_id)
			parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label, "rival": w.by_id[rival_id].name}))
		elif believed_stance == "accept":
			primary_key = _accept_key(accept_key, vote)
			parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
		elif believed_stance == "partial":
			primary_key = _partial_key(ctype, targets, vote_gap)
			parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
		else:
			primary_key = "present_weighs_against"
			parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
	else:
		match believed_stance:
			"accept":
				var solid: bool = status == "entailed_in_attention" or int(reasoning.get("rivals_tested", 0)) > 3 or (not bounded and float(ev.get("posterior", 0.0)) >= 0.9)
				if solid:
					primary_key = accept_key if unmoved and vote == "no_hang" else _accept_key("present_accept_solid", vote)
					parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
				else:
					primary_key = _accept_key(accept_key, vote)
					parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
			"partial":
				primary_key = _partial_key(ctype, targets, vote_gap)
				parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
			_:
				if already_aligned or (nothing_new and str(assessment.get("stance", "")) == "accept"):
					primary_key = "present_already"
					parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))
				else:
					primary_key = _reject_key("present_unmoved", vote)
					parts.append(_reply_line(listener.id, ctype, primary_key, canonical, {"target": target_label}))

	if bounded and not ran_out and primary_key not in ["present_clashes_own", "present_false_self", "present_false_known"]:
		var ignored_arr: Array = reasoning.get("ignored", [])
		var pres_rep: Array = snapshot.get("selected", []) if snapshot.has("selected") else view.get("listener", {}).get("knowledge", {}).get("presented_reports", [])
		var ignored_presented: bool = ignored_arr.any(func(id): return id in pres_rep)
		if ignored_presented or not reasoning.get("ignored_lines", []).is_empty():
			parts.append(_reply_line(listener.id, ctype, "present_partial_attention", ""))

	var unexplained: int = parts.size()
	# The movement notes ("seen elsewhere, so not the killer", "the movements incline me") only
	# fit premises about whether someone is the killer's side (premises pass step 1; playtest
	# issue #5: "Dorian is the Warden" drew a killer clause).
	if primary_key not in ["present_false_self", "present_false_known", "present_conditional"] and ctype in MOVEMENT_NOTE_TYPES:
		# "The movements lean your way" contradicts a reply that has just said the evidence points
		# the other way (Michael, Dec 22; playtest 32927).
		var against: bool = primary_key in ["present_points_elsewhere", "present_weighs_against"]
		var swayed: bool = bool(reason.get("up", true)) != (ctype in CLEARING_TYPES)   # toward the claim
		var said: int = parts.size()
		if reason.get("kind", "") == "movement":
			_append_movement_notes(w, listener.id, ctype, stance_subject, ev, parts, used_circumstantial, allow_lean and not against and swayed)
		if not reason.is_empty() and targets.size() <= 1 and parts.size() == said and not (swayed and reason.kind == "movement"):
			parts.append(_reason_line(w, listener.id, reason, swayed, against))

	# Log only: whether a reason was said.
	var gave_reason: bool = parts.size() > unexplained
	# The case tells against itself, or points at someone else, and they'd vote to hang its subject anyway: they say so, last of all (Michael, Dec 27;
	# playtest 76676: Nisha turned a case on Constance down, naming another, then voted to hang Constance as they'd always meant to).
	if vote == "would_hang" and primary_key in ["present_points_elsewhere", "present_weighs_against"]:
		parts.append(_reply_line(listener.id, ctype, "present_still_would_hang", "", {"target": target_label}))
	var joined: String = " ".join(PackedStringArray(parts.filter(func(s): return str(s).strip_edges() != "")))
	if joined == "":
		joined = canonical
	joined = Dialogue.apply_tics(listener.id, joined, tic_memory)
	var line: Dictionary = {"speaker": listener.id, "name": listener.name, "text": joined, "statement": canonical, "reply_key": primary_key, "reply_named": named, "reply_suspects": suspects, "gave_reason": gave_reason}
	# Whether the reply says how they'd vote, first or after another clause: the short answer in the room
	# strip then says it of the same people (ResponseBundles.CHIME_VOTES; Michael, Dec 22).
	var vote_key: String = _accept_key("", vote) + _reject_key("", vote)
	if vote_key != "" and [vote_key, "present_nothing_new_no_hang", "present_still_would_hang"].any(func(k): return parts.has(_reply_line(listener.id, ctype, k, canonical, {"target": target_label}))):
		line["vote_reply"] = vote
	elif vote == "no_hang" and primary_key not in ["present_false_self", "present_false_known"]:
		# A full reply that starts with a clash, or with someone else they suspect, has no room to say it, but the short answer does, or it's
		# plain agreement from someone about to vote no (playtest 54238: Edda's "That's the size of it").
		line["vote_reply"] = vote
	return _attach_expression(listener.id, line, primary_key)


## The accepting or refusing reply's key, given how they'd vote (`vote`, above).
static func _accept_key(key: String, vote: String) -> String:
	return "present_accept_no_hang" if vote == "no_hang" and key != "present_nothing_new_no_hang" else key

static func _reject_key(key: String, vote: String) -> String:
	return "present_reject_would_hang" if vote == "would_hang" else key


## The partial reply's key. A listener the case moved only partway, who still wouldn't vote to
## hang its one subject (`vote_gap` below zero), says so: near the yes line, a long way short, or
## in between (Michael, Dec 15, approved lines; bands Herald's small call). Otherwise the
## plain partial reply. The "but I'm more worried about {demon}" replies keep their own words:
## they already say the suspicion lies elsewhere.
const PARTIAL_VOTE_TYPES = ["evil", "demon", "suspicious"]
const PARTIAL_NEAR_GAP = 0.05   # within this of the yes line: "very nearly persuades me"
const PARTIAL_FAR_GAP = 0.15    # further short than this: "a long way yet"

static func _partial_key(ctype: String, targets: Array, vote_gap) -> String:
	# A case that speaks for someone eases the listener's mind; it doesn't trouble it (the lines
	# Michael approved on Dec 21, now on every route: playtest 32927).
	if ctype in CLEARING_TYPES:
		return "present_defend_partial"
	# A filed case reaches here with no targets (its subject is the conclusion's); a direct
	# accusation of several people has no one vote to speak of.
	if vote_gap == null or ctype not in PARTIAL_VOTE_TYPES or targets.size() > 1 or float(vote_gap) >= 0.0:
		return "present_partial"
	var gap: float = -float(vote_gap)
	if gap <= PARTIAL_NEAR_GAP:
		return "present_partial_near"
	if gap > PARTIAL_FAR_GAP:
		return "present_partial_far"
	return "present_partial_short"


## Render an Evil listener's presentation reaction when overriding their good-shadow or
## answering about themselves, using the exact same Batch 5 voice pool as Good listeners.
## `causes`: what in the case could have moved its good self each way ({"up", "down"}: ReplyReason.toward). An
## answer that says it was moved gives a reason as a good listener's does, by the same rule; one that never said
## why would stand out (Beadle, Dec 24). A refusal, a repeat or an "already thought so" gives none, as theirs do.
static func render_evil_override(w, n, conclusion: Dictionary, stance: String, already: bool, repeated: bool, audience: String, canonical: String, tic_memory: Dictionary, causes: Dictionary = {}, accepted_before: bool = false) -> Dictionary:
	if not Dialogue.has_voice(n.id):
		return {"speaker": n.id, "name": n.name, "text": canonical, "statement": canonical}
	var ctype: String = str(conclusion.get("type", ""))
	if repeated:
		return render_repeat(n, audience == "town", canonical, tic_memory, ctype)
	var target_id: String = str(conclusion.get("a", ""))
	if target_id == n.id:
		# Anything but a case that speaks for it is denied, as a good soul denies a false one (Codex on #1274).
		if not (ctype in CLEARING_TYPES):
			var self_key: String = about_self_key(w, n, conclusion)
			return render_about_self(n, self_key if self_key != "" else "present_false_self", canonical, tic_memory)
		return render_self_support(n, "thanks", canonical, tic_memory)
	var target_label: String = w.by_id[target_id].name if (target_id != "" and w.by_id.has(target_id)) else "that"
	var key: String = "present_unmoved"
	var slots: Dictionary = {"target": target_label}
	# Turning a case down, it never says it thought so already, whatever its good self thinks (playtest 97629: Constance, voting to hang Merritt).
	if already and stance != "reject":
		key = "present_already"
	elif stance == "accept":
		# Agreeing with the same case again, it says what good souls mostly do: that it already thought so of an
		# accusation, and that there's nothing new in a case that clears someone (stand-in review of #1542).
		key = "present_accept_open" if not accepted_before else ("present_nothing_new" if ctype in CLEARING_TYPES else "present_already")
	elif stance == "partial":
		key = _partial_key(ctype, [], null)
	else:
		# Deterministic non-RNG variation: when rejecting an accusation against a teammate,
		# Evil may cite its non-evil scapegoat as top Demon suspect (+ #2 non-evil suspect).
		var sg_id: String = EvilFrames.push_target(w, false, n.id, true)  # its non-evil scapegoat, never the Revenant frame (Michael, Dec 18)
		var h: int = absi(hash(n.id + "|evil_pres|" + ctype + "|" + target_id + "|" + str(w.day)))
		if ctype in ["evil", "demon", "suspicious"] and sg_id != "" and sg_id != target_id and sg_id != n.id and w.by_id.has(sg_id) and w.by_id[sg_id].alive and not w.by_id[sg_id].is_evil() and (h % 2 == 0):
			var non_evil_others: Array = []
			var sh_susp: Dictionary = n.shadow.suspicion if n.shadow != null else n.suspicion
			for p in w.living():
				if p.id != n.id and p.id != sg_id and p.id != target_id and not p.is_evil():
					non_evil_others.append(p.id)
			non_evil_others.sort_custom(func(a, b):
				var sa: float = float(sh_susp.get(a, 0.1))
				var sb: float = float(sh_susp.get(b, 0.1))
				return sa > sb if not is_equal_approx(sa, sb) else a < b
			)
			if not non_evil_others.is_empty():
				key = "present_alt_reject"
				slots = {"demon": w.by_id[sg_id].name, "accomplice": w.by_id[non_evil_others[0]].name}
			else:
				key = "present_alt_reject_solo"
				slots = {"demon": w.by_id[sg_id].name}
	var said: String = _reply_line(n.id, ctype, key, canonical, slots)
	var why: String = override_reason(w, n, ctype, stance, already or (accepted_before and stance == "accept"), causes)
	if why != "":
		said += " " + why
	var text: String = Dialogue.apply_tics(n.id, said, tic_memory)
	# The kind of reply its mask shows, so a summarised meeting bundles it as it sounds.
	return _attach_expression(n.id, {"speaker": n.id, "name": n.name, "text": text, "statement": canonical, "reply_key": key if key != "present_alt_reject" and key != "present_alt_reject_solo" else "", "gave_reason": why != ""}, key)
