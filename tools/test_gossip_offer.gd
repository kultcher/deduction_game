## An NPC that comes to the player with gossip has some to tell (playtest 84166, finding 1: Kiran's cost the
## player a phase and came to nothing; Social.has_gossip, gossip_item). Checks:
##   - only a hinted gift whose source it hides: that's no gossip to offer;
##   - only a secret: told, whatever the roll that would leave the way open to other news;
##   - a secret and other news: the roll still chooses between them.
##   godot --headless --path . --script res://tools/test_gossip_offer.gd
## A 7-NPC deal on day 1; what n has heard is placed directly, as the point is what it does with it.
extends SceneTree

const Social = preload("res://sim/social.gd")
const C = preload("res://sim/content.gd")
const Game = preload("res://game/game.gd")

var checks = 0
var fails = 0
var draw_direct := 0.99

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(4242, 7)
	var w = g.w
	var goods: Array = w.living_good()
	var n = goods[0]
	var src = goods[1]
	var owner = goods[2]
	w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, draw, _size):
		return draw_direct if topic == "approach_gossip_direct" else draw
	owner.secret = {}
	if owner.secret_mod == "":
		owner.secret_mod = "marked"
	n.known_secrets = {}
	var pack: String = C.HINT_PACKAGES.keys()[0]
	var hint := {"kind": "role_hint", "from": src.id, "about": src.id, "package": pack, "day_heard": w.day, "public": false}
	n.hearsay = [hint]
	check(not Social._gossip_items(w, n).is_empty() and not Social.has_gossip(w, n), "only a hint it can't name: nothing to offer")
	n.known_secrets = {owner.id: src.id}
	check(Social.has_gossip(w, n), "a secret is something to offer")
	var r: Dictionary = Social.gossip_item(w, n)
	check(not r["facts"].is_empty() and n.told_to.has("player|secret:" + owner.id), "with nothing else to tell, it tells the secret, roll or no roll")
	n.told_to.erase("player|secret:" + owner.id)
	n.hearsay = [{"kind": "sighting", "from": src.id, "about": owner.id, "block": "docks", "day": 0, "day_heard": w.day, "public": false}]
	r = Social.gossip_item(w, n)
	check(not r["facts"].is_empty() and str(r["facts"][0]["kind"]) == "sighting" and not n.told_to.has("player|secret:" + owner.id), "with other news and the roll against it, it tells the news and keeps the secret")
	n.told_to.clear()
	draw_direct = 0.0
	r = Social.gossip_item(w, n)
	check(not r["facts"].is_empty() and n.told_to.has("player|secret:" + owner.id), "with the roll for it, the secret first")
	print("Gossip offer: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
