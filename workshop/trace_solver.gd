## Pure combinatorics & pigeonhole trace-chain solver over player-known receipts.
## Never reads hidden NPC roles, alignments, or undiscovered haunts: inspects only
## `WorkshopCanvas.view(g)` (`view.people`, `view.cards`, `view.profile_facets`, `view.timeline`).
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const Solver = preload("res://workshop/solver.gd")

static var _compiled_cache: Dictionary = {}

## What the player has lit: {night: trace id}, one killer's trace a night. With the Maniac on the script (docs/design/maniac_traces.md;
## Michael, Dec 24) a night may hold two, {night: [id, id]}: both one killer's, so the Maniac's, where one lit trace is the Demon's.
## MARK: the hanged person the player says was the Maniac. It travels with the choice, so a card, a filed case and the panel all keep it.
const MARK := "maniac"
## The most traces a scene can hold, the Maniac's pair and a passer's.
const MAX_ROWS := 3


## Whether the Maniac could be hunting here: only then can a night have two lit traces.
static func maniac_on(view: Dictionary) -> bool:
	return "maniac" in view.get("script_minions", [])


## The traces lit for `night`, in the order they were lit.
static func lit(selection: Dictionary, night: int) -> Array:
	var v = selection.get(night, selection.get(str(night), ""))
	return v.map(func(x): return str(x)) if v is Array else ([str(v)] if str(v) != "" else [])


## `selection` after a click on trace `id` of `night`. A lit trace goes out. Otherwise it lights, in place of the one lit there,
## or on a Maniac script beside it: a third puts out the first.
static func toggled(selection: Dictionary, night: int, id: String, maniac: bool) -> Dictionary:
	var out: Dictionary = selection.duplicate(true)
	var on: Array = lit(selection, night)
	if id in on:
		on.erase(id)
	else:
		on = (on + [id]).slice(-2) if maniac else [id]
	out.erase(str(night))
	if on.is_empty():
		out.erase(night)
	else:
		out[night] = on[0] if on.size() == 1 else on
	return out


## `selection` with `person` marked as having been the Maniac, or no longer if they were. Only one can be.
static func marked(selection: Dictionary, person: String) -> Dictionary:
	var out: Dictionary = selection.duplicate(true)
	if str(selection.get(MARK, "")) == person:
		out.erase(MARK)
	else:
		out[MARK] = person
	return out


## Build the N-column by (1 or 2)-row murder-night trace matrix and Scion execution dividers.
static func build_matrix(view: Dictionary) -> Dictionary:
	var by_night: Dictionary = {}
	for card in view.get("cards", []):
		if card.get("kind", "") != "trace" or card.get("quoted", false):
			continue
		var d: Dictionary = card.get("data", {})
		if str(d.get("family", "")) != "locations":
			continue
		var night: int = int(card.get("night", card.get("observed_at", {}).get("day", -1)))
		if night < 1:
			continue
		var locs: Array = d.get("locs", []).duplicate()
		if locs.is_empty():
			continue
		if not by_night.has(night):
			by_night[night] = []
		var loc_names: Array = locs.map(func(l): return C.LOCATIONS.get(l, {}).get("name", str(l)))
		var short_names: Array = locs.map(func(l): return _short_loc_name(str(l)))
		by_night[night].append({
			"id": str(card.id),
			"night": night,
			"slot": int(d.get("slot", by_night[night].size())),
			"scene": str(d.get("scene", "")),
			"scene_block": str(d.get("scene_block", card.get("block", ""))),
			"victim_id": str(d.get("victim", "")),
			"victim_name": Solver.person_name(view, str(d.get("victim", ""))) if str(d.get("victim", "")) != "" else "",
			"subtype": str(d.get("subtype", "scent" if locs.size() >= 3 else "token")),
			"item_label": str(d.get("item_label", "")),
			"locs": locs,
			"loc_names": loc_names,
			"short_locs": short_names,
			"scene_trace_count": maxi(1, int(d.get("scene_trace_count", 1))),
			"text": str(card.get("text", "")),
		})
	var nights: Array = by_night.keys()
	nights.sort()
	var columns: Array = []
	var max_rows: int = 1
	for night in nights:
		var rows: Array = by_night[night]
		rows.sort_custom(func(a, b): return int(a.slot) < int(b.slot) if int(a.slot) != int(b.slot) else str(a.id) < str(b.id))
		max_rows = maxi(max_rows, mini(rows.size(), MAX_ROWS))
		var first: Dictionary = rows[0]
		columns.append({
			"night": int(night),
			"scene": first.scene,
			"scene_block": first.scene_block,
			"victim_id": first.victim_id,
			"victim_name": first.victim_name,
			"rows": rows.slice(0, MAX_ROWS),
		})
	var maniac: bool = maniac_on(view)
	if maniac:
		# On a night the bell held, the Demon hunted: the night's heading says a toll was claimed for it.
		var tolled: Array = view.get("cards", []).filter(func(c): return str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "sexton" and not c.get("quoted", false)) \
			.map(func(c): return int(c.get("data", {}).get("night", -1)))
		for col in columns:
			col["bell_claimed"] = int(col.night) in tolled
	# The two never share a script (ScriptDef.JINXES), so a hanging is one kind of handover or the other.
	var scion_dividers: Array = [] if maniac else _compute_scion_dividers(view, nights)
	return {
		"maniac_script": maniac,
		"hanging_dividers": _hanging_dividers(view, nights) if maniac else [],
		"columns": columns,
		"nights": nights,
		"max_rows": max_rows,
		"scion_dividers": scion_dividers,
	}


static func _short_loc_name(loc_id: String) -> String:
	var titles = {
		"bakery": "Bakery",
		"chapel": "Chapel",
		"graveyard": "Graveyard",
		"mill": "Mill",
		"smithy": "Smithy",
		"tavern": "Tavern",
		"well": "Well",
		"wharf": "Wharf",
	}
	return titles.get(loc_id, C.LOCATIONS.get(loc_id, {}).get("name", loc_id.capitalize()))


## Detect public executions where >= 5 townsfolk were alive beforehand (so a Scion could
## promote before that evening's Night `exec_day` kill).
static func _compute_scion_dividers(view: Dictionary, nights: Array) -> Array:
	var events: Array = view.get("timeline", {}).get("events", [])
	if events.is_empty():
		return []
	# In World._scion_rises, `alive_before` counts living NPCs right before execution (`>= 5`).
	# Counted by time, not by list order: the view lists the town's deaths (every night's)
	# before the board's execution cards, so a running count took later nights' deaths off
	# the hanging's town and hid the divider (Michael, Dec 6). A hanging on day D is tick
	# D*4+2; a Demon death on night N is N*4+3 (workshop/live_history.gd).
	var npc_total: int = view.get("people", []).size()
	var death_ticks: Dictionary = view.get("timeline", {}).get("death_ticks", {})
	if death_ticks.is_empty():
		death_ticks = load("res://workshop/live_history.gd").from_events(events).death_ticks
	var potential_handoffs: Array = []
	for ev in events:
		var ev_day: int = int(ev.get("at", {}).get("day", -1))
		if str(ev.get("kind", "")) != "execution" or ev_day < 1:
			continue
		var subjs: Array = ev.get("subjects", [])
		var who: String = str(subjs[0]) if not subjs.is_empty() else ""
		var tick: int = ev_day * 4 + 2
		var dead_before: int = 0
		for p in death_ticks:
			if int(death_ticks[p]) < tick:
				dead_before += 1
		var alive_before: int = npc_total - dead_before
		if alive_before >= 5 and who != "" and not potential_handoffs.any(func(h): return h.exec_day == ev_day and h.executed_id == who):
			potential_handoffs.append({
				"exec_day": ev_day,
				"executed_id": who,
				"executed_name": Solver.person_name(view, who),
				"alive_before": alive_before,
			})
	var dividers: Array = []
	for i in range(nights.size() - 1):
		var n_left: int = int(nights[i])
		var n_right: int = int(nights[i + 1])
		for h in potential_handoffs:
			# Execution on Day D Evening falls between Night (D - 1) and Night D (`n_left < D <= n_right`).
			if n_left < int(h.exec_day) and int(h.exec_day) <= n_right:
				dividers.append({
					"after_night": n_left,
					"before_night": n_right,
					"exec_day": int(h.exec_day),
					"executed_id": h.executed_id,
					"executed_name": h.executed_name,
				})
	return dividers


## Every hanging, for a Maniac script's dividers: after it the Demon hunts, however many are left alive, if that was the Maniac. One is
## there before any later scene is found. `after_night`: the last scene before it, 0 for none.
static func _hanging_dividers(view: Dictionary, nights: Array) -> Array:
	var out: Array = []
	for ev in view.get("timeline", {}).get("events", []):
		var day: int = int(ev.get("at", {}).get("day", -1))
		if str(ev.get("kind", "")) != "execution" or day < 1:
			continue
		for who in ev.get("subjects", []):
			if out.any(func(h): return h.executed_id == str(who)):
				continue
			var before: Array = nights.filter(func(n): return int(n) < day)
			out.append({"exec_day": day, "executed_id": str(who), "executed_name": Solver.person_name(view, str(who)),
				"after_night": int(before.max()) if not before.is_empty() else 0})
	out.sort_custom(func(a, b): return a.exec_day < b.exec_day)
	return out


## Extract discovered work + haunt locations for every townsperson strictly from `view.cards`.
static func discovered_profiles(view: Dictionary) -> Dictionary:
	var profiles: Dictionary = {}
	for p in view.get("people", []):
		var pid: String = str(p.get("id", ""))
		profiles[pid] = {
			"id": pid,
			"name": str(p.get("name", pid)),
			"alive": bool(p.get("alive", true)),
			"work_loc": "",
			"known_haunts": [],
			"known_locs": [],
			"known_count": 0,
			"unknown_slots": 3,
			"full_profile": false,
		}
	for c in view.get("cards", []):
		if c.get("quoted", false) or c.get("kind", "") != "context":
			continue
		var pid: String = str(c.get("subject", ""))
		if not profiles.has(pid):
			continue
		var entry: Dictionary = profiles[pid]
		var ctx: String = str(c.get("context_kind", ""))
		if ctx == "work":
			var wloc: String = str(c.get("data", {}).get("loc", ""))
			if wloc != "":
				entry.work_loc = wloc
		elif ctx == "haunt":
			for hl in c.get("data", {}).get("locs", [c.get("data", {}).get("loc", "")]):
				var hstr: String = str(hl)
				if hstr != "" and hstr not in entry.known_haunts and entry.known_haunts.size() < 2:
					entry.known_haunts.append(hstr)
	# The haunts the listener knows as a regular (view.regular_haunts) count as discovered.
	var regular: Dictionary = view.get("regular_haunts", {})
	for pid in regular:
		if not profiles.has(pid):
			continue
		for hl in regular[pid]:
			if hl not in profiles[pid].known_haunts and profiles[pid].known_haunts.size() < 2:
				profiles[pid].known_haunts.append(str(hl))
	for pid in profiles:
		var entry: Dictionary = profiles[pid]
		var klocs: Array = []
		if entry.work_loc != "":
			klocs.append(entry.work_loc)
		for hl in entry.known_haunts:
			if hl not in klocs:
				klocs.append(hl)
		var kcount: int = (1 if entry.work_loc != "" else 0) + mini(entry.known_haunts.size(), 2)
		entry.known_locs = klocs
		entry.known_count = kcount
		entry.unknown_slots = maxi(0, 3 - kcount)
		entry.full_profile = (kcount >= 3)
	return profiles


static func _death_records(view: Dictionary) -> Dictionary:
	var murdered: Dictionary = {}
	var executed: Dictionary = {}
	for ev in view.get("timeline", {}).get("events", []):
		var kind: String = str(ev.get("kind", ""))
		var d: int = int(ev.get("at", {}).get("day", -1))
		if kind == "demon_death":
			for s in ev.get("subjects", []):
				murdered[str(s)] = d
		elif kind == "martyr":
			var by_who: String = str(ev.get("by", ""))
			if by_who != "":
				murdered[by_who] = d
		elif kind == "execution":
			for s2 in ev.get("subjects", []):
				executed[str(s2)] = d
	return {"murdered": murdered, "executed": executed}


## Exact hitting-set check: given `unknown_slots` in {0, 1, 2} and a list of unmet trace
## location sets, determine whether a subset of size <= `unknown_slots` outside `known_locs`
## can intersect every unmet trace, and return candidate bridge locations.
static func _hitting_set_check(known_locs: Array, unknown_slots: int, unmet_traces: Array) -> Dictionary:
	if unmet_traces.is_empty():
		return {"possible": true, "bridge_locs": []}
	if unknown_slots <= 0:
		return {"possible": false, "bridge_locs": []}
	var pool: Array = []
	for loc_id in C.LOCATIONS.keys():
		if loc_id not in known_locs:
			pool.append(loc_id)
	# First check if a single unknown haunt can satisfy all unmet traces at once.
	var single_hits: Array = []
	for cand in pool:
		if unmet_traces.all(func(tr): return cand in tr.locs):
			single_hits.append(cand)
	if not single_hits.is_empty():
		return {"possible": true, "bridge_locs": single_hits}
	if unknown_slots == 1:
		return {"possible": false, "bridge_locs": []}
	# unknown_slots >= 2: check whether any pair (cand_a, cand_b) covers all unmet traces.
	var pair_locs: Dictionary = {}
	for i in range(pool.size()):
		for j in range(i + 1, pool.size()):
			var a: String = pool[i]
			var b: String = pool[j]
			if unmet_traces.all(func(tr): return (a in tr.locs) or (b in tr.locs)):
				pair_locs[a] = true
				pair_locs[b] = true
	var bridges: Array = pair_locs.keys()
	bridges.sort()
	return {"possible": not bridges.is_empty(), "bridge_locs": bridges}


## Normalize `selected_by_night` (see MARK) against `matrix` so stale/missing IDs drop out.
static func normalize_selection(matrix: Dictionary, selected_by_night: Dictionary) -> Dictionary:
	var clean: Dictionary = {}
	for col in matrix.get("columns", []):
		var on: Array = lit(selected_by_night, int(col.night)).filter(func(id): return col.rows.any(func(r): return str(r.id) == id))
		on = on.slice(0, 2 if matrix.get("maniac_script", false) else 1)
		if not on.is_empty():
			clean[int(col.night)] = on[0] if on.size() == 1 else on
	var who: String = str(selected_by_night.get(MARK, ""))
	if matrix.get("hanging_dividers", []).any(func(h): return h.executed_id == who):
		clean[MARK] = who
	return clean


## `clean` as a card keeps it: nights as text, a pair in the scene's own order, so the same choice is always the same card.
static func _serialized(matrix: Dictionary, clean: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for col in matrix.columns:
		var on: Array = lit(clean, int(col.night))
		if on.size() == 1:
			out[str(int(col.night))] = on[0]
		elif not on.is_empty():
			out[str(int(col.night))] = col.rows.map(func(r): return str(r.id)).filter(func(id): return id in on)
	if clean.has(MARK):
		out[MARK] = clean[MARK]
	return out


## Evaluate all townsfolk against `selected_by_night`, returning structured portrait states & counts.
static func evaluate_selection(view: Dictionary, selected_by_night: Dictionary) -> Dictionary:
	var matrix: Dictionary = build_matrix(view)
	var clean_sel: Dictionary = normalize_selection(matrix, selected_by_night)
	var selected_traces: Array = []
	for col in matrix.columns:
		var n_int: int = int(col.night)
		var on: Array = lit(clean_sel, n_int)
		selected_traces.append_array(col.rows.filter(func(r): return str(r.id) in on))
	# With the Maniac on the script, two lit traces are a night of its own and one is the Demon's (Michael, Dec 24).
	var maniac: bool = matrix.maniac_script
	var pair_nights: Array = matrix.columns.map(func(c): return int(c.night)).filter(func(n): return lit(clean_sel, n).size() == 2)
	var mark: Dictionary = {}
	for h in matrix.hanging_dividers:
		if h.executed_id == str(clean_sel.get(MARK, "")):
			mark = h
	var conflicts: Array = pair_nights.filter(func(n): return not mark.is_empty() and n >= int(mark.exec_day))
	var maniac_traces: Array = selected_traces.filter(func(tr): return int(tr.night) in pair_nights)
	var demon_traces: Array = selected_traces.filter(func(tr): return not int(tr.night) in pair_nights)
	var scion: bool = "scion" in view.get("script_minions", [])

	var profiles: Dictionary = discovered_profiles(view)
	var deaths: Dictionary = _death_records(view)
	var murdered_map: Dictionary = deaths.murdered
	var executed_map: Dictionary = deaths.executed

	var suspects: Array = []
	var executed_entries: Array = []
	var excluded_victims: Array = []
	var matches_ids: Array = []
	var unknown_ids: Array = []
	var contradicts_ids: Array = []

	for p in view.get("people", []):
		var pid: String = str(p.get("id", ""))
		var prof: Dictionary = profiles[pid]
		if murdered_map.has(pid):
			excluded_victims.append({
				"id": pid,
				"name": prof.name,
				"death_night": int(murdered_map[pid]),
			})
			continue

		var is_executed: bool = executed_map.has(pid)
		var exec_day: int = int(executed_map.get(pid, -1))
		var fit: String = "idle"
		var reason: String = ""
		var per_night: Array = []
		var bridge_locs: Array = []
		var as_maniac: Dictionary = {"fit": "idle", "reason": ""}
		var as_demon: Dictionary = {"fit": "idle", "reason": ""}

		if not selected_traces.is_empty():
			if not maniac:
				var res: Dictionary = _fit(prof, selected_traces, exec_day)
				fit = res.fit
				reason = res.reason
				per_night = res.per_night
				bridge_locs = res.bridge_locs
			else:
				if not maniac_traces.is_empty():
					if not mark.is_empty() and pid != mark.executed_id:
						as_maniac = {"fit": "contradicts", "reason": "You've marked %s as the Maniac." % mark.executed_name}
					else:
						# The marked soul answers for the nights they lived; the rest are conflicts of their own.
						var own: Array = maniac_traces.filter(func(tr): return not int(tr.night) in conflicts)
						as_maniac = _fit(prof, own, exec_day) if not own.is_empty() else {"fit": "idle", "reason": ""}
				if not demon_traces.is_empty():
					as_demon = _fit(prof, demon_traces, exec_day)
					if is_executed and not scion:
						as_demon = {"fit": "contradicts", "reason": "Not the Demon: hanged on Day %d, and the case went on." % exec_day}
				for res2 in [as_maniac, as_demon]:
					per_night.append_array(res2.get("per_night", []))
					bridge_locs.append_array(res2.get("bridge_locs", []).filter(func(l): return not l in bridge_locs))
				# Fits, as one killer or the other.
				for want in ["matches", "unknown", "contradicts"]:
					var held: Array = [as_maniac, as_demon].filter(func(x): return x.fit == want)
					if not held.is_empty():
						fit = want
						reason = held[0].reason
						break

			if fit == "matches":
				matches_ids.append(pid)
			elif fit == "unknown":
				unknown_ids.append(pid)
			elif fit == "contradicts":
				contradicts_ids.append(pid)

		var entry = {
			"id": pid,
			"name": prof.name,
			"alive": prof.alive and not is_executed,
			"executed": is_executed,
			"exec_day": exec_day,
			"work_loc": prof.work_loc,
			"known_haunts": prof.known_haunts,
			"known_locs": prof.known_locs,
			"known_count": int(prof.known_count),
			"unknown_slots": int(prof.unknown_slots),
			"full_profile": bool(prof.full_profile),
			"grayscale": not bool(prof.full_profile),
			"fit": fit,
			"reason": reason,
			"per_night": per_night,
			"bridge_locs": bridge_locs,
		}
		if maniac:
			entry.merge({"maniac_fit": as_maniac.fit, "maniac_reason": as_maniac.reason, "demon_fit": as_demon.fit, "demon_reason": as_demon.reason})
		if is_executed:
			executed_entries.append(entry)
		else:
			suspects.append(entry)

	return {
		"matrix": matrix,
		"selected_by_night": clean_sel,
		"selected_traces": selected_traces,
		"suspects": suspects,
		"executed": executed_entries,
		"all_entries": suspects + executed_entries,
		"excluded_victims": excluded_victims,
		"matches_ids": matches_ids,
		"unknown_ids": unknown_ids,
		"contradicts_ids": contradicts_ids,
		"maniac_nights": pair_nights,
		"demon_nights": matrix.columns.map(func(c): return int(c.night)).filter(func(n): return lit(clean_sel, n).size() == 1) if maniac else [],
		"marked_maniac": str(mark.get("executed_id", "")),
		"broken_nights": conflicts,
	}


## Whether one person could have left every one of `traces`: {"fit": matches|unknown|contradicts, "reason", "per_night", "bridge_locs"}.
static func _fit(prof: Dictionary, traces: Array, exec_day: int) -> Dictionary:
	var out := {"fit": "contradicts", "reason": "", "per_night": [], "bridge_locs": []}
	# An executed person was dead on `night >= exec_day`, so they cannot be the single killer of post-hanging nights.
	if exec_day >= 0 and traces.any(func(tr): return int(tr.night) >= exec_day):
		out.reason = "Cannot fit all selected nights as one killer: executed on Day %d before a selected later murder night." % exec_day
		return out
	var unmet: Array = []
	for tr in traces:
		var hit_locs: Array = prof.known_locs.filter(func(l): return l in tr.locs)
		if not hit_locs.is_empty():
			var hit_names: Array = hit_locs.map(func(l): return _short_loc_name(str(l)))
			out.per_night.append("N%d: fits (%s)" % [int(tr.night), ", ".join(PackedStringArray(hit_names))])
		else:
			unmet.append(tr)
			out.per_night.append("N%d: no known match yet (%s)" % [int(tr.night), ", ".join(PackedStringArray(tr.short_locs))])
	if unmet.is_empty():
		out.fit = "matches"
		var nights: Dictionary = {}
		for tr in traces:
			nights[int(tr.night)] = true
		out.reason = "Known locations fit all %d selected night(s)." % nights.size()
		return out
	var hs: Dictionary = _hitting_set_check(prof.known_locs, int(prof.unknown_slots), unmet)
	if hs.possible:
		out.fit = "unknown"
		out.bridge_locs = hs.bridge_locs
		var bnames: Array = hs.bridge_locs.map(func(l): return _short_loc_name(str(l)))
		out.reason = "Could fit if an unknown haunt is %s." % "/".join(PackedStringArray(bnames.slice(0, 4)))
	elif prof.full_profile:
		out.reason = "Does not fit the selection: workplace and both haunts miss at least one selected trace."
	else:
		out.reason = "Does not fit the selection: %d remaining unknown haunt slot(s) cannot cover all missed traces at once." % int(prof.unknown_slots)
	return out


## Resolve all Workshop receipt IDs bundled by a committed `trace_chain` node:
## - `trace_ids`: the player's selected trace receipt ID per toggled night;
## - `sibling_trace_ids`: unselected sister trace(s) from 2-trace scenes on those nights (so joint walker subtraction works automatically when sightings are linked);
## - `death_ids`: public `death` context cards for those murder nights if on the board;
## - `receipt_ids`: all currently unlocked `home_work` + `haunts` profile receipts across the cast.
static func bundle_for_workshop(view: Dictionary, selected_by_night: Dictionary) -> Dictionary:
	var matrix: Dictionary = build_matrix(view)
	var clean_sel: Dictionary = normalize_selection(matrix, selected_by_night)
	var trace_ids: Array = []
	var sibling_ids: Array = []
	var nights: Array = []
	for col in matrix.columns:
		var n_int: int = int(col.night)
		if not clean_sel.has(n_int):
			continue
		nights.append(n_int)
		var on: Array = lit(clean_sel, n_int)
		for r in col.rows:
			var rid: String = str(r.id)
			if rid in on and rid not in trace_ids:
				trace_ids.append(rid)
			elif rid not in on and rid not in sibling_ids:
				sibling_ids.append(rid)

	var death_ids: Array = []
	for c in view.get("cards", []):
		if c.get("kind", "") == "context" and c.get("context_kind", "") == "death":
			var dnight: int = int(c.get("night", c.get("observed_at", {}).get("day", -1)))
			if dnight in nights and str(c.id) not in death_ids:
				death_ids.append(str(c.id))

	var profile_receipt_ids: Array = []
	var pfacets: Dictionary = view.get("profile_facets", {})
	for pid in pfacets:
		for facet in ["home_work", "haunts"]:
			var fdata: Dictionary = pfacets[pid].get(facet, {})
			if fdata.get("unlocked", false):
				for prid in fdata.get("receipt_ids", []):
					if prid not in profile_receipt_ids:
						profile_receipt_ids.append(prid)
	if profile_receipt_ids.is_empty():
		for c in view.get("cards", []):
			if c.get("kind", "") == "context" and c.get("context_kind", "") in ["home", "work", "haunt"]:
				if str(c.id) not in profile_receipt_ids:
					profile_receipt_ids.append(str(c.id))

	var serialized_map: Dictionary = _serialized(matrix, clean_sel)

	var assessment: Dictionary = compile_assessment(view, clean_sel)
	return {
		"selected_by_night": serialized_map,
		"nights": nights,
		"trace_ids": trace_ids,
		"sibling_trace_ids": sibling_ids,
		"death_ids": death_ids,
		"receipt_ids": profile_receipt_ids,
		"assessment": assessment,
	}


static func _person_trace_weight(prof: Dictionary, locs: Array) -> float:
	var match_w: float = Tuning.Setup.TRACE_MATCH_WEIGHT
	var unk_w: float = Tuning.Setup.TRACE_UNKNOWN_WEIGHT
	var contra_w: float = Tuning.Setup.TRACE_CONTRADICT_WEIGHT
	if prof.work_loc != "" and prof.work_loc in locs:
		return match_w
	for hl in prof.known_haunts:
		if hl in locs:
			return match_w
	if prof.full_profile:
		return contra_w
	return unk_w


## Compile selected traces and currently discovered profiles into one reusable, SHA-256-cached
## assessment shared across all listeners. Unknown haunts remain unknown (`TRACE_UNKNOWN_WEIGHT`),
## Demon candidacy stays distinct from Minion candidacy, and covered scenes never double-count.
static func compile_assessment(view: Dictionary, selected_by_night: Dictionary) -> Dictionary:
	var matrix: Dictionary = build_matrix(view)
	var clean_sel: Dictionary = normalize_selection(matrix, selected_by_night)
	var sel_nights: Array = clean_sel.keys().filter(func(k): return k is int)
	if sel_nights.is_empty():
		return {}
	var profiles: Dictionary = discovered_profiles(view)
	var deaths: Dictionary = _death_records(view)
	var people_order: Array = view.get("people", []).map(func(p): return str(p.get("id", "")))
	var prof_sig: Array = []
	for pid in people_order:
		var pf: Dictionary = profiles.get(pid, {"work_loc": "", "known_haunts": [], "unknown_slots": 3})
		var sorted_h: Array = pf.known_haunts.duplicate()
		sorted_h.sort()
		prof_sig.append([pid, pf.work_loc, sorted_h])
	sel_nights.sort()
	var kept_sel: Dictionary = _serialized(matrix, clean_sel)
	var sel_sig: Array = []
	for n_int in sel_nights:
		sel_sig.append([int(n_int), kept_sel[str(n_int)]])
	if matrix.maniac_script:
		sel_sig.append([MARK, str(clean_sel.get(MARK, "")), matrix.hanging_dividers])
	var trace_sig: Array = []
	for col in matrix.columns:
		if clean_sel.has(int(col.night)):
			trace_sig.append([int(col.night), col.scene, col.rows.map(func(r): return [r.id, r.locs, r.scene_trace_count])])
	var digest: String = JSON.stringify([sel_sig, prof_sig, deaths, matrix.scion_dividers, trace_sig]).sha256_text()
	if _compiled_cache.has(digest):
		return _compiled_cache[digest].duplicate(true)

	var eval_res: Dictionary = evaluate_selection(view, clean_sel)
	var people_summary: Dictionary = {}
	for entry in eval_res.all_entries:
		people_summary[entry.id] = {
			"state": entry.fit,
			"unknown_slots": int(entry.unknown_slots),
			"full_profile": bool(entry.full_profile),
		}
	for victim in eval_res.excluded_victims:
		people_summary[victim.id] = {"state": "victim", "unknown_slots": 0, "full_profile": true}

	var scenes: Array = []
	var covered_trace_ids: Array = []
	for col in matrix.columns:
		var n_int: int = int(col.night)
		if not clean_sel.has(n_int):
			continue
		var on: Array = lit(kept_sel, n_int)
		var primary: Dictionary = {}
		var others: Array = []
		for r in col.rows:
			# On a Maniac script, in the scene's own order: which are one killer's is the player's theory, handed on as `lit`,
			# and it mustn't choose what the judge sees.
			if primary.is_empty() and (matrix.maniac_script or str(r.id) == on[0]):
				primary = r
			else:
				others.append(r)
		if primary.is_empty():
			continue
		var sibling: Dictionary = others[0] if not others.is_empty() else {}
		if primary.id not in covered_trace_ids:
			covered_trace_ids.append(primary.id)
		var two_cited: bool = not sibling.is_empty()
		for r in others:
			if r.id not in covered_trace_ids:
				covered_trace_ids.append(r.id)
		var w1: Array = []
		var w2: Array = []
		for pid in people_order:
			var pf2: Dictionary = profiles[pid]
			w1.append(_person_trace_weight(pf2, primary.locs))
			if two_cited:
				w2.append(_person_trace_weight(pf2, sibling.locs))
		scenes.append({
			"scene": str(primary.scene),
			"night": n_int,
			"scene_block": str(primary.scene_block),
			"victim_id": str(primary.victim_id),
			"scene_trace_count": maxi(2 if two_cited else 1, int(primary.scene_trace_count)),
			"two_cited": two_cited,
			"selected_trace_id": str(primary.id),
			"sibling_trace_id": str(sibling.get("id", "")) if two_cited else "",
			"w1": w1,
			"w2": w2,
		})
		if matrix.maniac_script:
			# The player's own reading of the night, a theory the judge may weigh or not, and a third trace where there is one.
			scenes[-1]["lit"] = on
			scenes[-1]["third_trace_id"] = str(others[1].id) if others.size() >= 2 else ""
			scenes[-1]["w3"] = people_order.map(func(pid): return _person_trace_weight(profiles[pid], others[1].locs)) if others.size() >= 2 else []

	var compiled = {
		"digest": digest,
		"selected_by_night": kept_sel,
		"covered_trace_ids": covered_trace_ids,
		"scion_dividers": matrix.scion_dividers.duplicate(true),
		"scenes": scenes,
		"people": people_summary,
	}
	if matrix.maniac_script:
		compiled["marked_maniac"] = str(clean_sel.get(MARK, ""))
	if _compiled_cache.size() >= 128:
		_compiled_cache.clear()
	_compiled_cache[digest] = compiled.duplicate(true)
	return compiled


## Takes the searches worked out with any of `ids` (traces) out of `claim`, a compiled case: the judge reads those scenes' other traces for
## themselves. For asking what a case is worth without a card (game/case_pulls.gd).
static func drop_traces(claim: Dictionary, ids: Array) -> void:
	if not claim.has("trace_assessments"):
		return
	for ta in claim.trace_assessments:
		var kept: Array = ta.scenes.filter(func(sc): return not ["selected_trace_id", "sibling_trace_id", "third_trace_id"].any(func(k): return str(sc.get(k, "")) in ids))
		if kept.size() < ta.scenes.size():
			ta.scenes = kept
			ta.digest = "%s without %s" % [ta.digest, ",".join(PackedStringArray(ids))]
	claim.trace_assessments = claim.trace_assessments.filter(func(ta): return not ta.scenes.is_empty())
	if claim.trace_assessments.is_empty():
		claim.erase("trace_assessments")
