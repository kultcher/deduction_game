## Reports of who was out on a block at night: a Night Watch's list, which speaks of everyone, and the
## Wakeman's reading (experimental; Michael, Dec 24), which speaks of one person: seen out there, or not.
## The one place that knows how each says it, so the movement model, the doubts and the search read both alike.
extends RefCounted

const ROLES: Array = ["nightwatch", "wakeman"]


static func is_watch(card: Dictionary) -> bool:
	return str(card.get("kind", "")) == "report" and str(card.get("role", "")) in ROLES and card.get("data") is Dictionary


## Who it says was seen out there.
static func seen(card: Dictionary) -> Array:
	var data: Dictionary = card.get("data", {}) if card.get("data") is Dictionary else {}
	return seen_in(str(card.get("role", "")), data)


static func seen_in(role: String, data: Dictionary) -> Array:
	if role == "wakeman":
		return [data.who] if bool(data.get("out", false)) and data.has("who") else []
	return data.get("seen", []) if role == "nightwatch" else []


## The one person it speaks of, or "" where it speaks of everyone (a list leaves out whom it didn't see).
## Not naming the others is no word about them: the Storyteller picks whom a Wakeman learns of, and people
## read that choice as saying nothing (Michael, Dec 24: keep it simple).
static func only_about(card: Dictionary) -> String:
	return str(card.get("data", {}).get("who", "")) if str(card.get("role", "")) == "wakeman" and card.get("data") is Dictionary else ""
