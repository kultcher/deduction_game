## Turning snapshot entries into report cards: activity, anonymous sighting, Medium and
## testimony cards, and marking excused cards (split from `workshop/live_assessment.gd`; part
## of LiveAssessment's inheritance chain).
extends "res://workshop/live_assessment_validity.gd"

## Beadle's caught-out excuses (Michael, Nov 19, Quill's form): an excuse fact (`excuse`,
## `excuses_night`, its owner as source) for a night its owner had said "I was home". While it
## stands, that night's own "home" alibi carries `out_rate` EXCUSED_OWN_ALIBI_OUT (the judge
## reads a good person's caught "home" more softly); once contradicted, `excuse_contradicted`
## (SourceDoubt counts a second caught lie at CONTRADICTED_EXCUSE_WEIGHT of the first).
## "admit" and "not_wicked" name nothing checkable, so they always stand. A "duty" excuse
## (a claimed walking gift's account) is contradicted once the night is past and the view
## holds no report of that gift from its owner for that night, only the claimed duty.
## Owning up unasked counts too, for less: OWNED_UP_ALIBI_OUT (Michael, Dec 26 and 27; playtest 70821, finding 2: Agnes said "I was home", then claimed
## the Night Watch with a report for that night, and was hanged for the lie): a report of a gift that walks, told no
## earlier than the "home" it corrects (`told`: told_ticks). A bare claim says nothing of that night. It goes by the cards, so evil's
## bluff gets it too, and the rate is set once a person and night, however often they owned up; both ways, the excuse's.
static func _mark_excuses(cards: Array, today: int, told: Dictionary = {}) -> void:
	var standing: Dictionary = {}
	for c in cards:
		if not c.has("excuse"):
			continue
		var owner: String = str(c.get("source", ""))
		var nd: int = int(c.get("excuses_night", -1))
		if owner == "" or nd < 0:
			continue
		var key: String = "%s:%d" % [owner, nd]
		var holds: bool = true
		if str(c.excuse) == "duty":
			var role: String = str(c.get("duty_role", c.get("role", "")))
			var reported: bool = cards.any(func(r): return str(r.get("kind", "")) == "report" and str(r.get("source", "")) == owner \
				and str(r.get("role", "")) == role and int(r.get("night", -1)) == nd and not r.get("duty_only", false))
			holds = reported or today <= nd
		standing[key] = bool(standing.get(key, false)) or holds
	var owned: Dictionary = {}   # when they last told of walking that night (or, passed on by someone else, when that was heard)
	for c in cards:
		var walk: Array = _walked(c)
		if walk[0] != "" and walk[1] >= 0:
			var key: String = "%s:%d" % walk
			owned[key] = maxi(int(owned.get(key, 0)), int(told.get(c.id, Chronology.tick(Chronology.statement_time(c)))))
	if standing.is_empty() and owned.is_empty():
		return
	for c in cards:
		if str(c.get("kind", "")) != "alibi" or c.get("quoted", false) or c.has("excuse"):
			continue
		var who: String = str(c.get("source", ""))
		var key: String = "%s:%d" % [who, int(c.get("night", -1))]
		if who == "" or who not in c.get("subjects", [c.get("subject", "")]):
			continue
		var unasked: bool = owned.has(key) and int(owned[key]) >= int(told.get(c.id, Chronology.tick(Chronology.statement_time(c))))
		if standing.get(key, false):
			c["out_rate"] = Tuning.Workshop.EXCUSED_OWN_ALIBI_OUT
		elif unasked:
			c["out_rate"] = Tuning.Workshop.OWNED_UP_ALIBI_OUT
		elif standing.has(key):
			c["excuse_contradicted"] = true

## Who a card has out walking for their own gift, and on which night: whoever tells a report of a gift that walks (a Sexton's, the night it
## tolled), or a Medium who passes on the dead's words, on the night of the visit, never the dead (Codex on #1577). ["", -1] for any other card.
static func _walked(c: Dictionary) -> Array:
	if c.get("quoted", false) or c.get("duty_only", false) or c.get("testimony_only", false):
		return ["", -1]
	if c.has("relay_source"):
		return [str(c.relay_source), int(c.get("relay_observed_at", {}).get("day", -1))]
	if str(c.get("kind", "")) != "report":
		return ["", -1]
	var role: String = str(c.get("role", ""))
	if role == "sexton":
		return [str(c.get("source", "")), int(c.data.get("night", c.get("night", -1))) if c.get("data") is Dictionary else -1]
	return [str(c.get("source", "")), int(c.get("night", -1)) if bool(C.ROLES.get(role, {}).get("night_walk", false)) else -1]

## When each of these receipts was said, or, passed on by someone else, heard: {id: tick}. A card made from one may keep only the night it's
## about (an alibi) or when the dead first knew it (a Medium's), so what order things were said in is read from here (Codex on #1577).
static func told_ticks(receipts: Array) -> Dictionary:
	var out: Dictionary = {}
	for e in receipts:
		for at in [e.get("reported_at"), e.get("learned_at")]:
			if at is Dictionary:
				out[e.id] = Chronology.tick(at)
				break
	return out

## Live activity receipts keep their exact original identity. Old trace cards without
## a structured scene cannot be reconstructed from prose or hidden scene records.
## A sighting or a daytime meeting passed on with its witness hidden (Michael, Nov 28): the teller's account,
## as for an unnamed reading (testimony_card). It's the sighting it reports, told by the teller,
## weighed at relay weight (testimony_only), and never says the teller was there.
static func anonymous_sighting_card(e: Dictionary, snapshot: Dictionary) -> Dictionary:
	var teller: String = str(e.content.get("teller", ""))
	if teller not in snapshot.people.map(func(p): return p.id):
		return {}
	var told: Dictionary = e.duplicate(true)
	told.source = teller
	var card: Dictionary = activity_card(told, snapshot)
	if card.is_empty():
		return {}
	card["testimony_only"] = true
	card["anonymous"] = true
	# Told at the meeting, it's heard at relay weight: the movement model reads hearing_weight
	# (live_activity_pack; Codex on #602), not the readings' reliability map. Passed on in
	# private, the ledger's private hearsay weight stands, with no second discount.
	if str(e.content.get("hearing", "")) == "private":
		card["private_relay"] = true
	else:
		card["hearing_weight"] = C.RELAY_WEIGHT
	return card

## Whether a Warden stands guard from night 0 on this case's script: with a Demon that visits by
## night and kills the night after (the experimental Breathstealer), as the sim's
## Warden.first_guard_night has it. Otherwise from night 1, as on every ordinary script.
static func warden_guards_night0(snapshot: Dictionary) -> bool:
	return snapshot.get("rules", {}).get("demons", []).any(func(d): return C.is_delayed_demon(str(d)))

static func activity_card(e: Dictionary, snapshot: Dictionary) -> Dictionary:
	var ids: Array = snapshot.people.map(func(p): return p.id)
	var block: String = e.content.get("block", "")
	var night: int = e.observed_at.day
	var card = {"id": e.id, "fact_id": e.fact_id, "source": e.source, "text": e.text,
		"subject": e.subjects[0] if not e.subjects.is_empty() else "", "subjects": e.subjects.duplicate(),
		"night": night, "observed_at": e.observed_at, "block": block, "role": "", "data": {}}
	if e.kind == "watch_log" and e.source == "player" and night >= 1 and e.content.get("watches") is Array:
		# The Demonologist's day log: the watch roster for one day (game_day_night._record_day_log).
		var watches: Array = []
		for wt in e.content.watches:
			if not wt is Dictionary or int(wt.get("day", -1)) != night or str(wt.get("block", "")) not in C.BLOCKS or str(wt.get("phase", "")) not in ["morning", "afternoon", "evening"] or not wt.get("at") is Dictionary:
				return {}
			for l in wt.at:
				if l not in C.LOCATIONS or not wt.at[l] is Array or not wt.at[l].all(func(pid): return pid in ids):
					return {}
			watches.append(wt.duplicate(true))
		card["kind"] = "watch_log"
		card["night"] = -1  # daytime whereabouts, not a night outing
		card["data"] = {"day": night, "watches": watches}
		return card
	if e.kind == "hint" and e.source in ids and e.subjects == [e.source] and night >= 0 and e.observed_at.phase != "unknown" and e.content.get("package", "") in C.HINT_PACKAGES:
		var roles: Array = C.HINT_PACKAGES[e.content.package].roles
		var stated = e.content.get("roles", roles)
		if not stated is Array or stated.size() != roles.size() or not stated.all(func(role): return role in roles) or not roles.all(func(role): return role in stated):
			return {}
		card["kind"] = "gift_hint"
		card["night"] = -1 # A family hint does not identify a role or prove activity.
		card["data"] = {"package": e.content.package, "roles": roles.duplicate()}
		return card
	if e.kind == "refusal" and e.source in ids and e.subjects == [e.source] and night >= 0 and e.observed_at.phase != "unknown":
		if not e.content.get("fear", false) is bool or not e.content.get("withheld", false) is bool or (e.content.get("role", "") != "" and e.content.role not in C.ROLES):
			return {}
		card["kind"] = "refusal"
		card["data"] = {"fear": e.content.get("fear", false), "withheld": e.content.get("withheld", false), "role": e.content.get("role", "")}
		# A refusal to say where one was on a night (observed at that night) is an answer about
		# it in the movement model (REFUSAL_ANSWER_WEIGHT, Michael, Nov 30): it keeps its night
		# and its weight. Refusing whereabouts is still not an admission of an outing (it shows
		# nothing for a night at home), and a gift refusal keeps no night.
		if e.observed_at.phase == "night" and not bool(card.data.withheld):
			card["subject"] = e.source
			card["subjects"] = [e.source]
			card["answer_weight"] = Tuning.Workshop.REFUSAL_ANSWER_WEIGHT * (Tuning.Workshop.CIRCUMSTANTIAL_REFUSAL_FEAR_DISCOUNT if bool(card.data.fear) else 1.0)
		else:
			card["night"] = -1
		return card
	if e.kind == "info" and e.content.get("role", "") == "psychologist" and e.content.get("data", {}).has("subject") and reading_valid(e, ids, snapshot.rules.modifier_options):
		card["kind"] = "context"
		card["context_kind"] = "psychologist"
		card["role"] = "psychologist"
		card["data"] = e.content.data.duplicate(true)
		return card # Legacy opinion Psychologist readings stay context.
	if e.kind == "secret" and e.source in ids and e.subjects.size() == 1 and e.subjects[0] in ids and e.content.get("owner", "") == e.subjects[0]:
		# A claimed burden (docs/design/burdens.md): the Lovers, Sleepwalker 1.0 and the flavour
		# secrets retired with the rework.
		if e.content.get("secret_kind", "") not in CLAIMABLE_BURDENS or e.observed_at.day < 0 or e.observed_at.phase == "unknown" or (block != "" and block not in C.BLOCKS):
			return {}
		card["kind"] = "secret_claim"
		card["night"] = -1 # Confessing an explanation does not prove an outing.
		card["applies"] = {"from": night if e.observed_at.phase == "night" else 0, "through": night if e.observed_at.phase == "night" else snapshot.now.day}
		card["data"] = {"secret_kind": e.content.secret_kind}
		if e.content.secret_kind == "unrequited" and str(e.content.get("beloved", "")) in ids:
			card.data["beloved"] = str(e.content.beloved)  # whom the holder visits (the movement model)
		if e.content.secret_kind == "unrequited" and bool(e.content.get("spell_broken", false)):
			# The holder gave the burden up at this meeting (Burdens.spell_breaks): no visits
			# from that night on (LiveActivityKernel.UnrequitedLikelihood; Codex, #547).
			card.data["spell_broken"] = true
		return card
	if e.kind in ["home", "work", "haunt", "trait"] and e.subjects.size() == 1 and e.subjects[0] in ids:
		if e.kind == "home" and (block not in C.BLOCKS or snapshot.people.filter(func(p): return p.id == e.subjects[0])[0].home != block):
			return {}
		if e.kind == "work" and (e.content.get("loc", "") not in C.LOCATIONS or block not in C.BLOCKS or C.loc_block(e.content.get("loc", "")) != block):
			return {}
		if e.kind == "haunt" and (not e.content.get("locs") is Array or e.content.locs.is_empty() or not e.content.locs.all(func(loc): return loc in C.LOCATIONS)):
			return {}
		if e.kind == "trait" and (e.content.get("trait", "") not in C.TRAITS or e.content.get("tier", "") not in ["low", "mid", "high"]):
			return {}
		card["kind"] = "context"
		card["context_kind"] = e.kind
		card["data"] = e.content.duplicate(true)
		return card # Profile receipts supply factual context for traces and cases, not solo guilt.
	if e.kind == "bond" and e.subjects.size() == 2 and e.subjects[0] != e.subjects[1] and e.subjects.all(func(s): return s in ids):
		if e.content.get("bond_kind", "") not in ["friend", "rival"]:
			return {}
		card["kind"] = "context"
		card["context_kind"] = "bond"
		card["data"] = e.content.duplicate(true)
		return card
	if e.kind == "town_hall" and e.source == "player" and e.observed_at.phase in ["morning", "afternoon"] and night >= 1:
		var th_roles = e.content.get("roles", [])
		if not (th_roles is Array) or th_roles.size() != 2 or th_roles[0] == th_roles[1] or not th_roles.all(func(r): return r in C.GOOD_ROLES):
			return {}
		card["kind"] = "town_hall"
		card["night"] = -1
		card["data"] = {"roles": th_roles.duplicate()}
		return card
	if night < 0:
		return {}
	if e.kind in ["curse", "curse_lifted"] and e.source == "player" and snapshot.public_events.any(func(event): return event.kind == e.kind and event.at.day == night):
		card["kind"] = "context"
		card["context_kind"] = e.kind
		return card # The public boundary is applied once to the domain, not as a report.
	# A nomination card (Michael, Dec 7): who nominated whom and every voter for and against by
	# name, matched against the public vote it records. Its subjects are the nominee, the
	# nominator and every voter. The player's own vote is carried, and counted in the tally
	# only. A nomination struck by Clemency had no vote: nothing to weigh.
	if e.kind == "nomination" and e.source == "player" and e.observed_at.phase == "evening" and night >= 1 and e.content.get("vote_outcome", "") == "struck":
		# Struck by Clemency before any vote (Codex on #818): the player's own act, with no
		# public tally to match and nothing to weigh. Neutral context, so a case citing it
		# isn't blocked.
		var sc: Dictionary = e.content
		if sc.get("nominee", "") not in ids or sc.get("nominator", "") not in ids or not sc.get("yes", []).is_empty() or not sc.get("no", []).is_empty() or sc.get("player_vote", "") != "none":
			return {}
		if not e.subjects.all(func(person): return person in [sc.nominee, sc.nominator]):
			return {}
		card["kind"] = "context"
		card["context_kind"] = "nomination_struck"
		card["data"] = {"nominee": sc.nominee, "nominator": sc.nominator}
		return card
	if e.kind == "nomination" and e.source == "player" and e.observed_at.phase == "evening" and night >= 1:
		var content: Dictionary = e.content
		if content.get("nominee", "") not in ids or content.get("nominator", "") not in ids + ["player"] or not content.get("yes") is Array or not content.get("no") is Array or content.get("player_vote", "") not in ["yes", "no"]:
			return {}
		var player_yes: bool = content.player_vote == "yes"
		var voters: Array = content.yes + content.no
		if voters.is_empty() or not _group_valid(voters, ids) or content.get("count") != content.yes.size() + (1 if player_yes else 0) or not _count_valid(content.get("threshold"), ids.size() + 1) or content.threshold < 1 or content.get("vote_outcome", "") not in ["fails", "on_block", "tie", "short_of_block"]:
			return {}
		var subjects: Array = [content.nominee]
		for person in ([content.nominator] if content.nominator != "player" else []) + content.yes + content.no:
			if person not in subjects:
				subjects.append(person)
		if not e.subjects.all(func(person): return person in subjects) or not subjects.all(func(person): return person in e.subjects):
			return {}
		if not snapshot.public_events.any(func(event): return event.kind == "vote" and event.at.day == night and event.get("data", {}).get("nominee") == content.nominee and event.get("data", {}).get("nominator") == content.nominator and event.get("data", {}).get("yes") == content.yes and event.get("data", {}).get("no") == content.no and event.get("data", {}).get("player_yes") == player_yes and event.get("data", {}).get("count") == content.count and event.get("data", {}).get("threshold") == content.threshold and event.get("data", {}).get("outcome") == content.vote_outcome):
			return {}
		card["kind"] = "context"
		card["context_kind"] = "vote"
		card["data"] = {"nominee": content.nominee, "nominator": content.nominator, "yes": content.yes.duplicate(), "no": content.no.duplicate(), "player_yes": player_yes, "count": content.count, "threshold": content.threshold, "outcome": content.vote_outcome}
		return card # Public procedure, not guilt by association or majority vote.
	# The receipt is told at dawn (the Breathstealer Demon's mark wakes silenced) or, the older
	# one, at the evening meeting; either matches the day's public silencing (Codex on #804).
	if e.kind == "silenced" and e.source == "player" and e.observed_at.phase in ["morning", "evening"] and night >= 1 and e.subjects.size() == 1 and e.subjects[0] in ids:
		if not snapshot.public_events.any(func(event): return event.kind == "silenced" and event.at.day == night and e.subjects[0] in event.subjects):
			return {}
		card["kind"] = "context"
		card["context_kind"] = "silenced"
		return card # The public event supplies its one finite factor, even uncited.
	if e.kind == "death" and e.source == "player" and e.observed_at.phase == "night" and night >= 1 and e.subjects.size() == 1 and e.subjects[0] in ids:
		if block != "" and block != snapshot.people.filter(func(p): return p.id == e.subjects[0])[0].home:
			return {}
		if not snapshot.public_events.any(func(event): return event.kind == "demon_death" and event.at == e.observed_at and e.subjects[0] in event.subjects):
			return {}
		# The public event already informs chronology and the listener's view.
		# Citing its card retains that receipt without awarding it a second time.
		card["kind"] = "context"
		card["context_kind"] = "death"
		return card
	if e.kind == "totem" and e.source == "evidence" and block in C.BLOCKS:
		card["kind"] = "totem"
		card["data"] = {"candidates": snapshot.people.filter(func(p): return p.home == block).map(func(p): return p.id)}
		return card if not card.data.candidates.is_empty() else {}
	if e.kind in ["sighting", "conversation"] and e.observed_at.phase in ["morning", "afternoon", "evening"] and not e.subjects.is_empty() and e.subjects.all(func(id): return id in ids) and block in C.BLOCKS:
		if e.kind == "conversation" and e.subjects.size() != 2:
			return {}
		if e.content.get("loc", "") in C.LOCATIONS and C.LOCATIONS[e.content.loc].block != block:
			return {}
		card["kind"] = "evening" if e.observed_at.phase == "evening" else "location"
		card["night"] = night if card.kind == "evening" else -1
		card["day"] = night
		card["orig_kind"] = e.kind
		if int(e.content.get("crowd_unseen", 0)) > 0:
			card["crowd_unseen"] = int(e.content.crowd_unseen)  # more there, unseen (triage 8.2)
		if e.content.get("loc", "") in C.LOCATIONS:
			card["loc"] = e.content.loc
		elif str(e.content.get("loc", "")).begins_with("home"):
			card["at_home"] = true  # seen in a house, not in public (DayPresence's HOME slot)
		return card
	if e.kind == "own_face":
		# "I saw my own face": only of oneself, by night, in the street (LiveActivityBase.own_faces).
		if e.source not in ids or e.subjects != [e.source] or block not in C.BLOCKS or night < 0 or e.observed_at.phase != "night":
			return {}
		card["kind"] = "own_face"
		return card
	if e.kind in ["sighting", "alibi"] and not e.subjects.is_empty() and e.subjects.all(func(id): return id in ids):
		if e.observed_at.phase == "night" or (e.kind == "sighting" and e.observed_at.phase == "evening" and block in C.BLOCKS):
			card["kind"] = "evening" if e.observed_at.phase == "evening" else e.kind
			if e.kind == "sighting" and e.source == "player" and e.content.get("vigil", false) and e.observed_at.phase == "night":
				card["complete"] = true
				card["excluded"] = []
				for event in snapshot.public_events:
					if event.kind == "demon_death" and event.at.day == night:
						card.excluded.append_array(event.subjects)
			if e.content.has("guard_claim"):
				# A Warden guards from night 0 where the script deals a delayed Demon (Codex on #804).
				var first_guard: int = 0 if warden_guards_night0(snapshot) else 1
				if e.content.guard_claim not in ids or e.content.guard_claim == e.source or e.subjects != [e.source] or night < first_guard or snapshot.people.filter(func(p): return p.id == e.content.guard_claim)[0].home != block:
					return {}
				card["guard_claim"] = e.content.guard_claim
				card["kind"] = "report"
				card["role"] = "warden"
				card["data"] = {"target": e.content.guard_claim}
				if first_guard == 0:
					card["gift_from"] = 0
				if e.content.get("save_claim", false):
					card.data["saved"] = true  # the Warden takes the quiet night as their save
			elif e.content.get("watch_claim", false):
				if e.subjects != [e.source] or block not in C.BLOCKS or night < 0:
					return {}
				card["watch_claim"] = true
				card["duty_only"] = true
				card["kind"] = "report"
				var watch_role: String = str(e.content.get("duty", "nightwatch"))
				if watch_role not in WatchReports.ROLES:
					return {}
				card["role"] = watch_role
				card["data"] = {"block": block}
			elif e.content.get("duty_claim", false) and str(e.content.get("duty", "")) in ["medium", "lamplighter", "sexton"]:
				var duty_role: String = str(e.content.duty)
				if e.subjects != [e.source] or block not in C.BLOCKS or night < (1 if duty_role in ["medium", "sexton"] else 0):
					return {}
				card["duty_claim"] = true
				card["duty_only"] = true
				card["kind"] = "report"
				card["role"] = duty_role
				# A Sexton's duty account ("I tolled the church bell and walked every parish")
				# names its toll night, as its toll report does, so the movement model reads the
				# walk of every block that night from either (Codex on #562).
				card["data"] = {"night": night} if duty_role == "sexton" else {"block": block}
			elif e.kind == "alibi" and e.content.has("home") and not bool(e.content.home):
				# A person's own word that they WERE out ("Fine, I was out", or an account of an
				# outing): never a home claim (before Nov 19 it lost `home` here and read as one).
				# Their own sighting of themselves, on the block they name, if any.
				card["kind"] = "sighting"
				card["admitted"] = true
			for xf in ["excuse", "excuses_night", "duty_role"]:
				if e.content.has(xf):
					card[xf] = e.content[xf]
			return card
	# A scorched sigil: the Demon came to that door that night and the player's ward held.
	# Read like a murder for routes (the Demon went to the target's home); see the view's
	# timeline below. The spent-ward receipt itself is context.
	if e.kind == "scorched_sigil" and e.source == "evidence" and night >= 1 and e.subjects.size() == 1 and e.subjects[0] in ids:
		if block != "" and block != snapshot.people.filter(func(p): return p.id == e.subjects[0])[0].home:
			return {}
		card["kind"] = "attack"
		card["data"] = {"target": e.subjects[0]}
		return card
	if e.kind == "ward" and e.source == "player" and e.subjects.size() == 1 and e.subjects[0] in ids:
		card["kind"] = "context"
		card["context_kind"] = "ward"
		return card
	if e.kind == "quiet" and e.source == "player" and e.observed_at.phase == "night" and night >= 1:
		card["kind"] = "quiet"
		card["ward"] = e.content.get("ward", "")
		return card
	if e.kind in ["execution", "martyr", "knell"] and e.source == "player" and e.observed_at.phase == "evening" and night >= 1:
		if e.kind == "execution" and e.subjects.size() == 1 and e.subjects[0] in ids:
			card["kind"] = "execution"
			return card
		if e.kind == "martyr" and e.subjects.size() == 2 and e.subjects[0] != e.subjects[1] and e.subjects.all(func(person): return person in ids):
			if e.content.get("martyr") not in e.subjects or e.content.get("saved") not in e.subjects or e.content.martyr == e.content.saved or not snapshot.public_events.any(func(event): return event.kind == "martyr" and event.at.day == night and event.get("by") == e.content.martyr and e.content.saved in event.subjects):
				return {}
			card["kind"] = "event"
			card["event"] = "martyr"
			card["data"] = {"martyr": e.content.martyr, "saved": e.content.saved}
			return card
		if e.kind == "knell":
			card["kind"] = "event"
			card["event"] = "knell"
			return card
	if e.kind == "vigil" and e.observed_at.phase == "night" and block in C.BLOCKS and e.source == "player" and e.subjects.is_empty():
		card["kind"] = "coverage"
		card["excluded"] = []
		for event in snapshot.public_events:
			if event.kind == "demon_death" and event.at.day == night:
				card.excluded.append_array(event.subjects)
		return card
	# A trace is dated by the evening it speaks of (the card's night). For a delayed death that's
	# the visit, the night before the death (crime_night); otherwise the two are the same (#804).
	var crime_night: int = int(e.content.get("crime_night", -1)) if e.kind == "trace" else -1
	var trace_dated: bool = crime_night == night or (crime_night == night + 1 and warden_guards_night0(snapshot))
	if e.kind == "trace" and e.source == "evidence" and trace_dated and e.content.get("scene_block") in C.BLOCKS and e.content.get("victim") in ids and e.content.get("scene", "") != "":
		if snapshot.public_events.any(func(event): return event.kind == "demon_death" and event.at.day == crime_night and e.content.victim in event.subjects) and snapshot.people.filter(func(p): return p.id == e.content.victim)[0].home == e.content.scene_block:
			var fam: String = e.content.get("trace_family", "")
			if fam in ["locations", "connection"]:
				if fam == "locations":
					var tlocs = e.content.get("locs", [])
					if not (tlocs is Array) or tlocs.size() < 2 or tlocs.size() > 3 or not tlocs.all(func(l): return l in C.LOCATIONS):
						return {}
				elif fam == "connection":
					if e.content.get("victim_block", e.content.scene_block) not in C.BLOCKS:
						return {}
				card["kind"] = "trace"
				card["data"] = {
					"family": fam,
					"subtype": e.content.get("trace_subtype", ""),
					"slot": int(e.content.get("trace_slot", 0)),
					"scene_trace_count": maxi(1, int(e.content.get("scene_trace_count", 1))),
					"trace_key": e.content.get("trace_key", ""),
					"locs": e.content.get("locs", []).duplicate(),
					"victim": e.content.victim,
					"victim_block": e.content.get("victim_block", e.content.scene_block),
					"scene_block": e.content.scene_block,
					"scene": e.content.scene,
					"item_label": e.content.get("item_label", ""),
				}
				return card
	return {}

static func medium_card(e: Dictionary, snapshot: Dictionary) -> Dictionary:
	if e.kind != "info" or e.content.get("role") != "medium" or e.source not in snapshot.people.map(func(p): return p.id) or e.observed_at.phase != "night":
		return {}
	var data: Dictionary = e.content.data
	var dead: String = data.get("dead", "")
	if dead not in snapshot.people.map(func(p): return p.id) or History.alive_at_night({"timeline": History.from_events(snapshot.public_events)}, dead, e.observed_at.day):
		return {}
	var item: Dictionary = data.get("item", {})
	if item.get("type") in ["gift", "burden"]:
		return _medium_told_card(e, snapshot, dead, item)
	var raw: Dictionary = {"source": dead, "subject": [], "text": e.text}
	if item.get("type") == "reading" and item.get("entry") is Dictionary:
		var entry: Dictionary = item.entry
		if entry.get("role") not in ROLES or entry.role == "medium" or not entry.get("day") is int and not entry.get("day") is float:
			return {}
		raw.merge({"kind": "info", "role": entry.role, "day": int(entry.day), "phase": entry.get("phase", 3), "data": entry.get("data", {}), "text": entry.get("text", "")}, true)
	elif item.get("type") in ["sighting", "home", "guard"] and (item.get("night") is int or item.get("night") is float):
		raw.merge({"kind": "alibi" if item.type == "home" else "sighting", "day": int(item.night), "phase": 3}, true)
		if item.type == "sighting":
			raw.subject = [item.get("who", "")]
			raw["block"] = item.get("block", "")
		else:
			raw.subject = [dead]
			var resident: String = item.get("who", "") if item.type == "guard" else dead
			if resident not in snapshot.people.map(func(p): return p.id):
				return {}
			raw["block"] = snapshot.people.filter(func(p): return p.id == resident)[0].home
			if item.type == "guard":
				raw["guard_claim"] = resident
	else:
		return {}
	var original = Evidence.normalize_card(raw)
	if Solver.TimeModel.tick(original.observed_at) >= Solver.TimeModel.tick(e.observed_at):
		return {}
	if not History.observer_alive({"timeline": History.from_events(snapshot.public_events)}, dead, original.observed_at):
		return {}
	var card: Dictionary
	if raw.kind == "info":
		if not reading_valid(original, snapshot.people.map(func(p): return p.id), snapshot.rules.modifier_options) or not Domain.gift_time({"role": raw.role, "observed_at": original.observed_at, "gift_from": 0 if raw.role == "warden" and warden_guards_night0(snapshot) else -1}):
			return {}
		if raw.role == "psychologist" and raw.data.has("subject"):
			var context = activity_card(original, snapshot)
			context.merge({"id": e.id, "fact_id": e.fact_id, "source": e.source, "role": "", "text": e.text,
				"original_source": dead, "original_role": raw.role, "provenance": e.provenance.duplicate(true)}, true)
			return context # Relay fidelity supplies no alignment likelihood for a legacy opinion.
		card = {"kind": "report", "source": dead, "role": raw.role, "data": raw.data, "subject": "", "subjects": original.subjects,
			"night": original.observed_at.day if original.observed_at.phase == "night" or C.gift_has(raw.role, "evening_or_night") else -1, "observed_at": original.observed_at, "reported_at": original.observed_at}
		if WatchReports.own_face(raw.role, raw.data):
			card["duty_only"] = true
	else:
		card = activity_card(original, snapshot)
		if card.is_empty():
			return {}
	card.merge({"id": e.id, "fact_id": e.id, "logical_origin": original.id, "accuracy_origin": original.id,
		"relay_source": e.source, "relay_observed_at": e.observed_at, "relay_role": "medium", "text": e.text,
		"learned_at": e.learned_at if e.learned_at != null else e.observed_at, "acquired_day": e.observed_at.day}, true)
	return card

## The dead person's gift, or a Burden of theirs: the Medium's own reading, not something passed on (medium_told.gd).
static func _medium_told_card(e: Dictionary, snapshot: Dictionary, dead: String, item: Dictionary) -> Dictionary:
	var said: Dictionary = {"dead": dead, "block": snapshot.people.filter(func(p): return p.id == dead)[0].home}
	if dead == e.source:
		return {}
	if item.type == "gift":
		if item.get("role") not in C.GOOD_ROLES:
			return {}
		said["gift"] = str(item.role)
	else:
		if item.get("secret") not in CLAIMABLE_BURDENS:
			return {}
		said["secret"] = str(item.secret)
		if str(item.get("beloved", "")) in snapshot.people.map(func(p): return p.id):
			said["beloved"] = str(item.beloved)
	return {"id": e.id, "fact_id": e.fact_id, "kind": "report", "source": e.source, "role": "medium", "data": said, "subject": "", "subjects": [dead],
		"night": e.observed_at.day, "observed_at": e.observed_at, "reported_at": e.reported_at, "learned_at": e.learned_at,
		"acquired_day": e.learned_at.day if e.learned_at != null else e.observed_at.day, "provenance": e.provenance, "text": e.text}

## Unidentified/uncorroborated originals are the teller's fallible account. No
## unknown gift holder is added to the domain and the teller does not claim that gift.
static func testimony_card(e: Dictionary, snapshot: Dictionary) -> Dictionary:
	var teller: String = e.content.get("teller", "") if e.content.get("anonymous", false) else e.source
	if teller not in snapshot.people.map(func(p): return p.id):
		return {}
	var role: String = e.content.get("role", "")
	var data: Dictionary = e.content.get("data", {})
	var observed: Dictionary = e.observed_at
	if role == "medium":
		var item: Dictionary = data.get("item", {})
		if item.get("type") == "suspicion":
			return {}
		if item.get("type") == "reading":
			var entry: Dictionary = item.get("entry", {})
			role = entry.get("role", "")
			data = entry.get("data", {})
			observed = {"day": int(entry.get("day", -1)), "phase": Evidence.stamp({"day": entry.get("day", -1), "phase": entry.get("phase", 3)}).phase}
		else:
			role = ""
	var context = {"id": e.id, "fact_id": e.fact_id, "source": teller, "kind": "context", "context_kind": "unattributed_report", "role": "", "data": {}, "observed_at": e.observed_at, "text": e.text,
		"testimony_only": true, "context_note": "Original evidence or observation time is unestablished; this account is context only."}
	if str(e.content.get("hearing", "")) == "private":
		context["private_relay"] = true
	if role == "psychologist" and data.has("subject"):
		context.context_note = "Relayed opinions are context, not alignment evidence."
		return context
	if role not in ROLES or role == "medium" or observed.day < 0 or observed.phase == "unknown":
		return context
	var receipt: Dictionary = e.duplicate(true)
	receipt.source = teller
	receipt.observed_at = observed
	receipt.content.role = role
	receipt.content.data = data
	if not reading_valid(receipt, snapshot.people.map(func(p): return p.id), snapshot.rules.modifier_options):
		return context
	if role in ["nightwatch", "warden", "lamplighter", "veteran", "martyr", "sexton"]:
		var seen: Array = WatchReports.seen_in(role, data)
		if not seen.is_empty():
			context.merge({"kind": "sighting", "subject": seen[0], "subjects": seen.duplicate(), "night": observed.day, "block": data.block,
				"hearing_weight": 1.0 if context.get("private_relay", false) else C.RELAY_WEIGHT}, true)
		return context # No identity/visit/protection proof from an unattributed original.
	context.merge({"kind": "report", "role": role, "data": data.duplicate(true), "night": -1, "observed_at": observed,
		"reported_at": Solver.TimeModel.statement_time(e), "provenance": e.provenance.duplicate(true)}, true)
	return context
