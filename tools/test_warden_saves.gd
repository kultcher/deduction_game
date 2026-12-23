## Warden saves (Michael, Nov 20; BACKLOG "Rapport and Warden-credit leftovers" (b) and (c)):
##   (b) an evil Warden bluff takes a quiet night as a save at the door it says it guarded,
##       tells of it with the real Warden's line, and logs it as a lie; a night someone died
##       is no save, and a living Veteran claim halves its belief as for a real Warden;
##   (c) a good Warden with a save it believes in has a small extra reason to claim.
extends SceneTree
const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	_evil_fakes_quiet_night()
	_no_save_on_a_death_night()
	_good_save_reason_to_claim()
	_player_ward_takes_the_save()
	_town_hears_of_it()
	print("Warden saves: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _game():
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(54875, 10)
	g.w.day = 3
	return g

func _evil_warden(g):
	var e = g.w.npcs.filter(func(m): return m.is_evil() and m.alive)[0]
	e.claimed_role = "warden"
	e.claim_public = true
	e.warden_log = {"1": g.w.living_good()[0].id, "2": g.w.living_good()[1].id}
	return e

func _quiet(g, nd: int) -> void:
	g.w.dlog.add("quiet_night", "world", "", {"night": nd}, "Nobody died on night %d." % nd)

func _evil_fakes_quiet_night() -> void:
	var g = _game()
	var e = _evil_warden(g)
	_quiet(g, 2)
	var wd = C.role_def("warden")
	var saves: Dictionary = wd.told_saves(g.w, e)
	_check(saves.has("2") and saves["2"]["target"] == e.warden_log["2"] and not saves.has("1"), "an evil Warden bluff takes the quiet night as a save at its claimed door, and only that night")
	var before: int = g.w.dlog.entries.size()
	var res: Dictionary = wd.answer_gift_custom(g.w, e, true, 3, [], [], load("res://sim/mind.gd"), C.spoken_night, C.block_name)
	var said: String = " ".join(PackedStringArray(res.get("lines", []).map(func(l): return str(l.get("text", l)) if l is Dictionary else str(l))))
	var lied: bool = g.w.dlog.entries.slice(before).any(func(x): return x["type"] == "think" and x["data"].get("lie", false) and x["actor"] == e.id)
	_check(g.w.by_id[e.warden_log["2"]].name in said and lied, "it tells of the save in the Warden's words, and the lie is logged")
	var fact_save: bool = res.get("facts", []).any(func(f): return f.get("save_claim", false))
	_check(fact_save, "its card for that night carries the save claim, as a real Warden's does")
	# Steward A4: podium/night-duty alibi claiming that quiet-night save also logs a lie.
	var podium_before: int = g.w.dlog.entries.size()
	var duty: Dictionary = wd.night_duty_alibi(g.w, e, 2, false, "", load("res://sim/mind.gd"), C.block_name)
	var podium_lied: bool = g.w.dlog.entries.slice(podium_before).any(func(x): return x["type"] == "think" and x["actor"] == e.id and bool(x["data"].get("lie", false)))
	_check(bool(duty.get("fact", {}).get("save_claim", false)) and podium_lied, "an evil Warden podium/duty save claim also logs its lie")
	var again_before: int = g.w.dlog.entries.size()
	var duty_again: Dictionary = wd.night_duty_alibi(g.w, e, 2, false, "", load("res://sim/mind.gd"), C.block_name)
	var lied_again: bool = g.w.dlog.entries.slice(again_before).any(func(x): return x["type"] == "think" and x["actor"] == e.id and bool(x["data"].get("lie", false)))
	_check(bool(duty_again.get("fact", {}).get("save_claim", false)) and not lied_again, "asked about the same night again, it tells the same save without logging the lie twice")
	# A living Veteran claim halves the belief, below the bar: no save told.
	var vet = g.w.living_good()[2]
	g.w.public_claims.append({"who": vet.id, "role": "veteran"})
	var halved: bool = not wd.told_saves(g.w, e).has("2")
	_check(halved == (0.5 < Tuning.Roles.WARDEN_SAVE_BELIEF_MIN), "a Veteran's claim discounts it exactly as for a real Warden")

## Before the town, a Warden tells its saves on coming out and each new one at a later meeting; a bluffer sounds the
## same (Michael, Dec 22). The doors guarded and the saves are placed directly, as the night writes them.
func _town_hears_of_it() -> void:
	var MM = load("res://sim/mind_meeting.gd")
	var kinds: Array = []
	for evil in [false, true]:
		# A real good Warden, or an evil soul really dealt the Warden to bluff (setup only).
		var found: Dictionary = Seeds.search_deal(func(dg):
			for m in dg.w.living():
				if (m.is_evil() and str(dg.w.evil_plan["bluffs"].get(m.id, "")) == "warden") if evil else (not m.is_evil() and m.role == "warden"):
					return {"n": m.id}
			return {}, 10)
		_check(not found.is_empty(), "a deal with %s (setup only)" % ("an evil soul bluffing the Warden" if evil else "a good Warden"))
		if found.is_empty():
			continue
		var g = found.g
		var w = g.w
		w.day = 3
		var n = w.by_id[found.n]
		var doors: Array = w.living_good().filter(func(m): return m != n)
		n.warden_log = {"1": doors[0].id, "2": doors[1].id}
		if evil:
			_quiet(g, 1)
		else:
			n.warden_saves = {"1": {"target": n.warden_log["1"], "belief": 1.0, "quiet": 1}}
		var tag: String = "a bluffer" if evil else "a good Warden"
		var lines: Array = []
		var facts: Array = []
		MM._go_public(w, n, lines, facts)
		var cards: Array = facts.filter(func(f): return f.get("save_claim", false))
		_check(cards.size() == 1 and str(cards[0]["guard_claim"]) == str(n.warden_log["1"]) and bool(cards[0].get("public", false)), "%s coming out tells the town of its save" % tag)
		# Not only the player's card: every listener holds the save (Codex on #1304).
		var holds: Callable = func(l) -> int: return Seeds.held_cards(l.shadow if l.is_evil() else l, func(c): return str(c.content.get("guard_claim", "")) == str(n.warden_log["1"]) and str(c.source) == n.id and bool(c.content.get("save_claim", false))).size()
		var others: Array = w.living().filter(func(l): return l != n)
		_check(others.all(func(l): return holds.call(l) == 1), "%s: all %d listeners hold the save, once each" % [tag, others.size()])
		var keys: Array = cards[0].keys() if not cards.is_empty() else []
		keys.sort()
		kinds.append([keys, lines.size()])
		facts = []
		MM._go_public(w, n, [], facts)
		_check(not facts.any(func(f): return f.get("save_claim", false)), "%s doesn't repeat it" % tag)
		if evil:
			_quiet(g, 2)
			_check(w.dlog.entries.any(func(x): return x["type"] == "think" and x["actor"] == n.id and str(x["data"].get("use", "")) == "town_saves"), "and the lie is logged")
		else:
			n.warden_saves["2"] = {"target": n.warden_log["2"], "belief": 1.0, "quiet": 2}
		facts = []
		MM._go_public(w, n, [], facts)
		cards = facts.filter(func(f): return f.get("save_claim", false))
		_check(cards.size() == 1 and str(cards[0]["guard_claim"]) == str(n.warden_log["2"]), "%s already out tells the next one" % tag)
	_check(kinds[0] == kinds[1], "the two give the same card and as many lines: %s" % str(kinds))

func _no_save_on_a_death_night() -> void:
	var g = _game()
	var e = _evil_warden(g)
	_check(C.role_def("warden").told_saves(g.w, e).is_empty(), "with no quiet night, an evil Warden bluff claims no save")

func _good_save_reason_to_claim() -> void:
	var g = _game()
	var n = g.w.living_good()[0]
	n.role = "warden"
	n.claim_public = false
	var parts: Dictionary = {}
	C.role_def("warden").score_public_claim(g.w, n, parts)
	_check(not parts.has("save_to_tell"), "a good Warden with no save has no extra reason to claim")
	n.warden_saves = {"2": {"target": g.w.living_good()[1].id, "belief": 1.0}}
	parts = {}
	C.role_def("warden").score_public_claim(g.w, n, parts)
	_check(is_equal_approx(float(parts.get("save_to_tell", 0.0)), Tuning.Roles.WARDEN.save_claim_bonus), "a save it believes in is a reason to come out")

## Player Ward > Warden > Veteran (Michael, Dec 12): on a night the player's ward stopped the Demon
## at the door a good Warden guarded, the Warden earns no credit, in its own record or anyone's.
func _player_ward_takes_the_save() -> void:
	var g = _game()
	var wd = g.w.living_good().filter(func(m): return m.role != "warden")[0]
	wd.role = "warden"
	var t = g.w.living_good().filter(func(m): return m != wd)[0]
	var before_trust: float = wd.npc_trust.get(t.id, 0.5)
	g.w._warden_credit(wd, t.id, 3)
	_check(wd.warden_saves.has("3"), "control: with no ward at the door, the Warden takes the quiet night as its save")
	var g2 = _game()
	var wd2 = g2.w.by_id[wd.id]
	wd2.role = "warden"
	g2.w.ward_saves.append({"target": t.id, "night": 3})
	var n0: int = g2.w.dlog.entries.size()
	g2.w._warden_credit(wd2, t.id, 3)
	var logged: bool = g2.w.dlog.entries.slice(n0).any(func(e): return e["type"] == "warden_save_belief")
	_check(not wd2.warden_saves.has("3") and not logged and is_equal_approx(wd2.npc_trust.get(t.id, 0.5), before_trust), "the player's ward stopped the Demon at the same door: the Warden earns nothing, not even in its own record")
	var other = g2.w.living_good().filter(func(m): return m.id != wd2.id and m.id != t.id)[0]
	g2.w._warden_credit(wd2, other.id, 3)
	_check(wd2.warden_saves.has("3"), "a ward that saved someone at another door doesn't take this door's credit")
