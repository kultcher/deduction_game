## Michael, Nov 18: evil never tells a night-0 sighting. The Demon doesn't walk on night 0,
## so a liar's night-0 sighting would only make honest night-0 sighters look like liars.
## Checked here, on the two routes that still could:
##   - Evil.fake_night_sighting repeating a made-up night-0 Night Watch report;
##   - Evil.fake_gossip's "was out last night" on day 1.
## Each is checked against the same route a day later, which still works.
extends SceneTree

const Game = preload("res://game/game.gd")
const Evil = preload("res://sim/evil.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error("FAIL: " + label)


func _init() -> void:
	# Whether a made-up sighting is worth telling has its own suite (test_invented_sightings); here evil tells what it has.
	preload("res://sim/invented_sightings.gd").enabled = false
	_watch_report()
	_gossip()
	_late_frames()
	print("Night-0 fake sightings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Michael, Dec 10: from the morning after the third night, a made-up sighting puts the scapegoat
## at the kill or on their own block, the only places the Demon is seen. Before that, anywhere;
## and a night with no kill rules nowhere out. Scenes are injected: the rule reads only their block.
func _late_frames() -> void:
	var early_off: int = 0
	var late_off: int = 0
	var late_kill: int = 0
	var late_quiet: int = 0
	var old_night_off: int = 0
	var cases: int = 0
	for sd in range(9503, 9523):
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(sd, 10)
		var w = g.w
		var n = w.evil_team()[0]
		var sg = w.living_good()[0]
		w.evil_plan["scapegoat"] = sg.id
		w.evil_plan["one_frame"] = true  # one frame: the made-up sighting is the scapegoat's
		w.evil_plan["daily_planter"] = ""
		w.evil_plan["bluffs"][n.id] = "clerk"  # at its window, not out on a gift
		var far: Array = C.BLOCKS.keys().filter(func(b): return b != n.home_block and b != sg.home_block)
		if n.home_block == sg.home_block:
			continue
		cases += 1
		# Whether it invents a sighting from its own window, in up to 12 rolls.
		var invents := func(day: int, nd: int, kill: String) -> bool:
			w.day = day
			w.scenes.clear()
			if kill != "":
				w.scenes["probe"] = {"day": nd, "block": kill}
			for k in range(12):
				w.evil_plan["fake_sightings"] = {}
				if Evil.fake_night_sighting(w, n, nd, n.home_block, "window") is Dictionary:
					return true
			return false
		early_off += int(invents.call(3, 2, far[0]))
		late_off += int(invents.call(4, 3, far[0]))
		old_night_off += int(invents.call(5, 1, far[0]))
		late_kill += int(invents.call(4, 3, n.home_block))
		late_quiet += int(invents.call(4, 3, ""))
	print("made-up sightings over %d deals: away from the kill after night 2 %d, after night 3 %d, of night 1 told on day 5 %d; at the kill after night 3 %d; after a third night with no kill %d" % [cases, early_off, late_off, old_night_off, late_kill, late_quiet])
	check(cases >= 5 and early_off >= cases - 1, "for the first two nights evil still invents a sighting away from the kill")
	check(late_off == 0 and old_night_off == 0, "from the morning after the third night it doesn't, whichever night it's asked about")
	check(late_kill >= cases - 1 and late_quiet >= cases - 1, "at the kill, or after a night with no kill, it still may")


func _setup():
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(9503, 10)
	var w = g.w
	Evil.ensure_scapegoat(w)
	return g


func _watch_report() -> void:
	for nd in [0, 1]:
		var g = _setup()
		var w = g.w
		w.day = nd + 1
		var n = w.evil_team()[0]
		var sg: String = str(w.evil_plan["scapegoat"])
		if sg == n.id:
			n = w.evil_team()[1] if w.evil_team().size() > 1 else n
		w.evil_plan["daily_planter"] = ""
		n.info_log.append({"role": "nightwatch", "day": nd, "fake": true, "shared": false, "text": "watch",
			"data": {"block": n.home_block, "who": sg, "out": true}})
		var r = Evil.fake_night_sighting(w, n, nd)
		if nd == 0:
			check(r == null, "a made-up night-0 watch report isn't repeated as a sighting")
		else:
			check(r is Dictionary and str(r.get("who", "")) == sg, "on night 1 it still is (%s)" % str(r))


func _gossip() -> void:
	var g = _setup()
	var w = g.w
	var n = w.evil_team()[0]
	w.day = 1
	var tries: int = 0
	var told: int = 0
	for i in range(40):
		tries += 1
		if Evil.fake_gossip(w, n) != null:
			told += 1
	check(told == 0, "no 'was out last night' gossip on day 1 (%d of %d)" % [told, tries])
	w.day = 2
	told = 0
	for i in range(40):
		var f = Evil.fake_gossip(w, n)
		if f != null:
			told += 1
			check(int(f["facts"][0].get("day", -1)) == 1, "day-2 gossip names night 1")
			break
	check(told > 0, "on day 2 the gossip still comes")
