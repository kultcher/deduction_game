## Evil's frames (docs/design/two_frames.md; Michael, Dec 11): the people evil's story names as
## the Demon ("demon") and as a Minion ("minion"), and which frame each kind of lie goes to
## (section 3's table). The one place callers ask, so the Storyteller's evil-lean rules and evil's
## own lies agree (Quill and Beadle, Dec 11).
##
## Step 1: the Minion frame is the scapegoat (`evil_plan["scapegoat"]`), and the Demon frame has its
## own slot (`evil_plan["demon_frame"]`). A scripted case that fixes only the scapegoat (the
## tutorial) keeps one frame (`evil_plan["one_frame"]`): both frames are the scapegoat, as before.
##
## A frame is someone living whom the town hasn't seen proven innocent (a Martyr's save, or a ward
## announced to have stopped the Demon's attack on them); otherwise "" (no frame). Reads only.
extends RefCounted

const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")
const Tuning = preload("res://sim/tuning.gd")

## The Demon frame gets the full push at five alive (Michael, Dec 11), where a made-up Seer already
## frames every night (roles/seer.gd).
const FULL_PUSH_ALIVE: int = 5

## Each lie kind and the frame it goes to. "either" goes to the frame evil is pushing (push_target:
## the Minion frame until the full push, then the Demon frame); "neither" names no frame (the
## Gravedigger reads whoever was hanged).
const LIE_KINDS: Dictionary = {
	"murder_block_sighting": "demon",  # a sighting on the murder block, the planted one and rumours too
	"seer_yes": "demon",               # "one of these two reads as the Demon"
	"augur_hot": "demon",              # puts the Demon where the frame was
	"changeling_face": "demon",        # a walk past the victim's block looks like the killer's
	"archivist": "minion",             # names a Minion's role
	"leaving_home_sighting": "either", # anyone might walk at night
	"evil_unspecified": "either",      # Dowser, Magistrate, Hearthwitch: evil, not which kind
	"gravedigger": "neither",
}

## The lie kind of a made-up reading from each bluffed gift. Any gift not listed speaks of evil,
## not which kind ("evil_unspecified").
const BLUFF_KINDS: Dictionary = {
	"seer": "seer_yes",
	"augur": "augur_hot",
	"archivist": "archivist",
	"gravedigger": "gravedigger",
}

## Keeps one frame (a scripted case that fixes only the scapegoat): both frames are the scapegoat.
static func one_frame(w) -> bool:
	return bool(w.evil_plan.get("one_frame", false))

## The Demon frame ("demon") or the Minion frame ("minion"), or "" if there is none.
static func frame(w, kind: String) -> String:
	if not kind in ["demon", "minion"]:
		push_warning("EvilFrames.frame: unknown kind %s" % kind)
		return ""
	var key: String = "demon_frame" if kind == "demon" and not one_frame(w) else "scapegoat"
	var id: String = str(w.evil_plan.get(key, ""))
	if id == "" or not w.by_id.has(id) or not w.by_id[id].alive or proven_innocent(w, id):
		return ""
	return id

## The brakes (section 6; Michael, Dec 12): the town's chance that a frame is evil, by what has
## been told in public, cached while the public record stands. Not saved: worked out again from the
## record, so it never moves a draw.
static var _town_cache: Dictionary = {}
## Tests only: {id: chance} to stand in for the town's chance.
static var chance_override: Dictionary = {}

## How likely the town would think `id` evil, from the readings shared so far (FabricationCheck's
## neutral listener on the public cards), or -1 if the record can't be judged.
static func town_chance(w, id: String) -> float:
	if id == "" or not w.by_id.has(id):
		return -1.0
	if chance_override.has(id):
		return float(chance_override[id])
	var FC = load("res://sim/fabrication_check.gd")
	# The public tellings of readings too: a dead soul's reading counts once told (heard_cards), which
	# the record key alone doesn't see (Codex on #974).
	var told: int = w.public_log.filter(func(ev): return str(ev.get("kind", "")) == "reading").size()
	var base_key: String = "%d|%d|%s|%d" % [w.get_instance_id(), w.day, FC.record_key(w), told]
	if _town_cache.has(base_key):
		return float(_town_cache[base_key].get(id, -1.0))
	if _town_cache.size() > 4096:
		_town_cache.clear()
	var RA = load("res://workshop/reason_attribution.gd")
	# Cache every NPC's posterior from one neutral evaluation per public record (case 58715).
	# Put requested id first (in case ids[0] matters as conclusion target), then the rest.
	var all_ids: Array = [id]
	for p in w.npcs:
		if p.id != id:
			all_ids.append(p.id)
	var post: Dictionary = FC._posteriors(RA.public_view_from_world(w), heard_cards(w), all_ids)
	_town_cache[base_key] = post
	return float(post.get(id, -1.0)) if not post.is_empty() else -1.0

## The readings the town has heard, as public cards (Codex on #974). A dead holder's reading counts
## once a public telling of it is logged (`Evil._heard_publicly`, the readings lean's test), whatever
## its shared flag: a Medium's retrieval marks it shared before anyone is told, and a friend's relay
## after the death leaves it unshared. A living holder's counts by its shared flag, as FabricationCheck reads it (a knell, a Sexton's toll
## are public without a logged reading).
static func heard_cards(w) -> Array:
	var FC = load("res://sim/fabrication_check.gd")
	var Evil = load("res://sim/evil.gd")
	var out: Array = []
	for p in w.npcs:
		for i in range(p.info_log.size()):
			var e: Dictionary = p.info_log[i]
			if e.get("disowned", false) or str(e.get("role", "")) in FC.SKIP_ROLES:
				continue
			# A dead holder's by a public telling alone, whatever its shared flag says: a friend's relay
			# leaves it unshared, a Medium's retrieval marks it shared untold (Codex on #974).
			if p.alive and not e.get("shared", false):
				continue
			if not p.alive and not Evil._heard_publicly(w, p.id, e):
				continue
			out.append(FC._card(p.id, e, i))
	return out

## Whether evil has noticed that the town already suspects frame `id` plenty: the town's chance
## reaches FRAME_PLENTY, and the Demon notices on an Insight roll, drawn once a day per frame from
## its own seeded stream (as the readings lean is), so no other draw moves. Careless evil keeps
## piling on: some obvious frames stay in the game for the player to catch (section 6).
static func braked(w, id: String) -> bool:
	if id == "" or not is_frame(w, id):
		return false
	if id == revenant_frame(w):
		return false  # the town suspecting its Revenant plenty is the point: evil keeps on (Michael, Dec 18)
	if town_chance(w, id) < Tuning.Evil.FRAME_PLENTY:
		return false
	var d = w.demon()
	var ins: float = clampf(float(d.traits.get("insight", 0.5)), 0.0, 1.0) if d != null else 0.5
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, "frame_plenty", w.day, id])
	var noticed: bool = r.randf() < Tuning.Evil.FABRICATION_NOTICE_BASE + Tuning.Evil.FABRICATION_NOTICE_INSIGHT * ins
	_log_brake(w, id, "noticed" if noticed else "missed")
	return noticed

## Whether every frame evil has is braked (and it has one).
## `speaker`: a pushed Revenant frame is never braked, so while one is active for a speaker other
## than the Revenant itself, not every frame is braked (Codex on #1107).
static func all_braked(w, speaker: String = "") -> bool:
	var rv: String = revenant_frame(w)
	if rv != "" and rv != speaker:
		return false
	var fs: Array = []
	for k in ["demon", "minion"]:
		var f: String = frame(w, k)
		if f != "" and not (f in fs):
			fs.append(f)
	return not fs.is_empty() and fs.all(func(f): return braked(w, f))

## The other frame from `id`, or "". `speaker` and `skip_revenant` as push_target's: a brake's fallback
## keeps them, so the Revenant never falls back onto itself (Codex on #1107).
static func other_frame(w, id: String, speaker: String = "", skip_revenant: bool = false) -> String:
	var d: String = frame(w, "demon")
	var m: String = frame(w, "minion") if skip_revenant else _pushed_minion(w, speaker)
	if id == d:
		return m if m != d else ""
	# The innocent Minion frame falls back to the Demon frame too, while the Revenant is the one pushed
	# (an Archivist lie still aims at the innocent; Codex on #1107).
	if id == m or id == frame(w, "minion"):
		return d if d != id else ""
	return ""

## A frame target with the brakes on: `id` itself unless evil has noticed the town suspects it
## plenty; then the other frame, unless that one is braked too or there is none, when it's "".
static func brake(w, id: String, speaker: String = "", skip_revenant: bool = false) -> String:
	if not braked(w, id):
		return id
	var o: String = other_frame(w, id, speaker, skip_revenant)
	if o != "" and not braked(w, o):
		_log_brake(w, id, "to:" + o)
		return o
	_log_brake(w, id, "spare")
	return ""

## One think a day per frame and outcome, from the Demon, so the reveal can say why a lie moved.
static func _log_brake(w, id: String, what: String) -> void:
	var logged: Dictionary = w.evil_plan.get("brake_logged", {})
	var key: String = "%d:%s:%s" % [w.day, id, what]
	if logged.has(key):
		return
	logged[key] = true
	w.evil_plan["brake_logged"] = logged
	var who: String = w.demon_id if w.by_id.has(w.demon_id) else id
	var nm: String = w.by_id[id].name if w.by_id.has(id) else id
	var pct: int = int(round(100.0 * town_chance(w, id)))
	if what == "noticed":
		w.dlog.think(who, "plan", "Evil: the town already suspects %s plenty (about %d%%); it lets up on them." % [nm, pct])
	elif what == "missed":
		w.dlog.think(who, "plan", "Evil: didn't notice the town already suspects %s plenty (about %d%%); it keeps on at them." % [nm, pct])
	elif what.begins_with("to:"):
		var o: String = what.substr(3)
		w.dlog.think(who, "plan", "Evil: its next lies go to %s instead of %s." % [w.by_id[o].name if w.by_id.has(o) else o, nm])
	else:
		w.dlog.think(who, "plan", "Evil: the town suspects both its frames plenty; today its lies and accusations spare everyone.")

## The Revenant as the Minion frame (Michael, Dec 18): while the team's Revenant would curse the town
## if hanged (Evil.revenant_curse_ready: a totem hidden, not known poisoned, no bell believed), evil
## pushes it in place of its innocent Minion frame, always and outright, with no new constant. Its
## voices accuse and nominate it, and its "either" lies (a sighting of someone out, a reading that
## says evil but not which kind) go to it. Lies never call it the Revenant (Michael, Dec 18, Q1). The
## scapegoat slot keeps its innocent, who is pushed again the moment the curse stops being ready.
## Not in a scripted case (the tutorial keeps its beats). The Revenant's id, or "".
static func revenant_frame(w) -> String:
	var id: String = ""
	if w.scripted.is_empty():
		var rv = w.living_with_role("revenant")
		if rv != null and rv.is_evil() and load("res://sim/evil.gd").revenant_curse_ready(w, rv):
			id = rv.id
	_note_revenant(w, id)
	return id

## Each switch to or from the Revenant frame, logged once with its reason (Michael, Dec 18), and
## kept in the plan for the reveal's record.
static func _note_revenant(w, id: String) -> void:
	var was: String = str(w.evil_plan.get("revenant_frame", ""))
	if was == id:
		return
	w.evil_plan["revenant_frame"] = id
	var who: String = w.demon_id if w.demon_id != "" else (id if id != "" else was)
	if id != "":
		w.dlog.think(who, "scapegoat", "Evil pushes %s, its own Revenant, as the Minion: a totem is hidden, so its hanging would turn one of the town." % w.by_id[id].name,
			{"use": "revenant_frame_on", "revenant": id})
	else:
		var why: String = "it is dead" if not (w.by_id.has(was) and w.by_id[was].alive) else "its curse is no longer ready (no totem hidden, or the bell, or poison)"
		w.dlog.think(who, "scapegoat", "Evil stops pushing %s, its Revenant: %s. Back to %s." % [w.by_id[was].name if w.by_id.has(was) else was, why, str(w.evil_plan.get("scapegoat", ""))],
			{"use": "revenant_frame_off", "revenant": was})

## The Minion frame evil pushes: the Revenant while its curse is ready, else the Minion frame. Never
## `speaker` itself: the Revenant speaking pushes the innocent frame.
static func _pushed_minion(w, speaker: String = "") -> String:
	var rv: String = revenant_frame(w)
	return rv if rv != "" and rv != speaker else frame(w, "minion")

## The full push on the Demon frame: five or fewer alive.
static func full_push(w) -> bool:
	return w.living().size() <= FULL_PUSH_ALIVE

## Whom evil's voices push (accusations, nominations, "if I had to name one"): the Minion frame
## early, the Demon frame from the full push (Michael, Dec 11). Either one when the other is gone.
## Braked (section 6) unless `raw`. While its curse is ready the Revenant stands in for the Minion
## frame (Michael, Dec 18), except for the Revenant itself as `speaker`, and where a caller must never
## name a teammate (`skip_revenant`: the Lookout's question, a rejected presentation).
static func push_target(w, raw: bool = false, speaker: String = "", skip_revenant: bool = false) -> String:
	var d: String = frame(w, "demon")
	var m: String = frame(w, "minion") if skip_revenant else _pushed_minion(w, speaker)
	var t: String = d if full_push(w) and d != "" else (m if m != "" else d)
	return t if raw else brake(w, t, speaker, skip_revenant)

## Where the day's planted sighting and rumour go: the Demon frame, as a sighting on the murder
## block does (section 3). The Minion frame when there's no Demon frame. Braked unless `raw`.
## `speaker`: whoever tells the plant, whom a brake's fallback never lands on (Codex on #1107).
static func plant_target(w, raw: bool = false, speaker: String = "") -> String:
	var d: String = frame(w, "demon")
	var t: String = d if d != "" else frame(w, "minion")
	return t if raw else brake(w, t, speaker)

## Whether `id` is either of evil's frames. Evil votes to hang either, and piles onto either
## (if the town turns on the Demon frame early, evil joins in: Michael, Dec 11).
static func is_frame(w, id: String) -> bool:
	return id != "" and (id == frame(w, "demon") or id == frame(w, "minion") or id == revenant_frame(w))

## The frame a lie of `lie_kind` goes to (section 3), or "" for none or an unknown kind. Evil's
## own lies are braked (section 6); `raw` is the frame itself, for the Storyteller's rules, which
## aren't (Michael, Dec 11, settling question C).
static func frame_for(w, lie_kind: String, raw: bool = false, speaker: String = "") -> String:
	if not LIE_KINDS.has(lie_kind):
		push_warning("EvilFrames.frame_for: unknown lie kind %s" % lie_kind)
		return ""
	var t: String = ""
	match str(LIE_KINDS[lie_kind]):
		"neither":
			return ""
		"either":
			# The Storyteller's rules (`raw`) keep the innocent frame: a broken good gift pointing at a
			# real Minion would only help the town. Evil's own lies push its Revenant (Michael, Dec 18).
			t = push_target(w, true, speaker, raw)
		var k:
			t = frame(w, k)
	return t if raw else brake(w, t, speaker)

## The person a made-up reading of `role` should aim at: its lie kind's frame, or the scapegoat
## when that gives none (a Gravedigger, or no frame of that kind left). `speaker` is the liar: the
## Revenant's own lies never aim at itself (Michael, Dec 18).
static func bluff_target(w, role: String, raw: bool = false, speaker: String = "") -> String:
	var t: String = frame_for(w, str(BLUFF_KINDS.get(role, "evil_unspecified")), raw, speaker)
	return t if t != "" else str(w.evil_plan.get("scapegoat", ""))

## Which frame a made-up reading speaks to: "demon", "minion" or "either" (by its gift's lie kind).
## A Medium's relay of a reading speaks as the gift it relays (Codex on #955), as Gifts.implicated
## reads it.
static func entry_frame_kind(e: Dictionary) -> String:
	var it: Dictionary = e.get("data", {}).get("item", {})
	if str(e.get("role", "")) == "medium" and str(it.get("type", "")) == "reading" and it.get("entry", null) is Dictionary:
		return entry_frame_kind(it["entry"])
	return str(LIE_KINDS.get(str(BLUFF_KINDS.get(str(e.get("role", "")), "evil_unspecified")), "either"))

## What evil has already called `id` before anyone, by a gift that names the kind (section 5: the
## swapping limit): "minion" for a told made-up Archivist reading naming them, "demon" for a told
## made-up Seer "yes" or Augur reading, "" for neither (or both, which locks nothing). Told to
## anyone counts, in private too (Codex on #955), as Evil._lie_committed has it.
static func called_as(w, id: String) -> String:
	var minion := false
	var demon := false
	var Evil = load("res://sim/evil.gd")
	for m in w.evil_team():
		for i in range(m.info_log.size()):
			var e: Dictionary = m.info_log[i]
			if not e.get("fake", false) or not id in Gifts.implicated(e):
				continue
			if not e.get("shared", false) and not Evil._lie_committed(m, i):
				continue
			match entry_frame_kind(e):
				"minion":
					minion = true
				"demon":
					demon = true
	if minion == demon:
		return ""
	return "minion" if minion else "demon"

## The Demon, now or on the first night, when a Surveyor reads: a Scion may have taken over since (the stand-in
## review of #1291). `first_demon_id` is empty in some hand-made worlds.
static func was_demon(w, id: String) -> bool:
	return id != "" and id in [str(w.demon_id), str(w.first_demon_id)]

## A plant that would clear the Demon frame (Michael, Dec 12): no evil plant does. Seer "no", a
## Dowser's 0, a Clerk's or Archivist's word for them, anything the reading speaks for. A
## Magistrate's parity reading clears them too when, by what evil knows of the other party, it
## puts them on the good side: "same side" beside a good soul, or "different teams" beside one of
## evil's own (Codex on #955: a good soul nominating the Demon frame is "different teams").
static func clears_demon_frame(w, e: Dictionary) -> bool:
	var d: String = frame(w, "demon")
	if d == "":
		return false
	if d in Gifts.clears(e):
		return true
	var data: Dictionary = e.get("data", {})
	# A Medium's relay of a reading clears whom the relayed reading would, read with its own day
	# and data (Codex on #955: a relayed Augur Cold or Magistrate parity).
	var it: Dictionary = data.get("item", {})
	if str(e.get("role", "")) == "medium" and str(it.get("type", "")) == "reading" and it.get("entry", null) is Dictionary:
		return clears_demon_frame(w, it["entry"])
	# An Augur's Cold (or Warm) where the Demon frame spent that part of the day says the Demon
	# wasn't with them (Codex on #955): Cold or Warm at the same place, Cold anywhere on its block.
	if str(e.get("role", "")) == "augur" and data.has("level") and w.by_id.has(d):
		var lvl: String = str(data["level"])
		var at: String = str(w.by_id[d].history.get(w.time_key(int(e.get("day", -1)), int(data.get("phase", 0))), ""))
		var loc: String = str(data.get("loc", ""))
		if at != "" and loc != "" and C.LOCATIONS.has(at) and C.LOCATIONS.has(loc):
			if at == loc and lvl != "hot":
				return true
			if lvl == "cold" and w.loc_block(at) == w.loc_block(loc):
				return true
	# A Surveyor's "same" or "mixed" about the Demon frame's block, by the same rule as its broken
	# reading's (Vicar's docs/roles/surveyor.md, Part 3; Michael's Dec 12 rule).
	# Beside a teammate the Demon frame isn't cleared by "same" (Michael, Dec 22: keep it), nor by "mixed"
	# where the two live alone, unless the teammate is the Demon, whom it would point at. With more of evil's
	# own there, "mixed" does clear them (the stand-in review of #1291).
	if str(e.get("role", "")) == "surveyor" and data.has("same"):
		var on_blk: Array = w.npcs.filter(func(m): return m.home_block == str(data.get("block", "")))
		if not bool(data["same"]) and on_blk.size() == 2 and not on_blk.any(func(m): return was_demon(w, m.id)):
			return false
		return C.role_def("surveyor").clears_demon_frame(w, str(data.get("block", "")), bool(data["same"]))
	if str(e.get("role", "")) == "magistrate" and data.has("same"):
		var pair: Array = [str(data.get("nominator", "")), str(data.get("nominee", ""))]
		if d in pair:
			var other: String = pair[1] if pair[0] == d else pair[0]
			if w.by_id.has(other):
				# As they stood at that nomination, before any curse since (the stand-in review of #1291).
				return bool(data["same"]) != bool(load("res://sim/fabrication_check.gd").evil_as_taken(w.by_id[other], e))
	return false

## Proven innocent before the town: a Martyr's save, or a ward announced to have stopped the
## Demon's attack on them. As Evil.proven_innocent, kept here so this file stands alone.
static func proven_innocent(w, id: String) -> bool:
	return w.proven_good(id) or w.public_log.any(func(e): return e["kind"] == "ward_announced" and id in e["subjects"])
