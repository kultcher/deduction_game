## The player's answers, remembered, passed on and cited (NPC questions, stage 3;
## docs/design/npc_questions.md; Michael, Dec 17).
##
## - Passed on: an NPC the player answered may tell others, as gossip, what the player said of
##   someone: a top suspect, someone sure to be good, a verdict on a hanging. The hearer takes it as a
##   push like the asker's own, weighed as any passed-on opinion is (Social.HEARSAY_TRUST_SCALE x trust
##   in the teller, capped at HEARSAY_WEIGHT_CAP; Michael: reuse the existing relay weights), and it
##   goes on the hearer's record of the player at that weight. A word the player said to them directly
##   is never replaced by hearsay. Evil passes on only the player's words that mislead the town.
## - Cited: at the meeting, the one the player told may give it as their reason, in public, when it
##   agrees with what they're saying; then it's on every listener's record.
## - Held to it: an NPC the player told that someone was good holds it against the player who then
##   nominates or votes to hang them, as a broken promise does; so does one the player now tells the
##   opposite of what it said before.
## The sim never touches the game: the record goes through w.player_statement (game/credibility.gd).

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

## Answers that travel: they name someone and say which way. The count names nobody; a vote promise is
## between the player and the asker; a Lookout card is evidence already.
const CARRIED = ["suspect", "sure_good", "stock"]

static func _mind():
	return load("res://sim/mind.gd")


## What one answer record said: [[direction ("evil" or "good"), person]].
static func claims_of(rec: Dictionary) -> Array:
	var t: String = str(rec.get("target", ""))
	var a: int = int(rec.get("answer", 0))
	match str(rec.get("kind", "")):
		"suspect":
			return [["evil", t]] if t != "" else []
		"sure_good":
			return [["good", t]] if t != "" else []
		"stock":
			return [] if a == 0 else [["evil" if a > 0 else "good", t]]
		"vote":
			return [["evil", t]] if a > 0 else []
		"claim":
			if rec.has("other"):
				return [] if t == "" else [["good", t], ["evil", str(rec.get("doubted", ""))]]
			return [] if a == 0 else [["good" if a > 0 else "evil", t]]
	return []


## The latest the player told n about t, directly: {"direction", "day", "kind", "rec"}, or {}.
static func told(n, t_id: String) -> Dictionary:
	for i in range(n.player_answers.size() - 1, -1, -1):
		var rec: Dictionary = n.player_answers[i]
		for cl in claims_of(rec):
			if str(cl[1]) == t_id:
				return {"direction": str(cl[0]), "day": int(rec.get("day", -1)), "kind": str(rec.get("kind", "")), "rec": rec}
	return {}


## The push a carried answer leaves at full weight (signed log-odds), as the asker took it.
static func push_of(kind: String, direction: String) -> float:
	var sign: float = 1.0 if direction == "evil" else -1.0
	match kind:
		"suspect":
			return Tuning.Questions.WORD_SUSPECT
		"sure_good":
			return -Tuning.Questions.WORD_SURE_GOOD
		"stock":
			return sign * Tuning.TakingStock.WORD_STOCK
	return 0.0


## How a passed-on word weighs with l, told by `teller_id`: as any passed-on opinion.
static func relay_weight(l, teller_id: String) -> float:
	return clampf(Tuning.Social.HEARSAY_TRUST_SCALE * float(l.npc_trust.get(teller_id, 0.5)), 0.0, Tuning.Social.HEARSAY_WEIGHT_CAP)


## What s might pass on to l of what the player told it: [[weight, item]] (Social._pick_item). Only
## the latest word about each person, said today or yesterday; never about l itself, nor s's own
## suspected self. Evil passes on only what's wrong: a good soul named as a suspect, one of its own
## vouched for, a hanging misjudged.
static func share_items(w, s, l, gos: float) -> Array:
	var out: Array = []
	var done: Dictionary = {}
	for i in range(s.player_answers.size() - 1, -1, -1):
		var rec: Dictionary = s.player_answers[i]
		var kind: String = str(rec.get("kind", ""))
		if int(rec.get("day", -1)) < int(w.day) - 1:
			break
		for cl in claims_of(rec):
			var dir: String = str(cl[0])
			var about: String = str(cl[1])
			if about == "" or done.has(about) or not w.by_id.has(about):
				continue
			done[about] = true  # the latest word about them stands; older ones aren't repeated
			if kind not in CARRIED or about == l.id or (about == s.id and dir == "evil"):
				continue
			if kind != "stock" and not w.by_id[about].alive:
				continue
			if s.is_evil() and (dir == "evil") == w.by_id[about].is_evil():
				continue  # the player is right about them: evil keeps it quiet
			out.append([gos * Tuning.Social.SHARE_CASE_INDISCRETION_SCALE, {"kind": "player_word", "about": about, "direction": dir, "q": kind,
				"push": push_of(kind, dir), "day": int(rec.get("day", -1)), "from": "player", "key": "player_word:%s:%s:%d" % [about, dir, int(rec.get("day", -1))]}])
	return out


## l hears from s what the player said (Social._deliver): the push, weighed as hearsay, unless the
## player told l directly; and it goes on l's record of the player at the same weight.
static func hear(w, s, l, item: Dictionary, wgt: float) -> void:
	var about: String = str(item.get("about", ""))
	if about == "" or about == l.id:
		return
	var prev: Dictionary = l.player_words.get(about, {})
	var changed: bool = false
	# A relayed word replaces an earlier relayed one, never a newer one: yesterday's view passed on late
	# doesn't roll back today's (Codex on #1076). A word told directly always stands.
	if prev.is_empty() or (prev.has("via") and int(item.get("day", w.day)) >= int(prev.get("day", -1))):
		var entry: Dictionary = {"push": float(item.get("push", 0.0)) * wgt, "day": int(item.get("day", w.day)), "via": s.id}
		if absf(float(entry.push)) > 0.0 and prev != entry:
			l.player_words[about] = entry
			changed = true
	if changed:
		# On the record at the same weight the word carries on belief: every hop's attenuation, not only
		# this last one (Codex on #1077). The push is already compounded hop by hop; its share of the
		# word's own push is the cumulative weight.
		var base: float = absf(push_of(str(item.get("q", "")), str(item.get("direction", ""))))
		var cum: float = absf(float(l.player_words[about].push)) / base if base > 0.0 else wgt
		_record(w, l, str(item.get("direction", "")), about, int(item.get("day", w.day)), Tuning.Trust.CRED_WEIGHT_STATEMENT * cum)
	if changed:
		_mind().refresh_beliefs(w, l, " (word of what the Demonologist said)")


static func describe(w, item: Dictionary) -> String:
	var t: String = w.by_id[str(item["about"])].name if w.by_id.has(str(item.get("about", ""))) else "someone"
	var evil: bool = str(item.get("direction", "")) == "evil"
	match str(item.get("q", "")):
		"stock":
			return "the Demonologist thinks %s %s" % [t, "was one of them" if evil else "was innocent"]
		"sure_good":
			return "the Demonologist is sure %s is good" % t
	return "the Demonologist suspects %s" % t


## n's own word from the player about t, pointing `direction`, said today or yesterday: what n may cite
## at the meeting. {} if none.
static func citable(w, n, t_id: String, direction: String) -> Dictionary:
	# A Minion never cites the player against its own Demon, from the floor or in an accusation
	# (Michael, Dec 15 and Dec 17; #1045; Beadle on #1076). A Demon citing against its Minion is left be.
	if direction == "evil" and n.is_evil() and not C.is_demon(n.role) and w.by_id.has(t_id) \
			and C.is_demon(w.by_id[t_id].role) and load("res://sim/evil.gd").is_teammate(w, n, t_id):
		return {}
	var tw: Dictionary = told(n, t_id)
	if tw.is_empty() or str(tw.direction) != direction or str(tw.kind) not in CARRIED or int(tw.day) < int(w.day) - 1:
		return {}
	return tw


## n cited the player's word about t before the town: it's on every listener's record, weighed as
## word from n is.
static func cited(w, n, t_id: String, direction: String) -> void:
	# The cited answer keeps the day the player gave it, and a listener's newer word from the player
	# about t isn't overwritten by an older one cited aloud (Codex on #1076).
	var said: int = int(told(n, t_id).get("day", w.day))
	for l in w.living():
		if l != n and l.id != t_id:
			_record(w, l, direction, t_id, said, Tuning.Trust.CRED_WEIGHT_STATEMENT * relay_weight(l, n.id))
	w.dlog.add("player_word_cited", n.id, t_id, {"direction": direction},
		"%s tells the town what the Demonologist told them of %s." % [n.name, w.by_id[t_id].name])


## The cost of going back on what the player told n, as a broken promise costs (Michael, Dec 17): the
## drop and the grievance, and the "you broke your word" line names it.
static func break_word(w, n, why: String) -> void:
	_mind().set_trust(w, n, n.trust - Tuning.Trust.SUSPECT_VIGIL_BROKEN_DROP, "the Demonologist broke their word (%s)" % why)


## The people a new answer's claims contradict, against what the player told n within the 2-day
## recency window (today or yesterday when `day >= 0`; Michael, Dec 17).
static func contradicted(n, claims: Array, day: int = -1) -> Array:
	var out: Array = []
	for cl in claims:
		var t_id: String = str(cl[1])
		var tw: Dictionary = told(n, t_id)
		if t_id != "" and t_id != n.id and not tw.is_empty() and (day < 0 or int(tw.day) >= day - 1) and str(tw.direction) != str(cl[0]) and t_id not in out:
			out.append(t_id)
	return out


## The player moved to hang t (`how`: "nominated" or "voted to hang"): each living soul the player
## told t was good within the last two days holds them to it, once (Michael, Dec 17). Returns those who did.
static func acted_against(w, t_id: String, how: String) -> Array:
	var out: Array = []
	for n in w.living():
		if n.id == t_id:
			continue
		var tw: Dictionary = told(n, t_id)
		if tw.is_empty() or str(tw.direction) != "good" or tw.rec.get("held", false) or int(tw.day) < int(w.day) - 1:
			continue
		tw.rec["held"] = true
		var t_name: String = w.by_id[t_id].name if w.by_id.has(t_id) else t_id
		break_word(w, n, "told me %s was good, then %s them" % [t_name, how])
		out.append(n)
	return out


## The player's word on l's credibility record, unless l already holds a newer statement from the
## player about t (Codex on #1076): word passed on or cited late never rolls back a newer one.
static func _record(w, l, direction: String, t_id: String, day: int, weight: float) -> void:
	if not w.player_statement.is_valid():
		return
	if int(l.claim_record.get(t_id, {}).get("day", -1)) > day:
		return
	w.player_statement.call(l, direction, t_id, day, weight)

