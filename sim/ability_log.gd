## Which abilities chose whom, for the whole game: the hidden truth the Coroner's gift reads
## (docs/roles/coroner.md; Michael, Dec 25). No NPC's beliefs and no part of the judge may read it: only
## the gift itself, and the reveal at the end. Evil may read what its own did (by_evil).
##
## Each row of `World.ability_log` is one choice, written down as the ability acts:
##   {"role", "by": who used it, "who": [everyone it chose], "day", "phase", "works": bool, "why"}
## `role` is what its user was then, so a risen Scion's kills are the Demon's. `works` is judged then
## too; `why` says what stopped it: "poisoned", "delusional" or "bell". A choice of nobody has no row.
##
## A gift that goes by a place, by a hanging or by what was said chose nobody (Michael, Dec 25), so the
## Night Watch, Monitor, Wakeman, Dowser, Gravedigger and the like are never here.
extends RefCounted

const C = preload("res://sim/content.gd")

## The gifts whose reading names whom they chose, themselves or through the Storyteller, and where.
## The Confessor isn't here: one that forgets names nobody, so it goes by whom it summoned.
const READS: Dictionary = {
	"seer": "pair", "archivist": "pair", "clerk": "pair", "rumormonger": "pair",
	"chronicler": "trio", "registrar": "target", "gainsayer": "person",
}


## `n` used its ability on `who`. `stopped` is what kept it from working; "" goes by its gift now.
static func note(w, n, who: Array, stopped: String = "") -> void:
	who = who.filter(func(id): return id != "")
	if n == null or who.is_empty():
		return
	var why: String = stopped
	if why == "" and n.gift_broken():
		why = "poisoned" if (n.poisoned or n.omen_poisoned_day >= 0) else "delusional"
	w.ability_log.append({"role": str(n.role), "by": n.id, "who": who, "day": w.day, "phase": w.phase,
		"works": why == "", "why": why})


## A result `n` has just got (World._add_info), if its gift chooses people. Written down only here, so
## a holder killed before learning anything never counts.
static func note_reading(w, n, entry: Dictionary) -> void:
	if n.is_evil():
		return  # a made-up reading chose nobody
	if str(n.role) == "confessor":
		note(w, n, [str(n.confessor_last)])
		return
	var named = entry.get("data", {}).get(READS.get(str(n.role), ""), [])
	note(w, n, named if named is Array else [str(named)])


## The roles whose working ability chose `id`, from the first night to its death: each once, sorted.
## The night the Demon killed it counts in full, whatever came first; someone who died by day (a
## hanging) is past choosing that night.
static func roles_on(w, id: String) -> Array:
	var out: Array = []
	for row in w.ability_log:
		if row.works and id in row.who and not row.role in out and not _after_death(w.by_id[id], row):
			out.append(row.role)
	out.sort()
	return out


## The roles of evil's own that chose `id` while they worked: what evil knows without being told, for a list it makes up.
static func by_evil(w, id: String) -> Array:
	var out: Array = []
	for row in w.ability_log:
		if row.works and id in row.who and w.by_id[row.by].is_evil() and not row.role in out and not _after_death(w.by_id[id], row):
			out.append(row.role)
	out.sort()
	return out


static func _after_death(m, row: Dictionary) -> bool:
	if m.alive:
		return false
	if int(row.day) == int(m.death_day):
		return m.death_cause != "demon" and int(row.phase) == C.NIGHT
	return int(row.day) > int(m.death_day)
