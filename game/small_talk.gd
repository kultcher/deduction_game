## Someone who came to the player with gossip the player has heard since has something small to tell instead: where they saw somebody by day, what
## somebody is like, or where somebody spends their time ("I'd actually like to move away from the whole 'price of bread' thing entirely. Let a useless
## piece of gossip just be a daytime sighting, a trait reveal about someone else, or a haunt reveal", Michael, Dec 31). It's true, new to the player, and
## in the words the same things are told in when asked. Evil tells it as anyone would, but never where it saw a teammate (RecentSightings.append_to).
extends RefCounted

const Mind = preload("res://sim/mind.gd")
const Burdens = preload("res://sim/burdens.gd")
const RecentSightings = preload("res://game/recent_sightings.gd")
const Conversation = preload("res://game/game_conversation.gd")

## Adds it to `r` ({lines, facts, narration}). Whether there was anything.
static func tell(g, n, r: Dictionary) -> bool:
	var before: int = r.lines.size()
	var draw := RandomNumberGenerator.new()
	draw.seed = hash([g.w.seed_value, g.w.day, g.w.phase, n.id, "small_talk"])
	var tries: Array = []
	for t in g.w.living():
		# Nothing about whom an Unrequited loves.
		if t != n and not Burdens.shields_beloved(n, t.id):
			for kind in ["sighting", "haunt", "trait"]:
				tries.append([draw.randf(), t, kind])
	tries.sort_custom(func(a, b): return a[0] < b[0])
	for it in tries:
		match str(it[2]):
			"sighting":
				RecentSightings.append_to(g.w, n, it[1], r, g.board, "", true)
			"haunt":
				Conversation._maybe_tell_haunts(g, n, it[1], r, true)
			"trait":
				Conversation._maybe_tell_trait(g, n, it[1], r, true)
		if r.lines.size() > before:
			g.w.dlog.think(n.id, "gossip", "Has no real gossip: tells a %s of %s instead." % [it[2], it[1].name], {"about": it[1].id, "what": it[2]})
			# It leads as real gossip does: that's what they came with.
			r.lines.insert(before, Mind.say_voiced(n, "approach_open_gossip", "You'll want to hear this."))
			return true
	return false
