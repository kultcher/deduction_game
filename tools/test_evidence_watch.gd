## The evidence side's sweep watch counters (Michael, Dec 20; tools/sweep_record.gd _evidence_watch)
## and the read-only truth check behind "evil's made-up readings that come out true"
## (sim/fake_truth.gd). On a real deal's day-1 meeting. The readings judged here are built from that
## deal's own cast to test the truth check itself: it reads the world and decides nothing, so no
## claim reaches anyone and nothing is injected into the game.
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const FakeTruth = preload("res://sim/fake_truth.gd")
const SweepRecord = preload("res://tools/sweep_record.gd")
const C = preload("res://sim/content.gd")

var failed := 0


func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failed += 1


func _init() -> void:
	var g = Seeds.play_to_meeting(Seeds.SEEDS_FROM, 1, 7)
	if g == null:
		check(false, "a day-1 meeting")
		quit(1)
		return
	var w = g.w
	var demon = w.by_id[w.demon_id]
	var good: Array = w.living_good().filter(func(n): return not w.registers_evil(n))
	var evil: Array = w.npcs.filter(func(n): return n.is_evil())
	# Seer: "one of them reads as the Demon" is true exactly when the Demon is in the pair.
	var with_demon := {"pair": [demon.id, good[0].id], "yes": true}
	var without := {"pair": [good[0].id, good[1].id], "yes": true}
	check(FakeTruth.judge(w, "seer", with_demon, "", 0).truth, "a Seer yes on a pair holding the Demon is true")
	check(not FakeTruth.judge(w, "seer", without, "", 0).truth, "a Seer yes on two good souls is false")
	# Dowser: whether a Minion was in the crowd. The Demon isn't one.
	var minion: Dictionary = {"group": [evil.filter(func(n): return n != demon)[0].id, good[0].id, good[1].id], "block": "market"}
	var crowd: Dictionary = {"group": [demon.id, good[0].id, good[1].id], "block": "market"}
	var told := func(c: Dictionary, yes: bool) -> Dictionary: return FakeTruth.judge(w, "dowser", c.merged({"yes": yes}), "", 1)
	check(told.call(minion, true).truth and not told.call(minion, false).truth and told.call(crowd, false).truth and not told.call(crowd, true).truth, "a Dowser's yes is true of a crowd with a Minion in it, and its no of one with only the Demon")
	check(is_equal_approx(float(told.call(crowd, false).chance), 0.5), "a random answer is right half the time")
	# Clerk / Archivist: one of the pair holds the named gift.
	check(FakeTruth.judge(w, "clerk", {"pair": [good[0].id, evil[0].id], "role": good[0].role}, "", 0).truth, "a Clerk pair holding the named gift is true")
	# Night Watch and Lamplighter speak of a night's walkers: judged only while that night's are held.
	var latest: int = FakeTruth._latest_night(w)
	check(FakeTruth.judge(w, "lamplighter", {"count": 0}, "", latest - 1).is_empty()
		and FakeTruth.judge(w, "nightwatch", {"block": demon.home_block, "who": demon.id, "out": false}, "", latest - 1).is_empty(),
		"an older night's walkers aren't judged")
	var walkers: int = w.night_walkers.filter(func(wk): return wk["id"] != good[0].id).size()
	check(FakeTruth.judge(w, "lamplighter", {"count": walkers}, good[0].id, latest).truth, "a Lamplighter count of last night's walkers is true")
	check(FakeTruth.judge(w, "medium", {}, "", 0).is_empty(), "a gift with no plain truth test isn't judged")
	# The record carries the three counters, and a passive game's NPC nominations are all counted.
	var before: Dictionary = w.state_digest()
	var rec: Dictionary = SweepRecord.build(g, {"seed": Seeds.SEEDS_FROM})
	var watch: Dictionary = rec.get("watch", {})
	check(watch.has("case_reach") and watch.has("nomination_grades") and watch.has("fake_truth"), "the watch holds the three evidence counters")
	var noms: int = w.dlog.entries.filter(func(e): return e["type"] == "nomination" and str(e.get("actor", "")) != "player").size()
	var counted: int = 0
	for grade in watch.get("nomination_grades", {}):
		counted += int(watch.nomination_grades[grade][0])
	check(counted == noms, "every NPC nomination is counted once (%d)" % noms)
	var truths: int = w.dlog.entries.filter(func(e): return e["type"] == "fake_truth").size()
	var fakes: int = w.dlog.entries.filter(func(e): return str(e["type"]).begins_with("fake_info")).size()
	check(truths == fakes, "evil logs one truth note beside each made-up reading (%d)" % fakes)
	check(w.state_digest() == before, "building the record changes nothing")
	quit(1 if failed else 0)
