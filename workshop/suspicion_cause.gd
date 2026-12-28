## What a listener's suspicion of someone really rests on, for the words they give as their reason (Michael, Dec 27; docs/playtests/suspicion-journeys.md:
## eight of the nine biggest rises were explained by something vague or beside the point). Read from what the judge kept of its last refresh
## (Connections.refresh), as a reply to a case is (reply_reason.gd). Where that names several cards at once, a few are taken out in turn to see
## which mattered.
##
## Words only: whom they suspect, which cards they cite and how much those count still come from ReasonAttribution.
extends RefCounted
const Solver = preload("res://workshop/solver.gd")
const Tuning = preload("res://sim/tuning.gd")
const Whys = preload("res://workshop/reason_attribution_loo.gd")
const WatchReports = preload("res://workshop/watch_reports.gd")
const Profiles = preload("res://workshop/live_activity_profiles.gd")

## Kinds that can be said in a clause.
const SAYABLE := ["report", "sighting", "alibi", "refusal", "own_face"]
## Gifts whose reading says where people were that night.
const NIGHT_GIFTS := ["nightwatch", "wakeman", "monitor", "warden", "medium", "lamplighter", "confessor"]


## `cx`: the refresh's own inputs and result ({view, value, weigher, held, state, result}, as ReasonAttribution gets them). `target`: whom they
## suspect. `self_id`: the listener. `tests`: whether cards may be taken out to see (it takes time). `told`: whether the
## hearers have a card; one they haven't is no use, so isn't tried. `walked`: whether the listener knows better than a card because they walked
## there themselves, which needs no other card beside it. Returns {} when nothing particular stands out, else {"card", "beside"}: the card that did it, and the one it doesn't fit ({}
## for none found); and "why", the usual words for somebody else's reading.
static func of(cx: Dictionary, target: String, self_id: String, tests: bool, told: Callable, walked: Callable) -> Dictionary:
	var result: Dictionary = cx.get("result", {})
	if not result.has("items") or not result.has("posterior"):
		return {}
	var view: Dictionary = cx.view
	var causes: Array = []
	for it in result.items:
		causes.append({"push": float(it.lean.get(target, 0.0)), "cards": it.cards})
	causes.append({"push": float(result.get("core", {}).get("lean", {}).get(target, 0.0)), "cards": _core_cards(result)})
	causes.append({"push": float(result.get("cases", {}).get("lean", {}).get(target, 0.0)), "cards": []})
	causes = causes.filter(func(c): return c.push > 0.0)
	if causes.is_empty():
		return {}
	causes.sort_custom(func(a, b): return a.push > b.push)
	var whole: float = causes.reduce(func(t, c): return t + c.push, 0.0)
	# The same rule as a reply to a case: one cause did half the work, or the biggest two did between them (Michael, Dec 24).
	var bar: float = Tuning.Workshop.REPLY_MAIN_CAUSE * whole
	if causes[0].push + (causes[1].push if causes.size() > 1 else 0.0) < bar:
		return {}
	var test := {"cx": cx, "target": target, "drops": {}}
	for cause in causes.slice(0, 1 if causes[0].push >= bar else 2):
		var all: Array = cause.cards.map(func(id): return Solver.card_by_id(view, str(id))).filter(func(c): return not c.get("quoted", false) and told.call(c))
		var cards: Array = all.filter(func(c): return _bears(c, target, self_id))
		var card: Dictionary = _clear_cause(_nearest(cards, target), all, target, _home(view, target))
		if card.is_empty() and tests:
			card = _strongest(test, cards.filter(func(c): return str(c.kind) != "alibi" or str(c.source) == target), Tuning.Workshop.SPOKEN_CAUSE_TESTS)
		if not card.is_empty():
			var why: Array = Whys._report_why_pair(view, card, target, self_id) if str(card.kind) == "report" and str(card.source) != target else ["", ""]
			return {"card": card, "beside": _beside(test, view, card, target, self_id, result, tests and not walked.call(card)), "why": str(why[0 if str(card.source) == self_id else 1])}
	return {}


## What eases their mind about `target`, by the same rule on the side of trust: a love that explains a night out, somebody who watched them stay in,
## or a reading that speaks for them. Returns the card, or {}.
static func easing(cx: Dictionary, target: String, self_id: String, told: Callable) -> Dictionary:
	var result: Dictionary = cx.get("result", {})
	if not result.has("items") or not result.has("posterior"):
		return {}
	var causes: Array = result.items.map(func(it): return {"push": -float(it.lean.get(target, 0.0)), "cards": it.cards})
	causes.append({"push": -float(result.get("core", {}).get("lean", {}).get(target, 0.0)), "cards": _core_cards(result)})
	causes = causes.filter(func(c): return c.push > 0.0)
	if causes.is_empty():
		return {}
	causes.sort_custom(func(a, b): return a.push > b.push)
	if causes[0].push < Tuning.Workshop.REPLY_MAIN_CAUSE * causes.reduce(func(t, c): return t + c.push, 0.0):
		return {}
	var all: Array = causes[0].cards.map(func(id): return Solver.card_by_id(cx.view, str(id)))
	var may: Array = all.filter(func(c): return _speaks_for(c, all, target) and told.call(c))
	if may.size() == 1 and causes[0].cards.size() == 1:
		return may[0]
	var test := {"cx": cx, "target": target, "drops": {}}
	# One try: the latest told, a love or a witness before a reading.
	may.sort_custom(func(a, b): return _ease_rank(a) < _ease_rank(b) if _ease_rank(a) != _ease_rank(b) else str(a.id) < str(b.id))
	return may[0] if not may.is_empty() and _drop(test, str(may[0].id)) <= -Tuning.Workshop.SPOKEN_CAUSE_MIN_SHARE else {}


static func _ease_rank(card: Dictionary) -> int:
	return (100 if str(card.kind) == "report" else 0) - int(card.get("night", -1))


static func _speaks_for(card: Dictionary, beside: Array, target: String) -> bool:
	if card.get("quoted", false):
		return false
	match str(card.get("kind", "")):
		"secret_claim":
			# Their love explains a walk only if they were seen on one.
			return str(card.get("subject", "")) == target and str(card.data.get("secret_kind", "")) == "unrequited" and beside.any(func(c): return places_out(c, target))
		"alibi":
			return _stayed_in(card, target)
		"report":
			return str(card.source) != target and not card.has("relay_source") and target in _named(card)
	return false


static func _core_cards(result: Dictionary) -> Array:
	var core: Dictionary = result.get("core", {})
	var by_key: Dictionary = {}
	for it in result.items:
		by_key[str(it.key)] = it.cards
	var ids: Array = core.get("firsthand", []).duplicate()
	for key in core.get("seed", []) + core.get("members", []):
		for id in by_key.get(str(key), []):
			if id not in ids:
				ids.append(id)
	return ids


## Whether a card says something of `target`, or is something they said themselves.
static func _bears(card: Dictionary, target: String, self_id: String) -> bool:
	if str(card.get("kind", "")) not in SAYABLE or card.get("quoted", false) or card.get("player_word", false):
		return false
	if str(card.get("source", "")) == target:
		return true
	if target == self_id:
		return false
	return target in card.get("subjects", [card.get("subject", "")]) or target in WatchReports.seen(card) or target in _named(card)


static func _named(card: Dictionary) -> Array:
	var d: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
	return d.get("pair", []) + d.get("group", []) + d.get("trio", []) + [d.get("target", ""), d.get("executed", "")]


## Those likeliest to matter first: what was seen of them, then what they said themselves, then readings; the latest night first.
static func _nearest(cards: Array, target: String) -> Array:
	var rank := func(c): return (1 if str(c.source) == target else 0 if str(c.kind) == "sighting" else 2) * 100 - int(c.get("night", -1))
	cards.sort_custom(func(a, b): return rank.call(a) < rank.call(b) if rank.call(a) != rank.call(b) else str(a.id) < str(b.id))
	return cards


## The card that did it, where that needs no testing: the only one (its weight is the judge's), or something they said that another card (of `all`
## weighed with it) denies.
static func _clear_cause(cards: Array, all: Array, target: String, home: String) -> Dictionary:
	if cards.size() == 1:
		return cards[0]
	for c in cards:
		if str(c.source) == target and all.any(func(o): return o.id != c.id and int(o.get("night", -1)) == int(c.get("night", -1)) and _denies(c, o, target, home)):
			return c
	return {}


## The card whose loss would lower the suspicion most, among the first `most`.
static func _strongest(test: Dictionary, cards: Array, most: int) -> Dictionary:
	var best: Dictionary = {}
	var top: float = Tuning.Workshop.SPOKEN_CAUSE_MIN_SHARE
	for c in cards.slice(0, most):
		var d: float = _drop(test, str(c.id))
		if d >= top:
			best = c
			top = d
		if d >= Tuning.Workshop.REPLY_MAIN_CAUSE:
			break   # half of it on its own: nothing else can have done more than the rest
	return best


## The first of these that mattered.
static func _first(test: Dictionary, cards: Array, most: int) -> Dictionary:
	for c in cards.slice(0, most):
		if _drop(test, str(c.id)) >= Tuning.Workshop.SPOKEN_CAUSE_MIN_SHARE:
			return c
	return {}


static func _odds(p: float) -> float:
	var q: float = clampf(p, 1e-6, 1.0 - 1e-6)
	return log(q / (1.0 - q))


## The share of the suspicion that goes without this card.
static func _drop(test: Dictionary, id: String) -> float:
	if not test.drops.has(id):
		var cx: Dictionary = test.cx
		# A night's accounts are one thing to the judge: with many of them, trying one again takes seconds (6.5 s on the fourth day of playtest 76676).
		if id not in cx.held or cx.result.items.any(func(it): return id in it.cards and it.cards.size() > Tuning.Workshop.SPOKEN_TEST_MAX_CARDS):
			return 0.0
		var without: Dictionary = Whys.without_card(cx, id)
		var full: float = _odds(cx.result.get("judge_posterior", cx.result.posterior).get(test.target, 0.0))
		# Against how far above the start of it all they stand, so it means the same whether they're half sure or nearly certain.
		test.drops[id] = (full - _odds(without.get(test.target, 0.0))) / maxf(full - _odds(cx.result.prior.get(test.target, 0.0)), 0.1)
	return test.drops[id]


## What `card` doesn't fit, when it's something they said themselves: another account of their own of that night, somebody who saw otherwise, or
## the listener's own eyes. What contradicts it by its own words is taken at once; the rest only if it mattered to the judge.
static func _beside(test: Dictionary, view: Dictionary, card: Dictionary, target: String, self_id: String, result: Dictionary, tests: bool) -> Dictionary:
	if str(card.source) != target or str(card.kind) == "refusal" or int(card.get("night", -1)) < 0:
		return {}
	var night: int = int(card.night)
	var weighed: Dictionary = {}
	for it in result.items:
		if card.id in it.cards or card.id in it.get("ctx", []):
			for id in it.cards + it.get("ctx", []):
				weighed[id] = true
	for id in _core_cards(result):
		weighed[id] = true
	var others: Array = weighed.keys().map(func(id): return Solver.card_by_id(view, str(id))).filter(func(c): return str(c.get("id", "")) != str(card.id) and not c.get("quoted", false))
	var home: String = _home(view, target)
	var plain: Array = others.filter(func(c): return int(c.get("night", -1)) == night and _denies(card, c, target, home))
	plain.sort_custom(func(a, b): return _nearer(a, b, target, self_id))
	if not plain.is_empty():
		return plain[0]
	if not tests:
		return {}
	var may: Array = others.filter(func(c): return _tells_against(card, c, target))
	may.sort_custom(func(a, b): return _nearer(a, b, target, self_id))
	return _first(test, may, Tuning.Workshop.SPOKEN_BESIDE_TESTS)


## Their own words first, then the listener's own, then anyone else's.
static func _nearer(a: Dictionary, b: Dictionary, target: String, self_id: String) -> bool:
	var rank := func(c): return 0 if str(c.source) == target else 1 if str(c.source) == self_id else 2
	return rank.call(a) < rank.call(b) if rank.call(a) != rank.call(b) else str(a.id) < str(b.id)


## Whether the two can't both be so, of one night: "I was home" against their own work out that night or anyone who saw them out, and a sighting
## of theirs, or work of theirs, against somebody who watched them stay in.
static func _denies(card: Dictionary, other: Dictionary, target: String, home: String) -> bool:
	# "I saw Edda out", and somebody watched Edda stay in. Seen in two places is no contradiction: people walk.
	if str(card.kind) == "sighting" and str(card.source) == target and str(card.subject) != target and _stayed_in(other, str(card.subject)):
		return true
	for pair in [[card, other], [other, card]]:
		if at_home(pair[0], target) and (places_out(pair[1], target) or (_stayed_in(pair[0], target) and _saw_from_the_street(pair[1], target, home))):
			return true
	return false


## Whether a sighting `who` told puts them out of doors: on their own block they could have seen it from the window (Codex on #1591), as the judge
## reads it (LiveActivityProfiles.teller_place_eligible).
static func _saw_from_the_street(card: Dictionary, who: String, home: String) -> bool:
	return str(card.get("source", "")) == who and home != "" and str(card.get("block", "")) != home and Profiles.teller_place_eligible(card, [who])


static func _home(view: Dictionary, who: String) -> String:
	for p in view.people:
		if str(p.id) == who:
			return str(p.home)
	return ""


## "They were in all night", by themselves or by somebody who watched.
static func at_home(card: Dictionary, who: String) -> bool:
	return str(card.get("kind", "")) == "alibi" and who in card.get("subjects", [card.get("subject", "")])


static func _stayed_in(card: Dictionary, who: String) -> bool:
	return at_home(card, who) and str(card.source) != who


## Whether a card puts `who` out of doors that night: seen, or their own gift's work.
static func places_out(card: Dictionary, who: String) -> bool:
	if str(card.get("kind", "")) == "sighting":
		return who in card.get("subjects", [card.get("subject", "")])
	if str(card.get("kind", "")) != "report":
		return false
	return who in WatchReports.seen(card) or (str(card.source) == who and walks(str(card.get("role", ""))))


static func walks(role: String) -> bool:
	var def = preload("res://sim/content.gd").role_def(role)
	return def != null and def.night_walk


## "No one passed my house" against anyone seen out.
static func _tells_against(card: Dictionary, other: Dictionary, target: String) -> bool:
	return str(card.kind) == "report" and str(card.role) == "monitor" and not card.data.get("walked", false) \
		and str(other.get("source", "")) != target and not seen_out(other).is_empty()


## Whom a card saw out of doors.
static func seen_out(card: Dictionary) -> Array:
	return card.get("subjects", []) if str(card.get("kind", "")) == "sighting" else WatchReports.seen(card)
