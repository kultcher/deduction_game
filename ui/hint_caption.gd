## The caption under a role hint (Michael, Dec 21; playtest 35941, U3, option a): the spoken line
## stays as it is, and a small grey italic line under it, in the conversation and the text log,
## lists the gifts the hint's family could be on this case's script, each styled as a gift with
## its tooltip. It keeps his Nov 18 rule (a hint names a family, never the gift) and his Dec 20
## call against brackets inside spoken lines (the bracketed [Unrequited] tag he dropped).
extends RefCounted

const C = preload("res://sim/content.gd")

const LEAD = "Gifts it could be: "

## The caption for card `card`, or "" when it isn't a role hint.
static func caption(card: Dictionary, case_script = null) -> String:
	if str(card.get("kind", "")) != "hint":
		return ""
	var pk: String = str(card.get("package", ""))
	if not C.HINT_PACKAGES.has(pk):
		return ""
	var roles: Array = C.HINT_PACKAGES[pk]["roles"]
	if case_script != null:
		var on: Array = roles.filter(func(r): return r in case_script.town or r in case_script.minions or r in case_script.demons)
		if not on.is_empty():
			roles = on
	return LEAD + ", ".join(PackedStringArray(roles.map(func(r): return C.role_name(r))))

## The first caption among cards numbered `numbers`, looked up through `card_info` (number ->
## card), or "".
static func for_numbers(numbers: Array, card_info: Callable, case_script = null) -> String:
	if not card_info.is_valid():
		return ""
	for k in numbers:
		var text: String = caption(card_info.call(int(k)), case_script)
		if text != "":
			return text
	return ""
