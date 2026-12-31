## Nobody comes to the player with gossip the player has heard already, from anyone ("I'd prefer they just never approach if it's something the player has
## already heard", Michael, Dec 31). Should it go stale once they've offered, they tell something small instead: where they saw somebody by day, what
## somebody is like, or where somebody spends their time. True, new to the player, never of an Unrequited's beloved.
## The town is a real deal played to day 2, so that people have seen one another. What the speaker has heard, and the cards the player holds, are placed.
##   godot --headless --path . --script res://tools/test_small_talk.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const SmallTalk = preload("res://game/small_talk.gd")
const Social = preload("res://sim/social.gd")
const Heard = preload("res://game/heard_gossip.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var f: Dictionary = Seeds.search(2, func(_g): return {"found": true}, 10, Seeds.SEEDS_FROM, 1)
	var g = f.g
	var w = g.w
	var kinds := {}
	var wrong: Array = []
	for n in w.living():
		if n.silenced:
			continue
		n.known_secrets = {}
		n.hearsay = []
		for i in 12:
			var haunts: Dictionary = g.known_haunts.duplicate(true)
			var traits: Dictionary = {}
			for t in w.npcs:
				traits[t.id] = t.revealed_traits.duplicate()
			var r: Dictionary = {"lines": [], "facts": []}
			var any: bool = SmallTalk.tell(g, n, r)
			var kind := ""
			if not r.facts.is_empty():
				kind = "sighting"
				var fact: Dictionary = r.facts[0]
				if r.facts.size() != 1 or int(fact.phase) == C.NIGHT or str(fact.subject[0]) == n.id or not n.beliefs.any(func(b): return b.get("kind", "") == "saw" and str(b.who) == str(fact.subject[0]) and int(b.day) == int(fact.day) and int(b.phase) == int(fact.phase) and str(b.block) == str(fact.block)):
					wrong.append("%s: %s" % [n.id, str(fact)])
				preload("res://game/game_board.gd")._facts(g, r.facts)
			elif g.known_haunts != haunts:
				kind = "haunt"
			elif w.npcs.any(func(t): return traits[t.id] != t.revealed_traits):
				kind = "trait"
				if n.revealed_traits != traits[n.id]:
					wrong.append("%s told of itself" % n.id)
			else:
				kind = "nothing"
			kinds[kind] = int(kinds.get(kind, 0)) + 1
			if any != (kind != "nothing") or r.lines.size() != (2 if any else 0):
				wrong.append("%s (%s): %s" % [n.id, kind, str(r.lines)])
	check(kinds.has("sighting") and kinds.has("haunt") and kinds.has("trait"), "it's a daytime sighting, a haunt or a trait (%s)" % str(kinds))
	check(wrong.is_empty(), "one thing each time, true, by day, of somebody else (%d wrong: %s)" % [wrong.size(), str(wrong.slice(0, 2))])
	check(kinds.has("nothing"), "and once nothing is new to the player, nothing")
	# An Unrequited, with nobody else to talk about.
	var lover = w.living_good()[0]
	var loved = w.living_good()[1]
	lover.secret_mod = "unrequited"
	lover.beloved = loved.id
	for t in w.npcs:
		if t != loved:
			for k in C.TRAITS:
				t.revealed_traits[k] = "mid"
			g.known_haunts[t.id] = t.haunts.duplicate()
	loved.revealed_traits.clear()
	lover.beliefs = lover.beliefs.filter(func(b): return str(b.get("who", "")) == loved.id)
	SmallTalk.tell(g, lover, {"lines": [], "facts": []})
	check(loved.revealed_traits.is_empty(), "nothing of whom an Unrequited loves")
	# The whole visit: they came with gossip that has since gone stale.
	var n = w.living_good()[2]
	loved.revealed_traits.clear()
	check(Social.approach_open(w, n, "gossip").get("no_gossip", false), "with nothing heard, there's no gossip to open with")
	g.approach = {"npc": n, "agenda": "gossip"}
	g.state = "approach"
	var said: String = str(g.command("accept"))
	check(g.state == "talk" and said != "", "the visit goes on as a talk (%s)" % said.left(300).replace("\n", " | "))
	_heard(g)
	print("small talk: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## What counts as heard, by the cards the player holds.
func _heard(g) -> void:
	var w = g.w
	var good: Array = w.living_good()
	var n = good[0]
	var src = good[1]
	var about = good[2]
	n.secret_mod = ""
	src.claim_public = false
	src.max_tier = 0
	about.secret_known = false
	g.board.clear()
	var knows := func(it: Array) -> bool: return Heard.heard(g, n, it)
	var offers := func() -> bool: return Social.has_gossip(w, n, func(m, it): return Heard.heard(g, m, it))
	n.known_secrets = {}
	n.hearsay = [{"kind": "sighting", "from": src.id, "about": about.id, "block": "docks", "day": 1, "day_heard": 1, "public": false}]
	var card := {"kind": "sighting", "subject": [about.id], "block": "docks", "day": 1, "phase": C.NIGHT, "source": good[3].id}
	check(offers.call(), "a sighting the player hasn't heard is gossip")
	g.board.append(card)
	check(knows.call(["hearsay", 0]) and not offers.call(), "told without its witness's name, it's no news once anyone has said the same")
	src.alive = false   # the dead are named (Social.hides_source)
	check(offers.call(), "with the name, a second witness still is")
	card.source = src.id
	check(not offers.call(), "but not the same one")
	src.alive = true
	g.board.clear()
	var entry := {"role": "seer", "day": 1, "data": {"pair": [about.id, n.id], "yes": true}, "shared": false}
	n.hearsay = [{"kind": "reading", "from": src.id, "about": src.id, "entry": entry, "day_heard": 1, "public": false}]
	src.info_log = [entry]
	var fresh: bool = offers.call()
	g.board.append({"kind": "info", "role": "seer", "day": 1, "data": entry.data.duplicate(true), "source": "rumour", "anonymous": true})
	check(fresh and not offers.call(), "a reading heard at the tavern isn't brought again without its reader's name")
	g.board.clear()
	var gift: String = C.GOOD_ROLES.filter(func(r): return not w.standing_claims().any(func(pc): return str(pc.role) == r))[0]   # one nobody has claimed yet
	n.hearsay = [{"kind": "role_claim", "from": src.id, "about": src.id, "role": gift, "day_heard": 1, "public": false}]
	fresh = not knows.call(["hearsay", 0])
	g.board.append({"kind": "claim", "role": gift, "subject": [src.id], "source": src.id})
	check(fresh and knows.call(["hearsay", 0]), "nor a gift the player knows of")
	g.board.clear()
	n.hearsay = []
	n.known_secrets = {about.id: about.id}
	fresh = offers.call()
	g.board.append({"kind": "secret", "owner": about.id, "subject": [about.id], "source": about.id})
	check(fresh and not offers.call(), "nor a secret")
