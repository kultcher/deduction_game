## Base class for modularized Role definitions in Demonologist.
##
## Architecture:
## - `sim/` (cold/warm paths: once per night, dialogue turn, or reading heard) calls
##   method hooks on RoleDef subclasses (`sim/roles/<role>.gd`).
## - `workshop/` (hot 5,040-world bitmask loops) reads declarative shape fields
##   (`shape`, `marked_registers`, `red_herring_registers`, `role_group_key`,
##   `role_target_pool`, `site_mode`, `site_group_key`, `count_mode`, etc.) once outside the loop.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const RevealTiming = preload("res://sim/reveal_timing.gd")

# Core identity & script metadata (mirrors C.ROLES dictionary entries)
## Presentation only: the current case's possible burdens, set by Game.new_case, so a card's
## reminder can leave out a burden that isn't on the script. Empty means unknown (keep all).
## The simulation never reads it.
static var script_secrets: Array = []

var id: String = ""
var display_name: String = ""
var align: String = "good"        # "good" | "evil"
var kind: String = "info"         # "info" | "protect" | "passive" | "evil"
var desc: String = ""
## Script-builder tags (sim/script_def.gd): first_night_info, ongoing_info, evil_id,
## demon_id (direct: Seer, Augur), role_id, targeted_role_id ("this person is this role"),
## protection, kill_protection (shields against the Demon's kill), night_walker, execution.
var tags: Array = []
## "ready" (offered on scripts), "experimental" (offered, marked) or "benched" (hidden).
var status: String = "ready"
var first_night: bool = false
var night_walk: bool = false
## Out only on some nights (the Sexton, on its toll night). Owning one night out then says nothing about
## another; a gift that walks every night it can explains them all (BorrowedFace.routine_covers; Michael, Dec 22).
var walks_some_nights: bool = false
var day: bool = false
## A day gift learned at night (the Augur; Michael, Dec 7 and 23): its reading and
## evil's made-up one come with the night, not the evening.
var learns_at_night: bool = false
var minion: bool = false

# Reading shape & solver metadata
# Shapes: "GROUP_COUNT", "ROLE_AT_SITE", "PING", "ROLE_IN_GROUP", "SECRET_PAIR", "SOCIAL_PAIR",
# "NIGHT_SPOT" (Night Watch: one person seen out on a block, or not: data["block"], ["who"], ["out"]), "NIGHT_EVENT", "NONE"
var shape: String = "NONE"
var produces_readings: bool = false
var marked_registers: bool = false
var red_herring_registers: bool = false
var can_cause_quiet_night: bool = false
var quiet_night_effect: float = 0.0
var quiet_night_claim_weight: float = 0.0
var quiet_night_once: bool = false
var requires_execution: bool = false
## Its reading is about somebody's death: what a hanged person was, or how they came to die (the Gravedigger's and the Coroner's).
var reads_the_dead: bool = false
## Its reading says somebody holds a particular gift, so the judge's table for it checks whether that gift is on the script. Not
## the Monitor's, though it names one too: its table asks only whether the gift is a Minion's, a Demon's or a townsperson's, the same on any script, and
## the movement model weighs the rest (Lantern on #1831).
var names_a_gift: bool = false
## Its reading may come in the evening, and then it belongs to the night after: the Martyr's and the Sexton's.
var evening_or_night: bool = false
var min_gift_day: int = 0

# World & evil AI declarative metadata
var cannot_hold_solo_secret: bool = false
## Its holder can prove itself before the whole town (the Martyr's save), so a reading that names
## it all but solves itself. The Storyteller rarely puts it in one (Storyteller.hold_back).
var proves_itself: bool = false
var conversation_nudge: float = 0.0
var hard_to_kill: bool = false
var public_threat_bonus: float = 0.0
var public_threat_key: String = ""

# ROLE_IN_GROUP shape parameters:
# - role_group_key: "pair" (2-person array in data["pair"]) or "executed" (1-person id in data["executed"])
# - role_target_pool: "good" (Clerk), "minion" (Archivist), "demon", or "any" (Gravedigger)
var role_group_key: String = "pair"
var role_target_pool: String = "good"

# ROLE_AT_SITE shape parameters:
# - site_mode: "group_count" (Hearthwitch: how many of its living lane neighbours are evil)
#              or "group_minion" (Dowser: whether any of a crowd is a Minion, data["yes"])
#              or "hearth_relay" (Medium: visits a dead victim's hearth and relays one item)
# - site_group_key: "group" (Dowser) or "nbrs" (Hearthwitch)
var site_mode: String = "group_count"
var site_group_key: String = "group"

# GROUP_COUNT shape parameters:
# - count_mode: "group" (subset in group/nbrs), "blocks" (Surveyor: blocks with evil resident),
#               or "walkers" (Lamplighter: other people out at night)
var count_mode: String = "group"

# Player gift-request agreement template ("" if role does not take night requests)
var request_agree_line: String = ""
var request_agree_voice_key: String = ""
var request_agree_slot: String = "target"

static var _content_script


static func content():
	if _content_script == null:
		_content_script = load("res://sim/content.gd")
	return _content_script


func to_role_dict() -> Dictionary:
	var out: Dictionary = {
		"name": display_name,
		"align": align,
		"kind": kind,
		"desc": desc,
	}
	if first_night:
		out["first_night"] = true
	if night_walk:
		out["night_walk"] = true
	if day:
		out["day"] = true
	if minion:
		out["minion"] = true
	if status == "benched":
		out["benched"] = true
	return out


func has_readings() -> bool:
	return kind == "info" or produces_readings


func is_ongoing_info() -> bool:
	return kind == "info" and not first_night and not requires_execution


func names_good_role_in_pair() -> bool:
	return shape == "ROLE_IN_GROUP" and role_group_key == "pair" and role_target_pool == "good"


func is_valid_gift_time(observed_at: Dictionary) -> bool:
	if id == "hearthwitch" or align != "good":
		return false
	if evening_or_night:
		return observed_at.day >= min_gift_day and observed_at.phase in ["evening", "night"]
	if day:
		return observed_at.day >= min_gift_day and observed_at.phase in ["morning", "afternoon", "evening"]
	if first_night:
		return observed_at.day == 0 and observed_at.phase == "night"
	return observed_at.day >= min_gift_day and observed_at.phase == "night"


static func group_of(d: Dictionary) -> Array:
	return d.get("group", d.get("nbrs", []))


static func _names(ids: Array, nm: Callable) -> String:
	return " / ".join(PackedStringArray(ids.map(nm)))


func _role_group_list(d: Dictionary) -> Array:
	if role_group_key == "pair":
		return d.get("pair", [])
	return [d[role_group_key]] if d.has(role_group_key) else []


# ---------------------------------------------------------------- reading semantics (gifts.gd)

## People the reading points toward evil (shape-driven default; override for bespoke roles).
## The block whose residents a reading speaks about, or "" (52102 finding 5, Michael, Nov 27): a
## Surveyor's parity reading names no one, but it's about everyone living on its block.
func residents_block(_d: Dictionary) -> String:
	return ""

func implicated(d: Dictionary) -> Array:
	match shape:
		"PING":
			return d.get("pair", []) if d.get("yes", false) else []
		"GROUP_COUNT":
			if count_mode == "group":
				return group_of(d) if d.get("count", 0) > 0 else []
		"ROLE_AT_SITE":
			if site_mode == "group_count":
				return group_of(d) if d.get("count", 0) > 0 else []
			if site_mode == "group_minion":
				return group_of(d) if d.get("yes", false) else []
		"ROLE_IN_GROUP":
			if role_target_pool in ["minion", "demon"]:
				return _role_group_list(d)
			if role_target_pool == "good":
				return []
			var r_align: String = content().ROLES.get(d.get("role", ""), {}).get("align", "good")
			return _role_group_list(d) if r_align == "evil" else []
	return []


## People the reading speaks for (shape-driven default; override for bespoke roles).
func clears(d: Dictionary) -> Array:
	match shape:
		"PING":
			return [] if d.get("yes", false) else d.get("pair", [])
		"SECRET_PAIR":
			return d.get("pair", [])
		"GROUP_COUNT":
			if count_mode == "group":
				return group_of(d) if d.get("count", 0) == 0 else []
		"ROLE_AT_SITE":
			if site_mode == "group_count":
				return group_of(d) if d.get("count", 0) == 0 else []
			# Of being a Minion only: any of them may still be the Demon (Michael, Dec 24).
			if site_mode == "group_minion":
				return [] if d.get("yes", false) else group_of(d)
		"ROLE_IN_GROUP":
			if role_target_pool == "good":
				return _role_group_list(d)
			if role_target_pool in ["minion", "demon"]:
				return []
			var r_align: String = content().ROLES.get(d.get("role", ""), {}).get("align", "good")
			return _role_group_list(d) if r_align == "good" else []
	return []


## One-line summary for the case board and logs.
func short_text(_d: Dictionary, src: String, _nm: Callable) -> String:
	return "%s %s reading" % [src, display_name]


## A reading's wording when someone other than its reader passes it on, still in the first person.
## A role whose readings are kept in the reader's own voice gives the plain wording here.
func retold_text(_w, e: Dictionary) -> String:
	return str(e.get("text", ""))


# ---------------------------------------------------------------- belief & social weights (mind.gd)

## First-hearing non-suspicion side effects when a reading enters a listener's ledger.
func on_reading_heard(_listener, _source, _entry: Dictionary, _fresh: bool) -> void:
	pass


## Day-tapered reluctance for non-info gifts that hide from the Demon (`-0.50` D1,
## `-0.30` D2, `-0.10` D3+), retaining a `-0.35` floor for the Warden.
func hides_from_demon_claim_term(day: int) -> float:
	if kind == "info":
		return 0.0
	var val: float = Tuning.Roles.HIDE_FROM_DEMON_CLAIM
	if day == 2:
		val = Tuning.Roles.HIDE_FROM_DEMON_CLAIM_D2
	elif day >= 3:
		val = Tuning.Roles.HIDE_FROM_DEMON_CLAIM_D3
	if id == "warden":
		val = minf(val, Tuning.Roles.WARDEN_HIDE_CLAIM_FLOOR)
	return val


## Day-tapered reluctance for ongoing info gifts (`-0.45` D1, `-0.20` D2, `0.0` D3+).
func ongoing_info_claim_term(day: int) -> float:
	if not is_ongoing_info():
		return 0.0
	if day <= 1:
		return Tuning.Roles.ONGOING_INFO_EARLY_CLAIM
	if day == 2:
		return Tuning.Roles.ONGOING_INFO_CLAIM_D2
	return 0.0


## Why `n` tells the town of this gift at this meeting whatever else weighs on it, or "" (`MindMeeting._public_claim_decision`, e.g. a
## Veteran who has survived an attack). Asked of evil bluffing the gift too, or waiting would give the bluff away.
func must_come_out(_w, _n) -> String:
	return ""


## Role-specific terms when `n` decides whether to publicly claim this role at a meeting (`Mind._public_claim_decision`).
func score_public_claim(w, n, parts: Dictionary) -> void:
	if RevealTiming.has(id):
		RevealTiming.score(w, n, id, parts)
		return
	var hide: float = hides_from_demon_claim_term(w.day)
	if hide != 0.0:
		parts["hides_from_demon"] = hide
	if is_ongoing_info():
		var ongoing: float = ongoing_info_claim_term(w.day)
		if ongoing != 0.0:
			parts["gift_keeps_giving"] = ongoing
	elif first_night:
		parts["one_shot_gift"] = Tuning.Roles.ONE_SHOT_GIFT_CLAIM


## Meeting plan M2c: what this role is still worth to the town if its holder survives
## the vote, as a bystander deciding whether to burn cover to save them sees it (the mirror
## of `score_reveal_cost`). Readings still to come are worth most; a one-shot gift that's
## been used, least. Override for roles whose value doesn't follow the defaults.
func score_protect_value(w, _holder, parts: Dictionary) -> void:
	var T = load("res://sim/tuning.gd").Meeting
	if is_ongoing_info():
		var days_left: float = maxf(0.0, float(T.PROTECT_VALUE_HORIZON_DAYS - w.day + 1))
		parts["readings_to_come"] = T.PROTECT_VALUE_ONGOING * clampf(days_left / float(T.PROTECT_VALUE_HORIZON_DAYS), 0.25, 1.0)
	elif kind == "protect":
		parts["protects_the_town"] = T.PROTECT_VALUE_PROTECTION
	elif first_night:
		parts["gift_spent"] = T.PROTECT_VALUE_SPENT
	else:
		parts["some_use_left"] = T.PROTECT_VALUE_OTHER


## Role-specific terms when `n` weighs the cost of revealing their gift (`Mind.reveal_cost`).
## Whether this gift's holder says aloud that doubting its reading of `night` means its gift may
## have been turned. Yes, unless the gift can mislead without being broken (the Seer).
func doubt_means_turned(_n, _night: int) -> bool:
	return true


func score_reveal_cost(w, n, parts: Dictionary) -> void:
	if RevealTiming.has(id):
		var not_yet: float = RevealTiming.cost(w, n, id)
		if not_yet > 0.0:
			parts["gift_keeps_giving" if is_ongoing_info() else "hides_from_demon"] = not_yet
		return
	var hide: float = hides_from_demon_claim_term(w.day)
	if hide != 0.0:
		parts["hides_from_demon"] = -hide
	if is_ongoing_info():
		var ongoing: float = ongoing_info_claim_term(w.day)
		if ongoing != 0.0:
			parts["gift_keeps_giving"] = -ongoing


## Role-specific terms when `n` computes their gift disclosure tier (`Mind._target_tier`).
func score_disclosure_tier(w, _n, gift_terms: Dictionary) -> void:
	var hide: float = hides_from_demon_claim_term(w.day)
	if hide != 0.0:
		gift_terms["hides_from_demon"] = hide
	if is_ongoing_info():
		var ongoing: float = ongoing_info_claim_term(w.day)
		if ongoing != 0.0:
			gift_terms["gift_keeps_giving"] = ongoing
	elif first_night:
		gift_terms["one_shot_gift"] = Tuning.Roles.ONE_SHOT_GIFT_CLAIM


## Role-specific vote reluctance when `v` votes on `nominee` (`Mind._vote_impl`, e.g. Martyr).
func score_vote_reluctance(_w, _v, _nominee: String, _base: float, _panic: float, _parts: Dictionary) -> void:
	pass


## A role's own lean toward nominating, added to a good nominator's score for each
## candidate (`MindMeeting._good_nomination_impl`). 0 for most roles.
func nomination_lean(_w, _n) -> float:
	return 0.0


## Role-specific reading defence when `d` defends against a reading `rd` by `src` (`Mind.defend`, e.g. Seer red herring).
func try_reading_defence(_w, _d, _src, _src_id: String, _rd: Dictionary, _mind, _workshop_ledger) -> Dictionary:
	return {}


# ---------------------------------------------------------------- night choices, day gifts & world events (mind.gd / world.gd / evil.gd)

## World setup hook called at case creation when this role is in play.
func setup_world(_w, _holder) -> void:
	pass


## Daytime gift execution hook called in `World._day_gifts()`.
func run_day_gift(_w, _holder, _mind, _evil) -> void:
	pass


## Whether a claimant's one-shot gift has done all it will, so the Demon no longer values
## killing them for it (`Evil._public_threat`; Michael, Nov 20). First-night gifts are
## handled there; the Chronicler and Coroner override this.
func kill_claim_spent(_w, _n) -> bool:
	return false


## The same, as the town can tell it from the public record alone on night `night`: only rules
## anyone knows, never the holder's private state (Codex on #1012). The judge's spared-suspicion
## reading uses it (Evil.public_claim_value). The Chronicler overrides it; the Coroner's spend
## turns on its private assignment, so the town can't tell, and it stays false.
func public_claim_spent(_night: int) -> bool:
	return false


## Whether poisoning a public claimant of this role tonight would stop anything (`Evil.gift_live_tonight`).
func gift_live_tonight(w, _n) -> bool:
	if first_night:
		return w.day == 0
	if requires_execution:
		return w.executed_today != ""
	return true


## Night or day target selection hook for good holders.
func pick_targets(_w, _n, _mind):
	return null


## Score modifiers for `Mind.consider_gift_request` when the player asks `n` to use their gift on `targets`.
func score_gift_request(_w, _n, _targets: Array, _top: String, _parts: Dictionary, _mind) -> void:
	pass


## Counter-proposal line when `n` refuses the player's gift request because they prefer `top`.
func counter_gift_request(_w, _n, _targets: Array, _top: String) -> String:
	return ""


## Format `targets` for the player's gift request prompt/response.
func request_target_text(w, targets: Array, _block_name_fn: Callable) -> String:
	return " and ".join(PackedStringArray(targets.map(func(t): return w.by_id[t].name)))


## Generate a night/day reading entry (`{data, true, text, why?}`) for a good holder `n`.
func generate_reading(_w, _n, _ctx: Dictionary, _mind) -> Dictionary:
	return {}


## Generate a fabricated bluff reading entry (`{entry: {data, text}, why: String}`) for an evil bluffer `n`.
func generate_bluff_reading(_w, _n, _plan: Dictionary, _s: String, _mate, _asked: Array) -> Dictionary:
	return {}


## Generate a fabricated dead victim's reading for an evil Medium bluff (`Evil._fake_dead_reading`).
func fake_medium_reading(_w, _n, _dd, _s: String, _sg, _d, _goods: Array, _other: Callable, _e: Dictionary, _demon_implicated: bool) -> Dictionary:
	return {}


## Other plausible readings this gift's bluff could give instead of `entry` (data and its
## spoken text, in this role's own words), for a liar whose first reading would point the
## town at itself or a teammate (FabricationCheck; Michael, Nov 17): [{"entry", "why"}].
## Default: none, so the reading is held back and checked again the next day.
func bluff_alternatives(_w, _n, _plan: Dictionary, _s: String, _mate, _entry: Dictionary) -> Array:
	return []


## People a bluff can name with nothing to fear: alive, not the teller, not on its team.
func bluff_bystanders(w, n) -> Array:
	return w.living().filter(func(m): return m != n and not m.is_evil()).map(func(m): return m.id)


## A few of `alts`, in a seeded order (each is judged in full, so the list stays short).
func cap_alternatives(w, alts: Array, limit: int = 6) -> Array:
	return w.shuffled(alts).slice(0, limit)


## Hook called in `Evil.make_fake_info` when an evil bluffer has agreed to a player gift request.
func on_evil_agreed_request(_w, _n, _asked: Array) -> void:
	pass


## Whether a good holder `v` survives a demon attack through their own gift (`World.attack_outcome`).
func survives_demon_attack(_v) -> bool:
	return false


## Hook called when a holder survives a demon attack (`World._veteran_survives`).
func on_survive_attack(_w, _v) -> void:
	pass


## Execute gallows substitution when `holder` dies in `saved`'s place (`World._martyr_dies`).
func on_substitute_execution(_w, _holder, _saved, _res: Dictionary, _mind) -> void:
	pass


## Hook called when a holder of this role is executed (`World.execute`, e.g. Revenant curse).
func on_executed(_w, _n, _res: Dictionary, _mind) -> void:
	pass


## Whether an evil teammate `v` should vote to let `nom_n` hang (`Evil.evil_vote`, e.g. Revenant with totem).
func should_evil_vote_to_hang(_w, _nom_n, _v) -> bool:
	return false


## Whether `holder` rises to replace an executed Demon (`World.execute`, e.g. Scion).
func can_promote_to_demon(_holder, _alive_before: int) -> bool:
	return false


## Promote `holder` to Demon (`World._scion_rises`).
func promote_to_demon(_w, _holder) -> void:
	pass


# ---------------------------------------------------------------- alibis, sightings & gift answers (mind.gd)

## Whether `n` has a logged gift outing on `night` (used by Mind._gift_outing).
func has_gift_outing(_n, _night: int) -> bool:
	return false


## Pre-gate check in `Mind._public_sighting_allowed` before standard night-account checks.
## Returns 0 for no pre-gate, 1 to allow immediately, or -1 to disallow immediately.
func check_public_sighting_pregate(_w, _n, _b: Dictionary, _mind) -> int:
	return 0


## Whether an evil bluffer claiming this role can publicly volunteer sighting `b` at a meeting.
func public_sighting_allowed(_w, _n, _b: Dictionary) -> bool:
	return false


## Custom tier-4 gift answer (e.g. Warden reporting guarded doors instead of info_log readings).
## Returns `{}` if standard `info_log` reading disclosure should run, or `{"lines": ..., "facts": ...}` if handled.
func answer_gift_custom(_w, _n, _first_time: bool, _tier: int, _lines: Array, _facts: Array, _mind, _night_name_fn: Callable, _block_name_fn: Callable) -> Dictionary:
	return {}


## What `n` believes it did with its gift and would tell neighbours of, though nothing is in its log (a Sexton's bell, rung with a broken gift).
func unlogged(_w, _n) -> Array:
	return []


## Asked in private about a gift that gives no readings: whether `n` tells what it has done with it, adding the line and card, instead of saying
## that the gift tells it nothing (the Sexton's bell). `open`: it would tell a reading.
func tell_done(_w, _n, _open: bool, _lines: Array, _facts: Array, _mind) -> bool:
	return false


## Whether a claimant of this role uses their night-duty alibi on night `nd`.
func uses_night_duty_alibi(_w, _n, _nd: int, _was_out: bool) -> bool:
	return false


## Whether this role's duty story for night `nd` puts a claimant out of the house (a
## claimant who was out). Default: whenever the duty alibi is used. Roles whose duty story
## can still be "home" (the Warden before its first night) narrow it.
func duty_explains_outing(w, n, nd: int) -> bool:
	return uses_night_duty_alibi(w, n, nd, true)


## Whether `n`, claiming this gift, has told the town something and is keeping more back that it could be asked for.
func keeps_back(_n) -> bool:
	return false


## `n` lets out what it keeps back: a reading to share by the usual ways. `_key`: "asked", or "last" (up for hanging, or its last words).
func tell_kept(_w, _n, _why: String, _key: String = "asked") -> void:
	pass


## A bluffer leaves this gift for another: nothing it kept back under it may still come out.
func drop_kept(_n) -> void:
	pass


## A made-up reading for a night evil was seen out on `block`, for a claim changed to this gift: one that has it there
## (Evil.backfill_reading). {} where the gift's ordinary made-up reading says nothing of where it was.
func bluff_reading_at(_w, _n, _block: String) -> Dictionary:
	return {}


## Night-whereabouts alibi for a claimant of this role on night `nd`.
## Returns `{"handled": true, "line": Dictionary, "fact": Dictionary, "vantage": String, "how": String}` or `{}`.
func night_duty_alibi(_w, _n, _nd: int, _was_out: bool, _block: String, _mind, _block_name_fn: Callable) -> Dictionary:
	return {}


## If non-empty, withholds night sightings in `Mind.answer_night` with the returned spoken line (e.g. undisclosed Night Watch report).
## True when the gift's night result is the night's sightings themselves (the Night
## Watch), so "ask night" tells it through those rather than as a reading.
func night_result_in_sightings() -> bool:
	return false


func withholds_night_sightings(_n, _nd: int, _mind) -> String:
	return ""


## Asked where they were on night `nd`, with a true outing to account for and no claim
## yet: "reveal" (tell of it, claiming the gift), "withhold" (refuse; never a lie) or ""
## (the usual hiding logic). `public`: at the podium rather than in private (Sexton).
func honest_outing(_w, _n, _nd: int, _mind, _public: bool) -> String:
	return ""


## Whether `n` may tell someone this unshared reading of theirs now (gossip, chat).
## Sexton: not the toll while the bell holds (DESIGN: they keep it to themself).
func may_share_reading(_w, _n, _entry: Dictionary) -> bool:
	return true


## Whether someone who was told this reading of theirs in private may pass it on yet (Coroner: not whom it chose, while they live).
func may_pass_on(_w, _entry: Dictionary) -> bool:
	return true


## What `n` has said by this gift that isn't kept among its readings (Coroner: whom it chose, told before they died).
func told_apart(_n) -> Array:
	return []


## Lines added once `n` has told the town this reading (Coroner: a reader who isn't on its list).
func after_public_reading(_w, _n, _entry: Dictionary, _lines: Array, _facts: Array, _mind) -> void:
	pass


## Lines and cards added when `n` comes out with this role before the town (Sexton: the toll).
func on_public_claim(_w, _n, _lines: Array, _facts: Array, _mind) -> void:
	pass


## At a meeting, for someone already out with this (good) role: anything new to tell the
## town that isn't a reading (Sexton: a toll since the claim, once the bell has worn off).
func on_public_update(_w, _n, _lines: Array, _facts: Array, _mind) -> void:
	pass


## Lines and cards as `n`, already out with this role, answers a nomination (Warden: that the person it guarded was killed).
func on_nominated(_w, _n, _lines: Array, _facts: Array, _mind) -> void:
	pass


## At a meeting, for an evil NPC out (or coming out) as this role's bluff: what a real holder
## would tell the town that isn't a reading, on the same timing (Sexton: a faked toll).
func on_bluff_public(_w, _n, _lines: Array, _facts: Array, _mind) -> void:
	pass


## Evil has just taken this role as its bluff in place of another: make up what it will say of a night it was seen out (Sexton: its toll).
func on_taken_as_cover(_w, _n) -> void:
	pass


## Evil bluffing this role has told the town it was home on `night`: a story of being out then that nobody has heard goes (Sexton: its toll).
func on_home_told(_w, _n, _night: int) -> void:
	pass


## A public account of night `nd` given under this role's duty alibi (the podium press).
## Sexton: telling of the toll before the town means evil now knows the bell rang.
func on_public_duty_account(_w, _n, _nd: int) -> void:
	pass


## Optional override for `reported` night sightings in `Mind.answer_night` and the podium
## (e.g. evil Night Watch matching fake watch report). `reported` is the list already
## filtered for the night asked, teammates and vantage; narrow it rather than rebuild it.
func override_night_sightings(_w, _n, _nd: int, _reported: Array = []) -> Dictionary:
	return {}


## Pressed-night reconfirmation line for a duty/guard/watch fact in `Mind._answer_pressed_night`.
func pressed_night_line(_w, _n, _fact: Dictionary, _night: int, _when: String, _alternate: bool, _block_name_fn: Callable) -> String:
	return ""


## Template slots for voiced `pressed_<role>_night` / `pressed_<role>_night_alt` delivery.
func pressed_night_slots(_w, _n, _fact: Dictionary, _night: int, _when: String, _block_name_fn: Callable) -> Dictionary:
	return {}
