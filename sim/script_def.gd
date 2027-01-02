## A case's script: the town roles, minions, demons and secrets that may be in play.
## Public, like a Clocktower script: everyone (player and NPCs) knows what is on it, and
## evil never bluffs a role that isn't. The case deals its roles from it (StorytellerDeal, sim/storyteller_deal.gd).
##
## Size: 15 town, 4 minions, 4 secrets, 1-4 demons (one Demon is always dealt). Smaller
## scripts are allowed (an exclusion drops a role) as long as every town size can be dealt;
## anything else only warns. Saved as JSON (`to_dict` / `from_dict`).
extends RefCounted

const C = preload("res://sim/content.gd")
const Registry = preload("res://sim/role_registry.gd")

const TOWN_SIZE = 15
const MINION_SIZE = 4
const SECRET_SIZE = 4
const MAX_DEMONS = 4
## The default script's name (Michael, Dec 7: was "Default").
const DEFAULT_NAME = "The Usual Sinners"
const DEFAULT_TOWN = ["archivist", "clerk", "dowser", "gravedigger", "lamplighter", "martyr", "medium", "nightwatch",
	"psychologist", "rumormonger", "seer", "sexton", "surveyor", "veteran", "warden"]
## Burdens (Michael, Nov 20-22; docs/design/burdens.md): Delusional (hidden), Marked,
## Unrequited and Ill-Omened (known); the Lovers and Sleepwalker 1.0 are retired.
const DEFAULT_SECRETS = ["delusional", "marked", "unrequited", "ill_omened"]
## The script for a player's first cases after the tutorial, for seven people only (Michael, Dec 26; the name is his too).
## With two Minions, the Poisoner is in about half its games, and that's meant: "Learning to play around Poison is pretty core to
## understanding the game, so it's worth teaching early" (Michael, Dec 26).
const STARTER_NAME = "Lesser Evils"
const STARTER_TOWN = ["archivist", "clerk", "gravedigger", "lamplighter", "magistrate", "nightwatch", "rumormonger", "seer", "surveyor", "warden"]
const STARTER_MINIONS = ["poisoner", "revenant"]
const STARTER_SECRETS = ["marked", "ill_omened"]
const STARTER_SIZES = [7]
## Burdens whose holder doesn't know they carry it. At most one per script.
const HIDDEN_SECRETS = ["delusional"]

## Night Walker marks whoever goes out at night by gift, burden or evil work: those with `night_walk`, and these that walk without it
## (Michael, Dec 22). The Confessor's summoned aren't marked: anyone can be called out. Never the Hexer, which stays in.
const NIGHT_WALKERS = ["demon", "breathstealer", "vindictus", "unrequited"]

## The keyword a role's or burden's text leads with, or "".
static func keyword(r: String) -> String:
	if r in HIDDEN_SECRETS:
		return "Hidden."   # (Michael, Nov 21 and Jan 1)
	if r == "sexton":
		return "Night Walker (one-time)."   # out only on the night its bell tolls
	return "Night Walker." if r in NIGHT_WALKERS or bool(C.ROLES.get(r, {}).get("night_walk", false)) else ""

## Its rules text with the keyword, for the places that show it plain: tooltips, the Diabologue, the typed script.
static func rules_text(r: String) -> String:
	var lead: String = keyword(r)
	return (lead + " " if lead != "" else "") + str(C.ROLES[r]["desc"] if C.ROLES.has(r) else C.SECRET_MODS[r]["desc"])
const USER_DIR = "user://scripts"

## Soft coverage the editor suggests: at least this many town roles with the tag.
const SUGGESTED_TAGS = {
	"first_night_info": 2,
	"ongoing_info": 3,
	"evil_id": 2,
	"demon_id": 1,
	"role_id": 1,
	"protection": 1,
	"night_walker": 1,
}
## What the deal guarantees in play (the Storyteller's deal retries until these hold), and
## the spare roles a script should carry beyond each minimum so the guarantee doesn't give
## the dealt roles away: with exactly two start-knowledge gifts on a script, a player knows
## both are in play. `spare` is the ideal; one spare is the floor before the editor warns.
const DRAW_RULES = [
	{"id": "start", "name": "start-knowledge gifts", "roles": C.START_ROLES, "min": 2, "spare": 2},
	{"id": "identifier", "name": "strong identifiers", "roles": C.IDENTIFIER_ROLES, "min": 1, "spare": 2},
]
## Script-level limits, public like Clocktower jinxes: the builder keeps to them and the
## editor warns when a script breaks one (the player may still launch it).
##   tag + max/min: how many roles with the tag the script lists. `sides` says which lists
##   count (town by default); `plus_demon` counts the dealt Demon too. `target` is what the
##   dynamic builder aims for (it picks within target ± 1).
const SCRIPT_RULES = [
	{"id": "demon_id", "tag": "demon_id", "max": 1, "why": "one direct Demon-ID gift (Seer or Augur)"},
	{"id": "targeted_role_id", "tag": "targeted_role_id", "max": 2, "why": "at most two gifts that name one person's role"},
	{"id": "kill_protection", "tag": "kill_protection", "max": 2, "why": "at most two shields against the Demon's kill"},
	{"id": "night_walkers", "tag": "night_walker", "sides": ["town", "minions"], "plus_demon": true,
		"min": 5, "max": 7, "target": 6, "why": "night-walkers, counting the Demon: about six on the script leaves the deal room to land near its target"},
]
## Deal-level limits (the Storyteller's deal retries until they hold, like DRAW_RULES):
## night-walkers in play, counting the Demon and any dealt walking burden (Unrequited),
## by town size.
const WALKING_SECRETS: Array = ["unrequited"]
const DEAL_RULES = [
	{"id": "night_walkers_in_play", "tag": "night_walker", "plus_demon": true,
		"by_size": {7: [2, 4], 10: [3, 5]}, "why": "about three night-walkers in a 7-person town and four in a 10-person one, counting the Demon"},
]
## Pairs that never share a script: {"roles": [a, b], "why": String}.
## Dynamic scripts keep to them, playtest marks included, and a script with both can't be used: an error, where the limits
## above only warn (Michael, Dec 24: "they can never both appear on the same script").
const JINXES = [
	# Michael, Dec 24 (the reason's wording is his too).
	{"roles": ["maniac", "scion"], "why": "each takes the Demon's place in its own way"},
]
## Deal-level placement of the one secret (the Storyteller's deal: placement_allows). `except` lists the
## secrets the rule skips; `not_on_flag` names a RoleDef flag the holder's role must not have.
## Burdens whose claim the design forces at a trigger (Michael, Nov 22): a real holder always
## claims then, so one who let the trigger pass in silence can't be a real holder when they
## claim it later (RoleConstraints.missed_forced_trigger). "nominated": the Ill-Omened, who
## always cites the omen when nominated (Burdens.omen_at_nomination), unless silenced.
const FORCED_CLAIM_TRIGGERS = {"ill_omened": "nominated"}

const PLACEMENT_RULES = [
	{"except": ["lovers"], "not_on_flag": "cannot_hold_solo_secret",
		"why": "the Rumormonger's gift can't name its own holder, so it never holds a secret alone"},
	# Unrequited (Michael, Nov 21): a holder whose gift already takes them out at night (a
	# Lamplighter, a Warden on duty) never visits the beloved (Beadle), so it isn't dealt there.
	{"only": ["lovers", "sleepwalker", "unrequited"], "not_on_flag": "night_walk",
		"why": "these send their holder out at night, so never on a role already out at night"},
]
const TAG_NAMES = {
	"first_night_info": "First-night info",
	"ongoing_info": "Ongoing info",
	"evil_id": "Evil ID",
	"demon_id": "Demon ID",
	"role_id": "Role ID",
	"targeted_role_id": "Targeted role ID",
	"protection": "Protection",
	"kill_protection": "Kill protection",
	"night_walker": "Night-walker",
	"execution": "Execution",
}

var name: String = DEFAULT_NAME
var town: Array = []
var minions: Array = []
var demons: Array = []
var secrets: Array = []
## The script's hidden burden (one of HIDDEN_SECRETS on its list), or "".
var hidden_secret: String:
	get:
		for k in secrets:
			if k in HIDDEN_SECRETS:
				return k
		return ""
## How many burdens are in play (burdens.md: one per script at both town sizes, for now).
var secrets_in_play: int = 1
## Custom games / debug: roles and secrets that must be dealt (they must be on the script).
var forced: Array = []
## Custom games / debug: town roles evil must take among its bluffs (Michael, Nov 30, via
## Herald), so one bluff can be tested. They're kept out of the town's draw; the Demon bluffs
## the first. Each must be a town role on the script and not also forced into play.
var forced_bluffs: Array = []
## Dynamic scripts: which sides experimental roles were allowed on ("town", "minions", "demons"; Michael, Dec 26). Kept because the case
## number alone no longer says which script it builds. It changes nothing about how the script is dealt.
var experimental: Array = []
## The town sizes the script is for, or [] for any.
var town_sizes: Array = []


## Today's script: the whole ready roster, in the order the deal has always used.
static func default_script():
	var s = new()
	s.name = DEFAULT_NAME
	s.town = DEFAULT_TOWN.duplicate()
	s.minions = default_minions()
	s.demons = ["demon"]
	s.secrets = DEFAULT_SECRETS.duplicate()
	return s


static func starter_script():
	var s = new()
	s.name = STARTER_NAME
	s.town = STARTER_TOWN.duplicate()
	s.minions = STARTER_MINIONS.duplicate()
	s.demons = ["demon"]
	s.secrets = STARTER_SECRETS.duplicate()
	s.town_sizes = STARTER_SIZES.duplicate()
	return s


func duplicate_script():
	return from_dict(to_dict())


func is_default() -> bool:
	return forced.is_empty() and forced_bluffs.is_empty() and town == DEFAULT_TOWN and minions == default_minions() \
		and demons == ["demon"] and secrets == DEFAULT_SECRETS


func is_starter() -> bool:
	return forced.is_empty() and forced_bluffs.is_empty() and town == STARTER_TOWN and minions == STARTER_MINIONS and demons == ["demon"] \
		and secrets == STARTER_SECRETS and town_sizes == STARTER_SIZES


func has(id: String) -> bool:
	return id in town or id in minions or id in demons or id in secrets


## Beginner scripts have only the default Demon; Advanced ones list more demon types.
func mode() -> String:
	return "Advanced" if demons.size() > 1 else "Beginner"


func forced_in(list: Array) -> Array:
	return forced.filter(func(r): return r in list)


# ---------------------------------------------------------------- roster

## The Default script's minions: every minion that is ready (experimental ones are left off).
static func default_minions() -> Array:
	return C.MINION_ROLES.filter(func(id): return status_of(id) == "ready")


## A role's readiness ("ready", "experimental", "benched"); roles without a definition are ready.
static func status_of(id: String) -> String:
	var d = Registry.get_def(id)
	return d.status if d != null else "ready"


## The roles "Allow Experimental?" lets into a Dynamic script, by side (Michael, Dec 26).
static func experimental_roles() -> Dictionary:
	var out: Dictionary = roster()
	for side in out:
		out[side] = out[side].filter(func(id): return status_of(id) == "experimental")
	return out


## Every role that could go on a script, by side: {town, minions, demons, secrets}.
## Benched roles are left out; experimental ones are offered and marked.
static func roster() -> Dictionary:
	var out = {"town": [], "minions": [], "demons": [], "secrets": C.SECRET_MOD_LIST.duplicate()}
	var ids: Array = C.GOOD_ROLES.duplicate()
	for id in Registry.all_defs().keys():
		if not id in ids:
			ids.append(id)
	for id in ids:
		var d = Registry.get_def(id)
		if d == null or d.status == "benched":
			continue
		if d.align == "good":
			out.town.append(id)
		elif d.minion:
			out.minions.append(id)
		else:
			out.demons.append(id)
	for id in C.MINION_ROLES:
		if not id in out.minions:
			out.minions.append(id)
	return out


static func tags_of(id: String) -> Array:
	var d = Registry.get_def(id)
	return d.tags if d != null else []


static func display(id: String) -> String:
	return C.secret_name(id) if C.SECRET_MODS.has(id) else C.role_name(id)


# ---------------------------------------------------------------- checks

## {errors: [String], warnings: [String]}. Errors stop the case from being dealt at the
## given town size (or at any size, when count is 0); warnings are advice.
func check(count: int = 0) -> Dictionary:
	var errors: Array = []
	var warnings: Array = []
	var known: Dictionary = roster()
	for pair in [[town, "town"], [minions, "minions"], [demons, "demons"], [secrets, "secrets"]]:
		for id in pair[0]:
			if not id in known[pair[1]]:
				errors.append("%s isn't a known %s." % [id, {"town": "town role", "minions": "minion", "demons": "demon", "secrets": "secret"}[pair[1]]])
	var sizes: Array = [count] if count > 0 else (C.SETUPS.keys() if town_sizes.is_empty() else town_sizes)
	if count > 0 and not town_sizes.is_empty() and not count in town_sizes:
		errors.append("This script is for %s people." % " or ".join(PackedStringArray(town_sizes.map(func(n): return str(n)))))
	for n in sizes:
		var cfg: Dictionary = C.SETUPS.get(n, {})
		if cfg.is_empty():
			continue
		if town.size() <= cfg.town:
			# One more than the deal at least: evil bluffs a town role that isn't in play.
			errors.append("A %d-person town deals %d town roles, and evil needs at least one more to bluff: the script needs %d or more; it has %d." % [n, cfg.town, cfg.town + 1, town.size()])
		if minions.size() < cfg.minions:
			errors.append("A %d-person town deals %d minion%s; the script has %d." % [n, cfg.minions, "" if cfg.minions == 1 else "s", minions.size()])
		if forced_in(town).size() > cfg.town:
			errors.append("%d town roles are forced into play, but a %d-person town only deals %d." % [forced_in(town).size(), n, cfg.town])
		if forced_in(minions).size() > cfg.minions:
			errors.append("%d minions are forced into play, but a %d-person town only deals %d." % [forced_in(minions).size(), n, cfg.minions])
	if demons.is_empty():
		errors.append("The script needs a Demon.")
	if secrets.is_empty():
		errors.append("The script needs a secret.")
	if forced_in(demons).size() > 1:
		errors.append("Only one Demon is dealt; force at most one.")
	if forced_in(secrets).size() > 1:
		errors.append("Only one secret is dealt; force at most one.")
	for id in forced:
		if not has(id):
			errors.append("%s is forced into play but isn't on the script." % display(id))
	for id in forced_bluffs:
		if not (id in town):
			errors.append("%s is forced as an evil bluff but isn't a town role on the script." % display(id))
		elif id in forced:
			errors.append("%s can't be both forced into play and forced as an evil bluff." % display(id))
	for n in sizes:
		var cfg2: Dictionary = C.SETUPS.get(n, {})
		if not cfg2.is_empty() and town.size() - forced_bluffs.size() < cfg2.town:
			errors.append("With %d forced as evil bluffs, a %d-person town has too few town roles left to deal %d." % [forced_bluffs.size(), n, cfg2.town])
	if demons.size() > MAX_DEMONS:
		errors.append("At most %d demons can be on a script." % MAX_DEMONS)
	# The usual sizes are advice for a script being made, not one of ours.
	var ours: bool = is_starter()
	if town.size() != TOWN_SIZE and not ours:
		warnings.append("Scripts usually list %d town roles (this one has %d)." % [TOWN_SIZE, town.size()])
	if minions.size() != MINION_SIZE and not ours:
		warnings.append("Scripts usually list %d minions (this one has %d)." % [MINION_SIZE, minions.size()])
	if secrets.size() != SECRET_SIZE and not ours:
		warnings.append("Scripts usually list %d burdens (this one has %d)." % [SECRET_SIZE, secrets.size()])
	for tag in SUGGESTED_TAGS:
		var have: int = town.filter(func(r): return tag in tags_of(r)).size()
		if have < SUGGESTED_TAGS[tag]:
			warnings.append("Few %s roles: %d (suggested %d or more)." % [TAG_NAMES[tag], have, SUGGESTED_TAGS[tag]])
	# The Gainsayer names a Minion and a burden that weren't dealt: a script that deals every one it lists
	# leaves nothing to name. One warning for each, shown only when it applies (Herald's wording, approved by
	# Michael, Dec 24).
	if "gainsayer" in town:
		var full_at: int = 0
		for n in sizes:
			var cfg3: Dictionary = C.SETUPS.get(n, {})
			if not cfg3.is_empty() and minions.size() <= cfg3.minions:
				full_at = maxi(full_at, n)
		if full_at > 0:
			warnings.append("The Gainsayer learns a minion that isn't in play, but a %d-person town would deal every minion on this script. Add another." % full_at)
		if secrets.size() <= 1:
			warnings.append("The Gainsayer learns a burden that isn't in play, but every burden on this script would be dealt. Add another.")
	errors.append_array(jinx_problems())
	warnings.append_array(rule_problems())
	for rule in DRAW_RULES:
		var have: int = rule_count(rule)
		var names: String = ", ".join(PackedStringArray(rule.roles.map(func(r): return display(r))))
		if have < rule.min:
			warnings.append("The deal can't always guarantee %d %s (%s); the script has %d." % [rule.min, rule.name, names, have])
		elif have < rule.min + 1:
			warnings.append("Only %d %s on the script and the deal needs %d in play, so players can tell which are dealt. Add another of %s." % [have, rule.name, rule.min, names])
	return {"errors": errors, "warnings": warnings}


func rule_count(rule: Dictionary) -> int:
	return town.filter(func(r): return r in rule.roles).size()


## How many roles a SCRIPT_RULES entry counts on this script.
func script_rule_value(rule: Dictionary) -> int:
	var n: int = 0
	for side in rule.get("sides", ["town"]):
		n += get(side).filter(func(r): return rule.tag in tags_of(r)).size()
	if rule.get("plus_demon", false) and not demons.is_empty():
		n += 1
	return n


## Script rules this script breaks, as sentences.
func rule_problems() -> Array:
	var out: Array = []
	for rule in SCRIPT_RULES:
		var v: int = script_rule_value(rule)
		if rule.has("max") and v > rule.max:
			out.append("%d %s roles on the script; the limit is %d (%s)." % [v, TAG_NAMES.get(rule.tag, rule.tag), rule.max, rule.why])
		elif rule.has("min") and v < rule.min:
			out.append("Only %d %s roles on the script; aim for %d or more (%s)." % [v, TAG_NAMES.get(rule.tag, rule.tag), rule.min, rule.why])
	return out


## The jinxed pairs on this script, as sentences.
func jinx_problems() -> Array:
	return JINXES.filter(func(j): return j.roles.all(has)).map(func(j): return "%s and %s can't share a script (%s)." % [display(j.roles[0]), display(j.roles[1]), j.why])


## Whether a dealt set of roles (town + minions + the demon) and optional burden keeps to DEAL_RULES at this size.
static func deal_ok(roles: Array, count: int, secret: String = "") -> bool:
	for rule in DEAL_RULES:
		var band = rule.by_size.get(count, null)
		if band == null:
			continue
		var n: int = roles.filter(func(r): return rule.tag in tags_of(r)).size() + (1 if rule.get("plus_demon", false) else 0)
		if rule.id == "night_walkers_in_play" and secret in WALKING_SECRETS:
			n += 1
		if n < band[0] or n > band[1]:
			return false
	return true


## Whether a secret may sit on a holder with this role (PLACEMENT_RULES).
static func placement_allows(secret: String, role: String) -> bool:
	var d = Registry.get_def(role)
	for rule in PLACEMENT_RULES:
		if rule.has("except") and secret in rule.except:
			continue
		if rule.has("only") and not secret in rule.only:
			continue
		if d != null and d.get(rule.not_on_flag):
			return false
	return true


func ok(count: int = 0) -> bool:
	return check(count).errors.is_empty()


## One line for the New Case screen: what may be in play.
func summary() -> String:
	return "%s · %d town · %d minion%s · %d demon%s · %d burden%s%s" % [
		mode(), town.size(), minions.size(), "" if minions.size() == 1 else "s",
		demons.size(), "" if demons.size() == 1 else "s", secrets.size(), "" if secrets.size() == 1 else "s",
		(" · %d forced" % forced.size()) if not forced.is_empty() else ""]


## Stable identity for logs and traces.
func fingerprint() -> String:
	return JSON.stringify(to_dict(), "", true).md5_text().left(10)


# ---------------------------------------------------------------- files

func to_dict() -> Dictionary:
	var d: Dictionary = {"name": name, "town": town.duplicate(), "minions": minions.duplicate(), "demons": demons.duplicate(),
		"secrets": secrets.duplicate(), "forced": forced.duplicate()}
	# Only when set, so every script without one keeps its saved form and id.
	if not forced_bluffs.is_empty():
		d["forced_bluffs"] = forced_bluffs.duplicate()
	if not experimental.is_empty():
		d["experimental"] = experimental.duplicate()
	if not town_sizes.is_empty():
		d["town_sizes"] = town_sizes.duplicate()
	return d


## Ids that once were on the roster and have been removed. A saved script that still lists
## one loads without it, so an old custom script keeps working (the Muddler, Nov 20).
const RETIRED_IDS = ["muddler", "lovers", "sleepwalker"]
## Ids that were renamed: old id -> new. Saved scripts, playtest marks, archived cases and old logs may hold the old one.
const RENAMED_IDS = {"brute": "maniac", "executor": "coroner", "wakeman": "nightwatch", "diviner": "dowser"}   # Michael, Dec 24, 25, 28 and 31


## `id` as it is today.
static func current_id(id: String) -> String:
	return RENAMED_IDS.get(id, id)


## Whether saved text may hold an old id or name: a quick look before with_current_ids, since a log runs to megabytes.
static func names_old_id(text: String) -> bool:
	return RENAMED_IDS.keys().any(func(old): return text.containsn(old))


## A saved case's data with every renamed role under its new id and name (ui/archive). The player's own notes are left as
## they wrote them.
static func with_current_ids(v):
	if v is String:
		for old in RENAMED_IDS:
			if v == old:
				return RENAMED_IDS[old]
			var word: String = old.capitalize()
			if word in v:
				var whole := RegEx.create_from_string("\\b%s\\b" % word)
				if word[0] in "AEIOU":   # "an Executor" is now "a Coroner"
					v = RegEx.create_from_string("\\b([Aa])n (?=%s\\b)" % word).sub(v, "$1 ", true)
				v = whole.sub(v, display(RENAMED_IDS[old]), true)
		return v
	if v is Array:
		return v.map(with_current_ids)
	if v is Dictionary:
		var out := {}
		for k in v:
			out[current_id(k) if k is String else k] = v[k] if k is String and k == "notes" else with_current_ids(v[k])
		return out
	return v


static func from_dict(d: Dictionary):
	var s = new()
	s.name = str(d.get("name", "Untitled"))
	for key in ["town", "minions", "demons", "secrets", "forced", "forced_bluffs"]:
		var arr: Array = []
		for x in d.get(key, []):
			if str(x) in RETIRED_IDS:
				continue
			var now: String = current_id(str(x))
			if now != str(x) and now in d.get(key, []):
				continue   # it had both: the Night Watch or the Dowser, and the gift that took its place (Michael, Dec 28 and 31)
			arr.append(now)
		s.set(key, arr)
	s.experimental = d.get("experimental", []).map(func(x): return str(x))
	s.town_sizes = d.get("town_sizes", []).map(func(x): return int(x))
	return s


func save(path: String) -> int:
	if path.begins_with(USER_DIR):
		DirAccess.make_dir_recursive_absolute(USER_DIR)
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(to_dict(), "\t"))
	return OK


## null if the file can't be read or isn't a script.
static func load_file(path: String):
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var d = JSON.parse_string(f.get_as_text())
	if not d is Dictionary or not d.has("town"):
		return null
	return from_dict(d)
