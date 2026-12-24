## Why a case can't be judged, filed or presented, in the player's words (Michael, Dec 23). The judge's own
## reasons are kept as they are: they're compared by their text and written to the log. This turns them into
## words only where the player reads them.
extends RefCounted

const GONE := "A card in this case is no longer on your board. Take it out."
## The judge's reason, by how it starts or what it holds -> what the player reads.
const STARTS := {
	"Connect evidence to the selected premise": "Link some evidence to this premise first.",
	"Missing or changed original evidence": GONE,
	"No supported reading is presented": "Nothing in this case can be weighed. Add a card the town can judge.",
	"Invalid reading challenge or missing grounds": "One of your challenges doesn't fit its reading. Change it, or remove it.",
	"Tavern rumours are unattributed": "Tavern gossip can't be used in a case.",
	"Circumstantial Evidence hubs support accusatory premises": "Circumstantial evidence only helps a case that accuses someone. Link it to a premise that does.",
	"Activity citations need an included": "The claim that explains someone's night out isn't in this case. Add it, or choose another reason.",
	"A role-declaration question needs": "Add this person's own claim to that gift, or a reading they gave with it.",
	"A reading question needs one identified": "Choose which of their readings this premise is about.",
}
const OPINION := "What someone thinks isn't evidence. Use the sightings or readings behind it."
## A card with "Can't be judged" on it (a trace on its own, say).
const CARD := "A case with a card the town can't judge can't be presented. Take that card out, or change it."
## A reason nobody expects to see in play: something in the saved case is broken.
const UNKNOWN := "Something in this case can't be judged. Try removing the card you added last."

## Reasons already written for the player, shown as they are.
const PLAIN := [
	"You called ",   # WorkshopCanvas.SIGNPOST_*
	"Choose what went wrong with the Medium's account",
	"Once the town has hanged someone",
	"With no Scion in this town",
	"Only a hidden secret can be argued this way",
	"No curse has fallen on the town",
	"Only those who voted to hang the Revenant",
	"Link at least two of that person's own readings",
	"Choose why their readings don't fit together",
	"Judged as if your challenges hold",
	"This town's script has no such burden",
]

## The codes LiveAssessment.prepare puts in front of a reason.
const CODES := ["missing_card", "cyclic_argument", "argument_depth", "unknown_listener", "cover_unavailable", "invalid_venue"]


## `issues` as the player reads them, each once. An unexpected one is logged as it was, once a game.
static func plain(g, issues: Array) -> Array:
	var out: Array = []
	for issue in issues:
		var words: String = _words(str(issue))
		if words == UNKNOWN:
			_log(g, str(issue))
		if words not in out:
			out.append(words)
	if GONE in out:
		out.erase(UNKNOWN)   # a card off the board also makes the case's sources differ: one cause, one line
	return out


static func _words(raw: String) -> String:
	var issue: String = _uncoded(raw)
	if PLAIN.any(func(p): return issue.begins_with(p)):
		return issue
	for start in STARTS:
		if issue.begins_with(start):
			return STARTS[start]
	if "is not evidence. Cite the" in issue:
		return OPINION
	if "isn't supported yet (" in issue or issue.begins_with("Incomplete or invalid "):
		return CARD
	return UNKNOWN


## Some of the judge's reasons come with their code in front ("missing_card: Missing or changed…", from
## LiveAssessment.prepare). The reason itself is what's matched and shown (Codex on #1369).
static func _uncoded(issue: String) -> String:
	var at: int = issue.find(": ")
	return issue.substr(at + 2) if at > 0 and issue.left(at) in CODES else issue


static func _log(g, issue: String) -> void:
	if g == null or g.w == null:
		return
	var seen: Array = g.w.get_meta("unworded_issues", [])
	if issue in seen:
		return
	g.w.set_meta("unworded_issues", seen + [issue])
	g.w.dlog.add("workshop_issue_unworded", "player", "", {"issue": issue}, "The player was shown a general line for this reason.")
