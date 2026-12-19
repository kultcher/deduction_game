## Lie-about-me part 4 (docs/design/lied_about_me.md §4): lied about to its face, an NPC tells
## the NPCs it trusts. It passes on its "home" for that night and its distrust of the liar,
## through the existing share kinds, never to the liar and never to someone it doesn't trust.
##   godot --headless --path . --script res://tools/test_lied_gossip.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Social = preload("res://sim/social.gd")
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## What `s` would tell `l` over many tries (fresh each time): the lie-about-me items it offers.
func _offers(w, s, l, liar_id: String) -> Dictionary:
	var out: Dictionary = {"alibi": 0, "opinion": 0}
	for i in 300:
		s.told_to = {}
		var it = Social._pick_item(w, s, l)
		if it is Dictionary and str(it.get("lied_about_me", "")) == liar_id:
			out[str(it.get("kind", ""))] = int(out.get(str(it.get("kind", "")), 0)) + 1
	return out

func _init() -> void:
	var g := Game.new()
	g.detailed_logging = false
	g.new_case(FixtureSeeds.SEEDS_FROM, 10)
	var w = g.w
	w.day = 2
	var goods: Array = w.living_good()
	var v = goods[0]
	var liar = goods[1]
	var friend = goods[2]
	var stranger = goods[3]
	v.history[w.time_key(1, C.NIGHT)] = "home:" + v.home_block
	v.npc_trust[liar.id] = 0.6
	check(Social.caught_lying(w, v, liar.id, "sighting", {"day": 1}), "lied about to its face")
	check(v.dialogue_memory.get("lied_about_me", []).any(func(r): return r.liar == liar.id and int(r.night) == 1), "it remembers the lie, to tell")
	# Hearsay doesn't make a lie it can tell of.
	var other = goods[4]
	check(Social.caught_lying(w, v, other.id, "sighting", {"day": 1}, false) and not v.dialogue_memory.get("lied_about_me", []).any(func(r): return r.liar == other.id), "hearsay of a lie isn't remembered as one")
	v.traits.discretion = 0.0
	v.traits["confidence"] = 1.0
	v.npc_trust[friend.id] = 0.9
	var o: Dictionary = _offers(w, v, friend, liar.id)
	check(int(o.alibi) > 0 and int(o.opinion) > 0, "to a friend it trusts, it tells its home alibi and its distrust of the liar (%s)" % str(o))
	v.npc_trust[stranger.id] = 0.3
	var o2: Dictionary = _offers(w, v, stranger, liar.id)
	check(int(o2.alibi) == 0 and int(o2.opinion) == 0, "not to someone it doesn't trust")
	v.npc_trust[liar.id] = 0.9
	var o3: Dictionary = _offers(w, v, liar, liar.id)
	check(int(o3.alibi) == 0 and int(o3.opinion) == 0, "never to the liar")
	# Told once to each listener.
	v.told_to = {}
	var told: int = 0
	for i in 300:
		var it = Social._pick_item(w, v, friend)
		if it is Dictionary and str(it.get("lied_about_me", "")) == liar.id:
			Social._deliver(w, v, friend, it)
			told += 1
	check(told == 2, "each told once to a listener: the alibi and the distrust (%d)" % told)
	# Evil keeps to its cover (Codex on #762): an account saying it was out that night means no
	# home alibi or "I was home" opinion in private either.
	var ev = w.living().filter(func(x): return x.is_evil())[0]
	ev.dialogue_memory["lied_about_me"] = [{"liar": liar.id, "night": 1, "day": 2}]
	ev.traits.discretion = 0.0
	ev.traits["confidence"] = 1.0
	ev.npc_trust[friend.id] = 0.9
	ev.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "home": false}}
	var o4: Dictionary = _offers(w, ev, friend, liar.id)
	check(int(o4.alibi) == 0 and int(o4.opinion) == 0, "evil whose account says it was out doesn't say home in private (%s)" % str(o4))
	ev.dialogue_memory["night_accounts"] = {"1": {"kind": "alibi", "home": true}}
	var o5: Dictionary = _offers(w, ev, friend, liar.id)
	check(int(o5.alibi) > 0, "but with a home account it does (%s)" % str(o5))
	print("Lie gossip: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
