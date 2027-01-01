## The words someone gives for suspecting someone (Michael, Dec 27; docs/playtests/suspicion-journeys.md): what really did it, and what it doesn't
## fit. "They said no one passed their house last night, but I saw Edda out."
##
## Only the words. Whom they accuse, what they decide to bring out, the cards they cite and what the town takes from it are all settled
## already, from the same reasons as before (MindNomination.case_against); this only changes how the reason they were about to give is said. So
## it names nothing the hearers haven't got: a card they haven't been told isn't said, only that there's cause to doubt.
##
## Evil gives its good self's reason by the same rule, as it always has.
extends RefCounted
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Cause = preload("res://workshop/suspicion_cause.gd")
const Chronology = preload("res://workshop/chronology.gd")
const Whys = preload("res://workshop/reason_attribution_whys.gd")
const Nomination = preload("res://sim/mind_nomination.gd")

## Tests play the same game with and without it: only the words may differ.
static var enabled: bool = true

## Said of a card of the speaker's own that the hearers haven't been told.
const UNTOLD := "but I've cause to doubt it"


## The words for `n`'s suspicion of `t_id`. `why` is the reason they'd have given ("" for none), and comes back unchanged when there's nothing
## better to say. `audience`: "town", or "player" for something said to the Demonologist alone.
static func of(w, n, t_id: String, why: String, audience: String = "town") -> String:
	if not enabled:
		return why
	if n.plotter and why != "" and why == str(load("res://sim/conspiracist.gd").reason(w, n, t_id).get("why", "")):
		return why
	# A sighting they're about to tell for the first time is said as it is: the town takes it down as evidence.
	if not w.workshop_cause.is_valid() or why.begins_with("I saw"):
		return why
	var mind = n.shadow if n.is_evil() and n.shadow != null else n
	# Taking cards out to see what mattered costs time, so only for a reason that names nothing.
	var vague: bool = names_nothing(why)
	var told: Callable = _told(w, mind, n, audience)
	var cause: Dictionary = w.workshop_cause.call(mind, t_id, audience, vague, told, func(card): return _own_walk(w, n, card) != "")
	# A reason that already names something gives way only to a plain contradiction: "they said they were home, but Jory saw them out".
	if cause.is_empty():
		return TURNED if vague and _just_turned(w) else why
	if not vague and cause.beside.is_empty():
		return why
	if not vague and not told.call(cause.beside):
		return why
	var said: String = clause(w, n, t_id, cause, told)
	return said if said != "" else why


## Whether evil leaves out a reason borrowed for the words alone: as often as Evil.cite does, but off the game's own dice, which words mustn't move.
static func careless(w, n, t_id: String) -> bool:
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, w.day, n.id, t_id, "careless_words"])
	return r.randf() < Tuning.Evil.CARELESS_BLUFF_INSIGHT_SCALE * (1.0 - float(n.traits.get("insight", 0.5)))


## Why they don't suspect `t_id`, said to the Demonologist: "" when nothing they've both heard stands out.
static func easing(w, n, t_id: String) -> String:
	if n.plotter:
		var plot: String = load("res://sim/conspiracist.gd").easing(w, n, t_id)
		if plot != "":
			return plot
	if not enabled or not w.workshop_easing.is_valid():
		return ""
	var mind = n.shadow if n.is_evil() and n.shadow != null else n
	var card: Dictionary = w.workshop_easing.call(mind, t_id, _told(w, mind, n, "player"))
	if card.is_empty():
		return ""
	var who: String = _witness(w, n, card)
	match str(card.kind):
		"secret_claim":
			var loved = w.by_id.get(str(card.data.get("beloved", "")))
			return "their love for %s explains why they were out" % loved.name if loved != null else "their love explains why they were out"
		"alibi":
			return "%s watched them go in %s, and never come out" % [who, C.spoken_when(int(card.night), w.day)] if who != "" else ""
		"report":
			return "%s own reading speaks for them" % "my" if who == "I" else "%s's reading speaks for them" % who if who != "" else ""
	return ""


## The town has just heard that a curse turned someone: everyone looks worse, and nothing says who (Michael, Dec 27).
const TURNED := "the curse has turned one of us, and I can't tell who"

static func _just_turned(w) -> bool:
	var last: Dictionary = {}
	for e in w.public_log:
		if str(e.get("kind", "")) in ["curse", "curse_lifted"]:
			last = e
	return str(last.get("kind", "")) == "curse" and int(last.get("day", -9)) >= w.day - 1


## Reasons that name nothing in particular.
const VAGUE := ["the reports considered together point toward them", "narrowing down who hasn't been cleared", "leaves them among the likeliest"]

static func names_nothing(why: String) -> bool:
	return why == "" or VAGUE.any(func(v): return v in why)


static func _told(w, mind, n, audience: String) -> Callable:
	var maps: Dictionary = Nomination._visibility_maps(w, mind, n)
	return func(card: Dictionary) -> bool:
		var id: String = str(card.get("id", ""))
		return Nomination._root_is_public(w, mind, n, id, maps["public"]) or (audience == "player" and maps["player"].has(id))


## `told`: whether the hearers have a card.
static func clause(w, n, t_id: String, cause: Dictionary, told: Callable) -> String:
	var card: Dictionary = cause.card
	var when: String = C.spoken_when(int(card.get("night", -1)), w.day) if int(card.get("night", -1)) >= 0 else ""
	if str(card.source) != t_id:
		var seen: String = _seen(w, n, card, t_id, when)
		return seen if seen != "" else str(cause.get("why", ""))
	var beside: Dictionary = cause.beside
	# Two accounts of their own of one night: home first, whichever they gave last.
	if not beside.is_empty() and str(beside.source) == t_id and told.call(beside):
		var home: Dictionary = card if Cause.at_home(card, t_id) else beside
		var away: Dictionary = beside if home == card else card
		# Owned to later, whatever they said it was for (Michael, Dec 28).
		if away.get("admitted", false):
			return "they said they were home %s, and later owned they'd been out" % when if _told_at(away) >= _told_at(home) else ""
		var out: String = _at_work(away)
		return "they said they were home %s, and also that they were %s" % [when, out] if out != "" else ""
	var first: String = _statement(w, card, when)
	if first == "":
		return ""
	var own: String = _own_walk(w, n, card)
	if own != "":
		return first + ", " + own
	if not beside.is_empty() and not told.call(beside) and str(beside.source) == n.id:
		return first + ", " + UNTOLD
	var second: String = _against(w, n, card, beside, t_id) if not beside.is_empty() and told.call(beside) else ""
	if second != "":
		return first + ", " + second
	# What they said is nothing against them by itself, only what it doesn't fit. Refusing to say is, and so is blaming a Changeling.
	return first if str(card.kind) in ["refusal", "own_face"] else ""


## What they said themselves.
static func _statement(w, card: Dictionary, when: String) -> String:
	match str(card.kind):
		"alibi":
			return "they said they were home %s" % when
		"refusal":
			return "they won't say where they were %s" % when
		"own_face":
			return "they said the Changeling wore their face %s" % when
		"sighting":
			if str(card.subject) == str(card.source):
				return ""   # owning to being out themselves, not something they saw (Codex on #1591)
			return "they said they saw %s out on %s %s" % [w.by_id[str(card.subject)].name, C.block_name(str(card.block)), when] if w.by_id.has(str(card.subject)) else ""
		"report":
			if str(card.role) == "monitor":
				if card.data.get("walked", false):
					return "they said a %s passed their house %s" % [C.role_name(str(card.data.get("role", ""))), when]
				return "they said no one passed their house %s" % when
			if Cause.walks(str(card.role)) and when != "":
				return "they said they were %s %s" % [_at_work(card), when]
	return ""


static func _told_at(card: Dictionary) -> int:
	return Chronology.tick(Chronology.statement_time(card))


## Their gift's work, as an outing. "" when they own to being out and don't say what for: that isn't ours to add (Codex on #1591).
static func _at_work(card: Dictionary) -> String:
	var block: String = str(card.get("data", {}).get("block", ""))
	match "warden" if card.has("guard_claim") else str(card.get("role", "")):
		"":
			return ""
		"nightwatch":
			return "keeping watch on %s" % C.block_name(block) if block in C.BLOCKS else "out keeping watch"
		"lamplighter":
			return "out walking the lamps"
		"warden":
			return "standing guard at someone's door"
	return "out on their duty"


## What was seen of them, or what a reading says of them (in its own approved words).
static func _seen(w, n, card: Dictionary, t_id: String, when: String) -> String:
	var who: String = _witness(w, n, card)
	if t_id in Cause.seen_out(card) and who != "" and when != "":
		var block: String = str(card.get("block", "")) if str(card.kind) == "sighting" else str(card.data.get("block", ""))
		return "%s saw them out%s %s" % [who, " on " + C.block_name(block) if block in C.BLOCKS else "", when]
	return ""


## What says otherwise.
static func _against(w, n, card: Dictionary, beside: Dictionary, t_id: String) -> String:
	var who: String = _witness(w, n, beside)
	if who == "":
		return ""
	if t_id in Cause.seen_out(beside):
		return "but %s saw them out" % who
	if Cause.at_home(beside, t_id):
		return "but %s saw them go in that night, and never come out" % who
	var about: Array = Cause.seen_out(beside)
	if str(card.kind) == "sighting":
		var x: String = str(card.subject)
		if Cause.at_home(beside, x):
			return "but %s saw %s go in, and never come out" % [who, w.by_id[x].name]
		return ""
	if about.is_empty() or not w.by_id.has(str(about[0])):
		return ""
	var x = w.by_id[str(about[0])]
	# One who walks every night passed it, whichever night they were seen. Not once they're dead, or have taken it back (Beadle's review, Dec 28).
	if x.alive and w.standing_claims().any(func(pc): return str(pc.get("who", "")) == x.id and str(pc.get("role", "")) == "lamplighter"):
		return "but %s walks the lamps past it every night" % x.name
	return "but %s saw %s out that night" % [who, x.name] if int(beside.night) == int(card.night) and str(beside.source) != x.id else ""


static func _witness(w, n, card: Dictionary) -> String:
	var by: String = str(card.get("relay_source", card.get("source", "")))
	if card.has("relay_source"):
		return ""
	return "I" if by == n.id else "the Demonologist" if by == "player" else w.by_id[by].name if w.by_id.has(by) else ""


## The speaker walked past that house themselves (evil: says so by its bluff): said outright if the town knows they walk the lamps, otherwise only
## that they've cause to doubt it.
static func _own_walk(w, n, card: Dictionary) -> String:
	if str(card.get("role", "")) != "monitor" or card.data.get("walked", false):
		return ""
	var night: int = int(card.night)
	var block: String = str(card.data.get("block", ""))
	# Whoever has said they were home that night, good or evil, says nothing of walking it (Codex on #1591).
	var account: Dictionary = n.dialogue_memory.get("night_accounts", {}).get(str(night), {})
	if str(account.get("kind", "")) == "alibi" and bool(account.get("home", true)):
		return ""
	if n.claim_public and Cause.walks(n.claimed_role) and n.claimed_role == "lamplighter":
		return "but I walk the lamps past it every night"
	if n.is_evil():
		return UNTOLD if _bluffed_past(w, n, night, block) else ""
	var was: String = str(n.history.get(w.time_key(night, C.NIGHT), ""))
	return UNTOLD if was.begins_with("night:") and block in C.route(n.home_block, w.loc_block(was)) else ""


## Whether the gift evil is bluffing would have taken it past that block that night, so the hint isn't proof of good (Michael, Dec 28: "Let evil
## bluff it"). Never its real walk: it goes by the made-up reading, the one it answers from if asked (one made up to match where it was seen is
## still its claim, and the town has that sighting already). A bluffed Warden or Confessor never
## grounds it, since the game puts their night on the block evil was really on (Warden.warden_door, Confessor.night_duty_alibi).
static func _bluffed_past(w, n, night: int, block: String) -> bool:
	var role: String = str(w.evil_plan.get("bluffs", {}).get(n.id, ""))
	var def = C.role_def(role)
	if def == null or night < int(def.min_gift_day):
		return false
	var at: String = ""
	match role:
		"lamplighter":
			return true   # its round goes past every house
		"medium":
			at = def.bluff_hearth(w, n, night)
		"nightwatch":
			at = str(load("res://sim/evil.gd")._own_fake_reading(n, night, role).get("data", {}).get("block", ""))
	return at != "" and block in C.route(n.home_block, at)
