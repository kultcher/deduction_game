## Centralized gameplay and solver balancing parameters for Demonologist.
##
## Architecture:
## - Pure data (`extends RefCounted` with zero `preload(...)` dependencies) so any script in
##   `sim/`, `sim/roles/`, `workshop/`, or `game/` can safely `preload("res://sim/tuning.gd")`
##   (or access `C.Tuning`) without circular preload chains.
## - Organized into 9 domain inner classes (`Setup`, `Roles`, `Mind`, `Trust`, `Social`,
##   `Meeting`, `Dialogue`, `Evil`, `Workshop`) matching `tuning_catalogue.md`.
## - Existing `const` names on `C`, `Mind`, `MindMeeting`, `Evil`, `CaseEval`, `Roles`,
##   `Activity`, `Public`, and `Speech` remain aliased to `Tuning.*` for backward compatibility.
extends RefCounted


# ---------------------------------------------------------------- 1. World Setup, Movement & Night Traces
class Setup:
	## Case sizes: townsfolk (one carries the secret), minions, demon.
	const SETUPS = {
		7: {"town": 5, "minions": 1, "secrets": 1},
		10: {"town": 7, "minions": 2, "secrets": 1},
	}

	## Rule & mechanic toggles
	const SHADOW_SELF = true
	const INFO_BEFORE_KILL = true
	const DEFENCE_MOVES = true
	const SHARED_EXECUTION_PRIORITY_WEIGHT = 0.22

	## Marked registration probabilities
	const MARKED_EVIL_CHANCE = 0.5
	const MARKED_DEMON_CHANCE = 0.5
	const MARKED_CHECK_CHANCE = 0.65  # the judge: a gift that checks a Marked soul gets a false evil or Demon reading "more often than not, but by no means a guarantee" (Michael, Dec 6): the Seer, Augur, Gravedigger, Coroner, Archivist, Monitor and the counting gifts; the sim draws the two above (Quill, Storyteller batches)
	const GRAVEDIGGER_MARKED_EVIL_CHANCE = 0.3  # the sim's own rate for the Gravedigger and Coroner; the judge reads MARKED_CHECK_CHANCE (Michael, Dec 6)

	## Schedule & relationship generation
	const EXTRA_WORK_SHIFT_CHANCE = 0.0  # Nov 10: everyone works a single shift (was 0.3)
	const LEGACY_EXTRA_SHIFT_DRAW = 0.3  # the old roll, kept only so setup draws stay aligned
	const FRIEND_PAIR_CUTOFF = 0.2
	const RIVAL_PAIR_CUTOFF = 0.32

	## Initial NPC-to-NPC suspicion & trust priors
	const INITIAL_SUSPICION_BASE = 0.1
	# Bonds live in npc_trust only (Oct 30, docs/social_trust_pass.md): no suspicion offset.
	const INITIAL_SUSPICION_RIVAL = 0.0
	const INITIAL_SUSPICION_FRIEND = 0.0
	const INITIAL_TRUST_BASE = 0.5
	const INITIAL_TRUST_JITTER = 0.05
	const INITIAL_TRUST_RIVAL = -0.25
	const INITIAL_TRUST_FRIEND = 0.25

	## Initial NPC-to-Player trust prior
	# Starting rapport no longer depends on Privacy (Oct 30): the old mean at privacy 0.5.
	const PLAYER_TRUST_BASE = 0.425
	const PLAYER_TRUST_OPENNESS_SCALE = 0.0
	const PLAYER_TRUST_JITTER_MIN = -0.05
	const PLAYER_TRUST_JITTER_MAX = 0.1
	const PLAYER_TRUST_MIN = 0.1
	const PLAYER_TRUST_MAX = 0.9

	## First-hand knowledge weight of an NPC's own true gift
	const OWN_ROLE_CLAIM_WEIGHT = 1.5

	## Conversation & movement rates
	const IDLE_HAUNT_CHANCE = 0.4
	# Learning a haunt by seeing someone idle there, on this many different days (the tavern
	# takes more: in the evening much of the town goes there anyway).
	const HAUNT_SIGHTING_DAYS = 2
	const HAUNT_SIGHTING_DAYS_TAVERN = 3
	const TOWN_HALL_USES_PER_CASE = 3
	const PAIR_SILENCED_WEIGHT = 0.02
	const PAIR_TRUST_PIVOT = 0.3
	const PAIR_TRUST_SLOPE = 2.0
	const PAIR_MAX_WEIGHT = 2.0
	const PRE_PHASE_CHAT_CHANCE = 0.65
	const POST_PHASE_PAIR_MULT = 0.4
	const SAME_BLOCK_SIGHTING_CHANCE = 0.4

	## Night sightings & crime scene traces
	const NIGHT_SIGHTING_STREET_CHANCE = 0.5
	const NIGHT_SIGHTING_WINDOW_CHANCE = 0.15
	const NIGHT_NEIGHBOUR_ALIBI_CHANCE = 0.2
	# tuning-index: removal-candidate
	const MISLEADING_TRACE_CHANCE = 0.4  # retired structured-trace era constant (kept for compatibility)
	const TRACE_TOKEN_PROB = 0.67
	const TRACE_CAST_BAND_LO = 0.6
	const TRACE_CAST_BAND_HI = 0.85
	const TRACE_LOCATIONS_BASE_WEIGHT = 3.5
	const TRACE_CONNECTION_BASE_WEIGHT = 0.0
	const TRACE_FRESH_FAMILY_WEIGHT = 1.25
	const EXTRA_TRACE_CHANCE = 0.45
	const TRACE_MATCH_WEIGHT = 3.0
	const TRACE_UNKNOWN_WEIGHT = 1.6
	const TRACE_CONTRADICT_WEIGHT = 1.0
	const TRACE_CONNECTION_MISS_WEIGHT = 1.5
	const TRACE_PASSER_PRIOR_FLOOR = 0.05
	const NIGHT_PRESSURE_DECAY = 0.6
	const PSYCH_EVIL_TEAMMATE_TRUST_PROB = 0.75


class Storyteller:
	const BAG_CANDIDATES = 10
	const BLUFF_CANDIDATES = 8
	const SEATING_CANDIDATES = 8
	const BASE_SCORE = 10.0
	const SCORE_FLOOR = 0.5
	const SOFTMAX_TEMP = 2.5

	# Stage 2: Town Bag (conditioned on Challenge)
	const ONGOING_INFO_BELOW_FLOOR = -3.0
	const ONGOING_INFO_CRITICAL = -5.0
	const EVIL_ID_EXCESS = -2.5
	## Both posthumous evil-identifiers (Coroner, Gravedigger) in one town: their own,
	## much softer pool, apart from EVIL_ID_EXCESS (Michael, Dec 4).
	const POSTHUMOUS_EVIL_ID_EXCESS = -1.0
	const PASSIVE_EXCESS = -2.0
	const SEXTON_NO_TARGET = -2.0
	const MEDIUM_LOW_INFO = -1.5
	const DELUSIONAL_THIN_TOWN = -3.5
	const DELUSIONAL_POISONER_THIN = -1.0  # Dec 4: was -2.0 (Michael: hold the Poisoner back less)
	const MARKED_ZERO_READERS = -6.0
	const MARKED_ONE_READER = -4.0

	# Stage 3: Evil Bluff Pool
	const BLUFF_ACTIVE_INFO = 2.5
	const BLUFF_NO_INFO = -3.0
	const BLUFF_QUIET_PAIR = 1.5
	const BLUFF_WALKER_COVER = 2.5
	const BLUFF_NO_WALKER_COVER = -2.5
	const BLUFF_BRICKED_EXCESS = -2.5
	## A set with a first-night role beside its walking and ongoing-info ones (Michael, Dec 24): liked about as much as walker cover.
	const BLUFF_FIRST_NIGHT = 2.5

	# Stage 4: Map Seating & Unrequited Beloved
	const EVIL_CLUSTER_10 = -4.0
	const EVIL_CLUSTER_7 = -2.5
	## A Demon that walks living on the Monitor's street: a heavy lean against it, but not a rule (Michael, Dec 28; -5 approved Dec 29). It comes to about 1 town in 38, from 1 in 6 by chance.
	const DEMON_BY_MONITOR = -5.0
	const UNREQUITED_CROSS_BLOCK = 2.5
	const UNREQUITED_SAME_BLOCK = -2.5

	# Phase 2: the Storyteller's hand during play (sim/storyteller.gd; Michael, Dec 6).
	## The last night the Storyteller leans: night 0 (setup and the first night) leans evil,
	## nights 1 and 2 read the town, and from night 3 on it's neutral (Michael, Nov 29).
	const LEAN_LAST_NIGHT = 2
	## Lean evil when at least this many of the town's top three suspects are evil (or the
	## Demon leads). A hanged evil counts as one of the three (Michael, Nov 29).
	const LEAN_EVIL_TOP3 = 2
	## While leaning, the share of choices made the lean's way; the rest are drawn evenly.
	## "Default leans are modest" (Michael, Dec 4); 0.65 to "see how that feels" (Michael, Dec 6).
	const LEAN_SHARE = 0.65
	## The same for setup and first-night choices. They lean as often as choices in play (Michael,
	## Dec 7: his Dec 6 "don't all lean" was miscommunicated; it was 0.36, about one per case). A
	## 10-NPC case averages 2.8 setup choices (2.4 at 7 NPCs; tools/measure_storyteller_choices.gd),
	## so about two per case lean.
	const SETUP_LEAN_SHARE = 0.65
	## A Marked soul's registration for each reader (batch 1: Seer, Gravedigger, Coroner,
	## Archivist): neutral draws at the
	## judge's Setup.MARKED_CHECK_CHANCE (0.65); leaning evil and good set the rate directly
	## (Michael, Dec 6: "an evil lean pushes above"; 0.65 / 0.80 / 0.50, his decision).
	const MARKED_CHECK_EVIL = 0.8
	const MARKED_CHECK_GOOD = 0.5
	## A mistaken reading under a neutral lean is plausible (a plausible Minion, a real evil's
	## bluff) about this share of the time, and wrong but not wildly so the rest (Michael, Dec 6:
	## "about half"; confirmed Dec 8).
	const MISTAKEN_PLAUSIBLE_SHARE = 0.5
	## A broken Seer's yes-or-no comes out wrong this often under a neutral lean, so poison
	## usually does something without making the answer simply invertible (Michael, Dec 6).
	## Also every other broken yes-or-no gift: the Surveyor, Magistrate and Registrar (Michael, Dec 7).
	## And the Night Watch (Michael, Dec 24).
	## Leaning evil, a gift with an answer of its own gives that instead (the Surveyor's only for an
	## all-good block; Michael, Dec 22).
	const SEER_BROKEN_WRONG = 0.75
	## A sound Night Watch speaks for someone evil is framing only once the frame works: the living good suspect them, on average, at
	## least this many times as much as they do the living in general (Michael, Dec 26). Suspicion isn't a chance of being evil, so a
	## fixed floor says little: everyone starts at 0.10, and even evil people average 0.13 when nobody plays.
	const FRAME_WORKS_RATIO = 2.0
	## A broken Gravedigger or Coroner reading a Martyr who died in someone's place (proven before
	## the town) still names the Martyr, but this often names a wrong, good role instead (Michael,
	## Dec 11: "Poison/Delusion should keep a small chance to show something incorrect"). Never
	## under an evil lean, when it always names the Martyr (Michael, Dec 11: "don't use this chance
	## during an evil lean").
	const MARTYR_BROKEN_WRONG = 0.1
	## Leaning good (the Friendly setting), how likely each kind of soul is to be the Seer's Red Herring,
	## against the others (Michael, Dec 22: "weight heavily against the most powerful/high priority
	## roles"; "fine if it goes on the Martyr sometimes, but other than that prefer first-night roles
	## or 'soft' info roles like the Psychologist"). The kinds are read from what a claim of the role
	## is worth to the Demon (Evil.public_claim_value; Seer.red_herring_good_weight):
	## - soft: information worth less than an ordinary gift, on someone who doesn't walk at night;
	## - martyr; middle: everyone else;
	## - strong: worth an identifier's claim or more (Night Watch, Dowser, Confessor).
	const RED_HERRING_GOOD_WEIGHTS = {"soft": 1.0, "martyr": 0.5, "middle": 0.5, "strong": 0.15}
	## A broken Augur's level is wrong this often (Michael, Dec 6: it mirrors the Seer).
	const AUGUR_BROKEN_WRONG = 0.75
	## A broken Coroner's reading (Michael, Dec 26): how often its list is wrong, and how often a wrong list has their side wrong as well ("about
	## half"). One roll for both, so one time in four it's all true.
	const CORONER_BROKEN_WRONG = 0.75
	const CORONER_BROKEN_SIDE = 0.5
	## The Storyteller names the Revenant as an Archivist's Minion this much as often as any other
	## Minion, whatever the lean: named, it's rarely voted on and its curse never fires (Michael,
	## Dec 7).
	const ARCHIVIST_REVENANT_WEIGHT = 0.25
	## A broken Archivist's pair holds someone evil this often, when the Storyteller doesn't lean evil: the Demon, or a Minion with
	## another role than the one named, so it's still wrong. Without it, working out that the reading was broken would prove both
	## people good (Michael, Dec 27; docs/roles/archivist.md).
	const ARCHIVIST_BROKEN_EVIL = 1.0 / 3.0
	## A soul whose gift proves itself before the town (the Martyr) lands in a Clerk's, Archivist's
	## or Chronicler's reading this much as often as it otherwise would, whatever the lean and
	## whether the gift is whole or broken: one role shouldn't solve another. A Chronicler holds
	## back anyone already proven good the same way. Rare, never barred, so a pair doesn't rule
	## the Martyr out (Michael, Dec 10; playtest 73881, note 3).
	const PROVES_ITSELF_WEIGHT = 0.1
	## From this day on the Changeling isn't a plausible Minion for a mistaken Gravedigger: no
	## odd night sightings by then has likely ruled it out (Michael, Dec 6). Proposed.
	const CHANGELING_IMPLAUSIBLE_FROM_DAY = 3


# ---------------------------------------------------------------- 2. Role Definitions & Per-Role Strengths
class Roles:
	## The Confessor's summons (docs/design/confessor_rework.md): the chance it meets the
	## summoned at their workplace; otherwise at one of their two haunts, each equally likely.
	## An even third each (Michael, Nov 28, after the measured table on #617; first "about
	## half"). The sim and the judge read it.
	const CONFESSOR_SUMMON_WORKPLACE = 1.0 / 3.0
	## A broken Monitor reports "someone walked" this often when someone non-evil walked past
	## (`sim/roles/monitor.gd` uses `1.0 - this` for "nobody walked"), also the evil/broken
	## baseline numerator (`q = rate / S`) in `LiveActivity.cs` and `live_activity_profiles.gd`.
	## Passed to `workshop/cs/LiveActivity.cs` via `SolverBackend.sync_tuning()`.
	const MONITOR_BROKEN_WALKED_CHANCE = 0.6
	## Default public-claim / reveal-cost / disclosure-tier modifiers (`sim/role_def.gd`)
	const HIDE_FROM_DEMON_CLAIM = -0.5
	const HIDE_FROM_DEMON_CLAIM_D2 = -0.3
	const HIDE_FROM_DEMON_CLAIM_D3 = -0.1
	const WARDEN_HIDE_CLAIM_FLOOR = -0.35
	const ONGOING_INFO_EARLY_CLAIM = -0.4  # Nov 10: was -0.45 (case 12926's day-1 wall)
	const ONGOING_INFO_CLAIM_D2 = -0.2
	const ONE_SHOT_GIFT_CLAIM = 0.3

	## Per-role tuning blocks (`sim/roles/*.gd`)
	## A hidden Confessor coming forward to vouch for one it called (sim/confessor_excuse.gd):
	## early_vouch_cost counts against it on the second day (and before), half on the third,
	## nothing from the fourth (Michael, Nov 29: more withholding early; value approved by him).
	const CONFESSOR = {
		"early_vouch_cost": 0.6,
	}

	const SEER = {
		"red_herring_defence_eff": -0.12,
		"focus_base": 0.3,
		"focus_insight_scale": 0.5,
		"sharp_insight_threshold": 0.6,
		"req_already_wondering": 0.3,
		"req_doubting_friend": -0.25,
		"req_already_looked": -0.3,
		"bluff_clear_mate_prob": 0.4,
	}

	const WARDEN = {
		"quiet_night_effect": -0.15,
		"quiet_night_claim_weight": 0.06,
		"pick_noise": 0.3,
		"pick_trust_scale": 0.8,
		"pick_susp_scale": 0.5,
		"pick_pref_scale": 1.2,
		"req_trust_scale": 1.0,
		"req_susp_scale": 1.0,
		# A save the Warden believes in, as a reason to claim at the meeting (Michael, Nov 20;
		# 0.3 approved Nov 20). It offsets most of the Warden's hiding floor.
		"save_claim_bonus": 0.3,
		"bluff_save_mate": 0.25,      # evil's Warden claims its save at a suspected teammate's door, when one fits (Michael, Dec 31)
		# On a night somebody was killed, evil's Warden says the victim was the one it guarded, when the door fits where it was. A
		# real one hardly ever has such a night to own up to (0 of 73 nights counted): "1 in 30" (Michael, Jan 1).
		"bluff_lost_door": 1.0 / 30.0,
	}

	const DOWSER = {
		# A bluffing Dowser's answer (sim/roles/dowser.gd generate_bluff_reading; triage 6).
		"bluff_small_yes": 0.25,      # a crowd of 2 or 3 without the frame: "yes" (Michael, Dec 31)
		"bluff_pad_prob": 0.75,       # a crowd of 4+, the frame there or not: "yes" (Michael, Dec 31: "no" about 1 in 4)
		"ally_hot_heat": 0.35,        # a teammate this hot (Evil.public_heat) isn't pointed at in a crowd of 2 or 3; the Warden's bluff reads it too
	}

	# tuning-index: removal-candidate
	const HEARTHWITCH = {
	}

	# tuning-index: removal-candidate
	const CLERK = {
		# How much slower a careful Clerk is to claim before the town while it hasn't yet had a word with the pair, when the gift it names is one
		# that hides (Michael, Dec 26; docs/roles/clerk.md). At full care; a careless one isn't slowed. Value approved by Michael, Dec 29.
		"pair_first_claim": 1.6,
		# How much likelier the two are to fall into talk, at full care, on the scale of World.pair_weight. Value approved by Michael, Dec 29.
		"pair_first_talk": 2.0,
	}

	## The Gainsayer (docs/roles/gainsayer.md; Michael, Dec 24; experimental).
	const GAINSAYER = {
		# A Marked soul is named only when the Mark doesn't register as the Demon, at the Mark's own rates
		# (Quill, Dec 24; adopted by Michael): no number of its own.
		# Friendly's weighted draws (Quill, Dec 24; adopted by Michael): ruling out the Poisoner or
		# Delusional, and clearing a good soul over a Minion, this many times as likely as the rest; and a
		# broken Friendly reading falsely rules out the Changeling or the Scion this many times as likely.
		# A starting point (accepted by Michael, Dec 25).
		"friendly_weight": 2.0,
		# How often it keeps the burden fact back at first (Michael, Dec 24: "sometimes"). A bluffer keeps
		# it back as often, or holding back would prove someone good (Beadle). "Make it ~2 in 3" (Michael, Dec 31); it was 0.35.
		"hold_back_chance": 0.67,
		# The day it tells a burden fact it kept back, if nothing said has brought it out sooner (Michael, Dec 31); a day sooner with seven people.
		"kept_until_day": 3,
		# An evil bluffer's person fact: the Demon this share of the time (a bluffer who isn't the Demon),
		# a fellow Minion the next share, and otherwise a good soul (Beadle, adopted by Michael, Dec 24): when it
		# comes out, one worth little to the Demon where it can (Michael, Dec 24).
		# Starting points (accepted by Michael, Dec 25).
		"bluff_demon_share": 0.2,
		"bluff_mate_share": 0.1,
		# A bluffer guessing the burden (no Ill-Omened on the script) names Delusional about half the time
		# (Beadle, adopted by Michael, Dec 24): always would give bluffers away.
		"bluff_delusional_share": 0.5,
		# With the Ill-Omened on the script but not in play, a bluffer says "nobody is Ill-Omened" about this often, and
		# otherwise guesses another burden (Michael, Dec 25: always was a tell).
		"bluff_omen_share": 0.5,
		# A broken reading under the evil lean names a good soul as the person about this often (never
		# evil's Demon frame), so proving the gift broken doesn't prove the cleared person evil (Michael,
		# Dec 24). Only where the reading's other facts leave room for a truth.
		"broken_person_good_share": 0.25,
	}
	const ARCHIVIST = {
		# A healthy Archivist's pair can hold the Marked when it registers evil
		# (Setup.MARKED_EVIL_CHANCE). Then it names a real in-play Minion's role this often, and
		# otherwise any Minion role on the script. The judge prices a Marked-explained pair from
		# the same two numbers (RoleConstraints, the Archivist's Marked weight) (Michael, Dec 4).
		"marked_real_role_chance": 0.75,
		# A made-up reading names a Minion on the script that isn't in play this often, so the lie doesn't tell the town which Minion to look for
		# (Michael, Dec 27; docs/roles/archivist.md, "Evil's side").
		"bluff_absent_role_chance": 0.667,
		# With another Minion in play, a made-up reading names the Revenant this often: seldom, since the town is afraid to hang whoever is named as it,
		# but if it never did, an Archivist who names it could only be honest (Michael, Dec 27; docs/roles/archivist.md, "Evil's side").
		"bluff_revenant_chance": 0.1,
	}

	const GRAVEDIGGER = {
		"marked_evil_chance": Setup.GRAVEDIGGER_MARKED_EVIL_CHANCE,
		# A good Gravedigger always leans a little toward nominating and voting to hang, since
		# its gift reads the hanged and is best with a hanging every day. It never says why
		# (Michael, Nov 17: a hidden motive, kept modest; Nov 21: 0.08, and permanent).
		"hanging_lean": 0.08,
		"trust_backed_innocent": -0.06,
		"trust_proven_right_base": 0.08,
		"trust_proven_right_insight": 0.06,
	}

	const NIGHTWATCH = {
		"req_already_wondering": 0.3,
	}

	# tuning-index: removal-candidate
	const RUMORMONGER = {
	}

	const MEDIUM = {
		"relay_reading_scale": 0.6,
		"dead_suspicion_min": 0.35,
	}

	const VETERAN = {
		"quiet_night_effect": -0.06,
		"quiet_night_claim_weight": 0.025,
		"bluff_stopped_attack": 0.4,  # evil's Veteran claims the attack a Warden turned away (Michael, Dec 31: 2 times in 5)
	}

	## The Martyr's public declaration (docs/design/martyr_rework.md; Michael, Nov 22 and 28;
	## thresholds approved by Michael Nov 29, via Seneschal; retuned Dec 1). At the meeting's end,
	## once a hanging is decided, a good Martyr declares for the condemned when it trusts them at
	## least trust_min and believes them good at least the bar: sure_start with the whole town,
	## falling in a line to sure_end as the living fall to four. The bar rises by spent_gift for a
	## condemned whose claimed gift was first-night-only, falls by it for an ongoing reader, and
	## falls by a player-credibility bump when the player votes no (player_no_base at starting
	## credibility 0.5, scaling linearly to player_no_max at 0.9, clamped at 0 below).
	## Never for one of its top_suspects most suspected, once it thinks them suspect_from or more likely
	## evil (Michael, Dec 10): early on, with suspicion spread thin, it stays open to anyone it trusts;
	## late, a near tie rules out both.
	## An evil NPC given the Martyr as its bluff settles once per nominee and day whether to declare for a
	## good one, and votes no so it still can (Michael, Dec 31). One that stops to think (as evil checks its
	## other lies) always means to for a frame, and otherwise only if the vote is close: just enough hands,
	## or up to close_over more. With a claimed Gravedigger alive it goes ahead only bluff_gravedigger of the
	## time at average_confidence (the cast's mean), rising by bluff_gravedigger_confidence per point of
	## Confidence. A careless one means to bluff_chance of the time.
	const MARTYR = {
		"trust_min": 0.45,
		"sure_start": 0.60,
		"sure_end": 0.40,
		"spent_gift": 0.1,
		"top_suspects": 2,
		"suspect_from": 0.5,
		"player_no_base": 0.03,
		"player_no_max": 0.12,
		"bluff_chance": 0.3,
		"close_over": 1,
		"bluff_gravedigger": 0.2,
		"bluff_gravedigger_confidence": 0.4,
		"average_confidence": 0.58,
	}

	const SEXTON = {
		"toll_few_left": 0.35,
		"toll_per_dead": 0.1,
		# One that thinks saves the bell for a night that matters (Michael, Dec 31; the numbers, Jan 1: "Approve both", as a starting point).
		"toll_waits": 0.6,      # how hard it holds on, on a night with nothing to ring for
		"toll_hanging": 0.8,    # somebody it suspects may hang tomorrow; for evil's fake, its Poisoner struck a reader
		"toll_reading": 0.45,   # somebody it trusts reads tonight
		"toll_suspects": 0.3,   # how likely evil it must think whoever may hang
		"toll_talked_of": 0.3,  # and how much the town has talked against them: two or three accusations
		"toll_trust": 0.6,      # how far it trusts that reader
		# How the town expects a real one to ring (rung_by), from 28 ten-person games: the share of Sextons that wait, and of nights with each reason to ring.
		"toll_sharp_share": 0.45,
		"toll_hanging_nights": 0.25,
		"toll_reading_nights": 0.3,
		"toll_sure_at_most": 0.9,  # never surer than this that a real one has rung (Lantern)
		# Telling of the toll. The bell is not public: the Sexton keeps it quiet while the
		# suppression runs (the toll night and the day after), then is open about it from
		# the morning after that. Pressure, a nomination or the podium make them tell early.
		"reveal_early_base": -1.1,
		"reveal_early_pressure": 2.2,
		"reveal_early_nominated": 1.6,
		"reveal_early_podium": 0.9,
		"reveal_early_trust": 0.8,
	}

	const REGISTRAR = {
		"public_threat_bonus": 0.75,  # the Demon's extra interest in a claimed Registrar (was the Seer's 1.0 x 0.75)
		## A bluffing (evil) Registrar checking a good soul whose claimed gift is on its register
		## calls the claim a lie ("they hold none of those roles") rather than confirming it when
		## the case for it reaches this (Michael, Dec 7): how much the claimant threatens evil
		## (what evil knows of them, and a shared reading of theirs naming one of evil), plus how
		## much the town already doubts them (its heat), plus the Registrar's boldness (Confidence
		## above even), less the Registrar's own heat. Never when another claimed Registrar could
		## check the claim. Evil's scapegoat is always called a liar, as before.
		"bluff_incriminate_min": 1.0,
	}

	const PSYCHOLOGIST = {
		"conversation_nudge": 0.5,
		## Evil's bluff (docs/roles/psychologist.md, Part 3, rows 3 and 5). How often it names the lie of a teammate hanged that day, or past
		## saving, when it heard one: "usually", 3 times in 4 (Michael, Dec 31).
		"bluff_bus_chance": 0.75,
		## With nobody to bus or frame, how often it says nothing was false: "about 1 night in 4 on Day 1, and 1 in 10 after" (Michael, Dec 31).
		"bluff_none_false_day1": 0.25,
		"bluff_none_false_later": 0.1,
	}

	## A Surveyor bluffer speaking of the block its frame shares with the Demon says "same" this often, "mixed"
	## the rest (Michael, Dec 22), against 35% beside any other teammate. On a block of just the two it never says
	## "mixed" (surveyor.gd mixed_points_at_demon).
	const SURVEYOR_SAME_WITH_DEMON = 0.65

	## The Hexer, a day-killing demon (sim/roles/daykiller.gd): its chance to hex where it
	## stands, by phase, before threat and crowd; the evening floor so it isn't trapped by
	## its own schedule.
	const HEXER = {"phase_probs": [0.25, 0.4, 0.6], "threat_slope": 0.3, "busy_slope": 0.08,
		"own_work_penalty": 0.25, "evening_floor": 0.85,
		# Nov 10: in a free phase it may go where its preferred target is working; hexing with
		# the Demonologist watching and fewer than three others there for cover is less likely
		# (never in the evening of a day it hasn't hexed yet).
		"seek_target_chance": 0.35, "watched_penalty": 0.3, "cover_needed": 3,
		# The place it told its own it would hex (Michael, Dec 24): the chance it goes there in each free part of the day, and how
		# much likelier it is to lay the hex there, or less likely elsewhere before the evening.
		"plan_keep_chance": 0.7, "plan_lean": 0.25}

	const REVENANT = {
		"place_totem_probs": [0.45, 0.6, 1.0],
		"curse_voter_eff": 0.15,
		"evil_vote_hang_prob": 0.55,
	}


	## Warden credit for quiet nights (Oct 30): belief = 1 / (1 + known alternatives).
	const WARDEN_SAVE_BELIEF_MIN = 0.5
	const WARDEN_SAVE_TRUST = 0.1   # trust gained (x belief) by the Warden in the protectee, and back if believed
	const WARDEN_TELL_TRUST = 0.6   # the Warden tells the protectee when trusting them at least this much
	const WARDEN_SAVE_CREDIT = 1.5  # at most this many times as likely to be a real Warden for a save it tells of (Michael, Dec 22)

# ---------------------------------------------------------------- 3. NPC Mind, Belief Ledger & Credence
class Mind:
	const SIGMOID_SLOPE = 4.0
	const PARANOIA_PER_DEAD = 0.07
	const PARANOIA_COMPOSURE_DAMP = 0.6
	const CONFIDENCE_SCALE_BASE = 1.4
	const CONFIDENCE_SCALE_SLOPE = 0.8
	const MAX_SUSPICION = 1.5

	## Credibility (honesty) discounting from evidence against a source (retired legacy aliases retained)
	const HONESTY_K = 0.8
	const HONESTY_CAP = 0.5
	# tuning-index: removal-candidate
	const NIGHT_DOUBT_CAP = 0.9

	## Role-claim & sighting ledger weights
	const PUBLIC_CLAIM_HEARING_WEIGHT = 0.5
	const DEMON_VICTIM_CLAIM_BOOST = 1.95
	const BELIEVED_ROLE_MIN_EFF = 0.12
	const HEARD_READING_WEIGHT = 0.5

	## Reconsideration, gift requests, apologies & shadow self
	const RECONSIDER_TRUST_DELTA = 0.1
	const RECONSIDER_MIN_SHIFT = 0.03
	const RECONSIDER_ENTRY_MIN_DELTA = 0.02
	const RECONSIDER_CONFIDENCE_DAMP = 0.6
	const SHADOW_OWN_READING_WEIGHT = 1.2
	const APOLOGY_EVIDENCE_INSIGHT_PIVOT = 0.4
	const APOLOGY_EVIDENCE_INSIGHT_SLOPE = 1.2
	const APOLOGY_EVIDENCE_DAMP_CAP = 0.6
	const GIFT_REQ_TRUST_SLOPE = 2.0
	const GIFT_REQ_BASE = 0.2
	const GIFT_REQ_COUNTER_MIN_TRUST = 0.35


# ---------------------------------------------------------------- 4. Player Trust Deltas & Grievances
class Trust:
	const SERIOUS_GRIEVANCE = 0.12
	const GRIEVANCE_MIN_DROP = 0.03
	const APOLOGY_SHARE_SERIOUS = 0.25
	const APOLOGY_SHARE_MINOR = 0.5
	## Fading slights (Oct 30): each night a grievance recovers this share of its drop;
	## serious ones only up to SERIOUS_FADE_LIMIT of it (an apology's repair counts toward
	## the same limit). Drops too small to be grievances collect as friction, same rate.
	const GRIEVANCE_FADE = 0.25
	const SERIOUS_FADE_LIMIT = 0.5
	## Credibility (Oct 30): how much the player's word counts, from their track record.
	## target = 0.5 + CRED_SPAN * mean agreement; moves CRED_STEP of the way each dawn.
	const CREDIBILITY_START = 0.5
	const CRED_SPAN = 0.4
	const CRED_STEP = 0.5
	const CRED_MIN = 0.1
	const CRED_MAX = 0.9
	## Minimum independent posterior movement from baseline prior before an NPC scores
	## a recorded player claim at Dawn (unless public alignment proof already exists).
	const CRED_CORROBORATION_MIN = 0.06
	## Neutral prior weight (Bayesian shrinkage) in the track-record denominator:
	## agreement = total / (weight_sum + CRED_PRIOR_WEIGHT). Keeps a single early
	## miss from cratering credibility to the floor while repeated misses still compound.
	const CRED_PRIOR_WEIGHT = 1.5
	## Track-record weights: formal deductions/nominations vs bare meeting statements.
	const CRED_WEIGHT_FORMAL = 1.0
	const CRED_WEIGHT_STATEMENT = 0.35
	const CRED_WEIGHT_BARE_NOMINATION = 1.0
	## Muse #6, playtest 73881 (Michael, Dec 11: credibility by view, with a one-third floor): how
	## much a claim's verdict counts with a listener who fully agreed with it when the player made
	## it, against 1 for one who fully disagreed. The player proven wrong costs about a third as
	## much with those who believed the same, and proven right earns a third as much with them.
	const CRED_AGREED_FLOOR = 0.33
	## Changing the demon-type declaration (game/demon_declaration.gd): a straight cut to every
	## NPC's credibility, kept in their track-record target. About one failed case among two
	## claims: CRED_STEP * CRED_SPAN * 0.5.
	const CRED_DECLARATION_CHANGE = 0.1
	const DISTRUST_EXPLAIN_THRESHOLD = 0.35

	## Overnight secret-keeping recovery
	const SECRET_KEPT_BASE = 0.03
	const SECRET_KEPT_PRIVACY_SCALE = 0.04
	const SECRET_KEPT_RUMOR_MULT = 0.4
	const SECRET_KEPT_DECAY = 0.5
	## No grief for a hanged friend the mourner already believed evil (Oct 30).
	const GRIEF_BELIEVED_EVIL = 0.6  # each later night is worth half the one before (Oct 30)
	const GRIEF_FRIEND_MIN_TRUST = 0.62
	const GRIEF_NPC_NOMINATOR_DROP = 0.2
	const GRIEF_PLAYER_NOMINATOR_DROP = 0.3
	const GRIEF_PLAYER_NOMINATOR_CAP = 0.55
	const GRIEF_PLAYER_VOTER_DROP = 0.2
	## Private mourning resentment (Phase 2b): action-only score terms that fade nightly
	## and clear immediately if the hanged friend is later shown/believed evil.
	const RESENTMENT_NOMINATOR_SCALE = 0.30
	const RESENTMENT_VOTER_SCALE = 0.12
	const RESENTMENT_FADE = 0.35
	const RESENTMENT_CAP = 0.45

	## Post-refresh execution reading rapport gates (`World.on_execution_reading_heard`)
	const EXEC_READING_MAX_SOURCE_SUSP = 0.40
	const EXEC_READING_MIN_SOURCE_REL = 0.55
	const EXEC_READING_MIN_SOURCE_TRUST = 0.45
	const EXEC_READING_MIN_EVIL_SUSP = 0.22

	## Broken confidence & spread secrets
	const CONFIDENCE_BROKEN_BASE = 0.05
	const CONFIDENCE_BROKEN_PRIVACY = 0.2
	## A second or later broken confidence to the same person costs this share of the first
	## (as SECRET_SPREAD_REPEAT_MULT does for a spread secret) (Michael, Dec 12; D18).
	const CONFIDENCE_BROKEN_REPEAT_MULT = 0.4
	const SECRET_SPREAD_BASE = 0.08
	const SECRET_SPREAD_PRIVACY = 0.4
	const SECRET_SPREAD_REPEAT_MULT = 0.4
	const SECRET_CAP_HIGH_PRIVACY = 0.45
	const SECRET_CAP_MID_PRIVACY = 0.7

	## Conversation, pressing, promises, nominations, clemency & presentations
	const CIVIL_TALK_BASE = 0.04
	const CIVIL_TALK_PRIVACY_DAMP = 0.0  # Michael, Nov 18: Privacy no longer damps the civil-talk gain (was 0.5)
	const QUESTION_FATIGUE_LIMIT = 3
	const QUESTION_FATIGUE_BASE = 0.03
	const QUESTION_FATIGUE_PRIVACY = 0.05
	const QUESTION_FATIGUE_COMPOSURE_DAMP = 0.5
	const PRESSED_EVIDENCE_BASE = 0.03
	const PRESSED_EVIDENCE_PRIVACY = 0.06
	const WRONG_ROLE_GUESS_STEP = 0.02
	const SHARED_GIFT_FIRST_TIME_BONUS = 0.03
	const PROMISE_OFFER_BONUS = 0.03
	const PROMISE_KEPT_BONUS = 0.06
	## A kept Lookout the NPC asked for or named (Michael, Dec 12): half a quiet ward's rapport,
	## once per promise, to the asker only, with no credibility. A traded Lookout keeps
	## PROMISE_KEPT_BONUS.
	const LOOKOUT_KEPT_BONUS = 0.025
	const PROMISE_BROKEN_DROP = 0.15
	## A broken promise to keep a Lookout on someone they suspect (BACKLOG "Vigil redesign",
	## Michael, Nov 29): about half the protection one, since nobody's safety was at stake.
	const SUSPECT_VIGIL_BROKEN_DROP = 0.08
	const WARD_SIGIL_BONUS = 0.05
	const WARD_SIGIL_TARGET_BONUS = 0.15
	const SELF_SUPPORT_BONUS = 0.03
	const PRESENTATION_REWARD = 0.02
	## Premises pass step 1: a clearly wrong premise costs what a good one earns. Agreement is
	## CaseEval.shift (-1..1, how far the evidence moved toward the premise), so "clearly
	## wrong" is the evidence moving a quarter of the way toward the premise being false.
	const PRESENTATION_WRONG_COST = 0.02
	const PRESENTATION_WRONG_AGREEMENT = -0.25
	## Trust from a reading that confirms what the listener knows or strongly believes
	## (Michael, Nov 19; workshop/reading_confirm.gd): the listener's agreement with the
	## reading, as a cutoff and tiers, not a scale. At least SMALL: a small trust step (about
	## the shared-voting one); at least MODERATE: a moderate one; known outright from its own
	## knowledge: a significant one. The trust steps themselves are Beadle's.
	const READING_CONFIRM_SMALL = 0.70
	const READING_CONFIRM_MODERATE = 0.85
	## Trust from a reading that confirms what the listener knows or strongly believes (Michael,
	## Nov 19, set R3): a good listener gains this much trust in the teller, once for each reading,
	## judged on what it believed before hearing it (ReadingConfirm.assess's tier).
	## Cut by about a third (Michael, Dec 21; playtest 35941): 0.06 -> 0.04, 0.12 -> 0.08,
	## 0.20 -> 0.15.
	const READING_TRUST_SMALL = 0.04
	const READING_TRUST_MODERATE = 0.08
	const READING_TRUST_KNOWN = 0.15
	## Backing a case (Michael, Nov 18; rebalanced Nov 19): a good NPC's trust step toward an ally
	## who votes the same way, or nominates or accuses someone it already suspects. At most once a
	## day for each ally.
	const AGREEMENT_STEP = 0.02
	const NOMINATED_PRESSURE = 0.4
	const NOMINATED_BY_PLAYER_DROP = 0.15
	const NOMINATED_NPC_TRUST_DROP = 0.25
	const CLEMENCY_SPARED_BONUS = 0.15
	const CLEMENCY_OVERRULED_DROP = 0.08
	const CLEMENCY_OVERRULED_HIGH_SUSP_DROP = 0.10
	const CLEMENCY_HIGH_SUSP_MIN = 0.6
	const CLEMENCY_LOW_SUSP_MAX = 0.35
	const CLEMENCY_TRUSTED_BONUS = 0.06
	const CLEMENCY_SUSPECTED_DROP = 0.1
	const VOTED_YES_ON_ME_DROP = 0.08
	## A nominee warms to the Demonologist for voting no on them, unless the player nominated
	## them (Michael, Nov 19).
	const VOTED_NO_ON_ME_RISE = 0.04


# ---------------------------------------------------------------- 5. Background Social Gossip & Approaches
# The *_INDISCRETION_* constants scale with indiscretion, Discretion turned over (Michael, Dec 18:
# the Gossip trait became Discretion, inverted). They were *_GOSSIP_*; their values are unchanged.
class Social:
	const NEWS_BONUS_EVIL = 0.6
	const NEWS_BONUS_GOOD = 0.5
	const GOOD_NEWS_TRUST_MIN = 0.6
	const PLANTER_WHISPER_BONUS = 0.65
	const PLANTER_TARGET_INDISCRETION_MIN = 0.45
	const PLANTER_TARGET_TRUST_MIN = 0.48
	const MURDER_RELAY_BONUS = 0.35
	const IDLE_CHAT_WEIGHT = 0.18  # was 0.30 (meeting plan M1: more leads, less weather)
	## Withheld readings, asking in private (docs/design/withheld_readings.md; Michael, Nov 28):
	## in a conversation with someone it heard claim an information gift a day or more ago, and
	## from whom it has heard no reading since, a good NPC asks for the reading with this chance:
	## the base, plus the wary part times its suspicion of the claimant, plus the Insight part
	## times its Insight. At most once per pair per day. About 0.15 for an average asker, 0.35 for
	## a wary, sharp one.
	const ASK_PRIVATE_BASE = 0.10
	const ASK_PRIVATE_WARY = 0.30
	const ASK_PRIVATE_INSIGHT = 0.10
	const DAY_RUMOR_WEIGHT = 0.45
	const UNEASE_SUSP_MIN = 0.34
	const HEARSAY_TRUST_SCALE = 0.75
	const HEARSAY_WEIGHT_CAP = 0.55
	## A reading or night sighting passed on in private, its source unnamed (Michael, Nov 28):
	## weighed as RELAY_PRIVATE_SCALE x trust in the teller (capped by HEARSAY_WEIGHT_CAP), about
	## half a first-hand reading at ordinary trust.
	const RELAY_PRIVATE_SCALE = 1.0
	## Deliberate seeding (Michael, Nov 28; reading_interpretation.md 1.7): a good holder, not yet
	## claimed before the town, passes an unshared reading of its own to someone it trusts at
	## least SEED_TRUST_MIN, SEED_CHANCE of the time (x SEED_DEMON_BOOST when the reading points at
	## the one it most suspects of being the Demon). The person seeded passes it on, its source
	## hidden, SEED_RELAY_CHANCE of the time to each other person it talks with.
	const SEED_TRUST_MIN = 0.7
	const SEED_CHANCE = 0.35
	const SEED_DEMON_BOOST = 1.5
	const SEED_RELAY_CHANCE = 0.4
	# tuning-index: removal-candidate
	const SHARE_TRUST_BUMP = 0.02  # superseded Oct 30 by GOSSIP_BOND
	const SHARE_READING_OPENNESS_SCALE = 1.2
	const SHARE_READING_BOND_FLOOR = 0.3
	const SHARE_READING_BOND_SLOPE = 2.0
	const SHARE_READING_PRESSURE_SCALE = 0.3
	## Trusted listeners get readings far more readily (Nov 5, Michael): on top of the base
	## formula, + slope x (bond - pivot) for bonds above the pivot. Friends start at 0.75.
	const SHARE_READING_TRUSTED_PIVOT = 0.6
	const SHARE_READING_TRUSTED_SLOPE = 4.0
	## A conversation can pass on more than one thing (Nov 5). Item k (0-based) needs bond at
	## least SHARE_EXTRA_ITEM_BOND[k]: the first is open to anyone, more need more trust.
	const SHARE_EXTRA_ITEM_BOND = [0.0, 0.5, 0.65]
	## Relaying what a dead person told you: weight per unit of the trust you had in them,
	## scanned across all hearsay (not just the latest).
	const SHARE_DEAD_RELAY_SLOPE = 1.5
	const SHARE_SECRET_BOND_FLOOR = 0.6
	const SHARE_SECRET_SLOPE = 3.0
	const SHARE_OPINION_MIN_SUSP = 0.5
	const SHARE_OPINION_INDISCRETION_SCALE = 0.6
	const SHARE_OPINION_CONF_SCALE = 0.4
	const SHARE_CASE_INDISCRETION_SCALE = 0.5
	const SHARE_SIGHTING_INDISCRETION_SCALE = 0.8
	const SHARE_SIGHTING_SCENE_BONUS = 0.4
	const SHARE_ALIBI_WEIGHT = 0.22
	## Peer role hints and claims (meeting plan M1). A hint names only the gift's family
	## (HINT_PACKAGES); a claim names the role, even for gifts with no readings to share.
	# tuning-index: removal-candidate
	const SHARE_ROLE_HINT_BOND_MIN = 0.45  # was 0.55 (Nov 5: acquaintances, not only friends)
	# tuning-index: removal-candidate
	const SHARE_ROLE_HINT_OPENNESS_SCALE = 0.9
	# tuning-index: removal-candidate
	const SHARE_ROLE_HINT_BOND_OFFSET = 0.15
	# tuning-index: removal-candidate
	const SHARE_ROLE_HINT_INDISCRETION_SCALE = 0.35  # was 0.2 (Nov 8: 2-3 hints a game)
	# tuning-index: removal-candidate
	const SHARE_ROLE_CLAIM_BOND_MIN = 0.58  # was 0.68 (Nov 5)
	# tuning-index: removal-candidate
	const SHARE_ROLE_CLAIM_PRESSURED_BOND_MIN = 0.5  # was 0.55 (Nov 5)
	# tuning-index: removal-candidate
	const SHARE_ROLE_CLAIM_PRESSURE_MIN = 0.55
	# tuning-index: removal-candidate
	const SHARE_ROLE_CLAIM_SLOPE = 1.8
	# tuning-index: removal-candidate
	const SHARE_ROLE_CLAIM_BOND_FLOOR = 0.45  # was 0.55 (Nov 5)
	# tuning-index: removal-candidate
	const SHARE_ROLE_CLAIM_MIN_WEIGHT = 0.05
	## The gift topic in NPC talk (Social._gift_disclosure, Nov 8): how often it comes up, and
	## the roll's spread (the Demonologist's version uses a daily mood of +-OPENNESS_JITTER).
	const SHARE_GIFT_TOPIC_BASE = 0.3
	const SHARE_GIFT_TOPIC_OPENNESS = 0.5
	const SHARE_GIFT_TOPIC_INDISCRETION = 0.2
	const SHARE_GIFT_JITTER = 0.2
	const SHARE_GIFT_PEER_OFFSET = -0.1   # a touch more guarded with a neighbour than with the Demonologist
	## Private sharing grows over the days (Michael, Nov 19): an NPC who hasn't claimed a gift
	## publicly brings up its gift, and its readings, more often in private talk each day past
	## day 1. The weight is multiplied by 1 + this x (day - 1). NPC-to-NPC only; evil's bluffed
	## gift and readings get the same, so it isn't a tell. Michael approved 0.15 (Nov 19).
	const SHARE_UNCLAIMED_DAY_BOOST = 0.15
	const CONFIDE_TRUST_LISTENER = 0.08  # the listener toward the one who confided
	const CONFIDE_TRUST_TELLER = 0.04    # the confider toward the listener
	## Good NPCs with an untold gift count as having news on these early days.
	const ROLE_NEWS_LAST_DAY = 2
	## What an evil listener makes of a peer's role hint / claim (a target worth watching).
	const EVIL_ROLE_HINT_THREAT = 0.5
	const EVIL_ROLE_CLAIM_THREAT = 1.5
	const SHARE_RELAY_INDISCRETION_SCALE = 0.45
	const SHARE_RELAY_SECRET_INDISCRETION_SCALE = 0.4
	const SHARE_RELAY_SECRET_COMPOSURE_BASE = 1.3
	const TAVERN_WHISPER_MIN_CROWD = 4
	const TAVERN_WHISPER_CHANCE = 0.5
	const TAVERN_GOSSIP_MIN_ITEMS = 3
	const TAVERN_GOSSIP_MAX_ITEMS = 5
	## Graded gossip (Michael, Nov 19): each tavern evening first draws up to TAVERN_TIER1_TARGET
	## unheard items of tier 1 (something the player can file or check) and TAVERN_TIER2_TARGET of
	## tier 2 (useful but softer), then fills the rest by weight as before (Social.gossip_tier).
	const TAVERN_TIER1_TARGET = 2
	const TAVERN_TIER2_TARGET = 1
	## The town's vibe check on the Demonologist (always told at evening tavern gossip):
	## the average rapport (trust) and competence (credibility) of the living good townsfolk,
	## in 0.1-wide bands centred on neutral 0.5. A move of TOWN_VIBE_TREND since the player
	## last heard it is called out; one good townsfolk TOWN_VIBE_OUTLIER below the average
	## rapport (and below neutral) gets a 'not everyone agrees'.
	const TOWN_VIBE_TREND = 0.03
	const TOWN_VIBE_OUTLIER = 0.2
	const TAVERN_UNHEARD_SPOKEN_WEIGHT = 4.0
	const TAVERN_BACKFILL_PROFILE_WEIGHT = 1.2
	const TAVERN_HEARD_SPOKEN_WEIGHT = 0.2
	## Yesterday's NPC-to-NPC talk still circulates at the tavern, less than today's (Nov 8).
	const TAVERN_YESTERDAY_MULT = 0.6
	## Gossip and the teller (Oct 30): +GOSSIP_BOND trust when believed (suspicion of the teller
	## below GOSSIP_BELIEVED_BELOW), -GOSSIP_BOND when it runs down someone the listener
	## trusts at least GOSSIP_SMEAR_TRUST, otherwise nothing.
	const GOSSIP_BOND = 0.02
	const GOSSIP_BELIEVED_BELOW = 0.4
	const GOSSIP_SMEAR_TRUST = 0.65
	## NPC-to-NPC trust reacting to the meeting (Oct 30): a nominee's trust in each voter.
	const TRUST_VOTED_AGAINST = 0.1
	const TRUST_VOTED_FOR = 0.03
	const TRUST_ACCUSED_ME = 0.1
	## "Good townsfolk may lie": how often someone confident, pressed by the town and about to name a gift the Demon wants, names a modest one instead (Michael, Dec 26:
	## a safety lie in about 1 game in 5 or 6). Times their confidence. SafetyLie.instead.
	const SAFETY_LIE_INSTEAD = 1.0
	## Baiting (only with "Good townsfolk may lie"; Michael, Jan 1): a Veteran at least this confident offers itself as bait in about 1 game in 3. Bait.gift.
	const BAIT_CONFIDENCE_MIN = 0.6
	const BAIT_CHANCE = 0.33
	## Lied about to its face, an NPC loses this share of its trust in the liar, scaled by how sure
	## it is that it wasn't an honest slip (sim/lie_guilt.gd; Michael, Nov 30). TRUST_ACCUSED_ME
	## stays the floor, so a likely honest slip still costs that much.
	const TRUST_LIED_ABOUT_ME_SHARE = 0.95
	## A reading about it that its own judge finds this likely false (the reading left out;
	## LieGuilt.reading_false) counts as a lie told about it, scaled as above by how likely the
	## teller is evil all the same (Michael, Dec 6). Below it, the reading may just be wrong.
	const LIE_PROVEN_MIN = 0.9
	## ...and only when what it knows lifts the reading's odds of being false at least this many
	## times over a blank view's (the people, the script and its own self; no cards, deaths or
	## events: SourceDoubt's p_false_prior). A Seer's "yes" on it and one other soul is false about
	## 8 times in 9 on the base rate alone, so it is no proof; a pair with the Demon's victim, or a
	## Martyr naming it alive, lifts the odds tenfold and more (Michael, Dec 6; Lantern, #778).
	const LIE_PROVEN_LIFT = 3.0
	const APPROACH_PHASE_CHANCE = 0.4
	const APPROACH_SCORE_THRESHOLD = 0.35
	const APPROACH_NOISE = 0.2
	const APPROACH_NEWS_MIN_TRUST = 0.5
	const APPROACH_NEWS_OFFSET = 0.6
	const APPROACH_GOSSIP_INDISCRETION_MIN = 0.6
	const APPROACH_GOSSIP_INDISCRETION_OFFSET = 0.3
	const APPROACH_PROTECT_COMPOSURE_SCALE = 0.5
	const APPROACH_PROTECT_OFFSET = 0.4
	const APPROACH_SECRET_DIRECT_BASE = 0.5
	const APPROACH_SECRET_DIRECT_INDISCRETION_SCALE = 0.3
	const PROTECTION_MIN_TRUST = 0.45
	const ROLE_OWN_UP_BASE = 0.15
	const ROLE_OWN_UP_TRUST_SCALE = 0.2
	const ROLE_WILLING_INDISCRETION_SCALE = 0.7
	const ROLE_WILLING_TRUST_SCALE = 0.5
	const ROLE_WILLING_PRESSURE_SCALE = 0.3
	const ROLE_WILLING_THRESHOLD = 0.55
	## Passing on hides the source (Michael, Nov 28). Asked about a gift, an evil NPC passes on a
	## reading of it that it heard from others (its reader unnamed) only this often, and never
	## one pointing at the Demon; a good NPC always does.
	const EVIL_RELAY_SURFACE = 0.25
	## Asked "have you heard of a <gift>?", what an NPC passes on of what others told it goes by
	## tiers of the same openness score as ROLE_WILLING_* (indiscretion, the reverse of Discretion, x 0.7 + trust in the
	## Demonologist x 0.5 + pressure x 0.3; Michael, Nov 28): above ROLE_WILLING_THRESHOLD the
	## reading with its reader unnamed; above RELAY_TIER_SOURCE who, without the reading; above
	## RELAY_TIER_BOTH both. Below, having heard something, only "I've heard of them".
	const RELAY_TIER_SOURCE = 0.80
	const RELAY_TIER_BOTH = 1.00
	const CORRECT_ROLE_GUESS_BONUS_PROB = 0.6  # was 0.5 (Michael, Nov 27: a right first guess a little likelier to open them up; no lasting pressure)


# ---------------------------------------------------------------- 6. Town Meeting: Claims, Consensus, Nominations & Votes
class Meeting:
	## Lied about to its face at today's meeting, an NPC nominates the liar the same day only if the
	## town's mean suspicion of the liar is at least this; otherwise it waits for the next meeting
	## (docs/design/lied_about_me.md §5; Michael, Nov 30).
	const LIED_NOMINATE_TOWN_MIN = 0.35
	## Meeting plan M2a: opening testimony reacts to what's said, and private townsfolk
	## fade once a wagon is rolling (docs/meeting_flow_plan.md sections 2.2-2.3).
	const REACTIVE_OPENNESS_BONUS = 0.35
	const CROWD_FADE_PRIVACY_FLOOR = 0.45
	const CROWD_FADE_SLOPE = 0.18
	const CROWD_FADE_SIGHTING_BAR = 0.10
	## The pressure of silence (Michael, Nov 20). A good NPC needs at least GOOD_ACCUSE_MIN_SUSP
	## suspicion to accuse in the meeting's first pass. Once everyone has spoken, if fewer than
	## SILENCE_USEFUL_MIN useful things came out (gift claims, shared readings, volunteered
	## sightings, accusations with a reason), the speaking order runs once more. In that pass
	## the floor is waived and good NPCs get up to SILENCE_SPEAK_BONUS to speak, scaled by
	## (1 - Composure): the jittery fill the silence. Evil gets no bonus.
	const GOOD_ACCUSE_MIN_SUSP = 0.2
	const SILENCE_USEFUL_MIN = 3
	const SILENCE_SPEAK_BONUS = 0.6
	## Block safety (Step 2): how safe a nominee is because someone else is firmly on the block.
	const BLOCK_SAFETY_FULL_MARGIN = 3.0
	const BLOCK_SAFETY_HEAT_BASE = 0.15
	const BLOCK_SAFETY_HEAT_PER_ACCUSER = 0.15
	const BLOCK_SAFETY_HEAT_CREDIBILITY = 0.30
	const BLOCK_SAFETY_DEFENCE_RELIEF = 0.75
	const BLOCK_SAFETY_PRESS_RELIEF = 0.65
	## Podium press (Step 3, sim/mind_podium.gd): being asked before the whole town, on
	## trial, pushes toward an answer; a hint costs less than a claim; being seen out pushes
	## a hidden walking gift to explain itself. A refusal raises pressure, and costs a little
	## trust with the Demonologist when the press had no grounds or the nominee was safe.
	## Dec 9: was 0.5. With the two changes in MindPodium.press_role, a Seer pressed on the first day
	## under Merrin's pressure in playtest 73881 claims at 75% if open, 37% if middling, 11% if
	## private (was 98, 78, 20).
	const PODIUM_PRESS_URGENCY = 0.25
	## How much more a gift that keeps giving costs to claim when pressed than at a meeting.
	const PODIUM_ONGOING_GIFT_SCALE = 1.5
	const PODIUM_HINT_EASE = 0.6
	## Dec 9: was 0.4. Together with privacy counting once (MindPodium._add_outing_stakes), a Night
	## Watch pressed on the second day admits a night out at 89% if open, 62% if middling, 25% if
	## private (was 98, 81, 24): more room between open and middling, the private about the same.
	const PODIUM_SEEN_OUT = 0.15
	const PODIUM_PRESS_PRESSURE_GAIN = 0.1
	const PODIUM_FRICTION_SAFETY = 0.5
	## Supporters (Step 4, sim/mind_support.gd, meeting plan M2c): bystanders decide for
	## themselves, in seat order, whether to speak for or against the nominee. At most
	## MAX_SUPPORTERS_SHOWN speak. A self-exposing defence (an unshared clearing reading)
	## weighs belief the nominee is good, what their role is still worth, what speaking
	## costs the bystander, and how much danger the nominee is in (`support_reveal`).
	const MAX_SUPPORTERS_SHOWN = 3
	const SUPPORT_BASE = -0.6
	const SUPPORT_GOOD_PIVOT = 0.9
	const SUPPORT_GOOD_SLOPE = 2.0
	const SUPPORT_CLEARING_READING = 0.5
	const SUPPORT_TRUST_SLOPE = 2.0
	const SUPPORT_DANGER_DEFENCE_DAMPING = 0.7
	const SUPPORT_DANGER_PER_ACCUSER = 0.15
	## How much the bystander's own reveal cost (Mind.reveal_cost, tuned for accusations,
	## where a reading's strength sits beside it) counts against speaking up for someone.
	const SUPPORT_REVEAL_COST_SCALE = 3.0
	const SUPPORT_HINT_FRACTION = 0.5
	## Was 0.45, set before the Dec 16 acting layer lowered everyone's suspicion; the vote's own bar came down
	## then and this one didn't (Beadle, Dec 23; Muse on 38229 and 84166: hardly anyone spoke against a nominee).
	const SUPPORT_PILE_ON_MIN_SUSP = 0.35
	const SUPPORT_PILE_ON_BASE = -0.8
	const SUPPORT_PILE_ON_SLOPE = 4.0
	## What the nominee's role is still worth (RoleDef.score_protect_value).
	const PROTECT_VALUE_ONGOING = 1.2
	const PROTECT_VALUE_PROTECTION = 0.8
	const PROTECT_VALUE_SPENT = 0.15
	const PROTECT_VALUE_OTHER = 0.4
	const PROTECT_VALUE_UNKNOWN = 0.4
	const PROTECT_VALUE_HORIZON_DAYS = 6
	## A friend vouching for a gift the nominee confided before today (M1's peer gossip).
	const VOUCH_MIN_TRUST = 0.6
	const VOUCH_MAX_SUSP = 0.25
	const VOUCH_BASE = -0.4
	## Plain liking or distrust, said aloud; a small social nudge, not evidence.
	## Dec 10 (playtest 73881: 2 speeches in 46 offers; Michael asked for more without spam): trust
	## was 0.62, so mostly close friends qualified; base was -0.9, so most of them stayed quiet anyway.
	const VIBES_TRUST_MIN = 0.55
	## Was 0.55; lowered for the same reason as SUPPORT_PILE_ON_MIN_SUSP (Beadle, Dec 23).
	const VIBES_SUSP_MIN = 0.45
	const VIBES_BASE = -0.5
	const VIBES_SWAY = 0.04
	## Evil bystanders: the worth of defending a teammate in danger, or of piling onto the
	## scapegoat, before cover (Mind.evil_override). Words are the cheap place to keep cover,
	## so speaking up for a teammate is rare until the team is desperate (a Demon's stakes
	## 0.6 against caution 0.8 falling to 0.45).
	const SUPPORT_EVIL_DEFEND_STAKES = 0.3
	const SUPPORT_EVIL_PILE_STAKES = 0.6
	## Vote resistance lines (Step 6, M2d): after the tally, at most this many voters say why.
	## Someone who accepted the Demonologist's case and still voted no explains; failing
	## that, the voter who swung a close count. A "short of rope" no needs a close margin.
	# A late relay marks the teller's own copy public; this weight only names the receipt
	# (ledger weights merge by max, so it never lowers what they already held).
	const LATE_RELAY_TELLER_MARK = 0.02
	const MAX_VOTE_RESISTANCE_SPEAKERS = 2
	const VOTE_RESISTANCE_CLOSE_MARGIN = 0.35
	## Voting tactically (sim/tactical_vote.gd): how much more someone must suspect a person who can still be nominated today than the one on trial before they
	## take their hand down, by Insight (Michael, Dec 23: about 5 points for the sharp, 10 for the average, 20 for the dull); and how many of them may speak.
	const TACTICAL_GAP_SHARP = 0.05
	const TACTICAL_GAP_AVERAGE = 0.10
	const TACTICAL_GAP_DULL = 0.20
	const TACTICAL_VOTE_SPEAKERS = 3
	## Raised hands at a vote, for the screen only (Michael, Dec 23; MindVote.early_hands and wafflers):
	## how far past their bar someone must be, whichever way the player votes, to raise a hand before
	## the count; how near it, on either side, someone wavers; and at most how many waver at one vote.
	const EARLY_HAND_MARGIN = 0.15
	const WAFFLE_MARGIN = 0.15
	const WAFFLERS_MAX = 2
	## Player nominations: with a filed case (anchored) or without (raw). A raw nomination
	## still counts at the formal track-record weight (unchanged; revisit in M4's sweep).
	# tuning-index: removal-candidate
	const ALLOW_UNANCHORED_PLAYER_NOMINATION = true
	const VOLUNTEER_SIGHTING_BASE = 1.2
	const PUBLIC_CLAIM_BASE = -0.35
	const PUBLIC_CLAIM_OPENNESS_SLOPE = 1.2
	const PUBLIC_CLAIM_DAY_SLOPE = 0.4
	const PUBLIC_CLAIM_PRESSURE_SLOPE = 0.8
	const PUBLIC_CLAIM_COMPOSURE_DAMP = 0.5
	## "Call on" (docs/design/withheld_readings.md, Michael, Nov 22): the light pressure an NPC
	## the Demonologist calls on feels, in pressure units: it adds to the "say it before the
	## town?" decision as that much more pressure would, and lowers the bar for volunteering a
	## night sighting by as much.
	const CALL_ON_PRESSURE_BUMP = 0.3
	## Withheld readings, pressing at the meeting (Michael, Nov 28): a good NPC at least this
	## confident, suspecting (at the accusing level, GOOD_ACCUSE_MIN_SUSP) a public claimant who
	## has gone a day without giving a reading, presses them before the town with chance
	## PRESS_WITHHELD_SCALE x its Confidence (about 0.15 to 0.25). At most once per meeting.
	const PRESS_WITHHELD_CONFIDENCE_MIN = 0.6
	const PRESS_WITHHELD_SCALE = 0.25
	const PUBLIC_CLAIM_FEW_LEFT = 0.8
	## A Seer telling a "yes" says what it makes of the pair (Michael, Dec 9; MindMeeting._seer_yes_aside):
	## with each under the first as its own chance of being the Demon, "I'm not sure either of them
	## is the Demon"; with one at the second or more, and at least twice the other, "I think it's
	## them". On 16 "yes" readings in 21 passive ten-NPC games, about 3 in 10 draw the doubt and 3 in
	## 10 name someone. A Seer bluffer who hasn't its scapegoat in the pair voices the doubt rarely.
	const SEER_YES_DOUBT_BELOW = 0.2
	const SEER_YES_NAME_FROM = 0.4
	const SEER_YES_BLUFF_DOUBT = 0.15
	const REVEAL_COST_PRIVACY_SLOPE = 0.8
	const REVEAL_COST_BASE = 0.2
	const REVEAL_COST_AFRAID = 0.35
	const REVEAL_COST_DAY_SLOPE = -0.12
	const REVEAL_COST_FEW_LEFT = -0.6
	const REVEAL_STRENGTH_PIVOT = 0.45
	const REVEAL_STRENGTH_SLOPE = 1.4
	const REVEAL_SUSPICION_PIVOT = 0.45
	const REVEAL_SUSPICION_SLOPE = 1.5
	const REVEAL_CONFIDENCE_SLOPE = 0.6
	const ACCUSE_SUSPICION_PIVOT = 0.6
	const ACCUSE_SUSPICION_SLOPE = 1.5
	const ACCUSE_CONFIDENCE_SLOPE = 0.8
	const ACCUSE_PRESSURE_DEFLECT = 0.4
	const ACCUSE_RESENTMENT_SLOPE = 1.5
	const ACCUSE_PRESSURE_BASE = 0.15
	const ACCUSE_PRESSURE_DECAY = 0.5

	## Anonymous reading relays
	const RELAY_WEIGHT = 0.3
	## Telling the town what a dead person privately told you (MindMeeting._late_relay).
	const LATE_RELAY_BASE = 0.3
	const LATE_RELAY_TRUST_SLOPE = 2.0
	const LATE_RELAY_OPENNESS_SLOPE = 0.8
	const RELAY_CORROBORATE = 0.05

	## Social consensus bandwagon pressure
	# Each voice adds BASE x (0.5 + trust), each further voice half the one before, up to CAP.
	# Weakened from 0.09 / 0.22 (Michael, Dec 21; Beadle's 10-game test, seeds 310000-310009,
	# 10 passive 10-NPC games each): hangings that carried only because of the pile-on fell from
	# about one in three to about one in five, and "everyone but the nominee" votes from 30 of
	# 109 to 21 of 90, with the town hanging just as often.
	const CONSENSUS_BASE = 0.06
	const CONSENSUS_FADE = 0.6
	const CONSENSUS_CAP = 0.15
	const CONSENSUS_HINT = 1.15

	## Self-defence moves
	const DEFENCE_ROPE = 1.1
	const DEFENCE_LIE_BLOWBACK = 0.02
	const DEFENCE_REVEAL_CAP = 0.35
	const DEFENCE_SECRET_CAP = 0.3
	const DEFENCE_PAIR_OTHER_DELTA = 0.06
	const DEFENCE_LYING_RELIEF = -0.05
	const DEFENCE_MISLED_RELIEF = -0.06
	const DEFENCE_PLEA_RELIEF = -0.02

	## Nomination threshold, evil counter-nominations & failed-vote cooloff
	## BASE and FLOOR were 0.65 and 0.40: lowered with the acting layer, whose suspicion sits
	## nearer the prior (Beadle's vote side, Dec 15-16; Michael, Dec 16: to main).
	const NOMINATION_BASE = 0.57
	const NOMINATION_DAY_SLOPE = 0.05
	const NOMINATION_FLOOR = 0.32
	## Suspicion enough to name someone outside a nomination: a day-defence's suspect, or warming
	## to whoever accuses them (Michael, Dec 16: keeps the defend/agree bars at their gated value,
	## the pre-agency floor, when NOMINATION_FLOOR fell; whether to lower them is a separate
	## backlog item).
	const SUSPECT_NAMING_FLOOR = 0.40
	## After a near-unanimous vote (Michael, Dec 6): once whoever is on the block had at least
	## NOMINATION_SETTLED_SHARE of the voters (the living and the Demonologist), a rival
	## nomination needs NOMINATION_SETTLED_DAMP more conviction than usual, since it would never
	## pass. Evil rescuing its Demon isn't affected; it lets a Minion go (Michael, Dec 29). Values approved by Michael (Dec 7).
	const NOMINATION_SETTLED_SHARE = 0.8
	const NOMINATION_SETTLED_DAMP = 0.3
	const NOMINATION_CONFIDENCE_SCALE = 0.20
	const NOMINATION_PARANOIA_SCALE = 0.5
	const NOMINATION_OWN_CLEAR_RELIEF = 0.2
	const NOMINATION_COOLOFF_SELF = 0.28
	const NOMINATION_COOLOFF_ROOM = 0.10
	const EVIL_COUNTER_MIN_HEAT = 0.40
	const EVIL_NOMINATION_STAKES_BASE = 0.45
	const EVIL_RESCUE_DEMON_BONUS = 0.45
	const EVIL_RESCUE_MINION_BONUS = 0.20
	const EVIL_VOTE_RESCUE_DEMON = 0.65
	const EVIL_VOTE_RESCUE_MINION = 0.30
	const EVIL_VOTE_LANDSLIDE_PIVOT = 0.20
	const EVIL_VOTE_NONPIVOTAL_TEAMMATE = 0.55
	const EVIL_VOTE_SCION_COVER_MULT = 0.70

	## Voting threshold & player ballot leverage
	## Was 0.52: lowered with the acting layer (Beadle's vote side; Michael, Dec 16: to main).
	const VOTE_BASE_NEED = 0.45
	## How far fearing the nominee is the Revenant pulls a good vote down (Michael, Dec 15:
	## replaces the Dec 6 absolute veto). A voter less than this sure past its line holds back,
	## for the curse; a surer one still votes to hang. Lifted at four or fewer alive, or when the
	## voter takes the nominee for the Demon (MindVote.revenant_fear_cost). A good nominator weighs
	## the same cost against its nominating bar.
	const REVENANT_CURSE_FEAR = 0.30
	## Where that fear is lifted: this many alive or fewer, or the voter's own chance that the nominee is the Demon at this or more (Michael, Dec 15).
	const REVENANT_FEAR_MAX_ALIVE_LIFTED = 4
	const REVENANT_FEAR_DEMON_CHANCE_LIFTED = 0.5
	const VOTE_CONFIDENCE_SCALE = 0.12
	const VOTE_DAY1_PENALTY = 0.1
	const VOTE_PARANOIA_WEIGHT = 0.20
	## Urgency (Oct 30, replaces paranoia drift): the bar drops per death; Composure doesn't cancel it.
	const VOTE_URGENCY_PER_DEATH = 0.02
	const PLAYER_VOTE_YES_SLOPE = 0.18
	const PLAYER_VOTE_YES_OFFSET = -0.04
	## The player's no pushes later voters toward no, at about two-thirds of the yes push
	## (Michael, Nov 19; there's no abstaining, so every no counts). At a credibility below
	## a quarter it backfires, as a low-credibility yes does.
	const PLAYER_VOTE_NO_SLOPE = 0.12
	const PLAYER_VOTE_NO_OFFSET = -0.03
	## Strong trust in the nominee blunts the social push to hang them (Michael, Nov 22): above
	## this trust, the town's consensus pressure and the player's yes count for less, rising
	## linearly to VOTE_TRUST_DAMP_MAX off at full trust. Suspicion from evidence isn't damped.
	const VOTE_TRUST_DAMP_START = 0.75
	const VOTE_TRUST_DAMP_MAX = 0.6
	const VOTE_DISTRUST_NOMINATOR_MIN_SUSP = 0.7
	const VOTE_DISTRUST_NOMINATOR_OFFSET = -0.15
	const VOTE_PREFERS_BLOCK_OFFSET = -0.4
	const VOTE_SELF_NOMINATION_MARGIN = 0.02


# ---------------------------------------------------------------- 7. One-on-One Dialogue, Pressing & Disclosure
## When each gift comes out before the town (sim/reveal_timing.gd; Michael, Dec 29, docs/design/reveal_timing.md).
class Reveal:
	## The day by which someone of middling traits, under no pressure, is about as likely as not to have claimed. "At the earliest" is half a day on. Below 1
	## is a gift that comes out at the first chance it gets. Everyone is asked two or three times a meeting: in turn, when something said stirs them, and once
	## more if it's been quiet.
	const USUAL_DAY = {
		"archivist": 0.75, "surveyor": 0.5, "gainsayer": 0.5, "clerk": 1.25, "monitor": 2.0, "rumormonger": 3.0,
		"confessor": 3.0, "dowser": 3.0, "gravedigger": 3.0, "lamplighter": 3.0, "nightwatch": 3.0, "registrar": 3.0,
		"seer": 3.5, "augur": 3.5, "medium": 3.5, "warden": 4.0, "martyr": 6.0, "veteran": 6.0,
		"chronicler": 3.0, "coroner": 3.0, "magistrate": 3.0, "psychologist": 3.0, "sexton": 3.0}
	## Gifts that aren't volunteered before they've fired.
	const WAITS = ["coroner", "sexton", "chronicler", "gravedigger", "medium", "magistrate", "psychologist"]
	## Of those, the ones that come out once they have, whatever the day, and how ready they then are; the Coroner at once.
	const ONCE_FIRED = {"chronicler": 0.3, "sexton": 0.3, "magistrate": 0.3, "psychologist": 0.3, "coroner": 0.7}
	## Gifts that stay hidden as long as they can.
	const LATE = ["warden", "martyr", "veteran"]
	## How ready one is on its usual day: 3 in 10 each time it's asked. Each day before takes off EARLY_SLOPE, so that it hardly comes out sooner by itself;
	## each day after adds Meeting.PUBLIC_CLAIM_DAY_SLOPE.
	const ON_THE_DAY = -0.2
	const EARLY_SLOPE = 0.8
	## How far a gift that hasn't fired holds its owner back, with no pressure: about 1 in 50 at a meeting. Full pressure or a nomination takes it all away.
	const WAIT = 0.9
	## A key reading: worth about a day.
	const KEY_READING = 0.8
	## A Clerk whose pair has settled itself always comes out, as does a Rumormonger once something said bears on its reading (Michael, Dec 31).
	const CLERK_CONFIRMED = 3.0
	## Before the usual day, how much Insight and Composure count: one both dull and easily rattled (0.2 each) is about three-quarters of a day sooner, and
	## one both sharp and calm (0.8 each) as much later.
	const PATIENCE = 0.5
	## What coming out costs at an accusation, a nomination or the podium, for each day still to go: at most what a gift that keeps giving cost on the
	## first day before. Half a day keeps a Seer in a seven-person town quiet about a "no" on a spent Clerk (docs/meeting_flow_plan.md, M2c).
	const COST_PER_DAY = 0.4
	const COST_MAX = 0.4
	## The need to tell one person in private (added to the gift roll's openness in NPC talk; Social._gift_disclosure): this much for each day the gift
	## has stayed hidden, up to the most, until it has told someone. It replaces a push of 0.15 on day 1 alone, for two people a game. The first day
	## keeps that 0.15 (Michael, Dec 31), so the need runs 0.15, 0.2, then 0.3.
	const CONFIDE_FIRST_DAY = 0.15
	const CONFIDE_PER_DAY = 0.1
	const CONFIDE_MAX = 0.3
	## How often someone willing to tell the Demonologist asks for secrecy first, with a gift the Demon wants most (a Seer's); two-thirds of it for a
	## Gravedigger's, a third for a Lamplighter's, never for a gift that's spent or worth little to it. Pressure wears it away.
	const SECRECY = 0.5
	## How much of a quiet meeting's push reaches the gifts that keep reading, and those that wait or stay hidden. First-night gifts feel all of it.
	const SILENCE_OTHERS = 0.5
	const SILENCE_LATE = 0.15
	## When the first day's meeting goes quiet with at most this many gifts claimed, everyone holds back this much less for its being early (Michael,
	## Dec 30: "On Day 1 only, when hardly anyone has claimed"; up to a third claim, Dec 31). Not the gifts that wait for something, nor those that stay hidden or can't have read yet.
	const QUIET_CLAIMS = 2
	const QUIET_EASES = 0.8
	## A hanging the town was sure of: this share of the votes.
	const SURE_SHARE = 0.67


class Dialogue:
	const OPENNESS_BASE_OFFSET = -0.72
	const OPENNESS_PRIVACY_WEIGHT = 1.0
	const OPENNESS_TRUST_WEIGHT = 1.2
	const OPENNESS_PRESSURE_WEIGHT = 0.6
	const OPENNESS_COMPOSURE_DAMP = 0.5
	const OPENNESS_DAY_SLOPE = 0.1
	const OPENNESS_JITTER = 0.1  # was 0.2; a daily sample since Oct 30
	const TIER_VAGUE = 0.15
	const TIER_PARTIAL = 0.45
	const TIER_FULL = 0.75

	## Hint follow-ups, protection & confidence requests
	const HINT_FOLLOWUP_TRUST_PIVOT = 0.45
	const HINT_FOLLOWUP_TRUST_SLOPE = 2.0
	const HINT_FOLLOWUP_PRIVACY_SLOPE = 0.8
	const HINT_FOLLOWUP_AFRAID_OFFSET = -0.3
	const PROTECTION_REQ_MIN_TRUST = 0.45
	const PROTECTION_REQ_BASE = 0.35
	const PROTECTION_REQ_TRUST_SLOPE = 1.5
	const PROTECTION_REQ_CAP = 0.85
	## Asking the player to keep a Lookout on a suspect (sim/vigil_suspect.gd; Michael, Nov 29).
	## The daily chance an NPC with a suspect asks as a conversation opens, good and evil alike,
	## and how suspicious it must be to name someone (where an opinion turns to doubt). When the
	## player offers, a less confident NPC needs more than this. 0.12 (Michael, Dec 12, from 0.25):
	## Lookout requests 2.5 times rarer. The daily draw is a fixed table by name and day, and on the
	## days games run (1-7, the 15 names) 0.12 asks 12 times where 0.25 asked 31; 0.1 would ask 6.
	const VIGIL_SUSPECT_ASK_CHANCE = 0.12
	const VIGIL_SUSPECT_MIN_SUSP = 0.45
	## From which day the Demon may throw a walking teammate under the bus with a Lookout ask
	## (Michael, Nov 29): day 4 in a 10-NPC town, day 3 in a 7-NPC town (seven or fewer).
	const VIGIL_SUSPECT_BUS_DAY = 4
	const VIGIL_SUSPECT_BUS_DAY_SMALL = 3
	const PROTECTION_DISCLOSE_MULT = 1.6
	const PROTECTION_DISCLOSE_MIN = 0.05
	const PROTECTION_DISCLOSE_MAX = 0.85
	const CONFIDENCE_REQ_MIN_TRUST = 0.4
	const CONFIDENCE_REQ_BASE = 0.15
	const CONFIDENCE_REQ_TRUST_SLOPE = 0.8
	const CONFIDENCE_REQ_COMPOSURE_SLOPE = 0.5
	const CONFIDENCE_REQ_CAP = 0.5

	## Fear of the Demon when considering disclosure
	const FEAR_BASE = 0.2
	const FEAR_COMPOSURE_SCALE = 0.3
	const FEAR_PRESSURE_SCALE = 0.5
	const FEAR_EASED_MULT = 0.5
	const FEAR_CAP = 0.85

	## Pressing with evidence
	## Press strength (purge phase 4b): the shared model's weight for the card, floored here;
	## a pressed deduction lands at a fixed strength; cards the model has no entry for
	## count this much against someone they structurally implicate.
	const PRESS_STRENGTH_MIN = 0.3
	const PRESS_DEDUCTION_STRENGTH = 0.6
	const UNMODELLED_CARD_WEIGHT = 0.5
	const PRESS_NERVES_HIDING = 0.6
	const PRESS_NERVES_HONEST = 0.2
	const PRESS_PRESSURE_GAIN = 0.35
	## Caught out and pressed again (Michael, Nov 20 plan; values Nov 27). A good NPC that owned
	## a night but kept the reason: each earlier press about that night adds this to the
	## openness check for giving the reason (its gift, or a known burden's walk).
	const PRESSED_AGAIN_OPENNESS = 0.15
	## Evil pressed again about a night it owned with no walking bluff to tell: the chance per
	## re-press that it backs into a walking gift no one has claimed. A Minion is bolder; the
	## Demon and a Scion are careful.
	## Also the chance, once a day, that one caught out at night with a stay-home bluff takes such a gift when asked about
	## its own in private (sim/caught_out.gd; Michael, Dec 27).
	const PRESSED_AGAIN_BACKUP_MINION = 0.6
	const PRESSED_AGAIN_BACKUP_CAREFUL = 0.3
	## "Are you the <gift>?" (playtest 52102, Michael, Nov 27): a right guess short of owning up
	## gets the same deflection as a wrong one, and either may show the press's nervous tell, at
	## PRESS_NERVES_HIDING (right) or _HONEST (wrong) x (1 - Composure) x this.
	const GUESS_NERVES_STRENGTH = 0.5

	## Night whereabouts, confession, stonewalling & slip rates
	const CONFESS_TRUST_PIVOT = 0.6
	const CONFESS_TRUST_SLOPE = 1.5
	## Home refusals (Michael, Dec 4): an NPC who stayed home declines to say where it was this
	## often at middling privacy, scaling with privacy (0 at none, twice this at the most). The
	## same for good and evil at home, so the judge's "a refusal from home tells nothing" holds.
	const HOME_REFUSAL_CHANCE = 0.08
	const CONFESS_PRIVACY_PIVOT = 0.4
	const CONFESS_PRIVACY_SLOPE = 1.0
	const CONFESS_PRESSURE_SLOPE = 0.8
	const CONFESS_COMPOSURE_DAMP = 0.5
	const LIE_BOLD_CONF_SLOPE = 1.5
	const LIE_BOLD_PRIVACY_SLOPE = 0.6
	# A good NPC hiding a night-walking gift usually declines rather than lies (triage 3.1,
	# Michael Nov 13: lying stays possible so declining isn't a tell for good). At neutral
	# confidence and privacy this makes a lie about 17% (sigmoid slope 4).
	const HIDDEN_GIFT_DECLINE_BIAS = -0.4
	# Someone already public with their gift tells the player their readings too (tier 4),
	# unless they badly distrust them (triage 3.3, Michael Nov 13).
	const PUBLIC_READINGS_MIN_TRUST = 0.3
	const SLIP_COMPOSURE_SCALE = 0.25
	const SLIP_PRESSURE_SCALE = 0.15
	const DIRECT_NIGHT_SIGHTING_SHARE_PROB = 0.95

	## Daytime memory, opinion caveats & profile-note sharing
	const GOSSIP_SHARE_PRESSURE_SCALE = 0.5
	const GOSSIP_SHARE_MULT = 3.0
	const DAY_MEMORY_BASE = 2
	const DAY_MEMORY_INSIGHT_SCALE = 4.0
	const WORD_DOUBT_BELOW = 0.75
	const SHARE_HAUNTS_BASE = 0.15
	const SHARE_HAUNTS_INDISCRETION_SCALE = 0.55
	const SHARE_HAUNTS_TRUST_SCALE = 0.5
	const SHARE_HAUNTS_CAP = 0.9
	# One haunt at a time now that everyone has them (triage 3.5, Michael Nov 13): was 0.4.
	const SHARE_HAUNTS_ALL_SHARE = 0.0
	## Added to the haunt roll when you know none of that person's haunts yet (Nov 10).
	const SHARE_HAUNTS_NONE_KNOWN_BONUS = 0.2
	const SHARE_TRAIT_BASE = 0.1
	const SHARE_TRAIT_INDISCRETION_SCALE = 0.35
	const SHARE_TRAIT_TRUST_SCALE = 0.3
	const SHARE_TRAIT_FRIEND_BONUS = 0.15
	const SHARE_TRAIT_CAP = 0.6

	## "This case", an NPC's vibe check (Michael, Dec 6; values approved Dec 7). Its hangings are
	## tallied as taking stock reads them (TakingStock; Dec 17, which replaced CASE_RIGHT_AT 0.7 and
	## CASE_WRONG_AT 0.3). They name a chief suspect from CASE_SUSPECT_AT (where an opinion turns to
	## "I have my doubts"), and someone they trust most from CASE_TRUST_AT.
	const CASE_SUSPECT_AT = 0.45
	const CASE_TRUST_AT = 0.6


# ---------------------------------------------------------------- 7b. NPCs ask the player (sim/npc_questions.gd)
## The town asks back, stage 1 (docs/design/npc_questions.md; Michael, Dec 11 and 16).
class Questions:
	## The share of conversations in which the NPC asks the player one question (Michael, Dec 16:
	## "around 70%", since on some days the player has only one conversation). One ask at most a
	## conversation, the existing requests included.
	const ASK_CHANCE = 0.70
	## No questions before this day: on day 1 the player has too little to answer with (Michael, Dec 16).
	const FIRST_DAY = 2
	## The most questions the town asks the player in one day, so they don't become tiresome
	## (Michael, Dec 17).
	const MAX_PER_DAY = 2
	## A kind of question the player has already been asked today is this many times as likely to
	## be chosen again as one they haven't, so a day's questions vary (Michael, Dec 17).
	const REPEAT_WEIGHT = 0.25
	## How far an answer pushes the asker's acting suspicion of the person it names, in log-odds at
	## full credibility in the player. It's scaled by that credibility and fades as a stored case does
	## (Connections.words_push). The judge is untouched (Michael, Dec 16). Michael set the meeting's
	## accusation and defence as the baseline. These sit below a Weak case's lift: a word alone is
	## never strong.
	const WORD_SUSPECT = 0.5       # "Who's your top suspect?": toward evil
	const WORD_SURE_GOOD = 0.5     # "Anyone you're sure is good?": toward good
	const WORD_CLAIM = 0.35        # "Do you believe X's claim?": vouching (good) or doubting (evil)
	const WORD_VOTE = 0.3          # "Would you vote for X?": a yes leans evil
	## Rapport: an answer that agrees with what the asker already thinks warms them; one that
	## contradicts it costs a little. Being named as someone the player is sure of counts as agreeing.
	const AGREE_BONUS = 0.02
	const CONTRADICT_DROP = 0.03
	## Agreeing: the named person is among the asker's two highest acting suspicions and at least
	## this suspected. Contradicting: below CONTRADICT_BELOW, or someone the asker trusts at
	## CONTRADICT_FRIEND or more.
	const AGREE_MIN_SUSP = 0.35
	const CONTRADICT_BELOW = 0.15
	const CONTRADICT_FRIEND = 0.7
	## "Would you vote for X?" is asked about the asker's top acting suspect, at least this suspected.
	const VOTE_MIN_SUSP = 0.32
	## The Demon who asked "Anyone you're sure is good?" avoids killing the person named that night: a
	## kill there would tell the player who asked (Michael, Dec 16). A kill-score part.
	const KILL_PLAYER_NAMED_GOOD = -1.5
	## An answer naming someone the asker holds something about (its reading, its sighting, hearsay)
	## lifts its openness for telling it, by the "pressed again" bump (Michael, Dec 17;
	## sim/answer_disclosure.gd).
	const ANSWER_DISCLOSURE_OPENNESS = 0.15


# ---------------------------------------------------------------- 7c. The player's card picks (game/card_picks.gd)
class CardPicks:
	## How a case is heard when the player's picks on its cards are right (game/card_picks.gd; docs/design/card_choices.md; Michael,
	## Dec 24 and 25). The most the picks push each listener's acting suspicion of the case's subject, in log-odds at full credibility,
	## the same for "X is evil" and "X is good". It fades as an answer to an NPC's question does.
	const PUSH = 0.5
	## The score that earns the full push: about three good picks. Below it the push grows evenly from nothing.
	const FULL_SCORE = 1.0
	## How much of that a case with wrong picks loses, against what right ones would gain it (Michael, Dec 25: as much, but only as far as
	## undoing what the case did; a blank answer is free).
	const MISS_SHARE = 1.0
	## A pick counts only if it makes the case's claim at least this many times as likely.
	const RELEVANT_ODDS = 1.5


class InfluenceReport:
	## The influence report, on the reveal (game/influence_attribution.gd). A yes vote you moved is "tipped", rather than "won over", when
	## it passed by less than this.
	const TIPPED_MARGIN = 0.05

class WhyLost:
	## "Why you lost", on the reveal (game/why_lost.gd; Michael, Dec 26). Someone stood out if the player's board gave them at least this
	## chance of being the Demon, among those alive at the last meeting.
	const STOOD_OUT = 0.6
	## A card is shown only if it moved that chance by at least this much.
	const CARD_MIN = 0.05
	## The most cards shown.
	const CARDS_SHOWN = 3


class TakingStock:
	## How an NPC reads someone the town hanged, from its acting suspicion of them (sim/taking_stock.gd;
	## Michael, Dec 17): at SURE_EVIL or more "one of them, I'm near certain"; at EVIL "I think one of
	## them"; below SURE_GOOD "innocent, I'm near certain"; below GOOD "I fear innocent"; between,
	## "can't say". The count of the evil hanged counts the evil readings, plus the "can't say" ones
	## as a maybe.
	const SURE_EVIL = 0.7
	const EVIL = 0.5
	const GOOD = 0.3
	const SURE_GOOD = 0.15
	## "Do you think we got that right?" / "Was X one of them?": how far the answer pushes the asker's
	## view of the hanged, in log-odds at full credibility in the player, as the stage-1 answers do.
	const WORD_STOCK = 0.35
	## The meeting's stock-taking beat (2b) happens at most once a game: on each day it could (the
	## day after the second or a later hanging), it does with this chance, until it has (Michael,
	## Dec 18: less scripted than every such meeting).
	const BEAT_CHANCE = 0.5


# ---------------------------------------------------------------- 8. Evil AI: Bluffs, Scapegoats, Kills & Poison
class Evil:
	const EVIL_HINT_CHANCE = 0.3
	## With no lie of its own to cite and no reason borrowed from the town's talk, the chance an evil
	## soul holds its tongue rather than accuse its frame on nothing (Michael, Dec 18: evil at about 1.5
	## times good's rate of bare accusations; MindMeeting._public_accusation). 0.40 → 0.55 (Michael, Dec 20:
	## the Dec 20 Balanced sweep had evil at 1.66–1.94 times good's rate; a fixed 24-game cohort fell
	## from 2.12 to 1.70 times, about 1.5 at 10 NPCs once scaled to the sweep). 0.55 → 0.65 (Michael,
	## Dec 22: the Dec 22 Friendly and Spiteful sweeps still had it at 1.64–1.71 times at 10 NPCs).
	const BARE_ACCUSE_HOLD = 0.65
	## A crowd this size (the Dowser's "4+" row in its bluff guideline) is cover enough for a
	## bluffing Augur to tell the truth about the Demon on its street (#264; Michael approved
	## it Nov 18; moved here from sim/roles/augur.gd, Steward Nov 19).
	const AUGUR_DEMON_CROWD = 4
	const MEDIUM_USELESS_CHANCE = 0.15
	const EVIL_CAUTION_DEMON = 0.8
	const EVIL_CAUTION_MINION = 0.7
	const MINION_ID_DRIFT = 0.08
	const MINION_CAUTION_FLOOR = 0.25
	## A non-Scion Minion's extra stakes for breaking cover to hang a real Ill-Omened claimant
	## (Michael, Nov 21; burdens prototype). Weighed against the heat on the Minion through the
	## usual exposure cost. Sized so that on a close vote a Minion under about the median
	## scrutiny votes yes, and under heavy scrutiny keeps cover.
	const OMEN_PUSH_STAKES = 0.35
	## The evil team knows the Ill-Omened (Michael, Nov 22; burdens prototype). A mild pull
	## away from killing them (a Seer's claim is worth 4 to the Demon, a spent first-night
	## gift 0), and toward making them the scapegoat.
	const OMEN_KNOWN_KILL_PENALTY = -1.5
	const OMEN_KNOWN_SCAPEGOAT_BONUS = 0.4
	## The chance evil still claims a dead holder's Ill-Omened when a Rumormonger
	## reading has shown it in play.
	const OMEN_DEAD_BLUFF_RUMOR_CHANCE = 0.15
	## When the evil bluff pool holds only one gift that walks at night, the chance the Demon bluffs
	## it (Michael, Dec 12: "most of the time", about 65%, so it isn't too predictable): about two
	## games in three.
	const DEMON_LONE_WALK_BLUFF = 0.65
	const DEMON_CAUTION_FLOOR = 0.45
	const DEMON_CAUTION_DRIFT = 0.03
	const HEAT_FADE = 0.75
	const PUBLIC_HEAT_BASE = 0.15
	const HEAT_ACCUSATION = 0.12
	const HEAT_NOMINATION = 0.2
	const HEAT_READING_SCALE = 0.4
	const HEAT_VOTE_YES = 0.04
	const HEAT_CLEAR = -0.12
	const EXPOSURE_PLAYER_SUSPECTS = 0.3
	const EXPOSURE_PRESSURE_SCALE = 0.5
	const EXPOSURE_ON_BLOCK = 0.2
	## A deliberate double claim (Michael, Nov 19-20): the chance, rolled once per Minion per
	## game (never the Demon or a Scion), that this Minion is looking to double-claim: when it
	## hears someone claim a gift, unclaimed, it knowingly takes that same gift as its bluff and
	## claims it. A chosen collision, not a bluff that merely risks one. Once it is looking, heat
	## decides each time whether it acts: already implicated as evil (Evil.exposure's public
	## talk), it lets the chance pass, never at full heat. Michael set 0.05: roughly 1 game in
	## 20 per Minion.
	const MINION_DOUBLE_CLAIM_CHANCE = 0.05
	const TEAMMATE_VALUE_DEMON = 2.0
	const TEAMMATE_VALUE_DEMON_WITH_SCION = 1.1
	const TEAMMATE_VALUE_SCION_ACTIVE = 1.45
	const TEAMMATE_VALUE_MINION = 1.0
	const TEAMMATE_VALUE_REVENANT_CURSE = 0.25  # a Revenant with its curse ready: let it hang
	## Saving a teammate by voting no, or turning down a case against them, costs evil more the odder it looks, and gains it less the surer they are to hang
	## (Evil.worth_saving; Michael, Jan 1, "Build it as tried"; playtest 79944). The most an odd vote costs, against a Minion's worth of 1.0 and a Demon's of 2.0:
	const ODD_VOTE_COST = 0.35
	## How much of that comes from the town's case against the teammate; the rest from how many of the votes so far are yes.
	const ODD_VOTE_CASE_SHARE = 0.5
	## How much of a Minion's worth goes when it will hang anyway, and the share of that loss a Demon takes.
	const DOOMED_MATE_LOSS = 0.5
	const DOOMED_DEMON_SHARE = 0.5
	## The talk against a teammate (0.12 for an accusation, 0.2 for a nomination) where the town's case starts to count, and where it's as strong as it gets.
	const MATE_CASE_FROM = 0.1
	const MATE_CASE_FULL = 0.7
	## What a case the player puts to the town counts for as talk against the teammate, for how far it moved evil's good self (Evil.case_talk; Michael asked for
	## it on #1802 and approved the value, Jan 1): 2.0 makes 15 points of suspicion, "a lot" on the strip, as strong as two or three accusations, and about 35 as strong as it gets.
	const PLAYER_CASE_TALK = 2.0
	const PUBLIC_HOSTILITY_VOTE_WEIGHT = 0.5
	const PUBLIC_HOSTILITY_CAP = 2.5
	const INTEL_THREAT_CAP = 3.0
	const SCAPEGOAT_WALKER_BONUS = 1.0
	const SCAPEGOAT_DISTRUST_CUTOFF = 0.4
	const SCAPEGOAT_DISTRUST_BONUS = 0.5
	const SCAPEGOAT_HARD_TO_KILL_BONUS = 0.2
	const SCAPEGOAT_SHADOW_WEIGHT = 0.5
	const SCAPEGOAT_FAKE_INFO_FIT = 0.25
	const SCAPEGOAT_WALKER_FIT = 0.15
	const SCAPEGOAT_FIT_CAP = 0.6
	const SCAPEGOAT_CLEAR_PENALTY = 0.3
	const SCAPEGOAT_KEEP_BASE = 0.25
	const SCAPEGOAT_KEEP_PER_ACCUSATION = 0.15
	const PLANTER_MINION_BONUS = 1.0
	const PLANTER_INDISCRETION_WEIGHT = 0.8
	const PLANTER_EXPOSURE_PENALTY = 0.6
	const PLANTER_OPENNESS_TIEBREAK = 0.01
	## The planter cooldown and lean (Michael, Dec 21; playtest 35941: Lian planted Odette three days
	## running, and she denied each one before the town; Michael approved new constants for it):
	## - PLANT_DENIAL_COOLDOWN_DAYS: after evil's frame publicly denies a planted sighting, the days
	##   evil waits before planting another on them (1: not the next day).
	## - PLANTER_KILL_BLOCK_RESIDENT_BONUS: the lean toward an evil soul who lives on the murder block,
	##   whose sighting comes from the scene. Above the Minion bonus plus the chattiest temperament
	##   (1.8), so among sightings at the kill, the resident tells it, Demon or Minion.
	const PLANT_DENIAL_COOLDOWN_DAYS = 1
	const PLANTER_KILL_BLOCK_RESIDENT_BONUS = 2.0
	const EVIL_NOMINATION_BASE_HEAT = 0.42
	const EVIL_NOMINATION_CONFIDENCE_SCALE = 0.16
	const EVIL_POCKET_FRAME_BONUS = 0.16
	const EVIL_WALKER_INTEL_BONUS = 0.08
	const MAX_DIRECT_PLANTS = 2
	const PLANTER_SCENE_WEIGHT = 0.40
	const FAKE_SIGHTING_INVENT_PROB = 0.5
	# How many nights evil may invent a sighting of the scapegoat anywhere; once more have passed,
	# only at the kill or the scapegoat's home (Evil.frame_fits_kill; Michael, Dec 10).
	const LOOSE_FRAME_NIGHTS = 2
	# A fabrication checked against the public readings (sim/fabrication_check.gd; 26532):
	# a lift in the town's chance that the liar or a teammate is evil above this margin is
	# self-incriminating; the liar notices with chance BASE + INSIGHT x Insight, then reworks
	# it, or keeps it quiet. Michael, Nov 16 (draft numbers).
	const FABRICATION_CHECK_MARGIN = 0.10
	## Truth when the lie gains little (Michael, Dec 18): a fresh made-up reading that would lift the
	## town's chance that evil's frame is evil by less than this is swapped for a true reading of its
	## gift, when evil knows one that's safe for its team (FabricationCheck._truth_instead).
	const LIE_GAINS_LITTLE = 0.02
	const FABRICATION_NOTICE_BASE = 0.3
	const FABRICATION_NOTICE_INSIGHT = 0.6
	## The town is nearly sure someone is evil once its good people average this. Then a liar tells no made-up sighting unless it's cornered, and
	## none joins its story (sim/invented_sightings.gd). Michael, Dec 29.
	const TOWN_NEARLY_SURE = 0.75
	## Asked for a made-up reading it was keeping quiet, with nothing better to tell, the chance a liar
	## tells it and says its gift may have been turned (Michael, Dec 11: "like a 50/50 chance").
	const QUIET_LIE_BLAME_GIFT = 0.5
	# A bluffer's frame memory (BACKLOG, Michael, Nov 17): a fresh made-up reading that would
	# clear someone its own earlier ones implicated, under the same scapegoat, is swapped for
	# one of the rule's readings that doesn't, with chance BASE + TRAITS x the mean of the
	# liar's Insight and Confidence. A sharp or self-assured liar keeps its story; a dull or
	# unsure one drifts. Draft numbers.
	const FRAME_MEMORY_BASE = 0.2
	const FRAME_MEMORY_TRAITS = 0.7
	# Blending in versus disruption (Michael, Nov 18, on #264). A liar that leans one way
	# takes the other this often: a Scion or Demon bluffing Clerk "confirms" an early good
	# claimer rather than covering a teammate; a Rumormonger names two good townsfolk as
	# possibly Delusional; a Gravedigger, Coroner or Confessor takes its less-favoured choice.
	const BLUFF_BLEND_PROB = 0.35
	const CARELESS_BLUFF_INSIGHT_SCALE = 0.5
	const EVIL_VOTE_TIE_BASE = 0.4
	## An evil Gravedigger's report on a hanged good person (gravedigger.gd): call them a Minion,
	## or confirm their claim. It reads what the town believed from the hanging vote's yes share:
	## the frame is safe when the town was sure (it keeps the frame and "finds" a Minion), a
	## gamble when it was split, and confirming a claim the town disbelieved outs the Gravedigger
	## (playtest 30987: Hollis vouched for the hanged Dorian and was hanged next).
	## Chance = (FRAME_BASE + FRAME_CONF * confidence) + FRAME_SURE * town certainty, where
	## certainty runs 0 at a bare-majority vote to 1 at unanimity.
	const GRAVEDIGGER_FRAME_BASE = 0.05
	const GRAVEDIGGER_FRAME_CONF = 0.2
	const GRAVEDIGGER_FRAME_SURE = 0.75
	## How often a made-up reading may name the Changeling at all: a bluffed Monitor's or Gravedigger's (sim/false_minion.gd). "Rarely", since
	## it gives framed people a way to explain away sightings (Michael, Dec 28). When it may, it's one choice among the Minions that fit.
	## Rate approved by Michael, Dec 28.
	const FALSE_CHANGELING_CHANCE = 0.2
	## How often a Changeling wears the Demon's face for one night, in a game where the Demon claims a gift that walks: "like 1 game in 20"
	## (Michael, Jan 1). Changeling.demon_face.
	const DEMON_FACE_CHANCE = 0.05
	## How often a bluffed Monitor may name a Minion that stays home, such as the Revenant, and only where a Confessor could have called one
	## out: "a very small chance" (Michael, Dec 28, rate approved the same day).
	const FALSE_HOMEBODY_CHANCE = 0.05
	const EVIL_VOTE_TIE_CONF_SCALE = 0.5
	const EVIL_VOTE_NATURAL_BASE = 0.35
	const EVIL_VOTE_NATURAL_CONF_SCALE = 0.2

	## Demon kill target scoring
	const KILL_INFO_CLAIM = 3.0
	## What a publicly claimed gift is worth to the Demon, where it isn't KILL_INFO_CLAIM
	## (Michael, Nov 20). A claimed info gift scores KILL_INFO_CLAIM unless listed; a gift
	## that isn't info scores only if listed. The Sexton's counts while its bell is unrung
	## (it can stop a Scion rising). The Monitor and the Magistrate came down from 3.0 (Michael, Dec 26: the Monitor
	## "doesn't name people", so "it's not quite as dangerous to evil", and the Magistrate to "a similar priority level").
	const KILL_CLAIM_BY_ROLE = {"lamplighter": 2.0, "psychologist": 2.0, "monitor": 2.0, "magistrate": 2.0, "warden": 3.0, "sexton": 2.0}
	## What someone a Clerk's pair names is worth to the Demon, as a share of claiming the named gift themselves: "a bit more" (Michael, Dec 26).
	## Half of it while either of the two could be the one. Value approved by Michael, Dec 29.
	const KILL_CLERK_PAIR_SHARE = 0.5
	## Gifts that can point at the Demon or clear people get one shared bonus on top
	## (Michael, Nov 20). The Night Watch is wanted as much as a Seer: "Match the Seer" (Michael, Dec 28, in place of Nov 29's 3.5, when it
	## learned of everyone who passed).
	const KILL_IDENTIFIER_ROLES = ["seer", "augur", "dowser", "confessor", "nightwatch"]
	const KILL_IDENTIFIER_BONUS = 1.0
	# A first-night gift already public, its knowledge already out: no more worth killing than
	# anyone else (triage 3.4, Michael: prefer a random target). Was 1.0 (and its shared
	# readings still scored implicates_us).
	const KILL_SPENT_INFO_CLAIM = 0.0
	## A claimed Gainsayer still keeping a fact back, once the town has heard there's more, is worth this share
	## of a claimed Seer to the Demon (Beadle, adopted by Michael, Dec 24; the share accepted by him as a starting point, Dec 25).
	const KILL_GAINSAYER_HELD_SHARE = 0.5
	## Off for someone whose claimed gift is used up for good (Michael, Dec 22): a cost, not a last resort, since
	## a kill still takes away a voice and a vote. Not the Veteran or the Sexton, whose own rules say when
	## they're worth killing (Evil.gift_used_up).
	const KILL_GIFT_SPENT = -2.0
	const KILL_IMPLICATES_US = 2.0
	const KILL_HOSTILITY_SCALE = 0.8
	const KILL_LIVES_ALONE = 0.7
	const KILL_VENGEFUL_BONUS = 1.5
	const KILL_CUNNING_BONUS = 1.5
	const KILL_HUNGRY_MAX = 2.0
	const KILL_KEEP_SCAPEGOAT = -4.0
	## Two frames (Michael, Dec 12): the Demon frame is spared at night as the scapegoat was
	## (KILL_KEEP_SCAPEGOAT); the Minion frame (the scapegoat) only this share of it, so it's
	## killed about half as readily as anyone else rather than hardly ever.
	const MINION_FRAME_KILL_SPARE = 0.5
	## Spared suspicion, evil's half (docs/design/spared_suspicion.md; Michael, Dec 13): a living
	## good soul whose claimed gift is worth killing (Evil.kill_claim_value), passed over on kill
	## nights since the claim, starts to look evil to the town. Each morning evil's Demon-frame
	## score for them gains LEAN x their worth / 3.0 x those nights (at most 2), and the night
	## spare on its Demon frame grows by NIGHT_GROWTH of KILL_KEEP_SCAPEGOAT per such night (at
	## most 2): a risk against a reward. Never a claimant whose reading named the Demon.
	const SPARED_FRAME_LEAN = 0.15
	const SPARED_FRAME_NIGHT_GROWTH = 0.25
	## Two frames, step 2 (Michael, Dec 12): a reading the town has heard that could mean a good
	## soul adds this much to their score for the frame its gift speaks to (a Seer "yes" the Demon
	## frame, an Archivist pair the Minion frame, a Dowser's crowd either), fading as public clears
	## do. Evil notices each such reading on an Insight roll each morning.
	const FRAME_READING_LEAN = 0.3
	## Two frames, step 3, the brakes (Michael, Dec 12): once this many people have accused a frame before
	## the town since yesterday, evil's next lie goes to the other frame; with both so accused, its lies
	## and accusations spare everyone. Noticed on the Demon's Insight roll (FABRICATION_NOTICE_BASE +
	## _INSIGHT x Insight) each day. It was a 60% chance they're evil by the public readings (Michael, Dec 23:
	## over 46 games that was right 25 times in 61, this 24 in 30).
	const FRAME_ACCUSERS = 3
	## A record evil has heard, and somebody's claim to its other gift, rule out its bluff: the chance it takes a spare one instead, by how far the town
	## believes that person, if it has told nobody yet (Michael, Jan 1: 4 in 5, half, 1 in 5; playtest 79944).
	const RECORD_SWITCH_TRUSTED = 0.8
	const RECORD_SWITCH_MIDDLING = 0.5
	const RECORD_SWITCH_SUSPECTED = 0.2
	## By what the town has said against them, not what it thinks, which evil can't see (Michael, Jan 1: "Yes, go by talk"): trusted until the first accusation,
	## unsure at one or two, suspected at three accusations or two nominations. In public_heat's terms, 0.15 with nothing said; older talk fades a little each day.
	const RECORD_TRUSTED_BELOW = 0.25
	const RECORD_SUSPECTED_FROM = 0.5
	## The chance evil says it saw its own stolen face, for each night that would pay: it was out on work it can't
	## explain, on a Changeling script with no Changeling of its own alive (Michael, Dec 22). Once a game at most.
	const OWN_FACE_FAKE_CHANCE = 0.25
	## Better hanged than killed (Michael, Dec 6): someone who has claimed a burden before the
	## town, or whom a shared Rumormonger reading names, is worth less to the Demon's kill the
	## more the town suspects them: KILL_BETTER_HANGED x the town's heat on them (so -1.5 at
	## heat 0.5, like a known Ill-Omened holder), from KILL_BETTER_HANGED_MIN_HEAT up. Below it,
	## no change: a trusted gift-holder stays a target. Values approved by Michael (Dec 7); he
	## finds -3.0 a bit strong, so it is one to watch.
	const KILL_BETTER_HANGED = -3.0
	## Spare the Delusional (Michael, Dec 20; smarter evil 3.1): a good soul evil takes to be
	## Delusional (a shared reading evil knows is false, that nothing else explains;
	## Evil.inferred_delusional) is worth this much less to the Demon's kill, whatever the town thinks
	## of it, since its readings mislead the town while it lives. About a claimed identifier's whole
	## worth, so a Delusional Seer falls to an ordinary soul's priority. A flat spare, not the
	## better-hanged rule's heat gate (Michael chose it, Dec 20); −3.0 approved by Michael (Dec 20).
	const KILL_INFERRED_DELUSIONAL = -3.0
	## A claimant evil is keeping poisoned (smarter evil 3.2, Michael, Dec 20; POISON_KEEP_* below):
	## spared like a frame, while a Poisoner lives. Approved by Michael (Dec 20-21; #1187).
	## −4 → −8 (Michael, Dec 22): of seven kept, the Demon killed six, since those worth keeping are the ones it
	## most wants dead, often at 8 to 12 points.
	const KILL_KEEP_POISONED = -8.0
	const KILL_BETTER_HANGED_MIN_HEAT = 0.35
	const KILL_VETERAN_SPENT = 0.3
	const KILL_VETERAN_WITH_POISON = 0.6
	const KILL_VETERAN_UNPOISONED = -2.0
	const KILL_FAILED_PENALTY = -10.0
	const KILL_SPARED_KEEP = -1.5
	const KILL_LIKELY_WARDED = -0.8
	const KILL_PROMISED_WARD_PENALTY = -4.0
	const KILL_CAUTION_PROFILE_CAP = 4.0
	## How wary the Demon is of a claim to find evil, offered early, that it has no reason to doubt: what comes off its worth on the first, second and third
	## night, so that on the first it tempts about as much as an ordinary reading gift (Michael, Jan 1). A sharp Demon is half as wary again, a dull one half as wary.
	## Only with "Good townsfolk may lie" on. Bait.wariness.
	const WARY_BY_NIGHT = {1: 1.0, 2: 0.67, 3: 0.33}
	## How often, once a game, a Minion caught in a false Seer, Dowser or Augur says it was bait, if nobody has claimed the Veteran ("rarely"; Michael, Jan 1;
	## the value is proposed). Bait.excuse.
	const BAIT_EXCUSE_CHANCE = 0.2
	const KILL_CAUTION_SCALE = 0.7
	const KILL_CAUTION_DECAY = 0.5
	const KILL_FAILED_CAUTION_GAIN = 1.0
	const KILL_FAILED_CAUTION_CAP = 1.5
	const KILL_NOISE = 0.8
	## The same for the Maniac, whose choice is much more random (Michael, Dec 25): it kills the Demon's own first choice on about
	## half its nights, where the Demon does on nine in ten. The Demon keeps KILL_NOISE, also on nights it hunts itself.
	const KILL_NOISE_MANIAC = 12.0
	const KILL_UNPREDICTABLE_CHANCE = 0.03
	## What a kill would prove (Michael, Dec 10; playtest 73881, note 8). A murder all but proves
	## its victim good, so the town trusts that person's readings more. Of its likeliest targets (the top three, within reach of the first),
	## the Demon marks down those whose death would leave its side looking guiltier. The most it
	## can take off: enough to cancel a claimed info gift (KILL_INFO_CLAIM), not much more.
	const KILL_PROOF_MAX = 3.0
	## How much likelier than under the kindest death the town must think the Demon is the Demon
	## (its own neck only, Michael Dec 11; Minions count for nothing) to take the whole of
	## KILL_PROOF_MAX off. 0.3 → 0.08 (Beadle, Dec 12): judged by the Demon alone the differences
	## are a few points, and at 0.3 it changed the kill on 2 nights in 100; at 0.08, 9 in 119 (30
	## passive games, seeds 100000-100029), about Michael's 1 in 10.
	const KILL_PROOF_FULL = 0.08
	## A cunning Demon weighs it in full; a vengeful or hungry one by this share.
	const KILL_PROOF_HEEDLESS = 0.5

	## Poisoner target scoring
	const POISON_WARDEN_OTHER = 1.2
	const POISON_NOISE = 1.5
	## Someone the Poisoner thinks frequents the place it's been told the Hexer hexed today, who may die of it tonight (Michael,
	## Dec 24: "prefer to avoid"). About a strong claimed gift's worth.
	const POISON_HEXED_PLACE = -4.0
	## The Poisoner and the Demon together (Michael, Dec 24; EvilTeamwork). How often they make for the same place in the evening when
	## they have something to plan (EvilTeamwork.needs).
	const EVENING_MEETING_CHANCE = 0.5
	## Agreeing whom to kill and whom to poison: what breaking a likely Warden adds when the one to die claims an information gift, and
	## what a poison that would do nothing costs.
	const TEAM_WARDEN_BROKEN = 1.3
	const TEAM_WASTED_POISON = 10.0
	## Poison rather than kill a strong ongoing gift (Michael, Dec 20; smarter evil 3.2;
	## Evil.update_poison_keep). All four values approved by Michael (Dec 20-21; #1187):
	## - POISON_KEEP_CHANCE: the once-per-claimant draw to commit, the first night a case holds. Half
	##   the time, so the town can't read evil's plan from it.
	## - POISON_KEEP_MIN_CLEARS: shared readings, all true clears, before the "only cleared good
	##   souls" case holds; a couple of true "no"s, as Michael put it.
	## - POISON_KEEP_BONUS: the Poisoner's lean toward a committed claimant. Enough to beat a
	##   suspected Warden (POISON_WARDEN_OTHER plus the Warden's own claim) on most nights, as the
	##   priority asks.
	## - KILL_KEEP_POISONED (the Demon's side, in the kill table above): as strong as sparing a frame.
	## "You never left your house", made up by an evil neighbour of someone good who told the town they were out (Michael, Dec 24;
	## StayedIn.framer): the chance each time it could, once a game (confirmed by Michael, Dec 24: said in 3 of 20 ten-person games).
	const STAYED_IN_FRAME_CHANCE = 0.5
	## A reading invented for the dead (Michael, Dec 20; smarter evil 3.3; Evil.dead_invention): when an
	## evil soul could pass on a reading a dead soul never gave, the chance it does, drawn once per evil
	## soul and dead soul. Michael set 0.5 (Dec 20) and will tune it from the sweep's count.
	const DEAD_INVENTION_CHANCE = 0.5
	## The same in the dead's own gift, which they told evil of in private (Michael, Dec 23), and how many times likelier
	## from a Minion who isn't the Scion. Michael set 30% and 60% (Dec 24), "since it happens rarely".
	const DEAD_INVENTION_KNOWN_CHANCE = 0.3
	const DEAD_INVENTION_KNOWN_MINION = 2.0
	## Where an evil soul bluffing the Night Watch says it watched, on a night with a kill (Michael, Dec 22;
	## Evil.watches_the_kill): the chance it's the murder block, with the Demon frame seen there, rather than
	## the frame's home block. "More or less alternate": the murder is the stronger lie, but too obvious
	## every time.
	const WATCH_BLUFF_AT_KILL = 0.5
	## A faked quiet night (Michael, Dec 22; smarter evil 3.4; Evil.fake_quiet_target): the chance the
	## Demon gives up its kill, on a night when an evil soul's Warden or Veteran bluff could use it.
	## Raised from 0.2 (Michael, Dec 21): few nights qualify, and 0.4 shows it in about 1 game in 13.
	const FAKE_QUIET_CHANCE = 0.4
	## Alive at nightfall, at least, for the Demon to give up its kill (approved with the design).
	const FAKE_QUIET_MIN_ALIVE = 5
	## The Demon frame gets the full push at this many alive or fewer (Michael, Dec 11), where a made-up Seer already frames every night (roles/seer.gd).
	const FULL_PUSH_ALIVE = 5
	## An evil Coroner bluff the morning after a death: how often it says the dead were whom it chose when the list has no use to evil (always when it has),
	## and how often it calls a good person who was hanged evil (Michael, Dec 26).
	const CORONER_BLUFF_TELLS_CHANCE = 0.65
	const CORONER_BLUFF_CALLS_EVIL_CHANCE = 0.5
	const POISON_KEEP_CHANCE = 0.5
	const POISON_KEEP_MIN_CLEARS = 2
	const POISON_KEEP_BONUS = 4.0


# ---------------------------------------------------------------- 8b. Burdens (docs/design/burdens.md)
class Burden:
	## Marked's disclosure (Michael, Nov 20): announced at the first meeting, shared privately
	## (the share scaling with trust), or held until nominated or named in an evil reading.
	const MARKED_SHARE = {"public": 0.15, "private": 0.40}
	## Private sharing: a peer-talk weight of SCALE x (trust - FLOOR), as a held secret is
	## shared; to the player, the same expression is the chance when it tells its gift.
	## Beadle's estimates, not yet approved.
	const MARKED_PRIVATE_SHARE_SCALE = 3.0
	const MARKED_PRIVATE_SHARE_FLOOR = 0.5
	## Evil's reactive burden bluff, faced with an evil reading of it: REACTIVE, plus
	## SILENCE_PER_DAY for each day past the first with no burden claimed, halved if a
	## Rumormonger is publicly claimed, times (1 - caution). Beadle's estimates.
	const BLUFF_REACTIVE = 0.5
	const BLUFF_SILENCE_PER_DAY = 0.1
	const BLUFF_RUMORMONGER_DAMP = 0.5
	## Evil whom a teammate's made-up rumour has given a Burden is this many times as likely to claim it ("Approve twice as likely", Michael, Dec 28;
	## docs/roles/rumormonger.md, Part 3).
	const BLUFF_RUMOURED_BOOST = 2.0
	## Unrequited may still be bluffed even after someone else has claimed it, damped by this.
	const BLUFF_UNREQUITED_CONTESTED_DAMP = 0.4
	## Evil's unprompted claim at the meeting ("bolder with silence", Michael Q16): the public
	## share x (SILENCE_START + SILENCE_PER_DAY x silent days) x (1 - caution). With caution
	## about 0.7, about 1 in 400 per evil NPC on day 1. Beadle's estimates.
	const SILENCE_START = 0.05
	const SILENCE_PER_DAY = 0.3
	## The Unrequited's night visit to the beloved's door (or grave): every night (Michael, Nov 28).
	const UNREQUITED_VISIT_CHANCE = 1.0


# ---------------------------------------------------------------- 9. Workshop Evaluator, Bounded Reasoner & Presentation
class Workshop:
	## CaseEval report error rates & likelihood-ratio cutoffs (`workshop/case_eval.gd`)
	const DEFAULT_ERR = 0.01
	## Psychologist F25 (Michael, Dec 12: 0.35): how often an evil speaker's statement turns out
	## true anyway, in a world where the Psychologist's "one of these two was false" is sound.
	## Per statement, and by the speaker's alignment alone, whatever kind of statement it is
	## (evil's true statements include cover claims as well as readings; Quill on #961).
	## The pair's chance there is 1 - (A true) x (B true). Michael's value; Quill measured evil's
	## fake readings true 38% of the time (Nov 18).
	const PSYCH_UNTRUSTED_TRUE = 0.35
	const OWN_ERR = 0.002
	## How far a sound Night Watch list or Monitor report can still be wrong. A numerical guard only
	## (0.08 until Dec 21): a report's doubt comes from its watcher's poison and Delusional chance,
	## which is weighed on its own (Michael, Dec 21: remove the 8% floor). A Confessor's word on whom it
	## met reads it too: a poisoned or Delusional Confessor gets the soul's goodness wrong, never whom it
	## met or where, so only an evil one's word is doubted there (Michael, Dec 21).
	const NIGHTWATCH_REPORT_ERROR = 0.005
	## Daytime presence (`workshop/day_presence.gd`): how far an NPC's report of where someone
	## was is trusted (the player's own sightings and watch record are certain).
	const PRESENCE_TESTIMONY_TRUST = 0.8
	## A Hexer kill whose victim is a regular of somewhere nobody's learned (an unknown
	## haunt): the floor on each kill's hex likelihood, relative to a walking demon's 1.
	const HEX_UNKNOWN_FLOOR = 0.15
	## A sighting (or a Night Watch's "I saw X out") in a world where its sighter is evil
	## may be invented. It still counts this share of the time, since evil tells the truth
	## when it suits them; otherwise it counts as an invented sighting, as likely as an honest
	## one on average, so a sighter's word against a subject's alibi is decided by priors
	## (LiveActivity._sighting_contests; docs/belief_model.md, Nov 11).
	const EVIL_SIGHTER_TRUTH = 0.15
	## The most sighters per person whose word is weighed this way (2^k profiles each).
	const SIGHTER_CONTEST_MAX = 2
	## With the Sleepwalker secret on the script, a good NPC's own "I was home" is this unsure:
	## they might be the Sleepwalker and not know it (CaseEval._class_fits). So a sighting of
	## them on a night they spent at home counts against the sighter, but not as certain proof
	## of a lie (Michael, Nov 12; backlog: scale it with confidence).
	const SLEEPWALK_SELF_DOUBT = 0.1
	## With the Delusional secret on the script, a good NPC's chance, before any evidence, that
	## it is the Delusional one and its gift says anything (shared Delusion doubt, Michael,
	## Nov 22): one doubt for all its readings, in the judge's worlds where it holds the secret
	## (CaseEval._own_counts), so readings that agree with each other and the town lower it for
	## every night, and clashes raise it. Retires DELUSIONAL_SELF_DOUBT (0.1 per night). Others'
	## readings keep the deal's own share. A burden it knows it holds rules it out.
	const OWN_DELUSION_PRIOR = 0.07
	## The judge's chance that an NPC's own reading was wrong (OwnGiftDoubt.posterior: its gift
	## failed, from the reading clashing with what else it holds, starting from the poison
	## self-doubt and OWN_DELUSION_PRIOR) at or above which it doubts its gift for that night
	## (SourceDoubt.doubts_own_gift; Michael, Nov 19). Measured on 42 ten-NPC games at the day-4
	## meeting: it fires in about 1 game in 4, for about 2 in 3 poisoned or Delusional readings
	## and about 1 in 20 sound ones.
	const SELF_DOUBT_TRIGGER = 0.30
	## The player's "failed gift" call (SourceDoubt._player_failed_gift): the player is the
	## expert, so a listener takes a call at its credibility in the player. The doubt runs in a
	## straight line from FAILED_GIFT_DOUBT_LOW at the lowest credibility (Trust.CRED_MIN) to
	## FAILED_GIFT_DOUBT_HIGH at the highest (Trust.CRED_MAX), 0.5 at the starting credibility,
	## or the one-witness doubt where that is more. One call then removes about a fifth,
	## half and four-fifths of what the reading costs its reader at low, default and high
	## trust (Michael, Nov 18). Only where a Poisoner is possible.
	const FAILED_GIFT_DOUBT_LOW = 0.2
	const FAILED_GIFT_DOUBT_HIGH = 0.8
	## Under connections a chance is held inside [clip, 1 - clip] before it becomes log-odds.
	const CONNECTIONS_CLIP = 0.01
	## A person the listener's standing view already puts this close to 0 or 1 is settled
	## (the public record, the listener's own knowledge): cards don't move them.
	const CONNECTIONS_FIXED = 0.005
	## The core (an NPC's own readings and what it weighs together with them): a card or
	## pairing joins when it is worth this much more, in log-odds for any one person, next
	## to the NPC's own readings than apart from them. The bar follows Insight (Michael,
	## Nov 17): the dullest NPC's at CORE_JOIN_DULL, the sharpest's at CORE_JOIN_SHARP, in
	## a straight line between. A sharp NPC links more cards to what it knows firsthand; a
	## dull one only the glaring ones.
	const CONNECTIONS_CORE_JOIN_DULL = 0.8
	## The sharpest NPC's joining bar (see CONNECTIONS_CORE_JOIN_DULL).
	const CONNECTIONS_CORE_JOIN_SHARP = 0.1
	## Stored cases (the player's presentations, an NPC nominator's cited cards): a case
	## keeps this share of its weight for each day since it was presented, and stops
	## counting below the floor. Its weight starts at the listener's trust in the presenter.
	const CONNECTIONS_CASE_FADE = 0.5
	const CONNECTIONS_CASE_FLOOR = 0.05
	## Buy-in (Michael, Nov 13): a case a listener bought fades slower. It keeps between
	## CASE_FADE and CASE_FADE_BOUGHT of its weight a day, by how far it moves that listener:
	## the largest move its cards make together on anyone, at the listener's trust in the
	## presenter, against CASE_BUYIN_FULL log-odds (at or over it, the slowest fade).
	const CONNECTIONS_CASE_FADE_BOUGHT = 0.9
	const CONNECTIONS_CASE_BUYIN_FULL = 0.7
	## The acting layer (Michael, Dec 15: acting layer and attention). What an NPC acts on is
	## the judge's value pulled back toward its prior: in log-odds, prior + ACT_SQUASH * (judge
	## - prior), so the full deduction counts at this share. Proved and settled people keep the
	## judge's value. What a stored case lifts escapes it (CONNECTIONS_LIFT_*).
	const CONNECTIONS_ACT_SQUASH = 0.7
	## Attention (Michael, Dec 15): a deduction from others' cards counts by how fresh they are
	## in the listener's mind, ATTENTION_FLOOR + (1 - floor) * exp(-days * decay), days since its
	## newest card was learned or brought up again (a presentation, a nomination's or an
	## accusation's stated reasons). The decay runs from ATTENTION_DECAY_DULL at Insight 0 to
	## ATTENTION_DECAY_SHARP at Insight 1. Its own readings and the core count in full.
	const CONNECTIONS_ATTENTION_FLOOR = 0.5
	const CONNECTIONS_ATTENTION_DECAY_DULL = 0.7
	const CONNECTIONS_ATTENTION_DECAY_SHARP = 0.2
	## The lift (Michael, Dec 16: lift by badge, nominations graded, no lift for an ungraded
	## citation): a stored case's cards count at this share of their own value instead of
	## ACT_SQUASH's, by the Test juror's badge on the case (a player's presentation as the
	## player saw it; an NPC nomination graded on its cited cards). Weak, moderate, and strong
	## or damning; no badge or contradicts: no lift. It fades by CONNECTIONS_CASE_FADE a day.
	const CONNECTIONS_LIFT_WEAK = 0.8
	const CONNECTIONS_LIFT_MODERATE = 0.9
	const CONNECTIONS_LIFT_STRONG = 1.0
	## Withheld readings (docs/design/withheld_readings.md §4; Michael, Nov 28): a claimant
	## asked for the reading its gift owes, who holds it back, looks a little more suspicious
	## to whoever saw the refusal (the asker in private, everyone at the meeting). A fixed
	## cost, the same whatever the claimant's alignment: odds of DEFER_FACTOR for a refusal
	## with a reason (a friend, a burden, distrust of the asker), DEFLECT_FACTOR for a bare
	## one, each growing DAY_STEP-fold in log-odds for every further day the reading stays
	## out. One cost per withheld reading, the strongest seen, at the listener's distrust of
	## the claimant (typical trust counts it as is, full trust cancels it, none doubles it).
	## Once the reading comes out it stops growing, and a deferral's cost is lifted.
	const WITHHELD_DEFER_FACTOR = 1.15
	const WITHHELD_DEFLECT_FACTOR = 1.6
	const WITHHELD_DAY_STEP = 1.25
	## Spared suspicion (docs/design/spared_suspicion.md; Michael, Dec 13): a living soul who
	## claimed a gift the Demon wants dead, and whom it passed over on a night it killed someone
	## else, looks a little more likely evil. Each such night, the judge reads how likely the
	## Demon was to pick the victim with the claimant among its choices, against without them:
	## the Demon picks in proportion to e^(BETA x the gift's kill value) (Evil.public_claim_value),
	## and only the value above an ordinary soul's counts, so a spent first-night gift, the
	## Martyr or no claim adds nothing. BETA is fitted to how the Demon really picks (Beadle,
	## Dec 13: 54 passive 10-NPC games, about 0.7 from each value group against the unclaimed).
	## An NPC credits CREDIT of what that says, and at most CAP in log-odds over all nights, so
	## a surviving Seer grows from about 30% to 39%, 49%, then 54% over three kill nights.
	const SPARED_THREAT_BETA = 0.7
	const SPARED_CREDIT = 0.4
	const SPARED_CAP = 1.0
	## Time a person spends at their own workplace, as a place they might have hexed, counts
	## for less: nobody fouls their own workplace. A person's guess, set by feel (Michael,
	## Nov 30, kept when the Hexer's other game-derived rates went).
	const HEX_OWN_WORK_WEIGHT = 0.4
	## The badge's cut points on a case's strength (the odds ratio on its premise), Michael Nov 19:
	## from the case slate's vote measure (docs/case_slate/), a Weak case sways one or two good
	## votes, a Moderate one about half, a Strong one most (it carries a nomination with the
	## player's vote about 9 times in 10). Below Weak the badge reads Negligible.
	const LR_WEAK = 1.25
	const LR_MODERATE = 2.0
	const LR_STRONG = 3.5
	## The badge's top tier (Damning / Conclusive, Michael Nov 19): the premise's chance for the
	## Test juror's average listener at or above this, whatever the strength. On the slate it
	## carries every good vote.
	const LR_DAMNING_CHANCE = 0.9
	## Test juror's `heard`-driven "points elsewhere" flag (`WorkshopCanvas._heard_points_elsewhere`;
	## Michael, Nov 28): a living rival must clear `LR_WEAK`, beat the target's heard odds ratio by
	## at least `POINTS_ELSEWHERE_RIVAL_RATIO`, rise by more than `POINTS_ELSEWHERE_MIN_SHIFT`, and
	## end above `POINTS_ELSEWHERE_MIN_POSTERIOR`. Looser than the NPC rule's 0.2 / 0.5 because the
	## Test juror reads the dampened heard listener (the reference case moves 0.30 -> 0.39 heard,
	## against 0.30 -> 0.69 full weight).
	const POINTS_ELSEWHERE_RIVAL_RATIO = 1.5
	const POINTS_ELSEWHERE_MIN_SHIFT = 0.07
	const POINTS_ELSEWHERE_MIN_POSTERIOR = 0.35
	## Listener prior (`CaseEval._team_prior`): odds of evil = exp(PRIOR_K * suspicion), a
	## relative nudge from the suspicion the shared model doesn't own. Reading suspicion as a
	## probability (pre Oct 30) let 0.0-vs-0.1 seeds outweigh a Seer reading (about 5x vs 3x).
	const PRIOR_K = 1.5
	## Directional Confidence: below this lean (suspicion minus the listener's average) there
	## is no hunch to defend, so Confidence doesn't resist (Oct 30).
	const LEAN_MIN = 0.05
	## Calibrated outer belief scale when source reliability is applied per-card upstream.
	const JURY_BELIEF_SCALE = 1.35
	const JURY_ALIGNMENT_COEFF = 0.45
	## A "lying" call on a reading (the floor it puts under its teller's suspicion, scaled by
	## the listener's agreement and the case's weight), and the gate it must pass, shared with
	## the honest mistake's small Poisoner nudge. Nov 18 (Quill, the three labels): 0.6 and
	## 0.12 before. Listeners agree with a contested lie call at 0.30-0.44, so it never passed
	## and a lie call moved no one. Now a lie call, contradicted by a Dowser, raises a good
	## reader's suspicion about 3 points from a middling player and 11 from a trusted one.
	const JURY_CHALLENGE_LYING_MIN_AGR = 0.3
	const JURY_CHALLENGE_LYING_SCALE = 0.4
	## Per-card epistemic reliability mapping for spoken reports (0.50 + 0.50 * trust in [0.50, 1.00]).
	const SOURCE_REL_BASE = 0.50
	const SOURCE_REL_SLOPE = 0.50
	const SIGHTING_TRUST_BASE = 0.35
	const SIGHTING_TRUST_SLOPE = 0.65
	const SIGHTING_HEARING_FLOOR = 0.10
	## The same for what the player saw themselves (a vigil or a lookout): 0.80 + 0.20 x credibility,
	## so 82% at the lowest credibility, 90% at the usual 0.5 and 98% at the highest (Michael, Dec 21:
	## 90% as the baseline, "scaling up toward 98% and down toward 82%"). The game never lets the player
	## report a false sighting, and no world has the player lying. What a vigil did not see (someone who
	## stayed in, or nobody stirring) is heard the same way.
	const PLAYER_SIGHTING_BASE = 0.80
	const PLAYER_SIGHTING_SLOPE = 0.20

	## Witness source quality & reading challenge penalties (`workshop/reading_challenges.gd`, `workshop/support_model.gd`)
	const WITNESS_QUALITY_BASE = 0.2
	const WITNESS_QUALITY_TRUST_SCALE = 0.65
	const WITNESS_QUALITY_SUSP_SCALE = 0.35
	const WITNESS_QUALITY_MIN = 0.05
	const WITNESS_QUALITY_MAX = 0.95
	const CHALLENGE_GROUND_MIN_QUALITY = 0.4
	## The player's judgement in a lie call that sets one teller's word against another's
	## (Michael, Nov 19): the grounds' side of the clash counts as
	## x (1 + PLAYER_JUDGEMENT_WEIGHT x (credibility + PLAYER_EXPERTISE)), at most
	## WITNESS_QUALITY_MAX. About x1.3 from an average listener, x1.4 at credibility 0.7.
	## Small on purpose: the town shouldn't simply take the player's word, but a wrong call
	## can lead it astray. Not for an NPC's own defence, nor when the player's own word is
	## among the grounds (that already counts at the player's credibility).
	const PLAYER_JUDGEMENT_WEIGHT = 0.5
	const PLAYER_EXPERTISE = 0.1
	# tuning-index: removal-candidate
	const CHALLENGE_SOURCE_PENALTY_SCALE = 0.3
	## Premises step 3: a challenge backfires (and costs the presentation trust) when the rest
	## of the evidence moves the reading's content this far toward certainly holding
	## (CaseEval.shift of its share of worlds; the mirror of PRESENTATION_WRONG_AGREEMENT).
	## The plan's "0.1 below the prior" can't be reached: the chance a reading is wrong can
	## only fall to (1 - r) q / ((1 - r) q + r), about 0.09 below the prior at default trust.
	const CHALLENGE_BACKFIRE_SHIFT = 0.25
	## An accepted "the gift failed" challenge raises its Poisoner candidates by this share of
	## its agreement, split among them.
	const CHALLENGE_POISONER_SCALE = 0.12

	## Role constraints, movement & public/speech evidence (`workshop/*.gd`)
	const BLUFF_WEIGHT = 0.92
	## Soft likelihood weight when a world assigns the Revenant role to someone who was
	## executed without triggering a Revenant curse. Not 0.0 because a Sexton's bell, a
	## broken totem, or an evil-only vote can suppress a real Revenant's curse.
	const REVENANT_NON_CURSE_WEIGHT = 0.05
	## A claimed burden (burdens prototype; Michael, Nov 21): how much likelier an evil player is
	## to make the claim than a real holder, by whether it answers an evil reading of them
	## (`RoleConstraints.burden_claim_factors`): a convenient excuse right after an accusation is
	## a little suspicious, set by feel (Michael, Nov 30: what a person would reason, not the
	## game's own rates). Unprompted: below zero means the deal's own share (the chance a good
	## claimant holds that burden), which leaves an unprompted claim neutral (Michael).
	const BURDEN_BLUFF_REACTIVE = 0.11
	const BURDEN_BLUFF_UNPROMPTED = -1.0
	## Softens the reactive ratio so a claim answering an evil reading leaves its claimant about
	## where the reading left them (Michael, Nov 21, revised: neutral against silence): within
	## about 2 points either side after a Seer's yes in the 7- and 10-person towns.
	const BURDEN_REACTIVE_SOFTEN = 0.68
	## An Unrequited claim told only after its claimant was seen out at night (and with no evil
	## reading of them first): how much likelier an evil player is to make it than a real
	## holder. Set so the claim lands about where the sighting left them (Michael, Nov 21), which over
	## 32 real holders' towns takes 0.25 (Michael, Dec 28: "Lower the penalty";
	## docs/design/unrequited_claim.md). It was 0.85, from one 7-person town.
	const BURDEN_BLUFF_UNREQUITED_SIGHTED = 0.25
	## The player's word on a burden X has already claimed (`SharedLedger._add_player_words`,
	## Michael, Nov 23): endorsing X's own claim is not an independent witness, so the
	## player's reliability on that `word:secret` card is scaled by this factor. Leaves
	## unclaimed-burden deductions at full credibility while keeping a reactive Marked bluff
	## from clearing a Demon outright.
	const PLAYER_WORD_CLAIMED_SCALE = 0.70
	## "X holds a Burden" (Michael, Dec 23): what the player's word alone is worth when the case brings nothing new, as
	## odds of 1 + this x credibility. At the usual credibility (0.5) a listener 3% sure goes to about 5%. The rest of
	## the premise's strength is its evidence (workshop/burden_case.gd). Size approved by Michael, Dec 23.
	const BURDEN_WORD_PUSH = 1.4
	## Smallest chance a bluff fits by luck (`CaseEval.chance_content`, the share of worlds
	## where a report's content holds).
	const CHANCE_CONTENT_FLOOR = 0.01
	## A player vigil that should have seen someone and didn't: the town's allowance that
	## the Demonologist missed them (the player can't be wrong; the town doesn't know that).
	## 0.05 until Dec 22 (Michael, Dec 21: this, WALKER_CLAIM_HOME and STAY_HOME_WALK go from 5% to
	## 1%). With the walker-claim split below, an empty vigil on a claimed walker's block would be
	## about 50:1 against the claim if the player's word were taken in full. Heard at 90%
	## (PLAYER_SIGHTING_BASE), it's about 8.5:1 at the usual credibility, a little under the 10.5:1 of
	## the flat 5%, and above it from a credibility of about 0.62. If absences prove too strong, "the solution ... is to change Lookout,
	## not how NPCs reason about facts" (Michael, Dec 21).
	## Passed to `workshop/cs/LiveActivity.cs` via `SolverBackend.sync_tuning()`.
	const VIGIL_MISS = 0.01
	## "I saw my own face": the most its teller's face can be likelier than usual to have been the stolen
	## one that night, for anyone but the witness (Michael, Dec 23; Lantern's eight games). Without it the
	## claim took away most of what a report of them had added, a liar's as much as an honest witness's.
	const OWN_FACE_EXCUSE_MAX = 3.0
	## A good person who was out at night still telling the town "I was home": a person's
	## guess that most honest people out admit it, and some are hiding a gift or a secret (or
	## are a Sleepwalker who believes it). So a caught "home" lie from someone who could be
	## good isn't proof (Michael, Nov 17). Anyone at home says "home", and so does an evil
	## person out (Michael, Nov 30: what a person would reason, not the game's own rates). A
	## witness's alibi for someone else stays hard. Passed per card via
	## `workshop/live_activity_pack.gd`.
	const GOOD_OWN_ALIBI_OUT = 0.2
	## The same for a good person who claims a gift that stays home: nothing in the game takes them
	## out and has them hide it, so a caught "home" is very nearly a lie (Michael, Dec 21: the 0.2 is
	## for walkers, who hide a gift, and for the unclaimed). Not for a holder or claimant of the
	## Unrequited, a lie since excused (EXCUSED_OWN_ALIBI_OUT), or a Sexton on the night it tolled:
	## each has a reason, and keeps the older rate. A refusal follows the same rule.
	const STAY_HOME_ALIBI_OUT = 0.02
	## While an excuse for a caught "I was home" stands ("Fine, I was out", a walking duty that
	## fits, "being out isn't wicked"; Beadle's caught-out ladder), that night's own "home"
	## alibi reads as a good person's at this out-rate instead of GOOD_OWN_ALIBI_OUT (Michael,
	## Nov 19, Quill's form): the lie softens a little.
	const EXCUSED_OWN_ALIBI_OUT = 0.35
	## The same when nobody asked: they claimed a gift that walks, with a report for that very night, after saying "I was home". Between a lie left
	## standing (GOOD_OWN_ALIBI_OUT) and one owned up to when confronted (Michael, Dec 27; playtest 70821, where it takes the vote on Agnes from 6 to 3).
	const OWNED_UP_ALIBI_OUT = 0.27
	## A refusal to say where one was on a night (Michael, Nov 30, playtest 90470) reads as an
	## answer about that night. When home, the good and the evil refuse alike, so it shows
	## nothing; when out, it reads like that person's own "I was home", at this power of its
	## likelihood (the good at their own "home" rate above, the evil always). Refusing while a sighting
	## places one out then costs about this share of a caught "home" lie, in log-odds; with
	## nothing placing one out it costs little (the Stage 2 demeanor tell stays on top). A
	## fearful refusal takes CIRCUMSTANTIAL_REFUSAL_FEAR_DISCOUNT on this weight. A refusal is
	## still not an admission of an outing. Passed per card via `workshop/live_activity_pack.gd`.
	const REFUSAL_ANSWER_WEIGHT = 0.85
	## An excuse that something contradicts (a claimed watch with no watch report) counts as a
	## second caught lie at this share of the first's doubt (Michael, Nov 19).
	const CONTRADICTED_EXCUSE_WEIGHT = 0.5
	## A good person who claims a walking gift: how the movement model splits their nights
	## between doing the duty and staying home anyway (before Nov 5: 0.7 / 0.2, with 0.1 for a
	## secret's outing, so a missed vigil barely touched the claim). The night secret's 0.02 share
	## now stays home: 0.03 + 0.02 (Michael, Dec 21: night secrets abandoned for strictly mechanical
	## solutions). Passed to `LiveActivity.cs` via `SolverBackend.sync_tuning()`.
	## 0.95 / 0.05 until Dec 22 (Michael, Dec 21: 5% to 1%).
	const WALKER_CLAIM_GIFT = 0.99
	const WALKER_CLAIM_HOME = 0.01
	## How often a good person with no reason to be out is out anyway: 1 night in 100 (0.05 until
	## Dec 22; Michael, Dec 21, option A of docs/design/nothing_explains_it.md). Passed to
	## `LiveActivity.cs` via `SolverBackend.sync_tuning()`.
	const STAY_HOME_WALK = 0.01
	## Someone the Demon killed was good. The Demon only ever picks the good, but the town keeps this
	## doubt so the dead aren't proven good and their readings near-certain (Michael, Dec 21: leave it).
	const DEMON_VICTIM_GOOD = 0.95
	const REFUSAL_LR = 1.5
	## A gift on a Coroner's list is really in play, so evil claiming it would be up against the real holder. How much less
	## likely people think such a claim is from someone evil than any other (docs/roles/coroner.md; Michael, Dec 25: a moderate
	## boost for the claimant, about as strong as a missing role is against them; he approved 0.33 the same day).
	const LISTED_GIFT_BLUFF_ODDS = 0.33
	## A friend says the Coroner had told them beforehand whom they'd chosen, and it's the person on the list. How much less likely people think
	## such a Coroner is evil, where the friend is good (Michael, Dec 26: "Approve a third").
	const VOUCHED_LIST_ODDS = 0.33
	## Taking a claim back (only with "Good townsfolk may lie" on; docs/design/good_lies.md, section 4). How much likelier evil is
	## to have done it than someone good. From 33% suspected, owning up to a modest lie brings someone to 38%.
	## 2.0 -> 1.25 (Michael, Dec 29: "That feels about right"; it should bring "increased scrutiny on that person, but not damn them", and
	## "Good getting hanged by this sometimes is perfectly acceptable"). Of 22 good people who took a lie back, it now decides the hanging of 2, not 6.
	## Of 19 evil ones, as many hang as before. In ordinary games with nobody playing.
	const WITHDRAWN_CLAIM_ODDS = 1.25
	## Times this where a reading told under the old gift pointed at someone, or cleared them, unless it told the listener nothing new: 33% to 67%.
	## 2.0 -> 3.2 with the value above, so that a lie that did harm costs what it did (Michael, Dec 29).
	const WITHDRAWN_HARM_ODDS = 3.2
	## Times this where the new gift explains a night they'd been seen out and the old one didn't: 33% to 48%, or 75% with harm too.
	const WITHDRAWN_EXCUSE_ODDS = 1.5
	## Someone already believes a person good at this chance of evil or less, about half of where people start, so a reading that clears that person tells
	## them nothing new (TakeBack.already_held; Michael, Dec 29: "Use 15%"). It's the chance their judgement gives, not NPC.suspicion, which votes go by and which
	## runs far lower: 86% of pairs are at 15% or less on that on day 1, evil ones among them, against 4% on this.
	const HOLDS_GOOD_BELOW = 0.15
	## Only with "Good townsfolk may lie" on: how much likelier evil is than someone good to have falsely claimed the Martyr, Sexton or Veteran.
	## Michael, Jan 1: "Yes". The real Martyr, hearing someone else claim the Martyr, goes from 44% to about 75%, not over 99%.
	const GOOD_LIAR_ODDS = 4.0
	## The same for a gift with a reading that good people hide behind (SafetyLie.WITH_READING), which evil claims far more often: 43 times to good
	## people's 7 in 100 games with nobody playing. About 88% in place of 75%. Michael approved it for the Clerk, Rumormonger and Surveyor (Jan 1).
	## For the Magistrate and the Psychologist, as they join that list, this and the doubt below are provisional until counted (Seneschal, Jan 1).
	const GOOD_LIAR_READING_ODDS = 10.0
	## The chance that a good person who tells one of those gifts' readings made it up. About 5 in 100 of good people's claims of them were lies in the
	## same games, and fewer of the readings they told (Michael, Jan 1).
	const GOOD_LIAR_READING_DOUBT = 0.05

	## Consequence & Jury conclusion weights and stance thresholds
	const CONCLUSION_COEFFS = {
		"evil": 0.45,
		"demon": 0.45,
		"good": -0.4,
		"marked": -0.1,
		"suspicious": 0.3,
	}
	const STANCE_ACCEPT = 0.6
	const STANCE_PARTIAL = 0.35
	const EXECUTION_PRIORITY_TOP_MARGIN = 0.12
	const EXECUTION_PRIORITY_TOP_BONUS = 0.10

	## Shared-model suspicion attribution (`workshop/reason_attribution.gd`)
	## A suspect gets stated reasons once the acting value, or the judge's own value from the same
	## baseline, moves them this far (ReasonAttribution; the judge's since the acting layer, Dec 16).
	const REASON_MIN_SUSPECT_REQUESTED = 0.025
	const REASON_MIN_ITEM_CONTRIB = 0.03
	const REASON_MAX_PER_TARGET = 6
	const REASON_LOO_MIN_SHIFT = 0.08
	const REASON_LOO_COVERED_SHARE = 0.5
	const REASON_LOO_MAX_OTHER_CARDS = 6
	## Was 0.01: scaled by the acting squash (0.7) with the acting layer, as
	## REASON_MIN_SUSPECT_REQUESTED, since an incident's applied push is measured on what the NPC acts on.
	const REASON_CIRCUMSTANTIAL_MIN_APPLIED = 0.007
	const REASON_ELIMINATION_MIN_REQ = 0.15
	## A reason someone can name is faint when it did less than this share of their suspicion. If something they can't name did more, they say it's the
	## reports considered together first, and that reason after it (Michael, Dec 30; playtest 80217, note 7). Higher, and more people say only that.
	const REASON_FAINT_SHARE = 0.2
	## Someone's spoken reason (workshop/suspicion_cause.gd): how much of the suspicion must go without a card for it to be named, how many
	## cards are tried, for the card itself and for what it doesn't fit, and the most of one night's accounts there may be to try one of them: each try
	## takes a fifth of a second or so, and seconds with more. Proposed.
	const SPOKEN_CAUSE_MIN_SHARE = 0.25
	const SPOKEN_CAUSE_TESTS = 2
	const SPOKEN_BESIDE_TESTS = 2
	const SPOKEN_TEST_MAX_CARDS = 12

	## Shared-model source and interval doubt (`workshop/source_doubt.gd`)
	const DOUBT_CAUGHT_ALIBI_NIGHT = 0.75
	const DOUBT_CAUGHT_ALIBI_GENERAL = 0.55
	const DOUBT_GD_MAX_SOURCE_DOUBT = 0.5
	const DOUBT_GD_EVIL_TRUST_MIN = 0.45
	const DOUBT_GD_EVIL_SCALE = 0.85
	const DOUBT_GD_GOOD_TRUST_MIN = 0.60
	const DOUBT_ARG_MISLED_SCALE = 0.8
	const DOUBT_ARG_UNRELIABLE_SCALE = 0.5
	const DOUBT_ARG_CAP = 0.9
	const DOUBT_CHALLENGE_LYING_MIN_AGR = 0.6
	const DOUBT_CHALLENGE_STRONG_AGR = 0.75

	## Stage 2 Circumstantial Evidence Hub (`workshop/circumstantial.gd`)
	const CIRCUMSTANTIAL_INCIDENT_MAX = 0.015
	const CIRCUMSTANTIAL_TARGET_CAP = 0.045
	const CIRCUMSTANTIAL_GATE_REF = 0.06
	const CIRCUMSTANTIAL_GATE_PRIOR_PIVOT = 0.15
	const CIRCUMSTANTIAL_GATE_PRIOR_WEIGHT = 0.35
	const CIRCUMSTANTIAL_SMEAR_MIN = 0.005
	const CIRCUMSTANTIAL_SMEAR_MAX = 0.015
	const CIRCUMSTANTIAL_SMEAR_FRIEND_BONUS = 0.005
	const CIRCUMSTANTIAL_SMEAR_FRIEND_MIN_TRUST = 0.65
	const CIRCUMSTANTIAL_REFUSAL_FEAR_DISCOUNT = 0.25 / 0.35
	const CIRCUMSTANTIAL_STAGE1_NOISE_FLOOR = 0.01
	const CIRCUMSTANTIAL_ASSOC_MIN_SUSP = 0.32
	const CIRCUMSTANTIAL_HOSTILE_VOTE_MAX_SUSP = 0.28
	const CIRCUMSTANTIAL_HOSTILE_VOTE_MIN_TRUST = 0.45
	const CIRCUMSTANTIAL_SHIELDING_MIN_SUSP = 0.48
	const CIRCUMSTANTIAL_TRUST_MULT_BASE = 0.5
	const CIRCUMSTANTIAL_TRUST_MULT_CAP = 1.25

	## Theory persistence (`workshop/theory.gd`)
	const THEORY_BIAS_BASE = 3.0
	const THEORY_THRESHOLD_BASE = 1.0
	const THEORY_THRESHOLD_SLOPE = 4.0

	## Presentation venue multipliers (`game/workshop_presentation.gd`)
	const VENUE_MULTS = {
		"private": 1.0,
		"meeting": 0.6,
		"nomination": 0.5,
	}
	## How much of what moved a listener one cause must have done to be named as the reason in its reply; failing
	## that, the biggest two between them (workshop/reply_reason.gd). A half, approved by Michael, Dec 23.
	const REPLY_MAIN_CAUSE = 0.5
	const STANCE_MOVE = {
		"accept": 0.06,
		"partial": 0.02,
	}

	## Premise centring, option B (Michael, Nov 18; docs/design/premise_centring.md): what a
	## card adds when only presented cases brought it, and what a stored case's cards add
	## together, count in full on the case's target and at this share on everyone else. A
	## listener hearing "X is evil" weighs how far the case proves that, and under-registers
	## what it implies about the others.
	const PREMISE_BYSTANDER_SHARE = 1.0 / 3.0
	## Premise types that ask an alignment question about a person: a stored case's target
	## (`Shared.premise_targets`). Marked, secret and misled premises name no
	## alignment target.
	const PREMISE_ALIGNMENT_TYPES = ["evil", "demon", "suspicious", "good", "notdemon", "notrole", "lied", "truthful"]
	## The protect / believed-role preference from a presented premise needs at least this
	## agreement (CaseEval.shift). A rejected "X is good" no longer steers Warden picks.
	const PREMISE_PREF_MIN_AGREEMENT = 0.5
	## A "suspicious" premise halves its stored case's weight (`Connections.case_weight`):
	## what the case's cards add together counts at this share. Each card alone still counts
	## in full.
	const SUSPICIOUS_HEARING = 0.5
	## The venue's share of connections pressure (`WorkshopPresentation`): private / meeting.
	const SUSPICIOUS_PRESSURE_PER_RISE = {"private": 0.5, "meeting": 1.0}
	## Connections pressure (Michael, Nov 14). "Suspicious" is the early-game tool: one
	## basic incriminating reading should press its subject by about 0.3 at a meeting (with
	## a nomination's 0.4, about one disclosure tier). The rise is how far the case's cards,
	## read by themselves, lift its subject for the average listener; times this, up to the
	## cap, then the venue's share above. Measured Nov 14 on fresh 10-NPC games: a lone
	## Seer "yes" on a pair lifts its subject 3 points (the first Dowser's "1 of these 2" 6 to 8,
	## and its "1 of these 3" about 1; that gift was replaced Dec 31).
	const SUSPICIOUS_PRESSURE_CONNECTIONS_SCALE = 4.0
	const SUSPICIOUS_PRESSURE_CONNECTIONS_CAP = 0.5

	## Bounded reasoning attention profiles (`workshop/reasoner.gd`)
	## Attention salience (Reasoner._salience; premises pass step 0b). Naming the target outranks
	## being a gift reading; trust in the source is a tiebreak.
	const SALIENCE_BASE = 1.0
	const SALIENCE_TRUST = 0.1
	const SALIENCE_GIFT = 2.0
	const SALIENCE_TARGET = 4.0
	const SALIENCE_NAMED = 2.0
	const SALIENCE_EXCLUSION = 1.0
	## Recency (sim/recency.gd): attention drifts. A card loses salience by days since it was
	## learned or last brought up, at RECENCY_DECAY_LOW per day for Insight 0 down to
	## RECENCY_DECAY_HIGH for Insight 1, at most RECENCY_AGE_CAP. A card naming (or from)
	## today's topic gains RECENCY_TOPIC_WEIGHT times that person's topic weight (0..1).
	const RECENCY_DECAY_LOW = 0.5
	const RECENCY_DECAY_HIGH = 0.1
	const RECENCY_AGE_CAP = 3.0
	const RECENCY_TOPIC_WEIGHT = 1.5
	## The topic of the day: what each public act adds to a person's topic weight (summed,
	## capped at 1), and how much of it is left each following day.
	const RECENCY_TOPIC_EVENTS = {"nomination": 1.0, "accusation": 0.6, "argued": 0.6, "defence": 0.3}
	const RECENCY_TOPIC_DAILY = 0.5
	const INSIGHT_LOW_CUTOFF = 0.34
	const INSIGHT_MEDIUM_CUTOFF = 0.67
	const PROFILE_LOW = {
		"name": "Low",
		"cards": 4,
		"lines": 2,
		"support": 12,
		"rivals": 3,
		"complete": false,
	}
	const PROFILE_MEDIUM = {
		"name": "Medium",
		"cards": 8,
		"lines": 3,
		"support": 24,
		"rivals": 9,
		"complete": false,
	}
	const PROFILE_HIGH = {
		"name": "High",
		"cards": 12,
		"lines": 4,
		"support": 48,
		"rivals": 27,
		"complete": true,
	}



static var _fingerprint_cache: String = ""


static func fingerprint() -> String:
	if _fingerprint_cache != "":
		return _fingerprint_cache
	var src: String = FileAccess.get_file_as_string("res://sim/tuning.gd")
	# An export has no source to hash: its build stamp (res://build_stamp.json, added by
	# addons/build_stamp) carries the hash taken at export time. Read directly, as this file
	# loads nothing.
	var stamped: String = ""
	if src == "" and FileAccess.file_exists("res://build_stamp.json"):
		var stamp = JSON.parse_string(FileAccess.get_file_as_string("res://build_stamp.json"))
		if stamp is Dictionary:
			stamped = str(stamp.get("tuning", ""))
	if src != "":
		_fingerprint_cache = src.sha256_text().substr(0, 12)
	elif stamped != "":
		_fingerprint_cache = stamped
	else:
		_fingerprint_cache = JSON.stringify([
			Setup.SHARED_EXECUTION_PRIORITY_WEIGHT,
			Setup.IDLE_HAUNT_CHANCE,
			Setup.PRE_PHASE_CHAT_CHANCE,
			Workshop.PRIOR_K,
			Workshop.LEAN_MIN,
			Workshop.JURY_BELIEF_SCALE,
			Workshop.JURY_ALIGNMENT_COEFF,
			Workshop.REASON_MIN_SUSPECT_REQUESTED,
			Workshop.REASON_LOO_COVERED_SHARE,
			Workshop.DOUBT_CAUGHT_ALIBI_NIGHT,
			Workshop.CIRCUMSTANTIAL_SHIELDING_MIN_SUSP,
			Trust.CRED_CORROBORATION_MIN,
			Trust.RESENTMENT_NOMINATOR_SCALE,
			Trust.RESENTMENT_VOTER_SCALE,
			Trust.RESENTMENT_FADE,
			Trust.RESENTMENT_CAP,
			Trust.CIVIL_TALK_BASE,
			Roles.ONGOING_INFO_EARLY_CLAIM,
			Meeting.PUBLIC_CLAIM_DAY_SLOPE,
			Meeting.REVEAL_SUSPICION_PIVOT,
			Meeting.CONSENSUS_BASE,
			Meeting.CONSENSUS_CAP,
			Meeting.NOMINATION_BASE,
			Meeting.VOTE_BASE_NEED,
			Meeting.VOTE_PARANOIA_WEIGHT,
			Meeting.VOTE_URGENCY_PER_DEATH,
			Meeting.PLAYER_VOTE_YES_SLOPE,
			Workshop.EXECUTION_PRIORITY_TOP_MARGIN,
			Workshop.EXECUTION_PRIORITY_TOP_BONUS,
			Social.PLANTER_WHISPER_BONUS,
			Social.MURDER_RELAY_BONUS,
			Evil.MAX_DIRECT_PLANTS,
			Evil.PLANTER_MINION_BONUS,
		]).sha256_text().substr(0, 12)
	return _fingerprint_cache
