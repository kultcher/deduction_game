## Static game content: map, occupations, cast pool, roles, hint packages.
## Pure data. Nothing here holds case state.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const RoleRegistry = preload("res://sim/role_registry.gd")

const DEMON_NIGHT_RULE = "The Demon does not kill on the night before you arrive. It kills from night 1."

## Q3 is deferred. Keep shared execution-priority plumbing inactive until the
## user authorizes action tuning; evidence updates remain independent of this.
const SHARED_EXECUTION_PRIORITY_WEIGHT = Tuning.Setup.SHARED_EXECUTION_PRIORITY_WEIGHT

const PHASES = ["Morning", "Afternoon", "Evening", "Night"]
const MORNING = 0
const AFTERNOON = 1
const EVENING = 2
const NIGHT = 3

const BLOCKS = {
	"square": {"name": "the Square", "trace": "straw from the square stables"},
	"market": {"name": "the Market", "trace": "black soot from the market forges"},
	"docks": {"name": "the Docks", "trace": "river mud from the docks"},
	"hill": {"name": "Chapel Hill", "trace": "pale chalk dust from the hill path"},
}

## Roads between blocks (night walkers follow the shortest route and can be seen, or drop
## things, anywhere along it). The Square is the hub; the Market and Chapel Hill also meet.
## Every block is joined to every other (the outer roads Market–Docks and Chapel Hill–Docks
## were added Oct 2026): nobody passes *through* a block on the way somewhere, so a walker
## is seen only at home or where they're going (the lamp route is the exception).
const ROADS = [["square", "market"], ["square", "docks"], ["square", "hill"], ["market", "hill"],
	["market", "docks"], ["hill", "docks"]]

## Shortest route between two blocks, inclusive of both ends.
## Night 0 is the night before the Demonologist arrived; nobody calls it "night 0".
static func night_name(nd: int) -> String:
	return "the night before you arrived" if nd == 0 else "night %d" % nd

const ORDINALS = ["first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth"]

## How a person would say which night they mean, speaking on `today`: "last night" for the
## most recent, otherwise "the second night" (night N is the Nth since the Demonologist
## came). Card and log text keeps night_name()'s numbers.
static func spoken_night(nd: int, today: int) -> String:
	if nd == 0:
		return "the night before you arrived"
	if nd == today - 1:
		return "last night"
	return ("the %s night" % ORDINALS[nd - 1]) if nd <= ORDINALS.size() else "night %d" % nd

## A night as an ordinal, never "last night": "the second night" (a voice slot that a line
## frames itself, e.g. "on {night}"; Herald's rebut_lied_about_me lines).
static func ordinal_night(nd: int) -> String:
	if nd == 0:
		return "the night before you arrived"
	return ("the %s night" % ORDINALS[nd - 1]) if nd >= 1 and nd <= ORDINALS.size() else "night %d" % nd

## A day as an ordinal, for text that isn't tied to today: "the second day".
static func spoken_day(d: int) -> String:
	return ("the %s day" % ORDINALS[d - 1]) if d >= 1 and d <= ORDINALS.size() else "day %d" % d

## spoken_night() as an adverbial: "last night", "on the second night".
static func spoken_when(nd: int, today: int) -> String:
	var s: String = spoken_night(nd, today)
	return s if s == "last night" or s.begins_with("the night before") else "on " + s

## Rewrite any "night 0" in player-facing text into natural phrasing.
static func natural_nights(text: String) -> String:
	if not ("night 0" in text or "Night 0" in text):
		return text
	var re = RegEx.new()
	re.compile("\\b(on |On )?([Nn])ight 0\\b")
	var out = ""
	var cursor = 0
	for m in re.search_all(text):
		out += text.substr(cursor, m.get_start() - cursor)
		var lead: String = m.get_string(1)
		var phrase = "the night before you arrived"
		if lead != "":
			phrase = lead + phrase
		elif m.get_string(2) == "N":
			phrase = "The night before you arrived"
		out += phrase
		cursor = m.get_end()
	return out + text.substr(cursor)

## The same night as the town hears it (Michael, Nov 29): to the player in private an NPC
## says "the night before you arrived"; at a meeting or the podium, where the whole town
## listens, "the night before the Demonologist arrived".
static func public_nights(text: String) -> String:
	return text.replace("the night before you arrived", "the night before the Demonologist arrived") \
		.replace("The night before you arrived", "The night before the Demonologist arrived")

## Someone's first-person report retold about them ("I looked at..." -> "they looked at...").
static func third_person(text: String) -> String:
	var out = text
	for pair in [["I am", "they are"], ["I was", "they were"], ["I'm", "they're"], ["I've", "they've"], ["I'd", "they'd"],
			["I", "they"], ["my", "their"], ["me", "them"], ["myself", "themselves"]]:
		var re = RegEx.new()
		re.compile("\\b%s\\b" % pair[0])
		out = re.sub(out, pair[1], true)
	return out

## A player vigil on `block` spots residents of `block` leaving home, and nothing else: not
## walkers who arrive from elsewhere or pass through (Michael, Nov 17, docs/design/vigil.md
## option A: the vigil aims at suspects, not at the Demon's likely target). The Lamplighter
## and Sexton walk every block, but leave home only on their own, so only a vigil there sees
## them (Michael, Nov 19). A Demon whose victim lives on its own block still leaves home.
## Night Watch still sees all traffic (`block in path`).
## `home` is the walker's home block. A route starts there, but a tour of every block runs in
## the town's block order, so callers that know the walker pass it (Codex on #300); without
## it, the path's first block stands in.
static func vigil_sees_path(block: String, path: Array, home: String = "") -> bool:
	return not path.is_empty() and (home if home != "" else str(path.front())) == block

static func route(a: String, b: String) -> Array:
	if a == b:
		return [a]
	var prev = {a: ""}
	var queue: Array = [a]
	while not queue.is_empty():
		var cur: String = queue.pop_front()
		for r in ROADS:
			var nxt = ""
			if r[0] == cur:
				nxt = r[1]
			elif r[1] == cur:
				nxt = r[0]
			if nxt != "" and not prev.has(nxt):
				prev[nxt] = cur
				queue.append(nxt)
	if not prev.has(b):
		return [a, b]
	var path: Array = [b]
	while path[0] != a:
		path.push_front(prev[path[0]])
	return path

const LOCATIONS = {
	"tavern": {"name": "the Drowned Lamb tavern", "block": "square"},
	"well": {"name": "the town well", "block": "square"},
	"smithy": {"name": "the smithy", "block": "market"},
	"bakery": {"name": "the bakery", "block": "market"},
	"wharf": {"name": "the wharf", "block": "docks"},
	"mill": {"name": "the mill", "block": "docks"},
	"chapel": {"name": "the chapel", "block": "hill"},
	"graveyard": {"name": "the graveyard", "block": "hill"},
}

## Player-only buildings: never visited, worked at, haunted, or searched by NPCs so
## schedule, drop, totem, and trace tables stay strictly over the 8 town locations.
const PLAYER_BUILDINGS = {
	"town_hall": {"name": "the Town Hall", "block": "square"},
}

static func is_player_building(l: String) -> bool:
	return PLAYER_BUILDINGS.has(l)

## 28 bespoke tactile 2-location trade tokens / pocket curios (keys sorted alphabetically: "a:b").
const TRACE_TOKENS = {
	"bakery:chapel": "a stamped wafer-iron brass pin",
	"bakery:graveyard": "a scorched mourning-loaf tally wooden peg",
	"bakery:mill": "a brass grain-measure token",
	"bakery:smithy": "a blackened oven-latch cotter pin",
	"bakery:tavern": "a grease-darkened brass farthing",
	"bakery:well": "a knotted linen apron-tie",
	"bakery:wharf": "a stamped wooden flour-cask tally",
	"chapel:graveyard": "a tarnished pewter rosary bead",
	"chapel:mill": "a waxed tithe-ledger cord",
	"chapel:smithy": "a wrought-iron votive spike",
	"chapel:tavern": "a stub of beeswax-and-tallow taper",
	"chapel:well": "a chipped stoneware ewer stopper",
	"chapel:wharf": "a salt-dulled alms-box copper piece",
	"graveyard:mill": "a frayed hessian sack-buckle",
	"graveyard:smithy": "an iron spade-collar rivet",
	"graveyard:tavern": "a stopper from a dark glass flask",
	"graveyard:well": "a rusted iron lantern-hook",
	"graveyard:wharf": "a knotted tarred-hemp lashing",
	"mill:smithy": "a greased iron mill-spindle wedge",
	"mill:tavern": "a notched wooden malt-tally stick",
	"mill:well": "a copper-riveted leather bucket strap",
	"mill:wharf": "a curved iron sack-stitching needle",
	"smithy:tavern": "a hand-forged horseshoe nail",
	"smithy:well": "a heavy iron chain-link pin",
	"smithy:wharf": "a verdigris-stained copper boat-rivet",
	"tavern:well": "a waxed oak tap-bung",
	"tavern:wharf": "a tarnished copper dockside drink-token",
	"well:wharf": "a braided reed-and-hemp draw-cord",
}

## Complete 56-triple catalog of bespoke 3-location lingering scents (keys sorted alphabetically: "a:b:c").
const TRACE_SCENTS = {
	"bakery:chapel:graveyard": "charred rosemary and beeswax",
	"bakery:chapel:mill": "warm wheat-flour and altar wax",
	"bakery:chapel:smithy": "charcoal smoke and melted tallow",
	"bakery:chapel:tavern": "spiced crust and candle-smoke",
	"bakery:chapel:well": "damp limewash and warm dough",
	"bakery:chapel:wharf": "salted biscuit and lamp-oil",
	"bakery:graveyard:mill": "dry chaff and turned earth",
	"bakery:graveyard:smithy": "hearth-soot and wet iron",
	"bakery:graveyard:tavern": "wood-ash and spilled dark ale",
	"bakery:graveyard:well": "cold clay and woodsmoke",
	"bakery:graveyard:wharf": "smoked salt and damp hemp",
	"bakery:mill:smithy": "toasted grain and hot iron",
	"bakery:mill:tavern": "warm yeast and sour mash",
	"bakery:mill:well": "damp meal-sacks and cold stone",
	"bakery:mill:wharf": "milled flour and river-brine",
	"bakery:smithy:tavern": "hearth-smoke and scorched ash",
	"bakery:smithy:well": "quenched cinders and steamed bread",
	"bakery:smithy:wharf": "coal-tar and scorched timber",
	"bakery:tavern:well": "wet cooper's oak and yeast",
	"bakery:tavern:wharf": "spiced rum, salt, and woodsmoke",
	"bakery:well:wharf": "brackish water and damp sacking",
	"chapel:graveyard:mill": "dried herbs, chaff, and old stone",
	"chapel:graveyard:smithy": "cold iron, soot, and yew-resin",
	"chapel:graveyard:tavern": "snuffed tallow and damp wool",
	"chapel:graveyard:well": "wet moss, cold stone, and iron",
	"chapel:graveyard:wharf": "tarred rope and church-incense",
	"chapel:mill:smithy": "linseed oil, grain-dust, and smoke",
	"chapel:mill:tavern": "beeswax, barley, and old oak",
	"chapel:mill:well": "wet limestone and crushed grain",
	"chapel:mill:wharf": "hemp canvas, wax, and river-mist",
	"chapel:smithy:tavern": "lamp-soot, hot brass, and ale",
	"chapel:smithy:well": "wet slate and quenched iron",
	"chapel:smithy:wharf": "pitch-smoke and oxidized copper",
	"chapel:tavern:well": "candle-tallow and damp flagstones",
	"chapel:tavern:wharf": "whale-oil, salt spray, and sour wine",
	"chapel:well:wharf": "cold river-fog and wet stone",
	"graveyard:mill:smithy": "axle-grease, loam, and iron filings",
	"graveyard:mill:tavern": "damp straw, malt, and nightsoil",
	"graveyard:mill:well": "waterlogged timber and crushed reeds",
	"graveyard:mill:wharf": "turned earth, wet hemp, and silt",
	"graveyard:smithy:tavern": "coal-ash, wet leather, and spirits",
	"graveyard:smithy:well": "rusted iron and damp clay",
	"graveyard:smithy:wharf": "pine-tar, peat smoke, and rust",
	"graveyard:tavern:well": "mildewed cellar-stone and wet wool",
	"graveyard:tavern:wharf": "bilge-salt, cheap gin, and damp earth",
	"graveyard:well:wharf": "river-silt, wet rope, and moss",
	"mill:smithy:tavern": "forge-smoke, roasted malt, and grease",
	"mill:smithy:well": "wet grindstone grit and oiled iron",
	"mill:smithy:wharf": "tarred cordage, grease, and coal-dust",
	"mill:tavern:well": "soaked barley-barrels and cold well-water",
	"mill:tavern:wharf": "grain-sacks, salt fish, and stale beer",
	"mill:well:wharf": "river damp, wet timber, and mill-weed",
	"smithy:tavern:well": "quenched iron, wet cobbles, and ale",
	"smithy:tavern:wharf": "coal-tar, forge-soot, and stale ale",
	"smithy:well:wharf": "brine-rusted iron and wet hemp",
	"tavern:well:wharf": "pitched barrels, river-brine, and wet cork",
}

const LOC_SCENT_NOTES = {
	"bakery": "warm yeast",
	"chapel": "beeswax incense",
	"graveyard": "damp yew and loam",
	"mill": "crushed grain",
	"smithy": "coal-smoke",
	"tavern": "spilled ale",
	"well": "wet stone",
	"wharf": "brine and tar",
}

static func loc_list_or(locs: Array) -> String:
	var names: Array = locs.map(func(l): return LOCATIONS[l]["name"] if LOCATIONS.has(l) else str(l))
	if names.is_empty():
		return ""
	if names.size() == 1:
		return names[0]
	if names.size() == 2:
		return "%s or %s" % [names[0], names[1]]
	return "%s, or %s" % [", ".join(PackedStringArray(names.slice(0, names.size() - 1))), names[-1]]

static func trace_token_label(locs: Array) -> String:
	var sorted_locs: Array = locs.duplicate()
	sorted_locs.sort()
	var key: String = ":".join(PackedStringArray(sorted_locs))
	return TRACE_TOKENS.get(key, "a worn trade token")

static func trace_scent_label(locs: Array) -> String:
	var sorted_locs: Array = locs.duplicate()
	sorted_locs.sort()
	var key: String = ":".join(PackedStringArray(sorted_locs))
	if TRACE_SCENTS.has(key):
		return TRACE_SCENTS[key]
	var notes: Array = sorted_locs.slice(0, 2).map(func(l): return LOC_SCENT_NOTES.get(l, l))
	return " and ".join(PackedStringArray(notes))

## shifts: day phases this occupation always works (at least one). Known to the player.
const OCCUPATIONS = {
	"innkeeper": {"title": "innkeeper", "work": "tavern", "shifts": [2]},
	"priest": {"title": "priest", "work": "chapel", "shifts": [0]},
	"groundskeeper": {"title": "groundskeeper", "work": "graveyard", "shifts": [1]},
	"smith": {"title": "blacksmith", "work": "smithy", "shifts": [0]},
	"baker": {"title": "baker", "work": "bakery", "shifts": [0]},
	"fisher": {"title": "fisher", "work": "wharf", "shifts": [0]},
	"miller": {"title": "miller", "work": "mill", "shifts": [1]},
	"water_carrier": {"title": "water carrier", "work": "well", "shifts": [1]},
	"ostler": {"title": "ostler", "work": "tavern", "shifts": [0]},
	"net_mender": {"title": "net mender", "work": "wharf", "shifts": [1]},
}

## Social traits, 0..1. Each entry is [base, volatility]: the case value is rolled once as
## base ± volatility and stays constant for the case.
##  privacy:    how closed they are about themselves (role, relationships, whereabouts)
##  discretion: how little they pass on about others (a busybody is low; was Gossip, inverted,
##              Michael, Dec 18)
##  confidence: boldness of lies when pushed; conviction in nominating/voting; slow opinion shifts
##  insight:    keenness of logic; resistance to weak arguments
##  composure:  emotional control; hides attitude cues; resists pressure (and paranoia)
## style is used by dialogue templates.
## Each character's colour (their name and speech), chosen to read well on a dark background
## and to stay distinguishable from each other.
const CAST_COLORS = {
	"agnes": Color(0.98, 0.62, 0.42), "bart": Color(0.55, 0.78, 0.98), "constance": Color(0.86, 0.60, 0.95),
	"dorian": Color(0.62, 0.92, 0.55), "edda": Color(0.98, 0.86, 0.40), "fenwick": Color(0.40, 0.90, 0.85),
	"greta": Color(0.98, 0.52, 0.68), "hollis": Color(0.75, 0.72, 0.98), "isolde": Color(0.95, 0.75, 0.55),
	"jory": Color(0.60, 0.98, 0.78),
	"kiran": Color(1.00, 0.74, 0.22), "lian": Color(0.80, 0.88, 0.42), "merrin": Color(1.00, 0.47, 0.40),
	"nisha": Color(0.38, 0.72, 1.00), "odette": Color(0.96, 0.45, 0.95),
}

static func npc_color(id: String) -> Color:
	return CAST_COLORS.get(id, Color(0.85, 0.85, 0.85))

const CAST = [
	{"id": "agnes", "name": "Agnes", "pron": "she", "style": "warm", "blurb": "a widow who knows everyone's business",
		"traits": {"privacy": [0.2, 0.1], "discretion": [0.1, 0.05], "confidence": [0.5, 0.2], "insight": [0.4, 0.15], "composure": [0.3, 0.1]}},
	{"id": "bart", "name": "Bartholomew", "pron": "he", "style": "gruff", "blurb": "a broad-shouldered man of few words",
		"traits": {"privacy": [0.7, 0.1], "discretion": [0.85, 0.1], "confidence": [0.75, 0.1], "insight": [0.4, 0.2], "composure": [0.7, 0.1]}},
	{"id": "constance", "name": "Constance", "pron": "she", "style": "formal", "blurb": "precise, pious and quick to judge",
		"traits": {"privacy": [0.5, 0.2], "discretion": [0.6, 0.2], "confidence": [0.8, 0.05], "insight": [0.6, 0.1], "composure": [0.5, 0.2]}},
	{"id": "dorian", "name": "Desmond", "pron": "he", "style": "nervous", "blurb": "a twitchy young man who sleeps badly",
		"traits": {"privacy": [0.75, 0.15], "discretion": [0.5, 0.25], "confidence": [0.2, 0.1], "insight": [0.5, 0.2], "composure": [0.15, 0.1]}},
	{"id": "edda", "name": "Edda", "pron": "she", "style": "plain", "blurb": "cheerful, practical, hard to rattle",
		"traits": {"privacy": [0.4, 0.25], "discretion": [0.4, 0.1], "confidence": [0.55, 0.1], "insight": [0.55, 0.1], "composure": [0.85, 0.05]}},
	{"id": "fenwick", "name": "Finnegan", "pron": "he", "style": "warm", "blurb": "a jovial storyteller with a loose tongue",
		"traits": {"privacy": [0.15, 0.1], "discretion": [0.2, 0.15], "confidence": [0.6, 0.25], "insight": [0.3, 0.1], "composure": [0.4, 0.2]}},
	{"id": "greta", "name": "Greta", "pron": "she", "style": "gruff", "blurb": "sharp-eyed and suspicious of outsiders",
		"traits": {"privacy": [0.8, 0.05], "discretion": [0.7, 0.2], "confidence": [0.7, 0.15], "insight": [0.75, 0.1], "composure": [0.6, 0.15]}},
	{"id": "hollis", "name": "Howell", "pron": "he", "style": "formal", "blurb": "an old scholar who weighs every word",
		"traits": {"privacy": [0.6, 0.1], "discretion": [0.75, 0.3], "confidence": [0.45, 0.1], "insight": [0.9, 0.05], "composure": [0.8, 0.1]}},
	{"id": "isolde", "name": "Isobel", "pron": "she", "style": "nervous", "blurb": "soft-spoken and easily frightened",
		"traits": {"privacy": [0.65, 0.2], "discretion": [0.55, 0.15], "confidence": [0.25, 0.15], "insight": [0.45, 0.25], "composure": [0.25, 0.15]}},
	{"id": "jory", "name": "Jory", "pron": "he", "style": "plain", "blurb": "a cheerful lad who never stops moving",
		"traits": {"privacy": [0.3, 0.3], "discretion": [0.3, 0.2], "confidence": [0.5, 0.3], "insight": [0.35, 0.15], "composure": [0.45, 0.25]}},
	# Affable and quick-witted; loves everyone else's business, guards his own; deflects with humour.
	{"id": "kiran", "name": "Kiran", "pron": "he", "style": "warm", "blurb": "an affable wit who loves everyone's business but his own",
		"traits": {"privacy": [0.8, 0.1], "discretion": [0.15, 0.1], "confidence": [0.6, 0.15], "insight": [0.55, 0.15], "composure": [0.7, 0.1]}},
	# Blunt, practical, quietly generous; no patience for speculation, moved by hard evidence.
	{"id": "lian", "name": "Lian", "pron": "she", "style": "gruff", "blurb": "blunt and practical, with no patience for idle talk",
		"traits": {"privacy": [0.45, 0.15], "discretion": [0.8, 0.1], "confidence": [0.6, 0.15], "insight": [0.8, 0.1], "composure": [0.7, 0.1]}},
	# A theatrical worrier who predicts catastrophe loudly, and is first to help when it comes.
	{"id": "merrin", "name": "Merritt", "pron": "they", "style": "nervous", "blurb": "a theatrical worrier who always sees disaster coming",
		"traits": {"privacy": [0.2, 0.1], "discretion": [0.15, 0.1], "confidence": [0.6, 0.2], "insight": [0.25, 0.1], "composure": [0.15, 0.1]}},
	# Patient, observant, keeps confidences; asks precise questions; clings to a theory she's built.
	{"id": "nisha", "name": "Nisha", "pron": "she", "style": "formal", "blurb": "patient and observant, and slow to let go of a theory",
		"traits": {"privacy": [0.7, 0.1], "discretion": [0.8, 0.1], "confidence": [0.85, 0.05], "insight": [0.85, 0.05], "composure": [0.75, 0.1]}},
	# Quiet, dryly funny, fiercely independent; remembers promises and slights; won't follow a crowd.
	{"id": "odette", "name": "Odette", "pron": "she", "style": "plain", "blurb": "quiet, dry and fiercely her own woman",
		"traits": {"privacy": [0.7, 0.1], "discretion": [0.7, 0.15], "confidence": [0.8, 0.1], "insight": [0.6, 0.15], "composure": [0.6, 0.15]}},
]

const TRAITS = ["privacy", "discretion", "confidence", "insight", "composure"]

## In-character descriptions for revealed traits. %s = name.
const TRAIT_TEXT = {
	"privacy": {"low": "%s is an open book about their own affairs", "mid": "%s shares about themselves when it suits them",
		"high": "%s keeps their own affairs close"},
	# Discretion (Michael, Dec 18: Gossip renamed and inverted): a busybody is low.
	"discretion": {"low": "%s loves to pass on what they've heard", "mid": "%s will pass on news if asked",
		"high": "%s keeps out of other people's business"},
	"confidence": {"low": "%s second-guesses themselves", "mid": "%s holds their views with some conviction",
		"high": "%s is sure of themselves and hard to budge"},
	"insight": {"low": "%s is swayed by a good speech", "mid": "%s wants some reason before they're convinced",
		"high": "%s is sharp and hard to fool"},
	"composure": {"low": "%s wears every feeling on their face", "mid": "%s keeps a fairly level head",
		"high": "%s gives nothing away"},
}

## kind: info roles give information (readings); protect roles act on others; passive roles
## just are; evil roles are the demon's side.
## first_night: info received only on the first night (start knowledge).
## night_walk: the gift takes them out of the house at night (they can be seen, and they
## have a reason to give for being out).
## day: the gift works during the day.
const ROLES = {
	"archivist": {"name": "Archivist", "align": "good", "kind": "info", "first_night": true,
		"desc": "Starts knowing that one of two people is a particular minion."},
	"augur": {"name": "Augur", "align": "good", "kind": "info", "day": true,
		"desc": "Each night, learns how close they came to evil that day. Hot: the Demon was at the same building as them. The Demon also learns this. Warm: the Demon was on their block, or a Minion was at the same building. Cold: Neither."},
	"chronicler": {"name": "Chronicler", "align": "good", "kind": "info",
		"desc": "On night 2, learns three other people (living or dead): at case start, one was an ordinary townsfolk, one carried a secret, and one was a minion."},
	"clerk": {"name": "Clerk", "align": "good", "kind": "info", "first_night": true,
		"desc": "Starts knowing that one of two people holds a particular gift."},
	"confessor": {"name": "Confessor", "align": "good", "kind": "info", "night_walk": true,
		"desc": "Each night, summons one living person to confess at their workplace or one of their haunts, and learns whether their spirit is good. The summoned remembers nothing and believes they stayed home. Evil souls leave the Confessor no memory of who came, only of where."},
	"monitor": {"name": "Monitor", "align": "good", "kind": "info",
		"desc": "Each night (not the night before you arrived), learns the role of one person who walked abroad on their home block, or that no one walked by their house. Never receives window night sightings."},
	"dowser": {"name": "Dowser", "align": "good", "kind": "info", "day": true,
		"desc": "The first time each day the Dowser is out in public on a block with two or more others, learns whether at least one of them is a Minion."},
	"coroner": {"name": "Coroner", "align": "good", "kind": "info",
		"desc": "Once per case, before a meeting, secretly chooses someone. The morning after they die, learns their alignment, and every role whose ability chose them."},
	"gravedigger": {"name": "Gravedigger", "align": "good", "kind": "info",
		"desc": "Each night after an execution, learns the true role of the executed."},
	"lamplighter": {"name": "Lamplighter", "align": "good", "kind": "info", "night_walk": true,
		"desc": "Each night, walks the lamp route and learns how many other people were out."},
	"magistrate": {"name": "Magistrate", "align": "good", "kind": "info",
		"desc": "Each night, learns whether the first townsperson (other than you or the Magistrate) to nominate that day shared an alignment with their nominee."},
	"martyr": {"name": "Martyr", "align": "good", "kind": "protect",
		"desc": "Once per case, at a meeting's end, may publicly declare to die in place of the condemned. If the condemned is good, the Martyr is executed instead. Can't declare for a nomination they voted for."},
	"medium": {"name": "Medium", "align": "good", "kind": "info", "night_walk": true,
		"desc": "Each night after the first Demon kill, visits a Demon victim's hearth. Learns something they knew but never shared, if anything new remains."},
	"nightwatch": {"name": "Night Watch", "align": "good", "kind": "info", "night_walk": true,
		"desc": "Each night, watches one block and learns either one person who was out there, or one who wasn't. Is out on that block."},
	"psychologist": {"name": "Psychologist", "align": "good", "kind": "info",
		"desc": "Each night (not the night before you arrived), learns either two statements they heard directly that day (at least one of which was a lie or misreading), or that none of the eligible statements they heard that day were false."},
	"registrar": {"name": "Registrar", "align": "good", "kind": "info",
		"desc": "Starts knowing three roles on the script (at most one minion, never the Demon), at least one of which is in play. Each night from night 1, checks one person and learns if they hold one of those roles."},
	"rumormonger": {"name": "Rumormonger", "align": "good", "kind": "info", "first_night": true,
		"desc": "Starts knowing that one of two people carries a particular burden."},
	# Experimental (Michael, Dec 24; docs/roles/gainsayer.md). Herald's role text, approved by Michael (Dec 24).
	"gainsayer": {"name": "Gainsayer", "align": "good", "kind": "info", "first_night": true,
		"desc": "Starts knowing one minion and one burden that aren't in play, and one person who isn't the Demon."},
	"seer": {"name": "Seer", "align": "good", "kind": "info",
		"desc": "Each night, picks two people and learns if either is the Demon. One good soul reads falsely as the Demon."},
	"sexton": {"name": "Sexton", "align": "good", "kind": "protect",
		"desc": "Once per case (not night 0), at the start of night, may toll the church bell and walk through every parish: all minion abilities are suppressed until the next night."},
	"surveyor": {"name": "Surveyor", "align": "good", "kind": "info", "first_night": true,
		"desc": "Starts knowing whether or not all the residents on a random block (not their own) share the same alignment."},
	"veteran": {"name": "Veteran", "align": "good", "kind": "passive",
		"desc": "The first time the Demon attacks the Veteran, they survive. If they still live, they learn which block the attacker came from."},
	"warden": {"name": "Warden", "align": "good", "kind": "protect", "night_walk": true,
		"desc": "Each night, guards one other person's door against the Demon."},
	"hearthwitch": {"name": "Hearthwitch", "align": "good", "kind": "info", "benched": true,
		"desc": "Each night, learns how many of their two living lane-neighbours are evil. (Benched: not in the script.)"},
	"demon": {"name": "Demon", "align": "evil", "kind": "evil",
		"desc": "Kills one person each night (not the night before you arrived), walking to their block to do it. Can attack someone who is already dead to fake a quiet night."},
	"daykiller": {"name": "Hexer", "align": "evil", "kind": "evil", "day": true,
		"desc": "Never walks by night. Once a day it hexes a public place it's in; that night one good soul who works or idles there dies."},
	"poisoner": {"name": "Poisoner", "align": "evil", "kind": "evil", "minion": true, "night_walk": true,
		"desc": "Each night, poisons one person; their gift fails or lies until the next night."},
	"breathstealer": {"name": "Breathstealer", "align": "evil", "kind": "evil",
		"desc": "Each night, walks to a person's home. That person is silenced the next day and dies the following night."},
	"vindictus": {"name": "Vindictus", "align": "evil", "kind": "evil",
		"desc": "Kills one person each night (not the night before you arrived), walking to their block to do it. If a Minion was hanged that day, the Vindictus can't be seen out that night."},
	"revenant": {"name": "Revenant", "align": "evil", "kind": "evil", "minion": true, "day": true,
		"desc": "Hides a totem somewhere each day it has none in play. If hanged while a totem is hidden, a good soul who voted for it turns evil until the totem is found (not while the Sexton's bell suppresses minions)."},
	"maniac": {"name": "Maniac", "align": "evil", "kind": "evil", "minion": true, "night_walk": true,
		"desc": "While you are alive, you hunt and kill in place of the Demon (dropping two traces); the Demon stays home. You register as a minion, not the Demon."},
	"changeling": {"name": "Changeling", "align": "evil", "kind": "evil", "minion": true, "night_walk": true,
		"desc": "Each night, walks every block wearing one person's face. Anyone who glimpses it sees that person."},
	"scion": {"name": "Scion", "align": "evil", "kind": "evil", "minion": true,
		"desc": "If the Demon is executed while five or more are alive, the Scion becomes the Demon."},
}

## The script: what may be in play in a case. Each list comes from the role table above, so a new role is in the ones it belongs to. No duplicates.
## Read-only: one shuffled or added to by accident would be wrong for every later game in the same run (Lantern on #1831).
static var GOOD_ROLES: Array = _listed(func(r): return r.align == "good" and not r.get("benched", false))
static var MINION_ROLES: Array = _listed(func(r): return r.get("minion", false))
static var EVIL_ROLES: Array = _locked(ROLES.keys().filter(func(id): return ROLES[id].align == "evil" and not ROLES[id].get("minion", false)) + MINION_ROLES)
## Gifts that produce readings to share.
static var INFO_ROLES: Array = _listed(func(r): return r.kind == "info")
## Setup protection: at least two start-knowledge gifts and one strong identifier.
static var START_ROLES: Array = _listed(func(r): return r.get("first_night", false))
const IDENTIFIER_ROLES = ["seer", "dowser", "gravedigger", "augur", "registrar"]
## Case sizes: townsfolk (one carries the secret), minions, demon.
const SETUPS = Tuning.Setup.SETUPS

## Gifts with something to tell: readings, or a one-off result (Veteran attacked, Martyr's
## choice, Martyr's grim confirmation).
static func has_readings(r: String) -> bool:
	var rdef = role_def(r)
	if rdef != null:
		return rdef.has_readings()
	return r in INFO_ROLES or r in ["veteran", "martyr"]

## Demon types (docs/demon_types_plan.md). Every role that fills the demon slot, so code
## asks C.is_demon(role) instead of comparing with "demon". Only the night-walking Demon is
## built; "daykiller" is reserved for the day-killing demon (marks a place by day, kills at
## night without walking) and isn't a dealable role yet.
const DEMON_ROLES = ["demon", "vindictus"]
const DAY_DEMONS = ["daykiller"]
const DELAYED_DEMONS = ["breathstealer"]

static func is_demon(r: String) -> bool:
	return r in DEMON_ROLES or r in DAY_DEMONS or r in DELAYED_DEMONS

## The kinds of Demon it could still be, from a view: those one branch allows (`pool`; LiveActivityFactors._factors_cs) or the script's. Once
## someone wakes silenced it's one that silences.
static func demons_left(view: Dictionary, pool: bool = true) -> Array:
	var demons: Array = view.get("demon_pool", view.get("script_demons", [])) if pool else view.get("script_demons", [])
	if demons.size() < 2 or not view.get("timeline", {}).get("events", []).any(func(e): return str(e.get("kind", "")) == "silenced"):
		return demons
	var silences: Array = demons.filter(func(d): return is_delayed_demon(str(d)))
	return demons if silences.is_empty() else silences

## A demon type that never walks at night to kill.
static func is_day_demon(r: String) -> bool:
	return r in DAY_DEMONS

## A demon type whose night visit silences the next day and kills the following night.
static func is_delayed_demon(r: String) -> bool:
	return r in DELAYED_DEMONS

static func is_minion(r: String) -> bool:
	var rdef = role_def(r)
	if rdef != null:
		return rdef.minion
	return ROLES.get(r, {}).get("minion", false)

## Secret modifiers: one per case, laid on a townsfolk (two for the Lovers), on top of
## their gift. Good townsfolk only.
const SECRET_MODS = {
	"delusional": {"name": "Delusional", "desc": "The holder of this burden does not know they carry it. Their gift does not work and gives arbitrary information."},
	"marked": {"name": "Marked", "desc": "May register as evil, or as the Demon, to gifts that read them. They know."},
	"lovers": {"name": "Secret Lovers", "desc": "Two townsfolk meet in secret at a different place each night."},
	"sleepwalker": {"name": "Sleepwalker", "desc": "Leaves home each night without knowing it."},
	# Burdens prototype: the rules text is Michael's, approved Nov 21 (docs/design/burdens_wording.md).
	"unrequited": {"name": "Unrequited", "desc": "Loves one townsperson, who doesn't know. Visits their home at night, and is slow to suspect them."},
	"ill_omened": {"name": "Ill-Omened", "desc": "If hanged after claiming this burden, every good person is poisoned that night until the start of the next night. The evil team knows who the Ill-Omened is."},
}
const SECRET_MOD_LIST = ["delusional", "marked", "unrequited", "ill_omened"]  # burdens prototype: the Lovers and Sleepwalker 1.0 retired

## How sure you are of a guess (stored as 1..4).
const CONFIDENCE = ["Flimsy", "Maybe", "Likely", "Confirmed"]

static func secret_name(k: String) -> String:
	return SECRET_MODS[k]["name"] if SECRET_MODS.has(k) else k

## Flavoured hints (Michael, Nov 18: eleven families of about four, overlaps by design).
## A hint names a family, never the gift; a gift in several families hints from the one with
## the most roles on the case's script (hint_package). Names and lines: Herald.
const HINT_PACKAGES = {
	"official": {"roles": ["archivist", "clerk", "chronicler", "registrar"], "name": "a gift of official business",
		"card": "official business",
		"text": "My gift deals in records and reports, the town's official business."},
	"affairs": {"roles": ["magistrate", "surveyor", "rumormonger", "gainsayer"], "name": "a gift of the town's affairs",
		"card": "the town's affairs",
		"text": "My gift deals in the town's affairs: its streets, its quarrels and its whispers."},
	"night_sight": {"roles": ["seer", "nightwatch", "lamplighter", "hearthwitch", "monitor", "medium"], "name": "a night-sight gift",
		"card": "night sight",
		"text": "My gift shows me things in the dark hours."},
	"the_dead": {"roles": ["gravedigger", "medium", "coroner", "martyr"], "name": "a gift of the dead",
		"card": "the dead",
		"text": "My gift has to do with the dead, and with death."},
	"shelter": {"roles": ["warden", "veteran", "sexton"], "name": "a sheltering gift",
		"card": "shelter",
		"text": "My gift is a kind of shelter against the Demon and those who serve it."},
	"people": {"roles": ["dowser", "psychologist", "confessor", "augur", "seer"], "name": "a gift for reading people",
		"card": "reading people",
		"text": "My gift lets me read people for what they truly are."},
	"justice": {"roles": ["magistrate", "coroner", "gravedigger", "martyr"], "name": "a gift of the gallows",
		"card": "the gallows",
		"text": "My gift turns on the gallows, and on who goes to it."},
	"true_gifts": {"roles": ["gravedigger", "monitor", "coroner", "registrar"], "name": "a gift of true callings",
		"card": "true callings",
		"text": "My gift shows me a person's true calling, whatever they claim."},
	"chosen": {"roles": ["registrar", "seer", "confessor"], "name": "a searching gift",
		"card": "searching",
		"text": "My gift lets me look into whomever I choose."},
	"against_dark": {"roles": ["nightwatch", "lamplighter", "psychologist", "sexton"], "name": "a gift of light against the dark",
		"card": "light against dark",
		"text": "My gift brings to light what the night would keep hidden."},
	"conquer_death": {"roles": ["medium", "martyr", "warden"], "name": "a gift that cheats death",
		"card": "cheating death",
		"text": "My gift can cheat death of what it's owed."},
}

## Demon temperaments shape kill choice.
const DEMON_MOODS = ["vengeful", "cunning", "hungry"]

## Personal reasons a good NPC may be out at night (and hide it). "text" follows a name
## ("Fenwick cannot sleep..."); "me" is how they put it themselves ("I can't sleep...").
## (The Secret Lovers are a secret modifier now; see SECRET_MODS.) Benched for now: with the
## secret modifiers in play these put too many innocents out at night.
## Shadow good self for evil NPCs (docs/shadow_self_plan.md). Step 1: built and fed, but
## nothing reads it, so switching it off must not change a single case.
const SHADOW_SELF = Tuning.Setup.SHADOW_SELF
## How firmly the shadow holds evil's own fake readings, relative to a townsperson's own
## reading (1.0): firmer, but still open to "my gift was poisoned".
const SHADOW_OWN_READING_WEIGHT = Tuning.Mind.SHADOW_OWN_READING_WEIGHT
## Evil accusing with nothing it can cite sometimes hints at a "private reason" instead:
## unverifiable, so a free bluff, and it keeps the hint from being a tell of good.
const EVIL_HINT_CHANCE = Tuning.Evil.EVIL_HINT_CHANCE
## How often a fake Medium gives only something empty (the dead were home, or saw someone
## out on their own block), so it isn't always conveniently damning. Real Mediums come up
## empty on their own, when the dead had nothing left to tell.
const MEDIUM_USELESS_CHANCE = Tuning.Evil.MEDIUM_USELESS_CHANCE
## Night order: readings before the demon's kill, so a victim keeps their last reading
## (for a Medium to find). false = the BotC order (kill first).
const INFO_BEFORE_KILL = Tuning.Setup.INFO_BEFORE_KILL
## A reading passed on at the meeting without naming its source ("Word reached me from the
## Seer"): gossip, much weaker than the claim; and how often the source then steps forward.
const RELAY_WEIGHT = Tuning.Meeting.RELAY_WEIGHT
const RELAY_CORROBORATE = Tuning.Meeting.RELAY_CORROBORATE
## The defence (meeting-flow step 2): how hard the rope pushes a nominee to reveal a gift
## that explains being out, and how much "they're lying" rubs off on the accuser.
const DEFENCE_MOVES = Tuning.Setup.DEFENCE_MOVES   # false: the old one-line protest
const DEFENCE_ROPE = Tuning.Meeting.DEFENCE_ROPE
const DEFENCE_LIE_BLOWBACK = Tuning.Meeting.DEFENCE_LIE_BLOWBACK
## Shadow self step 2: evil breaks cover (overrides what its good self would do) only when
## stakes - exposure cost > caution. Minions' caution drifts down each day after day 2.
const EVIL_CAUTION_DEMON = Tuning.Evil.EVIL_CAUTION_DEMON
const EVIL_CAUTION_MINION = Tuning.Evil.EVIL_CAUTION_MINION
const MINION_ID_DRIFT = Tuning.Evil.MINION_ID_DRIFT
const MINION_CAUTION_FLOOR = Tuning.Evil.MINION_CAUTION_FLOOR
static func block_name(b: String) -> String:
	return BLOCKS[b]["name"]

static func loc_name(l: String) -> String:
	if LOCATIONS.has(l):
		return LOCATIONS[l]["name"]
	if PLAYER_BUILDINGS.has(l):
		return PLAYER_BUILDINGS[l]["name"]
	return l

static func loc_block(l: String) -> String:
	if LOCATIONS.has(l):
		return LOCATIONS[l]["block"]
	if PLAYER_BUILDINGS.has(l):
		return PLAYER_BUILDINGS[l]["block"]
	return ""

static func _listed(fits: Callable) -> Array:
	var out: Array = ROLES.keys().filter(func(id): return fits.call(ROLES[id]))
	out.sort()
	return _locked(out)

static func _locked(list: Array) -> Array:
	list.make_read_only()
	return list

static func role_def(r: String):
	return RoleRegistry.get_def(r)

static var _having: Dictionary = {}   # property -> {role id: true}

## Whether the gift `r` has the property `named`, a yes-or-no one of its RoleDef (sim/role_def.gd). Ask this instead of writing out a list of roles, which
## a new one is easily left out of (Michael, Jan 1: the clean-up). False for "" or for no gift at all. A property no role has is an error, so that a misspelt
## one isn't quietly false for everybody (Lantern on #1831).
static func gift_has(r, named: String) -> bool:
	if not _having.has(named):
		var defs: Dictionary = RoleRegistry.all_defs()
		if not named in defs["seer"]:
			push_error("No role has a property called \"%s\" (sim/role_def.gd)" % named)
		_having[named] = {}
		for id in defs:
			if bool(defs[id].get(named)):
				_having[named][id] = true
	return _having[named].has(r)

static func has_role_def(r: String) -> bool:
	return RoleRegistry.has_def(r)

static func role_name(r: String) -> String:
	if r == "" or r == "none":
		return "no gift"
	if SECRET_MODS.has(r):
		return SECRET_MODS[r]["name"]
	var rdef = role_def(r)
	if rdef != null:
		return rdef.display_name
	return ROLES[r]["name"] if ROLES.has(r) else r

## A hint family's roles as the player reads them: only the ones this case's script can
## deal (playtest 97626: a night-sight hint listed the Hearthwitch on a script without it).
## The fact's "roles" keep the whole family, which the Workshop checks the hint against.
static func package_roles_text(pkg: String, case_script = null) -> String:
	var roles: Array = HINT_PACKAGES[pkg]["roles"]
	if case_script != null:
		var on: Array = roles.filter(func(r): return r in case_script.town or r in case_script.minions or r in case_script.demons)
		if not on.is_empty():
			roles = on
	return " / ".join(PackedStringArray(roles.map(func(r): return role_name(r))))

## The first family a gift is in, with no script to weigh (developer views only; play
## uses hint_package).
static func package_of(r: String) -> String:
	for p in HINT_PACKAGES:
		if r in HINT_PACKAGES[p]["roles"]:
			return p
	return ""

## The family a holder of gift `r` hints from in this case (Michael, Nov 18): of the gift's
## families, the one with the most roles on the case's script, so the hint gives the most
## cover; ties broken by the seed. Fixed for the game, the same for a true holder and for
## evil bluffing the gift. "" when every family the gift is in has only one role on the
## script: such a hint would name the gift, so the holder gives none.
static func hint_package(w, r: String) -> String:
	var script = w.case_script if w != null else null
	if script == null:
		return package_of(r)
	var best: String = ""
	var best_count: int = 0
	var best_tie: int = 0
	for p in HINT_PACKAGES:
		if not (r in HINT_PACKAGES[p]["roles"]):
			continue
		var count: int = HINT_PACKAGES[p]["roles"].filter(func(x): return x in script.town or x in script.minions or x in script.demons).size()
		var tie: int = hash([int(w.seed_value), r, p])
		if count > best_count or (count == best_count and count > 0 and tie > best_tie):
			best = p
			best_count = count
			best_tie = tie
	return best if best_count >= 2 else ""

static func tier(v: float) -> String:
	if v < 0.34:
		return "low"
	if v < 0.67:
		return "mid"
	return "high"

static func phase_list(ps: Array) -> String:
	var names: Array = ps.map(func(p): return PHASES[p].to_lower() + "s")
	return " and ".join(PackedStringArray(names))
