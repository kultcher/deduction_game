## Whose door the Warden guards, and whose save an evil one claims (docs/roles/warden.md Part 3 rows 1 and 3;
## Michael, Dec 31).
extends SceneTree
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Evil = preload("res://sim/evil.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0
var wd = C.role_def("warden")

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_gifts()
	_saves()
	print("Warden door choice: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Row 1: a gift with more to learn, told to the town or to the Warden alone.
func _gifts() -> void:
	var found: Dictionary = Seeds.search_deal(func(g):
		var ids: Dictionary = {}
		for m in g.w.living_good():
			ids[m.role] = m.id
		var spent: Array = ids.keys().filter(func(r): return r in C.INFO_ROLES and C.role_def(r).first_night)
		var live: Array = ids.keys().filter(func(r): return C.has_role_def(r) and C.role_def(r).is_ongoing_info())
		return {"n": ids["warden"], "spent": ids[spent[0]], "live": ids[live[0]]} if ids.has("warden") and not spent.is_empty() and not live.is_empty() else {}, 10)
	check(not found.is_empty(), "a deal with a Warden, a spent reading gift and an ongoing one (setup only)")
	if found.is_empty():
		return
	var w = found.g.w
	w.day = 2
	var n = w.by_id[found.n]
	var live = w.by_id[found.live]
	var spent = w.by_id[found.spent]
	check(wd._gift_worth(w, n, live) == 0.0, "a gift it hasn't heard of draws it nowhere")
	Seeds.inject_claim(live, live.role)
	Seeds.inject_claim(spent, spent.role)
	var open: float = wd._gift_worth(w, n, live)
	check(open > wd._gift_worth(w, n, spent) and wd._gift_worth(w, n, spent) > 0.0, "%s, with more to learn, draws it more than %s, already spent" % [live.role, spent.role])
	w.day = 5
	check(is_equal_approx(wd._gift_worth(w, n, live), open), "on a later day too")
	w.day = 2
	live.claim_public = false
	live.claimed_role = ""
	n.known_claims = {live.id: {"role": live.role, "readings": [], "via": live.id}}  # nobody else has confided in it
	check(is_equal_approx(wd._gift_worth(w, n, live), open), "told to it in private counts as much as told to the town")
	# The pick itself: everyone else alike, and no noise between them but less than the gap.
	for m in w.living():
		n.npc_trust[m.id] = 0.5
		n.suspicion[m.id] = 0.0
	n.protect_pref.clear()
	var picks: Array = range(20).map(func(_i): return wd.pick_targets(w, n, load("res://sim/mind.gd")))
	check(picks.all(func(p): return p == live.id), "all else equal, it guards the one who confided it")

## Row 3: an evil Warden's save. The bluffer stayed in, so any door fits unless a check moves it.
func _saves() -> void:
	var found: Dictionary = Seeds.search_deal(func(g):
		for m in g.w.living():
			if m.is_evil() and str(g.w.evil_plan["bluffs"].get(m.id, "")) == "warden" and Evil.mates(g.w, m).size() >= 2:
				return {"n": m.id}
		return {}, 10)
	check(not found.is_empty(), "a deal with an evil soul bluffing the Warden (setup only)")
	if found.is_empty():
		return
	var w = found.g.w
	var n = w.by_id[found.n]
	w.day = 3
	var mate = Evil.mates(w, n)[0]
	var good: Array = w.living_good()
	# Evil's two frames and the public talk are set by hand, as its plan and the meeting would leave them.
	w.evil_plan["demon_frame"] = good[0].id
	w.evil_plan["scapegoat"] = good[1].id
	check(EvilFrames.is_frame(w, good[1].id), "(evil has its frame)")
	n.history[w.time_key(2, 3)] = "home:" + n.home_block
	var mate_roll: Array = [0.99]
	w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, draw, _c): return mate_roll[0] if topic == "warden_saves_mate" else draw

	var told: Dictionary = _tries(w, n)
	check(told.size() > 1 and told.keys().all(func(id): return not w.by_id[id].is_evil() and not EvilFrames.is_frame(w, id)), "no teammate is suspected: a good person, never a frame (%s)" % ", ".join(PackedStringArray(told.keys())))
	for i in range(2, good.size() - 1):
		_accuse(w, good[0], good[i])
	told = _tries(w, n)
	check(told.keys() == [good[-1].id], "the one the town has nothing against, when it's talked against the others")

	for i in range(2):
		_accuse(w, good[2], mate)
	check(Evil.public_heat(w, mate) >= float(Tuning.Roles.DOWSER.ally_hot_heat), "(the town suspects a teammate)")
	check(not _tries(w, n).has(mate.id), "a suspected teammate, the roll against: still a good person")
	mate_roll[0] = 0.0
	check(_tries(w, n).keys() == [mate.id], "the roll for: the teammate")
	w.evil_plan["scapegoat"] = mate.id
	check(not _tries(w, n).has(mate.id), "but not one evil has given up as its frame")
	w.evil_plan["scapegoat"] = good[1].id
	w.decision_draw_override = Callable()
	var hits: int = int(_tries(w, n, 400).get(mate.id, 0))
	check(absf(hits / 400.0 - 0.25) < 0.08, "about 1 time in 4 (%d of 400)" % hits)

	# Out on a block where only its frame lives: it names that door, and claims no save.
	w.decision_draw_override = func(_d, _p, _id, topic, _t, _e, draw, _c): return 0.99 if topic == "warden_saves_mate" else draw
	var block: String = good[0].home_block
	for m in w.living():
		if m != good[0] and m.home_block == block:
			m.home_block = C.BLOCKS.keys().filter(func(b): return b != block)[0]
	n.history[w.time_key(2, 3)] = "night:" + block
	n.warden_log.clear()
	n.dialogue_memory.erase("saves_kept_quiet")
	check(wd.told_saves(w, n).is_empty() and n.warden_log.get("2", "") == good[0].id, "only a frame's door fits: it was there, but claims no save")
	w.evil_plan["demon_frame"] = ""
	w.evil_plan["scapegoat"] = ""
	check(wd.told_saves(w, n).is_empty(), "and the story doesn't change when evil drops the frame")
	# The Demon bluffing it doesn't give up a kill to fake a night on that block, where it would have no save to claim.
	w.evil_plan["demon_frame"] = good[0].id
	var dead = good[2]
	dead.alive = false
	dead.home_block = block
	check(not Evil._fake_quiet_homes(w, w.demon(), w.demon(), "warden").has(dead), "the Demon doesn't fake a quiet night where only its frame lives")
	good[3].home_block = block
	check(Evil._fake_quiet_homes(w, w.demon(), w.demon(), "warden").has(dead), "it may once a good person it isn't framing lives there")
	dead.alive = true
	w.evil_plan["demon_frame"] = ""
	# Asked by the player to guard a frame.
	w.evil_plan["scapegoat"] = good[1].id
	n.dialogue_memory.erase("saves_kept_quiet")
	n.warden_log = {"2": good[1].id}
	check(wd.told_saves(w, n).is_empty(), "nor does it claim one at a frame's door the player asked it to guard")
	# A night somebody died on: any door, as before, and no save.
	n.warden_log.clear()
	n.history[w.time_key(1, 3)] = "home:" + n.home_block
	check(wd.warden_door(w, n, 1) != "" and not wd.told_saves(w, n).has("1"), "a night somebody died on: a door, and no save")

func _accuse(w, by, who) -> void:
	w.public_event("accusation", [who.id], by.id)

## Whose save it tells of for a quiet night 2, over and over from fresh: {id: times}.
func _tries(w, n, times: int = 60) -> Dictionary:
	if not w.dlog.entries.any(func(e): return e["type"] == "quiet_night"):
		w.dlog.add("quiet_night", "world", "", {"night": 2, "credits": 2}, "Nobody died on night 2.")
	var out: Dictionary = {}
	for i in range(times):
		n.warden_log.clear()
		n.dialogue_memory.erase("saves_kept_quiet")
		var t: String = str(wd.told_saves(w, n).get("2", {}).get("target", ""))
		out[t] = int(out.get(t, 0)) + 1
	return out
