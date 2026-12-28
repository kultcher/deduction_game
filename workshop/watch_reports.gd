## The Night Watch's report on a block at night, which speaks of one person: seen out there, or not (the Wakeman's rules under the
## Night Watch's name; Michael, Dec 24 and 28). The one place that knows how it says it, so the movement model, the doubts and the search read it alike.
extends RefCounted

const ROLES: Array = ["nightwatch"]


static func is_watch(card: Dictionary) -> bool:
	return str(card.get("kind", "")) == "report" and str(card.get("role", "")) in ROLES and card.get("data") is Dictionary


## Who it says was seen out there.
static func seen(card: Dictionary) -> Array:
	var data: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
	return seen_in(str(card.get("role", "")), data)


static func seen_in(role: String, data: Dictionary) -> Array:
	return [data.who] if role in ROLES and bool(data.get("out", false)) and data.has("who") else []


## The one person it speaks of, or "" where it names nobody (its watcher's account of the round alone).
## Not naming the others is no word about them: the Storyteller picks whom a watch learns of, and people
## read that choice as saying nothing (Michael, Dec 24: keep it simple).
static func only_about(card: Dictionary) -> String:
	return str(card.get("data", {}).get("who", "")) if str(card.get("role", "")) in ROLES and card.get("data") is Dictionary else ""


## Whether all it says of that night is "I saw my own face" (Michael, Dec 28): it names nobody, and the face is a card of its own ("own_face").
static func own_face(role: String, data: Dictionary) -> bool:
	return role in ROLES and bool(data.get("own_face", false))
