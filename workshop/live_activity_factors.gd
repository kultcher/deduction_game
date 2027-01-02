## The joint movement factor machinery: list mixing, the sighting contests, the quiet-night
## Warden guards, the Hexer's kills and successions, the scene tables, and the C# factor
## handles (split from `workshop/live_activity.gd`; part of LiveActivity's inheritance chain).
extends "res://workshop/live_activity_pack.gd"
static var _factor_handles: Dictionary = {}
static var _factor_handle_cap: int = 8192
static var _factor_clear_pending: bool = false
static var _contests_result_cache: Dictionary = {}
static var _home_variant_cache: Dictionary = {}
const HOME_VARIANT_CACHE_CAP: int = 2048
static var _log_good_cache: Dictionary = {}
static var _core_cache: Dictionary = {}
static var _monitor_crossing_cache: Dictionary = {}
static var _scene_crossing_cache: Dictionary = {}
static var _mru_factor = null
static var _mru_handle: int = -1
static var _mru_epoch: int = -1
static var _mru_norm: int = 0

## Diagnostics: turn the Hexer factor off to measure what it adds (tools only).
static var hex_factor_enabled: bool = true
## Diagnostics: turn the sighter contests off (_sighting_contests; tests and tools only).
static var sighter_contests_enabled: bool = true
## Exact reuse of unchanged data across Lamplighter count-mix leaves and dark=1 balance C (PR 1).
static var leaf_reuse_enabled: bool = true

## The reports to mix as sound or broken as a whole (Michael, Nov 18): a Night Watch's that the listener has been argued out of
## ("broken_chance", CaseEval._list_broken) or that was told under an omen, and Lamplighters' counts.
static func _mixed_lists(view: Dictionary, cards: Array) -> Array:
	var ids: Array = view.people.map(func(p): return p.id)
	# A Lamplighter's count is mixed the same way (Michael, Nov 19, the Lamplighter fix (b),
	# step 1), whatever its broken chance: in a world where its teller is evil it says nothing
	# (CaseEval._list_broken stamps `count_mix`). Lists and counts share one cap.
	var lists: Array = cards.filter(func(c): return c.get("kind", "") == "report" and not c.get("quoted", false) and not c.get("duty_only", false) and ids.has(str(c.get("source", ""))) \
		and ((str(c.get("role", "")) == "nightwatch" and (float(c.get("broken_chance", 0.0)) > 0.0 or not c.get("omen_claimants", []).is_empty())) or (str(c.get("role", "")) == "lamplighter" and c.get("count_mix", false))))
	# CaseEval._list_broken picks at most SourceDoubt.LIST_MIX_MAX; the cap here is only a guard.
	lists.sort_custom(func(a, b): return int(a.get("night", -1)) > int(b.get("night", -1)) or (int(a.get("night", -1)) == int(b.get("night", -1)) and str(a.id) < str(b.id)))
	return lists.slice(0, 2)

## The movement factor, mixed over each list being sound or broken: in a world where the
## watcher is good, the list is sound (every name at its small error) with chance 1 - b, or
## broken (it says nothing about who walked) with chance b, the watcher's poison and
## Delusional priors; a broken list clears nobody. In a world where the watcher is evil the
## sighting contest already lets it say anything. The kernel weighs the two by fit
## (LiveActivityKernel.ScoreMixed).
static func _join_nonempty(sigs: PackedStringArray) -> String:
	var out := PackedStringArray()
	for s in sigs:
		if s != "":
			out.append(s)
	return "|".join(out)

static func _build_mix_ctx(view: Dictionary, cards: Array) -> Dictionary:
	var ids: Array = view.people.map(func(p): return p.id)
	var env: Dictionary = _pack_view_env(view, ids)
	var curse: Dictionary = view.get("chronology", {}).get("curse", {})
	var ch_share: bool = changeling_share(view) > 0.0
	var s_reach = summon_reach(view)
	var has_mon: bool = cards.any(func(c): return str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "monitor")
	var has_struct_trace: bool = cards.any(func(x): return str(x.get("kind", "")) == "trace" and x.get("data", {}) is Dictionary and x.get("data", {}).has("family"))
	var d_share: float = day_demon_share(view)
	var need_presence: bool = d_share > 0.0 and hex_factor_enabled
	# _scion_succession_splits_cs splits cards by night around executions (Lantern on #1388).
	var need_split_night: bool = not view.get("timeline", {}).get("executions", {}).is_empty() and (view.get("script_minions", []).is_empty() or "scion" in view.get("script_minions", []))
	var face_ends: int = int(env.get("face", {}).get("ends", 2147483647)) if float(env.get("face", {}).get("share", 0.0)) > 0.0 else 2147483647
	var own: Dictionary = view.get("own_home", {})
	var me_id: String = str(own.get("self", ""))
	var home_nights: Dictionary = own.get("nights", {})
	var out_nights: Dictionary = own.get("out_nights", {})
	var n: int = cards.size()
	var core_sigs := PackedStringArray()
	core_sigs.resize(n)
	var lg_sigs := PackedStringArray()
	lg_sigs.resize(n)
	var priv_mask := PackedByteArray()
	priv_mask.resize(n)
	var seen_core_meta: Dictionary = {}
	var seen_lg_meta: Dictionary = {}
	var core_tn: Dictionary = {}
	var lg_tn: Dictionary = {}
	for i in range(n):
		var c: Dictionary = cards[i]
		var ck: String = str(c.get("kind", ""))
		var role: String = str(c.get("role", ""))
		var is_priv: bool = bool(c.get("known_self", false))
		if not is_priv and me_id != "" and ck == "sighting" and not bool(c.get("quoted", false)) and me_id in c.get("subjects", [c.get("subject", "")]):
			var nk: String = str(int(c.get("night", -1)))
			is_priv = home_nights.has(nk) or (out_nights.has(nk) and str(c.get("block", "")) not in out_nights[nk])
		priv_mask[i] = 1 if is_priv else 0
		var has_relay: bool = c.has("relay_source")
		var is_move: bool = ck in ["sighting", "alibi", "coverage", "secret_claim", "trace", "own_face"] or is_night_refusal(c) or has_relay or bool(c.get("known_self", false)) \
			or (ck in ["report", "claim"] and (_move_role_code(role) != 6 or bool(C.ROLES.get(role, {}).get("night_walk", false))))
		var is_trace_ctx: bool = has_struct_trace and (ck in ["location", "evening"] or (ck == "context" and str(c.get("context_kind", "")) in ["home", "work", "haunt", "bond"]))
		var is_hex_pres: bool = need_presence and ck in ["context", "location", "evening", "watch_log"]
		var tok_key: String = ""
		var core_tok_key: String = ""
		var stripped_lg: Dictionary = {}
		var lg_computed: bool = false
		if is_move or is_trace_ctx:
			if not is_priv:
				stripped_lg = _strip_mix_card(c, false)
				lg_computed = true
				lg_sigs[i] = SolverBackend.cache_key(stripped_lg)
			else:
				lg_sigs[i] = ""
		elif ck in ["report", "claim"]:
			# Non-movement role claims can be compacted out of packed_checked behind an earlier
			# relayed report, then re-exposed when alt_of strips that relayer's report (Codex on #1287).
			tok_key = SolverBackend.cache_key(["r", str(c.get("source", "")), role, bool(c.get("quoted", false)), bool(c.get("testimony_only", false)), c.has("hearing_weight"), float(c.get("hearing_weight", 1.0))])
			core_tok_key = SolverBackend.cache_key(["r", str(c.get("source", "")), role, bool(c.get("quoted", false)), bool(c.get("testimony_only", false)), c.has("hearing_weight"), float(c.get("hearing_weight", 1.0)), int(c.get("night", -1))]) if need_split_night else tok_key
			if not is_priv and not seen_lg_meta.has(tok_key):
				seen_lg_meta[tok_key] = true
				lg_sigs[i] = tok_key
			else:
				lg_sigs[i] = ""
		elif c.has("hearing_weight"):
			tok_key = SolverBackend.cache_key(["hw", str(c.get("source", ""))])
			core_tok_key = SolverBackend.cache_key(["hw", str(c.get("source", "")), int(c.get("night", -1))]) if need_split_night else tok_key
			if not is_priv and not seen_lg_meta.has(tok_key):
				seen_lg_meta[tok_key] = true
				lg_sigs[i] = tok_key
			else:
				lg_sigs[i] = ""
		else:
			lg_sigs[i] = ""
		if not is_priv and lg_sigs[i] == "" and face_ends < 2147483647 and int(c.get("night", -1)) >= face_ends:
			lg_tn[int(c.get("night", -1))] = true
		if is_move or is_trace_ctx or is_hex_pres:
			if is_move and role == "monitor":
				if not lg_computed:
					stripped_lg = _strip_mix_card(c, false)
					lg_computed = true
				if stripped_lg.size() != c.size():
					core_sigs[i] = SolverBackend.cache_key(c)
				elif lg_sigs[i] != "":
					core_sigs[i] = lg_sigs[i]
				else:
					core_sigs[i] = SolverBackend.cache_key(stripped_lg)
			elif (is_move or is_trace_ctx) and lg_sigs[i] != "":
				core_sigs[i] = lg_sigs[i]
			else:
				core_sigs[i] = SolverBackend.cache_key(_strip_mix_card(c, true))
		elif ck in ["report", "claim"]:
			if not seen_core_meta.has(core_tok_key):
				seen_core_meta[core_tok_key] = true
				core_sigs[i] = core_tok_key
			else:
				core_sigs[i] = ""
		elif c.has("hearing_weight"):
			if not seen_core_meta.has(core_tok_key):
				seen_core_meta[core_tok_key] = true
				core_sigs[i] = core_tok_key
			else:
				core_sigs[i] = ""
		else:
			core_sigs[i] = ""
		if core_sigs[i] == "" and face_ends < 2147483647 and int(c.get("night", -1)) >= face_ends:
			core_tn[int(c.get("night", -1))] = true
	var lg_tn_keys: Array = lg_tn.keys()
	lg_tn_keys.sort()
	var core_tn_keys: Array = core_tn.keys()
	core_tn_keys.sort()
	var lg_env_key: String = SolverBackend.cache_key([ids, env, curse, ch_share, s_reach, lg_tn_keys])
	var ta_key: Array = view.get("trace_assessments", []).map(func(ta): return str(ta.get("digest", "")) if ta is Dictionary and str(ta.get("digest", "")) != "" else ta)
	var core_env_key: String = SolverBackend.cache_key([
		view.people, view.get("timeline", {}), ta_key, view.get("regular_haunts", {}),
		sighter_contests_enabled, quiet_guards_enabled, quiet_guards_skip,
		view.get("script_minions", []), view.get("evil_count", 2),
		bool(view.get("face_off", false)), view.has("faces_end"), view.get("faces_end"), float(view.get("faces_after", 0.0)),
		str(view.get("own_home", {}).get("self", "")),
		curse, ch_share, s_reach,
		is_delayed_demon(view), view.get("script_demons", []), view.get("demon_pool", []),
		d_share, view.get("watched", []) if d_share > 0.0 else [], hex_factor_enabled,
		float(view.get("confessor_share", 0.0)), view.get("confessor_open"), view.get("confessor_told"),
		deals_unrequited(view), view.get("world_options", {}),
		[view.get("script_town", []), str(view.get("declared_demon_type", "")), declared_demon_type] if has_mon else [],
		core_tn_keys,
	] + ([Maniac.walk_signature(view, cards)] if Maniac.possible(view) else []))
	return {
		"lg_env_key": lg_env_key,
		"core_env_key": core_env_key,
		"core_sigs": core_sigs,
		"lg_sigs": lg_sigs,
		"priv_mask": priv_mask,
		"duty_sigs": {},
	}

static func _factors_cs(view: Dictionary, cards: Array, observations: Array, walk_only: bool = false) -> Array:
	var nights: Array = DarkNights.to_weigh(view, cards)
	var share: float = DarkNights.share(view)
	if nights.is_empty() or share >= 1.0:
		return [_dark_mix(view, cards, observations, nights, DarkNights.most(view), not nights.is_empty(), walk_only)]
	# Which Demon it is, is one hidden fact for the whole game, as with the Hexer (LiveActivityKernel.ScoreWorldCore): the
	# town as it is with another Demon, and with this one, mixed once (review of #1411).
	var other: Dictionary = view.duplicate(false)
	other["demon_pool"] = view.script_demons.filter(func(d): return str(d) != "vindictus")
	var this: Dictionary = view.duplicate(false)
	this["demon_pool"] = ["vindictus"]
	var next: Dictionary = _dark_mix(other, cards, observations, [], 0, true, walk_only)
	var alt: Dictionary = _dark_mix(this, cards, observations, nights, DarkNights.most(view), true, walk_only)
	var top: Dictionary = next.duplicate(false)
	top.erase("list_mix")
	top["dark_mix"] = {"night": -1, "hanged": [], "heirs": 0, "share": share, "next": next, "alt": alt,
		"key": SolverBackend.cache_key(["type", share, _mix_key(next), _mix_key(alt), alt.get("profiles", []), alt.get("contests", [])])}
	return [top]

const DarkNights = preload("res://workshop/dark_nights.gd")

## The movement factor, weighed over each night after a hanging being an ordinary one or one the Demon couldn't be seen on
## (the Vindictus; Michael, Dec 24 and 29: DarkNights). Which it was turns on the world: the kernel (LiveActivityKernel.ScoreDark)
## reads "next" where the hanged soul was no Minion and "alt" where they were. `left`: how many more nights can have been
## dark in one world, so the branches stop there.
static func _all_leaves_have_contests(factor: Dictionary) -> bool:
	if factor.has("dark_mix"):
		return _all_leaves_have_contests(factor.dark_mix.next) and _all_leaves_have_contests(factor.dark_mix.alt)
	if factor.has("list_mix"):
		return _all_leaves_have_contests(factor.list_mix.next) and _all_leaves_have_contests(factor.list_mix.alt)
	return factor.has("contests")

static func _dark_mix(view: Dictionary, cards: Array, observations: Array, nights: Array, left: int, use_core_cache: bool = false, walk_only: bool = false, skip_balance: bool = false) -> Dictionary:
	if nights.is_empty() or left <= 0:
		var mixed: Array = _mixed_lists(view, cards)
		var all_lists: Array = _spare_counts(view, cards, mixed) + mixed
		if all_lists.is_empty() and not use_core_cache:
			return _factors_core(view, cards, observations, "", PackedStringArray(), walk_only, skip_balance)[0]
		var mix_ctx: Dictionary = _build_mix_ctx(view, cards)
		var has_count: bool = all_lists.any(func(li): return str(li.get("role", "")) == "lamplighter")
		var count_delta: Dictionary = {"base": {}, "flipped_idx": [], "flipped_nights": {}, "flipped_tellers": {}, "has_nw": false} if (leaf_reuse_enabled and has_count) else {}
		return _list_mix(view, cards, observations, all_lists, {}, mix_ctx, mix_ctx.core_sigs, mix_ctx.lg_sigs, walk_only, skip_balance, count_delta)
	var it: Dictionary = nights[0]
	var next: Dictionary = _dark_mix(view, cards, observations, nights.slice(1), left, true, walk_only, skip_balance)
	var in_dark: Array = DarkNights.hidden(cards, int(it.night))
	# _but_the_demon overwrites every contest balance C on alt from usual when both sides have contests
	# (Lantern review on PR 1). Only skip computing C on dark=1 when every leaf of usual has contests.
	var skip_alt_balance: bool = skip_balance or (leaf_reuse_enabled and _all_leaves_have_contests(next))
	var alt: Dictionary = _but_the_demon(_dark_mix(view, in_dark, observations, nights.slice(1), left - 1, true, walk_only, skip_alt_balance), next)
	var ids: Array = view.people.map(func(p): return p.id)
	# A hanged soul who was the Demon, a Scion rising after them, brings no dark: as likely as not where the script
	# has a Scion and enough were alive, as the succession splits have it (ScoreTyped).
	var minions: Array = view.get("script_minions", [])
	var day: int = int(it.night)
	var ticks: Dictionary = view.get("timeline", {}).get("death_ticks", {})
	var before: int = view.people.filter(func(p): return int(ticks.get(p.id, 2147483647)) >= day * 4 + 2).size()
	var heirs: int = 0
	if (minions.is_empty() or "scion" in minions) and before >= 5:
		for i in range(ids.size()):
			if int(ticks.get(ids[i], 2147483647)) > day * 4 + 2:
				heirs |= 1 << i
	var top: Dictionary = next.duplicate(false)
	top.erase("list_mix")
	top["dark_mix"] = {"night": day, "hanged": it.hanged.map(func(h): return ids.find(str(h))).filter(func(i): return i >= 0), "heirs": heirs,
		"share": 0.0, "next": next, "alt": alt}
	top.dark_mix["key"] = SolverBackend.cache_key([day, top.dark_mix.hanged, heirs, _mix_key(next), _mix_key(alt), alt.get("profiles", []), alt.get("contests", [])])
	return top

## `alt`, weighed with the Demon hidden one night, keeping from the same evidence on an ordinary night (`usual`) what the Demon's hiding doesn't
## touch: how often an evil teller says what they did (the contests' balance: a lie is as common as on any night, whoever could be seen),
## and a Maniac's walk to the door, as it's a Minion's and was seen.
static func _but_the_demon(alt: Dictionary, usual: Dictionary) -> Dictionary:
	while usual.has("dark_mix") and not alt.has("dark_mix"):
		usual = usual.dark_mix.next   # no more nights can have been dark, so the other one was an ordinary one
	var out: Dictionary = alt.duplicate(false)
	out.erase("_handle_key")
	if alt.has("contests") and usual.has("contests"):
		out["contests"] = range(alt.contests.size()).map(func(i):
			var c: Dictionary = alt.contests[i].duplicate(false)
			var u: Dictionary = usual.contests[i]
			var balanced := func(subs: Array, theirs: Array) -> Array:
				return range(subs.size()).map(func(m): return subs[m].merged({"c": theirs[m].c}, true))
			c["subsets"] = balanced.call(c.subsets, u.subsets)
			c["converted"] = range(c.converted.size()).map(func(j): return balanced.call(c.converted[j], u.converted[j]))
			return c)
	if alt.has("maniac"):
		var mz: Dictionary = alt.maniac.duplicate(false)
		var seen: Dictionary = usual.duplicate(false)
		for k in ["maniac", "list_mix", "dark_mix"]:
			seen.erase(k)
		var first: int = mz.variants.size()
		# With two possible dark nights and a Maniac, an earlier dark=1 skip_balance pass can
		# leave c = 1.0 in old alt.maniac.variants entries that mz.hunter no longer points to
		# after being overwritten from usual; nothing scores them, so it is harmless (Lantern on #1803).
		mz["variants"] = mz.variants + usual.maniac.variants + [seen]
		mz["hunter"] = usual.maniac.hunter.map(func(v): return first + (int(v) if int(v) >= 0 else usual.maniac.variants.size()))
		out["maniac"] = mz
	for mix in ["list_mix", "dark_mix"]:
		if alt.has(mix):
			var m: Dictionary = alt[mix].duplicate(false)
			m["next"] = _but_the_demon(m.next, usual[mix].next)
			m["alt"] = _but_the_demon(m.alt, usual[mix].alt)
			if mix == "dark_mix":
				m["key"] = SolverBackend.cache_key([m.key, usual[mix].key])
			else:
				m["key"] = str(m.get("key", "")) + "|" + str(usual[mix].get("key", ""))
			out[mix] = m
	return out


## What the branches under a factor turn on, for its key: "" with none.
static func _mix_key(factor: Dictionary) -> String:
	return str(factor.get("list_mix", {}).get("key", "")) + str(factor.get("dark_mix", {}).get("key", ""))

## The Lamplighter counts past the mixing cap ("count_rest", CaseEval._list_broken, and any count
## meant for the mix that a list under a fallen omen pushed out of `mixed`: review of #1255), one entry
## a teller: together they say nothing where that teller is evil, as a mixed count does. Before, a
## liar's third count (or first, beside two Night Watch lists) was believed even by someone sure
## they were lying (Michael, Dec 21: fix it). A good teller's still stand in full.
static func _spare_counts(view: Dictionary, cards: Array, mixed: Array) -> Array:
	var kept: Array = mixed.map(func(c): return str(c.id))
	var ids: Array = view.people.map(func(p): return p.id)
	var curse: Dictionary = view.get("chronology", {}).get("curse", {})
	var by: Dictionary = {}
	for c in cards:
		if not (c.get("count_rest", false) or (c.get("count_mix", false) and not str(c.get("id", "")) in kept)) or not ids.has(str(c.get("source", ""))):
			continue
		# A converted soul is evil only from then on; and one heard only from someone else may be theirs.
		var k: String = "%s:%s:%s" % [c.source, _told_cursed(curse, c), packed_passers(view, c)]
		if not by.has(k):
			by[k] = c.duplicate()
			by[k]["together"] = []
			by[k].erase("broken_chance")
		by[k].together.append(str(c.id))
	var keys: Array = by.keys()
	keys.sort()
	return keys.map(func(k): return by[k])

static func _list_mix(view: Dictionary, cards: Array, observations: Array, lists: Array, log_memo: Dictionary = {}, mix_ctx: Dictionary = {}, core_sigs: PackedStringArray = PackedStringArray(), lg_sigs: PackedStringArray = PackedStringArray(), walk_only: bool = false, skip_balance: bool = false, count_delta: Dictionary = {}) -> Dictionary:
	if lists.is_empty():
		return _factors_core(view, cards, observations, str(mix_ctx.get("core_env_key", "")), core_sigs, walk_only, skip_balance, count_delta)[0]
	var list: Dictionary = lists[0]
	var rest: Array = lists.slice(1)
	var sound: Dictionary = _list_mix(view, cards, observations, rest, log_memo, mix_ctx, core_sigs, lg_sigs, walk_only, skip_balance, count_delta)
	# Broken, the list says nothing about who walked, but the watcher still went out to
	# watch that block (sim/world.gd walks it there whatever its gift): a duty-only copy
	# keeps that (Codex on #273).
	var is_count: bool = str(list.get("role", "")) == "lamplighter"
	var spare: bool = list.has("together")
	var said: Array = list.get("together", [str(list.id)])
	var rest_broken: Array = rest
	var passers: int = packed_passers(view, list)
	if spare and passers == 0:
		# This branch is only read where the teller is evil, and there its mixed counts say nothing
		# either: drop them here too, rather than build tables for each. The scales multiply out the same.
		var curse: Dictionary = view.get("chronology", {}).get("curse", {})
		var theirs := func(c: Dictionary) -> bool:
			return str(c.get("role", "")) == "lamplighter" and str(c.source) == str(list.source) and _told_cursed(curse, c) == _told_cursed(curse, list)
		said = said + rest.filter(theirs).map(func(c): return str(c.id))
		rest_broken = rest.filter(func(c): return not theirs.call(c))
	var said_set: Dictionary = {}
	for sid in said:
		said_set[str(sid)] = true
	var use_ctx: bool = not mix_ctx.is_empty()
	var broken_cards: Array = cards.duplicate()
	var broken_core_sigs := PackedStringArray(core_sigs)
	var broken_lg_sigs := PackedStringArray(lg_sigs)
	var duty_sigs: Dictionary = mix_ctx.duty_sigs if use_ctx else {}
	var flipped_indices: Array = []
	var flipped_nights: Dictionary = {}
	var flipped_tellers: Dictionary = {}
	for i in range(cards.size()):
		var c: Dictionary = cards[i]
		if not said_set.has(str(c.get("id", ""))):
			continue
		if is_count and not bool(c.get("duty_only", false)):
			flipped_indices.append(i)
			flipped_nights[int(c.get("night", -1))] = true
			flipped_tellers[str(c.get("source", ""))] = true
		var duty: Dictionary = c.duplicate(true)
		duty["duty_only"] = true
		for dk in ["broken_chance", "count_mix", "count_rest"]:
			duty.erase(dk)
		# A broken count says nothing about who was out; the Lamplighter still walked its round.
		duty["data"] = {} if is_count else {"block": c.get("data", {}).get("block", "")}
		broken_cards[i] = duty
		if use_ctx:
			var dkey: String = "%d:%s" % [i, "c" if is_count else "l"]
			var dsig: String
			if duty_sigs.has(dkey):
				dsig = str(duty_sigs[dkey])
			else:
				dsig = SolverBackend.cache_key(_strip_mix_card(duty, false))
				duty_sigs[dkey] = dsig
			broken_core_sigs[i] = dsig
			broken_lg_sigs[i] = dsig
	var broken_delta: Dictionary = {}
	if not count_delta.is_empty():
		if not is_count or bool(count_delta.get("has_nw", false)):
			broken_delta = {"has_nw": true}
		else:
			var next_nights: Dictionary = count_delta.flipped_nights.duplicate()
			for nk in flipped_nights:
				next_nights[nk] = true
			var next_tellers: Dictionary = count_delta.flipped_tellers.duplicate()
			for tk in flipped_tellers:
				next_tellers[tk] = true
			broken_delta = {
				"base": count_delta.base,
				"flipped_idx": count_delta.flipped_idx + flipped_indices,
				"flipped_nights": next_nights,
				"flipped_tellers": next_tellers,
				"has_nw": false,
			}
	var broken: Dictionary = _list_mix(view, broken_cards, observations, rest_broken, log_memo, mix_ctx, broken_core_sigs, broken_lg_sigs, walk_only, skip_balance, broken_delta)
	var b: float = clampf(float(list.get("broken_chance", 0.0)), 0.0, 1.0)
	# The kernel scores the broken branch on the sound branch's scale (it divides by the sound
	# branch's good profiles in every component; LiveActivityKernel.SetListNorm, Codex on #273).
	# A broken list says these words as often as an honest one would, from what an outsider
	# could know (the sighting contests' balance, without the listener's own nights):
	# prod outsider good(sound) / prod outsider good(broken). No new number.
	# Nor a card the listener's own knowledge proves false: a sighting of the listener out on a
	# night it knows it spent at home can't make a count look honest (#506, seed 100100: Lian's
	# false sighting of Constance supplied one of his count's "others", so his lie spoke for him).
	var log_scale: float
	if use_ctx:
		var priv_mask: PackedByteArray = mix_ctx.priv_mask
		var lg_env_key: String = str(mix_ctx.lg_env_key)
		var priv_sound: Array = []
		var priv_sound_sigs := PackedStringArray()
		var priv_broken: Array = []
		var priv_broken_sigs := PackedStringArray()
		for i in range(cards.size()):
			if priv_mask[i] != 0:
				continue
			priv_sound.append(cards[i])
			if lg_sigs[i] != "":
				priv_sound_sigs.append(lg_sigs[i])
			priv_broken.append(broken_cards[i])
			if broken_lg_sigs[i] != "":
				priv_broken_sigs.append(broken_lg_sigs[i])
		log_scale = _log_good_of_memo(view, priv_sound, log_memo, lg_env_key, priv_sound_sigs) - _log_good_of_memo(view, priv_broken, log_memo, lg_env_key, priv_broken_sigs)
	else:
		log_scale = _log_good_of_memo(view, _private_free(view, cards), log_memo) - _log_good_of_memo(view, _private_free(view, broken_cards), log_memo)
	# A count that no route mask of the other movement evidence fits makes the sound branch
	# impossible (Lantern, Nov 19): it scores 0, so the count tells against its teller by fit.
	# Only evidence that can't be a lie decides it (Lantern on #346): the count itself, the
	# listener's own nights and sightings, and physical traces. Anyone else's word (an alibi,
	# a sighting, coverage, a report, a claim, the player's included) could be the lie instead,
	# and stays weighed world by world in the sound branch. Deaths and homes come from the view.
	var sound_zero: bool = is_count and not spare and count_ruled_out(view, list, cards, str(view.get("own_home", {}).get("self", "")))
	var top: Dictionary = sound.duplicate(false)
	# Under a fallen omen, in a world where its claimant truly held Ill-Omened, a good teller's
	# list or count was poisoned outright (the kernel takes the broken branch; Codex on #547). Not the
	# spare counts: they're several nights' at once, and a good teller's stand in full.
	var omen: int = 0 if spare else preload("res://workshop/role_constraints.gd").omen_mask(view.people.map(func(p): return p.id), list)
	top["list_mix"] = {"watcher": view.people.map(func(p): return p.id).find(str(list.source)), "broken": b, "scale": exp(log_scale), "cursed": _told_cursed(view.get("chronology", {}).get("curse", {}), list), "next": sound, "alt": broken,
		"count": is_count, "sound_zero": sound_zero, "omen": omen, "passers": passers,
		"key": ("" if passers == 0 else "by%d:" % passers) + "%s:%s:%s:%s:%s:%s:%s|%s|%s" % [",".join(PackedStringArray(said)), b, log_scale, _told_cursed(view.get("chronology", {}).get("curse", {}), list), is_count, sound_zero, omen, sound.get("list_mix", {}).get("key", ""), broken.get("list_mix", {}).get("key", "")]}
	return top

## `cards` as an outsider could know them: without the listener's own nights, nor a sighting it knows is false of itself.
static func _private_free(view: Dictionary, cards: Array) -> Array:
	var own: Dictionary = view.get("own_home", {})
	var me_id: String = str(own.get("self", ""))
	var home_nights: Dictionary = own.get("nights", {})
	var out_nights: Dictionary = own.get("out_nights", {})
	var known_false := func(x: Dictionary) -> bool:
		if me_id == "" or str(x.get("kind", "")) != "sighting" or x.get("quoted", false) or not me_id in x.get("subjects", [x.get("subject", "")]):
			return false
		var nk: String = str(int(x.get("night", -1)))
		# Home that night, or out on other blocks than the one it puts me on (gap 2).
		return home_nights.has(nk) or (out_nights.has(nk) and str(x.get("block", "")) not in out_nights[nk])
	return cards.filter(func(x): return not x.get("known_self", false) and not known_false.call(x))

## Whether `cards` (holding the count itself) rule out a Lamplighter count's sound branch for the
## listener `me`: no route of the evidence that can't be a lie fits it (certain_for_count), or a
## count of nobody beside an honest glimpse of someone else out that night. Also the reading
## challenges' clash test for a count (Quill, Dec 21: a lie call on one of a speaker's own
## clashing statements).
static func count_ruled_out(view: Dictionary, list: Dictionary, cards: Array, me: String) -> bool:
	var night_key: String = str(int(list.get("night", list.get("observed_at", {}).get("day", -1))))
	var certain: Array = cards.filter(func(c): return certain_for_count(c, str(list.id), me, changeling_share(view) > 0.0, str(list.get("source", ""))))
	var routes: Dictionary = _routes_dispatch(view, certain, {}, {}, false)
	var ruled_out: bool = routes.get("nights", {}).has(night_key) and int(routes.nights[night_key].get("compatible", 1)) == 0
	if not ruled_out and int(list.get("data", {}).get("count", -1)) == 0:
		# A count of nobody is ruled out by any honest glimpse of someone else out that night,
		# stolen face or not: whoever wore the face was out (playtest 73956 had a Changeling on
		# its script, which kept the teller's sighting out of the check above).
		ruled_out = cards.any(func(c): return own_glimpse_of_other(c, night_key, me, str(list.get("source", ""))))
	return ruled_out

## Whether a movement card is certain enough to rule a Lamplighter's count impossible (see
## _list_mix): the count itself, the listener's (me) own nights and own sightings, or a trace
## seen for itself, not someone's report of it. Anyone else's word can be a lie, except the
## count's own teller's: the check decides the sound branch, a good teller's honest count, and
## a good teller's own sighting that night is honest too. A count of nobody out beside the
## teller's own sighting of someone out then leaves only "poisoned, or lying" (playtest 73956:
## Bartholomew counted 0 others and saw Merrin out the same night, and nobody's beliefs moved).
static func certain_for_count(c: Dictionary, count_id: String, me: String, faces: bool = false, teller: String = "") -> bool:
	if str(c.get("id", "")) == count_id:
		return true
	if bool(c.get("known_self", false)):
		# A night the listener knows it spent at home, unless it may have sleepwalked (Lantern
		# on #346): only the tiny own-reading error, not a Sleepwalker's self-doubt.
		return float(c.get("self_doubt", 0.0)) <= Tuning.Workshop.OWN_ERR
	if bool(c.get("quoted", false)) or c.has("relay_source"):
		return false
	match str(c.get("kind", "")):
		"sighting":
			# Passed on unnamed (LiveAssessment.anonymous_sighting_card), its source is only the
			# one who repeated it, and the first teller may be the liar (Codex on #1200).
			if bool(c.get("testimony_only", false)) or bool(c.get("anonymous", false)):
				return false
			# With a Changeling on the script, even what it saw itself may be a stolen face.
			var src: String = str(c.get("source", ""))
			return ((me != "" and src == me) or (teller != "" and src == teller)) and not faces
		"trace":
			return true
	return false

## Whether c is the listener's (me) or the count's teller's own unquoted, unrelayed sighting of
## someone other than its teller out on night night_key: an honest one proves someone was out,
## whatever face they wore (_list_mix, for a count of nobody).
static func own_glimpse_of_other(c: Dictionary, night_key: String, me: String, teller: String) -> bool:
	if str(c.get("kind", "")) != "sighting" or bool(c.get("quoted", false)) or c.has("relay_source") \
			or bool(c.get("testimony_only", false)) or bool(c.get("anonymous", false)):
		return false  # an unnamed relay is no one's own glimpse (Codex on #1200)
	if str(int(c.get("night", -1))) != night_key:
		return false
	var src: String = str(c.get("source", ""))
	if not ((me != "" and src == me) or (teller != "" and src == teller)):
		return false
	return c.get("subjects", [c.get("subject", "")]).any(func(p): return str(p) != "" and str(p) != src and str(p) != teller)

static func _log_good_of_memo(view: Dictionary, cards: Array, memo: Dictionary, lg_env_key: String = "", lg_sigs: PackedStringArray = PackedStringArray()) -> float:
	var key: String = "|".join(PackedStringArray(cards.map(func(c): return str(c.get("id", "")) + (":d" if bool(c.get("duty_only", false)) else ""))))
	if memo.has(key):
		return float(memo[key])
	var v: float = _log_good_of(view, cards, lg_env_key, lg_sigs)
	memo[key] = v
	return v

## Copy of `c` without `_list_mix`-only keys (keeping Monitor mix fields when requested),
## so sibling branches and calls whose Night Watch/Lamplighter `broken_chance` changed share
## `_log_good_cache` and `_core_cache` entries while keeping every card in exact order (#1175).
## Strip `report_error` from Sexton/Gravedigger reports when keying or packing walks:
## the kernel never reads it for those roles, and stripping lets listeners who doubt a bell
## or Gravedigger reading differently share cached walks (Lantern).
static func _strip_maniac_err(c: Dictionary) -> Dictionary:
	if str(c.get("kind", "")) == "report" and str(c.get("role", "")) in ["sexton", "gravedigger"] and c.has("report_error"):
		var d: Dictionary = c.duplicate(false)
		d.erase("report_error")
		return d
	return c

static func _strip_mix_card(c: Dictionary, keep_monitor_mix: bool) -> Dictionary:
	c = _strip_maniac_err(c)
	if keep_monitor_mix and str(c.get("role", "")) == "monitor":
		return c
	if not (c.has("broken_chance") or c.has("count_mix") or c.has("count_rest") or c.has("omen_claimants")):
		return c
	var d: Dictionary = c.duplicate(false)
	d.erase("broken_chance")
	d.erase("count_mix")
	d.erase("count_rest")
	d.erase("omen_claimants")
	return d

## Sum of log good profiles of a card list's plain profiles (no contests or guards: they don't
## touch the good column), with the outings it forces.
static func _log_good_of(view: Dictionary, cards: Array, lg_env_key: String = "", lg_sigs: PackedStringArray = PackedStringArray()) -> float:
	var lg_key: String
	if lg_env_key != "":
		lg_key = lg_env_key + "|" + _join_nonempty(lg_sigs)
	else:
		var ids: Array = view.people.map(func(p): return p.id)
		var env: Dictionary = _pack_view_env(view, ids)
		var curse: Dictionary = view.get("chronology", {}).get("curse", {})
		lg_key = SolverBackend.cache_key([
			ids, env, curse, changeling_share(view) > 0.0, summon_reach(view),
			cards.map(func(c): return _strip_mix_card(c, false)),
		])
	if _log_good_cache.has(lg_key):
		var lg_hit: float = float(_log_good_cache[lg_key])
		SolverBackend.lru_touch(_log_good_cache, lg_key, lg_hit)
		return lg_hit
	var out: float = _plain_profiles(view, cards).reduce(func(sum, p): return sum + log(maxf(p[0], 1e-30)), 0.0)
	if _log_good_cache.size() >= 4096:
		SolverBackend.evict_half(_log_good_cache)
	_log_good_cache[lg_key] = out
	return out

## Each person's plain profiles from a card list, [good, minion, demon], with the outings it forces.
static func _plain_profiles(view: Dictionary, cards: Array) -> Array:
	var checked: Array = cards.duplicate()
	var movement: Dictionary = _routes_dispatch(view, cards, {}, {}, false)
	for night in movement.nights:
		for person in movement.nights[night].forced_out:
			checked.append({"id": "inferred-out:%s:%s" % [person, night], "kind": "sighting", "source": "evidence", "subject": person, "subjects": [person], "block": "", "night": int(night)})
	var ids: Array = view.people.map(func(p): return p.id)
	var env: Dictionary = _pack_view_env(view, ids)
	var curse: Dictionary = view.get("chronology", {}).get("curse", {})
	var packed: Dictionary = _pack_activity_cards(ids, env.homes, checked, {}, {}, curse, env.get("summon", []), env.get("face", {}))
	var raw: PackedFloat64Array = SolverBackend._bridge().LiveAllProfiles(env.has_curse, env.homes, env.deaths, env.demon_events, env.has_curse, env.curse_from, env.curse_until,
		packed.ints, packed.doubles)
	var stride: int = 4 if env.has_curse else 3
	return range(ids.size()).map(func(i): return [raw[i * stride], raw[i * stride + 1], raw[i * stride + 2]])

static func _factors_core(view: Dictionary, cards: Array, observations: Array, core_env_key: String = "", core_sigs: PackedStringArray = PackedStringArray(), walk_only: bool = false, skip_balance: bool = false, count_delta: Dictionary = {}) -> Array:
	var is_delta_base: bool = leaf_reuse_enabled and not count_delta.is_empty() and not bool(count_delta.get("has_nw", false)) and count_delta.flipped_idx.is_empty()
	var full_key: String = ""
	var core_key: String = ""
	if core_env_key != "":
		full_key = core_env_key + "|" + _join_nonempty(core_sigs)
		# A full entry (real balance C) satisfies both skip_balance=false and skip_balance=true.
		# Only store/read skip_balance=true entries under "nb|" so they never leak into normal callers.
		var hit_key: String = full_key if _core_cache.has(full_key) else (("nb|" + full_key) if (skip_balance and _core_cache.has("nb|" + full_key)) else "")
		if hit_key != "":
			var c_entry: Dictionary = _core_cache[hit_key]
			SolverBackend.lru_touch(_core_cache, hit_key, c_entry)
			var out_hit: Dictionary = c_entry.factor.duplicate(false)
			out_hit["cards"] = observations.map(func(c): return c.id)
			if is_delta_base and not count_delta.base.has("packed_checked"):
				count_delta["base"] = {"factor": out_hit, "forced_out_sig": str(c_entry.fo_sig), "cards_size": cards.size()}
			if not walk_only and out_hit.has("maniac"):
				var ids_hit: Array = view.people.map(func(p): return str(p.id))
				out_hit = _attach_maniac_readings(out_hit, _maniac_bells_and_readings(view, ids_hit, cards))
			return [out_hit]
		core_key = ("nb|" + full_key) if skip_balance else full_key
	var checked: Array = cards.duplicate()
	var movement: Dictionary = _routes_dispatch(view, cards, {}, {}, false)
	var fo_parts: Array = []
	for night in movement.nights:
		for person in movement.nights[night].forced_out:
			checked.append({"id": "inferred-out:%s:%s" % [person, night], "kind": "sighting", "source": "evidence", "subject": person, "subjects": [person], "block": "", "night": int(night)})
			fo_parts.append("%s:%s" % [str(person), str(night)])
	fo_parts.sort()
	var fo_sig: String = "|".join(PackedStringArray(fo_parts))

	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var ids: Array = view.people.map(func(p): return p.id)
	var n: int = ids.size()
	var can_reuse: bool = false
	var teller_mask: int = 0
	var teller_indices: Array = []
	if leaf_reuse_enabled and not count_delta.is_empty() and not bool(count_delta.get("has_nw", false)) and not count_delta.flipped_idx.is_empty() \
			and count_delta.base.has("factor") and fo_sig == str(count_delta.base.forced_out_sig) and cards.size() == int(count_delta.base.cards_size) and n <= 30:
		var all_valid: bool = true
		for t_id in count_delta.flipped_tellers:
			var t_i: int = ids.find(str(t_id))
			if t_i < 0:
				all_valid = false
				break
			var bit: int = 1 << t_i
			if (teller_mask & bit) == 0:
				teller_mask |= bit
				teller_indices.append(t_i)
		can_reuse = all_valid and teller_mask != 0

	var env: Dictionary
	var packed_checked: Dictionary = {}
	if can_reuse and count_delta.base.has("packed_checked"):
		var base_packed: Dictionary = count_delta.base.packed_checked
		var base_ints: PackedInt32Array = base_packed.ints
		var idx_ok: bool = true
		for fi in count_delta.flipped_idx:
			var off_chk: int = int(fi) * _CARD_STRIDE
			if off_chk < 0 or off_chk + 17 >= base_ints.size() or base_ints[off_chk] != 7 or base_ints[off_chk + 7] != 3:
				idx_ok = false
				break
		if idx_ok:
			# Copy before flipping FlagDutyOnly so base_packed.ints stays untouched.
			var ints_copy := PackedInt32Array(base_ints)
			for fi in count_delta.flipped_idx:
				var off_f: int = int(fi) * _CARD_STRIDE
				ints_copy[off_f + 1] |= 64   # FlagDutyOnly (1 << 6)
				ints_copy[off_f + 17] = 0    # broken count carries no count value
			packed_checked = {
				"ints": ints_copy, "doubles": base_packed.doubles,
				"count": base_packed.count, "base_cards": base_packed.base_cards,
				"summon_count": base_packed.summon_count, "next_inc_tok": base_packed.next_inc_tok,
			}
			env = count_delta.base.env
	if packed_checked.is_empty():
		env = _pack_view_env(view, ids)
		var role_tok_map: Dictionary = {}
		# Pack checked uncompacted once per view: cards occupy 0..cards.size()-1, inferred-out cards
		# follow at cards.size()..base_cards-1, and summons follow at base_cards. Shared by
		# LiveAllProfiles, contests, scene/monitor tables, and Scion splits.
		packed_checked = _pack_activity_cards(ids, env.homes, checked, {}, role_tok_map, view.get("chronology", {}).get("curse", {}), env.get("summon", []), env.get("face", {}), false)
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("LiveActivity.factors_profiles", pack_u)

	var has_curse: bool = env.has_curse
	var bridge = SolverBackend._bridge()
	var share: float = day_demon_share(view)
	var stride: int = 4 if has_curse else 3
	var profiles: Array = []
	var unreq: bool = deals_unrequited(view)
	if can_reuse:
		# Shallow-copy base profiles and replace only the flipped Lamplighter teller(s).
		var base_f_p: Dictionary = count_delta.base.factor
		profiles = base_f_p.profiles.duplicate(false)
		var raw_prof_m: PackedFloat64Array = bridge.LiveProfilesForMask(
			has_curse, env.homes, env.deaths, env.demon_events, has_curse, env.curse_from, env.curse_until,
			packed_checked.ints, packed_checked.doubles, teller_mask
		)
		var raw_u_m := PackedFloat64Array()
		if unreq:
			raw_u_m = bridge.LiveUnrequitedProfilesForMask(Tuning.Burden.UNREQUITED_VISIT_CHANCE, env.homes, env.deaths, env.demon_events,
				packed_checked.ints, packed_checked.doubles, teller_mask)
		for ti in teller_indices:
			var bm: int = int(ti) * stride
			var pd: Dictionary = {
				"good": raw_prof_m[bm],
				"minion": raw_prof_m[bm + 1],
				"demon": raw_prof_m[bm + 2],
			}
			if has_curse:
				pd["converted"] = raw_prof_m[bm + 3]
			if unreq:
				pd["unrequited"] = raw_u_m[int(ti)]
			profiles[int(ti)] = pd
	else:
		var raw_prof: PackedFloat64Array = bridge.LiveAllProfiles(
			has_curse, env.homes, env.deaths, env.demon_events, has_curse, env.curse_from, env.curse_until,
			packed_checked.ints, packed_checked.doubles
		)
		profiles.resize(n)
		for i in range(n):
			var b: int = i * stride
			var p_dict: Dictionary = {
				"good": raw_prof[b],
				"minion": raw_prof[b + 1],
				# Walking always: with a Hexer possible, C# mixes whole-world scores (ScoreWorldCore).
				"demon": raw_prof[b + 2],
			}
			if has_curse:
				p_dict["converted"] = raw_prof[b + 3]
			profiles[i] = p_dict
		if unreq:
			# A good Unrequited holder's own column (burdens prototype): the kernel uses it in the
			# worlds where they hold it (LiveActivityKernel.UnrequitedHolder).
			var raw_u: PackedFloat64Array = bridge.LiveUnrequitedProfiles(Tuning.Burden.UNREQUITED_VISIT_CHANCE, env.homes, env.deaths, env.demon_events,
				packed_checked.ints, packed_checked.doubles)
			for i in range(n):
				profiles[i]["unrequited"] = raw_u[i]

	var shared_fm: Dictionary = {}
	var guards: Dictionary = {}
	if quiet_guards_enabled:
		guards = count_delta.base.factor.get("guards", {}) if can_reuse else _quiet_guards(view, ids, env, cards, packed_checked, stride)
	var contests: Array = _sighting_contests(view, ids, env, cards, checked, profiles, guards.get("items", []), packed_checked, shared_fm, skip_balance) if sighter_contests_enabled else []
	var flipped_nights: Dictionary = count_delta.flipped_nights if can_reuse else {}
	var no_neg_night: bool = can_reuse and not flipped_nights.has(-1)
	var scene_tables: Array
	var monitor_tables: Array
	var scion_splits: Array
	if no_neg_night:
		var base_f: Dictionary = count_delta.base.factor
		var base_scenes: Array = base_f.get("scene_tables", [])
		var scenes_ok: bool = true
		for st in base_scenes:
			if (bool(st.get("two_cited", false)) or int(st.get("scene_trace_count", 1)) >= 2) and flipped_nights.has(int(st.get("night", -1))):
				scenes_ok = false
				break
		scene_tables = base_scenes if scenes_ok else _build_scene_tables_cs(view, ids, env, checked, packed_checked)
		var base_mons: Array = base_f.get("monitor_tables", [])
		var mons_ok: bool = true
		for mt in base_mons:
			if flipped_nights.has(int(mt.get("night", -1))):
				mons_ok = false
				break
		monitor_tables = base_mons if mons_ok else _build_monitor_tables_cs(view, ids, env, checked, packed_checked)
		var base_splits: Array = base_f.get("scion_splits", [])
		if base_splits.is_empty():
			scion_splits = []
		else:
			var sp_scenes_ok: bool = true
			for sp in base_splits:
				for side_key in ["pre_scenes", "post_scenes"]:
					for st in sp.get(side_key, []):
						if (bool(st.get("two_cited", false)) or int(st.get("scene_trace_count", 1)) >= 2) and flipped_nights.has(int(st.get("night", -1))):
							sp_scenes_ok = false
							break
					if not sp_scenes_ok:
						break
				if not sp_scenes_ok:
					break
			if sp_scenes_ok:
				var side_map: Dictionary = {}
				var side_exec_days := PackedInt32Array()
				var side_is_pre := PackedInt32Array()
				for sp in base_splits:
					var ed: int = int(sp.exec_day)
					for pre_flag in [1, 0]:
						var dirty: bool = false
						for fn in flipped_nights:
							if (pre_flag == 1 and int(fn) < ed) or (pre_flag == 0 and int(fn) >= ed):
								dirty = true
								break
						if dirty:
							var sk: String = "%d:%d" % [ed, pre_flag]
							if not side_map.has(sk):
								side_map[sk] = side_exec_days.size()
								side_exec_days.append(ed)
								side_is_pre.append(pre_flag)
				if side_exec_days.is_empty():
					scion_splits = base_splits
				else:
					var nw_err_s: float = float(Tuning.Workshop.NIGHTWATCH_REPORT_ERROR)
					var fm_s: Dictionary = _ensure_card_face_meta(shared_fm, ids, env, checked, nw_err_s)
					var c_nights := PackedInt32Array()
					c_nights.resize(checked.size())
					for ci_n in range(checked.size()):
						c_nights[ci_n] = int(checked[ci_n].get("night", -1))
					var flat_sp: PackedFloat64Array = bridge.LiveScionSplitProfilesForMask(
						env.homes, env.deaths, env.demon_events, has_curse, env.curse_from, env.curse_until,
						nw_err_s, GOOD_OWN_ALIBI_OUT, STAY_HOME_ALIBI_OUT,
						fm_s.face_share, fm_s.face_ends, fm_s.face_after_end, fm_s.innocents_mask, fm_s.face_idle,
						fm_s.card_raw_err, fm_s.card_meta, c_nights,
						int(packed_checked.base_cards), int(packed_checked.summon_count),
						packed_checked.ints, packed_checked.doubles,
						side_exec_days, side_is_pre, teller_mask
					)
					scion_splits = []
					scion_splits.resize(base_splits.size())
					for spi in range(base_splits.size()):
						var bsp: Dictionary = base_splits[spi]
						var ed2: int = int(bsp.exec_day)
						var k_pre: String = "%d:1" % ed2
						var k_post: String = "%d:0" % ed2
						if not side_map.has(k_pre) and not side_map.has(k_post):
							scion_splits[spi] = bsp
							continue
						var nsp: Dictionary = bsp.duplicate(false)
						if side_map.has(k_pre):
							var si_pre: int = int(side_map[k_pre])
							var pre_p: Array = bsp.pre_profiles.duplicate(false)
							for ti in teller_indices:
								var pb_pre: int = (si_pre * n + int(ti)) * 3
								pre_p[int(ti)] = {"good": flat_sp[pb_pre], "minion": flat_sp[pb_pre + 1], "demon": flat_sp[pb_pre + 2]}
							nsp["pre_profiles"] = pre_p
						if side_map.has(k_post):
							var si_post: int = int(side_map[k_post])
							var post_p: Array = bsp.post_profiles.duplicate(false)
							for ti in teller_indices:
								var pb_post: int = (si_post * n + int(ti)) * 3
								post_p[int(ti)] = {"good": flat_sp[pb_post], "minion": flat_sp[pb_post + 1], "demon": flat_sp[pb_post + 2]}
							nsp["post_profiles"] = post_p
						scion_splits[spi] = nsp
			else:
				scion_splits = _scion_succession_splits_cs(view, ids, env, checked, guards.get("items", []), packed_checked, shared_fm)
	else:
		scene_tables = _build_scene_tables_cs(view, ids, env, checked, packed_checked)
		monitor_tables = _build_monitor_tables_cs(view, ids, env, checked, packed_checked)
		scion_splits = _scion_succession_splits_cs(view, ids, env, checked, guards.get("items", []), packed_checked, shared_fm)
	var result: Array = [{"origin": "movement_model", "joint_live": true, "target": "", "log2_ratio": 1.0,
		"label": "Movement / trace: joint live comparison", "profiles": profiles, "scene_tables": scene_tables, "monitor_tables": monitor_tables, "scion_splits": scion_splits,
		"cards": observations.map(func(c): return c.id), "note": "One joint comparison; persistent activity and evening habits. Unknown passers remain possible. Activity rates and background contamination are experimental priors, not calibrated guilt probabilities."}]
	result[0]["relationships"] = relationships(view, cards)
	if not contests.is_empty():
		result[0]["contests"] = contests
		result[0]["contest_truth"] = Tuning.Workshop.EVIL_SIGHTER_TRUTH
	if not guards.is_empty():
		result[0]["guards"] = guards
	if share > 0.0:
		# The Scion's before/after splits keep walking demon profiles; C# mixes each split's
		# pre x post product over the one shared type (see ScoreWorldCore).
		result[0]["day_demon_share"] = share
		result[0]["hex_kills"] = hex_kills(view, cards, ids) if hex_factor_enabled else []
		result[0]["hex_floor"] = Tuning.Workshop.HEX_UNKNOWN_FLOOR
		result[0]["hex_successions"] = hex_successions(view, ids, result[0]["hex_kills"])
	if Maniac.possible(view):
		result[0]["maniac"] = _maniac_walk_factor(view, ids, env, cards, checked, packed_checked, shared_fm, guards.get("items", []), profiles, contests, stride)
	if core_key != "":
		if _core_cache.size() >= 2048:
			SolverBackend.evict_half(_core_cache)
		_core_cache[core_key] = {"factor": result[0].duplicate(false), "fo_sig": fo_sig}
	if is_delta_base:
		count_delta["base"] = {"factor": result[0], "forced_out_sig": fo_sig, "cards_size": cards.size(), "ids": ids, "env": env, "packed_checked": packed_checked}
	if not walk_only and result[0].has("maniac"):
		result[0] = _attach_maniac_readings(result[0], _maniac_bells_and_readings(view, ids, cards))
	return result


const Maniac = preload("res://workshop/maniac.gd")

## The same evidence with a Minion doing the killing in the Demon's place (docs/design/maniac_judge.md; Michael, Dec 24):
## for each Minion it could be, the Demon home until their hanging, and hunting after. Each set of nights at home is a
## factor of its own, whose "demon" column the kernel reads for whoever kept home then (LiveActivityKernel.HunterScore).
## Leaves `bells` and `readings` empty so cached walks can be shared across listeners who doubt a bell or Gravedigger
## reading differently; `_attach_maniac_readings` attaches each listener's own entries afterward (Lantern).
static func _maniac_walk_factor(view: Dictionary, ids: Array, env: Dictionary, cards: Array, checked: Array, packed: Dictionary, shared_fm: Dictionary,
		guard_items: Array, profiles: Array, contests: Array, stride: int) -> Dictionary:
	var n: int = ids.size()
	var hanged: Dictionary = Maniac.hangings(view)
	var spoken: int = 0   # nights any card is about: only on those does it matter who kept home
	for c in checked:
		var ng: int = int(c.get("night", -1))
		if ng > 0 and ng < 31 or (ng == 0 and is_delayed_demon(view)):   # a Breathstealer hunts from the first night, unless a Maniac will
			spoken |= 1 << ng
	var bells: Array = Maniac.bells(cards)
	var ends: Array = ids.map(func(id): return int(hanged.get(str(id), Maniac.NEVER)))
	var nights_list: Array = []
	var by_nights: Dictionary = {}
	var at_home := func(nights: int) -> int:
		if nights == 0:
			return -1
		if not by_nights.has(nights):
			by_nights[nights] = nights_list.size()
			nights_list.append(nights)
		return int(by_nights[nights])
	var hunter: Array = []
	var home: Array = []
	for b in range(bells.size() + 1):
		var rung: int = 0 if b == 0 else spoken & (1 << mini(int(bells[b - 1].data.get("night", bells[b - 1].get("night", -1))), 31))
		hunter.append(at_home.call(rung | (spoken & 1)))   # the Maniac keeps home on the first night
		# A Hexer never walks to a door, so there's no night to take from it.
		home.append(range(n).map(func(i): return -1 if day_demon_share(view) >= 1.0 else at_home.call(spoken & ~rung & ((1 << mini(ends[i], 31)) - 1))))
	var variants: Array = _home_variants_batch(view, ids, env, cards, checked, packed, shared_fm, guard_items, profiles, contests, stride, nights_list)
	var by: Dictionary = Maniac.hunted(view)
	return {"hunted": [int(by.maniac), int(by.demon)], "misfit": Maniac.MISFIT, "kinds": Maniac.kinds(view), "barred": Maniac.barred(view, ids), "ends": ends, "variants": variants, "hunter": hunter, "home": home,
		"bells": [],
		"scenes": _collect_scene_specs(view, ids, checked).map(func(sp): return {"night": int(sp.night), "w3": sp.get("w3", [])}),
		"readings": [], "extra_trace": Tuning.Setup.EXTRA_TRACE_CHANCE}

## Builds the listener-specific Maniac `bells` and `readings` (carrying each listener's own `report_error` / `broken_chance`).
static func _maniac_bells_and_readings(view: Dictionary, ids: Array, cards: Array) -> Dictionary:
	var n: int = ids.size()
	var curse: Dictionary = view.get("chronology", {}).get("curse", {})
	var bells: Array = Maniac.bells(cards)
	var reads: Array = []
	for c in Maniac.readings(cards):
		var is_role: bool = str(c.role) == "gravedigger"
		var night: int = int(c.get("night", -1))
		var by: String = Maniac.killer(c)
		if by != "":
			# Only someone killed at night says who was hunting then: a hanging or a Martyr's sacrifice doesn't, whoever had come for them before.
			var victim: String = str(c.data.target)
			if not Maniac.killed_at_night(view, victim):
				continue
			night = Maniac.came_on(view, victim)
		var mask: int = 0
		if is_role:
			var who: int = ids.find(str(c.data.get("executed", "")))
			mask = 1 << who if who >= 0 else 0
		else:
			for i in range(n):
				if str(view.people[i].get("home", "")) == str(c.data.get("block", "")):
					mask |= 1 << i
		reads.append(_maniac_teller(view, ids, curse, c).merged({"is_role": is_role, "night": night, "mask": mask, "can_hunt": Maniac.can_hunt(view, ids, night), "names": by == "maniac" or (is_role and str(c.data.get("role", "")) == "maniac"), "killer": by != "",
			"broken": clampf(maxf(float(c.get("broken_chance", 0.0)), float(c.get("report_error", Tuning.Workshop.NIGHTWATCH_REPORT_ERROR))), 0.0, 1.0)}))
	return {
		"bells": bells.map(func(c): return _maniac_teller(view, ids, curse, c).merged({"night": int(c.data.get("night", c.get("night", -1))), "broken": clampf(float(c.get("report_error", 0.0)), 0.0, 1.0)})),
		"readings": reads,
	}

## Shallow-copies `factor` (and any `list_mix`/`dark_mix` branches) and attaches `bells`/`readings` without mutating cached dicts.
static func _attach_maniac_readings(factor: Dictionary, br: Dictionary) -> Dictionary:
	var out: Dictionary = factor.duplicate(false)
	if out.has("maniac"):
		var mz: Dictionary = out.maniac.duplicate(false)
		mz["bells"] = br.bells
		mz["readings"] = br.readings
		out["maniac"] = mz
	if out.has("list_mix"):
		var lm: Dictionary = out.list_mix.duplicate(false)
		lm["next"] = _attach_maniac_readings(lm.next, br)
		lm["alt"] = _attach_maniac_readings(lm.alt, br)
		out["list_mix"] = lm
	if out.has("dark_mix"):
		var dm: Dictionary = out.dark_mix.duplicate(false)
		dm["next"] = _attach_maniac_readings(dm.next, br)
		dm["alt"] = _attach_maniac_readings(dm.alt, br)
		out["dark_mix"] = dm
	return out

## Who told a reading: its reader, and the Medium who relayed it from the dead (-1: nobody), who may have made it up.
static func _maniac_teller(view: Dictionary, ids: Array, curse: Dictionary, c: Dictionary) -> Dictionary:
	var relayed: bool = c.has("relay_source")
	return {"source": ids.find(str(c.get("source", ""))), "relay": ids.find(str(c.relay_source)) if relayed else -1, "cursed": _told_cursed(curse, c),
		"passers": packed_passers(view, c), "omen": preload("res://workshop/role_constraints.gd").omen_mask(ids, c)}

## Movement evidence with whoever does the killing at home on each night mask in `nights_list`,
## evaluated in a single C# batch (`LiveActivityKernel.ComputeManiacVariantsBatch`).
## `homeNights` is only ever read for `ProfDemon` (`AlignDemon`), so `good`, `minion`, and
## `converted` columns and contest balance `c = 1.0` are reused bit-identically from the base
## factor. Variant order matches `nights_list` for `_maniac_walk_factor`'s `hunter` and `home`.
static func _home_variants_batch(view: Dictionary, ids: Array, env: Dictionary, cards: Array, checked: Array, packed: Dictionary, shared_fm: Dictionary,
		guard_items: Array, profiles: Array, contests: Array, stride: int, nights_list: Array) -> Array:
	var total: int = nights_list.size()
	if total == 0:
		return []
	var n: int = ids.size()
	var has_contests: bool = not contests.is_empty()
	var has_guards: bool = not guard_items.is_empty()
	var curse: Dictionary = view.get("chronology", {}).get("curse", {}) if has_contests else {}
	var hv_base_key: String = ""
	if has_contests:
		var forced_out_ids: Array = checked.slice(cards.size()).map(func(x): return str(x.get("id", "")))
		hv_base_key = SolverBackend.cache_key([
			env, packed.ints, packed.doubles, stride, ids, profiles, true, has_guards, guard_items,
			curse, int(view.get("evil_count", 1)), view.get("own_home", {}),
			changeling_share(view) > 0.0, summon_reach(view), forced_out_ids,
			_contest_cards_sig(cards), true
		])
	else:
		hv_base_key = SolverBackend.cache_key([
			env, packed.ints, packed.doubles, stride, ids, profiles, false, has_guards, guard_items
		])
	var variants: Array = []
	variants.resize(total)
	var miss_indices: Array = []
	var miss_keys: Array = []
	var miss_nights := PackedInt32Array()
	for idx in range(total):
		var nights: int = int(nights_list[idx])
		var hv_key: String = hv_base_key + "|hv:" + str(nights)
		if _home_variant_cache.has(hv_key):
			var hv_hit: Dictionary = _home_variant_cache[hv_key]
			SolverBackend.lru_touch(_home_variant_cache, hv_key, hv_hit)
			variants[idx] = hv_hit
		else:
			miss_indices.append(idx)
			miss_keys.append(hv_key)
			miss_nights.append(nights)
	var m_count: int = miss_nights.size()
	if m_count == 0:
		return variants

	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var plan: Dictionary = {}
	var g_pack: Dictionary = {}
	var empty_i := PackedInt32Array()
	var empty_f := PackedFloat64Array()
	var nw_err: float = float(Tuning.Workshop.NIGHTWATCH_REPORT_ERROR)
	if has_contests:
		plan = shared_fm.get("_contest_plan", {})
		if plan.is_empty():
			var gathered: Dictionary = _gather_contest_inputs(view, ids, cards, curse, checked)
			plan = _build_contest_plan(view, ids, env, cards, checked, curse, guard_items,
				gathered.by_person, gathered.silent, gathered.passed_on, gathered.cursed_by,
				[], {}, packed, shared_fm, true)
	g_pack = _pack_guard_arrays(env, guard_items) if has_guards else {"delayed_demon": false, "nights": empty_i, "targets": empty_i}
	var g_count: int = guard_items.size()
	var g_subs: int = (1 << g_count) - 1 if g_count > 0 else 0
	var a_count: int = int(plan.a_count) if has_contests else 0
	var fm: Dictionary = plan.get("fm", shared_fm) if has_contests else {}
	var packed_base: Dictionary = plan.packed_base if has_contests else packed
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("LiveActivity.maniac_variants_batch", pack_u)

	var flat: PackedFloat64Array = SolverBackend._bridge().LiveComputeManiacVariantsBatch(
		miss_nights, env.homes, env.deaths, env.demon_events, env.has_curse, env.curse_from, env.curse_until,
		nw_err, GOOD_OWN_ALIBI_OUT, STAY_HOME_ALIBI_OUT,
		float(fm.get("face_share", 0.0)), int(fm.get("face_ends", 2147483647)), float(fm.get("face_after_end", 0.0)),
		int(fm.get("innocents_mask", 0)), fm.get("face_idle", empty_i), fm.get("card_raw_err", empty_f), fm.get("card_meta", empty_i),
		int(plan.get("c_count", 0)), int(plan.get("summon_offset", 0)), int(packed_base.get("summon_count", 0)), int(packed_base.get("next_inc_tok", 0)),
		packed_base.ints, packed_base.doubles,
		plan.get("card_rem_mask", empty_i), plan.get("card_cur_mask", empty_i), plan.get("card_passers", empty_i),
		bool(g_pack.delayed_demon), g_pack.nights, g_pack.targets,
		plan.get("alt_queries", empty_i)
	)

	var var_stride: int = n * (1 + g_subs + a_count + a_count * g_subs)
	var reqs: Array = plan.get("reqs", [])
	for m in range(m_count):
		var v_base: int = m * var_stride
		var profs: Array = []
		profs.resize(n)
		for i in range(n):
			var p: Dictionary = profiles[i].duplicate(false)
			p["demon"] = flat[v_base + i]
			profs[i] = p
		var hv_key: String = miss_keys[m]
		var out: Dictionary = {"origin": "movement_model", "profiles": profs, "_handle_key": hv_key}
		if has_contests:
			assert(reqs.size() == contests.size())
			var alt_off: int = v_base + (1 + g_subs) * n
			var alt_guard_off: int = alt_off + a_count * n
			var v_contests: Array = []
			v_contests.resize(reqs.size())
			for ci in range(reqs.size()):
				var req: Dictionary = reqs[ci]
				var base_c: Dictionary = contests[ci]
				var pi: int = int(req.pi)
				assert(pi == int(base_c.person) and req.sighters == base_c.sighters)
				var base_subsets: Array = base_c.subsets
				var sub_reqs: Array = req.sub_reqs
				var subsets: Array = []
				subsets.resize(sub_reqs.size())
				for si in range(sub_reqs.size()):
					var a_idx: int = int(sub_reqs[si][0])
					var b_alt: Array = base_subsets[si].alt
					var v_sub: Dictionary = {"alt": [b_alt[0], b_alt[1], flat[alt_off + a_idx * n + pi], b_alt[3]], "c": 1.0}
					if g_subs > 0:
						var ga: Array = []
						ga.resize(g_subs)
						var gb: int = alt_guard_off + a_idx * g_subs * n + pi
						for s in range(g_subs):
							ga[s] = flat[gb + s * n]
						v_sub["guard_alt"] = ga
					subsets[si] = v_sub
				var base_conv: Array = base_c.converted
				var conv_reqs: Array = req.conv_reqs
				var conv: Array = []
				conv.resize(conv_reqs.size())
				for cj in range(conv_reqs.size()):
					var per_r: Array = conv_reqs[cj]
					if per_r.is_empty():
						conv[cj] = []
						continue
					var base_per: Array = base_conv[cj]
					var per: Array = []
					per.resize(per_r.size())
					for si in range(per_r.size()):
						var a_idx: int = int(per_r[si][0])
						var b_alt: Array = base_per[si].alt
						var v_sub: Dictionary = {"alt": [b_alt[0], b_alt[1], flat[alt_off + a_idx * n + pi], b_alt[3]], "c": 1.0}
						if g_subs > 0:
							var ga: Array = []
							ga.resize(g_subs)
							var gb: int = alt_guard_off + a_idx * g_subs * n + pi
							for s in range(g_subs):
								ga[s] = flat[gb + s * n]
							v_sub["guard_alt"] = ga
						per[si] = v_sub
					conv[cj] = per
				v_contests[ci] = {"person": pi, "sighters": req.sighters, "subsets": subsets, "converted": conv}
			out["contests"] = v_contests
			out["contest_truth"] = Tuning.Workshop.EVIL_SIGHTER_TRUTH
		if has_guards:
			var g_alt: Array = []
			g_alt.resize(g_subs)
			for s in range(g_subs):
				var col: Array = []
				col.resize(n)
				var goff: int = v_base + (1 + s) * n
				for i in range(n):
					col[i] = flat[goff + i]
				g_alt[s] = col
			out["guards"] = {"items": guard_items, "alt": g_alt,
				"curse": {"on": env.has_curse, "from": env.curse_from, "until": env.curse_until}}
		assert(out.profiles.size() == n)
		if _home_variant_cache.size() >= HOME_VARIANT_CACHE_CAP:
			SolverBackend.evict_half(_home_variant_cache)
		_home_variant_cache[hv_key] = out
		variants[int(miss_indices[m])] = out
	return variants

## Diagnostics: turn the quiet-night Warden guards off (_quiet_guards; tests and tools only).
static var quiet_guards_enabled: bool = true
## Warden report ids whose guard is left out, to weigh a case without one (tests and tools only). The factor and compiled-case keys carry it.
static var quiet_guards_skip: Array = []
## At most this many guards, the latest nights first: the Demon's profile is computed for
## every subset of them.
const QUIET_GUARD_MAX = 3

## A Warden's guard of a door on a night the Demon killed nobody (BACKLOG "Quiet-night
## evidence argued by the player"; DESIGN "Warden saves"). Where the Warden and the guarded
## person are both good, the quiet is the guard holding, so the Demon walked to that door:
## the same route reasoning as a player's held ward (the scorched sigil), as far as nothing else
## explains the quiet: a Veteran, claimed or not, or a Demon that needn't come (quiet_rivals). The
## kernel mixes the Demon's profile over which guards held (GuardedDemon). Returns
## {"items": [{source, target, night, r}], "alt": [the demon profile per subset]}, or {}.
## The guards in a card list that the route reads, as ids: {report (card id), source,
## target, night, saved, r}. r is scaled by the card's "route_trust", the listener's trust
## in the reading (CaseEval._route_trusted).
static func quiet_guard_cards(view: Dictionary, cards: Array) -> Array:
	var ids: Array = view.people.map(func(p): return p.id)
	var d_map: Dictionary = view.get("timeline", {}).get("deaths", {})
	# The nights the Demon walked; with a delayed Demon, its visit nights (guard_nights).
	var busy: Dictionary = guard_nights(view).busy
	# A view built by hand carries no stamps (mark_guards): weigh the rivals from these cards.
	var claimed: Dictionary = {}
	if cards.any(func(c): return str(c.get("role", "")) == "warden" and not c.has("guard_share")):
		claimed = claimed_gifts({"cards": cards})
	var out: Array = []
	var seen: Dictionary = {}
	for card in cards:
		if card.get("kind", "") != "report" or str(card.get("role", "")) != "warden" or card.get("quoted", false) or card.has("relay_source") or card.get("duty_only", false):
			continue
		var night: int = int(card.get("night", -1))
		var src: String = str(card.get("source", ""))
		var data = card.get("data", {})
		var tgt: String = str(data.get("target", "")) if data is Dictionary else ""
		if night < 1 or src not in ids or tgt not in ids or src == tgt or busy.has(night) or night >= int(d_map.get(src, 2147483647)) or night >= int(d_map.get(tgt, 2147483647)):
			continue
		var key: String = "%s:%d" % [src, night]
		if seen.has(key):
			continue
		seen[key] = true
		var share: float = float(card.guard_share) if card.has("guard_share") else 1.0 / (1.0 + quiet_rivals(view, claimed, src, night))
		out.append({"report": str(card.get("id", "")), "source": src, "target": tgt, "night": night, "saved": bool(data.get("saved", false)),
			"r": share * clampf(float(card.get("route_trust", 1.0)), 0.0, 1.0)})
	out.sort_custom(func(x, y): return x.night > y.night or (x.night == y.night and x.source < y.source))
	# The cap first, then the skip: leaving one guard out mustn't let a capped-out one in
	# (Codex on #243).
	return out.slice(0, QUIET_GUARD_MAX).filter(func(g): return g.report not in quiet_guards_skip)

static func _quiet_guards(view: Dictionary, ids: Array, env: Dictionary, cards: Array, packed: Dictionary, stride: int) -> Dictionary:
	var items: Array = quiet_guard_cards(view, cards).map(func(g): return {"source": ids.find(g.source), "target": ids.find(g.target), "night": g.night, "r": g.r})
	if items.is_empty():
		return {}
	return {"items": items, "alt": _guard_alt(items, env, packed, env.has_curse, stride),
		"curse": {"on": env.has_curse, "from": env.curse_from, "until": env.curse_until}}

## The demon profile of each person with the attacks of each non-empty subset of the guards.
static func _guard_alt(items: Array, env: Dictionary, packed: Dictionary, include_converted: bool, stride: int) -> Array:
	var n: int = env.homes.size()
	var alt: Array = []
	var bridge = SolverBackend._bridge()
	# With a delayed Demon possible (a leading (-2, share), live_activity_pack.gd) the kernel
	# reads the Demon's walk from visit pairs only, so a guarded attack is one too (Codex on #737).
	# The header is leading (code, value) pairs with -10 < code < 0, (-3, minion rate) first, so
	# scan them as the kernel does rather than reading the first (Codex on #804).
	var delayed: bool = false
	var h: int = 0
	while h + 1 < env.demon_events.size() and int(env.demon_events[h]) > -10 and int(env.demon_events[h]) < 0:
		if int(env.demon_events[h]) == -2 and int(env.demon_events[h + 1]) > 0:
			delayed = true
		h += 2
	for sub in range(1, 1 << items.size()):
		var ev_sub := PackedInt32Array(env.demon_events)
		for j in range(items.size()):
			if sub & (1 << j):
				ev_sub.append(-(int(items[j].night) + 10) if delayed else int(items[j].night))
				ev_sub.append(int(items[j].target))
		var raw: PackedFloat64Array = bridge.LiveAllProfiles(
			include_converted, env.homes, env.deaths, ev_sub, env.has_curse, env.curse_from, env.curse_until,
			packed.ints, packed.doubles)
		var col: Array = []
		for i in range(n):
			col.append(raw[i * stride + 2])
		alt.append(col)
	return alt


## Movement and role-claim card signatures that affect sighting contests (shared by cr_key and _home_variant_cache).
static func _contest_cards_sig(cards: Array) -> Array:
	var contest_cards: Array = []
	var seen_meta: Dictionary = {}
	for c in cards:
		var ck: String = str(c.get("kind", ""))
		if ck in ["sighting", "alibi", "coverage", "secret_claim", "trace", "own_face"] or is_night_refusal(c) or c.has("relay_source") or bool(c.get("known_self", false)) \
				or (ck in ["report", "claim"] and _move_role_code(str(c.get("role", ""))) != 6):
			contest_cards.append(_strip_maniac_err(c))
		elif ck in ["report", "claim"]:
			# Non-movement role claims can be compacted out of packed_checked behind an earlier
			# relayed report, then re-exposed when alt_of strips that relayer's report (Codex on #1287).
			var tok: Array = ["r", str(c.get("source", "")), str(c.get("role", "")), bool(c.get("quoted", false)), bool(c.get("testimony_only", false)), c.has("hearing_weight"), float(c.get("hearing_weight", 1.0))]
			var tk: String = SolverBackend.cache_key(tok)
			if not seen_meta.has(tk):
				seen_meta[tk] = true
				contest_cards.append(tok)
		elif c.has("hearing_weight"):
			var hw_tok: Array = ["hw", str(c.get("source", ""))]
			var hwk: String = SolverBackend.cache_key(hw_tok)
			if not seen_meta.has(hwk):
				seen_meta[hwk] = true
				contest_cards.append(hw_tok)
	return contest_cards


## The sighters whose word about a person depends on the sighter's alignment: anyone in the
## town who told a sighting of them (or a Night Watch report seeing them). In a world where
## the sighter is evil the sighting may be invented, so the kernel (BaseScore) mixes the
## person's usual profile with their profile without those sightings, scaled by C: the
## honest sightings' prior-weighted mean likelihood ratio, so an invented sighting is as
## likely as an honest one on average and the priors decide. Without this, a sighting
## against a person's own home alibi convicted the alibi-giver alone (Tally, Nov 11: evil's
## fake sightings of good stay-at-homes). At most SIGHTER_CONTEST_MAX sighters a person,
## the most-cited first, and one watcher whose list leaves the person out. The Scion's split branches keep their usual profiles.
static func _sighting_contests(view: Dictionary, ids: Array, env: Dictionary, cards: Array, checked: Array, profiles: Array, guard_items: Array = [], packed_checked: Dictionary = {}, shared_fm: Dictionary = {}, skip_balance: bool = false) -> Array:
	var n: int = ids.size()
	var curse: Dictionary = view.get("chronology", {}).get("curse", {})
	var cr_key: String = ""
	if not packed_checked.is_empty():
		var contest_cards: Array = _contest_cards_sig(cards)
		var forced_out_ids: Array = checked.slice(cards.size()).map(func(x): return str(x.get("id", "")))
		cr_key = SolverBackend.cache_key([
			ids, env, curse, int(view.get("evil_count", 1)), view.get("own_home", {}),
			changeling_share(view) > 0.0, summon_reach(view),
			forced_out_ids,
			profiles, guard_items, contest_cards, skip_balance
		])
		if _contests_result_cache.has(cr_key):
			var cr_hit: Array = _contests_result_cache[cr_key]
			SolverBackend.lru_touch(_contests_result_cache, cr_key, cr_hit)
			return cr_hit
	var gathered: Dictionary = _gather_contest_inputs(view, ids, cards, curse, checked)
	var by_person: Dictionary = gathered.by_person
	var silent: Dictionary = gathered.silent
	var passed_on: Dictionary = gathered.passed_on
	var cursed_by: Dictionary = gathered.cursed_by
	if by_person.is_empty():
		if cr_key != "":
			if _contests_result_cache.size() >= 2048:
				SolverBackend.evict_half(_contests_result_cache)
			_contests_result_cache[cr_key] = []
		return []
	var has_curse: bool = env.has_curse
	var stride: int = 4 if has_curse else 3
	var bridge = SolverBackend._bridge()
	# The balance C is an outsider's: how often an honest sighter would report this, from what
	# anyone could know. The listener's own knowledge of its nights (known_self cards) stays
	# out of it; otherwise knowing a sighting of itself is false would make an honest one
	# impossible, and the invented one with it (Beadle, Nov 17: an evil Medium's
	# invented relay of a home-staying listener counted almost nothing against them).
	var private_ids: Array = []
	var disproved: Dictionary = {}
	if not skip_balance:
		private_ids = cards.filter(func(x): return x.get("known_self", false)).map(func(x): return str(x.get("id", "")))
		# So does what the listener saw for itself, where it disproves a teller's vouch: the liar didn't
		# know they'd been watched. Counted in, it made the invented vouch as unlikely as an honest one,
		# and 5 of 17 disproved vouches made their liar look more honest (Michael, Dec 22: fix it).
		disproved = _disproved_vouches(view, checked)
		# And what the person had said of their own night, where a teller then says they never left home: an evil one
		# has heard the walk claimed, and picks this lie because of it. Counted in, the claim made the invented word as
		# unlikely as an honest one, so one liar convicted a true walker and looked better for it (Michael, Dec 24:
		# "Suspecting both seems ideal").
		_answered_walks(checked, disproved)
	# Own-face rules (own_faces/share_told/face_told/says_there) are ported to C#
	# RecomputeFaceFields (Michael, Dec 27); _sighting_contests_slow remains as parity oracle.
	var batch_out: Array = _sighting_contests_cs_batch(view, ids, env, cards, checked, curse, profiles, guard_items, by_person, silent, passed_on, cursed_by, private_ids, disproved, has_curse, stride, bridge, packed_checked, shared_fm, skip_balance)
	if cr_key != "":
		if _contests_result_cache.size() >= 2048:
			SolverBackend.evict_half(_contests_result_cache)
		_contests_result_cache[cr_key] = batch_out
	return batch_out


## Who one person's evening is contested between: those who told most of them, a watcher whose list leaves them out, and
## whoever passed such a word on. `counts` and `quiet` are {teller: how many}, `passed` {everyone who passed one on, as a
## mask: how many}.
static func contested_tellers(counts: Dictionary, quiet: Dictionary, passed: Dictionary) -> Array:
	var sighters: Array = counts.keys()
	sighters.sort_custom(func(a, b): return counts[a] > counts[b] or (counts[a] == counts[b] and a < b))
	sighters = sighters.slice(0, Tuning.Workshop.SIGHTER_CONTEST_MAX)
	# A watcher whose list leaves this person out gets a place of its own, so it never pushes out
	# someone who told something of them: that liar's word would then stand (#1238).
	var watchers: Array = quiet.keys().filter(func(t): return not t in sighters)
	watchers.sort_custom(func(a, b): return quiet[a] > quiet[b] or (quiet[a] == quiet[b] and a < b))
	sighters += watchers.slice(0, 1)
	# Whoever passed a word on is beside its reader, never in their place: with the reader pushed out, a world where the
	# reader was the liar took the word in full (Codex on #1406). A word is made up only where all its passers are evil, so
	# they come in whole or not at all.
	var sets: Array = passed.keys()
	sets.sort_custom(func(a, b): return passed[a] > passed[b] or (passed[a] == passed[b] and a < b))
	var room: int = Tuning.Workshop.SIGHTER_CONTEST_MAX
	for who in sets:
		var extra: Array = range(30).filter(func(t): return int(who) & (1 << t) and not t in sighters)
		if extra.size() <= room:
			sighters += extra
			room -= extra.size()
	return sighters

## Notes that a word about person `x` was passed on by `passed` (passers_of), and which of them said it only under the curse.
static func note_passers(into: Dictionary, cursed_by: Dictionary, x: int, passed: PackedInt32Array) -> void:
	if passed[0] == 0:
		return
	if not into.has(x):
		into[x] = {}
	into[x][passed[0]] = int(into[x].get(passed[0], 0)) + 1
	for t in range(30):
		if passed[1] & (1 << t):
			cursed_by["%d:%d" % [x, t]] = true


## GDScript reference oracle for sighting contests (parity tests only; own_face rules run in
## C# RecomputeFaceFields since Michael, Dec 27).
static func _sighting_contests_slow(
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
			var outside: Array = (checked if private.size() == private_ids.size() else _with_forced(view, cards.filter(func(x): return str(x.get("id", "")) not in private))) \
				.filter(func(x): return str(x.get("id", "")) not in private)
			var p_out: Dictionary = _pack_activity_cards(ids, env.homes, outside, {}, {}, curse, env.get("summon", []), env.get("face", {}))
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
				var movement: bool = c.kind == "sighting" or (c.kind == "report" and str(c.get("role", "")) in ["nightwatch", "confessor"]) or _monitor_nobody(c)
				if made_up_by(passers_of(view, c), full, cursed):
					return false
				if c.kind == "alibi" and c.has("relay_source") and not c.get("quoted", false):
					return not (rel in full_ids or (rel == cursed_id and _told_cursed(curse, c)))
				if c.kind == "alibi" and not c.get("quoted", false) and str(c.get("subject", "")) != src:
					return not (src in full_ids or (src == cursed_id and _told_cursed(curse, c)))  # a witness's vouch (Codex on #993)
				return not (movement and (src in full_ids or rel in full_ids or ((src == cursed_id or rel == cursed_id) and _told_cursed(curse, c)))))
			told_cache[key] = minus
			minus = _with_forced(view, minus)  # Forced outings re-inferred from what's left.
			var packed_minus: Dictionary = _pack_activity_cards(ids, env.homes, minus, {}, {}, curse, env.get("summon", []), env.get("face", {}))
			alt_cache[key] = bridge.LiveAllProfiles(
				has_curse, env.homes, env.deaths, env.demon_events, has_curse, env.curse_from, env.curse_until,
				packed_minus.ints, packed_minus.doubles)
			if not guard_items.is_empty():
				# With quiet-night guards, the same alternative with each guard subset's attacks
				# (Codex on #243): removing a witness's sightings keeps the guards' evidence.
				guard_cache[key] = _guard_alt(guard_items, env, packed_minus, has_curse, stride)
			minus_cache[key] = minus
		var out_key: String = key + str(private)
		if not skip_balance and not private.is_empty() and not outsider_cache.has(out_key):
			# Without what the listener saw, an outing only it forced goes too (review of #1252): left
			# in, where no stolen face was possible, the glimpse came back as "someone was out".
			var minus_out: Array = minus_cache[key].filter(func(x): return str(x.get("id", "")) not in private) if private.size() == private_ids.size() \
				else _with_forced(view, told_cache[key].filter(func(x): return str(x.get("id", "")) not in private))
			var packed_out: Dictionary = _pack_activity_cards(ids, env.homes, minus_out, {}, {}, curse, env.get("summon", []), env.get("face", {}))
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
		var sighters: Array = contested_tellers(by_person[pi], silent.get(pi, {}), passed_on.get(pi, {}))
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


## Single C# batch for sighting contests: handles alt_of, quiet-night guards (Codex on #243),
## witness vouches (Codex on #993), silent watcher slots (#1238), stolen-face recomputation,
## dynamic alibi/refusal out-rates, and unbounded outsider exclusions (known_self cards,
## Beadle Nov 17; disproved vouches, Michael Dec 22; forced outings re-inferred, review of #1252).
static func _gather_contest_inputs(view: Dictionary, ids: Array, _cards: Array, curse: Dictionary, checked: Array) -> Dictionary:
	var by_person: Dictionary = {}   # person idx -> {sighter idx: count}
	var silent: Dictionary = {}   # person idx -> {watcher idx: count}, whose lists leave them out
	var cursed_by: Dictionary = {}   # "person:sighter" -> they told some of these while converted
	var passed_on: Dictionary = {}   # person idx -> {who passed on something said of them, as a mask: count}
	for c in checked:
		if c.get("quoted", false):
			continue
		# Who might have made it up: the sighter; for a relayed card (a Medium's word from the
		# dead) only the relayer. The dead person never told it: a Medium learns what they
		# knew and never said, firsthand, so the dead can't have invented it, and an evil
		# relayer can. Counting the dead as a teller too let the two-sighter cap drop the
		# relayer, so an invented relay was weighed as the dead's honest word (seeds 929 and
		# 100029; BACKLOG "A relayer cut from the sighter contest", Michael, Nov 18).
		var tellers: Array = []
		var si: int = ids.find(str(c.get("source", "")))
		var ri: int = ids.find(str(c.get("relay_source", ""))) if c.has("relay_source") else -1
		if ri >= 0:
			tellers.append(ri)
		elif si >= 0:
			tellers.append(si)
		if tellers.is_empty():
			continue
		# A list or summons heard only second-hand may be the invention of whoever passed it on, so they're
		# contested for it beside its reader (Michael, Dec 23; SharedLedger.passers), over what it says of
		# themselves too: unlike a watcher's own list, theirs can clear them.
		var passed: PackedInt32Array = passers_of(view, c)
		var named: Array = []
		if c.kind == "sighting":
			named = c.get("subjects", [c.get("subject", "")])
		elif c.kind == "alibi" and ri >= 0:
			# A relayed alibi ("the dead told me they were home") is the relayer's word too:
			# an evil relayer can invent it, so in a world where the relayer is evil it says
			# nothing about its subject. Only the relayer is contested; the subject's own
			# word is priced by alignment in _observed.
			named = [c.get("subject", "")]
			tellers = [ri]
		elif c.kind == "alibi" and ri < 0 and str(c.get("subject", "")) != str(c.get("source", "")):
			# A witness's word on someone else's night ("Y was home", "I saw Y go in and never
			# come out") is contested by its teller as a witness sighting is: an evil witness can
			# vouch for anyone, so where it's evil the vouch says nothing (Codex on #993: before,
			# a vouch held as hard fact whoever told it, so no contradiction could fall on its
			# teller). The subject's own word stays priced by alignment in _observed.
			named = [c.get("subject", "")]
		elif WatchReports.only_about(c) != "" and not c.get("duty_only", false):
			# A Night Watch speaks of one person, seen there or not: an evil one can say either of anyone.
			named = [WatchReports.only_about(c)]
		elif c.kind == "report" and str(c.get("role", "")) == "confessor" and c.get("data") is Dictionary \
				and bool(c.data.get("good", false)) and C.LOCATIONS.has(str(c.data.get("loc", ""))):
			# A Confessor's word places the soul it names at the meeting block (the summons):
			# an evil teller can invent it, so it's contested like a sighting (Codex on #617).
			named = [c.data.get("target", "")]
		elif _monitor_nobody(c):
			# A Monitor's "no one walked by my house" places everyone else off its block that
			# night: an evil Monitor can say it whoever walked, so it's contested like a sighting,
			# about everyone it would clear (Michael, Dec 4).
			named = ids.filter(func(x): return x != str(c.get("source", "")))
		for who in named:
			var pi: int = ids.find(str(who))
			if pi < 0:
				continue
			for ti in tellers:
				if pi == ti:
					continue
				if not by_person.has(pi):
					by_person[pi] = {}
				by_person[pi][ti] = int(by_person[pi].get(ti, 0)) + 1
				if _told_cursed(curse, c):
					cursed_by["%d:%d" % [pi, ti]] = true
			if not pi in tellers:
				note_passers(passed_on, cursed_by, pi, passed)
	for x in silent.keys() + passed_on.keys():
		if not by_person.has(x):
			by_person[x] = {}
	return {"by_person": by_person, "silent": silent, "passed_on": passed_on, "cursed_by": cursed_by}


## Builds the packed card masks and alt/outsider query arrays for sighting contests.
## Shared between `_sighting_contests_cs_batch` and `_home_variants_batch`.
static func _build_contest_plan(
	view: Dictionary,
	ids: Array,
	env: Dictionary,
	cards: Array,
	checked: Array,
	curse: Dictionary,
	guard_items: Array,
	by_person: Dictionary,
	silent: Dictionary,
	passed_on: Dictionary,
	cursed_by: Dictionary,
	private_ids: Array,
	disproved: Dictionary,
	packed_checked: Dictionary,
	shared_fm: Dictionary,
	skip_balance: bool
) -> Dictionary:
	var n: int = ids.size()
	assert(n <= 30)
	var nw_err: float = float(Tuning.Workshop.NIGHTWATCH_REPORT_ERROR)
	var fm: Dictionary = _ensure_card_face_meta(shared_fm, ids, env, checked, nw_err)
	var face_cfg: Dictionary = fm.face_cfg
	var id_idx: Dictionary = fm.id_idx
	var c_count: int = cards.size()
	var card_rem_mask := PackedInt32Array()
	var card_cur_mask := PackedInt32Array()
	card_rem_mask.resize(c_count)
	card_cur_mask.resize(c_count)
	var card_passers := PackedInt32Array()   # who passed it on, packed as RoleConstraints' card slot is
	card_passers.resize(c_count)
	var card_indices_by_id: Dictionary = {}
	for ci in range(c_count):
		var c: Dictionary = cards[ci]
		var cid: String = str(c.get("id", ""))
		if not card_indices_by_id.has(cid):
			card_indices_by_id[cid] = []
		card_indices_by_id[cid].append(ci)
		var ck: String = str(c.get("kind", ""))
		var src: String = str(c.get("source", ""))
		var rel: String = str(c.get("relay_source", "~"))
		var si: int = int(id_idx.get(src, -1))
		var ri: int = int(id_idx.get(rel, -1)) if c.has("relay_source") else -1
		var is_cursed: bool = _told_cursed(curse, c)
		var rm: int = 0
		var cm: int = 0
		if ck == "alibi" and c.has("relay_source") and not c.get("quoted", false):
			if ri >= 0:
				rm |= 1 << ri
				if is_cursed:
					cm |= 1 << ri
		elif ck == "alibi" and not c.get("quoted", false) and str(c.get("subject", "")) != src:
			if si >= 0:
				rm |= 1 << si
				if is_cursed:
					cm |= 1 << si
		else:
			var movement: bool = ck == "sighting" or (ck == "report" and str(c.get("role", "")) in ["nightwatch", "confessor"]) or _monitor_nobody(c)
			if movement:
				if si >= 0:
					rm |= 1 << si
					if is_cursed:
						cm |= 1 << si
				if ri >= 0:
					rm |= 1 << ri
					if is_cursed:
						cm |= 1 << ri
		card_rem_mask[ci] = rm
		card_cur_mask[ci] = cm
		var passed: PackedInt32Array = passers_of(view, c)
		card_passers[ci] = passed[0] | (passed[1] << 16)

	var packed_base: Dictionary = packed_checked
	if packed_base.is_empty():
		var role_tok_map: Dictionary = {}
		# Pack `checked` (not `cards`) so inferred-out cards sit at c_count..summon_offset-1
		# as ComputeContestBatch expects for Step B isFullPriv.
		packed_base = _pack_activity_cards(ids, env.homes, checked, {}, role_tok_map, curse, env.get("summon", []), face_cfg, false)
	var summon_offset: int = int(packed_base.base_cards)

	var persons: Array = by_person.keys()
	persons.sort()
	var alt_idx_map: Dictionary = {}
	var alt_queries := PackedInt32Array()
	var out_idx_map: Dictionary = {}
	var out_queries := PackedInt32Array()
	var out_priv_cards := PackedInt32Array()
	var reqs: Array = []  # per person: {"pi", "sighters", "sub_reqs", "conv_reqs"}

	var get_alt_idx := func(full_mask: int, cursed_idx: int) -> int:
		var k: String = "%d:%d" % [full_mask, cursed_idx]
		if alt_idx_map.has(k):
			return int(alt_idx_map[k])
		var idx: int = alt_idx_map.size()
		alt_idx_map[k] = idx
		alt_queries.append(full_mask)
		alt_queries.append(cursed_idx)
		return idx

	var get_out_idx := func(alt_idx: int, priv_idxs: Array, is_full_priv: int) -> int:
		var k: String = "%d:%d:%s" % [alt_idx, is_full_priv, str(priv_idxs)]
		if out_idx_map.has(k):
			return int(out_idx_map[k])
		var idx: int = out_idx_map.size()
		out_idx_map[k] = idx
		var start_pos: int = out_priv_cards.size()
		for ci in priv_idxs:
			out_priv_cards.append(int(ci))
		out_queries.append(alt_idx)
		out_queries.append(start_pos)
		out_queries.append(priv_idxs.size())
		out_queries.append(is_full_priv)
		return idx

	var base_priv_set: Dictionary = {}
	for pid_s in private_ids:
		base_priv_set[str(pid_s)] = true
	var all_priv_cnt: int = private_ids.size()

	var make_req := func(pi: int, full: Array, cursed: int) -> Array:
		var full_mask: int = 0
		for t in full:
			full_mask |= 1 << int(t)
		var a_idx: int = get_alt_idx.call(full_mask, cursed)
		if skip_balance:
			return [a_idx, -1, -1]
		var p_set: Dictionary = base_priv_set.duplicate()
		var p_id_s: String = str(ids[pi])
		for t in full + ([cursed] if cursed >= 0 else []):
			var dk: String = "%s:%s" % [p_id_s, str(ids[t])]
			if disproved.has(dk):
				for did in disproved[dk]:
					p_set[str(did)] = true
		var o_alt_idx: int = -1
		var o_with_idx: int = -1
		if not p_set.is_empty():
			var priv_idxs: Array = []
			for pid in p_set:
				if card_indices_by_id.has(pid):
					for ci in card_indices_by_id[pid]:
						priv_idxs.append(ci)
			priv_idxs.sort()
			var is_full: int = 1 if p_set.size() == all_priv_cnt else 0
			o_alt_idx = get_out_idx.call(a_idx, priv_idxs, is_full)
			o_with_idx = get_out_idx.call(-1, priv_idxs, is_full)
		return [a_idx, o_alt_idx, o_with_idx]

	for pi in persons:
		var sighters: Array = contested_tellers(by_person[pi], silent.get(pi, {}), passed_on.get(pi, {}))
		var k: int = sighters.size()
		var sub_reqs: Array = []
		for m in range(1, 1 << k):
			var full: Array = []
			for j in range(k):
				if m & (1 << j):
					full.append(sighters[j])
			full.sort()
			sub_reqs.append(make_req.call(pi, full, -1))
		# A sighter the curse converted is evil only for what they told while converted
		# (Chronology.statement_time against the curse window): in a world where they are the
		# converted person, only those sightings are removed.
		var conv_reqs: Array = []
		for j in range(k):
			if not cursed_by.has("%d:%d" % [pi, sighters[j]]):
				conv_reqs.append([])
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
				per.append(make_req.call(pi, full, sighters[j]))
			conv_reqs.append(per)
		reqs.append({"pi": pi, "sighters": sighters, "sub_reqs": sub_reqs, "conv_reqs": conv_reqs})

	var g_count: int = guard_items.size()
	var g_subs: int = (1 << g_count) - 1 if g_count > 0 else 0
	var g_pack: Dictionary = _pack_guard_arrays(env, guard_items)
	return {
		"fm": fm, "c_count": c_count, "card_rem_mask": card_rem_mask, "card_cur_mask": card_cur_mask,
		"card_passers": card_passers, "packed_base": packed_base, "summon_offset": summon_offset,
		"reqs": reqs, "alt_queries": alt_queries, "a_count": alt_idx_map.size(),
		"out_queries": out_queries, "out_priv_cards": out_priv_cards,
		"g_pack": g_pack, "g_subs": g_subs,
	}


static func _sighting_contests_cs_batch(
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
	packed_checked: Dictionary = {},
	shared_fm: Dictionary = {},
	skip_balance: bool = false
) -> Array:
	var n: int = ids.size()
	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var nw_err: float = float(Tuning.Workshop.NIGHTWATCH_REPORT_ERROR)
	var plan: Dictionary = _build_contest_plan(view, ids, env, cards, checked, curse, guard_items,
		by_person, silent, passed_on, cursed_by, private_ids, disproved, packed_checked, shared_fm, skip_balance)
	# Save _contest_plan even when skip_balance is true so Maniac's _home_variants_batch reuses it
	# instead of rebuilding it on dark=1 branches (_home_variants_batch only reads req[0]; Lantern).
	if not shared_fm.is_empty() and not shared_fm.has("_contest_plan"):
		# Without its `fm`, which is shared_fm itself: a dictionary holding itself is never freed (Codex on #1615).
		shared_fm["_contest_plan"] = {
			"c_count": plan.c_count, "card_rem_mask": plan.card_rem_mask,
			"card_cur_mask": plan.card_cur_mask, "card_passers": plan.card_passers,
			"packed_base": plan.packed_base, "summon_offset": plan.summon_offset,
			"reqs": plan.reqs, "alt_queries": plan.alt_queries, "a_count": plan.a_count,
		}
	var fm: Dictionary = plan.fm
	var packed_base: Dictionary = plan.packed_base
	var g_pack: Dictionary = plan.g_pack
	var g_subs: int = int(plan.g_subs)
	var reqs: Array = plan.reqs
	var a_count: int = int(plan.a_count)

	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("LiveActivity.contest_batch", pack_u)

	var flat: PackedFloat64Array = bridge.LiveComputeContestBatch(
		has_curse, env.homes, env.deaths, env.demon_events, has_curse, env.curse_from, env.curse_until,
		nw_err, GOOD_OWN_ALIBI_OUT, STAY_HOME_ALIBI_OUT,
		fm.face_share, fm.face_ends, fm.face_after_end, fm.innocents_mask, fm.face_idle, fm.card_raw_err, fm.card_meta,
		int(plan.c_count), int(plan.summon_offset), int(packed_base.summon_count), int(packed_base.next_inc_tok),
		packed_base.ints, packed_base.doubles,
		plan.card_rem_mask, plan.card_cur_mask, plan.card_passers,
		bool(g_pack.delayed_demon), g_pack.nights, g_pack.targets,
		plan.alt_queries, plan.out_queries, plan.out_priv_cards
	)

	var alt_len: int = a_count * n * stride
	var guard_len: int = a_count * g_subs * n
	var out_base: int = alt_len + guard_len
	var evil_n: float = float(view.get("evil_count", 1))
	var weights: Array = [maxf(0.0, 1.0 - evil_n / float(n)), maxf(0.0, evil_n - 1.0) / float(n), 1.0 / float(n)]

	var unpack_sub := func(pi: int, r: Array) -> Dictionary:
		var a_idx: int = int(r[0])
		var o_alt_idx: int = int(r[1])
		var o_with_idx: int = int(r[2])
		var ab: int = (a_idx * n + pi) * stride
		var alt: Array = [flat[ab], flat[ab + 1], flat[ab + 2], flat[ab + 3] if has_curse else 0.0]
		var c: float = 1.0
		if not skip_balance:
			var with_c: Array = [float(profiles[pi].good), float(profiles[pi].minion), float(profiles[pi].demon)]
			var alt_c: Array = alt
			if o_alt_idx >= 0:
				var ob_a: int = out_base + (o_alt_idx * n + pi) * stride
				var ob_w: int = out_base + (o_with_idx * n + pi) * stride
				with_c = [flat[ob_w], flat[ob_w + 1], flat[ob_w + 2]]
				alt_c = [flat[ob_a], flat[ob_a + 1], flat[ob_a + 2]]
			c = 0.0
			for ai in range(3):
				c += weights[ai] * (with_c[ai] / alt_c[ai] if alt_c[ai] > 1e-30 else 1.0)
		var out_sub: Dictionary = {"alt": alt, "c": c}
		if g_subs > 0:
			var ga: Array = []
			ga.resize(g_subs)
			var gb: int = alt_len + a_idx * g_subs * n
			for s in range(g_subs):
				ga[s] = flat[gb + s * n + pi]
			out_sub["guard_alt"] = ga
		return out_sub

	var out: Array = []
	for req in reqs:
		var pi: int = int(req.pi)
		var subsets: Array = []
		for r in req.sub_reqs:
			subsets.append(unpack_sub.call(pi, r))
		var conv: Array = []
		for per_r in req.conv_reqs:
			if per_r.is_empty():
				conv.append([])
				continue
			var per: Array = []
			for r in per_r:
				per.append(unpack_sub.call(pi, r))
			conv.append(per)
		out.append({"person": pi, "sighters": req.sighters, "subsets": subsets, "converted": conv})
	return out


## `cards` with the outings they force ("inferred-out" cards), in a new list.
## Who passed on a Night Watch's report, a Confessor's summons or a Monitor's quiet night heard only second-hand
## (RoleConstraints.passed_masks), or [0, 0]: the readings a contest can take away.
static func passers_of(view: Dictionary, c: Dictionary) -> PackedInt32Array:
	if c.has("passed_by") and str(c.get("kind", "")) == "report" and (str(c.get("role", "")) in ["nightwatch", "confessor"] or _monitor_nobody(c)):
		return preload("res://workshop/role_constraints.gd").passed_masks(view, c)
	return PackedInt32Array([0, 0])

## Everyone who passed `c` on, whatever it says, as the kernel takes them (RoleConstraintsKernel.PassersEvil); 0 where it was
## heard from its reader. A list or count mixed whole, and a Monitor's table, say nothing where they're all evil. A dead person's
## says nothing where the Medium who told it is (Michael, Dec 28).
static func packed_passers(view: Dictionary, c: Dictionary) -> int:
	if not c.has("passed_by") and not c.has("relay_source"):
		return 0
	var by: PackedInt32Array = preload("res://workshop/role_constraints.gd").inventors(view, c)
	return by[0] | (by[1] << 16)

## Whether everyone who passed a reading on is among `full` (evil throughout) or is `cursed` and said it while
## turned: then it's their invention, whoever its reader is.
static func made_up_by(passed: PackedInt32Array, full: Array, cursed: int) -> bool:
	if passed[0] == 0:
		return false
	var evil: int = 0
	for t in full:
		evil |= 1 << int(t)
	return preload("res://workshop/role_constraints.gd").passers_evil({"evil": evil, "converted": cursed}, passed)

static func _with_forced(view: Dictionary, cards: Array) -> Array:
	var out: Array = cards.duplicate()
	var mv: Dictionary = _routes_dispatch(view, cards, {}, {}, false)
	for night in mv.nights:
		for person in mv.nights[night].forced_out:
			out.append({"id": "inferred-out:%s:%s" % [person, night], "kind": "sighting", "source": "evidence", "subject": person, "subjects": [person], "block": "", "night": int(night)})
	return out


## The listener's own sightings, and its own Night Watch lists, that disprove a vouch, {"subject:teller": [card ids]}: it saw them out,
## off their own block, on a night the teller says they were home. On their own block they may only
## have been leaving (SourceDoubt.sighting_false_share draws the same line).
static func _disproved_vouches(view: Dictionary, cards: Array) -> Dictionary:
	var me: String = str(view.get("own_home", {}).get("self", ""))
	var out: Dictionary = {}
	if me == "":
		return out
	var home: Dictionary = {}
	for p in view.get("people", []):
		home[str(p.get("id", ""))] = str(p.get("home", ""))
	for v in cards:
		if str(v.get("kind", "")) != "alibi" or v.get("quoted", false):
			continue
		var who: String = str(v.get("subject", ""))
		var teller: String = str(v.get("relay_source", v.get("source", "")))
		if teller == who or teller == me:
			continue
		for c in cards:
			if str(c.get("source", "")) != me or c.get("quoted", false) or c.has("relay_source") or int(c.get("night", -1)) != int(v.get("night", -2)):
				continue
			var saw: Array = []
			var where: String = ""
			if str(c.get("kind", "")) == "sighting":
				saw = c.get("subjects", [c.get("subject", "")])
				where = str(c.get("block", ""))
			elif WatchReports.is_watch(c):
				saw = WatchReports.seen(c)
				where = str(c.data.get("block", ""))
			if who in saw and where != "" and where != str(home.get(who, "")):
				var k: String = "%s:%s" % [who, teller]
				out[k] = out.get(k, []) + [str(c.get("id", ""))]
	return out


## Whether `c` is one person's own word that another stayed in at night, which _answered_walks may take for an answer.
static func _stayed_in(c: Dictionary) -> bool:
	return str(c.get("kind", "")) == "alibi" and not c.get("quoted", false) and not c.get("known_self", false) and not c.has("relay_source") \
		and str(c.get("subject", "")) not in ["", str(c.get("source", ""))]


## When each card was told, for a cache key: [] unless someone says another stayed in, as only then does who spoke first
## count (_answered_walks; review of #1442).
static func told_when(cards: Array) -> Array:
	return cards.map(func(c): return c.get("reported_at")) if cards.any(_stayed_in) else []


## Adds to `into`, {"subject:teller": [card ids]}, what a person had said that puts them out at night, for each teller who
## then says they stayed in on a night the person had told of a walk. Once that night's own account is told, everything they
## had said of walking goes: that account, the claim of a gift that walks, and its other nights' accounts, which claim the same
## gift. Said before the teller's word, or at the same meeting. Not a word a Medium passes on from the dead.
static func _answered_walks(cards: Array, into: Dictionary) -> void:
	for v in cards:
		if not _stayed_in(v):
			continue
		var who: String = str(v.get("subject", ""))
		var teller: String = str(v.get("source", ""))
		var said: int = Chronology.tick(Chronology.statement_time(v))
		var own: Array = cards.filter(func(c): return str(c.get("source", "")) == who and not c.get("quoted", false) and not c.has("relay_source") \
			and Chronology.tick(Chronology.statement_time(c)) <= said and _own_walk(c, who))
		if not own.any(func(c): return str(c.get("kind", "")) != "claim" and int(c.get("night", -1)) == int(v.get("night", -2))):
			continue
		var k: String = "%s:%s" % [who, teller]
		for c in own:
			var id: String = str(c.get("id", ""))
			if not id in into.get(k, []):
				into[k] = into.get(k, []) + [id]


## Whether `c`, `who`'s own word, puts them out at night: a gift that walks, claimed or its night's account, or an outing they owned to.
static func _own_walk(c: Dictionary, who: String) -> bool:
	match str(c.get("kind", "")):
		"claim", "report":
			var role: String = str(c.get("role", ""))
			return _move_role_code(role) != 6 and bool(C.ROLES.get(role, {}).get("night_walk", false))
		"sighting":
			return who in c.get("subjects", [c.get("subject", "")])
	return false


## A Monitor's "no one walked by my house", which the movement model scores for everyone but
## its teller (LiveActivityKernel: the Monitor case; a duty-only copy pins nothing).
static func _monitor_nobody(c: Dictionary) -> bool:
	return c.get("kind", "") == "report" and str(c.get("role", "")) == "monitor" and not c.get("duty_only", false) \
		and c.get("data") is Dictionary and not bool(c.data.get("walked", false))


static func _told_cursed(curse: Dictionary, card: Dictionary) -> bool:
	if curse.is_empty():
		return false
	var time: int = Chronology.tick(Chronology.statement_time(card))
	return time >= int(curse.get("from", 0)) and time < int(curse.get("until", 0))


## The Hexer's side of each demon kill or attack (docs/demon_types_plan.md, step 3): the
## victim's known regular places (work and learned haunts), who were regulars of each that
## day, and each person's chance of having hexed each place that day. The chance comes from
## the presence table (DayPresence), weighted by when a Hexer tends to strike (Tuning HEXER)
## and normalized over the public places they were likely in, since the hex falls where the
## Hexer stands. C#'s HexFactor turns this into a per-world likelihood.
static func hex_kills(view: Dictionary, cards: Array, ids: Array) -> Array:
	var events: Array = view.get("timeline", {}).get("events", []).filter(func(e): return e.get("kind", "") in ["demon_death", "demon_attack"] and int(e.get("at", {}).get("day", 0)) >= 1)
	if events.is_empty():
		return []
	var table: Dictionary = DayPresence.build(view, cards)
	var hx: Dictionary = Tuning.Roles.HEXER
	var q: Array = hx.phase_probs
	var w: Array = [float(q[0]), (1.0 - float(q[0])) * float(q[1]), (1.0 - float(q[0])) * (1.0 - float(q[1])) * maxf(float(q[2]), float(hx.evening_floor))]
	var wsum: float = w[0] + w[1] + w[2]
	var work: Dictionary = {}
	var haunts: Dictionary = {}
	for p in view.get("people", []):
		if str(p.get("work", "")) != "":
			work[p.id] = str(p.work)
	for c in cards:
		if c.get("kind", "") != "context":
			continue
		var subj: String = str(c.get("subject", ""))
		if c.get("context_kind", "") == "work" and str(c.get("data", {}).get("loc", "")) != "":
			work[subj] = str(c.data.loc)
		elif c.get("context_kind", "") == "haunt":
			var known: Array = haunts.get(subj, [])
			for l in c.get("data", {}).get("locs", []):
				if l in DayPresence.PLACES and l not in known:
					known.append(l)
			haunts[subj] = known
	var regular: Dictionary = view.get("regular_haunts", {})
	for subj in regular:
		var known: Array = haunts.get(subj, [])
		for l in regular[subj]:
			if l in DayPresence.PLACES and l not in known:
				known.append(l)
		haunts[subj] = known
	var out: Array = []
	var seen: Dictionary = {}
	for e in events:
		var victim: String = str(e.get("subjects", [""])[0]) if not e.get("subjects", []).is_empty() else ""
		var night: int = int(e.at.day)
		if victim == "" or seen.has("%d:%s" % [night, victim]):
			continue  # (the timeline can carry an event twice)
		seen["%d:%s" % [night, victim]] = true
		var stamp: Dictionary = {"day": night, "phase": "evening"}
		var alive_mask: int = 0
		for i in range(ids.size()):
			if History.observer_alive(view, ids[i], stamp):
				alive_mask |= 1 << i
		var places: Array = []
		if work.has(victim):
			places.append(work[victim])
		for l in haunts.get(victim, []):
			if l not in places:
				places.append(l)
		var reg_masks: Array = []
		var shares: Array = []
		for l in places:
			var mask: int = 0
			for i in range(ids.size()):
				if work.get(ids[i], "") == l or l in haunts.get(ids[i], []):
					mask |= 1 << i
			reg_masks.append(mask)
			var row: Array = []
			for i in range(ids.size()):
				# The Hexer is wary of hexing its own workplace (Tuning HEXER.own_work_penalty),
				# so time spent there counts for less, in the place and in the total.
				var own: String = work.get(ids[i], "")
				var at_l: float = 0.0
				var public_mass: float = 0.0
				for p in range(3):
					# Where a person's ordinary day put them (schedule, known haunts, sightings,
					# the watch record): no assumption that a free person went after the victim
					# (Michael, Nov 30: what a person would reason, not the game's own rates).
					for pl in DayPresence.PLACES:
						var a: float = DayPresence.at(table, ids[i], night, p, pl) * (Tuning.Workshop.HEX_OWN_WORK_WEIGHT if pl == own else 1.0)
						public_mass += w[p] / wsum * a
						if pl == l:
							at_l += w[p] / wsum * a
				row.append(at_l / public_mass if public_mass > 0.0 else 0.0)
			shares.append(row)
		out.append({"night": night, "victim": victim, "places": places, "alive_mask": alive_mask, "reg_masks": reg_masks, "shares": shares})
	return out


## Executions that could be a Scion succession for the Hexer factor: in such a world the
## kills before the execution were the executed demon's hexes, not the successor's, so C#
## scores those against the executed person (HexFactor's succession branch). Mirrors the
## movement splits' gate (_scion_succession_splits_cs) on crowd size, but needs only a hex
## kill before the execution rather than a movement card.
static func hex_successions(view: Dictionary, ids: Array, kills: Array) -> Array:
	var out: Array = []
	var execs: Dictionary = view.get("timeline", {}).get("executions", {})
	if execs.is_empty() or kills.is_empty():
		return out
	var deaths: Dictionary = view.get("timeline", {}).get("deaths", {})
	var ticks: Dictionary = view.get("timeline", {}).get("death_ticks", {})
	for day_str in execs:
		var exec_day: int = int(day_str)
		if not kills.any(func(k): return int(k.night) < exec_day):
			continue
		var alive_before: int = 0
		for p in view.people:
			if ticks.get(p.id, 2147483647) >= exec_day * 4 + 2:
				alive_before += 1
		if alive_before < 5:
			continue
		var alive_mask: int = 0
		for i in range(ids.size()):
			if exec_day < int(deaths.get(ids[i], 2147483647)):
				alive_mask |= 1 << i
		for exec_id in execs[day_str]:
			var idx: int = ids.find(exec_id)
			if idx >= 0:
				out.append({"exec_day": exec_day, "executed_idx": idx, "alive_demon_mask": alive_mask})
	return out

static func _append_scene_packed(n: int, st: Dictionary, meta_ints: PackedInt32Array, meta_doubles: PackedFloat64Array) -> void:
	var two_c: bool = bool(st.get("two_cited", false))
	var cg: Array = st.get("cross_good", [])
	var cm: Array = st.get("cross_minion", [])
	var cc: Array = st.get("cross_converted", [])
	var has_cross: bool = cg.size() == n and cm.size() == n
	var has_cc: bool = has_cross and cc.size() == n
	meta_ints.append(int(st.get("victim_idx", -1)))
	meta_ints.append(int(st.get("scene_trace_count", 1)))
	meta_ints.append(1 if two_c else 0)
	meta_ints.append(1 if has_cross else 0)
	meta_ints.append(1 if has_cc else 0)
	for v in st.get("w1", []):
		meta_doubles.append(float(v))
	if two_c:
		for v in st.get("w2", []):
			meta_doubles.append(float(v))
	if has_cross:
		for v in cg:
			meta_doubles.append(float(v))
		for v in cm:
			meta_doubles.append(float(v))
		if has_cc:
			for v in cc:
				meta_doubles.append(float(v))

## Deferred mid-case clear for the C# movement/case arenas (Bailiff on #1047):
## called only at a compile boundary where no compiled-case or factor handles are live.
static func flush_pending_factor_clear() -> bool:
	if not _factor_clear_pending:
		return false
	_factor_clear_pending = false
	_factor_handles.clear()
	_mru_factor = null
	_mru_handle = -1
	_mru_norm = 0
	_mru_epoch = -1
	var b = SolverBackend._bridge()
	if b != null:
		b.ClearMovementFactors()
	return true


## Lightweight view of a factor for `_ensure_factor_handle`'s key: replaces nested
## `_home_variant` contents with their precomputed `_handle_key` (Lantern) so the parent
## Maniac handle key stays small while still covering every bell, reading, `broken` value,
## end, barred, kind, hunted, misfit, scene, hunter, home, extra_trace, and non-maniac field.
static func _factor_hkey_view(factor: Dictionary):
	if factor.has("_handle_key"):
		return factor._handle_key
	if not factor.has("maniac") and not factor.has("list_mix") and not factor.has("dark_mix"):
		return factor
	var d: Dictionary = factor.duplicate(false)
	if d.has("maniac"):
		var mz: Dictionary = d.maniac.duplicate(false)
		var vkeys: Array = []
		vkeys.resize(mz.variants.size())
		for vi in range(mz.variants.size()):
			var v: Dictionary = mz.variants[vi]
			vkeys[vi] = v._handle_key if v.has("_handle_key") else _factor_hkey_view(v)
		mz["variants"] = vkeys
		d["maniac"] = mz
	if d.has("list_mix"):
		var lm: Dictionary = d.list_mix.duplicate(false)
		lm["next"] = _factor_hkey_view(lm.next)
		lm["alt"] = _factor_hkey_view(lm.alt)
		d["list_mix"] = lm
	if d.has("dark_mix"):
		var dm: Dictionary = d.dark_mix.duplicate(false)
		dm["next"] = _factor_hkey_view(dm.next)
		dm["alt"] = _factor_hkey_view(dm.alt)
		d["dark_mix"] = dm
	return d


## `norm`: the scale the kernel scores this factor on, when it is the broken branch of a
## mixed list or count, or sits under one (0: its own). AttachListMix's SetListNorm writes the
## sound branch's scale into the broken branch's compiled factor and everything under it, so
## a handle is shared only between uses on the same scale. Before Nov 19 the handle was keyed
## by content alone: a broken branch identical to a factor used on its own (a broken
## Lamplighter count says nothing, so its branch is the case's factor without the count)
## rewrote that factor's scale, and whichever mix attached last decided how it scored, so
## beliefs depended on judgement order and the caches changed them (Lantern, Nov 19; Quill's
## seed-900 cache parity). Correctness, not speed.
static func _ensure_factor_handle(factor: Dictionary, norm: int = 0, depth: int = 0) -> int:
	var bridge = SolverBackend._bridge()
	var epoch: int = int(bridge.GetContextEpoch())
	if _mru_epoch == epoch and _mru_factor != null and is_same(_mru_factor, factor) and _mru_norm == norm:
		return _mru_handle
	if _mru_epoch != epoch:
		_factor_handles.clear()
		_mru_factor = null
		_mru_handle = -1
		_mru_norm = 0
		_factor_clear_pending = false
		_mru_epoch = epoch
	var hkey: String = SolverBackend.cache_key([_factor_hkey_view(factor), norm])
	if _factor_handles.has(hkey):
		_mru_factor = factor
		_mru_handle = int(_factor_handles[hkey])
		_mru_norm = norm
		return _mru_handle
	var day_share: float = float(factor.get("day_demon_share", 0.0))
	var mix_key: String = _mix_key(factor)
	var fkey: int = hash([factor.get("profiles", []), factor.get("scene_tables", []), factor.get("monitor_tables", []), factor.get("scion_splits", []), factor.get("contests", []), factor.get("guards", {}), mix_key]) if day_share <= 0.0 \
		else hash([factor.get("profiles", []), factor.get("scene_tables", []), factor.get("monitor_tables", []), factor.get("scion_splits", []), day_share, factor.get("hex_kills", []), factor.get("hex_successions", []), factor.get("contests", []), factor.get("guards", {}), mix_key])
	# Its own scale: what a broken branch under it is normed to (unless an outer mix norms
	# this one, whose scale then reaches everything under it: SetListNorm runs outermost last).
	var own_scale: int = fkey

	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var profs: Array = factor.get("profiles", [])
	var n: int = profs.size()
	var has_conv: bool = n > 0 and profs[0].has("converted")
	var has_unreq: bool = n > 0 and profs[0].has("unrequited")
	var scenes: Array = factor.get("scene_tables", [])
	var splits: Array = factor.get("scion_splits", [])

	var meta_ints := PackedInt32Array([
		n,
		(1 if has_conv else 0) | (2 if has_unreq else 0),
		scenes.size(),
		splits.size(),
	])
	var meta_doubles := PackedFloat64Array([
		Tuning.Setup.TRACE_PASSER_PRIOR_FLOOR,
		Tuning.Setup.TRACE_UNKNOWN_WEIGHT,
	])

	for i in range(n):
		meta_doubles.append(float(profs[i].good))
	for i in range(n):
		meta_doubles.append(float(profs[i].minion))
	for i in range(n):
		meta_doubles.append(float(profs[i].demon))
	if has_conv:
		for i in range(n):
			meta_doubles.append(float(profs[i].converted))
	if has_unreq:
		for i in range(n):
			meta_doubles.append(float(profs[i].unrequited))

	for st in scenes:
		_append_scene_packed(n, st, meta_ints, meta_doubles)

	for sp in splits:
		var pre_sc: Array = sp.get("pre_scenes", [])
		var post_sc: Array = sp.get("post_scenes", [])
		meta_ints.append(int(sp.executed_idx))
		meta_ints.append(int(sp.alive_demon_mask))
		meta_ints.append(pre_sc.size())
		meta_ints.append(post_sc.size())
		for i in range(n):
			meta_doubles.append(float(sp.pre_profiles[i].good))
		for i in range(n):
			meta_doubles.append(float(sp.pre_profiles[i].minion))
		for i in range(n):
			meta_doubles.append(float(sp.pre_profiles[i].demon))
		for i in range(n):
			meta_doubles.append(float(sp.post_profiles[i].good))
		for i in range(n):
			meta_doubles.append(float(sp.post_profiles[i].minion))
		for i in range(n):
			meta_doubles.append(float(sp.post_profiles[i].demon))
		for st in pre_sc:
			_append_scene_packed(n, st, meta_ints, meta_doubles)
		for st in post_sc:
			_append_scene_packed(n, st, meta_ints, meta_doubles)
	if day_share > 0.0:
		# Trailing, so a share of 0 packs exactly as before.
		meta_doubles.append(day_share)
		# Then the Hexer's kills (LiveActivityKernel.HexFactor).
		var hks: Array = factor.get("hex_kills", [])
		meta_ints.append(hks.size())
		meta_doubles.append(float(factor.get("hex_floor", 0.0)))
		for hk in hks:
			meta_ints.append(hk.places.size())
			meta_ints.append(int(hk.alive_mask))
			meta_ints.append(int(hk.get("night", 0)))
			for pi in range(hk.places.size()):
				meta_ints.append(int(hk.reg_masks[pi]))
				for v in hk.shares[pi]:
					meta_doubles.append(float(v))
		# Then the possible successions: [S, (executed, exec day, alive mask) x S].
		var succ: Array = factor.get("hex_successions", [])
		meta_ints.append(succ.size())
		for sc in succ:
			meta_ints.append(int(sc.executed_idx))
			meta_ints.append(int(sc.exec_day))
			meta_ints.append(int(sc.alive_demon_mask))

	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("LiveActivity.register_factor", pack_u)
	var h: int = int(bridge.LiveRegisterMovementFactor(meta_ints, meta_doubles))
	var contests: Array = factor.get("contests", [])
	if not contests.is_empty():
		var c_ints := PackedInt32Array([contests.size()])
		var c_doubles := PackedFloat64Array([float(factor.get("contest_truth", 1.0))])
		for ct in contests:
			c_ints.append(int(ct.person))
			c_ints.append(ct.sighters.size())
			for s in ct.sighters:
				c_ints.append(int(s))
			for sub in ct.subsets:
				for v in sub.alt:
					c_doubles.append(float(v))
				c_doubles.append(float(sub.c))
			for per in ct.get("converted", []):
				c_ints.append(0 if per.is_empty() else 1)
				for sub in per:
					for v in sub.alt:
						c_doubles.append(float(v))
					c_doubles.append(float(sub.c))
		bridge.LiveAttachContests(h, c_ints, c_doubles)
	var guards: Dictionary = factor.get("guards", {})
	if not guards.is_empty():
		var g_ints := PackedInt32Array([guards.items.size()])
		var g_doubles := PackedFloat64Array()
		for item in guards.items:
			g_ints.append(int(item.source))
			g_ints.append(int(item.target))
			g_ints.append(int(item.night))
			g_doubles.append(float(item.r))
		for col in guards.alt:
			for v in col:
				g_doubles.append(float(v))
		for sp in factor.get("scion_splits", []):
			for side in ["pre_guard_alt", "post_guard_alt"]:
				for col in sp.get(side, []):
					for v in col:
						g_doubles.append(float(v))
		# The contested sightings' guarded alternatives, in person order as AttachContests
		# stored them: per subset, then per converted sighter's subsets.
		var by_p: Array = factor.get("contests", []).duplicate()
		by_p.sort_custom(func(x, y): return int(x.person) < int(y.person))
		for ct in by_p:
			for sub in ct.subsets:
				for v in sub.get("guard_alt", []):
					g_doubles.append(float(v))
			for per in ct.get("converted", []):
				for sub in per:
					for v in sub.get("guard_alt", []):
						g_doubles.append(float(v))
		var curse: Dictionary = guards.get("curse", {})
		g_ints.append(1 if curse.get("on", false) else 0)
		g_ints.append(int(curse.get("from", 0)))
		g_ints.append(int(curse.get("until", 0)))
		bridge.LiveAttachGuards(h, g_ints, g_doubles)
	var monitor_tables: Array = factor.get("monitor_tables", [])
	if not monitor_tables.is_empty():
		var m_ints := PackedInt32Array([monitor_tables.size()])
		var m_doubles := PackedFloat64Array()
		for mt in monitor_tables:
			var has_mc: bool = not mt.get("cross_converted", []).is_empty()
			m_ints.append(int(mt.source_idx))
			m_ints.append(int(mt.night))
			m_ints.append(int(mt.role_kind))
			m_ints.append(int(mt.target_good_idx))
			m_ints.append(int(mt.monitor_good_idx))
			m_ints.append(int(mt.town_count))
			m_ints.append(int(mt.minion_count))
			m_ints.append(int(mt.demon_count))
			m_ints.append(int(mt.get("declared_demon_count", mt.demon_count)))
			m_ints.append(int(mt.omen_mask))
			m_ints.append((32 if bool(mt.get("names_maniac", false)) else 0) | (1 if bool(mt.told_cursed) else 0) | (2 if bool(mt.night_cursed) else 0) | (4 if has_mc else 0) | (8 if bool(mt.get("demon_role_matches_actual", true)) else 0) | (16 if bool(mt.get("nobody", false)) else 0))
			m_ints.append(int(mt.get("passers", 0)))
			for cg in mt.claimed_good_idx:
				m_ints.append(int(cg))
			m_doubles.append(float(mt.broken_chance))
			m_doubles.append(float(mt.hearing_weight))
			m_doubles.append(float(mt.marked_evil_chance))
			for v in mt.cross_good:
				m_doubles.append(float(v))
			for v in mt.cross_minion:
				m_doubles.append(float(v))
			for v in mt.cross_demon:
				m_doubles.append(float(v))
			if has_mc:
				for v in mt.cross_converted:
					m_doubles.append(float(v))
		for sp in factor.get("scion_splits", []):
			m_ints.append(int(sp.get("exec_day", 2147483647)))
		bridge.LiveAttachMonitorTables(h, m_ints, m_doubles)
	var mz: Dictionary = factor.get("maniac", {})
	if not mz.is_empty():
		var v_h: Array = mz.variants.map(func(v): return _ensure_factor_handle(v, 0, depth + 1))
		var z_ints := PackedInt32Array([int(mz.kinds), int(mz.barred), mz.bells.size()])
		var z_doubles := PackedFloat64Array([float(mz.extra_trace)])
		for it in mz.bells:
			z_ints.append_array(PackedInt32Array([int(it.night), int(it.source), int(it.relay), 1 if it.cursed else 0, int(it.passers), int(it.omen)]))
			z_doubles.append(float(it.broken))
		z_ints.append_array(PackedInt32Array(mz.ends))
		for b in range(mz.hunter.size()):
			z_ints.append(v_h[mz.hunter[b]] if int(mz.hunter[b]) >= 0 else -1)
			for vi in mz.home[b]:
				z_ints.append(v_h[vi] if int(vi) >= 0 else -1)
		z_ints.append(mz.scenes.size())
		for sc in mz.scenes:
			z_ints.append(int(sc.night))
			z_ints.append(0 if sc.w3.is_empty() else 1)
			z_doubles.append_array(PackedFloat64Array(sc.w3))
		z_ints.append(mz.readings.size())
		for rd in mz.readings:
			z_ints.append_array(PackedInt32Array([1 if rd.is_role else 0, int(rd.source), int(rd.relay), int(rd.passers), int(rd.omen), int(rd.night), int(rd.mask), int(rd.can_hunt),
				(1 if rd.cursed else 0) | (2 if rd.names else 0) | (4 if rd.killer else 0)]))
			z_doubles.append(float(rd.broken))
		z_ints.append_array(PackedInt32Array(mz.hunted))
		z_doubles.append(float(mz.misfit))
		bridge.LiveAttachManiac(h, z_ints, z_doubles)
	var mix: Dictionary = factor.get("list_mix", {})
	if not mix.is_empty():
		# The sound branch keeps this factor's scale; the broken branch takes the sound
		# branch's (SetListNorm), or an outer mix's when this factor is itself normed.
		var next_h: int = _ensure_factor_handle(mix.next, norm, depth + 1)
		var alt_h: int = _ensure_factor_handle(mix.alt, norm if norm != 0 else own_scale, depth + 1)
		if mix.get("count", false):
			bridge.LiveAttachCountMix(h, int(mix.watcher), float(mix.broken), float(mix.get("scale", 1.0)), bool(mix.get("cursed", false)), next_h, alt_h, bool(mix.get("sound_zero", false)), int(mix.get("omen", 0)), int(mix.get("passers", 0)))
		else:
			bridge.LiveAttachListMix(h, int(mix.watcher), float(mix.broken), float(mix.get("scale", 1.0)), bool(mix.get("cursed", false)), next_h, alt_h, int(mix.get("omen", 0)), int(mix.get("passers", 0)))
	var dark: Dictionary = factor.get("dark_mix", {})
	if not dark.is_empty():
		# Both branches on the ordinary night's scale, so not seeing them counts for a hidden Demon by as much as an
		# ordinary night would have shown them.
		var d_next: int = _ensure_factor_handle(dark.next, norm, depth + 1)
		var d_alt: int = _ensure_factor_handle(dark.alt, norm if norm != 0 else own_scale, depth + 1)
		var d_ints := PackedInt32Array([int(dark.heirs), dark.hanged.size()])
		d_ints.append_array(PackedInt32Array(dark.hanged))
		var d_doubles := PackedFloat64Array([float(dark.share), Tuning.Setup.MARKED_CHECK_CHANCE])
		bridge.LiveAttachDarkMix(h, d_next, d_alt, d_ints, d_doubles)
	_factor_handles[hkey] = h
	# Never clear C#'s movement/case arenas mid-compile: earlier factors or presence weights
	# in the same compile loop would become stale (Bailiff on #1047). Defer to compile entry.
	if depth == 0 and _factor_handles.size() >= _factor_handle_cap:
		_factor_clear_pending = true
	_mru_factor = factor
	_mru_handle = h
	_mru_norm = norm
	return h

static func _pack_guard_arrays(env: Dictionary, guard_items: Array) -> Dictionary:
	var g_count: int = guard_items.size()
	var delayed_demon: bool = false
	var g_nights := PackedInt32Array()
	var g_targets := PackedInt32Array()
	if g_count > 0:
		var h: int = 0
		while h + 1 < env.demon_events.size() and int(env.demon_events[h]) > -10 and int(env.demon_events[h]) < 0:
			if int(env.demon_events[h]) == -2 and int(env.demon_events[h + 1]) > 0:
				delayed_demon = true
			h += 2
		g_nights.resize(g_count)
		g_targets.resize(g_count)
		for gi in range(g_count):
			g_nights[gi] = int(guard_items[gi].night)
			g_targets[gi] = int(guard_items[gi].target)
	return {"delayed_demon": delayed_demon, "nights": g_nights, "targets": g_targets}


static func _ensure_card_face_meta(shared_fm: Dictionary, ids: Array, env: Dictionary, cards: Array, nw_err: float) -> Dictionary:
	if not shared_fm.has("face_cfg"):
		var built: Dictionary = _build_card_face_meta(ids, env, cards, nw_err)
		for k in built:
			shared_fm[k] = built[k]
	return shared_fm


static func _build_card_face_meta(ids: Array, env: Dictionary, cards: Array, nw_err: float) -> Dictionary:
	var n: int = ids.size()
	var face_cfg: Dictionary = env.get("face", {})
	var face_share: float = float(face_cfg.get("share", 0.0))
	var face_ends: int = int(face_cfg.get("ends", 2147483647))
	var face_after_end: float = float(face_cfg.get("after_end", 0.0))
	var innocents_mask: int = 0
	var face_idle := PackedInt32Array([-1, -1, -1, -1, -1, -1, -1, -1, -1, -1])
	var id_idx: Dictionary = {}
	for i in range(n):
		id_idx[str(ids[i])] = i
	if face_share > 0.0:
		for inn in face_cfg.get("innocents", []):
			var ii: int = int(id_idx.get(str(inn), -1))
			if ii >= 0:
				innocents_mask |= 1 << ii
		var idle_d: Dictionary = face_cfg.get("idle", {})
		for r_name in idle_d:
			var rc: int = _move_role_code(str(r_name))
			if rc >= 0 and rc < face_idle.size():
				face_idle[rc] = int(idle_d[r_name])
	var c_count: int = cards.size()
	var own_face_nights: Dictionary = {}
	if face_share > 0.0:
		for c in cards:
			if str(c.get("kind", "")) == "own_face" and not bool(c.get("quoted", false)):
				var o_night: int = int(c.get("night", -1))
				var o_si: int = int(id_idx.get(str(c.get("source", "")), -1))
				if o_night >= 0 and o_si >= 0:
					if not own_face_nights.has(o_si):
						own_face_nights[o_si] = {}
					own_face_nights[o_si][o_night] = true
	var card_raw_err := PackedFloat64Array()
	var card_meta := PackedInt32Array()
	card_raw_err.resize(c_count)
	card_meta.resize(c_count)
	for ci in range(c_count):
		var c: Dictionary = cards[ci]
		var ck: String = str(c.get("kind", ""))
		var src: String = str(c.get("source", ""))
		var rel: String = str(c.get("relay_source", "~"))
		var si: int = int(id_idx.get(src, -1))
		var ri: int = int(id_idx.get(rel, -1)) if c.has("relay_source") else -1
		var is_maniac_err_role: bool = ck == "report" and str(c.get("role", "")) in ["sexton", "gravedigger"]
		card_raw_err[ci] = nw_err if is_maniac_err_role else clampf(float(c.get("report_error", nw_err)), nw_err, 0.45)
		var meta: int = 0
		if face_share > 0.0 and ck == "report" and str(c.get("role", "")) == "sexton" and not bool(c.get("quoted", false)):
			meta |= 1
		if face_share > 0.0 and ck == "own_face" and not bool(c.get("quoted", false)):
			meta |= 1
		if not own_face_nights.is_empty() and si >= 0 and not bool(c.get("quoted", false)) and not c.has("relay_source"):
			var c_ng: int = int(c.get("night", -1))
			if own_face_nights.has(si) and own_face_nights[si].has(c_ng):
				if (ck == "sighting" and bool(c.get("admitted", false))) \
						or (ck == "report" and str(c.get("role", "")) in ["lamplighter", "sexton", "nightwatch", "medium", "warden", "confessor"]):
					meta |= 1
		if innocents_mask != 0:
			# Removing an unquoted relay can take away its teller's implicit Medium role (Codex on #1338 / #1344).
			if ri >= 0 and (innocents_mask & (1 << ri)) != 0 and not bool(c.get("quoted", false)):
				meta |= 1
			if si >= 0 and (innocents_mask & (1 << si)) != 0 and (ck in ["report", "claim", "secret_claim"] or c.has("hearing_weight")):
				meta |= 1
			elif ck == "sighting" and si >= 0 and not bool(c.get("quoted", false)):
				for s_id in c.get("subjects", [c.get("subject", "")]):
					var s_ii: int = int(id_idx.get(str(s_id), -1))
					if s_ii >= 0 and (innocents_mask & (1 << s_ii)) != 0:
						meta |= 1
						break
			elif ck == "report" and str(c.get("role", "")) == "confessor" and not bool(c.get("quoted", false)):
				var t_ii: int = int(id_idx.get(str(c.get("data", {}).get("target", "")), -1))
				if t_ii >= 0 and (innocents_mask & (1 << t_ii)) != 0:
					meta |= 1
			elif ck == "secret_claim" and not bool(c.get("quoted", false)):
				var sc_ii: int = int(id_idx.get(str(c.get("subject", c.get("source", ""))), -1))
				if sc_ii >= 0 and (innocents_mask & (1 << sc_ii)) != 0:
					meta |= 1
		if ck in ["report", "claim", "secret_claim"] or c.has("relay_source"):
			meta |= 2
		if (ck == "alibi" or is_night_refusal(c)) and not c.has("out_rate"):
			meta |= 4
		card_meta[ci] = meta
	return {
		"face_cfg": face_cfg,
		"face_share": face_share,
		"face_ends": face_ends,
		"face_after_end": face_after_end,
		"innocents_mask": innocents_mask,
		"face_idle": face_idle,
		"id_idx": id_idx,
		"card_raw_err": card_raw_err,
		"card_meta": card_meta,
	}


static func _scion_succession_splits_cs(view: Dictionary, ids: Array, env: Dictionary, cards: Array, guard_items: Array = [], packed_checked: Dictionary = {}, shared_fm: Dictionary = {}) -> Array:
	var out: Array = []
	# Same test the judge's role universe uses (Solver._scion_on_script / RoleConstraints):
	# empty script_minions means unknown script (allow Scion); otherwise require "scion".
	var minions: Array = view.get("script_minions", [])
	if not (minions.is_empty() or ("scion" in minions)):
		return out
	var execs: Dictionary = view.get("timeline", {}).get("executions", {})
	if execs.is_empty():
		return out
	# Own-face rules run in C# RecomputeFaceFields (Michael, Dec 27);
	# _scion_succession_splits_slow remains as parity test oracle.
	var nights: Array = []
	for c in relevant(cards):
		if c.get("night", -1) >= 0 and c.night not in nights:
			nights.append(c.night)
	if nights.is_empty():
		return out
	var n: int = ids.size()
	var death_ticks: Dictionary = view.get("timeline", {}).get("death_ticks", {})
	var exec_days := PackedInt32Array()
	var day_records: Array = []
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
		var alive_mask: int = 0
		for i in range(n):
			if exec_day < env.deaths[i]:
				alive_mask |= (1 << i)
		var exec_idxs: Array = []
		for exec_id in execs[day_str]:
			var idx: int = ids.find(exec_id)
			if idx >= 0:
				exec_idxs.append(idx)
		if exec_idxs.is_empty():
			continue
		exec_days.append(exec_day)
		day_records.append({"exec_day": exec_day, "alive_mask": alive_mask, "exec_idxs": exec_idxs})
	if day_records.is_empty():
		return out

	var has_traces: bool = not view.get("trace_assessments", []).is_empty()
	if not has_traces:
		for c in cards:
			if not c.get("quoted", false) and c.kind == "trace" and c.get("data", {}).has("family"):
				has_traces = true
				break

	var d_count: int = day_records.size()
	var side_specs: Array = []
	side_specs.resize(d_count * 2)
	var scene_queries := PackedInt32Array()
	var scene_q_idx: Array = []
	scene_q_idx.resize(d_count * 2)
	for di in range(d_count):
		var exec_day: int = int(day_records[di].exec_day)
		for side_off in range(2):
			var s_idx: int = di * 2 + side_off
			if not has_traces:
				side_specs[s_idx] = []
				scene_q_idx[s_idx] = []
				continue
			var is_pre: bool = side_off == 0
			var side_cards: Array = []
			for c in cards:
				var ng: int = int(c.get("night", -1))
				if ng < 0 or (ng < exec_day if is_pre else ng >= exec_day):
					side_cards.append(c)
			var specs: Array = _collect_scene_specs(view, ids, side_cards)
			var q_map: Array = []
			q_map.resize(specs.size())
			for si in range(specs.size()):
				var sp: Dictionary = specs[si]
				if sp.need_crossings:
					q_map[si] = scene_queries.size() / 3
					scene_queries.append(s_idx)
					scene_queries.append(int(sp.night))
					scene_queries.append(int(sp.block_code))
				else:
					q_map[si] = -1
			side_specs[s_idx] = specs
			scene_q_idx[s_idx] = q_map

	var t0: int = Time.get_ticks_usec() if SolverBackend.profiling_enabled else 0
	var curse_dict: Dictionary = view.get("chronology", {}).get("curse", {})
	var nw_err: float = float(Tuning.Workshop.NIGHTWATCH_REPORT_ERROR)
	var fm: Dictionary = _ensure_card_face_meta(shared_fm, ids, env, cards, nw_err)
	var packed_base: Dictionary = packed_checked
	if packed_base.is_empty():
		var role_tok_map: Dictionary = {}
		packed_base = _pack_activity_cards(ids, env.homes, cards, {}, role_tok_map, curse_dict, env.get("summon", []), fm.face_cfg, false)
	var c_count: int = cards.size()
	var card_nights := PackedInt32Array()
	card_nights.resize(c_count)
	for ci in range(c_count):
		card_nights[ci] = int(cards[ci].get("night", -1))
	var g_pack: Dictionary = _pack_guard_arrays(env, guard_items)
	var pack_u: int = (Time.get_ticks_usec() - t0) if SolverBackend.profiling_enabled else 0
	SolverBackend.record_boundary_call("LiveActivity.scion_splits_batch", pack_u)

	var bridge = SolverBackend._bridge()
	var has_curse: bool = env.has_curse
	var flat: PackedFloat64Array = bridge.LiveComputeScionSplitsBatch(
		env.homes, env.deaths, env.demon_events, has_curse, env.curse_from, env.curse_until,
		nw_err, GOOD_OWN_ALIBI_OUT, STAY_HOME_ALIBI_OUT,
		fm.face_share, fm.face_ends, fm.face_after_end, fm.innocents_mask, fm.face_idle, fm.card_raw_err, fm.card_meta, card_nights,
		int(packed_base.base_cards), int(packed_base.summon_count),
		packed_base.ints, packed_base.doubles,
		bool(g_pack.delayed_demon), g_pack.nights, g_pack.targets,
		exec_days, scene_queries
	)

	var s_count: int = d_count * 2
	var g_count: int = guard_items.size()
	var g_subs: int = (1 << g_count) - 1 if g_count > 0 else 0
	var guard_base: int = s_count * n * 3
	var scene_base: int = guard_base + s_count * g_subs * n
	var c_stride: int = 3 if has_curse else 2

	var unpack_side := func(s_idx: int) -> Dictionary:
		var profs: Array = []
		profs.resize(n)
		var pb: int = s_idx * n * 3
		for i in range(n):
			var b: int = pb + i * 3
			profs[i] = {"good": flat[b], "minion": flat[b + 1], "demon": flat[b + 2]}
		var g_alt: Array = []
		if g_subs > 0:
			g_alt.resize(g_subs)
			var g_off: int = guard_base + s_idx * g_subs * n
			for sub in range(g_subs):
				var col: Array = []
				col.resize(n)
				var col_off: int = g_off + sub * n
				for p in range(n):
					col[p] = flat[col_off + p]
				g_alt[sub] = col
		var specs: Array = side_specs[s_idx]
		var q_map: Array = scene_q_idx[s_idx]
		var scenes: Array = []
		scenes.resize(specs.size())
		for si in range(specs.size()):
			var sp: Dictionary = specs[si]
			var qi: int = int(q_map[si])
			var c_good: Array = []
			var c_minion: Array = []
			var c_conv: Array = []
			if qi >= 0:
				c_good.resize(n)
				c_minion.resize(n)
				if has_curse:
					c_conv.resize(n)
				var sb: int = scene_base + qi * n * c_stride
				for i in range(n):
					var cb: int = sb + i * c_stride
					c_good[i] = flat[cb]
					c_minion[i] = flat[cb + 1]
					if has_curse:
						c_conv[i] = flat[cb + 2]
			scenes[si] = {
				"scene": sp.scene,
				"night": sp.night,
				"scene_block": sp.scene_block,
				"victim_idx": sp.victim_idx,
				"scene_trace_count": sp.scene_trace_count,
				"two_cited": sp.two_cited,
				"w1": sp.w1,
				"w2": sp.w2,
				"cross_good": c_good,
				"cross_minion": c_minion,
				"cross_converted": c_conv,
			}
		return {"profiles": profs, "scenes": scenes, "guard_alt": g_alt}

	for di in range(d_count):
		var rec: Dictionary = day_records[di]
		var pre_side: Dictionary = unpack_side.call(di * 2)
		var post_side: Dictionary = unpack_side.call(di * 2 + 1)
		for idx in rec.exec_idxs:
			var split: Dictionary = {
				"exec_day": rec.exec_day,
				"executed_idx": idx,
				"alive_demon_mask": rec.alive_mask,
				"pre_profiles": pre_side.profiles,
				"post_profiles": post_side.profiles,
				"pre_scenes": pre_side.scenes,
				"post_scenes": post_side.scenes,
			}
			if g_subs > 0:
				split["pre_guard_alt"] = pre_side.guard_alt
				split["post_guard_alt"] = post_side.guard_alt
			out.append(split)
	return out


## GDScript reference oracle for Scion succession splits (parity tests only; own_face rules
## run in C# RecomputeFaceFields since Michael, Dec 27).
static func _scion_succession_splits_slow(view: Dictionary, ids: Array, env: Dictionary, cards: Array, guard_items: Array = []) -> Array:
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
	for c in relevant(cards):
		if c.get("night", -1) >= 0 and c.night not in nights:
			nights.append(c.night)
	if nights.is_empty():
		return out
	var bridge = SolverBackend._bridge()
	var n: int = ids.size()
	var curse_dict: Dictionary = view.get("chronology", {}).get("curse", {})
	var side_eval := func(side_cards: Array) -> Dictionary:
		var rmap: Dictionary = {}
		var packed: Dictionary = _pack_activity_cards(ids, env.homes, side_cards, {}, rmap, curse_dict, env.get("summon", []), env.get("face", {}))
		var raw_p: PackedFloat64Array = bridge.LiveAllProfiles(
			false, env.homes, env.deaths, env.demon_events, env.has_curse, env.curse_from, env.curse_until,
			packed.ints, packed.doubles
		)
		var profs: Array = []
		profs.resize(n)
		for i in range(n):
			var b: int = i * 3
			profs[i] = {"good": raw_p[b], "minion": raw_p[b + 1], "demon": raw_p[b + 2]}
		var scenes: Array = _build_scene_tables_cs(view, ids, env, side_cards, packed)
		var g_alt: Array = _guard_alt(guard_items, env, packed, false, 3) if not guard_items.is_empty() else []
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

static func _collect_scene_specs(view: Dictionary, ids: Array, cards: Array) -> Array:
	var out: Array = []
	var n: int = ids.size()
	var compiled_by_scene: Dictionary = {}
	var compiled_order: Array = []
	for ta in view.get("trace_assessments", []):
		if not ta is Dictionary:
			continue
		for cs in ta.get("scenes", []):
			var sc_key: String = str(cs.get("scene", ""))
			if sc_key == "":
				continue
			var sel_id: String = str(cs.get("selected_trace_id", ""))
			if sel_id != "" and not cards.any(func(c): return not c.get("quoted", false) and c.id == sel_id):
				continue
			if not compiled_by_scene.has(sc_key):
				compiled_order.append(sc_key)
			compiled_by_scene[sc_key] = cs
	for sc_key in compiled_order:
		var cs: Dictionary = compiled_by_scene[sc_key]
		var c_night: int = int(cs.get("night", 1))
		var c_block: String = str(cs.get("scene_block", ""))
		var c_victim_idx: int = ids.find(str(cs.get("victim_id", "")))
		var c_two: bool = bool(cs.get("two_cited", false)) and cs.get("w2", []).size() == n
		var c_count: int = maxi(2 if c_two else 1, int(cs.get("scene_trace_count", 1)))
		out.append({
			"scene": sc_key,
			"night": c_night,
			"scene_block": c_block,
			"block_code": _block_code(c_block),
			"victim_idx": c_victim_idx,
			"scene_trace_count": c_count,
			"two_cited": c_two,
			"w1": cs.get("w1", []).duplicate(),
			"w2": cs.get("w2", []).duplicate() if c_two else [],
			"w3": cs.get("w3", []).duplicate() if c_two and cs.get("w3", []).size() == n and Maniac.possible(view) else [],
			"need_crossings": c_two or c_count >= 2,
		})
	var by_scene: Dictionary = {}
	var scene_order: Array = []
	for c in cards:
		if c.get("quoted", false) or c.kind != "trace" or not c.get("data", {}).has("family"):
			continue
		var sc_id: String = str(c.data.get("scene", ""))
		if sc_id == "" or compiled_by_scene.has(sc_id):
			continue
		var slot: int = int(c.data.get("slot", 0))
		if not by_scene.has(sc_id):
			by_scene[sc_id] = {}
			scene_order.append(sc_id)
		if not by_scene[sc_id].has(slot):
			by_scene[sc_id][slot] = c
	for sc_id in scene_order:
		var slot_map: Dictionary = by_scene[sc_id]
		var slots: Array = slot_map.keys()
		slots.sort()
		var t1: Dictionary = slot_map[slots[0]]
		var two_cited: bool = slots.size() >= 2
		var t2: Dictionary = slot_map[slots[1]] if two_cited else {}
		var night: int = int(t1.get("night", 1))
		var scene_block: String = str(t1.data.get("scene_block", ""))
		var victim_idx: int = ids.find(str(t1.data.get("victim", "")))
		var scene_trace_count: int = maxi(slots.size(), int(t1.data.get("scene_trace_count", 1)))
		var w1: Array = []
		var w2: Array = []
		for p in view.people:
			w1.append(evaluate_trace_for_person(view, cards, t1, p.id).weight)
			if two_cited:
				w2.append(evaluate_trace_for_person(view, cards, t2, p.id).weight)
		var w3: Array = []
		if slots.size() >= 3 and Maniac.possible(view):   # a passer's beside the Maniac's two (Michael, Dec 24)
			for p in view.people:
				w3.append(evaluate_trace_for_person(view, cards, slot_map[slots[2]], p.id).weight)
		out.append({
			"w3": w3,
			"scene": sc_id,
			"night": night,
			"scene_block": scene_block,
			"block_code": _block_code(scene_block),
			"victim_idx": victim_idx,
			"scene_trace_count": scene_trace_count,
			"two_cited": two_cited,
			"w1": w1,
			"w2": w2,
			"need_crossings": two_cited or scene_trace_count >= 2,
		})
	return out

## Canonical per-person inputs read by LiveActivityKernel.BuildProfileWeights, independent of
## local roleTok numbering (Pass 1 per-night crossing cache, Dec 31).
static func _profile_weights_sig_packed(n_people: int, packed_cards: Dictionary) -> Array:
	var ints: PackedInt32Array = packed_cards.ints
	var dbls: PackedFloat64Array = packed_cards.doubles
	var card_count: int = ints.size() / _CARD_STRIDE
	var out: Array = []
	out.resize(n_people)
	for p in range(n_people):
		var role_code: int = 0
		var role_tok: int = 0
		var gift: bool = false
		for c in range(card_count):
			var off: int = c * _CARD_STRIDE
			var flags: int = ints[off + 1]
			if (flags & 4) != 0 and (flags & 1) == 0 and ints[off + 12] == p:
				role_code = 5
				role_tok = -5
				gift = true
				break
			var kind: int = ints[off]
			if (flags & 1) == 0 and (flags & 2) == 0 and ints[off + 2] == p and (kind == 7 or kind == 8):
				role_code = ints[off + 7]
				role_tok = ints[off + 8]
				gift = (flags & 512) != 0
				break
		var has_hw: bool = false
		var hearing: float = 0.0
		if role_code != 0:
			for c in range(card_count):
				var off: int = c * _CARD_STRIDE
				if (ints[off + 1] & 8) != 0 and (ints[off + 2] == p or ((ints[off + 1] & 4) != 0 and (ints[off + 1] & 1) == 0 and ints[off + 12] == p)):
					has_hw = true
					break
			if has_hw:
				var passed_on: float = 0.0
				var claimed: bool = false
				for c in range(card_count):
					var off: int = c * _CARD_STRIDE
					var flags: int = ints[off + 1]
					var kind: int = ints[off]
					if role_code == 5 and (flags & 4) != 0 and (flags & 1) == 0 and ints[off + 12] == p:
						passed_on = maxf(passed_on, dbls[c * 2])   # LiveActivityKernel.RoleHearing
					if (flags & 1) == 0 and (flags & 2) == 0 and ints[off + 2] == p and (kind == 7 or kind == 8):
						var same_role: bool = (ints[off + 7] == 5) if role_tok == -5 else (ints[off + 8] == role_tok)
						if same_role:
							claimed = true
							var hw: float = dbls[c * 2]
							if hw > hearing:
								hearing = hw
				if not claimed:
					hearing = passed_on
		out[p] = [role_code, gift, has_hw, hearing]
	return out

## Canonical signature of every packed card that ComputeMonitorCrossings or ComputeSceneCrossings
## can read for `night`. Replaces global incTok with a per-night first-seen index and zeroes local
## roleTok so unrelated nights' card shifts never bust the cache.
static func _night_crossing_cards_sig(packed_cards: Dictionary, night: int) -> Array:
	var ints: PackedInt32Array = packed_cards.ints
	var dbls: PackedFloat64Array = packed_cards.doubles
	var card_count: int = ints.size() / _CARD_STRIDE
	var inc_norm: Dictionary = {}
	var next_inc: int = 0
	var out: Array = []
	for c in range(card_count):
		var off: int = c * _CARD_STRIDE
		var kind: int = ints[off]
		var flags: int = ints[off + 1]
		var rc: int = ints[off + 7]
		var c_night: int = ints[off + 9]
		var relevant_night: bool = (kind == 1 or kind == 4 or kind == 5 or kind == 11 or (kind == 7 and ((rc >= 1 and rc <= 5) or rc == 7 or rc == 9))) \
			and c_night == night and ((flags & 1) == 0 or kind == 5)
		var is_claim_walk: bool = (kind == 9 and (flags & 1) == 0 and (flags & 32768) != 0 and night >= ints[off + 18] and night <= ints[off + 19])
		var is_sexton_toll: bool = (kind == 7 and (flags & 1) == 0 and rc == 8 and ints[off + 17] == night)
		var is_summon: bool = (kind == 10)
		var is_own_face: bool = (kind == 12 and (flags & 1) == 0 and c_night == night)
		if not (relevant_night or is_claim_walk or is_sexton_toll or is_summon or is_own_face):
			continue
		var norm_inc: int = -1
		if relevant_night:
			var raw_inc: int = ints[off + 15]
			if not inc_norm.has(raw_inc):
				inc_norm[raw_inc] = next_inc
				next_inc += 1
			norm_inc = int(inc_norm[raw_inc])
		out.append([
			kind, flags, ints[off + 2], ints[off + 3], ints[off + 4], ints[off + 5], ints[off + 6],
			rc, c_night, ints[off + 10], ints[off + 11], ints[off + 12], ints[off + 13], ints[off + 14],
			norm_inc, ints[off + 16], ints[off + 17], ints[off + 18], ints[off + 19],
			dbls[c * 2], dbls[c * 2 + 1],
		])
	return out

static func _build_scene_tables_cs(view: Dictionary, ids: Array, env: Dictionary, cards: Array, packed_cards: Dictionary) -> Array:
	var out: Array = []
	var has_curse: bool = env.has_curse
	var n: int = ids.size()
	var c_stride: int = 3 if has_curse else 2
	var bridge = SolverBackend._bridge()
	var pw_sig: Array = []
	var pw_sig_ready: bool = false
	var night_sigs: Dictionary = {}
	for sp in _collect_scene_specs(view, ids, cards):
		var c_good: Array = []
		var c_minion: Array = []
		var c_conv: Array = []
		if sp.need_crossings:
			if not pw_sig_ready:
				pw_sig_ready = true
				pw_sig = _profile_weights_sig_packed(n, packed_cards)
			var sn: int = int(sp.night)
			if not night_sigs.has(sn):
				night_sigs[sn] = _night_crossing_cards_sig(packed_cards, sn)
			var skey: String = SolverBackend.cache_key([
				sn, int(sp.block_code), has_curse, env.homes, env.deaths, env.demon_events,
				int(env.curse_from) if has_curse else 0, int(env.curse_until) if has_curse else 0,
				pw_sig, night_sigs[sn],
			])
			if _scene_crossing_cache.has(skey):
				_per_night_stats["scene_hits"] = int(_per_night_stats["scene_hits"]) + 1
				var s_hit: Dictionary = _scene_crossing_cache[skey]
				SolverBackend.lru_touch(_scene_crossing_cache, skey, s_hit)
				c_good = s_hit.good
				c_minion = s_hit.minion
				c_conv = s_hit.converted
			else:
				_per_night_stats["scene_misses"] = int(_per_night_stats["scene_misses"]) + 1
				SolverBackend.record_boundary_call("LiveActivity.scene_crossings", 0)
				var raw_c: PackedFloat64Array = bridge.LiveSceneCrossings(
					sp.night, sp.block_code, has_curse, env.homes, env.deaths, env.demon_events,
					has_curse, env.curse_from, env.curse_until, packed_cards.ints, packed_cards.doubles
				)
				c_good.resize(n)
				c_minion.resize(n)
				if has_curse:
					c_conv.resize(n)
				for i in range(n):
					var b: int = i * c_stride
					c_good[i] = raw_c[b]
					c_minion[i] = raw_c[b + 1]
					if has_curse:
						c_conv[i] = raw_c[b + 2]
				if _scene_crossing_cache.size() >= 8192:
					SolverBackend.evict_half(_scene_crossing_cache)
				_scene_crossing_cache[skey] = {"good": c_good, "minion": c_minion, "converted": c_conv}
		out.append({
			"scene": sp.scene,
			"night": sp.night,
			"scene_block": sp.scene_block,
			"victim_idx": sp.victim_idx,
			"scene_trace_count": sp.scene_trace_count,
			"two_cited": sp.two_cited,
			"w1": sp.w1,
			"w2": sp.w2,
			"cross_good": c_good,
			"cross_minion": c_minion,
			"cross_converted": c_conv,
		})
	return out


## Builds Monitor `walked == true` role-crossing tables for each active, unquoted Monitor report
## with `walked == true` and a named role. Crossings are cached per `(night, block)` so multiple
## reports on the same block/night reuse one C# crossing pass.
static func _build_monitor_tables_cs(view: Dictionary, ids: Array, env: Dictionary, cards: Array, packed_cards: Dictionary) -> Array:
	var n: int = ids.size()
	if n <= 1:
		return []
	var mon_cards: Array = []
	for c in cards:
		if c.get("quoted", false) or c.get("duty_only", false):
			continue
		if str(c.get("kind", "")) != "report" or str(c.get("role", "")) != "monitor":
			continue
		var data: Dictionary = c.get("data", {})
		# "No one walked" too (A8, Michael, Dec 7): its honest branch is weighed against what an
		# evil or broken Monitor says, as "someone walked" is (#663).
		var walked: bool = bool(data.get("walked", false))
		var blk: String = str(data.get("block", ""))
		var named_role: String = str(data.get("role", ""))
		var night: int = int(c.get("night", -1))
		var src_idx: int = ids.find(str(c.get("source", "")))
		if blk == "" or (walked and named_role == "") or night < 0 or src_idx < 0 or _block_code(blk) < 0:
			continue
		mon_cards.append(c)
	if mon_cards.is_empty():
		return []

	var town_roles: Array = view.get("script_town", [])
	if town_roles.is_empty():
		town_roles = C.GOOD_ROLES
	var minion_roles: Array = view.get("script_minions", [])
	if minion_roles.is_empty():
		minion_roles = C.MINION_ROLES
	var demon_roles: Array = view.get("script_demons", [])
	if demon_roles.is_empty():
		demon_roles = ["demon"]
	# Match demon declaration by type ("walker" / "hexer") rather than role ID, and keep
	# `demon_roles` as the full script pool for broken readings and Marked misregistrations
	# (Codex on #663).
	var declared_demon: String = declared_demon_type
	if declared_demon == "":
		declared_demon = str(view.get("declared_demon_type", ""))
	var actual_demon_roles: Array = demon_roles
	if declared_demon in ["walker", "hexer"]:
		var matched_d: Array = demon_roles.filter(func(d): return ("hexer" if C.is_day_demon(str(d)) else "walker") == declared_demon)
		if not matched_d.is_empty():
			actual_demon_roles = matched_d
	if view.has("demon_pool"):
		# One branch's Demon (_factors_cs): what a sound Monitor can have met. A broken one still names anyone on the script.
		actual_demon_roles = actual_demon_roles.filter(func(d): return d in view.demon_pool)
	var mon_good_idx: int = town_roles.find("monitor")

	var claimed_good: Array = []
	claimed_good.resize(n)
	for i in range(n):
		var r_i: String = role_of(cards, ids[i])
		claimed_good[i] = town_roles.find(r_i) if r_i != "" else -1

	var has_curse: bool = env.has_curse
	var curse: Dictionary = view.get("chronology", {}).get("curse", {})
	var c_stride: int = 4 if has_curse else 3
	var bridge = SolverBackend._bridge()
	var crossing_cache: Dictionary = {}
	var pw_sig: Array = _profile_weights_sig_packed(n, packed_cards)
	var night_sigs: Dictionary = {}
	var rc_script = preload("res://workshop/role_constraints.gd")
	var out: Array = []
	for c in mon_cards:
		var data: Dictionary = c.get("data", {})
		var blk: String = str(data.get("block", ""))
		var named_role: String = str(data.get("role", ""))
		var night: int = int(c.get("night", -1))
		var src_idx: int = ids.find(str(c.get("source", "")))

		# A "no one walked" report is weighed by crossings that leave it out, or it would vouch for
		# itself (Codex on #829); "someone walked" never constrains the crossings, so it shares.
		var excl: int = -1 if bool(data.get("walked", false)) else src_idx
		var ckey: String = "%d:%s:%d" % [night, blk, excl]
		if not crossing_cache.has(ckey):
			if not night_sigs.has(night):
				night_sigs[night] = _night_crossing_cards_sig(packed_cards, night)
			var blk_code: int = _block_code(blk)
			var mkey: String = SolverBackend.cache_key([
				night, blk_code, excl, has_curse, env.homes, env.deaths, env.demon_events,
				int(env.curse_from) if has_curse else 0, int(env.curse_until) if has_curse else 0,
				pw_sig, night_sigs[night],
			])
			if _monitor_crossing_cache.has(mkey):
				_per_night_stats["mon_hits"] = int(_per_night_stats["mon_hits"]) + 1
				var m_hit: Dictionary = _monitor_crossing_cache[mkey]
				SolverBackend.lru_touch(_monitor_crossing_cache, mkey, m_hit)
				crossing_cache[ckey] = m_hit
			else:
				_per_night_stats["mon_misses"] = int(_per_night_stats["mon_misses"]) + 1
				SolverBackend.record_boundary_call("LiveActivity.monitor_crossings", 0)
				var raw_m: PackedFloat64Array = bridge.LiveMonitorCrossings(
					night, blk_code, has_curse, env.homes, env.deaths, env.demon_events,
					has_curse, env.curse_from, env.curse_until, packed_cards.ints, packed_cards.doubles, excl
				)
				var cg_arr: Array = []
				var cm_arr: Array = []
				var cd_arr: Array = []
				var cc_arr: Array = []
				cg_arr.resize(n)
				cm_arr.resize(n)
				cd_arr.resize(n)
				if has_curse:
					cc_arr.resize(n)
				for i in range(n):
					var b: int = i * c_stride
					cg_arr[i] = raw_m[b]
					cm_arr[i] = raw_m[b + 1]
					cd_arr[i] = raw_m[b + 2]
					if has_curse:
						cc_arr[i] = raw_m[b + 3]
				var m_val: Dictionary = {"good": cg_arr, "minion": cm_arr, "demon": cd_arr, "converted": cc_arr}
				if _monitor_crossing_cache.size() >= 8192:
					SolverBackend.evict_half(_monitor_crossing_cache)
				_monitor_crossing_cache[mkey] = m_val
				crossing_cache[ckey] = m_val
		var cross: Dictionary = crossing_cache[ckey]

		var role_kind: int = -1
		var target_good_idx: int = -1
		var t_idx: int = town_roles.find(named_role)
		if t_idx >= 0:
			role_kind = 0
			target_good_idx = t_idx
		elif named_role in minion_roles:
			role_kind = 1
		elif named_role in demon_roles:
			role_kind = 2

		var guard: float = Tuning.Workshop.NIGHTWATCH_REPORT_ERROR
		var b_chance: float = clampf(maxf(float(c.get("broken_chance", 0.0)), float(c.get("report_error", guard))), guard, 0.45)
		var hw: float = clampf(float(c.get("hearing_weight", 1.0)), 0.0, 1.0)
		var night_tick: int = night * 4 + 3
		var night_cursed: bool = has_curse and night_tick >= env.curse_from and night_tick < env.curse_until
		out.append({
			"source_idx": src_idx,
			"night": night,
			"role_kind": role_kind,
			"names_maniac": named_role == "maniac",
			"target_good_idx": target_good_idx,
			"monitor_good_idx": mon_good_idx,
			"town_count": town_roles.size(),
			"minion_count": minion_roles.size(),
			"demon_count": demon_roles.size(),
			"declared_demon_count": actual_demon_roles.size(),
			"demon_role_matches_actual": role_kind == 2 and (named_role in actual_demon_roles),
			"omen_mask": rc_script.omen_mask(ids, c),
			"told_cursed": _told_cursed(curse, c),
			"passers": packed_passers(view, c),
			"night_cursed": night_cursed,
			"nobody": not bool(data.get("walked", false)),
			"broken_chance": b_chance,
			"hearing_weight": hw,
			"marked_evil_chance": Tuning.Setup.MARKED_CHECK_CHANCE,
			"claimed_good_idx": claimed_good.duplicate(),
			"cross_good": cross.good,
			"cross_minion": cross.minion,
			"cross_demon": cross.demon,
			"cross_converted": cross.converted,
		})
	return out
