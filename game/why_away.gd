## Why a card pointed away from somebody, for "Why you lost" (game/why_lost.gd): one short reason at most, and "" where no short one is true. The words
## are Michael's (approved Dec 31), and so is showing nothing. Each says only what the card said, or what really happened in the game that's over.
extends RefCounted
const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")

const DARK := "A Minion was hanged that day, so the Vindictus couldn't be seen that night, and this says they were."
const ATTACKED := "The Demon came to their door that night, so it wasn't them."
const WATCHED := "There was a murder that night, and you never saw them leave home."
const HOME := "There was a murder that night, and this says they were home."
const NOT_DEMON := "This said they weren't the Demon."
const NOT_EVIL := "This didn't count them among the evil."
const NO_EVIL := "This found no evil in them."   # a Confessor's (Michael, Jan 1)
const MINION := "This said they might be the %s, and a Minion isn't the Demon."
const BURDEN := "Only good people carry a Burden, and this said they did."
const BURDEN_PAIR := "Only good people carry a Burden, and this said one of these two did."
const CLAIM := "It matches the gift they claimed."


## `card` is as the board keeps it. The first that's true, in this order (Quill and Herald).
static func reason(w, who: String, card: Dictionary) -> String:
	var c: Dictionary = _plain(card)
	var role: String = str(c.get("role", ""))
	var d: Dictionary = c.get("data", {}) if c.get("data", {}) is Dictionary else {}
	var n = w.by_id[who]
	var night: int = int(c.get("day", -1)) if int(c.get("phase", C.NIGHT)) == C.NIGHT else -1
	var out: bool = _seen_out(c, who)
	# The Vindictus out of sight, and somebody seen: only by a Minion's hanging, not a Marked soul's.
	var dark: Dictionary = w.dark_nights.get(night, {})
	if out and not dark.is_empty() and not dark.get("marked", false) and str(dark.get("demon", "")) == w.demon_id:
		return DARK
	if _attacked(w, who, night) and (str(c.get("guard_claim", "")) == who or (role == "veteran" and str(c.get("source", "")) == who)):
		return ATTACKED
	if _murder(w, night):
		# On a night the Demon couldn't be seen, not seeing them says nothing.
		if str(c.get("source", "")) == "player" and (c.get("kind", "") == "vigil" or c.get("vigil", false)) and c.get("block", "") == n.home_block and not out and dark.is_empty():
			return WATCHED
		if c.get("kind", "") == "alibi" and c.get("home", false) and who in c.get("subject", []):
			return HOME
	if (role == "seer" and who in d.get("pair", []) and not d.get("yes", true)) or (role == "gainsayer" and str(d.get("person", "")) == who):
		return NOT_DEMON
	if role == "confessor" and str(d.get("target", "")) == who and bool(d.get("good", false)):
		return NO_EVIL
	if role == "dowser" and who in d.get("group", []) and int(d.get("count", -1)) == 0:
		return NOT_EVIL
	# A Scion that rose is the Demon now, so being one is no way not to be.
	if role == "archivist" and who in d.get("pair", []) and C.is_minion(str(d.get("role", ""))) and not (str(d.role) == "scion" and w.scion_rose != ""):
		return MINION % C.role_name(str(d.role))
	if role == "rumormonger" and who in d.get("pair", []):
		return BURDEN_PAIR
	if c.get("kind", "") == "secret" and c.get("burden", false) and str(c.get("owner", "")) == who:
		return BURDEN
	var claimed: String = str(n.claimed_role) if n.claim_public else ""
	if claimed != "" and str(c.get("source", "")) != who and (_names_gift(role, d, who, claimed) or (out and bool(C.ROLES.get(claimed, {}).get("night_walk", false)))):
		return CLAIM
	return ""


## What a card says, with a Medium's message as what it passes on: the reading or sighting is the dead person's.
static func _plain(card: Dictionary) -> Dictionary:
	if str(card.get("role", "")) != "medium":
		return card
	var data: Dictionary = card.get("data", {})
	var item: Dictionary = data.get("item", {})
	match str(item.get("type", "")):
		"reading":
			var e: Dictionary = item.entry
			return {"kind": "info", "source": data.get("dead", ""), "role": e.role, "data": e.get("data", {}), "day": e.get("day", -1), "phase": e.get("phase", C.NIGHT)}
		"sighting":
			return {"kind": "sighting", "source": data.get("dead", ""), "subject": [item.who], "day": item.night, "phase": C.NIGHT, "block": item.get("block", "")}
		"guard":
			return {"kind": "sighting", "source": data.get("dead", ""), "subject": [data.get("dead", "")], "guard_claim": item.who, "day": item.night, "phase": C.NIGHT}
	return {}


## Whether it's somebody else's word that they were out that night.
static func _seen_out(c: Dictionary, who: String) -> bool:
	if str(c.get("source", "")) == who or int(c.get("phase", C.NIGHT)) != C.NIGHT:
		return false
	return (c.get("kind", "") == "sighting" and who in c.get("subject", [])) or (c.get("kind", "") == "info" and who in Gifts.seen_out(c))


## Whether today's Demon went out and murdered someone that night. Not one that kills without leaving home, or a night after its visit; nor
## another's murder, the Maniac's or an earlier Demon's: somebody home that night could still be the Demon there is now.
static func _murder(w, night: int) -> bool:
	if night < 0 or C.is_day_demon(w.by_id[w.demon_id].role):
		return false
	return w.scenes.values().any(func(sc): return int(sc.get("day", -1)) == night and int(sc.get("trace_day", night)) == night and str(sc.get("trace", {}).get("actor", "")) == w.demon_id)


## Whether today's Demon came for them that night and was stopped. With a Maniac about, the log can't say which of the two came.
static func _attacked(w, who: String, night: int) -> bool:
	if night < 0 or C.is_day_demon(w.by_id[w.demon_id].role) or w.npcs.any(func(m): return m.role == "maniac" and (m.alive or int(m.death_day) >= night)):
		return false
	return w.dlog.entries.any(func(e): return e.type == "kill_failed" and str(e.actor) == w.demon_id and str(e.target) == who and int(e.day) == night)


## Whether a reading places the gift they claim: on them, on one of two with them in it, or (a Monitor's) abroad.
static func _names_gift(role: String, d: Dictionary, who: String, claimed: String) -> bool:
	match role:
		"clerk":
			return who in d.get("pair", []) and str(d.get("role", "")) == claimed
		"registrar":
			return str(d.get("target", "")) == who and bool(d.get("yes", false)) and claimed in d.get("roles", [])
		"monitor":
			return bool(d.get("walked", false)) and str(d.get("role", "")) == claimed
	return false
