## The wording of a reason: why a report, a movement sighting, a circumstantial pattern or a
## joint contradiction counts against someone (split from `workshop/reason_attribution.gd`;
## part of its inheritance chain).
extends "res://workshop/reason_attribution_base.gd"

## Why a "taken together" reading moves the listener against pid, as they'd say it
## (own) and as it reads when the town knows the reading (public). Split out of
## _augment_joint_leave_one_out so the wording can be checked on its own (Herald, Nov 18).
static func joint_whys(view: Dictionary, cand: Dictionary, pid: String, csrc: String, self_id: String, crole: String, attended: Array) -> Dictionary:
	var has_pid_claim: bool = attended.any(func(o): return not o.get("quoted", false) and str(o.get("source", "")) == pid and str(o.get("kind", "")) in ["report", "claim"])
	var why_own: String
	var why_pub: String
	# What the reading says, when it's about someone else (Case 12926: a Confessor's
	# reading that cleared the man Nisha accused read as a bare "contradicts their account").
	var gist: String = _reading_gist(view, cand, pid, csrc)
	# Say why, not just "contradicts" (playtest triage 2.1): a reading that names them
	# is set against their claimed gift; one about others only leaves them among the
	# likelier; a Warden's watch is a night they had to account for.
	var direct: bool = pid in _mentions(cand)
	var pid_role: String = ""
	for o in attended:
		if not o.get("quoted", false) and str(o.get("source", "")) == pid and str(o.get("kind", "")) == "claim" and str(o.get("role", "")) != "":
			pid_role = C.role_name(str(o.role))
	var against: String = ("that doesn't fit their claim to be the %s" % pid_role) if pid_role != "" else "that doesn't fit their account"
	# A count of folk out at night names nobody, so it can't leave anyone "among the
	# likeliest"; it's the count against what people owned to (89077 item 3, Michael Nov 17).
	var walk_count: bool = false
	if not direct and gist == "" and crole != "":
		var c_def = C.role_def(crole)
		walk_count = c_def != null and c_def.shape == "GROUP_COUNT" and c_def.count_mode == "walkers"
	var guarded: String = ""
	if crole == "warden" and cand.get("data", {}) is Dictionary:
		guarded = str(cand.data.get("target", ""))
	if csrc == self_id:
		if guarded != "" and guarded != pid and has_pid_claim:
			why_own = "I guarded %s that night, and their account of that night doesn't fit it" % Solver.person_name(view, guarded)
		elif direct:
			why_own = ("my reading points at them, and " + against) if has_pid_claim else "my own reading, taken with the other reports, points at them"
		elif gist != "":
			why_own = "my reading %s, which leaves them among the likeliest of the rest" % gist
		elif walk_count:
			why_own = "my count of folk abroad that night doesn't square with what we've been told"
		else:
			why_own = "my reading, taken with the other reports, leaves them among the likeliest"
		if crole != "" and direct and has_pid_claim:
			why_pub = "the %s reading points at them, and %s" % [C.role_name(crole), against]
		elif crole != "" and gist != "":
			why_pub = "the %s reading %s, which leaves them among the likeliest of the rest" % [C.role_name(crole), gist]
		elif walk_count:
			why_pub = "the %s's count of folk abroad that night doesn't square with what we've been told" % C.role_name(crole)
		else:
			why_pub = "the reports considered together point toward them"
	else:
		var sname: String = Solver.person_name(view, csrc) if csrc != "player" else "the Demonologist"
		if crole != "" and direct and self_id in _mentions(cand):
			why_own = "%s's %s reading names me and them, and I know I'm good, so it points at them" % [sname, C.role_name(crole)]
		elif crole != "" and direct and has_pid_claim:
			why_own = "%s's %s reading points at them, and %s" % [sname, C.role_name(crole), against]
		elif crole != "" and gist != "":
			why_own = "%s's %s reading %s, which leaves them among the likeliest of the rest" % [sname, C.role_name(crole), gist]
		elif walk_count:
			why_own = "%s's count of folk abroad that night doesn't square with what we've been told" % sname
		else:
			why_own = "the reports considered together point toward them"
		# Leaning on the word of someone the town hanged: say so (Case 12926: Edda and
		# Nisha cited Lian's Registrar report the day after Lian was hanged).
		if csrc != "player" and _was_hanged(view, csrc) and crole != "" and why_own != "the reports considered together point toward them":
			why_own += "; I'm not sure we hanged the right person, and I still think that reading may be right"
		why_pub = why_own
	return {"own": why_own, "public": why_pub}

static func _report_why_pair(view: Dictionary, card: Dictionary, pid: String, self_id: String) -> Array:
	var csrc: String = str(card.get("source", ""))
	var crole: String = str(card.get("role", ""))
	var data: Dictionary = card.get("data", {}) if card.get("data", {}) is Dictionary else {}
	if csrc == pid:
		# A reading they passed on with its reader unnamed is their account (Quill, Nov 28), but
		# they never claimed the gift: say it was passed on, not "their Seer report" (playtest
		# 73956, Coroner note 3: Hollis's line read as if Constance claimed to be the Seer).
		var passed: bool = str(card.get("context_kind", "")) == "unattributed_report"
		var verb: String = "passed on" if passed else "claimed"
		if crole == "coroner" and data.has("role"):
			var ex_tid: String = str(data.get("target", ""))
			var ex_rid: String = str(data.get("role", ""))
			var ex_day: int = int(card.get("observed_at", {}).get("day", -1))
			if ex_tid != "" and view.has("timeline") and not preload("res://workshop/live_history.gd").died_before_morning(view, ex_tid, ex_day):
				var no_dt_txt: String = "%s %s a post-death Coroner reading on %s without a matching death" % [Solver.person_name(view, pid), verb, Solver.person_name(view, ex_tid)]
				return [no_dt_txt, no_dt_txt]
			if ex_tid != "" and ex_rid != "":
				var ex_txt: String = "%s %s that %s was the %s, which doesn't fit the facts as I know them" % [Solver.person_name(view, pid), verb, Solver.person_name(view, ex_tid), C.role_name(ex_rid)] if passed else "%s claimed %s was the %s, which doesn't fit the facts as I know them" % [Solver.person_name(view, pid), Solver.person_name(view, ex_tid), C.role_name(ex_rid)]
				return [ex_txt, ex_txt]
		if crole == "gravedigger":
			var ex_id: String = str(data.get("executed", ""))
			var r_id: String = str(data.get("role", ""))
			var gd_night: int = int(card.get("night", -1)) if int(card.get("night", -1)) >= 0 else int(card.get("observed_at", {}).get("day", -1))
			if ex_id != "" and view.has("timeline") and not preload("res://workshop/live_history.gd").executed(view, ex_id, gd_night):
				var no_ex_txt: String = "%s %s a Gravedigger reading on %s when no such hanging happened" % [Solver.person_name(view, pid), verb, Solver.person_name(view, ex_id)]
				return [no_ex_txt, no_ex_txt]
			if ex_id != "" and r_id != "":
				var gd_txt: String = "%s %s that %s was the %s, which doesn't fit the facts as I know them" % [Solver.person_name(view, pid), verb, Solver.person_name(view, ex_id), C.role_name(r_id)] if passed else "%s claimed %s was the %s, which doesn't fit the facts as I know them" % [Solver.person_name(view, pid), Solver.person_name(view, ex_id), C.role_name(r_id)]
				return [gd_txt, gd_txt]
		var imp_txt: String = ("the %s reading they passed on doesn't fit the facts as I know them" if passed else "their %s report doesn't fit the facts as I know them") % C.role_name(crole)
		return [imp_txt, imp_txt]

	var own_src: bool = (csrc == self_id)
	var third_poss: String = ("the %s" % C.role_name(crole)) if own_src else ("%s's" % Solver.person_name(view, csrc))
	if card.has("relay_source"):
		var med_id: String = str(card.get("relay_source", ""))
		own_src = (med_id == self_id)
		third_poss = "the Medium's" if own_src else ("%s's" % Solver.person_name(view, med_id))
	var own_poss: String = "my own" if own_src else third_poss

	match crole:
		"seer":
			return [
				"%s sight said one of them is the Demon" % own_poss,
				"%s sight said one of them is the Demon" % third_poss,
			]
		"archivist":
			var a_role: String = C.role_name(str(data.get("role", "")))
			return [
				"%s records tie them to the %s" % [own_poss, a_role],
				"%s records tie them to the %s" % [third_poss, a_role],
			]
		"dowser":
			if data.has("count") and data.has("block"):
				var d_blk: String = C.block_name(str(data.get("block", "")))
				var d_n: int = int(data.get("count", 0))
				var d_what: String = "one evil soul" if d_n == 1 else "%d evil souls" % d_n
				return [
					"%s reading on %s found %s in a crowd that included them" % [own_poss, d_blk, d_what],
					"%s reading on %s found %s in a crowd that included them" % [third_poss, d_blk, d_what],
				]
			return [
				"%s reading pointed at that crowd" % own_poss,
				"%s reading pointed at that crowd" % third_poss,
			]
		"diviner":
			var dv_blk: String = C.block_name(str(data.get("block", "")))
			var dv_txt: String = "%s reading on %s sensed a Minion in a crowd that included them" if data.get("yes", false) \
				else "%s reading on %s sensed no Minion in a crowd that included them, but that doesn't rule out the Demon"
			return [dv_txt % [own_poss, dv_blk], dv_txt % [third_poss, dv_blk]]
		"hearthwitch":
			return [
				"%s reading pointed at their neighbours" % own_poss,
				"%s reading pointed at their neighbours" % third_poss,
			]
		"surveyor":
			if data.has("block"):
				var s_blk: String = C.block_name(str(data.get("block", "square")))
				var s_what: String = "everyone living on %s is on the same side" % s_blk if bool(data.get("same", false)) else "the people living on %s aren't all on one side" % s_blk
				var lives_there: bool = view.get("people", []).any(func(p): return p.get("id", "") == pid and p.get("home", "") == str(data.get("block", "")))
				if not lives_there and bool(data.get("same", false)):
					# Someone off a one-sided block: most likely all good there, so the evil is
					# elsewhere and they're among those left (playtest triage 2.1).
					return [
						"%s reading says %s, most likely all good, so the evil has to be somewhere else, and they're one of the few left" % [own_poss, s_what],
						"%s reading says %s, most likely all good, so the evil has to be somewhere else, and they're one of the few left" % [third_poss, s_what],
					]
				if not lives_there:
					# Someone off the block: the reading weighs on them through the other reports
					# it clashes with (an Archivist pair on that block, say), not through their home.
					return [
						"%s reading says %s, and taken with the other reports that points at them" % [own_poss, s_what],
						"%s reading says %s, and taken with the other reports that points at them" % [third_poss, s_what],
					]
				return [
					"%s reading says %s, and they live there" % [own_poss, s_what],
					"%s reading says %s, and they live there" % [third_poss, s_what],
				]
			return [
				"%s block count points toward their quarter" % own_poss,
				"%s block count points toward their quarter" % third_poss,
			]
		"chronicler":
			return [
				"%s chronicle placed a minion among those three" % own_poss,
				"%s chronicle placed a minion among those three" % third_poss,
			]
		"augur":
			return [
				"%s omen felt how near evil came that day" % own_poss,
				"%s omen felt how near evil came that day" % third_poss,
			]
		"magistrate":
			return [
				"%s reading on that day's first nomination pointed at them" % own_poss,
				"%s reading on that day's first nomination pointed at them" % third_poss,
			]
		"coroner":
			if data.has("align"):
				return ["%s Coroner reading called them %s" % [own_poss, str(data.align)], "%s Coroner reading called them %s" % [third_poss, str(data.align)]]
			var e_role: String = C.role_name(str(data.get("role", "")))
			return [
				"%s Coroner reading named them the %s" % [own_poss, e_role],
				"%s Coroner reading named them the %s" % [third_poss, e_role],
			]
		"registrar":
			return [
				"%s register check conflicted with their claim or matched a minion role" % own_poss,
				"%s register check conflicted with their claim or matched a minion role" % third_poss,
			]
		"martyr":
			var m_txt: String = "the Martyr lived when they went to the rope"
			return [m_txt, m_txt]
		"veteran":
			var v_blk: String = C.block_name(str(data.get("block", "")))
			var v_txt: String = "the Demon came from %s, where they live" % v_blk
			return [v_txt, v_txt]
		_:
			return [
				"%s reading pointed at them" % own_poss,
				"%s reading pointed at them" % third_poss,
			]


static func _movement_why_pair(view: Dictionary, card: Dictionary, _pid: String, self_id: String, blk: String, nd: int, has_alibi: bool) -> Array:
	if has_alibi:
		var alibi_txt: String = "they claimed to stay home on %s, but were seen out at night" % C.night_name(nd)
		return [alibi_txt, alibi_txt]
	if card.has("relay_source"):
		var med_src: String = str(card.get("relay_source", ""))
		var dead_txt: String = "the dead saw them out at night"
		return ["my own Medium reading said the dead saw them out at night" if med_src == self_id else dead_txt, dead_txt]
	var csrc: String = str(card.get("source", ""))
	var near_death: bool = false
	for event in view.get("timeline", {}).get("events", []):
		if str(event.get("kind", "")) in ["demon_death", "demon_attack"] and int(event.get("at", {}).get("day", -1)) == nd:
			for v_id in event.get("subjects", []):
				var v_matches: Array = view.get("people", []).filter(func(p): return str(p.get("id", "")) == str(v_id))
				if not v_matches.is_empty() and str(v_matches[0].get("home", "")) == blk:
					near_death = true
	if str(card.get("kind", "")) == "report" and str(card.get("role", "")) == "nightwatch":
		var tail: String = " where someone was killed" if near_death else ""
		var pub_nw: String = ("the Night Watch saw them out at night%s" % tail) if csrc == self_id else ("%s saw them out at night%s" % [Solver.person_name(view, csrc), tail])
		var own_nw: String = ("my own watch saw them out at night%s" % tail) if csrc == self_id else pub_nw
		return [own_nw, pub_nw]
	if csrc == self_id:
		var blk_name: String = C.block_name(blk) if blk in C.BLOCKS else "the street"
		var own_sight: String = "I saw them out on %s on %s" % [blk_name, C.night_name(nd)]
		return [own_sight, own_sight]
	if csrc == "player":
		var p_blk: String = C.block_name(blk) if blk in C.BLOCKS else "the street"
		var p_txt: String = "the Demonologist saw them out on %s on %s" % [p_blk, C.night_name(nd)]
		return [p_txt, p_txt]
	var sname: String = Solver.person_name(view, csrc)
	if float(card.get("hearing_weight", 1.0)) < 0.99:
		var rumor_txt: String = "%s says they were out at night" % sname
		return [rumor_txt, rumor_txt]
	var tail2: String = " where someone was killed" if near_death else ""
	var wit_txt: String = "%s saw them out at night%s" % [sname, tail2]
	return [wit_txt, wit_txt]


static func _circumstantial_clause(label: String) -> String:
	var s: String = label.strip_edges().trim_suffix(".")
	if s == "":
		return ""
	if s.begins_with("Spoke with "):
		return "they " + s[0].to_lower() + s.substr(1)
	if s.begins_with("Seen "):
		return "they were " + s[0].to_lower() + s.substr(1)
	if s.begins_with("Close bond ") or s.begins_with("Known rivalry "):
		return "they have a " + s[0].to_lower() + s.substr(1)
	if s.begins_with("Nominated ") or s.begins_with("Voted "):
		return "they " + s[0].to_lower() + s.substr(1)
	if s.begins_with("Fearful refusal") or s.begins_with("Refusal "):
		return "they refused to share information"
	if s.begins_with("Guarded "):
		return "their demeanor has been guarded"
	return s[0].to_lower() + s.substr(1)


## A short gist of a reading about someone other than the accused ("cleared Fenwick",
## "named Fenwick as evil", "was about Fenwick"); "" when the reading is about the accused
## or names nobody else.
static func _reading_gist(view: Dictionary, card: Dictionary, pid: String, src: String) -> String:
	var data = card.get("data", {})
	if not data is Dictionary:
		return ""
	var target: String = str(data.get("target", ""))
	if target != "" and target != pid and target != src:
		var tname: String = Solver.person_name(view, target)
		if data.get("good") is bool:
			return ("cleared %s" % tname) if data.good else ("named %s as evil" % tname)
		return "was about %s" % tname
	var others: Array = _mentions(card).filter(func(x): return x is String and x != pid and x != src and x != "")
	if others.size() == 1:
		return "was about %s" % Solver.person_name(view, str(others[0]))
	return ""
