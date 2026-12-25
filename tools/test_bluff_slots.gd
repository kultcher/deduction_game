## Tailored evil bluffs (Michael, Dec 24; docs/design/tailored_bluffs.md): every set evil is given has a role that walks at night
## and one with ongoing info, as separate bluffs, whenever the deal leaves both. It leans towards a first-night role, and away
## from the Lamplighter when a good Night Watch was dealt.
##   godot --headless --path . --script res://tools/test_bluff_slots.gd
extends SceneTree

const Deal = preload("res://sim/storyteller_deal.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const ScriptBuilder = preload("res://sim/script_builder.gd")
const C = preload("res://sim/content.gd")
const Game = preload("res://game/game.gd")
const Tuning = preload("res://sim/tuning.gd")

## A fixed cohort, so the populations stay comparable: 200 deals for each size and kind of script.
const SEEDS = 200

## What the deal's stages read of a world, without building one.
class Table:
	var seed_value: int
	var n_npcs: int
	var case_script
	var scripted = {}

var fails = 0
var checks = 0

func _init() -> void:
	_counting()
	_scores()
	_cohort()
	_forced()
	_real_game()
	print("Bluff slots: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _counting() -> void:
	_check(Deal.bluff_slots_filled(["lamplighter", "martyr", "clerk"], Deal.BLUFF_SLOTS_REQUIRED) == 1, "a Lamplighter walks and keeps learning, but fills one slot")
	_check(Deal.bluff_slots_filled(["lamplighter", "warden", "martyr"], Deal.BLUFF_SLOTS_REQUIRED) == 2, "beside a Warden it can be the one that keeps learning")
	_check(Deal.bluff_slots_filled(["lamplighter", "seer", "clerk"], Deal.BLUFF_SLOTS_REQUIRED) == 2 and Deal.bluff_slots_filled(["lamplighter", "seer", "clerk"], Deal.BLUFF_SLOTS_REQUIRED, ["nightwatch"]) == 1,
		"with a good Night Watch dealt it isn't the one that walks (Michael, Dec 25)")
	_check(Deal.bluff_slots_filled(["lamplighter", "warden", "martyr"], Deal.BLUFF_SLOTS_REQUIRED, ["nightwatch"]) == 2, "but can still be the one that keeps learning")
	_check(Deal.bluff_slots_filled(["registrar", "warden", "martyr"]) == 2, "a Registrar fills one of its two slots")
	_check(Deal.bluff_slots_filled(["registrar", "warden", "seer"]) == 3, "or the first-night one, beside a Seer")
	_check(Deal.bluff_slots_filled(["warden", "executor", "gravedigger"], Deal.BLUFF_SLOTS_REQUIRED) == 1, "an Executor or Gravedigger isn't ongoing info")
	_check(Deal.bluff_slots_filled(["sexton", "seer", "clerk"], Deal.BLUFF_SLOTS_REQUIRED) == 1, "a Sexton isn't a night walker")

func _scores() -> void:
	var T = Tuning.Storyteller
	var first: float = Deal._score_bluffs(["warden", "seer", "clerk"], [], "demon")
	var without: float = Deal._score_bluffs(["warden", "seer", "martyr"], [], "demon")
	_check(is_equal_approx(first - without, T.BLUFF_FIRST_NIGHT), "a first-night role beside the other two is liked")
	var lamp: Array = ["lamplighter", "seer", "martyr"]
	_check(is_equal_approx(Deal._score_bluffs(lamp, [], "demon", ["nightwatch"]) - Deal._score_bluffs(lamp, [], "demon", ["medium"]), T.BLUFF_LAMP_WATCHED),
		"a Lamplighter is disliked only when a good Night Watch was dealt")

func _deal(sd: int, size: int, sc) -> Dictionary:
	var w := Table.new()
	w.seed_value = sd
	w.n_npcs = size
	w.case_script = sc
	var r := RandomNumberGenerator.new()
	r.seed = hash([sd, size, "storyteller_deal"])
	var challenge: Dictionary = {}
	var bag: Dictionary = {}
	for _t in range(Deal.CHALLENGE_TRIES):
		challenge = Deal._pick_challenge(w, r, C.SETUPS[size], sc)
		bag = Deal._curate_town_bag(w, r, C.SETUPS[size], sc, challenge)
		if bool(bag.legal):
			break
	var res: Dictionary = Deal._curate_bluffs(r, sc, bag.good, challenge.mins, str(challenge.demon), 1 + challenge.mins.size())
	return {"good": bag.good, "bluffs": res.bluffs}

func _cohort() -> void:
	for dyn in [false, true]:
		for size in [7, 10]:
			var could := 0
			var did := 0
			var nearest := true
			var first := 0
			for sd in range(500000, 500000 + SEEDS):
				var sc = ScriptBuilder.dynamic({"seed": sd}) if dyn else ScriptDef.default_script()
				var d: Dictionary = _deal(sd, size, sc)
				var undealt: Array = sc.town.filter(func(x): return not x in d.good)
				var most: int = Deal.bluff_slots_filled(undealt, Deal.BLUFF_SLOTS_REQUIRED, d.good)
				var got: int = Deal.bluff_slots_filled(d.bluffs, Deal.BLUFF_SLOTS_REQUIRED, d.good)
				could += int(most == 2)
				did += int(most == 2 and got == 2)
				nearest = nearest and got == most
				first += int(d.bluffs.any(func(b): return "first_night_info" in ScriptDef.tags_of(b)))
			var what: String = "%s, %d people" % ["dynamic scripts" if dyn else "The Usual Sinners", size]
			_check(could > SEEDS / 2 and did == could, "%s: a walking role and an ongoing-info one in every set that can have them (%d of %d)" % [what, did, could])
			_check(nearest, "%s: the nearest set otherwise" % what)
			_check(first > SEEDS / 4 and first < SEEDS, "%s: a first-night role often, not always (%d of %d)" % [what, first, SEEDS])

func _forced() -> void:
	var kept := true
	var filled := true
	for sd in range(500000, 500040):
		var sc = ScriptDef.default_script()
		sc.forced_bluffs = ["warden"]
		var d: Dictionary = _deal(sd, 7, sc)
		kept = kept and d.bluffs[0] == "warden" and d.bluffs.size() == 3
		filled = filled and Deal.bluff_slots_filled(d.bluffs, Deal.BLUFF_SLOTS_REQUIRED) == 2
	_check(kept and filled, "a forced Warden stays, and counts as the one that walks")
	var three := true
	for sd in range(500000, 500010):
		var sc = ScriptDef.default_script()
		sc.forced_bluffs = ["martyr", "veteran", "sexton"]
		three = three and _deal(sd, 7, sc).bluffs == ["martyr", "veteran", "sexton"]
	_check(three, "three forced bluffs are left as they are")

func _real_game() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(500000, 7)
	var e: Array = g.w.dlog.entries.filter(func(x): return x.type == "storyteller_deal")
	_check(e.size() == 1 and int(e[0].data.get("bluff_slots_unfilled", -1)) == 2 - Deal.bluff_slots_filled(g.w.bluffs, Deal.BLUFF_SLOTS_REQUIRED, g.w.initial_good_roles), "a real deal logs how many slots it couldn't fill")
