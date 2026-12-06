## Pointing the player to who knows more (BACKLOG, Michael, Nov 29): asked about someone it
## hardly knows, an NPC names a living friend of theirs, once per subject, and the player
## records the bond.
## godot --headless --path . --script res://tools/test_point_to_friend.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const GameConversation = preload("res://game/game_conversation.gd")

var checks = 0
var fails = 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: ", message)

func _init() -> void:
	_points()
	print("%d checks, %d failures" % [checks, fails])
	quit()

func _pointer_line(reply: Dictionary) -> Dictionary:
	for l in reply.lines:
		if l is Dictionary and str(l.get("relationship", {}).get("told_by", "")) != "":
			return l
	return {}

## n's opinion of t, set to a level with no bond between them and the vibes roll ruled out.
func _ask(w, n, t, level: float) -> Dictionary:
	n.friends.erase(t.id)
	n.rivals.erase(t.id)
	n.npc_trust[t.id] = 0.5
	n.suspicion[t.id] = level
	n.traits["insight"] = 1.0
	n.dialogue_memory = {}
	return Mind.answer_opinion(w, n, t)

func _points() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.log_dir = "user://point_to_friend_tests"
	g.new_case(4242, 10)
	var w = g.w
	# A subject with a friend, and a good speaker who is neither of them.
	var bond: Dictionary = {}
	for b in w.town_relationships:
		if b.kind == "friend":
			bond = b
			break
	check(not bond.is_empty(), "the town has a friendship")
	if bond.is_empty():
		return
	var t = w.by_id[bond.people[0]]
	var f = w.by_id[bond.people[1]]
	var n = null
	for m in w.living_good():
		if not (m.id in bond.people) and not w.town_relationships.any(func(b): return m.id in b.people and t.id in b.people):
			n = m
			break
	check(n != null, "a speaker outside the bond")
	if n == null:
		return
	# Only friends other than the speaker, alive, by id: find the first one, as the code does.
	var expect: Array = []
	for b in w.town_relationships:
		if b.kind == "friend" and t.id in b.people:
			var o: String = b.people[1] if b.people[0] == t.id else b.people[0]
			if o != n.id and w.by_id[o].alive:
				expect.append(o)
	expect.sort()
	var reply: Dictionary = {}
	var got: Dictionary = {}
	for i in 20:
		n.told_to.erase("player|point_to_friend:" + t.id)
		reply = _ask(w, n, t, 0.3)
		got = _pointer_line(reply)
		if not got.is_empty():
			break
	check(not got.is_empty(), "hardly knowing them, the speaker points to a friend: %s" % str(reply.lines.map(func(l): return l.text)))
	if got.is_empty():
		return
	var fr = w.by_id[expect[0]]
	check(fr.name in got.statement, "it names %s, the first living friend by id: %s" % [fr.name, got.statement])
	check(got.relationship.people.has(t.id) and got.relationship.people.has(fr.id) and got.relationship.kind == "friend", "the line carries the bond")
	# Once per subject.
	reply = _ask(w, n, t, 0.3)
	check(_pointer_line(reply).is_empty(), "it doesn't point again for the same subject")
	# The player records a third party's bond the speaker stated.
	g.known_relationships = {}
	GameConversation._remember_spoken_relationship(g, got)
	check(GameConversation.known_relationship_notes(g, t.id).size() == 1, "the player now knows %s and %s are close" % [t.name, fr.name])
	# A bond a speaker didn't state outright isn't recorded for third parties.
	g.known_relationships = {}
	var bare: Dictionary = got.duplicate(true)
	bare.relationship.erase("told_by")
	GameConversation._remember_spoken_relationship(g, bare)
	check(GameConversation.known_relationship_notes(g, t.id).is_empty(), "a third party's bond without told_by isn't recorded")
	# A settled opinion (clear, or a doubt) doesn't point anywhere.
	n.told_to.erase("player|point_to_friend:" + t.id)
	check(_pointer_line(_ask(w, n, t, 0.1)).is_empty(), "a clear opinion doesn't point")
	n.told_to.erase("player|point_to_friend:" + t.id)
	check(_pointer_line(_ask(w, n, t, 0.6)).is_empty(), "a doubt doesn't point")
	# The speaker's own friend: they're the one who knows, so no pointer.
	n.told_to.erase("player|point_to_friend:" + t.id)
	n.friends.append(t.id)
	n.suspicion[t.id] = 0.3
	n.dialogue_memory = {}
	check(_pointer_line(Mind.answer_opinion(w, n, t)).is_empty(), "a friend of the subject doesn't point elsewhere")
	n.friends.erase(t.id)
	# With every friend dead, no pointer.
	n.told_to.erase("player|point_to_friend:" + t.id)
	for id in expect:
		w.by_id[id].alive = false
	var none: bool = true
	for i in 10:
		n.told_to.erase("player|point_to_friend:" + t.id)
		if not _pointer_line(_ask(w, n, t, 0.3)).is_empty():
			none = false
	check(none, "no living friend, no pointer")
