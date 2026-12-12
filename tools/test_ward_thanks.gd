## A ward is announced, not shown (Michael, Nov 29; sim/ward_thanks.gd):
##   - at the next meeting, the warded NPC thanks the Demonologist, then "the Demon didn't come"
##     or "the Demon came for me", good and evil alike, honestly;
##   - trust (option (a)): a quiet night, the warded one WARD_SIGIL_BONUS; a stopped attack,
##     everyone WARD_SIGIL_BONUS and the warded one WARD_SIGIL_TARGET_BONUS more; once;
##   - a stopped attack posts `ward_announced` {night}; a quiet night posts nothing;
##   - silenced, it says nothing (the trust still applies); the card then can't be shown again.
##   godot --headless --path . --script res://tools/test_ward_thanks.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const WardThanks = preload("res://sim/ward_thanks.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _game():
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(4242, 10)
	g.w.day = 2
	return g

func _said(r: Dictionary) -> String:
	return " ".join(PackedStringArray(r.get("lines", []).map(func(l): return str(l.get("statement", l.get("text", ""))))))

func _events(w, kind: String) -> Array:
	return w.public_log.filter(func(e): return str(e.get("kind", "")) == kind)

func _init() -> void:
	_quiet_night()
	_someone_else_taken()
	_stopped_attack()
	_evil_and_silenced()
	_card_shown_once()
	_no_double_reward()
	_warden_reweighs()
	print("Ward thanks: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Playtest 73881 (Michael, Dec 9): the ward can't read as having stopped a kill it had no part in.
func _someone_else_taken() -> void:
	var g = _game()
	var w = g.w
	var goods: Array = w.living_good()
	var n = goods[0]
	var victim = goods[1]
	w.ward_nights[1] = n.id
	w.day = 1
	victim.alive = false
	victim.death_cause = "demon"
	w.public_event("demon_death", [victim.id], "town")
	w.day = 2
	var r: Dictionary = WardThanks.announce(w)
	var s: String = _said(r)
	_check(victim.name in s and not r.attacked, "the warded one names who the Demon took instead: %s" % s)
	_check("{name}" not in s and r.lines.size() == 2, "as one line after the thanks")

func _quiet_night() -> void:
	var g = _game()
	var w = g.w
	var n = w.living_good()[0]
	var other = w.living_good()[1]
	w.ward_nights[1] = n.id
	var t0: float = n.trust
	var o0: float = other.trust
	var r: Dictionary = WardThanks.announce(w)
	var s: String = _said(r)
	_check(s.contains("thank the Demonologist") and s.contains("didn't come for me") and not r["attacked"], "a quiet night: thanks, then 'the Demon didn't come for me' (%s)" % s)
	_check(is_equal_approx(n.trust, minf(1.0, t0 + Tuning.Trust.WARD_SIGIL_BONUS)) and is_equal_approx(other.trust, o0), "the warded one trusts the Demonologist a little more; no one else changes")
	_check(_events(w, "ward_announced").is_empty(), "a quiet night posts no ward_announced event")
	_check(WardThanks.announce(w).is_empty(), "announced once only")

func _stopped_attack() -> void:
	var g = _game()
	var w = g.w
	var n = w.living_good()[0]
	var other = w.living_good()[1]
	w.ward_nights[1] = n.id
	w.ward_saves.append({"target": n.id, "night": 1})
	var t0: float = n.trust
	var o0: float = other.trust
	w.evil_plan["scapegoat"] = n.id
	var r: Dictionary = WardThanks.announce(w)
	_check(str(w.evil_plan["scapegoat"]) not in ["", n.id], "evil gives up a scapegoat the Demon is known to have come for (Michael, Dec 10)")
	var s: String = _said(r)
	_check(r["attacked"] and s.contains("the Demon came for me"), "a stopped attack: 'the Demon came for me, and I'd be dead without it' (%s)" % s)
	_check(is_equal_approx(other.trust, minf(1.0, o0 + Tuning.Trust.WARD_SIGIL_BONUS)) and is_equal_approx(n.trust, minf(1.0, t0 + Tuning.Trust.WARD_SIGIL_BONUS + Tuning.Trust.WARD_SIGIL_TARGET_BONUS)),
		"everyone trusts the Demonologist more, the saved one most")
	var ev: Array = _events(w, "ward_announced")
	_check(ev.size() == 1 and n.id in ev[0].get("subjects", []) and int(ev[0].get("data", {}).get("night", -1)) == 1, "it posts ward_announced for the saved one, with the night")

func _evil_and_silenced() -> void:
	var g = _game()
	var w = g.w
	var ev: Array = w.living().filter(func(x): return x.is_evil())
	if ev.is_empty():
		_check(false, "the deal has an evil NPC")
		return
	var m = ev[0]
	w.ward_nights[1] = m.id
	var r: Dictionary = WardThanks.announce(w)
	_check(_said(r).contains("thank the Demonologist") and _said(r).contains("didn't come"), "a warded evil NPC thanks the Demonologist too, the same way (%s)" % _said(r))
	var g2 = _game()
	var w2 = g2.w
	var n = w2.living_good()[0]
	n.silenced = true
	w2.ward_nights[1] = n.id
	w2.ward_saves.append({"target": n.id, "night": 1})
	var t0: float = n.trust
	var r2: Dictionary = WardThanks.announce(w2)
	_check(r2["lines"].is_empty() and n.trust > t0 and _events(w2, "ward_announced").is_empty(), "silenced: says nothing and posts nothing, but the trust still applies")

func _card_shown_once() -> void:
	var g = _game()
	var w = g.w
	var n = w.living_good()[0]
	w.ward_nights[1] = n.id
	w.ward_saves.append({"target": n.id, "night": 1})
	GameBoard._facts(g, [{"kind": "scorched_sigil", "source": "evidence", "subject": [n.id], "target": n.id, "loc": "home_" + n.id, "block": n.home_block, "night": 1, "day": 1, "phase": C.NIGHT, "private": true,
		"text": "You alone found a scorched sigil on %s's door." % n.name}])
	var card: Dictionary = g.board[-1]
	GameMeeting._ward_thanks(g)
	_check(g.shown_protection.has(int(card.n)) and not card.get("private", true), "the sigil is known to the town after the thanks, and can't be shown again")

## Shown the scorched sigil earlier that day, a listener had its trust then: not again (Codex on #639).
func _no_double_reward() -> void:
	var g = _game()
	var w = g.w
	var n = w.living_good()[0]
	var shown = w.living_good()[1]
	w.ward_nights[1] = n.id
	w.ward_saves.append({"target": n.id, "night": 1})
	var s0: float = shown.trust
	WardThanks.announce(w, [shown.id])
	_check(is_equal_approx(shown.trust, s0), "a listener already shown the sigil isn't rewarded twice")

## A Warden that took a quiet night as its own save hears the ward announced: it credits itself
## less, as when the ward card was shown (Codex on #639).
func _warden_reweighs() -> void:
	var g = _game()
	var w = g.w
	var goods: Array = w.living_good()
	var warden = goods[0]
	var n = goods[1]
	var prot = goods[2]
	warden.warden_saves["1"] = {"target": prot.id, "belief": 1.0}
	w.ward_nights[1] = n.id
	WardThanks.announce(w)
	var after: float = float(warden.warden_saves.get("1", {}).get("belief", 0.0))
	_check(after < 1.0, "a Warden's credit for that night is reweighed once the ward is announced (%.2f)" % after)

