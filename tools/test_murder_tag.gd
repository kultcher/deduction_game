## The "near the murder" tag on night sightings (Michael, Dec 20; ui/murder_tag.gd).
##   godot --headless --path . --script res://tools/test_murder_tag.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const MindAnswers = preload("res://sim/mind_answers.gd")
const MurderTag = preload("res://ui/murder_tag.gd")
const CardList = preload("res://ui/card_list.gd")

var _checks: int = 0
var _fails: int = 0


func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1
		push_error("FAIL: " + label)


func _initialize() -> void:
	call_deferred("_run")


## A day-2 meeting after a murder on the first night, with two living neighbours on the
## victim's block (one watches from a window, the other is seen leaving their house) and
## someone alive who lives elsewhere, for them to see out in the street.
func _pick(g) -> Dictionary:
	for sid in g.w.scenes:
		var sc: Dictionary = g.w.scenes[sid]
		if int(sc.get("day", -1)) != 1:
			continue
		var b: String = str(sc["block"])
		var on_block: Array = g.w.npcs.filter(func(m): return m.alive and str(m.home_block) == b)
		var elsewhere: Array = g.w.npcs.filter(func(m): return m.alive and str(m.home_block) != b)
		if on_block.size() < 2 or elsewhere.is_empty():
			continue
		var other: String = ""
		for ob in C.BLOCKS:
			if ob != b:
				other = ob
				break
		return {"block": b, "wit": on_block[0], "neighbour": on_block[1], "subject": elsewhere[0], "other": other}
	return {}


## The card a witness's report puts on the board, as the game makes it.
func _report(w, wit, s, block: String, night: int, how: String, detail: String) -> Dictionary:
	var b: Dictionary = {"kind": "saw", "who": s.id, "loc": "", "block": block, "day": night, "phase": C.NIGHT, "how": how, "detail": detail}
	return MindAnswers.sighting_report(w, wit, b, night)["fact"]


func _run() -> void:
	var found: Dictionary = FixtureSeeds.search(2, _pick, 10)
	_check(not found.is_empty(), "a 10-person game with a first-night murder and two neighbours alive on its block")
	if found.is_empty():
		quit(1)
		return
	var g = found.g
	var w = g.w
	var b: String = found.block
	var wit = found.wit
	var s = found.subject
	print("seed %d, murder block %s" % [found.seed, b])
	_check(b in MurderTag.murder_blocks(w).get(1, []), "the first night's murder block is known")
	var nb = found.neighbour

	var street: Dictionary = _report(w, wit, s, b, 1, "street", "street")
	var window: Dictionary = _report(w, wit, s, b, 1, "window", "street")
	var leaving: Dictionary = _report(w, wit, nb, b, 1, "window", "leaving_home")
	_check(MurderTag.near_murder(w, street), "a street sighting on the murder block that night is tagged")
	_check(MurderTag.near_murder(w, window), "a window sighting of someone out in the street there is tagged")
	_check(str(leaving.get("detail", "")) == "leaving_home" and str(window.get("detail", "")) == "street" and not street.has("detail"),
		"a window card carries what its line said; a street card has no detail")
	_check(not MurderTag.near_murder(w, leaving), "seeing someone leave their house there isn't tagged (Michael, Dec 20)")
	# "Out in the street" on the person's own block: evil's invented window sighting or one
	# from its made-up watch (sim/evil.gd), or a Changeling wearing a neighbour's face
	# (sim/world_night.gd), all filed by the same report. The tag follows the line
	# (Michael, Dec 20, via Seneschal).
	var own_street: Dictionary = MindAnswers.sighting_report(w, wit, {"kind": "saw", "who": nb.id, "loc": "", "block": b, "day": 1, "phase": C.NIGHT, "how": "window", "detail": "street"}, 1)
	_check(str(own_street["observation"]["after"]).contains("out in the street") and MurderTag.near_murder(w, own_street["fact"]),
		"a window line of a neighbour out in the street on their own block is tagged")
	var old_card: Dictionary = leaving.duplicate()
	old_card.erase("detail")
	_check(not MurderTag.near_murder(w, old_card), "a window card without a detail falls back to the town-known home")
	_check(not MurderTag.near_murder(w, _report(w, wit, s, b, 2, "street", "street")), "the same block on another night isn't tagged")
	_check(not MurderTag.near_murder(w, _report(w, wit, s, found.other, 1, "street", "street")), "another block that night isn't tagged")

	# Relays and tavern rumours, as sim/social_approaches.gd and sim/social_tavern.gd file them:
	# no "how", spoken as "was out on …" (Codex on #1146).
	var relay: Dictionary = {"kind": "sighting", "subject": [s.id], "block": b, "day": 1, "phase": C.NIGHT, "source": wit.id, "via": s.id, "text": ""}
	var anon: Dictionary = {"kind": "sighting", "subject": [s.id], "block": b, "day": 1, "phase": C.NIGHT, "source": "", "anonymous": true, "via": wit.id, "text": ""}
	var rumour: Dictionary = {"kind": "sighting", "subject": [s.id], "block": b, "day": 1, "phase": C.NIGHT, "source": "rumour", "tavern_gossip": true, "text": ""}
	_check(MurderTag.near_murder(w, relay) and MurderTag.near_murder(w, anon) and MurderTag.near_murder(w, rumour),
		"relayed, anonymous and tavern sightings on the murder block that night are tagged")
	var relay_other: Dictionary = relay.duplicate()
	relay_other["block"] = found.other
	_check(not MurderTag.near_murder(w, relay_other), "a relayed sighting of another block isn't")
	# A "stayed in" report (evil's alibi lie among them) files as an alibi: it places them at
	# home, not out, so it isn't tagged (Quill on #1146).
	var stayed: Dictionary = MindAnswers.sighting_report(w, wit, {"kind": "stayed_in", "who": s.id, "loc": "", "block": b, "day": 1, "phase": C.NIGHT, "how": "window"}, 1)["fact"]
	_check(stayed.get("kind", "") == "alibi" and not MurderTag.near_murder(w, stayed), "a 'went in and never came out' report isn't tagged")

	# The player's own lookout, as game_day_night.gd files it.
	var vigil: Dictionary = {"kind": "sighting", "subject": [s.id], "block": b, "source": "player", "day": 1, "phase": C.NIGHT, "vigil": true, "text": ""}
	_check(not MurderTag.near_murder(w, vigil), "the player's lookout isn't tagged")
	var quiet: Dictionary = {"kind": "vigil", "subject": [], "block": b, "source": "player", "day": 1, "phase": C.NIGHT, "text": ""}
	_check(not MurderTag.near_murder(w, quiet), "a quiet lookout isn't tagged")

	# Readings, shaped as their holders' cards are (kind "info", the night under "day").
	var watch: Dictionary = {"kind": "info", "role": "nightwatch", "source": wit.id, "day": 1, "data": {"block": b, "who": s.id, "out": true}, "text": ""}
	_check(MurderTag.near_murder(w, watch), "a Night Watch reading of the murder block that night is tagged")
	var watch_other: Dictionary = {"kind": "info", "role": "nightwatch", "source": wit.id, "day": 1, "data": {"block": found.other, "who": s.id, "out": true}, "text": ""}
	_check(not MurderTag.near_murder(w, watch_other), "a Night Watch reading of another block isn't")
	var watch_none: Dictionary = {"kind": "info", "role": "nightwatch", "source": wit.id, "day": 1, "data": {"block": b, "who": s.id, "out": false}, "text": ""}
	_check(not MurderTag.near_murder(w, watch_none), "a Night Watch that didn't see someone on the murder block isn't tagged (Codex on #1146)")
	var dowse: Dictionary = {"kind": "info", "role": "dowser", "source": wit.id, "day": 1, "data": {"block": b}, "text": ""}
	_check(not MurderTag.near_murder(w, dowse), "a Dowser reading isn't tagged")
	var medium: Dictionary = {"kind": "info", "role": "medium", "source": wit.id, "day": 1, "data": {"block": b}, "text": ""}
	_check(not MurderTag.near_murder(w, medium), "a Medium's reading isn't tagged")

	# Every death that night counts. Two murders in one night happen in play (a Maniac's hunt
	# beside the Demon's kill); this adds a second murder block by hand rather than search for
	# one, since only the scenes' blocks and nights are read.
	var blocks: Dictionary = MurderTag.murder_blocks(w)
	blocks[1].append(found.other)
	_check(MurderTag.near_murder(w, _report(w, wit, s, found.other, 1, "street", "street"), blocks)
		and MurderTag.near_murder(w, street, blocks), "with two murders that night, both blocks are tagged")

	# The card list says it after the card's kind, given the world.
	street["n"] = 1
	_check(CardList.line_for(street, w).contains("(near the murder)"), "the card list line names the tag")
	_check(not CardList.line_for(street).contains("near the murder"), "without the world, the line is as before")
	_check(not CardList.line_for(leaving.merged({"n": 2}), w).contains("near the murder"), "a 'leave their house' line has no tag")

	# Nothing writes the tag onto the card (Quill, Dec 20).
	_check(not street.has("near_murder") and not street.has("tag"), "the tag is never stored on the card")

	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
