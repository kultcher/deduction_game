## Aggregates what evidence types, joint combinations, and presented cases move NPC beliefs
## during autoplay and balance sweeps (tools/sweep_record.gd, docs/balance_sweep.md).
## Reads finished/snapshot evaluation state only: no solver calls, no RNG draws, nothing written back.
extends RefCounted

const MIN_LEAN := 0.05

static func new_acc() -> Dictionary:
	return {"kinds": {}, "combos": {}, "cases": {}}

static func card_label(c: Dictionary) -> String:
	var kind: String = str(c.get("kind", "unknown"))
	if kind == "report" and str(c.get("role", "")) != "":
		return str(c.get("role", ""))
	return kind

static func _combo_sig(labels: Array, cap: int = 4) -> String:
	var counts: Dictionary = {}
	for lbl in labels:
		var s: String = str(lbl)
		if s != "":
			counts[s] = int(counts.get(s, 0)) + 1
	var uniq: Array = counts.keys()
	uniq.sort()
	var parts: Array = []
	for u in uniq:
		var c: int = int(counts[u])
		parts.append("%sx%d" % [u, c] if c >= 2 else str(u))
	if parts.size() <= cap:
		return "+".join(PackedStringArray(parts))
	return "+".join(PackedStringArray(parts.slice(0, cap))) + "+(%d)" % parts.size()

static func _raw_labels_for_ids(by_id: Dictionary, ids: Array) -> Array:
	var out: Array = []
	for cid in ids:
		var id_s: String = str(cid)
		if not by_id.has(id_s):
			continue
		var lbl: String = card_label(by_id[id_s])
		if lbl != "":
			out.append(lbl)
	return out

static func _bump(buckets: Dictionary, key: String, lean_val: float, target_evil: bool) -> void:
	var abs_v: float = absf(lean_val)
	if abs_v < MIN_LEAN or key == "":
		return
	var b: Dictionary = buckets.get(key, {})
	if b.is_empty():
		b = {"n": 0, "sum_abs": 0.0, "max_abs": 0.0,
			"n_pos_evil": 0, "sum_pos_evil": 0.0,
			"n_pos_good": 0, "sum_pos_good": 0.0,
			"n_neg_good": 0, "sum_neg_good": 0.0}
		buckets[key] = b
	b["n"] = int(b["n"]) + 1
	b["sum_abs"] = float(b["sum_abs"]) + abs_v
	b["max_abs"] = maxf(float(b["max_abs"]), abs_v)
	if lean_val > 0.0:
		if target_evil:
			b["n_pos_evil"] = int(b["n_pos_evil"]) + 1
			b["sum_pos_evil"] = float(b["sum_pos_evil"]) + lean_val
		else:
			b["n_pos_good"] = int(b["n_pos_good"]) + 1
			b["sum_pos_good"] = float(b["sum_pos_good"]) + lean_val
	elif not target_evil:
		b["n_neg_good"] = int(b["n_neg_good"]) + 1
		b["sum_neg_good"] = float(b["sum_neg_good"]) + (-lean_val)

static func _sample_leans(buckets: Dictionary, sig: String, leans: Dictionary, self_id: String, w) -> void:
	if sig == "":
		return
	for pid in leans:
		var ps: String = str(pid)
		if ps == self_id:
			continue
		var target = w.by_id.get(ps)
		if target == null:
			continue
		_bump(buckets, sig, float(leans[pid]), target.is_evil())

## Samples one snapshot across living good NPCs' latest shared-belief evaluations.
static func sample(acc: Dictionary, g) -> void:
	if g == null or g.w == null or acc.is_empty():
		return
	var w = g.w
	var kinds: Dictionary = acc.get("kinds", {})
	var combos: Dictionary = acc.get("combos", {})
	var cases_map: Dictionary = acc.get("cases", {})
	for n in w.living():
		if n.is_evil():
			continue
		var ev: Dictionary = g._workshop_evaluations.get(n.id + ":good", {})
		var conn: Dictionary = ev.get("proposal", {}).get("connections", {})
		if conn.is_empty():
			continue
		var inputs: Array = ev.get("input", [])
		if inputs.is_empty():
			continue
		var view_cards: Array = inputs[0].get("view", {}).get("cards", [])
		var by_id: Dictionary = {}
		for c in view_cards:
			by_id[str(c.get("id", ""))] = c
		var item_labels: Dictionary = {}
		for it in conn.get("items", []):
			var raw_labels: Array = _raw_labels_for_ids(by_id, it.get("cards", []))
			item_labels[str(it.get("key", ""))] = raw_labels
			if raw_labels.is_empty():
				continue
			var leans: Dictionary = it.get("lean", {})
			if leans.is_empty():
				continue
			if raw_labels.size() == 1:
				_sample_leans(kinds, str(raw_labels[0]), leans, n.id, w)
			else:
				_sample_leans(combos, "item:" + _combo_sig(raw_labels), leans, n.id, w)
		var core: Dictionary = conn.get("core", {})
		if not core.get("members", []).is_empty() and not core.get("lean", {}).is_empty():
			var core_labels: Array = []
			for k in core.get("seed", []) + core.get("members", []):
				core_labels.append_array(item_labels.get(str(k), []))
			if not core_labels.is_empty():
				_sample_leans(combos, "core:" + _combo_sig(core_labels), core.get("lean", {}), n.id, w)
		var case_cards_by_key: Dictionary = {}
		for cs in inputs[0].get("listener", {}).get("connections", {}).get("cases", []):
			case_cards_by_key[str(cs.get("key", ""))] = cs.get("cards", [])
		for ce in conn.get("cases", {}).get("entries", []):
			var leans: Dictionary = ce.get("lean", {})
			if leans.is_empty():
				continue
			var cids: Array = case_cards_by_key.get(str(ce.get("key", "")), [])
			var labels: Array = _raw_labels_for_ids(by_id, cids)
			if labels.is_empty():
				continue
			var who: String = "player:" if str(ce.get("presenter", "")) == "player" else "npc:"
			_sample_leans(cases_map, who + _combo_sig(labels), leans, n.id, w)

static func _finalize_buckets(src: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k in src:
		var b: Dictionary = src[k]
		out[k] = {
			"n": int(b["n"]),
			"sum_abs": snappedf(float(b["sum_abs"]), 0.0001),
			"max_abs": snappedf(float(b["max_abs"]), 0.0001),
			"n_pos_evil": int(b["n_pos_evil"]),
			"sum_pos_evil": snappedf(float(b["sum_pos_evil"]), 0.0001),
			"n_pos_good": int(b["n_pos_good"]),
			"sum_pos_good": snappedf(float(b["sum_pos_good"]), 0.0001),
			"n_neg_good": int(b["n_neg_good"]),
			"sum_neg_good": snappedf(float(b["sum_neg_good"]), 0.0001),
		}
	return out

static func finalize(acc: Dictionary) -> Dictionary:
	if acc.is_empty():
		return {"evidence_kinds": {}, "evidence_combos": {}, "evidence_cases": {}}
	return {
		"evidence_kinds": _finalize_buckets(acc.get("kinds", {})),
		"evidence_combos": _finalize_buckets(acc.get("combos", {})),
		"evidence_cases": _finalize_buckets(acc.get("cases", {})),
	}

