## The lists of roles the game works from, which come from each role's own properties (Michael, Jan 1: the clean-up). Written out here as they were by hand
## before, so that a new role, or a changed property, is a deliberate change to one of them.
##   godot --headless --path . --script res://tools/test_role_properties.gd
extends SceneTree

const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0


func check(label: String, got: Array, want: Array) -> void:
	checks += 1
	if got != want:
		fails += 1
		print("FAIL: %s: %s, where it was %s" % [label, got, want])


func _init() -> void:
	check("good roles", C.GOOD_ROLES, ["archivist", "augur", "chronicler", "clerk", "confessor", "coroner", "dowser", "gainsayer", "gravedigger", "lamplighter",
		"magistrate", "martyr", "medium", "monitor", "nightwatch", "psychologist", "registrar", "rumormonger", "seer", "sexton", "surveyor", "veteran", "warden"])
	check("Minions", C.MINION_ROLES, ["changeling", "maniac", "poisoner", "revenant", "scion"])
	check("evil roles", C.EVIL_ROLES, ["demon", "daykiller", "breathstealer", "vindictus", "changeling", "maniac", "poisoner", "revenant", "scion"])
	check("gifts of information", C.INFO_ROLES, ["archivist", "augur", "chronicler", "clerk", "confessor", "coroner", "dowser", "gainsayer", "gravedigger", "hearthwitch",
		"lamplighter", "magistrate", "medium", "monitor", "nightwatch", "psychologist", "registrar", "rumormonger", "seer", "surveyor"])
	check("gifts read before the first day", C.START_ROLES, ["archivist", "clerk", "gainsayer", "rumormonger", "surveyor"])
	for c in [["evening_or_night", ["martyr", "sexton"]], ["reads_the_dead", ["coroner", "gravedigger"]], ["names_a_gift", ["archivist", "clerk", "coroner", "gravedigger", "registrar"]]]:
		var having: Array = C.ROLES.keys().filter(func(r): return C.gift_has(r, c[0]))
		having.sort()
		check(c[0], having, c[1])
	check("no gift has nothing", ["", null, "no_such_role"].filter(func(r): return C.gift_has(r, "evening_or_night")), [])
	check("no list can be changed", [C.GOOD_ROLES, C.MINION_ROLES, C.EVIL_ROLES, C.INFO_ROLES, C.START_ROLES].filter(func(l): return not l.is_read_only()), [])
	print("Role properties: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
