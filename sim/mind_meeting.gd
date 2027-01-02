## Town meeting reasoning and flow for NPCs: public testimony, volunteering night
## sightings, public role claims, citing reasons, anonymous relays, social consensus
## pressure, accusations and choosing nominations.
##
## The nominator's case is in `sim/mind_nomination.gd`, the defence in
## `sim/mind_defence.gd` and the vote in `sim/mind_vote.gd`; all four share
## `sim/mind_meeting_base.gd`. `Mind` keeps forwarding wrappers for the main entry points.
extends "res://sim/mind_meeting_base.gd"

const RevealTiming = preload("res://sim/reveal_timing.gd")
const TakeBack = preload("res://sim/take_back.gd")
const CaughtOut = preload("res://sim/caught_out.gd")
const PlayerWords = preload("res://sim/player_words.gd")
const ValueTally = preload("res://sim/value_tally.gd")  # the sweep's source tracker (log-only)


# ---------------------------------------------------------------- town meeting

## Public testimony before nominations. Returns Array of {who, lines, facts}.
static func meeting_testimony(w) -> Array:
	var out: Array = []
	var st: Dictionary = testimony_start(w)
	while not st["done"]:
		var turn: Dictionary = testimony_step(w, st)
		if not turn.get("lines", []).is_empty():
			out.append(turn)
	return out

## The same testimony one step at a time, so the UI can show each speaker while the next
## one is worked out. Running every step in a row is exactly meeting_testimony.
static func testimony_start(w) -> Dictionary:
	w.defer_beliefs = true
	var st: Dictionary = {"speakers": w.shuffled(w.living()), "i": 0, "done": false,
		"substantive_turns": 0, "reactive": {}, "interjected": {}, "spoke_ids": {},
		"useful": 0, "second_pass": false, "silence_checked": false}
	_queue_pair_rebuttals(w, st)
	_sync_testimony_ctx(w, st)
	return st

## What speakers' decisions read about the testimony so far, as plain data (ids and
## counts only, so meeting state stays comparable between runs).
static func _sync_testimony_ctx(w, st: Dictionary) -> void:
	if w.meeting is Dictionary:
		w.meeting["testimony"] = {"reactive": st.get("reactive", {}), "substantive_turns": int(st.get("substantive_turns", 0)), "done": bool(st.get("done", false)),
			"second_pass": bool(st.get("second_pass", false))}

## One step: the next speaker's turn ({who, lines, facts}; lines may be empty), or once
## everyone has spoken, one of the belief refreshes still waiting ({}). Sets st.done after
## the last one.
static func testimony_step(w, st: Dictionary) -> Dictionary:
	for k in ["reactive", "interjected", "spoke_ids"]:
		if not st.has(k):
			st[k] = {}
	if not st.has("substantive_turns"):
		st["substantive_turns"] = 0
	if not st.has("bears"):
		st["bears"] = load("res://sim/burden_relevance.gd").holders(w)   # those with something to say already; the rest are stirred when it comes up
	_sync_testimony_ctx(w, st)
	while st["i"] < st["speakers"].size():
		var n = st["speakers"][st["i"]]
		st["i"] += 1
		if n.silenced:
			w.observe_decision(n, "meeting_testimony", false, {"gate": "silenced; no testimony or roll"})
			continue  # the Breathstealer took their voice
		var lines: Array = []
		var facts: Array = []
		flush_beliefs(w, n)  # a speaker reacts to everything said before their turn
		Evil.recheck_lies(w, n)  # and a liar looks again at what it meant to say
		# Evil's Veteran decides here, once the ward's news is out, whether last night's attack was on it (Michael, Dec 31).
		var attacked: bool = C.role_def("veteran").claim_stopped_attack(w, n)
		var reacting: bool = st["reactive"].has(n.id)
		_rebut_lies(w, st, n, lines, facts)  # a lie about it just told: answered first
		# With "Good townsfolk may lie" on, a claim can be taken back for another, once a game (Michael, Dec 24; sim/take_back.gd).
		var change: Dictionary = TakeBack.wants(w, n) if w.good_lies else {}
		var bait: String = load("res://sim/bait.gd").gift(w, n) if w.good_lies else ""   # a confident Veteran may offer itself as bait (Michael, Jan 1)
		if not change.is_empty():
			TakeBack.take_back(w, n, change.now, change.why, lines, facts, change.how, change.rival)
		elif bait != "":
			load("res://sim/bait.gd").tell(w, n, bait, lines, facts)
		elif not n.claim_public and (attacked or _public_claim_decision(w, n) != ""):
			# Under pressure, someone good may name a modest gift in place of its own ("Good townsfolk may lie"; Michael, Dec 26).
			var lie: String = load("res://sim/safety_lie.gd").instead(w, n)
			if lie != "":
				load("res://sim/safety_lie.gd").tell(w, n, lie, lines, facts, "naming its gift")
			else:
				_public_disclosure(w, n, lines, facts)
		elif n.claim_public:
			_public_disclosure(w, n, lines, facts)  # already out: share any new readings
		# A known burden (burdens prototype): a counter-claim, a "public" holder's first-meeting
		# announcement, or evil's claim after days of silence.
		var bc: Dictionary = Burdens.counterclaim(w, n)
		# Unrequited: suspicion of the beloved breaks the spell, on a counter-claim's turn too (Codex
		# on #644: the counter-claim mustn't hold the spell in place).
		var sb: Dictionary = Burdens.spell_breaks(w, n)
		if bc.is_empty():
			bc = sb
			sb = {}
		if bc.is_empty() and w.meeting.get("accusations", []).any(func(a): return str(a.get("target", "")) == n.id):
			bc = Burdens.omen_early_warning(w, n)  # Ill-Omened: the town is turning on them
		if bc.is_empty():
			bc = Burdens.evil_silence_claim(w, n) if n.is_evil() else Burdens.testimony_claim(w, n)
		if not bc.is_empty():
			lines.append(bc["line"])
			facts.append(bc["fact"])
			if not bc["fact"].get("spell_broken", false):
				Burdens.town_keeps(w, n, bc["fact"])  # a broken spell hands its own over
		if not sb.is_empty():
			lines.append(sb["line"])
			facts.append(sb["fact"])
		var acc = _public_accusation(w, n, lines, facts)
		var reasoned_acc: int = 0
		if acc != null:
			lines.append(acc["line"])
			facts.append(acc["fact"])
			reasoned_acc = 1 if acc.get("reasoned", false) else 0
		# Pressing a suspected public claimant for the reading its gift owes (withheld readings).
		MindWithheld.meeting_press(w, n, lines, facts)
		_late_relay(w, n, lines, facts)
		_volunteer_night_sightings(w, n, lines, facts)
		load("res://sim/own_face.gd").tell_town(w, n, lines, facts)
		load("res://sim/gainsayer_callout.gd").after(w, lines, facts)
		st["reactive"].erase(n.id)
		st["spoke_ids"][n.id] = true
		# What the town learned (the silence check): gift claims, shared readings (a reading
		# relayed anonymously with an accusation among them), volunteered sightings and
		# accusations that give a reason.
		st["useful"] = int(st.get("useful", 0)) + reasoned_acc + facts.filter(func(f): return str(f.get("kind", "")) in ["claim", "info", "sighting"] or bool(f.get("relay", false))).size()
		if st.get("second_pass", false) and not lines.is_empty() and st.get("broke_silence", {}).is_empty():
			# Filling the silence: a short opener, said once, by the first to speak in this pass,
			# good or evil (Michael, Dec 6; Herald: seven openers in a row on seed 17).
			st["broke_silence"] = {n.id: true}
			lines.insert(0, say_voiced(n, "silence_breaker", "Well, someone ought to say something."))
		if facts.any(func(f): return str(f.get("kind", "")) in ["claim", "info", "accusation"]):
			st["substantive_turns"] += 1
		if not facts.is_empty():
			_queue_reactions(w, st, n, facts)
		if st.get("second_pass", false) and int(st["useful"]) >= Tuning.Meeting.SILENCE_USEFUL_MIN:
			# The silence is broken: the town has its quota, counting both passes, so those who
			# haven't spoken again aren't asked (Michael, Dec 6). Reactions still come, including
			# those to this very turn, queued first (Codex on #842).
			_end_second_pass(st)
		_sync_testimony_ctx(w, st)
		if reacting and not lines.is_empty():
			w.dlog.think(n.id, "testimony", "Speaks up in reaction to what was just said.", {"reactive": true})
		return {"who": n.id, "lines": lines, "facts": facts}
	# Everyone has spoken. The pressure of silence: if the town learned little, the speaking
	# order runs once more (once per meeting).
	if not st.get("silence_checked", false):
		st["silence_checked"] = true
		var useful: int = int(st.get("useful", 0))
		if useful < Tuning.Meeting.SILENCE_USEFUL_MIN:
			st["second_pass"] = true
			# Each living, unsilenced speaker once, in first-pass order (an interjection added a
			# second turn to the first pass's list; it doesn't carry over).
			var order: Array = []
			for m in st["speakers"]:
				if m.alive and not m.silenced and not order.has(m):
					order.append(m)
			st["speakers"] = order
			st["i"] = 0
			w.dlog.add("silence_check", "", "", {"useful": useful, "second_pass": true, "speakers": st["speakers"].size()},
				"The meeting has gone quiet (%d useful item(s)); the speaking order runs once more." % useful)
			_sync_testimony_ctx(w, st)
			return testimony_step(w, st)
		w.dlog.add("silence_check", "", "", {"useful": useful, "second_pass": false}, "The meeting produced %d useful item(s)." % useful)
	# The remaining refreshes, one mind per step, in queue order.
	if not w.pending_beliefs.is_empty():
		flush_beliefs(w, w.pending_beliefs[0][0])
	if w.pending_beliefs.is_empty():
		w.defer_beliefs = false
		st["done"] = true
		_sync_testimony_ctx(w, st)
	return {}

## Who reacts to what a speaker just said (plan 2.2), from cheap metadata only (no solver):
## 1 a rival claim on their gift, 2 being named, 3 holding something that clears the
## person just accused. Those yet to speak move up (by priority); someone who already spoke
## may interject once per meeting, for 1 or 2 only.
## The second pass has its quota: the ordinary turns still to come are dropped; anyone queued to
## react (a rebuttal owed, a rival claim to answer) keeps its turn (Codex on #842).
static func _end_second_pass(st: Dictionary) -> void:
	var i: int = int(st["i"])
	var kept: Array = st["speakers"].slice(i).filter(func(m): return st["reactive"].has(m.id))
	st["speakers"] = st["speakers"].slice(0, i) + kept


static func _queue_reactions(w, st: Dictionary, s, facts: Array) -> void:
	_queue_rebuttals(w, st, s, facts)
	var claimed: Array = []
	var named: Array = []
	var accused: Array = []
	for f in facts:
		var subj: Array = f.get("subject", []) if f.get("subject", []) is Array else [str(f.get("subject", ""))]
		match str(f.get("kind", "")):
			"claim":
				if str(f.get("source", "")) == s.id:
					claimed.append(str(f.get("role", "")))
			"accusation", "info", "sighting":
				named.append_array(subj)
				if str(f.get("kind", "")) == "accusation":
					accused.append_array(subj)
				elif str(f.get("kind", "")) == "info":
					accused.append_array(Gifts.implicated(f))
	var picks: Array = []
	for l in w.living():
		if l == s or l.silenced:
			continue
		var my_role: String = str(w.evil_plan.get("bluffs", {}).get(l.id, "")) if l.is_evil() else str(l.role)
		if load("res://sim/safety_lie.gd").standing(l) in claimed:
			my_role = str(l.claimed_role)  # its false gift's real holder may have spoken: it answers at the same meeting (good_lies.md, section 3)
		var trigger: int = 0
		var subject: String = ""
		if l.is_evil() and my_role in claimed and switch_taken_bluff(w, l):
			my_role = str(w.evil_plan["bluffs"][l.id])  # its bluff was just taken: no rival claim to answer
		elif l.is_evil() and not claimed.is_empty() and not (my_role in claimed) and choose_double_claim(w, l, s, str(claimed[0])):
			my_role = str(claimed[0])
		if my_role != "" and my_role in claimed:
			trigger = 1
		elif l.id in named:
			trigger = 2
			subject = l.id
		elif not st.get("bears", {}).has(l.id) and not l.protect_lock and load("res://sim/burden_relevance.gd").bears(w, l):
			trigger = 2   # what was just said bears on a Burden reading it's keeping: it speaks up there and then (Michael, Dec 31)
			st.get_or_add("bears", {})[l.id] = true
		else:
			for x in accused:
				if x == l.id or not w.by_id.has(x):
					continue
				var clears_x: bool = l.info_log.any(func(e): return not e.get("shared", false) and x in Gifts.clears(e) and not Gifts.withdrawn(e) and not load("res://sim/safety_lie.gd").is_made_up(e))
				if clears_x:
					trigger = 3
					subject = x
					break
		# A lie still unanswered gets it a turn, past the one-interjection limit (Codex on #761): it
		# answers on the spot whatever it has already said, and whatever else the speaker did to it
		# (a rival claim to its gift outranks being named; Codex on #763). A lie about someone it saw
		# elsewhere is a trigger in itself, as being named is (Codex on #981).
		var owed: bool = not st.get("rebut", {}).get(l.id, []).is_empty()
		if trigger == 0 and st.get("rebut", {}).get(l.id, []).any(func(r): return str(r.get("liar", "")) == s.id and (r.has("other") or r.has("pair") or r.has("stayed_in"))):
			trigger = 2
		if trigger == 0:
			continue
		var idx: int = st["speakers"].find(l)
		var yet: bool = idx >= st["i"]
		if not yet and not owed and (trigger == 3 or st["interjected"].has(l.id) or not st["spoke_ids"].has(l.id)):
			continue
		picks.append([trigger, l, yet])
		st["reactive"][l.id] = {"trigger": trigger, "by": s.id, "subject": subject, "bonus": Tuning.Meeting.REACTIVE_OPENNESS_BONUS}
	picks.sort_custom(func(a, b): return a[0] < b[0] if a[0] != b[0] else a[1].id < b[1].id)
	var insert_at: int = st["i"]
	for p in picks:
		var l = p[1]
		if p[2]:
			st["speakers"].erase(l)
		else:
			st["interjected"][l.id] = true
		st["speakers"].insert(insert_at, l)
		insert_at += 1
		w.dlog.think(l.id, "testimony", "Reacts to %s (trigger %d): moves up to speak next." % [s.id, int(p[0])], {"trigger": p[0], "by": s.id, "interjection": not p[2]})

## A sighting just told the town that puts someone out on a night it spent at home: it will
## answer on the spot (lied_about_me.md 3a), moving up to speak next as anyone named does.
## Evil answers only where its own account says home, as its good self would (3c).
static func _queue_rebuttals(w, st: Dictionary, s, facts: Array) -> void:
	_queue_pair_rebuttals(w, st)
	# It says it was out on a night a neighbour noticed it go in and stay in (Michael, Dec 24).
	for stayed in load("res://sim/stayed_in.gd").answerers(w, s, facts):
		if not st.has("rebut"):
			st["rebut"] = {}
		st["rebut"][stayed.by.id] = st["rebut"].get(stayed.by.id, []) + [{"liar": s.id, "night": int(stayed.night), "stayed_in": true}]
	for f in facts:
		if str(f.get("source", "")) != s.id:
			continue
		# [victim id, night, block, claim]: a sighting of one person, or the person a Night
		# Watch's report names (a reading, told as `info`; Codex on #763). The claim is weighed as
		# what it was (LieGuilt.guilt: a report's poison and Delusion are honest mistakes too).
		var named: Array = []
		var nd0: int = int(f.get("day", -1))
		if str(f.get("kind", "")) == "sighting" and int(f.get("phase", -1)) == C.NIGHT and f.get("subject", []).size() == 1:
			named.append([str(f.subject[0]), nd0, str(f.get("block", "")), {"kind": "sighting", "night": nd0, "block": str(f.get("block", ""))}])
		elif str(f.get("kind", "")) == "info" and not f.has("phase") and f.get("data") is Dictionary and not Gifts.seen_out(f).is_empty():
			for x in Gifts.seen_out(f):
				named.append([str(x), nd0, str(f.data.get("block", "")), {"kind": "nightwatch", "night": nd0, "block": str(f.data.get("block", ""))}])
		# Anyone who saw the one named somewhere else that night (Michael, Dec 12): caught lying
		# about someone else, it answers on the spot too. Evil, as its good self would: never about a
		# teammate (its cover never saw them), never against one.
		if str(f.get("kind", "")) == "sighting" and named.size() == 1:
			var subj: String = str(named[0][0])
			for o in w.living():
				if o == s or o.id == subj or o.silenced:
					continue
				var cv: Dictionary = load("res://sim/social.gd").caught_lying_about_other(w, o, s.id, subj, nd0, str(named[0][2]), true)
				# Spoken only where its own account lets it tell that sighting (the gate on any sighting
				# told the town): never contradicting a home alibi it gave, evil or good (Codex on #981).
				if cv.is_empty() or not _public_sighting_allowed(w, o, cv.get("seen", {})):
					continue
				if not st.has("rebut"):
					st["rebut"] = {}
				var theirs: Array = st["rebut"].get(o.id, [])
				theirs.append({"liar": s.id, "night": nd0, "block": str(named[0][2]), "other": subj, "seen_block": str(cv.seen_block), "guilt": float(cv.guilt)})
				st["rebut"][o.id] = theirs
		for nm in named:
			if not w.by_id.has(nm[0]):
				continue
			var v = w.by_id[nm[0]]
			var nd: int = int(nm[1])
			if v == s or not v.alive or v.silenced or nd < 0 or not says_home(w, v, nd, true):
				continue
			if not st.has("rebut"):
				st["rebut"] = {}
			var mine: Array = st["rebut"].get(v.id, [])
			mine.append({"liar": s.id, "night": nd, "block": nm[2], "claim": nm[3]})
			st["rebut"][v.id] = mine


## Whether `v` says it was home on night `nd`. Good: it was. Evil goes by its cover first (Codex
## on #761): an account of that night already given decides; else a claimed walking duty that
## covers the night (an evil Lamplighter "out" even when it stayed home) means it says out; else
## where it really was. Out with no account given (Michael, Dec 6), it decides on the spot with
## `decide_now`, as when asked (mind_answers: lie outright or stonewall, the same weights): on a
## lie it says home and rebuts a true sighting; else it leaves it to its defences. The decision
## stands for that night, so it is taken once.
## `town`: by what it has told the town alone, for another NPC's use.
static func says_home(w, v, nd: int, decide_now: bool = false, town: bool = false) -> bool:
	# A routine walk it has owned explains every night it could have walked: nothing to deny (Michael, Dec 22).
	if load("res://sim/borrowed_face.gd").routine_covers(w, v, nd):
		return false
	var home: bool = str(v.history.get(w.time_key(nd, C.NIGHT), "home:" + v.home_block)).begins_with("home")
	if not v.is_evil():
		return home
	var acct: Dictionary = v.dialogue_memory.get("night_accounts", {}).get(str(nd), {})
	if not acct.is_empty() and (acct.get("public", false) or not town):
		return str(acct.get("kind", "")) == "alibi" and bool(acct.get("home", false))
	if C.has_role_def(v.claimed_role) and C.role_def(v.claimed_role).uses_night_duty_alibi(w, v, nd, not home):
		return false
	if home:
		return true
	var key: String = "fresh_cover:%d" % nd
	if not v.dialogue_memory.has(key):
		if not decide_now:
			return false
		var parts: Dictionary = {"confidence": (trait_of(v, "confidence") - 0.5) * Tuning.Dialogue.LIE_BOLD_CONF_SLOPE,
			"privacy_stonewalls": -(trait_of(v, "privacy") - 0.5) * Tuning.Dialogue.LIE_BOLD_PRIVACY_SLOPE}
		v.dialogue_memory[key] = decide(w, v, "lie_or_stonewall", parts, "Seen out on night %d, truly: call it a lie and say home?" % nd)
	return bool(v.dialogue_memory[key])


## Its turn: answer each lie about it told to the town, once per liar and night. The line, and
## its own home alibi for that night, heard by the town as podium testimony is.
static func _rebut_lies(w, st: Dictionary, n, lines: Array, facts: Array) -> void:
	var pending: Array = st.get("rebut", {}).get(n.id, [])
	if pending.is_empty():
		return
	st["rebut"].erase(n.id)
	var LieGuilt = load("res://sim/lie_guilt.gd")
	var faces: Dictionary = {}   # the nights it has blamed on a stolen face this turn
	for r in pending:
		if r.has("pair"):
			_rebut_pair_reading(w, n, r, lines)
			continue
		if r.has("other"):
			_rebut_lie_about_other(w, n, r, lines, facts)
			continue
		if r.has("stayed_in"):
			load("res://sim/stayed_in.gd").say_to_town(w, n, w.by_id[str(r.liar)], int(r.night), lines, facts)
			continue
		var key: String = "rebutted:%s:%d" % [str(r.liar), int(r.night)]
		if n.dialogue_memory.get(key, false) or not w.by_id.has(str(r.liar)):
			continue
		n.dialogue_memory[key] = true
		var liar = w.by_id[str(r.liar)]
		var nd: int = int(r.night)
		var guilt: float = LieGuilt.guilt(w, n, liar.id, r.get("claim", {"kind": "sighting", "night": nd}))
		var sure: bool = trait_of(n, "confidence") > 0.6 and (guilt >= 0.5 or n.is_evil()) and not LieGuilt.met_own_face(n, nd)
		var blk: String = str(r.block)
		var slots: Dictionary = {"liar": liar.name, "night": C.ordinal_night(nd),
			"claim": ("I was out on %s" % C.block_name(blk)) if blk != "" else "I was out"}
		var when: String = C.spoken_when(nd, w.day)
		# Evil hears the denial: its next plant on this soul waits (Evil.plan_daily_frame; Michael, Dec 21).
		if liar.is_evil() and not w.evil_plan.is_empty():
			if not w.evil_plan.has("plant_denied"):
				w.evil_plan["plant_denied"] = {}
			w.evil_plan["plant_denied"][n.id] = w.day
		# "That was a Changeling" answers everyone who saw it that night, so it's said once (Michael, Dec 27; playtest 76676).
		if faces.has(nd):
			continue
		# On a script with a Changeling it may blame a stolen face instead of the witness (Michael, Dec 22).
		var face: Dictionary = load("res://sim/confront.gd").town_blames_face(w, n, nd, blk, liar.name)
		if not face.is_empty():
			faces[nd] = true
			lines.append(face)
		elif sure:
			lines.append(say_voiced(n, "rebut_lied_about_me", "%s says I was out %s. I was home, and %s knows it." % [liar.name, when, liar.name], slots))
		else:
			lines.append(say_voiced(n, "rebut_lied_about_me_unsure", "%s says I was out %s. I was home. I can't think why they'd say otherwise." % [liar.name, when], slots))
		if not str(n.history.get(w.time_key(nd, C.NIGHT), "home")).begins_with("home"):
			var fresh: bool = n.dialogue_memory.has("fresh_cover:%d" % nd)
			if face.is_empty():
				w.dlog.think(n.id, "lie", "Told the town %s lied about seeing it out %s, though it was out." % [liar.name, when], {"lie": true,
					"why": "seen out truly, it calls the sighting a lie to hide it" if fresh else "its cover says it was home"})
			if not (nd in n.lied_nights):
				n.lied_nights.append(nd)
		var alibi: Dictionary = {"kind": "alibi", "subject": [n.id], "home": true, "day": nd, "phase": C.NIGHT, "source": n.id,
			"block": n.home_block, "public": true, "rebuts": liar.id,
			"text": "%s says they were home (on %s) on night %d, and that %s lied about seeing them out." % [n.name, C.block_name(n.home_block), nd, liar.name]}
		if not face.is_empty():
			alibi.erase("rebuts")
			alibi["text"] = "%s says they were home (on %s) on night %d." % [n.name, C.block_name(n.home_block), nd]
		var accts: Dictionary = n.dialogue_memory.get("night_accounts", {})
		accts[str(nd)] = alibi.duplicate(true)
		n.dialogue_memory["night_accounts"] = accts
		facts.append(alibi)
		load("res://sim/mind_podium.gd")._town_hears(w, n, [alibi])
		# A statement every listener heard, for the Psychologist's ledger (Codex on #762): false
		# when it was out that night, as the private alibi is (Social._record_direct_statement...).
		var a_false: bool = str(n.history.get(w.time_key(nd, C.NIGHT), "home:" + n.home_block)).begins_with("night:")
		var PsychRole = preload("res://sim/roles/psychologist.gd")
		for l in w.living():
			if l != n:
				PsychRole.record_heard(w, l, n.id, alibi, a_false, "lying" if a_false else "")
		w.dlog.add("rebut_lie", n.id, liar.id, {"night": nd, "guilt": snappedf(guilt, 0.001), "sure": sure}, "%s rebuts %s before the town: home on night %d." % [n.name, liar.name, nd])


## A reading told the town that named a pair as holding evil, when the other of the pair has since
## died to the Demon or been proven innocent (a Martyr's save, a stopped attack): the one left answers
## at its next turn (Michael, Dec 11-12; Herald's lines). Only a pair: a larger group gets no
## automatic denial. Evil answers as its good self would, never a teammate's reading. Once per
## reading. Nothing is added to the case board: the answer is bookkeeping (Michael, Dec 12).
static func _queue_pair_rebuttals(w, st: Dictionary) -> void:
	for pe in w.public_log:
		if str(pe.get("kind", "")) != "reading" or pe.get("withdrawn", false) or not (pe.get("subjects", []) is Array) or pe.subjects.size() != 2:
			continue
		var ident = pe.get("data", {}).get("reading", null)
		# Only a reading that points toward evil at both of the pair ("one of them reads as the
		# Demon"): not a "no".
		if not (ident is Dictionary) or not C.has_role_def(str(ident.get("role", ""))):
			continue
		var against: Array = ident.get("against", [])
		if not pe.subjects.all(func(x): return x in against):
			continue
		var src: String = str(ident.get("src", pe.get("by", "")))
		for i in [0, 1]:
			var lid: String = str(pe.subjects[i])
			var other: String = str(pe.subjects[1 - i])
			if not w.by_id.has(lid) or not w.by_id.has(other) or not w.by_id.has(src) or src == lid:
				continue
			var l = w.by_id[lid]
			if not l.alive or l.silenced or (l.is_evil() and w.by_id[src].is_evil()):
				continue
			var proof: String = ""
			if w.public_log.any(func(ev): return str(ev.get("kind", "")) == "demon_death" and other in ev.get("subjects", [])):
				proof = "demon_death"
			elif Evil.proven_innocent(w, other):
				proof = "cleared"
			if proof == "":
				continue
			# Once per accuser, partner and proof, not once per reading: a reader who names the same pair
			# night after night (an evil Seer bluff does) draws one answer, not one each (playtest 58715,
			# note 3: Isolde rebutted Merrin's three identical pairs in a row).
			var key: String = "rebutted_pair:%s:%s:%s" % [src, other, proof]
			if l.dialogue_memory.get(key, false):
				continue
			if not st.has("rebut"):
				st["rebut"] = {}
			var mine: Array = st["rebut"].get(lid, [])
			if mine.any(func(r): return str(r.get("key", "")) == key):
				continue
			mine.append({"pair": true, "liar": src, "other": other, "proof": proof, "key": key})
			st["rebut"][lid] = mine

static func _rebut_pair_reading(w, n, r: Dictionary, lines: Array) -> void:
	if n.dialogue_memory.get(str(r.key), false) or not w.by_id.has(str(r.liar)) or not w.by_id.has(str(r.other)):
		return
	n.dialogue_memory[str(r.key)] = true
	var liar = w.by_id[str(r.liar)]
	var other = w.by_id[str(r.other)]
	var sure: bool = trait_of(n, "confidence") > 0.6
	var dead: bool = str(r.proof) == "demon_death"
	var key: String = ("rebut_reading_demon_death" if dead else "rebut_reading_cleared") + ("" if sure else "_unsure")
	var slots: Dictionary = {"liar": liar.name, "dead": other.name, "cleared": other.name}
	# The approved plain forms (Michael, Dec 12; Herald's lines), for an unvoiced speaker.
	var text: String
	if dead:
		text = ("%s's reading put me with %s. The Demon took %s, so it points at me now, and it's wrong." if sure else "%s's reading put me with %s, and the Demon took %s. I can't explain it, but it isn't me.") % [liar.name, other.name, other.name]
	else:
		text = ("%s's reading put me with %s, and %s is proven good. That leaves me, and it's wrong." if sure else "%s's reading put me with %s, who's proven good. I don't know what %s saw, but it isn't me.") % ([liar.name, other.name, other.name] if sure else [liar.name, other.name, liar.name])
	lines.append(say_voiced(n, key, text, slots))
	if n.is_evil():
		w.dlog.think(n.id, "lie", "Told the town %s's reading of it and %s was false, as its good self would." % [liar.name, other.name], {"lie": true, "why": "denying a reading that points at it"})
	w.dlog.add("rebut_pair_reading", n.id, liar.id, {"other": other.id, "proof": str(r.proof), "sure": sure},
		"%s answers %s's reading before the town: not it, and %s %s." % [n.name, liar.name, other.name, "died to the Demon" if dead else "was proven innocent"])


## Answering a lie about someone else before the town (Michael, Dec 12; Herald's lines): "{liar} says
## {subject} was out by {claim_block} on {night}. I saw {subject} at {seen_block} that night." (plain forms
## approved by Michael, Dec 12; voiced in every voice as rebut_seen_elsewhere). Sure in a
## confident soul that's sure it was a lie; else the unsure line. Its sighting is heard as testimony.
static func _rebut_lie_about_other(w, n, r: Dictionary, lines: Array, facts: Array) -> void:
	var key: String = "rebutted_other:%s:%s:%d" % [str(r.liar), str(r.other), int(r.night)]
	if n.dialogue_memory.get(key, false) or not w.by_id.has(str(r.liar)) or not w.by_id.has(str(r.other)):
		return
	n.dialogue_memory[key] = true
	var liar = w.by_id[str(r.liar)]
	var subj = w.by_id[str(r.other)]
	var nd: int = int(r.night)
	var sure: bool = trait_of(n, "confidence") > 0.6 and float(r.get("guilt", 0.0)) >= 0.5
	var slots: Dictionary = {"liar": liar.name, "subject": subj.name, "night": C.ordinal_night(nd),
		"claim_block": C.block_name(str(r.block)) if str(r.block) != "" else "", "seen_block": C.block_name(str(r.seen_block))}
	var vouch: bool = bool(r.get("vouch", false))
	if vouch:
		# A vouch that they stayed home, against its own glimpse of them out (Michael, Dec 12;
		# Herald's lines).
		if sure:
			lines.append(say_voiced(n, "rebut_seen_out", "%s says %s was home on %s. I saw %s out at %s." % [liar.name, subj.name, slots.night, subj.name, slots.seen_block], slots))
		else:
			lines.append(say_voiced(n, "rebut_seen_out_unsure", "%s says %s was home on %s. I'm fairly sure I saw %s out at %s." % [liar.name, subj.name, slots.night, subj.name, slots.seen_block], slots))
	elif sure:
		lines.append(say_voiced(n, "rebut_seen_elsewhere", "%s says %s was out by %s on %s. I saw %s at %s that night." % [liar.name, subj.name, slots.claim_block, slots.night, subj.name, slots.seen_block], slots))
	else:
		lines.append(say_voiced(n, "rebut_seen_elsewhere_unsure", "%s says %s was out by %s on %s. I could swear I saw %s at %s." % [liar.name, subj.name, slots.claim_block, slots.night, subj.name, slots.seen_block], slots))
	var seen: Dictionary = {"kind": "sighting", "subject": [subj.id], "day": nd, "phase": C.NIGHT, "source": n.id, "block": str(r.seen_block),
		"public": true, "rebuts": liar.id,
		"text": ("%s says they saw %s out by %s on night %d, though %s said they stayed home." % [n.name, subj.name, C.block_name(str(r.seen_block)), nd, liar.name]) if vouch else
			("%s says they saw %s by %s on night %d, not by %s as %s said." % [n.name, subj.name, C.block_name(str(r.seen_block)), nd, C.block_name(str(r.block)), liar.name])}
	facts.append(seen)
	load("res://sim/mind_podium.gd")._town_hears(w, n, [seen])
	w.dlog.add("rebut_lie_other", n.id, liar.id, {"subject": subj.id, "night": nd, "guilt": snappedf(float(r.get("guilt", 0.0)), 0.001), "sure": sure},
		"%s rebuts %s before the town: saw %s by %s on night %d." % [n.name, liar.name, subj.name, C.block_name(str(r.seen_block)), nd])


## Opening openness during testimony: a reaction boosts it; otherwise, once a few speakers
## have claimed, shared or accused, a private person holds their cards (plan 2.3).
static func _testimony_openness(w, n) -> float:
	var st = w.meeting.get("testimony", null) if w.meeting is Dictionary else null
	if st == null or st.get("done", true):
		return 0.0
	if st["reactive"].has(n.id):
		return float(st["reactive"][n.id].get("bonus", 0.0))
	return -float(st.get("substantive_turns", 0)) * maxf(0.0, trait_of(n, "privacy") - Tuning.Meeting.CROWD_FADE_PRIVACY_FLOOR) * Tuning.Meeting.CROWD_FADE_SLOPE

static func _testimony_sighting_bar(w, n) -> float:
	var st = w.meeting.get("testimony", null) if w.meeting is Dictionary else null
	if st == null or st.get("done", true) or st["reactive"].has(n.id):
		return 0.0
	return float(st.get("substantive_turns", 0)) * Tuning.Meeting.CROWD_FADE_SIGHTING_BAR - _silence_bonus(w, n)

## The meeting's second pass (the pressure of silence): a good NPC's extra willingness to
## speak, larger the less composed they are. Evil gets none: its speech is planned.
static func _silence_bonus(w, n) -> float:
	var st = w.meeting.get("testimony", null) if w.meeting is Dictionary else null
	if st == null or st.get("done", true) or not st.get("second_pass", false) or n.is_evil():
		return 0.0
	return Tuning.Meeting.SILENCE_SPEAK_BONUS * (1.0 - trait_of(n, "composure"))

## Is the meeting in its first pass (where good NPCs' accusation floor applies)?
static func _first_pass(w) -> bool:
	var st = w.meeting.get("testimony", null) if w.meeting is Dictionary else null
	return st == null or not st.get("second_pass", false)

## How safe nominee d is because someone else is already firmly on the block (0..1, public
## information only; plan Step 2). Feeds the defence, and later the Podium Press and supporters.
static func block_safety(w, d) -> float:
	var blk: String = str(w.meeting.get("block", ""))
	var high: int = int(w.meeting.get("block_count", 0))
	var thr: int = w.vote_threshold()
	if blk == "" or blk == d.id or high < thr:
		return 0.0
	var margin: float = clampf(float(high - thr + 1) / Tuning.Meeting.BLOCK_SAFETY_FULL_MARGIN, 0.0, 1.0)
	var accusers: int = w.meeting.get("accusations", []).filter(func(a): return a.get("target", "") == d.id).size()
	var pending: Dictionary = w.meeting.get("pending", {})
	var nominator: String = str(pending.get("by", "")) if str(pending.get("nominee", "")) == d.id else ""
	var nom_cred: float = 0.0
	if nominator == "player":
		nom_cred = clampf(d.credibility, 0.0, 1.0)
	elif nominator != "" and w.by_id.has(nominator):
		nom_cred = clampf(d.npc_trust.get(nominator, 0.5), 0.0, 1.0)
	var heat: float = clampf(Tuning.Meeting.BLOCK_SAFETY_HEAT_BASE + Tuning.Meeting.BLOCK_SAFETY_HEAT_PER_ACCUSER * accusers + Tuning.Meeting.BLOCK_SAFETY_HEAT_CREDIBILITY * nom_cred, 0.0, 1.0)
	return margin * (1.0 - heat)

## A volunteer never invents a cover or reveals an undisclosed walk. Reuse the
## known account and walking-gift/reading constraints used by private followups.
## `ignore_beloved`: whether it would be shareable but for the Unrequited's hold on its beloved
## (MindCallOn counts those as held back; Codex on #654).
static func _public_sighting_allowed(w, n, b: Dictionary, ignore_beloved: bool = false) -> bool:
	# (Except the made-up one that backs its Demon's walking claim; Michael, Dec 22.)
	if n.is_evil() and Evil.is_teammate(w, n, b.who) and not b.get("backs", false): return false
	if not ignore_beloved and Burdens.withholds_info_on_beloved(w, n, [str(b.who)], "a sighting"): return false
	if C.role_def("confessor").saw_nobody(n, int(b.day)): return false   # evil that says it forgot who confessed that night (Michael, Jan 1)
	var pre_def = C.role_def(n.claimed_role)
	if pre_def != null:
		var pre_gate: int = pre_def.check_public_sighting_pregate(w, n, b, _mind())
		if pre_gate != 0: return pre_gate > 0
	var account: Dictionary = n.dialogue_memory.get("night_accounts", {}).get(str(b.day), {})
	if account.get("kind", "") == "refusal": return b.block == n.home_block
	if account.get("kind", "") == "alibi" and account.get("home", false):
		return b.get("how", "street") == "window" and b.block == n.home_block
	if account.get("block", b.block) != b.block: return false
	if b.get("how", "street") == "window": return b.block == n.home_block
	var where: String = n.history.get(w.time_key(b.day, C.NIGHT), "home:" + n.home_block)
	if not n.is_evil() and n.secret_known:
		return where == "night:" + b.block
	if not (n.claim_public or n.max_tier >= 3) or not C.ROLES.get(n.claimed_role, {}).get("night_walk", false): return false
	if not n.is_evil(): return n.role == n.claimed_role and where == "night:" + b.block
	var cdef = C.role_def(n.claimed_role)
	if cdef != null:
		return cdef.public_sighting_allowed(w, n, b)
	return false

static func _town_sighting_key(n, b: Dictionary) -> String:
	return "town|sighting:%s:%s:%d:%d:%s" % [n.id, b.who, b.day, C.NIGHT, b.block]

## A reading the dead told them privately, brought to the town (Nov 5): it would be lost
## otherwise. Named, since there's no one left to protect. At most one per speaker per
## meeting; the more they trusted the dead, the likelier. An evil speaker may instead bring a
## reading the dead never gave (Evil.dead_invention; Michael, Dec 20), told the same way: the same
## decision, line, card and weighting, so nothing the player sees sets it apart.
static func _late_relay(w, n, lines: Array, facts: Array) -> void:
	if n.silenced:
		return
	if n.is_evil():
		var rec: Dictionary = Evil.dead_invention(w, n, func(r): return n.told_to.has("town|late:%s:%s" % [str(r["dead"]), Gifts.night_key(r["entry"])]))
		if rec.is_empty() or not w.by_id.has(str(rec["dead"])):
			return
		_offer_late(w, n, w.by_id[str(rec["dead"])], rec["entry"], lines, facts, str(rec.get("why", "")))
		return
	for src_id in n.known_claims:
		if not w.by_id.has(src_id) or w.by_id[src_id].alive or src_id == n.id:
			continue
		var src = w.by_id[src_id]
		for e in n.known_claims[src_id].get("readings", []):
			if not e is Dictionary or _reading_public(w, src, e) or not Gifts.may_pass_on(w, e) or Burdens.relay_against_beloved(w, n, e):
				continue
			if _offer_late(w, n, src, e, lines, facts):
				return

## Offer one late relay of src's reading e; true once told. `lie_why`: evil's reason, for a reading
## the dead never gave.
static func _offer_late(w, n, src, e: Dictionary, lines: Array, facts: Array, lie_why: String = "") -> bool:
	var src_id: String = src.id
	var key: String = "town|late:%s:%s" % [src_id, Gifts.night_key(e)]
	if n.told_to.has(key):
		return false
	var parts = {"base": Tuning.Meeting.LATE_RELAY_BASE,
		"trust_in_dead": (n.npc_trust.get(src_id, 0.5) - 0.5) * Tuning.Meeting.LATE_RELAY_TRUST_SLOPE,
		"openness": (0.5 - trait_of(n, "privacy")) * Tuning.Meeting.LATE_RELAY_OPENNESS_SLOPE}
	if not decide(w, n, "late_relay", parts, "Tell the town what %s told them before dying (%s, day %d)?" % [src_id, str(e.get("role", "")), int(e.get("day", -1))]):
		return false # they may yet, at a later meeting
	n.told_to[key] = true
	# Who has told it at this meeting, for "They told me the same thing" (_late_relay_told_by).
	if not w.meeting.has("late_told"):
		w.meeting["late_told"] = {}
	w.meeting["late_told"][key] = w.meeting["late_told"].get(key, []) + [n.id]
	if lie_why == "":
		MindWithheld.note_shared(w, n, e, "public")  # a late reading held back from a Call on, now told (Codex on #588)
	var rn: String = C.role_name(e["role"])
	# Say when, relative to today, once: a "night N" inside the reading's own text (the
	# Veteran's, the Medium's) is dropped if it's that night, or said as a person would.
	var rday: int = int(e.get("day", w.day))
	var said: String = "%s %s" % [C.spoken_when(rday, w.day), C.third_person(relay_body(reading_body(Gifts.retold_text(w, e)), rday, w.day))]
	# Someone has already told the town this same reading: say so, as agreement, rather than
	# repeat it (Michael, Dec 21; playtest 35941, B3: Isolde repeated Nisha's relay of Kiran's
	# reading). It still lands as corroboration, from a second teller.
	var echo_of: String = _late_relay_told_by(w, n, src, e)
	if echo_of != "":
		lines.append(say_voiced(n, "meeting_late_relay_same", "They told me the same thing.",
			{"dead": src.name, "role": rn, "reading": said, "teller": w.by_id[echo_of].name}))
	else:
		lines.append(say_voiced(n, "meeting_late_relay", "Before %s died, they told me they were the %s, and that %s." % [src.name, rn, said],
			{"dead": src.name, "role": rn, "reading": said}))
	var f: Dictionary = info_fact(w, src, e)
	f["via"] = n.id
	f["public"] = true
	f["text"] = ("%s says the late %s (as %s, night %d) told them the same: %s." if echo_of != "" else "%s says the late %s (as %s, night %d) told them: %s.") % [n.name, src.name, rn, int(e.get("day", -1)), said]
	facts.append(f)
	# Told before the town: public grounds for every mind, the teller's own copy
	# included (Codex review of PR #77). The source's own statement stays private.
	# A listener the dead told otherwise notices the swap and doesn't take it (Michael, Dec 20).
	var Social = load("res://sim/social.gd")
	# Someone the dead told otherwise may answer before the town, and then each listener weighs the
	# two accounts (Michael, Dec 21; RelayContest).
	var RelayContest = load("res://sim/relay_contest.gd")
	var contest: Dictionary = RelayContest.find(w, n, src, e, lie_why == "")
	if contest.is_empty():
		for l in w.living():
			if l != n and not Social.dead_reading_swap(w, l, n.id, src, e):
				apply_info(w, l, src, e, C.RELAY_WEIGHT * heard_weight(l, n), n.id, false, true)
	else:
		_answer_relay(w, n, src, e, contest, lines, facts, lie_why == "")
	if lie_why == "":
		apply_info(w, n, src, e, Tuning.Meeting.LATE_RELAY_TELLER_MARK, "", false, true)  # evil knows its invention false
	Evil.note_told_town(w, src_id, e)  # the town has now heard that night's reading, true or not
	w.relayed_readings.append({"by": n.id, "src": src_id, "entry": e.duplicate(true)})
	w.public_event("reading", Gifts.implicated(e), n.id, {"reading": Gifts.identity(src_id, e), "relayed": true})  # the dead's, not its own (TakeBack._own_reading)
	if lie_why != "":
		w.dlog.think(n.id, "lie", "Told the town the late %s's %s reading, which they never gave: %s." % [src.name, rn, lie_why], {"lie": true, "use": "dead_invention", "route": "meeting", "dead": src_id})
	else:
		w.dlog.think(n.id, "relay", "Tells the town %s's private %s reading, heard before they died." % [src_id, e["role"]], {"src": src_id})
	return true

## Who has already told the town this same reading of the late src at a late relay at this meeting (same
## night, gift and content), or "": its own copy matches. One told at an earlier meeting is given in full
## again: "They told me the same thing" would answer whoever spoke last (Michael, Dec 22; playtest 32927:
## Hollis said it a day after Agnes, straight after answering Isolde).
static func _late_relay_told_by(w, n, src, e: Dictionary) -> String:
	var key: String = "town|late:%s:%s" % [src.id, Gifts.night_key(e)]
	var mine: String = JSON.stringify(e.get("data", {}), "", true)
	for id in w.meeting.get("late_told", {}).get(key, []):
		var m = w.by_id[id]
		if m == n:
			continue
		for o in m.known_claims.get(src.id, {}).get("readings", []):
			if o is Dictionary and Gifts.night_key(o) == Gifts.night_key(e) and JSON.stringify(o.get("data", {}), "", true) == mine:
				return m.id
	return ""

## A living soul answers a late relay before the town: "That isn't what they told me" (Michael,
## Dec 21; RelayContest). Good's honest answer and evil's invented one share this line, card and
## weighing. Then every other listener weighs the two accounts (RelayContest.weigh).
static func _answer_relay(w, n, src, e: Dictionary, contest: Dictionary, lines: Array, facts: Array, relay_true: bool) -> void:
	var c = w.by_id[str(contest["who"])]
	var alt: Dictionary = contest["entry"]
	var rn: String = C.role_name(str(alt.get("role", "")))
	var rday: int = int(alt.get("day", w.day))
	var said: String = "%s %s" % [C.spoken_when(rday, w.day), C.third_person(relay_body(reading_body(Gifts.retold_text(w, alt)), rday, w.day))]
	# Wording approved, the dead soul's own pronouns in the voices (Michael, Dec 21).
	var pron: String = str(src.pron) if str(src.pron) in ["she", "he"] else "they"
	lines.append(say_voiced(c, "meeting_relay_contest", "That isn't what %s told me, %s. %s told me that %s." % [src.name, n.name, src.name, said],
		{"dead": src.name, "teller": n.name, "role": rn, "reading": said, "pronoun": pron, "Pronoun": pron.capitalize(),
		"them": {"she": "her", "he": "him"}.get(pron, "them")}))
	var f: Dictionary = info_fact(w, src, alt)
	f["via"] = c.id
	f["public"] = true
	f["contests"] = n.id
	f["text"] = "%s says the late %s (as %s, night %d) told them otherwise: %s." % [c.name, src.name, rn, rday, said]
	facts.append(f)
	c.told_to["town|late:%s:%s" % [src.id, Gifts.night_key(alt)]] = true
	var RelayContest = load("res://sim/relay_contest.gd")
	var Social = load("res://sim/social.gd")
	var tally := {"teller": 0, "contester": 0, "neither": 0}
	for l in w.living():
		if l == n or l == c:
			continue
		tally[RelayContest.weigh(w, l, n, c, src, e, alt)] += 1
	if not c.is_evil():
		Social.dead_reading_swap(w, c, n.id, src, e)  # it keeps its own and doubts the teller
	if not n.is_evil():
		Social.dead_reading_swap(w, n, c.id, src, alt)  # the teller, told otherwise, doubts the answer
	w.relayed_readings.append({"by": c.id, "src": src.id, "entry": alt.duplicate(true)})
	w.public_event("reading", Gifts.implicated(alt), c.id, {"reading": Gifts.identity(src.id, alt), "relayed": true})
	if bool(contest.get("evil", false)):
		w.dlog.think(c.id, "lie", "Answered %s before the town with a reading the late %s never gave: %s." % [n.name, src.name, str(contest.get("why", ""))],
			{"lie": true, "use": "relay_contest", "dead": src.id, "teller": n.id})
	else:
		w.dlog.think(c.id, "relay", "Told the town the late %s told them otherwise than %s says." % [src.name, n.name], {"src": src.id, "contests": n.id})
	w.dlog.add("relay_contest", c.id, n.id, {"dead": src.id, "night": rday, "role": str(alt.get("role", "")), "contester_evil": c.is_evil(),
		"relay_true": relay_true, "sided": tally},
		"%s answered %s's telling of the late %s's reading; the town sided with %s %d, with %s %d, with neither %d." % [c.name, n.name, src.name, n.name, tally["teller"], c.name, tally["contester"], tally["neither"]])

## Has this reading of src already been told to the whole town?
static func _reading_public(w, src, e: Dictionary) -> bool:
	for own in src.info_log:
		if Gifts.night_key(own) == Gifts.night_key(e):
			return src.claim_public and bool(own.get("shared", false))
	return false

static func _volunteer_night_sightings(w, n, lines: Array, facts: Array, bump: float = 0.0) -> void:
	if n.silenced: return
	# A scripted case's lie (the tutorial: Dorian's made-up sighting of Constance), told first.
	var sb: Dictionary = load("res://sim/scripted_case.gd").meeting_sighting(w, n)
	if not sb.is_empty() and not n.told_to.has(_town_sighting_key(n, sb)) and w.by_id.has(sb.who):
		w.evil_plan["fake_sightings"]["%s:%d" % [n.id, int(sb.day)]] = sb
		var srep = sighting_report(w, n, sb, int(sb.day))
		n.told_to[_town_sighting_key(n, sb)] = true
		var sgroups: Array = []
		_add_observation(sgroups, srep.observation)
		facts.append(srep.fact)
		lines.append_array(_observation_lines(n, sgroups, "town", "volunteer", not lines.is_empty()))
		w.dlog.think(n.id, "lie", "Told the town a made-up sighting of %s, as the scripted case has it." % w.by_id[sb.who].name, {"lie": true})
		Evil.note_told_sighting(w, n, sb)
	if n.is_evil():
		Evil.back_walking_claim(w, n)  # its Demon's walking story, told already (Michael, Dec 22)
	var score = indiscretion(n) + trait_of(n, "confidence")
	var panic = paranoia(w, n)
	# bump: being called on by the Demonologist ("Call on") lowers the bar a little.
	var threshold = Tuning.Meeting.VOLUNTEER_SIGHTING_BASE - panic + _testimony_sighting_bar(w, n) - bump
	w.observe_decision(n, "volunteer_night_sightings", score >= threshold, {"score": score, "threshold": threshold, "comparison": ">=",
		"inputs": {"discretion": trait_of(n, "discretion"), "confidence": trait_of(n, "confidence"), "paranoia": panic, "composure": trait_of(n, "composure")},
		"threshold_parts": {"base": Tuning.Meeting.VOLUNTEER_SIGHTING_BASE, "paranoia": -panic}, "gate": "Indiscretion + Confidence threshold; eligible untold sightings still require disclosure/cover checks; no random draw"})
	if score < threshold: return
	var groups: Array = []
	var hanged: Dictionary = {}   # someone hanged on an earlier day -> what's said of them, on its own
	var told: Array = []
	for b in n.beliefs:
		if b.get("kind", "") != "saw" or b.get("phase", -1) != C.NIGHT or b.get("day", -1) < 0 or b.day >= w.day or not w.by_id.has(b.get("who", "")): continue
		if n.told_to.has(_town_sighting_key(n, b)) or not _public_sighting_allowed(w, n, b): continue
		var report = sighting_report(w, n, b, b.day)
		n.told_to[_town_sighting_key(n, b)] = true
		told.append(b)
		MindWithheld.note_shared(w, n, {"role": "", "day": int(b.day)}, "public")  # a sighting held back from a Call on, now told
		var seen = w.by_id[b.who]
		var gone: bool = not seen.alive and str(seen.death_cause) == "executed" and int(seen.death_day) < w.day and int(b.day) < int(seen.death_day)   # not their face, seen since
		_add_observation(hanged.get_or_add(seen.id, []) if gone else groups, report.observation)
		facts.append(report.fact)
		w.dlog.add("volunteer_sighting", n.id, b.who, {"night": b.day, "block": b.block, "score": score, "threshold": threshold})
	lines.append_array(_observation_lines(n, groups, "town", "volunteer", not lines.is_empty()))
	# Someone already hanged gets a lead of its own, so it's plain why it's said now, and it doesn't sound like a defence of them
	# (playtest 90566; the words approved by Michael, Dec 31).
	for id in hanged:
		var lead: Dictionary = say_voiced(n, "sighting_hanged_lead", "We've hanged %s already, but I saw them out one night:" % w.by_id[id].name, {"subject": w.by_id[id].name})
		var said: Array = _observation_lines(n, hanged[id], "town", "volunteer", true)
		for key in ["text", "statement"]:
			if said[0].has(key):
				var rest: String = str(said[0][key])
				var first: String = rest.get_slice(" ", 0)
				if first != "I" and not w.npcs.any(func(o): return first.begins_with(o.name)):
					rest = rest[0].to_lower() + rest.substr(1)   # it goes on from the lead's colon
				said[0][key] = "%s %s" % [lead.get(key, lead.text), rest]
		lines.append_array(said)
	lines.append_array(load("res://sim/borrowed_face.gd").after(w, n, told))

## Who else, as far as n knows, claims `role`: a public claim, or one n heard of (gossip, a
## private claim passed on). Living only.
static func rival_claimants(w, n, role: String) -> Array:
	var out: Array = []
	if role == "":
		return out
	for o in w.living():
		if o == n:
			continue
		var heard: bool = n.known_claims.has(o.id) and str(n.known_claims[o.id].get("role", "")) == role
		if (o.claim_public and o.claimed_role == role) or heard:
			out.append(o.id)
	return out

## Evil whose planned bluff someone else has claimed first, before it has claimed anything,
## drops it for a spare from evil's bluff list (Michael, Nov 19), rather than counterclaim.
## Not if it has already told a fake reading of the old bluff: that's committed. Returns
## whether it switched.
static func switch_taken_bluff(w, n) -> bool:
	# A Revenant-turned townsperson keeps its own gift as its cover: nothing to switch.
	if not n.is_evil() or n.turned or n.claim_public or n.claimed_role != "":
		return false
	var bluff: String = str(w.evil_plan["bluffs"].get(n.id, ""))
	if str(n.dialogue_memory.get("double_claim", {}).get("role", "")) == bluff:
		return false  # a double claim it chose: the rival is the point
	var rivals: Array = rival_claimants(w, n, bluff)
	if rivals.is_empty():
		return false
	if n.info_log.any(func(e): return e.get("fake", false) and e.get("role", "") == bluff and e.get("shared", false)):
		return false
	# Nor once it has told one of the townsfolk of a gift in private, while they never lie about theirs either: "with good townsfolk lying off, we should also
	# prevent evil townsfolk from making that play to keep parity" (Michael, Jan 1, through Seneschal). It's left with a rival, and may keep quiet.
	if not w.good_lies and w.npcs.any(func(o): return o != n and not Evil.is_teammate(w, n, o.id) and str(o.known_claims.get(n.id, {}).get("role", "")) != ""):
		return false
	var used: Array = w.evil_plan["bluffs"].values()
	var told_window: bool = Evil.has_shared_window_sighting(w, n)
	var spares: Array = w.bluffs.filter(func(r): return r not in used and rival_claimants(w, n, r).is_empty() and not (r == "monitor" and told_window) \
		and load("res://sim/heard_records.gd").ruled_out(w, n, str(r), [n.id]) == "")
	if spares.is_empty():
		return false
	var spare: String = str(spares[0])
	_change_bluff(w, n, bluff, spare)
	w.dlog.think(n.id, "bluff_switch", "Bluff taken (%s claimed the %s); switched to the %s." % [w.by_id[rivals[0]].name, C.role_name(bluff), C.role_name(spare)],
		{"from": bluff, "to": spare, "rival": rivals[0], "why": "bluff taken; switched to %s" % spare})
	return true

## Evil drops its planned bluff `old` for `new` before claiming either (Codex on #390): its
## untold fabrications of the old gift go, from its log and from those held back a day, and
## its shadow (its good self) drops their evidence and takes the new gift as its own, with
## its reading cursor moved back past what was removed.
static func _change_bluff(w, n, old: String, new: String) -> void:
	if C.has_role_def(old):
		C.role_def(old).drop_kept(n)
	var cursor: int = int(n.shadow_seen.get("fake", 0)) if n.shadow_seen is Dictionary else 0
	var keep: Array = []
	var removed_before: int = 0
	var dropped: Array = []  # [reading, whether anyone could know of it]
	for i in range(n.info_log.size()):
		var e: Dictionary = n.info_log[i]
		if e.get("fake", false) and e.get("role", "") == old:
			if i < cursor:
				removed_before += 1
			dropped.append([e, Evil._lie_committed(n, i)])
			continue
		keep.append(e)
	n.info_log = keep
	# The end-of-case reveal lists the lies told, so a reading nobody will ever hear leaves it; the log keeps
	# it under its own name (Bailiff, Dec 23: a dropped Lamplighter count was listed as told). Matched by night too:
	# the same count can come up twice, once told (Bailiff on #1326).
	for d in dropped:
		if not d[1]:
			for le in w.dlog.entries:
				if le["type"] == "fake_info" and le["actor"] == n.id and str(le["data"].get("role", "")) == old and str(le["data"].get("text", "")) == str(d[0].get("text", "")) \
						and int(le["data"].get("day", -1)) == int(d[0].get("day", -1)) and le["data"].has("phase") == d[0].has("phase"):
					le["type"] = "fake_info_dropped"
	if n.shadow_seen is Dictionary and n.shadow_seen.has("fake"):
		n.shadow_seen["fake"] = cursor - removed_before
	w.evil_plan["bluffs"][n.id] = new
	if n.shadow != null:
		var s = n.shadow
		var drop: Callable = func(e): return e.get("fake", false) and e.get("role", "") == old
		for e in s.info_log:
			if drop.call(e):
				s.ledger.erase(_mind().info_eid(s.id, e))
		s.info_log = s.info_log.filter(func(e): return not drop.call(e))
		s.applied_info = s.info_log.size()
		s.role = new if C.ROLES.has(new) and C.ROLES[new]["align"] == "good" else ""
	Evil.backfill_start_reading(w, n, new)
	if C.has_role_def(new):
		C.role_def(new).on_taken_as_cover(w, n)

## A Minion's one roll per game on whether it's looking to double-claim at all (Michael, Nov 20).
static func double_claim_draw(w, l) -> float:
	var intent := RandomNumberGenerator.new()
	intent.seed = hash([w.seed_value, l.id, "minion_double_claim_intent"])
	var draw: float = intent.randf()
	# A test can set it, like any decision draw (Codex on #1763).
	if w.decision_draw_override.is_valid():
		return w.decision_draw_override.call(w.day, w.phase, l.id, "minion_double_claim_intent", "", "", draw, 0)
	return draw

## A Minion that hears a claim may take that gift as its own bluff: a deliberate double
## claim (Michael, Nov 19). Never the Demon or a Scion, never once it has claimed, nor if a
## told fake reading commits it to its bluff. Heat (being already implicated, Evil.exposure's
## public talk) makes it a poorer bet. Returns whether it chose to.
static func choose_double_claim(w, l, rival, role: String) -> bool:
	# A real Minion only: a Revenant-turned townsperson is evil but keeps its own gift (Codex on #390).
	if not l.is_evil() or not C.is_minion(l.role) or l.turned or l.id == w.demon_id or l.role == "scion" or l.claim_public or l.claimed_role != "" or l.silenced:
		return false
	if role == "" or C.ROLES.get(role, {}).get("kind", "") == "evil":
		return false
	if role == "monitor" and Evil.has_shared_window_sighting(w, l):
		return false
	if not MartyrDeclare.may_bluff(w, role):
		return false
	# Never against a teammate's claim (Michael's playtest, Nov 22): the double claim is there to
	# discredit a good claimant; against an ally it only hangs one of them.
	if Evil.is_teammate(w, l, rival.id):
		return false
	# Nor once it has told anyone, even in private, that it holds another gift (playtest 51795:
	# the Poisoner had told Lian it was the Registrar).
	if w.npcs.any(func(o): return o != l and not (str(o.known_claims.get(l.id, {}).get("role", "")) in ["", role])):
		return false
	if l.info_log.any(func(e): return e.get("fake", false) and e.get("shared", false)):
		return false
	# One roll per Minion per game, up front (Michael, Nov 20): is it looking to double-claim
	# at all? Then at each claim it hears, heat decides whether it acts: already implicated
	# (Evil.exposure's public talk), it lets the chance pass. Both draws are its own, seeded
	# from the case, so the world's stream moves only when a double claim is made.
	var intent_draw: float = double_claim_draw(w, l)
	if intent_draw >= Tuning.Evil.MINION_DOUBLE_CLAIM_CHANCE:
		return false
	var heat: float = float(Evil.exposure(w, l).get("public_talk", 0.0))
	var p: float = clampf(1.0 - heat, 0.0, 1.0)
	var drng := RandomNumberGenerator.new()
	drng.seed = hash([w.seed_value, w.day, l.id, rival.id, role, "minion_double_claim"])
	var draw: float = drng.randf()
	if w.dlog.live_feed != null and w.dlog.live_feed.enabled:
		w.dlog.decision(l.id, "minion_double_claim", "roll", draw < p, {"mechanism": "probability", "inputs": {"intent": intent_draw, "chance": Tuning.Evil.MINION_DOUBLE_CLAIM_CHANCE, "public_talk": heat}, "probability": p, "draw": draw}, rival.id)
	if draw >= p:
		return false
	var old: String = str(w.evil_plan["bluffs"].get(l.id, ""))
	_change_bluff(w, l, old, role)
	l.dialogue_memory["double_claim"] = {"day": w.day, "rival": rival.id, "role": role}
	w.dlog.think(l.id, "plan", "Will claim the %s too, the gift %s just claimed: a deliberate double claim (heat %.2f)." % [C.role_name(role), rival.name, heat], {"from": old, "to": role, "rival": rival.id})
	return true

static func _public_claim_decision(w, n, bump: float = 0.0) -> String:
	if n.is_evil():
		switch_taken_bluff(w, n)
		load("res://sim/heard_records.gd").weigh_bluff(w, n)
	var role: String = w.evil_plan["bluffs"][n.id] if n.is_evil() else n.role
	# A scripted case (the tutorial) says who claims when.
	var sc_claim = load("res://sim/scripted_case.gd").claims_today(w, n)
	if sc_claim != null:
		w.observe_decision(n, "claim", sc_claim, {"gate": "scripted"})
		return role if sc_claim else ""
	# Someone else claims my gift: the true holder counterclaims at its first chance, this
	# meeting or (silenced, or it heard of the claim elsewhere) the next (Michael, Nov 19).
	if not n.is_evil():
		var rivals: Array = rival_claimants(w, n, role)
		if not rivals.is_empty() and w.good_lies and load("res://sim/bait.gd").holds_back(w, n, rivals):
			w.observe_decision(n, "claim", false, {"gate": "lets_rival_be", "rivals": rivals})
			return ""
		if not rivals.is_empty():
			w.dlog.think(n.id, "counterclaim", "%s claimed my gift (the %s): I come out with it at once." % [", ".join(PackedStringArray(rivals.map(func(r): return w.by_id[r].name))), C.role_name(role)], {"rivals": rivals})
			w.observe_decision(n, "claim", true, {"gate": "counterclaim", "rivals": rivals})
			return role
	# Something its gift brought must be told now (a Veteran's attack; Michael, Dec 31): ahead of any promise to tell the Demonologist first.
	var must: String = C.role_def(role).must_come_out(w, n) if C.has_role_def(role) else ""
	if must != "":
		w.dlog.think(n.id, "lie" if n.is_evil() else "claim", "Comes out as the %s: %s." % [C.role_name(role), must], {"bluff": role, "true_role": n.role, "lie": true} if n.is_evil() else {})
		w.observe_decision(n, "claim", true, {"gate": "must_come_out", "why": must})
		return role
	# A Minion's deliberate double claim, chosen when it heard the rival's claim.
	var dc: Dictionary = n.dialogue_memory.get("double_claim", {}) if n.is_evil() else {}
	if not dc.is_empty() and int(dc.get("day", -1)) == w.day and str(dc.get("role", "")) == role:
		w.dlog.think(n.id, "lie", "Claimed before the town to be the %s, the gift %s had just claimed: a deliberate double claim." % [C.role_name(role), w.by_id[str(dc.rival)].name],
			{"bluff": role, "true_role": n.role, "lie": true, "why": "a double claim casts doubt on the rival, and it wasn't yet implicated"})
		w.observe_decision(n, "claim", true, {"gate": "double_claim", "rival": dc.rival})
		return role
	var kind: String = C.ROLES[role]["kind"]
	var parts = {
		"openness": (0.5 - trait_of(n, "privacy")) * Tuning.Meeting.PUBLIC_CLAIM_OPENNESS_SLOPE,
		"pressure": n.pressure * Tuning.Meeting.PUBLIC_CLAIM_PRESSURE_SLOPE * (1.0 - Tuning.Meeting.PUBLIC_CLAIM_COMPOSURE_DAMP * trait_of(n, "composure")),
	}
	# Each gift has its own usual day (RevealTiming; Michael, Dec 29). One without comes out on the old timing, readier each day.
	if not RevealTiming.has(role):
		parts["day"] = Tuning.Meeting.PUBLIC_CLAIM_DAY_SLOPE * (w.day - 1)
		parts["base"] = Tuning.Meeting.PUBLIC_CLAIM_BASE
	C.role_def(role).score_public_claim(w, n, parts)
	var opening: float = _testimony_openness(w, n)
	if opening != 0.0:
		parts["reactive" if opening > 0.0 else "crowd_fade"] = opening
	var silence: float = _silence_bonus(w, n) * RevealTiming.silence_share(role)
	if silence > 0.0:
		parts["silence"] = silence
	# Called on by the Demonologist ("Call on"): a light push, like a little more pressure.
	if bump > 0.0:
		parts["called_on"] = bump * Tuning.Meeting.PUBLIC_CLAIM_PRESSURE_SLOPE * (1.0 - Tuning.Meeting.PUBLIC_CLAIM_COMPOSURE_DAMP * trait_of(n, "composure"))
	# Promised to tell the Demonologist first once protected, or offered them a deal for it
	# today (a vigil, a ward, or keeping it quiet): hold it back until that's settled
	# (triage 3.2: Odette asked for a vigil, then claimed at that evening's meeting).
	# The same 0.7 brings a Warden to own up to the town that the one it guarded was killed (Warden._tell_losses).
	if (n.protect_lock or n.request_day == w.day) and not (n.id in w.meeting.get("nominated", []) or n.pressure >= 0.7 or w.living().size() <= 4):
		w.observe_decision(n, "claim", false, {"gate": "protect_lock_promised_player_first" if n.protect_lock else "offered_player_a_deal_today"})
		return ""
	if w.living().size() <= 4:
		parts["few_left"] = Tuning.Meeting.PUBLIC_CLAIM_FEW_LEFT
	var why = ("Evil cover: publicly claim bluff %s?" % role) if n.is_evil() else ("Publicly reveal true role %s?" % role)
	if decide(w, n, "claim", parts, why):
		if n.is_evil():
			var other: String = CaughtOut.before_claim(w, n)
			role = other if other != "" else role
			w.dlog.think(n.id, "lie", "Claimed before the town to be the %s, as cover." % C.role_name(role), {"bluff": role, "true_role": n.role})
		return role
	return ""

static func _claim_line(n, role: String) -> Dictionary:
	var openers = {
		"warm": "I'll not keep secrets from my neighbours. ",
		"gruff": "Fine. ",
		"formal": "In the interest of the town, I shall be plain. ",
		"nervous": "I-I suppose I have to say it. ",
		"plain": "Here's the truth of it. ",
	}
	var fallback = "%sI am the %s." % [openers.get(n.style, ""), C.role_name(role)]
	return say_voiced(n, "public_claim", fallback, {"role": C.role_name(role)})

## A relayed reading's body with its numbered nights put right for a speaker on `today`:
## the reading's own night is already said up front, so " on night N" for it goes; any other
## night is said the spoken way ("on the second night"). Card text keeps its numbers.
static func relay_body(body: String, reading_day: int, today: int) -> String:
	var re := RegEx.new()
	re.compile(" on night (\\d+)")
	var out: String = ""
	var cursor: int = 0
	for m in re.search_all(body):
		out += body.substr(cursor, m.get_start() - cursor)
		var nd: int = int(m.get_string(1))
		if nd != reading_day:
			out += " " + C.spoken_when(nd, today)
		cursor = m.get_end()
	out += body.substr(cursor)
	return C.natural_nights(out)

## Construct the exact public-facing report before a presentation layer touches it.
static func _info_intent(w, n, e: Dictionary, audience: String = "player") -> Dictionary:
	if str(e.get("role", "")) in ["gainsayer", "coroner", "nightwatch"]:
		# Each voice says it its own way, whole (Michael, Dec 24 and 25; docs/design/gainsayer_lines.md and coroner_lines.md). The card keeps the plain text.
		var own: String = C.role_def(str(e.role)).voiced_reading(w, n, e, audience)
		if own != "":
			return {"kind": "report", "statement": own, "event_id": info_eid(n.id, e), "own_line": true}
	var spoken: String = C.spoken_when(e["day"], w.day)
	var when = spoken[0].to_upper() + spoken.substr(1)
	var body: String = reading_body(str(e["text"]))
	if body.begins_with("I have given my life over"):
		# Led by when it happened, the Martyr's choice is told in the past (Coroner, 51795).
		body = "I gave my life over" + body.substr("I have given my life over".length())
	if body.contains(C.spoken_day(int(e["day"]))):
		# The reading already says which day (the Augur's "…the morning or afternoon of the
		# second day"; Michael, Nov 19): a lead naming the evening would read as when it happened.
		var said: String = "%s." % (body[0].to_upper() + body.substr(1))
		if str(e.get("role", "")) == "augur":
			# Each voice says it its own way: augur_reading_hot / _warm / _cold, with {phase},
			# {building} and {day} (Michael, Nov 28). The card keeps the canonical text.
			said = Dialogue.voice_line(n.id, "augur_reading_" + str(e.get("data", {}).get("level", "cold")), said, C.role_def("augur").reading_slots(e.get("data", {}), int(e["day"])))
		return {"kind": "report", "statement": said, "event_id": info_eid(n.id, e)}
	if e.has("phase"):
		when = ("This " + C.PHASES[e["phase"]].to_lower()) if e["day"] == w.day else "On %s, in the %s" % [C.spoken_day(int(e["day"])), C.PHASES[e["phase"]].to_lower()]
	elif body.ends_with(" " + spoken) and not _possessive_night(body, spoken):
		body = body.substr(0, body.length() - spoken.length() - 1) # the lead already says when
	if str(e.get("role", "")) == "confessor":
		body = C.role_def("confessor").without_night(body)
	return {"kind": "report", "statement": "%s, %s." % [when, Dialogue._continue_after(when + ",", body)], "event_id": info_eid(n.id, e)}

## Whether the reading's closing "last night" is someone's own ("home on their last night", the
## Medium's): not the night it happened, so the lead's "Last night" doesn't replace it. Stripping
## it cut the line off at "their" (playtest 35941, U13).
static func _possessive_night(body: String, spoken: String) -> bool:
	for p in ["their", "his", "her", "my", "our"]:
		if body.ends_with(" %s %s" % [p, spoken]):
			return true
	return false

## A reading's text as a clause: no closing punctuation (the sentence adds its own).
static func reading_body(text: String) -> String:
	var body: String = text.strip_edges()
	while body.length() > 0 and body[body.length() - 1] in [".", "!", "?"]:
		body = body.substr(0, body.length() - 1)
	return body

static func info_line(w, n, e: Dictionary, audience: String = "player", speech_act: String = "answer") -> Dictionary:
	var approved = _info_intent(w, n, e, audience)
	if approved.get("own_line", false):
		return info_lines(w, n, [e], audience, false, speech_act)[0]
	return voiced(n, "report", approved["statement"], approved["event_id"], {"audience": audience, "speech_act": speech_act})

## A batch of readings is one uninterrupted speech turn. Each report remains an
## independent line and fact; only its introduction/connective is turn-aware.
static func info_lines(w, n, entries: Array, audience: String = "player", preceded: bool = false, speech_act: String = "answer") -> Array:
	var approved: Array = []
	for e in entries:
		approved.append(_info_intent(w, n, e, audience))
	var rendered: Array = Dialogue.compose_turn(n.id, approved,
		{"audience": audience, "speech_act": speech_act, "trust": n.trust, "pressure": n.pressure}, n.dialogue_memory, preceded)
	var lines: Array = []
	for part in rendered:
		lines.append(say(n, part["text"]))
	return lines

static func info_fact(w, n, e: Dictionary) -> Dictionary:
	var subj: Array = Gifts.subjects(e)
	var d: Dictionary = e["data"]
	var f = {"kind": "info", "subject": subj, "source": n.id, "day": e["day"], "role": e["role"], "data": d.duplicate(),
		"text": "%s (as %s, %s %d): %s." % [n.name, C.role_name(e["role"]), "day" if e.has("phase") else "night", e["day"], reading_body(str(e["text"]))]}
	if e.has("phase"):
		f["phase"] = e["phase"]
	if e.get("late", false):
		f["late"] = true   # kept back when the rest was told: the board shows the two together
	return f

# ---------------------------------------------------------------- citing reasons

## Where n's current reason for suspecting t stands. Returns {why, kind, entry, strength}:
##   kind "none"    no reason on record (vibes);
##        "public"  the town already knows it (or it reveals nothing of n's gift);
##        "player"  n's own reading, told to the player privately but not to the town;
##        "private" n's own reading, told to nobody.
## An NPC may only cite what the audience already has; a private reason has to be claimed
## first (see _accuse_tier). Reasons come from the shared model's attribution
## (case_against), so their provenance is the evidence itself, not its wording.
static func reason_status(w, n, t_id: String) -> Dictionary:
	var mind = n.shadow if n.is_evil() and n.shadow != null else n
	if mind.workshop_state.get("active", false):
		var ranked: Array = _nomination().case_against(w, n, t_id, 1)
		if not ranked.is_empty():
			var top: Dictionary = ranked[0]
			var resolved = {"why": top["why"], "kind": top["kind"], "entry": top["entry"], "strength": top["strength"], "eid": top.get("eid", ""), "cards": top.get("cards", [])}
			if top.has("channel"):
				resolved["channel"] = top["channel"]
			if top.has("src"):
				resolved["src"] = top["src"]
			return resolved
		return {"why": "", "kind": "none", "entry": {}, "strength": 0.0, "eid": ""}
	# Before a mind's first shared refresh it has no reasons yet (the legacy sus_why
	# provenance this used to fall back to is gone, purge phase 4).
	return {"why": "", "kind": "none", "entry": {}, "strength": 0.0, "eid": ""}

## The reason n may give for suspecting t to this audience ("town" or "player"), or "" if
## the only reason they have is one the audience hasn't been told.
static func citable_reason(w, n, t_id: String, audience: String = "town") -> String:
	var rs = reason_status(w, n, t_id)
	if rs["kind"] == "public" or (rs["kind"] in ["player", "shared_player"] and audience == "player"):
		return rs["why"]
	return ""

## What evil can say against t: a lie of the team's already told (Evil.bluff_reason), or else a reason
## borrowed from the town's talk, one its good self would give that the town already has (Michael,
## Dec 18: "evil first borrows a reason from the town's talk about its frame"). "" for neither.
static func _evil_reason(w, n, t) -> String:
	var why: String = Evil.bluff_reason(w, n, t)
	if why != "":
		return why
	why = citable_reason(w, n, t.id, "town")
	if why != "":
		w.dlog.think(n.id, "accuse", "Evil: borrows the town's own reason against %s: \"%s\"." % [t.name, why],
			{"use": "borrowed_reason", "target": t.id})
	return why

## Whether evil, with no reason to give, would accuse t on nothing at all: nobody else has accused t at
## this meeting (it would agree with them instead), it has no told-later reading on t to hint at, and
## the player hasn't told it the same. The free hint (EVIL_HINT_CHANCE) still counts as bare here: it
## stands on nothing either.
static func _bare_for_evil(w, n, t) -> bool:
	if w.meeting.get("accusations", []).any(func(a): return str(a.get("target", "")) == t.id and str(a.get("by", "")) != n.id):
		return false
	if not _unshared_fake_on(n, t.id).is_empty():
		return false
	return PlayerWords.citable(w, n, t.id, "evil").is_empty()

## Evil: an unshared fake reading of theirs that points at t, or {}.
static func _unshared_fake_on(n, t_id: String) -> Dictionary:
	for e in n.info_log:
		if e.get("fake", false) and not e.get("shared", false) and not e.get("quiet", false) and t_id in Gifts.implicated(e) and not Gifts.withdrawn(e):
			return e
	return {}


## A reading someone else told n in private, not yet public: {src, entry}, or {}.
static func _heard_reading(w, n, eid: String) -> Dictionary:
	if not eid.begins_with("info:"):
		return {}
	var parts = eid.split(":")
	if parts.size() < 4 or parts[1] == n.id or not w.by_id.has(parts[1]):
		return {}
	var src = w.by_id[parts[1]]
	for e in src.info_log:
		if info_eid(src.id, e) == eid:
			return {} if e.get("shared", false) or Gifts.withdrawn(e) else {"src": src, "entry": e}
	var kc_readings: Array = n.known_claims.get(src.id, {}).get("readings", [])
	for re in kc_readings:
		if info_eid(src.id, re) == eid:
			return {"src": src, "entry": re}
	return {}

## Passing on, at the meeting, a reading someone told them in private, without naming
## them: "Word reached me from the Seer: …". Gossip, so it counts for much less than the
## claim itself would (C.RELAY_WEIGHT, and through the relayer's credibility), but it
## leaves a trail: there's a Seer, and the relayer knows who. Now and then
## (C.RELAY_CORROBORATE) the source steps forward and confirms it.
static func relay_reading(w, n, src, e: Dictionary, lines: Array, facts: Array) -> void:
	var rn = C.role_name(e["role"])
	var said = C.third_person(reading_body(Gifts.retold_text(w, e)))
	lines.append(say_voiced(n, "meeting_relay_reading", "Word reached me from the %s: %s." % [rn, said], {"role": rn, "reading": said}))
	facts.append({"kind": "accusation", "subject": Gifts.implicated(e), "source": n.id, "relay": true, "role": e["role"],
		"text": "%s says the %s (unnamed) told them: %s." % [n.name, rn, said]})
	for l in w.living():
		if l != n and l != src:
			apply_info(w, l, src, e, C.RELAY_WEIGHT * heard_weight(l, n), n.id, true)
	w.dlog.think(n.id, "relay", "Relays %s's private %s reading without naming them." % [src.id, e["role"]], {"src": src.id})
	if src.alive and not src.silenced and not src.claim_public and w.decision_roll(src, "corroborate_relay", C.RELAY_CORROBORATE, {}, n.id):
		lines.append(say_voiced(src, "relay_claim_authorship", "That was me."))
		for l in w.living():
			if l != n and l != src:
				acknowledge_reading(w, l, src, e, n.id)
		_public_disclosure(w, src, lines, facts)

## The source has explicitly said "That was me" in public. Binding this particular
## anonymous telling is now permitted; unrelated anonymous stories remain unresolved.
static func acknowledge_reading(w, listener, source, entry: Dictionary, teller: String) -> void:
	if listener.is_evil():
		shadow_run(w, listener, func(sh): acknowledge_reading(w, sh, source, entry, teller))
		return
	var eid = info_eid(source.id, entry)
	# An unnamed hearing is kept under its content, not its reader (Nov 28): "That was me" moves
	# it to the named reading.
	var a_eid: String = _mind().anon_reading_eid(entry)
	if not listener.ledger.has(eid) and listener.ledger.has(a_eid):
		var moved: Dictionary = listener.ledger[a_eid]
		listener.ledger.erase(a_eid)
		moved["eid"] = eid
		listener.ledger[eid] = moved
	if not listener.ledger.has(eid):
		return
	var meta: Dictionary = listener.ledger[eid].meta
	var receipts: Dictionary = meta.get("workshop_receipts", {})
	var anonymous = WorkshopLedger.reading(source.id, entry, teller, true)
	if not receipts.has(anonymous.id):
		return
	var paths: Array = receipts[anonymous.id].get("provenance_paths", []).duplicate(true)
	receipts.erase(anonymous.id)
	var named = WorkshopLedger.reading(source.id, entry, teller)
	named["heard_in_public"] = true
	named.provenance.origin_certainty = "public_acknowledgement"
	paths.append(named.provenance.duplicate(true))
	if receipts.has(named.id):
		for path in receipts[named.id].get("provenance_paths", []):
			if path not in paths:
				paths.append(path.duplicate(true))
	named.provenance_paths = paths
	receipts[named.id] = named
	refresh_beliefs(w, listener, " (reading source publicly acknowledged)")

## What going public with their gift would cost n right now (higher = more reluctant):
## gifts that hide from the demon or keep paying off, fear, privacy; less as the game
## wears on or the town thins out. 0 if they've already claimed it.
static func reveal_cost(w, n) -> Dictionary:
	if not load("res://sim/safety_lie.gd").hidden(n):
		return {}
	var role: String = w.evil_plan["bluffs"][n.id] if n.is_evil() else n.role
	var parts = {"privacy": (trait_of(n, "privacy") - 0.5) * Tuning.Meeting.REVEAL_COST_PRIVACY_SLOPE, "base": Tuning.Meeting.REVEAL_COST_BASE}
	C.role_def(role).score_reveal_cost(w, n, parts)
	if _afraid(w, n):
		parts["afraid"] = Tuning.Meeting.REVEAL_COST_AFRAID
	parts["day"] = Tuning.Meeting.REVEAL_COST_DAY_SLOPE * (w.day - 1)
	if w.living().size() <= 4:
		parts["few_left"] = Tuning.Meeting.REVEAL_COST_FEW_LEFT
	return parts

## The four ways a good NPC with a reason to suspect t can speak at the meeting:
##   "silent"  (didn't want to accuse at all; decided by the caller)
##   "generic" no reason to protect: "I don't trust X." with whatever they can cite;
##   "hint"    a reason they won't give yet: "I have a reason to suspect X, but I'm not
##             ready to share it yet.";
##   "reveal"  claim their gift (if not yet claimed) and give the reading.
static func _accuse_tier(w, n, t, s2: float) -> Dictionary:
	var result = _accuse_tier_impl(w, n, t, s2)
	var logged: Dictionary = result.duplicate(true)
	if logged.get("src") is Object:
		logged["src"] = logged["src"].id
	w.dlog.decision(n.id, "public_accusation_disclosure", "outcome", logged,
		{"suspicion": s2, "public": n.claim_public}, t.id)
	return result

static func _accuse_tier_impl(w, n, t, s2: float) -> Dictionary:
	var rs = reason_status(w, n, t.id)
	if rs["kind"] in ["none", "public"]:
		return {"tier": "generic", "why": rs["why"]}
	if rs["kind"] in ["shared_player", "shared_private"]:
		return {"tier": "generic", "why": ""} # A joint private reason is not necessarily their own gift to reveal.
	if rs["kind"] == "relay":
		return {"tier": "relay", "why": "", "src": rs["src"], "entry": rs["entry"], "cards": rs.get("cards", [])}
	if load("res://sim/scripted_case.gd").holds_readings(w, n):
		return {"tier": "hint", "why": "", "eid": rs.get("eid", "")}
	var cost = reveal_cost(w, n)
	var parts = {"strength": (rs["strength"] - Tuning.Meeting.REVEAL_STRENGTH_PIVOT) * Tuning.Meeting.REVEAL_STRENGTH_SLOPE,
		"suspicion": (s2 - Tuning.Meeting.REVEAL_SUSPICION_PIVOT) * Tuning.Meeting.REVEAL_SUSPICION_SLOPE,
		"confidence": (trait_of(n, "confidence") - 0.5) * Tuning.Meeting.REVEAL_CONFIDENCE_SLOPE}
	for k in cost:
		parts["cost_" + k] = -cost[k]
	if decide(w, n, "reveal_to_accuse", parts, "Go public with what points at %s (%s)?" % [t.id, rs["why"]]):
		return {"tier": "reveal", "why": rs["why"], "entry": rs["entry"], "eid": rs.get("eid", "")}
	return {"tier": "hint", "why": "", "eid": rs.get("eid", "")}

## Called at the actual disclosure, including inside a streamed speaker's turn.
## The promise itself still lapses through GameBoard._break_confidences as before.
static func _public_disclosure(w, n, lines: Array, facts: Array, share_readings: bool = true, say_held: bool = true, asked: bool = false) -> void:
	if not n.claim_public and n.dialogue_memory.get("confidence_requested", false):
		lines.append(say_voiced(n, "release_confidence_public", "I've decided the town should hear it."))
		n.dialogue_memory.erase("confidence_requested")
	_go_public(w, n, lines, facts, share_readings, say_held, asked)

## Brings out what its gift showed it, for a reason of its own (`why`): to accuse someone, clear them, or explain itself. Someone standing by a
## safety lie takes it back first (Codex on #1512).
static func _come_forward(w, n, why: String, lines: Array, facts: Array, share_readings: bool = true) -> void:
	if not load("res://sim/safety_lie.gd").come_out(w, n, why, lines, facts, share_readings):
		_public_disclosure(w, n, lines, facts, share_readings)

## Come out with their gift at the meeting (if not already) and share their unshared
## readings with the town. Adds the lines and cards; shared by the claim step and the
## reveal tier of an accusation.
## `asked`: someone called for the readings, so a liar can't leave one out (Evil.recheck_lies).
static func _go_public(w, n, lines: Array, facts: Array, share_readings: bool = true, say_held: bool = true, asked: bool = false) -> void:
	# A scripted case's hold (the tutorial's Seer) covers every public path: testimony, an
	# accusation's reveal, the podium (Codex on #673).
	if share_readings and load("res://sim/scripted_case.gd").holds_readings(w, n):
		share_readings = false
	# Standing by a safety lie, its real readings would give it away: it keeps them until it takes the lie back (Codex on #1512).
	# Asked for the reading its claimed gift would have, it may give harmless ones (Michael, Dec 29); nothing else.
	var made_up: Array = []
	if load("res://sim/safety_lie.gd").standing(n) != "":
		made_up = load("res://sim/safety_lie.gd").readings(w, n) if asked and share_readings else []
		share_readings = not made_up.is_empty()
	var newly_claimed: bool = not n.claim_public
	if not n.claim_public:
		var claim: String = w.evil_plan["bluffs"][n.id] if n.is_evil() else load("res://sim/safety_lie.gd").claim_of(n)
		if w.good_lies:
			n.dialogue_memory["claimed_pressed"] = load("res://sim/safety_lie.gd").pressed(w, n)   # whether anyone was pressing it then (Bait._judge)
		n.claimed_role = claim
		n.claim_public = true
		n.max_tier = maxi(n.max_tier, 3)
		w.public_claims.append({"day": w.day, "who": n.id, "role": claim})
		lines.append(_claim_line(n, claim))
		facts.append({"kind": "claim", "subject": [n.id], "role": claim, "source": n.id,
			"text": "%s publicly claims to be the %s." % [n.name, C.role_name(claim)]})
		for l in w.living():
			if l != n:
				hear_claim(w, l, n.id, claim, Tuning.Mind.PUBLIC_CLAIM_HEARING_WEIGHT, "public")
		if C.has_role_def(n.role) and not n.is_evil() and claim == n.role:
			C.role_def(n.role).on_public_claim(w, n, lines, facts, _mind())
	elif C.has_role_def(n.role) and not n.is_evil() and n.claimed_role == n.role:
		C.role_def(n.role).on_public_update(w, n, lines, facts, _mind())
	if n.is_evil() and C.has_role_def(n.claimed_role):
		# What a real holder would tell of besides readings, on its timing (Codex on #741).
		C.role_def(n.claimed_role).on_bluff_public(w, n, lines, facts, _mind())
	if asked and share_readings and C.has_role_def(n.claimed_role):
		C.role_def(n.claimed_role).tell_kept(w, n, "it was asked outright")  # a Gainsayer's third fact (Michael, Dec 24)
	if share_readings and C.has_readings(n.claimed_role):
		Evil.recheck_lies(w, n)
		var PsychRole = preload("res://sim/roles/psychologist.gd")
		var shared_this_turn: Array = []
		for e in n.info_log:
			if e["shared"] or e.get("disowned", false) or Burdens.withholds_for_beloved(w, n, e) or (not made_up.is_empty() and not e in made_up):
				continue
			if e.get("quiet", false):
				if not asked and not newly_claimed:
					continue
				Evil.tell_quiet(w, n, e)
				e.erase("quiet")
				if n.gift_doubt.get("private", false):
					n.gift_doubt.erase("private")  # it told the player so; now the town hears it too
					n.gift_doubt.erase("said")
				elif asked:
					Evil.blames_turned_gift(w, n, e)
				w.dlog.think(n.id, "lie", "Told the made-up %s reading it would rather have left unsaid, since %s." % [C.role_name(str(e.get("role", ""))), "it was asked for" if asked else "a claim without its readings would look worse"], {"lie": true})
			e["shared"] = true
			Evil.note_told_town(w, n.id, e)  # what evil knows the town heard (Evil.dead_invention; Michael, Dec 20)
			MindWithheld.note_shared(w, n, e, "public")
			var weights = {}
			for x in implicated(e):
				weights[x] = ReasonAttribution.score_reading_entry_in_world(w, n.id, e, x)["strength"]
			w.public_event("reading", implicated(e), n.id, {"weights": weights, "reading": Gifts.identity(n.id, e)})
			w.public_event("clear", Gifts.clears(e), n.id, {Gifts.clears_only(e) + "_only": true} if Gifts.clears_only(e) != "" else {})
			if str(e.get("role", n.claimed_role)) == "nightwatch":
				var nw_day: int = int(e.get("day", -1))
				var nw_blk: String = str(e.get("data", {}).get("block", ""))
				for seen_id in Gifts.seen_out(e):
					n.told_to["town|sighting:%s:%s:%d:%d:%s" % [n.id, str(seen_id), nw_day, C.NIGHT, nw_blk]] = true
			shared_this_turn.append(e)
			# Anyone the reading names who knows it's false about them (caught lying): caught_lying
			# decides per person (a route report by their own nights; an evil reading only when it
			# names them alone).
			for t_id in Gifts.subjects(e):
				if w.by_id.has(t_id):
					load("res://sim/social.gd").caught_lying(w, w.by_id[t_id], n.id, "reading", {"entry": e})
			var pub_fact: Dictionary = info_fact(w, n, e)
			facts.append(pub_fact)
			facts.append_array(PsychRole.companion_facts(w, n, e))
			var is_false_pub: bool = not bool(e.get("true", not e.get("fake", false)))
			var f_why_pub: String = ("lying" if n.is_evil() or e in made_up else "misled") if is_false_pub else ""
			for l in w.living():
				if l != n:
					# Everyone else hears it firsthand too: a reading about others that its own
					# readings prove false costs the teller trust (no rebuttal; Codex on #1000).
					if not (l.id in Gifts.subjects(e)):
						load("res://sim/social.gd").caught_lying(w, l, n.id, "reading", {"entry": e})
					apply_info(w, l, n, e, heard_weight(l, n))
					PsychRole.record_heard(w, l, n.id, pub_fact, is_false_pub, f_why_pub)
		lines.append_array(info_lines(w, n, shared_this_turn, "town", not lines.is_empty(), "volunteer"))
		for e in shared_this_turn:
			if C.has_role_def(str(e.get("role", ""))):
				C.role_def(str(e.role)).after_public_reading(w, n, e, lines, facts, _mind())
		_seer_yes_aside(w, n, shared_this_turn, lines, facts)
		# Also check previously shared "yes" readings on ordinary testimony turns (Codex on #899).
		_seer_late_doubt(w, n, lines, shared_this_turn)
		_say_gift_doubt(w, n, lines, facts)
	elif C.has_readings(n.claimed_role):
		# Out without sharing (last words, a Martyr's declaration, a podium outing, readings held
		# back): a good reader still voices its doubt, if the reading it doubts is one the town
		# already heard (Michael approved, Dec 6: a hidden reader voices it on reveal).
		_seer_late_doubt(w, n, lines)
		_say_gift_doubt(w, n, lines, facts, true)
	if say_held:
		_say_readings_held(n, newly_claimed, lines)

## A claim that comes out without its readings (a podium outing, or a burden keeping them back)
## says so, rather than leaving the claim hanging (Michael, Nov 28). Only on a new claim, and only
## when the gift has readings still unshared. Each voice's own "keeping my readings" line; a
## voice can give the town its own form ("withhold_readings_public").
static func _say_readings_held(n, newly_claimed: bool, lines: Array) -> void:
	if not newly_claimed or not C.has_readings(n.claimed_role):
		return
	if not n.info_log.any(func(e): return not e.get("shared", false) and not e.get("disowned", false)):
		return
	var key: String = "withhold_readings_public" if Dialogue.voice_line(n.id, "withhold_readings_public", "") != "" else "withhold_readings_privacy"
	lines.append(say_voiced(n, key, "What it's shown me, I'll keep to myself for now."))

## Set while an accusation brings out a reading (_seer_yes_aside must not add a second).
static var _accusing_now: bool = false

## A Seer telling a "yes" says what it makes of the pair (Michael, Dec 9, playtest 73881): doubt
## when it believes neither is the Demon, or the one it believes it is. Naming someone is its
## accusation for this meeting (`called_out` stops a second). A bluffer names its scapegoat when
## the pair holds it, and now and then voices the doubt, so neither line marks an honest Seer.
static func _seer_yes_aside(w, n, told: Array, lines: Array, facts: Array) -> void:
	var yes: Array = told.filter(func(e): return str(e.get("role", "")) == "seer" and e["data"].get("yes", false))
	if yes.is_empty() or n.claimed_role != "seer":
		return
	var e: Dictionary = yes.back()
	var pair: Array = e["data"].get("pair", [])
	var named: String = ""
	var doubts: bool = false
	if n.is_evil():
		# A made-up "yes" names its Demon frame (two frames); else the scapegoat, if in the pair.
		var sg: String = Evil.EvilFrames.frame(w, "demon")
		if not sg in pair:
			sg = str(w.evil_plan.get("scapegoat", ""))
		if sg in pair:
			named = sg
		else:
			doubts = w.decision_roll(n, "seer_bluff_doubts_yes", Tuning.Meeting.SEER_YES_BLUFF_DOUBT, {"pair": pair})
			if doubts:
				w.dlog.think(n.id, "lie", "Doubts its own made-up reading aloud, as an honest Seer might.", {"lie": true, "why": "a Seer who only ever trusts its readings looks rehearsed"})
	else:
		var read: Dictionary = _seer_pair_read(n, pair)
		named = str(read.named)
		doubts = bool(read.doubts)
	if doubts:
		e["doubt_voiced"] = true
		lines.append(say_voiced(n, "seer_yes_doubt", "Though I'm not sure either of them is the Demon."))
	elif named != "" and not _accusing_now and w.by_id.has(named) and w.by_id[named].alive and named != n.id \
			and not already_accused(w, n, named) and not Burdens.shields_beloved(n, named):
		var acc: Dictionary = accuse_named(w, n, w.by_id[named], lines, facts)
		if w.meeting is Dictionary:
			w.meeting.get_or_add("called_out", {})[n.id] = true
		lines.append(say_voiced(n, "seer_yes_names", "I think it's %s." % w.by_id[named].name, {"target": w.by_id[named].name}))
		facts.append(acc["fact"])

## What a good Seer makes of a pair it read "yes" on, by its own chance of each being the Demon.
static func _seer_pair_read(n, pair: Array) -> Dictionary:
	var chances: Dictionary = load("res://workshop/demon_candidates.gd").demon_chances_of_npc(n)
	if chances.is_empty() or pair.size() < 2:
		return {"named": "", "doubts": false}
	var a: float = float(chances.get(pair[0], 0.0))
	var b: float = float(chances.get(pair[1], 0.0))
	var hi: float = maxf(a, b)
	var doubts: bool = hi < Tuning.Meeting.SEER_YES_DOUBT_BELOW
	var named: String = str(pair[0]) if a >= b else str(pair[1])
	if hi < Tuning.Meeting.SEER_YES_NAME_FROM or minf(a, b) * 2.0 > hi:
		named = ""
	return {"named": named, "doubts": doubts}

## A Seer who told a "yes" before it came to doubt it says so, once a game, at its next chance to
## speak (Michael, Dec 9).
static func _seer_late_doubt(w, n, lines: Array, just_shared: Array = []) -> void:
	if n.is_evil() or n.role != "seer" or n.claimed_role != "seer" or not n.claim_public or n.dialogue_memory.get("seer_late_doubt", false):
		return
	for e in n.info_log:
		if str(e.get("role", "")) != "seer" or not e.get("shared", false) or e.get("disowned", false) or e.get("doubt_voiced", false) or not e["data"].get("yes", false) or e in just_shared:
			continue
		var pair: Array = e["data"].get("pair", [])
		if pair.size() < 2 or not bool(_seer_pair_read(n, pair).doubts):
			continue
		e["doubt_voiced"] = true
		n.dialogue_memory["seer_late_doubt"] = true
		var names: Array = pair.map(func(p): return w.by_id[p].name if w.by_id.has(p) else str(p))
		lines.append(say_voiced(n, "seer_yes_doubt_late", "I read %s and %s as a yes, but I'm no longer sure either of them is the Demon." % names, {"a": names[0], "b": names[1]}))
		w.dlog.think(n.id, "self_doubt", "Tells the town it no longer believes its reading's pair holds the Demon.", {"pair": pair})
		return

## "My gift may have been turned" (BACKLOG, Michael, Nov 17-18), said once to the town by a
## public claimant who has it waiting (`n.gift_doubt`): a boxed-in liar
## (Evil._boxed_in_gift_doubt), one made to tell a lie it was keeping quiet
## (Evil.blames_turned_gift), or a good reader (_good_gift_doubt). It is the teller's own word that its gift may have failed;
## listeners read it as honest doubt about all of that teller's readings.
## `told_only`: said only by a good reader whose doubted reading the town has already heard
## (a reveal that shares nothing new: the doubt must point at something said).
static func _say_gift_doubt(w, n, lines: Array, facts: Array, told_only: bool = false) -> void:
	_good_gift_doubt(w, n)
	var gd: Dictionary = n.gift_doubt
	if gd.is_empty() or gd.has("said") or not n.claim_public or n.claimed_role != str(gd.get("role", "")):
		return
	var gd_def = C.role_def(str(gd.get("role", "")))
	if gd_def != null and not gd_def.doubt_means_turned(n, -1):
		return  # a gift nothing can turn (the Veteran's) is never doubted aloud (Michael, Dec 21; playtest 35941)
	if told_only and (n.is_evil() or not _doubted_reading_told(n, int(gd.get("night", -1)))):
		return
	# Avoid only (Michael, Dec 18): a liar keeps its fake doubt to itself while a teammate walked to
	# its block on a night it read, so the town's Poisoner suspicion doesn't fall on its own side. It
	# doesn't time the doubt to frame anyone. Each silence is a choice, logged once a day.
	if n.is_evil():
		var mate: String = Evil.doubt_points_at_team(w, n, str(gd.get("role", "")))
		if mate != "":
			if int(gd.get("held_day", -1)) != w.day:
				gd["held_day"] = w.day
				w.dlog.think(n.id, "plan", "Keeps its 'gift may have been turned' to itself: %s walked to its block on a night it read, and the town would look there for a Poisoner." % w.by_id[mate].name,
					{"use": "doubt_held_for_team", "teammate": mate, "role": str(gd.get("role", ""))})
			return
	gd["said"] = w.day
	var role: String = str(gd["role"])
	lines.append(gift_doubt_line(n))
	# Listeners hear it through the public record (SourceDoubt.derive), not as a card: a new
	# card kind isn't one the Workshop's evidence takes (Lantern, Nov 18).
	w.public_event("self_doubt", [n.id], n.id, {"role": role})
	# Nothing else may be told this turn (the boxed-in liar dropped its reading), so the
	# listeners take it in now, or at the meeting's next refresh (Codex on #245).
	for l in w.living():
		if l != n:
			_mind().refresh_beliefs(w, l, "heard %s say their gift may have been turned" % n.id)
	var why: String = str(gd.get("why", ""))
	if n.is_evil():
		# The reveal lists it with the other lies, with its reason.
		# Michael's wording (Nov 18). The full reason stays in the "plan" entry.
		w.dlog.think(n.id, "lie", "Claimed its gift as the %s might have been turned, to explain away a made-up reading." % C.role_name(role), {"lie": true, "why": why})
	else:
		w.dlog.think(n.id, "self_doubt", "Tells the town its %s gift may have been turned (%s)." % [role, why])

## The words for it: the singular line when there's only the one reading to doubt.
static func gift_doubt_line(n) -> Dictionary:
	if n.gift_doubt.get("first", false):
		return say_voiced(n, "doubt_own_gift_one", "Something seems off about that reading. I fear something might have turned my gift.")
	return say_voiced(n, "doubt_own_gift", "Something seems off about those readings, I fear something might have turned my gift.")

## Whether the reading `n` doubts (its night, or any night for -1) is one it already told the town.
static func _doubted_reading_told(n, night: int) -> bool:
	for e in n.info_log:
		if e.get("shared", false) and not e.get("disowned", false) and (night == -1 or int(e.get("day", -2)) == night):
			return true
	return false

## The good side (BACKLOG "Saying 'my gift may have been turned'" (a), Michael, Nov 17-19): a
## good public claimant that doubts a night of its own readings (SourceDoubt.doubts_own_gift:
## the judge's chance that night's reading was wrong, from its clash with everything else the
## NPC holds, at or above Workshop.SELF_DOUBT_TRIGGER) has it waiting to say, once a game, by
## the same route as the liar. The earliest such night is the one it names.
static func _good_gift_doubt(w, n) -> void:
	if n.is_evil() or not n.claim_public or n.claimed_role != n.role or not n.gift_doubt.is_empty() or not C.has_readings(n.role):
		return
	var SD = load("res://workshop/source_doubt.gd")
	var nights: Array = SD.doubts_own_gift(n).filter(func(x): return C.role_def(n.role).doubt_means_turned(n, int(x)))
	if nights.is_empty():
		return
	var night: int = int(nights[0])
	var doubt: float = float(SD.self_doubt(n).get(night, 0.0))
	var why: String = ("%d%% doubt about all its readings" % int(round(doubt * 100.0))) if night == -1 \
		else ("%d%% doubt about its reading for %s" % [int(round(doubt * 100.0)), C.night_name(night)])
	n.gift_doubt = {"day": w.day, "role": n.role, "why": why, "night": night, "doubt": doubt}
	w.dlog.add("gift_doubt_planned", n.id, "", {"night": night, "doubt": snappedf(doubt, 0.001), "good": true},
		"%s (good, the %s) doubts its own readings enough to say so [%s]" % [n.name, C.role_name(n.role), why])

## Last words are a claim and a spoken suspicion, not a fresh evidence argument.
## Reuse ordinary public claiming without adding the speaker's reading backlog.
static func last_words(w, n) -> Dictionary:
	if n.silenced:
		return {"lines": ["%s tries to speak, but no sound comes. Their voice is still stolen." % n.name], "facts": []}
	var lines: Array = []
	var facts: Array = []
	if load("res://sim/safety_lie.gd").standing(n) != "":
		# For the town's sake, and the record (good_lies.md, section 6). Its readings stay untold, as anyone's do in their last words (Codex on #1512).
		TakeBack.take_back(w, n, n.role, "it's about to hang", lines, facts, "", "", false, false)
	var claim: String = w.evil_plan["bluffs"][n.id] if n.is_evil() else n.role
	var already_claimed: bool = n.claim_public and n.claimed_role == claim
	if n.claim_public and n.claimed_role != claim:
		n.claim_public = false # With nothing to hide, correct their earlier claim.
	# Asked first: coming out can itself bring the kept fact out, without telling it (Bailiff on #1460).
	var kept: bool = C.has_role_def(n.claimed_role) and C.role_def(n.claimed_role).keeps_back(n)
	_public_disclosure(w, n, lines, facts, false, false)   # last words: nothing left to keep back
	# The one thing it told the town it was keeping comes out now, or never (the Gainsayer; Michael, Dec 24).
	if kept:
		C.role_def(n.claimed_role).tell_kept(w, n, "these are its last words", "last")
		_go_public(w, n, lines, facts, true, false)
	# A Martyr who just declared has said what it is (Michael's review of playtest 73881).
	var just_declared: bool = str(w.meeting.get("martyr_declared", {}).get("by", "")) == n.id
	if lines.is_empty() and not just_declared:
		if already_claimed:
			lines.append(say_voiced(n, "gallows_confirm_role", "As I've said, I am the %s." % C.role_name(claim), {"role": C.role_name(claim)}))
		else:
			lines.append(_claim_line(n, claim))
		facts.append({"kind": "claim", "subject": [n.id], "role": claim, "source": n.id,
			"text": "%s publicly claims to be the %s." % [n.name, C.role_name(claim)]})
	var suspect = ""
	if n.is_evil():
		suspect = Evil.EvilFrames.push_target(w, false, n.id)
	else:
		var ranked: Array = ranked_suspects(w, n)
		if not ranked.is_empty(): suspect = ranked[0].id
	if suspect != "" and w.by_id.has(suspect) and w.by_id[suspect].alive and suspect != n.id:
		lines.append(say_voiced(n, "gallows_parting_suspect", "I still suspect %s." % w.by_id[suspect].name, {"suspect": w.by_id[suspect].name}))
	return {"lines": lines, "facts": facts}

## Whether one of `n`'s teammates has publicly accused `target` today (at the meeting or in public).
static func _mate_accused_today(w, n, target: String) -> bool:
	var by_mate: Callable = func(by: String) -> bool:
		return by != n.id and w.by_id.has(by) and w.by_id[by].is_evil()
	if w.meeting is Dictionary and w.meeting.get("accusations", []).any(func(a): return str(a.get("target", "")) == target and by_mate.call(str(a.get("by", "")))):
		return true
	return w.public_log.any(func(ev): return int(ev.get("day", -1)) == w.day and str(ev.get("kind", "")) == "accusation" and target in ev.get("subjects", []) and by_mate.call(str(ev.get("by", ""))))

static func _public_accusation(w, n, lines: Array = [], facts: Array = []):
	if n.silenced:
		return null
	if w.meeting is Dictionary and w.meeting.get("called_out", {}).has(n.id):
		return null # A Seer who named someone with its reading has made its accusation (Michael, Dec 9).
	var t = null
	var s2 = 0.0
	var why = ""
	if n.is_evil():
		# The frame evil is pushing: the Minion frame early, the Demon frame from five alive.
		var sg: String = Evil.EvilFrames.push_target(w, false, n.id)
		if sg == "" or not w.by_id[sg].alive or w.day < 2:
			return null
		# Two evil voices don't speak against the same frame on the same day (two frames, section 6):
		# if a teammate already has, the other frame, if no teammate has spoken against it either.
		if _mate_accused_today(w, n, sg):
			var o: String = Evil.EvilFrames.brake(w, Evil.EvilFrames.other_frame(w, sg, n.id), n.id) # The speaker never falls back onto itself (Codex on #1107).
			if o == "" or not w.by_id[o].alive or _mate_accused_today(w, n, o):
				w.dlog.think(n.id, "accuse", "Evil: a teammate already spoke against %s today; it holds its tongue." % w.by_id[sg].name)
				return null
			w.dlog.think(n.id, "accuse", "Evil: a teammate already spoke against %s today; it speaks against %s instead." % [w.by_id[sg].name, w.by_id[o].name])
			sg = o
		var planter_id: String = str(w.evil_plan.get("daily_planter", ""))
		var earlier_sg: Array = w.meeting.get("accusations", []).filter(func(a): return a.get("target", "") == sg)
		if planter_id != "" and n.id != planter_id and not earlier_sg.is_empty():
			var good_spoke: bool = earlier_sg.any(func(a): return w.by_id.has(a.get("by", "")) and not w.by_id[a["by"]].is_evil())
			if not good_spoke:
				good_spoke = w.public_log.any(func(ev): return int(ev.get("day", -1)) == w.day and ev.get("kind", "") in ["accusation", "reading"] and sg in ev.get("subjects", []) and w.by_id.has(ev.get("by", "")) and not w.by_id[ev["by"]].is_evil())
			if not good_spoke:
				w.dlog.think(n.id, "accuse", "Evil patience: waits for a good voice against %s before echoing teammates." % sg)
				return null
		t = w.by_id[sg]
		s2 = 0.8
		why = _evil_reason(w, n, t)
		if why == "" and _bare_for_evil(w, n, t) and w.decision_roll(n, "evil_bare_accuse_hold", Tuning.Evil.BARE_ACCUSE_HOLD, {}, t.id):
			# With nothing to say against its frame, evil sometimes holds its tongue rather than
			# accuse on "something's off" alone (Michael, Dec 18: evil at about 1.5 times good's
			# rate of bare accusations, replacing the Nov 22 "about 10% fewer").
			w.dlog.think(n.id, "accuse", "Evil: nothing to say against %s that the town would take; it holds its tongue today." % t.name,
				{"use": "bare_accuse_held", "target": t.id})
			return null
	var acc_resent: float = 0.0
	if not n.is_evil():
		var ranked = ranked_suspects(w, n)
		if ranked.is_empty():
			return null
		ranked.sort_custom(func(a, b):
			var sa: float = susp(n, a.id) + _mind().resentment_toward(w, n, a.id)
			var sb: float = susp(n, b.id) + _mind().resentment_toward(w, n, b.id)
			return sa > sb)
		# A Martyr doesn't accuse someone it would die for (MartyrDeclare.spares): its next suspect instead.
		# Every one of them, not only the first: its beloved may go next, below (Codex on #913).
		if MartyrDeclare.spares(w, n, ranked[0].id):
			w.observe_decision(n, "accuse", false, {"gate": "Martyr: won't accuse someone it would die for"}, ranked[0].id)
		ranked = ranked.filter(func(o): return not MartyrDeclare.spares(w, n, o.id))
		if w.good_lies:
			ranked = ranked.filter(func(o): return not load("res://sim/bait.gd").spares(w, n, o.id))
		# Under the spell, not its beloved: it looks to its next suspect instead.
		if not ranked.is_empty() and Burdens.shields_beloved(n, ranked[0].id):
			w.observe_decision(n, "accuse", false, {"gate": "Unrequited: won't accuse its beloved while the spell holds"}, ranked[0].id)
			ranked = ranked.slice(1)
		if ranked.is_empty():
			return null
		t = ranked[0]
		s2 = susp(n, t.id)
		acc_resent = _mind().resentment_toward(w, n, t.id)
		if s2 < Tuning.Meeting.GOOD_ACCUSE_MIN_SUSP and _first_pass(w):
			w.observe_decision(n, "accuse", false, {"gate": "below the accusation floor in the first pass", "suspicion": s2, "floor": Tuning.Meeting.GOOD_ACCUSE_MIN_SUSP}, t.id)
			return null
	if already_accused(w, n, t.id):
		return null # They've said it at this meeting already; once is enough.
	var parts = {"suspicion": (s2 - Tuning.Meeting.ACCUSE_SUSPICION_PIVOT) * Tuning.Meeting.ACCUSE_SUSPICION_SLOPE, "confidence": (trait_of(n, "confidence") - 0.5) * Tuning.Meeting.ACCUSE_CONFIDENCE_SLOPE,
		"pressure_deflect": n.pressure * Tuning.Meeting.ACCUSE_PRESSURE_DEFLECT}
	if acc_resent > 0.0:
		parts["resentment"] = acc_resent * Tuning.Meeting.ACCUSE_RESENTMENT_SLOPE
	var acc_opening: float = _testimony_openness(w, n)
	if acc_opening != 0.0:
		parts["reactive" if acc_opening > 0.0 else "crowd_fade"] = acc_opening
	var acc_silence: float = _silence_bonus(w, n)
	if acc_silence > 0.0:
		parts["silence"] = acc_silence
	if not decide(w, n, "accuse", parts, "Publicly accuse %s?" % t.id):
		return null
	return _accusation_body(w, n, t, s2, why, lines, facts)

## A public accusation of a chosen target (a supporter piling on in Step 4): the same
## voice as `_public_accusation` without its own choice of target or decision to speak.
static func accuse_named(w, n, t, lines: Array, facts: Array) -> Dictionary:
	var why: String = _evil_reason(w, n, t) if n.is_evil() else ""
	var s2: float = 0.8 if n.is_evil() else susp(n, t.id)
	return _accusation_body(w, n, t, s2, why, lines, facts)

## What they can say for an accusation: a reason the town already has, a hint at one
## they're keeping back, or their gift and its reading brought out now.
static func _accusation_body(w, n, t, s2: float, why: String, lines: Array, facts: Array) -> Dictionary:
	var relay_cards: Array = []
	var hint = false
	var hint_src: String = ""
	if n.is_evil():
		# A hinted "private reason" must fit the bluff: a gift that gives readings, with a
		# fake one ready that points at the target, or (sometimes) none yet, as a free bluff
		# they'll decline to back up if asked.
		var bluff: String = w.evil_plan["bluffs"].get(n.id, "")
		var fake_on_t: Dictionary = _unshared_fake_on(n, t.id)
		if why == "" and C.has_readings(bluff) and (not fake_on_t.is_empty() or w.decision_roll(n, "hint_without_reading", C.EVIL_HINT_CHANCE, {}, t.id)):
			hint = true
			if not fake_on_t.is_empty():
				hint_src = info_eid(n.id, fake_on_t)
		w.dlog.think(n.id, "lie", ("Accused %s, evil's scapegoat, before the town, %s." % [t.name, "citing a reason they wouldn't share" if hint else ("citing \"%s\"" % why) if why != "" else "with no reason given"]))
	else:
		var tier = _accuse_tier(w, n, t, s2)
		if tier["tier"] == "reveal":
			# This is already their accusation: the reading it brings out doesn't name a second.
			_accusing_now = true
			_come_forward(w, n, "its gift points at %s" % t.name, lines, facts)
			_accusing_now = false
		elif tier["tier"] == "relay":
			relay_reading(w, n, tier["src"], tier["entry"], lines, facts)
			relay_cards = tier.get("cards", [])
		hint = tier["tier"] == "hint"
		hint_src = str(tier.get("eid", ""))
		why = tier["why"]
		w.dlog.think(n.id, "accuse_tier", "Accuses %s: %s%s." % [t.id, tier["tier"], (" (" + why + ")") if why != "" else ""])
	if hint:
		n.hints[t.id] = {"day": w.day, "src": hint_src}
	var had: String = why
	why = Evil.cite(w, n, why)
	if not hint:
		_nomination().recall_cited(w, n, t.id, [why], relay_cards)
	if not hint and why.begins_with("I saw"):
		_append_accusation_sighting(w, n, t, why, lines, facts)
	var prev_target: String = w.stances.get(n.id, {}).get("target", "")
	w.stances[n.id] = {"target": t.id, "day": w.day, "hint": hint}
	for l in w.living():
		refresh_consensus(w, l, t.id)
		if prev_target != "" and prev_target != t.id:
			refresh_consensus(w, l, prev_target)
	# Scrutiny rises with each voice, but less for each one that only joins in.
	var earlier: Array = w.meeting.get("accusations", []).filter(func(a): return a["target"] == t.id)
	t.pressure += Tuning.Meeting.ACCUSE_PRESSURE_BASE * pow(Tuning.Meeting.ACCUSE_PRESSURE_DECAY, earlier.size())
	w.public_event("accusation", [t.id], n.id)
	# Being accused in front of the town costs the accuser some of the target's trust (Oct 30).
	ValueTally.set_npc(t, n.id, clampf(t.npc_trust.get(n.id, 0.5) - Tuning.Social.TRUST_ACCUSED_ME, 0.0, 1.0), "accused me")
	load("res://sim/social.gd").backing_trust(w, t.id, n.id, "accused %s, whom I suspect too" % t.id)
	var line: Dictionary
	var kind: String = ""  # for the log only: bare, reason, echo, agree, hint or player_word
	var reasoned: bool = false  # a reason actually said, new at this meeting (the silence check)
	# Agreeing needs someone else to agree with (a speaker who interjects can come round again).
	var others_earlier: Array = earlier.filter(func(a): return a.get("by", "") != n.id and w.by_id.has(a.get("by", "")))
	if not others_earlier.is_empty():
		# Someone already said it: agree rather than restate their grounds. Only grounds of
		# their own (their reading, what they saw) are worth adding.
		var first = w.by_id[others_earlier[0]["by"]]
		var own = why.begins_with("my own") or why.begins_with("I ")
		reasoned = own and not hint
		var canonical_extra = " I have my own reason, but I'm not ready to share it yet." if hint else ((" " + why[0].to_upper() + why.substr(1) + ".") if own else "")
		var voiced_extra = (" " + Dialogue.voice_line(n.id, "nomination_held_reason", "I have my own reason, but I'm not ready to share it yet.")) if hint else canonical_extra
		var canonical_agree = "I agree with %s about %s.%s" % [first.name, t.name, canonical_extra]
		var voiced_agree = Dialogue.voice_line(n.id, "meeting_agree_accuse", "I agree with %s about %s." % [first.name, t.name], {"accuser": first.name, "target": t.name}) + voiced_extra
		line = {"speaker": n.id, "name": n.name, "text": voiced_agree, "statement": canonical_agree}
		kind = "agree"
	elif hint:
		kind = "hint"
		line = say_voiced(n, "meeting_accuse_hint", "I have a reason to suspect %s, but I'm not ready to share it yet." % t.name, {"target": t.name})
	else:
		# How it's said (sim/spoken_reason.gd): what really did it. Everything decided above, and whether this counts as something new
		# at the meeting (`reasoned`), goes by the reason itself.
		var grounds: String = why
		if grounds != "" or PlayerWords.citable(w, n, t.id, "evil").is_empty():
			why = _spoken(w, n, t, grounds, "town", had)
		if grounds != "":
			var given: String = "reason:" + (grounds[0].to_upper() + grounds.substr(1)).trim_suffix(".")
			reasoned = _said_by_other(w, n, given) == ""
			_note_said(w, n, given)
		var reason_s: String = (why[0].to_upper() + why.substr(1)).trim_suffix(".") if why != "" else ""
		var tail = (" " + reason_s + ".") if why != "" else " Something's off about them."
		var canonical_accuse = "I don't trust %s.%s" % [t.name, tail]
		if why != "":
			var echo_of: String = _said_by_other(w, n, "words:" + reason_s)
			if echo_of != "":
				# The same grounds, already given at this meeting: point back rather than recite.
				# Mid-sentence, the reason keeps its own first letter: lower-case as written, or a
				# name's capital (Herald: "As Agnes said, bartholomew's reading").
				var lc: String = why.trim_suffix(".")
				kind = "echo"
				line = say_voiced(n, "meeting_accuse_reason_echo", "I don't trust %s either. As %s said, %s." % [t.name, w.by_id[echo_of].name, lc],
					{"target": t.name, "speaker": w.by_id[echo_of].name, "reason": lc})
			else:
				kind = "reason"
				line = say_voiced(n, "meeting_accuse_reason", canonical_accuse, {"target": t.name, "reason": reason_s})
			_note_said(w, n, "words:" + reason_s)
		elif not PlayerWords.citable(w, n, t.id, "evil").is_empty():
			# No reason of its own to give, but the Demonologist told it the same: it says so before the
			# town, and the player's word is on everyone's record (NPC questions stage 3; Michael, Dec 17).
			kind = "player_word"
			line = say_voiced(n, "meeting_accuse_player_word", "I don't trust %s. The Demonologist told me as much, in private." % t.name, {"target": t.name})
			PlayerWords.cited(w, n, t.id, "evil")
		else:
			kind = "bare"
			line = say_voiced(n, "meeting_accuse_vibes", canonical_accuse, {"target": t.name})
	if w.meeting.has("accusations"):
		w.meeting["accusations"].append({"by": n.id, "target": t.id})
	Evil.note_said(w, n, t.id, "against")
	# The kind of accusation said, for the sweep's bare-accusation count (Michael, Dec 20; #1106's
	# 1.5x target). Log only.
	w.dlog.add("accusation_line", n.id, t.id, {"kind": kind, "evil": n.is_evil()})
	var text = ("%s publicly accused %s, hinting at a private reason they won't share yet." if hint else "%s publicly accused %s.") % [n.name, t.name]
	return {"line": line, "reasoned": reasoned,
		"fact": {"kind": "accusation", "subject": [t.id], "source": n.id, "text": text, "hint": hint}}

## n has already accused t at the current meeting (testimony or a supporter's pile-on).
static func already_accused(w, n, t_id: String) -> bool:
	return w.meeting.get("accusations", []).any(func(a): return a.get("by", "") == n.id and a.get("target", "") == t_id)

## Who else (living, not n) already said this at the current meeting, or "".
static func _said_by_other(w, n, key: String) -> String:
	var by: String = str(w.meeting.get("said", {}).get(key, ""))
	return by if by != "" and by != n.id and w.by_id.has(by) else ""

## Remember the first speaker of a line at this meeting (the meeting dict resets daily).
static func _note_said(w, n, key: String) -> void:
	if not w.meeting.has("said"):
		w.meeting["said"] = {}
	if not w.meeting.said.has(key):
		w.meeting.said[key] = n.id

## The words for a reason against `t` (SpokenReason.of). `had`: their reason before Evil.cite, which drops one now and then for good and evil alike.
## One it dropped stays dropped, or a blank would point at evil (Beadle's review, Dec 28). A lie of evil's own team is said as it is: it isn't
## its good self's. Evil with none to tell gives its good self's, as it does when it accuses (_evil_reason), and leaves it out as often. `slips`: false where a good
## soul's reason never goes through Evil.cite, so evil's isn't dropped either.
static func _spoken(w, n, t, why: String, audience: String = "town", had: String = "", slips: bool = true) -> String:
	var Spoken = load("res://sim/spoken_reason.gd")
	if not Spoken.enabled or (why == "" and had != ""):
		return why
	if n.is_evil():
		var good: String = citable_reason(w, n, t.id, audience)
		if why == "" and good != "":
			if (good.begins_with("my own") and not n.claim_public) or (slips and Spoken.careless(w, n, t.id)):
				return ""
			why = good
		elif why != good:
			return why
	return Spoken.of(w, n, t.id, why, audience)

## A spoken observation must leave the same usable card as asking the witness privately.
static func _append_accusation_sighting(w, n, target, why: String, lines: Array, facts: Array, spoken: Array = []) -> void:
	var candidates: Array = []
	if n.is_evil():
		for key in w.evil_plan.get("fake_sightings", {}):
			var b = w.evil_plan["fake_sightings"][key]
			if key.begins_with(n.id + ":") and b is Dictionary and b.get("who", "") == target.id and Evil.street_story_fits(n, b):
				candidates.append(b)
	else:
		candidates = n.beliefs.filter(func(b): return b.get("kind", "") == "saw" and b.get("who", "") == target.id and b.get("phase", -1) == C.NIGHT)
	candidates = candidates.filter(func(b): return (b.get("how", "street") == "window") if "window" in why else C.block_name(b.get("block", "")) in why)
	# The night the spoken reason names, when it names one: the newest alone gave the town a
	# different night from the one said aloud (playtest 35941, B2: Lian said "the third night",
	# the card said the fourth, and Odette rebutted a night nobody had named).
	var named_night: Array = candidates.filter(func(b): return C.night_name(int(b.get("day", -1))) in why or C.ordinal_night(int(b.get("day", -1))) in why)
	if not named_night.is_empty():
		candidates = named_night
	candidates.sort_custom(func(a, b): return a["day"] > b["day"])
	if candidates.is_empty():
		return
	var seen: Dictionary = candidates[0]
	if n.told_to.has(_town_sighting_key(n, seen)):
		# Already told the town: not a new card, but it is what this nomination accuses
		# them of, so the defence still answers it (playtest 89077: Fenwick, a claimed
		# Warden, pleaded desperation against Nisha's spoken sighting).
		spoken.append(sighting_report(w, n, seen, seen["day"])["fact"])
		return
	n.told_to[_town_sighting_key(n, seen)] = true
	var report = sighting_report(w, n, seen, seen["day"])
	facts.append(report["fact"])

## Peer pressure: what public accusations add to a listener's action score.
## Each accuser counts once (their latest stance), older accusations fade, and
## each further voice adds half as much as the one before, so a chorus can't bury someone.
## The crowd supplies no evidence, source dishonesty or world-prior weight.

static func refresh_consensus(w, l, target: String) -> void:
	if l.is_evil():
		shadow_run(w, l, func(sh): refresh_consensus(w, sh, target))
		return
	if l.id == target or not l.suspicion.has(target):
		return
	var vals: Array = []
	for a in w.stances:
		var st: Dictionary = w.stances[a]
		if st["target"] != target or a == l.id or a == target:
			continue
		var bond: float = l.npc_trust.get(a, 0.5)
		var hint_w = CONSENSUS_HINT if st.get("hint", false) else 1.0
		vals.append(CONSENSUS_BASE * hint_w * (0.5 + bond) * pow(CONSENSUS_FADE, w.day - st["day"]))
	vals.sort()
	vals.reverse()
	var want = 0.0
	for i in range(vals.size()):
		want += vals[i] * pow(0.5, i)
	want = minf(want, CONSENSUS_CAP)
	# Voices raised for them at a trial (M2c supporters) take a little of it back.
	for a in w.defences:
		var df: Dictionary = w.defences[a]
		if df["target"] == target and a != l.id and a != target:
			want -= Tuning.Meeting.VIBES_SWAY * (0.5 + l.npc_trust.get(a, 0.5)) * pow(CONSENSUS_FADE, w.day - df["day"])
	want = maxf(want, 0.0)
	# The town doesn't crowd someone a Martyr's save proved good, whoever still accuses them (playtest 73881).
	if want > 0.0 and w.proven_good(target):
		want = 0.0
	var have: float = l.consensus_pressure.get(target, 0.0)
	if absf(want - have) < 0.002:
		return
	l.consensus_pressure[target] = want
	var what = ("town consensus: %d voice(s) against them" % vals.size()) if want > have else ("town consensus fading (%d older voice(s) against them)" % vals.size())
	w.dlog.think(l.id, "social_pressure", what, {"target": target, "before": have, "after": want})

static func refresh_all_consensus(w) -> void:
	var targets = {}
	for a in w.stances:
		targets[w.stances[a]["target"]] = true
	for a in w.defences:
		targets[w.defences[a]["target"]] = true
	for listener in w.living():
		var mind = listener.shadow if listener.is_evil() and listener.shadow != null else listener
		for target in mind.consensus_pressure:
			targets[target] = true
	for l in w.living():
		for t in targets:
			refresh_consensus(w, l, t)

## Whom a good NPC would nominate now, or null.
static func _good_nomination(w, n, m: Dictionary, block: String):
	var id = w.dlog.decision(n.id, "nomination", "start", null, {"block": block,
		"nominated": m["nominated"], "confidence": trait_of(n, "confidence"),
		"paranoia": paranoia(w, n), "day": w.day})
	var result = _good_nomination_impl(w, n, m, block, id)
	w.dlog.decision(n.id, "nomination", "outcome", result, {}, "", id)
	return result

## Action-only cooloff after a failed vote yesterday, scaled by vote shortfall against threshold.
## Leaves underlying suspicion and yes/no vote evaluations untouched, and tapers out in endgame.
static func nomination_cooloff(w, nominator_id: String, target_id: String) -> float:
	if w.day <= 1:
		return 0.0
	var living_count: int = w.living().size()
	if living_count <= 4:
		return 0.0
	var urgency_mult: float = 0.5 if (living_count == 5 or (w.max_days > 0 and w.day >= w.max_days - 1)) else 1.0
	for i in range(w.public_log.size() - 1, -1, -1):
		var ev: Dictionary = w.public_log[i]
		if ev.get("kind", "") != "vote" or int(ev.get("day", -1)) != w.day - 1:
			continue
		var d: Dictionary = ev.get("data", {})
		if str(d.get("nominee", "")) != target_id:
			continue
		var count: int = int(d.get("count", 0))
		var thr: int = maxi(int(d.get("threshold", 1)), 1)
		if count >= thr:
			return 0.0
		var shortfall: float = clampf(float(thr - count) / float(thr), 0.0, 1.0)
		var prev_by: String = str(d.get("nominator", ""))
		var scale: float = Tuning.Meeting.NOMINATION_COOLOFF_SELF if (nominator_id != "" and prev_by == nominator_id) else Tuning.Meeting.NOMINATION_COOLOFF_ROOM
		return scale * shortfall * urgency_mult
	return 0.0

## How much less ready n is to nominate someone it knows to be good, by its Registrar's match or a
## Martyr's save. Not for a Seer's own "no" (Michael, Dec 22; docs/roles/seer.md, Part 3): that rules out
## only the Demon, so it may still nominate someone it takes for a Minion, and its suspicion has already
## fallen by the part that was about the Demon.
static func own_clear_relief(n, target_id: String) -> float:
	return Tuning.Meeting.NOMINATION_OWN_CLEAR_RELIEF if n.cleared.has(target_id) and str(n.cleared[target_id]) != "demon" else 0.0

static func _nomination_action_score(w, n, target_id: String) -> float:
	var s: float = action_susp(n, target_id) + _mind().resentment_toward(w, n, target_id)
	s -= own_clear_relief(n, target_id)
	s -= nomination_cooloff(w, n.id, target_id)
	return s

static func _good_nomination_impl(w, n, m: Dictionary, block: String, trace_id: int):
	var day_base: float = maxf(Tuning.Meeting.NOMINATION_FLOOR, Tuning.Meeting.NOMINATION_BASE - Tuning.Meeting.NOMINATION_DAY_SLOPE * w.day)
	var conf_term: float = -Tuning.Meeting.NOMINATION_CONFIDENCE_SCALE * (trait_of(n, "confidence") - 0.5) * 2.0
	var para_term: float = -Tuning.Meeting.NOMINATION_PARANOIA_SCALE * paranoia(w, n)
	var thr: float = day_base + conf_term + para_term
	# A near-unanimous vote already has someone on the block (Michael, Dec 6): a rival nomination
	# would never pass, so only a much stronger conviction still makes one. (Evil rescuing its
	# Demon goes through its own path, untouched.)
	var settled: bool = _settled_block(w, m, block)
	var settled_thr: float = thr + (Tuning.Meeting.NOMINATION_SETTLED_DAMP if settled else 0.0)
	var candidates: Array = ranked_suspects(w, n, true)
	candidates.sort_custom(func(a, b):
		var sa: float = _nomination_action_score(w, n, a.id)
		var sb: float = _nomination_action_score(w, n, b.id)
		return sa > sb if not is_equal_approx(sa, sb) else a.id < b.id)
	for t in candidates:
		if t.id in m["nominated"] or t.id == n.id:
			w.dlog.decision(n.id, "nomination", "gate", false,
				{"gate": "already_nominated_or_self"}, t.id, trace_id)
			continue
		# Under the spell, an Unrequited never nominates its beloved (Michael, Dec 4; Steward
		# #695 A1). Its vote stays its own, on purpose.
		if Burdens.shields_beloved(n, t.id):
			w.dlog.decision(n.id, "nomination", "gate", false, {"gate": "unrequited_beloved"}, t.id, trace_id)
			continue
		# Nor a Martyr someone it would die for (Michael, Dec 10).
		if MartyrDeclare.spares(w, n, t.id):
			w.dlog.decision(n.id, "nomination", "gate", false, {"gate": "martyr_would_die_for"}, t.id, trace_id)
			continue
		if w.good_lies and load("res://sim/bait.gd").spares(w, n, t.id):
			w.dlog.decision(n.id, "nomination", "gate", false, {"gate": "lets_rival_be"}, t.id, trace_id)
			continue
		var cooloff: float = nomination_cooloff(w, n.id, t.id)
		var clear_adj: float = -own_clear_relief(n, t.id)
		var resent: float = _mind().resentment_toward(w, n, t.id)
		var role_lean: float = C.role_def(n.role).nomination_lean(w, n)
		var s: float = action_susp(n, t.id) + resent + clear_adj - cooloff + role_lean
		w.dlog.decision(n.id, "nomination", "evaluation", s >= thr, {"score": s, "role_lean": role_lean,
			"raw_suspicion": susp(n, t.id), "town_pressure": action_susp(n, t.id) - execution_priority_contribution(n, t.id) - susp(n, t.id),
			"resentment": resent, "own_clear_adjustment": clear_adj, "nomination_cooloff": -cooloff,
			"shared_execution_priority": execution_priority(n, t.id), "shared_execution_weight": C.SHARED_EXECUTION_PRIORITY_WEIGHT,
			"threshold": thr, "comparison": ">=",
			"threshold_parts": {"day_base": day_base, "confidence": conf_term, "paranoia": para_term}}, t.id, trace_id)
		if s < thr:
			continue
		# Lied about only today (lied_about_me.md §5): it rebuts now and nominates the liar today
		# only if the town already leans against them; otherwise from the next meeting on, once its
		# rebuttal and gossip have had time to work. The normal threshold still applies.
		# A lie caught on an earlier day already made it free to nominate: a new one today doesn't
		# take that back (Codex on #763).
		var lie_days: Array = n.dialogue_memory.get("lied_about_me", []).filter(func(r): return str(r.get("liar", "")) == t.id).map(func(r): return int(r.get("day", -1)))
		var lied_today: bool = not lie_days.is_empty() and lie_days.all(func(d): return d == w.day)
		if lied_today:
			var town: float = town_view_of(w, t.id, [n.id])
			if town < Tuning.Meeting.LIED_NOMINATE_TOWN_MIN:
				w.dlog.decision(n.id, "nomination", "gate", false, {"gate": "lied_same_day_town_cold", "town_view": snappedf(town, 0.001),
					"min": Tuning.Meeting.LIED_NOMINATE_TOWN_MIN}, t.id, trace_id)
				continue
		var block_s: float = (action_susp(n, block) + _mind().resentment_toward(w, n, block)) if block != "" else 0.0
		# One a Martyr would die for on the block isn't someone it would rather see hanged: it may
		# still name another (Argon on #913).
		if block != "" and block_s >= s and not MartyrDeclare.spares(w, n, block):
			w.dlog.decision(n.id, "nomination", "gate", false, {"gate": "prefers_existing_block",
				"block": block, "block_suspicion": block_s, "candidate_score": s}, t.id, trace_id)
			return null  # content with who is already on the block
		# It would nominate them, but fears they're the Revenant: the same cost its vote would weigh
		# (Michael, Dec 15), so it never calls for a hanging it would then refuse. Too unsure to brave
		# the curse, it looks to its next suspect, who must clear its bar on their own. It says so
		# only when the curse alone held it back: after the lie and block gates, and not when the
		# settled block would have stopped it anyway (Codex on #1052).
		var curse_cost: float = _vote().revenant_fear_cost(w, n, t.id)
		if curse_cost > 0.0 and s - curse_cost < thr:
			w.dlog.decision(n.id, "nomination", "gate", false, {"gate": "revenant_curse_fear",
				"score": s, "curse_cost": curse_cost, "threshold": thr}, t.id, trace_id)
			if s >= settled_thr:
				_note_curse_wish(m, n.id, t.id, block, s)
			continue
		# Held back only by the settled block, after every other gate: one who'd rather hang whoever
		# is on the block, or who waits on a same-day lie, wouldn't have nominated anyway, so it
		# mustn't say it wants someone else hanged (Codex on #854).
		if s < settled_thr:
			w.dlog.decision(n.id, "nomination", "gate", false, {"gate": "town_set_on_block", "block": block,
				"block_count": int(m.get("block_count", 0)), "score": s, "threshold": settled_thr}, t.id, trace_id)
			_note_settled_wish(m, n.id, t.id, block, s)
			continue
		return {"nominee": t.id, "by": n.id, "score": s,
			"reason": "suspicion of %s %.2f >= threshold %.2f" % [t.id, s, thr]}
	return null

## Whether the block's vote was near-unanimous: at least NOMINATION_SETTLED_SHARE of the voters
## (the living and the Demonologist) behind whoever is on it.
static func _settled_block(w, m: Dictionary, block: String) -> bool:
	if block == "":
		return false
	var voters: int = w.living().size() + 1
	return float(int(m.get("block_count", 0))) >= Tuning.Meeting.NOMINATION_SETTLED_SHARE * float(voters)


## Whether naming someone else to save evil soul `n`'s teammate on the block would be hopeless: they're a Minion, and the town is that set
## on them. Evil then lets them go rather than break cover for nothing, as a good soul would hold back (Michael, Dec 29; playtest 90566: Greta
## nominated Isobel with Desmond at 8 votes of 10). The Demon it still tries to save, by the Dec 7 decision, and a Minion itself on the
## block may still try anything.
static func _hopeless_rescue(w, n, m: Dictionary) -> bool:
	var block: String = str(m.get("block", ""))
	if block in ["", n.id, w.demon_id] or not w.by_id.has(block) or not w.by_id[block].is_evil() or not _settled_block(w, m, block):
		return false
	w.dlog.think(n.id, "nominate", "Evil: the town is set on hanging %s, so nobody else is named to save them." % block, {"use": "hopeless_rescue", "target": block})
	return true


## Someone who would have nominated `want` but for the settled block: kept so one of them can say
## so (settled_remark), the strongest first.
static func _note_settled_wish(m: Dictionary, by: String, want: String, block: String, score: float) -> void:
	if not m.has("settled_wishes"):
		m["settled_wishes"] = []
	if m["settled_wishes"].any(func(x): return x["by"] == by):
		return
	m["settled_wishes"].append({"by": by, "want": want, "block": block, "score": score})


## A good nominator that would have named `want` but for fearing they're the Revenant (Michael,
## Dec 15): kept so it can say so, once a meeting each (curse_remark). Tied to the block it was
## weighed against: a new block means a new reckoning (Codex on #1052).
static func _note_curse_wish(m: Dictionary, by: String, want: String, block: String, score: float) -> void:
	if not m.has("curse_wishes"):
		m["curse_wishes"] = []
	for x in m["curse_wishes"]:
		if x["by"] == by and x["want"] == want:
			x["block"] = block
			x["score"] = score
			return
	m["curse_wishes"].append({"by": by, "want": want, "block": block, "score": score, "said": false})


## What a nominator held back by the Revenant's curse says (Michael, Dec 15), once a meeting each:
## `by`'s own wish when it is about to nominate someone else, else (`by` "") the strongest unsaid
## wish when nobody nominates. {} if none. An evil member's wish is its good self's, from the
## shadow nomination: it never says it would nominate a teammate.
static func curse_remark(w, by: String = "") -> Dictionary:
	var m: Dictionary = w.meeting
	var wishes: Array = []
	for x in m.get("curse_wishes", []):
		if x["said"] or (by != "" and x["by"] != by):
			continue
		var n = w.by_id.get(x["by"], null)
		var wt = w.by_id.get(x["want"], null)
		if n == null or not n.alive or n.silenced or wt == null or not wt.alive:
			continue
		# Someone else already named them: the curse no longer keeps them from a vote (Codex on #1052).
		if wt.id in m.get("nominated", []) or wt.id == str(m.get("block", "")):
			continue
		# Weighed against an earlier block: whoever is on it now may be one it would rather see
		# hanged, so the curse may no longer be what holds it back (Codex on #1052).
		if str(x.get("block", "")) != str(m.get("block", "")):
			continue
		if n.is_evil() and Evil.is_teammate(w, n, wt.id):
			continue
		wishes.append(x)
	if wishes.is_empty():
		return {}
	wishes.sort_custom(func(a, b): return a["score"] > b["score"] if not is_equal_approx(a["score"], b["score"]) else a["by"] < b["by"])
	var x: Dictionary = wishes[0]
	for y in m["curse_wishes"]:
		if y["by"] == x["by"]:
			y["said"] = true
	var speaker = w.by_id[x["by"]]
	var want_name: String = w.by_id[x["want"]].name
	w.dlog.think(speaker.id, "curse_remark", "Would nominate %s, but fears they are the Revenant." % want_name, {"want": x["want"]})
	# Approved wording (Michael, Dec 15: line A, softened to "could"); per-voice lines in sim/voices.
	return say_voiced(speaker, "nominate_withheld_revenant", "I would name %s, but I fear they could be the Revenant, and their hanging would turn one of us." % want_name, {"want": want_name})


## Once a meeting, when nobody else nominates: one who wanted someone else hanged says so
## ("I think we should be hanging X, but looks like the town is set on Y"), in Michael's own
## words (Dec 7). {} if none.
static func settled_remark(w) -> Dictionary:
	var m: Dictionary = w.meeting
	if m.get("settled_said", false) or m.get("settled_wishes", []).is_empty():
		return {}
	var wishes: Array = []
	for x in m["settled_wishes"]:
		var by = w.by_id.get(x["by"], null)
		var wt = w.by_id.get(x["want"], null)
		# Nor one who has nominated somebody since: that's who they said they wanted (Michael, Dec 29; playtest 90566, note 1: Greta
		# nominated Isobel, then said the town should be hanging Merritt).
		if x["by"] in m.get("nominators", []):
			continue
		if by != null and by.alive and not by.silenced and wt != null and wt.alive and x["block"] == m.get("block", ""):
			# An evil member's wish comes from its good self (the shadow nomination), which never
			# passed evil's own checks: it never says it wants its Demon or a teammate hanged
			# (Codex on #854).
			if by.is_evil() and Evil.is_teammate(w, by, wt.id):
				continue
			wishes.append(x)
	if wishes.is_empty():
		return {}
	wishes.sort_custom(func(a, b): return a["score"] > b["score"] if not is_equal_approx(a["score"], b["score"]) else a["by"] < b["by"])
	var x: Dictionary = wishes[0]
	m["settled_said"] = true
	var n = w.by_id[x["by"]]
	var want_name: String = w.by_id[x["want"]].name
	var block_name: String = w.by_id[x["block"]].name
	w.dlog.think(n.id, "settled_remark", "Would nominate %s, but the town is set on %s." % [want_name, block_name],
		{"want": x["want"], "block": x["block"]})
	if x["block"] == n.id:
		# The one on the block doesn't name themself as the town's choice (Michael, Dec 21;
		# playtest 73956). Text only: who speaks, and when, is unchanged.
		if n.is_evil():
			w.dlog.think(n.id, "lie", "On the block, calls itself an innocent soul before the town.", {"lie": true, "why": "claiming innocence while on the block"})  # Steward A2, Dec 21
		return say_voiced(n, "settled_on_block_self", "It's plain to me it's %s, but instead the town is set on hanging an innocent soul." % want_name,
			{"want": want_name})
	return say_voiced(n, "settled_on_block", "I think we should be hanging %s, but looks like the town is set on %s." % [want_name, block_name],
		{"want": want_name, "block": block_name})


## The town's mean view of `id`: the average suspicion of it across the living, less `id` and
## `skip` (the one weighing it).
static func town_view_of(w, id: String, skip: Array = []) -> float:
	var total: float = 0.0
	var count: int = 0
	for m in w.living():
		if m.id == id or m.id in skip:
			continue
		total += susp(m, id)
		count += 1
	return total / float(count) if count > 0 else 0.0

## Shadow self (step 2): evil nominates as its good self would. Naming a teammate is
## high stakes (overridden unless caution has worn thin); pushing the scapegoat when the
## good self wouldn't nominate is an override that's cheap once the town is already hot on them.
static func _evil_counter_or_pass(w, n, m: Dictionary, ev) -> Variant:
	if ev == null:
		return null
	var blk: String = m.get("block", "")
	var mate_on_block: bool = blk != "" and w.by_id.has(blk) and w.by_id[blk].is_evil()
	if _hopeless_rescue(w, n, m):
		return null
	var sg = w.by_id[ev["nominee"]]
	var ready: Dictionary = Evil.scapegoat_readiness(w, n, sg)
	if not mate_on_block and float(ready.get("room_heat", 0.0)) < Tuning.Meeting.EVIL_COUNTER_MIN_HEAT:
		w.dlog.think(n.id, "nominate", "Evil: stays silent rather than nominating teammate or forcing a cold scapegoat push.")
		return null
	var rescue_bonus: float = Tuning.Meeting.EVIL_RESCUE_DEMON_BONUS if (mate_on_block and blk == w.demon_id) else (Tuning.Meeting.EVIL_RESCUE_MINION_BONUS if mate_on_block else 0.0)
	if evil_override(w, n, "nomination", Tuning.Meeting.EVIL_NOMINATION_STAKES_BASE + float(ready["score"]) + rescue_bonus, 0.5, "push scapegoat %s instead" % sg.id):
		return ev
	return null

## The push to hang a known Ill-Omened waits, as evil's scapegoat nominations do, until the
## town is warm on them (Evil.omen_push_heat: the town's talk, and evil's claim-backed frames,
## not its bare accusations; less the cool-off), at the same confidence-scaled bar; never on
## day 1.
static func _omen_push_ready(w, n, id: String) -> bool:
	if w.day < 2 or not w.by_id.has(id):
		return false
	var ready: Dictionary = Evil.omen_push_heat(w, n, w.by_id[id])
	if float(ready["heat"]) <= Tuning.Evil.PUBLIC_HEAT_BASE:
		return false
	var thr: float = Tuning.Evil.EVIL_NOMINATION_BASE_HEAT - Tuning.Evil.EVIL_NOMINATION_CONFIDENCE_SCALE * float(n.traits.get("confidence", 0.5))
	return float(ready["score"]) >= thr

static func _evil_nomination(w, n, m: Dictionary, block: String):
	var pick = _evil_nomination_choice(w, n, m, block)
	# Nor does it nominate anyone it has spoken up for at this meeting (Evil.said_side; Michael, Dec 22),
	# unless it would be saving its Demon from the block.
	if pick != null and Evil.said_side(w, n, str(pick["nominee"])) == "for" and not Evil.demon_needs_rescue(w):
		w.dlog.think(n.id, "nominate", "Evil: spoke up for %s at this meeting, so it doesn't nominate them." % pick["nominee"], {"use": "said_for", "target": pick["nominee"]})
		return null
	# Having said which of its reading's pair it thinks is guilty, it doesn't nominate the other one at the same meeting; it may change its mind another
	# day (Michael, Dec 30; playtest 57096: Constance said "In my judgment, it is Odette", then nominated Isobel on the same reading).
	if pick != null and other_of_pair(w, n, str(pick["nominee"])):
		w.dlog.think(n.id, "nominate", "Evil: has said at this meeting that it's the other of the pair, so it doesn't nominate %s." % pick["nominee"], {"use": "named_other", "target": pick["nominee"]})
		return null
	if pick != null and load("res://sim/roles/magistrate.gd").lets_another_go_first(w, n, str(pick["nominee"])):
		w.dlog.think(n.id, "nominate", "Evil: a Magistrate would learn whether it and %s are on the same side, so it lets someone else nominate first." % pick["nominee"], {"use": "magistrate_first", "target": pick["nominee"]})
		return null
	return pick

## Whether evil soul `n` has told this meeting which of its reading's pair it thinks is guilty, `target` being the other one: the one it accused (naming
## one is its accusation, _seer_yes_aside), of a pair it told the town holds the Demon.
static func other_of_pair(w, n, target: String) -> bool:
	var named: Array = w.meeting.get("accusations", []).filter(func(a): return str(a.get("by", "")) == n.id).map(func(a): return str(a.get("target", "")))
	return not target in named and n.info_log.any(func(e):
		var d: Dictionary = e.get("data", {})
		return e.get("shared", false) and not Gifts.withdrawn(e) and d.get("yes", false) and d.get("pair") is Array and target in d.pair and d.pair.any(func(id): return id in named))

static func _evil_nomination_choice(w, n, m: Dictionary, block: String):
	var ev = Evil.evil_nomination(w, n)
	if not C.SHADOW_SELF:
		return ev
	var sc = shadow_eval(w, n, func(sh): return _good_nomination(w, sh, m, block))
	if sc != null:
		sc["by"] = n.id
		if C.is_demon(w.by_id[sc["nominee"]].role):
			w.dlog.think(n.id, "team_survival", "Protects the Demon: maintaining cover cannot justify nominating them.")
			return _evil_counter_or_pass(w, n, m, ev)
		if Evil.is_teammate(w, n, sc["nominee"]):
			var stakes = 0.85 * Evil.teammate_value(w, sc["nominee"])
			if evil_override(w, n, "nomination", stakes, 0.35, "stay silent instead of nominating teammate %s" % sc["nominee"]):
				return _evil_counter_or_pass(w, n, m, ev)
			sc["reason"] = "Evil (good self): nominates teammate %s; %s" % [sc["nominee"], sc["reason"]]
		return sc
	var omen_t: String = Burdens.omen_push_target(w, n)
	# Only once the town is already warm on the holder (Michael, Nov 22): the scapegoat
	# readiness bar evil's own nominations use, which carries the cool-off after a failed vote.
	if omen_t != "" and not _omen_push_ready(w, n, omen_t):
		omen_t = ""
	if omen_t != "" and not (omen_t in m["nominated"]) and m.get("block", "") != omen_t and evil_override(w, n, "nomination", Tuning.Meeting.EVIL_NOMINATION_STAKES_BASE + Tuning.Evil.OMEN_PUSH_STAKES, 0.5, "push to hang %s, a real Ill-Omened (good self wouldn't nominate)" % omen_t):
		var omen_s: float = Tuning.Meeting.EVIL_NOMINATION_STAKES_BASE + Tuning.Evil.OMEN_PUSH_STAKES
		return {"nominee": omen_t, "by": n.id, "score": omen_s,
			"reason": "Evil: %s claims Ill-Omened and isn't one of us, so it's real; hanging them poisons every good gift for a night." % omen_t}
	if ev == null or _hopeless_rescue(w, n, m):
		return null
	var blk2: String = m.get("block", "")
	var scion_safe_nom: bool = Evil.scion_fallback_active(w)
	var rescue2: float = 0.0
	if blk2 != "" and blk2 == w.demon_id:
		rescue2 = (0.0 if n.role == "scion" else Tuning.Meeting.EVIL_RESCUE_MINION_BONUS) if scion_safe_nom else Tuning.Meeting.EVIL_RESCUE_DEMON_BONUS
	elif blk2 != "" and w.by_id.has(blk2) and w.by_id[blk2].is_evil():
		rescue2 = Tuning.Meeting.EVIL_RESCUE_MINION_BONUS
	var sg = w.by_id[ev["nominee"]]
	var sg_ready: float = Evil.scapegoat_readiness(w, n, sg)["score"]
	if evil_override(w, n, "nomination", Tuning.Meeting.EVIL_NOMINATION_STAKES_BASE + sg_ready + rescue2, 0.5, "push scapegoat %s (good self wouldn't nominate)" % sg.id):
		return ev
	return null

## Next NPC nomination, or null. Respects BotC limits and who is already on the block.
static func next_nomination(w):
	var m: Dictionary = w.meeting
	var cands: Array = []
	var block: String = m["block"]
	# A scripted case's day (the tutorial): only its nominations, in order.
	var scripted = load("res://sim/scripted_case.gd").next_nomination(w)
	if scripted != null:
		if scripted.is_empty():
			return null
		cands.append({"by": scripted["by"], "nominee": scripted["nominee"], "score": 1.0,
			"reason": "Nominates %s, as the scripted case has it." % w.by_id[scripted["nominee"]].name})
	if scripted == null:
		for n in w.living():
			if n.id in m["nominators"] or n.silenced:
				w.dlog.decision(n.id, "nomination", "gate", false,
					{"gate": "silenced" if n.silenced else "no_nominations_remaining"})
				continue
			if n.is_evil():
				var ev = _evil_nomination(w, n, m, block)
				if ev != null:
					cands.append(ev)
				continue
			var gc = _good_nomination(w, n, m, block)
			if gc != null:
				cands.append(gc)
	if cands.is_empty():
		w.dlog.decision("world", "nomination_selection", "outcome", null, {"candidates": []})
		return null
	cands.sort_custom(func(a, b): return a["score"] > b["score"])
	w.dlog.decision("world", "nomination_selection", "outcome", cands[0], {"candidates": cands})
	var c: Dictionary = cands[0]
	w.dlog.think(c["by"], "nominate", c["reason"], {"nominee": c["nominee"]})
	var nom = w.by_id[c["by"]]
	var t = w.by_id[c["nominee"]]
	var had: String = Evil.bluff_reason(w, nom, t) if nom.is_evil() else citable_reason(w, nom, t.id, "town")
	var why: String = Evil.cite(w, nom, had)
	if why == "" and Evil.told_town_against(w, nom, t.id):
		# The town has heard its reading against them, so it can't say it has no better reason (Michael,
		# Dec 22; playtest 32927: Isolde nominated Hollis with none, after two public sightings of them).
		why = Evil.OWN_READING_REASON
		w.dlog.think(nom.id, "nominate", "Evil: names the reading against %s it has already told the town." % t.id, {"use": "told_reading", "target": t.id})
	var said: String = _spoken(w, nom, t, why, "town", had)
	c["speech"] = decision_line(nom, {"kind": "nomination", "target": t.name,
		"reason_text": (said[0].to_upper() + said.substr(1) + ".") if said != "" else ""}, "town")
	var cs = _nomination().nomination_case(w, nom, t, why, said)
	c["case_lines"] = cs["lines"]
	c["case_facts"] = cs["facts"]
	c["spoken_facts"] = cs.get("spoken_facts", [])
	return c
