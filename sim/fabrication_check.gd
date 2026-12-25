## Evil fabrications check what's already public (BACKLOG [decided], from playtest 26532).
##
## Before an evil member's made-up reading joins what it can tell, it asks how the town would
## read it beside the readings already shared: a neutral listener on the public record (the
## shared judge's `CaseEval.evaluate`), with and without the fabrication. If the fabrication
## lifts the town's chance that the liar or a teammate is evil by more than a margin, a roll
## scaled by Insight decides whether the liar notices. Noticed, it thinks of a better lie:
## its bluff rule's other plausible readings (`RoleDef.bluff_alternatives`), keeping one
## that points at nobody on the team and still pushes the scapegoat (Michael, Nov 17). With
## none, it keeps the reading quiet: told if it's asked for, not volunteered (Michael, Dec 11), and checked again as the record moves. Unnoticed, the self-incriminating reading goes out as before: careless liars
## still slip, and the player can catch them.
##
## The same check runs again just before an untold reading is first told, when the public
## record has moved since (`Evil.recheck_lies`; Michael, Dec 10): a lie made up at night can
## be undone by the morning's death or another's reading. The second time it also notices a
## pointless lie, one that accuses only people since proven innocent.
##
## Every outcome is logged (`think`, topic `lie`), and stored on the entry as `vet` for the
## measurement tools.
##
## Scope: report-shaped readings only. Night Watch, Wakeman and Medium fabrications become sighting
## cards in the judge and aren't checked (or used as public context) here.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Gifts = preload("res://sim/gifts.gd")
const ReasonAttribution = preload("res://workshop/reason_attribution.gd")

const SKIP_ROLES: Array = ["nightwatch", "wakeman", "medium"]

## Public events that can change how a reading is judged. Talk (votes, accusations) isn't here.
const RECORD_EVENTS: Array = ["demon_death", "silenced", "martyr", "martyr_declared", "ward_announced", "curse", "curse_lifted", "omen_hanged"]

static var enabled: bool = true


## What the public record held when a lie was last checked: two equal keys mean nothing that
## bears on it has come out since, so it needn't be judged again.
static func record_key(w) -> String:
	var events: int = 0
	for ev in w.public_log:
		if str(ev.get("kind", "")) in RECORD_EVENTS:
			events += 1
	return "%d:%d:%d" % [public_cards(w).size(), events, w.executions.size()]


## Whether the town has good cause to think `id` innocent: a Martyr's save proved them, the Demon
## killed them, or a ward was announced to have stopped the Demon's attack on them (the judge reads
## that as a Demon victim too: public_evidence.gd; Beadle on #916).
static func publicly_innocent(w, id: String) -> bool:
	return w.proven_good(id) or w.public_log.any(func(ev): return str(ev.get("kind", "")) in ["demon_death", "ward_announced"] and id in ev.get("subjects", []))


## A lie with no one left to frame: everyone it points at has since been proven innocent.
static func pointless(w, entry: Dictionary) -> bool:
	var aimed: Array = Gifts.implicated(entry)
	return not aimed.is_empty() and aimed.all(func(x): return publicly_innocent(w, str(x)))


## A reading entry as a public report card (the shape ReasonAttribution's probe card uses).
static func _card(src_id: String, e: Dictionary, idx: int) -> Dictionary:
	var role: String = str(e.get("role", ""))
	var nd: int = int(e.get("day", 0))
	var phase_name: String = "night"
	if e.has("phase") and int(e.get("phase", C.NIGHT)) != C.NIGHT:
		phase_name = str(C.PHASES[int(e.phase)]).to_lower()
	return {
		"id": "fabcheck:%s:%d:%s:%d" % [src_id, nd, role, idx],
		"kind": "report",
		"source": src_id,
		"role": role,
		"night": nd if phase_name == "night" or role in ["martyr", "sexton"] else -1,
		"observed_at": {"day": nd, "phase": phase_name},
		"data": e.get("data", {}).duplicate(true),
		"subject": "",
		"subjects": [],
	}


## Every reading shared so far, as cards.
static func public_cards(w) -> Array:
	var out: Array = []
	for p in w.npcs:
		for i in range(p.info_log.size()):
			var e: Dictionary = p.info_log[i]
			if not e.get("shared", false) or e.get("disowned", false) or str(e.get("role", "")) in SKIP_ROLES:
				continue
			out.append(_card(p.id, e, i))
	return out


static func _posteriors(view: Dictionary, cards: Array, ids: Array) -> Dictionary:
	view.cards = cards
	var cs: Dictionary = Solver.empty_case()
	cs.cards = cards.map(func(c): return c.id)
	cs.conclusion = {"type": "evil", "target": ids[0], "at": view.alignment_epoch}
	var ev: Dictionary = CaseEval.evaluate(view, cs, CaseEval.neutral_listener(view))
	if ev.get("impossible", false):
		return {}
	var out: Dictionary = {}
	for id in ids:
		out[id] = float(ev.get("people", {}).get(id, {}).get("posterior", 0.0))
	return out


## How likely the town would think each of `ids` is evil if the Demon killed `victim` tonight, on
## the readings already shared (the same neutral listener), or {} if it can't be judged.
static func after_death(w, victim: String, cards: Array, ids: Array) -> Dictionary:
	return _posteriors(ReasonAttribution.public_view_from_world(w, victim), cards, ids)


## How likely the town would think `demon` is the Demon if `victim` died tonight, on the readings
## already shared, weighed as the town would weigh them (the same neutral listener, with its honest
## doubt that a gift failed; nothing evil privately knows of poison or made-up readings): from the
## joint judgement's worlds, summed by who leads the team (DemonCandidates). -1 if it can't be judged.
static func demon_after_death(w, victim: String, cards: Array, demon: String) -> float:
	var view: Dictionary = ReasonAttribution.public_view_from_world(w, victim)
	view.cards = cards
	var dc: Dictionary = load("res://workshop/demon_candidates.gd").of(view, CaseEval.neutral_listener(view), cards.map(func(c): return c.id))
	if dc.is_empty() or not dc.has(demon):
		return -1.0
	return float(dc[demon].get("demon", 0.0))


## How far `entry`, told by `n`, would lift the town's chance that each of evil's living
## members is evil: {"lift", "who", "before", "after"}, or {} if it can't be judged.
static func assess(w, n, entry: Dictionary, extra: Array = []) -> Dictionary:
	if str(entry.get("role", "")) in SKIP_ROLES:
		return {}
	var team: Array = w.evil_team().filter(func(m): return m.alive).map(func(m): return m.id)
	# The team's Revenant while it is the Minion frame is meant to be suspected: a lie that points at
	# it doesn't count against the liar (Michael, Dec 18). The Demon and every other teammate stay
	# protected, and so does the Revenant telling its own lie.
	var rv: String = load("res://sim/evil_frames.gd").revenant_frame(w)
	if rv != "" and rv != n.id:
		team.erase(rv)
	if not (n.id in team):
		team.append(n.id)
	var ids: Array = team.duplicate()
	for x in extra:
		if x != "" and w.by_id.has(x) and not (x in ids):
			ids.append(x)
	var view: Dictionary = ReasonAttribution.public_view_from_world(w)
	var cards: Array = public_cards(w)
	var before: Dictionary = _posteriors(view, cards, ids)
	var with_fake: Array = cards.duplicate()
	with_fake.append(_card(n.id, entry, -1))
	var after: Dictionary = _posteriors(ReasonAttribution.public_view_from_world(w), with_fake, ids)
	return lift_of(before, after, team, n.id)


## The lift from the town's chances before and after the fabrication (`assess`'s arithmetic).
static func lift_of(before: Dictionary, after: Dictionary, team: Array, teller: String) -> Dictionary:
	if before.is_empty():
		# The public record already fits no world, before this reading: that says nothing
		# about the new lie, so it can't be judged and goes out as before (Steward A1, Nov 17:
		# otherwise every reading and every alternative looked self-incriminating, and evil
		# held all its readings for as long as the record stayed impossible).
		return {}
	if after.is_empty():
		# The fabrication can't stand beside the public record at all: the town would see a
		# liar. Count it as the largest lift on the teller.
		return {"lift": 1.0, "who": teller, "before": before, "after": after, "impossible": true}
	var lift: float = -INF
	var who: String = ""
	for id in team:
		var d: float = float(after.get(id, 0.0)) - float(before.get(id, 0.0))
		if d > lift:
			lift = d
			who = id
	return {"lift": snappedf(lift, 0.001), "who": who, "before": before, "after": after}


## Vet a fresh fabrication. `alternatives` returns the bluff rule's other plausible
## readings ([{"entry", "why"}], already stamped); `scapegoat` is evil's chosen target.
## Returns {"entry", "outcome": "ok"|"slipped"|"reworked"|"held", "why": the chosen
## alternative's reason or ""}. A held entry is the caller's to keep quiet: told if asked for, not volunteered.
##
## `recheck`: looking again at a lie made earlier and not yet told. A pointless one counts as a
## reason to change it too, though never to keep it back. `known`: it noticed the trouble at an
## earlier check, so it doesn't roll to notice again (or it would slip in the end).
static func vet(w, n, entry: Dictionary, alternatives: Callable, scapegoat: String = "", recheck: bool = false, known: bool = false) -> Dictionary:
	if not enabled:
		return {"entry": entry, "outcome": "ok", "why": ""}
	var r: Dictionary = _vet(w, n, entry, alternatives, scapegoat, recheck, known)
	r["entry"]["vet"]["record"] = record_key(w)
	return r


static func _vet(w, n, entry: Dictionary, alternatives: Callable, scapegoat: String, recheck: bool, known: bool) -> Dictionary:
	var tune = Tuning.Evil
	var a: Dictionary = assess(w, n, entry)
	var incriminates: bool = not a.is_empty() and float(a.lift) > tune.FABRICATION_CHECK_MARGIN
	var no_use: bool = recheck and not incriminates and pointless(w, entry)
	if not incriminates and not no_use:
		entry["vet"] = {"outcome": "ok", "lift": a.get("lift", 0.0)}
		if not recheck:
			var t: Dictionary = _truth_instead(w, n, entry, alternatives, scapegoat)
			if not t.is_empty():
				return t
		return {"entry": entry, "outcome": "ok", "why": ""}
	var insight: float = float(n.traits.get("insight", 0.5))
	var p_notice: float = tune.FABRICATION_NOTICE_BASE + tune.FABRICATION_NOTICE_INSIGHT * insight
	if no_use:
		return _vet_pointless(w, n, entry, alternatives, scapegoat, float(a.get("lift", 0.0)), known or w.decision_roll(n, "notice_pointless_lie", p_notice, {"insight": insight}), known)
	var noticed: bool = known or w.decision_roll(n, "notice_self_incrimination", p_notice, {"insight": insight, "lift": a.lift, "who": a.who})
	if not noticed:
		entry["vet"] = {"outcome": "slipped", "lift": a.lift, "who": a.who}
		w.dlog.think(n.id, "lie", "Didn't notice that its made-up %s reading would turn the town on %s." % [C.role_name(str(entry.get("role", ""))), _name(w, a.who)], {"lie": true})
		return {"entry": entry, "outcome": "slipped", "why": ""}
	# A better lie: of the rule's other readings, those that point at nobody on the team; of
	# those, the one that still pushes the scapegoat hardest.
	var best: Dictionary = _better_lie(w, n, alternatives, scapegoat, recheck)
	if not best.is_empty():
		var chosen: Dictionary = best.entry
		chosen["vet"] = {"outcome": "reworked", "lift": a.lift, "who": a.who, "new_lift": best.lift, "pushes_scapegoat": snappedf(best.push, 0.001)}
		w.dlog.think(n.id, "lie", "Saw that its made-up %s reading would turn the town on %s, and told a safer one instead: %s" % [C.role_name(str(entry.get("role", ""))), _name(w, a.who), str(chosen.get("text", ""))], {"lie": true})
		return {"entry": chosen, "outcome": "reworked", "why": best.why, "who": a.who, "note": rework_note(w, a.who)}
	entry["vet"] = {"outcome": "held", "lift": a.lift, "who": a.who}
	if not known:
		w.dlog.think(n.id, "lie", "Saw that its made-up %s reading would turn the town on %s, and with no safer one to tell, kept it quiet." % [C.role_name(str(entry.get("role", ""))), _name(w, a.who)], {"lie": true})
	return {"entry": entry, "outcome": "held", "why": ""}


## Of the rule's other readings, one that points at nobody on the team and pushes the scapegoat
## hardest: {"entry", "why", "lift", "push"}, or {}. `recheck` leaves out the pointless ones.
static func _better_lie(w, n, alternatives: Callable, scapegoat: String, recheck: bool) -> Dictionary:
	var best: Dictionary = {}
	for alt in alternatives.call():
		var e2: Dictionary = alt.get("entry", {})
		if e2.is_empty() or (recheck and pointless(w, e2)):
			continue
		var b: Dictionary = assess(w, n, e2, [scapegoat])
		if b.is_empty() or b.get("impossible", false) or float(b.lift) > Tuning.Evil.FABRICATION_CHECK_MARGIN:
			continue
		var push: float = 0.0
		if scapegoat != "" and b.after.has(scapegoat):
			push = float(b.after[scapegoat]) - float(b.before.get(scapegoat, 0.0))
		if best.is_empty() or push > float(best.push):
			best = {"entry": e2, "why": str(alt.get("why", "")), "lift": float(b.lift), "push": push}
	return best


## A lie that does its teller no harm but has no one left to frame. Noticed, it's changed for a
## better one if there is one; otherwise it's told all the same.
static func _vet_pointless(w, n, entry: Dictionary, alternatives: Callable, scapegoat: String, lift: float, noticed: bool, known: bool) -> Dictionary:
	var rn: String = C.role_name(str(entry.get("role", "")))
	if not noticed:
		entry["vet"] = {"outcome": "slipped", "lift": lift, "pointless": true}
		w.dlog.think(n.id, "lie", "Didn't notice that its made-up %s reading now points only at people proven innocent." % rn, {"lie": true})
		return {"entry": entry, "outcome": "slipped", "why": ""}
	var best: Dictionary = _better_lie(w, n, alternatives, scapegoat, true)
	if best.is_empty():
		entry["vet"] = {"outcome": "ok", "lift": lift, "pointless": true}
		if not known:
			w.dlog.think(n.id, "plan", "Evil: its made-up %s reading now points only at people proven innocent, but it has no better one; it will tell it as it is." % rn)
		return {"entry": entry, "outcome": "ok", "why": ""}
	var chosen: Dictionary = best.entry
	chosen["vet"] = {"outcome": "reworked", "lift": lift, "pointless": true, "new_lift": best.lift, "pushes_scapegoat": snappedf(best.push, 0.001)}
	w.dlog.think(n.id, "lie", "Saw that its made-up %s reading now points only at people proven innocent, and changed it before telling it: %s" % [rn, str(chosen.get("text", ""))], {"lie": true})
	return {"entry": chosen, "outcome": "reworked", "why": best.why, "note": POINTLESS_NOTE}


## Truth when the lie gains little (Michael, Dec 18: the one truth option chosen; "earn trust, lie
## later" and the counter-claimer check were not). A fresh lie that's safe but barely moves the town
## against its frame (by less than LIE_GAINS_LITTLE in the town's chance) is swapped for one of its
## rule's readings that evil knows to be true (`believed_true`): the cheapest that is safe for the
## team and doesn't point straight at a teammate. The lie stands when it shields a teammate: when the
## truth would leave one more suspected than the lie does, by as much (Michael, Dec 21; Steward A1).
## Its reason is logged; the entry stays a made-up one for the reveal. {} keeps the lie.
static func _truth_instead(w, n, entry: Dictionary, alternatives: Callable, scapegoat: String) -> Dictionary:
	if scapegoat == "" or believed_true(w, entry) != 0:
		return {}
	var a: Dictionary = assess(w, n, entry, [scapegoat])
	if a.is_empty() or not a.after.has(scapegoat):
		return {}
	var push: float = float(a.after[scapegoat]) - float(a.before.get(scapegoat, 0.0))
	if push >= Tuning.Evil.LIE_GAINS_LITTLE:
		return {}
	# The truth it tells is safe for its team by the usual bar, never points straight at a teammate
	# (a reading that implicates two or fewer, one of them evil), and is the cheapest such. Golden
	# seed 692 on this PR: a Seer bluffer's truth was "one of Agnes and Hollis is the Demon", its own.
	# Nor does it clear anyone its earlier readings under this frame implicated: a truth told on purpose
	# keeps the liar's story, as its frame memory does (Codex on #1111).
	var story: Array = n.bluff_frame.get(scapegoat, []).filter(func(x): return not publicly_innocent(w, str(x)))
	var best: Dictionary = {}
	var best_lift: float = INF
	for alt in alternatives.call():
		var e2: Dictionary = alt.get("entry", {})
		if e2.is_empty() or believed_true(w, e2) != 1:
			continue
		if Gifts.clears(e2).any(func(x): return x in story):
			continue
		var imp: Array = Gifts.implicated(e2)
		if imp.size() <= 2 and imp.any(func(id): return w.by_id.has(id) and w.by_id[id].is_evil()):
			continue
		var b: Dictionary = assess(w, n, e2)
		if b.is_empty() or b.get("impossible", false) or float(b.lift) > Tuning.Evil.FABRICATION_CHECK_MARGIN:
			continue
		if float(b.lift) < best_lift:
			best_lift = float(b.lift)
			best = {"entry": e2, "why": str(alt.get("why", "")), "after": b.after}
	if best.is_empty():
		return {}
	for id in best["after"]:
		if id != n.id and id != scapegoat and a.after.has(id) and w.by_id[id].is_evil() and float(best.after[id]) - float(a.after[id]) >= Tuning.Evil.LIE_GAINS_LITTLE:
			w.dlog.think(n.id, "plan", "Evil: keeps its made-up %s reading, though it does little against %s: the truth would leave %s more suspected." % [C.role_name(str(entry.get("role", ""))), _name(w, scapegoat), _name(w, id)],
				{"use": "lie_shields", "shields": id})
			return {}
	var t: Dictionary = best["entry"]
	t["vet"] = {"outcome": "truth", "lift": best_lift, "lie_push": snappedf(push, 0.001)}
	w.dlog.think(n.id, "lie", "Its made-up %s reading would barely move the town against %s, so it told the truth instead: %s" % [C.role_name(str(entry.get("role", ""))), _name(w, scapegoat), str(t.get("text", ""))],
		{"lie": false, "use": "truth_little_gain", "push": snappedf(push, 0.001)})
	return {"entry": t, "outcome": "truth", "why": str(best["why"]), "note": TRUTH_NOTE}

## The reveal's note on a made-up reading told true because the lie gained little (draft wording,
## for Michael).
const TRUTH_NOTE: String = "the lie would have gained it little, so it told the truth"

## Whether evil, knowing its own team, takes a reading to be true: 1 true, 0 false, -1 can't say. Only
## for gifts that read alignment, which evil knows (Seer, Dowser, Diviner, Archivist, Magistrate); a Marked or
## Delusional soul's quirks it doesn't know are ignored, as evil would.
## `as_taken`: judge by alignment on the night the reading was taken, as evil, knowing when its team
## grew, can: a soul the Revenant's curse turned since then was good when read (smarter evil 3.1;
## seed 54875 had a true Dowser reading taken for a Delusional one).
## `holder_id`, with as_taken: whose reading it is, to find evil's note of its team then.
static func believed_true(w, entry: Dictionary, as_taken: bool = false, holder_id: String = "") -> int:
	var d: Dictionary = entry.get("data", {})
	# As taken: evil's team as it stood then, noted when the reading was taken (World._note_team_then),
	# else the curse's dates (evil_as_taken).
	var then: Dictionary = team_then(w, holder_id, entry) if as_taken else {}
	var ev: Callable = func(id: String) -> bool:
		if not then.is_empty():
			return id in then.get("evil", [])
		if not w.by_id.has(id):
			return false
		return evil_as_taken(w.by_id[id], entry) if as_taken else w.by_id[id].is_evil()
	var role_of: Callable = func(id: String) -> String:
		if then.get("roles", {}).has(id):
			return str(then["roles"][id])
		return str(w.by_id[id].role) if w.by_id.has(id) else ""
	var demon_now: String = str(then.get("demon", w.demon_id))
	match str(entry.get("role", "")):
		"seer":
			if not d.has("yes"):
				return -1
			var has_demon: bool = d.get("pair", []).any(func(id): return str(id) == demon_now or C.is_demon(role_of.call(str(id))))
			return 1 if bool(d["yes"]) == has_demon else 0
		"dowser":
			if not d.has("count"):
				return -1
			return 1 if int(d["count"]) == d.get("group", []).filter(func(id): return ev.call(str(id))).size() else 0
		"diviner":
			if not d.has("yes"):
				return -1
			# By role: the Demon doesn't count, nor a soul the curse turned, who keeps a townsfolk's gift.
			var has_minion: bool = d.get("group", []).any(func(id): return str(id) != demon_now and C.is_minion(role_of.call(str(id))))
			return 1 if bool(d["yes"]) == has_minion else 0
		"archivist":
			if not d.has("role"):
				return -1
			return 1 if d.get("pair", []).any(func(id): return role_of.call(str(id)) == str(d["role"])) else 0
		"magistrate":
			if not d.has("same"):
				return -1
			var a: String = str(d.get("nominator", ""))
			var b: String = str(d.get("nominee", ""))
			if not (w.by_id.has(a) and w.by_id.has(b)):
				return -1
			return 1 if bool(d["same"]) == (ev.call(a) == ev.call(b)) else 0
		"gainsayer":
			# Evil knows which Minions were dealt and who its Demon is; of the burden, only what the Ill-Omened
			# tells it (it knows who holds that one). A fact it can't check doesn't count against the reading.
			var mn: String = str(d.get("minion", ""))
			if mn != "" and w.initial_minion_ids.any(func(id): return w.by_id.has(id) and str(w.by_id[id].role) == mn):
				return 0
			var gp: String = str(d.get("person", ""))
			if gp != "" and gp == demon_now:
				return 0
			var gsec: String = str(d.get("secret", ""))
			var omen: bool = w.npcs.any(func(m): return str(m.secret_mod) == "ill_omened")
			if gsec == "ill_omened" and omen:
				return 0
			return 1 if (mn != "" or gp != "" or gsec != "") else -1
	return -1


## Whether a shared reading holds up against all evil knows, for keeping its reader poisoned
## (Evil.update_poison_keep) and nothing else: 1, 0 or -1 as believed_true, which it is for the gifts
## that one judges. Two more (Michael, Dec 23: "Add both"), kept apart because evil can only judge part
## of them, too little to take the reader for Delusional:
## - Night Watch: by its own people alone. False when it names one of them who wasn't there, or misses
##   one who was; else it holds up. The good names on it evil can't check.
## - Confessor: by whom it names, or by the place when it can't remember. Someone evil remembered as good
##   is false, someone good is true. Forgetting is false at a place none of evil's people use: whoever
##   came was good. At one they do use, evil can't say, as nobody remembers a summons.
static func keep_true(w, e: Dictionary, holder_id: String) -> int:
	var d: Dictionary = e.get("data", {})
	match str(e.get("role", "")):
		"nightwatch":
			var note: Dictionary = team_then(w, holder_id, e)
			if not note.has("faces"):
				return -1
			var seen: Array = d.get("seen", [])
			var ours: Array = note.faces.filter(func(id): return id != holder_id)   # its own face is told beside the list
			var missed: bool = ours.any(func(id): return not (id in seen))
			var wrongly_named: bool = seen.any(func(id): return id in note.evil and not (id in ours))
			return 0 if missed or wrongly_named else 1
		"confessor":
			var note: Dictionary = team_then(w, holder_id, e)
			if note.is_empty():
				return -1
			if bool(d.get("forgot", false)):
				return 0 if str(d.get("loc", "")) != "" and not bool(note.get("ours_use_it", true)) else -1
			var who: String = str(d.get("target", ""))
			return -1 if who == "" else 0 if who in note.evil else 1
	return believed_true(w, e, true, holder_id)


## The key evil's note of its team then is kept under, for a holder's reading.
static func team_key(holder_id: String, e: Dictionary) -> String:
	return "%s:%d:%s:%s" % [holder_id, int(e.get("day", -1)), str(e.get("role", "")), "d" if e.has("phase") else "n"]

## Evil's note of its team when holder's reading e was taken, or {}.
static func team_then(w, holder_id: String, e: Dictionary) -> Dictionary:
	if holder_id == "" or w.evil_plan.is_empty():
		return {}
	return w.evil_plan.get("team_then", {}).get(team_key(holder_id, e), {})

## Whether o was evil when the reading e was taken, as evil, knowing when its team grew and shrank,
## can tell: a soul the Revenant's curse turned at a hanging on day T is evil from night T (a day
## reading on day T came before the hanging), until the curse lifts at the day-F meeting (good again
## from night F). Anyone else, as now (smarter evil 3.1; seed 54875; Codex on #1180).
static func evil_as_taken(o, e: Dictionary) -> bool:
	var t: int = int(o.turned_day)
	if t < 0:
		return o.is_evil()
	var n: int = int(e.get("day", -1))
	# A Magistrate reads alignment at the day's nomination, before that day's hanging, though it
	# learns the answer that night (magistrate.gd _evil_at_nomination; Codex on #1180).
	var by_day: bool = e.has("phase") or str(e.get("role", "")) == "magistrate"
	var began: bool = (t < n) if by_day else (t <= n)
	var f: int = int(o.freed_day)
	var ended: bool = f >= 0 and ((f < n) if by_day else (f <= n))
	return began and not ended

static func _name(w, id: String) -> String:
	return w.by_id[id].name if w.by_id.has(id) else id


## The reveal's note on a lie changed because it had no one left to frame (draft wording for
## Michael, Dec 10).
const POINTLESS_NOTE: String = "its first version pointed only at people since proven innocent, so it told this one instead"


## The reveal's note on a reworked reading, after its original motive (draft wording for
## Michael, Nov 17; Steward A2-A3).
static func rework_note(w, who: String) -> String:
	return "its first version would have turned the town on %s, so it told this one instead" % _name(w, who)
