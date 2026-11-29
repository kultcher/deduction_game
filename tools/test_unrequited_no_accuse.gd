## Under the spell, a good Unrequited doesn't accuse its beloved before the town
## (docs/design/burdens.md: "no single event turns them against the beloved"; the spell breaking
## is what turns them). Seed 98933 on main: Merrin accused Edda, her beloved, on a roll below the
## spell-break pivot. With the beloved its top suspect, it accuses its next suspect instead; once
## the spell is broken, the beloved can be accused as anyone else.
##   godot --headless --path . --script res://tools/test_unrequited_no_accuse.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Burdens = preload("res://sim/burdens.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _setup(sd: int, broken: bool) -> Dictionary:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	var w = g.w
	w.day = 3
	var goods: Array = w.living_good()
	var o = goods[0]
	var b = goods[1]
	for m in w.npcs:
		m.secret_mod = "" if m.secret_mod in ["marked", "unrequited", "ill_omened"] else m.secret_mod
		m.secret = {}
		m.silenced = false
	o.secret_mod = "unrequited"
	o.beloved = b.id
	o.burden_self_known = true
	Burdens.setup_unrequited(w)
	if broken:
		o.dialogue_memory["unrequited_spell_broken"] = true
	w.open_meeting()
	# The beloved is its top suspect, clearly; someone else is next.
	for m in w.living():
		if m != o:
			o.suspicion[m.id] = 0.2
	o.suspicion[b.id] = 0.9
	var nxt = goods[2]
	o.suspicion[nxt.id] = 0.7
	o.traits["confidence"] = 1.0
	return {"w": w, "o": o, "b": b, "nxt": nxt}

func _init() -> void:
	var held_beloved := 0
	var held_next := 0
	var broken_beloved := 0
	for sd in range(54800, 54840):
		var s: Dictionary = _setup(sd, false)
		var acc = MindMeeting._public_accusation(s.w, s.o)
		if acc != null:
			var tgt: String = str(acc.get("fact", {}).get("subject", [""])[0]) if acc.get("fact", {}).has("subject") else str(acc.get("target", ""))
			held_beloved += int(tgt == s.b.id)
			held_next += int(tgt == s.nxt.id)
		var s2: Dictionary = _setup(sd, true)
		var acc2 = MindMeeting._public_accusation(s2.w, s2.o)
		if acc2 != null:
			var tgt2: String = str(acc2.get("fact", {}).get("subject", [""])[0]) if acc2.get("fact", {}).has("subject") else str(acc2.get("target", ""))
			broken_beloved += int(tgt2 == s2.b.id)
	print("under the spell: beloved accused %d, next suspect %d; spell broken: beloved accused %d (40 deals)" % [held_beloved, held_next, broken_beloved])
	_check(held_beloved == 0, "under the spell, it never accuses its beloved")
	_check(held_next > 0, "it accuses its next suspect instead")
	_check(broken_beloved > 0, "once the spell is broken, the beloved can be accused")
	print("Unrequited no-accuse: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
