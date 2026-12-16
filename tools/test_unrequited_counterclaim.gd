## The real Unrequited counter-claims when someone else claims its burden (Michael, Nov 28, after
## #611 let evil bluff the Unrequited even when it's already claimed). At its meeting turn it comes
## out before the town with its own love, naming whom it loves, and pays the reveal's usual trust
## cost. Once only; not while silenced; not with no rival.
##   godot --headless --path . --script res://tools/test_unrequited_counterclaim.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Burdens = preload("res://sim/burdens.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

## A deal with one known Unrequited holder `o` loving `b`, and an evil NPC `e`.
func _setup(sd: int) -> Dictionary:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	var w = g.w
	var goods: Array = w.living_good()
	var o = goods[0]
	var b = goods[1]
	for m in w.npcs:
		m.secret_mod = "" if m.secret_mod in ["marked", "unrequited", "ill_omened"] else m.secret_mod
		m.secret = {}
		m.silenced = false
		m.silence_pending = -1  # no Breathstealer silence waiting at the meeting: these turns speak
	o.secret_mod = "unrequited"
	o.beloved = b.id
	o.burden_self_known = true
	Burdens.setup_unrequited(w)
	var e = w.evil_team()[0]
	return {"g": g, "w": w, "o": o, "b": b, "e": e}

func _init() -> void:
	var s: Dictionary = _setup(54875)
	var w = s.w
	var o = s.o
	_check(Burdens.counterclaim(w, o).is_empty(), "with no one else claiming it, no counter-claim")
	# Evil claims the Unrequited before the town, naming some other beloved.
	var other = w.living_good().filter(func(m): return m != o and m != s.b)[0]
	Burdens.claim(w, s.e, "unrequited", true, "test bluff", "town", {"beloved": other.id})
	var listener = w.living().filter(func(m): return m != o and m != s.e)[0]
	var before: float = float(listener.npc_trust.get(o.id, 0.5))
	o.silenced = true
	_check(Burdens.counterclaim(w, o).is_empty(), "silenced, it can't counter-claim")
	o.silenced = false
	var res: Dictionary = Burdens.counterclaim(w, o)
	var text: String = str(res.get("line", {}).get("text", ""))
	_check(not res.is_empty() and s.e.name in text and s.b.name in text, "it counter-claims, naming the rival and its own beloved (%s)" % text)
	var fact: Dictionary = res.get("fact", {})
	_check(str(fact.get("secret_kind", "")) == "unrequited" and str(fact.get("beloved", "")) == s.b.id and bool(fact.get("public", false)), "its card is a public Unrequited claim for its own beloved")
	_check(o.id in Burdens.public_claimants(w, "unrequited") and o.secret_known, "it's now a public claimant, its secret out")
	_check(float(listener.npc_trust.get(o.id, 0.5)) < before, "the town trusts it less for the hidden love (the reveal's usual cost)")
	_check(Burdens.counterclaim(w, o).is_empty(), "once only")

	# At the meeting: the real holder's turn carries the counter-claim.
	var s2: Dictionary = _setup(54875)
	var w2 = s2.w
	var other2 = w2.living_good().filter(func(m): return m != s2.o and m != s2.b)[0]
	Burdens.claim(w2, s2.e, "unrequited", true, "test bluff", "town", {"beloved": other2.id})
	var turns: Array = w2.begin_meeting()
	var said: bool = turns.any(func(t): return str(t.get("who", "")) == s2.o.id and t.get("lines", []).any(func(l): return "unrequited love is mine" in str(l.get("statement", ""))))
	_check(said, "at the meeting, its turn carries the counter-claim")
	# Suspicion of the beloved past the pivot: on the counter-claim's turn, the spell breaks too
	# (Codex on #644).
	var s3: Dictionary = _setup(54875)
	var w3 = s3.w
	var other3 = w3.living_good().filter(func(m): return m != s3.o and m != s3.b)[0]
	Burdens.claim(w3, s3.e, "unrequited", true, "test bluff", "town", {"beloved": other3.id})
	s3.o.suspicion[s3.b.id] = 0.95
	var turns3: Array = w3.begin_meeting()
	var t3: Array = turns3.filter(func(t): return str(t.get("who", "")) == s3.o.id)
	var both: bool = not t3.is_empty() and t3[0].get("lines", []).any(func(l): return "unrequited love is mine" in str(l.get("statement", "")))
	_check(both and bool(s3.o.dialogue_memory.get("unrequited_spell_broken", false)), "on the counter-claim's turn, suspicion past the pivot still breaks the spell")
	print("Unrequited counter-claim: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
