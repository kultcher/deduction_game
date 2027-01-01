## A Burden given up before the town is remembered by everyone who hears it (Michael, Dec 27; playtest 76676: Howell gave up their love for Greta at
## the meeting, everyone trusted them less, and nobody kept the confession, so it didn't explain Howell's night out until the player's case carried it).
## So is every other Burden said in the meeting's speaking round, and an Ill-Omened nominee's warning, honest or a bluff.
##   godot --headless --path . --script res://tools/test_burden_heard.gd
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Burdens = preload("res://sim/burdens.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const LiveEvidence = preload("res://workshop/live_evidence.gd")

var town = 0   # the seed of the town _init found
var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## The confession of `o` that `l` holds (evil: its good self), or {}.
func _held(l, o) -> Dictionary:
	var mind = l.shadow if l.is_evil() and l.shadow != null else l
	for k in mind.ledger:
		var card = mind.ledger[k].get("meta", {}).get("workshop_card", {})
		if card is Dictionary and str(card.get("kind", "")) == "secret" and str(card.get("content", {}).get("owner", "")) == o.id:
			return card
	return {}

func _saw(l, o, night: int) -> bool:
	return l.beliefs.any(func(b): return str(b.get("kind", "")) == "saw" and not b.get("fake", false) and str(b.get("who", "")) == o.id and int(b.get("day", -1)) == night and int(b.get("phase", -1)) == 3)

## A real Unrequited, alive, whom someone good saw out on a night before the meeting. The setup only: their love lives on another block, so visiting
## explains being out, and the witness holds nothing told against them, since a confession that answers a reading or a sighting is weighed more
## harshly (burdens.md, section 13; Lantern, Dec 28).
func _pick(g) -> Dictionary:
	var w = g.w
	for o in w.living_good():
		if o.secret_mod != "unrequited" or o.silenced or o.dialogue_memory.get("unrequited_spell_broken", false) or not w.by_id[o.beloved].alive or w.by_id[o.beloved].home_block == o.home_block:
			continue
		for night in range(0, w.day):
			if FixtureSeeds.was_out(w, o, night):
				for l in w.living_good():
					if l != o and l.id != o.beloved and _saw(l, o, night) and _named(l, o) == 0:
						return {"ok": true, "o": o, "l": l, "night": night}
	return {}

## How many readings that name `o`, and night sightings of them, the listener holds from anyone else.
func _named(l, o) -> int:
	return FixtureSeeds.held_cards(l, func(c):
		if str(c.get("source", "")) == o.id or str(c.get("kind", "")) in ["secret", "claim"]:
			return false
		if str(c.get("kind", "")) == "sighting":
			return str(c.get("observed_at", {}).get("phase", "")) == "night" and o.id in c.get("subjects", [])
		var x: Dictionary = c.get("content", {})
		return o.id in load("res://sim/gifts.gd").subjects({"role": str(x.get("role", "")), "data": x.get("data", {}) if x.get("data") is Dictionary else {}})).size()

## A dealt town whose Burden is `kind`, known to its holder.
func _dealt(kind: String) -> Dictionary:
	return FixtureSeeds.search_deal(func(g): return {"ok": true} if g.w.living_good().any(func(n): return Burdens.holds_known(n, kind)) else {}, 10)

func _holders(w, n) -> int:
	return w.living().filter(func(m): return m != n and not _held(m, n).is_empty()).size()

## A love confessed for one night, then told in general: the second says more, so both are kept (Lantern's review, Dec 28).
func _nights() -> void:
	var f: Dictionary = _dealt("unrequited")
	check(not f.is_empty(), "a town with an Unrequited")
	if f.is_empty():
		return
	var w = f.g.w
	var o = w.living_good().filter(func(n): return Burdens.holds_known(n, "unrequited"))[0]
	var l = w.living_good().filter(func(n): return n != o)[0]
	w.begin_meeting()
	# Confessions are dated by when they're told, so a card for one night alone is made by hand here, as the judge would read one.
	var general: Dictionary = Burdens.with_errand(w, o, {"kind": "secret", "subject": [o.id], "owner": o.id, "source": o.id, "public": true})
	var one_night: Dictionary = general.merged({"observed_at": {"day": 0, "phase": 3}, "text": "for one night"}, true)
	Burdens.town_keeps(w, o, one_night)
	Burdens.town_keeps(w, o, one_night)
	check(_count(l, o) == 1, "a love confessed for one night is kept once (%d)" % _count(l, o))
	Burdens.town_keeps(w, o, general)
	Burdens.town_keeps(w, o, general)
	check(_count(l, o) == 2, "told in general after that, it's kept as well, once (%d)" % _count(l, o))
	var other: Dictionary = general.merged({"beloved": w.living().filter(func(m): return m != o and m.id != o.beloved)[0].id, "text": "for someone else"}, true)
	Burdens.town_keeps(w, o, other)
	check(_count(l, o) == 3, "and naming someone else is news again (%d)" % _count(l, o))
	# Someone who missed it hears it without the rest hearing it twice. Emptied by hand: everyone alive hears what's told the town, so play
	# hasn't been seen to do this.
	var late = w.living_good().filter(func(n): return n != o and n != l)[0]
	late.ledger.clear()
	Burdens.town_keeps(w, o, general)
	check(_count(late, o) == 1 and _count(l, o) == 3, "whoever hadn't heard it is told, and only them (%d, %d)" % [_count(late, o), _count(l, o)])

## A love told in the speaking round, then given again as the reason they were out when they're nominated; and the other way round. The confession in
## the defence is drawn by hand, and so is the night they're accused of. One confession, counted once (Lantern, Dec 30; seed 300009).
func _love_in_defence(told_first: bool) -> void:
	var f: Dictionary = FixtureSeeds.search(2, _pick, 10, town, 1)   # the town _init found, dealt afresh
	check(not f.is_empty(), "a town with an Unrequited seen out (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var o = f.o
	var l = f.l
	for n in w.living():   # set by hand: nobody has heard of it yet
		var mind = n.shadow if n.is_evil() and n.shadow != null else n
		for k in mind.ledger.keys():
			var card = mind.ledger[k].get("meta", {}).get("workshop_card", {})
			if card is Dictionary and str(card.get("kind", "")) == "secret" and str(card.get("source", "")) == o.id:
				mind.ledger.erase(k)
	var love: Dictionary = Burdens.with_errand(w, o, {"kind": "secret", "subject": [o.id], "owner": o.id, "source": o.id, "public": true})
	if told_first:
		Burdens.town_keeps(w, o, love)
	var block: String = str(o.history[w.time_key(f.night, 3)]).trim_prefix("night:")
	w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, draw, _n): return 0.0 if topic == "defence_confess" else draw
	o.claim_public = false
	w.open_nomination(l.id, o.id)
	var seen: Dictionary = {"kind": "sighting", "subject": [o.id], "source": l.id, "day": f.night, "phase": 3, "block": block, "how": "street", "text": "%s was out" % o.name}
	var ans: Dictionary = Mind.defend_self(w, o, l.id, [seen])
	if not told_first:
		Burdens.town_keeps(w, o, love)
	var held: Dictionary = _held(l, o)
	check("secret" in ans.moves and _count(l, o) == 1, "a love %s is kept once (%s, %d)" % ["told the town and then given in a defence" if told_first else "given in a defence and then told the town", ans.moves, _count(l, o)])
	check(str(held.get("content", {}).get("beloved", "")) == str(o.beloved), "and names whom they love")

func _others() -> void:
	_nights()
	_love_in_defence(true)
	_love_in_defence(false)
	# Marked: the real holder answers evil's bluff in the speaking round, and both are remembered.
	var f: Dictionary = _dealt("marked")
	check(not f.is_empty(), "a town with someone Marked")
	if not f.is_empty():
		var w = f.g.w
		var o = w.living_good().filter(func(n): return Burdens.holds_known(n, "marked"))[0]
		o.silenced = false
		o.silence_pending = -1
		# Set by hand: evil's bluff, made in private so that nobody else has heard it. Only the answer is tested.
		var e = w.evil_team()[0]
		Burdens.claim(w, e, "marked", true, "test bluff")
		w.begin_meeting()
		check(o.id in Burdens.public_claimants(w, "marked"), "the real one says it's them (%s)" % o.id)
		check(_holders(w, o) == w.living().size() - 1, "and everyone there remembers it (%d of %d)" % [_holders(w, o), w.living().size() - 1])
		# Named by a reading later that day, they answer with it again in their defence: still the one claim. The reading is set by hand, a Seer's yes.
		var seer = w.living_good().filter(func(n): return n != o)[0]
		var other = w.living_good().filter(func(n): return n != o and n != seer)[0]
		var rd := {"day": 0, "role": "seer", "data": {"pair": [o.id, other.id], "yes": true}, "fake": false, "true": true, "shared": true, "text": "one of them is evil"}
		seer.info_log.append(rd)
		w.open_nomination(seer.id, o.id)
		var ans: Dictionary = Mind.defend_self(w, o, seer.id, [Mind.info_fact(w, seer, rd)])
		check("marked" in ans.moves and _count(other, o) == 1, "answered with it again in a defence, it's kept once (%s, %d)" % [ans.moves, _count(other, o)])
	# Ill-Omened: a nominee's warning, honest and then as evil's bluff.
	f = _dealt("ill_omened")
	check(not f.is_empty(), "a town with someone Ill-Omened")
	if not f.is_empty():
		var w = f.g.w
		var o = w.living_good().filter(func(n): return Burdens.holds_known(n, "ill_omened"))[0]
		var by = w.living_good().filter(func(n): return n != o)[0]
		o.silenced = false
		w.begin_meeting()
		w.open_nomination(by.id, o.id)
		Mind.defend_self(w, o, by.id, [])
		check(_holders(w, o) == w.living().size() - 1, "up for hanging, they warn the town and everyone remembers it (%d of %d)" % [_holders(w, o), w.living().size() - 1])
		# Warned again another day, it's the same claim: it counts once.
		# They must warn the town at every nomination: said again another day, it's the same claim, not one more against them.
		var kept := _count(by, o)
		w.day += 1
		w.open_nomination(by.id, o.id)
		check("ill_omened" in Mind.defend_self(w, o, by.id, []).moves and kept == 1 and _count(by, o) == 1, "warned again another day, it's kept once (%d, then %d)" % [kept, _count(by, o)])

## How many tellings of their Burden by `o` the listener `l` keeps.
func _count(l, o) -> int:
	return FixtureSeeds.held_cards(l, func(c): return str(c.get("kind", "")) == "secret" and str(c.get("source", "")) == o.id).size()

func _init() -> void:
	var f: Dictionary = FixtureSeeds.search(2, _pick, 10, FixtureSeeds.SEEDS_FROM, 60, null, func(g):
		return g.w.living_good().any(func(n): return n.secret_mod == "unrequited" and str(n.beloved) != "" and g.w.by_id[n.beloved].home_block != n.home_block))
	check(not f.is_empty(), "a town where someone saw the Unrequited out at night")
	if f.is_empty():
		quit(1)
		return
	var w = f.g.w
	var o = f.o
	var l = f.l
	town = f.seed
	print("seed %d: %s, seen by %s on night %d" % [f.seed, o.id, l.id, f.night])
	check(w.living().all(func(m): return m == o or _held(m, o).is_empty()), "nobody holds the confession before it's made")
	Mind.refresh_beliefs(w, l, "before")
	var before: float = float(l.suspicion[o.id])
	# Set by hand: how sure they are of the one they love, so that the spell breaks now. How it comes to that isn't what's tested.
	o.suspicion[o.beloved] = Tuning.Meeting.ACCUSE_SUSPICION_PIVOT + 0.01
	var told: Dictionary = Burdens.spell_breaks(w, o)
	check(not told.is_empty(), "the spell breaks")
	var minds: Array = w.living().filter(func(m): return m != o)
	check(minds.all(func(m): return not _held(m, o).is_empty()), "everyone there holds the confession, evil's good selves too")
	var card: Dictionary = _held(l, o)
	check(str(card.get("content", {}).get("beloved", "")) == o.beloved and bool(card.get("content", {}).get("spell_broken", false)), "with whom they loved, and that it's over")
	Mind.refresh_beliefs(w, l, "after")
	var after: float = float(l.suspicion[o.id])
	check(after < before, "whoever saw them out suspects them less for it (%.2f, then %.2f)" % [before, after])
	# The player's board gets the same card, so a case that carries it isn't news to them.
	load("res://game/game_board.gd")._facts(f.g, [told.fact])
	check(LiveEvidence.normalize_card(f.g.board[-1]).id == card.get("id", ""), "and it's the same card as on the player's board")
	_others()
	print("test_burden_heard: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
