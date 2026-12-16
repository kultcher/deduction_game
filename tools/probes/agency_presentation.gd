## I2, what the listener already knew, per presentation (Quill; agency review step 1, Michael,
## Dec 14). For each good listener a case is put to, and each presented card:
##   held_before        the card was already in the listener's view before the case
##   first_from_player  the player hadn't disclosed this card to this listener before
##   public             the case's evidence didn't mark it private
##   refreshed_before   the day its recency was last reset for this listener (-1: never)
##   in_core_before     the card's item was already in the listener's core (judged together)
##   attention_before   its item's attention in the listener's last refresh before the case, 0..1
##                      (Connections.attention: under 1, the card had faded; 1, attended, own or
##                      fresh); -1 when the card wasn't in an item (not held). With the acting layer
##                      off every item reads 1. (Quill, Dec 15; Michael, Dec 16)
## and for the case:
##   joined_before      every card already sat in one item or in the core: the case adds nothing
##                      the listener hadn't counted (the "made" connection; Lantern, Dec 14)
##   premises           its arguments other than the root (the links it asserts)
##   case_entry         what the stored case adds in the judge: weight, merged (judged with the
##                      core), shared (items an earlier case of the player's already held), cards,
##                      and its lean on the target
##   judge_before/after the target's decomposition (Lantern's agency_judge.judge_rows)
##   repeat, stance     from the presentation's own argument_stance record (stance: how far the
##                      belief moved; scoped_stance: the assessment's own verdict)
##   case_strength      the case in itself: the neutral juror's likelihood ratio for its conclusion
##                      from its cards alone, off the player's board (Analyst.evaluate)
##   reject_reason      for a voiced reject: nothing_new, already (agreed before) or unmoved
##   joint_vs_own       on the target (Lantern, Dec 15; Michael, Dec 16): the stored case's joint
##                      lean after the command (joint: what its cards say together beyond their own
##                      values) and the same case key's before it (joint_before, so a
##                      re-presentation's joint isn't counted as new), against the summed own lean
##                      of the items holding its cards, before and after (own_before, own_after;
##                      items: how many hold them after)
## Then a follow-up row at the listener's next refresh (change of day or phase) and at the next
## vote: the target's posterior and the case's lean then, so "displaced" can be told from "never
## held". Reads stored state only (tools/probes/probe_out.gd rules): no refresh, roll or write.
extends RefCounted

const Judge = preload("res://tools/probes/agency_judge.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const WP = preload("res://game/workshop_presentation.gd")
const Analyst = preload("res://tools/analyst.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Assess = preload("res://workshop/live_assessment.gd")
const CaseEval = preload("res://workshop/case_eval.gd")

var out = null
var _snap: Dictionary = {}
var _entries_before: int = 0
var _pending: Array = []   # [{listener, target, key, seq, refresh_done, vote_done}]
var _last_tick: String = ""
var _pre_state: String = ""
var _strength: Dictionary = {}   # signature|target -> the case's strength, once per command   # g.state before the command, for Judge.event_of


func begin(_g, _seed: int, writer) -> void:
	out = writer
	_pending = []
	_last_tick = ""


func before(g, cmd: String, _seq: int) -> void:
	_pre_state = str(g.state)
	_snap = {}
	_strength = {}
	_entries_before = g.w.dlog.entries.size()
	if not _presents(cmd):
		return
	for n in g.w.living_good():
		_snap[n.id] = _listener_state(g, n)


func after(g, cmd: String, _reply: String, seq: int) -> void:
	if _presents(cmd):
		var entries: Array = g.w.dlog.entries
		for i in range(_entries_before, entries.size()):
			var e: Dictionary = entries[i]
			if str(e.get("type", "")) == "argument_stance" and _snap.has(str(e.get("actor", ""))):
				_presentation_row(g, cmd, seq, e)
	_follow_ups(g, cmd, seq)


func finish(_g) -> void:
	pass


## Whether the town has heard this evidence in public: the board card behind the fact says the
## player heard it said to everyone (at a meeting, or the town's own announcement). The receipt's
## "private" flag marks the listener's own knowledge, not this (Codex on #1032). False for a fact
## with no board card.
static func _heard_in_public(g, fact_id: String) -> bool:
	for card in g.board:
		if Evidence.normalize_card(card).id == fact_id:
			if card.get("learned", []).any(func(d): return bool(d.get("public", false))):
				return true
	return false


## A command that may put a case to listeners, by any route (Judge.puts_case; Codex on #1032).
static func _presents(cmd: String) -> bool:
	return Judge.puts_case(cmd)


## What the listener held, had been shown and had joined, before the command.
func _listener_state(g, n) -> Dictionary:
	var key: String = n.id + ":good"
	var view: Dictionary = g._workshop_plans.get(key, {}).get("prepared", {}).get("view", {})
	var held: Dictionary = {}
	for c in view.get("cards", []):
		held[str(c.get("id", ""))] = true
	var cx: Dictionary = g._workshop_evaluations.get(key, {}).get("proposal", {}).get("connections", {})
	var core_keys: Dictionary = {}
	for k in cx.get("core", {}).get("seed", []) + cx.get("core", {}).get("members", []):
		core_keys[str(k)] = true
	var card_item: Dictionary = {}
	var card_attention: Dictionary = {}
	for it in cx.get("items", []):
		# The Hexer "day" overlay only adds the Hexer factor; its cards live in their night or
		# Augur items, so mapping them here would mis-join them (Codex on #1032; as case_plan).
		if str(it.get("kind", "")) == "day" or str(it.get("key", "")) == "day":
			continue
		for cid in it.get("cards", []):
			card_item[str(cid)] = str(it.get("key", ""))
			card_attention[str(cid)] = float(it.get("attention", 1.0))
	var case_leans: Dictionary = {}
	for entry in cx.get("cases", {}).get("entries", []):
		case_leans[str(entry.get("key", ""))] = entry.get("lean", {}).duplicate()
	var state: Dictionary = n.workshop_state
	return {
		"items": _item_map(cx),
		"case_leans": case_leans,
		"card_attention": card_attention,
		"held": held,
		"disclosed": state.get("disclosures", {}).duplicate(true),
		"refresh": state.get("card_refresh", {}).duplicate(),
		"core_keys": core_keys,
		"card_item": card_item,
		"judge": Judge.judge_rows(g, n.id),
	}


func _presentation_row(g, cmd: String, seq: int, e: Dictionary) -> void:
	var n = g.w.by_id[str(e.actor)]
	var target: String = str(e.get("target", ""))
	var data: Dictionary = e.get("data", {})
	var snap: Dictionary = _snap[n.id]
	var presentations: Dictionary = n.workshop_state.get("presentations", {})
	# A presented case moves to the end of the stored cases (WorkshopPresentation._present). The
	# cached repeat returns before storing and logs no stance, so it never reaches here; an assessed
	# repeat (unchanged inputs, a new audience) stores the case and logs repeat: true, so the stored
	# case is read for it too (Codex on #1032).
	var case_key: String = str(presentations.keys()[-1]) if not presentations.is_empty() else ""
	var snapshot: Dictionary = presentations.get(case_key, {}) if case_key != "" else {}
	var cards: Array = []
	for id in snapshot.get("selected", []):
		var sid: String = str(id)
		var item_key: String = str(snap.card_item.get(sid, ""))
		cards.append({
			"id": sid,
			"held_before": snap.held.has(sid),
			"first_from_player": not snap.disclosed.has(sid),
			"public": _heard_in_public(g, sid),
			"refreshed_before": int(snap.refresh.get(sid, -1)),
			"in_core_before": item_key != "" and snap.core_keys.has(item_key),
			"attention_before": snappedf(float(snap.card_attention.get(sid, -1.0)), 0.0001),
		})
	# Joined before (Lantern, Dec 14): every presented card sits in one item already, or in the
	# core's items. A case then adds nothing beyond what the listener counted (Connections.cases).
	var items_hit: Dictionary = {}
	var all_core: bool = not cards.is_empty()
	for c in cards:
		var ik: String = str(snap.card_item.get(c.id, ""))
		items_hit[ik] = true
		all_core = all_core and bool(c.in_core_before)
	var joined_before: bool = not cards.is_empty() and ((items_hit.size() == 1 and not items_hit.has("")) or all_core)
	var premises: Array = _premises(snapshot)
	var row: Dictionary = out.key(g, seq, cmd, "present")
	row.merge({
		"listener": n.id, "target": target, "signature": str(data.get("key", "")), "case_key": case_key,
		"repeat": bool(data.get("repeat", false)), "stance": str(data.get("stance", "")),
		"scoped_stance": str(data.get("scoped_stance", "")),
		"reject_reason": _reject_reason(snapshot, data),
		"cards": cards, "joined_before": joined_before, "premises": premises,
		"case_entry": _case_entry(g, n.id, case_key, target),
		"case_strength": _case_strength(g, snapshot, str(data.get("key", "")), target),
		"joint_vs_own": _joint_vs_own(g, n.id, snap, case_key, target, snapshot.get("selected", [])),
		"judge_before": snap.judge.get(target, {}), "judge_after": Judge.judge_rows(g, n.id).get(target, {}),
	})
	out.write("agency_presentation", row)
	if case_key != "":
		_pending.append({"listener": n.id, "target": target, "key": case_key, "seq": seq, "refresh_done": false, "vote_done": false})


## Why a voiced "reject" is one (Lantern, Dec 14): the voiced stance is how far the belief moved
## (WorkshopPresentation.belief_stance), so "reject" also covers a listener who agreed already.
## The same three leads as WorkshopPresentation._belief_stance_text picks its line by:
##   nothing_new  no fact the listener hadn't been given, and the belief didn't fall against the case
##   already      the listener already held the claim (holds_claim on its suspicion before)
##   unmoved      a real rejection: it didn't believe it and the case didn't move it
## Read from the values the stance itself was read from, which argument_stance logs: a later
## refresh in the same command (the trust cost, a smear's backlash) can move the belief again
## (Codex on #1036). "" for any other stance, and where no belief stance was read (a repeat, a
## reply that isn't the scoped one, a claim that isn't about one person's alignment).
static func _reject_reason(snapshot: Dictionary, data: Dictionary) -> String:
	if str(data.get("stance", "")) != "reject" or not data.has("belief_after") or snapshot.is_empty():
		return ""
	var root: Array = snapshot.get("arguments", []).filter(func(a): return a.board_number == snapshot.root)
	if root.is_empty():
		return ""
	var kind: String = str(root[0].conclusion.get("type", ""))
	if kind not in ["evil", "demon", "suspicious", "good", "marked"]:
		return ""
	var before: float = float(data.belief_before)
	var after: float = float(data.belief_after)
	if bool(data.get("nothing_new", false)) and WP.belief_toward(kind, before, after) > -WP.STANCE_MOVE.partial:
		return "nothing_new"
	if WP.holds_claim(kind, before):
		return "already"
	return "unmoved"


## How strong the case is in itself, apart from who hears it (Quill's proposal for the step-3
## strong / moderate / weak classes; Michael, Dec 15): the neutral juror's likelihood ratio for
## the case's conclusion from its cards alone, read off the player's board
## (the analyst bot's juror, as Analyst.evaluate builds it; see _juror). Judged jointly, so whatever the cards
## say together counts. {lr, posterior, impossible, cards}, or {} when the juror can't read the
## case or its conclusion isn't "evil" or "demon". Once per case per command.
func _case_strength(g, snapshot: Dictionary, signature: String, target: String) -> Dictionary:
	var k: String = signature + "|" + target
	if _strength.has(k):
		return _strength[k]
	var out: Dictionary = {}
	var root: Array = snapshot.get("arguments", []).filter(func(a): return a.board_number == snapshot.get("root", -1))
	var kind: String = str(root[0].conclusion.get("type", "")) if not root.is_empty() else ""
	var ids: Array = snapshot.get("selected", [])
	if kind in ["evil", "demon"] and target != "" and not ids.is_empty():
		var ev: Dictionary = _juror(g, WorkshopCanvas.view(g), ids, target, kind)
		if ev.get("ready", false):
			out = {"lr": snappedf(float(ev.get("lr", 1.0)), 0.0001), "posterior": snappedf(float(ev.get("posterior", 0.0)), 0.0001),
				"impossible": bool(ev.get("impossible", false)), "cards": ids.size()}
	_strength[k] = out
	return out


## The neutral juror on exactly the case's cards: Analyst.evaluate's model and assessment, with
## the case's profile receipts (home and work, haunts, bonds) included as profile nodes, since the
## canvas keeps them out of its evidence nodes (Codex on #1038), and each node cut down to the
## receipts the case selected, so a haunt learned after the case was filed doesn't count toward it
## (Codex on #1038). {ready, impossible, lr, posterior}.
static func _juror(g, view: Dictionary, ids: Array, target: String, kind: String) -> Dictionary:
	var chosen: Dictionary = {}
	for id in ids:
		chosen[str(id)] = true
	var model = CanvasModel.new(view)
	var root: String = model.selected
	model.nodes[root].conclusion = {"type": kind, "target": target, "at": view.alignment_epoch}
	for cid in ids:
		var node: String = "e:" + str(cid)
		if model.nodes.has(node) and not model.nodes[node].has("merged"):
			model.connect_cards(node, root)
	var facets_map: Dictionary = view.get("profile_facets", {})
	for pid in facets_map:
		var facets: Array = []
		for f in Analyst.PROFILE_FACETS:
			var info: Dictionary = facets_map[pid].get(f, {})
			if info.get("unlocked", false) and info.get("receipt_ids", []).any(func(r): return chosen.has(str(r))):
				facets.append(f)
		if facets.is_empty():
			continue
		var pnode: String = model.add_profile_info(pid, facets)
		model.nodes[pnode]["receipt_ids"] = model.nodes[pnode].get("receipt_ids", []).filter(func(r): return chosen.has(str(r)))
		model.connect_cards(pnode, root)
	var compiled: Dictionary = model.compile(root)
	if compiled.get("cards", []).is_empty():
		return {"ready": false}
	var input = WorkshopCanvas.snapshot(g, compiled)
	input.private_evidence = []
	input.evidence = input.evidence.filter(func(e): return e.id in input.selected)
	input.listener = {"id": "ghost", "name": "Analyst", "trust": 0.5, "confidence": 0.5,
		"insight": 0.5, "npc_trust": {}, "suspicion": {}, "source_doubt": {}, "own_gift": ""}
	var prepared = Assess.prepare(input)
	if not prepared.ready:
		return {"ready": false}
	var ev: Dictionary = CaseEval.evaluate(prepared.view, prepared.case)
	return {"ready": true, "impossible": ev.impossible, "lr": float(ev.get("lr", 1.0)), "posterior": float(ev.get("posterior", 0.0))}


## The case's intermediate claims: the links it asserts. A Workshop canvas case keeps its whole
## graph in the root argument's `workshop_case` (WorkshopCanvas.file; its native supports are only
## the evidence receipts), so its premises are that graph's arguments other than its
## `argument_root` (Codex on #1032). Other cases: the snapshot's non-root arguments.
static func _premises(snapshot: Dictionary) -> Array:
	var out: Array = []
	for a in snapshot.get("arguments", []):
		var wc: Dictionary = a.get("workshop_case", {})
		if wc.is_empty():
			continue
		for arg in wc.get("arguments", []):
			if str(arg.get("id", "")) == str(wc.get("argument_root", "")):
				continue
			var cc: Dictionary = arg.get("case", {}).get("conclusion", {})
			out.append({"id": str(arg.get("id", "")), "label": str(arg.get("label", "")), "type": str(cc.get("type", "")),
				"a": str(cc.get("a", cc.get("target", ""))), "b": str(cc.get("b", "")),
				"supports": arg.get("case", {}).get("cards", []).size(), "parents": arg.get("parents", []).duplicate()})
	if not out.is_empty():
		return out
	for a in snapshot.get("arguments", []):
		if a.get("board_number", 0) == snapshot.get("root", 0):
			continue
		var cc: Dictionary = a.get("conclusion", {})
		out.append({"type": str(cc.get("type", "")), "a": str(cc.get("a", cc.get("target", ""))), "b": str(cc.get("b", "")),
			"supports": a.get("supports", []).size()})
	return out


## A connections result's items by key: kind, own cards and lean.
static func _item_map(cx: Dictionary) -> Dictionary:
	var items: Dictionary = {}
	for it in cx.get("items", []):
		items[str(it.get("key", ""))] = {"kind": str(it.get("kind", "")), "cards": it.get("cards", []).duplicate(),
			"lean": it.get("lean", {}).duplicate()}
	return items


## The keys of the items holding any of `ids` among their own cards (not the Hexer day overlay,
## whose cards live in their own items; as _listener_state).
static func _items_holding(items: Dictionary, ids: Array) -> Array:
	var want: Dictionary = {}
	for id in ids:
		want[str(id)] = true
	var keys: Array = []
	for k in items:
		if str(items[k].kind) == "day" or str(k) == "day":
			continue
		if items[k].cards.any(func(c): return want.has(str(c))):
			keys.append(k)
	return keys


## The stored case's joint lean on the target against its cards' items' own lean, before and after
## the command (Lantern, Dec 15).
static func _joint_vs_own(g, listener_id: String, snap: Dictionary, case_key: String, target: String, ids: Array) -> Dictionary:
	var after: Dictionary = _item_map(g._workshop_evaluations.get(listener_id + ":good", {}).get("proposal", {}).get("connections", {}))
	var own_before: float = 0.0
	for k in _items_holding(snap.items, ids):
		own_before += float(snap.items[k].lean.get(target, 0.0))
	var own_after: float = 0.0
	var keys_after: Array = _items_holding(after, ids)
	for k in keys_after:
		own_after += float(after[k].lean.get(target, 0.0))
	var entry: Dictionary = _case_entry(g, listener_id, case_key, target)
	# The judge keys a stored case "case:<presentation key>" (workshop/shared_ledger.gd).
	var before_lean: Dictionary = snap.case_leans.get(case_key, snap.case_leans.get("case:" + case_key, {}))
	return {"joint": float(entry.get("lean_target", 0.0)), "joint_before": snappedf(float(before_lean.get(target, 0.0)), 0.0001),
		"own_before": snappedf(own_before, 0.0001), "own_after": snappedf(own_after, 0.0001), "items": keys_after.size()}


## The stored case's part in the listener's judgement now, or {} if it isn't stored.
static func _case_entry(g, listener_id: String, case_key: String, target: String) -> Dictionary:
	if case_key == "":
		return {}
	var cx: Dictionary = g._workshop_evaluations.get(listener_id + ":good", {}).get("proposal", {}).get("connections", {})
	# The judge keys a stored case "case:<presentation key>" (workshop/shared_ledger.gd).
	for entry in cx.get("cases", {}).get("entries", []):
		if str(entry.get("key", "")) in [case_key, "case:" + case_key]:
			return {"weight": snappedf(float(entry.get("weight", 0.0)), 0.0001), "rate": snappedf(float(entry.get("rate", 0.0)), 0.0001),
				"merged": entry.get("merged", false), "shared": entry.get("shared", 0), "cards": int(entry.get("cards", 0)),
				"day": int(entry.get("day", -1)), "impossible": bool(entry.get("impossible", false)),
				"lean_target": snappedf(float(entry.get("lean", {}).get(target, 0.0)), 0.0001)}
	return {}


## The next refresh (change of day or phase) and the next vote after each presentation.
func _follow_ups(g, cmd: String, seq: int) -> void:
	if _pending.is_empty():
		_last_tick = "%d:%d" % [int(g.w.day), int(g.w.phase)]
		return
	var tick: String = "%d:%d" % [int(g.w.day), int(g.w.phase)]
	# A ballot counts only once it was actually cast: a vote_tally entry appeared during this
	# command. A ballot the game rejects (say "vote yes" before Proceed) leaves the follow-up
	# waiting for the real one (Codex on #1032).
	var is_vote: bool = false
	if Judge.event_of(cmd, _pre_state) == "vote":
		var entries: Array = g.w.dlog.entries
		for i in range(_entries_before, entries.size()):
			if str(entries[i].get("type", "")) == "vote_tally":
				is_vote = true
				break
	var ticked: bool = tick != _last_tick
	_last_tick = tick
	var keep: Array = []
	for p in _pending:
		if int(p.seq) == seq:
			keep.append(p)
			continue
		# A ballot that also ends the phase is both follow-ups at once.
		var kinds: Array = []
		if ticked and not p.refresh_done:
			kinds.append("refresh")
			p.refresh_done = true
		if is_vote and not p.vote_done:
			kinds.append("vote")
			p.vote_done = true
		for kind in kinds:
			var row: Dictionary = out.key(g, seq, cmd, "present_follow_" + kind)
			var n = g.w.by_id.get(p.listener)
			row.merge({"listener": p.listener, "target": p.target, "case_key": p.key, "presented_seq": p.seq,
				"alive": n != null and n.alive,
				"case_entry": _case_entry(g, p.listener, p.key, p.target),
				"judge": Judge.judge_rows(g, p.listener).get(p.target, {})})
			out.write("agency_presentation", row)
		if not (p.refresh_done and p.vote_done):
			keep.append(p)
	_pending = keep
