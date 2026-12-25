## "Who was wearing their face?" (Michael, Dec 10; playtest 73881, Muse #8): a witness who tells of
## seeing someone out at night, after the town has seen that person proven innocent, says aloud that
## it may have been the Changeling in their face. The player hears what the town could conclude;
## the line carries no fact and changes nobody's beliefs.
##   - Only on a script with a Changeling, for a night no Sexton's toll the witness knows of had
##     stopped the faces, and for someone with no known reason to have been out.
##   - Only for someone whose claimed gift the witness knows, and knows stayed in that night: one who
##     never claimed may have been a secret walker (Michael, Dec 10; golden seed 42, where Agnes
##     wondered at the real Dorian, a Lamplighter who died without claiming it).
##   - Once per witness for each night, in private or before the town.
##   - Evil witnesses say it on the same terms, so the line never proves its speaker good
##     (Michael, Dec 10). It reads only what a good witness in their place could know.
extends RefCounted

const C = preload("res://sim/content.gd")
const Burdens = preload("res://sim/burdens.gd")
const KEY = "sighting_borrowed_face"
## Burdens that take nobody out of doors: having told the town of one explains no outing.
const HOME_BURDENS = ["marked", "ill_omened", "delusional"]

## The lines to say after telling the sightings `told` (beliefs), as an Array of none or one.
static func after(w, n, told: Array) -> Array:
	var said: Dictionary = n.dialogue_memory.get("borrowed_faces", {})
	for b in told:
		var night: int = int(b.get("day", -1))
		if said.has(str(night)) or not _wonders(w, n, b):
			continue
		said[str(night)] = true
		n.dialogue_memory["borrowed_faces"] = said
		var o = w.by_id[b.who]
		w.dlog.think(n.id, "borrowed_face", "Saw %s out on night %d, who is proven innocent: wonders aloud who wore that face." % [o.name, night], {"who": o.id, "night": night})
		return [load("res://sim/mind.gd").say_voiced(n, KEY, "But %s's proven good. So who was that, wearing their face?" % o.name, {"name": o.name})]
	return []

static func _wonders(w, n, b: Dictionary) -> bool:
	if w.case_script == null or not "changeling" in w.case_script.minions:
		return false
	# Seen leaving their own house, it was really them: the Changeling's face is only met in the street.
	if b.get("kind", "") != "saw" or int(b.get("phase", -1)) != C.NIGHT or b.get("detail", "") == "leaving_home":
		return false
	var o = w.by_id.get(b.get("who", ""))
	return o != null and o != n and proven(w, o.id) and not known_errand(w, n, o, int(b.day)) and not known_toll(w, n, int(b.day))

## Proven innocent before the town: saved by a Martyr, killed by the Demon, or saying truly that it
## came for them. The Demon kills none of its own, and the dead can't be turned, so a Demon death holds
## whatever a Revenant does. The living can be turned, so a Martyr's save or a ward announced holds only
## if no curse came after it, read in the public record's order (Beadle and Codex on #912).
static func proven(w, id: String) -> bool:
	if w.public_log.any(func(e): return e["kind"] == "demon_death" and id in e["subjects"]):
		return true
	var shown: bool = false
	for e in w.public_log:
		if e["kind"] == "curse":
			shown = false
		elif id in e["subjects"] and (e["kind"] == "ward_announced" or (e["kind"] == "martyr_declared" and e.get("data", {}).get("saved", false))):
			shown = true
	return shown

## Whether a gift's work takes its holder out on `night`, as the town knows the rules: the Medium
## only once the Demon has killed on an earlier night, the Warden and Confessor from their first
## night. In playtest 73881 Bartholomew had claimed the Medium, and was "seen" on the night of the
## first kill, when it had nobody to visit.
static func walks_on(w, role: String, night: int) -> bool:
	if not bool(C.ROLES.get(role, {}).get("night_walk", false)):
		return false
	match role:
		"medium":
			return w.public_log.any(func(e): return e["kind"] == "demon_death" and int(e["day"]) < night)
		"warden":
			return night >= C.role_def("warden").first_guard_night(w)
		"confessor":
			return night >= 1
	return true

## Whether what `o` has said takes it out as a matter of routine explains `night` too (Michael, Dec 22:
## "for routine walkers, they can let their routine walking excuse speak for all nights"): a claimed gift that
## walks every night it can, on a night it could, or a claimed Unrequited love, which visits every night until
## its spell breaks. Then a sighting of it out that night is nothing to deny, good or evil. A gift out only on
## some nights (RoleDef.walks_some_nights) explains only the night it owned.
static func routine_covers(w, o, night: int) -> bool:
	var role: String = str(o.claimed_role)
	if C.has_role_def(role) and not C.role_def(role).walks_some_nights and walks_on(w, role, night):
		return true
	return o.id in Burdens.claimants(w, "unrequited") and not _visits_ended(o, night)


## Whether `n` knows of a reason for `o` to have been out, or can't rule one out: no gift claimed
## that it knows of, a claimed gift that walks that night, a secret
## errand told to the town or to `n`, a Confessor's summons, or `o` having owned to being out that
## night before the town.
static func known_errand(w, n, o, night: int) -> bool:
	var roles: Array = [str(n.known_claims.get(o.id, {}).get("role", ""))]
	if o.claim_public:
		roles.append(str(o.claimed_role))
	roles = roles.filter(func(r): return r != "")
	if roles.is_empty() or roles.any(func(r): return walks_on(w, r, night)):
		return true
	if known_summons(w, n, o, night):
		return true
	# A walking secret told to the town, or to the witness itself (confided or gossiped: known_secrets;
	# Codex on #912), explains an outing.
	var walks_secretly: bool = (o.secret_public or n.known_secrets.has(o.id)) and str(o.secret_mod) != "" and not o.secret_mod in HOME_BURDENS
	if (walks_secretly or o.id in Burdens.known_claimants(w, n, "unrequited")) and not _visits_ended(o, night):
		return true
	var account: Dictionary = o.dialogue_memory.get("night_accounts", {}).get(str(night), {})
	return bool(account.get("public", false)) and account.get("kind", "") in ["alibi", "sighting", "secret"] and not bool(account.get("home", false))

## An Unrequited whose spell broke before the town stops its night visits from that night on
## (the night after day D's meeting is night D), so they're no reason to be out (Beadle on #912).
static func _visits_ended(o, night: int) -> bool:
	return bool(o.dialogue_memory.get("unrequited_spell_broken", false)) and night >= int(o.dialogue_memory.get("unrequited_spell_broken_day", 0))

## Whether `n` knows a Confessor says it met `o` that night: from its own reading, one told to the
## town, or one it heard. The summoned remembers nothing, so no account of theirs would say it
## (Codex on #912).
static func known_summons(w, n, o, night: int) -> bool:
	var of_o: Callable = func(e): return str(e.get("role", "")) == "confessor" and not e.has("withdrawn_day") and int(e.get("day", -1)) == night and str(e.get("data", {}).get("target", "")) == o.id
	for src in w.npcs:
		if src.info_log.any(func(e): return of_o.call(e) and (src == n or (src.claim_public and bool(e.get("shared", false))))) \
				or n.known_claims.get(src.id, {}).get("readings", []).any(of_o):
			return true
	return false

## Whether `n` knows of a Sexton's toll claimed for `night`, true or not: the Changeling walks in its
## own face while the bell holds (Michael, Dec 6).
static func known_toll(w, n, night: int) -> bool:
	for o in w.npcs:
		# The real toll, by the Sexton then good: a curse that turns it later doesn't unring the bell (Codex on #912).
		var tolled: bool = (o.role == "sexton" and o.gift_used and w.sexton_tolled_night == night) \
			or int(o.dialogue_memory.get("fake_toll_night", -1)) == night
		if tolled and (o == n or bool(o.dialogue_memory.get("toll_told_public", false)) \
				or n.known_claims.get(o.id, {}).get("readings", []).any(func(e): return str(e.get("role", "")) == "sexton" and int(e.get("day", -1)) == night)):
			return true
	return false
