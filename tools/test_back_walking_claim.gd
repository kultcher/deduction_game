## A Minion backs its Demon's walking claim (Michael, Dec 21 and 22; smarter evil 3.6;
## Evil.back_walking_claim):
##   - once the Demon has told the town it kept watch on the Minion's own block, the Minion may say it saw
##     the Demon there, by the alibi lie's rule (its Insight and the pressure on the Demon);
##   - told as any sighting is, logged as a lie, and the only sighting it makes up for that night;
##   - never at that night's murder block, with the Minion out or blind at its window, with a sighting made
##     up already, or once the Demon has told the town it was home;
##   - an honest neighbour who saw the Demon elsewhere that night isn't taken in: it catches the lie, trusts
##     the Minion less and answers it.
## The deal is found by setup alone. The Demon's Night Watch claim and report are set by hand, on a deal
## where nobody holds or has claimed that gift: evil's bluffs are dealt from such gifts, and a Demon that
## says it watched its own Minion's block is rare.
##   godot --headless --path . --script res://tools/test_back_walking_claim.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Social = preload("res://sim/social.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


func _init() -> void:
	_run()
	print("Backing a walking claim: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## Day 2: the ordinary Demon out killing last night, a Minion home that night on another block than the
## kill's, a good neighbour on the Minion's block, and no Night Watch held or claimed.
func _pick(g) -> Dictionary:
	var w = g.w
	var d = w.demon()
	var nd: int = w.day - 1
	if d == null or not d.alive or str(d.role) != "demon" or str(d.claimed_role) != "" or w.npcs.any(func(n): return "nightwatch" in [n.role, n.claimed_role]):
		return {}
	var kill: String = Evil.strike_block(w, nd)
	if kill == "" or not d.dialogue_memory.get("night_accounts", {}).is_empty():
		return {}
	for m in w.living():
		if not m.is_evil() or m == d or m.home_block in [kill, d.home_block] or not str(m.history.get(w.time_key(nd, C.NIGHT), "")).begins_with("home"):
			continue
		if Evil.bluff_forbids_window(str(m.claimed_role), nd) or m.beliefs.any(func(b): return str(b.get("who", "")) == d.id and int(b.get("day", -1)) == nd and int(b.get("phase", -1)) == C.NIGHT):
			continue
		# Nor has the neighbour said where it was: one that has told people it was home can't say what it saw out (the test has it out).
		# Nor has it heard in private that the Demon is the Lamplighter: it would allow that they walked past both places (seed 100017, #1751).
		var near: Array = w.living_good().filter(func(x): return x.home_block == m.home_block and x.dialogue_memory.get("night_accounts", {}).is_empty() and str(x.known_claims.get(d.id, {}).get("role", "")) != "lamplighter")
		if not near.is_empty():
			return {"m": m.id, "near": near[0].id, "kill": kill}
	return {}


## Skips, at the deal, a town _pick would turn down on day 2 whatever happens: one with a real Night Watch, or every Minion on the Demon's block.
func _dealt(g) -> bool:
	var w = g.w
	return w.demon() != null and str(w.demon().role) == "demon" and not w.npcs.any(func(n): return n.role == "nightwatch") \
		and w.npcs.any(func(m): return m.is_evil() and m != w.demon() and m.home_block != w.demon().home_block)


func _run() -> void:
	# From 60 on: with each gift on its own day (#1751), no town before it fits, and playing them took most of four minutes.
	var found: Dictionary = Seeds.search(2, _pick, 7, Seeds.SEEDS_FROM + 60, 200, null, _dealt)
	check(not found.is_empty(), "a deal for it (setup only)")
	if found.is_empty():
		return
	var w = found.g.w
	var d = w.demon()
	var m = w.by_id[found.m]
	var near = w.by_id[found.near]
	var nd: int = w.day - 1
	var plan: Dictionary = w.evil_plan
	plan["bluffs"][m.id] = "clerk"
	plan["bluffs"][d.id] = "nightwatch"
	plan["fake_sightings"].erase("%s:%d" % [m.id, nd])
	# The chance is Insight times the pressure on the Demon. Set at its top, so the draw can't refuse.
	for i in range(3):
		w.public_event("accusation", [d.id], w.living_good()[i].id)
	check(Evil.town_view(w, d) > 0.0, "(setup) the Demon is under pressure (%.2f)" % Evil.town_view(w, d))
	m.traits["insight"] = 1000.0
	var backs := func() -> bool: return m.beliefs.any(func(b): return b.get("backs", false))
	Evil.back_walking_claim(w, m)
	check(not backs.call(), "nothing to back before the Demon has told the town where it walked")
	# The Demon claims the Night Watch and shares its report of last night, on the Minion's block.
	Seeds.inject_claim(d, "nightwatch")
	var e := {"day": nd, "role": "nightwatch", "data": {"block": m.home_block, "who": m.id, "out": false}, "text": "I watched %s: I didn't see %s out" % [C.block_name(m.home_block), m.name],
		"fake": true, "true": false, "shared": true}
	d.info_log.append(e)
	for l in w.living():
		if l != d:
			Mind.hear_claim(w, l, d.id, "nightwatch", 1.0, "public")
			Mind.apply_info(w, l, d, e, Mind.heard_weight(l, d), "", false, true)
	check(Evil.told_walks(w, d) == {nd: m.home_block}, "evil knows where the Demon told the town it was")
	_refusals(w, d, m, nd, plan, backs)
	m.traits["insight"] = 0.0
	Evil.back_walking_claim(w, m)
	check(not backs.call(), "no Insight, no lie")
	plan["walk_backing"].clear()
	m.traits["insight"] = 1000.0
	# The honest neighbour, who lives on the block the Demon says it watched. Injected: it was out at the
	# kill's block that night and saw the Demon there, where the Demon truly was. It may put the clash down
	# to a Changeling in the Demon's face, by a roll of its own (Michael, Dec 12); that roll is set, so it
	# doesn't.
	near.history[w.time_key(nd, C.NIGHT)] = "night:" + found.kill
	# The town knows it walks: a good soul out in secret would keep the glimpse to itself.
	near.secret_known = true
	near.dialogue_memory["face_aside_other:%s:%s:%d" % [m.id, d.id, nd]] = true
	near.beliefs.append({"kind": "saw", "who": d.id, "loc": "", "block": found.kill, "day": nd, "phase": C.NIGHT, "how": "street", "detail": "street"})
	# On even terms with the Minion till now: one it already disbelieves has no trust left to lose, and no wish to answer it.
	near.npc_trust[m.id] = 0.5
	var before := _mean(w, d)
	var near_before: float = float(near.npc_trust.get(m.id, 0.5))
	# Told as any sighting is: the meeting's own route, its bar lowered as a Call on lowers it.
	var lines: Array = []
	var facts: Array = []
	MindMeeting._volunteer_night_sightings(w, m, lines, facts, 10.0)
	var told: Array = facts.filter(func(f): return str(f.get("kind", "")) == "sighting" and f.subject == [d.id] and str(f.block) == m.home_block and int(f.day) == nd)
	check(backs.call() and told.size() == 1 and not lines.is_empty(), "under pressure it tells the town it saw the Demon there: %s" % str(told.map(func(f): return f.text)))
	check(w.dlog.entries.any(func(x): return x["type"] == "walk_backing" and x["actor"] == m.id) and w.dlog.entries.any(func(x): return x["type"] == "think" and x["actor"] == m.id and str(x["data"].get("use", "")) == "walk_backing" and bool(x["data"].get("lie", false))), "logged as a lie, with its reason")
	check(Evil.fake_night_sighting(w, m, nd) == null, "and makes up no other sighting for that night")
	if told.is_empty():
		return
	var mark: int = w.dlog.entries.size()
	Social.deliver_public_sighting(w, m, told[0])
	check(w.dlog.entries.slice(mark).any(func(x): return x["type"] == "think" and x["actor"] == m.id and bool(x["data"].get("lie", false))), "each hearing takes it for the lie it is, in the log")
	var st: Dictionary = {}
	MindMeeting._queue_rebuttals(w, st, m, told)
	var after := _mean(w, d)
	print("  town's mean suspicion of the Demon %.3f -> %.3f; the neighbour's trust in the Minion %.2f -> %.2f" % [before, after, near_before, float(near.npc_trust.get(m.id, 0.5))])
	check(after < before, "the town as a whole suspects the Demon less for it (%.3f -> %.3f)" % [before, after])
	check(float(near.npc_trust.get(m.id, 0.5)) < near_before - 0.05, "the neighbour who saw the Demon elsewhere catches the lie, and trusts the Minion less")
	check(near.dialogue_memory.get("lied_about_other", []).any(func(x): return x.liar == m.id and x.subject == d.id), "and remembers it")
	check(st.get("rebut", {}).get(near.id, []).any(func(x): return x.liar == m.id and str(x.get("other", "")) == d.id and x.seen_block == found.kill), "and will answer it aloud, with where it saw the Demon")
	check(not st.get("rebut", {}).has(d.id), "the Demon doesn't call its own Minion's help a lie")


## Each of these alone stops it, with the chance at its top.
func _refusals(w, d, m, nd: int, plan: Dictionary, backs: Callable) -> void:
	var no := func() -> bool:
		Evil.back_walking_claim(w, m)
		return not backs.call() and plan.get("walk_backing", {}).is_empty()
	var key: String = w.time_key(nd, C.NIGHT)
	var was: String = str(m.history[key])
	m.history[key] = "night:" + m.home_block
	check(no.call(), "not when the Minion was out that night")
	m.history[key] = was
	var claim_was: String = m.claimed_role
	m.claimed_role = "monitor"
	check(no.call(), "nor when it claims a gift blind at the window")
	m.claimed_role = claim_was
	plan["fake_sightings"]["%s:%d" % [m.id, nd]] = {"kind": "saw", "who": w.living_good()[0].id, "block": m.home_block, "day": nd, "phase": C.NIGHT, "how": "window", "detail": "street"}
	check(no.call(), "nor when it has made up a sighting for that night already")
	plan["fake_sightings"].erase("%s:%d" % [m.id, nd])
	d.dialogue_memory["night_accounts"] = {str(nd): {"kind": "alibi", "home": true, "subject": [d.id], "source": d.id, "day": nd}}
	# Its Night Watch claim would explain a sighting of it that night (Michael, Dec 22), so says_home alone
	# doesn't stop this: the account it gave does.
	check(not MindMeeting.says_home(w, d, nd), "(setup) its claimed watch explains that night")
	# Told the player alone, the Minion never heard it, and backs the walk (Michael, Dec 31: what the player knows never affects what NPCs do among
	# themselves). Undone again for the checks below.
	check(not no.call() and backs.call(), "having told only the Demonologist it was home doesn't")
	m.beliefs = m.beliefs.filter(func(b): return not b.get("backs", false))
	plan["walk_backing"].clear()
	plan["fake_sightings"].erase("%s:%d" % [m.id, nd])
	load("res://sim/caught_out.gd").note_home_told(w, d, nd)   # as the meeting notes it
	check(no.call(), "but having told the town so does")
	d.dialogue_memory.erase("night_accounts")
	d.dialogue_memory.erase("home_told_town")
	var home_was: String = m.home_block
	var watch: Dictionary = d.info_log[-1]["data"]
	m.home_block = Evil.strike_block(w, nd)
	watch["block"] = m.home_block
	check(no.call(), "nor on that night's murder block")
	m.home_block = home_was
	watch["block"] = home_was


func _mean(w, d) -> float:
	Mind.flush_beliefs(w)
	var goods: Array = w.living_good()
	var s: float = 0.0
	for l in goods:
		Mind.refresh_beliefs(w, l, " (test)")
		s += Mind.susp(l, d.id)
	return s / goods.size()
