## Burdens prototype, stage 2: Unrequited (docs/design/burdens.md §2 and §9 items 11-14). The
## holder trusts the beloved near the maximum, visits their door on some nights (their grave
## once they're dead), holds back a reading that strongly implicates them unless it's itself
## nominated, and a confession names the love: "X admitted they have an Unrequited love for Y".
extends SceneTree
const Game = preload("res://game/game.gd")
const Burdens = preload("res://sim/burdens.gd")
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _init() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(54875, 10)
	var w = g.w
	var goods: Array = w.living_good()
	var o = goods[0]
	var b = null
	for m in w.npcs:
		if m != o and m.home_block != o.home_block:
			b = m
			break
	for m in w.npcs:
		m.secret_mod = "" if m.secret_mod in ["marked", "unrequited", "ill_omened"] else m.secret_mod
		m.secret = {}
	o.secret_mod = "unrequited"
	o.beloved = b.id
	o.burden_self_known = true
	Burdens.setup_unrequited(w)
	_check(o.secret.get("kind", "") == "unrequited" and o.secret.get("dest", "") == b.home_block, "the holder's errand is the beloved's door")
	_check(o.npc_trust[b.id] >= 0.9, "and it trusts the beloved near the maximum")
	# Visits: every night (UNREQUITED_VISIT_CHANCE = 1.0), to the beloved's block.
	var visits: int = 0
	var gap: int = 0
	var worst_gap: int = 0
	for d in range(1, 41):
		w.day = d
		o.out_last_night = false
		var v: String = Burdens.unrequited_visit(w, o)
		if v != "":
			visits += 1
			gap = 0
			if v != b.home_block:
				_check(false, "a visit goes to the beloved's block")
		else:
			gap += 1
			worst_gap = maxi(worst_gap, gap)
	_check(visits == 40, "it visits every night (%d of 40)" % visits)
	_check(worst_gap == 0, "no missed nights when walking every night")
	# Same-block beloved: walking to someone on the same block still counts as being out.
	var same_blk = null
	for m in w.npcs:
		if m != o and m.home_block == o.home_block:
			same_blk = m
			break
	if same_blk != null:
		var prev_b: String = o.beloved
		o.beloved = same_blk.id
		o.out_last_night = false
		w.day = 41
		_check(Burdens.unrequited_visit(w, o) == o.home_block, "walking to a same-block beloved still returns their block (counts as out)")
		o.beloved = prev_b
	o.out_last_night = true
	_check(Burdens.unrequited_visit(w, o) == "", "not on a night it's already out on other business")
	o.out_last_night = false
	# Withholding: a strong reading against the beloved is held back; a weak one isn't.
	var strong: Dictionary = {"role": "seer", "day": 1, "data": {"pair": [b.id, goods[2].id], "yes": true}, "text": "x", "shared": false}
	var weak: Dictionary = {"role": "dowser", "day": 1, "data": {"group": [b.id, goods[2].id, goods[3].id, goods[4].id], "yes": true, "block": "market"}, "text": "x", "shared": false}
	var strong_held: bool = Burdens.withholds_for_beloved(w, o, strong)
	_check(strong_held == (b.id in Burdens.Gifts.implicated(strong) and Burdens.Gifts.implicated(strong).size() <= 2), "a reading naming the beloved among two is held back")
	_check(not Burdens.withholds_for_beloved(w, o, weak), "one naming them among four isn't")
	w.meeting["pending"] = {"nominee": o.id}
	_check(not Burdens.withholds_for_beloved(w, o, strong), "nominated itself, it gives the evidence up")
	w.meeting["pending"] = {}
	# The reveal's card.
	var fact: Dictionary = Burdens.with_errand(w, o, {"kind": "secret", "subject": [o.id], "owner": o.id, "source": o.id, "secret_kind": "unrequited", "text": "old"})
	_check(fact["beloved"] == b.id and fact["burden"] and fact["text"] == "%s admitted they have an Unrequited love for %s." % [o.name, b.name], "a confession names the love, and carries the beloved")
	_check(fact.has("observed_at"), "and is dated")
	# The reveal's cost: a listener trusts the Unrequited less, once.
	var l = goods[3]
	l.npc_trust[o.id] = 0.6
	Burdens.reveal_cost(w, o, [l])
	var expect: float = 0.6 - (Tuning.Trust.SECRET_SPREAD_BASE + Tuning.Trust.SECRET_SPREAD_PRIVACY * float(o.traits.get("privacy", 0.5)))
	_check(is_equal_approx(l.npc_trust[o.id], expect), "hearing the reveal, a listener trusts the Unrequited less, by the secret-spread amount")
	Burdens.reveal_cost(w, o, [l])
	_check(is_equal_approx(l.npc_trust[o.id], expect), "only once")
	# The spell breaks at the level that drives a good NPC's accusations.
	o.suspicion[b.id] = Tuning.Meeting.ACCUSE_SUSPICION_PIVOT - 0.05
	_check(Burdens.spell_breaks(w, o).is_empty(), "below the accusing level, the spell holds")
	o.suspicion[b.id] = Tuning.Meeting.ACCUSE_SUSPICION_PIVOT + 0.01
	var sb: Dictionary = Burdens.spell_breaks(w, o)
	_check(not sb.is_empty() and sb["fact"].get("spell_broken", false) and sb["fact"].get("public", false), "at it, the Unrequited gives the burden up before the town")
	_check(not Burdens.withholds_for_beloved(w, o, strong) and Burdens.unrequited_visit(w, o) == "", "and stops shielding and visiting them")
	o.dialogue_memory.erase("unrequited_spell_broken")
	o.suspicion[b.id] = 0.1
	# The grave.
	b.alive = false
	var grave: String = ""
	for d in range(41, 61):
		w.day = d
		o.out_last_night = false
		var v2: String = Burdens.unrequited_visit(w, o)
		if v2 != "":
			grave = v2
			break
	_check(grave == "hill" and o.secret["dest"] == "hill" and "grave" in o.secret["me"], "once the beloved is dead, it visits their grave on Chapel Hill")
	_evil_bluff()
	_spell_blocks_nomination_and_pile_on()
	print("Unrequited: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _evil_bluff() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(54875, 10)
	var w = g.w
	w.day = 2
	if not "unrequited" in w.case_script.secrets:
		w.case_script.secrets.append("unrequited")
	for m in w.npcs:
		if m.secret_mod == "unrequited":
			m.secret_mod = ""
	var e = w.npcs.filter(func(m): return m.is_evil() and not C.is_demon(m.role))[0]
	if str(w.evil_plan["bluffs"].get(e.id, "")) == "":
		w.evil_plan["bluffs"][e.id] = "clerk"
	var other: String = ""
	for blk in C.BLOCKS.keys():
		if blk != e.home_block and blk != "hill" and not w.npcs.any(func(m): return m.alive and m != e and m.home_block == blk):
			other = blk
	if not w.evil_plan.has("burden_bluffs"):
		w.evil_plan["burden_bluffs"] = {}
	w.evil_plan["burden_bluffs"][e.id] = "unrequited"  # set on the bluff, to test the fit alone
	if other != "":
		_check(Burdens.evil_unrequited_bluff(w, e, 1, other).is_empty(), "evil never answers a sighting on a block no beloved could explain")
	var target = w.living_good().filter(func(m): return m.home_block != e.home_block)[0]
	var ub: Dictionary = Burdens.evil_unrequited_bluff(w, e, 1, target.home_block)
	_check(not ub.is_empty() and w.by_id[ub["fact"]["beloved"]].home_block == target.home_block, "a sighting on a block where someone lives: evil claims to love someone who lives there")
	_check(ub["fact"].get("secret_kind", "") == "unrequited" and "Unrequited love" in str(ub["fact"].get("text", "")), "with the same card the real one gives")
	var far: String = ""
	for blk in C.BLOCKS.keys():
		if blk != target.home_block and blk != e.home_block and blk != "hill":
			far = blk
	_check(Burdens.evil_unrequited_bluff(w, e, 2, far).is_empty(), "once claimed, a sighting elsewhere doesn't fit the same beloved")
	_check(not Burdens.evil_unrequited_bluff(w, e, 2, e.home_block).is_empty(), "but one on its own block, leaving home, does")
	# The judge's visit rule (Michael, Nov 23: no bluff a judge would see through). A fresh
	# evil, so no beloved is claimed yet.
	var e2 = w.npcs.filter(func(m): return m.is_evil() and m != e)[0]
	var dests: Array = []
	for m in w.npcs:
		if m.alive and m != e2 and m.home_block != e2.home_block and not (m.home_block in dests):
			dests.append(m.home_block)
	if dests.size() >= 2:
		# Seen leaving home, but it really went to dests[0]: only a love there explains both.
		e2.history[w.time_key(3, C.NIGHT)] = "night:" + str(dests[0])
		var b3: String = Burdens.unrequited_bluff_beloved(w, e2, 3, e2.home_block)
		_check(b3 != "" and w.by_id[b3].home_block == dests[0], "seen leaving home, it names a love on the block it really went to, which another witness may have seen")
		_check(Burdens.unrequited_bluff_beloved(w, e2, 3, str(dests[1])) == "", "never a sighting on a third block, which no single visit explains")
		e2.history.erase(w.time_key(3, C.NIGHT))
	# Playtest 90470: never a beloved it has turned on before the town, nor its scapegoat.
	var b_any: String = Burdens.unrequited_bluff_beloved(w, e2, 3, e2.home_block)
	if b_any != "":
		w.public_event("accusation", [b_any], e2.id)
		var b_after: String = Burdens.unrequited_bluff_beloved(w, e2, 3, e2.home_block)
		_check(b_after != b_any, "it never names a beloved it has publicly accused")
		w.public_log.pop_back()
		var sg_saved: String = str(w.evil_plan.get("scapegoat", ""))
		w.evil_plan["scapegoat"] = b_any
		_check(Burdens.unrequited_bluff_beloved(w, e2, 3, e2.home_block) != b_any, "nor its scapegoat")
		w.evil_plan["scapegoat"] = sg_saved
	else:
		_check(false, "a beloved fits the home-block sighting (fixture)")
	var mate = w.npcs.filter(func(m): return m != e2 and m.home_block == e2.home_block)
	if not mate.is_empty():
		_check(Burdens._visit_fits(w, e2, mate[0], 3, [e2.home_block]), "a love who shares its home explains being seen out on that block")
	# Contested bluff: evil may still sometimes bluff Unrequited even if someone already claimed it.
	if str(w.evil_plan["bluffs"].get(e2.id, "")) == "":
		w.evil_plan["bluffs"][e2.id] = "clerk"
	w.evil_plan["burden_bluffs"].erase(e2.id)
	w.burden_claims["unrequited"] = [e.id]
	w.burden_claims["unrequited:public"] = [e.id]
	var contested_hits: int = 0
	for d_try in range(1, 61):
		w.day = d_try
		w.evil_plan["burden_bluffs"].erase(e2.id)
		if Burdens.evil_burden_bluff(w, e2, "unrequited", "contested test %d" % d_try):
			contested_hits += 1
	_check(contested_hits > 0 and contested_hits < 60, "evil can sometimes bluff Unrequited even when already claimed (%d of 60)" % contested_hits)
	w.day = 2
	w.burden_claims["marked"] = [e.id]
	w.burden_claims["marked:public"] = [e.id]
	w.evil_plan["burden_bluffs"].erase(e2.id)
	_check(not Burdens.evil_burden_bluff(w, e2, "marked", "contested marked"), "other burdens (Marked) still cannot be bluffed when already claimed")
	# Public Unrequited bluff (meeting defence / podium press) records public claim.
	w.evil_plan["burden_bluffs"][e2.id] = "unrequited"
	w.evil_plan["unrequited_beloved"].erase(e2.id)
	var ub_pub: Dictionary = Burdens.evil_unrequited_bluff(w, e2, 1, e2.home_block, true, "town")
	_check(not ub_pub.is_empty() and bool(ub_pub["fact"].get("public", false)) and e2.id in w.burden_claims.get("unrequited:public", []), "public Unrequited bluff marks the fact public and records a public claim")
	w.evil_plan["unrequited_beloved"].erase(e2.id)
	# Podium press_card on a sighting: owns night_accounts AND delivers secret_claim with beloved to town listeners.
	var Podium = load("res://sim/mind_podium.gd")
	var Defence = load("res://sim/mind_defence.gd")
	var SharedLedger = load("res://workshop/shared_ledger.gd")
	var Bridge = load("res://game/workshop_bridge.gd")
	e2.dialogue_memory.erase("night_accounts")
	w.evil_plan["bluffs"][e2.id] = "clerk"
	w.evil_plan["burden_bluffs"][e2.id] = "unrequited"
	var pod_card: Dictionary = {"kind": "sighting", "source": "player", "subject": [e2.id], "day": 1, "phase": C.NIGHT, "block": e2.home_block}
	var pod_res: Dictionary = Podium.press_card(w, e2, pod_card, true)
	var pod_beloved: String = str(w.evil_plan["unrequited_beloved"].get(e2.id, ""))
	var pod_acct: Dictionary = e2.dialogue_memory.get("night_accounts", {}).get("1", {})
	_check(pod_res.get("outcome", "") == "secret" and pod_acct.get("home", true) == false and str(pod_acct.get("block", "")) == e2.home_block, "podium Unrequited bluff records night_accounts as out on that block")
	var listener = w.living_good()[0]
	var pod_prep: Dictionary = SharedLedger.prepare(Bridge.capture(g, [], listener.id, "private", listener), {}, listener.ledger)
	var pod_has_claim: bool = pod_prep.get("prepared", {}).get("view", {}).get("cards", []).any(func(c): return c.get("kind", "") == "secret_claim" and c.get("source", "") == e2.id and str(c.get("data", {}).get("secret_kind", "")) == "unrequited" and str(c.get("data", {}).get("beloved", "")) == pod_beloved)
	_check(pod_has_claim, "podium Unrequited bluff delivers secret_claim with beloved to living listeners' judge view")
	# Meeting defence step 2b: owns night_accounts AND delivers secret_claim with beloved via workshop_card.
	var g2 = Game.new()
	g2.detailed_logging = false
	g2.new_case(54875, 10)
	var w2 = g2.w
	w2.day = 2
	w2.phase = C.AFTERNOON
	if not "unrequited" in w2.case_script.secrets:
		w2.case_script.secrets.append("unrequited")
	var ed = w2.npcs.filter(func(m): return m.is_evil() and not C.is_demon(m.role))[0]
	var acc = w2.living_good()[0]
	w2.evil_plan["bluffs"][ed.id] = "clerk"
	w2.evil_plan["burden_bluffs"] = {ed.id: "unrequited"}
	ed.dialogue_memory.erase("night_accounts")
	var Mind = load("res://sim/mind.gd")
	var s_eid: String = "sighting:%s:%s:1:%s" % [acc.id, ed.id, ed.home_block]
	Mind.ledger_hear(w2, acc, s_eid, [[ed.id, 0.25]], 1.0, [], {"kind": "sighting", "channel": "movement_out", "subject": [ed.id], "day": 1, "block": ed.home_block, "why": "seen out at night"})
	var def_res: Dictionary = Defence.defend_self(w2, ed, acc.id, [{"kind": "sighting", "source": acc.id, "subject": [ed.id], "day": 1, "phase": C.NIGHT, "block": ed.home_block}])
	var def_beloved: String = str(w2.evil_plan.get("unrequited_beloved", {}).get(ed.id, ""))
	var def_acct: Dictionary = ed.dialogue_memory.get("night_accounts", {}).get("1", {})
	_check("secret" in def_res.get("moves", []) and def_acct.get("home", true) == false and str(def_acct.get("block", "")) == ed.home_block, "meeting defence Unrequited bluff records night_accounts as out on that block")
	var def_listener = w2.living_good().filter(func(m): return m != acc)[0]
	var def_prep: Dictionary = SharedLedger.prepare(Bridge.capture(g2, [], def_listener.id, "private", def_listener), {}, def_listener.ledger)
	var def_has_claim: bool = def_prep.get("prepared", {}).get("view", {}).get("cards", []).any(func(c): return c.get("kind", "") == "secret_claim" and c.get("source", "") == ed.id and str(c.get("data", {}).get("secret_kind", "")) == "unrequited" and str(c.get("data", {}).get("beloved", "")) == def_beloved)
	_check(def_has_claim, "meeting defence Unrequited workshop_card reaches the judge as secret_claim with beloved")
	# A beloved killed on night 4: their door fits nights up to 4, their grave only after.
	var v = w.living_good().filter(func(m): return m.home_block != e2.home_block and m.home_block != "hill" and e2.home_block != "hill")
	if not v.is_empty():
		var vv = v[0]
		vv.alive = false
		vv.death_day = 4
		vv.death_cause = "demon"
		_check(Burdens._visit_fits(w, e2, vv, 4, [vv.home_block]), "a Demon's victim was alive the night they died: their door fits that night")
		_check(not Burdens._visit_fits(w, e2, vv, 3, ["hill"]), "and their grave doesn't fit a night before it")
		_check(Burdens._visit_fits(w, e2, vv, 5, ["hill"]), "but does after")
		# Answering for a night they were alive, it speaks of their door, not their grave.
		w.evil_plan["unrequited_beloved"][e2.id] = vv.id
		w.evil_plan["burden_bluffs"][e2.id] = "unrequited"
		if str(w.evil_plan["bluffs"].get(e2.id, "")) == "":
			w.evil_plan["bluffs"][e2.id] = "clerk"
		var ub4: Dictionary = Burdens.evil_unrequited_bluff(w, e2, 4, vv.home_block)
		_check(not ub4.is_empty() and "door" in str(ub4["line"].get("statement", ub4["line"].get("text", ""))), "a sighting at a dead love's door, from a night they lived, is answered with the door, not the grave (%s)" % str(ub4.get("line", {})))
		vv.alive = true
		vv.death_day = -1
		vv.death_cause = ""


## Under the spell, it never nominates its beloved, nor speaks against them from the podium
## (Michael, Dec 4; Steward #695 A1). Once the spell breaks it may. Its vote is untouched.
func _spell_blocks_nomination_and_pile_on() -> void:
	var MM = load("res://sim/mind_meeting.gd")
	var MS = load("res://sim/mind_support.gd")
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(54875, 10)
	var w = g.w
	w.day = 4
	var o = w.living_good()[0]
	var b = w.living_good()[1]
	for m in w.npcs:
		m.secret_mod = "" if m.secret_mod in ["marked", "unrequited", "ill_omened"] else m.secret_mod
		o.suspicion[m.id] = 0.0
	o.secret_mod = "unrequited"
	o.beloved = b.id
	o.suspicion[b.id] = 0.97
	o.cleared.erase(b.id)
	var m: Dictionary = w.meeting
	m["nominated"] = []
	m["nominators"] = []
	var pick = MM._good_nomination_impl(w, o, m, "", 0)
	_check(pick == null or str(pick.get("nominee", "")) != b.id, "under the spell, it never nominates its beloved, however it suspects them")
	var against: int = 0
	for i in 30:
		var c: Dictionary = MS._choose_good(w, o, b, {"nominator": "", "accused": 0})
		if str(c.get("side", "")) == "against":
			against += 1
	_check(against == 0, "nor speaks against them from the podium (%d of 30)" % against)
	# Nor calls the beloved a liar for claiming its own gift (Codex on #745).
	b.claim_public = true
	b.claimed_role = o.role
	o.claim_public = false
	_check(not MS._counter_claim_ready(w, o, b), "nor calls them a liar for claiming its own gift")
	o.dialogue_memory["unrequited_spell_broken"] = true
	_check(MS._counter_claim_ready(w, o, b), "once the spell breaks, it may counter-claim them")
	b.claim_public = false
	b.claimed_role = ""
	pick = MM._good_nomination_impl(w, o, m, "", 0)
	_check(pick != null and str(pick.get("nominee", "")) == b.id, "once the spell breaks, it may nominate them")
