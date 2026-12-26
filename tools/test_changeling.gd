## The Changeling (docs/design/changeling.md; Michael, Dec 6): one stolen face a night on every
## block. The sim shows the face to whoever glimpses it and the real walker to a Vigil and the
## Monitor; the judge treats a glimpse as possibly the face, once a night, only on its scripts.
##   godot --headless --path . --script res://tools/test_changeling.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Activity = preload("res://workshop/live_activity.gd")
const History = preload("res://workshop/live_history.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Caches = preload("res://workshop/caches.gd")
const SolverBackend = preload("res://workshop/solver_backend.gd")
const Tuning = preload("res://sim/tuning.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")
const BorrowedFace = preload("res://sim/borrowed_face.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	call_deferred("_main")

func _main() -> void:
	_sim()
	_no_threat_from_own_face()
	_rules()
	_judge()
	_face_estimate()
	_borrowed_face()
	print("Changeling: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)

## "Who was wearing their face?" (Michael, Dec 10; playtest 73881): a witness telling of someone
## proven innocent wonders aloud, once a night, good or evil alike.
func _borrowed_face() -> void:
	var g = _dealt()
	var w = g.w
	w.day = 3
	var n = w.living_good()[0]
	var v = w.living_good().filter(func(o): return o != n and not bool(C.ROLES[o.role].get("night_walk", false)))[0]
	var glimpse: Dictionary = {"kind": "saw", "who": v.id, "loc": "", "block": n.home_block, "day": 1, "phase": C.NIGHT, "how": "window", "detail": "street"}
	for person in w.npcs:
		person.dialogue_memory = {}
	n.beliefs = [glimpse]
	n.told_to = {}
	n.claimed_role = ""
	n.claim_public = false
	n.secret_mod = ""
	# Sure to volunteer what it saw.
	n.traits.discretion = 0.0
	n.traits.confidence = 1.0
	# The town knows their gift, one that stays at home.
	v.claimed_role = v.role
	v.claim_public = true
	check(BorrowedFace.after(w, n, [glimpse]).is_empty(), "nobody wonders about someone not proven innocent")
	# The Demon takes them the next night, as World does it.
	v.alive = false
	w.day = 2
	w.public_event("demon_death", [v.id], "town")
	w.day = 3
	var lines: Array = []
	var facts: Array = []
	Mind._volunteer_night_sightings(w, n, lines, facts)
	var heard: Array = lines.filter(func(l): return "proven good" in str(l.get("statement", "")))
	check(heard.size() == 1 and lines.back() == heard[0] and v.name in str(heard[0].text), "telling the town of it, the witness wonders who wore that face (%s)" % [lines.map(func(l): return l.text)])
	check(facts.size() == 1 and facts[0] == Mind.sighting_report(w, n, glimpse, 1).fact, "the card is the plain sighting")
	check(BorrowedFace.after(w, n, [glimpse]).is_empty(), "said once for that night")
	var night2: Dictionary = glimpse.merged({"day": 2}, true)
	check(BorrowedFace.after(w, n, [night2]).size() == 1, "another night is another line")
	var evil = w.evil_team()[0]
	check(BorrowedFace.after(w, evil, [glimpse]).size() == 1, "an evil witness says it too, so the line proves nobody good")
	# What would explain it, each from a fresh memory.
	var wonders: Callable = func(b: Dictionary) -> bool:
		n.dialogue_memory = {}
		return not BorrowedFace.after(w, n, [b]).is_empty()
	check(wonders.call(glimpse), "with nothing to explain it, they wonder")
	check(not wonders.call(glimpse.merged({"detail": "leaving_home"}, true)), "not when seen leaving their own house: that was really them")
	n.known_claims[v.id] = {"role": "lamplighter", "readings": []}
	check(not wonders.call(glimpse), "nor when the witness heard them claim a gift that walks")
	# v fell on night 2 here, so a Medium had nobody to visit on night 1 or 2, and did on night 3.
	n.known_claims[v.id] = {"role": "medium", "readings": []}
	check(wonders.call(glimpse), "but a Medium had nobody to visit before the first kill, so they wonder")
	check(BorrowedFace.walks_on(w, "medium", 3) and not BorrowedFace.walks_on(w, "medium", 2) and not BorrowedFace.walks_on(w, "confessor", 0) and BorrowedFace.walks_on(w, "lamplighter", 0), "each gift walks only on its own nights")
	n.known_claims.erase(v.id)
	v.claim_public = false
	check(not wonders.call(glimpse), "nor when they never claimed a gift: they may have been a secret walker")
	v.claim_public = true
	# A Confessor's reading of the one it met that night (Codex on #912), as confessor.gd records it.
	var met: Dictionary = {"role": "confessor", "day": 1, "text": "", "data": {"target": v.id, "good": true}}
	var log_before: Array = n.info_log
	n.info_log = [met]
	check(not wonders.call(glimpse), "nor when the witness is the Confessor who met them that night")
	check(wonders.call(night2), "but a summons on another night explains nothing")
	n.info_log = log_before
	var confessor = w.living_good().filter(func(o): return o != n)[0]
	var cf_log: Array = confessor.info_log
	confessor.info_log = [met]
	check(wonders.call(glimpse), "a summons kept secret changes nothing")
	n.known_claims[confessor.id] = {"role": "confessor", "readings": [met]}
	check(not wonders.call(glimpse), "nor when the Confessor told the witness of it")
	n.known_claims.erase(confessor.id)
	confessor.info_log = cf_log
	v.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "home": false, "public": true, "source": v.id}}
	check(not wonders.call(glimpse), "nor when they owned to being out that night before the town")
	v.dialogue_memory.erase("night_accounts")
	var bell = w.evil_team()[1]
	bell.dialogue_memory = {"fake_toll_night": 1}
	check(wonders.call(glimpse), "a toll nobody has told of changes nothing")
	bell.dialogue_memory["toll_told_public"] = true
	check(not wonders.call(glimpse), "nor on a night a Sexton says the bell tolled, true or not")
	bell.dialogue_memory = {}
	# A real toll, told to the town, by a Sexton a curse later turned: still known (Codex on #912).
	var keep_bell: Array = [bell.role, bell.gift_used, w.sexton_tolled_night]
	bell.role = "sexton"
	bell.gift_used = true
	w.sexton_tolled_night = 1
	bell.dialogue_memory = {"toll_told_public": true}
	check(bell.is_evil() and not wonders.call(glimpse), "nor on a night a Sexton truly tolled, though a curse turned it since")
	bell.role = keep_bell[0]
	bell.gift_used = keep_bell[1]
	w.sexton_tolled_night = keep_bell[2]
	bell.dialogue_memory = {}
	var minions: Array = w.case_script.minions
	w.case_script.minions = minions.filter(func(m): return m != "changeling")
	check(not wonders.call(glimpse), "nor with no Changeling on the script")
	w.case_script.minions = minions
	# An Unrequited's visits, told to the town, explain it; once its spell broke before the town
	# they stopped, from that night (Beadle on #912).
	var keep_mod: String = v.secret_mod
	v.secret_mod = "unrequited"
	v.secret_public = true
	check(not wonders.call(glimpse), "nor when they're known to slip out to an unrequited love")
	v.secret_public = false
	check(wonders.call(glimpse), "a secret nobody told the witness explains nothing")
	n.known_secrets[v.id] = v.id
	check(not wonders.call(glimpse), "but one confided to the witness does (Codex on #912)")
	n.known_secrets.erase(v.id)
	v.secret_public = true
	v.dialogue_memory["unrequited_spell_broken"] = true
	v.dialogue_memory["unrequited_spell_broken_day"] = 2
	check(not wonders.call(glimpse), "the spell broke only on day 2: on night 1 the visits still went on")
	v.dialogue_memory["unrequited_spell_broken_day"] = 1
	check(wonders.call(glimpse), "broken on day 1, the visits had stopped by night 1: they wonder")
	v.dialogue_memory.erase("unrequited_spell_broken")
	v.dialogue_memory.erase("unrequited_spell_broken_day")
	v.secret_mod = keep_mod
	v.secret_public = false
	# A Revenant's curse may turn the living, never the dead (Beadle on #912).
	w.public_event("curse", [evil.id], evil.id)
	check(wonders.call(glimpse), "a Demon victim stays proven after a curse: the dead can't be turned")
	var sv = w.living_good().filter(func(o): return o != n and o != confessor)[0]
	var keep_claim: Array = [sv.claimed_role, sv.claim_public]
	sv.claimed_role = v.role
	sv.claim_public = true
	var sv_glimpse: Dictionary = glimpse.merged({"who": sv.id}, true)
	w.public_event("martyr_declared", [sv.id], evil.id, {"saved": true})
	check(wonders.call(sv_glimpse), "saved by a Martyr after the curse: proven")
	w.public_event("curse", [evil.id], evil.id)
	check(not wonders.call(sv_glimpse), "a curse after the save may have turned them: not proven")
	# A ward announced is the same: they're alive, so a later curse may turn them (Codex on #912).
	w.public_event("ward_announced", [sv.id], sv.id)
	check(wonders.call(sv_glimpse), "the Demon's attack on them stopped, after the curse: proven")
	w.public_event("curse", [evil.id], evil.id)
	check(not wonders.call(sv_glimpse), "a curse after the ward may have turned them: not proven")
	sv.claimed_role = keep_claim[0]
	sv.claim_public = keep_claim[1]


## The Default script with a Changeling forced in.
static func _script():
	var sc = ScriptDef.default_script()
	sc.minions.append("changeling")
	sc.forced = sc.forced + ["changeling"]
	return sc

func _case(seed_v: int) -> Game:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, 10, _script())
	return g

## A fresh 10-person deal with a living Changeling, found by fixture_seeds' range rather than
## one named seed (Codex on #780).
func _dealt() -> Game:
	for seed_v in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + Seeds.SEEDS_COUNT):
		var g: Game = _case(seed_v)
		if g.w.living_with_role("changeling") != null:
			return g
	return _case(Seeds.SEEDS_FROM)

## Playtest 73881: evil knows whose face its own Changeling wore, so a glimpse of that face
## out beside it is no threat. The walker note stays, for framing.
func _no_threat_from_own_face() -> void:
	var g = _dealt()
	var w = g.w
	var cl = w.living_with_role("changeling")
	var mate = w.evil_team().filter(func(m): return m != cl)[0]
	var goods: Array = w.living_good()
	mate.out_last_night = true
	mate.night_block = C.BLOCKS.keys()[0]
	w.changeling_face = goods[0].id
	# Glimpses as _night_sightings writes them; its own test in _sim shows that it marks the disguise.
	var glimpse: Callable = func(who, really: String) -> Dictionary:
		var b: Dictionary = {"kind": "saw", "who": who.id, "loc": "", "block": mate.night_block, "day": w.day, "phase": C.NIGHT, "how": "street"}
		if really != "":
			b["really"] = really
		return b
	mate.beliefs.append(glimpse.call(goods[0], cl.id))
	mate.beliefs.append(glimpse.call(goods[1], ""))
	mate.intel.clear()
	Evil.gather_night_intel(w)
	var threats: Array = mate.intel.values().filter(func(i): return i["kind"] == "threat").map(func(i): return i["about"])
	var walkers: Array = mate.intel.values().filter(func(i): return i["kind"] == "walker").map(func(i): return i["about"])
	check(not goods[0].id in threats and goods[1].id in threats, "the Changeling's face is no threat, a real glimpse is (%s)" % [threats])
	check(goods[0].id in walkers, "the face stays a sighting evil can frame with")
	# The face's real owner out that night, seen unmasked, is still a threat (Codex on PR 896).
	mate.beliefs.append(glimpse.call(goods[0], ""))
	mate.intel.clear()
	Evil.gather_night_intel(w)
	threats = mate.intel.values().filter(func(i): return i["kind"] == "threat").map(func(i): return i["about"])
	check(goods[0].id in threats, "the real person behind the stolen face still counts as a threat (%s)" % [threats])

func _sim() -> void:
	var g = _dealt()
	var w = g.w
	var cl = w.living_with_role("changeling")
	check(cl != null, "a forced Changeling is dealt")
	if cl == null:
		return
	# Ready since the Breathstealer became a Demon and left the Minions (Michael, Dec 6): it fills
	# the Default script's fourth Minion and is dealt in normal games.
	check(ScriptDef.status_of("changeling") == "ready" and "changeling" in ScriptDef.default_minions(), "it is on the Default script")
	var faces: Dictionary = {}
	var named_self: int = 0
	var self_off_home: int = 0
	var face_seen: int = 0
	var off_face: int = 0
	var vigil_block: String = cl.home_block
	for night in range(40):
		for n in w.npcs:
			n.beliefs = []
		w.player_vigil = vigil_block
		w._night_movement("", "", null, "")
		var tour: Array = w.night_walkers.filter(func(x): return x["id"] == cl.id)
		if night == 0:
			check(tour.size() == 1 and tour[0]["path"].size() == C.BLOCKS.size(), "it walks every block, once")
			check(w.changeling_face != "" and w.changeling_face != cl.id, "it wears someone else's face")
		w._night_sightings()
		faces[w.changeling_face] = true
		check(cl.id in w.player_vigil_seen, "a Vigil on its door sees the real walker") if night == 0 else null
		var others_out: bool = w.night_walkers.size() > 1
		for n in w.npcs:
			for b in n.beliefs:
				if str(b.get("kind", "")) != "saw":
					continue
				if b.who == cl.id:
					named_self += 1
					if str(b.get("block", "")) != cl.home_block:
						self_off_home += 1
				if b.who == w.changeling_face and str(b.get("block", "")) != cl.home_block:
					if b.has("really") and b.really != cl.id:
						check(false, "a marked glimpse names the Changeling (%s)" % str(b.really))
					face_seen += 1
				elif not others_out and b.who != cl.id:
					off_face += 1
	# On its own block it walks as itself and puts the stolen face on as it leaves its street, so its
	# neighbours can see it leave home (Michael, Dec 12); anywhere else it's the stolen face.
	check(self_off_home == 0, "nobody glimpses it as itself away from its own block")
	check(named_self > 0, "its neighbours sometimes glimpse it as itself on its own block (%d in 40 nights)" % named_self)
	check(face_seen > 0, "people glimpse the stolen face (%d in 40 nights)" % face_seen)
	check(off_face == 0, "alone on the streets, only the stolen face is seen")
	# The stolen face's owner, at home on the Changeling's own block, can see it leave home there,
	# where it walks as itself, and never sees it wearing their own face (Codex on #971).
	var owner = w.npcs.filter(func(x): return x.alive and x.id != cl.id and not x.is_evil())[0]
	var owner_home: String = owner.home_block
	owner.home_block = cl.home_block
	var owner_saw_cl: int = 0
	var owner_saw_self: int = 0
	for night in range(40):
		for n in w.npcs:
			n.beliefs = []
		w._night_movement("", "", null, "")
		w.changeling_face = owner.id
		owner.out_last_night = false
		w._night_sightings()
		for b in owner.beliefs:
			if str(b.get("kind", "")) == "saw":
				owner_saw_cl += int(b.who == cl.id)
				owner_saw_self += int(b.who == owner.id)
	check(owner_saw_cl > 0 and owner_saw_self == 0, "the stolen face's owner sees it leave home on its own block (%d in 40 nights), never in their own face (%d)" % [owner_saw_cl, owner_saw_self])
	owner.home_block = owner_home
	# Two frames (Michael, Dec 11): it wears the Demon frame, or the scapegoat when there's none.
	var sg: String = str(w.evil_plan.get("scapegoat", ""))
	var df: String = str(w.evil_plan.get("demon_frame", ""))
	check((df != "" and faces.has(df)) or sg == "" or not w.by_id[sg].alive or faces.has(sg), "it wears evil's Demon frame (or its scapegoat)")
	var nw = C.role_def("nightwatch")
	check(w.night_face_of(cl.id) == w.changeling_face, "a Night Watch reads the face")
	check(w.night_face_of("nobody") == "nobody" and nw != null, "anyone else looks like themselves")


## Michael's Dec 6 rules for the night and evil's play: the face is chosen with a reason (the
## scapegoat, else the good soul the town suspects most, never a teammate); the bell keeps it in
## its own face; an errand it already had is kept; a summons adds no second walk; a Night Watch
## reading names the face; its bluff is a gift that walks, never the Demon's.
func _rules() -> void:
	var g = _dealt()
	var w = g.w
	var cl = w.living_with_role("changeling")
	if cl == null:
		check(false, "a forced Changeling is dealt (rules)")
		return
	var cdef = C.role_def("changeling")
	# The fallback face: no scapegoat, so the good soul the town suspects most.
	var goods: Array = w.living().filter(func(m): return not m.is_evil())
	var target = goods[goods.size() - 1]
	for m in w.living():
		if m != target:
			m.suspicion[target.id] = 0.9
	w.evil_plan["scapegoat"] = ""
	w.evil_plan["demon_frame"] = ""
	var pick: Dictionary = cdef.pick_face(w, cl)
	check(str(pick.face) == target.id and str(pick.why) != "", "with no frame, it wears the good soul the town suspects most, and says why (%s)" % [pick])
	# A teammate is never worn, even as the scapegoat or the most suspected.
	var mate = w.evil_team().filter(func(m): return m != cl)[0]
	w.evil_plan["scapegoat"] = mate.id
	for m in w.living():
		if m != mate:
			m.suspicion[mate.id] = 1.0
	var pick2: Dictionary = cdef.pick_face(w, cl)
	check(str(pick2.face) != "" and not w.by_id[str(pick2.face)].is_evil(), "never a teammate's face (%s)" % [pick2])
	# The tour logs its reason.
	w._night_movement("", "", null, "")
	var tours: Array = w.dlog.entries.filter(func(e): return e.get("type", "") == "changeling_tour")
	check(not tours.is_empty() and str(tours[-1].get("data", {}).get("why", "")) != "", "the night's tour is logged with why that face")
	# A Night Watch's full reading names the face, never the Changeling.
	var watcher = goods[0] if goods[0] != w.by_id.get(w.changeling_face) else goods[1]
	var nw = C.role_def("nightwatch")
	var rd: Dictionary = nw.generate_reading(w, watcher, {"watch_block": C.BLOCKS.keys()[0]}, null)
	var seen: Array = rd.get("data", rd.get("entry", {}).get("data", {})).get("seen", [])
	check(not seen.is_empty() and w.changeling_face in seen and not cl.id in seen or watcher.gift_broken(), "a Night Watch's reading names the face it saw, not the Changeling (%s)" % [seen])
	# The bell: it still walks every block, in its own face.
	w.sexton_suppression_night = w.day
	w._night_movement("", "", null, "")
	var tour_b: Array = w.night_walkers.filter(func(x): return x["id"] == cl.id)
	check(tour_b.size() == 1 and tour_b[0]["path"].size() == C.BLOCKS.size() and w.changeling_face == "" and w.night_face_of(cl.id) == cl.id, "on a bell night it walks every block in its own face")
	w.sexton_suppression_night = -1
	# An errand it already had that night is kept: the tour joins it.
	w.night_walkers = w.night_walkers.filter(func(x): return x["id"] != cl.id)
	w.changeling_id = ""
	w.changeling_face = ""
	var errand_block: String = C.BLOCKS.keys()[1] if C.BLOCKS.keys()[0] == cl.home_block else C.BLOCKS.keys()[0]
	w._walk(cl, errand_block, "secret: an errand")
	w._changeling_tour()
	var mine: Array = w.night_walkers.filter(func(x): return x["id"] == cl.id)
	check(mine.size() == 1 and str(mine[0]["block"]) == errand_block and str(mine[0]["why"]).begins_with("secret: an errand") and mine[0]["path"].size() == C.BLOCKS.size(), "an errand it already had is kept, the tour joined to it (%s)" % [mine])
	# A summons merges into that walk: still one.
	w._summon(cl, cl.home_block)
	check(w.night_walkers.filter(func(x): return x["id"] == cl.id).size() == 1, "a Confessor's summons adds no second walk")
	# Its bluff is chosen as any Minion's, with no lean (Michael, Dec 12, replacing his Dec 10
	# preference for a gift that stays at home). The plan made again over bluffs set here, in the
	# order the deal hands them out.
	var fellow = w.by_id[w.minion_ids.filter(func(id): return id != cl.id)[0]]
	var was_role: String = fellow.role
	w.minion_ids = [cl.id, fellow.id]
	fellow.role = "poisoner"
	w.bluffs = ["seer", "lamplighter", "nightwatch"]
	var plain: Dictionary = Evil.make_plan(w)["bluffs"]
	check(plain[w.demon_id] == "seer" and plain[cl.id] == "lamplighter" and plain[fellow.id] == "nightwatch", "the Changeling keeps the gift the deal hands it, traded to nobody (%s)" % [plain])
	# When the pool holds only one gift that walks at night, the Demon takes it about two games in
	# three (Michael, Dec 12; DEMON_LONE_WALK_BLUFF).
	w.bluffs = ["seer", "clerk", "lamplighter"]
	var took := 0
	for k in range(200):
		w.rng.seed = 9100 + k
		var b2: Dictionary = Evil.make_plan(w)["bluffs"]
		if b2[w.demon_id] == "lamplighter":
			took += 1
			check(b2.values().count("lamplighter") == 1, "the gift it takes isn't left with a Minion too") if took == 1 else null
	check(took >= 110 and took <= 150, "with one walking gift in the pool, the Demon bluffs it about two games in three (%d in 200)" % took)
	# The same rate when the deal hands it the walking gift first: the rest of the time it takes the
	# first gift that stays at home, and the Minion who held that one gets the walker.
	w.bluffs = ["lamplighter", "seer", "clerk"]
	var kept := 0
	var leaked := 0
	for k in range(200):
		w.rng.seed = 9100 + k
		var b3: Dictionary = Evil.make_plan(w)["bluffs"]
		if b3[w.demon_id] == "lamplighter":
			kept += 1
		elif b3[w.demon_id] != "seer" or b3.values().count("lamplighter") != 1:
			leaked += 1
	check(kept >= 110 and kept <= 150 and leaked == 0, "dealt the walking gift first, the Demon keeps it about two games in three, else bluffs the Seer (%d in 200; %d odd)" % [kept, leaked])
	w.minion_ids = [cl.id, fellow.id]
	fellow.role = was_role


func _view(minions: Array) -> Dictionary:
	var homes: Dictionary = {"a": "docks", "b": "docks", "c": "market", "d": "market", "e": "hill", "f": "hill", "g": "square", "h": "square", "i": "square", "j": "docks"}
	var people: Array = []
	for id in homes:
		people.append({"id": id, "name": id, "home": homes[id]})
	return {"people": people, "cards": [], "evil_count": 3, "script_minions": minions, "timeline": History.from_events([])}

func _seen(who: String, by: String, block: String, night: int = 1) -> Dictionary:
	return {"id": "s-%s-%s-%s" % [who, by, block], "kind": "sighting", "source": by, "subject": who, "subjects": [who], "block": block, "night": night, "observed_at": {"day": night}}

## [good, minion, demon] for person `who` on these cards.
func _prof(view: Dictionary, cards: Array, who: String) -> Array:
	var ids: Array = view.people.map(func(p): return p.id)
	var env: Dictionary = Activity._pack_view_env(view, ids)
	var packed: Dictionary = Activity._pack_activity_cards(ids, env.homes, cards, {}, {}, {}, env.get("summon", []), env.get("face", {}))
	var raw: PackedFloat64Array = SolverBackend._bridge().LiveAllProfiles(false, env.homes, env.deaths, env.demon_events, false, 0, 0, packed.ints, packed.doubles)
	var b: int = ids.find(who) * 3
	return [raw[b], raw[b + 1], raw[b + 2]]

func _judge() -> void:
	var off: Dictionary = _view(["poisoner", "scion"])
	var on: Dictionary = _view(["poisoner", "changeling"])
	var card: Dictionary = _seen("a", "c", "hill")
	check(is_zero_approx(Activity.changeling_share(off)), "no Changeling on the script: no stolen faces")
	check(is_equal_approx(Activity.changeling_share(on), 1.0), "two minions from a list of two: certainly dealt")

	var p_off: Array = _prof(off, [card], "a")
	var p_on: Array = _prof(on, [card], "a")
	check(p_on[0] > p_off[0] * 1.5, "a good soul's glimpse may be the face (%.3f against %.3f)" % [p_on[0], p_off[0]])
	check(p_on[2] > p_off[2], "anyone's face may be stolen, the Demon's too (%.3f against %.3f)" % [p_on[2], p_off[2]])

	var one: Array = _prof(on, [card], "a")
	var two: Array = _prof(on, [card, _seen("a", "d", "hill")], "a")
	check(is_equal_approx(one[0], two[0]), "two witnesses to one face count once (%.4f, %.4f)" % [one[0], two[0]])
	# A weak account and a firsthand glimpse of one face weigh the same in either order (Codex on
	# #780): the face is one explanation for both, each glimpse's doubt still counts.
	var weak: Dictionary = _seen("a", "e", "hill")
	weak["hearing_weight"] = 0.2
	var strong: Dictionary = _seen("a", "d", "hill")
	var ws: Array = _prof(on, [weak, strong], "a")
	var sw: Array = _prof(on, [strong, weak], "a")
	check(is_equal_approx(ws[0], sw[0]) and is_equal_approx(ws[1], sw[1]), "a weak and a sure glimpse of one face: the order doesn't matter (%.4f, %.4f)" % [ws[0], sw[0]])
	check(_prof(on, [weak], "a")[0] > ws[0] * 1.01, "a sure glimpse adds to a weak one of the same face")
	var other_night: Array = _prof(on, [card, _seen("a", "d", "hill", 2)], "a")
	check(other_night[0] < one[0] * 0.6, "seen again on another night still adds up (%.4f, %.4f)" % [other_night[0], one[0]])

	var vigil: Dictionary = {"id": "v", "kind": "sighting", "source": "player", "subject": "a", "subjects": ["a"], "block": "docks", "night": 1, "complete": true, "excluded": ["a"], "observed_at": {"day": 1}}
	check(is_equal_approx(_prof(on, [vigil], "a")[0], _prof(off, [vigil], "a")[0]), "a Vigil isn't fooled")

	# On a night a Sexton's toll is claimed the Changeling walks in its own face (Michael, Dec 6):
	# that night's glimpse is read as it would be off the script; another night's is not.
	var toll: Dictionary = {"id": "toll", "kind": "report", "source": "j", "role": "sexton", "night": 1, "data": {"night": 1}, "observed_at": {"day": 1}}
	var tolled_on: Array = _prof(on, [card, toll], "a")
	var tolled_off: Array = _prof(off, [card, toll], "a")
	check(is_equal_approx(tolled_on[0], tolled_off[0]), "a bell night: no stolen face, the glimpse is read as off the script (%.4f, %.4f)" % [tolled_on[0], tolled_off[0]])
	var toll2: Dictionary = toll.duplicate(true)
	toll2["night"] = 2
	toll2.data.night = 2
	check(_prof(on, [card, toll2], "a")[0] > _prof(off, [card, toll2], "a")[0] * 1.5, "a toll on another night leaves this night's face open")
	# A Night Watch list may name a face: one naming a good soul out on the hill weighs less
	# against it with a Changeling on the script.
	var watch: Dictionary = {"id": "nw", "kind": "report", "source": "c", "role": "nightwatch", "night": 1, "block": "hill", "data": {"block": "hill", "seen": ["a"]}, "observed_at": {"day": 1}}
	var w_on: Array = _prof(on, [watch], "a")
	var w_off: Array = _prof(off, [watch], "a")
	check(w_on[0] > w_off[0], "a Night Watch list may name the stolen face (%.4f against %.4f)" % [w_on[0], w_off[0]])
	check(is_equal_approx(_prof(on, [watch, toll], "a")[0], _prof(off, [watch, toll], "a")[0]), "but not on a bell night")

	_one_face(on, off)

	var firsthand: Array = [_seen("a", "c", "hill")]
	check(Activity._routes_cs(off, firsthand, {}, {}, false).nights["1"].forced_out.has("a"), "without one, a believed glimpse forces a night out")
	check(not Activity._routes_cs(on, firsthand, {}, {}, false).nights.get("1", {"forced_out": []}).forced_out.has("a"), "with one, it doesn't")

	var nights: Dictionary = {"1": Tuning.Workshop.OWN_ERR}
	var lied_off: Dictionary = off.duplicate()
	lied_off["own_home"] = {"self": "a", "block": "docks", "nights": nights}
	var lied_on: Dictionary = on.duplicate()
	lied_on["own_home"] = {"self": "a", "block": "docks", "nights": nights}
	check(is_zero_approx(SourceDoubt.innocent_share_of_claim(lied_off, card, "a")), "a lie about me stays a lie off the script")
	# The face isn't a tuned share any more: the judge prices it (Michael, Dec 6), so the claim's
	# own innocent share is the summons and a broken list only, on the script or off it.
	check(is_zero_approx(SourceDoubt.innocent_share_of_claim(lied_on, card, "a")), "the face isn't a constant in the claim's innocent share")


## One stolen face a night (Michael, Dec 10; playtest 73881): a glimpse of someone proven innocent
## was probably the face, so the others seen that night were probably really there.
func _one_face(on: Dictionary, off: Dictionary) -> void:
	var save: Dictionary = {"kind": "martyr", "subjects": ["g", "h"], "by": "g", "at": {"day": 2, "phase": "evening"}}
	var proven: Dictionary = on.duplicate()
	proven["timeline"] = History.from_events([save])
	check(Activity.face_innocents(proven) == ["g", "h"] and Activity.face_innocents(on).is_empty(), "a Martyr's save proves both (%s)" % [Activity.face_innocents(proven)])
	var both: Array = [_seen("a", "c", "hill"), _seen("h", "c", "hill")]
	var before: float = _prof(on, both, "a")[0]
	var after: float = _prof(proven, both, "a")[0]
	var sure: float = _prof(off, both, "a")[0]
	check(after < before * 0.8 and after >= sure - 1e-12, "with h proven good, a's glimpse the same night is less likely the face (%.4f, was %.4f; %.4f with no Changeling)" % [after, before, sure])
	check(is_equal_approx(_prof(proven, both, "h")[0], _prof(on, both, "h")[0]), "h's own glimpse may still be the face")
	check(is_equal_approx(_prof(proven, [both[0]], "a")[0], before), "nothing changes with h not seen that night")
	check(is_equal_approx(_prof(proven, [both[0], _seen("h", "c", "hill", 2)], "a")[0], before), "nor with h seen on another night")
	# A proven soul with a gift that walks was probably just out; a doubted account says less.
	var claim: Dictionary = {"id": "cl", "kind": "claim", "source": "h", "subject": "h", "subjects": ["h"], "role": "lamplighter", "data": {}, "observed_at": {"day": 1}}
	var walker: float = _prof(proven, both + [claim], "a")[0]
	check(walker > after and walker <= before + 1e-12, "h claiming a gift that walks uses up less of the face (%.4f)" % walker)
	# As far as that claim is believed, as the movement model weighs it (Codex on #911).
	var unheard: float = _prof(proven, both + [claim.merged({"hearing_weight": 0.0}, true)], "a")[0]
	check(absf(unheard - after) < 1e-6, "a walking-gift claim given no weight changes nothing (%.4f, %.4f)" % [unheard, after])
	var half_claim: float = _prof(proven, both + [claim.merged({"hearing_weight": 0.5}, true)], "a")[0]
	check(half_claim > after and half_claim < walker, "a half-believed one counts in part (%.4f)" % half_claim)
	# A Medium has no hearth to visit until the night after the first kill (playtest 73881, where
	# Bartholomew claimed it and was "seen" on the night of that kill).
	var medium: Dictionary = claim.merged({"role": "medium"}, true)
	var first_kill: Dictionary = {"kind": "demon_death", "subjects": ["f"], "by": "town", "at": {"day": 1, "phase": "night"}}
	var killed: Dictionary = on.duplicate()
	killed["timeline"] = History.from_events([first_kill, save])
	var idle: Dictionary = Activity.gift_idle_through(killed)
	var everyone: Array = on.people.map(func(p): return p.id)
	check(int(idle.medium) == 1 and int(Activity.gift_idle_through(proven).medium) > 99, "a Medium is idle through the night of the first kill (%s)" % [idle])
	var night_of: float = float(Activity.face_used(both + [medium], everyone, ["h"], idle).get(1, 0.0))
	var after_it: Array = [_seen("a", "c", "hill", 2), _seen("h", "c", "hill", 2), medium]
	var next_night: float = float(Activity.face_used(after_it, everyone, ["h"], idle).get(2, 0.0))
	check(night_of > next_night * 2.0 and next_night > 0.0, "so claiming it explains nothing that night, and much the next (%.1f, %.1f)" % [night_of, next_night])
	# An Unrequited claim explains only the nights it covers, before its spell breaks (Codex on #911).
	var pining: Dictionary = {"id": "un", "kind": "secret_claim", "source": "h", "subject": "h", "subjects": ["h"], "data": {"secret_kind": "unrequited"}, "applies": {"from": 0, "through": 3}, "observed_at": {"day": 3}}
	var ids: Array = on.people.map(func(p): return p.id)
	var used: Callable = func(c: Dictionary) -> float: return float(Activity.face_used(both + [c], ids, ["g", "h"]).get(1, 0.0))
	var unexplained: float = float(Activity.face_used(both, ids, ["g", "h"]).get(1, 0.0))
	check(used.call(pining) < unexplained, "h claiming the Unrequited uses up less of the face (%.1f, else %.1f)" % [used.call(pining), unexplained])
	# As far as the claim is believed, as the movement model weighs it (Codex on #911).
	check(is_equal_approx(used.call(pining.merged({"hearing_weight": 0.0}, true)), unexplained), "an Unrequited claim given no weight explains nothing")
	var half_pining: float = used.call(pining.merged({"hearing_weight": 0.5}, true))
	check(half_pining > used.call(pining) and half_pining < unexplained, "a half-believed one explains part (%.1f)" % half_pining)
	check(is_equal_approx(used.call(pining.merged({"applies": {"from": 2, "through": 3}}, true)), unexplained), "not on a night the claim doesn't cover")
	var ended: Dictionary = pining.merged({"data": {"secret_kind": "unrequited", "spell_broken": true}}, true)
	check(is_equal_approx(used.call(ended.merged({"observed_at": {"day": 1}}, true)), unexplained), "nor once the spell broke")
	check(is_equal_approx(used.call(ended), used.call(pining)), "a spell broken later still explains that night")
	# Their own word that they were out explains the glimpse as far as it's believed (Codex on #911),
	# and so does a Confessor's summons naming them.
	var owned: Dictionary = {"id": "ad", "kind": "sighting", "source": "h", "subject": "h", "subjects": ["h"], "block": "hill", "night": 1, "admitted": true, "observed_at": {"day": 2}}
	var summoned: Dictionary = {"id": "cf", "kind": "report", "source": "e", "role": "confessor", "night": 1, "data": {"target": "h"}, "observed_at": {"day": 2}}
	for word in [owned, summoned]:
		var none: float = used.call(word.merged({"hearing_weight": 0.0}, true))
		var some: float = used.call(word.merged({"hearing_weight": 0.3}, true))
		var full: float = used.call(word)
		check(is_zero_approx(full) and is_equal_approx(none, unexplained), "h known to be out (%s): the glimpse uses up nothing if believed, all of it if not (%.1f, %.1f)" % [word.kind, full, none])
		check(some > full and some < none, "and something between when half believed (%.2f)" % some)
	var doubted: Dictionary = both[1].duplicate(true)
	doubted["hearing_weight"] = 0.5
	var soft: float = _prof(proven, [both[0], doubted], "a")[0]
	check(soft > after and soft <= before + 1e-12, "so does a half-believed glimpse of h (%.4f)" % soft)
	# Someone the Demon came for is proven the same way.
	var warded: Dictionary = on.duplicate()
	warded["timeline"] = History.from_events([{"kind": "ward_announced", "subjects": ["h"], "by": "h", "at": {"day": 3, "phase": "evening"}}])
	check(is_equal_approx(_prof(warded, both, "a")[0], after), "someone who says the Demon came for them counts the same")
	var taken: Dictionary = on.duplicate()
	taken["timeline"] = History.from_events([{"kind": "demon_death", "subjects": ["h"], "by": "town", "at": {"day": 2, "phase": "night"}}])
	check(Activity.face_innocents(taken) == ["h"], "and so does someone it killed")
	var no_face: Dictionary = off.duplicate()
	no_face["timeline"] = proven.timeline
	check(is_equal_approx(_prof(no_face, both, "a")[0], sure), "no Changeling on the script: nothing changes")
	# A Night Watch list's error is by person too, whoever else it names (Codex on #911). A good
	# soul seen out on the hill by the watch: likelier real with h's glimpse accounted for, the same
	# whether or not the list also names h, whose own allowance doesn't change.
	var watch: Dictionary = {"id": "nw", "kind": "report", "source": "c", "role": "nightwatch", "night": 1, "block": "hill", "data": {"block": "hill", "seen": ["a"]}, "observed_at": {"day": 1}}
	var both_named: Dictionary = watch.duplicate(true)
	both_named.data.seen = ["a", "h"]
	var l_before: float = _prof(on, [both[1], watch], "a")[0]
	var l_after: float = _prof(proven, [both[1], watch], "a")[0]
	check(l_after < l_before, "a watch list naming a counts for more too (%.4f, was %.4f)" % [l_after, l_before])
	check(is_equal_approx(_prof(proven, [both[1], both_named], "a")[0], l_after), "whether or not it also names h")
	check(absf(_prof(proven, [both[1], both_named], "h")[0] - _prof(on, [both[1], both_named], "h")[0]) < 1e-7, "h's own allowance on a list doesn't change")
	check(absf(_prof(proven, [both[1], watch], "h")[0] - _prof(on, [both[1], watch], "h")[0]) < 1e-7, "nor when the list leaves h out")
	# So is a glimpse naming several people, as a Night Watch list told on becomes
	# (LiveAssessment._unattributed_report; Codex on #911), in whichever order it's heard.
	var pair: Dictionary = _seen("a", "c", "hill")
	pair["subjects"] = ["a", "h"]
	check(is_equal_approx(_prof(proven, [pair], "a")[0], after), "a glimpse of a and h together allows a no more than one each (%.4f)" % _prof(proven, [pair], "a")[0])
	check(absf(_prof(proven, [pair], "h")[0] - _prof(on, [pair], "h")[0]) < 1e-7, "and h keeps the whole chance")
	var alone: Dictionary = _seen("a", "d", "hill")
	check(is_equal_approx(_prof(proven, [pair, alone], "a")[0], _prof(proven, [alone, pair], "a")[0]), "the order of two glimpses of a doesn't matter")
	# Source doubt reads the same chance for the person it's about.
	var v: Dictionary = proven.duplicate()
	v["cards"] = both
	var whole: float = Activity.view_face_chance(v, 1)
	check(Activity.view_face_chance(v, 1, "a") < whole and is_equal_approx(Activity.view_face_chance(v, 1, "h"), whole), "the view's own estimate agrees")
	# g is proven too but wasn't glimpsed that night: it shares the rest, as the movement model packs
	# it, rather than keeping the whole chance (Codex on #911).
	check(Activity.view_face_chance(v, 1, "g") < whole and is_equal_approx(Activity.view_face_chance(v, 1, "g"), Activity.view_face_chance(v, 1, "a")), "an innocent not glimpsed that night shares the rest (%.4f, whole %.4f)" % [Activity.view_face_chance(v, 1, "g"), whole])


## One estimate of "this false sighting of me was the face, not a lie" (Michael, Dec 6): the
## listener's own judge's chance the teller is good, with the face priced by the rules alone.
## The same false sighting, on the same plan, with the Changeling on the script and without it.
func _face_estimate() -> void:
	# The day-1 meeting of a Changeling game: a good listener home on the first night, with a
	# plan, and someone to tell it a lie (fixture_seeds, Codex on #780).
	var found: Dictionary = Seeds.search(1, func(g):
		for n in g.w.living_good():
			if not str(n.history.get("0:3", "")).begins_with("home") or not g._workshop_plans.has(n.id + ":good"):
				continue
			var others: Array = g.w.npcs.filter(func(m): return m != n and m.alive)
			others.sort_custom(func(a, b): return a.id < b.id)
			if not others.is_empty():
				return {"listener": n.id, "teller": others[0].id}
		return {}, 10, Seeds.SEEDS_FROM, Seeds.SEEDS_COUNT, _script)
	var g = found.get("g")
	var w = g.w if g != null else null
	var listener = w.by_id[found.listener] if w != null else null
	var teller = w.by_id[found.teller] if w != null else null
	check(listener != null, "a good listener home on the first night, with a plan")
	if listener == null:
		return
	var plan: Dictionary = g._workshop_plans[listener.id + ":good"]
	var card: Dictionary = {"id": "face-test", "fact_id": "face-test", "kind": "sighting", "source": teller.id, "subject": listener.id, "subjects": [listener.id],
		"block": "square", "night": 0, "observed_at": {"day": 0, "phase": "night"}, "hearing_weight": 1.0, "known_lie": true}
	var on: Dictionary = plan.prepared.view.duplicate()
	on["cards"] = on.get("cards", []) + [card]
	# A sighting turns the movement model on (LiveAssessment.prepare does for any listener holding
	# one); a listener dealt none (#799's deals) would otherwise judge it without the model.
	on["live_activity"] = true
	var off: Dictionary = on.duplicate()
	off["script_minions"] = on.get("script_minions", []).filter(func(m): return m != "changeling")
	Caches.clear_all()
	var with_face: Dictionary = SourceDoubt.reading_false_share(on, card, plan.prepared.listener)
	Caches.clear_all()
	var no_face: Dictionary = SourceDoubt.reading_false_share(off, card, plan.prepared.listener)
	check(not with_face.is_empty() and float(with_face.p_false) > 0.99, "a sighting of me on a night I spent home is false (%s)" % [with_face])
	check(float(with_face.get("honest_share", 0.0)) > float(no_face.get("honest_share", 1.0)), "with a Changeling on the script, the judge leaves more room for an honest glimpse (%s against %s)" % [with_face, no_face])
	# face_share (for Beadle's Confidence scaling): the part of the honest share only the stolen
	# face explains, the honest share less the same judgement with the face switched off.
	var face_off: Dictionary = on.duplicate()
	face_off["face_off"] = true
	Caches.clear_all()
	var no_face_here: Dictionary = SourceDoubt.reading_false_share(face_off, card, plan.prepared.listener)
	var fs: float = float(with_face.get("face_share", -1.0))
	check(fs > 0.0 and fs <= float(with_face.honest_share) and absf(fs - (float(with_face.honest_share) - float(no_face_here.get("honest_share", -1.0)))) < 1e-9,
		"face_share is the honest share the stolen face alone adds (%.4f of %.4f; %.4f with the face off)" % [fs, float(with_face.honest_share), float(no_face_here.get("honest_share", -1.0))])
	check(float(no_face.get("face_share", -1.0)) == 0.0 and float(no_face_here.get("face_share", -1.0)) == 0.0, "no Changeling on the script, or the face off: face_share 0")
	# A Night Watch naming me on a night I spent home saw a face as a glimpse does (Codex on
	# #780): its guilt takes the judge's face allowance too, not only a broken or poisoned watch.
	var LieGuilt = load("res://sim/lie_guilt.gd")
	# A listener that keeps the judge's face doubt (Confidence 0 never sets it aside: the
	# lied-about-me roll, Michael, Dec 7), so the face's part shows.
	listener.traits["confidence"] = 0.0
	var g_sight: float = LieGuilt.guilt(w, listener, teller.id, {"kind": "sighting", "night": 0, "block": "square"})
	var g_watch: float = LieGuilt.guilt(w, listener, teller.id, {"kind": "nightwatch", "night": 0, "block": "square", "seen": [listener.id]})
	var nw_card: Dictionary = {"kind": "report", "role": "nightwatch", "source": teller.id, "night": 0, "data": {"seen": [listener.id]}}
	var g_watch_alone: float = 1.0 - SourceDoubt.innocent_share_of_claim(LieGuilt.view_for(w, listener), nw_card, listener.id)
	check(g_watch >= 0.0 and g_watch < g_watch_alone - 1e-4, "a Night Watch naming me: the face clears it further than a broken watch alone (%.3f against %.3f)" % [g_watch, g_watch_alone])
	check(g_sight >= 0.0 and g_sight < 1.0 and g_watch <= g_sight + 1e-9, "and it's no surer a lie than a glimpse of me (%.3f, %.3f)" % [g_watch, g_sight])
	# Told firsthand, the glimpse's block reaches the judge, which places the teller there
	# (Codex on #780): the trust it costs is the guilt judged with that block.
	var Social = load("res://sim/social.gd")
	listener.npc_trust[teller.id] = 0.6
	Social._deliver(w, teller, listener, {"kind": "sighting", "about": listener.id, "block": "square", "day": 0, "from": teller.id, "key": "sighting:%s:0" % listener.id})
	var told: Array = w.dlog.entries.filter(func(x): return x["type"] == "npc_trust" and x["actor"] == listener.id and x["target"] == teller.id and x.get("data", {}).get("why", "") == "caught_lying")
	var g_blockless: float = LieGuilt.guilt(w, listener, teller.id, {"kind": "sighting", "night": 0})
	check(not told.is_empty() and absf(float(told[0].data.guilt) - snappedf(g_sight, 0.001)) < 0.0015, "told it firsthand, the guilt is judged with the glimpse's block (%s; with the block %.3f, without %.3f)" % [told[0].data.guilt if not told.is_empty() else "none", g_sight, g_blockless])
	_derive_face(plan, listener, teller)
	print("face estimate: %s tells %s it saw them out on the first night: honest share %.3f with a Changeling on the script, %.3f without" % [teller.id, listener.id, float(with_face.get("honest_share", -1.0)), float(no_face.get("honest_share", -1.0))])



## Source doubt, as the belief refresh derives it (SourceDoubt.derive, before the judge): a
## glimpse that may be the stolen face isn't a caught lie in full (Codex on #780), neither my
## own glimpse against someone's home alibi nor a Night Watch naming me on a night I spent home.
func _derive_face(plan: Dictionary, listener, teller) -> void:
	var sighting: Dictionary = {"id": "own-glimpse", "fact_id": "own-glimpse", "kind": "sighting", "source": listener.id, "subject": teller.id, "subjects": [teller.id],
		"block": "square", "night": 0, "observed_at": {"day": 0, "phase": "night"}}
	var alibi: Dictionary = {"id": "their-alibi", "fact_id": "their-alibi", "kind": "alibi", "source": teller.id, "subject": teller.id, "subjects": [teller.id],
		"night": 0, "observed_at": {"day": 0, "phase": "night"}}
	var watch: Dictionary = {"id": "their-watch", "fact_id": "their-watch", "kind": "report", "role": "nightwatch", "source": teller.id, "subject": "", "subjects": [listener.id],
		"night": 0, "block": "square", "data": {"block": "square", "seen": [listener.id]}, "observed_at": {"day": 0, "phase": "night"}}
	var sd_on: Dictionary = _derive_with(plan, [sighting, alibi], ["changeling", "scion"])
	var sd_off: Dictionary = _derive_with(plan, [sighting, alibi], ["scion", "revenant"])
	var nw_on: Dictionary = _derive_with(plan, [watch], ["changeling", "scion"])
	var nw_off: Dictionary = _derive_with(plan, [watch], ["scion", "revenant"])
	var nk: String = "%s:0" % teller.id
	var fc: float = Activity.view_face_chance(_view_with(plan, [], ["changeling", "scion"]), 0)
	check(fc > 0.0, "a face chance on the first night (%.3f)" % fc)
	var a_off: float = float(sd_off.pre_eval.get(nk, 0.0))
	var a_on: float = float(sd_on.pre_eval.get(nk, 0.0))
	check(a_off > 0.0 and a_on < a_off and absf(a_on - a_off * (1.0 - fc)) < 0.02, "my glimpse against their home alibi: a caught lie only where it wasn't the face (%.3f with, %.3f without)" % [a_on, a_off])
	var h_off: float = float(nw_off.get("honest", {}).get(nk, 0.0))
	var h_on: float = float(nw_on.get("honest", {}).get(nk, 0.0))
	print("derive: alibi night doubt %.3f with a Changeling, %.3f without; watch night honest %.3f with, %.3f without" % [a_on, a_off, h_on, h_off])
	check(h_off > 0.0 and h_on < h_off and absf(h_on - h_off * (1.0 - fc)) < 0.02, "a Night Watch naming me: its night voided only where it wasn't the face (%.3f with, %.3f without)" % [h_on, h_off])

func _view_with(plan: Dictionary, extra: Array, minions: Array) -> Dictionary:
	var v: Dictionary = plan.prepared.view.duplicate()
	v["cards"] = v.get("cards", []) + extra
	v["script_minions"] = minions
	return v

func _derive_with(plan: Dictionary, extra: Array, minions: Array) -> Dictionary:
	var judged: Dictionary = plan.duplicate()
	judged["prepared"] = plan.prepared.duplicate()
	judged.prepared["view"] = _view_with(plan, extra, minions)
	# A list that can't be weighed as broken (no Poisoner or Delusional to mix): the void rule's
	# case (SourceDoubt.list_broken_chance 0).
	judged.prepared.view["live_activity"] = false
	judged.prepared["listener"] = plan.prepared.listener.duplicate(true)
	judged.prepared.listener.knowledge["own_outings"] = {"0": false}
	Caches.clear_all()
	return SourceDoubt.derive(judged, {}, {})
