## Playtest 90470 (Coroner, Nov 30): an evil burden claim's lie log names the burden it
## claimed, not always "the mark"; a reply carrying no account yet never takes the
## "doubted" opener.
##   godot --headless --path . --script res://tools/test_playtest_90470.gd
extends SceneTree
const Game = preload("res://game/game.gd")
const Burdens = preload("res://sim/burdens.gd")
const Mind = preload("res://sim/mind.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(54875, 10)
	var w = g.w
	var ev = w.npcs.filter(func(m): return m.is_evil())[0]
	for kind in ["unrequited", "marked"]:
		var before: int = w.dlog.entries.size()
		Burdens.claim(w, ev, kind, false, "a night abroad", "player")
		var lies: Array = w.dlog.entries.slice(before).filter(func(e): return e["type"] == "think" and e["data"].get("topic", "") == "lie")
		_check(lies.size() == 1 and str(lies[0]["data"].get("burden", "")) == kind and ("Claims to be " + load("res://sim/content.gd").secret_name(kind)) in str(lies[0]["reason"]),
			"the %s lie names what it claimed (%s)" % [kind, str(lies[0]["reason"]) if lies.size() else "none"])
	# A first refusal carries no_doubted: _challenged leaves it as it was.
	var line: Dictionary = {"speaker": ev.id, "text": "I won't say.", "statement": "I won't say.", "no_doubted": true}
	var out: Dictionary = Mind._challenged(ev, {"lines": [line]}, {"kind": "vigil", "source": "player"})
	_check(out["lines"][0]["text"] == "I won't say.", "a reply with no account yet keeps its own words")
	print("Playtest 90470: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
