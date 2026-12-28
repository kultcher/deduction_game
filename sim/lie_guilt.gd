## "A lie about me that I know is false" (docs/design/lied_about_me.md; Michael, Nov 30), the
## behaviour side: how sure an NPC is that a claim about itself was a lie, not an honest slip.
## It asks the judge's own helper (SourceDoubt.innocent_share_of_claim, Lantern's part 1), so
## the judge and behaviour never disagree on whether it was a lie. guilt = 1 - innocent share.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const Activity = preload("res://workshop/live_activity_base.gd")
const ReasonAttribution = preload("res://workshop/reason_attribution.gd")


## What `n` knows of the case for the helper: the town's public view (ReasonAttribution), its
## own nights at home (as WorkshopBridge.own_home builds them, from its own history), and the
## script's public facts the helper reads (the Confessor's share, the minions).
static func view_for(w, n) -> Dictionary:
	var view: Dictionary = ReasonAttribution.public_view_from_world(w)
	var nights: Dictionary = {}
	for key in n.history:
		if str(key).ends_with(":3") and str(n.history[key]).begins_with("home"):
			nights[str(key).trim_suffix(":3")] = Tuning.Workshop.OWN_ERR
	view["own_home"] = {"self": n.id, "block": n.home_block, "nights": nights}
	var sc = w.case_script
	var town: Array = sc.town if sc != null else ScriptDef.DEFAULT_TOWN
	var dealt: float = clampf(float(C.SETUPS.get(w.n_npcs, {}).get("town", town.size())) / float(town.size()), 0.0, 1.0) if not town.is_empty() else 0.0
	view["confessor_share"] = dealt if "confessor" in town else 0.0
	view["veteran_share"] = dealt if "veteran" in town else 0.0  # another reason for a quiet night (LiveActivity.quiet_rivals)
	# Who could still be the Confessor, as the judge has it (LiveAssessment.prepare; Michael, Dec 21).
	var gifts: Dictionary = {n.id: [n.role]}
	for id in n.known_claims:
		var heard: String = str(n.known_claims[id].get("role", ""))
		if heard != "" and id != n.id:
			gifts[id] = [heard]
	for pc in w.standing_claims():
		if str(pc["who"]) != n.id:
			gifts[str(pc["who"])] = gifts.get(str(pc["who"]), []) + [str(pc["role"])]
	Activity.mark_confessor_open(view, gifts)
	view["script_town"] = town.duplicate()
	view["script_minions"] = (sc.minions if sc != null else ScriptDef.default_minions()).duplicate()
	return view


## Whether `n`, told by `teller_id` that it was out on night `night` when it was home, sets the
## Changeling's stolen face aside ("I was home, you're lying"): a roll on its Confidence and its
## trust in the teller (Michael, Dec 7). The chance is Confidence x 2 x (1 - trust): its
## Confidence for a teller it holds at the neutral 0.5, less for one it trusts (none at full
## trust), more for one it distrusts (twice its Confidence, capped at certain). No new number.
## Decided once per lie, at the first weighing, and remembered, so gossip and a later press
## read the same answer; drawn from a hash of the case seed and the three, not the world's
## stream, so no other roll shifts.
static func sets_face_aside(w, n, teller_id: String, night: int) -> bool:
	var key: String = "face_aside:%s:%d" % [teller_id, night]
	if n.dialogue_memory.has(key):
		return bool(n.dialogue_memory[key])
	n.dialogue_memory[key] = face_aside_chance(n, teller_id) > _face_roll(w, n, teller_id, night)
	return bool(n.dialogue_memory[key])


static func face_aside_chance(n, teller_id: String) -> float:
	var c: float = clampf(float(n.traits.get("confidence", 0.5)), 0.0, 1.0)
	var t: float = clampf(float(n.npc_trust.get(teller_id, 0.5)), 0.0, 1.0)
	return clampf(c * 2.0 * (1.0 - t), 0.0, 1.0)


static func _face_roll(w, n, teller_id: String, night: int) -> float:
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, n.id, teller_id, night, "face_aside"])
	return r.randf()


## Whether `teller_id` has told of calling `n` out that night, as the Confessor (true or made up). Then a sighting
## of `n` out is that summons, never a lie to it (SourceDoubt.innocent_share_of_claim). Read from what's been told, since
## a meeting's facts reach the listener's own record only once the speaker is done (playtest 84166: Fenwick's
## trust in Odette collapsed between the two).
static func told_summons(w, n, teller_id: String, night: int) -> bool:
	if not w.by_id.has(teller_id):
		return false
	var t = w.by_id[teller_id]
	return t.claim_public and str(t.claimed_role) == "confessor" and t.info_log.any(func(e): return str(e.get("role", "")) == "confessor" \
		and bool(e.get("shared", false)) and int(e.get("day", -1)) == night and str(e.get("data", {}).get("target", "")) == n.id)

## Whether `n` met the Changeling in its own face on night `night`: then anyone who says they saw `n` out that night saw that face, and isn't lying to
## it. An exception to the roll on its Confidence (sets_face_aside; Michael, Dec 6 and 7), from before anyone could meet their own face; approved by
## Michael, Dec 26 (playtest 70821: Edda, who had met it, took Agnes for a liar). An evil one's made-up meeting counts once it has told the town of it.
static func met_own_face(n, night: int) -> bool:
	var OwnFace = load("res://sim/own_face.gd")
	var b: Dictionary = OwnFace.of_night(n, night)
	return not b.is_empty() and (not b.get("fake", false) or OwnFace.told_town(n, night))

## How sure `n` is that `teller_id`'s claim about it was a lie: 1 - the honest-mistake share,
## or -1 when the claim isn't provably false to it. `claim`: {"kind": "sighting", "night"} (a
## sighting of it out) or {"kind": "nightwatch", "night", "seen"} (a Night Watch list;
## a Wakeman's one person with "role": "wakeman"). `says_home`: judge it as if `n` had been home that night, as an evil soul told the town it was
## (MindDefence._good_self_catches_lie).
static func guilt(w, n, teller_id: String, claim: Dictionary, says_home: bool = false) -> float:
	var night: int = int(claim.get("night", -1))
	var card: Dictionary
	var nightwatch: bool = str(claim.get("kind", "")) == "nightwatch"
	# The judge's helper has the same rule, from the cards it holds (SourceDoubt._told_of_summons, Lantern).
	if not nightwatch and told_summons(w, n, teller_id, night):
		return -1.0
	if (not nightwatch or n.id in claim.get("seen", [])) and met_own_face(n, night):
		return -1.0
	if nightwatch:
		var role: String = str(claim.get("role", "nightwatch"))
		card = {"kind": "report", "role": role, "source": teller_id, "night": night,
			"data": {"who": n.id, "out": n.id in claim.get("seen", []), "block": str(claim.get("block", ""))} if role == "wakeman" else {"seen": claim.get("seen", []).duplicate()}}
	else:
		card = {"kind": "sighting", "source": teller_id, "subjects": [n.id], "night": night}
	var view: Dictionary = view_for(w, n)
	if says_home:
		view["own_home"]["nights"][str(night)] = Tuning.Workshop.OWN_ERR
	var share: float = SourceDoubt.innocent_share_of_claim(view, card, n.id)
	# With a Changeling on the script, the face it may have worn is in the listener's own judge
	# (Lantern, Dec 6: one rules-only estimate, no tuned share): its honest share for the teller.
	# A Night Watch naming me saw a face as a glimpse does (Codex on #780), so it's judged as one;
	# the list's own honest mistakes (a broken or poisoned watch) stay in the claim's share, and
	# either explanation clears the teller.
	var sc = w.case_script
	if sc != null and "changeling" in sc.minions and (not nightwatch or n.id in claim.get("seen", [])):
		var rf: Dictionary = reading_false(w, n, teller_id, {"kind": "sighting", "day": night, "block": str(claim.get("block", ""))})
		if not rf.is_empty():
			# The stolen face is the judge's doubt; whether the listener lets it excuse this lie about
			# itself is a roll on its Confidence (Michael, Dec 6-7): set aside, "I was home, you're
			# lying"; kept, the teller gets the benefit of the doubt.
			var honest: float = float(rf.get("honest_share", 1.0)) - (float(rf.get("face_share", 0.0)) if sets_face_aside(w, n, teller_id, night) else 0.0)
			var judged: float = clampf(float(rf.get("p_false", 0.0)) * (1.0 - clampf(honest, 0.0, 1.0)), 0.0, 1.0)
			return judged if not nightwatch or share < 0.0 else judged * (1.0 - clampf(share, 0.0, 1.0))
	return -1.0 if share < 0.0 else clampf(1.0 - share, 0.0, 1.0)


## How sure `n` can be that `teller_id`'s reading `entry` (an info_log entry: day, phase, role,
## data) is false, from its own judge (SourceDoubt.reading_false_share, Lantern): {p_false,
## honest_share}, or {} when it can't be scored (a Night Watch route list, no judge attached to
## this world, no plan for `n` yet). Guilt for the teller is p_false x (1 - honest_share).
static func reading_false(w, n, teller_id: String, entry: Dictionary) -> Dictionary:
	if not w.workshop_reading_false.is_valid():
		return {}
	var out = w.workshop_reading_false.call(n, teller_id, entry)
	return out if out is Dictionary else {}
