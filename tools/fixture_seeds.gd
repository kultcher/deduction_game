## Finding real games for test fixtures, instead of naming one seed.
##
## A test that needs "a game where an evil planter's fake sighting of a good person reached
## them" used to name the seed where that happened (100034). Every change to play moved
## those games, and the fixtures broke (Nov 13, Nov 14, Nov 16). These helpers search a
## range of seeds for the scenario itself, so a test keeps testing the same thing however
## play changes. Each returns {} if no seed in the range has it; the caller fails loudly.
##
## Games are played passively (decline, wait, sleep, vote no) to the day-`day` meeting.
## Each game is played on the connections model, like play itself.
extends RefCounted

const Game = preload("res://game/game.gd")
const Evil = preload("res://sim/evil.gd")
const Social = preload("res://sim/social.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")

const SEEDS_FROM: int = 100000
const SEEDS_COUNT: int = 60


## A passive game at its day-`day` meeting, or null if it ended first. `case_script`, when given,
## is the script it's dealt from (a forced role, an experimental one).
## `dealt`, when given, looks at the town as dealt (`dealt.call(g)`): one it turns down isn't played, which is where a search's time goes.
static func play_to_meeting(seed_v: int, day: int, npcs: int = 7, case_script = null, dealt: Callable = Callable()):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, npcs, case_script)
	if dealt.is_valid() and not dealt.call(g):
		return null
	var guard := 0
	while g.state != "over" and guard < 600 and not (g.state == "meeting" and g.w.day >= day):
		guard += 1
		match g.state:
			"approach": g.command("decline")
			"day": g.command("wait")
			"meeting": g.command("done" if g.town_quiet else "wait")
			"talk": g.command("bye")
			"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			"night": g.command("sleep")
			_: break
	return g if g.state == "meeting" and g.w.day >= day else null


## The first seed whose game, at the day-`day` meeting, `pick.call(g)` finds the scenario
## in: {"seed", "g", ...what pick returned}, or {}. `case_script`, when given, is a Callable
## that makes the script each seed is dealt from (a fresh one per game).
## `dealt`: as in play_to_meeting. Like `pick`, it finds the setup, never the outcome under test.
static func search(day: int, pick: Callable, npcs: int = 7, from: int = SEEDS_FROM, count: int = SEEDS_COUNT, case_script = null, dealt: Callable = Callable()) -> Dictionary:
	var found: Dictionary = {}
	for seed_v in range(from, from + count):
		var g = play_to_meeting(seed_v, day, npcs, case_script.call() if case_script is Callable else case_script, dealt)
		if g == null:
			continue
		found = pick.call(g)
		if not found.is_empty():
			found["seed"] = seed_v
			found["g"] = g
			break
	return found


## The cards a mind holds (its ledger's workshop cards) that `keep` accepts.
static func held_cards(n, keep: Callable) -> Array:
	var out: Array = []
	for eid in n.ledger:
		var card = n.ledger[eid].get("meta", {}).get("workshop_card", {})
		if card is Dictionary and not card.is_empty() and keep.call(card):
			out.append(card)
	return out


## The readings a mind holds (its ledger's workshop receipts, by content) that `keep` accepts.
static func held_readings(n, keep: Callable) -> Array:
	var out: Array = []
	for eid in n.ledger:
		var receipts = n.ledger[eid].get("meta", {}).get("workshop_receipts", {})
		if not receipts is Dictionary:
			continue
		for k in receipts:
			var content = receipts[k].get("content", {}) if receipts[k] is Dictionary else {}
			if content is Dictionary and not content.is_empty() and keep.call(content):
				out.append(content)
	return out


static func _night_of(card: Dictionary) -> int:
	var at = card.get("observed_at", {})
	return int(at.get("day", -1)) if at is Dictionary and str(at.get("phase", "")) == "night" else int(card.get("night", -1))


## Where `n` really was on night `nd`: true if out.
static func was_out(w, n, nd: int) -> bool:
	return str(n.history.get(w.time_key(nd, 3), "home:")).begins_with("night:")


## An evil planter's fake sighting of a good person that the framed person holds:
## {"sighter", "subject", "bystander"} (bystander: another living good person who holds
## it too, or "" when need_bystander is false and there's none).
## `how`: only fake sightings told that way ("street": seen out in the street; "window":
## seen leaving home), or any. `bystander_doubt`: a bystander must hold the sighter at least
## this suspect, so it isn't one who already clears the sighter outright (it would believe
## the sighting, rightly by its own lights).
## `subject_trust`: the subject must trust the sighter at least this much, so it hears the
## sighting nearly in full (an unshared sighting is weighed by the hearer's trust in its teller).
## How far framed_sighting searches: a frame away from home that a bystander weighs against
## the subject's own home alibi is rarer than the other cases (Nov 20), so 5× the usual (Dec 12:
## after #913 the first planter street frame told in full sat at 100183, and under Michael's Dec 12
## bluff rule at 100257; a street sighting waits on a walking claim).
const FRAMED_SEEDS: int = 5 * SEEDS_COUNT

## `l`'s trust in `s` as a lie's hearing weight reads it (Social._deliver): never below the
## first caught-lying drop's "from" less the old flat loss, else as it stands.
static func _trust_before_lie(w, l, s) -> float:
	var now: float = float(l.npc_trust.get(s.id, 0.5))
	for e in w.dlog.entries:
		if e.get("type", "") == "npc_trust" and e.get("actor", "") == l.id and e.get("target", "") == s.id and e.get("data", {}).get("why", "") == "caught_lying":
			return maxf(now, float(e["data"].get("from", 0.5)) - preload("res://sim/tuning.gd").Social.TRUST_ACCUSED_ME)
	return now


static func framed_sighting(day: int, need_bystander: bool = false, how: String = "", bystander_doubt: float = 0.0, from: int = SEEDS_FROM, subject_trust: float = 0.0, bystander_alibi: bool = true) -> Dictionary:
	return search(day, func(g):
		var w = g.w
		for key in w.evil_plan.get("fake_sightings", {}):
			var fs = w.evil_plan.fake_sightings[key]
			if not fs is Dictionary:
				continue
			var sighter = w.by_id.get(str(key).split(":")[0])
			var subject = w.by_id.get(str(fs.get("who", "")))
			if sighter == null or subject == null or not sighter.alive or not sighter.is_evil() or not subject.alive or subject.is_evil():
				continue
			if was_out(w, subject, int(fs.get("day", -1))) or (how != "" and str(fs.get("how", "")) != how):
				continue
			# Its trust in the sighter when it heard the sighting: being lied to cuts it after
			# (Social.caught_lying, #760), which says nothing of how fully it was heard.
			if _trust_before_lie(w, subject, sighter) < subject_trust:
				continue
			var about = func(c): return str(c.get("kind", "")) == "sighting" and str(c.get("source", "")) == sighter.id and subject.id in c.get("subjects", [c.get("subject", "")]) and not c.has("relay_source")
			# A real frame puts them away from home: a sighting on their own block ("seen
			# leaving home") barely clashes with having stayed in (seed 100009 under #327).
			if held_cards(subject, about).is_empty() or held_cards(subject, about).all(func(c): return str(c.get("block", c.get("content", {}).get("block", ""))) == str(subject.home_block)):
				continue
			# A bystander must also hold the subject's own "I was home" for that night, so the
			# sighter contest has the subject's account to weigh the sighting against (Lantern,
			# Nov 20). With `bystander_alibi` false the caller hands it to them instead: a frame
			# away from home that gossip has also brought the alibi to is rare (none in 60 seeds
			# after the drop removal, Nov 20).
			var night: int = int(fs.get("day", -1))
			var home_alibi = func(c):
				var ct: Dictionary = c.get("content", {}) if c.get("content") is Dictionary else {}
				var at = c.get("observed_at", ct.get("observed_at", {}))
				return str(c.get("kind", "")) == "alibi" and str(c.get("source", ct.get("source", ""))) == subject.id \
					and bool(c.get("home", ct.get("home", false))) and at is Dictionary and int(at.get("day", -1)) == night
			var bystander: String = ""
			for m in w.living_good():
				if m != subject and not held_cards(m, about).is_empty() and (not bystander_alibi or not held_cards(m, home_alibi).is_empty()) and float(m.suspicion.get(sighter.id, 0.0)) >= bystander_doubt:
					bystander = m.id
					break
			if need_bystander and bystander == "":
				continue
			return {"sighter": sighter.id, "subject": subject.id, "bystander": bystander, "night": night}
		return {}, 7, from, SEEDS_FROM + FRAMED_SEEDS - from)


## An evil member's made-up window sighting of a good person who was home, told to the town at
## the day-`day` meeting of a real deal: {"seed", "g", "sighter", "subject", "night"}, or {}.
## The sighter's claim lets it be home at its window on the first night, on a block other than
## the subject's; the subject was home that night and trusted it enough to hear it nearly in full.
## It's the planter's window frame (Evil.plan_daily_frame), the meeting's volunteered sighting
## and its public delivery (Social.deliver_public_sighting), as the game does them. Only who it
## names is chosen here, the subject who suspects the sighter least: under two frames the plant
## goes to the Demon frame, often someone really out that night, and on #955 framed_sighting found
## one such case in 600 seeds (Lantern, Dec 12).
## `no_changeling`: only a deal with no Changeling dealt, and the script is then made to say so.
## A Changeling the town only fears may have worn the subject's face, which leaves the sighter
## honest and takes most of what the lie costs it (on #955, seeds 100000-100030: +0.3 to +1.2
## log-odds with it on the script, +3 to +6 off it). The game deals no script without one: that
## part is an injection, as test_poison_self_doubt takes an undealt Poisoner off the script.
static func told_frame(day: int, from: int = SEEDS_FROM, no_changeling: bool = false) -> Dictionary:
	var f: Dictionary = search(day, func(g):
		var w = g.w
		var nd: int = 1
		if nd < Evil.first_walk_night(w) or (no_changeling and w.npcs.any(func(p): return str(p.role) == "changeling")):
			return {}
		var best: Dictionary = {}
		var low: float = INF
		for m in w.evil_team():
			var bluff: String = str(w.evil_plan.get("bluffs", {}).get(m.id, ""))
			if not m.alive or m.silenced or Evil.bluff_forbids_window(bluff, nd) or Evil.bluff_forbids_window(str(m.claimed_role), nd) or "monitor" in [bluff, str(m.claimed_role)]:
				continue
			# One story per night: a member with a made-up sighting or watch report for that night
			# already has its account of it.
			if w.evil_plan.get("fake_sightings", {}).get("%s:%d" % [m.id, nd]) is Dictionary or not Evil._own_fake_reading(m, nd, "nightwatch").is_empty():
				continue
			for t in w.living_good():
				if t == m or was_out(w, t, nd) or str(t.home_block) == str(m.home_block) or float(t.npc_trust.get(m.id, 0.5)) < 0.5:
					continue
				var sus: float = float(t.suspicion.get(m.id, 0.0))
				if sus < low:
					low = sus
					best = {"sighter": m.id, "subject": t.id, "night": nd}
		return best, 7, from, SEEDS_COUNT)
	if f.is_empty():
		return f
	var w = f.g.w
	var m = w.by_id[f.sighter]
	var sb: Dictionary = {"kind": "saw", "who": f.subject, "loc": "", "block": str(m.home_block), "day": int(f.night), "phase": C.NIGHT, "how": "window", "detail": "street"}
	w.evil_plan["fake_sightings"]["%s:%d" % [m.id, int(f.night)]] = sb.duplicate(true)
	var rep: Dictionary = Mind.sighting_report(w, m, sb, int(f.night))
	m.told_to["town|sighting:%s:%s:%d:%d:%s" % [m.id, f.subject, int(f.night), C.NIGHT, str(sb.block)]] = true
	Social.deliver_public_sighting(w, m, rep.fact)
	if no_changeling:
		w.case_script.minions = w.case_script.minions.filter(func(r): return r != "changeling")
	return f


## A good person's honest sighting of a real Sleepwalker, out on a night they believe they
## spent at home, that the Sleepwalker holds: {"sighter", "subject"}.
## A rare case (a Sleepwalker must be dealt and seen), so it searches further than the rest.
static func sleepwalker_sighting(day: int, count: int = 3 * SEEDS_COUNT) -> Dictionary:
	return search(day, func(g):
		var w = g.w
		for s in w.living_good():
			if str(s.secret_mod) != "sleepwalker":
				continue
			for c in held_cards(s, func(c): return str(c.get("kind", "")) == "sighting" and s.id in c.get("subjects", [c.get("subject", "")]) and not c.has("relay_source")):
				var sighter = w.by_id.get(str(c.get("source", "")))
				if sighter != null and sighter.alive and not sighter.is_evil() and was_out(w, s, _night_of(c)):
					return {"sighter": sighter.id, "subject": s.id}
		return {}, 7, SEEDS_FROM, count)


## A Medium's relayed sighting held by a living good listener, from a relayer that
## `relayer_ok` accepts: {"listener", "teller"}. `about_listener`: the relayed sighting names
## the listener, out on a night they were home (an invented relay of them), with nothing else held that shares its weight: no Burden claimed, and no
## other card that has them out that night (Lantern, Dec 28).
static func relay(day: int, relayer_ok: Callable, about_listener: bool = false, from: int = SEEDS_FROM) -> Dictionary:
	return search(day, func(g):
		var w = g.w
		for l in w.living_good():
			var relays: Array = held_readings(l, func(c): return str(c.get("role", "")) == "medium" and c.get("data", {}) is Dictionary and str(c.data.get("item", {}).get("type", "")) == "sighting")
			for c in relays:
				var teller = w.by_id.get(str(c.get("source", "")))
				if teller == null or teller == l or not teller.alive or not relayer_ok.call(teller):
					continue
				var item: Dictionary = c.data.item
				if about_listener and not (str(item.get("who", "")) == l.id and not was_out(w, l, int(item.get("night", -1)))):
					continue
				# Seen on their own street fits being home (Nov 17), so such a relay contradicts
				# nothing the listener knows: an evil Medium's harmless one is exactly that
				# (Evil._fake_medium_item). Only a relay placing them away from home is the case.
				if about_listener and str(item.get("block", "")) == l.home_block:
					continue
				if about_listener and not held_cards(l, func(x): return str(x.get("kind", "")) == "secret" or _has_out(x, l.id, int(item.get("night", -1)))).is_empty():
					continue
				return {"listener": l.id, "teller": teller.id}
		return {}, 7, from)


## An evil Medium bluffer's invented relay of a good person who was home, told at the day-3 meeting of a real deal: {"seed", "g",
## "listener", "teller", "dead"}, or {}. The Demon killed a good soul on night 1; an evil member nobody has heard claim another gift
## says that soul saw the listener out on their street that night, as Evil._fake_medium_item frames someone. The Medium is on the
## script, undealt and unclaimed. That the evil member picks the Medium, and whom it names, is chosen here (an injection): searched for as
## it happened, `relay` stopped finding the case in 60 seeds once the Demon chose some victims differently (the Clerk's pair, Dec 29).
## The listener was home, lives on another street, and holds nothing else that shares the relay's weight, as `relay` asks.
static func told_relay(from: int = SEEDS_FROM) -> Dictionary:
	var f: Dictionary = search(3, func(g):
		var w = g.w
		if not "medium" in w.case_script.town or w.npcs.any(func(p): return "medium" in [str(p.role), str(p.claimed_role)]):
			return {}
		for dd in w.npcs:
			if dd.alive or dd.is_evil() or str(dd.death_cause) != "demon" or int(dd.death_day) != 1:
				continue
			for m in w.evil_team():
				if not m.alive or m.silenced or str(m.claimed_role) != "":
					continue
				for l in w.living_good():
					if was_out(w, l, 1) or str(l.home_block) == str(dd.home_block) or float(l.npc_trust.get(m.id, 0.5)) < 0.5 \
							or not held_cards(l, func(x): return str(x.get("kind", "")) == "secret" or _has_out(x, l.id, 1)).is_empty():
						continue
					return {"listener": l.id, "teller": m.id, "dead": dd.id}
		return {}, 7, from, SEEDS_FROM + SEEDS_COUNT - from)
	if f.is_empty():
		return f
	var w = f.g.w
	var m = w.by_id[f.teller]
	var dead = w.by_id[f.dead]
	var entry: Dictionary = {"day": 2, "phase": 3, "role": "medium", "shared": true, "true": false,
		"data": {"dead": dead.id, "item": {"type": "sighting", "who": f.listener, "block": str(dead.home_block), "night": 1, "lie": true}},
		"text": "at %s's hearth, they told me they saw %s out on their street the night they died" % [dead.name, w.by_id[f.listener].name]}
	inject_claim(m, "medium")
	m.info_log.append(entry)
	for l in w.living():
		if l != m:
			Mind.apply_info(w, l, m, entry, 1.0)
	return f


## Whether a held card has `id` out on `night`: a sighting of them, or a watch's report naming them.
static func _has_out(c: Dictionary, id: String, night: int) -> bool:
	if int(c.get("observed_at", {}).get("day", -1)) != night:
		return false
	if str(c.get("kind", "")) == "sighting":
		return str(c.get("observed_at", {}).get("phase", "")) == "night" and id in c.get("subjects", [])
	return id in load("res://sim/gifts.gd").seen_out({"role": str(c.get("content", {}).get("role", "")), "data": c.get("content", {}).get("data", {})})


## Counterfactual only. This copy retains the original ID and must never enter a listener ledger.
static func recast_firsthand(c: Dictionary, teller_id: String) -> void:
	if str(c.get("kind", "")) != "sighting":
		return
	c.erase("relay_source")
	c.erase("relay_role")
	c.erase("relay_observed_at")
	c["source"] = teller_id
	# The relayer's word about the sighting alone: a relay says nothing of where the relayer
	# was, so its own-word yardstick doesn't place it either (a sighting places its teller,
	# Nov 20; LiveActivity.teller_place_eligible).
	c["places_teller"] = false


## What a teller's Medium relays do to the listener's chance of the teller being evil, under
## connections: {"with", "without"}, the teller's chance with every held card, and with the
## cards the teller relayed left out. Both from one refresh's own inputs (the jury's
## weigher), so the difference is the relays' alone. {} if the listener has no plan.
## "firsthand": the teller's chance with the relayed *sightings* recast as the teller's own
## sightings (the same cards, told by them, no dead in between), so a relayed sighting can be
## held to what its relayer's own word would do. Relayed readings stay relayed there: recast,
## a dead Gravedigger's reading would make the teller the Gravedigger, a role clash no
## firsthand telling could create (Lantern, Nov 20, seed 100009). "readings_without": the
## teller's chance with only the relayed readings left out, so a relayed reading is held to
## "doesn't clear its relayer". "sightings" and "readings" count each kind relayed.
static func relay_effect(g, listener_id: String, teller_id: String) -> Dictionary:
	var is_relay = func(c): return str(c.get("relay_source", "")) == teller_id
	var recast := recast_firsthand.bind(teller_id)
	var eff: Dictionary = cards_effect(g, listener_id, [teller_id], is_relay, recast)
	if eff.is_empty():
		return {}
	var readings: Dictionary = cards_effect(g, listener_id, [teller_id], func(c): return is_relay.call(c) and str(c.get("kind", "")) != "sighting")
	# The laundered case: the relayed readings weighed as the dead's own honest word (relay_source
	# dropped), what the #265 bug did (Lantern, Dec 21, on #1206).
	var is_rr = func(c): return is_relay.call(c) and str(c.get("kind", "")) != "sighting"
	var laundered: Dictionary = cards_effect(g, listener_id, [teller_id], is_rr, func(c): c.erase("relay_source"); return c)
	var counts := {"sightings": 0, "readings": 0}
	var plan: Dictionary = g._workshop_plans.get(listener_id + ":good", {})
	for c in plan.get("prepared", {}).get("view", {}).get("cards", []):
		if is_relay.call(c):
			counts["sightings" if str(c.get("kind", "")) == "sighting" else "readings"] += 1
	return {"with": float(eff.with[teller_id]), "without": float(eff.without[teller_id]), "firsthand": float(eff.recast[teller_id]), "relayed": int(eff.dropped),
		"readings_without": float(readings.get("without", {}).get(teller_id, -1.0)) if not readings.is_empty() else -1.0, "sightings": counts.sightings, "readings": counts.readings,
		"readings_as_dead": float(laundered.recast[teller_id]) if not laundered.is_empty() else -1.0}


## What some of a listener's held cards do, under connections: {"with": {id: chance},
## "without": {id: chance}, "dropped": how many cards `drop` picked}, each person in `ids`
## with every held card and with the cards `drop.call(card)` picks left out. Both from one
## refresh's own inputs (the jury's weigher), so the difference is those cards' alone, whatever
## else the game gave the listener. The model's kept answers are bypassed, so a switch a test
## flips between calls (LiveActivity.sighter_contests_enabled) takes effect. {} if the
## listener has no plan. With `recast`, also "recast": {id: chance} with every held card and
## `recast.call(card)` applied to a copy of each card `drop` picks.
## With `view_fn`, both refreshes read a copy of the view that `view_fn.call(view)` changed
## (say, the listener's own home nights read without sleepwalking doubt).
## "item_with"/"item_without": {id: lean} of the item holding the dropped cards (by key), with
## them and without, so a check can read what they do inside their own night, apart from any
## regrouping of the core they cause.
## Both refreshes start from an empty connections state, not the listener's stored one. That's
## fair for the comparison, which shares it, but the absolute chances can differ from the
## game's (Lantern on #397).
static func cards_effect(g, listener_id: String, ids: Array, drop: Callable, recast: Callable = Callable(), view_fn: Callable = Callable()) -> Dictionary:
	var Connections = preload("res://workshop/connections.gd")
	var Jury = preload("res://workshop/jury.gd")
	var Mind = preload("res://sim/mind.gd")
	var n = g.w.by_id.get(listener_id)
	if n == null:
		return {}
	var key: String = n.id + ":good"
	g._workshop_evaluations.erase(key)
	var was_defer: bool = g.w.defer_beliefs
	g.w.defer_beliefs = false
	Mind.refresh_beliefs(g.w, n, " (fixture)")
	g.w.defer_beliefs = was_defer
	var plan: Dictionary = g._workshop_plans.get(key, {})
	var cx: Dictionary = g._workshop_evaluations.get(key, {}).get("proposal", {}).get("connections", {})
	if plan.is_empty() or cx.is_empty():
		return {}
	var baseline: Dictionary = plan.prepared.listener
	var weigher: Dictionary = Jury._eval_listener(baseline, baseline.knowledge.get("own_reports", []))
	weigher["trust"] = baseline.get("trust", 0.5)
	weigher["insight"] = baseline.get("insight", 0.5)
	if baseline.has("player_credibility"):
		weigher["player_credibility"] = baseline.player_credibility
	var held: Array = []
	for it in cx.get("items", []):
		for id in it.cards:
			if id not in held:
				held.append(id)
	var view0: Dictionary = plan.prepared.view
	if view_fn.is_valid():
		view0 = view0.duplicate(true)
		view_fn.call(view0)
	var dropped: Array = view0.cards.filter(func(c): return drop.call(c)).map(func(c): return c.id)
	var state: Dictionary = {} if view_fn.is_valid() else baseline.get("connections", {})
	var was_cache: bool = Connections.cache_enabled
	Connections.cache_enabled = false
	preload("res://workshop/caches.gd").clear_all()
	var with_: Dictionary = Connections.refresh(view0, plan.prepared.case, weigher, held, state)
	var without: Dictionary = Connections.refresh(view0, plan.prepared.case, weigher, held.filter(func(id): return id not in dropped), state)
	var recast_r: Dictionary = {}
	if recast.is_valid():
		preload("res://workshop/caches.gd").clear_all()
		var view: Dictionary = plan.prepared.view.duplicate(true)
		for c in view.cards:
			if c.id in dropped:
				recast.call(c)
		recast_r = Connections.refresh(view, plan.prepared.case, weigher, held, state)
	Connections.cache_enabled = was_cache
	var out: Dictionary = {"item_recast": {}, "with": {}, "without": {}, "dropped": dropped.filter(func(id): return id in held).size(), "item_with": {}, "item_without": {}}
	# The lean of the item (a night, say) that holds the dropped cards, with them and without:
	# what the cards do inside the night they sit in, apart from how the core regroups.
	var item_key: String = ""
	for it in with_.get("items", []):
		if it.cards.any(func(id): return id in dropped):
			item_key = str(it.key)
	for id in ids:
		for pair in [[with_, "item_with"], [without, "item_without"], [recast_r, "item_recast"]]:
			for it in pair[0].get("items", []):
				if str(it.key) == item_key:
					out[pair[1]][id] = float(it.get("lean", {}).get(id, 0.0))
	if recast.is_valid():
		out["recast"] = {}
	for id in ids:
		out.with[id] = float(with_.posterior.get(id, -1.0))
		out.without[id] = float(without.posterior.get(id, -1.0))
		if recast.is_valid():
			out.recast[id] = float(recast_r.posterior.get(id, -1.0))
	return out


## The first seed whose fresh deal (night 0, nothing played or public yet) `pick.call(g)` finds
## the scenario in: {"seed", "g", ...what pick returned}, or {}. For checks that set up their own
## cards on a bare deal and only need the right cast. `case_script`, when given, is a Callable
## that makes the script each seed is dealt from, as in `search`.
static func search_deal(pick: Callable, npcs: int = 7, from: int = SEEDS_FROM, count: int = SEEDS_COUNT, case_script = null) -> Dictionary:
	var found: Dictionary = {}
	for seed_v in range(from, from + count):
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(seed_v, npcs, case_script.call() if case_script is Callable else case_script)
		found = pick.call(g)
		if not found.is_empty():
			found["seed"] = seed_v
			found["g"] = g
			break
	return found


# ---------------------------------------------------------------- injected claims

## A light check on hand-made claims (Michael, Dec 7; CLAUDE.md's fixture rule, Vicar's wording).
## A good soul claims the gift it holds; only evil lies about its gift. A fixture that hands a
## good soul another gift's claim builds a town the game never makes, so its result may say
## nothing about play. inject_claim sets a claim and flags that case, unless the test says why
## it's deliberate (`deliberate`: a reason, kept in the flag log). claim_issues finds the same in
## a world whose claims were set by hand. Flags print; a suite asserts on them if it wants to.
static var claim_flags: Array = []


## Make `n` an Unrequited holder through the deal's own setup, the one burden that walks for a
## secret reason, and return the beloved: someone living on `block` if there is anyone, for a
## visit on that block, else on another block. Burdens go to good souls without a walking gift,
## so pass one of those; a suite calls this when it also needs a particular mood or role.
static func make_unrequited(w, n, block: String = ""):
	var others: Array = w.living().filter(func(m): return m != n)
	var near: Array = others.filter(func(m): return m.home_block == block)
	var apart: Array = others.filter(func(m): return m.home_block != n.home_block)
	var beloved = near[0] if not near.is_empty() else apart[0] if not apart.is_empty() else others[0]
	n.secret_mod = "unrequited"
	n.beloved = beloved.id
	load("res://sim/burdens.gd").setup_unrequited(w)
	return beloved


## Set `n`'s claim of `role` (public by default). Returns the flag ("" if none).
static func inject_claim(n, role: String, public: bool = true, deliberate: String = "") -> String:
	n.claimed_role = role
	n.claim_public = public
	var flag: String = _claim_flag(n, role)
	if flag != "" and deliberate == "":
		claim_flags.append(flag)
		printerr("FIXTURE CLAIM: " + flag + " (pass `deliberate` with a reason if the test means it)")
		return flag
	return ""


## Every good soul in `w` claiming a gift it doesn't hold, except those `deliberate` names
## ({id: reason}). Each entry is a sentence for a test's failure message.
static func claim_issues(w, deliberate: Dictionary = {}) -> Array:
	var out: Array = []
	for n in w.npcs:
		if deliberate.has(n.id):
			continue
		var flag: String = _claim_flag(n, str(n.claimed_role))
		if flag != "":
			out.append(flag)
	return out


static func _claim_flag(n, role: String) -> String:
	if n.is_evil() or role in ["", "none"] or role == str(n.role):
		return ""
	return "%s, good, claims the %s but holds the %s" % [n.id, role, n.role]
