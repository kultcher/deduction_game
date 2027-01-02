## The Gainsayer's kept burden and the Rumormonger's reading come out at about Day 3, or as soon as something the town has heard bears on them (Michael,
## Dec 31 and Jan 1; docs/design/reveal_timing.md, sim/burden_relevance.gd):
##   - what contradicts or bears out each, and what the Burden would explain about a Rumormonger's two people;
##   - what doesn't count;
##   - the day it comes out anyway, sooner in a seven-person town;
##   - someone who has already spoken at a meeting speaks up again when it comes up;
##   - evil bluffing either keeps to the same.
## Real deals, found by who holds what. Burden claims are made by the game's own claim; where the town's record is written by hand, a comment says so.
extends SceneTree

const Gifts = preload("res://sim/gifts.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Relevance = preload("res://sim/burden_relevance.gd")
const Reveal = preload("res://sim/reveal_timing.gd")
const Gainsayer = preload("res://sim/roles/gainsayer.gd")
const Burdens = preload("res://sim/burdens.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")
const T = preload("res://sim/tuning.gd")

var _checks := 0
var _fails := 0

func check(ok: bool, label: String) -> void:
	_checks += 1
	if ok:
		print("PASS ", label)
	else:
		_fails += 1
		print("FAIL ", label)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	for kind in ["marked", "unrequited", "ill_omened"]:
		_rumour(kind)
	_delusional()
	_gainsayer()
	_days()
	_speaks_up()
	_bluffs()
	print("burden relevance: %d checks, %d failures" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)

## The default script with the gift in it, and with `burden` the only one on it where one is asked for.
static func _with(role: String, burden: String = "") -> Callable:
	return func():
		var s = ScriptDef.default_script()
		s.name = "Burden relevance test"
		if not role in s.town:
			s.town = s.town.map(func(r): return role if r == "surveyor" else r)
		s.forced = [role]
		if burden != "":
			s.secrets = [burden]
		return s

var _seeds: Dictionary = {}   # the town found for each Burden and size, so a second copy isn't searched for again

## A sound Rumormonger whose true reading is of `kind`, on day 1 with nothing said yet.
func _rumour_town(kind: String, npcs: int = 10) -> Dictionary:
	var f: Dictionary = Seeds.search(1, func(g):
		var n = g.w.living_with_role("rumormonger")
		if n == null or n.gift_broken() or n.claim_public:
			return {}
		var e: Array = n.info_log.filter(func(x): return str(x.get("role", "")) == "rumormonger" and str(x.data.secret) == kind and x["true"])
		return {"n": n, "e": e[0]} if not e.is_empty() else {}, npcs, _seeds.get(kind, Seeds.SEEDS_FROM), 120, _with("rumormonger", kind))
	if not f.is_empty():
		_seeds[kind] = f.seed
		f.g.w.phase = C.EVENING
		f.g.w.meeting = {"nominated": [], "block": "", "accusations": [], "pending": {}}
	return f

func _why(f: Dictionary) -> String:
	return Relevance.for_rumour(f.g.w, f.n, f.e)

func _rumour(kind: String) -> void:
	var f: Dictionary = _rumour_town(kind)
	check(not f.is_empty(), "%s: a Rumormonger who heard of it" % kind)
	if f.is_empty():
		return
	var w = f.g.w
	var pair: Array = f.e.data.pair
	var holder = w.by_id[pair.filter(func(id): return w.by_id[id].secret_mod == kind)[0]]
	var outsider = w.living().filter(func(m): return m != f.n and not m.id in pair)[0]
	var from: int = w.public_log.size()
	check(_why(f) == "" and Reveal.key_reading(w, f.n, "rumormonger") == 0.0, "%s: nothing said, nothing to answer" % kind)
	Burdens.claim(w, holder, kind, false, "test")
	check(_why(f) == "", "%s: told in private, it isn't known to the town" % kind)
	Burdens.claim(w, holder, kind, true, "test")
	check("one of the two claimed" in _why(f) and Reveal.key_reading(w, f.n, "rumormonger") >= T.Reveal.CLERK_CONFIRMED, "%s: its holder claiming it is" % kind)
	w.burden_claims.clear()   # taken back, for the next
	Burdens.claim(w, w.evil_team().filter(func(m): return not m.id in pair)[0], "marked" if kind != "marked" else "ill_omened", true, "test")
	check("someone claimed" in _why(f), "%s: and so is somebody else claiming another" % kind)
	w.burden_claims.clear()
	# The town's record is written by hand below: who was accused, read or nominated is all that matters here.
	w.public_event("accusation", [holder.id], outsider.id)
	check(_why(f) == "", "%s: a bare accusation of one of the two isn't it" % kind)
	w.public_event("reading", [holder.id], outsider.id)
	check((_why(f) != "") == (kind == "marked"), "%s: a reading against one of the two %s" % [kind, "is" if kind == "marked" else "isn't it"])
	w.public_log.resize(from)
	w.public_event("nomination", [holder.id], outsider.id)
	check((_why(f) != "") == (kind == "ill_omened"), "%s: one of the two nominated %s" % [kind, "is" if kind == "ill_omened" else "isn't it"])
	w.public_log.resize(from)
	# A watch's report, by hand on someone's log: told to the town, and not.
	var watch: Dictionary = {"role": "nightwatch", "day": 0, "shared": false, "fake": false, "data": {"who": holder.id, "out": true}}
	outsider.info_log.append(watch)
	check(_why(f) == "", "%s: a watch's sight of one of the two, kept back, isn't it" % kind)
	watch["shared"] = true
	check((_why(f) != "") == (kind == "unrequited"), "%s: told to the town, it %s" % [kind, "is" if kind == "unrequited" else "isn't it"])
	outsider.info_log.erase(watch)
	# The same from somebody dead, by hand: a Medium marks it shared at the hearth, and the town hears it only when the Medium tells it (Bailiff on #1788).
	watch["shared"] = true
	outsider.info_log.append(watch)
	var medium = w.living().filter(func(m): return m != f.n and m != outsider and not m.id in pair)[0]
	var hearth: Dictionary = {"role": "medium", "day": 1, "shared": false, "fake": false, "data": {"dead": outsider.id, "item": {"type": "reading", "entry": watch.duplicate(true)}}}
	medium.info_log.append(hearth)
	check(_why(f) == "", "%s: a dead watch's report, heard by the Medium alone, isn't it" % kind)
	hearth["shared"] = true
	check((_why(f) != "") == (kind == "unrequited"), "%s: told to the town by the Medium, it %s" % [kind, "is" if kind == "unrequited" else "isn't it"])
	medium.info_log.erase(hearth)
	outsider.info_log.erase(watch)
	# A dead Gainsayer's, the same way, against the very Burden.
	var said: Dictionary = {"role": "gainsayer", "day": 0, "shared": true, "fake": false, "data": {"secret": kind}}
	outsider.info_log.append(said)
	hearth = {"role": "medium", "day": 1, "shared": false, "fake": false, "data": {"dead": outsider.id, "item": {"type": "reading", "entry": said.duplicate(true)}}}
	medium.info_log.append(hearth)
	check(_why(f) == "", "%s: a dead Gainsayer's word, heard by the Medium alone, isn't it" % kind)
	hearth["shared"] = true
	check("Gainsayer" in _why(f), "%s: told to the town by the Medium, it is" % kind)
	medium.info_log.erase(hearth)
	outsider.info_log.erase(said)
	# And passed on by somebody they'd told, as a late relay writes it down (Codex on #1788).
	w.relayed_readings.append({"by": medium.id, "src": outsider.id, "entry": said})
	check("Gainsayer" in _why(f), "%s: a dead Gainsayer's word, passed on to the town, is" % kind)
	w.relayed_readings.clear()
	# Somebody calling on a neighbour is out too, so their own block counts (Codex on #1788).
	load("res://sim/social.gd").deliver_public_sighting(w, outsider, {"kind": "sighting", "subject": [holder.id], "source": outsider.id, "block": holder.home_block, "day": 0, "phase": C.NIGHT})
	check((_why(f) != "") == (kind == "unrequited"), "%s: one of the two seen out at night, by their own door, %s" % [kind, "is" if kind == "unrequited" else "isn't it"])

func _delusional() -> void:
	var f: Dictionary = _rumour_town("delusional")
	check(not f.is_empty(), "delusional: a Rumormonger who heard of it")
	if f.is_empty():
		return
	var w = f.g.w
	var pair: Array = f.e.data.pair
	var others: Array = w.living().filter(func(m): return m != f.n and not m.id in pair)
	w.public_event("reading", [others[0].id], pair[0])   # by hand, as above
	check(_why(f) == "", "delusional: a reading from one of the two that nobody disputes isn't it (%s)" % _why(f))
	w.public_event("clear", [others[0].id], others[1].id)
	check("disputes" in _why(f), "delusional: one that another's reading goes against is")
	# One passed on for the dead is theirs, not the teller's. A Seer's, by hand, as MindMeeting._late_relay keeps it (Codex on #1788).
	var seen: Callable = func(teller: String, src: String, yes: bool) -> void:
		w.relayed_readings.append({"by": teller, "src": src, "entry": {"role": "seer", "day": 0, "data": {"pair": [others[0].id, others[3].id], "yes": yes}}})
	w.public_log = w.public_log.filter(func(ev): return not str(ev.kind) in ["reading", "clear"])
	w.public_event("clear", [others[0].id], others[1].id)
	seen.call(pair[0], others[2].id, true)
	check(_why(f) == "", "delusional: a disputed reading one of them only passed on isn't")
	w.relayed_readings.clear()
	w.public_log = w.public_log.filter(func(ev): return str(ev.kind) != "clear")
	w.public_event("reading", [others[0].id], pair[0])
	seen.call(others[1].id, others[2].id, false)
	check("disputes" in _why(f), "delusional: a dead person's reading, passed on, that clears whom one of them accused is")
	# "Not the Demon" and "one of these is a Minion" can both be true.
	w.relayed_readings.clear()
	w.public_log = w.public_log.filter(func(ev): return not str(ev.kind) in ["reading", "clear"])
	w.public_event("reading", [others[0].id], pair[0], {"reading": {"role": "archivist", "src": pair[0]}})
	w.public_event("clear", [others[0].id], others[1].id, {"demon_only": true})
	check(_why(f) == "", "delusional: called a Minion by one of them and not the Demon by another isn't a dispute")
	w.public_event("clear", [others[0].id], others[1].id, {"minion_only": true})
	check("disputes" in _why(f), "delusional: and no Minion by another is")
	w.relayed_readings.clear()
	# A Medium's word of a dead person's reading is theirs too, whether it accuses or clears (Codex on #1795). Put on record as the meeting does it.
	var medium_says: Callable = func(teller: String, dead: String, yes: bool) -> void:
		var e: Dictionary = {"role": "medium", "day": 1, "shared": true, "fake": false, "data": {"dead": dead, "item": {"type": "reading",
			"entry": {"role": "seer", "day": 0, "data": {"pair": [others[0].id, others[3].id], "yes": yes}}}}}
		w.by_id[teller].info_log.append(e)
		w.public_event("reading", Gifts.implicated(e), teller, {"reading": Gifts.identity(teller, e)})
		w.public_event("clear", Gifts.clears(e), teller)
	for yes in [true, false]:
		var what: String = "accusing" if yes else "clearing"
		for theirs in [false, true]:   # whether the dead reader is one of the two, or the Medium is
			w.public_log = w.public_log.filter(func(ev): return not str(ev.kind) in ["reading", "clear"])
			var teller = others[2] if theirs else w.by_id[pair[0]]
			medium_says.call(teller.id, pair[0] if theirs else others[2].id, yes)
			w.public_event("clear" if yes else "reading", [others[0].id], others[1].id)
			check(("disputes" in _why(f)) == theirs, "delusional: a disputed %s reading a Medium gave them is %s (%s)" % [what, "the dead one's of the two" if theirs else "not the Medium's own", _why(f)])
			teller.info_log.pop_back()

## A sound Gainsayer with its burden kept back, on day 1.
func _gainsayer_town(npcs: int = 10) -> Dictionary:
	var f: Dictionary = Seeds.search(1, func(g):
		var n = g.w.living_with_role("gainsayer")
		return {"n": n} if n != null and not n.gift_broken() and n.secret_mod == "" and Gainsayer.holding(n) else {}, npcs, _seeds.get(npcs, Seeds.SEEDS_FROM), 60, _with("gainsayer"))
	if not f.is_empty():
		_seeds[npcs] = f.seed
		f.g.w.phase = C.EVENING
		f.g.w.meeting = {"nominated": [], "block": "", "accusations": [], "pending": {}}
		f["kept"] = str(f.n.dialogue_memory[Gainsayer.HELD].secret)
	return f

func _gainsayer() -> void:
	var f: Dictionary = _gainsayer_town()
	check(not f.is_empty(), "a Gainsayer keeping its burden back")
	if f.is_empty():
		return
	var w = f.g.w
	check(Gainsayer.release_cause(w, f.n).is_empty(), "with nothing said, it keeps it")
	var liar = w.evil_team()[0]
	var other: String = w.case_script.secrets.filter(func(k): return k != f.kept and k != "delusional")[0]
	Burdens.claim(w, f.n, other, true, "test")
	check(Gainsayer.release_cause(w, f.n).is_empty(), "its own claim doesn't bring it out")
	Burdens.claim(w, liar, other, false, "test")
	check(Gainsayer.release_cause(w, f.n).is_empty(), "nor one told in private")
	Burdens.claim(w, liar, other, true, "test")
	var cause: Dictionary = Gainsayer.release_cause(w, f.n)
	check("bears out" in str(cause.get("why", "")) and cause.key == "few" and cause.by == "", "another burden claimed does, and it speaks of nobody's claim")
	Burdens.claim(w, liar, f.kept, true, "test")
	cause = Gainsayer.release_cause(w, f.n)
	check(cause.key == "claimed" and cause.by == liar.id, "that burden claimed comes first, and it answers who claimed it")

func _days() -> void:
	for npcs in [10, 7]:
		var f: Dictionary = _gainsayer_town(npcs)
		check(not f.is_empty(), "%d people: a Gainsayer keeping its burden back" % npcs)
		if f.is_empty():
			continue
		var last: int = 3 if npcs == 10 else 2
		f.g.w.day = last - 1
		check(Gainsayer.release_cause(f.g.w, f.n).is_empty(), "%d people: it keeps it on day %d" % [npcs, last - 1])
		f.g.w.day = last
		check(not Gainsayer.release_cause(f.g.w, f.n).is_empty(), "%d people: and tells it by day %d" % [npcs, last])

## The Rumormonger has spoken already, and then one of its two claims the Burden: it's given another turn, once.
func _speaks_up() -> void:
	var f: Dictionary = _rumour_town("marked")
	if f.is_empty():
		return
	var w = f.g.w
	var pair: Array = f.e.data.pair
	var holder = w.by_id[pair.filter(func(id): return w.by_id[id].secret_mod == "marked")[0]]
	var rest: Array = w.living().filter(func(m): return m != f.n and m != holder)
	var st: Dictionary = MindMeeting.testimony_start(w)
	st["speakers"] = [f.n, holder] + rest
	st["i"] = 2
	st["spoke_ids"] = {f.n.id: true, holder.id: true}
	st["bears"] = Relevance.holders(w)
	check(st.bears.is_empty(), "nobody had anything to answer as the meeting opened")
	var told: Dictionary = Burdens.claim(w, holder, "marked", true, "test")
	MindMeeting._queue_reactions(w, st, holder, [told.fact])
	check(st["speakers"][2] == f.n and st["reactive"].has(f.n.id), "having spoken already, it speaks up when one of its two claims the Burden")
	MindMeeting._sync_testimony_ctx(w, st)
	check(MindMeeting._public_claim_decision(w, f.n) == "rumormonger", "and comes out with what it knows")
	st["reactive"].erase(f.n.id)
	st["speakers"] = [f.n, holder] + rest
	MindMeeting._queue_reactions(w, st, holder, [told.fact])
	check(not st["reactive"].has(f.n.id), "once a meeting")
	w.defer_beliefs = false

## Evil bluffing the Rumormonger. The bluff and its made-up reading are placed, as the plan deals other bluffs too; the claim is a good holder's own.
func _bluffs() -> void:
	var f: Dictionary = _rumour_town("marked")
	if f.is_empty():
		return
	var w = f.g.w
	var liar = w.evil_team()[0]
	w.evil_plan["bluffs"][liar.id] = "rumormonger"
	var goods: Array = w.living_good().filter(func(m): return m != f.n and m.secret_mod == "")
	liar.claim_public = false
	liar.info_log = [{"role": "rumormonger", "day": 0, "text": "test", "fake": true, "shared": false, "data": {"pair": [goods[0].id, goods[1].id], "secret": "marked"}}]
	check(Reveal.key_reading(w, liar, "rumormonger") == 0.0 and not Relevance.bears(w, liar), "a bluffer waits as a real one would")
	var holder = w.living_good().filter(func(m): return m.secret_mod == "marked")[0]
	Burdens.claim(w, holder, "marked", true, "test")
	check(Reveal.key_reading(w, liar, "rumormonger") > 0.0 and Relevance.bears(w, liar), "and comes out when a real one would")
