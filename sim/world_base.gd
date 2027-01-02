## The case's state and the helpers every part of the simulation uses (split from
## `sim/world.gd`). The simulation is one inheritance chain, so every method is World's:
## `world_base` <- `world_meeting` <- `world_night` <- `world`.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const NPC = preload("res://sim/npc.gd")
const DevLog = preload("res://sim/devlog.gd")
const Mind = preload("res://sim/mind.gd")
const Evil = preload("res://sim/evil.gd")
const Teamwork = preload("res://sim/evil_teamwork.gd")
const Social = preload("res://sim/social.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const ScriptedCase = preload("res://sim/scripted_case.gd")

var rng = RandomNumberGenerator.new()
var seed_value = 0
var dlog = DevLog.new()
var shadow_log = DevLog.new()   # legacy stream stays separate; detailed trace merges both
## Optional application adapter. Empty in simulation-only callers; no UI dependency.
var workshop_refresh: Callable
var workshop_reasons: Callable # deferred reason attribution: func(mind, target = "", mode = "") (purge 2a; per-target: Argon, Dec 30)
var workshop_cause: Callable # what a mind's suspicion of someone really rests on, for its words (workshop/suspicion_cause.gd)
var workshop_easing: Callable # and what eases it about someone
# Meeting testimony defers belief refreshes: a listener is refreshed just before they
# speak and once when testimony ends (Mind.flush_beliefs), not after every statement.
var defer_beliefs = false
var pending_beliefs: Array = []
var workshop_present: Callable
var workshop_roots: Callable # Read-only resolution of a relayed board case.
## The player's word on the record (game/credibility.gd): func(listener, direction, target, day, weight).
## Set by the game; the sim calls it when the player's answers are passed on or cited (sim/player_words.gd).
var player_statement: Callable
var workshop_reading_false: Callable # a heard reading the listener may know is false (LieGuilt.reading_false)
var detailed_logging = false    # opt-in in-memory trace for tests/tools; off in normal play
var trace_build = ""            # optional caller-supplied git/build identifier
var trace_tuning = ""           # optional caller-supplied tuning identifier

var npcs: Array = []
var by_id = {}
var day = 0
var phase = C.MORNING

var demon_id = ""
var first_demon_id = ""            # the demon at the start (a Scion may take over later)
var minion_id = ""                  # the first minion (kept for older code paths)
var minion_ids: Array = []
var bluffs: Array = []
## What may be in play (sim/script_def.gd). Set before setup(); null deals the Default script.
var case_script = null
var declared_demon_type = ""        # the player's demon-type declaration: "walker", "hexer" or "" (game/demon_declaration.gd)
var declaration_day = -1
var declaration_changes = 0
var evil_plan = {}

## Dynamic locations (crime scenes). id -> {name, block, victim, day, trace_block, trace_true, why, searched}
var scenes = {}
var case_traces: Array = []         # canonical trace records rolled so far in this case
var deaths_last_night: Array = []
var executed_today = ""
var executions: Array = []          # {day, id, nominator, yes, player_yes, player_nominated}
var night_walkers: Array = []       # last night: {id, block, path, why}
var changeling_id: String = ""      # who walked in a stolen face last night, or ""
var changeling_face: String = ""    # whose face it wore
var town_relationships: Array = [] # Rolled public bonds, captured before secret Lovers add a friendship.
var public_claims: Array = []       # {day, who, role}
## Claims taken back before the town (sim/take_back.gd; Michael, Dec 24): {who, was, now, day, phase, venue, hearers, why}. Always
## empty with "Good townsfolk may lie" off. Who claims what now is standing_claims(); public_claims stays the whole record.
var claims_withdrawn: Array = []
var withheld_refusals: Array = []   # refusals to give an owed reading (sim/mind_withheld.gd has the shape)
var stances = {}                    # accuser id -> {target, day}: their latest public accusation
var defences = {}                   # supporter id -> {target, day}: their latest public word for someone (M2c)
var meeting_arguments = []          # recency: [{day, target}] the player argued at a meeting
var suspicious_pressure = {}        # premises step 2: "target|cards" -> {sum, count, applied, venue, heard}
var totem = {}                      # the Revenant's hidden totem: {loc, day, owner} or {}
var totem_at_dawn = false           # a totem was in play when the day began (no new one today)
var totem_burned_day: int = -1      # the day the Demonologist last burned a totem: the town hears of it (Michael, Dec 6)
var curse = {}                      # the Revenant's curse: {victim, day} while someone is turned
var sexton_tolled_night = -1        # night the Sexton tolled the church bell
var sexton_suppression_night = -1   # night during which minions are suppressed
var scion_rose = ""                 # the Scion who became the demon, if any
var scion_rose_day: int = -1        # the day it rose (at that evening's hanging)
var scion_rose_from: String = ""     # the Demon it replaced
## Everything said or done in public (what evil, and anyone, can know without being told).
var public_log: Array = []          # {day, kind, subjects, by}
var spoken_for: Dictionary = {}     # id -> [{day, by}]: who has spoken up for them before the town (EvilFrames.believable; Michael, Jan 1)
## Readings of the dead passed on before the town by somebody who wasn't their reader, evil's inventions too: {by, src, entry}. The public log keeps only those
## that speak against somebody, and the dead's own log never says they were told (sim/burden_relevance.gd; Codex on #1788).
var relayed_readings: Array = []

## Meeting state (BotC-style: one nomination at a time, "on the block").
var meeting = {}

## Player tools and night choices.
var tools = {"ward": 1, "clemency": 1}
var daily_npc_shares: Array = []    # Non-strategizing NPC-to-NPC items spoken today
var _evening_chats_done_day: int = -1
var initial_good_roles: Array = []  # Good roles dealt at case start (unaffected by death/curse)
var initial_minion_ids: Array = []  # Minion ids dealt at case start (unaffected by Scion promotion)
var initial_evil_ids: Array = []    # Initial evil ids dealt at case start (unaffected by Revenant curse)
var initial_secret_holders: Array = [] # Good townsfolk dealt a secret modifier at case start
var burden_holder_id: String = ""       # the burden's holder ("" if none); secret_mod stays the source of truth
var burden_claims: Dictionary = {}  # burden kind -> who has claimed it, in order (burdens prototype)
var omen_restated: Dictionary = {} # id -> day it restated Ill-Omened as the nominee (burdens prototype)
var omen_unclaimed: Dictionary = {} # id -> day it was first nominated, able to speak, without claiming Ill-Omened
var breath_marks: Dictionary = {}   # night -> id a delayed Demon (Breathstealer) marked that night
var breath_visitors: Dictionary = {}  # marked id -> {by, night}: who visited them and when (their death scene is that walk's)
var omen_nights: Array = []        # the Ill-Omened's fallen omens: {executed, day, night} (burdens prototype)
var burden_told: Dictionary = {}    # "owner|listener" -> {day, phase} of the owner's first private telling (burdens prototype)
var town_hall_uses_left: int = Tuning.Setup.TOWN_HALL_USES_PER_CASE
var town_hall_shown_roles: Array = []
## The day the records were last consulted: once a day (Michael, Dec 6), -1 before the first.
var town_hall_day: int = -1
var _town_hall_rng: RandomNumberGenerator = null
var storyteller = null           # the Storyteller during play (sim/storyteller.gd), made at setup
var storyteller_setting: String = "balanced"  # the player's Storyteller setting (Storyteller.SETTINGS), fixed for the case
var good_lies: bool = false      # good people may lie about their gift, and anyone may take a claim back (Michael, Dec 24); fixed for the case
var player_ward = ""
var ward_saves: Array = [] # Player-only aftermath, recorded only when their sigil stops an attack.
var ability_log: Array = []     # which ability chose whom, and whether it worked (sim/ability_log.gd): hidden truth
var ward_nights: Dictionary = {} # night -> the NPC the Demonologist warded (its thanks at the next meeting)
var stock_beat_day: int = -1     # the day the meeting took stock of a hanging (once a game; Michael, Dec 18), -1 before
var confessor_loc: String = "" # tonight's summons place (the Confessor rework), "" when none
var player_vigil = ""
var player_vigil_seen: Array = []
var dark_nights: Dictionary = {}  # night -> {hanged, marked, demon}: that Demon couldn't be seen out (the Vindictus)
## A scripted case (the tutorial): what it fixes instead of rolling. Empty for every ordinary case
## (sim/scripted_case.gd).
var scripted: Dictionary = {}
var player_loc = "":
	set(at):
		player_loc = at
		if at != "" and not at in player_visits.get(time_key(), []):
			player_visits[time_key()] = player_visits.get(time_key(), []) + [at]
var player_visits: Dictionary = {}   # time_key -> [places the Demonologist went], for "You were there!" (Mind.answer_today)
var phase_player_loc = ""   # where the Demonologist spent the phase now ending (the Hexer's wariness)

var game_over = false
var winner = ""
var end_reason = ""
var max_days = 6
var n_npcs = 7

# ---------------------------------------------------------------- helpers

func shuffled(arr: Array) -> Array:
	var a = arr.duplicate()
	for i in range(a.size() - 1, 0, -1):
		var j = rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t
	return a

func pick(arr: Array):
	if arr.is_empty():
		return null
	return arr[rng.randi_range(0, arr.size() - 1)]

func chance(p: float) -> bool:
	return rng.randf() < p

## Test RFC H1/H2 (Michael, Dec 13). Only decision_roll, decision_pick and Mind.decide use this hook.
## Always take the real draw first. Keyed, daily and Storyteller rolls stay independent.
## Optional per-world callback, never installed in play or stored in a save.
var decision_draw_override: Callable

func decision_draw(n, topic: String, target: String = "", event: String = "") -> float:
	var draw: float = rng.randf()
	if decision_draw_override.is_valid():
		return decision_draw_override.call(day, phase, n.id if n != null else "world", topic, target, event, draw, 0)
	return draw

## The original single draw and comparison, with an observational decision record.
func decision_roll(n, topic: String, p: float, inputs: Dictionary = {}, target: String = "", comparison: String = "<") -> bool:
	var draw := decision_draw(n, topic, target)
	var yes = draw <= p if comparison == "<=" else draw < p
	if dlog.live_feed != null and dlog.live_feed.enabled:
		dlog.decision(n.id if n != null else "world", topic, "roll", yes,
			{"mechanism": "probability", "inputs": inputs, "probability": p, "threshold": p, "draw": draw, "comparison": comparison}, target)
	return yes

func decision_pick(n, topic: String, options: Array, inputs: Dictionary = {}, target: String = ""):
	if options.is_empty(): return null
	var index = rng.randi_range(0, options.size() - 1)
	if decision_draw_override.is_valid():
		index = decision_draw_override.call(day, phase, n.id if n != null else "world", topic, target, "", index, options.size())
	if dlog.live_feed != null and dlog.live_feed.enabled:
		var weights = {}
		var labels = {}
		for i in range(options.size()):
			weights[str(i)] = 1.0
			labels[str(i)] = str(options[i].name) if options[i] is Object else str(options[i])
		dlog.decision(n.id if n != null else "world", topic, "roll", labels[str(index)],
			{"mechanism": "uniform choice", "weights": weights, "choices": labels, "selected": str(index), "draw": index, "inputs": inputs}, target)
	return options[index]

func observe_decision(n, topic: String, result, details: Dictionary, target: String = "") -> void:
	if dlog.live_feed != null and dlog.live_feed.enabled:
		dlog.decision(n.id if n != null else "world", topic, "evaluation", result, details, target)

func observe_weighted(n, topic: String, candidates: Array, selected: String, draw: float, inputs: Dictionary, target: String, none_weight: float = 0.0) -> void:
	if dlog.live_feed == null or not dlog.live_feed.enabled: return
	var weights = {"nothing": none_weight}
	for c in candidates:
		var key: String = c[1].get("key", c[1].get("kind", "option"))
		weights[key] = weights.get(key, 0.0) + maxf(float(c[0]), 0.0)
	dlog.decision(n.id, topic, "roll", selected, {"mechanism": "weighted choice", "weights": weights,
		"selected": selected, "draw": draw, "comparison": "cumulative weights", "inputs": inputs}, target)

func observe_ranked(n, topic: String, candidates: Dictionary, selected: String, noise_max: float) -> void:
	if dlog.live_feed == null or not dlog.live_feed.enabled: return
	for id in candidates:
		var threshold = -INF
		for other in candidates:
			if other != id: threshold = maxf(threshold, float(candidates[other].score))
		var c: Dictionary = candidates[id]
		if candidates.size() == 1:
			observe_decision(n, topic, id == selected, {"gate": "only eligible candidate; no competing threshold", "score": c.score,
				"draw": c.get("raw_draw", c.noise), "noise": c.noise, "parts": c.get("parts", {})}, id)
			continue
		observe_decision(n, topic, id == selected, {"score": c.score, "threshold": threshold,
			"comparison": ">", "draw": c.get("raw_draw", c.noise), "noise": c.noise, "noise_min": 0.0, "noise_max": noise_max,
			"parts": c.get("parts", {}), "inputs": c.get("inputs", {}), "note": "Local chance against the other OBSERVED scores; not the full strategy likelihood"}, id)

func attach_decision_feed(feed) -> void:
	dlog.live_feed = feed
	shadow_log.live_feed = feed
	var weak_world = weakref(self)
	feed.resolve_actor = func(id, source):
		var world = weak_world.get_ref()
		if world == null: return {"name": id, "stats": {}}
		var n = world.by_id.get(id)
		if n == null: return {"name": "Town" if id == "world" else id, "stats": {}}
		if source == "shadow" and n.shadow != null: n = n.shadow
		var stats: Dictionary = n.traits.duplicate()
		stats.merge({"trust": n.trust, "pressure": n.pressure, "day": world.day, "paranoia": Mind.paranoia(world, n)})
		return {"name": n.name, "stats": stats}

func npc(id: String):
	return by_id.get(id)

func living() -> Array:
	return npcs.filter(func(n): return n.alive)

func living_good() -> Array:
	return npcs.filter(func(n): return n.alive and not n.is_evil())

func demon():
	return by_id[demon_id]

## The first minion (older code paths). Prefer minions() or a role lookup.
func minion():
	return by_id[minion_id]

func minions() -> Array:
	return minion_ids.map(func(i): return by_id[i])

## The living evil team (the demon, minions, anyone the Revenant turned).
func evil_team() -> Array:
	return npcs.filter(func(n): return n.alive and n.is_evil())

## The NPC holding a role who's alive, or null.
func living_with_role(r: String):
	# The living one: a Scion takes the hanged Demon's role, so two people can share it.
	for n in npcs:
		if n.role == r and n.alive:
			return n
	return null

## Gifts that read people see a Marked townsfolk as evil (or the demon) half the time.
func registers_evil(n) -> bool:
	if n.is_evil():
		return true
	return n.secret_mod == "marked" and chance(Tuning.Setup.MARKED_EVIL_CHANCE)

func registers_demon(n) -> bool:
	if n.id == demon_id:
		return true
	return n.secret_mod == "marked" and chance(Tuning.Setup.MARKED_DEMON_CHANCE)

func npc_with_role(r: String):
	for n in npcs:
		if n.role == r:
			return n
	return null

func role_in_play(r: String) -> bool:
	return npc_with_role(r) != null

func phase_name() -> String:
	return C.PHASES[phase]

func time_key(d: int = -1, p: int = -1) -> String:
	if d < 0:
		d = day
	if p < 0:
		p = phase
	return "%d:%d" % [d, p]

func loc_name(l: String) -> String:
	if scenes.has(l):
		return scenes[l]["name"]
	if l.begins_with("home_") and by_id.has(l.substr(5)):
		return "%s's home" % by_id[l.substr(5)].name
	return C.loc_name(l)

func loc_block(l: String) -> String:
	if scenes.has(l):
		return scenes[l]["block"]
	if l.begins_with("home:") or l.begins_with("night:"):
		return l.substr(l.find(":") + 1)
	if l.begins_with("home_") and by_id.has(l.substr(5)):
		return by_id[l.substr(5)].home_block
	return C.loc_block(l)

func all_locations() -> Array:
	var out: Array = C.LOCATIONS.keys()
	for s in scenes.keys():
		out.append(s)
	return out

func player_locations() -> Array:
	var out: Array = all_locations()
	for pb in C.PLAYER_BUILDINGS.keys():
		out.append(pb)
	return out

func locations_on(block: String) -> Array:
	return all_locations().filter(func(l): return loc_block(l) == block)

func player_locations_on(block: String) -> Array:
	return player_locations().filter(func(l): return loc_block(l) == block)

## Whether the records can be consulted today: uses left this case, and not yet today.
func town_hall_open_today() -> bool:
	return town_hall_uses_left > 0 and town_hall_day != day


## Consult Town Hall census records: returns {roles: [r0, r1], in_play: r_in, uses_left: int}
## using a dedicated deterministic RNG stream so passive simulation RNG is never perturbed.
func consult_town_hall() -> Dictionary:
	if not town_hall_open_today():
		return {}
	if _town_hall_rng == null:
		_town_hall_rng = RandomNumberGenerator.new()
		_town_hall_rng.seed = hash([seed_value, n_npcs, "town_hall"])
	var in_pool: Array = initial_good_roles.filter(func(r): return not (r in town_hall_shown_roles))
	var out_pool: Array = case_script.town.filter(func(r): return not (r in initial_good_roles) and not (r in town_hall_shown_roles))
	if in_pool.is_empty() or out_pool.is_empty():
		return {}
	var pair: Array = ScriptedCase.town_hall_pair(self, Tuning.Setup.TOWN_HALL_USES_PER_CASE - town_hall_uses_left)
	var r_in: String
	var r_out: String
	if pair.size() == 2:
		r_in = pair[0] if pair[0] in initial_good_roles else pair[1]
		r_out = pair[1] if r_in == pair[0] else pair[0]
	else:
		r_in = in_pool[_town_hall_rng.randi_range(0, in_pool.size() - 1)]
		# Leaning evil, the record never clears a role evil is bluffing (Michael, Dec 8), when there's
		# another to show. The draw stays the Town Hall's own, one roll as before.
		var bluffed: Array = town_hall_bluff_roles()
		var safe_out: Array = out_pool.filter(func(r): return not (r in bluffed))
		if not safe_out.is_empty() and safe_out.size() < out_pool.size() and storyteller != null \
				and storyteller.leans_evil(self, "town_hall_out", {"bluffs": bluffed.filter(func(r): return r in out_pool)}):
			out_pool = safe_out
		r_out = out_pool[_town_hall_rng.randi_range(0, out_pool.size() - 1)]
		pair = [r_in, r_out] if _town_hall_rng.randi_range(0, 1) == 0 else [r_out, r_in]
	town_hall_shown_roles.append(r_in)
	town_hall_shown_roles.append(r_out)
	town_hall_uses_left -= 1
	town_hall_day = day
	dlog.add("town_hall", "player", "", {"roles": pair.duplicate(), "in_play": r_in, "uses_left": town_hall_uses_left},
		"Town Hall records: %s vs %s (in play: %s; %d left)." % [r_in, r_out, r_in, town_hall_uses_left])
	return {"roles": pair, "in_play": r_in, "uses_left": town_hall_uses_left}

## The roles evil is bluffing or holds in reserve to bluff: the Demon's bluffs and the roles its
## living team was given to bluff or has claimed in public. The Town Hall's evil lean keeps these
## out of its "not in play" side.
func town_hall_bluff_roles() -> Array:
	var out: Array = bluffs.duplicate()
	for e in evil_team():
		if not e.alive:
			continue
		var b: String = str(evil_plan.get("bluffs", {}).get(e.id, ""))
		if b != "" and not (b in out):
			out.append(b)
		if e.claim_public and str(e.claimed_role) != "" and not (str(e.claimed_role) in out):
			out.append(str(e.claimed_role))
	return out

func npcs_at(l: String) -> Array:
	return npcs.filter(func(n): return n.alive and n.loc == l)

## Nearest living neighbours on the lane ring (left, right), excluding self.
func living_neighbours(n) -> Array:
	var ring_sorted = npcs.duplicate()
	ring_sorted.sort_custom(func(a, b): return a.ring < b.ring)
	var idx = ring_sorted.find(n)
	var out: Array = []
	var size = ring_sorted.size()
	for dir in [-1, 1]:
		for step in range(1, size):
			var m = ring_sorted[(idx + dir * step + size) % size]
			if m == n:
				break
			if m.alive:
				if not out.has(m):
					out.append(m)
				break
	return out

func set_log_time() -> void:
	dlog.set_time(day, "Setup" if (day == 0 and phase != C.NIGHT) else phase_name())

func _names(ids: Array) -> String:
	var names: Array = ids.map(func(i): return by_id[i].name)
	if names.size() == 2:
		return "%s and %s" % names
	return ", ".join(PackedStringArray(names))

## Whether a Martyr's save proved this soul good before the town (playtest 73881, Michael's note 4).
func proven_good(id: String) -> bool:
	return public_log.any(func(e): return e["kind"] == "martyr_declared" and id in e["subjects"] and e.get("data", {}).get("saved", false))

## The public claims that still stand: all of them but those taken back.
func standing_claims() -> Array:
	return load("res://sim/take_back.gd").standing(self) if not claims_withdrawn.is_empty() else public_claims

## Somebody spoke up for `id` before the town, or the Demonologist put a case that they're good.
func note_spoken_for(id: String, by: String) -> void:
	if id != "" and id != by:
		spoken_for.get_or_add(id, []).append({"day": day, "by": by})

func public_event(kind: String, subjects: Array, by: String, data: Dictionary = {}) -> void:
	if subjects.is_empty():
		return
	var e = {"day": day, "kind": kind, "subjects": subjects.duplicate(), "by": by}
	if kind in ["curse", "curse_lifted", "omen_hanged"]:
		e["phase"] = phase # The announced boundary's public clock time.
	if not data.is_empty():
		e["data"] = data.duplicate(true)
	public_log.append(e)

## Total voters at a meeting: living NPCs plus the player.
func voter_count() -> int:
	return living().size() + 1

## Seats round the meeting circle, clockwise: the player first, then the living townsfolk in
## roster order. (The view draws the player at the bottom; clockwise on screen.)
func seats() -> Array:
	var out: Array = ["player"]
	for n in living():
		out.append(n.id)
	return out

## BotC voting order: the hand starts with the seat clockwise of the nominee, goes round,
## and the nominee votes last.
func vote_order(nominee: String) -> Array:
	var s: Array = seats()
	var i = s.find(nominee)
	if i < 0:
		return s
	var out: Array = []
	for k in range(1, s.size() + 1):
		out.append(s[(i + k) % s.size()])
	return out

## BotC threshold: at least half the voters, rounded up.
func vote_threshold() -> int:
	return int(ceil(voter_count() / 2.0))


## Whether the Sexton tolls tonight, and whether it works (a broken gift tolls for nothing).
## The Sexton's bell suppresses minions "until the following night": the toll night and the
## day after it (executions, the Breathstealer, the Revenant's curse, the Scion's rise).
func is_minion_suppressed() -> bool:
	if sexton_suppression_night < 0:
		return false
	return day == sexton_suppression_night or (day == sexton_suppression_night + 1 and phase != C.NIGHT)

# ---------------------------------------------------------------- dev snapshots

func snapshot(tag: String) -> void:
	var s = {}
	for n in npcs:
		if not n.alive:
			continue
		var sus = {}
		for k in n.suspicion.keys():
			if by_id[k].alive:
				sus[k] = snappedf(Mind.susp(n, k), 0.01)
		s[n.id] = {"loc": n.loc, "poisoned": n.poisoned, "trust": snappedf(n.trust, 0.01), "trust_cap": n.trust_cap,
			"pressure": snappedf(n.pressure, 0.01), "claim": n.claimed_role, "max_tier": n.max_tier, "suspicion": sus}
	var shadows = {}
	for n in npcs:
		if n.alive and n.shadow != null:
			shadows[n.id] = Mind.shadow_view(self, n)
	var d = {"tag": tag, "npcs": s}
	if not shadows.is_empty():
		d["shadow"] = shadows  # evil NPCs' "if I were good" view (debug only)
	dlog.add("snapshot", "world", "", d)

## Capture boundaries catch direct assignments, including death/conversion resets.
## Does not create/sync shadow minds or mutate any gameplay state.
## A fingerprint of everything the minds hold and the world's random stream, at full
## precision, for the dev log (Game._finish_command; the 16010 replay drift, Nov 18: play and
## replay parted below anything the log recorded). Per NPC, a hash of its suspicion, trust,
## credibility, NPC trust and Workshop state (the connections memory, presentations and
## cached reasoning), real mind and shadow; and the world's RNG state. Strings, so a JSON
## round trip keeps them exact. The replay compares them (LogReplay.digest_hooks).
func state_digest() -> Dictionary:
	var minds: Dictionary = {}
	for n in npcs:
		var parts: Array = [n.suspicion, n.trust, n.credibility, n.npc_trust, n.workshop_state]
		if n.shadow != null:
			parts.append([n.shadow.suspicion, n.shadow.trust, n.shadow.credibility, n.shadow.npc_trust, n.shadow.workshop_state])
		minds[n.id] = str(hash(parts))
	return {"rng": str(rng.state), "minds": minds}
