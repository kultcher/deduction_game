## Coroner role definition and simulation hooks (docs/roles/coroner.md; Michael, Dec 25). It replaced the Executor.
##
## Once a game, just before a meeting, it secretly chooses someone. The morning after they die it learns their side, and every role
## whose working ability chose them (AbilityLog.roles_on). One that never dies tells it nothing.
##
## The reading: {"target", "chosen": the day it chose them, "align": "good" | "evil", "roles": [ids, sorted, each once]}. No roles is a
## real answer: nothing chose them. "partial": true when some are held back.
## Before that it keeps its choice to itself. It may tell one person it trusts, as a card of its own dated when it's told:
## {"target", "chosen", "assigned": true}. That says what the Coroner did, so a broken gift never changes it (Lantern, Dec 25).
extends "res://sim/role_def.gd"

const AbilityLog = preload("res://sim/ability_log.gd")
const Gifts = preload("res://sim/gifts.gd")
## By this day's meeting it chooses whether or not anyone tempting has come forward: waiting longer risks dying first.
const LAST_DAY = 2


func _init() -> void:
	id = "coroner"
	display_name = "Coroner"
	align = "good"
	kind = "info"
	status = "experimental"   # dealt only from custom scripts, or where the player lets experimental roles in (Michael, Dec 26)
	tags = ["evil_id", "role_id"]
	desc = "Once per case, before a meeting, secretly chooses someone. The morning after they die, learns their alignment, and every role whose ability chose them."
	shape = "CORONER"
	reads_the_dead = true
	names_a_gift = true
	marked_registers = true


func is_valid_gift_time(observed_at: Dictionary) -> bool:
	# The reading comes in the morning. Whom it chose is told whenever it confides that.
	return int(observed_at.get("day", -1)) >= 1


## Spent only once the town has heard its list: "if for some reason it hasn't shared its reading yet, it should stay high priority" (Michael,
## Dec 26). Evil doesn't know whom it chose, so their death tells it nothing.
func kill_claim_spent(_w, n) -> bool:
	return _list_told(n)


func gift_live_tonight(_w, n) -> bool:
	return not _list_told(n)


static func _list_told(n) -> bool:
	return n.info_log.any(func(e): return str(e.get("role", "")) == "coroner" and e.get("shared", false) and not e.get("data", {}).get("assigned", false))


func score_disclosure_tier(w, n, gift_terms: Dictionary) -> void:
	if not n.coroner_resolved:
		gift_terms["gift_keeps_giving"] = _still_to_come(w)


func _still_to_come(w) -> float:
	return Tuning.Roles.ONGOING_INFO_EARLY_CLAIM if w.day <= 1 else Tuning.Roles.ONGOING_INFO_CLAIM_D2


func implicated(d: Dictionary) -> Array:
	return [str(d.target)] if str(d.get("align", "")) == "evil" else []


func clears(d: Dictionary) -> Array:
	return [str(d.target)] if str(d.get("align", "")) == "good" else []


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	var who: String = nm.call(str(d.get("target", "")))
	if d.get("assigned", false):
		return "Chose %s" % who
	var roles: Array = d.get("roles", [])
	# In full for one or two; more won't fit a small card, so those are the bare names (Michael, Dec 25).
	var by: String = listed(roles) if roles.size() <= 2 else ", ".join(PackedStringArray(roles.map(func(r): return content().role_name(r))))
	if not d.has("align"):
		return "%s: %s" % [who, "chosen by " + by if by != "" else "nothing chose them"]
	# Their side first, and the list in small type below ("\n"). Wording approved by Michael, Dec 25.
	return "%s was %s,\n%s" % [who, str(d.align), "chosen by " + by if by != "" else "and nothing chose them"]


## "the Demon and the Seer", "the Demon, the Poisoner and the Seer"; "" for none.
static func listed(roles: Array) -> String:
	var names: Array = roles.map(func(r): return "the " + load("res://sim/content.gd").role_name(str(r)))
	if names.size() < 2:
		return "" if names.is_empty() else names[0]
	return "%s and %s" % [", ".join(PackedStringArray(names.slice(0, -1))), names[-1]]


func _chosen_text(tgt_name: String, chosen: int) -> String:
	return "I chose %s, before the meeting on day %d. If they die, I'll learn what was done to them" % [tgt_name, chosen]


## Its choice as whoever it told passes it on, which they may only once the person is dead: without "if they die", and the day said aloud
## (maintenance report, Dec 28, A10). The card keeps the plain text.
func retold_text(w, e: Dictionary) -> String:
	var d: Dictionary = e.get("data", {})
	if not d.get("assigned", false) or not w.by_id.has(str(d.get("target", ""))) or not d.has("chosen"):
		return str(e.get("text", ""))
	return "I chose %s, before the meeting on %s" % [w.by_id[str(d.target)].name, content().spoken_day(int(d.chosen))]


## The reading in plain words (a draft: the spoken lines are Herald's and Michael's).
func _reading_text(tgt_name: String, d: Dictionary) -> String:
	var parts: Array = []
	if d.has("align"):
		parts.append("%s was %s" % [tgt_name, d.align])
	var by: String = listed(d.get("roles", []))
	if by == "":
		parts.append("no ability had ever chosen them" if d.has("align") else "no ability had ever chosen %s" % tgt_name)
	else:
		parts.append("%s had chosen %s" % [by, "them" if d.has("align") else tgt_name])
	return "I learned that " + ", and that ".join(PackedStringArray(parts))


## As its teller says it (Michael, Dec 25; docs/design/coroner_lines.md), or "" for the plain words: a reading without a side (an Executor's, from an old save).
func voiced_reading(w, n, e: Dictionary, _audience: String) -> String:
	var d: Dictionary = e.get("data", {})
	if not w.by_id.has(str(d.get("target", ""))):
		return ""
	var roles: Array = d.get("roles", [])
	var slots: Dictionary = {"target": w.by_id[str(d.target)].name, "roles": ", ".join(PackedStringArray(roles.map(func(r): return content().role_name(r))))}
	if d.get("assigned", false):
		return _voice(n, "coroner_chose", slots) if d.has("chosen") else ""
	if not str(d.get("align", "")) in ["good", "evil"] or not d.has("roles"):
		return ""
	var side: String = _voice(n, "coroner_" + str(d.align), slots)
	var list: String = _voice(n, "coroner_none" if roles.is_empty() else "coroner_list", slots)
	return side + " " + list if side != "" and list != "" else ""


static func _voice(n, key: String, slots: Dictionary) -> String:
	return load("res://sim/dialogue.gd").voice_line(n.id, key, "", slots)


# ---------------------------------------------------------------- choosing

## Just before a meeting (World.open_meeting). It chooses once it knows of someone claiming a gift worth taking from the town, before the
## town or to it in private; by the second day's meeting, someone anyway (Michael, Dec 25).
func choose_before_meeting(w, n) -> void:
	if n == null or not n.alive or n.is_evil() or n.coroner_target != "" or w.day < 1:
		return
	var why: String = "claims a gift the town can't spare"
	var pick: String = _tempting(w, n)
	if pick == "" and w.day < LAST_DAY:
		w.dlog.think(n.id, "coroner_choice", "Knows of nobody the Demon would want yet: waits to choose.")
		return
	if pick == "":
		pick = _trusted(w, n)
		why = "someone it trusts, before it's too late to choose"
	if pick == "":
		return
	n.coroner_target = pick
	n.coroner_day = w.day
	w.dlog.add("coroner_choice", n.id, pick, {"day": w.day, "why": why}, "%s (Coroner) secretly chooses %s: %s." % [n.name, w.by_id[pick].name, why])


## Whoever claims the gift worth most to the town, as the town itself reckons it (MindSupport.protect_value, not the Demon's own list), that it
## believes; the more trusted of two alike. Only a gift with work still to do. "" for nobody.
func _tempting(w, n) -> String:
	var Support = load("res://sim/mind_support.gd")
	var best: String = ""
	var best_s: Array = []
	for m in w.living():
		if m == n or load("res://sim/mind.gd").susp(n, m.id) >= Tuning.Meeting.VOUCH_MAX_SUSP:
			continue
		var parts: Dictionary = Support.protect_value(w, n, m)
		if not (parts.has("readings_to_come") or parts.has("protects_the_town")):
			continue
		var s: Array = [parts.values().reduce(func(a, b): return a + b, 0.0), float(n.npc_trust.get(m.id, 0.5)), m.id]
		if best == "" or best_s < s:
			best = m.id
			best_s = s
	return best


## Someone it trusts who has claimed nothing that it knows of; failing that, whoever it trusts most.
func _trusted(w, n) -> String:
	var others: Array = w.living().filter(func(m): return m != n)
	var quiet: Array = others.filter(func(m): return not m.claim_public and str(n.known_claims.get(m.id, {}).get("role", "")) == "")
	var pool: Array = quiet if not quiet.is_empty() else others
	pool.sort_custom(func(a, b):
		var ta: float = float(n.npc_trust.get(a.id, 0.5)) - load("res://sim/mind.gd").susp(n, a.id)
		var tb: float = float(n.npc_trust.get(b.id, 0.5)) - load("res://sim/mind.gd").susp(n, b.id)
		return ta > tb if ta != tb else a.id < b.id)
	return pool[0].id if not pool.is_empty() else ""


# ---------------------------------------------------------------- confiding

## In a private talk, it may tell one person it trusts whom it chose, so that somebody can back up its word later (Michael, Dec 25). The
## trust and the chance are those of passing a reading through a friend (SocialSeed).
func maybe_confide(w, n, l) -> bool:
	if n.is_evil() or str(n.role) != id or n.coroner_target in ["", l.id] or n.coroner_resolved or not w.by_id[n.coroner_target].alive or n.dialogue_memory.has("coroner_confided"):
		return false
	if float(n.npc_trust.get(l.id, 0.5)) < Tuning.Social.SEED_TRUST_MIN or n.dialogue_memory.get("coroner_weighed", {}).has(l.id):
		return false
	var weighed: Dictionary = n.dialogue_memory.get("coroner_weighed", {})
	weighed[l.id] = w.day   # once each, as a seed is
	n.dialogue_memory["coroner_weighed"] = weighed
	var draw: float = load("res://sim/social_seed.gd")._roll(w, [w.day, n.id, l.id, "coroner_confide"])
	if w.decision_draw_override.is_valid():
		draw = w.decision_draw_override.call(w.day, w.phase, n.id, "coroner_confide", l.id, "", draw, 0)   # a test sets it
	w.dlog.decision(n.id, "coroner_confide", "tell", draw < Tuning.Social.SEED_CHANCE, {"p": Tuning.Social.SEED_CHANCE, "draw": draw, "to": l.id})
	if draw >= Tuning.Social.SEED_CHANCE:
		return false
	var e: Dictionary = _confide_to(w, n, l.id)
	load("res://sim/social.gd")._deliver(w, n, l, {"kind": "reading", "entry": e, "about": "", "from": n.id, "key": "coroner_choice:" + n.id})
	w.dlog.think(n.id, "coroner_confide", "Tells %s, whom it trusts, that it chose %s." % [l.name, w.by_id[n.coroner_target].name], {"to": l.id})
	return true


## The card of its choice, dated now, and its one telling used up.
func _confide_to(w, n, to: String) -> Dictionary:
	var e: Dictionary = {"role": id, "day": w.day, "phase": w.phase, "shared": false, "true": true,
		"data": {"target": n.coroner_target, "chosen": n.coroner_day, "assigned": true}, "text": _chosen_text(w.by_id[n.coroner_target].name, n.coroner_day)}
	n.dialogue_memory["coroner_confided"] = {"to": to, "day": w.day, "entry": e}
	return e


## The choice it has told somebody, true whoever it's asked of: it isn't in info_log.
func told_apart(n) -> Array:
	var told: Dictionary = n.dialogue_memory.get("coroner_confided", {})
	return [told.entry] if told.has("entry") else []


## Asked by the Demonologist about its gift while its person lives (docs/design/coroner_lines.md, a and b; Michael, Dec 25). They can be the one
## it tells, trusted as much as a friend would have to be. Otherwise it says it has chosen, and why it won't say whom.
func answer_gift_custom(w, n, _first_time: bool, tier: int, lines: Array, facts: Array, mind, _night_name: Callable, _block_name: Callable) -> Dictionary:
	if n.is_evil():
		if not _bluffer_chose(w) or _list_told(n) or bool(w.evil_plan.get("coroner_bluff_resolved_" + n.id, false)):
			return {}
	elif n.coroner_target == "" or n.coroner_resolved or not w.by_id[n.coroner_target].alive:
		return {}
	var told: Dictionary = n.dialogue_memory.get("coroner_confided", {})
	if not n.is_evil() and told.is_empty() and tier >= 4 and n.trust >= Tuning.Social.SEED_TRUST_MIN:
		told = {"to": "player", "entry": _confide_to(w, n, "player")}
		w.dlog.think(n.id, "coroner_confide", "Tells the Demonologist, whom it trusts, that it chose %s." % w.by_id[n.coroner_target].name, {"to": "player"})
	if str(told.get("to", "")) == "player":
		lines.append_array(mind.info_lines(w, n, [told.entry], "player", true))
		facts.append(mind.info_fact(w, n, told.entry))
	else:
		lines.append(mind.say_voiced(n, "coroner_wont_say", "I've chosen someone, but I'll not say who. If the Demon knew, it would leave them be, and I'd learn nothing."))
	n.max_tier = maxi(n.max_tier, tier)
	return {"lines": lines, "facts": facts}


## Telling the town its list, it remarks on whoever has told the town a reading of the dead person in a gift that isn't on it, the first
## of them (coroner_lines.md, f). It never says they lied: either gift may have been broken. Nothing is weighed here; that's the judge's.
## Then the friend it told whom it chose backs it up.
func after_public_reading(w, n, e: Dictionary, lines: Array, facts: Array, mind) -> void:
	var d: Dictionary = e.get("data", {})
	if not d.has("roles"):
		return
	if not d.get("partial", false):
		for r in readers_of(w, str(d.target)):
			if r.who == n.id or r.role in d.roles:
				continue
			var m = w.by_id[r.who]
			var rn: String = content().role_name(r.role)
			var a_role: String = ("an " if rn.left(1) in ["A", "E", "I", "O", "U"] else "a ") + rn
			lines.append(mind.say_voiced(n, "coroner_off_list", "%s says they read %s, but no working %s ever chose them." % [m.name, w.by_id[str(d.target)].name, rn],
				{"claimant": m.name, "target": w.by_id[str(d.target)].name, "role": rn, "a_role": a_role}))
			w.dlog.think(n.id, "coroner_off_list", "%s's %s reading of %s isn't on the list." % [m.name, rn, w.by_id[str(d.target)].name], {"claimant": m.id, "role": r.role})
			break
	_friend_speaks(w, n, d, lines, facts, mind)


## "They told me on the first day that they'd chosen Desmond" (Michael, Dec 26). Only a good friend: evil has no wish to back a real Coroner up.
## The voices are approved (Michael, Dec 26). Said only right after the list, and only of the person they were told of.
func _friend_speaks(w, n, d: Dictionary, lines: Array, facts: Array, mind) -> void:
	var told: Dictionary = n.dialogue_memory.get("coroner_confided", {})
	if not w.by_id.has(str(told.get("to", ""))) or str(told.entry.data.target) != str(d.target):
		return
	var l = w.by_id[str(told.to)]
	if not l.alive or l.silenced:
		return
	if l.is_evil():
		w.dlog.think(l.id, "coroner_friend", "Keeps quiet that %s told it whom they chose, which would back them up." % n.name, {"coroner": n.id})
		return
	var who: String = w.by_id[str(d.target)].name
	var day: String = content().spoken_day(int(told.day))
	lines.append(mind.say_voiced(l, "coroner_vouch", "%s told me on %s that they'd chosen %s." % [n.name, day, who], {"coroner": n.name, "day": day, "target": who}))
	var f: Dictionary = mind.info_fact(w, n, told.entry)
	f["via"] = l.id
	f["public"] = true
	f["text"] = "%s says %s told them on %s that they had chosen %s." % [l.name, n.name, day, who]
	facts.append(f)
	var Meeting = load("res://sim/mind_meeting.gd")
	for x in w.living():
		if x != l and x != n:
			Meeting.apply_info(w, x, n, told.entry, content().RELAY_WEIGHT * Meeting.heard_weight(x, l), l.id, false, true)
	# Only now: whoever hears a reading already told the town takes it as heard from its reader, and this is the friend's word, worth nothing
	# where the friend is evil and made it up (MindLedger's `passed_on`, CoronerList.vouched; Codex on #1517).
	told.entry["shared"] = true
	w.dlog.think(l.id, "coroner_friend", "Backs up %s, who had told it of choosing %s." % [n.name, who], {"coroner": n.id, "target": str(d.target)})


## Everyone who has told the town a reading that names `id`, in a gift that chooses people: [{"who", "role"}], each once.
static func readers_of(w, id: String) -> Array:
	var out: Array = []
	for m in w.npcs:
		var role: String = str(m.claimed_role)
		if not m.claim_public or not (AbilityLog.READS.has(role) or role == "confessor"):
			continue
		for o in m.info_log:
			var named = o.get("data", {}).get(AbilityLog.READS.get(role, "target"), [])
			if str(o.get("role", "")) == role and o.get("shared", false) and not o.get("disowned", false) and id in (named if named is Array else [str(named)]):
				out.append({"who": m.id, "role": role})
				break
	return out


## Whoever it told keeps it to themselves while the person lives, so evil can't play around the choice. Once the town has heard it there's nothing to pass
## on, and a repeat would count as heard from the Coroner (Lantern on #1517; _friend_speaks).
func may_pass_on(w, e: Dictionary) -> bool:
	var d: Dictionary = e.get("data", {})
	return not d.get("assigned", false) or (not e.get("shared", false) and (not w.by_id.has(str(d.get("target", ""))) or not w.by_id[str(d.target)].alive))


# ---------------------------------------------------------------- the reading

func run_morning_gift(w, n) -> bool:
	if w.day < 1 or w.phase != content().MORNING or n == null or not n.alive or n.is_evil():
		return false
	if n.coroner_resolved or n.coroner_target == "" or not w.by_id.has(n.coroner_target):
		return false
	var ex = w.by_id[n.coroner_target]
	if ex.alive:
		return false
	n.coroner_resolved = true
	var st = w.storyteller
	var align_true: String = "evil" if ex.is_evil() else "good"
	var d: Dictionary = {"target": ex.id, "chosen": n.coroner_day, "align": align_true, "roles": AbilityLog.roles_on(w, ex.id)}
	var entry: Dictionary = {}
	var marked: bool = false
	# Whether a Marked soul reads as evil is the Storyteller's call, at the judge's rate under a neutral lean, as for the Gravedigger. The
	# list reads abilities, not people, so the Mark never touches it.
	if ex.secret_mod == "marked" and (st.marked_check(w, n, ex, "evil", Tuning.Roles.GRAVEDIGGER.marked_evil_chance) if st != null else w.chance(Tuning.Roles.GRAVEDIGGER.marked_evil_chance)):
		d.align = "evil"
		entry["why"] = "a Marked soul reads as evil"
		marked = true
	var broken: String = _go_wrong(w, n, ex, d, align_true) if n.gift_broken() else ""
	if broken != "":
		entry["why"] = broken
	if marked and d.align == "evil" and broken == "" and st != null:
		st.note_reading(w, "marked", n, [ex.id], "evil", align_true)   # only a reading heard as the Mark's (Codex on #799)
	entry["data"] = d
	entry["true"] = d.align == align_true and d.roles == AbilityLog.roles_on(w, ex.id)
	entry["text"] = _reading_text(ex.name, d)
	w._add_info(n, entry)
	return true


## A broken gift's reading, changed in `d` (docs/design/storyteller.md, "Coroner"; Michael, Dec 25 and 26). One roll covers it all: three times in
## four the list is wrong, and about half of those times their side as well. Leaning evil, with a lie to tell that helps evil, it always tells it.
## Returns why, or "" when it came out true.
func _go_wrong(w, n, ex, d: Dictionary, align_true: String) -> String:
	var st = w.storyteller
	var on: bool = st != null and st.is_active()
	var truth: Dictionary = {"align": align_true, "roles": d.roles.duplicate()}
	var ctx: Dictionary = {"for": n.id, "subject": ex.id}
	var draw := func() -> float: return st.rng.randf() if on else w.rng.randf()
	var helps: Array = _helpful_lies(w, ex, d.roles)
	var why: String = ""
	if not helps.is_empty() and on and st.leans_evil(w, "coroner_broken", ctx):
		d.roles = helps[0].roles
		why = helps[0].why
	elif draw.call() < Tuning.Storyteller.CORONER_BROKEN_WRONG:
		var lists: Array = _mistaken_lists(w, ex, d.roles)
		if lists.is_empty():
			return ""
		d.roles = lists[mini(int(draw.call() * lists.size()), lists.size() - 1)]
		why = "a broken gift: a false list"
	if why == "":
		return ""
	# Wrong about their side too: never "evil" of someone the Demon killed or the town saw proven good (Michael, Dec 11).
	if draw.call() < Tuning.Storyteller.CORONER_BROKEN_SIDE and (align_true == "evil" or not C_GD().never_reads_evil(w, ex)):
		d.align = "good" if align_true == "evil" else "evil"
	if on:
		st.note_reading(w, st.broken_cause(n), n, [ex.id], {"align": d.align, "roles": d.roles}, truth)
	return why


## What evil would have a broken list say, the best first: leave out the gift of an honest reader it's framing, then add one a teammate says it
## read them with. Each still leaves something true on a list of several.
func _helpful_lies(w, ex, roles: Array) -> Array:
	var frames: Array = [str(w.evil_plan.get("scapegoat", "")), str(w.evil_plan.get("demon_frame", ""))]
	var out: Array = []
	for r in readers_of(w, ex.id):
		if not w.by_id[r.who].is_evil() and r.who in frames and r.role in roles:
			out.append({"roles": roles.filter(func(q): return q != r.role), "why": "a broken gift: leaves out the %s of %s, whom evil is framing" % [content().role_name(r.role), r.who]})
	for r in readers_of(w, ex.id):
		if w.by_id[r.who].is_evil() and not r.role in roles:
			out.append({"roles": _with(roles, r.role), "why": "a broken gift: adds the %s that %s claims" % [content().role_name(r.role), r.who]})
	return out


## The wrong lists someone could believe: one real role swapped for a false one. The killer of someone who died at night stays, with a false one
## added when there's no other to swap, as to an empty list.
func _mistaken_lists(w, ex, roles: Array) -> Array:
	var fixed: Array = roles.filter(_kills) if str(ex.death_cause) == "demon" else []
	var loose: Array = roles.filter(func(r): return not r in fixed)
	var out: Array = []
	for f in false_roles(w).filter(func(r): return not r in roles):
		if loose.is_empty():
			out.append(_with(roles, f))
		for r in loose:
			out.append(_with(roles.filter(func(q): return q != r), f))
	return out


## Roles a false list can add: on the script, able to choose someone, and nothing the town would know was false. Never a killer, as a second would
## point to a Maniac; nor a Martyr, who offers in public; nor a Revenant, whose curse the town is warned of; nor another Coroner.
static func false_roles(w) -> Array:
	return (w.case_script.town + w.case_script.minions).filter(func(r): return AbilityLog.READS.has(r) or r in ["warden", "confessor", "poisoner", "changeling"])


static func _kills(role) -> bool:
	return str(role) == "maniac" or load("res://sim/content.gd").is_demon(str(role))


static func _with(roles: Array, role: String) -> Array:
	var out: Array = roles.duplicate()
	if not role in out:
		out.append(role)
	out.sort()
	return out


# ---------------------------------------------------------------- evil's bluff

static func C_GD():
	return load("res://sim/content.gd").role_def("gravedigger")


## Whom it chose is a secret, so there's nothing to make up until somebody dies. A bluffer gives nobody a name: it can say it chose whoever
## just died (Michael, Dec 25).
func generate_bluff_reading(_w, _n, _plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	return {}


## Pressed about its gift with no list to tell, it says what an honest Coroner who doesn't trust you would.
func _bluffer_chose(w) -> bool:
	return w.day > LAST_DAY or (w.day == LAST_DAY and w.phase == content().NIGHT)


## The morning after a death, it may say the dead were whom it chose: always when the list has a use to evil, else about two times in three.
func run_morning_bluff(w, n) -> bool:
	if w.day < 2 or w.phase != content().MORNING or n == null or not n.alive or not n.is_evil():
		return false
	var plan: Dictionary = w.evil_plan
	if str(plan.get("bluffs", {}).get(n.id, "")) != "coroner" or bool(plan.get("coroner_bluff_resolved_" + n.id, false)):
		return false
	# Turned by the Revenant's curse with its real list already told, it has nothing left to tell: a second would give the curse away
	# (maintenance report, Dec 28, A8).
	if _list_told(n):
		return false
	var dead: Array = w.npcs.filter(func(m): return m != n and not m.alive and int(m.death_day) == w.day - 1)
	# A name it has given somebody it keeps to (Beadle; docs/roles/coroner.md).
	var named: Array = n.info_log.filter(func(e): return str(e.get("role", "")) == "coroner" and e.get("data", {}).get("assigned", false) and e.get("shared", false))
	# So does one turned by the curse, of whom it named to a friend or the player before.
	if named.is_empty() and n.dialogue_memory.has("coroner_confided"):
		named = [n.dialogue_memory.coroner_confided.entry]
	if not named.is_empty():
		dead = dead.filter(func(m): return m.id == str(named[0].data.target))
	if dead.is_empty():
		return false
	var lists: Array = dead.map(func(m): return made_up_list(w, n, m))
	var useful: Array = lists.filter(func(l): return l.useful)
	if useful.is_empty() and not w.decision_roll(n, "coroner_bluff_tells", Tuning.Evil.CORONER_BLUFF_TELLS_CHANCE):
		return false
	var l: Dictionary = useful[0] if not useful.is_empty() else w.pick(lists)
	plan["coroner_bluff_resolved_" + n.id] = true
	var entry: Dictionary = {"day": w.day, "phase": content().MORNING, "role": "coroner", "shared": false, "true": false, "fake": true,
		"why": "evil fabrication: " + load("res://sim/evil.gd").named(w, l.why), "data": l.data, "text": _reading_text(w.by_id[l.data.target].name, l.data)}
	n.info_log.append(entry)
	w.dlog.add("fake_info", n.id, "", entry, "%s (evil, bluffing coroner) prepares: %s [%s]" % [n.name, entry["text"], l.why])
	return true


## The list `n` would make up for the dead `ex`: {"data", "why", "useful"}. It starts from what an honest one would show as far as evil can tell
## (its own killer, and every gift someone says they read them with), then (Michael, Dec 26):
##   - leaves out an honest reader, who then looks like a liar: one evil is framing, or, unless it means to blend in, another;
##   - keeps a teammate's claimed gift on it, which then looks real;
##   - adds the Poisoner, when what the dead person read hurts evil; leaves out a real one, when what they read was false and helps;
##   - calls a good person who was hanged evil, half the time, so the town thinks it's ahead.
func made_up_list(w, n, ex) -> Dictionary:
	var Evil = load("res://sim/evil.gd")
	var frames: Array = [str(w.evil_plan.get("scapegoat", "")), str(w.evil_plan.get("demon_frame", ""))]
	var ours: Array = AbilityLog.by_evil(w, ex.id)
	var whys: Array = []
	var roles: Array = ours.filter(_kills) if str(ex.death_cause) == "demon" else []
	var readers: Array = readers_of(w, ex.id).filter(func(r): return r.who != n.id)
	var honest: Array = readers.filter(func(r): return not w.by_id[r.who].is_evil() and not w.proven_good(r.who))
	var out: Array = honest.filter(func(r): return r.who in frames)
	if out.is_empty() and not honest.is_empty() and not w.chance(Evil.blend_chance(w, n, true)):
		out = honest
	var gone: Dictionary = out[0] if not out.is_empty() else {}
	if not gone.is_empty():
		whys.append("left out the %s of %s, who had read them" % [content().role_name(gone.role), gone.who])
	for r in readers:
		if not gone.is_empty() and r.role == gone.role:
			continue
		roles = _with(roles, r.role)
		if w.by_id[r.who].is_evil():
			whys.append("put the %s that %s claims on the list" % [content().role_name(r.role), r.who])
	# Never a gift that a Town Hall record it has heard and somebody's claim rule out (Michael, Jan 1; Codex on #1816).
	var spoilt: Array = roles.filter(func(r): return load("res://sim/heard_records.gd").ruled_out(w, n, str(r)) != "")
	if not spoilt.is_empty():
		roles = roles.filter(func(r): return not r in spoilt)
		whys.append("left off the %s, which the Town Hall's record and somebody's claim rule out" % ", ".join(PackedStringArray(spoilt.map(func(r): return content().role_name(r)))))
	# What the dead person told the town, against evil's own knowledge of who is who.
	var told: Array = ex.info_log.filter(func(e): return e.get("shared", false) and not e.get("disowned", false)) if not ex.is_evil() else []
	var hurts: bool = told.any(func(e): return Gifts.implicated(e).any(func(x): return w.by_id.has(x) and w.by_id[x].is_evil()) or Gifts.clears(e).any(func(x): return x in frames))
	var serves: bool = told.any(func(e): return Gifts.implicated(e).any(func(x): return w.by_id.has(x) and not w.by_id[x].is_evil()))
	if hurts and "poisoner" in w.case_script.minions:
		roles = _with(roles, "poisoner")
		whys.append("put the Poisoner on the list, against what they had read")
	elif serves and "poisoner" in ours:
		whys.append("left out the Poisoner, whose poison made them read falsely")
	var align: String = "good"
	if ex.is_evil():
		# A dead teammate: blend in, or cover for them (Michael, Nov 18; Evil.blend_chance).
		align = "evil" if w.chance(Evil.blend_chance(w, n, true)) else "good"
		whys.append("called the late %s, a teammate, %s" % [ex.id, "evil, to pass as honest" if align == "evil" else "good, to cover for them"])
	elif str(ex.death_cause) == "executed" and not C_GD().never_reads_evil(w, ex) and w.decision_roll(n, "coroner_bluff_calls_evil", Tuning.Evil.CORONER_BLUFF_CALLS_EVIL_CHANCE):
		align = "evil"
		whys.append("called %s, hanged and good, evil" % ex.id)
	var useful: bool = not whys.is_empty()
	return {"data": {"target": ex.id, "chosen": mini(int(ex.death_day), LAST_DAY), "align": align, "roles": roles}, "useful": useful,
		"why": ", and ".join(PackedStringArray(whys)) if useful else "told what an honest Coroner would of the late %s" % ex.id}


## A late Coroner's list that evil says it was told: of the last to die while the Coroner still lived to learn of it.
func fake_medium_reading(w, n, dd, _s: String, _sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	# It chooses once: if they had said whom, it's about them, and there's no second list (Michael, Dec 27; playtest 54667).
	var chosen: String = ""
	for pe in dd.info_log:
		if pe.get("shared", false) and str(pe.get("role", "")) == "coroner":
			if not pe.get("data", {}).get("assigned", false):
				return {}
			chosen = str(pe["data"].get("target", ""))
	var before: Array = w.npcs.filter(func(x): return x != dd and not x.alive and int(x.death_day) >= 1 and int(x.death_day) < int(dd.death_day) and chosen in ["", x.id])
	if before.is_empty():
		return {}
	before.sort_custom(func(a, b): return int(a.death_day) > int(b.death_day) if a.death_day != b.death_day else a.id < b.id)
	var ex = before[0]
	var l: Dictionary = made_up_list(w, n, ex)
	e["day"] = int(ex.death_day) + 1
	e["phase"] = content().MORNING
	e["data"] = l.data
	e["text"] = _reading_text(ex.name, l.data)
	return {"entry": e, "why": "made up a list from the late Coroner %s: %s" % [dd.id, l.why], "frames": not ex.is_evil() and l.data.align == "evil"}
