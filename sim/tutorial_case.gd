## The introductory tutorial's case (docs/design/tutorial.md, Vicar; beats in
## docs/design/tutorial_beats.md, Herald; Michael, Nov 29), as data for sim/scripted_case.gd.
## Herald's tutorial controller starts it with Game.new_case(SEED, 7, case_script(), scripted()).
##
## Homes (tutorial.md §6): Hollis, Dorian, Nisha and Constance each on a block of their own.
##   - the Market: Hollis, Agnes. Night 1's Vigil there sees only Hollis leave.
##   - the Docks: Dorian, Bartholomew. Dorian's night 1 kill never leaves the Docks.
##   - the Square: Nisha. Dorian's night 2 walk to her starts on the Docks, off the Vigil block.
##   - Chapel Hill: Constance, Greta. Night 2's Vigil there sees nobody leave.
## Night 0: Hollis walks to Chapel Hill to poison Constance; Nisha watches the Docks, where
##   nobody stirs.
## Night 1: Hollis walks to Chapel Hill to poison Greta, and Nisha, watching there, sees him.
##   Bartholomew guards no one (he stays home), and Dorian kills him.
## Night 2: Dorian kills Nisha.

const ScriptDef = preload("res://sim/script_def.gd")

## Any fixed seed: everything the tutorial shows is scripted, and the seed only settles what it
## doesn't fix (traits, occupations, haunts).
const SEED = 20261129


## The script the player reads: the roles in play, the two evil bluffs (Clerk, Magistrate), and the
## Lamplighter, on the script but not in play. No burdens.
static func case_script():
	var s = ScriptDef.new()
	s.name = "The Demonologist's First Case"
	s.town = ["archivist", "seer", "gravedigger", "nightwatch", "warden", "clerk", "magistrate", "lamplighter"]
	s.minions = ["poisoner"]
	s.demons = ["demon"]
	s.secrets = []
	return s


static func scripted() -> Dictionary:
	return {
		"cast": ["agnes", "constance", "greta", "nisha", "bart", "hollis", "dorian"],
		"homes": {"hollis": "market", "agnes": "market", "dorian": "docks", "bart": "docks",
			"nisha": "square", "constance": "hill", "greta": "hill"},
		"roles": {"agnes": "archivist", "constance": "seer", "greta": "gravedigger", "nisha": "nightwatch",
			"bart": "warden", "hollis": "poisoner", "dorian": "demon"},
		"bluff_list": ["clerk", "magistrate", "lamplighter"],
		"bluffs": {"hollis": "clerk", "dorian": "magistrate"},
		"scapegoat": "nisha",
		"no_burdens": true,
		# Bartholomew is the Seer's Red Herring; he's never in her pairs and dies on night 1.
		"red_herring": {"constance": "bart"},
		"poison": {"0": "constance", "1": "greta"},
		"kills": {"1": "bart", "2": "nisha"},
		"watch": {"0": "docks", "1": "hill"},
		"guard": {"1": "none"},
		"readings": {
			# Agnes, the Archivist: Hollis or Nisha is the Poisoner.
			"agnes:0": {"data": {"pair": ["hollis", "nisha"], "role": "poisoner"}, "true": true},
			# Constance, poisoned on night 0: a false No on Dorian and Agnes.
			"constance:0": {"data": {"pair": ["dorian", "agnes"], "yes": false}, "true": false},
			"constance:1": {"data": {"pair": ["greta", "nisha"], "yes": false}, "true": true},
			"constance:2": {"data": {"pair": ["agnes", "dorian"], "yes": true}, "true": true},
		},
		"fakes": {
			# Hollis's Clerk lie covers Dorian.
			"hollis:0": {"data": {"pair": ["dorian", "greta"], "role": "magistrate"},
				"why": "named Dorian, its own Demon, beside Greta for the Magistrate, to cover him"},
			# Dorian's Magistrate lies, made up each night about that day's first town nomination (Codex
			# on #670: the Magistrate reads at night). Night 1, told on day 2: casts doubt on Nisha, the
			# witness against Hollis. Night 2, told on day 3: discredits her once she's dead.
			"dorian:1": {"data": {"nominator": "agnes", "nominee": "nisha", "same": false},
				"why": "said Agnes and Nisha were on different sides, to cast doubt on Nisha, who saw Hollis"},
			"dorian:2": {"data": {"nominator": "hollis", "nominee": "nisha", "same": true},
				"why": "said Hollis and Nisha were on the same side, to discredit the dead Night Watch's sighting"},
		},
		# Day 1: Agnes asks for a Lookout on Hollis; day 2, on Constance (sim/vigil_suspect.gd, #662).
		"lookouts": [{"day": 1, "asker": "agnes", "suspect": "hollis"}, {"day": 2, "asker": "agnes", "suspect": "constance"}],
	}
