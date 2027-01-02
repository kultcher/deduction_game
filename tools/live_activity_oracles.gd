## Test-only GDScript reference oracles moved out of workshop/live_activity_factors.gd and
## workshop/live_activity_profiles.gd. Used solely by parity tests under tools/ (e.g.,
## test_contest_batch_parity.gd, test_monitor_rework.gd); never loaded by game scripts.
extends RefCounted

const Activity = preload("res://workshop/live_activity.gd")
const SolverBackend = preload("res://workshop/solver_backend.gd")
const Tuning = preload("res://sim/tuning.gd")


## GDScript reference oracle for sighting contests (parity tests only; own_face rules run in
## C# RecomputeFaceFields since Michael, Dec 27).
static func sighting_contests_slow(
	view: Dictionary,
	ids: Array,
	env: Dictionary,
	cards: Array,
	checked: Array,
	curse: Dictionary,
	profiles: Array,
	guard_items: Array,
	by_person: Dictionary,
	silent: Dictionary,
	passed_on: Dictionary,
	cursed_by: Dictionary,
	private_ids: Array,
	disproved: Dictionary,
	has_curse: bool,
	stride: int,
	bridge,
	skip_balance: bool = false
) -> Array:
	var n: int = ids.size()
	var alt_cache: Dictionary = {}   # [full sighters, cursed-only sighter] -> raw profiles
	var guard_cache: Dictionary = {}   # the same key -> the guard subsets' demon columns
	var minus_cache: Dictionary = {}   # the same key -> the cards left, with the outings they force
	var told_cache: Dictionary = {}   # the same key -> the cards left
	var outsider_cache: Dictionary = {}  # same keys, without the private cards
	var outsider_with: Dictionary = {}   # private ids -> everyone's profiles without those cards
	var outsider_profiles: Callable = func(private: Array) -> PackedFloat64Array:
		var pkey: String = str(private)
		if not outsider_with.has(pkey):
			var outside: Array = (checked if private.size() == private_ids.size() else Activity._with_forced(view, cards.filter(func(x): return str(x.get("id", "")) not in private))) \
				.filter(func(x): return str(x.get("id", "")) not in private)
			var p_out: Dictionary = Activity._pack_activity_cards(ids, env.homes, outside, {}, {}, curse, env.get("summon", []), env.get("face", {}))
			outsider_with[pkey] = bridge.LiveAllProfiles(env.has_curse, env.homes, env.deaths, env.demon_events, env.has_curse, env.curse_from, env.curse_until,
				p_out.ints, p_out.doubles)
		return outsider_with[pkey]
	var evil_n: float = float(view.get("evil_count", 1))
	var weights: Array = [maxf(0.0, 1.0 - evil_n / float(n)), maxf(0.0, evil_n - 1.0) / float(n), 1.0 / float(n)]
	# The profile without `full`'s sightings and the ones `cursed` told while converted.
	var alt_of: Callable = func(pi: int, full: Array, cursed: int) -> Dictionary:
		var private: Array = []
		if not skip_balance:
			private = private_ids.duplicate()
			for t in full + ([cursed] if cursed >= 0 else []):
				for id in disproved.get("%s:%s" % [ids[pi], ids[t]], []):
					if not id in private:
						private.append(id)
			private.sort()
		var key: String = str([full, cursed])
		if not alt_cache.has(key):
			var full_ids: Array = full.map(func(x): return ids[x])
			var cursed_id: String = ids[cursed] if cursed >= 0 else ""
			var minus: Array = cards.filter(func(c):
				var src: String = str(c.get("source", ""))
				var rel: String = str(c.get("relay_source", "~"))
				var movement: bool = c.kind == "sighting" or (c.kind == "report" and str(c.get("role", "")) in ["nightwatch", "confessor"]) or Activity._monitor_nobody(c)
				if Activity.made_up_by(Activity.passers_of(view, c), full, cursed):
					return false
				if c.kind == "alibi" and c.has("relay_source") and not c.get("quoted", false):
					return not (rel in full_ids or (rel == cursed_id and Activity._told_cursed(curse, c)))
				if c.kind == "alibi" and not c.get("quoted", false) and str(c.get("subject", "")) != src:
					return not (src in full_ids or (src == cursed_id and Activity._told_cursed(curse, c)))  # a witness's vouch (Codex on #993)
				return not (movement and (src in full_ids or rel in full_ids or ((src == cursed_id or rel == cursed_id) and Activity._told_cursed(curse, c)))))
			told_cache[key] = minus
			minus = Activity._with_forced(view, minus)  # Forced outings re-inferred from what's left.
			var packed_minus: Dictionary = Activity._pack_activity_cards(ids, env.homes, minus, {}, {}, curse, env.get("summon", []), env.get("face", {}))
			alt_cache[key] = bridge.LiveAllProfiles(
				has_curse, env.homes, env.deaths, env.demon_events, has_curse, env.curse_from, env.curse_until,
				packed_minus.ints, packed_minus.doubles)
			if not guard_items.is_empty():
				# With quiet-night guards, the same alternative with each guard subset's attacks
				# (Codex on #243): removing a witness's sightings keeps the guards' evidence.
				guard_cache[key] = Activity._guard_alt(guard_items, env, packed_minus, has_curse, stride)
			minus_cache[key] = minus
		var out_key: String = key + str(private)
		if not skip_balance and not private.is_empty() and not outsider_cache.has(out_key):
			# Without what the listener saw, an outing only it forced goes too (review of #1252): left
			# in, where no stolen face was possible, the glimpse came back as "someone was out".
			var minus_out: Array = minus_cache[key].filter(func(x): return str(x.get("id", "")) not in private) if private.size() == private_ids.size() \
				else Activity._with_forced(view, told_cache[key].filter(func(x): return str(x.get("id", "")) not in private))
			var packed_out: Dictionary = Activity._pack_activity_cards(ids, env.homes, minus_out, {}, {}, curse, env.get("summon", []), env.get("face", {}))
			outsider_cache[out_key] = bridge.LiveAllProfiles(
				has_curse, env.homes, env.deaths, env.demon_events, has_curse, env.curse_from, env.curse_until,
				packed_out.ints, packed_out.doubles)
		var raw: PackedFloat64Array = alt_cache[key]
		var b: int = pi * stride
		var alt: Array = [raw[b], raw[b + 1], raw[b + 2], raw[b + 3] if has_curse else 0.0]
		var c: float = 1.0
		if not skip_balance:
			var with_c: Array = [float(profiles[pi].good), float(profiles[pi].minion), float(profiles[pi].demon)]
			var alt_c: Array = alt
			if not private.is_empty():
				var raw_o: PackedFloat64Array = outsider_cache[out_key]
				var out_w: PackedFloat64Array = outsider_profiles.call(private)
				with_c = [out_w[b], out_w[b + 1], out_w[b + 2]]
				alt_c = [raw_o[b], raw_o[b + 1], raw_o[b + 2]]
			c = 0.0
			for a in range(3):
				c += weights[a] * (with_c[a] / alt_c[a] if alt_c[a] > 1e-30 else 1.0)
		var out_sub: Dictionary = {"alt": alt, "c": c}
		if guard_cache.has(key):
			out_sub["guard_alt"] = guard_cache[key].map(func(col): return col[pi])
		return out_sub
	var out: Array = []
	var persons: Array = by_person.keys()
	persons.sort()
	for pi in persons:
		var sighters: Array = Activity.contested_tellers(by_person[pi], silent.get(pi, {}), passed_on.get(pi, {}))
		var k: int = sighters.size()
		var subsets: Array = []
		for m in range(1, 1 << k):
			var full: Array = []
			for j in range(k):
				if m & (1 << j):
					full.append(sighters[j])
			full.sort()
			subsets.append(alt_of.call(pi, full, -1))
		# A sighter the curse converted is evil only for what they told while converted
		# (Chronology.statement_time against the curse window): in a world where they are the
		# converted person, only those sightings are removed.
		var conv: Array = []
		for j in range(k):
			if not cursed_by.has("%d:%d" % [pi, sighters[j]]):
				conv.append([])
				continue
			var per: Array = []
			for m in range(1, 1 << k):
				if not (m & (1 << j)):
					continue
				var full: Array = []
				for jj in range(k):
					if jj != j and m & (1 << jj):
						full.append(sighters[jj])
				full.sort()
				per.append(alt_of.call(pi, full, sighters[j]))
			conv.append(per)
		out.append({"person": pi, "sighters": sighters, "subsets": subsets, "converted": conv})
	return out


## GDScript reference oracle for Scion succession splits (parity tests only; own_face rules
## run in C# RecomputeFaceFields since Michael, Dec 27).
static func scion_succession_splits_slow(view: Dictionary, ids: Array, env: Dictionary, cards: Array, guard_items: Array = []) -> Array:
	var out: Array = []
	# Same test the judge's role universe uses (Solver._scion_on_script / RoleConstraints):
	# empty script_minions means unknown script (allow Scion); otherwise require "scion".
	var minions: Array = view.get("script_minions", [])
	if not (minions.is_empty() or ("scion" in minions)):
		return out
	var execs: Dictionary = view.get("timeline", {}).get("executions", {})
	if execs.is_empty():
		return out
	var nights: Array = []
	for c in Activity.relevant(cards):
		if c.get("night", -1) >= 0 and c.night not in nights:
			nights.append(c.night)
	if nights.is_empty():
		return out
	var bridge = SolverBackend._bridge()
	var n: int = ids.size()
	var curse_dict: Dictionary = view.get("chronology", {}).get("curse", {})
	var side_eval := func(side_cards: Array) -> Dictionary:
		var rmap: Dictionary = {}
		var packed: Dictionary = Activity._pack_activity_cards(ids, env.homes, side_cards, {}, rmap, curse_dict, env.get("summon", []), env.get("face", {}))
		var raw_p: PackedFloat64Array = bridge.LiveAllProfiles(
			false, env.homes, env.deaths, env.demon_events, env.has_curse, env.curse_from, env.curse_until,
			packed.ints, packed.doubles
		)
		var profs: Array = []
		profs.resize(n)
		for i in range(n):
			var b: int = i * 3
			profs[i] = {"good": raw_p[b], "minion": raw_p[b + 1], "demon": raw_p[b + 2]}
		var scenes: Array = Activity._build_scene_tables_cs(view, ids, env, side_cards, packed)
		var g_alt: Array = Activity._guard_alt(guard_items, env, packed, false, 3) if not guard_items.is_empty() else []
		return {"profiles": profs, "scenes": scenes, "guard_alt": g_alt}
	var death_ticks: Dictionary = view.get("timeline", {}).get("death_ticks", {})
	for day_str in execs:
		var exec_day: int = int(day_str)
		if not nights.any(func(ng): return ng < exec_day):
			continue
		var alive_before: int = 0
		for p in view.people:
			if death_ticks.get(p.id, 2147483647) >= exec_day * 4 + 2:
				alive_before += 1
		if alive_before < 5:
			continue
		var pre_cards: Array = []
		var post_cards: Array = []
		for c in cards:
			var ng: int = int(c.get("night", -1))
			if ng < 0 or ng < exec_day:
				pre_cards.append(c)
			if ng < 0 or ng >= exec_day:
				post_cards.append(c)
		var pre_side: Dictionary = side_eval.call(pre_cards)
		var post_side: Dictionary = side_eval.call(post_cards)
		var alive_mask: int = 0
		for i in range(n):
			if exec_day < env.deaths[i]:
				alive_mask |= (1 << i)
		for exec_id in execs[day_str]:
			var idx: int = ids.find(exec_id)
			if idx >= 0:
				var split: Dictionary = {"exec_day": exec_day, "executed_idx": idx, "alive_demon_mask": alive_mask, "pre_profiles": pre_side.profiles, "post_profiles": post_side.profiles, "pre_scenes": pre_side.scenes, "post_scenes": post_side.scenes}
				if not guard_items.is_empty():
					split["pre_guard_alt"] = pre_side.guard_alt
					split["post_guard_alt"] = post_side.guard_alt
				out.append(split)
	return out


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
	var p_walk: float = Activity.monitor_walked_prob_gd(mt, world, day_type)
	var q: float = float(Tuning.Roles.MONITOR_BROKEN_WALKED_CHANCE) / float(script_roles)
	# "No one walked" (A8, Michael, Dec 7): an evil or broken Monitor says it the rest of the
	# time (1 - MONITOR_BROKEN_WALKED_CHANCE), so an honest one's is weighed by pNobody over that
	# (LiveActivityKernel).
	if bool(mt.get("nobody", false)):
		p_walk = Activity.monitor_nobody_prob_gd(mt, world, day_type)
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
