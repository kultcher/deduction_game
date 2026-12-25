## The warded NPC's thanks at the next meeting (Michael, Nov 29): a ward is announced, not shown.
##   - At the start of the meeting after a warded night, the warded NPC thanks the Demonologist
##     before the town, then says how the night went: the Demon didn't come, or it came and the
##     ward stopped it. Good and evil alike, and honestly: a ward on evil is harmless, and evil
##     doesn't fake an attack (not for now). "Came" is when the ward stopped the Demon
##     (World.ward_saves). The ward holds first: a Warden guarding the same door that night is
##     never what stopped it (Michael, Dec 12; Beadle's #952).
##     If the Demon took someone else that night, the warded one names them instead of calling
##     the night quiet, so the ward can't read as having stopped the kill. It's regret, not blame
##     (Michael, Dec 9; playtest 73881).
##   - Trust (Michael, Dec 12): only the warded NPC's. A quiet night gives it
##     Tuning.Trust.WARD_SIGIL_BONUS; a stopped attack gives it WARD_SIGIL_BONUS +
##     WARD_SIGIL_TARGET_BONUS, as showing the scorched sigil does. Given once, here.
##   - Credibility (Michael, Dec 12): a stopped attack is the player's ward proven right, so every
##     living listener records it as a claim proven right (Credibility.record_sigil, by the game,
##     which owns credibility). A quiet night proves nothing and gives none. Listeners also reweigh
##     any Warden's credit for that night.
##   - A stopped attack is a public fact: `ward_announced` (Lantern's #636 reads it as a Demon
##     victim's credibility). A quiet night proves nothing, so it posts no event.
##   - A silenced or dead warded NPC says nothing; the trust still applies.
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

static func _mind():
	return load("res://sim/mind.gd")

## Returns {who, night, attacked, lines} or {} when no one was warded last night. Call once, at
## the start of the meeting (before the testimony).
## `rewarded`: listeners the Demonologist already showed the scorched sigil to (game's
## sigil_heard), who had its trust then and don't get it twice (Codex on #639).
static func announce(w, rewarded: Array = []) -> Dictionary:
	var night: int = w.day - 1
	var id: String = str(w.ward_nights.get(night, ""))
	if id == "" or not w.by_id.has(id):
		return {}
	w.ward_nights.erase(night)
	var n = w.by_id[id]
	var attacked: bool = w.ward_saves.any(func(s): return int(s.get("night", -1)) == night and str(s.get("target", "")) == id)
	var M = _mind()
	var listeners: Array = w.living()
	if attacked:
		# Trust is the warded one's only (Michael, Dec 12); the town's share is credibility.
		if n.alive and not (n.id in rewarded):
			M.set_trust(w, n, n.trust + Tuning.Trust.WARD_SIGIL_BONUS + Tuning.Trust.WARD_SIGIL_TARGET_BONUS, "the Demonologist's ward stopped the Demon at my door")
	elif n.alive:
		M.set_trust(w, n, n.trust + Tuning.Trust.WARD_SIGIL_BONUS, "the Demonologist warded their door")
	var lines: Array = []
	var spoke: bool = n.alive and not n.silenced
	var kind: String = "scorched_sigil" if attacked else "ward"
	if spoke:
		# Said before the town, the ward is public knowledge, as showing its card made it: the
		# same record (World.warden_knows_ward reads it), then each listener reweighs a Warden's
		# credit for that night (Codex on #639).
		w.dlog.add("player_ward_context", "player", id, {"card": -1, "night": night, "kind": kind, "listeners": listeners.map(func(x): return x.id), "rewarded": [], "public": true, "announced": true})
		for l in listeners:
			w.reweigh_warden_credit_for_ward(l, night, kind, id)
	if spoke:
		lines.append(M.say_voiced(n, "ward_thanks", "I want to thank the Demonologist for placing a ward on my door last night."))
		if attacked:
			lines.append(M.say_voiced(n, "ward_thanks_attacked", "And it was well-timed, because the Demon came for me, and I'd be dead without it."))
			w.public_event("ward_announced", [id], id, {"night": night})
			load("res://sim/evil.gd").on_proven_innocent(w, id)
		else:
			var taken: Array = w.public_log.filter(func(e): return e["kind"] == "demon_death" and int(e["day"]) == night and not id in e["subjects"])
			if taken.is_empty():
				lines.append(M.say_voiced(n, "ward_thanks_quiet", "Thankfully, the Demon didn't come for me."))
			else:
				var name_of: String = " and ".join(PackedStringArray(taken.map(func(e): return w.by_id[e["subjects"][0]].name)))
				lines.append(M.say_voiced(n, "ward_thanks_other_victim", "I only wish it could have helped %s." % name_of, {"name": name_of}))
	w.dlog.add("ward_thanks", id, "", {"night": night, "attacked": attacked, "spoke": spoke},
		"%s %s the Demonologist's ward (%s)." % [n.name, "thanks the town for" if spoke else "says nothing of", "the Demon came and was stopped" if attacked else "a quiet night"])
	return {"who": id, "night": night, "attacked": attacked, "lines": lines}
