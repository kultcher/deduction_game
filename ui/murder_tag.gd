extends RefCounted
## The "near the murder" tag (Michael, Dec 20): a night sighting or a Night Watch reading that
## places someone on a block where a murder happened that same night. Presentation only: it
## reads what the card states and the town-known murder scenes (block and public death night),
## never the grimoire, and it is never written onto the card or fact, which the judge, the
## Analyst and the Test juror read (Quill, Dec 20). Evil's planted sightings are tagged like any
## other: the tag says where the card puts someone, not whether it's true.

const C = preload("res://sim/content.gd")
const CardModel = preload("res://game/card_model.gd")

const LABEL = "near the murder"
## The tooltip line (wording Michael, Dec 21).
const TIP = "Near the murder: this places someone on the block where someone was killed, that same night."

## The blocks where someone was murdered, by night: {night: [block, ...]}. A Breathstealer's
## mark counts on the night they died, the night the town knows, not the visit (Michael, Dec 20).
static func murder_blocks(w) -> Dictionary:
	var out: Dictionary = {}
	if w == null:
		return out
	for sid in w.scenes:
		var sc: Dictionary = w.scenes[sid]
		var night: int = int(sc.get("day", -1))
		var b: String = str(sc.get("block", ""))
		if night < 1 or b == "":
			continue
		if not out.has(night):
			out[night] = []
		if not (b in out[night]):
			out[night].append(b)
	return out

## The block and night a card places someone at, or {} when it isn't a card the tag covers:
## a passer-by's window sighting or a street sighting at night (told firsthand, relayed, or a
## tavern rumour), or a Night Watch reading.
## Not the player's own lookout, not "I saw them leave their house" (they were at home, not
## out near it: Michael, Dec 20), and not the Monitor, Lamplighter, Dowser or a Medium's relay.
static func placement(w, card: Dictionary) -> Dictionary:
	var k: String = str(card.get("kind", ""))
	if k == "sighting":
		if int(card.get("phase", -1)) != C.NIGHT or card.get("vigil", false) or str(card.get("source", "")) == "player":
			return {}
		# A relay or a tavern rumour carries no "how": it is spoken as "was out on …", so it
		# places them out on that block like a street sighting (Codex on #1146).
		if not (str(card.get("how", "")) in ["window", "street", ""]):
			return {}
		var b: String = str(card.get("block", ""))
		if b == "" and str(card.get("loc", "")) != "":
			b = C.loc_block(str(card["loc"]))
		if b == "":
			return {}
		# Seen from a window leaving their house: that puts them at home, not out near the scene
		# (Michael, Dec 20). Read from the card's `detail`, what the spoken line said, so a lie or a
		# stolen face that says "out in the street" on the person's own block is tagged like the
		# line reads (Michael, Dec 20, via Seneschal). A window card without one (none the game
		# makes now) falls back to the town-known home.
		if str(card.get("how", "")) == "window":
			var det: String = str(card.get("detail", ""))
			if det == "leaving_home" or (det == "" and _home_block(w, card) == b):
				return {}
		return {"block": b, "night": int(card.get("day", -1))}
	if k == "info" and str(card.get("role", "")) == "nightwatch":
		var d = card.get("data", {})
		# "Nobody stirred" places no one, so it isn't tagged (Codex on #1146).
		if not (d is Dictionary) or str(d.get("block", "")) == "" or d.get("seen", []).is_empty():
			return {}
		var t: Dictionary = CardModel.when(card, -1, -1)
		return {"block": str(d["block"]), "night": int(t.get("day", -1))}
	if k == "info" and str(card.get("role", "")) == "wakeman":
		var wd = card.get("data", {})
		# Only someone it saw out is placed there; "not seen out" places no one.
		if not (wd is Dictionary) or str(wd.get("block", "")) == "" or not wd.get("out", false):
			return {}
		return {"block": str(wd["block"]), "night": int(CardModel.when(card, -1, -1).get("day", -1))}
	return {}

## True when the card places someone on a murder block on the night of that murder. Every death
## that night counts: there can be more than one.
static func near_murder(w, card: Dictionary, blocks = null) -> bool:
	var p: Dictionary = placement(w, card)
	if p.is_empty() or int(p["night"]) < 1:
		return false
	var by_night: Dictionary = blocks if blocks is Dictionary else murder_blocks(w)
	return str(p["block"]) in by_night.get(int(p["night"]), [])

## The home block of the person a card is about, as the town knows it (everyone's home is
## public), or "".
static func _home_block(w, card: Dictionary) -> String:
	var subj: Array = card.get("subject", [])
	if w == null or subj.size() != 1 or not w.by_id.has(str(subj[0])):
		return ""
	return str(w.by_id[str(subj[0])].home_block)
