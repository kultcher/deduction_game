## The introductory tutorial's case (docs/design/tutorial.md, Vicar; beats in
## docs/design/tutorial_beats.md, Herald; Michael, Nov 29), as data for sim/scripted_case.gd.
## Herald's tutorial controller starts it with Game.new_case(SEED, 7, case_script(), scripted()).
##
## Homes (tutorial.md §6): Howell, Desmond, Nisha and Constance each on a block of their own.
##   - the Market: Howell, Agnes. Night 1's Vigil there sees only Howell leave.
##   - the Docks: Desmond, Bartholomew. Desmond's night 1 kill never leaves the Docks.
##   - the Square: Nisha. Desmond's night 2 walk to her starts on the Docks, off the Vigil block.
##   - Chapel Hill: Constance, Greta. Night 2's Vigil there sees nobody leave.
## Night 0: Howell walks to Chapel Hill to poison Constance; Nisha watches the Docks, where nobody is
##   out, and doesn't see Bartholomew, who lives there (naming Desmond would clear the Demon).
## Night 1: Howell walks to Chapel Hill to poison Greta, and Nisha, watching there, sees him.
##   Bartholomew guards no one (he stays home), and Desmond kills him.
## Night 2: Desmond kills Nisha.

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
	s.secrets_in_play = 0
	return s


static func scripted() -> Dictionary:
	return {
		"cast": ["agnes", "constance", "greta", "nisha", "bart", "hollis", "dorian"],
		"homes": {"hollis": "market", "agnes": "market", "dorian": "docks", "bart": "docks",
			"nisha": "square", "constance": "hill", "greta": "hill"},
		"haunts": {"hollis": ["tavern"]},
		"roles": {"agnes": "archivist", "constance": "seer", "greta": "gravedigger", "nisha": "nightwatch",
			"bart": "warden", "hollis": "poisoner", "dorian": "demon"},
		"bluff_list": ["clerk", "magistrate", "lamplighter"],
		"bluffs": {"hollis": "clerk", "dorian": "magistrate"},
		"scapegoat": "nisha",
		"no_burdens": true,
		# Bartholomew is the Seer's Red Herring; he's never in her pairs and dies on night 1.
		"red_herring": {"constance": "bart"},
		"poison": {"0": "constance", "1": "greta"},
		# Night 3 is only for a player who hangs nobody on day 3. Desmond chose Constance until the town knew the Demon must be alive (Michael, Dec 29);
		# then Agnes, and the town hanged Desmond on day 4 without the player. Fixed, so day 4
		# can still be lost, though the town now hangs Desmond more readily: Michael chose to leave it, "even if it leads to a 'free win'" (Dec 28).
		"kills": {"1": "bart", "2": "nisha", "3": "constance"},
		"watch": {"0": "docks", "1": "hill"},
		"guard": {"1": "none"},
		"readings": {
			# Agnes, the Archivist: Howell or Nisha is the Poisoner.
			"agnes:0": {"data": {"pair": ["hollis", "nisha"], "role": "poisoner"}, "true": true},
			# Constance, poisoned on night 0: a false No on Desmond and Agnes.
			"constance:0": {"data": {"pair": ["dorian", "agnes"], "yes": false}, "true": false},
			"constance:1": {"data": {"pair": ["greta", "nisha"], "yes": false}, "true": true},
			"constance:2": {"data": {"pair": ["agnes", "dorian"], "yes": true}, "true": true},
			# Nisha, the Night Watch (Michael, Dec 28: one person each night).
			"nisha:0": {"data": {"block": "docks", "who": "bart", "out": false}, "true": true},
			"nisha:1": {"data": {"block": "hill", "who": "hollis", "out": true}, "true": true},
		},
		"fakes": {
			# Howell's Clerk lie covers Desmond.
			"hollis:0": {"data": {"pair": ["dorian", "greta"], "role": "magistrate"},
				"why": "named Desmond, its own Demon, beside Greta for the Magistrate, to cover him"},
			# Desmond's Magistrate lies, made up each night about that day's first town nomination (Codex
			# on #670: the Magistrate reads at night). Night 1, told on day 2: casts doubt on Nisha, the
			# witness against Howell. Night 2, told on day 3: discredits her once she's dead.
			"dorian:1": {"data": {"nominator": "agnes", "nominee": "nisha", "same": false},
				"why": "said Agnes and Nisha were on different sides, to cast doubt on Nisha, who saw Howell"},
			"dorian:2": {"data": {"nominator": "hollis", "nominee": "nisha", "same": true},
				"why": "said Howell and Nisha were on the same side, to discredit the dead Night Watch's sighting"},
		},
		# Who claims in public when. Bartholomew's Warden claim reaches the player only as gossip.
		# Desmond claims Magistrate on day 2, so his made-up reading on day 1's nomination is heard
		# then; as a public claimant he shares his night 2 one on day 3 (Codex on #673).
		"claims": {"1": ["agnes", "hollis"], "2": ["nisha", "dorian"], "3": ["constance"]},
		# Constance may tell the player privately she's the Seer, but shares no reading before day 3;
		# Greta keeps hers for her day 3 approach.
		"hold_readings": {"constance": 3, "greta": 3},
		# Asked about a night he was out, Howell says he was home, so night 1's Lookout catches the lie.
		"lies_home": ["hollis"],
		# Day 2 afternoon: Howell is at the tavern, for the player to confront.
		"places": {"2:1": {"hollis": "tavern"}},
		# Day 2 morning: the Town Hall shows the Warden (Bartholomew) or the Lamplighter (not in play).
		"town_hall": [["warden", "lamplighter"]],
		# Day 2 morning: Howell is deep in talk (not with Desmond), so the player goes to the Town Hall.
		"busy": {"2:0": [["hollis", "greta"]]},
		# Day 3 morning: Greta finds the player, says she's the Gravedigger and that Howell was the Poisoner.
		"approaches": {"3:0": {"npc": "greta", "agenda": "news"}},
		# Day 1: Agnes nominates Nisha on her reading, then Nisha nominates Howell. Day 2: after the
		# player nominates Howell, he panics and nominates Nisha.
		"nominations": {
			"1": [{"by": "agnes", "nominee": "nisha"}, {"by": "nisha", "nominee": "hollis"}],
			"2": [{"by": "hollis", "nominee": "nisha", "after_player": true}],
		},
		# Day 3: the town holds its nominations until the player has made one, or a player who only
		# waited saw Greta nominate Desmond and the case won without them (Michael, Dec 28).
		# Day 3 only, on purpose: from day 4 the town nominates as usual, "even if it leads to a
		# 'free win'" (Michael, Dec 28). Don't add later days.
		"player_first": ["3"],
		# Day 1 ends in a tie whatever the player votes; day 2 hangs Howell even if the player votes
		# no, with Desmond voting yes first (evil turning on its own). Any other nomination fails.
		"votes": {
			"1": {"nisha": {"want": "block", "voters": ["agnes", "hollis", "dorian", "greta"]},
				"hollis": {"want": "tie", "voters": ["nisha", "constance", "bart", "greta", "agnes"]},
				"*": {"want": "fail", "voters": []}},
			"2": {"hollis": {"want": "block", "voters": ["dorian", "nisha", "agnes", "greta", "constance"]},
				"nisha": {"want": "fail", "voters": ["hollis"]},
				"*": {"want": "fail", "voters": []}},
		},
		# Day 1 evening at the tavern: word that Bartholomew has claimed Warden, and Howell's
		# tavern haunt so finding him there on day 2 afternoon makes sense.
		"tavern_claims": {"1": ["bart"]},
		"tavern_haunts": {"1": [{"id": "hollis", "loc": "tavern"}]},
		# Day 3 meeting: Desmond says he saw Constance out on the Docks from his window on night 2;
		# the player's own Vigil saw her stay home.
		"meeting_sightings": {"3": {"dorian": {"who": "constance", "block": "docks", "night": 2, "how": "window"}}},
		# Day 1: Agnes asks for a Lookout on Howell as her talk ends (sim/vigil_suspect.gd, #662).
		# Night 2's Lookout on Constance is the narrator's prompt, not an NPC's ask (Michael, Dec 4).
		"lookouts": [{"day": 1, "asker": "agnes", "suspect": "hollis", "when": "end"}],
	}
