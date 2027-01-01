## The case benchmark slate (Michael, Nov 19; Quill with Lantern): standard constructed
## cases, each judged by the Test juror (the canvas's Strong / Moderate / Weak badge) and
## presented to the town, so a change to the judge or the belief model can be checked for
## drift and outliers. Like golden, a script plus a stored baseline report
## (docs/case_slate/), run on demand. Not a CI suite.
##
## Each case is built on a real deal (10 NPCs, seeds from 1): the cards are added to the
## board as the player would hold them, the player files the case about its subject and
## presents it to every living good townsperson but the subject (its sources too), at credibility 0.7 with
## suspicion reset to 0.25. Every gift reading comes from that gift's real (good) holder,
## or the seed is skipped for that case. The subject is the Demon unless the case says
## otherwise; a "<case>_innocent" twin builds the same chain about an innocent, with any lie
## told by a Minion. Recorded per case: the juror's category and strength (likelihood
## ratio), and the town's mean change in suspicion of the subject.
##
##   godot --headless --path . --script res://tools/case_slate.gd -- [--cases N] [--out FILE] [--only a,b]
##   python3 tools/case_slate_report.py FILE [BASELINE]   (the report; against a baseline)
extends SceneTree

const GamePresentation = preload("res://game/game_presentation.gd")
const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const Solver = preload("res://workshop/solver.gd")
const C = preload("res://sim/content.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const MindVote = preload("res://sim/mind_vote.gd")

## Name: what the case is. The order is the report's.
const CASES = {
	"pile": "Two sightings of S, by two witnesses, on two nights (control)",
	"kill_sighting": "A sighting of S on the victim's block on the kill night",
	"vigil_kill": "The player's vigil saw S leave home on the kill night",
	"alibi_sighting": "S's own home alibi + a sighting of S out that night",
	"converging": "The Seer's \"yes\" on S and another + the Dowser's \"a Minion\" between S and the real one",
	"impossible": "S's Gravedigger reading of a hanging that never happened",
	"double_claim": "S claims the gift its real holder also claims",
	"gravedigger": "The Gravedigger's reading that the hanged Minion M was a Minion (subject M)",
	"lamp_alibis": "The Lamplighter's \"1 other out\" + everyone else's home alibi (suspicious)",
	"lamp_count": "The Lamplighter's \"1 other out\", alone (suspicious)",
	"nw_nobody": "The Night Watch saw nobody on S's block + a sighting of S there",
	"guard": "A sighting of S near the guarded door + the Warden's guard, on a quiet night",
	# Strong-tier cases (Seneschal, Nov 19): nothing above landed between Moderate and the
	# impossible reading.
	"seer_twice": "The Seer's \"yes\" on S and one other on night 1, and on S and another on night 2",
	"vigil_seer": "The player's vigil saw S leave home on the kill night + the Seer's \"yes\" on S and one other",
	"stack": "The vigil at the kill + a witness's sighting of S on the victim's block + the Seer's \"yes\" on S twice",
	"two_kills_seer": "Two kills (vigil + witness each) + the Seer's \"yes\" on S twice",
	# Misleading cases (Michael, Nov 19): the same chains about an innocent subject I (a
	# good townsperson), built as they could really arise: an innocent out at night, true
	# readings that name I beside the real evil, or a lie told by evil.
	"pile_innocent": "Two sightings of I out at night",
	"kill_sighting_innocent": "A sighting of I on the victim's block on the kill night",
	"vigil_kill_innocent": "The player's vigil saw I leave home on the kill night",
	"alibi_sighting_innocent": "I's home alibi + a Minion's false sighting of I out that night",
	"converging_innocent": "The Seer's \"yes\" on I and the Demon + the Dowser's \"a Minion\" between I and the real one",
	"double_claim_innocent": "I, the real holder, and the Demon both claim I's gift",
	"gravedigger_innocent": "A Minion's false Gravedigger reading that the hanged I was a Minion",
	"lamp_alibis_innocent": "The Lamplighter's \"1 other out\" + everyone else's home alibi, the Demon's false (suspicious)",
	"lamp_count_innocent": "The Lamplighter's \"1 other out\", alone, filed against I (suspicious)",
	"lamp_bluff_innocent": "A Minion bluffing the Lamplighter: \"1 other out\" + everyone else's true home alibi (suspicious)",
	"nw_nobody_innocent": "The Night Watch saw nobody on I's block + a Minion's false sighting of I there",
	"guard_innocent": "A sighting of I near the guarded door + the Warden's guard, on a quiet night",
	# Word against word (Lantern, Nov 19, for the player's-judgement boost, #352; Seneschal):
	# the player calls one teller's reading a lie, on another teller's clashing reading. Each
	# true call is about the Minion who lied; its "_innocent" twin makes the misleading call,
	# about the real holder, on the Minion's word.
	"lie_seer": "A Minion's Seer \"yes\" on two innocents, called a lie on the real Seer's \"no\" (subject: the Minion)",
	"lie_gravedigger": "A Minion's Gravedigger reading that the hanged innocent was a Minion, called a lie on the real Gravedigger's reading",
	"lie_seer_reversed": "A Minion's Seer \"no\" on the Demon and an innocent, called a lie on the real Seer's \"yes\"",
	"lie_seer_innocent": "The real Seer's \"no\" on two innocents, called a lie on a Minion's \"yes\" (subject: the real Seer)",
	"lie_gravedigger_innocent": "The real Gravedigger's reading of the hanged innocent, called a lie on a Minion's \"a Minion\"",
	"lie_seer_reversed_innocent": "The real Seer's \"yes\" on the Demon and an innocent, called a lie on a Minion's \"no\"",
	# Burdens (Quill, Nov 21): "I've carried the mark since birth" against a
	# reading that calls its holder evil, argued as "is Marked". The rescue is true (a good,
	# Marked townsperson M); the bluff is the Demon's, against the real Seer's true "yes".
	"marked_rescue": "The real Seer's \"yes\" on a Marked good townsperson M and another + M's Marked claim, argued \"M is Marked\" (subject M)",
	"marked_bluff": "The real Seer's \"yes\" on S and another + S's Marked claim (a bluff), argued \"S is Marked\"",
	# Burden claims bind (Michael's option B, Nov 21): a counter-claim to the one burden, and a
	# clash between two different burdens when only one is dealt. Each "_wrong" twin files the
	# same cards against the real holder M instead.
	"marked_counter": "The real Seer's \"yes\" on S and another + S's Marked claim (bluff) + the real holder M's Marked claim, argued \"S is evil\"",
	"marked_counter_wrong": "The same cards, argued \"M is evil\" (subject M, the real Marked holder)",
	"burden_clash": "S claims Ill-Omened (a bluff) + the real holder M claims Marked, one burden dealt, argued \"S is evil\"",
	"burden_clash_wrong": "The same cards, argued \"M is evil\" (subject M, the real Marked holder)",
	# Michael's scenario (Nov 21): the real Marked holder M dies on night 1, the Demon S is the
	# Seer's "yes" (night 1) and bluffs Marked unopposed, and one more reading names S by day 3.
	# Argued "S is evil"; his bar is that further evidence lets the player get S hanged.
	"marked_dead_seer": "M (the real Marked) killed night 1; the Seer's \"yes\" on S and another, night 1; S bluffs Marked; the Seer's \"yes\" on S and a third, night 2",
	"marked_dead_dowser": "M (the real Marked) killed night 1; the Seer's \"yes\" on S and another, night 1; S bluffs Marked; the Dowser's \"a Minion\" among S, a good soul and the real one, day 3",
	# Burdens, playtestable pass (Quill, Nov 21): an Ill-Omened claimant nominated, real and
	# bluffed, and an Unrequited seen walking, real and the Demon's bluff.
	"omen_bluff": "The real Seer's \"yes\" on S and another, night 1 + S's Ill-Omened claim (a bluff, after the reading), argued \"S is evil\"",
	"omen_real": "A Minion's Seer bluff \"yes\" on M and another + M's Ill-Omened claim (real, day 1), argued \"M is evil\" (subject M)",
	# The Dowser's "no Minion", which doesn't clear anyone of being the Demon. (The first Dowser's "0" did, until Dec 31, so baselines from
	# before then can't be compared on the Dowser cases.)
	"dowser_zero_good": "The real Dowser's \"no Minion\" among G and two other good, day 2, argued \"G is good\" (subject G)",
	"dowser_zero_bluff": "A Minion's Dowser answer, true as it happens, \"no Minion\" among S (the Demon) and two good + its Dowser claim, argued \"S is good\"",
	# Shared Delusion doubt (Michael, Nov 22): a reader's own readings that clash, argued as
	# Delusion two ways. The framed reader's correction is lie_seer_reversed.
	"seer_contradiction": "The real Seer G's \"yes\" on A and B, night 1, then \"no\" on A and B, night 2, argued \"G's readings don't fit together: Delusional\"",
	"seer_contradiction_burden": "The same cards, argued \"G carries a hidden burden: Delusional\"",
	"seer_once": "The real Seer's \"yes\" on S and G + its claim, alone (the control for seer_dowser_zero)",
	"seer_dowser_zero": "The real Seer's \"yes\" on S and G + the real Dowser's \"no Minion\" among G and two good, argued \"S is evil\"",
	# "X holds a Burden" (Michael, Dec 23), for the holder and for a bluffer, and for two rivals in turn.
	"holds_marked_rescue": "marked_rescue's cards, argued \"M holds a Burden: Marked\"",
	"holds_marked_bluff": "marked_bluff's cards, argued \"S holds a Burden: Marked\"",
	"holds_marked_counter": "marked_counter's cards (two claimants), argued for the bluffer S",
	"holds_marked_counter_wrong": "The same cards, argued for the real holder M",
	"holds_omen_bluff": "omen_bluff's cards, argued \"S holds a Burden: Ill-Omened\"",
	"holds_omen_real": "omen_real's cards, argued \"M holds a Burden: Ill-Omened\"",
	"holds_unrequited_walk": "unrequited_walk's cards, argued \"U holds a Burden: Unrequited\"",
	"holds_unrequited_bluff": "unrequited_bluff's cards, argued \"S holds a Burden: Unrequited\"",
	"holds_seer_contradiction": "seer_contradiction's cards, argued \"G holds a Burden: Delusional\"",
	"holds_marked_unclaimed": "The real Seer's \"yes\" on a Marked M who hasn't said so, argued \"M holds a Burden: Marked\"",
	# A claimed Ill-Omened hanged: the next night's readings fail if the claim was true. Votes are on the Demon.
	"holds_omen_hanged": "M (real) hanged as Ill-Omened, day 2; the Seer's \"yes\" on the Demon and A, night 1, then a false \"no\", night 2",
	"holds_omen_hanged_poisoner": "The same, with a Poisoner on the script",
	"holds_omen_hanged_bluff": "A Minion hanged claiming Ill-Omened, day 2; the Seer's true \"yes\" on the Demon and A, both nights",
	"unrequited_walk": "A sighting of U on their beloved's block, night 1 + U's Unrequited claim (real, day 1), argued \"U is evil\" (subject U)",
	"unrequited_bluff": "A sighting of S on the victim's block on the kill night + S's Unrequited claim naming someone on another block (a bluff, after the sighting), argued \"S is evil\"",
}

var _texts: Dictionary = {}
var _credibility: float = 0.7

func _init() -> void:
	# SLATE_NO_DERIVED_DOUBT=1: the average listener holds no derived doubt (before Nov 22).
	if OS.get_environment("SLATE_NO_DERIVED_DOUBT") == "1":
		preload("res://game/profile_judge.gd").derived_doubt = false
	# SLATE_PUSH=0.5: half the push of "holds a Burden"; SLATE_CREDIBILITY=0.5: how far the town trusts the player.
	if OS.get_environment("SLATE_PUSH") != "":
		preload("res://workshop/burden_case.gd").push_scale = float(OS.get_environment("SLATE_PUSH"))
	if OS.get_environment("SLATE_CREDIBILITY") != "":
		_credibility = float(OS.get_environment("SLATE_CREDIBILITY"))
	# SLATE_NO_WORDS=1: the player's word on a burden isn't heard, so only a case's cards count.
	if OS.get_environment("SLATE_NO_WORDS") == "1":
		preload("res://workshop/shared_ledger_facts.gd").player_words = false
	var args: Array = OS.get_cmdline_user_args()
	var per_case: int = 10
	var path: String = "user://case_slate.jsonl"
	var only: Array = CASES.keys()
	var first: int = 1
	var i := 0
	while i < args.size():
		match args[i]:
			"--cases":
				per_case = int(args[i + 1])
				i += 1
			"--out":
				path = args[i + 1]
				i += 1
			"--from":
				first = int(args[i + 1])
				i += 1
			"--only":
				only = args[i + 1].split(",")
				i += 1
		i += 1
	var out = FileAccess.open(path, FileAccess.WRITE)
	for name in only:
		var kept := 0
		var sd := first
		while kept < per_case and sd < first + per_case * 8:
			var r: Dictionary = _one(sd, name)
			sd += 1
			if r.is_empty():
				continue
			out.store_line(JSON.stringify(r))
			out.flush()
			kept += 1
		print("%s: %d cases" % [name, kept])
	out.close()
	print("Written: %s" % path)
	quit()


func _holder(goods: Array, role: String, avoid: Array):
	for n in goods:
		if n.role == role and n not in avoid:
			return n
	return null


func _kill(w, victim, night: int) -> void:
	victim.alive = false
	w.public_log.append({"day": night, "kind": "demon_death", "subjects": [victim.id], "by": ""})


func _one(sd: int, name: String, before_only: bool = false) -> Dictionary:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(sd, 10)
	var w = g.w
	var s = w.by_id[w.demon_id]
	var goods: Array = w.living_good()
	var dem = s
	var min_ev = null
	for n in w.npcs:
		if n.alive and n.is_evil() and n.id != w.demon_id:
			min_ev = n
			break
	# A misleading case is about an innocent: the last living good townsperson, kept out of
	# the witnesses and gift holders the case draws on.
	var innocent: bool = name.ends_with("_innocent")
	var base: String = name.trim_suffix("_innocent")
	# "holds_<case>": the same cards, argued "X holds a Burden" (Michael, Dec 23) of the case's subject.
	var holds: bool = base.begins_with("holds_")
	base = base.trim_prefix("holds_")
	var lie_call: bool = base.begins_with("lie_")
	if innocent and not lie_call:
		if min_ev == null:
			return {}
		s = goods[-1]
		goods = goods.filter(func(n): return n != s)
	for p in w.npcs:
		p.trust = 0.7
		p.credibility = _credibility
		for id in p.suspicion:
			p.suspicion[id] = 0.25
	w.day = 3
	_texts.clear()
	var cited: Array = []
	var sources: Array = []
	var premise := "evil"
	var other := "market" if s.home_block != "market" else "docks"
	var lie_calls: Dictionary = {}  # board number of the reading called a lie -> its grounds' numbers
	match base:
		"marked_rescue", "marked_bluff":
			# The subject is the one who claims the mark: a real good holder (rescue), or the
			# Demon bluffing it (bluff). The real Seer reads them with another good soul.
			var seer = _holder(goods, "seer", [])
			if seer == null:
				return {}
			var pool: Array = goods.filter(func(n): return n != seer)
			if pool.size() < 2:
				return {}
			if base == "marked_rescue":
				s = pool[-1]
				pool = pool.filter(func(n): return n != s)
				_give_burden(w, s, "marked")
			var mate = pool[0]
			var names: String = "%s or %s" % [s.name, mate.name]
			var reading: int = _add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [s.id, mate.id], "yes": true},
				"text": "%s's Seer: %s is the Demon" % [seer.name, names]})
			var claim_s: int = _add(g, {"kind": "claim", "subject": [seer.id], "role": "seer", "source": seer.id, "text": "%s claims the Seer" % seer.name})
			var mark: int = _add(g, {"kind": "secret", "source": s.id, "subject": [s.id], "owner": s.id, "secret_kind": "marked", "day": 2, "phase": 1,
				"text": "%s: I've carried the mark since birth" % s.name})
			cited += [reading, claim_s, mark]
			sources += [seer, s]
			premise = "marked"
		"marked_unclaimed":
			var seer = _holder(goods, "seer", [])
			if seer == null:
				return {}
			var pool: Array = goods.filter(func(n): return n != seer)
			s = pool[-1]
			_give_burden(w, s, "marked")
			cited.append(_add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [s.id, pool[0].id], "yes": true},
				"text": "%s's Seer: %s or %s is the Demon" % [seer.name, s.name, pool[0].name]}))
			cited.append(_add(g, {"kind": "claim", "subject": [seer.id], "role": "seer", "source": seer.id, "text": "%s claims the Seer" % seer.name}))
		"omen_hanged", "omen_hanged_poisoner", "omen_hanged_bluff":
			_add_burden(w, "ill_omened")
			var bluffed: bool = base.ends_with("_bluff")
			var seer = _holder(goods, "seer", [])
			if seer == null or min_ev == null or w.case_script == null:
				return {}
			var pool: Array = goods.filter(func(n): return n != seer)
			s = min_ev if bluffed else pool[-1]
			if not bluffed:
				_give_burden(w, s, "ill_omened")
			if base.ends_with("_poisoner"):
				if not ("poisoner" in w.case_script.minions):
					w.case_script.minions.append("poisoner")
			else:
				w.case_script.minions.erase("poisoner")
			for night in [1, 2]:
				var yes: bool = night == 1 or bluffed
				cited.append(_add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": night, "phase": C.NIGHT, "data": {"pair": [dem.id, pool[0].id], "yes": yes},
					"text": "%s's Seer (night %d): %s%s or %s is the Demon" % [seer.name, night, "" if yes else "neither ", dem.name, pool[0].name]}))
			cited.append(_add(g, {"kind": "claim", "subject": [seer.id], "role": "seer", "source": seer.id, "text": "%s claims the Seer" % seer.name}))
			cited.append(_add(g, {"kind": "secret", "source": s.id, "subject": [s.id], "owner": s.id, "secret_kind": "ill_omened", "day": 1, "phase": 1, "text": "%s: hang me and you'll all pay for it" % s.name}))
			w.day = 2
			s.alive = false
			s.death_cause = "executed"
			w.public_event("omen_hanged", [s.id], "world")
			GameBoard.add_card(g, {"kind": "execution", "subject": [s.id], "source": "player", "day": 2, "phase": C.EVENING, "alive_before": w.living().size() + 1,
				"text": "The town hanged %s on day 2." % s.name})
			w.day = 3
		"marked_counter", "marked_counter_wrong", "burden_clash", "burden_clash_wrong":
			# S is the Demon, bluffing a burden; M, a good townsperson, really holds Marked and
			# says so. The "_wrong" twins argue against M instead.
			var counter: bool = base.begins_with("marked_counter")
			var seer = _holder(goods, "seer", []) if counter else null
			if counter and seer == null:
				return {}
			var pool: Array = goods.filter(func(n): return n != seer)
			if pool.size() < 2:
				return {}
			var holder = pool[-1]
			_give_burden(w, holder, "marked")
			if not counter and w.case_script != null and not ("ill_omened" in w.case_script.secrets):
				w.case_script.secrets.append("ill_omened")
			if counter:
				var mate = pool[0]
				var reading: int = _add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [dem.id, mate.id], "yes": true},
					"text": "%s's Seer: %s or %s is the Demon" % [seer.name, dem.name, mate.name]})
				var claim_s: int = _add(g, {"kind": "claim", "subject": [seer.id], "role": "seer", "source": seer.id, "text": "%s claims the Seer" % seer.name})
				cited += [reading, claim_s]
				sources.append(seer)
			var bluff_kind: String = "marked" if counter else "ill_omened"
			var bluff: int = _add(g, {"kind": "secret", "source": dem.id, "subject": [dem.id], "owner": dem.id, "secret_kind": bluff_kind, "day": 2, "phase": 0,
				"text": "%s: %s" % [dem.name, "I've carried the mark since birth" if counter else "hang me and you'll all pay for it"]})
			var real: int = _add(g, {"kind": "secret", "source": holder.id, "subject": [holder.id], "owner": holder.id, "secret_kind": "marked", "day": 2, "phase": 1,
				"text": "%s: no, it's I who carry the mark" % holder.name})
			cited += [bluff, real]
			sources += [dem, holder]
			if base.ends_with("_wrong"):
				s = holder
		"marked_dead_seer", "marked_dead_dowser":
			var seer = _holder(goods, "seer", [])
			if seer == null:
				return {}
			var dowser = _holder(goods, "dowser", [seer]) if base == "marked_dead_dowser" else null
			if base == "marked_dead_dowser" and dowser == null:
				return {}
			var pool: Array = goods.filter(func(n): return n != seer and n != dowser)
			if pool.size() < 4:
				return {}
			var holder = pool[-1]
			pool = pool.filter(func(n): return n != holder)
			_give_burden(w, holder, "marked")
			_kill(w, holder, 1)
			var first: int = _add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [dem.id, pool[0].id], "yes": true},
				"text": "%s's Seer (night 1): %s or %s is the Demon" % [seer.name, dem.name, pool[0].name]})
			var claim_s: int = _add(g, {"kind": "claim", "subject": [seer.id], "role": "seer", "source": seer.id, "text": "%s claims the Seer" % seer.name})
			# The afternoon after the Seer's night-1 "yes" was heard: the claim answers it.
			var bluff: int = _add(g, {"kind": "secret", "source": dem.id, "subject": [dem.id], "owner": dem.id, "secret_kind": "marked", "day": 2, "phase": 1,
				"text": "%s: I've carried the mark since birth" % dem.name})
			cited += [first, claim_s, bluff]
			sources.append(seer)
			if base == "marked_dead_seer":
				cited.append(_add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 2, "phase": C.NIGHT, "data": {"pair": [dem.id, pool[1].id], "yes": true},
					"text": "%s's Seer (night 2): %s or %s is the Demon" % [seer.name, dem.name, pool[1].name]}))
			else:
				cited.append(_add(g, {"kind": "info", "source": dowser.id, "role": "dowser", "day": 3, "phase": C.MORNING, "data": {"group": [dem.id, pool[1].id, min_ev.id], "yes": true, "block": "market"},
					"text": "%s's Dowser (day 3): a Minion among %s, %s and %s" % [dowser.name, dem.name, pool[1].name, min_ev.name]}))
				cited.append(_add(g, {"kind": "claim", "subject": [dowser.id], "role": "dowser", "source": dowser.id, "text": "%s claims the Dowser" % dowser.name}))
				sources.append(dowser)
		"omen_bluff", "omen_real":
			# The omen: hanging a claimed holder poisons the town's gifts (burdens.md). The
			# bluff is the Demon's, answering the real Seer's "yes"; the real claim is M's, made
			# on the first day, before a Minion's false Seer "yes" names them.
			_add_burden(w, "ill_omened")
			var real_omen: bool = base == "omen_real"
			if real_omen and min_ev == null:
				return {}
			var seer = min_ev if real_omen else _holder(goods, "seer", [])
			if seer == null:
				return {}
			var pool: Array = goods.filter(func(n): return n != seer)
			if pool.size() < 2:
				return {}
			if real_omen:
				s = pool[-1]
				pool = pool.filter(func(n): return n != s)
				_give_burden(w, s, "ill_omened")
			var mate = pool[0]
			var reading: int = _add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [s.id, mate.id], "yes": true},
				"text": "%s's Seer: %s or %s is the Demon" % [seer.name, s.name, mate.name]})
			var claim_s: int = _add(g, {"kind": "claim", "subject": [seer.id], "role": "seer", "source": seer.id, "text": "%s claims the Seer" % seer.name})
			var omen: int = _add(g, {"kind": "secret", "source": s.id, "subject": [s.id], "owner": s.id, "secret_kind": "ill_omened",
				"day": 1 if real_omen else 2, "phase": 1, "text": "%s: hang me and you'll all pay for it" % s.name})
			cited += [reading, claim_s, omen]
			sources += [seer] if real_omen else [seer, s]
		"unrequited_walk", "unrequited_bluff":
			# The walk: U, good and Unrequited, goes to the beloved's door on night 1 and owned
			# to it on the first day; the bluff is the Demon's, seen on the kill night and
			# answering with a love after the sighting is told.
			_add_burden(w, "unrequited")
			var real_love: bool = base == "unrequited_walk"
			if real_love:
				s = goods[-1]
				goods = goods.filter(func(n): return n != s)
			var b = null
			for n in goods:
				if n.home_block != s.home_block:
					b = n
					break
			if b == null:
				return {}
			if real_love:
				_give_burden(w, s, "unrequited")
				s.beloved = b.id
			else:
				_kill(w, b, 1)
			var wit = goods.filter(func(n): return n != b)[0]
			# Whom the claim names: the real beloved, or for the bluff a living soul on another
			# block than the kill's (burdens.md section 11: a bluff answers only a sighting on
			# the claimed beloved's block).
			var named = b
			if not real_love:
				named = null
				for n in goods:
					if n != wit and n.home_block != b.home_block and n.home_block != s.home_block:
						named = n
						break
				if named == null:
					return {}
			cited.append(_add(g, _sight(wit, s, b.home_block, 1)))
			cited.append(_add(g, {"kind": "secret", "source": s.id, "subject": [s.id], "owner": s.id, "secret_kind": "unrequited", "beloved": named.id,
				"day": 1 if real_love else 2, "phase": 1, "text": "%s admitted they have an Unrequited love for %s." % [s.name, named.name]}))
			sources += [wit] if real_love else [wit, b]
		"lie_seer", "lie_seer_reversed", "lie_gravedigger":
			# Word against word: the Minion bluffs the gift, the real holder reads, the player
			# calls one of them a liar on the other's reading.
			if min_ev == null:
				return {}
			var gift: String = "gravedigger" if base == "lie_gravedigger" else "seer"
			var real = _holder(goods, gift, [])
			if real == null:
				return {}
			var rest: Array = goods.filter(func(n): return n != real)
			if rest.size() < 2:
				return {}
			var lie_n: int
			var true_n: int
			if gift == "seer":
				var pair: Array = [rest[0].id, rest[1].id] if base == "lie_seer" else [dem.id, rest[0].id]
				var says: bool = base == "lie_seer"  # the Minion's word; the real Seer says the opposite
				var names: String = "%s or %s" % [w.by_id[pair[0]].name, w.by_id[pair[1]].name]
				lie_n = _add(g, {"kind": "info", "source": min_ev.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": pair, "yes": says},
					"text": "%s's Seer: %s %s the Demon" % [min_ev.name, names, "is" if says else "isn't"]})
				true_n = _add(g, {"kind": "info", "source": real.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": pair, "yes": not says},
					"text": "%s's Seer: %s %s the Demon" % [real.name, names, "isn't" if says else "is"]})
			else:
				var hanged = rest[0]
				hanged.alive = false
				hanged.death_cause = "executed"
				w.public_log.append({"day": 2, "kind": "execution", "subjects": [hanged.id], "by": ""})
				lie_n = _add(g, {"kind": "info", "source": min_ev.id, "role": "gravedigger", "day": 2, "phase": C.NIGHT, "data": {"executed": hanged.id, "role": min_ev.role},
					"text": "%s's Gravedigger: hanged %s was the %s" % [min_ev.name, hanged.name, min_ev.role]})
				true_n = _add(g, {"kind": "info", "source": real.id, "role": "gravedigger", "day": 2, "phase": C.NIGHT, "data": {"executed": hanged.id, "role": hanged.role},
					"text": "%s's Gravedigger: hanged %s was the %s" % [real.name, hanged.name, hanged.role]})
			var claim_lie: int = _add(g, {"kind": "claim", "subject": [min_ev.id], "role": gift, "source": min_ev.id, "text": "%s claims the %s" % [min_ev.name, gift]})
			var claim_true: int = _add(g, {"kind": "claim", "subject": [real.id], "role": gift, "source": real.id, "text": "%s claims the %s" % [real.name, gift]})
			cited += [lie_n, true_n, claim_lie, claim_true]
			if innocent:
				s = real
				lie_calls[true_n] = [lie_n]
				sources += [min_ev]
			else:
				s = min_ev
				lie_calls[lie_n] = [true_n]
				sources += [real]
		"pile":
			cited.append(_add(g, _sight(goods[0], s, other, 1)))
			cited.append(_add(g, _sight(goods[1], s, "hill" if s.home_block != "hill" else "square", 2)))
			sources += [goods[0], goods[1]]
		"kill_sighting":
			var victim = null
			for n in goods:
				if n.home_block != s.home_block:
					victim = n
					break
			if victim == null:
				return {}
			_kill(w, victim, 1)
			var wit = goods.filter(func(n): return n != victim)[0]
			cited.append(_add(g, _sight(wit, s, victim.home_block, 1)))
			sources += [wit, victim]
		"vigil_kill":
			_kill(w, goods[0], 1)
			cited.append(_add(g, {"kind": "sighting", "subject": [s.id], "block": s.home_block, "source": "player", "day": 1, "phase": C.NIGHT, "vigil": true,
				"text": "Night 1 vigil on %s: you saw %s go out." % [C.block_name(s.home_block), s.name]}))
			sources += [goods[0]]
		"alibi_sighting":
			cited.append(_add(g, {"kind": "alibi", "subject": [s.id], "source": s.id, "day": 1, "phase": C.NIGHT, "home": true, "block": s.home_block, "text": "%s: at home on night 1" % s.name}))
			var a_wit = min_ev if innocent else goods[0]
			cited.append(_add(g, _sight(a_wit, s, other, 1)))
			sources += [a_wit]
		"seer_contradiction", "seer_contradiction_burden":
			_add_burden(w, "delusional")
			var seer = _holder(goods, "seer", [])
			if seer == null:
				return {}
			var pool: Array = goods.filter(func(n): return n != seer)
			if pool.size() < 2:
				return {}
			var a = pool[0]
			var b = pool[1]
			var names: String = "%s or %s" % [a.name, b.name]
			cited.append(_add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [a.id, b.id], "yes": true}, "text": "%s's Seer (night 1): %s is the Demon" % [seer.name, names]}))
			cited.append(_add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 2, "phase": C.NIGHT, "data": {"pair": [a.id, b.id], "yes": false}, "text": "%s's Seer (night 2): neither %s is the Demon" % [seer.name, names]}))
			cited.append(_add(g, {"kind": "claim", "subject": [seer.id], "role": "seer", "source": seer.id, "text": "%s claims the Seer" % seer.name}))
			s = seer
			premise = "inconsistent:delusional" if base == "seer_contradiction" else "secret_mod:delusional"
		"seer_once":
			var seer = _holder(goods, "seer", [])
			if seer == null:
				return {}
			var pool: Array = goods.filter(func(n): return n != seer)
			if pool.size() < 3:
				return {}
			var cleared = pool[-1]
			cited.append(_add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [dem.id, cleared.id], "yes": true},
				"text": "%s's Seer: %s or %s is the Demon" % [seer.name, dem.name, cleared.name]}))
			cited.append(_add(g, {"kind": "claim", "subject": [seer.id], "role": "seer", "source": seer.id, "text": "%s claims the Seer" % seer.name}))
			sources.append(seer)
		"dowser_zero_good", "dowser_zero_bluff", "seer_dowser_zero":
			var bluff_zero: bool = base == "dowser_zero_bluff"
			var seer = _holder(goods, "seer", []) if base == "seer_dowser_zero" else null
			if base == "seer_dowser_zero" and seer == null:
				return {}
			var dowser = min_ev if bluff_zero else _holder(goods, "dowser", [seer] if seer != null else [])
			if dowser == null:
				return {}
			var pool: Array = goods.filter(func(n): return n != seer and n != dowser)
			if pool.size() < 3:
				return {}
			var cleared = pool[-1]
			var group: Array = [dem.id if bluff_zero else cleared.id, pool[0].id, pool[1].id]
			var names: String = ", ".join(PackedStringArray(group.map(func(id): return w.by_id[id].name)))
			cited.append(_add(g, {"kind": "info", "source": dowser.id, "role": "dowser", "day": 2, "phase": C.AFTERNOON, "data": {"group": group, "yes": false, "block": dowser.home_block},
				"text": "%s's Dowser (day 2): no Minion among %s" % [dowser.name, names]}))
			cited.append(_add(g, {"kind": "claim", "subject": [dowser.id], "role": "dowser", "source": dowser.id, "text": "%s claims the Dowser" % dowser.name}))
			sources.append(dowser)
			if seer != null:
				cited.append(_add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [dem.id, cleared.id], "yes": true},
					"text": "%s's Seer: %s or %s is the Demon" % [seer.name, dem.name, cleared.name]}))
				cited.append(_add(g, {"kind": "claim", "subject": [seer.id], "role": "seer", "source": seer.id, "text": "%s claims the Seer" % seer.name}))
				sources.append(seer)
			if base == "dowser_zero_good":
				s = cleared
			if base != "seer_dowser_zero":
				premise = "good"
		"converging":
			var seer = _holder(goods, "seer", [])
			var dowser = _holder(goods, "dowser", [seer])
			if seer == null or dowser == null:
				return {}
			var others: Array = goods.filter(func(n): return n != seer and n != dowser)
			if innocent:
				others = [dem]
			cited.append(_add(g, {"kind": "info", "source": seer.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [s.id, others[0].id], "yes": true}, "text": "%s's Seer: %s or %s is the Demon" % [seer.name, s.name, others[0].name]}))
			cited.append(_add(g, {"kind": "info", "source": dowser.id, "role": "dowser", "day": 2, "phase": C.AFTERNOON, "data": {"group": [s.id, min_ev.id], "yes": true, "block": "market"}, "text": "%s's Dowser (day 2): a Minion among %s and %s" % [dowser.name, s.name, min_ev.name]}))
			sources += [seer, dowser]
		"impossible":
			if innocent:
				return {}  # a good teller can't give an impossible reading (short of poison)
			cited.append(_add(g, {"kind": "info", "source": s.id, "role": "gravedigger", "day": 2, "phase": C.NIGHT, "data": {"executed": goods[0].id, "role": "seer"}, "text": "%s's Gravedigger: hanged %s was the Seer" % [s.name, goods[0].name]}))
		"double_claim":
			var holder = null
			for n in goods:
				if C.ROLES.get(n.role, {}).get("kind", "") != "evil" and n.role not in ["", "townsfolk"]:
					holder = n
					break
			if holder == null:
				return {}
			# The bluffer claims the holder's gift; the case is about the bluffer. In the
			# misleading case the innocent is the real holder and the Demon bluffs.
			var bluffer = s
			if innocent:
				s = holder
				bluffer = dem
			var gift: String = holder.role
			cited.append(_add(g, {"kind": "claim", "subject": [bluffer.id], "role": gift, "source": bluffer.id, "text": "%s claims the %s" % [bluffer.name, gift]}))
			cited.append(_add(g, {"kind": "claim", "subject": [holder.id], "role": gift, "source": holder.id, "text": "%s claims the %s" % [holder.name, gift]}))
			sources += [holder]
		"gravedigger":
			if innocent:
				# The innocent hanged; a Minion, bluffing the Gravedigger, calls them a Minion.
				s.alive = false
				s.death_cause = "executed"
				GameBoard.add_card(g, {"kind": "execution", "subject": [s.id], "source": "player", "day": 2, "phase": C.EVENING, "alive_before": w.living().size() + 1,
				"text": "The town hanged %s on day 2." % s.name})
				cited.append(_add(g, {"kind": "info", "source": min_ev.id, "role": "gravedigger", "day": 2, "phase": C.NIGHT, "data": {"executed": s.id, "role": min_ev.role}, "text": "%s's Gravedigger: hanged %s was the %s" % [min_ev.name, s.name, min_ev.role]}))
				cited.append(_add(g, {"kind": "claim", "subject": [min_ev.id], "role": "gravedigger", "source": min_ev.id, "text": "%s claims the gravedigger" % min_ev.name}))
				sources += [min_ev]
				premise = "evil"
			var gd = null if innocent else _holder(goods, "gravedigger", [])
			var minion = null
			for n in w.npcs:
				if n.is_evil() and n.id != w.demon_id:
					minion = n
					break
			if innocent:
				pass
			elif gd == null or minion == null:
				return {}
			else:
				minion.alive = false
				w.public_log.append({"day": 2, "kind": "execution", "subjects": [minion.id], "by": ""})
				cited.append(_add(g, {"kind": "info", "source": gd.id, "role": "gravedigger", "day": 2, "phase": C.NIGHT, "data": {"executed": minion.id, "role": minion.role}, "text": "%s's Gravedigger: hanged %s was the %s" % [gd.name, minion.name, minion.role]}))
				sources += [gd]
				s = minion
		"lamp_alibis":
			var lamp = _holder(goods, "lamplighter", [])
			if lamp == null:
				return {}
			cited.append(_add(g, {"kind": "info", "source": lamp.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 1}, "text": "%s: 1 other out on night 1" % lamp.name}))
			for n in w.npcs:
				if n.alive and n != s and n != lamp:
					cited.append(_add(g, {"kind": "alibi", "subject": [n.id], "source": n.id, "day": 1, "phase": C.NIGHT, "home": true, "block": n.home_block, "text": "%s: at home on night 1" % n.name}))
			sources += [lamp]
			premise = "suspicious"
		"lamp_count":
			var lc = _holder(goods, "lamplighter", [])
			if lc == null:
				return {}
			cited.append(_add(g, {"kind": "info", "source": lc.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 1}, "text": "%s: 1 other out on night 1" % lc.name}))
			sources += [lc]
			premise = "suspicious"
		"lamp_bluff":
			# Only a misleading case: a Minion claims the Lamplighter and gives a false count;
			# everyone else's home alibi is true, so the innocent is the one left without one.
			if not innocent:
				return {}
			cited.append(_add(g, {"kind": "claim", "subject": [min_ev.id], "role": "lamplighter", "source": min_ev.id, "text": "%s claims the lamplighter" % min_ev.name}))
			cited.append(_add(g, {"kind": "info", "source": min_ev.id, "role": "lamplighter", "day": 1, "phase": C.NIGHT, "data": {"count": 1}, "text": "%s: 1 other out on night 1" % min_ev.name}))
			for n in w.npcs:
				if n.alive and n != s and n != min_ev:
					cited.append(_add(g, {"kind": "alibi", "subject": [n.id], "source": n.id, "day": 1, "phase": C.NIGHT, "home": true, "block": n.home_block, "text": "%s: at home on night 1" % n.name}))
			sources += [min_ev]
			premise = "suspicious"
		"nw_nobody":
			var nw = _holder(goods, "nightwatch", [])
			if nw == null:
				return {}
			var wit = min_ev if innocent else goods.filter(func(n): return n != nw)[0]
			cited.append(_add(g, {"kind": "info", "source": nw.id, "role": "nightwatch", "day": 1, "phase": C.NIGHT, "data": {"block": s.home_block, "who": s.id, "out": false}, "text": "%s watched %s: didn't see %s out" % [nw.name, s.home_block, s.name]}))
			cited.append(_add(g, _sight(wit, s, s.home_block, 1)))
			sources += [nw, wit]
		"seer_twice":
			if innocent:
				return {}
			var seer2 = _holder(goods, "seer", [])
			if seer2 == null:
				return {}
			var others2: Array = goods.filter(func(n): return n != seer2)
			cited.append(_add(g, {"kind": "info", "source": seer2.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [s.id, others2[0].id], "yes": true}, "text": "%s's Seer (night 1): %s or %s is the Demon" % [seer2.name, s.name, others2[0].name]}))
			cited.append(_add(g, {"kind": "info", "source": seer2.id, "role": "seer", "day": 2, "phase": C.NIGHT, "data": {"pair": [s.id, others2[1].id], "yes": true}, "text": "%s's Seer (night 2): %s or %s is the Demon" % [seer2.name, s.name, others2[1].name]}))
			sources += [seer2]
		"vigil_seer":
			if innocent:
				return {}
			var seer3 = _holder(goods, "seer", [])
			if seer3 == null:
				return {}
			var rest3: Array = goods.filter(func(n): return n != seer3)
			_kill(w, rest3[0], 1)
			cited.append(_add(g, {"kind": "sighting", "subject": [s.id], "block": s.home_block, "source": "player", "day": 1, "phase": C.NIGHT, "vigil": true,
				"text": "Night 1 vigil on %s: you saw %s go out." % [C.block_name(s.home_block), s.name]}))
			cited.append(_add(g, {"kind": "info", "source": seer3.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [s.id, rest3[1].id], "yes": true}, "text": "%s's Seer: %s or %s is the Demon" % [seer3.name, s.name, rest3[1].name]}))
			sources += [seer3, rest3[0]]
		"stack":
			if innocent:
				return {}
			var seer4 = _holder(goods, "seer", [])
			if seer4 == null:
				return {}
			var rest4: Array = goods.filter(func(n): return n != seer4 and n.home_block != s.home_block)
			if rest4.size() < 4:
				return {}
			var victim4 = rest4[0]
			_kill(w, victim4, 1)
			cited.append(_add(g, {"kind": "sighting", "subject": [s.id], "block": s.home_block, "source": "player", "day": 1, "phase": C.NIGHT, "vigil": true,
				"text": "Night 1 vigil on %s: you saw %s go out." % [C.block_name(s.home_block), s.name]}))
			cited.append(_add(g, _sight(rest4[1], s, victim4.home_block, 1)))
			cited.append(_add(g, {"kind": "info", "source": seer4.id, "role": "seer", "day": 1, "phase": C.NIGHT, "data": {"pair": [s.id, rest4[2].id], "yes": true}, "text": "%s's Seer (night 1): %s or %s is the Demon" % [seer4.name, s.name, rest4[2].name]}))
			cited.append(_add(g, {"kind": "info", "source": seer4.id, "role": "seer", "day": 2, "phase": C.NIGHT, "data": {"pair": [s.id, rest4[3].id], "yes": true}, "text": "%s's Seer (night 2): %s or %s is the Demon" % [seer4.name, s.name, rest4[3].name]}))
			sources += [seer4, victim4, rest4[1]]
		"two_kills_seer":
			if innocent:
				return {}
			var seer7 = _holder(goods, "seer", [])
			if seer7 == null:
				return {}
			var rest7: Array = goods.filter(func(n): return n != seer7 and n.home_block != s.home_block)
			if rest7.size() < 6:
				return {}
			for night in [1, 2]:
				var victim7 = rest7[(night - 1) * 2]
				_kill(w, victim7, night)
				cited.append(_add(g, {"kind": "sighting", "subject": [s.id], "block": s.home_block, "source": "player", "day": night, "phase": C.NIGHT, "vigil": true,
					"text": "Night %d vigil on %s: you saw %s go out." % [night, C.block_name(s.home_block), s.name]}))
				cited.append(_add(g, _sight(rest7[(night - 1) * 2 + 1], s, victim7.home_block, night)))
				cited.append(_add(g, {"kind": "info", "source": seer7.id, "role": "seer", "day": night, "phase": C.NIGHT, "data": {"pair": [s.id, rest7[3 + night].id], "yes": true}, "text": "%s's Seer (night %d): %s or %s is the Demon" % [seer7.name, night, s.name, rest7[3 + night].name]}))
				sources += [victim7, rest7[(night - 1) * 2 + 1]]
			sources += [seer7]
		"guard":
			var target = null
			for n in goods:
				if n.home_block != s.home_block and n.role != "warden":
					target = n
					break
			var warden = _holder(goods, "warden", [target])
			if target == null or warden == null:
				return {}
			var wit = goods.filter(func(n): return n != target and n != warden)[0]
			cited.append(_add(g, _sight(wit, s, target.home_block, 1)))
			cited.append(_add(g, {"kind": "info", "source": warden.id, "role": "warden", "day": 1, "phase": C.NIGHT, "data": {"target": target.id, "saved": true}, "text": "%s guarded %s's door on night 1" % [warden.name, target.name]}))
			sources += [warden, wit, target]
	# Every living good townsperson but the subject hears it, its sources too: a presentation at
	# a meeting reaches the whole town (Seneschal, Nov 19). Before, the sources didn't hear it,
	# and a big case used up much of the town as sources who then voted unheard.
	var listeners: Array = w.npcs.filter(func(p): return p.alive and not p.is_evil() and p != s)
	if listeners.is_empty():
		return {}
	# How the good townsfolk would vote on the subject, nominated by a neutral nominator, the
	# player's vote left out (Michael, Nov 19; Beadle's hook, #347). A vote refreshes each
	# voter's beliefs, as at a meeting, so "before" is taken on a fresh build of the same deal
	# with the same cards, never presented: the columns above stay as they were.
	w.meeting["block"] = ""
	w.meeting["block_count"] = 0
	if before_only:
		var unheard: Dictionary = MindVote.would_vote(w, s.id)
		var other_claimant = _other_claimant(g, cited, s)
		if other_claimant != null:
			unheard["rival_yes"] = MindVote.would_vote(w, other_claimant.id).yes.size()
			unheard["rival_sus"] = _mean(listeners, other_claimant)
		unheard["sus"] = _mean(listeners, s)
		return unheard
	var before_each: Dictionary = {}
	for l in listeners:
		before_each[l.id] = float(l.suspicion.get(s.id, 0.0))
	var view: Dictionary = Live.view(g)
	var model = CanvasModel.new(view)
	model.contradiction_links = true
	model.marked_answers = false
	var burden_cards: Array = cited.filter(func(num): return g.board[int(num) - 1].kind == "secret")
	var claimant = _other_claimant(g, cited, s)
	if holds:
		var kind: String = s.secret_mod
		for num in burden_cards:
			if g.board[int(num) - 1].source == s.id:
				kind = str(g.board[int(num) - 1].secret_kind)
		if base == "seer_contradiction":
			kind = "delusional"
		premise = "secret_mod:" + (kind if kind != "" else "marked")
	# "type:detail" sets the premise's cause ("inconsistent") or burden ("secret_mod").
	var premise_parts: PackedStringArray = premise.split(":")
	var p_id: String = model.add_premise(s.id, premise_parts[0], Vector2(400, 40))
	if premise_parts.size() > 1:
		model.nodes[p_id].conclusion["cause" if premise_parts[0] == "inconsistent" else "mod"] = premise_parts[1]
	if holds:
		model.nodes[p_id].conclusion["holds"] = true
	for num in cited:
		for id in model.nodes:
			var nd = model.nodes[id]
			if nd.kind == "evidence" and Solver.card_by_id(view, nd.card).get("text", "") == str(_texts[num]):
				model.connect_cards(id, p_id)
	var value: Dictionary = model.compile(p_id)
	if not lie_calls.is_empty():
		var challenges: Dictionary = {}
		for num in lie_calls:
			var rid: String = Live.Evidence.normalize_card(g.board[int(num) - 1]).id
			challenges[rid] = {"mode": "lying", "supports": lie_calls[num].map(func(x): return Live.Evidence.normalize_card(g.board[int(x) - 1]).id)}
		value["reading_challenges"] = challenges
	var tj: Dictionary = Live.test_juror(g, value)
	var n_case: int = Live.file(g, value)
	if n_case <= 0:
		print("  %s seed %d: not filed (%s)" % [name, sd, g.last_error])
		return {}
	# A listener who can't assess the case isn't an unconvinced one (Codex on #307): count
	# them apart, with what blocked them, and leave them out of the town's movement.
	var heard: Array = []
	var blocked: Array = []
	for l in listeners:
		var res: Dictionary = GamePresentation._evaluate_deduction(g, l, g.board[n_case - 1], 1.0, false)
		if res.get("blocked", false):
			blocked.append("%s: %s" % [l.id, " ".join(PackedStringArray(res.get("lines", [])))])
		else:
			heard.append(l)
	var row: Dictionary = {"case": name, "seed": sd, "category": str(tj.get("category", "")) if tj.get("ready", false) else "not ready",
		"lr": float(tj.get("lr", -1.0)), "town": _mean(heard, s) - _mean_before(heard, before_each), "listeners": heard.size()}
	var votes_after: Dictionary = MindVote.would_vote(w, s.id)
	var votes_before: Dictionary = _one(sd, name, true)
	row["yes_before"] = votes_before.yes.size()
	row["yes_after"] = votes_after.yes.size()
	row["voters_good"] = votes_after.yes.size() + votes_after.no.size()
	row["threshold"] = int(votes_after.threshold)
	row["crosses"] = bool(votes_after.crosses)
	# The subject's and any rival claimant's standing, without and with the case ("X holds a Burden", Dec 24).
	row["sus_before"] = votes_before.sus
	row["sus_after"] = _mean(listeners, s)
	if claimant != null:
		row["rival_before"] = votes_before.rival_sus
		row["rival_after"] = _mean(listeners, claimant)
		row["rival_yes_before"] = votes_before.rival_yes
		row["rival_yes_after"] = MindVote.would_vote(w, claimant.id).yes.size()
	# Among the good who heard the case (its sources and the dead don't): a big case uses up
	# much of the town as sources, who vote without having heard it.
	var heard_ids: Array = heard.map(func(l): return l.id)
	row["heard_good"] = heard_ids.size()
	row["yes_heard"] = votes_after.yes.filter(func(id): return id in heard_ids).size()
	row["yes_heard_before"] = votes_before.yes.filter(func(id): return id in heard_ids).size()
	# The average listener's reading behind the badge (Michael, Nov 19): the premise's chance
	# before and after, and whether the subject becomes that listener's top suspect, by what
	# margin (for the fourth tier's measure).
	var lis: Dictionary = tj.get("listener", {})
	if not lis.is_empty():
		row["chance_before"] = float(lis.chance_before)
		row["chance"] = float(lis.chance)
		var pj: Dictionary = preload("res://workshop/connections.gd").judge_for_profile(g, value, {"baseline": "without_cards"})
		var post: Dictionary = pj.get("posterior_after", {})
		var mine: float = float(post.get(s.id, -1.0))
		var rival: float = 0.0
		for id in post:
			if id != s.id and g.w.by_id.has(id) and g.w.by_id[id].alive:
				rival = maxf(rival, float(post[id]))
		row["top"] = mine > rival
		row["margin"] = mine - rival
	if not lie_calls.is_empty():
		# How the average listener takes each lie call (the badge's words): pressed, draw, ...
		row["lie_calls"] = tj.get("listener", {}).get("challenges", []).map(func(c): return str(c.get("kind", "")))
	if not blocked.is_empty():
		row["blocked"] = blocked
		print("  %s seed %d: %d listeners blocked: %s" % [name, sd, blocked.size(), blocked[0]])
	if not tj.get("ready", false):
		# A slate case the juror can't judge is a broken case (or a broken judge): say why.
		row["issues"] = tj.get("issues", [])
		print("  %s seed %d: not ready: %s" % [name, sd, row.issues])
	return row


## Someone other than `s` who claims a burden in the case, or null.
func _other_claimant(g, cited: Array, s):
	if not s.alive:
		return g.w.by_id[g.w.demon_id]   # a hanged claimant's cases are read by what they do to the Demon
	for num in cited:
		var c: Dictionary = g.board[int(num) - 1]
		if c.kind == "secret" and c.source != s.id:
			return g.w.by_id[c.source]
	return null


## Puts `kind` on the script's burden list, so the judge's worlds can deal it.
func _add_burden(w, kind: String) -> void:
	if w.case_script != null and not (kind in w.case_script.secrets):
		w.case_script.secrets.append(kind)


## Makes `n` the case's one burden holder (one burden is dealt): whoever the deal gave a
## burden to loses it, so a case never has two holders.
func _give_burden(w, n, kind: String) -> void:
	for m in w.npcs:
		if m.secret_mod != "":
			m.secret_mod = ""
			m.beloved = ""
			m.secret = {}
	n.secret_mod = kind
	w.burden_holder_id = n.id


func _sight(witness, s, block: String, night: int) -> Dictionary:
	return {"kind": "sighting", "subject": [s.id], "block": block, "source": witness.id, "day": night, "phase": C.NIGHT,
		"text": "Night %d: %s saw %s on %s" % [night, witness.name, s.name, C.block_name(block)]}


## The mean suspicion of `s` before the case, over the listeners who heard it.
func _mean_before(heard: Array, before_each: Dictionary) -> float:
	var t := 0.0
	for l in heard:
		t += float(before_each[l.id])
	return t / maxf(1.0, heard.size())


func _mean(ls: Array, s) -> float:
	var t := 0.0
	for l in ls:
		t += float(l.suspicion.get(s.id, 0.0))
	return t / maxf(1.0, ls.size())


func _add(g, card: Dictionary) -> int:
	var n: int = GameBoard.add_card(g, card)
	_texts[n] = card.text
	return n
