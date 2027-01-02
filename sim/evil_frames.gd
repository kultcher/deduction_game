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

const FULL_PUSH_ALIVE: int = Tuning.Evil.FULL_PUSH_ALIVE

## Each lie kind and the frame it goes to. "either" goes to the frame evil is pushing (push_target:
## the Minion frame until the full push, then the Demon frame); "neither" names no frame (the
## Gravedigger reads whoever was hanged).
const LIE_KINDS: Dictionary = {
	"murder_block_sighting": "demon",  # a sighting on the murder block, the planted one and rumours too
	"seer_yes": "demon",               # "one of these two reads as the Demon"
	"augur_hot": "demon",              # puts the Demon where the frame was
	"changeling_face": "demon",        # a walk past the victim's block looks like the killer's
	"archivist": "minion",             # names a Minion's role
	"diviner_yes": "minion",           # "one of these is a Minion"
	"chronicler": "minion",            # "one of these three was a Minion", and none of them the Demon (Michael, Dec 28)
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
	"diviner": "diviner_yes",
	"chronicler": "chronicler",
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

## The brakes (section 6; Michael, Dec 12 and 23): how many people have accused `id` before the town since
## yesterday, evil's own among them: what everyone in the room can see. It was the town's chance that they're
## evil, worked out from the public readings, which missed who distrusts whom (playtest 84166): it often let up on
## someone the town wasn't sold on.
static func recent_accusers(w, id: String) -> int:
	var by: Dictionary = {}
	for ev in w.public_log:
		if str(ev.get("kind", "")) == "accusation" and id in ev.get("subjects", []) and int(ev.get("day", -1)) >= w.day - 1:
			by[str(ev.get("by", ""))] = true
	return by.size()

## Whether evil has noticed that the town already suspects frame `id` plenty: FRAME_ACCUSERS people have
## accused them since yesterday, and the Demon notices on an Insight roll, drawn once a day per frame from
## its own seeded stream (as the readings lean is), so no other draw moves. Careless evil keeps
## piling on: some obvious frames stay in the game for the player to catch (section 6).
static func braked(w, id: String) -> bool:
	if id == "" or not is_frame(w, id):
		return false
	if id == revenant_frame(w):
		return false  # the town suspecting its Revenant plenty is the point: evil keeps on (Michael, Dec 18)
	if recent_accusers(w, id) < Tuning.Evil.FRAME_ACCUSERS:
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
	if o != "" and braked(w, o):
		_log_brake(w, id, "spare")
		return ""
	# The other only if the town could believe it (Michael, Jan 1; playtest 79944: Constance, cleared, drew Isobel's nomination two days running, for one vote
	# each time). Else whoever the town already talks about most.
	if o == "" or (o != revenant_frame(w) and not believable(w, o)):
		if one_frame(w):
			return ""
		var s: String = stand_in(w, [id, o])
		_log_brake(w, id, "instead:" + s if s != "" else "nobody")
		return s
	_log_brake(w, id, "to:" + o)
	return o

## Whether the town could still be turned on `id`: nobody has spoken up for them before it, and no reading has cleared them, or borne out the gift they claim.
static func believable(w, id: String) -> bool:
	if w.spoken_for.has(id) or proven_innocent(w, id):
		return false
	# "Not the Demon" leaves room for a Minion, and the other way round.
	var as_what: String = "demon" if id == frame(w, "demon") else ("minion" if id == frame(w, "minion") else "")
	var other_only := func(only: String) -> bool: return only != "" and only != as_what
	if w.public_log.any(func(ev): return str(ev.kind) == "clear" and id in ev.subjects and not ev.get("withdrawn", false) \
			and not ["demon", "minion"].any(func(k): return other_only.call(k) and ev.get("data", {}).get(k + "_only", false))):
		return false
	# What somebody passed on for the dead counts too. The public log keeps only those that speak against somebody (World.relayed_readings).
	if w.relayed_readings.any(func(r): return id in Gifts.clears(r.entry) and not other_only.call(Gifts.clears_only(r.entry))):
		return false
	var claimed: String = ""
	for pc in w.standing_claims():
		if str(pc.who) == id:
			claimed = str(pc.get("role", ""))
	var bears_out := func(e: Dictionary) -> bool: return str(e.get("role", "")) == "clerk" and str(e.data.get("role", "")) == claimed and id in e.data.get("pair", [])
	return claimed == "" or not (w.npcs.any(func(m): return m.id != id and m.info_log.any(func(e): return bears_out.call(e) and bool(e.get("shared", false)) and not e.has("withdrawn_day"))) \
		or w.relayed_readings.any(func(r): return str(r.src) != id and bears_out.call(r.entry)))

## The living good person the town already talks about most, by its own word and not evil's: believable, and not yet accused by so many that evil would ease off
## them too. "" when the town has nothing on anybody.
static func stand_in(w, but: Array) -> String:
	var Evil = load("res://sim/evil.gd")
	var best: String = ""
	var most: float = Tuning.Evil.PUBLIC_HEAT_BASE + 0.001
	for m in w.living():
		if m.is_evil() or m.id in but or recent_accusers(w, m.id) >= Tuning.Evil.FRAME_ACCUSERS:
			continue
		var heat: float = Evil.public_heat(w, m)
		if heat > most and believable(w, m.id):
			most = heat
			best = m.id
	return best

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
	var many: int = recent_accusers(w, id)
	if what == "noticed":
		w.dlog.think(who, "plan", "Evil: the town already suspects %s plenty (%d have accused them since yesterday); it lets up on them." % [nm, many])
	elif what == "missed":
		w.dlog.think(who, "plan", "Evil: didn't notice the town already suspects %s plenty (%d have accused them since yesterday); it keeps on at them." % [nm, many])
	elif what.begins_with("to:"):
		var o: String = what.substr(3)
		w.dlog.think(who, "plan", "Evil: its next lies go to %s instead of %s." % [w.by_id[o].name if w.by_id.has(o) else o, nm])
	elif what.begins_with("instead:"):
		var s: String = what.substr(8)
		w.dlog.think(who, "plan", "Evil: lets up on %s, and the town wouldn't believe the other it has been framing; goes for %s, whom it already talks about." % [nm, w.by_id[s].name], {"use": "stand_in", "target": s})
	elif what == "nobody":
		w.dlog.think(who, "plan", "Evil: lets up on %s, and the town wouldn't believe anybody else; spares everyone for now." % nm, {"use": "stand_in", "target": ""})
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

## The gift a reading speaks for: its own, or the one a Medium passes on.
static func _gift_of(e: Dictionary) -> String:
	var it: Dictionary = e.get("data", {}).get("item", {})
	if str(e.get("role", "")) == "medium" and str(it.get("type", "")) == "reading" and it.get("entry", null) is Dictionary:
		return _gift_of(it["entry"])
	return str(e.get("role", ""))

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
			if not e.get("fake", false) or not id in Gifts.implicated(e) or Gifts.withdrawn(e):
				continue
			if not e.get("shared", false) and not Evil._lie_committed(m, i):
				continue
			# A Diviner's "yes" calls a whole crowd: only of a pair does it say as much about each as a Seer's.
			# A Chronicler's three are the same.
			if _gift_of(e) in ["diviner", "chronicler"] and Gifts.implicated(e).size() > 2:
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
	var data: Dictionary = e.get("data", {})
	# A Medium's relay of a reading clears whom the relayed reading would, read with its own day
	# and data (Codex on #955: a relayed Augur Cold or Magistrate parity). Asked first, so a relayed
	# Diviner's "no" is let off below as a direct one is (Codex on #1401).
	var it: Dictionary = data.get("item", {})
	if str(e.get("role", "")) == "medium" and str(it.get("type", "")) == "reading" and it.get("entry", null) is Dictionary:
		return clears_demon_frame(w, it["entry"])
	# A Diviner's "no Minion" leaves any of them free to be the Demon, so it doesn't clear the Demon frame (Michael, Dec 24).
	if d in Gifts.clears(e) and str(e.get("role", "")) != "diviner":
		return true
	# None of a Chronicler's three was the Demon (Michael, Dec 28). In a scripted case the one frame is its "Minion".
	if str(e.get("role", "")) == "chronicler" and d in data.get("trio", []) and d != frame(w, "minion"):
		return true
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
	# A Night Watch who didn't see the Demon frame at the murder says it wasn't them.
	if str(e.get("role", "")) == "nightwatch" and not bool(data.get("out", true)) and str(data.get("who", "")) == d:
		var struck: String = load("res://sim/evil.gd").strike_block(w, int(e.get("day", w.day)))
		return struck != "" and struck == str(data.get("block", ""))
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
