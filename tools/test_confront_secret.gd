## Confronting a secret (D20; Michael, Dec 12; sim/confront.gd):
##   - pressed with a reading that calls it evil, a good soul that knows it's Marked owns it when
##     it isn't wholly closed today, and otherwise denies it, with no card;
##   - evil, not bluffing a burden, answers "the reader is lying", "their gift is turned" or a
##     denial, each a logged lie, and the usual gift answer follows;
##   - any other good soul denies it or says the reader's gift misled them, or that the reader is
##     lying, in like shares to evil's (Michael, Dec 21);
##   - pressed with a sighting it answers with "I was home", a Changeling or Confessor guess takes
##     the place of "the witness is lying" only where the script allows one.
##   godot --headless --path . --script res://tools/test_confront_secret.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Confront = preload("res://sim/confront.gd")
const Mind = preload("res://sim/mind.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _say(r) -> String:
	return str(r.get("statement", r.get("text", ""))) if r is Dictionary else str(r)

func _reading(n, other) -> Dictionary:
	return {"role": "seer", "data": {"pair": [n.id, other.id], "yes": true}, "day": 1}

func _open(n) -> void:
	n.traits["privacy"] = 0.0
	n.trust = 1.0
	n.pressure = 1.0

func _closed(n) -> void:
	n.traits["privacy"] = 1.0
	n.trust = 0.0
	n.pressure = 0.0

func _init() -> void:
	var found: Dictionary = Seeds.search(2, func(g): return {"ok": true} if g.w.living_good().size() >= 5 and g.w.living_good().filter(func(m): return str(m.secret_mod) == "").size() >= 2 and not g.w.evil_team().filter(func(m): return m.alive).is_empty() else {}, 10)
	check(not found.is_empty(), "a day-2 town with five good souls and a living evil one")
	if found.is_empty():
		print("Confront secret: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var w = found.g.w
	var goods: Array = w.living_good()
	var unburdened: Array = goods.filter(func(m): return str(m.secret_mod) == "")
	var reader = goods[0]
	var plain = unburdened.filter(func(m): return m != reader)[0]
	var rest: Array = goods.filter(func(m): return m != reader and m != plain)
	var marked = rest[0]
	var other = rest[1]
	# A good soul that knows it's Marked.
	marked.secret_mod = "marked"
	marked.burden_self_known = true
	marked.secret_known = false
	marked.secret_public = false
	marked.dialogue_memory.erase("burden_told_player")
	for k in w.burden_claims:
		w.burden_claims[k] = w.burden_claims[k].filter(func(id): return id != marked.id)
	_closed(marked)
	var shut: Dictionary = Confront.reading(w, marked, _reading(marked, other), reader.name)
	check(not shut.is_empty() and not shut.get("done", true) and shut.get("fact", {}).is_empty() and not (marked.id in w.burden_claims.get("marked", [])),
		"Marked, wholly closed: denies it, no claim (%s)" % _say(shut.get("line", "")))
	_open(marked)
	var owned: Dictionary = Confront.reading(w, marked, _reading(marked, other), reader.name)
	check(not owned.is_empty() and owned.get("done", false) and str(owned.get("fact", {}).get("secret_kind", "")) == "marked",
		"Marked, open: owns it (%s)" % _say(owned.get("line", "")))
	_closed(marked)
	var told_closed: Dictionary = Confront.reading(w, marked, _reading(marked, other), reader.name)
	check(told_closed.get("done", false), "once it has told, it owns it even when closed")
	# Any other good soul: a denial, "the gift misled them" or "the reader is lying" (below, against evil's).
	for d in range(2, 6):
		w.day = d
		var r: Dictionary = Confront.reading(w, plain, _reading(plain, other), reader.name)
		check(not r.is_empty() and not r.get("done", true), "good, wrongly read, day %d: %s" % [d, _say(r.get("line", ""))])
	w.day = 2
	# Evil, with no burden on the script to bluff: lies, and is logged.
	var ev = w.evil_team().filter(func(m): return m.alive)[0]
	var scr_secrets: Array = w.case_script.secrets.duplicate()
	w.case_script.secrets = []
	var seen_lying := false
	for d in range(2, 14):
		w.day = d
		var r: Dictionary = Confront.reading(w, ev, _reading(ev, other), reader.name)
		seen_lying = seen_lying or _say(r.get("line", "")).contains("lying")
		check(not r.is_empty() and not r.get("done", true), "evil, day %d: %s" % [d, _say(r.get("line", ""))])
	w.day = 2
	check(seen_lying, "evil sometimes calls the reader a liar")
	# The three answers come in like shares from good and evil, so none is a tell (Michael, Dec 21). Fixed
	# cohort: 300 days' seeded draws each; an even draw is a third, give or take a tenth.
	for who in [plain, ev]:
		var tally: Dictionary = {}
		for d in range(2, 302):
			w.day = d
			Confront.reading(w, who, _reading(who, other), reader.name)
			var pick: String = ""
			var said: String = str(w.dlog.entries[-1]["reason"] if w.dlog.entries[-1].has("reason") else w.dlog.entries[-1])
			for k in ["reader_lying", "gift_turned", "deny"]:
				if ("'%s'" % k) in said:
					pick = k
			tally[pick] = int(tally.get(pick, 0)) + 1
		check(tally.size() == 3 and tally.values().all(func(k): return absf(k / 300.0 - 1.0 / 3.0) < 0.1), "%s gives each answer about a third of the time (%s)" % ["evil" if who == ev else "good", str(tally)])
	w.day = 2
	# Through the press: a denial leads into the gift answer.
	var card: Dictionary = {"kind": "info", "role": "seer", "data": {"pair": [plain.id, other.id], "yes": true}, "source": reader.id, "day": 1, "subject": [plain.id, other.id], "text": "test reading"}
	var pr: Dictionary = Mind.press(w, plain, card)
	check(pr.get("lines", []).size() >= 2, "pressed with it: the answer, then the gift answer (%d lines)" % pr.get("lines", []).size())
	w.case_script.secrets = scr_secrets
	# Sightings: a guess only where the script allows one.
	var mins: Array = w.case_script.minions.duplicate()
	var town: Array = w.case_script.town.duplicate()
	w.case_script.minions = mins.filter(func(r): return r != "changeling")
	w.case_script.town = town.filter(func(r): return r != "confessor")
	var none_ok := true
	for d in range(2, 8):
		w.day = d
		none_ok = none_ok and Confront.sighting(w, plain, 1, plain.home_block, reader.name, reader.id).is_empty()
	check(none_ok, "no Changeling or Confessor on the script: keeps \"the witness is lying\"")
	w.case_script.minions = mins + (["changeling"] if not ("changeling" in mins) else [])
	var guesses := 0
	var all_face := true
	for d in range(2, 22):
		w.day = d
		plain.dialogue_memory.erase("face_blamed")  # a fresh soul each time: once given, an answer stands (Michael, Dec 22)
		var g: Dictionary = Confront.sighting(w, plain, 1, plain.home_block, reader.name, reader.id)
		if not g.is_empty():
			guesses += 1
			all_face = all_face and (_say(g).contains("face") or _say(g).contains("likeness"))   # Constance says "likeness"
	check(guesses > 0 and guesses < 20 and all_face, "a Changeling on the script: sometimes \"it wore my face\" (%d of 20)" % guesses)
	w.case_script.minions = mins
	w.case_script.town = town
	print("Confront secret: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
