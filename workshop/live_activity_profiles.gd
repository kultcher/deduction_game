## Movement inputs and per-person profiles: which cards the movement model reads, claimed
## roles, each person's candidate paths and activity profiles (demon routes, day-demon share),
## and the GDScript single-person likelihood, crossing and trace readings (split from
## `workshop/live_activity.gd`; part of LiveActivity's inheritance chain).
extends "res://workshop/live_activity_base.gd"
const MANIAC = preload("res://workshop/maniac.gd")
const PublicEvidence = preload("res://workshop/public_evidence.gd")
static var demon_route_cache = {}

static func relevant(cards: Array) -> Array:
	return cards.filter(func(c): return c.kind in ["sighting", "trace", "coverage", "alibi"] or is_night_refusal(c) or (c.kind == "report" and c.role in ["nightwatch", "warden", "lamplighter", "veteran", "medium", "monitor", "confessor"]))

## The same, and a Sexton's toll where the killings show whose each was (Maniac.hunted): a bell on one of those nights says whose it
## should have been, with no other card about it (review of #1478).
static func observed(view: Dictionary, cards: Array) -> Array:
	var out: Array = relevant(cards)
	if cards.any(func(c): return str(c.get("role", "")) == "sexton"):
		var by: Dictionary = MANIAC.hunted(view)
		if int(by.maniac) | int(by.demon) != 0:
			out.append_array(MANIAC.bells(cards))
	return out

## A person's own "home" counts only on a contested night (Michael, Nov 30, the game-knowledge
## rates' 1b): with nothing else that night that could place anyone out (an unquoted sighting,
## vigil, trace or night-walker's report), "I was home" is what everyone says and weighs
## nothing. A witness's word for someone else, the listener's own knowledge and quoted cards
## are left as they are.
static func contested_alibis(cards: Array) -> Array:
	var contested: Dictionary = {}
	for c in relevant(cards):
		if c.kind in ["alibi", "refusal"] or c.get("quoted", false):
			continue
		contested[int(c.get("night", -1))] = true
	return cards.filter(func(c): return not (c.get("kind", "") == "alibi" and not c.get("known_self", false) \
		and not c.get("quoted", false) and str(c.get("source", "")) == str(c.get("subject", "")) \
		and not contested.has(int(c.get("night", -1)))))

## A whereabouts refusal that keeps its night (LiveAssessment; REFUSAL_ANSWER_WEIGHT): an answer
## about that night in the movement model. A gift refusal keeps no night and stays out.
static func is_night_refusal(c: Dictionary) -> bool:
	return c.get("kind", "") == "refusal" and int(c.get("night", -1)) >= 0 and c.has("answer_weight")

## Everything routes() and factors() read from a card list: the movement-relevant
## cards, relayed cards (in order) and each person's claimed role. Two listeners who
## differ only in other readings (Dowser, Surveyor, Clerk...) share one cache entry.
static func movement_inputs(view: Dictionary, cards: Array, knowledge: Dictionary = {}, include_context: bool = false) -> Array:
	var roles: Array = []
	var weighted: bool = cards.any(func(c): return (c.kind in ["claim", "report"] or c.has("relay_source")) and c.has("hearing_weight"))
	for person in view.people:
		var role: String = role_of(cards, person.id, knowledge)
		roles.append([role, role_hearing(cards, person.id, role)] if weighted else role)
	var has_struct_trace: bool = include_context and cards.any(func(x): return x.kind == "trace" and x.get("data", {}).has("family"))
	return [cards.filter(func(c): return c.has("relay_source") or c.kind in ["sighting", "trace", "coverage", "alibi"] or is_night_refusal(c) or (include_context and c.kind == "secret_claim") or c.kind == "own_face" or (has_struct_trace and ((c.kind == "context" and c.get("context_kind", "") in ["home", "work", "haunt", "bond"]) or c.kind == "location")) or (c.kind == "report" and c.role in ["nightwatch", "warden", "lamplighter", "veteran", "medium", "monitor", "sexton", "confessor"])), roles] \
		+ ([float(view.confessor_share), view.get("regular_haunts", {}), view.get("confessor_open"), view.get("confessor_told")] if float(view.get("confessor_share", 0.0)) > 0.0 else [])

static func role_of(cards: Array, person: String, knowledge: Dictionary = {}) -> String:
	if person == knowledge.get("self", ""):
		return knowledge.get("own_role", "")
	for card in cards:
		if card.get("relay_source") == person and not card.get("quoted", false):
			return "medium"
		if not card.get("quoted", false) and not card.get("testimony_only", false) and card.get("source", "") == person and card.kind in ["claim", "report"]:
			return card.role
	return ""

static func role_hearing(cards: Array, person: String, role: String) -> float:
	var strength = 0.0
	var passed_on = 0.0
	var claimed := false
	for card in cards:
		if role == "medium" and card.get("relay_source") == person and not card.get("quoted", false):
			passed_on = maxf(passed_on, float(card.get("hearing_weight", 1.0)))
		if not card.get("quoted", false) and not card.get("testimony_only", false) and card.get("source", "") == person and card.get("role", "") == role and card.kind in ["claim", "report"]:
			claimed = true
			strength = maxf(strength, float(card.get("hearing_weight", 1.0)))
	# Passing on the dead's word declares the Medium too, but only to someone who hasn't heard them claim it (LiveActivityKernel.RoleHearing).
	return strength if claimed else passed_on

# --- Routes & Paths ---

## The listener's known home nights (view.own_home) as movement cards: one soft alibi a
## night ("I know I was home"), doubted only by its self-doubt (FlagKnownSelf). They exist
## only inside the movement model, so the sighting contests and profiles weigh a sighting
## of the listener out against whoever told it.
static func own_home_cards(view: Dictionary) -> Array:
	var own: Dictionary = view.get("own_home", {})
	var me: String = str(own.get("self", ""))
	if me == "" or not view.get("people", []).any(func(p): return p.id == me):
		return []
	var out: Array = []
	for k in own.get("nights", {}):
		var nd: int = int(k)
		out.append({"id": "own-home:%s:%d" % [me, nd], "kind": "alibi", "source": me, "subject": me, "subjects": [me],
			"block": str(own.get("block", "")), "night": nd, "observed_at": {"day": nd, "phase": "night"}, "data": {},
			"known_self": true, "self_doubt": float(own.nights[k])})
	# Nights out: "I know where I walked" (reading-note gap 2), the same soft knowledge.
	for k in own.get("out_nights", {}):
		var nd: int = int(k)
		out.append({"id": "own-out:%s:%d" % [me, nd], "kind": "alibi", "source": me, "subject": me, "subjects": [me],
			"block": str(own.get("block", "")), "night": nd, "observed_at": {"day": nd, "phase": "night"}, "data": {},
			"known_self": true, "route": own.out_nights[k].duplicate(), "self_doubt": Tuning.Workshop.OWN_ERR})
	out.sort_custom(func(a, b): return a.night < b.night)
	return out

## Whether the script deals Unrequited (burdens prototype): the movement model then scores a
## good holder on their own column, in the worlds where they hold it.
static func deals_unrequited(view: Dictionary) -> bool:
	return "unrequited" in view.get("world_options", {}).get("modifiers", [])

## The share of the script's possible demons that never walk at night (the day-killer,
## docs/demon_types_plan.md). 0 on every script the game deals today, which leaves every
## movement likelihood exactly as before.
## Daytime presence evidence the Hexer factor reads (DayPresence): the watch record and
## morning/afternoon location reports.
static func has_day_evidence(cards: Array) -> bool:
	return cards.any(func(c): return c.get("kind", "") in ["watch_log", "location"])

## The demon-type declaration (game/demon_declaration.gd; docs/belief_model.md,
## Phase 2) sets the town's mix: "walker" = no day demon, "hexer" = day demon only. It reaches
## the view as `declared_demon_type`; this static stands in for it in developer experiments
## (tools/measure_evidence.gd --declare), where it overrides the view's. Empty in play.
static var declared_demon_type: String = ""

## The share of the script's Demon types that visit by night and kill the night after (the
## Breathstealer): the chance the Demon walked on night 0, and the Warden guarded then. 0 with
## none on the script or an unknown script.
static func delayed_demon_share(view: Dictionary) -> float:
	var demons: Array = C.demons_left(view)
	if demons.is_empty():
		return 0.0
	# In thousandths, as the C# kernel receives it, so both models read the same rate.
	return roundf(1000.0 * float(demons.filter(func(d): return C.is_delayed_demon(str(d))).size()) / float(demons.size())) / 1000.0

static func is_delayed_demon(view: Dictionary) -> bool:
	return delayed_demon_share(view) > 0.0

## The nights a Warden's guard is judged against: {"landed": {"night:id": true}, the doors the
## Demon reached on a night; "busy": {night: true}, the nights it walked}. With no delayed Demon
## possible, a Demon death or attack on that night, as before. With one, the visit night as
## demon_visits reads it: a silencing on day d is a visit on night d-1 that landed, and a mark
## dying of an earlier visit isn't a visit at all. A guard on the night of that death can't save
## them (World.resolve_night kills the mark directly, past any guard; Beadle, Dec 7), so it
## isn't a failed guard, and a guard on the night of the visit is.
static func guard_nights(view: Dictionary) -> Dictionary:
	var landed: Dictionary = {}
	var busy: Dictionary = {}
	var events: Array = view.get("timeline", {}).get("events", [])
	var delayed: bool = is_delayed_demon(view)
	var silenced_on: Dictionary = {}
	if delayed:
		for e in events:
			if str(e.get("kind", "")) == "silenced":
				for v in e.get("subjects", []):
					silenced_on["%d:%s" % [int(e.get("at", {}).get("day", -1)), str(v)]] = true
	for e in events:
		var ek: String = str(e.get("kind", ""))
		var d: int = int(e.get("at", {}).get("day", -1))
		if ek == "demon_attack":
			busy[d] = true
		elif ek == "demon_death":
			if not delayed:
				busy[d] = true
			for v in e.get("subjects", []):
				if delayed and silenced_on.has("%d:%s" % [d, str(v)]):
					continue
				landed["%d:%s" % [d, str(v)]] = true
				busy[d] = true
		elif ek == "silenced" and delayed and d >= 1:
			for v in e.get("subjects", []):
				landed["%d:%s" % [d - 1, str(v)]] = true
			busy[d - 1] = true
	return {"landed": landed, "busy": busy}

## With a delayed Demon possible, the Demon's visits read from the events, whatever the
## script's mix: a silencing on day d is a visit on night d-1; an attack on day d is a visit
## that night; a death on day d is a visit that night unless its victim was silenced that day
## (a mark dying of an earlier visit, with no walk). [[night, victim id], ...], the first of
## each night, in event order.
static func demon_visits(view: Dictionary) -> Array:
	var events: Array = view.get("timeline", {}).get("events", [])
	var silenced_on: Dictionary = {}
	for e in events:
		if str(e.get("kind", "")) == "silenced":
			for v in e.get("subjects", []):
				silenced_on["%d:%s" % [int(e.get("at", {}).get("day", -1)), str(v)]] = true
	var out: Array = []
	var seen: Dictionary = {}
	for e in events:
		var ek: String = str(e.get("kind", ""))
		var d: int = int(e.get("at", {}).get("day", -1))
		var subs: Array = e.get("subjects", [])
		var victim: String = str(subs[0]) if not subs.is_empty() else ""
		var visit: int = -1
		if ek == "silenced" and d >= 1:
			visit = d - 1
		elif ek == "demon_attack" and d >= 0:
			visit = d
		elif ek == "demon_death" and d >= 0 and not silenced_on.has("%d:%s" % [d, victim]):
			visit = d
		if visit >= 0 and not seen.has(visit):
			seen[visit] = true
			out.append([visit, victim])
	return out

static func day_demon_share(view: Dictionary) -> float:
	var declared: String = declared_demon_type
	if declared == "":
		declared = str(view.get("declared_demon_type", ""))
	if declared == "walker":
		return 0.0
	if declared == "hexer":
		return 1.0
	var demons: Array = C.demons_left(view)
	if demons.is_empty():
		return 0.0
	var day: int = 0
	for d in demons:
		if C.is_day_demon(str(d)):
			day += 1
	return float(day) / float(demons.size())

## What else could explain a quiet night a Warden stood guard (the Warden-save rework; Michael,
## Dec 22, replacing a flat 70%), each counted against the guard's own 1:
## - each living Veteran claimant, good or evil: an equal explanation;
## - with none, the chance an unclaimed Veteran is in town, fading as the living claim other gifts
##   (the Confessor's summons' rule, summon_share);
## - the chance the Demon is one that needn't come at all (a Hexer whose hex found nobody).
## A broken Warden is the listener's doubt of the reading, and a lying one the worlds where it's
## evil, so neither is counted here. Nor is a quiet first night, though evil can't fake one: left
## out on purpose (Michael, Dec 22), as sharper reasoning than most people would manage.
static func quiet_rivals(view: Dictionary, claimed: Dictionary, warden: String, night: int) -> float:
	var living: Array = view.get("people", []).map(func(p): return str(p.get("id", ""))).filter(func(id): return id != warden and History.alive_at_night(view, id, night))
	var told: int = living.filter(func(id): return "veteran" in claimed.get(id, [])).size()
	var out: float = float(told)
	if told == 0 and not living.is_empty():
		var share: float = clampf(float(view.get("veteran_share", 0.0)), 0.0, 1.0)
		var fit: float = share * float(living.filter(func(id): return claimed.get(id, []).is_empty()).size()) / float(living.size())
		out = fit / (fit + 1.0 - share) if fit > 0.0 else 0.0
	# A Maniac hunting in its place always comes.
	return out + day_demon_share(view) * (1.0 - preload("res://workshop/maniac.gd").hunting_odds(view, night))

## Stamps each Warden report in `cards` with what its guard is worth on that night:
## - "guard_share": the chance the guard is what kept the night quiet, where the Warden and the
##   guarded person are both good (the Demon's route: LiveActivity.quiet_guard_cards);
## - "save_share", on a claimed save: the same before anyone knows the guarded person is good, since
##   the guard only explains the quiet if they are. It's how much the save counts for.
## Both are 0 on a night the Demon is known to have gone to a door, the player's ward's included.
## - "save_best", true on each Warden's most telling save (the latest of equals) and false on their
##   others: the one that may credit its teller (CaseEval._save_factors). Picked here, over every card
##   the listener holds, as the judge weighs each night apart on some scripts (Codex on #1270).
static func mark_guards(view: Dictionary, cards: Array, claimed: Dictionary) -> void:
	if not cards.any(func(c): return str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "warden"):
		return
	var busy: Dictionary = guard_nights(view).busy
	var n: int = view.get("people", []).size()
	var good: float = clampf(1.0 - float(view.get("evil_count", 0)) / float(maxi(1, n - 1)), 0.0, 1.0)
	var best: Dictionary = {}
	for card in cards:
		if str(card.get("kind", "")) != "report" or str(card.get("role", "")) != "warden":
			continue
		var night: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
		var rivals: float = quiet_rivals(view, claimed, str(card.get("source", "")), night)
		card["guard_share"] = 0.0 if busy.has(night) else 1.0 / (1.0 + rivals)
		if bool(card.get("data", {}).get("saved", false)):
			card["save_share"] = 0.0 if busy.has(night) else good / maxf(good + rivals, 1e-9)
			card["save_best"] = false
			if card.get("quoted", false) or card.get("testimony_only", false) or card.has("relay_source"):
				continue
			var src: String = str(card.get("source", ""))
			var rank: Array = [card.save_share, night, str(card.get("id", ""))]
			if not best.has(src) or rank > best[src][0]:
				best[src] = [rank, card]
	for src in best:
		best[src][1]["save_best"] = true

## The demon slot's movement likelihood, mixed over the script's demon types. A day-killer
## kills without walking, so at night it's out like a minion. The type is one hidden fact for
## the whole case, and in any world only the demon's own movement factor depends on it, so
## mixing that person's whole likelihood (every night at once) is exact:
##   sum_t pi_t * prod_i L_i^t = prod_{i != demon} L_i * (pi_walk * L_walk + pi_day * L_still).
## Mixing night by night instead would act as if the type were redrawn each night, and
## evidence about it wouldn't build up. Trace and scene factors don't change: either demon
## is at the victim's house. Returns `walking` untouched when the share is 0.
static func mix_demon(walking: float, still: float, share: float) -> float:
	if share <= 0.0:
		return walking
	return walking * (1.0 - share) + still * share

## How often a good person is out on a night, as the movement model's good profile has it,
## from what the cards say they claim (ReadingChallenges._outing_poison_chance): its
## profile weights times each profile's walk rate (the C# kernel's BuildProfilePaths).
## How far a good person's role claim is believed, as BuildProfileWeights reads it: by its hearing
## weight (RoleHearing) once any card of theirs carries one, else in full; 0 with no claim.
static func claim_strength(cards: Array, person: String, role: String) -> float:
	if role == "":
		return 0.0
	if cards.any(func(c): return c.has("hearing_weight") and (str(c.get("source", "")) == person or (c.get("relay_source") == person and not c.get("quoted", false)))):
		return role_hearing(cards, person, role)
	return 1.0

## A good person with no claim: as likely out as the movement model's unclaimed profile.
static func unclaimed_walk_chance() -> float:
	return 0.85 * PROFILE_RATES.ordinary + 0.15 * PROFILE_RATES.gift

static func good_walk_chance(cards: Array, person: String) -> float:
	var role: String = role_of(cards, person)
	var gift: bool = bool(C.ROLES.get(role, {}).get("night_walk", false))
	# Home or out on a walking gift: no night secret (Michael, Dec 21: night secrets abandoned for
	# strictly mechanical solutions; Michael, Dec 4: no generic "secret walker" allowance).
	# Unclaimed, claimed, and between them as far as the claim is believed, as the C# kernel's
	# BuildProfileWeights has it: with any heard card of theirs, the claim counts by its hearing
	# weight (RoleHearing); with none, in full (Codex on #911).
	var strength: float = claim_strength(cards, person, role)
	var w_home: float = lerpf(0.85, WALKER_CLAIM_HOME if gift else 1.0, strength) if role != "" else 0.85
	var w_gift: float = lerpf(0.15, WALKER_CLAIM_GIFT if gift else 0.0, strength) if role != "" else 0.15
	return w_home * PROFILE_RATES.ordinary + w_gift * PROFILE_RATES.gift

## --- One stolen face a night (Michael, Dec 10; playtest 73881, Muse #8) ---
## The Changeling wears one face a night. A glimpse of someone the town has seen proven innocent,
## with no reason to be out, was probably that face, so everyone else seen that night was
## probably really there. Publicly proven only: a Martyr's save, or the Demon having come for
## them. Never one the Revenant's curse may have turned since.

## The innocent people `view`'s public record proves, in a fixed order. Empty with no Changeling.
static func face_innocents(view: Dictionary) -> Array:
	if changeling_share(view) <= 0.0:
		return []
	var events: Array = view.get("timeline", {}).get("events", [])
	if events.is_empty():
		return []
	var ids: Array = view.get("people", []).map(func(p): return str(p.get("id", "")))
	var out: Array = PublicEvidence.known_good(events, ids)
	for p in PublicEvidence.demon_victims(events, ids):
		if p not in out:
			out.append(p)
	var turned: Array = view.get("chronology", {}).get("curse", {}).get("yes_voters", [])
	out = out.filter(func(p): return p not in turned)
	out.sort()
	return out

## Once the Changeling is known to be dead, no night from then on has a stolen face, "but only when it's
## really known" (Michael, Dec 22). A hanging names no role, so what says so is a reading that names a dead
## soul as the Changeling: the listener's own, or one from someone publicly proven innocent. Anyone else's
## word leaves the faces as they were. Stamps `view` with "faces_end", the first such night: one hanged on
## a day is dead by that night; one the Demon killed may still have walked the night it died.
## From then on a stolen face is only as likely as the reading is to be wrong ("faces_after"; "Make it softer", Michael,
## Dec 23): its gift may have been turned, and a Demon's victim may be evil after all, at the usual 5%. Of several
## readings the surest counts.
static func mark_faces_end(view: Dictionary, me: String) -> void:
	view.erase("faces_end")
	view.erase("faces_after")
	if changeling_share(view) <= 0.0:
		return
	var sure: Array = face_innocents(view) + ([me] if me != "" else [])
	for c in view.get("cards", []):
		if str(c.get("kind", "")) != "report" or str(c.get("role", "")) != "gravedigger" or bool(c.get("quoted", false)) \
				or c.has("relay_source") or bool(c.get("testimony_only", false)) or not str(c.get("source", "")) in sure:
			continue
		# Passed on by someone else, it's only as good as they are (as Confront.knows_changeling_dead has it).
		var via: String = str(c.get("provenance", {}).get("via", ""))
		if via != "" and via != str(c.source):
			continue
		var data: Dictionary = c.get("data", {})
		if str(data.get("role", "")) != "changeling":
			continue
		var died: int = int(view.get("timeline", {}).get("deaths", {}).get(str(data.get("executed", "")), -1))
		if died < 0:
			continue
		var wrong: float = _face_reading_wrong(view, c, me)
		if not view.has("faces_end") or wrong < float(view.faces_after) or (wrong == float(view.faces_after) and died < int(view.faces_end)):
			view["faces_end"] = died
			view["faces_after"] = wrong

## How likely a reading that counts for mark_faces_end is to be wrong: its gift poisoned that night or Delusional, and
## its reader evil where only the Demon's visit speaks for them. No new number.
static func _face_reading_wrong(view: Dictionary, card: Dictionary, me: String) -> float:
	var src: String = str(card.source)
	var at: Dictionary = card.get("observed_at", {})
	var day: int = int(at.get("day", card.get("night", -1)))
	var night: int = day if str(at.get("phase", "night")) == "night" else day - 1
	var Doubt = load("res://workshop/source_doubt.gd")
	var poison: float = load("res://workshop/reading_challenges.gd").poison_chance(view, {"id": me}, night, "" if src == me else src)
	var delusional: float = Doubt._deal_delusion(view, src) if Doubt.could_hold_secret(str(card.role), "delusional") else 0.0
	var right: float = (1.0 - poison) * (1.0 - delusional)
	if src != me and src not in PublicEvidence.known_good(view.get("timeline", {}).get("events", []), view.get("people", []).map(func(p): return str(p.get("id", "")))):
		right *= PublicEvidence.DEMON_VICTIM_GOOD
	return clampf(1.0 - right, 0.0, 1.0)

## How far a stolen face is still allowed for on `night`: 1 before the Changeling is known to have died, then the chance
## that isn't so (mark_faces_end).
static func faces_left(view: Dictionary, night: int) -> float:
	return float(view.get("faces_after", 0.0)) if faces_over(view, night) else 1.0

## Whether `night` comes after the Changeling is known to have died (mark_faces_end).
static func faces_over(view: Dictionary, night: int) -> bool:
	return view.has("faces_end") and night >= int(view.faces_end)

## The nights in `view` no stolen face was worn: a Sexton's toll claimed (the Changeling walks in its own
## face), or the Changeling dead for certain (mark_faces_end), as _pack_activity_cards has them. {night: true}.
static func unworn_nights(view: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for c in view.get("cards", []):
		if str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "sexton" and not bool(c.get("quoted", false)):
			out[int(c.get("night", c.get("data", {}).get("night", -1)))] = true
		elif str(c.get("kind", "")) == "own_face" and faces_left(view, int(c.get("night", -1))) <= 0.0:
			out[int(c.get("night", -1))] = true
	return out

## An "I saw my own face" about a night no face was worn is heard at nothing (its hearing weight, which
## SharedLedger leaves at 0 for a card marked "no_face"). Settled here, on everything the listener holds,
## because much of the judging sees only some of the cards (a night apart, a case's own, one left out) and
## would miss the toll that rules the claim out; the weight is in every cache's key (Codex on #1340). After the
## Changeling's death it's heard as far as that death may be wrong ("face_left"; mark_faces_end).
static func mark_unworn_faces(view: Dictionary) -> void:
	if not view.get("cards", []).any(func(c): return str(c.get("kind", "")) == "own_face"):
		return
	var none_worn: Dictionary = unworn_nights(view)
	for c in view.cards:
		if str(c.get("kind", "")) != "own_face":
			continue
		c.erase("no_face")
		c.erase("face_left")
		if none_worn.has(int(c.get("night", -1))):
			c["no_face"] = true
			c["hearing_weight"] = 0.0
			c["base_hearing_weight"] = 0.0
		elif faces_over(view, int(c.get("night", -1))):
			c["face_left"] = faces_left(view, int(c.get("night", -1)))
			c["hearing_weight"] = float(c.get("hearing_weight", 1.0)) * float(c.face_left)

## How far glimpses of `innocents` use up each night's one face: {night: the sum over them of
## 1/q - 1}, where q is the chance of that glimpse were it really them: out on that block on
## some errand, or the account no more than words (1 - its hearing weight). One glimpse each a
## night, the best heard: two witnesses to one face are one face.
## A gift that walks explains a glimpse only on a night it goes out: `idle` is gift_idle_through.
## A night they're publicly known to have been out (their own "I was out", or a Confessor's
## summons naming them) explains the glimpse, so it uses up nothing (Argon on #911), as far as that
## word is believed: one given no weight explains nothing (its hearing weight; Codex on #911).
## `glimpsed`, when given, gets {night: [the innocents whose glimpse counted]}.
static func face_used(cards: Array, ids: Array, innocents: Array, idle: Dictionary = {}, glimpsed: Dictionary = {}) -> Dictionary:
	var out: Dictionary = {}
	for who in innocents:
		var heard: Dictionary = {}
		var known_out: Dictionary = {}
		for c in cards:
			var subs: Array = c.get("subjects", [c.get("subject", "")])
			var night_c: int = int(c.get("night", -1))
			var weight_c: float = clampf(float(c.get("hearing_weight", 1.0)), 0.0, 1.0)
			if face_eligible(c, ids) and who in subs:
				heard[night_c] = maxf(float(heard.get(night_c, 0.0)), weight_c)
			elif bool(c.get("quoted", false)):
				continue
			elif str(c.get("kind", "")) == "sighting" and bool(c.get("admitted", false)) and who in subs:
				known_out[night_c] = maxf(float(known_out.get(night_c, 0.0)), weight_c)
			elif str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "confessor" and str(c.get("data", {}).get("target", "")) == who:
				known_out[night_c] = maxf(float(known_out.get(night_c, 0.0)), weight_c)
		if heard.is_empty():
			continue
		var walk: float = good_walk_chance(cards, who)
		# A claimed gift that stayed in that night leaves them as likely out as anyone at home by theirs.
		var who_role: String = role_of(cards, who)
		# ... as far as the claim is believed; disbelieved, they're as likely out as anyone unclaimed (Codex on #911).
		var still: float = lerpf(unclaimed_walk_chance(), PROFILE_RATES.ordinary, claim_strength(cards, who, who_role))
		var idle_through: int = int(idle.get(who_role, -1))
		# Claiming the Unrequited is a reason to be out, on the nights the claim covers and before an
		# announced spell break, which stops the visits (Codex on #911).
		var errands: Array = cards.filter(func(c): return str(c.get("kind", "")) == "secret_claim" and not bool(c.get("quoted", false)) and claim_walks(c) and str(c.get("subject", c.get("source", ""))) == who)
		for night in heard:
			var broken: bool = errands.any(func(c): return bool(c.get("data", {}).get("spell_broken", false)) and night >= int(c.get("observed_at", {}).get("day", -1)))
			# As far as the claim is believed: from the ordinary rate at no weight to the Unrequited
			# visit rate at full, as the C# kernel's BuildProfilePaths has it (Codex on #911).
			var visit_rate: float = 0.0
			if not broken:
				for ec in errands:
					if night >= int(ec.get("applies", {}).get("from", 0)) and night <= int(ec.get("applies", {}).get("through", night)):
						visit_rate = maxf(visit_rate, lerpf(PROFILE_RATES.ordinary, PROFILE_RATES.unrequited_claim, clampf(float(ec.get("hearing_weight", 1.0)), 0.0, 1.0)))
			var base: float = still if night <= idle_through else walk
			# Visits add a reason to be out to whatever gift they have, never take one away (Argon on #911).
			var there: float = maxf(base, visit_rate) / float(C.BLOCKS.size())
			var q: float = heard[night] * there + (1.0 - heard[night])
			var told_out: float = float(known_out.get(night, 0.0))
			q = told_out + (1.0 - told_out) * q
			if q >= 1.0:
				continue  # wholly explained, or not heard at all
			out[night] = float(out.get(night, 0.0)) + 1.0 / maxf(q, 0.001) - 1.0
			if not glimpsed.has(night):
				glimpsed[night] = []
			glimpsed[night].append(who)
	return out

## The last night each walking gift had no errand yet, {role: night}; one not listed walks from the
## first. As the movement model has it (the C# kernel's BuildProfilePaths): the Medium has no hearth
## to visit until the night after the Demon's first kill, the Confessor starts on night 1, and so does
## the Warden but with a delayed Demon possible. In playtest 73881 Bartholomew claimed the Medium, and
## was "seen" on the night of the first kill.
static func gift_idle_through(view: Dictionary) -> Dictionary:
	var first_kill: int = 2147483647
	for ev in view.get("timeline", {}).get("events", []):
		if str(ev.get("kind", "")) == "demon_death":
			first_kill = mini(first_kill, int(ev.get("at", {}).get("day", 2147483647)))
	return {"medium": first_kill, "confessor": 0, "warden": -1 if delayed_demon_share(view) > 0.0 else 0}

## The face chance `fc` left for anyone else seen on a night whose glimpses of the innocent came
## to `used` (face_used): Bayes over whose face was worn, each as likely beforehand.
static func face_left(fc: float, used: float) -> float:
	return fc / (1.0 + fc * used)

## The chance a stolen face explains one glimpse of a person on `night`, from the view alone
## (the rules-only estimate the movement model packs: _pack_activity_cards' face_chance): the
## Changeling's share over the living others that night, and none on a night a Sexton's toll is
## claimed, when it walks in its own face. Source doubt reads it (SourceDoubt.derive), so a
## glimpse the movement model allows as a face isn't written off as a caught lie first. With
## `person`, theirs: less when the night's one face was probably someone proven innocent.
static func view_face_chance(view: Dictionary, night: int, person: String = "") -> float:
	var share: float = changeling_share(view)
	if share <= 0.0 or night < 0 or faces_left(view, night) <= 0.0:
		return 0.0
	# An own-face claim about a night no face was worn says nothing of any night (Codex on #1340).
	var none_worn: Dictionary = unworn_nights(view)
	if none_worn.has(night):
		return 0.0
	var d_map: Dictionary = view.get("timeline", {}).get("deaths", {})
	var deaths := PackedInt32Array()
	for p in view.get("people", []):
		deaths.append(int(d_map.get(str(p.get("id", "")), 2147483647)))
	var own: Dictionary = own_faces(view.get("cards", []), none_worn)
	var fc: float = face_chance(share_told(share, own, [person]) * faces_left(view, night), deaths, night)
	var innocents: Array = face_innocents(view) if person != "" else []
	if innocents.is_empty():
		return face_told(fc, own, night, person)
	var ids: Array = view.get("people", []).map(func(p): return str(p.get("id", "")))
	# Only an innocent glimpsed that night keeps the whole chance, as the movement model packs it
	# (_pack_activity_cards' glimpsed mask); an innocent not glimpsed shares the rest (Codex on #911).
	var glimpsed: Dictionary = {}
	var used: float = float(face_used(view.get("cards", []), ids, innocents, gift_idle_through(view), glimpsed).get(night, 0.0))
	if person in glimpsed.get(night, []):
		return face_told(fc, own, night, person)
	return face_told(face_left(fc, used), own, night, person)

## Each profile's chance of being out on a night (the C# kernel's BuildProfilePaths has the same).
## A minion's chance of being out on a night, from the public script (Michael, Nov 30: what a
## person would reason, not the game's own rates): the night-walking share of the script's
## minion roles walks, and any other minion goes out like anyone else
## (w/M + (1 - w/M) * the ordinary rate). In thousandths, as the C# kernel receives it. An
## unknown script keeps PROFILE_RATES.minion.
## Where a Maniac is weighed by itself (Maniac.possible), this is any other Minion's rate.
static func minion_walk_rate(view: Dictionary) -> float:
	var mins: Array = _other_minions(view)
	if mins.is_empty():
		return PROFILE_RATES.minion
	var w: float = float(mins.filter(func(r): return bool(C.ROLES.get(str(r), {}).get("night_walk", false))).size()) / float(mins.size())
	return roundf(1000.0 * (w + (1.0 - w) * PROFILE_RATES.ordinary)) / 1000.0

## A minion's chance of being out on a night as itself, in its own face (Michael, Dec 12, option
## (a); Codex on #963): as minion_walk_rate, but the Changeling, which walks in someone else's face,
## goes out as itself like anyone else. The movement model splits a minion's walks by these two:
## out in its own face, or out disguised, which a glimpse that may be a stolen face can't see
## (LiveActivity.cs, PathSpec.Disguised) but a Vigil, a trace or a toll night still can. The
## stolen-face explanation (changeling_share) counts the disguised share. A claim of a gift that
## keeps its holder home is already weighed by the claim's own profile (an honest holder out 1
## night in 100, good_walk_chance), so being seen out adds nothing more (Michael, Dec 12, Muse #7).
static func minion_walk_rate_as_itself(view: Dictionary) -> float:
	var mins: Array = _other_minions(view)
	if mins.is_empty() or not ("changeling" in mins):
		return minion_walk_rate(view)
	var w: float = float(mins.filter(func(r): return str(r) != "changeling" and bool(C.ROLES.get(str(r), {}).get("night_walk", false))).size()) / float(mins.size())
	return roundf(1000.0 * (w + (1.0 - w) * PROFILE_RATES.ordinary)) / 1000.0

## unrequited_claim: a claimed Unrequited holder's visit rate at full belief (FlagClaimWalks).
const PROFILE_RATES = {"minion": 0.25, "gift": 1.0, "unrequited_claim": 0.55, "ordinary": Tuning.Workshop.STAY_HOME_WALK}

static func _other_minions(view: Dictionary) -> Array:
	var mins: Array = view.get("script_minions", [])
	return mins.filter(func(r): return str(r) != "maniac") if mins.size() > 1 and preload("res://workshop/maniac.gd").possible(view) else mins

static func demon_routes(home: String, destination: String) -> Array:
	var key: String = home + ":" + destination
	if demon_route_cache.has(key):
		return demon_route_cache[key]
	# The Demon walks the direct way to its victim. It never detours, so inference doesn't
	# allow one either (Michael, Nov 17).
	var result: Array = [{"path": C.route(home, destination), "weight": 1.0}]
	demon_route_cache[key] = result
	return result

static func relationships(view: Dictionary, cards: Array) -> Array:
	var result: Array = []
	var seen = {}
	var blocks = {}
	for card in cards:
		if card.kind != "sighting" or card.get("quoted", false) or card.get("night", -1) < 1 or card.get("block", "") not in C.BLOCKS:
			continue
		for id in card.get("subjects", [card.get("subject", "")]):
			var people: Array = view.people.filter(func(p): return p.id == id)
			if people.is_empty():
				continue
			var person: Dictionary = people[0]
			if not blocks.has(id):
				blocks[id] = []
			if card.block not in blocks[id]:
				blocks[id].append(card.block)
			for event in view.get("timeline", {}).get("events", []):
				if event.kind not in ["demon_death", "demon_attack"] or event.at.day != card.night:
					continue
				var victims: Array = view.people.filter(func(p): return p.id in event.subjects)
				if victims.is_empty() or card.block in C.route(person.home, victims[0].home):
					continue
				var key: String = id + ":" + str(card.night)
				if not seen.has(key):
					seen[key] = true
					result.append("Seen elsewhere: %s's sighting on night %d argues strongly against being that night's killer." % [person.name, card.night])
	for id in blocks:
		var role: String = role_of(cards, id)
		if blocks[id].size() >= 2 and C.ROLES.get(role, {}).get("night_walk", false):
			var person: Dictionary = view.people.filter(func(p): return p.id == id)[0]
			result.append("Scattered sightings: %s's movements fit the claimed %s gift. This is corroboration, not proof of that identity." % [person.name, C.role_name(role)])
	return result

static func evaluate_trace_for_person(view: Dictionary, cards: Array, trace_card: Dictionary, person_id: String) -> Dictionary:
	if not SolverBackend.profiling_enabled:
		return _evaluate_trace_for_person_impl(view, cards, trace_card, person_id)
	var _st: int = SolverBackend.begin_stage("live_activity")
	var _res: Dictionary = _evaluate_trace_for_person_impl(view, cards, trace_card, person_id)
	SolverBackend.end_stage(_st)
	return _res

static func _evaluate_trace_for_person_impl(view: Dictionary, cards: Array, trace_card: Dictionary, person_id: String) -> Dictionary:
	var d: Dictionary = trace_card.get("data", {})
	var fam: String = d.get("family", "")
	var night: int = int(trace_card.get("night", d.get("day", -1)))
	var match_w: float = Tuning.Setup.TRACE_MATCH_WEIGHT
	var unk_w: float = Tuning.Setup.TRACE_UNKNOWN_WEIGHT
	var contra_w: float = Tuning.Setup.TRACE_CONTRADICT_WEIGHT
	if fam == "locations":
		var locs: Array = d.get("locs", [])
		var work_loc: String = ""
		var haunts: Array = []
		for c in cards:
			if c.get("quoted", false) or c.get("kind", "") != "context":
				continue
			if c.get("subject", "") != person_id:
				continue
			if c.get("context_kind", "") == "work":
				work_loc = c.get("data", {}).get("loc", "")
			elif c.get("context_kind", "") == "haunt":
				for hl in c.get("data", {}).get("locs", [c.get("data", {}).get("loc", "")]):
					if hl != "" and hl not in haunts:
						haunts.append(hl)
		for hl in view.get("regular_haunts", {}).get(person_id, []):
			if hl not in haunts:
				haunts.append(hl)
		if work_loc != "" and work_loc in locs:
			return {"state": "matches", "weight": match_w, "missing": "", "reason": "works at " + C.LOCATIONS.get(work_loc, {}).get("name", work_loc)}
		for hl in haunts:
			if hl in locs:
				return {"state": "matches", "weight": match_w, "missing": "", "reason": "frequents " + C.LOCATIONS.get(hl, {}).get("name", hl)}
		if work_loc != "" and haunts.size() >= 2:
			return {"state": "contradicts", "weight": contra_w, "missing": "", "reason": "work and both haunts outside trace"}
		var missing_parts: Array = []
		if work_loc == "":
			missing_parts.append("work uncited")
		if haunts.size() < 2:
			missing_parts.append("%d haunt%s unknown/uncited" % [2 - haunts.size(), "s" if 2 - haunts.size() > 1 else ""])
		return {"state": "unknown", "weight": unk_w, "missing": ", ".join(PackedStringArray(missing_parts)), "reason": ""}
	elif fam == "connection":
		var victim: String = d.get("victim", "")
		var vblock: String = d.get("victim_block", d.get("scene_block", ""))
		var cited_home: String = ""
		var has_bond: bool = false
		var shared_day: bool = false
		var victim_day_locs = {}
		var person_day_phases = {}
		for c in cards:
			if c.get("quoted", false):
				continue
			if c.get("kind", "") == "context":
				if c.get("context_kind", "") == "home" and c.get("subject", "") == person_id:
					cited_home = c.get("block", c.get("data", {}).get("block", ""))
				elif c.get("context_kind", "") == "bond":
					var subs: Array = c.get("subjects", [])
					if person_id in subs and victim in subs:
						has_bond = true
			elif c.get("kind", "") in ["location", "evening"] and int(c.get("day", c.get("night", -1))) == night:
				var subs2: Array = c.get("subjects", [c.get("subject", "")])
				if person_id in subs2 and victim in subs2:
					shared_day = true
				var ph_name: String = str(c.get("observed_at", {}).get("phase", ""))
				var cloc: String = c.get("loc", "")
				if victim in subs2 and cloc != "" and ph_name != "":
					victim_day_locs[ph_name] = cloc
				if person_id in subs2 and ph_name != "":
					person_day_phases[ph_name] = cloc if cloc != "" else ("block:" + c.get("block", ""))
		for ph_k in victim_day_locs:
			if person_day_phases.get(ph_k, "") == victim_day_locs[ph_k]:
				shared_day = true
		if has_bond:
			return {"state": "matches", "weight": match_w, "missing": "", "reason": "known bond with victim"}
		if cited_home != "" and cited_home == vblock:
			return {"state": "matches", "weight": match_w, "missing": "", "reason": "lives on " + C.block_name(vblock)}
		if shared_day:
			return {"state": "matches", "weight": match_w, "missing": "", "reason": "crossed paths on day %d" % night}
		if cited_home != "" and cited_home != vblock and person_day_phases.size() >= 2:
			return {"state": "contradicts", "weight": Tuning.Setup.TRACE_CONNECTION_MISS_WEIGHT, "missing": "", "reason": "no cited bond, home, or day-%d overlap" % night}
		return {"state": "unknown", "weight": unk_w, "missing": "bonds or day-%d overlap unresolved" % night, "reason": ""}
	return {"state": "unknown", "weight": 1.0, "missing": "", "reason": ""}

## Copies of one alibi count once. A person's own alibi and a witness's for them are
## separate incidents: the own one is lie-aware in evil worlds, the witness's stays hard,
## so keeping only whichever came first would change beliefs with card order (#124 review).
static func _alibi_incident(card: Dictionary) -> String:
	var subject: String = str(card.get("subject", ""))
	if card.get("kind", "") == "refusal":
		return "refusal:" + subject  # one refusal per night counts once, however often it's told
	if card.get("known_self", false):
		return "alibi:" + subject + ":known"  # the listener's own knowledge, not a told alibi
	return "alibi:" + subject + (":self" if str(card.get("source", "")) == subject else "")

## Whether a burden claim explains its claimant's night walks (FlagClaimWalks in C#).
static func claim_walks(card: Dictionary) -> bool:
	return str(card.get("data", {}).get("secret_kind", "")) == "unrequited"

## A sighting places its teller (Michael, Nov 20; BACKLOG "A sighting places its teller"): in a
## world where its teller is honest, a street sighting puts them out on that block that night,
## and one from their window (their own block) puts them at home or out on their own block.
## Measurement switch: on in play; off, a sighting says nothing of where its teller was.
static var teller_place: bool = true

## Whether a sighting places its teller (FlagTellerAt in C#): one told firsthand by a person in
## the view (ids) about someone else, on a known block and night. Not a relay, a quotation, a
## person's own "I was out" (admitted), a guard or watch claim (already of the teller), a
## vigil's complete list, testimony alone, the listener's own home-night knowledge, or a card
## marked "places_teller": false (a word about the sighting alone).
static func teller_place_eligible(card: Dictionary, ids: Array) -> bool:
	if not teller_place or str(card.get("kind", "")) != "sighting" or not bool(card.get("places_teller", true)):
		return false
	if bool(card.get("quoted", false)) or card.has("relay_source") or bool(card.get("admitted", false)) or card.has("guard_claim") \
			or card.has("watch_claim") or bool(card.get("complete", false)) or bool(card.get("testimony_only", false)) or bool(card.get("known_self", false)):
		return false
	var src: String = str(card.get("source", ""))
	return src in ids and str(card.get("block", "")) in C.BLOCKS and int(card.get("night", -1)) >= 0 \
		and not src in card.get("subjects", [card.get("subject", "")])


## Whether a card was told while the Revenant's curse could have converted its teller (its
## statement time inside the curse window), as the sighter contests read it (Codex on #474).
static func teller_told_cursed(curse: Dictionary, card: Dictionary) -> bool:
	if curse.is_empty():
		return false
	var time: int = Chronology.tick(Chronology.statement_time(card))
	return time >= int(curse.get("from", 0)) and time < int(curse.get("until", 0))


## Exact GDScript mirror of LiveActivityKernel.MonitorWalkedProb (for kernel-vs-mirror parity
## and the sum-to-1 invariant). Computes:
##   sum_{p != src} c[p] * E[1 / (1 + K_{-p})] * match(p, R | world),
## where K_{-p} is the Poisson-binomial count of other crossers on the block.
static func monitor_walked_prob_gd(mt: Dictionary, world: Dictionary, day_type: bool = false) -> float:
	var c_good: Array = mt.get("cross_good", [])
	var n: int = c_good.size()
	var src: int = int(mt.get("source_idx", -1))
	if n <= 1:
		return 0.0
	var c_minion: Array = mt.get("cross_minion", [])
	var c_demon: Array = mt.get("cross_demon", [])
	var c_conv: Array = mt.get("cross_converted", [])
	var claimed_good: Array = mt.get("claimed_good_idx", [])
	var evil: int = int(world.get("evil", 0))
	var demon: int = int(world.get("demon", -1))
	var conv: int = int(world.get("converted", -1))
	var marked: int = int(world.get("marked", -1))

	var c: Array = []
	c.resize(n)
	for p in range(n):
		if p == src:
			c[p] = 0.0
			continue
		var cp: float
		if p == conv and c_conv.size() > p:
			cp = float(c_conv[p])
		elif p == demon:
			cp = float(c_minion[p]) if day_type else float(c_demon[p])
		elif (evil & (1 << p)) != 0:
			cp = float(c_minion[p])
		else:
			cp = float(c_good[p])
		c[p] = clampf(cp, 0.0, 1.0)

	var mon_good_idx: int = int(mt.get("monitor_good_idx", -1))
	var used_good_mask: int = 0
	if mon_good_idx >= 0 and mon_good_idx < 63:
		used_good_mask |= 1 << mon_good_idx
	for p in range(n):
		if p == src or (evil & (1 << p)) != 0:
			continue
		var cg: int = int(claimed_good[p])
		if cg >= 0 and cg < 63:
			used_good_mask |= 1 << cg
	var used_good_count: int = 0
	var tmp_m: int = used_good_mask
	while tmp_m != 0:
		used_good_count += tmp_m & 1
		tmp_m >>= 1

	var town_count: int = int(mt.get("town_count", 0))
	var minion_count: int = int(mt.get("minion_count", 0))
	var demon_count: int = int(mt.get("demon_count", 0))
	var declared_demon_count: int = int(mt.get("declared_demon_count", demon_count))
	var demon_role_matches_actual: bool = bool(mt.get("demon_role_matches_actual", true))
	var unclaimed_good_count: int = town_count - used_good_count
	var evil_role_count: int = demon_count + minion_count
	var role_kind: int = int(mt.get("role_kind", -1))
	var target_good_idx: int = int(mt.get("target_good_idx", -1))
	var night_cursed: bool = bool(mt.get("night_cursed", false))
	var marked_evil_chance: float = float(mt.get("marked_evil_chance", Tuning.Setup.MARKED_CHECK_CHANCE))

	var dp: Array = []
	dp.resize(n)
	var total: float = 0.0
	for p in range(n):
		if p == src or float(c[p]) <= 0.0:
			continue
		var is_orig_evil: bool = (evil & (1 << p)) != 0
		var is_demon: bool = p == demon
		var is_conv_tonight: bool = p == conv and night_cursed
		var is_marked: bool = p == marked and not is_orig_evil and not is_conv_tonight

		var match_p: float = 0.0
		if is_demon:
			if role_kind == 2 and demon_role_matches_actual and declared_demon_count > 0:
				match_p = 1.0 / float(declared_demon_count)
		elif is_orig_evil:
			if role_kind == 1 and minion_count > 0:
				match_p = 1.0 / float(minion_count)
		else:
			var good_prob: float = 0.0
			if role_kind == 0 and target_good_idx >= 0:
				var cg: int = int(claimed_good[p])
				if cg >= 0:
					good_prob = 1.0 if cg == target_good_idx else 0.0
				elif unclaimed_good_count > 0:
					good_prob = 0.0 if (target_good_idx < 63 and (used_good_mask & (1 << target_good_idx)) != 0) else 1.0 / float(unclaimed_good_count)
				elif town_count > 0:
					good_prob = 1.0 / float(town_count)
			if is_marked:
				if (role_kind == 1 or role_kind == 2) and evil_role_count > 0:
					match_p = marked_evil_chance / float(evil_role_count)
				elif role_kind == 0:
					match_p = (1.0 - marked_evil_chance) * good_prob
			else:
				match_p = good_prob

		if match_p <= 0.0:
			continue

		for k in range(n):
			dp[k] = 0.0
		dp[0] = 1.0
		var max_k: int = 0
		for j in range(n):
			if j == src or j == p:
				continue
			var cj: float = float(c[j])
			if cj <= 0.0:
				continue
			var omc: float = 1.0 - cj
			max_k += 1
			for k in range(max_k, 0, -1):
				dp[k] = float(dp[k]) * omc + float(dp[k - 1]) * cj
			dp[0] = float(dp[0]) * omc
		var inv_exp: float = 0.0
		for k in range(max_k + 1):
			inv_exp += float(dp[k]) / float(1 + k)

		total += float(c[p]) * inv_exp * match_p
	return total


## Companion "nobody walked" probability prod_{p != src} (1 - c[p]) in `world`.
static func monitor_nobody_prob_gd(mt: Dictionary, world: Dictionary, day_type: bool = false) -> float:
	var c_good: Array = mt.get("cross_good", [])
	var n: int = c_good.size()
	var src: int = int(mt.get("source_idx", -1))
	var c_minion: Array = mt.get("cross_minion", [])
	var c_demon: Array = mt.get("cross_demon", [])
	var c_conv: Array = mt.get("cross_converted", [])
	var evil: int = int(world.get("evil", 0))
	var demon: int = int(world.get("demon", -1))
	var conv: int = int(world.get("converted", -1))
	var prod: float = 1.0
	for p in range(n):
		if p == src:
			continue
		var cp: float
		if p == conv and c_conv.size() > p:
			cp = float(c_conv[p])
		elif p == demon:
			cp = float(c_minion[p]) if day_type else float(c_demon[p])
		elif (evil & (1 << p)) != 0:
			cp = float(c_minion[p])
		else:
			cp = float(c_good[p])
		prod *= 1.0 - clampf(cp, 0.0, 1.0)
	return prod


## Exact GDScript mirror of LiveActivityKernel.MonitorScoreWorld for a single Monitor table.
static func monitor_walked_score_gd(mt: Dictionary, world: Dictionary, day_type: bool = false) -> float:
	var src: int = int(mt.get("source_idx", -1))
	if src < 0:
		return 1.0
	var evil: int = int(world.get("evil", 0))
	var conv: int = int(world.get("converted", -1))
	var evil_teller: bool = (evil & (1 << src)) != 0 or (bool(mt.get("told_cursed", false)) and conv == src)
	if evil_teller:
		return 1.0
	var script_roles: int = int(mt.get("town_count", 0)) + int(mt.get("minion_count", 0)) + int(mt.get("demon_count", 0))
	if script_roles <= 0:
		return 1.0
	var p_walk: float = monitor_walked_prob_gd(mt, world, day_type)
	var q: float = float(Tuning.Roles.MONITOR_BROKEN_WALKED_CHANCE) / float(script_roles)
	# "No one walked" (A8, Michael, Dec 7): an evil or broken Monitor says it the rest of the
	# time (1 - MONITOR_BROKEN_WALKED_CHANCE), so an honest one's is weighed by pNobody over that
	# (LiveActivityKernel).
	if bool(mt.get("nobody", false)):
		p_walk = monitor_nobody_prob_gd(mt, world, day_type)
		q = 1.0 - float(Tuning.Roles.MONITOR_BROKEN_WALKED_CHANCE)
	# A broken Monitor says anything plausible, as a broken Dowser does (Michael, Nov 30: not
	# the sim's exact pattern of mistakes), so its branch is neutral.
	var broken_ratio: float = 1.0

	var mod: String = str(world.get("modifier", ""))
	var holders: int = int(world.get("holders", 0))
	var marked: int = int(world.get("marked", -1))
	var delusional_teller: bool = marked != src and mod == "delusional" and (holders & (1 << src)) != 0
	var omen_mask: int = int(mt.get("omen_mask", 0))
	var omen_poisoned: bool = omen_mask != 0 and mod == "ill_omened" and (holders & omen_mask) != 0

	var raw_ratio: float
	if delusional_teller or omen_poisoned:
		raw_ratio = broken_ratio
	else:
		var b: float = float(mt.get("broken_chance", Tuning.Workshop.NIGHTWATCH_REPORT_ERROR))
		raw_ratio = (1.0 - b) * (p_walk / q) + b * broken_ratio
	var hw: float = float(mt.get("hearing_weight", 1.0))
	var ratio: float = hw * raw_ratio + (1.0 - hw)
	return maxf(ratio, 1e-30)
