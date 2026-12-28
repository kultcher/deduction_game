## What a reading says, in general terms, whatever gift produced it: who it points at, who
## it speaks for, who it names, and a one-line summary. Every reading's data uses one of a
## few shapes, so reasoning elsewhere keys off these rather than off particular gifts:
##   {pair, yes}               Seer: is either the demon
##   {pair, role}              Archivist (a minion), Clerk (a gift): one of two holds it
##   {pair, secret}            Rumormonger: one of two carries a secret
##   {nbrs|group, count}       Hearthwitch, Dowser: how many of these are evil
##   {block, seen}             Night Watch: who passed
##   {block, who, out}         Wakeman: one person seen out there, or not
##   {executed, role}          Gravedigger: what the hanged really were
##   {block, same} / {count}   Surveyor (block alignment parity), Lamplighter (others out)
##   {trio}                    Chronicler: case-start townsfolk, secret-holder, and minion
##   {yes}                     Augur: daytime public-block Demon crossing
##   {nominator, nominee, same} Magistrate: first eligible nomination alignment parity
##   {target, assigned|role}   Coroner: case-start charge, or post-death role learned
##   {roles[, target, yes]}    Registrar: 3-role slate, or nightly check against slate
##   {dead, item}              Medium: something the dead knew (item: reading, sighting,
##                             suspicion, home)
##   {subject, trusts, suspects}  Psychologist
##   {attacked, block}         Veteran: survived an attack; the attacker's home block
##   {target, evil}            Martyr: declared for target, who was hanged anyway (evil, or the gift failed)
extends RefCounted

const C = preload("res://sim/content.gd")
const WatchReports = preload("res://workshop/watch_reports.gd")

static func group_of(d: Dictionary) -> Array:
	return d.get("group", d.get("nbrs", []))

## Which reading this is, for matching a public telling back to it: {"role", "src", "made",
## "against", "for"}: its gift, the soul who first learned it, the night or day it was learned,
## and whom it points toward evil and speaks for (sorted copies). A Medium's relay of a reading
## is the dead soul's reading; a relay that tells something else (a fabrication, a broken
## Medium) differs in what it says, so it isn't taken for the real one (two frames, Codex on #972).
static func identity(teller_id: String, e: Dictionary) -> Dictionary:
	var d: Dictionary = e.get("data", {})
	var it: Dictionary = d.get("item", {})
	if str(e.get("role", "")) == "medium" and str(it.get("type", "")) == "reading" and it.get("entry", null) is Dictionary:
		return identity(str(d.get("dead", "")), it["entry"])
	var against: Array = implicated(e).duplicate()
	against.sort()
	var cleared: Array = clears(e).duplicate()
	cleared.sort()
	return {"role": str(e.get("role", "")), "src": teller_id, "made": int(e.get("day", -1)), "against": against, "for": cleared}

## What tells one reading from another in who has been told what: its night and gift, and a fact told late apart from the
## first reading of the same night (the Gainsayer's).
static func telling_key(e: Dictionary) -> String:
	return "reading:" + night_key(e)

## Which of a holder's readings it is: its night and gift. A Gainsayer can have two from the first night, the second a fact told late, and
## neither is the other told differently (Bailiff on #1460).
static func night_key(e: Dictionary) -> String:
	return "%d:%s%s" % [int(e.get("day", -1)), str(e.get("role", "")), ":late" if e.get("late", false) else ""]

## Whether `s` can tell `l` this one privately yet: a fact told late goes only to someone who has heard the ones before it, from `s` or
## with the town (docs/roles/gainsayer.md; Bailiff on #1460).
static func follows_on(s, l, e: Dictionary) -> bool:
	if not e.get("late", false):
		return true
	return s.info_log.any(func(o): return not o.get("late", false) and str(o.get("role", "")) == str(e.get("role", "")) and int(o.get("day", -1)) == int(e.get("day", -1)) \
		and (o.get("shared", false) or load("res://sim/social.gd")._told(s, l, telling_key(o))))

## Whether whoever heard this in private may pass it on yet (RoleDef.may_pass_on).
static func may_pass_on(w, entry) -> bool:
	return not (entry is Dictionary) or not C.has_role_def(str(entry.get("role", ""))) or C.role_def(str(entry.get("role", ""))).may_pass_on(w, entry)

## Whether its teller has taken this one back with the claim it was told under (sim/take_back.gd). Nobody cites it, passes it on or
## answers for it again (Bailiff on #1468). Apart from "disowned", which also marks what someone said while turned.
static func withdrawn(e: Dictionary) -> bool:
	return e.has("withdrawn_day")

## People the reading points toward evil.
static func implicated(e: Dictionary) -> Array:
	var d: Dictionary = e.get("data", {})
	var role: String = e.get("role", "")
	var rdef = C.role_def(role)
	if rdef != null:
		return rdef.implicated(d)
	return []

## People the reading speaks for.
static func clears(e: Dictionary) -> Array:
	var d: Dictionary = e.get("data", {})
	var role: String = e.get("role", "")
	var rdef = C.role_def(role)
	if rdef != null:
		return rdef.clears(d)
	return []

## What a reading clears people of being, when it isn't everything: "demon" for a Gainsayer's "not the Demon", "minion" for a Diviner's "no Minion", which
## leaves anyone free to be the Demon (Michael, Dec 24; maintenance report, Dec 28, A7); "" for the rest. A Medium's word of one is worth the same.
static func clears_only(e: Dictionary) -> String:
	var item: Dictionary = e.get("data", {}).get("item", {})
	if str(e.get("role", "")) == "medium" and str(item.get("type", "")) == "reading" and item.get("entry") is Dictionary:
		return clears_only(item["entry"])
	return {"gainsayer": "demon", "diviner": "minion"}.get(str(e.get("role", "")), "")

## Whom the reading says its reader saw out on its block that night: a Night Watch's list, or the one a Wakeman saw. To
## anyone named, it's a sighting of them (Michael, Dec 24: the Wakeman is the Night Watch reworked).
static func seen_out(e: Dictionary) -> Array:
	return WatchReports.seen_in(str(e.get("role", "")), e.get("data", {}))

## Everyone the reading names.
static func subjects(e: Dictionary) -> Array:
	var d: Dictionary = e.get("data", {})
	var out: Array = []
	for k in ["nbrs", "group", "pair", "seen", "trio"]:
		for x in d.get(k, []):
			if not (x in out):
				out.append(x)
	for k in ["executed", "subject", "trusts", "suspects", "target", "dead", "nominator", "nominee", "person"]:
		var v: String = d.get(k, "")
		if v != "" and not (v in out):
			out.append(v)
	if str(e.get("role", "")) == "wakeman" and d.has("who"):
		out.append(d.who)
	var it: Dictionary = d.get("item", {})
	for x in subjects(it["entry"]) if it.get("type", "") == "reading" else ([it.get("who", ""), it.get("about", "")]):
		if x != "" and not (x in out):
			out.append(x)
	return out

static func _names(ids: Array, nm: Callable) -> String:
	return " / ".join(PackedStringArray(ids.map(nm)))

## A reading as someone other than its reader passes it on: what was read, without the reader's own
## flourishes (RoleDef.retold_text). Still first person; C.third_person turns it.
static func retold_text(w, e: Dictionary) -> String:
	var rdef = C.role_def(str(e.get("role", "")))
	return rdef.retold_text(w, e) if rdef != null else str(e.get("text", ""))

## A one-line summary for the board (names via nm: id -> display name).
static func short_text(role: String, d: Dictionary, src: String, nm: Callable) -> String:
	var rdef = C.role_def(role)
	if rdef != null:
		return rdef.short_text(d, src, nm)
	return "%s %s reading" % [src, C.role_name(role)]
