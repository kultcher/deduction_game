## What a Medium learned the dead person was: their real gift, or a Burden they never told (Michael, Dec 29 and 30; docs/roles/medium.md, Part 3, row 5).
## Unlike what the dead saw or read, it's the Medium's own reading, about them: a good Medium whose gift worked has it right, and it's only ever learned at a
## good person's hearth, so it says they were good too. Someone living who claims that gift then lied, and so did the dead if they claimed another. An evil
## Medium's says nothing, and one whose gift was broken could be wrong. So the judge weighs it as it does a Gravedigger's reading of one person (the gift), or
## a Rumormonger's of a pair of one (the Burden).
## The card: {"kind": "report", "role": "medium", "source": the Medium, "data": {"dead", "block": their hearth, "gift" or "secret" ("beloved")}}.
extends RefCounted


static func gift(card: Dictionary) -> String:
	return str(card.data.get("gift", "")) if _own_reading(card) else ""


static func burden(card: Dictionary) -> String:
	return str(card.data.get("secret", "")) if _own_reading(card) else ""


static func told(card: Dictionary) -> bool:
	return gift(card) != "" or burden(card) != ""


static func _own_reading(card: Dictionary) -> bool:
	return str(card.get("role", "")) == "medium" and str(card.get("kind", "")) == "report" and card.get("data") is Dictionary and card.data.has("dead")


## The Burden as a Rumormonger's reading of one person, for the checks that read those.
static func as_rumour(card: Dictionary) -> Dictionary:
	var out: Dictionary = card.duplicate()
	out["role"] = "rumormonger"
	out["data"] = {"pair": [str(card.data.dead)], "secret": burden(card)}
	return out
