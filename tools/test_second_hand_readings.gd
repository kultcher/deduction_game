## A reading heard only second-hand (Michael, Dec 23; SharedLedger.passers): where everyone who passed it on
## is evil, they may have made it up, whoever it's about, so it says nothing of its reader.
## Checks:
##   - who the listener heard it from: a late relay before the town, in private, from two people, from the
##     reader first and then someone else, from the reader last, and through the player;
##   - the judge gets it on the card, and a reading heard from its reader is judged as before;
##   - with two passers, it's made up only where both are evil, and each says so in the role check too;
##   - across the judge's whole weighing, a reading made up by its passer tells no two towns apart (not its
##     words, its reader's gift, or its reader having claimed one; Codex on #1376);
##   - seed 3003: the Demon tells the town the late Nisha gave them an Augur reading, and the real Augur,
##     Isolde, no longer takes Nisha for the liar.
##   godot --headless --path . --script res://tools/test_second_hand_readings.gd
extends SceneTree

const Social = preload("res://sim/social.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")
const Ledger = preload("res://workshop/shared_ledger.gd")
const Roles = preload("res://workshop/role_constraints.gd")
const Connections = preload("res://workshop/connections.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Solver = preload("res://workshop/solver.gd")
const Caches = preload("res://workshop/caches.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_heard_from()
	_masks()
	_seed_3003()
	print("Second-hand readings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


static func _passers(l, eid: String, presentations: Dictionary = {}, owners: Array = []) -> Dictionary:
	var receipts: Dictionary = l.ledger[eid].meta.workshop_receipts
	var fact: Dictionary = receipts.values()[0]
	return Ledger.passers(fact, ["reading:" + eid] + owners, l.ledger, presentations, l.id)


## The card for reading `eid` as the judge holds it for `l`.
static func _card(g, l, eid: String) -> Dictionary:
	var rid: String = str(l.ledger[eid].meta.workshop_receipts.keys()[0])
	var found: Array = g._workshop_plans.get(l.id + ":good", {}).get("prepared", {}).get("view", {}).get("cards", []).filter(func(c): return str(c.id) == rid)
	return found[0] if not found.is_empty() else {}


## Setup only: a living good soul with a true reading of its own that one living good soul hasn't heard, and an
## evil soul and another good one who could pass it on.
func _heard_from() -> void:
	var f: Dictionary = Seeds.search(2, func(g):
		var w = g.w
		var evil: Array = w.living().filter(func(x): return x.is_evil())
		for r in w.living_good():
			if not (str(r.role) in ["surveyor", "dowser", "augur", "chronicler", "seer", "archivist"]) or r.info_log.is_empty():
				continue
			var e: Dictionary = r.info_log[-1]
			if str(e.get("role", "")) != str(r.role) or bool(e.get("shared", false)):
				continue
			var rest: Array = w.living_good().filter(func(x): return x != r)
			for l in rest:
				if not l.ledger.has(Mind.info_eid(r.id, e)) and not evil.is_empty() and rest.size() >= 2:
					return {"reader": r.id, "listener": l.id, "evil": evil[0].id, "good": rest.filter(func(x): return x != l)[0].id}
		return {})
	check(not f.is_empty(), "a deal with a reading to pass on")
	if f.is_empty():
		return
	var g = f.g
	var w = g.w
	var r = w.by_id[f.reader]
	var l = w.by_id[f.listener]
	var a = w.by_id[f.evil]
	var b = w.by_id[f.good]
	var e: Dictionary = r.info_log[-1]
	var eid: String = Mind.info_eid(r.id, e)
	var blank: Dictionary = l.ledger.duplicate(true)

	Mind.apply_info(w, l, r, e, 0.5, a.id, false, true)
	check(_passers(l, eid).keys() == [a.id], "a late relay before the town, never heard from the reader: heard only from the one who told it")
	var eff: Dictionary = Seeds.cards_effect(g, l.id, [r.id, a.id], func(c): return str(c.id) == str(l.ledger[eid].meta.workshop_receipts.keys()[0]), func(c): c.erase("passed_by"))
	check(_card(g, l, eid).get("passed_by", {}).keys() == [a.id], "the judge's card says who passed it on")
	check(not eff.is_empty() and int(eff.dropped) == 1, "the judge holds it")
	Mind.apply_info(w, l, r, e, 0.5, b.id)
	check(_passers(l, eid).size() == 2, "passed on by a second person: both")
	Mind.apply_info(w, l, r, e, 0.5, r.id)
	check(_passers(l, eid).is_empty(), "then told by the reader too: heard from its reader")
	Seeds.cards_effect(g, l.id, [r.id], func(_c): return false)
	check(not _card(g, l, eid).is_empty() and not _card(g, l, eid).has("passed_by"), "and the judge's card is as it was before the rule")

	l.ledger = blank.duplicate(true)
	Mind.apply_info(w, l, r, e, 0.5, "", false, true)
	Mind.apply_info(w, l, r, e, 0.5, a.id, false, true)
	check(_passers(l, eid).is_empty(), "told the town by the reader, then repeated by someone else: heard from its reader")

	# Private gossip, down the game's own path: it tells the reader's gift too, as the same receipt (Codex on #1376).
	# The reader is made dead for the telling, as only a dead reader's name goes with a reading passed on.
	l.ledger = blank.duplicate(true)
	var item := {"kind": "reading", "entry": e, "from": r.id, "about": r.id, "key": "relay:reading:%s:%s:%d" % [r.id, e.role, int(e.day)], "relay": true}
	r.alive = false
	Social._deliver(w, a, l, item)
	r.alive = true
	var claim_eid: String = "claim:" + Mind.claim_eid(r.id, str(e.role))
	check(l.ledger.has(eid) and l.ledger.has(Mind.claim_eid(r.id, str(e.role))) and _passers(l, eid, {}, [claim_eid]).keys() == [a.id], "gossip about the dead: heard only from the one who told it, though it tells their gift too")
	l.ledger = blank.duplicate(true)
	Social._deliver(w, r, l, {"kind": "reading", "entry": e, "from": r.id, "about": r.id, "key": "reading:%s:%s:%d" % [r.id, e.role, int(e.day)]})
	check(l.ledger.has(eid) and _passers(l, eid, {}, [claim_eid]).is_empty(), "told in private by the reader: theirs")

	l.ledger = blank.duplicate(true)
	Mind.apply_info(w, l, r, e, 0.5, a.id)
	var fact: Dictionary = l.ledger[eid].meta.workshop_receipts.values()[0]
	var heard := func(via: String) -> Dictionary:
		var shown: Dictionary = fact.duplicate(true)
		shown["disclosures"] = [{"at": {"day": w.day, "phase": "afternoon"}, "via": via, "public": false}]
		return {"5": {"evidence": [shown]}}
	check(_passers(l, eid, heard.call(b.id), ["case:5"]).size() == 2, "the player heard it from a third person: two passers")
	check(_passers(l, eid, heard.call(r.id), ["case:5"]).is_empty(), "the player heard it from the reader: not second-hand")


## Two passers: made up only where both are evil, and someone turned by a curse counts only if they said it then.
func _masks() -> void:
	var people: Array = ["p", "q", "r"].map(func(i): return {"id": i})
	var card := {"kind": "report", "source": "r", "passed_by": {"p": {"day": 2, "phase": "evening"}, "q": {"day": 3, "phase": "evening"}}}
	var plain: PackedInt32Array = Roles.passed_masks({"people": people}, card)
	check(not Roles.passers_evil({"evil": 1}, plain) and not Roles.passers_evil({"evil": 6}, plain) and Roles.passers_evil({"evil": 3}, plain), "made up only where every passer is evil")
	var cursed: PackedInt32Array = Roles.passed_masks({"people": people, "chronology": {"curse": {"from": 12, "until": 16}}}, card)
	check(Roles.passers_evil({"evil": 1, "converted": 1}, cursed) and not Roles.passers_evil({"evil": 2, "converted": 0}, cursed), "a turned soul could make it up only while turned")
	check(Roles.passed_masks({"people": people}, {"kind": "report", "source": "r"})[0] == 0, "a reading heard from its reader has no passers")


## Historical (Quill, Dec 23; seed 3003 at d7861dd8): Isolde's own judgement at the height of her suspicion of Nisha.
func _seed_3003() -> void:
	var packed: PackedByteArray = FileAccess.get_file_as_bytes("res://tests/fixtures/seed_3003/isolde_day3_judge_inputs.bin.gz").decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	var path: String = "user://seed_3003_inputs.bin"
	var o = FileAccess.open(path, FileAccess.WRITE)
	o.store_buffer(packed)
	o.close()
	var i = FileAccess.open(path, FileAccess.READ)
	var a: Array = i.get_var()
	i.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var told: Array = a[0].cards.filter(func(c): return c.kind == "report" and str(c.source) == "nisha" and str(c.get("provenance", {}).get("via", "")) == "lian")
	_weights(a, told[0] if not told.is_empty() else {})
	_says_nothing(a)
	check(told.size() == 1, "seed 3003 still holds the late Nisha's Augur reading, told by Lian")
	if told.size() != 1:
		return
	var before: Dictionary = _judge(a)
	told[0]["passed_by"] = {"lian": {"day": 3, "phase": "evening"}}
	var after: Dictionary = _judge(a)
	told[0]["passed_by"] = {"lian": {"day": 3, "phase": "evening"}, "dorian": {"day": 3, "phase": "evening"}}
	var both: Dictionary = _judge(a)
	print("  Nisha %.2f -> %.2f, Lian %.2f -> %.2f; also passed on by Dorian: Nisha %.2f, Lian %.2f, Dorian %.2f" % [before.nisha, after.nisha, before.lian, after.lian, both.nisha, both.lian, both.dorian])
	check(before.nisha > 0.7, "taken as Nisha's own words, Isolde blames Nisha")
	check(after.nisha < 0.2, "heard only from Lian, Isolde no longer does")
	check(after.lian > before.lian, "and suspects Lian more")
	check(both.nisha > after.nisha, "with an unlikely liar passing it on as well, Nisha is suspected more than with Lian alone")


## A count's or a forgotten place's own weight (who may be Marked, whose street it is) says nothing either where the
## reading was made up. The weight here is a stand-in: only which towns it reaches is checked.
func _weights(a: Array, card: Dictionary) -> void:
	if card.is_empty():
		return
	var cc: Dictionary = CaseEval.compile(a[0], a[0].cards.filter(func(c): return c.id == card.id), a[1])
	var which: Array = range(cc.rep.size())
	var weigh := func(cards: Array) -> PackedFloat64Array:
		var w := PackedFloat64Array()
		w.resize(which.size())
		w.fill(pow(0.35, cards.size()))
		return w
	# The Augur's own factor, read with that day's sightings (Codex on #1376).
	var day_cards: Array = a[0].cards.filter(func(c): return c.id == card.id or (c.kind == "location" and int(c.get("day", -1)) == int(card.observed_at.day)))
	var moved := func(passed_by: Dictionary, held: Array) -> Dictionary:
		var cs: Array = held.duplicate(true)
		for c in cs:
			if c.id == card.id and not passed_by.is_empty():
				c["passed_by"] = passed_by
		var dc: Dictionary = CaseEval.compile(a[0], cs, a[1])
		return dc
	# Each town's weight from where people were seen, with the reading, with it passed on, and without it.
	var own_words: Dictionary = moved.call({}, day_cards)
	var passed_on: Dictionary = moved.call({"lian": {"day": 3, "phase": "evening"}}, day_cards)
	var without: Dictionary = moved.call({}, day_cards.filter(func(c): return c.id != card.id))
	var towns: Array = Solver.universe(a[0])
	var bit: int = 1 << Solver.person_index(a[0], "lian")
	var at := func(dc: Dictionary, i: int) -> float:
		return float(dc.move[dc.class_of[i]])
	var some: bool = false
	var right: bool = true
	for i in range(towns.size()):
		if absf(at.call(own_words, i) - at.call(without, i)) > 1e-9:
			some = true
		right = right and absf(at.call(passed_on, i) - at.call(without if int(towns[i].evil) & bit != 0 else own_words, i)) < 1e-9
	check(some and right, "an Augur's reading passed on says nothing of where evil was in the towns where Lian is evil, and all it did elsewhere")
	var second: Dictionary = card.duplicate()
	second["passed_by"] = {"lian": {"day": 3, "phase": "evening"}}
	var got: PackedFloat64Array = CaseEval._weigh_heard(a[0], cc, which, [card, second], weigh)
	var lian: int = 1 << Solver.person_index(a[0], "lian")
	var u: Array = Solver.universe(a[0])
	var made_up: int = which.filter(func(x): return int(u[cc.rep[x]].evil) & lian != 0).size()
	check(made_up > 0 and made_up < which.size() and which.all(func(x): return absf(got[x] - (0.35 if int(u[cc.rep[x]].evil) & lian != 0 else 0.35 * 0.35)) < 1e-9),
		"a second-hand reading's own weight counts for nothing in the towns where Lian is evil, and the first-hand one's always does")


## Each reading Isolde holds from someone else, as if one other person had passed it on: among the towns where that
## person is evil, the judge weighs every one the same as if the reading had never been heard. Held alone, since what
## one reading rules out changes how likely the others were by chance. Night Watch lists, Lamplighter counts and
## Monitor reports are left out: where people walked is weighed apart, and doesn't know who passed a reading on yet.
func _says_nothing(a: Array) -> void:
	var me: String = str(a[2].get("id", a[2].get("knowledge", {}).get("self", "")))
	var view: Dictionary = a[0]
	var towns: Array = Solver.universe(view)
	var tried: Dictionary = {}
	var wrong: Array = []
	var moved: int = 0
	var none: PackedFloat64Array = _worlds(a, [])
	for id in a[3]:
		var found: Array = view.cards.filter(func(c): return c.id == id and c.kind == "report" and str(c.source) != me and not c.get("quoted", false) \
			and not c.get("testimony_only", false) and not c.has("relay_source") and not c.role in ["nightwatch", "lamplighter", "monitor"])
		if found.is_empty():
			continue
		var card: Dictionary = found[0]
		for p in view.people:
			if str(p.id) in [me, str(card.source)]:
				continue
			card["passed_by"] = {str(p.id): {"day": 3, "phase": "evening"}}
			var with: PackedFloat64Array = _worlds(a, [id])
			card.erase("passed_by")
			var bit: int = 1 << Solver.person_index(view, str(p.id))
			var lo: float = INF
			var hi: float = 0.0
			for i in range(towns.size()):
				if int(towns[i].evil) & bit == 0 or none[i] <= 0.0:
					continue
				lo = minf(lo, with[i] / none[i])
				hi = maxf(hi, with[i] / none[i])
			tried[card.role] = true
			moved += int(hi > 0.0)
			if hi - lo > 1e-6 * hi:
				wrong.append("%s's %s passed on by %s: %.4f to %.4f" % [card.source, card.role, p.id, lo, hi])
	print("  passed on: %s, %d weighings" % [", ".join(PackedStringArray(tried.keys())), moved])
	check(moved > 0 and wrong.is_empty(), "a reading its passer made up tells no two towns apart %s" % str(wrong.slice(0, 4)))


## The judge's weight on every town, holding `held`.
func _worlds(a: Array, held: Array) -> PackedFloat64Array:
	Caches.clear_all()
	var q: Dictionary = Solver.empty_case()
	q.cards = held.duplicate()
	q.conclusion = {"type": "evil", "target": str(a[0].people[0].id), "at": a[0].get("alignment_epoch", "")}
	CaseEval.capture_worlds = true
	CaseEval.captured = []
	CaseEval.evaluate(a[0], q, a[2])
	CaseEval.capture_worlds = false
	var out: PackedFloat64Array = CaseEval.captured[-1].worlds if not CaseEval.captured.is_empty() else PackedFloat64Array()
	CaseEval.captured = []
	return out


func _judge(a: Array) -> Dictionary:
	Caches.clear_all()
	var b: Array = a.duplicate(true)
	return Connections.refresh(b[0], b[1], b[2], b[3], b[4]).judge_posterior
