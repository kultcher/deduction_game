## The connections belief model (Phase 6; `docs/belief_model.md`, "Phase 6 spec"). The
## game's only belief model since purge phase 3 (Nov 18); the earlier one is on the branch
## `archive/legacy-belief-final`.
##
## The idea: the limit on an NPC moves from which cards it reads to which cards it weighs
## together. Every card it holds counts, at the value it has alone; cards are only weighed
## together where a connection says so (built-in pairings, the NPC's own core, stored
## cases).
##
##   judge       the shared evaluator (CaseEval over the possible worlds) run on a chosen
##               set of the held cards: everyone's chance of being evil given just that set
##   prior       the listener's standing suspicion and what it knows about itself, before
##               any evidence: the judge's "before" side, as CaseEval computes it
##   baseline    the judge on no cards: the prior plus the public record (deaths, executions),
##               which is in every run
##   lean        how far a set moves a person from the baseline, in log-odds, so leans add
##   context     role claims, confessed secrets and profile cards (work, haunts, home, bonds):
##               they explain other cards, and can sit beside any set without joining sets
##   item        the things that count once: a plain card, or a built-in pairing (cards that
##               mean little alone and are always read with their partner). An item's value
##               is lean(its cards + its context) - lean(its context)
##   normalising one common shift afterwards, so the chances of being evil still sum to what
##               the baseline's do (the script's evil count): "A for sure, then B or C",
##               never four people at 70% in a two-evil town
##
##   firsthand   what the listener knows for itself among the cards it holds: its own
##               readings, its own sightings and vigils, and a sighting of it on a night it
##               knows it spent at home
##   core        the items holding a firsthand card (the seed), judged together with every
##               other item worth more next to the seed than apart from it. Each candidate
##               is tested against the seed only, never against what already joined, so the
##               order can't matter and the core can't snowball. How much more it must be
##               worth follows the listener's Insight (join_bar): a sharp NPC links more.
##               The core adds what its members say together beyond their own values.
##               It is rebuilt on a new day and when the firsthand cards change; otherwise
##               its members stay, and only an item with a newly held card is tested. The
##               caller keeps that memory (`core_state`) and stores what comes back.
##               What the firsthand cards prove by themselves (someone at 0 or 1) stays
##               proved: no other card moves that person.
##
##   stored case a case someone put to the listener: the player's presentation, or the
##               cards an NPC nominator cited. Its cards are judged together and it adds
##               what they say together beyond their own values, times its weight: the
##               listener's trust in the presenter, halved for each day since (CASE_FADE),
##               halved again under a "suspicious" premise, and nothing below CASE_FLOOR.
##               A case that shares a card or pairing with the core is judged with the core
##               as one set (older cases first); the core's own part counts in full and
##               what the case adds on top is weighted. Cards it cites from an always-on
##               connection add only what they say next to the case's other cards: that
##               connection already weighs them together, in full.
##               A presenter's cases don't stack on their own cards (Michael, Nov 13): one
##               that cites every card of an earlier one takes its place, and otherwise a
##               case adds nothing for what an earlier one already put together.
##               A reading challenge in a case acts inside that case's set only: the
##               challenged reading's own value is untouched, and the floor a "lying"
##               challenge puts under its teller is scaled by the case's weight.
##
## The built-in pairings (items):
##   a night      that night's sightings, home alibis, Night Watch reports and Lamplighter
##                counts, with the named people's claims and confessed secrets as context
##   an Augur day the Augur reading and that day's sightings
##   a Psychologist reading and its two statements
##   a trace      with the profile cards as context
##   a double claim  every claim of one gift when two or more people claim it, and the
##                claimants' own readings of that gift; the other held cards that name a
##                claimant (not night or trace cards) are context
##
## The demon-type declaration decides how movement is read (`row`):
##   "none"    no declaration on a script with both kinds: each night by itself. Inside a
##             night the Demon's movement is CaseEval's mix of the two kinds.
##   "walker"  declared, or a walker-only script: every night and trace together, as one
##             always-on movement connection. (CaseEval's usual reading.)
##   "hexer"   declared, or a Hexer-only script: each night by itself (the Demon doesn't
##             walk), and the Hexer's day evidence as one always-on day connection.
##   "hunted"  a Hexer-only script with a Maniac: whoever hunts in the Hexer's place does walk, the same person every
##             night until they hang, so every night and trace together as for a walker, and the day connection too.
## The Hexer's day evidence (the Hexer factor: kills against day logs, daytime sightings and
## haunts) is read in that one place only. Every other judgement runs with the factor off;
## the day connection's value is what the factor adds on the day cards (on minus off).
## Otherwise each night's pairing would count the same day evidence again.
##
## Pure: the prepared view, case, listener and the core's memory in; chances, a breakdown
## and the core's new memory out. It reads no game state and keeps nothing itself (the
## game stores the memory in the NPC's workshop_state.connections; caching is a later step).
extends RefCounted

const CoronerList = preload("res://workshop/coroner_list.gd")
const Maniac = preload("res://workshop/maniac.gd")
const Recency = preload("res://sim/recency.gd")
const Tuning = preload("res://sim/tuning.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Solver = preload("res://workshop/solver.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const DayPresence = preload("res://workshop/day_presence.gd")
const Profiler = preload("res://workshop/profiler.gd")

## Tests and tools only: read movement as this row ("none", "walker", "hexer" or "hunted") whatever
## the town's demon mix is. It changes the grouping, not the mix the judge uses. Empty in play.
static var force_row: String = ""

## Whether a sighting of the listener on a night it knows it spent at home is firsthand
## knowledge that seeds the core. Off in play (Lantern, Nov 21, #506 on seed 100100): the
## sighting sits in the night's movement item, so seeding pulled that whole item into the core,
## and the core's correction for the item's overlap with the listener's own readings (there
## before the sighting was told) landed as if the sighting caused it: Lian's false sighting of
## Constance added +0.86 log-odds against him as an item and -1.02 through the core, so it
## cleared him. The sighting still counts in full through its item, against its teller (the
## sighter contest with the listener's own home night). A tool turns it on to compare.
static var seed_wrong_sightings: bool = false
## What the listener saw for itself (its own sightings and vigils, not quoted or relayed)
## seeds the core like its own readings (Michael, Nov 22). On in play; a tool turns it off
## to compare.
static var seed_own_sightings: bool = true
## Measurement switches (on in play), for showing what each rule changes on a replay:
## - reuse_rule: a presenter's case that reuses its own cards doesn't stack (case_plan's
##   replacement, case_step's shared part).
## - held_together_rule: a case adds nothing for cards an always-on connection already
##   weighs together (interaction).
static var reuse_rule: bool = true
static var held_together_rule: bool = true
## Buy-in fading (buy_in_rate). Off, every case keeps CASE_FADE a day (for measuring, and
## for arithmetic tests on chosen numbers).
static var buy_in: bool = true
## Premise centring, option B (Michael, Nov 18). Off for measuring and for tests that check
## a case's arithmetic on chosen numbers.
static var premise_centring: bool = true
## The acting layer (attention, the squash and the lift; Michael, Dec 15). Off, a refresh's
## posterior is the judge's own value, for tests that check a judgement's arithmetic on chosen
## numbers. The judge's value is always returned beside it as judge_posterior.
static var acting_layer: bool = true
## Developer capture (off): one record per judgement a refresh makes, for measuring what a
## cache would save. {"listener", "section" (baseline, items, core, cases), "key" (the set
## judged), "cards", "usec", "result" (a hash of the chances it gave)}. Read-only; the
## caller turns it on, reads `captured` and turns it off.
static var capture: bool = false
static var captured: Array = []

## An item joins the core at this much interaction with the seed (log-odds, any one person):
## CORE_JOIN_DULL for an NPC with no Insight, CORE_JOIN_SHARP with full Insight, in a
## straight line between (join_bar).
const CORE_JOIN_DULL: float = Tuning.Workshop.CONNECTIONS_CORE_JOIN_DULL
const CORE_JOIN_SHARP: float = Tuning.Workshop.CONNECTIONS_CORE_JOIN_SHARP

## A stored case keeps CASE_FADE of its weight a day (more if the listener bought it:
## buy_in_rate), and stops counting below CASE_FLOOR.
const CASE_FADE: float = Tuning.Workshop.CONNECTIONS_CASE_FADE
const PREMISE_SHARE: float = Tuning.Workshop.PREMISE_BYSTANDER_SHARE
const CASE_FLOOR: float = Tuning.Workshop.CONNECTIONS_CASE_FLOOR
## Withheld readings: the fixed cost of holding back a reading when asked (withheld).
const WITHHELD_DEFER: float = Tuning.Workshop.WITHHELD_DEFER_FACTOR
const WITHHELD_DEFLECT: float = Tuning.Workshop.WITHHELD_DEFLECT_FACTOR
const WITHHELD_DAY_STEP: float = Tuning.Workshop.WITHHELD_DAY_STEP
## Spared suspicion: the Demon passed over a claimant it wanted dead (spared).
const SPARED_BETA: float = Tuning.Workshop.SPARED_THREAT_BETA
const SPARED_CREDIT: float = Tuning.Workshop.SPARED_CREDIT
const SPARED_CAP: float = Tuning.Workshop.SPARED_CAP
## A case the listener bought fades slower: up to CASE_FADE_BOUGHT a day (buy_in_rate).
const CASE_FADE_BOUGHT: float = Tuning.Workshop.CONNECTIONS_CASE_FADE_BOUGHT
const CASE_BUYIN_FULL: float = Tuning.Workshop.CONNECTIONS_CASE_BUYIN_FULL
## The acting layer (Michael, Dec 15: acting layer and attention; Dec 16: lift by badge):
## act_squash, attention, lift_shares.
const ACT_SQUASH: float = Tuning.Workshop.CONNECTIONS_ACT_SQUASH
const ATTENTION_FLOOR: float = Tuning.Workshop.CONNECTIONS_ATTENTION_FLOOR
const ATTENTION_DECAY_DULL: float = Tuning.Workshop.CONNECTIONS_ATTENTION_DECAY_DULL
const ATTENTION_DECAY_SHARP: float = Tuning.Workshop.CONNECTIONS_ATTENTION_DECAY_SHARP
const LIFT_LEVELS: Dictionary = {"weak": Tuning.Workshop.CONNECTIONS_LIFT_WEAK, "moderate": Tuning.Workshop.CONNECTIONS_LIFT_MODERATE,
	"strong": Tuning.Workshop.CONNECTIONS_LIFT_STRONG, "damning": Tuning.Workshop.CONNECTIONS_LIFT_STRONG}

const ReadingChallenges = preload("res://workshop/reading_challenges.gd")

## A chance is held inside [CLIP, 1 - CLIP] before it becomes log-odds.
const CLIP: float = Tuning.Workshop.CONNECTIONS_CLIP
## A person the baseline already puts this close to 0 or 1 is settled (the public record,
## the listener's own knowledge): cards don't move them.
const FIXED: float = Tuning.Workshop.CONNECTIONS_FIXED

const LIST_KEYS: Array = ["lines", "derived", "arguments", "circumstantial", "temporal_positions", "disputes", "test_factors", "conflict_scope"]
const MAP_KEYS: Array = ["positions", "answers", "reasons", "citations", "faults", "challenges", "reading_challenges"]

const CONTEXT_KINDS: Array = ["claim", "secret_claim", "context"]
const NIGHT_KINDS: Array = ["sighting", "alibi", "coverage", "refusal", "own_face"]  # a refusal only with its night (is_night)
## Reports read with their night's movement cards. A Warden's guard is one: on a quiet night
## it says the Demon came to the guarded door (LiveActivity._quiet_guards), which only means
## something beside who was seen near that block that night. Alone it moved no one (Quill,
## Nov 19: a guard cited with a sighting on the guarded block counted as the sighting alone,
## while the Test juror, judging the case whole, counted both). A Confessor's reading is one too: it
## says where the soul it called was that night. Read apart, "I was home" counted against the
## Confessor once for the reading and again for any sighting it explains, and a lookout showing the
## soul going out never vouched for it (playtest 84166, Fenwick on Odette; Michael, Dec 22).
const NIGHT_ROLES: Array = ["lamplighter", "nightwatch", "warden", "confessor"]
const TRACE_KINDS: Array = ["trace"]
## What the Hexer factor reads besides the profile cards (LiveActivity: presence_cards).
const DAY_KINDS: Array = ["location", "watch_log", "evening"]
## Item kinds that are always on for every listener and never merge with anything.
const ALWAYS_ON: Array = ["movement", "day"]


## The listener's whole-evidence case stripped to a bare "these cards" case: no lines,
## answers or challenges, and no cards yet. `target` only names the question CaseEval is
## asked; everyone's chance comes back whichever person it is.
static func template(case_data: Dictionary, target: String) -> Dictionary:
	var out: Dictionary = case_data.duplicate(true)
	for key in LIST_KEYS:
		out[key] = []
	for key in MAP_KEYS:
		out[key] = {}
	out.cards = []
	out.conclusion = {"type": "evil", "target": target, "at": case_data.get("conclusion", {}).get("at", "Original alignment")}
	return out


## The template with a set of held card ids (sorted, so one set is always one case).
static func case_for(template_case: Dictionary, ids: Array) -> Dictionary:
	var sorted: Array = ids.duplicate()
	sorted.sort()
	var out: Dictionary = template_case.duplicate(true)
	out.cards = sorted
	return out


## The judge on a set of held cards. `hex`: with the Hexer factor (only the day connection
## asks for it; see the header).
## Kept judgements (step 6). A judgement is a pure function of what it reads, so one made
## before on the same inputs is handed back instead of being made again. Its key
## (judge_key) is what the judge reads, and no more than that, so that a new card or a
## remark at the meeting doesn't throw away what it has nothing to do with:
## - the view apart from its cards and its record of public events;
## - the cards judged and the listener's own readings. The judge is handed its cards; the
##   only cards it looks up in the view are those two (Solver.selected, and the listener's
##   own reports by id), so a card outside the set changes nothing;
## - the public record: deaths, executions and the events of KINDS not in SOFT_EVENTS. The
##   meeting's own talk (nominations, votes, accusations) is read by one gift only, the
##   Magistrate's; a judgement that involves a Magistrate reading keys on all of it;
## - the bare case; the Hexer switch;
## - the listener as the judge sees it (Jury._eval_listener), with only the reliabilities
##   of the cards above, and without attention's bookkeeping or the two trust figures
##   that only weigh stored cases.
## Beliefs are the same with the cache on and off. `cache_verify` (a developer switch)
## makes every kept answer be judged again and compared (cache_stats.wrong counts any
## difference); tools/test_connections_cache.gd plays games that way.
## Kept per listener; a listener's store is emptied when it passes KEPT_MAX.
static var cache_enabled: bool = true
static var cache_verify: bool = false
static var cache_stats: Dictionary = {"hits": 0, "misses": 0, "wrong": 0}
## Incremental daily core rebuild (Lantern & Michael, Dec 20): on a new day with unchanged
## seed/firsthand cards, re-test only items with cards gained since the last full rebuild or
## touching someone whose status changed (died, hanged, claimed, cleared, proven).
## `core_verify` also runs the full rebuild and logs any member/lean difference.
static var incremental_daily_core: bool = true
static var core_verify: bool = false
static var core_verify_stats: Dictionary = {"checked": 0, "member_diffs": 0, "lean_diffs": 0, "max_lean_diff": 0.0, "retested_items": 0, "total_candidates": 0, "diffs": []}
static var _kept: Dictionary = {}

static func reset_core_verify_stats() -> void:
	core_verify_stats = {"checked": 0, "member_diffs": 0, "lean_diffs": 0, "max_lean_diff": 0.0, "retested_items": 0, "total_candidates": 0, "diffs": []}
const KEPT_MAX: int = 6000
const SOFT_EVENTS: Array = ["nomination", "meeting", "vote", "vote_yes", "accusation", "reading", "clear"]
const SOFT_READERS: Array = ["magistrate"]
const DAY_READERS: Array = ["augur", "sexton"]


## A publicly claimed Sexton, which a presented case reads without a card of theirs (PublicEvidence.claim_cards):
## their silence is weighed by the day (RoleConstraints.sexton_silence_factors; Lantern on #1287).
static func _public_sexton(view: Dictionary) -> bool:
	return view.get("timeline", {}).get("events", []).any(func(e): return str(e.get("kind", "")) == "public_claim" and str(e.get("data", {}).get("role", "")) == "sexton")


static func judge_key(view: Dictionary, template_case: Dictionary, listener: Dictionary, ids: Array, hex: bool) -> String:
	var own: Array = listener.get("knowledge", {}).get("own_reports", [])
	var cards: Array = []
	var names: Array = []
	var soft: bool = false
	var needs_day: bool = _public_sexton(view) or view.has("confessor_open") or LiveActivity.day_demon_share(view) > 0.0 or not template_case.get("citations", {}).is_empty()
	for c in view.get("cards", []):
		var judged: bool = c.id in ids or c.id in own
		if judged:
			cards.append(c)
			var role_s: String = str(c.get("role", ""))
			soft = soft or role_s in SOFT_READERS
			needs_day = needs_day or role_s in DAY_READERS
			for name in [c.get("accuracy_origin", ""), Solver.semantic_key(c), c.get("fact_id", ""), c.id]:
				if name != "" and name not in names:
					names.append(name)
	var around: Dictionary = view.duplicate(false)
	around.erase("cards")
	around.erase("phase")  # no reader in workshop/
	if not needs_day:
		around.erase("day")  # read only by confessor_open, Hexer/DayPresence, Augur, Sexton, or citations
	var timeline: Dictionary = around.get("timeline", {})
	if not soft and timeline.has("events"):
		timeline = timeline.duplicate(false)
		timeline["events"] = timeline.events.filter(func(e): return str(e.get("kind", "")) not in SOFT_EVENTS)
		around["timeline"] = timeline
	var who: Dictionary = listener.duplicate(false)
	who.erase("trust")
	who.erase("player_credibility")
	who.erase("insight")  # sets the core's bar only; the judge never reads it
	# CaseEval never reads these (connections/recency/theories/source_doubt/withheld/spared); keeping
	# them busted the judge cache whenever attention, stored cases, source doubt, refusals, or
	# spared kill nights changed (case 58715; B2 credibility/refresh reuse).
	who.erase("connections")
	who.erase("recency")
	who.erase("source_doubt")
	who.erase("theories")
	who.erase("withheld")
	who.erase("spared")
	var heard: Dictionary = {}
	var all_heard: Dictionary = listener.get("reading_reliability", {})
	for name in names:
		if all_heard.has(name):
			heard[name] = all_heard[name]
	who["reading_reliability"] = heard
	# The role check's honest doubt about a reading (CaseEval._doubted_role_fits), keyed by
	# card id: only the judged cards' doubts belong in the key. Same for reading_route and
	# reading_source_doubt (CaseEval._with_reading_doubt reads only card in cards; PR #756).
	var doubted: Dictionary = {}
	var all_doubt: Dictionary = listener.get("reading_doubt", {})
	var routed: Dictionary = {}
	var all_route: Dictionary = listener.get("reading_route", {})
	var src_doubt: Dictionary = {}
	var all_src_doubt: Dictionary = listener.get("reading_source_doubt", {})
	for c in cards:
		if all_doubt.has(c.id):
			doubted[c.id] = all_doubt[c.id]
		if all_route.has(c.id):
			routed[c.id] = all_route[c.id]
		if all_src_doubt.has(c.id):
			src_doubt[c.id] = all_src_doubt[c.id]
	who["reading_doubt"] = doubted
	who["reading_route"] = routed
	who["reading_source_doubt"] = src_doubt
	# Attention's bookkeeping (which reports a presentation put in front of the listener)
	# is the union model's; no judgement reads it (as Solver._query_knowledge).
	var known: Dictionary = listener.get("knowledge", {}).duplicate(false)
	known.erase("presented_reports")
	known.erase("attention_reports")
	who["knowledge"] = known
	return "%d:%d:%d:%d:%d|%s|%s" % [hash(around), hash(cards), hash(template_case), hash(who), _mix_key(view, listener, cards), "hex" if hex else "", ",".join(PackedStringArray(ids))]


static func _prepare_key_ctx(view: Dictionary, bare: Dictionary, listener: Dictionary) -> Dictionary:
	var own: Array = listener.get("knowledge", {}).get("own_reports", [])
	var own_set: Dictionary = {}
	for id in own:
		own_set[id] = true
	var cards_arr: Array = view.get("cards", [])
	var n_cards: int = cards_arr.size()
	var card_pos: Dictionary = {}
	var card_soft: Array = []
	var card_needs_day: Array = []
	var card_names: Array = []
	var own_indices: Array = []
	card_soft.resize(n_cards)
	card_needs_day.resize(n_cards)
	card_names.resize(n_cards)
	for i in range(n_cards):
		var c: Dictionary = cards_arr[i]
		var cid: String = str(c.get("id", ""))
		card_pos[cid] = i
		var role_s: String = str(c.get("role", ""))
		card_soft[i] = role_s in SOFT_READERS
		card_needs_day[i] = role_s in DAY_READERS
		var cnames: Array = []
		for name in [c.get("accuracy_origin", ""), Solver.semantic_key(c), c.get("fact_id", ""), cid]:
			if name != "" and name not in cnames:
				cnames.append(name)
		card_names[i] = cnames
		if own_set.has(cid):
			own_indices.append(i)
	var view_needs_day: bool = _public_sexton(view) or view.has("confessor_open") or LiveActivity.day_demon_share(view) > 0.0 or not bare.get("citations", {}).is_empty()
	var around_soft: Dictionary = view.duplicate(false)
	around_soft.erase("cards")
	around_soft.erase("phase")
	var around_soft_day_hash: int = hash(around_soft)
	var around_soft_noday_hash: int = around_soft_day_hash
	if around_soft.has("day"):
		var around_soft_noday: Dictionary = around_soft.duplicate(false)
		around_soft_noday.erase("day")
		around_soft_noday_hash = hash(around_soft_noday)
	var around_nosoft_day_hash: int = around_soft_day_hash
	var around_nosoft_noday_hash: int = around_soft_noday_hash
	var timeline: Dictionary = around_soft.get("timeline", {})
	if timeline.has("events"):
		var around_nosoft: Dictionary = around_soft.duplicate(false)
		var tl_nosoft: Dictionary = timeline.duplicate(false)
		tl_nosoft["events"] = timeline.events.filter(func(e): return str(e.get("kind", "")) not in SOFT_EVENTS)
		around_nosoft["timeline"] = tl_nosoft
		around_nosoft_day_hash = hash(around_nosoft)
		if around_nosoft.has("day"):
			var around_nosoft_noday: Dictionary = around_nosoft.duplicate(false)
			around_nosoft_noday.erase("day")
			around_nosoft_noday_hash = hash(around_nosoft_noday)
		else:
			around_nosoft_noday_hash = around_nosoft_day_hash
	var who_base: Dictionary = listener.duplicate(false)
	who_base.erase("trust")
	who_base.erase("player_credibility")
	who_base.erase("insight")
	who_base.erase("connections")
	who_base.erase("recency")
	who_base.erase("source_doubt")
	who_base.erase("theories")
	who_base.erase("withheld")
	who_base.erase("spared")
	who_base["reading_reliability"] = {}
	who_base["reading_doubt"] = {}
	who_base["reading_route"] = {}
	who_base["reading_source_doubt"] = {}
	var known: Dictionary = listener.get("knowledge", {}).duplicate(false)
	known.erase("presented_reports")
	known.erase("attention_reports")
	who_base["knowledge"] = known
	var has_burden := false
	var has_nw_ll := false
	var has_sexton := false
	var card_bcode: Array = []
	card_bcode.resize(n_cards)
	var card_is_nw_ll: Array = []
	card_is_nw_ll.resize(n_cards)
	for i in range(n_cards):
		var c: Dictionary = cards_arr[i]
		var bcode: int = Solver.Roles.burden_code(c)
		card_bcode[i] = bcode
		if bcode > 0:
			has_burden = true
		var is_nl: bool = str(c.get("kind", "")) == "report" and str(c.get("role", "")) in ["nightwatch", "lamplighter", "monitor"] or Maniac.doubted(view, c)
		card_is_nw_ll[i] = is_nl
		if is_nl:
			has_nw_ll = true
		if str(c.get("role", "")) == "sexton":
			has_sexton = true
	var card_bkey: Array = []
	var card_bfactor: Array = []
	var card_bmissed: Array = []
	var card_bmissed_id: Array = []
	if has_burden:
		card_bkey.resize(n_cards)
		card_bfactor.resize(n_cards)
		card_bmissed.resize(n_cards)
		card_bmissed_id.resize(n_cards)
		for i in range(n_cards):
			if int(card_bcode[i]) > 0:
				var c: Dictionary = cards_arr[i]
				var bf: Array = Solver.Roles.burden_claim_factors(view, [c])
				if not bf.is_empty():
					card_bfactor[i] = bf[0]
					card_bkey[i] = "%d:%d" % [bf[0][0], int(card_bcode[i])]
				card_bmissed[i] = Solver.Roles.missed_forced_trigger(view, c, [])
				card_bmissed_id[i] = str(c.get("id", ""))
			else:
				card_bmissed[i] = false
	var list_mix_max := 0
	var card_unmixed_err: Array = []
	var card_ll_mixable: Array = []
	var card_ll_night: Array = []
	var card_ll_broken: Array = []
	var card_native_mixed: Array = []
	if has_nw_ll:
		var SourceDoubt = preload("res://workshop/source_doubt.gd")
		list_mix_max = SourceDoubt.LIST_MIX_MAX
		card_unmixed_err.resize(n_cards)
		card_ll_mixable.resize(n_cards)
		card_ll_night.resize(n_cards)
		card_ll_broken.resize(n_cards)
		card_native_mixed.resize(n_cards)
		for i in range(n_cards):
			var c: Dictionary = cards_arr[i]
			card_unmixed_err[i] = 0.0
			card_ll_mixable[i] = false
			card_ll_night[i] = -1
			card_ll_broken[i] = 0.0
			card_native_mixed[i] = c.has("broken_chance") or bool(c.get("count_mix", false))
			if bool(card_is_nw_ll[i]):
				var role_str: String = str(c.get("role", ""))
				if role_str != "lamplighter":
					card_unmixed_err[i] = float(SourceDoubt.unmixed_error(view, listener, c))
				else:
					var mixable: bool = SourceDoubt.count_mixable(view, listener, c)
					card_ll_mixable[i] = mixable
					if mixable:
						card_ll_night[i] = int(c.get("night", -1))
						card_ll_broken[i] = float(SourceDoubt.count_broken_chance(view, listener, c))
	return {
		"view": view,
		"bare": bare,
		"bare_hash": hash(bare),
		"listener": listener,
		"cards_arr": cards_arr,
		"card_pos": card_pos,
		"card_soft": card_soft,
		"card_needs_day": card_needs_day,
		"card_names": card_names,
		"own_indices": own_indices,
		"view_needs_day": view_needs_day,
		"around_soft_day_hash": around_soft_day_hash,
		"around_soft_noday_hash": around_soft_noday_hash,
		"around_nosoft_day_hash": around_nosoft_day_hash,
		"around_nosoft_noday_hash": around_nosoft_noday_hash,
		"who_base": who_base,
		"all_heard": listener.get("reading_reliability", {}),
		"has_burden": has_burden,
		"has_sexton": has_sexton,
		"card_bcode": card_bcode,
		"card_bkey": card_bkey,
		"card_bfactor": card_bfactor,
		"card_bmissed": card_bmissed,
		"card_bmissed_id": card_bmissed_id,
		"has_nw_ll": has_nw_ll,
		"list_mix_max": list_mix_max,
		"card_is_nw_ll": card_is_nw_ll,
		"card_unmixed_err": card_unmixed_err,
		"card_ll_mixable": card_ll_mixable,
		"card_ll_night": card_ll_night,
		"card_ll_broken": card_ll_broken,
		"card_native_mixed": card_native_mixed,
	}


static func _judge_key_fast(ctx: Dictionary, template_case: Dictionary, listener: Dictionary, ids: Array, hex: bool) -> String:
	if ctx.is_empty():
		return judge_key(ctx.get("view", {}), template_case, listener, ids, hex)
	var idxs: Array = ctx.own_indices.duplicate()
	var card_pos: Dictionary = ctx.card_pos
	for id in ids:
		if card_pos.has(id):
			var pos: int = card_pos[id]
			if pos not in idxs:
				idxs.append(pos)
	idxs.sort()
	var cards_arr: Array = ctx.cards_arr
	var card_soft: Array = ctx.card_soft
	var card_needs_day: Array = ctx.card_needs_day
	var card_names: Array = ctx.card_names
	var cards: Array = []
	var names: Array = []
	var soft: bool = false
	var needs_day: bool = bool(ctx.view_needs_day) or (template_case != ctx.bare and not template_case.get("citations", {}).is_empty())
	for pos in idxs:
		cards.append(cards_arr[pos])
		soft = soft or bool(card_soft[pos])
		needs_day = needs_day or bool(card_needs_day[pos])
		for name in card_names[pos]:
			if name not in names:
				names.append(name)
	var around_h: int = (ctx.around_soft_day_hash if needs_day else ctx.around_soft_noday_hash) if soft else (ctx.around_nosoft_day_hash if needs_day else ctx.around_nosoft_noday_hash)
	var tmpl_h: int = ctx.bare_hash if template_case == ctx.bare else hash(template_case)
	var all_heard: Dictionary = listener.get("reading_reliability", {})
	var heard: Dictionary = {}
	for name in names:
		if all_heard.has(name):
			heard[name] = all_heard[name]
	var all_doubt: Dictionary = listener.get("reading_doubt", {})
	var doubted: Dictionary = {}
	var all_route: Dictionary = listener.get("reading_route", {})
	var routed: Dictionary = {}
	var all_src_doubt: Dictionary = listener.get("reading_source_doubt", {})
	var src_doubt: Dictionary = {}
	for c in cards:
		if all_doubt.has(c.id):
			doubted[c.id] = all_doubt[c.id]
		if all_route.has(c.id):
			routed[c.id] = all_route[c.id]
		if all_src_doubt.has(c.id):
			src_doubt[c.id] = all_src_doubt[c.id]
	var who_h: int
	if listener == ctx.listener:
		var who_base: Dictionary = ctx.who_base
		who_base["reading_reliability"] = heard
		who_base["reading_doubt"] = doubted
		who_base["reading_route"] = routed
		who_base["reading_source_doubt"] = src_doubt
		who_h = hash(who_base)
	else:
		var who: Dictionary = listener.duplicate(false)
		who.erase("trust")
		who.erase("player_credibility")
		who.erase("insight")
		who.erase("connections")
		who.erase("recency")
		who.erase("source_doubt")
		who.erase("theories")
		who.erase("withheld")
		who.erase("spared")
		who["reading_reliability"] = heard
		who["reading_doubt"] = doubted
		who["reading_route"] = routed
		who["reading_source_doubt"] = src_doubt
		var known: Dictionary = listener.get("knowledge", {}).duplicate(false)
		known.erase("presented_reports")
		known.erase("attention_reports")
		who["knowledge"] = known
		who_h = hash(who)
	return "%d:%d:%d:%d:%d|%s|%s" % [around_h, hash(cards), tmpl_h, who_h, _mix_key_fast(ctx, idxs, cards, listener), "hex" if hex else "", ",".join(PackedStringArray(ids))]


static func _mix_key_fast(ctx: Dictionary, idxs: Array, cards: Array, listener: Dictionary) -> int:
	var k: int = _mix_key_fast_inner(ctx, idxs, cards, listener)
	if not ctx.get("has_sexton", false):
		return k
	return _with_sexton_silence(k, ctx.view, cards)

## A claimed Sexton's silence (RoleConstraints.sexton_silence_factors) reads every card the
## listener holds (a toll told outside the judged ones) and the day, which the rest of the key
## leaves out, so it is keyed itself (Codex on #755).
static func _with_sexton_silence(k: int, view: Dictionary, cards: Array) -> int:
	if not cards.any(func(c): return str(c.get("role", "")) == "sexton"):
		return k
	var sx: Array = Solver.Roles.sexton_silence_factors(view, cards)
	return k if sx.is_empty() else hash([k, sx])

static func _mix_key_fast_inner(ctx: Dictionary, idxs: Array, cards: Array, listener: Dictionary) -> int:
	var has_b: bool = ctx.has_burden
	var has_nl: bool = ctx.has_nw_ll
	if not has_b and not has_nl:
		return 0
	var burden: int = 0
	if has_b:
		var any_burden := false
		var bseen := {}
		var bfactors: Array = []
		var bmissed: Array = []
		var card_bcode: Array = ctx.card_bcode
		var card_bkey: Array = ctx.card_bkey
		var card_bfactor: Array = ctx.card_bfactor
		var card_bmissed: Array = ctx.card_bmissed
		var card_bmissed_id: Array = ctx.card_bmissed_id
		for pos in idxs:
			if int(card_bcode[pos]) > 0:
				any_burden = true
				if card_bfactor[pos] != null and not bseen.has(card_bkey[pos]):
					bseen[card_bkey[pos]] = true
					bfactors.append(card_bfactor[pos])
				if bool(card_bmissed[pos]):
					bmissed.append(card_bmissed_id[pos])
		if any_burden:
			burden = hash([bfactors, bmissed])
	if not has_nl:
		return burden
	var card_is_nw_ll: Array = ctx.card_is_nw_ll
	var any_nl := false
	for pos in idxs:
		if bool(card_is_nw_ll[pos]):
			any_nl = true
			break
	if not any_nl:
		return burden
	if listener != ctx.listener:
		return _mix_key(ctx.view, listener, cards)
	var cards_arr: Array = ctx.cards_arr
	var card_ll_mixable: Array = ctx.card_ll_mixable
	var card_ll_night: Array = ctx.card_ll_night
	var card_ll_broken: Array = ctx.card_ll_broken
	var card_native_mixed: Array = ctx.card_native_mixed
	var counts: Array = []
	for pos in idxs:
		if bool(card_ll_mixable[pos]):
			counts.append([int(card_ll_night[pos]), str(cards_arr[pos].get("id", "")), pos])
	var count_pos := {}
	if not counts.is_empty():
		var max_counts: int = int(ctx.list_mix_max)
		if max_counts > 0:
			counts.sort_custom(func(a, b2): return a[0] > b2[0] or (a[0] == b2[0] and a[1] < b2[1]))
			for k in range(mini(max_counts, counts.size())):
				count_pos[int(counts[k][2])] = true
	var mixed: Array = []
	for pos in idxs:
		if count_pos.has(pos):
			var c: Dictionary = cards_arr[pos]
			mixed.append([str(c.get("id", "")), float(card_ll_broken[pos]), true])
		elif bool(card_native_mixed[pos]):
			var c: Dictionary = cards_arr[pos]
			mixed.append([str(c.get("id", "")), float(c.get("broken_chance", 0.0)), bool(c.get("count_mix", false))])
		elif float(ctx.card_unmixed_err[pos]) > 0.0:
			mixed.append([str(cards_arr[pos].get("id", "")), float(ctx.card_unmixed_err[pos]), "error"])
	return hash(mixed) if burden == 0 else hash([hash(mixed), burden])


## The broken chance of each Lamplighter count the judgement would mix, and
## the error a Night Watch's or a Monitor's report carries (SourceDoubt.unmixed_error)
## (CaseEval._list_broken), in the key itself: it reads the night's outings from the whole
## view, which the rest of the key leaves out (Lantern, Nov 19; the Lamplighter fix (b)). Exact
## whatever the chance reads; only makes the key finer, so lists stay as they were.
static func _mix_key(view: Dictionary, listener: Dictionary, cards: Array) -> int:
	return _with_sexton_silence(_mix_key_inner(view, listener, cards), view, cards)

static func _mix_key_inner(view: Dictionary, listener: Dictionary, cards: Array) -> int:
	# A claimed burden's weight reads every card the listener holds (the earliest telling, and
	# whether an evil reading came first: RoleConstraints.burden_claim_factors), not only the
	# judged ones, so it is keyed itself (Argon on #507).
	var burden: int = 0
	if cards.any(func(c): return Solver.Roles.burden_code(c) > 0):
		burden = hash([Solver.Roles.burden_claim_factors(view, cards), Solver.Roles.missed_triggers(view, cards)])
	if not cards.any(func(c): return str(c.get("kind", "")) == "report" and str(c.get("role", "")) in ["nightwatch", "lamplighter", "monitor"] or Maniac.doubted(view, c)):
		return burden
	var mixed: Array = []
	for c in CaseEval._list_broken(view, cards, listener):
		if c.has("broken_chance") or c.get("count_mix", false):
			mixed.append([str(c.get("id", "")), float(c.get("broken_chance", 0.0)), bool(c.get("count_mix", false))])
		elif c.has("report_error"):
			mixed.append([str(c.get("id", "")), float(c.report_error), "error"])
	return hash(mixed) if burden == 0 else hash([hash(mixed), burden])


static func judge(view: Dictionary, template_case: Dictionary, listener: Dictionary, ids: Array, hex: bool = false, key_ctx: Dictionary = {}) -> Dictionary:
	# A caller that wants the worlds themselves (CaseEval.capture_worlds) needs the real run.
	if not cache_enabled or CaseEval.capture_worlds:
		return _judge(view, template_case, listener, ids, hex)
	var who: String = str(listener.get("id", ""))
	var key: String = _judge_key_fast(key_ctx, template_case, listener, ids, hex) if not key_ctx.is_empty() else judge_key(view, template_case, listener, ids, hex)
	if cache_verify and not key_ctx.is_empty():
		var ref_key: String = judge_key(view, template_case, listener, ids, hex)
		if key != ref_key:
			cache_stats.wrong += 1
			push_warning("Connections: fast judge_key differs from reference judge_key (%s, %s)" % [who, str(ids)])
	var store: Dictionary = _kept.get(who, {})
	if store.has(key):
		cache_stats.hits += 1
		if cache_verify:
			var fresh: Dictionary = _slim(_judge(view, template_case, listener, ids, hex))
			if fresh != store[key]:
				cache_stats.wrong += 1
				if cache_stats.wrong <= 5:
					push_warning("Connections: a kept judgement differs from a fresh one (%s, %s)" % [who, str(ids)])
		return store[key]
	cache_stats.misses += 1
	var slim: Dictionary = _slim(_judge(view, template_case, listener, ids, hex))
	if store.size() >= KEPT_MAX:
		store = {}
	store[key] = slim
	_kept[who] = store
	return slim


## What the model reads of a judgement: each person's chance before and after, and whether
## anything fits at all.
static func _slim(ev: Dictionary) -> Dictionary:
	var slim: Dictionary = {"impossible": bool(ev.get("impossible", false)), "people": {}}
	for p in ev.get("people", {}):
		slim.people[p] = {"prior": float(ev.people[p].get("prior", 0.0)), "posterior": float(ev.people[p].get("posterior", 0.0))}
	return slim


static func _judge(view: Dictionary, template_case: Dictionary, listener: Dictionary, ids: Array, hex: bool = false) -> Dictionary:
	var was: bool = LiveActivity.hex_factor_enabled
	var was_verify: bool = CaseEval.verify_shortcuts
	var mm_before: int = CaseEval.shortcut_mismatches
	LiveActivity.hex_factor_enabled = hex
	if cache_verify:
		CaseEval.verify_shortcuts = true
	var ev: Dictionary = CaseEval.evaluate(_without_soft_events(view, listener, ids), case_for(template_case, ids), listener)
	if cache_verify and CaseEval.shortcut_mismatches > mm_before:
		cache_stats.wrong += CaseEval.shortcut_mismatches - mm_before
	LiveActivity.hex_factor_enabled = was
	CaseEval.verify_shortcuts = was_verify
	return ev


## The view a judgement reads: without the soft events (votes, accusations, said readings, the
## meeting) unless a judged card reads them, as `judge_key` keys it; nominations stay (below). A kept answer and a fresh
## one then always see the same timeline (Lantern, Dec 21, on #1230: a yes vote, left out of
## the key, still moved a fresh judgement in its last digits, so cache on and off parted).
static func _without_soft_events(view: Dictionary, listener: Dictionary, ids: Array) -> Dictionary:
	var timeline: Dictionary = view.get("timeline", {})
	if not timeline.has("events"):
		return view
	var own: Array = listener.get("knowledge", {}).get("own_reports", [])
	for c in view.get("cards", []):
		if (c.id in ids or c.id in own) and str(c.get("role", "")) in SOFT_READERS:
			return view
	var out: Dictionary = view.duplicate(false)
	var tl: Dictionary = timeline.duplicate(false)
	# Nominations stay: a burden claim made after an unsilenced nomination is a missed forced
	# trigger (RoleConstraints.missed_forced_trigger; Michael, Nov 22), which the key carries
	# itself through _mix_key's missed_triggers (Codex on #1233).
	tl["events"] = timeline.events.filter(func(e): return str(e.get("kind", "")) not in SOFT_EVENTS or str(e.get("kind", "")) == "nomination")
	out["timeline"] = tl
	return out


static func logit(p: float, clip: float = CLIP) -> float:
	var q: float = clampf(p, clip, 1.0 - clip)
	return log(q / (1.0 - q))


static func chance(log_odds: float) -> float:
	return 1.0 / (1.0 + exp(-log_odds))


## The one shift, in log-odds, that makes the chances behind `scores` sum to `target`.
static func common_shift(scores: Array, target: float) -> float:
	var lo := -30.0
	var hi := 30.0
	for step in range(60):
		var mid: float = (lo + hi) / 2.0
		var s := 0.0
		for score in scores:
			s += 1.0 / (1.0 + exp(-(float(score) + mid)))
		if s > target:
			hi = mid
		else:
			lo = mid
	return (lo + hi) / 2.0


## How movement is read: "walker", "hexer", "hunted" or "none" (see the header). It follows the town's
## demon mix, which the declaration sets and a one-kind script fixes from the start.
static func row(view: Dictionary) -> String:
	if force_row != "":
		return force_row
	var share: float = LiveActivity.day_demon_share(view)
	if share <= 0.0:
		return "walker"
	if share >= 1.0:
		return "hunted" if Maniac.possible(view) else "hexer"
	return "none"


static func _union(a: Array, b: Array) -> Array:
	var out: Array = a.duplicate()
	for x in b:
		if x not in out:
			out.append(x)
	return out


## The people a set of cards names anywhere in it.
static func _names(by_id: Dictionary, ids: Array, people: Array) -> Array:
	var out: Array = []
	for id in ids:
		var text: String = JSON.stringify(by_id[id])
		for p in people:
			if p not in out and text.contains("\"%s\"" % p):
				out.append(p)
	return out


## The Town Hall records among the cards of the player's own cases (`case_list`: a listener's stored cases). A nomination's or accusation's don't count.
static func records_presented(by_id: Dictionary, case_list: Array) -> Array:
	var out: Array = []
	for cs in case_list:
		if str(cs.get("presenter", "")) == "player":
			out.append_array(cs.get("cards", []).filter(func(id): return by_id.has(id) and by_id[id].kind == "town_hall" and not id in out))
	return out


## Every held card grouped into the things that count once. Each item:
## {"key", "ids", "ctx", "kind"}; kind is "card", "unit" (a built-in pairing), "movement" or
## "day" (the two always-on connections). Every held card is in exactly one item, except
## that the day connection reads cards which also sit in a night or an Augur day: it only
## ever adds what the Hexer factor makes of them.
## by_id: the view's cards by id. held: the listener's held card ids. people: everyone's id.
## `maniac`: whether a Maniac may be doing the killing (Maniac.possible). What people have been told of who hunted (a bell, a Veteran's attacker,
## a Minion a Gravedigger found) is then context for the walks and for the Hexer's days, which mean one thing on the Maniac's nights and another
## on the Demon's (Codex on #1483). Each still counts once, as its own item.
## records: the Town Hall records the player's cases have put to this listener (records_presented), read beside every claim they hold.
static func items(by_id: Dictionary, held: Array, people: Array, row_name: String, maniac: bool = false, records: Array = []) -> Array:
	var held_cards: Array = held.map(func(id): return by_id[id]) if maniac else []
	var hunt_ctx: Array = (Maniac.bells(held_cards) + Maniac.readings(held_cards)).map(func(c): return c.id)
	var placed: Dictionary = {}
	var out: Array = []
	var context: Array = held.filter(func(id): return by_id[id].kind in CONTEXT_KINDS)
	var names_memo: Dictionary = {}
	var explain := func(ids: Array, kinds: Array) -> Array:
		var who: Array = []
		for id in ids:
			if not names_memo.has(id):
				names_memo[id] = _names(by_id, [id], people)
			for p in names_memo[id]:
				if p not in who:
					who.append(p)
		return context.filter(func(c): return by_id[c].kind in kinds and (by_id[c].kind == "context" or str(by_id[c].get("subject", by_id[c].get("source", ""))) in who or str(by_id[c].get("source", "")) in who))
	# "X holds a Burden" (Michael, Dec 23; workshop/burden_case.gd): the player's word that X is the holder, read
	# beside anything about X or about a rival, someone else who has claimed a burden. Only one is in play, so
	# backing one holder tells against the others, their claims and what those claims would excuse. A group that
	# holds any of the case's own new cards, or reads one as context, reads the word without the case's evidence, which is counted there.
	var holder_words: Array = by_id.values().filter(func(c): return c.get("context_only", false) and c.has("holds"))
	holder_words.sort_custom(func(a, b): return str(a.id) < str(b.id))
	var burden_claimants: Array = []
	if not holder_words.is_empty():
		for id in held:
			if by_id[id].kind == "secret_claim":
				burden_claimants.append(str(by_id[id].get("subject", "")))
	var holder_ctx := func(ids: Array, ctx: Array) -> Array:
		if holder_words.is_empty():
			return ctx
		var got: Array = ctx.duplicate()
		var who: Array = []
		for id in ids:
			if not names_memo.has(id):
				names_memo[id] = _names(by_id, [id], people)
			who = _union(who, names_memo[id])
		for w in holder_words:
			if str(w.push) not in held or str(w.push) in ids:
				continue
			if str(w.holds) in who or burden_claimants.any(func(p): return p in who):
				got.append(str(w.push) if w.get("rests_on", []).any(func(x): return x in ids or x in ctx) else str(w.id))
		return got
	var is_night := func(c: Dictionary) -> bool:
		return (c.kind in NIGHT_KINDS or (c.kind == "report" and str(c.get("role", "")) in NIGHT_ROLES)) and int(c.get("night", -1)) >= 0
	if row_name in ["walker", "hunted"]:
		# The full movement model: one always-on connection that never merges.
		var mv: Array = held.filter(func(id): return is_night.call(by_id[id]) or by_id[id].kind in TRACE_KINDS)
		if not mv.is_empty():
			for id in mv:
				placed[id] = true
			out.append({"key": "movement", "ids": mv, "ctx": holder_ctx.call(mv, _union(explain.call(mv + hunt_ctx, CONTEXT_KINDS), hunt_ctx.filter(func(x): return x not in mv))), "kind": "movement"})
	else:
		var nights: Dictionary = {}
		for id in held:
			if is_night.call(by_id[id]):
				var k: int = int(by_id[id].night)
				if not nights.has(k):
					nights[k] = []
				nights[k].append(id)
		var night_keys: Array = nights.keys()
		night_keys.sort()
		for k in night_keys:
			for id in nights[k]:
				placed[id] = true
			# "I saw my own face" on another night still says a Changeling is about (Michael, Dec 22).
			var faces: Array = held.filter(func(id): return by_id[id].kind == "own_face" and id not in nights[k])
			out.append({"key": "night:%d" % k, "ids": nights[k], "ctx": holder_ctx.call(nights[k], explain.call(nights[k], ["claim", "secret_claim"]) + faces + hunt_ctx.filter(func(x): return x not in nights[k])), "kind": "unit"})
		for id in held:
			if by_id[id].kind in TRACE_KINDS and not placed.has(id):
				placed[id] = true
				out.append({"key": "trace:" + id, "ids": [id], "ctx": context.filter(func(c): return by_id[c].kind == "context") + hunt_ctx, "kind": "unit"})
	# A day's Augur readings with that day's sightings, as one item: every reading of the day
	# (an honest one and an evil bluff, say) is read against the same day evidence, so no
	# reading loses it to card order (Codex, #144). Known work schedules are day evidence too
	# (Solver.augur_day_spec reads them), so they're context, and a day with work schedules
	# but no sightings still makes an item.
	var augur_days: Dictionary = {}
	for id in held:
		var c: Dictionary = by_id[id]
		if c.kind == "report" and str(c.get("role", "")) == "augur" and not placed.has(id):
			var day: int = int(c.get("observed_at", {}).get("day", -9))
			if not augur_days.has(day):
				augur_days[day] = []
			augur_days[day].append(id)
	var work_ctx: Array = context.filter(func(x): return by_id[x].kind == "context" and str(by_id[x].get("context_kind", "")) == "work")
	var augur_keys: Array = augur_days.keys()
	augur_keys.sort()
	for day in augur_keys:
		var same: Array = held.filter(func(x): return by_id[x].kind == "location" and int(by_id[x].get("day", -1)) == day and not placed.has(x))
		# A reading of the evening is read against that evening's sightings (Michael, Dec 23: it can read one).
		var eve: Array = []
		if augur_days[day].any(func(x): return by_id[x].get("data") is Dictionary and int(by_id[x].data.get("phase", -1)) == 2):
			eve = held.filter(func(x): return by_id[x].kind == "evening" and int(by_id[x].get("day", by_id[x].get("observed_at", {}).get("day", -1))) == day)
			same.append_array(eve.filter(func(x): return not placed.has(x)))
		if same.is_empty() and eve.is_empty() and work_ctx.is_empty():
			continue
		var ids: Array = augur_days[day] + same
		for x in ids:
			placed[x] = true
		var ctx: Array = explain.call(ids, ["claim"])
		for x in eve:
			if not x in ids and not x in ctx:
				ctx.append(x)
		for x in work_ctx:
			if not x in ctx:
				ctx.append(x)
		out.append({"key": "augur:%d" % day, "ids": ids, "ctx": ctx, "kind": "unit"})
	# A Psychologist reading with its statements (those not already in a movement pairing).
	for id in held:
		var c: Dictionary = by_id[id]
		if c.kind == "report" and str(c.get("role", "")) == "psychologist" and not placed.has(id):
			var ids: Array = [id]
			for s in c.get("data", {}).get("statements", []):
				var sid: String = str(s.get("fact_id", ""))
				if sid in held and not placed.has(sid) and by_id[sid].kind not in CONTEXT_KINDS:
					ids.append(sid)
			if ids.size() > 1:
				for x in ids:
					placed[x] = true
				out.append({"key": "psychologist:" + id, "ids": ids, "ctx": [], "kind": "unit"})
	# Town Hall records ("exactly one of these two gifts is in play"), read together with any
	# held claims (and unplaced non-night reports) of those gifts. Just like a double claim
	# below, a Town Hall record says nothing alone and a single role claim says nothing alone;
	# together — with other non-night/non-trace cards naming those claimants as context —
	# clearing one claimant (e.g. a Demon victim) falsifies the other's claim.
	var th_ids: Array = []
	for id in held:
		if by_id[id].kind == "town_hall" and not placed.has(id):
			th_ids.append(id)
	if not th_ids.is_empty():
		# Group Town Hall cards that share a role into connected components so chained
		# records (e.g. [A, B] and [B, C]) are judged together.
		var th_groups: Array = []
		for th_id in th_ids:
			var th_roles: Array = by_id[th_id].get("data", {}).get("roles", by_id[th_id].get("roles", []))
			var rset: Dictionary = {}
			for r in th_roles:
				if str(r) != "":
					rset[str(r)] = true
			if rset.is_empty():
				continue
			var merged_idx: Array = []
			for gi in range(th_groups.size()):
				var overlap: bool = false
				for r in rset:
					if th_groups[gi].roles.has(r):
						overlap = true
						break
				if overlap:
					merged_idx.append(gi)
			if merged_idx.is_empty():
				th_groups.append({"th": [th_id], "roles": rset})
			else:
				var base_g: Dictionary = th_groups[merged_idx[0]]
				base_g.th.append(th_id)
				for r in rset:
					base_g.roles[r] = true
				for mi in range(merged_idx.size() - 1, 0, -1):
					var other_g: Dictionary = th_groups[merged_idx[mi]]
					base_g.th.append_array(other_g.th)
					for r in other_g.roles:
						base_g.roles[r] = true
					th_groups.remove_at(merged_idx[mi])
		for grp in th_groups:
			var rset: Dictionary = grp.roles
			var ids: Array = grp.th.duplicate()
			var claimants: Dictionary = {}
			for id in held:
				var c: Dictionary = by_id[id]
				if not placed.has(id) and c.kind == "claim" and rset.has(str(c.get("role", ""))):
					ids.append(id)
					var src: String = str(c.get("source", ""))
					if src != "":
						claimants[src] = true
			# Include unplaced non-night reports declaring any of these roles (whether or not
			# a separate claim card was also held), matching the double-claim rule below.
			for id in held:
				var c: Dictionary = by_id[id]
				if not placed.has(id) and not is_night.call(c) and c.kind == "report" and rset.has(str(c.get("role", ""))) and not c.get("testimony_only", false) and id not in ids:
					ids.append(id)
					var src: String = str(c.get("source", ""))
					if src != "":
						claimants[src] = true
			# A record the player has presented is read beside every claim the listener holds: once all the other gifts are spoken for, it says
			# something of whoever's left (Michael, Dec 28). By themselves people still read one only beside claims of its own two gifts.
			var presented: bool = grp.th.any(func(id): return id in records)
			if claimants.is_empty() and not exp_hall and not (presented and held.any(func(id): return by_id[id].kind == "claim")):
				continue
			for id in ids:
				placed[id] = true
			var declares_th := func(c: Dictionary) -> bool:
				return c.kind == "report" and rset.has(str(c.get("role", ""))) and claimants.has(str(c.get("source", "")))
			var ctx: Array = []
			for id in held:
				var c: Dictionary = by_id[id]
				if id in ids or is_night.call(c) or c.kind in TRACE_KINDS or declares_th.call(c):
					continue
				if presented and c.kind == "claim":
					ctx.append(id)
					continue
				if not names_memo.has(id):
					names_memo[id] = _names(by_id, [id], people)
				if names_memo[id].any(func(p): return claimants.has(p)):
					ctx.append(id)
			if exp_hall:
				for id in held:
					if by_id[id].kind == "claim" and not id in ids and not id in ctx:
						ctx.append(id)
			out.append({"key": "town_hall:" + str(grp.th[0]), "ids": ids, "ctx": ctx, "kind": "unit"})
	# What a Coroner's list bears on (below): every other held card that its dead person, or a gift on it, is the subject of.
	var coroner_ctx := func(ids: Array) -> Array:
		var got: Array = []
		var lists: Array = ids.filter(func(x): return CoronerList.told(by_id[x]))
		if lists.is_empty():
			return got
		for x in held:
			var o: Dictionary = by_id[x]
			if x in ids or not o.kind in ["report", "claim", "secret_claim"] or o.get("quoted", false):
				continue
			for l in lists:
				var d: Dictionary = by_id[l].data
				var about: String = str(d.target)
				if (o.kind == "report" and (about in CoronerList.named(o) or str(CoronerList.verdict(o).get("who", "")) == about)) \
						or (o.kind == "claim" and str(o.get("role", "")) in d.get("roles", [])) \
						or (o.kind == "secret_claim" and str(o.get("subject", "")) == about):
					got.append(x)
					break
		return got
	# Two or more people claiming one gift, read together (Michael, Nov 16): the judge knows
	# how many can hold it, so the claims say together what neither says alone (at least one
	# claimant lies). Every other held card naming a claimant is context, so what else is
	# known about one claimant moves the doubt onto the other: shown good, the other is the
	# likelier liar. Night and trace cards stay out (the movement items read them).
	var claims_by_role: Dictionary = {}
	for id in held:
		var c: Dictionary = by_id[id]
		if c.kind == "claim" and not placed.has(id) and str(c.get("role", "")) != "":
			var r: String = str(c.role)
			if not claims_by_role.has(r):
				claims_by_role[r] = []
			claims_by_role[r].append(id)
	var claim_roles: Array = claims_by_role.keys()
	claim_roles.sort()
	for r in claim_roles:
		var ids: Array = claims_by_role[r]
		var claimants: Dictionary = {}
		for id in ids:
			claimants[str(by_id[id].get("source", ""))] = true
		if claimants.size() < 2:
			continue
		# A claimant's own reading of the gift declares the gift too, so it would carry the
		# clash into the context and the pairing would subtract it away (Codex, #198). Such a
		# reading is counted in the pairing instead (if no other pairing holds it) and kept
		# out of the context either way.
		var declares := func(c: Dictionary) -> bool:
			return c.kind == "report" and str(c.get("role", "")) == r and claimants.has(str(c.get("source", "")))
		for id in held:
			if not placed.has(id) and not is_night.call(by_id[id]) and declares.call(by_id[id]) and id not in ids:
				ids.append(id)
		for id in ids:
			placed[id] = true
		var ctx: Array = []
		for id in held:
			var c: Dictionary = by_id[id]
			if id in ids or is_night.call(c) or c.kind in TRACE_KINDS or declares.call(c):
				continue
			if not names_memo.has(id):
				names_memo[id] = _names(by_id, [id], people)
			if names_memo[id].any(func(p): return claimants.has(p)):
				ctx.append(id)
		if r == "coroner":
			for x in coroner_ctx.call(ids):   # two lists: each is read beside what it bears on
				if not x in ctx:
					ctx.append(x)
		out.append({"key": "claims:" + r, "ids": ids, "ctx": ctx, "kind": "unit"})
	# A Coroner's list (docs/roles/coroner.md; Michael, Dec 25) says little alone. Beside the readings that name the person it's about, a
	# Gravedigger's of them, and the claims to the gifts on it, it bears each out or tells against it. Those count once, where they are,
	# and the list reads them as context, so it adds only what it makes of them. Its Coroner's early word goes with it.
	for id in held:
		var c: Dictionary = by_id[id]
		if placed.has(id) or c.get("quoted", false) or c.get("testimony_only", false) or not CoronerList.told(c):
			continue
		var ids: Array = held.filter(func(x): return x == id or (not placed.has(x) and by_id[x].kind == "report" and str(by_id[x].get("role", "")) == "coroner" and str(by_id[x].get("source", "")) == str(c.get("source", ""))))
		for x in ids:
			placed[x] = true
		out.append({"key": "coroner:" + str(c.get("source", "")), "ids": ids, "ctx": holder_ctx.call(ids, coroner_ctx.call(ids)), "kind": "unit"})
	# One teller's readings of one gift, read together (51795): each night's reading alone is
	# weighed against the listener's dawn view of the teller, so three counts from a teller it
	# has since come to suspect each clear their group in full, and the clearings add up to
	# more than the readings say together (Jory's three Dowser counts in Kiran's eyes: -0.80 on
	# Odette apart, -0.12 judged with all he held). Together, the readings share one doubt
	# about the teller.
	var tellings: Dictionary = {}
	for id in held:
		var c: Dictionary = by_id[id]
		# An unnamed account (testimony_only: a relay with its source hidden) stays its own item:
		# one relayer's accounts may come from different readers (Nov 28, passing on hides the source).
		if c.kind == "report" and not placed.has(id) and str(c.get("role", "")) != "" and str(c.get("source", "")) != "" \
				and not c.get("testimony_only", false):
			var tk: String = "%s:%s" % [str(c.source), str(c.role)]
			if not tellings.has(tk):
				tellings[tk] = []
			tellings[tk].append(id)
	# A reading (a lone one, or one teller's together) reads, as context, any burden claim or
	# player's word on a secret about a person it names (as the night items read claims):
	# without them a Seer's "yes" on a person who claims, or is argued, to be Marked counts in
	# full against them, while the joint judgement explains it by the mark (Marked badge
	# against the town, Nov 22).
	var burden_ctx: Array = held.filter(func(x): return by_id[x].kind == "secret_claim" or (by_id[x].get("player_word", false) and not by_id[x].has("holds")))
	var burden_about := func(ids: Array) -> Array:
		var got: Array = []
		if burden_ctx.is_empty():
			return got
		var who: Array = []
		for id in ids:
			if not names_memo.has(id):
				names_memo[id] = _names(by_id, [id], people)
			who = _union(who, names_memo[id])
		for x in burden_ctx:
			if x in ids:
				continue
			if by_id[x].has("lies"):
				# "X lied" is about the readings it names: only what's weighed with one of them reads it.
				if by_id[x].lies.any(func(c): return str(c.id) in ids):
					got.append(x)
				continue
			if not names_memo.has(x):
				names_memo[x] = _names(by_id, [x], people)
			var about: Array = [str(by_id[x].get("subject", ""))] if by_id[x].kind == "secret_claim" else names_memo[x]
			if about.any(func(p): return p in who):
				got.append(x)
		return got
	# A reading that rules something out is read beside whatever says otherwise. Read apart, neither ever told against the other, so
	# blaming a Changeling a Gainsayer had ruled out cost its teller nothing (Michael, Dec 27; playtest 76676). The clash counts once, here.
	# - A Gainsayer's Minion: someone's word that they met it wearing their face, or another reading that finds that Minion.
	# - Its burden: a claim to it, or a Rumormonger who places it.
	# - A Registrar's answer on someone: the gift that person claims, which it may bear out or deny.
	var denied := func(ids: Array) -> Array:
		var got: Array = []
		for id in ids:
			var g: Dictionary = by_id[id]
			var gift: String = str(g.get("role", ""))
			if not gift in ["gainsayer", "registrar"] or g.kind != "report" or g.get("quoted", false):
				continue
			var d: Dictionary = g.get("data", {})
			var minion: String = str(d.get("minion", "")) if gift == "gainsayer" else ""
			var burden: String = str(d.get("secret", "")) if gift == "gainsayer" else ""
			var about: String = str(d.get("target", "")) if gift == "registrar" and d.has("yes") else ""
			for x in held:
				var o: Dictionary = by_id[x]
				if o.get("quoted", false) or x in got or x in ids:
					continue
				var od: Dictionary = o.get("data", {}) if o.get("data") is Dictionary else {}
				var clash: bool = false
				match str(o.kind):
					"own_face": clash = minion == "changeling"
					"secret_claim": clash = burden != "" and str(od.get("secret_kind", "")) == burden
					"claim": clash = about != "" and str(o.get("source", "")) == about
					"report": clash = (minion != "" and (str(od.get("role", "")) == minion or (CoronerList.told(o) and minion in od.get("roles", [])))) \
						or (burden != "" and str(o.get("role", "")) == "rumormonger" and str(od.get("secret", "")) == burden)
				if clash:
					got.append(x)
		return got
	var teller_keys: Array = tellings.keys()
	teller_keys.sort()
	for tk in teller_keys:
		var ids: Array = tellings[tk]
		if ids.size() < 2:
			continue
		for id in ids:
			placed[id] = true
		out.append({"key": "teller:" + tk, "ids": ids, "ctx": holder_ctx.call(ids, _union(burden_about.call(ids), denied.call(ids))), "kind": "unit"})
	for id in held:
		if not placed.has(id):
			var c: Dictionary = by_id[id]
			var lone_ctx: Array = holder_ctx.call([id], _union(burden_about.call([id]), denied.call([id]))) if c.kind == "report" and not c.get("player_word", false) else []
			if c.kind == "secret_claim":
				lone_ctx = holder_ctx.call([id], [])   # a rival's claim, or X's own
			out.append({"key": id, "ids": [id], "ctx": lone_ctx, "kind": "card"})
	if row_name in ["hexer", "hunted"]:
		# The Hexer's day evidence, in one always-on connection (see the header).
		var day_cards: Array = held.filter(func(id): return by_id[id].kind in DAY_KINDS)
		if not day_cards.is_empty():
			out.append({"key": "day", "ids": day_cards, "ctx": context.filter(func(c): return by_id[c].kind == "context") + hunt_ctx, "kind": "day"})
	return out


## One refresh's working state: what every judgement shares, and the judgements made so far.
static func begin(view: Dictionary, case_data: Dictionary, listener: Dictionary) -> Dictionary:
	var self_id: String = str(listener.get("id", ""))
	var people: Array = Solver.person_ids(view)
	var others: Array = people.filter(func(p): return p != self_id)
	var run: Dictionary = {"view": view, "listener": listener, "people": people, "others": others, "memo": {}, "judgements": 0,
		"prior": {}, "baseline": {}, "impossible": false, "row": row(view)}
	if others.is_empty():
		return run
	run["bare"] = template(case_data, others[0])
	run["key_ctx"] = _prepare_key_ctx(view, run.bare, listener)
	var started: int = Time.get_ticks_usec() if capture else 0
	var base: Dictionary = judge(view, run.bare, listener, [], false, run.key_ctx)
	run.judgements += 1
	if capture:
		_captured(run, "", 0, started, base.get("people", {}))
	for p in others:
		run.prior[p] = float(base.people.get(p, {}).get("prior", 0.0))
		run.baseline[p] = float(base.people.get(p, {}).get("posterior", 0.0))
	# Nothing fits what the listener already knows: no card can be read against it.
	run.impossible = bool(base.get("impossible", false))
	return run


static func _captured(run: Dictionary, key: String, cards: int, started: int, people: Dictionary) -> void:
	var chances: Array = []
	for p in run.others:
		chances.append(snappedf(float(people.get(p, {}).get("posterior", -1.0)), 1e-9))
	captured.append({"listener": str(run.listener.get("id", "")), "section": str(run.get("section", "baseline")), "key": key, "cards": cards,
		"usec": Time.get_ticks_usec() - started, "result": hash(chances)})


## lean(ids): how far the set moves each person from the baseline.
## Returns {"lean": {id: log-odds}, "impossible": bool}; one judgement per distinct set.
static func lean(run: Dictionary, ids: Array, hex: bool = false) -> Dictionary:
	var sorted: Array = ids.duplicate()
	sorted.sort()
	var key: String = ("hex|" if hex else "") + ",".join(PackedStringArray(sorted))
	if run.memo.has(key):
		return run.memo[key]
	var out: Dictionary = {"lean": {}, "chance": {}, "impossible": false}
	if not sorted.is_empty():
		var started: int = Time.get_ticks_usec() if capture else 0
		var ev: Dictionary = judge(run.view, run.bare, run.listener, sorted, hex, run.get("key_ctx", {}))
		run.judgements += 1
		if capture:
			_captured(run, key, sorted.size(), started, ev.get("people", {}))
		if ev.get("impossible", false):
			# A set no world allows says nothing about anyone.
			out.impossible = true
		else:
			for p in run.others:
				out.chance[p] = float(ev.people.get(p, {}).get("posterior", run.baseline[p]))
				out.lean[p] = logit(out.chance[p]) - logit(run.baseline[p])
	run.memo[key] = out
	return out


## What a set of cards says given its context: lean(set + context) - lean(context).
## Returns {"lean": {id: log-odds} for everyone, "impossible": bool}.
static func set_value(run: Dictionary, ids: Array, ctx: Array) -> Dictionary:
	var outside: Array = outside_of(run, ids, ctx)
	var a: Dictionary = lean(run, _union(ids, outside))
	var b: Dictionary = lean(run, outside)
	if a.impossible or b.impossible:
		return {"lean": {}, "impossible": true}
	var out: Dictionary = {}
	for p in run.others:
		out[p] = float(a.lean.get(p, 0.0)) - float(b.lean.get(p, 0.0))
	return {"lean": out, "impossible": false}


## A set's context cards that aren't in it. Groups choose which form of a "holds a Burden" word they read (`items`),
## so a merged set could hold both, or the full one beside the cards its strength came from: there it's read as the
## push alone, once (Lantern's review, Dec 24).
static func outside_of(run: Dictionary, ids: Array, ctx: Array) -> Array:
	var outside: Array = ctx.filter(func(c): return c not in ids)
	for id in outside.duplicate():
		var w: Dictionary = run.get("by_id", {}).get(id, {})
		if not w.get("context_only", false):
			continue
		var push: String = str(w.push)
		if push in ids or push in outside:
			outside.erase(id)
		elif w.rests_on.any(func(x): return x in ids or x in outside):
			outside[outside.find(id)] = push
	return outside


## Several items as one set: {"ids": every card in them, "ctx": every context card}.
static func pool(item_list: Array) -> Dictionary:
	var ids: Array = []
	var ctx: Array = []
	for it in item_list:
		ids = _union(ids, it.ids)
		ctx = _union(ctx, it.get("ctx", []))
	return {"ids": ids, "ctx": ctx}


## The held cards the listener knows firsthand (sorted ids): its own readings, its own
## sightings and vigils (seed_own_sightings), and (seed_wrong_sightings) a sighting of it on a night it knows it spent at home. That
## sighting is knowledge about its teller: "he says he saw me out, and I wasn't".
static func firsthand(by_id: Dictionary, held: Array, listener: Dictionary) -> Array:
	var self_id: String = str(listener.get("id", ""))
	var outings: Dictionary = listener.get("knowledge", {}).get("own_outings", {})
	var out: Array = []
	for id in held:
		var c: Dictionary = by_id[id]
		if c.kind == "report" and str(c.get("source", "")) == self_id:
			out.append(id)
		elif seed_own_sightings and c.kind in ["sighting", "vigil"] and str(c.get("source", "")) == self_id \
				and not c.get("quoted", false) and not c.has("relay_source"):
			out.append(id)
		elif seed_wrong_sightings and c.kind == "sighting" and self_id in c.get("subjects", [c.get("subject", "")]):
			var night: String = str(c.get("night", -1))
			if outings.has(night) and not bool(outings[night]):
				out.append(id)
	out.sort()
	return out


## The keys of the items that seed the core: every item holding a firsthand card. A night
## (or, under a Walker reading, the movement connection) seeds it this way when it holds
## the listener's own Night Watch, Lamplighter or Warden report, or a wrong sighting of it. The
## Hexer's day connection never does: it only re-reads cards that sit elsewhere.
static func seed_keys(item_list: Array, firsthand_ids: Array) -> Array:
	var out: Array = []
	for it in item_list:
		if it.kind != "day" and it.ids.any(func(id): return id in firsthand_ids):
			out.append(it.key)
	return out


const _STATUS_EVENTS: Array = ["demon_death", "execution", "martyr", "martyr_declared", "clear", "omen_hanged"]


## Comparable status snapshot per person for incremental daily core rebuilds
## (Lantern & Michael, Dec 20): deaths, hangings, claims, clears, and proofs.
static func _person_status(run: Dictionary, by_id: Dictionary, held: Array, proved: Dictionary) -> Dictionary:
	var events_by_p: Dictionary = {}
	var claims_by_p: Dictionary = {}
	var people: Array = run.get("people", run.get("others", []))
	for p in people:
		events_by_p[p] = []
		claims_by_p[p] = []
	for e in run.get("view", {}).get("timeline", {}).get("events", []):
		var kind: String = str(e.get("kind", ""))
		if kind not in _STATUS_EVENTS:
			continue
		var day_i: int = int(e.get("at", {}).get("day", e.get("day", -1)))
		var tag: String = "%s:%d" % [kind, day_i]
		var who: Array = []
		for s in e.get("subjects", []):
			var ss: String = str(s)
			if ss != "" and ss not in who:
				who.append(ss)
		var by_p: String = str(e.get("by", ""))
		if by_p != "" and by_p not in who:
			who.append(by_p)
		var cond_p: String = str(e.get("data", {}).get("condemned", ""))
		if cond_p != "" and cond_p not in who:
			who.append(cond_p)
		for p in who:
			if events_by_p.has(p):
				events_by_p[p].append(tag)
	for id in held:
		var c: Dictionary = by_id.get(id, {})
		if c.is_empty():
			continue
		if str(c.get("kind", "")) in ["claim", "secret_claim"]:
			var subj: String = str(c.get("subject", c.get("source", "")))
			if claims_by_p.has(subj):
				var role_s: String = str(c.get("role", c.get("data", {}).get("role", "")))
				if role_s != "" and role_s not in claims_by_p[subj]:
					claims_by_p[subj].append(role_s)
				# A confessed burden keeps its kind in data.secret_kind, with no role
				# (LiveAssessment.activity_card; Codex on #1186).
				var d_c = c.get("data", {})
				var burden_s: String = str(d_c.get("secret_kind", "")) if typeof(d_c) == TYPE_DICTIONARY else ""
				if burden_s != "" and ("burden:" + burden_s) not in claims_by_p[subj]:
					claims_by_p[subj].append("burden:" + burden_s)
	var pub_roles: Dictionary = run.listener.get("knowledge", {}).get("public_roles", {})
	for p in pub_roles:
		var ps: String = str(p)
		var rs: String = str(pub_roles[p])
		if claims_by_p.has(ps) and rs != "" and rs not in claims_by_p[ps]:
			claims_by_p[ps].append(rs)
	var out: Dictionary = {}
	for p in people:
		var evs: Array = events_by_p[p]
		evs.sort()
		var cls: Array = claims_by_p[p]
		cls.sort()
		var b_val: float = float(run.baseline.get(p, 0.5))
		var b_state: String = "cleared" if b_val <= FIXED else ("proven" if b_val >= 1.0 - FIXED else "open")
		var p_state: String = ""
		if proved.has(p):
			var pv: float = float(proved[p])
			p_state = "cleared" if pv <= FIXED else ("proven" if pv >= 1.0 - FIXED else "")
		out[p] = [evs, cls, b_state, p_state]
	return out


## What the judge reads of one held card for this listener, as a fingerprint: the card itself
## (its hearing weight and every other field), its reading doubt (by id) and its reliability (by
## each name judge_key keys it on). Kept per card at a full rebuild (rebuild_known), so a daily
## rebuild re-tests an item whose card the listener now weighs differently, as when a teller
## voices self-doubt about a reading (Codex on #1186).
static func _card_print(by_id: Dictionary, listener: Dictionary, id: String) -> int:
	var c: Dictionary = by_id.get(id, {})
	var rel: Dictionary = listener.get("reading_reliability", {})
	var rels: Array = []
	for name in [c.get("accuracy_origin", ""), Solver.semantic_key(c) if not c.is_empty() else "", c.get("fact_id", ""), id]:
		if str(name) != "":
			rels.append(rel.get(name, null))
	return hash([c, listener.get("reading_doubt", {}).get(id, null), rels])


static func _block_residents(view: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for p in view.get("people", []):
		if typeof(p) != TYPE_DICTIONARY:
			continue
		var home: String = str(p.get("home", ""))
		var pid: String = str(p.get("id", ""))
		if home == "" or pid == "":
			continue
		if not out.has(home):
			out[home] = []
		out[home].append(pid)
	return out


## Everyone a set of cards touches: named people, plus for any card naming nobody beyond
## its own source (e.g. a Surveyor block reading or global count), the residents of the
## block(s) it covers — or everyone if it names no block either (Lantern on #1186, Dec 20).
static func _touched_people(by_id: Dictionary, ids: Array, people: Array, block_residents: Dictionary) -> Array:
	var out: Array = []
	for id in ids:
		var c: Dictionary = by_id.get(id, {})
		if c.is_empty():
			continue
		var names: Array = _names(by_id, [id], people)
		for p in names:
			if p not in out:
				out.append(p)
		var src: String = str(c.get("source", ""))
		var non_src: bool = false
		for p in names:
			if p != src:
				non_src = true
				break
		if non_src:
			continue
		var blocks: Array = []
		var top_block: String = str(c.get("block", ""))
		if top_block != "":
			blocks.append(top_block)
		var d = c.get("data", {})
		if typeof(d) == TYPE_DICTIONARY:
			var db: String = str(d.get("block", ""))
			if db != "" and db not in blocks:
				blocks.append(db)
			var dbs = d.get("blocks", [])
			if typeof(dbs) == TYPE_ARRAY:
				for b in dbs:
					var bs: String = str(b)
					if bs != "" and bs not in blocks:
						blocks.append(bs)
		var covered: bool = false
		for b in blocks:
			if block_residents.has(b):
				covered = true
				for rp in block_residents[b]:
					if rp not in out:
						out.append(rp)
		if not covered:
			return people.duplicate()
	return out


## Which items to test against the seed now: every candidate on a full rebuild (no memory,
## changed seed/firsthand cards, changed cards inside the seed items, or a new day without
## incremental state). On a new day with `incremental_ctx.enabled`, re-tests current core
## members, items with cards gained since the last full rebuild, and items touching someone
## in `incremental_ctx.changed_people` (Lantern & Michael, Dec 20). Same day: only items
## with a newly held card. Always-on connections and seeds are never tested.
## memory: {"day", "seed", "firsthand", "members", "known", optional "rebuild_known" ({card id: _card_print}),
## "rebuild_status", "seed_cards"} or {}. Pass incremental_ctx.prints, the held cards' prints now.
## Returns {"rebuilt": bool, "incremental": bool, "test": [keys], "kept": [keys]}.
static func candidates(item_list: Array, seeds: Array, firsthand_ids: Array, memory: Dictionary, day: int, incremental_ctx: Dictionary = {}) -> Dictionary:
	var ctx_seed_cards: Array = incremental_ctx.get("seed_cards", [])
	var seed_cards_changed: bool = not ctx_seed_cards.is_empty() and memory.has("seed_cards") and memory.get("seed_cards", []) != ctx_seed_cards
	var full_rebuild: bool = memory.is_empty() or memory.get("seed", []) != seeds or memory.get("firsthand", []) != firsthand_ids
	var day_changed: bool = not full_rebuild and int(memory.get("day", -99)) != day
	# Fix 1 (Lantern on #1186, Dec 20): only force a full rebuild for changed seed_cards on a
	# new day so same-day refreshes keep their existing membership unchanged.
	var use_incremental: bool = day_changed and not seed_cards_changed and bool(incremental_ctx.get("enabled", false)) and memory.has("rebuild_known")
	var rebuilt: bool = full_rebuild or day_changed
	var known: Dictionary = memory.get("known", {})
	var r_known: Dictionary = memory.get("rebuild_known", {})
	var changed_people: Dictionary = incremental_ctx.get("changed_people", {})
	var by_id: Dictionary = incremental_ctx.get("by_id", {})
	var people: Array = incremental_ctx.get("people", [])
	var block_residents: Dictionary = incremental_ctx.get("block_residents", {})
	var before: Array = memory.get("members", [])
	var test: Array = []
	var kept: Array = []
	for it in item_list:
		if it.kind in ALWAYS_ON or it.key in seeds:
			continue
		if full_rebuild or (day_changed and not use_incremental):
			test.append(it.key)
		elif use_incremental:
			# Fix 3 (Lantern on #1186, Dec 20): always re-test current core members daily.
			if it.key in before:
				test.append(it.key)
				continue
			# A Sexton's claim or toll weighs more each day it goes untold from day 4
			# (RoleConstraints.sexton_silence_factors), with no card changing: re-tested daily
			# (Codex on #1186).
			if _union(it.ids, it.get("ctx", [])).any(func(id): return str(by_id.get(id, {}).get("role", "")) == "sexton"):
				test.append(it.key)
				continue
			# New in its context counts too: a confession, bond or home card can change how the
			# item meets the seed without touching its own cards (Codex on #1186).
			# New or reweighed: a card held since the last full rebuild whose judge inputs changed
			# counts too (_card_print; Codex on #1186). An old memory without prints re-tests.
			var prints: Dictionary = incremental_ctx.get("prints", {})
			var is_new: bool = _union(it.ids, it.get("ctx", [])).any(func(id): return not r_known.has(id) or (prints.has(id) and r_known[id] != prints[id]))
			var touches_changed: bool = false
			if not is_new and not changed_people.is_empty():
				for p in _touched_people(by_id, _union(it.ids, it.get("ctx", [])), people, block_residents):
					if changed_people.has(p):
						touches_changed = true
						break
			if is_new or touches_changed:
				test.append(it.key)
		elif it.key in before:
			kept.append(it.key)
		elif it.ids.any(func(id): return not known.has(id)):
			test.append(it.key)
	return {"rebuilt": rebuilt, "incremental": use_incremental, "test": test, "kept": kept}


## The core's members after a round of tests (item order), and the memory to keep.
## tested: {key: interaction with the seed}. kept: members that stay untested.
## The joining bar for a listener of this Insight (0 dull .. 1 sharp; 0.5 when it has none).
static func join_bar(listener: Dictionary) -> float:
	return lerpf(CORE_JOIN_DULL, CORE_JOIN_SHARP, clampf(float(listener.get("insight", 0.5)), 0.0, 1.0))


static func membership(item_list: Array, kept: Array, tested: Dictionary, threshold: float) -> Array:
	var out: Array = []
	for it in item_list:
		if it.key in kept or float(tested.get(it.key, -1.0)) >= threshold:
			out.append(it.key)
	return out


static func core_memory(day: int, seeds: Array, firsthand_ids: Array, members: Array, held: Array, rebuild_known: Dictionary = {}, rebuild_status: Dictionary = {}, seed_cards: Array = []) -> Dictionary:
	var known: Dictionary = {}
	for id in held:
		known[id] = true
	var out: Dictionary = {"day": day, "seed": seeds.duplicate(), "firsthand": firsthand_ids.duplicate(), "members": members.duplicate(), "known": known}
	if not rebuild_known.is_empty():
		out["rebuild_known"] = rebuild_known.duplicate()
	if not rebuild_status.is_empty():
		out["rebuild_status"] = rebuild_status.duplicate(true)
	if not seed_cards.is_empty():
		out["seed_cards"] = seed_cards.duplicate(true)
	return out


static func _core_lean_for(run: Dictionary, by_key: Dictionary, values: Dictionary, seeds: Array, members: Array) -> Dictionary:
	var keys: Array = seeds + members
	var all: Dictionary = pool(keys.map(func(k): return by_key[k]))
	var out: Dictionary = {"cards": all.ids.size(), "lean": {}, "impossible": false}
	if keys.size() < 2:
		return out
	var together: Dictionary = set_value(run, all.ids, all.ctx)
	if together.impossible:
		out.impossible = true
		return out
	for p in run.others:
		var beyond: float = float(together.lean[p])
		for k in keys:
			beyond -= float(values[k].lean.get(p, 0.0))
		if not is_zero_approx(beyond):
			out.lean[p] = beyond
	return out


static func _no_core(seeds: Array, firsthand_ids: Array) -> Dictionary:
	return {"seed": seeds, "firsthand": firsthand_ids, "members": [], "tested": {}, "clash": [], "lean": {}, "proved": {},
		"cards": 0, "rebuilt": true, "impossible": false}


## The listener's core on this refresh (see the header).
## values: {item key: value(run, item)}. core_state: {"day": int, "core": memory} or {}.
## Returns {"seed", "firsthand", "members": [keys], "tested": {key: interaction},
## "clash": [keys no world allows beside the seed], "lean": {id: log-odds the core adds},
## "proved": {id: chance}, "cards": int, "rebuilt": bool, "impossible": bool, "memory"}.
static func core(run: Dictionary, by_id: Dictionary, item_list: Array, values: Dictionary, held: Array, core_state: Dictionary) -> Dictionary:
	var day: int = int(core_state.get("day", -1))
	var memory: Dictionary = core_state.get("core", {})
	var first: Array = firsthand(by_id, held, run.listener)
	var seeds: Array = seed_keys(item_list, first)
	var out: Dictionary = _no_core(seeds, first)
	out["memory"] = core_memory(day, seeds, first, [], held)
	if seeds.is_empty():
		return out
	var by_key: Dictionary = {}
	for it in item_list:
		by_key[it.key] = it
	# What the firsthand cards prove by themselves stays proved.
	var own: Dictionary = lean(run, first)
	if not own.impossible:
		for p in run.others:
			var settled: bool = run.baseline[p] <= FIXED or run.baseline[p] >= 1.0 - FIXED
			if not settled and (own.chance[p] <= FIXED or own.chance[p] >= 1.0 - FIXED):
				out.proved[p] = own.chance[p]
	var seed_set: Dictionary = pool(seeds.map(func(k): return by_key[k]))
	var seed_value: Dictionary = set_value(run, seed_set.ids, seed_set.ctx)
	if seed_value.impossible:
		# Its own knowledge doesn't fit together: nothing can be weighed against it.
		out.impossible = true
		return out
	var seed_ids_sorted: Array = seed_set.ids.duplicate()
	seed_ids_sorted.sort()
	var seed_ctx_sorted: Array = seed_set.ctx.duplicate()
	seed_ctx_sorted.sort()
	# The seed is compared by its cards, not by how each is weighed: a seed card the listener comes
	# to weigh differently (a Night Watch report in its own night, newly doubted) doesn't force a
	# full rebuild. Accepted as an approximation, with 0 differences measured in core_verify
	# (Michael, Dec 21, on #1186; Codex raised it), as his "no forced full rebuild" call.
	var seed_cards: Array = [seed_ids_sorted, seed_ctx_sorted]
	var cur_status: Dictionary = _person_status(run, by_id, held, out.proved)
	var cur_prints: Dictionary = {}
	for id in held:
		cur_prints[id] = _card_print(by_id, run.listener, str(id))
	var prev_status: Dictionary = memory.get("rebuild_status", {})
	var changed_people: Dictionary = {}
	if not prev_status.is_empty():
		for p in cur_status:
			if not prev_status.has(p) or cur_status[p] != prev_status[p]:
				changed_people[p] = true
	var plan: Dictionary = candidates(item_list, seeds, first, memory, day, {
		"enabled": incremental_daily_core,
		"by_id": by_id,
		"people": run.get("people", run.get("others", [])),
		"changed_people": changed_people,
		"block_residents": _block_residents(run.get("view", {})),
		"seed_cards": seed_cards,
		"prints": cur_prints,
	})
	out.rebuilt = plan.rebuilt
	for key in plan.test:
		var it: Dictionary = by_key[key]
		var joint: Dictionary = set_value(run, _union(seed_set.ids, it.ids), _union(seed_set.ctx, it.ctx))
		if joint.impossible or values[key].impossible:
			out.clash.append(key)
			continue
		var most := 0.0
		for p in run.others:
			most = maxf(most, absf(float(joint.lean[p]) - float(seed_value.lean[p]) - float(values[key].lean.get(p, 0.0))))
		out.tested[key] = most
	var bar: float = join_bar(run.listener)
	out.members = membership(item_list, plan.kept, out.tested, bar)
	var is_full_rebuild: bool = bool(plan.rebuilt) and not bool(plan.get("incremental", false))
	var save_r_known: Dictionary = {}
	var save_r_status: Dictionary = {}
	var save_seed_cards: Array = []
	if is_full_rebuild:
		save_r_known = cur_prints.duplicate()
		save_r_status = cur_status
		save_seed_cards = seed_cards
	else:
		save_r_known = memory.get("rebuild_known", {})
		save_r_status = memory.get("rebuild_status", {})
		save_seed_cards = memory.get("seed_cards", [])
		if save_r_known.is_empty():
			save_r_known = cur_prints.duplicate()
		if save_r_status.is_empty():
			save_r_status = cur_status
		if save_seed_cards.is_empty():
			save_seed_cards = seed_cards
	out.memory = core_memory(day, seeds, first, out.members, held, save_r_known, save_r_status, save_seed_cards)
	var solved: Dictionary = _core_lean_for(run, by_key, values, seeds, out.members)
	out.cards = solved.cards
	if solved.impossible:
		out.impossible = true
		return out
	out.lean = solved.lean
	if core_verify and bool(plan.get("incremental", false)):
		var ref_tested: Dictionary = {}
		var cand_count: int = 0
		for it in item_list:
			if it.kind in ALWAYS_ON or it.key in seeds:
				continue
			cand_count += 1
			if out.tested.has(it.key):
				ref_tested[it.key] = out.tested[it.key]
				continue
			var r_joint: Dictionary = set_value(run, _union(seed_set.ids, it.ids), _union(seed_set.ctx, it.ctx))
			if r_joint.impossible or values[it.key].impossible:
				continue
			var r_most := 0.0
			for p in run.others:
				r_most = maxf(r_most, absf(float(r_joint.lean[p]) - float(seed_value.lean[p]) - float(values[it.key].lean.get(p, 0.0))))
			ref_tested[it.key] = r_most
		var ref_members: Array = membership(item_list, [], ref_tested, bar)
		var ref_solved: Dictionary = _core_lean_for(run, by_key, values, seeds, ref_members)
		var max_d: float = 0.0
		for p in run.others:
			max_d = maxf(max_d, absf(float(out.lean.get(p, 0.0)) - float(ref_solved.lean.get(p, 0.0))))
		core_verify_stats.checked = int(core_verify_stats.checked) + 1
		core_verify_stats.retested_items = int(core_verify_stats.retested_items) + plan.test.size()
		core_verify_stats.total_candidates = int(core_verify_stats.total_candidates) + cand_count
		var members_differ: bool = out.members != ref_members
		if members_differ:
			core_verify_stats.member_diffs = int(core_verify_stats.member_diffs) + 1
		if max_d > 1e-9:
			core_verify_stats.lean_diffs = int(core_verify_stats.lean_diffs) + 1
		if max_d > float(core_verify_stats.max_lean_diff):
			core_verify_stats.max_lean_diff = max_d
		if (members_differ or max_d > 1e-9) and core_verify_stats.diffs.size() < 50:
			var added: Array = out.members.filter(func(k): return k not in ref_members)
			var dropped: Array = ref_members.filter(func(k): return k not in out.members)
			core_verify_stats.diffs.append({
				"listener": str(run.listener.get("id", "")),
				"day": day,
				"added": added,
				"dropped": dropped,
				"max_lean_diff": max_d,
				"changed_people": changed_people.keys(),
			})
	return out


## An item's value: {"lean": {id: log-odds}, "impossible": bool}.
static func value(run: Dictionary, item: Dictionary) -> Dictionary:
	var ids: Array = item.ids
	var outside: Array = item.get("ctx", []).filter(func(c): return c not in ids)
	var full: Array = _union(ids, outside)
	var a: Dictionary
	var b: Dictionary
	if item.kind == "day":
		# What the Hexer factor adds on the day cards: the same set with it on and off.
		a = lean(run, full, true)
		b = lean(run, full, false)
	else:
		a = lean(run, full)
		b = lean(run, outside)
	if a.impossible or b.impossible:
		return {"lean": {}, "impossible": true}
	var out: Dictionary = {}
	for p in run.others:
		var moved: float = float(a.lean.get(p, 0.0)) - float(b.lean.get(p, 0.0))
		if not is_zero_approx(moved):
			out[p] = moved
	return {"lean": out, "impossible": false}


## Attention (Michael, Dec 15: acting layer and attention): how much of an item's lean the
## listener counts, ATTENTION_FLOOR + (1 - floor) * exp(-age * decay), age the days since its
## newest card was learned or brought up again (Recency's card_refresh: a presentation, or a
## nomination's or accusation's stated reasons), decay from ATTENTION_DECAY_DULL at Insight 0 to
## ATTENTION_DECAY_SHARP at Insight 1. An item holding one of the listener's own readings counts
## in full; so does the core (it isn't an item). 1 with no recency (a listener built without a
## game, e.g. a fixture) or with the acting layer off.
static func attention(listener: Dictionary, by_id: Dictionary, it: Dictionary) -> float:
	if not acting_layer:
		return 1.0
	var rec: Dictionary = listener.get("recency", {})
	if rec.is_empty():
		return 1.0
	var own: Array = listener.get("knowledge", {}).get("own_reports", [])
	var today: int = int(rec.get("today", 0))
	var refresh: Dictionary = rec.get("card_refresh", {})
	var insight: float = clampf(float(listener.get("insight", 0.5)), 0.0, 1.0)
	var k: float = lerpf(ATTENTION_DECAY_DULL, ATTENTION_DECAY_SHARP, insight)
	var best_age: int = 1 << 30
	for id in it.get("ids", []):
		if id in own:
			return 1.0
		var c: Dictionary = by_id.get(id, {})
		var learned: int = Recency._day(c.get("learned_at", null), Recency._day(c.get("observed_at", null), today))
		var refreshed: int = int(refresh.get(str(id), -1))
		best_age = mini(best_age, maxi(0, today - maxi(learned, refreshed)))
	if best_age >= 1 << 29:
		return 1.0
	return ATTENTION_FLOOR + (1.0 - ATTENTION_FLOOR) * exp(-float(best_age) * k)


## The lift (Michael, Dec 16: lift by badge, nominations graded, no lift for an ungraded
## citation): per card id, the fraction of its own value a stored case puts outside the acting
## squash. A case's badge (its lift_cat, the Test juror's category: CaseLift) gives its cards a
## share L of their value (LIFT_LEVELS; none or contradicts: ACT_SQUASH, no lift), as the
## fraction (L - squash) / (1 - squash), fading by CASE_FADE a day since the case was stored.
## Overlapping cases take the largest. No presenter trust. A citation with no graded case (a
## meeting accusation, a relay) only refreshes attention. {} when nothing lifts.
static func lift_shares(core_state: Dictionary) -> Dictionary:
	if not acting_layer or ACT_SQUASH >= 1.0:
		return {}
	var day: int = int(core_state.get("day", -1))
	var out: Dictionary = {}
	for cs in core_state.get("cases", []):
		var l: float = float(LIFT_LEVELS.get(str(cs.get("lift_cat", "")), ACT_SQUASH))
		if l <= ACT_SQUASH:
			continue
		var f: float = pow(CASE_FADE, maxi(0, day - int(cs.get("day", day))))
		var e: float = (l - ACT_SQUASH) / (1.0 - ACT_SQUASH) * f
		for id in cs.get("cards", []):
			out[str(id)] = maxf(float(out.get(str(id), 0.0)), e)
	return out


## The acting squash (Michael, Dec 15: "loosen the perfect solver math"): what the listener
## acts on, pulled toward its own prior in log-odds, prior + ACT_SQUASH * (judge - prior - lifted)
## + lifted, where lifted is the stored cases' push and the lifted share of their cards' items,
## so a lifted case counts at its badge's share. Proved and settled people keep the judge's
## value. The result no longer sums to the evil count. The judge's own value is kept as
## judge_posterior.
static func act_squash(others: Array, prior: Dictionary, settled: Dictionary, proved: Dictionary, lifted: Dictionary) -> Dictionary:
	if not acting_layer:
		return {"posterior": settled.posterior, "shift": settled.shift, "judge_posterior": settled.posterior}
	var post: Dictionary = settled.posterior.duplicate()
	for p in others:
		var v: float = float(post.get(p, 0.5))
		if proved.has(p) or v <= FIXED or v >= 1.0 - FIXED:
			continue
		var lp: float = logit(float(prior.get(p, v)))
		var c: float = float(lifted.get(p, 0.0))
		post[p] = chance(lp + ACT_SQUASH * (logit(v) - lp - c) + c)
	return {"posterior": post, "shift": settled.shift, "judge_posterior": settled.posterior}


## The player's word, from answering the listener's questions (docs/design/npc_questions.md;
## Michael, Dec 16): each answer's push, in log-odds, on the acting value only, after the squash.
## core_state.words is {person: {"push": signed log-odds at full credibility, "day": int}}; the
## push counts at the listener's credibility in the player (presenter_trust) and fades by CASE_FADE
## a day, as a stored case does. The judge's value is untouched: a word is never a witness. Proved
## and settled people keep their value. No words, or no acting layer, changes nothing.
static func words_push(others: Array, settled: Dictionary, proved: Dictionary, listener: Dictionary, core_state: Dictionary) -> Dictionary:
	var words: Dictionary = core_state.get("words", {})
	if words.is_empty() or not acting_layer:
		return settled
	var day: int = int(core_state.get("day", -1))
	var trust: float = presenter_trust(listener, "player")
	var post: Dictionary = settled.posterior.duplicate()
	for p in others:
		if not words.has(p):
			continue
		var v: float = float(post.get(p, 0.5))
		if proved.has(p) or v <= FIXED or v >= 1.0 - FIXED:
			continue
		var wd: Dictionary = words[p]
		var push: float = float(wd.get("push", 0.0)) * trust * pow(CASE_FADE, maxi(0, day - int(wd.get("day", day))))
		if absf(push) < 0.001:
			continue
		post[p] = chance(logit(v) + push)
	var out: Dictionary = settled.duplicate()
	out["posterior"] = post
	return out


## One belief refresh under connections: everyone's chance of being evil from the cards in
## `held` (ids, the listener's held cards with the ones it rejects from its own knowledge
## already taken out). `listener` is the evaluator's listener (Jury._eval_listener) with no
## challenges applied.
## core_state: {"day": int, "core": the core's memory from this listener's last refresh,
## "cases": the stored cases (see case_plan)} (the listener's `connections`), or {} to
## build the core afresh with no stored case. With stored cases the listener also needs
## `trust` (and `player_credibility` if it has one): a case weighs what its presenter does.
## Returns {"prior", "baseline", "posterior": {id: chance}, "shift": log-odds, "row",
## "impossible": bool, "items": [{"key", "kind", "cards", "ctx", "lean": {id: log-odds}}],
## "core": see core() (without its memory), "core_memory": what to keep for the next
## refresh, "cases": see cases(), "judgements": int}.
static func refresh(view: Dictionary, case_data: Dictionary, listener: Dictionary, held: Array, core_state: Dictionary = {}) -> Dictionary:
	# Profiling (opt-in, workshop/profiler.gd): one span for the model, one for each part.
	var span: int = Profiler.open("connections")
	var kept_before: int = int(cache_stats.hits)
	var part: int = Profiler.open("baseline")
	var run: Dictionary = begin(view, case_data, listener)
	Profiler.close(part)
	var others: Array = run.others
	var baseline: Dictionary = run.baseline
	if others.is_empty() or run.impossible:
		Profiler.count("connections_judgements", int(run.judgements))
		Profiler.count("connections_kept", int(cache_stats.hits) - kept_before)
		Profiler.close(span)
		return {"prior": run.prior, "baseline": baseline, "posterior": run.prior.duplicate(), "shift": 0.0, "row": run.row,
			"impossible": run.impossible, "items": [], "core": _no_core([], []), "core_memory": core_state.get("core", {}),
			"cases": {"lean": {}, "entries": [], "floors": [], "challenged": challenged_ids(core_state.get("cases", []))}, "judgements": run.judgements}
	var by_id: Dictionary = {}
	for c in view.cards:
		by_id[c.id] = c
	var ids: Array = held.filter(func(id): return by_id.has(id))
	ids.sort()
	var total: Dictionary = {}
	for p in others:
		total[p] = 0.0
	var entries: Array = []
	var item_list: Array = items(by_id, ids, run.people, run.row, Maniac.possible(run.view), records_presented(by_id, core_state.get("cases", [])))
	var values: Dictionary = {}
	part = Profiler.open("items")
	run["section"] = "items"
	# Premise centring, option B: an item made only of cards presented cases brought counts
	# in full on those cases' targets and at PREMISE_BYSTANDER_SHARE on everyone else.
	# `values` keeps the raw value: the core and the stored cases subtract it from joint
	# judgements, and a centred value there would turn the suppressed part into a false
	# interaction that the core (in full) or a case would add back (Codex on #246).
	var brought: Dictionary = core_state.get("brought", {}) if premise_centring else {}
	# The lift (Michael, Dec 16): per card, the share a stored case's badge puts outside the
	# acting squash; `lifted` gathers each person's lifted lean for act_squash.
	var lift: Dictionary = lift_shares(core_state)
	var lifted: Dictionary = {}
	for it in item_list:
		var v: Dictionary = value(run, it)
		values[it.key] = v
		if not brought.is_empty() and not v.impossible and not it.ids.is_empty() and it.ids.all(func(id): return brought.has(id)):
			var aimed: Array = []
			for id in it.ids:
				for t in brought[id]:
					if t not in aimed:
						aimed.append(t)
			var centred: Dictionary = {}
			for p in v.lean:
				centred[p] = float(v.lean[p]) * (1.0 if p in aimed else PREMISE_SHARE)
			v = {"lean": centred, "impossible": false}
		# Attention (Michael, Dec 15): an item counts by how fresh its cards are in the listener's mind.
		var att: float = attention(listener, by_id, it)
		if att < 1.0 and not v.impossible:
			var scaled: Dictionary = {}
			for p in v.lean:
				scaled[p] = float(v.lean[p]) * att
			v = {"lean": scaled, "impossible": false}
		var entry: Dictionary = {"key": it.key, "kind": it.kind, "cards": it.ids, "ctx": it.ctx, "lean": v.lean, "attention": att}
		if v.impossible:
			entry["impossible"] = true
		for p in v.lean:
			total[p] += float(v.lean[p])
		# A stored case's badge lifts its cards' items out of the squash (Michael, Dec 16). A card
		# brought up again with no graded case behind it only refreshed attention, above (Quill,
		# Dec 16, scenario 8: an exemption for every citation put Negligible cases at full strength).
		if not lift.is_empty() and not v.impossible:
			var lift_share: float = 0.0
			for id in it.ids:
				lift_share = maxf(lift_share, float(lift.get(str(id), 0.0)))
			entry["lift"] = lift_share  # the fraction of this item's value outside the squash
			if lift_share > 0.0:
				for p in v.lean:
					lifted[p] = float(lifted.get(p, 0.0)) + lift_share * float(v.lean[p])
		entries.append(entry)
	Profiler.close(part)
	# The core: what the listener's own knowledge and the cards tied to it say together,
	# beyond their own values.
	run["by_id"] = by_id   # merged sets read a "holds a Burden" word by its cards (outside_of)
	part = Profiler.open("core")
	run["section"] = "core"
	var own: Dictionary = core(run, by_id, item_list, values, ids, core_state)
	Profiler.close(part)
	var memory: Dictionary = own.memory
	own.erase("memory")
	for p in own.lean:
		total[p] += float(own.lean[p])
	# Stored cases: what each says together beyond its cards' own values, at its weight.
	part = Profiler.open("cases")
	run["section"] = "cases"
	var told: Dictionary = cases(run, item_list, values, own, core_state.get("cases", []), int(core_state.get("day", -1)))
	Profiler.close(part)
	for p in told.lean:
		total[p] += float(told.lean[p])
	var held_back: Dictionary = withheld(listener, int(core_state.get("day", -1)), others)
	for p in held_back.lean:
		total[p] += float(held_back.lean[p])
	var passed_over: Dictionary = spared(listener, others)
	for p in passed_over.lean:
		total[p] += float(passed_over.lean[p])
	var settled: Dictionary = combine(others, baseline, total, own.proved)
	# The acting layer (Michael, Dec 15): what the listener acts on is the judge's value squashed
	# toward its prior, except the stored cases' own push and what their badges lift, in full.
	for p in told.lean:
		lifted[p] = float(lifted.get(p, 0.0)) + float(told.lean[p])
	settled = act_squash(others, run.prior, settled, own.proved, lifted)
	settled = words_push(others, settled, own.proved, listener, core_state)
	Profiler.count("connections_judgements", int(run.judgements))
	Profiler.count("connections_kept", int(cache_stats.hits) - kept_before)
	Profiler.close(span)
	var today: Dictionary = settled.posterior
	var exp: Dictionary = {}
	if (not exp_modes.is_empty() or exp_live != "") and core_state.has("day"):
		own["memory"] = memory
		run["case_data"] = case_data
		run["held"] = held
		if exp_keep_args:
			exp_args[str(listener.get("id", ""))] = {"view": view, "case_data": case_data, "listener": listener.duplicate(false), "held": held.duplicate(), "core_state": core_state.duplicate(true), "today": today}
		exp = _exp_all(run, by_id, item_list, values, core_state, own, ids, lift, [held_back, passed_over])
		own.erase("memory")
		if exp_live != "" and exp[exp_live].has("result"):
			var whole: Dictionary = exp[exp_live].result
			whole["exp"] = exp
			return whole
		if exp_live != "":
			# judge_posterior stays as today's: only the reasons read it, against today's value without a clue, and a style's own shift would pass for the clue's.
			settled = {"posterior": exp[exp_live].posterior, "shift": settled.shift, "judge_posterior": settled.judge_posterior}
	return {"exp": exp, "today": today, "prior": run.prior, "baseline": baseline, "posterior": settled.posterior, "shift": settled.shift, "row": run.row, "impossible": false,
		"items": entries, "core": own, "core_memory": memory, "cases": told, "withheld": held_back, "spared": passed_over, "judgements": run.judgements,
		"judge_posterior": settled.judge_posterior}


## Leave-one-out posterior for ReasonAttribution._connections_drop: holds the listener's
## existing core membership fixed (updating firsthand proofs and `together` without `cid`,
## dropping the core when no seed remains, and keeping a seed's rest as a member if `cid`
## was its only firsthand card). Reuses unchanged items, baseline, core (when untouched),
## and unaffected stored cases. Never touches `core_memory` or `Connections.refresh`.
static func drop_card_posterior(view: Dictionary, case_data: Dictionary, listener: Dictionary, held: Array, core_state: Dictionary, full_result: Dictionary, cid: String, shared_memo: Dictionary = {}) -> Dictionary:
	var core_res: Dictionary = full_result.get("core", {})
	if full_result.is_empty() or bool(full_result.get("impossible", false)) or not full_result.has("posterior") \
			or not full_result.has("baseline") or bool(core_res.get("impossible", false)) or not core_res.has("firsthand"):
		var wo: Dictionary = refresh(view, case_data, listener, held.filter(func(id): return id != cid), core_state)
		return wo.get("judge_posterior", wo.get("posterior", {}))
	var settled_post: Dictionary = _drop_card_fixed_core(view, case_data, listener, held, core_state, full_result, cid, shared_memo, false)
	if cache_verify:
		var prev_cache: bool = cache_enabled
		var prev_verify: bool = cache_verify
		var prev_capture: bool = capture
		var prev_stats: Dictionary = cache_stats.duplicate()
		cache_enabled = false
		cache_verify = false
		capture = false
		var ref_post: Dictionary = _drop_card_fixed_core(view, case_data, listener, held, core_state, full_result, cid, {}, true)
		cache_enabled = prev_cache
		cache_verify = prev_verify
		capture = prev_capture
		cache_stats = prev_stats
		var diff: bool = settled_post.size() != ref_post.size()
		if not diff:
			for p in settled_post:
				if not ref_post.has(p) or absf(float(settled_post[p]) - float(ref_post[p])) > 1e-12:
					diff = true
					break
		if diff:
			cache_stats.wrong += 1
			push_warning("Connections.drop_card_posterior differs from fixed-membership reference (%s)" % cid)
	return settled_post


static func _drop_card_fixed_core(view: Dictionary, case_data: Dictionary, listener: Dictionary, held: Array, core_state: Dictionary, full_result: Dictionary, cid: String, shared_memo: Dictionary, verify_fresh: bool) -> Dictionary:
	var people: Array = Solver.person_ids(view)
	var self_id: String = str(listener.get("id", ""))
	var others: Array = people.filter(func(p): return p != self_id)
	if others.is_empty():
		return full_result.get("posterior", {}).duplicate()
	var run: Dictionary
	if verify_fresh:
		run = begin(view, case_data, listener)
		if run.impossible:
			return full_result.get("prior", {}).duplicate()
	else:
		var bare: Dictionary = shared_memo.get("_bare", {})
		if bare.is_empty():
			bare = template(case_data, others[0])
			shared_memo["_bare"] = bare
		var key_ctx: Dictionary = shared_memo.get("_key_ctx", {})
		if key_ctx.is_empty():
			key_ctx = _prepare_key_ctx(view, bare, listener)
			shared_memo["_key_ctx"] = key_ctx
		run = {
			"view": view,
			"listener": listener,
			"people": people,
			"others": others,
			"memo": shared_memo,
			"judgements": 0,
			"prior": full_result.get("prior", {}),
			"baseline": full_result.get("baseline", {}),
			"impossible": false,
			"row": str(full_result.get("row", row(view))),
			"bare": bare,
			"key_ctx": key_ctx,
		}
	var by_id: Dictionary = {}
	for c in view.cards:
		by_id[c.id] = c
	var ids_wo: Array = held.filter(func(id): return id != cid and by_id.has(id))
	run["by_id"] = by_id
	ids_wo.sort()
	var item_list_wo: Array = items(by_id, ids_wo, people, run.row, Maniac.possible(run.view), records_presented(by_id, core_state.get("cases", [])))
	var old_items: Array = full_result.get("items", [])
	var old_by_key: Dictionary = {}
	for it in old_items:
		old_by_key[str(it.get("key", ""))] = it
	var new_by_key: Dictionary = {}
	for it in item_list_wo:
		new_by_key[str(it.key)] = it
	var same_item := func(it_new: Dictionary, it_old: Dictionary) -> bool:
		return str(it_old.get("kind", "")) == str(it_new.kind) and it_old.get("cards", []) == it_new.ids and it_old.get("ctx", []) == it_new.ctx

	var total: Dictionary = {}
	for p in others:
		total[p] = 0.0
	var brought: Dictionary = core_state.get("brought", {}) if premise_centring else {}
	var values_wo: Dictionary = {}
	var brought_deferred: Array = []
	# Reasons are measured on the judge's scale (against the refresh's judge_posterior), with the
	# attention refresh applied to each item, so a card's share of a reason is measured like with
	# like and the reason thresholds keep their meaning; the squash only sets how far an NPC acts.
	run["section"] = "items"
	for it in item_list_wo:
		var nk: String = str(it.key)
		if not verify_fresh and old_by_key.has(nk) and same_item.call(it, old_by_key[nk]):
			var old_entry: Dictionary = old_by_key[nk]
			var old_lean: Dictionary = old_entry.get("lean", {})
			for p in old_lean:
				total[p] += float(old_lean[p])
			if brought.is_empty() or it.ids.is_empty() or not it.ids.all(func(id): return brought.has(id)):
				# The entry's lean is scaled by attention; the core and the cases subtract the raw value.
				var raw: Dictionary = old_lean
				var old_att: float = float(old_entry.get("attention", 1.0))
				if old_att < 1.0 and old_att > 0.0:
					raw = {}
					for p in old_lean:
						raw[p] = float(old_lean[p]) / old_att
				values_wo[nk] = {"lean": raw, "impossible": bool(old_entry.get("impossible", false))}
			else:
				brought_deferred.append(it)
		else:
			var v: Dictionary = value(run, it)
			values_wo[nk] = v
			var lean_used: Dictionary = v.lean
			if not brought.is_empty() and not v.impossible and not it.ids.is_empty() and it.ids.all(func(id): return brought.has(id)):
				var aimed: Array = []
				for id in it.ids:
					for t in brought[id]:
						if t not in aimed:
							aimed.append(t)
				var centred: Dictionary = {}
				for p in lean_used:
					centred[p] = float(lean_used[p]) * (1.0 if p in aimed else PREMISE_SHARE)
				lean_used = centred
			var att: float = attention(listener, by_id, it)
			if att < 1.0 and not v.impossible:
				var scaled: Dictionary = {}
				for p in lean_used:
					scaled[p] = float(lean_used[p]) * att
				lean_used = scaled
			for p in lean_used:
				total[p] += float(lean_used[p])

	# Fixed-membership core: recompute firsthand proofs and seeds; drop core if no seed
	# remains; keep rest of a former seed as an ordinary member if cid was its only firsthand card.
	var core_res: Dictionary = full_result.get("core", {})
	var first_wo: Array = firsthand(by_id, ids_wo, listener)
	var seeds_wo: Array = seed_keys(item_list_wo, first_wo)
	var core_wo: Dictionary
	var core_reused: bool = false
	if seeds_wo.is_empty():
		core_wo = _no_core(seeds_wo, first_wo)
	else:
		var keep_set: Dictionary = {}
		for k in core_res.get("seed", []):
			var ks: String = str(k)
			if new_by_key.has(ks) and str(new_by_key[ks].kind) not in ALWAYS_ON and ks not in seeds_wo:
				keep_set[ks] = true
		for k in core_res.get("members", []):
			var ks: String = str(k)
			if new_by_key.has(ks) and str(new_by_key[ks].kind) not in ALWAYS_ON and ks not in seeds_wo:
				keep_set[ks] = true
		var members_wo: Array = []
		for it in item_list_wo:
			if keep_set.has(str(it.key)):
				members_wo.append(str(it.key))
		var core_keys_wo: Array = seeds_wo + members_wo
		var can_reuse_core: bool = not verify_fresh and first_wo == core_res.get("firsthand", []) \
			and seeds_wo == core_res.get("seed", []) and members_wo == core_res.get("members", [])
		if can_reuse_core:
			for k in core_keys_wo:
				if not old_by_key.has(k) or not same_item.call(new_by_key[k], old_by_key[k]):
					can_reuse_core = false
					break
		if can_reuse_core:
			core_wo = core_res
			core_reused = true
		else:
			run["section"] = "core"
			for bit in brought_deferred:
				var bkey: String = str(bit.key)
				if bkey in core_keys_wo and not values_wo.has(bkey):
					values_wo[bkey] = value(run, bit)
			core_wo = _no_core(seeds_wo, first_wo)
			core_wo["members"] = members_wo
			core_wo["rebuilt"] = false
			if not verify_fresh and first_wo == core_res.get("firsthand", []):
				core_wo.proved = core_res.get("proved", {}).duplicate()
			else:
				var own_wo: Dictionary = lean(run, first_wo)
				if not own_wo.impossible:
					for p in others:
						var settled: bool = run.baseline[p] <= FIXED or run.baseline[p] >= 1.0 - FIXED
						if not settled and (own_wo.chance[p] <= FIXED or own_wo.chance[p] >= 1.0 - FIXED):
							core_wo.proved[p] = own_wo.chance[p]
			var seed_same: bool = not verify_fresh and seeds_wo == core_res.get("seed", [])
			if seed_same:
				for sk in seeds_wo:
					if not old_by_key.has(sk) or not same_item.call(new_by_key[sk], old_by_key[sk]):
						seed_same = false
						break
			var seed_impossible: bool = false
			if not seed_same:
				var seed_set_wo: Dictionary = pool(seeds_wo.map(func(k): return new_by_key[k]))
				var seed_value_wo: Dictionary = set_value(run, seed_set_wo.ids, seed_set_wo.ctx)
				seed_impossible = bool(seed_value_wo.impossible)
			if seed_impossible:
				core_wo.impossible = true
			else:
				var all_wo: Dictionary = pool(core_keys_wo.map(func(k): return new_by_key[k]))
				core_wo.cards = all_wo.ids.size()
				if core_keys_wo.size() >= 2:
					var together_wo: Dictionary = set_value(run, all_wo.ids, all_wo.ctx)
					if together_wo.impossible:
						core_wo.impossible = true
					else:
						for p in others:
							var beyond: float = float(together_wo.lean.get(p, 0.0))
							for k in core_keys_wo:
								beyond -= float(values_wo[k].lean.get(p, 0.0))
							if not is_zero_approx(beyond):
								core_wo.lean[p] = beyond
	var core_lean: Dictionary = core_wo.get("lean", {})
	for p in core_lean:
		total[p] += float(core_lean[p])

	# Stored cases: reuse when core and all case-touching items/challenges are untouched.
	var case_list: Array = core_state.get("cases", [])
	var cases_lean: Dictionary = {}
	if not case_list.is_empty():
		var can_reuse_cases: bool = core_reused and not verify_fresh and full_result.has("cases")
		var case_cards: Dictionary = {}
		if can_reuse_cases:
			for cs in case_list:
				if cid in cs.get("cards", []) or cs.get("challenges", {}).has(cid):
					can_reuse_cases = false
					break
				for ccid in cs.get("cards", []):
					case_cards[str(ccid)] = true
		if can_reuse_cases and not case_cards.is_empty():
			for it_old in old_items:
				if str(it_old.get("kind", "")) in ALWAYS_ON:
					continue
				var touches_case: bool = false
				for ic in it_old.get("cards", []):
					if case_cards.has(str(ic)):
						touches_case = true
						break
				if touches_case:
					var ok_k: String = str(it_old.get("key", ""))
					if not new_by_key.has(ok_k) or not same_item.call(new_by_key[ok_k], it_old):
						can_reuse_cases = false
						break
		if can_reuse_cases:
			cases_lean = full_result.cases.get("lean", {})
		else:
			for bit in brought_deferred:
				var bkey2: String = str(bit.key)
				if not values_wo.has(bkey2):
					values_wo[bkey2] = value(run, bit)
			run["section"] = "cases"
			cases_lean = cases(run, item_list_wo, values_wo, core_wo, case_list, int(core_state.get("day", -1))).get("lean", {})
	for p in cases_lean:
		total[p] += float(cases_lean[p])

	var day_num: int = int(core_state.get("day", -1))
	var held_lean: Dictionary = withheld(listener, day_num, others).lean if (verify_fresh or not full_result.has("withheld")) else full_result.withheld.get("lean", {})
	for p in held_lean:
		if total.has(p):
			total[p] += float(held_lean[p])
	var spared_lean: Dictionary = spared(listener, others).lean if (verify_fresh or not full_result.has("spared")) else full_result.spared.get("lean", {})
	for p in spared_lean:
		if total.has(p):
			total[p] += float(spared_lean[p])
	return combine(others, run.baseline, total, core_wo.get("proved", {})).posterior


## Withheld readings (docs/design/withheld_readings.md §4; Michael, Nov 28): the cost, in
## log-odds, of each claimant this listener saw hold back the reading its gift owes when asked.
## `listener.withheld` lists the refusals it saw (game/workshop_bridge.gd), each
## {claimant, role, night, day, kind: "deferred" | "deflected", shared_day (-1 while out)}.
## One cost per withheld reading (claimant, gift, night), however often it was asked for: the
## strongest kind seen, aged from the first refusal to today, or to the day the reading came
## out (then a deferral's cost is lifted). Fixed and alignment-blind: no rate of how often good
## or evil dodge enters it. Scaled by the listener's distrust of the claimant.
## Returns {"lean": {id: log-odds}, "entries": [{claimant, role, night, kind, days, lean}]}.
static func withheld(listener: Dictionary, day: int, others: Array) -> Dictionary:
	var by_reading: Dictionary = {}
	for r in listener.get("withheld", []):
		var who: String = str(r.get("claimant", ""))
		if who == str(listener.get("id", "")) or who not in others:
			continue
		var key: String = "%s:%s:%d" % [who, str(r.get("role", "")), int(r.get("night", -1))]
		var shared: int = int(r.get("shared_day", -1))
		if not by_reading.has(key):
			by_reading[key] = {"claimant": who, "role": str(r.get("role", "")), "night": int(r.get("night", -1)),
				"kind": str(r.get("kind", "")), "first": int(r.get("day", day)), "shared": shared}
			continue
		var cur: Dictionary = by_reading[key]
		if str(r.get("kind", "")) == "deflected":
			cur.kind = "deflected"
		cur.first = mini(int(cur.first), int(r.get("day", day)))
		if shared >= 0 and (int(cur.shared) < 0 or shared < int(cur.shared)):
			cur.shared = shared
	var lean: Dictionary = {}
	var entries: Array = []
	var keys: Array = by_reading.keys()
	keys.sort()
	for key in keys:
		var cur: Dictionary = by_reading[key]
		var shared_day: int = int(cur.shared)
		if shared_day >= 0 and cur.kind != "deflected":
			continue  # a deferral's reason held up: the reading came out
		var until: int = day if shared_day < 0 else mini(day, shared_day)
		var days: int = maxi(0, until - int(cur.first))
		var factor: float = WITHHELD_DEFLECT if cur.kind == "deflected" else WITHHELD_DEFER
		var distrust: float = 2.0 * (1.0 - presenter_trust(listener, cur.claimant))
		var size: float = log(factor) * pow(WITHHELD_DAY_STEP, days) * distrust
		if size == 0.0:
			continue
		lean[cur.claimant] = float(lean.get(cur.claimant, 0.0)) + size
		entries.append({"claimant": cur.claimant, "role": cur.role, "night": cur.night, "kind": cur.kind, "days": days, "lean": size})
	return {"lean": lean, "entries": entries}


## Spared suspicion (docs/design/spared_suspicion.md; Michael, Dec 13): "the Demon killed V, not
## X." For each night the Demon killed (`listener.spared`, game/workshop_bridge.gd spared_nights),
## a living claimant X it wanted dead looks more likely evil by how much likelier the night's
## pick was with X out of its choices (an evil X is never a choice) than in them: the Demon picks
## in proportion to e^(SPARED_BETA x kill value), so the odds move by
## 1 + (e^(SPARED_BETA x value_X) - 1) / (the sum of e^(SPARED_BETA x value) over the others alive).
## Only the value above an ordinary soul's counts, so anyone worth nothing extra to the Demon
## gets nothing: "the Demon never kills its own" is the baseline's already (victims are known
## good), and isn't counted twice. Another strong claimant alive shares the risk and shrinks it.
## The listener credits SPARED_CREDIT of the summed log-odds, at most SPARED_CAP. Who the town
## suspects or the Warden guards isn't read: the Demon's own list is (Warden: watch, Dec 13).
## A night may carry "chose", the chance it was the Demon choosing and not a Maniac: the night counts that much.
## Returns {"lean": {id: log-odds}, "entries": [{on, nights, lean}]}.
static func spared(listener: Dictionary, others: Array) -> Dictionary:
	var lean: Dictionary = {}
	var entries: Array = []
	var nights: Array = listener.get("spared", [])
	if nights.is_empty() or SPARED_CREDIT <= 0.0:
		return {"lean": lean, "entries": entries}
	var self_id: String = str(listener.get("id", ""))
	for x in others:
		if x == self_id:
			continue
		var lift: float = 0.0
		var count: int = 0
		for night in nights:
			var values: Dictionary = night.get("values", {})
			var vx: float = float(values.get(x, 0.0))
			if vx <= 0.0:
				continue
			var rest: float = 0.0
			for o in values:
				if o != x:
					rest += exp(SPARED_BETA * float(values[o]))
			if rest <= 0.0:
				continue
			lift += float(night.get("chose", 1.0)) * log(1.0 + (exp(SPARED_BETA * vx) - 1.0) / rest)
			count += 1
		if count == 0:
			continue
		var size: float = minf(SPARED_CAP, SPARED_CREDIT * lift)
		lean[x] = size
		entries.append({"on": x, "nights": count, "lean": size})
	return {"lean": lean, "entries": entries}


## Everyone's chance from the baseline and the summed leans: one common shift, so the people
## still in question keep the sum the baseline gave them (the evil count) less whatever the
## listener's own knowledge has proved. People the baseline settles stay where they are, and
## proved people keep their proved chance.
## Returns {"posterior": {id: chance}, "shift": log-odds}.
static func combine(others: Array, baseline: Dictionary, total: Dictionary, proved: Dictionary = {}) -> Dictionary:
	var open: Array = others.filter(func(p): return baseline[p] > FIXED and baseline[p] < 1.0 - FIXED)
	var free: Array = open.filter(func(p): return not proved.has(p))
	var target := 0.0
	for p in open:
		target += float(baseline[p]) - float(proved.get(p, 0.0))
	var scores: Array = []
	for p in free:
		scores.append(logit(baseline[p]) + float(total.get(p, 0.0)))
	var shift: float = common_shift(scores, maxf(target, 0.0)) if not free.is_empty() else 0.0
	var posterior: Dictionary = {}
	for p in others:
		posterior[p] = float(proved[p]) if p in open and proved.has(p) else float(baseline[p])
	for i in range(free.size()):
		posterior[free[i]] = chance(float(scores[i]) + shift)
	return {"posterior": posterior, "shift": shift}


# ------------------------------------------------------------------ stored cases

## How far the listener takes a presenter's word: its trust in the Demonologist (the
## player's credibility, where the listener keeps one), or in the NPC.
static func presenter_trust(listener: Dictionary, presenter: String) -> float:
	if presenter == "player":
		return clampf(float(listener.get("player_credibility", listener.get("trust", 0.5))), 0.0, 1.0)
	return clampf(float(listener.get("npc_trust", {}).get(presenter, 0.5)), 0.0, 1.0)


## A stored case's weight on `day`: trust in its presenter, times `fade` for each day since
## it was presented, halved (Tuning.Workshop.SUSPICIOUS_HEARING) under a "suspicious"
## premise. Presenting it again restores it: the store keeps the latest day.
static func case_weight(listener: Dictionary, cs: Dictionary, day: int, fade: float = CASE_FADE) -> float:
	var w: float = presenter_trust(listener, str(cs.get("presenter", ""))) * pow(fade, maxi(0, day - int(cs.get("day", day))))
	if cs.get("suspicious", false):
		w *= Tuning.Workshop.SUSPICIOUS_HEARING
	return w


## The store rule for an NPC nominator's cases (the player's presentations keep their own
## store): a case from the same presenter with the same premise and target replaces the
## earlier one, and one too old to count at any trust is dropped.
## cs: {"key", "presenter", "target", "type", "cards": [ids], "day"}.
static func stored_with(list: Array, cs: Dictionary, day: int) -> Array:
	var out: Array = []
	for x in list:
		var replaced: bool = x.presenter == cs.presenter and x.get("target", "") == cs.get("target", "") and x.get("type", "") == cs.get("type", "")
		if not replaced and pow(CASE_FADE_BOUGHT, maxi(0, day - int(x.get("day", day)))) >= CASE_FLOOR:
			out.append(x)
	out.append(cs)
	return out


## The stored cases that count now, oldest first, and what each brings to be judged
## together: the items its held cards sit in (`keys`), and the single cards it cites from
## an always-on connection (`extra`), which never merge.
## case_list: [{"key", "presenter", "day", "cards": [ids], "suspicious": bool,
## "challenges": {reading id: challenge}, "type", "target"}].
## A case is left out when a later case from the same presenter cites every card it cites:
## the later one has taken its place (its key is listed in the later one's "replaces"),
## and the set counts once, at the later case's weight.
## Returns [{"key", "presenter", "day", "weight", "keys", "extra", "challenges", "replaces"}].
## rate_of: when given, called with {"keys", "extra", "challenges", "weight": the case's
## weight the day it was presented} for a case from an earlier day, and returns the share
## of its weight it keeps a day (buy-in; cases() passes it). Without it, `fade` for all.
static func case_plan(case_list: Array, item_list: Array, listener: Dictionary, day: int, fade: float = CASE_FADE, rate_of: Callable = Callable()) -> Array:
	var item_of: Dictionary = {}
	var kind_of: Dictionary = {}
	for it in item_list:
		kind_of[it.key] = it.kind
		if it.kind == "day":
			continue  # its cards belong to their night or Augur day; it only adds the Hexer factor
		for id in it.ids:
			item_of[id] = it.key
	var order: Array = range(case_list.size())
	order.sort_custom(func(a, b): return int(case_list[a].get("day", 0)) < int(case_list[b].get("day", 0)) or (int(case_list[a].get("day", 0)) == int(case_list[b].get("day", 0)) and a < b))
	var out: Array = []
	for i in order:
		var cs: Dictionary = case_list[i]
		var keys: Array = []
		var extra: Array = []
		for id in cs.get("cards", []):
			if not item_of.has(id):
				continue  # a card the listener doesn't hold (or rejects) isn't weighed
			var key: String = item_of[id]
			if kind_of[key] in ALWAYS_ON:
				if id not in extra:
					extra.append(id)
			elif key not in keys:
				keys.append(key)
		if keys.is_empty() and extra.is_empty():
			continue
		var rate: float = fade
		if rate_of.is_valid() and int(cs.get("day", day)) < day:
			rate = float(rate_of.call({"keys": keys, "extra": extra, "challenges": cs.get("challenges", {}), "weight": case_weight(listener, cs, day, 1.0)}))
		var w: float = case_weight(listener, cs, day, rate)
		if w < CASE_FLOOR:
			continue
		out.append({"key": str(cs.get("key", "")), "presenter": str(cs.get("presenter", "")), "day": int(cs.get("day", day)), "weight": w, "rate": rate,
			"keys": keys, "extra": extra, "challenges": cs.get("challenges", {}), "replaces": [], "cited": cs.get("cards", []),
			"suspicious": bool(cs.get("suspicious", false)), "target": str(cs.get("target", "")), "targets": case_targets(cs)})
	# Oldest first, so a later entry is a later case.
	var kept: Array = []
	for i in range(out.size()):
		var by: int = -1
		for j in range(i + 1, out.size() if reuse_rule else 0):
			# Only a case that counts at least as much takes the earlier one's place. A weaker
			# one (a "suspicious" premise on cards already argued firmly, say) leaves it where it
			# is and adds only what is new (case_step), so the cards keep the larger weight.
			if out[j].presenter == out[i].presenter and out[j].weight >= out[i].weight and out[i].cited.all(func(id): return id in out[j].cited):
				by = j
		if by < 0:
			kept.append(out[i])
		else:
			out[by].replaces.append(out[i].key)
			out[by].replaces.append_array(out[i].replaces)
	for entry in kept:
		entry.erase("cited")
	return kept


## Every person a stored case argues about: a direct presentation can argue several
## (premise_targets); an NPC nomination carries only its nominee as "target" (Codex on #246).
static func case_targets(sc: Dictionary) -> Array:
	var named: Array = []
	for t in sc.get("targets", []):
		if str(t) != "" and str(t) not in named:
			named.append(str(t))
	if named.is_empty() and str(sc.get("target", "")) != "":
		named.append(str(sc.target))
	return named

## Every reading some stored case challenges, counted or not: those challenges act through
## their case alone.
static func challenged_ids(case_list: Array) -> Array:
	var out: Array = []
	for cs in case_list:
		for id in cs.get("challenges", {}):
			if id not in out:
				out.append(id)
	return out


## What a set says when judged together with some of its readings challenged: the
## challenges are assessed on this set alone (their grounds must be in it), and an accepted
## "misled" or "failed gift" discounts the reading here and nowhere else. A "lying"
## challenge changes no reliability; its result still feeds the floor under its teller.
## Returns {"lean", "chance", "impossible", "results": the challenges' assessments}.
static func lean_challenged(run: Dictionary, ids: Array, challenges: Dictionary) -> Dictionary:
	var named: Dictionary = {}
	for id in challenges:
		if id in ids:
			named[id] = challenges[id]
	if named.is_empty():
		var plain: Dictionary = lean(run, ids).duplicate()
		plain["results"] = []
		return plain
	var sorted: Array = ids.duplicate()
	sorted.sort()
	var assessed: Dictionary = ReadingChallenges.assess(run.view, {"reading_challenges": named}, run.listener, sorted.map(func(id): return run.by_id[id]))
	# The case's challenges also go on the judged case itself, as they do today: CaseEval
	# leaves a challenged reading out of the Augur crossing and the Psychologist
	# corroboration (case_data.reading_challenges), whatever the challenge's verdict.
	var names: Array = named.keys()
	names.sort()
	var key: String = ",".join(PackedStringArray(sorted)) + "|challenged:" + ",".join(PackedStringArray(names)) + "|" + str(hash([assessed.reports, assessed.sources]))
	if not run.memo.has(key):
		var listener: Dictionary = run.listener.duplicate()
		if not (assessed.reports.is_empty() and assessed.sources.is_empty()):
			listener["challenge_reports"] = assessed.reports
			listener["challenge_sources"] = assessed.sources
		var template: Dictionary = run.bare.duplicate(true)
		template["reading_challenges"] = named.duplicate(true)
		var out: Dictionary = {"lean": {}, "chance": {}, "impossible": false}
		var started: int = Time.get_ticks_usec() if capture else 0
		var ev: Dictionary = judge(run.view, template, listener, sorted, false, run.get("key_ctx", {}))
		run.judgements += 1
		if capture:
			_captured(run, key, sorted.size(), started, ev.get("people", {}))
		if ev.get("impossible", false):
			out.impossible = true
		else:
			for p in run.others:
				out.chance[p] = float(ev.people.get(p, {}).get("posterior", run.baseline[p]))
				out.lean[p] = logit(out.chance[p]) - logit(run.baseline[p])
		run.memo[key] = out
	var found: Dictionary = run.memo[key].duplicate()
	found["results"] = assessed.results
	return found


## A joint set's interaction: what its items and the cards cited from an always-on
## connection say together, less what each item says by itself and what the cited cards
## say together. The always-on connection already weighs its cards together, in full, so a
## case adds nothing for their meeting each other: only for their meeting the rest.
## Returns {"lean": {id: log-odds} for everyone, "impossible", "results", "cards": int}.
static func interaction(run: Dictionary, by_key: Dictionary, values: Dictionary, keys: Array, extra: Array = [], challenges: Dictionary = {}) -> Dictionary:
	var set_: Dictionary = pool(keys.map(func(k): return by_key[k]))
	# A cited card that already sits in one of the items (a core that holds the movement
	# connection) is counted there.
	extra = extra.filter(func(id): return id not in set_.ids)
	var ids: Array = _union(extra, set_.ids)
	var zero: Dictionary = {}
	for p in run.others:
		zero[p] = 0.0
	# A case of only always-on cards adds nothing for their meeting, but its challenges are
	# still assessed (their discount and the floor under a teller; Codex on #151).
	if keys.size() + ((0 if extra.is_empty() else 1) if held_together_rule else extra.size()) < 2 and challenges.is_empty():
		return {"lean": zero, "impossible": false, "results": [], "cards": ids.size()}
	var outside: Array = outside_of(run, ids, set_.ctx)
	var together: Dictionary = lean_challenged(run, _union(ids, outside), challenges)
	var context: Dictionary = lean(run, outside)
	var cited: Dictionary = {"lean": zero.duplicate(), "impossible": false}
	if held_together_rule:
		if not extra.is_empty():
			cited = lean(run, extra)
	else:
		# Before the rule: each cited card's own value, so their meeting counted again.
		for id in extra:
			var alone: Dictionary = lean(run, [id])
			cited.impossible = cited.impossible or alone.impossible
			for p in run.others:
				cited.lean[p] += float(alone.lean.get(p, 0.0))
	if together.impossible or context.impossible or cited.impossible:
		return {"lean": zero, "impossible": true, "results": together.get("results", []), "cards": ids.size()}
	var out: Dictionary = {}
	for p in run.others:
		var x: float = float(together.lean.get(p, 0.0)) - float(context.lean.get(p, 0.0)) - float(cited.lean.get(p, 0.0))
		for k in keys:
			x -= float(values[k].lean.get(p, 0.0))
		out[p] = x
	return {"lean": out, "impossible": false, "results": together.results, "cards": ids.size()}


## What a set of cards says about everyone, read together by themselves: their own
## values and what they add together (interaction() is this without the own values).
## Returns {"lean": {id: log-odds}, "impossible"}.
static func points(run: Dictionary, by_key: Dictionary, keys: Array, extra: Array = [], challenges: Dictionary = {}) -> Dictionary:
	var set_: Dictionary = pool(keys.map(func(k): return by_key[k]))
	var ids: Array = _union(extra.filter(func(id): return id not in set_.ids), set_.ids)
	var outside: Array = outside_of(run, ids, set_.ctx)
	var together: Dictionary = lean_challenged(run, _union(ids, outside), challenges)
	var context: Dictionary = lean(run, outside)
	var out: Dictionary = {}
	for p in run.others:
		out[p] = float(together.lean.get(p, 0.0)) - float(context.lean.get(p, 0.0))
	return {"lean": out, "impossible": bool(together.impossible) or bool(context.impossible)}


## The rules for what one stored case adds, as joint sets to weigh: the case adds
## (its weight times) the sum of sign x interaction(keys, extra, challenges) over `terms`.
## - A case that shares an item with the set the core judges together is judged with it,
##   and the set grows by the case.
## - A case adds nothing for what an earlier counted case from the same presenter already
##   put together: the interaction of the items both cite is taken off, so only what
##   involves an item new from this presenter counts.
## state: {"keys", "extra", "challenges": the core's growing set, "seen": {presenter:
## {"keys", "extra"}}} (case_state). Returns {"merged", "shared": how many of its items an
## earlier case of the presenter's held, "terms": [[sign, keys, extra, challenges]],
## "next": the state once this case has counted}.
static func case_step(state: Dictionary, cs: Dictionary) -> Dictionary:
	var seen: Dictionary = state.seen.get(cs.presenter, {"keys": [], "extra": []})
	var shared_keys: Array = cs.keys.filter(func(k): return reuse_rule and k in seen["keys"])
	var shared_extra: Array = cs.extra.filter(func(id): return reuse_rule and id in seen["extra"])
	var touches: bool = not state["keys"].is_empty() and cs.keys.any(func(k): return k in state["keys"])
	var next: Dictionary = state.duplicate()
	next["seen"] = state.seen.duplicate()
	next.seen[cs.presenter] = {"keys": _union(seen["keys"], cs.keys), "extra": _union(seen["extra"], cs.extra)}
	var terms: Array = []
	if touches:
		next["keys"] = _union(state["keys"], cs.keys)
		next["extra"] = _union(state["extra"], cs.extra)
		next["challenges"] = state.challenges.merged(cs.challenges)
		terms.append([1.0, next["keys"], next["extra"], next.challenges])
		terms.append([-1.0, state["keys"], state["extra"], state.challenges])
		# What an earlier case of the presenter's put together outside the core is taken off
		# on its own: the core's items meeting those shared ones were never weighed (Codex on
		# #150). Shared items already in the core are counted in the core's term.
		var outside_keys: Array = shared_keys.filter(func(k): return k not in state["keys"])
		var outside_extra: Array = shared_extra.filter(func(id): return id not in state["extra"])
		if not (outside_keys.is_empty() and outside_extra.is_empty()):
			terms.append([-1.0, outside_keys, outside_extra, cs.challenges])
	else:
		terms.append([1.0, cs.keys, cs.extra, cs.challenges])
		if not (shared_keys.is_empty() and shared_extra.is_empty()):
			terms.append([-1.0, shared_keys, shared_extra, cs.challenges])
	return {"merged": touches, "shared": shared_keys.size() + shared_extra.size(), "terms": terms, "next": next}

static func case_state(core_keys: Array) -> Dictionary:
	return {"keys": core_keys.duplicate(), "extra": [], "challenges": {}, "seen": {}}


## The share of its weight a case from an earlier day keeps a day (buy-in): CASE_FADE for
## one that moves this listener little, up to CASE_FADE_BOUGHT for one that moves it by
## CASE_BUYIN_FULL or more. The move is the largest its cards make together on anyone,
## standing alone, at the weight it had the day it was presented. Nothing is stored: it is
## read again at each refresh, so it follows what the listener holds now.
## c: {"keys", "extra", "challenges", "weight"}.
static func buy_in_rate(run: Dictionary, by_key: Dictionary, values: Dictionary, c: Dictionary) -> float:
	var alone: Dictionary = interaction(run, by_key, values, c["keys"], c["extra"], c["challenges"])
	if alone.impossible:
		return CASE_FADE
	var move: float = 0.0
	for p in alone.lean:
		move = maxf(move, absf(float(alone.lean[p])))
	return lerpf(CASE_FADE, CASE_FADE_BOUGHT, clampf(float(c["weight"]) * move / CASE_BUYIN_FULL, 0.0, 1.0))


## What the stored cases add (see the header; case_plan and case_step hold the rules).
## own: this refresh's core (core()). case_list, day: the listener's stored cases and today.
## Returns {"lean": {id: log-odds added}, "entries": [{"key", "presenter", "day", "weight",
## "merged": judged with the core, "cards": how many were judged together, "shared": how
## many of its items an earlier case of the presenter's already held, "replaces": the keys
## of the earlier cases it took the place of, "lean": what this case added, "points": for
## a "suspicious" case, what its cards say read by themselves (points())}], "floors": [a
## challenge's assessment with its case's "weight" and "case"], "challenged":
## challenged_ids(case_list)}.
static func cases(run: Dictionary, item_list: Array, values: Dictionary, own: Dictionary, case_list: Array, day: int) -> Dictionary:
	var out: Dictionary = {"lean": {}, "entries": [], "floors": [], "challenged": challenged_ids(case_list)}
	if case_list.is_empty():
		return out
	var by_key: Dictionary = {}
	for it in item_list:
		by_key[it.key] = it
	# The set the core judges together grows as cases that touch it merge in.
	var state: Dictionary = case_state([] if own.get("impossible", false) else own.get("seed", []) + own.get("members", []))
	var total: Dictionary = {}
	for cs in case_plan(case_list, item_list, run.listener, day, CASE_FADE, (func(c): return buy_in_rate(run, by_key, values, c)) if buy_in else Callable()):
		var step: Dictionary = case_step(state, cs)
		var entry: Dictionary = {"key": cs.key, "presenter": cs.presenter, "day": cs.day, "weight": cs.weight, "rate": cs.rate, "merged": step.merged, "cards": 0,
			"shared": step.shared, "replaces": cs.replaces, "lean": {}}
		var added: Dictionary = {}
		var impossible: bool = false
		var results: Array = []
		for i in range(step.terms.size()):
			var term: Array = step.terms[i]
			var joint: Dictionary = interaction(run, by_key, values, term[1], term[2], term[3])
			if i == 0:
				entry.cards = int(joint.cards)
				results = joint.results
			if joint.impossible:
				impossible = true
				break
			for p in run.others:
				added[p] = float(added.get(p, 0.0)) + float(term[0]) * float(joint.lean[p])
		if impossible:
			# No world allows these cards together: the case says nothing as a whole.
			entry["impossible"] = true
		else:
			state = step.next
			for p in added:
				var x: float = cs.weight * float(added[p])
				# Premise centring, option B: the case's cards together count in full on its
				# targets (every person it argues about) and at PREMISE_BYSTANDER_SHARE on
				# everyone else.
				if premise_centring and not cs.get("targets", []).is_empty() and p not in cs.targets:
					x *= PREMISE_SHARE
				if not is_zero_approx(x):
					entry.lean[p] = x
					total[p] = float(total.get(p, 0.0)) + x
		if cs.suspicious:
			# What a "suspicious" case's cards say, alone and together, read by themselves:
			# what presses its subject to explain (game/workshop_presentation.gd), whatever
			# weight the case counts at and whatever an earlier case holds of its cards.
			var says: Dictionary = points(run, by_key, cs.keys, cs.extra, cs.challenges)
			if not says.impossible:
				entry["points"] = {}
				for p in run.others:
					if not is_zero_approx(float(says.lean[p])):
						entry.points[p] = float(says.lean[p])
		for result in results:
			if cs.challenges.has(result.card):
				var floor_entry: Dictionary = result.duplicate()
				floor_entry["weight"] = cs.weight
				floor_entry["case"] = cs.key
				out.floors.append(floor_entry)
		out.entries.append(entry)
	out.lean = total
	return out


## The CaseEval evaluation with everyone's chances replaced by the connections result, so the
## code after it (belief to suspicion, who to hang first, reasons) reads the new chances.
static func overlay(ev: Dictionary, result: Dictionary) -> Dictionary:
	var out: Dictionary = ev.duplicate(true)
	out["impossible"] = bool(result.get("impossible", false))
	var people: Dictionary = out.get("people", {})
	for p in result.posterior:
		people[p] = {"prior": result.prior[p], "posterior": result.posterior[p]}
	out["people"] = people
	return out


## A short form of the breakdown for the dev log: each item and the largest lean it gives.
static func summary(result: Dictionary) -> Dictionary:
	var out: Array = []
	for it in result.get("items", []):
		var top: String = ""
		var size: float = 0.0
		for p in it.lean:
			if absf(float(it.lean[p])) > absf(size):
				size = float(it.lean[p])
				top = p
		out.append({"key": it.key, "kind": it.get("kind", "card"), "cards": it.cards.size(), "on": top, "lean": snappedf(size, 0.001)})
	var short: Dictionary = {"items": out, "row": str(result.get("row", "")), "judgements": int(result.get("judgements", 0)), "shift": snappedf(float(result.get("shift", 0.0)), 0.001)}
	var own: Dictionary = result.get("core", {})
	if not own.get("seed", []).is_empty():
		var top: String = ""
		var size: float = 0.0
		for p in own.lean:
			if absf(float(own.lean[p])) > absf(size):
				size = float(own.lean[p])
				top = p
		short["core"] = {"seed": own.seed, "members": own.members, "cards": int(own.cards), "on": top, "lean": snappedf(size, 0.001),
			"rebuilt": bool(own.rebuilt), "proved": own.proved.keys()}
		if own.impossible:
			short.core["impossible"] = true
	var told: Array = []
	for entry in result.get("cases", {}).get("entries", []):
		var top_c: String = ""
		var size_c: float = 0.0
		for p in entry.lean:
			if absf(float(entry.lean[p])) > absf(size_c):
				size_c = float(entry.lean[p])
				top_c = p
		told.append({"key": entry.key, "presenter": entry.presenter, "day": int(entry.day), "weight": snappedf(float(entry.weight), 0.001), "merged": bool(entry.merged),
			"cards": int(entry.cards), "on": top_c, "lean": snappedf(size_c, 0.001)})
	if not told.is_empty():
		short["cases"] = told
	var held_back: Array = result.get("withheld", {}).get("entries", [])
	if not held_back.is_empty():
		short["withheld"] = held_back.map(func(e): return {"on": e.claimant, "kind": e.kind, "days": int(e.days), "lean": snappedf(float(e.lean), 0.001)})
	var passed: Array = result.get("spared", {}).get("entries", [])
	if not passed.is_empty():
		short["spared"] = passed.map(func(e): return {"on": e.on, "nights": int(e.nights), "lean": snappedf(float(e.lean), 0.001)})
	return short


## How a listener with `profile` (game/profile_judge.gd's AVERAGE by default: credibility
## 0.5, trust 0.5, nothing first-hand) would weigh the Workshop case `value` put to the town
## today: the full listener path, the case among the player's public cases (Michael, Nov 19,
## juror fix (a)). The Test juror, its badge and the town note read it. Loaded at call time:
## it reaches into the game layer, which this model never does.
static func judge_for_profile(g, value: Dictionary, profile: Dictionary = {}) -> Dictionary:
	return load("res://game/profile_judge.gd").judge(g, value, profile)


# ------------------------------------------------------------------ experiment: a more human town (docs/design/human_town.md)
## Off in play. "A": what's on their mind. "B": a clue is about whom it names. "AB": both. exp_modes are worked out beside the real mind and only reported;
## exp_live is what the mind itself then believes.
static var exp_modes: Array = []
static var exp_live: String = ""
static var exp_log: Callable = Callable()
static var exp_keep_args: bool = false   # tools/probes/styles_full.gd: what each mind was last weighed on, to weigh again without some of it
static var exp_args: Dictionary = {}
## Styles: whether what a fresh case of the player's cites counts in full whatever someone's style (the version before 10 pm UTC, Dec 29). Off: a style shapes
## how a case lands too, and fades only as people die, at full strength with nine of ten alive, half with seven, gone by five (Michael, Dec 29: "Those
## values seem reasonable for styles affecting cases").
static var exp_case_full: bool = false
const EXP_HALF := 0.5
const EXP_BYSTANDER := 1.0 / 3.0
const EXP_KEEP := 1.5    # a new thing takes another's place only if it strikes this much harder

static func _exp_all(run: Dictionary, by_id: Dictionary, item_list: Array, values: Dictionary, core_state: Dictionary, own: Dictionary, ids: Array, lift: Dictionary, rest: Array) -> Dictionary:
	var out: Dictionary = {}
	for m in exp_modes + ([exp_live] if exp_live != "" and not exp_live in exp_modes else []):
		out[m] = _exp_style(m, run, by_id, item_list, values, core_state, own, lift, rest) if m.begins_with("s") else _exp_mind("A" if m in ["wA", "fa", "fb", "fc"] else "", run, by_id, item_list, values, core_state, own, ids, lift, rest, m) if EXP_NOTHING.has(m) else _exp_wary(m, run.view, run.case_data, run.listener, run.held, core_state) if m in ["W1", "W2", "W3", "WA", "T", "F", "Z", "X", "ZX", "H", "N", "NX"] else _exp_mind(m, run, by_id, item_list, values, core_state, own, ids, lift, rest)
	return out

static func _exp_mind(m: String, run: Dictionary, by_id: Dictionary, item_list: Array, values: Dictionary, core_state: Dictionary, own_now: Dictionary, ids: Array, lift: Dictionary, rest: Array, w: String = "") -> Dictionary:
	var a_on: bool = "A" in m
	var b_on: bool = "B" in m
	var half: float = 0.25 if "q" in m else EXP_HALF   # q: the rest counts a quarter
	var me: Dictionary = run.listener
	var mem: Dictionary = core_state.get("exp", {}).get(m if w == "" else w, {})
	var last: Dictionary = mem.get("post", run.prior)
	var es: Dictionary = _exp_doubts(w, run, by_id, core_state, last) if w != "" else {}
	var raw_values: Dictionary = values   # the core and the cases read these: a weakened value there would come back as a false interaction (Codex on #246)
	if w != "":
		values = {}
		for it in item_list:
			values[it.key] = _exp_nothing(run, by_id, it, raw_values[it.key], es)
	# Experiment 3: how each clue was taken, by where this person stood on everyone when they first heard it.
	var fav: float = float(EXP_FAVOUR.get(w, 0.0))
	var took: Dictionary = {}
	var cited: Dictionary = _exp_cited(core_state) if fav > 0.0 else {}
	if fav > 0.0:
		var stance: Dictionary = {}
		for p in run.others:
			var x: float = (float(last.get(p, run.prior.get(p, 0.0))) - float(run.prior.get(p, 0.0))) / EXP_STANCE
			stance[p] = snappedf(clampf(x, -1.0, 1.0), 0.01)
		for id in by_id:
			took[id] = mem.get("took", {}).get(id, stance)
		for it in item_list:
			values[it.key] = _exp_fit(run, by_id, it.ids, values[it.key], took, fav, cited)
	var rec: Dictionary = me.get("recency", {})
	var today: int = int(rec.get("today", 0))
	var refreshed: Dictionary = rec.get("card_refresh", {})
	var mine: Array = me.get("knowledge", {}).get("own_reports", [])
	var brought: Dictionary = core_state.get("brought", {})
	# Whom they're already weighing up: the two they suspect most, as far as they stand out.
	var weigh: Dictionary = {}
	var by_doubt: Array = run.others.filter(func(p): return not own_now.proved.has(p))
	by_doubt.sort_custom(func(x, y): return float(last.get(x, 0.0)) > float(last.get(y, 0.0)) if not is_equal_approx(float(last.get(x, 0.0)), float(last.get(y, 0.0))) else str(x) < str(y))
	for p in by_doubt.slice(0, 2):
		weigh[p] = clampf((float(last.get(p, 0.0)) - float(run.prior.get(p, 0.0))) / 0.2, 0.0, 1.0)
	# Things: each item is one, but each night in the movement pile is its own.
	var things: Dictionary = {}
	for it in item_list:
		for id in it.ids:
			var key: String = "night:%d" % int(by_id[id].get("night", -1)) if it.kind == "movement" else str(it.key)
			if not things.has(key):
				things[key] = {"ids": [], "item": it}
			things[key].ids.append(id)
	var att: Dictionary = {}
	var kept_in: Array = []
	var strikes: Dictionary = {}
	if a_on:
		for key in things:
			var th: Dictionary = things[key]
			var age: int = 1 << 20
			var raised := 0.0
			var is_mine: bool = false
			for id in th.ids:
				var c: Dictionary = by_id[id]
				age = mini(age, maxi(0, today - Recency._day(c.get("learned_at", null), Recency._day(c.get("observed_at", null), today))))
				if refreshed.has(str(id)):
					raised = maxf(raised, pow(CASE_FADE, maxi(0, today - int(refreshed[str(id)]))))
				is_mine = is_mine or id in mine
			att[key] = 1.0 if is_mine else half + (1.0 - half) * raised
			if is_mine:
				continue
			var v: Dictionary = value(run, {"ids": th.ids, "ctx": th.item.ctx, "kind": "unit"}) if th.item.kind == "movement" else values[th.item.key]
			var s := 0.0
			for p in v.lean:
				s = maxf(s, absf(float(v.lean[p])) * (0.5 + float(last.get(p, 0.0))))
			var trust := 0.0
			for id in th.ids:
				trust = maxf(trust, float(me.get("npc_trust", {}).get(str(by_id[id].get("source", "")), 0.5)))
			s *= 0.5 + trust
			if str(me.get("id", "")) in _names(by_id, th.ids, run.people):
				s *= 1.5
			strikes[key] = s * pow(0.5, age)
		var room: int = 1 + roundi(2.0 * clampf(float(me.get("insight", 0.5)), 0.0, 1.0))
		kept_in = mem.get("in", []).filter(func(k): return strikes.has(k))
		var order: Array = strikes.keys()
		order.sort_custom(func(x, y): return strikes[x] > strikes[y] if not is_equal_approx(strikes[x], strikes[y]) else str(x) < str(y))
		for k in order:
			if k in kept_in or strikes[k] < 0.05:
				continue
			if kept_in.size() < room:
				kept_in.append(k)
				continue
			var weakest: String = kept_in[0]
			for x in kept_in:
				if strikes[x] < strikes[weakest]:
					weakest = x
			if strikes[k] > EXP_KEEP * strikes[weakest]:
				kept_in.erase(weakest)
				kept_in.append(k)
		for k in kept_in:
			att[k] = 1.0
	# Each item's lean as this mind holds it.
	var total: Dictionary = {}
	var lifted: Dictionary = {}
	for p in run.others:
		total[p] = 0.0
	var reg_old: Dictionary = mem.get("reg", {})
	var reg: Dictionary = {}
	var held_items: Array = []
	var held_values: Dictionary = raw_values.duplicate()
	var said: Dictionary = {}   # for each item, how far a bystander's part is taken in
	for it in item_list:
		var v: Dictionary = values[it.key]
		if v.impossible:
			if not a_on or things.has(it.key) and float(att.get(it.key, 0.0)) >= 0.75:
				held_items.append(it)
			continue
		var lean_m: Dictionary = {}
		var share := 1.0
		if not a_on:
			share = attention(me, by_id, it)
			for p in v.lean:
				lean_m[p] = float(v.lean[p]) * share
			held_items.append(it)
		elif it.kind == "movement":
			var near: Array = it.ids.filter(func(id): return float(att["night:%d" % int(by_id[id].get("night", -1))]) >= 0.75)
			var sub: Dictionary = {"key": it.key, "ids": near, "ctx": it.ctx, "kind": it.kind}
			var sv: Dictionary = value(run, sub) if not near.is_empty() else {"lean": {}, "impossible": false}
			if sv.impossible:
				sv = {"lean": {}, "impossible": false}
			if w != "" and not near.is_empty():
				held_values[it.key] = sv
				sv = _exp_nothing(run, by_id, sub, sv, es)
				if fav > 0.0:
					sv = _exp_fit(run, by_id, near, sv, took, fav, cited)
			for p in run.others:
				lean_m[p] = half * float(v.lean.get(p, 0.0)) + (1.0 - half) * float(sv.lean.get(p, 0.0))
			share = 1.0 if not near.is_empty() else half
			if not near.is_empty():
				held_items.append(sub)
				if w == "":
					held_values[it.key] = sv
		else:
			share = float(att.get(it.key, half))
			for p in v.lean:
				lean_m[p] = float(v.lean[p]) * share
			if share >= 0.75:
				held_items.append(it)
		var aimed: Array = []
		if not brought.is_empty():
			for id in it.ids:
				for t in brought.get(id, []):
					if not t in aimed:
						aimed.append(t)
			# As the model has it: what only cases brought counts on their targets, and a third elsewhere.
			if not aimed.is_empty() and it.ids.all(func(id): return brought.has(id)):
				for p in lean_m:
					if not p in aimed:
						lean_m[p] *= PREMISE_SHARE
		if b_on:
			var seen: Dictionary = _exp_register(str(it.key), it.ids, v.lean, reg_old, reg, by_id, run, weigh, aimed)
			for p in lean_m:
				lean_m[p] = float(lean_m[p]) - share * (float(v.lean.get(p, 0.0)) - float(seen.get(p, 0.0)))
		var up := 0.0
		for id in it.ids:
			up = maxf(up, float(lift.get(str(id), 0.0)))
		for p in lean_m:
			total[p] += float(lean_m[p])
			if up > 0.0:
				lifted[p] = float(lifted.get(p, 0.0)) + up * float(lean_m[p])
	var own: Dictionary = own_now
	if a_on:
		var near_ids: Array = []
		for it in held_items:
			near_ids = _union(near_ids, it.ids)
		own = core(run, by_id, held_items, held_values, ids.filter(func(id): return id in near_ids or id in mine), {"day": core_state.get("day", -1), "core": mem.get("core", {})})
	var core_lean: Dictionary = own.lean
	if b_on:
		var core_ids: Array = []
		for it in held_items:
			if it.key in own.seed or it.key in own.members:
				core_ids = _union(core_ids, it.ids)
		core_lean = _exp_register("core", core_ids, own.lean, reg_old, reg, by_id, run, weigh, [])
	if w != "":
		# What the core adds rests on every report in it holding.
		var in_core: Array = []
		for it in item_list:
			if it.key in own.seed or it.key in own.members:
				in_core = _union(in_core, it.ids.filter(func(id): return es.has(id)))
		var sound := 1.0
		if not in_core.is_empty():
			var e_sum := 0.0
			for id in in_core:
				e_sum += float(es[id])
			sound = 1.0 - e_sum / in_core.size()
		var weak: Dictionary = {}
		for p in core_lean:
			weak[p] = float(core_lean[p]) * sound
		core_lean = weak
		if fav > 0.0:
			var all_core: Array = []
			for it in item_list:
				if it.key in own.seed or it.key in own.members:
					all_core = _union(all_core, it.ids)
			core_lean = _exp_fit(run, by_id, all_core, {"lean": core_lean, "impossible": false}, took, fav, cited).lean
	for p in core_lean:
		total[p] += float(core_lean[p])
	var told: Dictionary = cases(run, item_list, raw_values, own, core_state.get("cases", []), int(core_state.get("day", -1)))
	for extra in [told] + rest:
		for p in extra.lean:
			total[p] += float(extra.lean[p])
	for p in told.lean:
		lifted[p] = float(lifted.get(p, 0.0)) + float(told.lean[p])
	var settled: Dictionary = combine(run.others, run.baseline, total, own.proved)
	if b_on:
		# What must balance out falls in full only on those being weighed up; the rest is left unassigned.
		for p in settled.posterior:
			var base: float = float(run.baseline[p])
			if own.proved.has(p) or base <= FIXED or base >= 1.0 - FIXED:
				continue
			settled.posterior[p] = chance(logit(base) + float(total[p]) + float(settled.shift) * lerpf(EXP_BYSTANDER, 1.0, float(weigh.get(p, 0.0))))
	settled = act_squash(run.others, run.prior, settled, own.proved, lifted)
	settled = words_push(run.others, settled, own.proved, me, core_state)
	return {"posterior": settled.posterior, "judge_posterior": settled.judge_posterior, "in": kept_in, "strikes": strikes, "values": values,
		"mem": {"in": kept_in, "reg": reg, "core": own.get("memory", mem.get("core", {})), "post": settled.posterior.duplicate(), "took": took}}

## Experiment 3: people favour clues that fit whom they already suspect (Michael, Dec 28), and discount the ones that don't. A clue from anyone else is
## taken up to `fav` more on someone they already leaned the same way about when they first heard it, and up to `fav` less where it goes against that lean.
## fa: half, with rule A and some doubt. fb: all the way, with both. fc: half, with rule A only. fo: half, alone. What the player's case cites is taken as it stands.
const EXP_FAVOUR := {"fa": 0.5, "fb": 1.0, "fc": 0.5, "fo": 0.5}
const EXP_STANCE := 0.3   # this far from where they'd start on someone is a settled lean

static func _exp_cited(core_state: Dictionary) -> Dictionary:
	var day: int = int(core_state.get("day", -1))
	var cited: Dictionary = {}
	for cs in core_state.get("cases", []):
		if str(cs.get("presenter", "")) == "player":
			for id in cs.get("cards", []):
				cited[str(id)] = maxf(float(cited.get(str(id), 0.0)), pow(CASE_FADE, maxi(0, day - int(cs.get("day", day)))))
	return cited

static func _exp_fit(run: Dictionary, by_id: Dictionary, ids: Array, v: Dictionary, took: Dictionary, fav: float, cited: Dictionary) -> Dictionary:
	if v.impossible or ids.is_empty():
		return v
	var me: String = str(run.listener.get("id", ""))
	var out: Dictionary = {}
	for p in v.lean:
		var x: float = float(v.lean[p])
		var agree := 0.0
		for id in ids:
			if not str(by_id[id].get("source", "")) in ["", me, "player", "evidence", "town"]:
				agree += float(took.get(id, {}).get(p, 0.0)) * (1.0 - float(cited.get(str(id), 0.0))) / ids.size()
		out[p] = x * maxf(0.0, 1.0 + fav * agree * signf(x))
	var r: Dictionary = v.duplicate(false)
	r["lean"] = out
	return r

## What a mind has taken in of an item under B: each change counts in full on the people its new cards name, and a third on the others, as far as they
## aren't being weighed up. A case's own targets count in full.
static func _exp_register(key: String, cards: Array, raw: Dictionary, old: Dictionary, reg: Dictionary, by_id: Dictionary, run: Dictionary, weigh: Dictionary, aimed: Array) -> Dictionary:
	var was: Dictionary = old.get(key, {"cards": [], "raw": {}, "seen": {}})
	var new_cards: Array = cards.filter(func(id): return not id in was.cards)
	var named: Array = _names(by_id, new_cards if not new_cards.is_empty() else cards, run.people)
	var seen: Dictionary = {}
	for p in run.others:
		var d: float = float(raw.get(p, 0.0)) - float(was.raw.get(p, 0.0))
		var share: float = 1.0 if p in named else lerpf(EXP_BYSTANDER, 1.0, float(weigh.get(p, 0.0)))
		seen[p] = float(raw.get(p, 0.0)) if p in aimed else float(was.seen.get(p, 0.0)) + share * d
	reg[key] = {"cards": cards.duplicate(), "raw": raw.duplicate(), "seen": seen}
	return seen

## Experiment 2: wary of others' word (Michael, Dec 28). People overestimate the chance that somebody else's report is a lie or a broken gift, so with
## chance e it's taken to say nothing. W1, W2, W3: the same e for everyone. T: by trust in the teller. F: T, and a report against a trusted friend is
## doubted more until there's a strong reason. WA: W2 with rule A. Left alone: their own readings and sights, the player's sightings, whatever
## a case of the player's cites (fading back), a known lie, and a teller who contradicts their own word.
const EXP_WARY := {"W1": 0.15, "W2": 0.3, "W3": 0.5, "WA": 0.3, "Z": 0.97, "ZX": 0.97}
const EXP_WARY_TRUST := 0.6    # T: e at no trust at all; 0.3 at middling trust, next to nothing for a close friend
const EXP_WARY_FRIEND := 0.6   # F: the extra doubt of a report naming a wholly trusted friend
static var exp_busy: bool = false
## H: a Town Hall record is read beside everyone's held claims, not only claims of its own two gifts (Seneschal's question, Dec 28).
static var exp_hall: bool = false

static func _exp_wary(m: String, view: Dictionary, case_data: Dictionary, listener: Dictionary, held: Array, core_state: Dictionary) -> Dictionary:
	var mem: Dictionary = core_state.get("exp", {}).get(m, {})
	var me: String = str(listener.get("id", ""))
	var day: int = int(core_state.get("day", -1))
	var trust: Dictionary = listener.get("npc_trust", {})
	var last: Dictionary = mem.get("post", {})
	var people: Array = Solver.person_ids(view)
	var cited: Dictionary = {}
	for cs in core_state.get("cases", []):
		if str(cs.get("presenter", "")) == "player":
			for id in cs.get("cards", []):
				cited[str(id)] = maxf(float(cited.get(str(id), 0.0)), pow(CASE_FADE, maxi(0, day - int(cs.get("day", day)))))
	# A teller with two accounts of one night of their own.
	var home_word: Dictionary = {}
	var out_word: Dictionary = {}
	for c in view.cards:
		var k: String = "%s:%d" % [str(c.get("source", "")), int(c.get("night", -1))]
		if c.kind == "alibi" and str(c.get("source", "")) in c.get("subjects", [c.get("subject", "")]):
			home_word[k] = true
		elif c.kind == "report" and bool(preload("res://sim/content.gd").ROLES.get(str(c.get("role", "")), {}).get("night_walk", false)):
			out_word[k] = true
	var v2: Dictionary = view.duplicate(false)
	var l2: Dictionary = listener.duplicate(false)
	var doubt: Dictionary = listener.get("reading_doubt", {}).duplicate()
	var rel: Dictionary = listener.get("reading_reliability", {}).duplicate()
	var src_doubt: Dictionary = listener.get("reading_source_doubt", {}).duplicate()
	var cards: Array = []
	var wary: Dictionary = {}   # a Lamplighter's count reads its broken chance here (SourceDoubt.count_broken_chance)
	for c in view.cards:
		var src: String = str(c.get("source", ""))
		if not c.kind in ["report", "sighting"] or src in ["", me, "player", "evidence", "town"] or c.get("known_lie", false) or c.get("quoted", false) \
				or home_word.has("%s:%d" % [src, int(c.get("night", -1))]) and out_word.has("%s:%d" % [src, int(c.get("night", -1))]):
			cards.append(c)
			continue
		var e: float = float(EXP_WARY.get(m, 0.0))
		if m in ["T", "F"]:
			e = EXP_WARY_TRUST * (1.0 - clampf(float(trust.get(src, 0.5)), 0.0, 1.0))
		if m == "F":
			var against := 0.0
			for p in _names({"x": c}, ["x"], people):
				var t: float = clampf((float(trust.get(p, 0.5)) - 0.5) / 0.5, 0.0, 1.0)
				if p != src and p != me and t > 0.0 and float(last.get(p, 0.0)) < 0.6:
					against = maxf(against, EXP_WARY_FRIEND * t)
			e = 1.0 - (1.0 - e) * (1.0 - against)
		e *= 1.0 - float(cited.get(str(c.id), 0.0))
		if e <= 0.001:
			cards.append(c)
			continue
		var c2: Dictionary = c.duplicate(false)
		if c.has("hearing_weight") or c.kind == "sighting":
			c2["hearing_weight"] = clampf(float(c.get("hearing_weight", 1.0)) * (1.0 - e), 0.0, 1.0)
		if c.kind == "report":
			wary[c.id] = e
			doubt[c.id] = 1.0 - (1.0 - float(doubt.get(c.id, 0.0))) * (1.0 - e)
			if src_doubt.has(c.id):
				src_doubt[c.id] = 1.0 - (1.0 - float(src_doubt[c.id])) * (1.0 - e)
			var key: String = str(c.get("accuracy_origin", "")) if rel.has(str(c.get("accuracy_origin", ""))) else str(c.id)
			rel[key] = float(rel.get(key, 1.0)) * (1.0 - e)
		cards.append(c2)
	v2["cards"] = cards
	l2["reading_doubt"] = doubt
	l2["reading_reliability"] = rel
	l2["reading_source_doubt"] = src_doubt
	l2["wary"] = wary
	# Only to find out where agreement comes from. Z: others' reports and sightings all but ignored. X: what others say of their own nights ignored.
	if m in ["N", "NX"]:   # nothing anyone else read or saw
		var theirs: Dictionary = {}
		for c in view.cards:
			if c.kind in ["report", "sighting", "location", "evening"] and not str(c.get("source", "")) in ["", me, "player", "evidence", "town"]:
				theirs[c.id] = true
		held = held.filter(func(id): return not theirs.has(id))
	if m in ["X", "ZX", "NX"]:
		var own_words: Dictionary = {}
		for c in view.cards:
			if c.kind in ["alibi", "refusal", "own_face"] and str(c.get("source", "")) != me:
				own_words[c.id] = true
		held = held.filter(func(id): return not own_words.has(id))
	var st: Dictionary = core_state.duplicate(false)
	st["core"] = mem.get("core", {})
	st["exp"] = mem.get("sub", {})
	exp_busy = true
	var was_modes: Array = exp_modes
	var was_live: String = exp_live
	exp_modes = []
	exp_live = "A" if m == "WA" else ""
	exp_hall = m == "H"
	var r: Dictionary = refresh(v2, case_data, l2, held, st)
	exp_modes = was_modes
	exp_live = was_live
	exp_busy = false
	exp_hall = false
	var sub: Dictionary = {}
	for x in r.get("exp", {}):
		sub[x] = r.exp[x].mem
	return {"posterior": r.posterior, "judge_posterior": r.get("judge_posterior", r.posterior), "in": [], "result": r,
		"mem": {"core": r.get("core_memory", {}).duplicate(true), "sub": sub, "post": r.posterior.duplicate()}}

## Experiment 2, as it's read: with chance e a report of someone else's says nothing at all, whichever way it would fail, and the listener blends the two.
## w1, w2, w3: the same e for everyone. tr: by trust in the teller. fr: tr, and more doubt of a report against a trusted friend. wA: w2 with rule A.
## (_exp_wary's W and Z arms raised the judge's own reading doubt instead, which never lets two reports fail together, so they leak.)
const EXP_NOTHING := {"w1": 0.15, "w2": 0.3, "w3": 0.5, "wA": 0.3, "tr": 0.0, "fr": 0.0, "n": 1.0, "fa": 0.3, "fb": 0.3, "fc": 0.0, "fo": 0.0}

static func _exp_doubts(m: String, run: Dictionary, by_id: Dictionary, core_state: Dictionary, last: Dictionary) -> Dictionary:
	var me: String = str(run.listener.get("id", ""))
	var trust: Dictionary = run.listener.get("npc_trust", {})
	var day: int = int(core_state.get("day", -1))
	var cited: Dictionary = {}
	for cs in core_state.get("cases", []):
		if str(cs.get("presenter", "")) == "player":
			for id in cs.get("cards", []):
				cited[str(id)] = maxf(float(cited.get(str(id), 0.0)), pow(CASE_FADE, maxi(0, day - int(cs.get("day", day)))))
	var out: Dictionary = {}
	for id in by_id:
		var c: Dictionary = by_id[id]
		var src: String = str(c.get("source", ""))
		if not c.kind in ["report", "sighting", "location", "evening"] or src in ["", me, "player", "evidence", "town"] or c.get("known_lie", false) or c.get("quoted", false):
			continue
		var e: float = float(EXP_NOTHING[m])
		if m in ["tr", "fr"]:
			e = EXP_WARY_TRUST * (1.0 - clampf(float(trust.get(src, 0.5)), 0.0, 1.0))
		if m == "fr":
			var against := 0.0
			for p in _names(by_id, [id], run.people):
				var t: float = clampf((float(trust.get(p, 0.5)) - 0.5) / 0.5, 0.0, 1.0)
				if p != src and p != me and t > 0.0 and float(last.get(p, 0.0)) < 0.6:
					against = maxf(against, EXP_WARY_FRIEND * t)
			e = 1.0 - (1.0 - e) * (1.0 - against)
		e *= 1.0 - float(cited.get(str(id), 0.0))
		if e > 0.001:
			out[id] = e
	return out

static func _exp_nothing(run: Dictionary, by_id: Dictionary, it: Dictionary, v: Dictionary, es: Dictionary) -> Dictionary:
	var theirs: Array = it.ids.filter(func(id): return es.has(id))
	if theirs.is_empty():
		return v
	var e := 0.0
	var tellers: Dictionary = {}
	for id in theirs:
		e += float(es[id]) / theirs.size()
		tellers[str(by_id[id].get("source", ""))] = true
	var left: Array = it.ids.filter(func(id): return not es.has(id))
	var bare: Dictionary = value(run, {"ids": left, "ctx": it.ctx, "kind": it.kind}) if not left.is_empty() else {"lean": {}, "impossible": false}
	if v.impossible or bare.impossible:
		return bare if not bare.impossible else v
	var out: Dictionary = {}
	for p in run.others:
		var with_: float = float(v.lean.get(p, 0.0))
		var without: float = float(bare.lean.get(p, 0.0))
		if tellers.has(p):
			out[p] = with_   # what their word says of its own teller isn't taken on trust
			continue
		var at: float = logit(float(run.baseline.get(p, 0.5)))
		out[p] = logit((1.0 - e) * chance(at + with_) + e * chance(at + without)) - at
	return {"lean": out, "impossible": false}

## Experiment 4: reasoning styles (docs/design/reasoning_styles.md; Michael and Vicar, Dec 29). sS Simplifier, sE Empiricist, sC Conspiracist, sB Stubborn,
## sM a mixed town (by place in the list: S, E, C, none; every third person stubborn too). With "r": the offramp, styles fading as the town shrinks and
## stepping aside for what a fresh case of the player's cites. A listener's own readings and sights always count as now, and proof is proof.
const ST_UP := 1.5
const ST_IGNORE := {"i10": 0.1, "i20": 0.2}   # "sMr:i10": what a style passes over counts this much, for ST_DOWN and ST_BYSTANDER both (Michael, Dec 29)
const ST_UP_TWO := 2.0     # what "sMr:2x" uses instead, to compare (Michael, Dec 29: would 2x "create further separation?")
const ST_DOWN := 0.5
const ST_BYSTANDER := 0.25
const ST_VOICES := 2       # the Conspiracist takes this many people's word against someone in full
const ST_FURTHER := 0.25   # and further ones at this share, half of what's withheld going against them instead
const ST_HOLD := 0.5
const ST_NIGHT := ["sighting", "alibi", "coverage", "refusal", "own_face", "trace", "location", "evening"]

## How a clue is sorted, as the Empiricist sorts it: "physical", what anyone could see or find (sightings, alibis, traces, where people were by day or evening, and
## a gift that only says who was out); "gift", what someone claims to be or to have read; "other", what nobody told (deaths, hangings, work, the player's notes).
static func exp_sort(c: Dictionary) -> String:
	if c.kind in ST_NIGHT or c.kind == "watch_log" or (c.kind == "report" and str(c.get("role", "")) in NIGHT_ROLES):
		return "physical"
	return "gift" if c.kind in ["report", "claim", "secret_claim", "town_hall"] else "other"

static func _exp_styles_of(m: String, run: Dictionary) -> String:
	var k: String = m.substr(1).get_slice(":", 0).trim_suffix("r")
	if k != "M":
		return k
	var i: int = run.people.find(str(run.listener.get("id", "")))
	return ["S", "E", "K", ""][i % 4] + ("B" if i % 3 == 0 else "")

static func _exp_style(m: String, run: Dictionary, by_id: Dictionary, item_list: Array, values: Dictionary, core_state: Dictionary, own: Dictionary, lift: Dictionary, rest: Array) -> Dictionary:
	var me: Dictionary = run.listener
	var my: String = str(me.get("id", ""))
	var kinds: String = _exp_styles_of(m, run)
	var ramp: bool = m.get_slice(":", 0).ends_with("r")
	var how: String = m.get_slice(":", 1) if ":" in m else ""
	# "...x": the shared-gift exemption nobody has decided on: an Empiricist takes in full whatever is about a gift two people claim. Only counted.
	var spare: Dictionary = {}
	if how in ["x", "i10x", "i20x"]:
		how = how.trim_suffix("x")
		var by_role: Dictionary = {}
		for id in by_id:
			if by_id[id].kind == "claim" and str(by_id[id].get("role", "")) != "":
				var at: Dictionary = by_role.get_or_add(str(by_id[id].role), {})
				at[str(by_id[id].get("subject", by_id[id].get("source", "")))] = true
		for r in by_role:
			if by_role[r].size() > 1:
				spare[r] = by_role[r]
	var up_by: float = ST_UP_TWO if how == "2x" else ST_UP
	var down_by: float = float(ST_IGNORE.get(how, ST_DOWN))
	var by_by: float = float(ST_IGNORE.get(how, ST_BYSTANDER))
	var mem: Dictionary = core_state.get("exp", {}).get(m, {})
	var day: int = int(core_state.get("day", -1))
	var n: int = run.people.size()
	var alive: int = n - run.view.get("timeline", {}).get("deaths", {}).size()
	var low: int = 5 if n >= 9 else 4
	var force: float = clampf(float(alive - low) / float(maxi(1, n - 1 - low)), 0.0, 1.0) if ramp else 1.0
	var cited: Dictionary = _exp_cited(core_state) if ramp and exp_case_full else {}
	var aim: Dictionary = {}   # whom a fresh case of the player's is about
	if ramp and exp_case_full:
		for cs in core_state.get("cases", []):
			if str(cs.get("presenter", "")) == "player":
				var t: String = str(cs.get("target", cs.get("case", {}).get("conclusion", {}).get("target", "")))
				aim[t] = maxf(float(aim.get(t, 0.0)), pow(CASE_FADE, maxi(0, day - int(cs.get("day", day)))))
	var theirs := func(id) -> bool:
		return not str(by_id[id].get("source", "")) in ["", my]
	var names_of: Dictionary = {}
	var named := func(id) -> Array:
		if not names_of.has(id):
			names_of[id] = _names(by_id, [id], run.people)
		return names_of[id]
	# How much each clue counts on each person, by what kind of clue it is.
	var factor := func(id, p: String) -> float:
		if "G" in kinds or "P" in kinds:   # sG, sP, only to measure: gift evidence, or physical evidence, turned to nothing after it's weighed, their own too
			return 0.0 if exp_sort(by_id[id]) == ("gift" if "G" in kinds else "physical") else 1.0
		if not theirs.call(id):
			return 1.0
		var c: Dictionary = by_id[id]
		var f := 1.0
		if "Z" in kinds:   # sZ, only to measure: nothing any style can turn down counts
			return 1.0 if my in named.call(id) else 0.0
		if "S" in kinds:
			f = up_by if c.kind == "report" else 1.0
			if not p in named.call(id) and str(c.get("source", "")) != p:
				f = by_by
		elif "E" in kinds:
			var night: bool = c.kind in ST_NIGHT or (c.kind == "report" and str(c.get("role", "")) in NIGHT_ROLES)
			f = up_by if night else 1.0 if spare.get(str(c.get("role", "")), {}).has(str(c.get("source", ""))) and c.kind in ["report", "claim"] else down_by if c.kind in ["report", "claim", "secret_claim", "town_hall"] else 1.0
		f = lerpf(1.0, f, force)
		return maxf(f, 1.0) if my in named.call(id) else f   # what others say of the listener, they can check against what they know
	# How much a whole item counts on someone: by the cards in it that are about them, if any are (a night's pile holds everyone's sightings and
	# alibis, and Assessor found the rest dragging a lookout down with them). With exp_case_full, an item a fresh case of the player's cites from never
	# counts for less than today, however few of its cards were cited.
	var about := func(ids: Array, p: String) -> Array:
		return ids.filter(func(id): return p in named.call(id) or str(by_id[id].get("source", "")) == p)
	# That holds for whoever the case is about, and whoever a cited card is about: not for everyone else with a card in the pile (Assessor).
	var fresh := func(ids: Array, p: String) -> float:
		var most := 0.0
		for id in ids:
			if cited.has(str(id)) and (aim.has(p) or p in named.call(id) or str(by_id[id].get("source", "")) == p):
				most = maxf(most, float(cited[str(id)]))
		return most
	var counts := func(ids: Array, p: String) -> float:
		var on: Array = about.call(ids, p)
		if on.is_empty():
			on = ids
		var f := 0.0
		for id in on:
			f += factor.call(id, p) / on.size()
		return maxf(f, lerpf(f, 1.0, fresh.call(ids, p)))
	var brought: Dictionary = core_state.get("brought", {})
	var leans: Dictionary = {}
	for it in item_list:
		var v: Dictionary = values[it.key]
		if v.impossible:
			continue
		var share: float = attention(me, by_id, it)
		var aimed: Array = []
		for id in it.ids:
			for t in brought.get(id, []):
				if not t in aimed:
					aimed.append(t)
		var only_brought: bool = not aimed.is_empty() and it.ids.all(func(id): return brought.has(id))
		var lean: Dictionary = {}
		for p in v.lean:
			lean[p] = float(v.lean[p]) * share * counts.call(it.ids, p) * (PREMISE_SHARE if only_brought and not p in aimed else 1.0)
		leans[it.key] = lean
	var extra: Dictionary = {}
	var strong: bool = "K" in kinds   # sK: one voice in full, the rest not at all, all of what's withheld going against them
	if ("C" in kinds or strong) and force > 0.0:
		# Too neat: a third voice against the same person, and any after it, is a voice to wonder about.
		for p in run.others:
			var by: Dictionary = {}
			var parts: Array = []
			for it in item_list:
				var x: float = float(leans.get(it.key, {}).get(p, 0.0))
				if x <= 0.0:
					continue
				var who: Dictionary = {}
				# Only people who said something about them are voices against them, not everyone with a card in the same pile.
				var on: Array = about.call(it.ids, p)
				for id in on:
					var src: String = str(by_id[id].get("source", ""))
					if theirs.call(id) and not src in ["player", "evidence", "town", p]:
						who[src] = float(who.get(src, 0.0)) + (1.0 - fresh.call(it.ids, p)) / on.size()
				for src in who:
					by[src] = float(by.get(src, 0.0)) + x * float(who[src])
					parts.append([it.key, src, x * float(who[src])])
			var voices: Array = by.keys()
			voices.sort_custom(func(a, b): return by[a] > by[b] if not is_equal_approx(by[a], by[b]) else a < b)
			var over: Array = voices.slice(1 if strong else ST_VOICES)
			for part in parts:
				if part[1] in over:
					var held: float = part[2] * (1.0 - (0.0 if strong else ST_FURTHER)) * force
					leans[part[0]][p] -= held
					extra[part[1]] = float(extra.get(part[1], 0.0)) + (1.0 if strong else 0.5) * held
	var total: Dictionary = {}
	var lifted: Dictionary = {}
	for p in run.others:
		total[p] = float(extra.get(p, 0.0))
	for it in item_list:
		var up := 0.0
		for id in it.ids:
			up = maxf(up, float(lift.get(str(id), 0.0)))
		for p in leans.get(it.key, {}):
			total[p] += float(leans[it.key][p])
			if up > 0.0:
				lifted[p] = float(lifted.get(p, 0.0)) + up * float(leans[it.key][p])
	var in_core: Array = own.firsthand.duplicate()
	for it in item_list:
		if it.key in own.seed or it.key in own.members:
			in_core = _union(in_core, it.ids)
	var core_lean: Dictionary = {}
	# What the core adds is a correction to its clues' own values, often that two of them say the same thing. So it's scaled as they were, by what each is
	# worth on that person: scaled as an average over its cards, it went on taking off in full what the clues no longer added (seed 300007, Day 2: a rival
	# claimant of Bartholomew's gift fell from 91% to 11% with an Empiricist, below where they'd start).
	var as_theirs := func(of: Callable, p: String) -> float:
		var whole := 0.0
		var kept := 0.0
		for it in item_list:
			if of.call(it) and not values[it.key].impossible:
				var x: float = absf(float(values[it.key].lean.get(p, 0.0)))
				whole += x
				kept += x * counts.call(it.ids, p)
		return kept / whole if whole > 0.02 else 1.0
	var core_item := func(it) -> bool: return it.key in own.seed or it.key in own.members
	for p in own.lean:
		core_lean[p] = float(own.lean[p]) * as_theirs.call(core_item, p)
		total[p] += core_lean[p]
	var told: Dictionary = cases(run, item_list, values, own, core_state.get("cases", []), day)
	# A stored case's part is a correction to its clues' values too.
	told = told.duplicate()
	told["lean"] = {}
	var case_cards: Dictionary = {}
	for cs in core_state.get("cases", []):
		case_cards[str(cs.get("key", ""))] = _union(case_cards.get(str(cs.get("key", "")), []), cs.get("cards", []))
	for e in told.entries:
		var in_case := func(it) -> bool: return it.ids.any(func(id): return id in case_cards.get(str(e.key), [])) or (bool(e.get("merged", false)) and core_item.call(it))
		for p in e.lean:
			told.lean[p] = float(told.lean.get(p, 0.0)) + float(e.lean[p]) * as_theirs.call(in_case, p)
	for x in [told] + rest:
		for p in x.lean:
			total[p] += float(x.lean[p])
	for p in told.lean:
		lifted[p] = float(lifted.get(p, 0.0)) + float(told.lean[p])
	var settled: Dictionary = combine(run.others, run.baseline, total, own.proved)
	settled = act_squash(run.others, run.prior, settled, own.proved, lifted)
	settled = words_push(run.others, settled, own.proved, me, core_state)
	var was: Dictionary = mem.get("was", {})
	var knew: Dictionary = mem.get("knew", {})
	if int(mem.get("day", day)) != day:
		was = mem.get("post", {})
		knew = mem.get("knows", {})
	# What they know at first hand: their own readings and sights, what others say of them, and what all that says together. Stubbornness doesn't hold it back.
	var knows: Dictionary = {}
	for p in run.others:
		knows[p] = float(core_lean.get(p, 0.0))
		for it in item_list:
			if it.ids.any(func(id): return not theirs.call(id) or my in named.call(id)):
				knows[p] += float(leans.get(it.key, {}).get(p, 0.0)) * it.ids.filter(func(id): return not theirs.call(id) or my in named.call(id)).size() / it.ids.size()
	if "B" in kinds and not was.is_empty():
		for p in settled.posterior:
			var now: float = float(settled.posterior[p])
			if own.proved.has(p) or not was.has(p) or now <= FIXED or now >= 1.0 - FIXED or float(was[p]) <= FIXED or float(was[p]) >= 1.0 - FIXED:
				continue
			var from: float = logit(float(was[p])) + float(knows.get(p, 0.0)) - float(knew.get(p, 0.0))
			# Never past where they'd be without it.
			from = maxf(from, minf(logit(now), logit(float(was[p])))) if from < logit(now) else minf(from, maxf(logit(now), logit(float(was[p]))))
			settled.posterior[p] = chance(lerpf(logit(now), from, ST_HOLD * force * (1.0 - float(aim.get(p, 0.0)))))
	return {"posterior": settled.posterior, "judge_posterior": settled.judge_posterior, "in": [kinds, snappedf(force, 0.01)],
		"leans": leans, "core": core_lean, "cases": told.lean, "too_neat": extra,   # what each clue counts for, for the reports only
		"mem": {"day": day, "was": was, "knew": knew, "knows": knows, "post": settled.posterior.duplicate()}}
