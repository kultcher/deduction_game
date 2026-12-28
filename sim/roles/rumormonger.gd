## Rumormonger role definition and simulation hooks.
##
## Shape: SECRET_PAIR (starts knowing that one of two people carries a particular secret).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "rumormonger"
	display_name = "Rumormonger"
	align = "good"
	kind = "info"
	tags = ["first_night_info"]
	first_night = true
	desc = "Starts knowing that one of two people carries a particular burden."
	shape = "SECRET_PAIR"
	cannot_hold_solo_secret = true


func clears(d: Dictionary) -> Array:
	return d.get("pair", [])


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	return "%s = %s?" % [content().secret_name(d.get("secret", "")), _names(d.get("pair", []), nm)]


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	var C = content()
	var broken: bool = n.gift_broken()
	var holders: Array = w.npcs.filter(func(m): return m != n and m.secret_mod != "")
	var ok: bool = true
	var pair: Array = []
	var sk: String = ""
	if holders.is_empty() or broken:
		var plain: Array = w.npcs.filter(func(m): return m != n and m.secret_mod == "")
		# No broken reading clears evil's Demon frame (Michael, Dec 12): a burden speaks for the
		# pair, so a broken one, with the Storyteller at work, never names the frame. The same
		# shuffle as before, the frame passed over (unless only two would be left).
		var order: Array = w.shuffled(plain)
		var st = w.storyteller
		if broken and st != null and st.is_active() and order.size() > 2:
			var df: String = load("res://sim/evil_frames.gd").frame(w, "demon")
			order = order.filter(func(m): return m.id != df)
		pair = order.slice(0, 2).map(func(m): return m.id)
		sk = w.pick(w.case_script.secrets)
		if broken and st != null and st.is_active():
			var told: Dictionary = st.choose_mistaken(w, "rumormonger_broken", _useful_lies(w, order, holders), [{"pair": pair, "secret": sk}], {"for": n.id})
			pair = told.pair
			sk = told.secret
		ok = false
	else:
		var h = w.pick(holders)
		sk = h.secret_mod
		var other = w.pick(w.npcs.filter(func(m): return m != n and m != h))
		# The Storyteller chooses who, not how often: whether the other name is someone evil stays the even draw's, about 2 in 5 of these pairs,
		# or a pair would say too much about both (Michael, Dec 26: "maybe 1/3 or 2/5").
		var st = w.storyteller
		if st != null and st.is_active():
			var alike: Array = w.npcs.filter(func(m): return m != n and m != h and m.is_evil() == other.is_evil())
			other = st.choose(w, "rumormonger_partner", alike, func(m): return partner_score(w, m, sk), {"for": n.id, "burden": sk, "evil": other.is_evil()}, true)
		pair = w.shuffled([h.id, other.id])
	return {
		"data": {"pair": pair, "secret": sk},
		"true": ok,
		"text": "I heard that one of %s is %s" % [w._names(pair), w._secret_phrase(sk)],
	}


## What a poisoned rumour could say that serves evil (Michael, Dec 28; docs/roles/rumormonger.md, Part 3): two good people who may be Delusional, which
## casts doubt on their gifts and, where somebody really is, hides them; or, with no Delusional on the script, the burden in play put on two others.
## `plain` holds nobody with a burden, so none of these is ever true. The rest of the time it's drawn at random, as before.
static func _useful_lies(w, plain: Array, holders: Array) -> Array:
	var goods: Array = plain.filter(func(m): return not m.is_evil())
	if "delusional" in w.case_script.secrets:
		return [{"pair": [goods[0].id, goods[1].id], "secret": "delusional"}] if goods.size() >= 2 else []
	if holders.is_empty() or plain.size() < 2:
		return []
	return [{"pair": [plain[0].id, plain[1].id], "secret": holders[0].secret_mod}]


## How much `m` helps evil as the other name beside a burden's real holder (Michael, Dec 26; docs/design/storyteller.md). Someone evil who could claim that burden
## and has something for it to explain; or someone good evil isn't framing, since the pair speaks for them both.
static func partner_score(w, m, burden: String) -> float:
	if not m.is_evil():
		return 0.0 if load("res://sim/evil_frames.gd").is_frame(w, m.id) else 1.0
	var bluff: Dictionary = load("res://sim/content.gd").ROLES.get(str(w.evil_plan.get("bluffs", {}).get(m.id, "")), {})
	var fits: bool = false
	match burden:
		"unrequited":   # out at night, with no walking gift to say why
			fits = load("res://sim/vigil_suspect.gd").walks(m) and not bluff.get("night_walk", false)
		"marked":   # what a true reading against them would be put down to: the Demon has the most to lose by one
			fits = m.id == w.demon_id
		"delusional":   # a gift whose made-up readings may be caught out
			fits = str(bluff.get("kind", "")) == "info"
	return 1.0 if fits else 0.0   # Ill-Omened: evil can claim it only once the real one is dead, so anyone does


func generate_bluff_reading(w, n, _plan: Dictionary, s: String, mate, _asked: Array) -> Dictionary:
	if w.day != 0:
		return {}
	var C = content()
	# The Ill-Omened is in play, and evil knows who it is: it says so, and puts a teammate beside them (Michael, Dec 28). It's true, so nothing that
	# comes out later catches it. Not where they're evil's Demon frame, which no made-up reading may clear (Michael, Dec 12).
	var omen: String = _omen_to_name(w, n)
	if omen != "":
		var beside: Array = w.shuffled([omen, mate.id])
		return {
			"entry": {"data": {"pair": beside, "secret": "ill_omened"}, "text": "I heard that one of %s is %s" % [w._names(beside), w._secret_phrase("ill_omened")]},
			"why": "named %s, the real Ill-Omened, beside %s, a fellow evil, whom the town should now fear to hang" % [omen, mate.id],
		}
	# Michael, Nov 18: now and then it implies two good townsfolk may be Delusional, which
	# casts doubt on whatever gifts they later claim; otherwise covering a teammate is still
	# the better lie, since a wrong Rumormonger reading is very hard to catch out.
	var goods: Array = w.living_good().filter(func(x): return x != n)
	if "delusional" in w.case_script.secrets and goods.size() >= 2 and w.chance(Tuning.Evil.BLUFF_BLEND_PROB):
		var two: Array = w.shuffled(goods).slice(0, 2).map(func(x): return x.id)
		return {
			"entry": {"data": {"pair": two, "secret": "delusional"}, "text": "I heard that one of %s is %s" % [w._names(two), w._secret_phrase("delusional")]},
			"why": "implied that %s or %s, both good, might be Delusional, to cast doubt on their gifts" % [two[0], two[1]],
		}
	var other = w.pick(w.living_good().filter(func(x): return x.id != s))
	var pair: Array = w.shuffled([mate.id, other.id])
	# Where it can't name the real Ill-Omened, it doesn't put that Burden on anyone else: they'd say so if they were nominated.
	var burdens: Array = w.case_script.secrets.filter(func(b): return b != "ill_omened" or str(w.evil_plan.get("omen_holder", "")) == "")
	var sk: String = w.pick(burdens if not burdens.is_empty() else w.case_script.secrets)
	# Each burden covers a fellow evil differently (burdens prototype): every lie has its reason.
	var cover: Dictionary = {
		"marked": "a reason any evil reading of them could be put down to the mark",
		"ill_omened": "a reason the town should fear to hang them",
		"unrequited": "a reason to have been out at night",
	}
	var why: String = "gave %s, a fellow evil, %s" % [mate.id, cover.get(sk, "a harmless secret to own to")]
	var entry: Dictionary = {
		"data": {"pair": pair, "secret": sk},
		"text": "I heard that one of %s is %s" % [w._names(pair), w._secret_phrase(sk)],
	}
	return {"entry": entry, "why": why}


## The real Ill-Omened, where evil's rumour can name them, else "".
static func _omen_to_name(w, n) -> String:
	var h: String = str(w.evil_plan.get("omen_holder", ""))
	return "" if h == n.id or not w.by_id.has(h) or load("res://sim/evil_frames.gd").frame(w, "demon") == h else h


## The same secret on a pair with a bystander in one place (FabricationCheck: a better lie).
func bluff_alternatives(w, n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var pair: Array = d.get("pair", [])
	var sk: String = str(d.get("secret", ""))
	var out: Array = []
	# A true rumour of the Ill-Omened stays true: only the other name changes. If evil has come to frame the holder as the Demon since, they can't be named
	# at all, and nobody else may be given their Burden, so it becomes another one (Codex on #1624).
	var omen: String = str(w.evil_plan.get("omen_holder", "")) if sk == "ill_omened" else ""
	var burdens: Array = [sk]
	var swapped: Array = pair.filter(func(id): return id != omen)
	if omen in pair and _omen_to_name(w, n) == "":
		burdens = w.case_script.secrets.filter(func(b): return b != "ill_omened")
		swapped = [omen]
	for i in range(pair.size()):
		if not pair[i] in swapped:
			continue
		for b in bluff_bystanders(w, n):
			if b in pair:
				continue
			var p2: Array = pair.duplicate()
			p2[i] = b
			for sk2 in burdens:
				out.append({"entry": {"data": {"pair": p2, "secret": sk2}, "text": "I heard that one of %s is %s" % [w._names(p2), w._secret_phrase(sk2)]}, "why": "names %s instead" % str(p2)})
	return cap_alternatives(w, out)
