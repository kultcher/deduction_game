## "Perhaps the Confessor called me" (docs/design/confessor_rework.md; Michael, Nov 22 and 28):
## the excuse for being seen out at night that the Confessor's summons makes possible, and the
## Confessor's answer to it.
##
## - **When it fits:** only when a Confessor is on the script, for a night the Confessor works
##   (from the first), and for a sighting on the block of one of the defender's own places (its
##   workplace or a haunt), since a summons meets only there. Nobody remembers being summoned, so
##   it's always a guess.
## - **Who says it:**
##   - a good soul sighted on a night it believes it spent at home: an honest guess, after its
##     account of that night;
##   - an evil soul sighted out on its own errand, when nothing else explains it: a lie. It says
##     it was home, and that if it was seen, the Confessor must have called it.
## - **Not once the Confessor has told the town** it called someone else that night, or somewhere else
##   (called_otherwise; Michael, Dec 30).
## - **The Confessor's answer** (speech only: what carries weight is its reading, made public
##   through the usual claim path when it comes forward):
##   - it called them: it says so, and its reading clears them;
##   - it called someone else by name: not them;
##   - it forgot who came, at a place on that block: someone did come there, though it can't say
##     who;
##   - it forgot who came, elsewhere: whoever came, came somewhere else.
##   A Confessor already public always answers. A hidden one comes forward only to confirm, and
##   only if it chooses to (the reveal's usual cost against the defender's danger). An evil NPC
##   publicly claiming the Confessor answers too, in keeping with its own made-up reading for that
##   night: it confirms a teammate unless that reading says otherwise, when it says nothing, and
##   denies anyone else.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

static func _mind():
	return load("res://sim/mind.gd")

static func _meeting():
	return load("res://sim/mind_meeting.gd")

## The place (a location id) a summons that night could have met d at, on `block`; "" if the
## excuse doesn't fit.
static func excuse_place(w, d, nd: int, block: String) -> String:
	if w.case_script == null or not ("confessor" in w.case_script.town):
		return ""
	if nd < C.role_def("confessor").min_gift_day or nd >= w.day or block == "":
		return ""
	if confessor_gone_by(w, nd) or load("res://sim/denied_excuse.gd").avoids(w, d, "confessor"):
		return ""
	var places: Array = []
	if C.LOCATIONS.has(str(d.work)):
		places.append(str(d.work))
	for h in d.haunts:
		if C.LOCATIONS.has(str(h)) and not (str(h) in places):
			places.append(str(h))
	for loc in places:
		if C.loc_block(loc) == block and not called_otherwise(w, d, nd, loc):
			return loc
	return ""

## Whether the Confessor has already said who it called that night, or where, and it wasn't `d` at `loc` (Michael, Dec 30, playtest 57096: "NPC using
## confessor to explain an outing should check if a confessor has already said who they summoned they day". Lian had told the town they'd called Edda,
## and Finnegan blamed a summons for the same night). A Confessor that forgot who came leaves only the place it named.
##   - Two people claim to be the Confessor: only one is, so both must have ruled it out.
##   - A claim or a reading since taken back doesn't count, nor does the word of someone `d` thinks more likely evil than not (evil: its good self).
##   - Evil goes by what a teammate bluffing the Confessor has made up as well, told or not, once the two have talked since that night.
static func called_otherwise(w, d, nd: int, loc: String) -> bool:
	var mind = d.shadow if d.is_evil() and d.shadow != null else d
	var said: Array = w.npcs.filter(func(c): return c != d and c.claim_public and str(c.claimed_role) == "confessor" \
		and load("res://sim/invented_sightings.gd").sure(mind, c.id) <= 0.5)
	if not said.is_empty() and said.all(func(c): return _rules_out(d, nd, loc, c, true)):
		return true
	return d.is_evil() and w.evil_team().any(func(c): return c != d and c.alive and str(w.evil_plan.get("bluffs", {}).get(c.id, "")) == "confessor" \
		and int(d.talked_with.get(c.id, -1)) > nd and _rules_out(d, nd, loc, c, false))

## Whether `c`'s reading for night `nd` (`told`: one the town has heard) puts its summons on someone else, or somewhere else.
static func _rules_out(d, nd: int, loc: String, c, told: bool) -> bool:
	var e: Dictionary = _reading_of(c, nd)
	if e.is_empty() or e.get("disowned", false) or load("res://sim/gifts.gd").withdrawn(e) or (told and not e.get("shared", false)):
		return false
	var data: Dictionary = e.get("data", {})
	if not bool(data.get("forgot", false)) and str(data.get("target", "")) != "" and str(data.target) != d.id:
		return true
	return str(data.get("loc", "")) != "" and str(data.loc) != loc

## Did everyone who publicly claimed the Confessor die before that night? Then the town knows
## no Confessor could have called anyone, and the excuse doesn't fit (playtest 90470: offered
## after the Confessor claimant was hanged). A death that night counts only if by the rope,
## which comes before the night. With no claimant at all, a hidden Confessor still could.
static func confessor_gone_by(w, nd: int) -> bool:
	var claimants: Array = w.npcs.filter(func(m): return m.claim_public and str(m.claimed_role) == "confessor")
	if claimants.is_empty():
		return false
	for m in claimants:
		var hanged_that_day: bool = w.executions.any(func(x): return str(x.get("id", "")) == m.id and int(x.get("day", -1)) == nd)
		var dead_before: bool = not m.alive and (int(m.death_day) < nd or (int(m.death_day) == nd and hanged_that_day))
		if not dead_before:
			return false
	return true

## The excuse spoken (speech only, like the night-sighting rebuttal: no card, no weight of its
## own). A good soul's comes after its account; an evil soul's follows its made-up one.
static func excuse_line(w, d, nd: int, loc: String) -> Dictionary:
	var when: String = C.spoken_when(nd, w.day)
	var place: String = C.loc_name(loc)
	return _mind().say_voiced(d, "summons_excuse", "If anyone saw me at %s %s, perhaps the Confessor called me there. No one remembers being called." % [place, when], {"place": place, "when": when})

## Whether it has already given an account of that night other than "home" (an outing owned, an
## errand confessed, a duty): then it can't claim home now without retracting it (Codex on #643).
static func told_other_account(d, nd: int) -> bool:
	var prior: Dictionary = d.dialogue_memory.get("night_accounts", {}).get(str(nd), {})
	return not prior.is_empty() and not bool(prior.get("home", false))

## Evil's lie: it was home that night, and the summons explains the sighting. Logged as a lie
## with its reason; its account of that night becomes "home".
static func evil_excuse(w, d, nd: int, loc: String) -> Dictionary:
	var lines: Array = [load("res://sim/mind_podium.gd")._home_alibi(w, d, nd), excuse_line(w, d, nd, loc)]
	var home: Dictionary = says_home(w, d, nd)
	w.dlog.think(d.id, "lie", "Seen out on night %d, it says it was home and blames the Confessor's summons (it meets at %s, a place of its own)." % [nd, C.loc_name(loc)], {"lie": true})
	return {"lines": lines, "facts": [home]}

## The town hears it was home that night (whatever words said so), and that becomes its account of it: owning
## the walk later is a changed story. The fact.
static func says_home(w, d, nd: int) -> Dictionary:
	var Podium = load("res://sim/mind_podium.gd")
	var home: Dictionary = Podium._alibi_home(d, nd)
	var accounts: Dictionary = d.dialogue_memory.get("night_accounts", {})
	accounts[str(nd)] = home
	d.dialogue_memory["night_accounts"] = accounts
	if str(d.history.get(w.time_key(nd, C.NIGHT), "")).begins_with("night:") and not (nd in d.lied_nights):
		d.lied_nights.append(nd)
	# The town hears its home account as any account given before it (Codex on #643).
	Podium._town_hears(w, d, [home])
	return home

## Its reading for night nd, or {}.
static func _reading_of(c, nd: int) -> Dictionary:
	for e in c.info_log:
		if str(e.get("role", "")) == "confessor" and int(e.get("day", -1)) == nd:
			return e
	return {}

## Who answers for the Confessor, and how: {by, kind ("confirm"|"deny_other"|"came_here"|
## "came_elsewhere"), other, loc, reveal}; {} if no one does.
static func _answerer(w, d, nd: int, block: String) -> Dictionary:
	var M = _mind()
	for c in w.living():
		if c == d or c.silenced:
			continue
		if c.is_evil():
			# A bluffer only answers once it's publicly the Confessor: a teammate it confirms, anyone
			# else it denies (its own fabricated reading for that night says whom it "called").
			if not (c.claim_public and str(c.claimed_role) == "confessor"):
				continue
			var mine: Dictionary = _reading_of(c, nd)
			var loc_b: String = str(mine.get("data", {}).get("loc", ""))
			var ally: bool = load("res://sim/evil.gd").is_teammate(w, c, d.id)
			var data_b: Dictionary = mine.get("data", {})
			if ally:
				# Its reading for that night already names someone else, or says it forgot who came: "I called
				# them" would contradict it, so it says nothing (Beadle, Dec 24; found checking Vicar's
				# confessor.md, #1387).
				if not data_b.is_empty() and str(data_b.get("target", "")) != d.id:
					w.dlog.think(c.id, "confessor_answer", "Can't back %s's summons excuse for night %d: its own reading for that night says otherwise." % [d.name, nd], {"kind": "silent"})
					continue
				return {"by": c, "kind": "confirm", "other": "", "loc": loc_b, "reveal": false, "lie": true}
			var other: String = str(mine.get("data", {}).get("target", ""))
			if other != "" and other != d.id:
				return {"by": c, "kind": "deny_other", "other": other, "loc": loc_b, "reveal": false, "lie": false}
			# It "forgot" who came, and to a place on that very block: it says so, as a real one would
			# (same source).
			var here: bool = bool(data_b.get("forgot", false)) and loc_b != "" and C.loc_block(loc_b) == block
			return {"by": c, "kind": "came_here" if here else "came_elsewhere", "other": "", "loc": loc_b, "reveal": false, "lie": true}
		if c.role != "confessor":
			continue
		var e: Dictionary = _reading_of(c, nd)
		if e.is_empty():
			continue
		var data: Dictionary = e.get("data", {})
		var loc: String = str(data.get("loc", ""))
		var kind: String
		if bool(data.get("forgot", false)):
			kind = "came_here" if loc != "" and C.loc_block(loc) == block else "came_elsewhere"
		elif str(data.get("target", "")) == d.id:
			kind = "confirm"
		else:
			kind = "deny_other"
		var hidden: bool = load("res://sim/safety_lie.gd").hidden(c)
		if hidden:
			# Hidden, it comes forward only to vouch for the one it called, if it chooses to.
			if kind != "confirm":
				continue
			# Only as far as they're really in danger: with someone else firmly on the block, the
			# rope isn't theirs (Michael, Nov 29: more withholding early).
			var parts: Dictionary = {"facing_the_rope": C.DEFENCE_ROPE * (1.0 - _meeting().block_safety(w, d))}
			var cost: Dictionary = _meeting().reveal_cost(w, c)
			for k in cost:
				parts["cost_" + k] = -cost[k]
			# Coming forward early puts it in the Demon's sights, as for a protector's claim: the
			# same early-day weight (Tuning.Roles.HIDE_FROM_DEMON_CLAIM*), which fades by the third day.
			parts["cost_hides_from_demon"] = _hide_from_demon(w.day)
			# And its own early reluctance (Michael, Nov 29): full to the second day, half on the third.
			var early: float = float(Tuning.Roles.CONFESSOR.early_vouch_cost)
			if w.day <= 2:
				parts["cost_early_vouch"] = -early
			elif w.day == 3:
				parts["cost_early_vouch"] = -0.5 * early
			if not M.decide(w, c, "confessor_answer", parts, "Come forward to say I called %s that night?" % d.name):
				continue
		return {"by": c, "kind": kind, "other": str(data.get("target", "")), "loc": loc, "reveal": hidden, "lie": false}
	return {}

## The early-day weight against a hidden Confessor coming forward: a protector's claim term.
static func _hide_from_demon(day: int) -> float:
	if day <= 1:
		return Tuning.Roles.HIDE_FROM_DEMON_CLAIM
	if day == 2:
		return Tuning.Roles.HIDE_FROM_DEMON_CLAIM_D2
	return Tuning.Roles.HIDE_FROM_DEMON_CLAIM_D3

## The Confessor's answer to d's excuse: {lines, facts}. Speech, plus its coming forward (claim
## and readings) when it was hidden.
static func answer(w, d, nd: int, block: String) -> Dictionary:
	var M = _mind()
	var a: Dictionary = _answerer(w, d, nd, block)
	if a.is_empty():
		return {"lines": [], "facts": []}
	var c = a["by"]
	var lines: Array = []
	var facts: Array = []
	if a["reveal"]:
		_meeting()._come_forward(w, c, "it can vouch for %s" % d.name, lines, facts)
	elif not bool(_reading_of(c, nd).get("shared", true)):
		# Already public but that night's reading untold: it tells it now, by the usual claim path,
		# since the answer itself carries no weight (Codex on #643).
		_meeting()._go_public(w, c, lines, facts, true, true, true)
	var when: String = C.spoken_when(nd, w.day)
	var place: String = C.loc_name(str(a["loc"])) if str(a["loc"]) != "" else C.block_name(block)
	match str(a["kind"]):
		"confirm":
			lines.append(M.say_voiced(c, "confessor_confirm", "I called %s to %s %s. They speak true." % [d.name, place, when], {"name": d.name, "place": place, "when": when}))
		"deny_other":
			var other: String = w.by_id[a["other"]].name if w.by_id.has(a["other"]) else str(a["other"])
			lines.append(M.say_voiced(c, "confessor_deny_other", "It was %s I called %s, not %s." % [other, when, d.name], {"name": d.name, "other": other, "when": when}))
		"came_here":
			lines.append(M.say_voiced(c, "confessor_came_here", "Someone did come to me at %s %s, though I cannot say who." % [place, when], {"name": d.name, "place": place, "when": when}))
		_:
			lines.append(M.say_voiced(c, "confessor_came_elsewhere", "Whoever came to me %s came to %s, not there." % [when, place], {"name": d.name, "place": place, "when": when}))
	if bool(a.get("lie", false)):
		w.dlog.think(c.id, "lie", "As the claimed Confessor, answers %s's summons excuse falsely (%s): %s." % [d.name, a["kind"], "covers a teammate" if a["kind"] == "confirm" else "leaves them unexplained"], {"lie": true})
	w.dlog.think(c.id, "confessor_answer", "Answers %s's summons excuse for night %d: %s." % [d.name, nd, a["kind"]], {"kind": a["kind"]})
	return {"lines": lines, "facts": facts}
