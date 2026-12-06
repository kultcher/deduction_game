## Aggregates what evidence types, joint combinations, and presented cases move NPC beliefs
## during autoplay and balance sweeps (tools/sweep_record.gd, docs/balance_sweep.md).
## Reads finished/snapshot evaluation state only: no solver calls, no RNG draws, nothing written back.
##
## Each bucket counts leans (|lean| >= MIN_LEAN) a good living listener holds about another person:
## - pushes toward evil on someone evil (n_pos_evil) or good (n_pos_good);
## - clears someone good (n_neg_good) or someone evil (n_neg_evil: a bluff that worked);
## - leans about the dead are counted apart (n_dead) and kept out of the precision tallies;
## - sum_chance_pos: for each push toward evil, the share of evil among the listener's living
##   others at that moment, so the report can print what precision chance alone would give;
## - leans on a card's own teller are counted apart (n_self_pos / n_self_neg, Michael Dec 6) and
##   kept out of the tallies above, which then describe the people the evidence names: a plausible
##   reading clears its teller a little, whoever the teller is, so counting that as a clear made a
##   gift naming nobody living (Executor, Psychologist) read as evil clearing a teammate.
## Two counts of the same buckets (Quill, Dec 4):
## - card-days (evidence_kinds, ...): every after-meeting sample, so a card held for five days
##   counts five times;
## - once (evidence_kinds_once, ...): each (listener, card or card set, target) once, at the lean it
##   last had.
## And single cards split by their teller (evidence_kinds_by_teller, ..._once): "<kind>|<class>",
## where class is evil (the teller is evil), good, delusional (a good teller whose gift never
## worked), or public (the player, the town, evidence: no teller). A good teller's gift may still
## have been poisoned on some night; that isn't split out.
extends RefCounted

const MIN_LEAN := 0.05

static func new_acc() -> Dictionary:
	return {"kinds": {}, "combos": {}, "cases": {}, "by_teller": {}, "last": {}}

static func card_label(c: Dictionary) -> String:
	var kind: String = str(c.get("kind", "unknown"))
	if kind == "report" and str(c.get("role", "")) != "":
		return str(c.get("role", ""))
	return kind

## The teller class of one card: evil, good, delusional, or public.
static func teller_class(c: Dictionary, w) -> String:
	var src: String = str(c.get("source", ""))
	if src == "" or src in ["player", "town", "evidence"] or not w.by_id.has(src):
		return "public"
	var t = w.by_id[src]
	if t.is_evil():
		return "evil"
	if str(t.secret_mod) == "delusional":
		return "delusional"
	return "good"

static func _combo_sig(labels: Array) -> String:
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
	return "+".join(PackedStringArray(parts))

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

## The people who told these cards (sources that are townsfolk; not the player, town or evidence).
static func _tellers(by_id: Dictionary, ids: Array) -> Array:
	var out: Array = []
	for cid in ids:
		var src: String = str(by_id.get(str(cid), {}).get("source", ""))
		if src != "" and not src in ["player", "town", "evidence"] and not src in out:
			out.append(src)
	return out

static func _new_bucket() -> Dictionary:
	return {"n": 0, "sum_abs": 0.0, "max_abs": 0.0,
		"n_pos_evil": 0, "sum_pos_evil": 0.0,
		"n_pos_good": 0, "sum_pos_good": 0.0,
		"n_neg_good": 0, "sum_neg_good": 0.0,
		"n_neg_evil": 0, "sum_neg_evil": 0.0,
		"n_dead": 0, "sum_chance_pos": 0.0,
		"n_self_pos": 0, "sum_self_pos": 0.0, "n_self_neg": 0, "sum_self_neg": 0.0}

## One lean into a bucket. `t` is [target_evil, target_alive, target_told_it], `chance` the
## listener's evil share. A lean on the evidence's own teller goes to the self counts only.
static func _bump(buckets: Dictionary, key: String, lean_val: float, t: Array, chance: float) -> void:
	var abs_v: float = absf(lean_val)
	if abs_v < MIN_LEAN or key == "":
		return
	var b: Dictionary = buckets.get(key, {})
	if b.is_empty():
		b = _new_bucket()
		buckets[key] = b
	b["n"] = int(b["n"]) + 1
	b["sum_abs"] = float(b["sum_abs"]) + abs_v
	b["max_abs"] = maxf(float(b["max_abs"]), abs_v)
	if t.size() > 2 and bool(t[2]):
		var sk: String = "pos" if lean_val > 0.0 else "neg"
		b["n_self_" + sk] = int(b["n_self_" + sk]) + 1
		b["sum_self_" + sk] = float(b["sum_self_" + sk]) + abs_v
		return
	if not bool(t[1]):
		b["n_dead"] = int(b["n_dead"]) + 1
		return
	var side: String = "evil" if bool(t[0]) else "good"
	if lean_val > 0.0:
		b["sum_chance_pos"] = float(b["sum_chance_pos"]) + chance
		b["n_pos_" + side] = int(b["n_pos_" + side]) + 1
		b["sum_pos_" + side] = float(b["sum_pos_" + side]) + lean_val
	else:
		b["n_neg_" + side] = int(b["n_neg_" + side]) + 1
		b["sum_neg_" + side] = float(b["sum_neg_" + side]) + (-lean_val)

## Records one item's leans: card-days now, and the latest value for the once count.
## `tellers`: the ids who told the cards in this item (their leans go to the self counts).
static func _record(acc: Dictionary, section: String, sig: String, ident: String, leans: Dictionary, self_id: String, w, chance: float, tellers: Array = []) -> void:
	if sig == "":
		return
	var buckets: Dictionary = acc[section]
	if not tellers.is_empty():
		chance = _chance(w, self_id, tellers)
	for pid in leans:
		var ps: String = str(pid)
		if ps == self_id:
			continue
		var target = w.by_id.get(ps)
		if target == null:
			continue
		var t: Array = [target.is_evil(), bool(target.alive), ps in tellers]
		var lv: float = float(leans[pid])
		_bump(buckets, sig, lv, t, chance)
		# Keyed by the card set, not its label: a teller whose alignment changes mid-game (the
		# Revenant's curse) moves the card to its latest teller row instead of counting it twice
		# (Codex on #736).
		acc["last"]["%s|%s|%s|%s" % [section, ident, self_id, ps]] = [section, sig, lv, t, chance]

## The share of evil among a listener's living others, leaving out `tellers` too: their leans
## are counted apart, so the chance a push lands on evil is among the people left (Codex on #765).
static func _chance(w, self_id: String, tellers: Array = []) -> float:
	var others: int = 0
	var evil: int = 0
	for p in w.living():
		if p.id == self_id or p.id in tellers:
			continue
		others += 1
		if p.is_evil():
			evil += 1
	return float(evil) / float(others) if others > 0 else 0.0

## Samples one snapshot across living good NPCs' latest shared-belief evaluations.
static func sample(acc: Dictionary, g) -> void:
	if g == null or g.w == null or acc.is_empty():
		return
	var w = g.w
	for k in ["kinds", "combos", "cases", "by_teller", "last"]:
		if not acc.has(k):
			acc[k] = {}
	for n in w.living():
		if n.is_evil():
			continue
		var ev: Dictionary = g._workshop_evaluations.get(n.id + ":good", {})
		var conn: Dictionary = ev.get("proposal", {}).get("connections", {})
		if conn.is_empty() or bool(conn.get("impossible", false)):
			continue
		var inputs: Array = ev.get("input", [])
		if inputs.is_empty():
			continue
		var chance: float = _chance(w, n.id)
		var view_cards: Array = inputs[0].get("view", {}).get("cards", [])
		var by_id: Dictionary = {}
		for c in view_cards:
			by_id[str(c.get("id", ""))] = c
		var item_labels: Dictionary = {}
		var item_tellers: Dictionary = {}
		for it in conn.get("items", []):
			var cids: Array = it.get("cards", [])
			var raw_labels: Array = _raw_labels_for_ids(by_id, cids)
			item_labels[str(it.get("key", ""))] = raw_labels
			# Before the skips below: an item with no lean of its own can still be a core
			# member, and its tellers' leans there are self leans too (Codex on #765).
			var tellers: Array = _tellers(by_id, cids)
			item_tellers[str(it.get("key", ""))] = tellers
			if raw_labels.is_empty():
				continue
			var leans: Dictionary = it.get("lean", {})
			if leans.is_empty():
				continue
			var ident: String = ",".join(PackedStringArray(cids.map(func(x): return str(x))))
			if raw_labels.size() == 1:
				_record(acc, "kinds", str(raw_labels[0]), ident, leans, n.id, w, chance, tellers)
				var only: Dictionary = by_id.get(str(cids[0]), {}) if cids.size() == 1 else {}
				if not only.is_empty():
					_record(acc, "by_teller", "%s|%s" % [raw_labels[0], teller_class(only, w)], ident, leans, n.id, w, chance, tellers)
			else:
				_record(acc, "combos", "item:" + _combo_sig(raw_labels), ident, leans, n.id, w, chance, tellers)
		var core: Dictionary = conn.get("core", {})
		var core_keys: Array = core.get("seed", []) + core.get("members", [])
		if core_keys.size() >= 2 and not bool(core.get("impossible", false)) and not core.get("lean", {}).is_empty():
			var core_labels: Array = []
			var core_tellers: Array = []
			for k in core_keys:
				core_labels.append_array(item_labels.get(str(k), []))
				core_tellers.append_array(item_tellers.get(str(k), []))
			if not core_labels.is_empty():
				var core_ident: String = ",".join(PackedStringArray(core_keys.map(func(x): return str(x))))
				_record(acc, "combos", "core:" + _combo_sig(core_labels), core_ident, core.get("lean", {}), n.id, w, chance, core_tellers)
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
			_record(acc, "cases", who + _combo_sig(labels), str(ce.get("key", "")), leans, n.id, w, chance, _tellers(by_id, cids))

static func _finalize_buckets(src: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k in src:
		var b: Dictionary = src[k]
		var o: Dictionary = {}
		for f in b:
			o[f] = snappedf(float(b[f]), 0.0001) if b[f] is float else int(b[f])
		out[k] = o
	return out

## The once count: each (listener, card set, target) at its last lean.
static func _once(acc: Dictionary) -> Dictionary:
	var out: Dictionary = {"kinds": {}, "combos": {}, "cases": {}, "by_teller": {}}
	for key in acc.get("last", {}):
		var e: Array = acc["last"][key]
		_bump(out[e[0]], e[1], float(e[2]), e[3], float(e[4]))
	return out

static func finalize(acc: Dictionary) -> Dictionary:
	if acc.is_empty():
		return {"evidence_kinds": {}, "evidence_combos": {}, "evidence_cases": {}, "evidence_kinds_by_teller": {},
			"evidence_kinds_once": {}, "evidence_combos_once": {}, "evidence_cases_once": {}, "evidence_kinds_by_teller_once": {}}
	var once: Dictionary = _once(acc)
	return {
		"evidence_kinds": _finalize_buckets(acc.get("kinds", {})),
		"evidence_combos": _finalize_buckets(acc.get("combos", {})),
		"evidence_cases": _finalize_buckets(acc.get("cases", {})),
		"evidence_kinds_by_teller": _finalize_buckets(acc.get("by_teller", {})),
		"evidence_kinds_once": _finalize_buckets(once.kinds),
		"evidence_combos_once": _finalize_buckets(once.combos),
		"evidence_cases_once": _finalize_buckets(once.cases),
		"evidence_kinds_by_teller_once": _finalize_buckets(once.by_teller),
	}
