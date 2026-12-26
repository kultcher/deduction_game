## Cards told under a gift its teller has since taken back (sim/take_back.gd; docs/design/good_lies.md, section 4; Michael, Dec 24): their
## claim to it, and every reading they gave as it. The cards stay, marked. Worked out from the record each time, so nothing is written on
## the card: a case's own "withdrawn" mark is the judge's business.
extends RefCounted

const LABEL = "taken back"

## The day `card` was taken back, or 0 if it stands.
static func day_of(w, card: Dictionary) -> int:
	if w == null or w.claims_withdrawn.is_empty() or not card.get("kind", "") in ["claim", "info"]:
		return 0
	for r in w.claims_withdrawn:
		if str(card.get("source", "")) == str(r.who) and str(card.get("role", "")) == str(r.was):
			return int(r.day)
	return 0

## " (taken back on day 3)", or "".
static func note(w, card: Dictionary) -> String:
	var day: int = day_of(w, card)
	return " (%s on day %d)" % [LABEL, day] if day > 0 else ""
