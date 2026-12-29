## Whether a reading's data is well formed for its role (reading_valid and its helpers), plus
## the chain's preloads and shared constants (split from `workshop/live_assessment.gd`; part
## of LiveAssessment's inheritance chain).
extends RefCounted
const WatchReports = preload("res://workshop/watch_reports.gd")

const Chronology = preload("res://workshop/chronology.gd")
const Tuning = preload("res://sim/tuning.gd")
## The burdens a confession can name (docs/design/burdens.md): those a script deals, plus the
## first slate's other known burdens, so a claimed Unrequited night visit can explain an outing
## once it is dealt. The Lovers, Sleepwalker 1.0 and the flavour secrets retired.
const CLAIMABLE_BURDENS = ["delusional", "marked", "unrequited", "ill_omened"]
## The burdens "holds a secret" can argue: only a hidden one, which its holder doesn't know of
## (ScriptDef.HIDDEN_SECRETS). A known burden (Marked) is argued through its claim.
const HIDDEN_BURDENS = ["delusional"]
const Solver = preload("res://workshop/solver.gd")
const Jury = preload("res://workshop/jury.gd")
const Domain = preload("res://workshop/world_domain.gd")
const C = preload("res://sim/content.gd")
const ROLES = ["gainsayer", "surveyor", "rumormonger", "diviner", "dowser", "clerk", "archivist", "seer", "nightwatch", "warden", "gravedigger", "veteran", "lamplighter", "medium", "martyr", "sexton", "psychologist", "chronicler", "augur", "magistrate", "coroner", "registrar", "monitor", "confessor"]
## Gifts whose readings mean something only where a town says which evil soul is the Demon: without it a Diviner's "no
## Minion" would clear the Demon too (Codex on #1408), and a Seer's "yes" would hold nowhere (Beadle on #782).
const IDENTITY_GIFTS = ["gainsayer", "archivist", "diviner", "seer", "gravedigger", "chronicler", "augur", "coroner", "registrar"]
const Evidence = preload("res://workshop/live_evidence.gd")
const History = preload("res://workshop/live_history.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const CONCLUSIONS = ["evil", "good", "marked", "suspicious", "demon", "notdemon", "secret_mod", "notrole", "lied", "truthful", "misled", "unreliable", "inconsistent", "turned"]
## Premises step 3: "these readings from X don't fit together", with a named cause.
const INCONSISTENT_CAUSES = {"any": "misled", "lying": "lying", "impaired": "impaired", "delusional": "delusional"}

static func _count_valid(value, maximum: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= maximum and int(value) == value

static func reading_valid(receipt: Dictionary, ids: Array, modifiers: Array) -> bool:
	if receipt.kind != "info" or receipt.content.get("role") not in ROLES or receipt.source not in ids or receipt.observed_at.day < 0 or receipt.observed_at.phase == "unknown":
		return false
	var data: Dictionary = receipt.content.data
	var rdef = C.role_def(receipt.content.role)
	if rdef != null and rdef.shape == "ROLE_IN_GROUP":
		if rdef.role_group_key == "pair":
			if not _group_valid(data.get("pair"), ids) or data.pair.size() != 2 or receipt.source in data.pair:
				return false
		else:
			var target_id = data.get(rdef.role_group_key)
			if not (target_id in ids and target_id != receipt.source):
				return false
		match rdef.role_target_pool:
			"good":
				return data.get("role") in C.GOOD_ROLES
			"minion":
				return data.get("role") in C.MINION_ROLES
			_:
				return data.get("role") in C.ROLES
	elif rdef != null and rdef.shape == "ROLE_AT_SITE" and rdef.site_mode == "group_count":
		var grp = data.get(rdef.site_group_key)
		return _group_valid(grp, ids) and _count_valid(data.get("count"), grp.size())
	elif rdef != null and rdef.shape == "ROLE_AT_SITE" and rdef.site_mode == "group_minion":
		return _group_valid(data.get("group"), ids) and data.group.size() >= 2 and receipt.source not in data.group and data.get("yes") is bool and data.get("block") in C.BLOCKS
	elif rdef != null and rdef.shape == "GROUP_COUNT":
		if rdef.count_mode == "blocks" and (data.has("block") or data.has("same")):
			return data.get("block") in C.BLOCKS and data.get("same") is bool
		return _count_valid(data.get("count"), 4 if rdef.count_mode == "blocks" else (ids.size() - 1))
	elif rdef != null and rdef.shape == "NIGHT_ROUTE":
		return data.get("block") in C.BLOCKS and data.get("seen") is Array and (data.seen.is_empty() or _seen_valid(data.seen, ids)) and receipt.source not in data.seen
	elif rdef != null and rdef.shape == "NIGHT_SPOT" and data.get("own_face", false):
		# "I saw my own face" is the whole of that night's report: it names nobody (Michael, Dec 28).
		return data.get("block") in C.BLOCKS and not data.has("who") and not data.has("out") and receipt.observed_at.phase == "night"
	elif rdef != null and rdef.shape == "NIGHT_SPOT":
		return data.get("block") in C.BLOCKS and data.get("who") in ids and data.who != receipt.source and data.get("out") is bool and receipt.observed_at.phase == "night"
	elif rdef != null and rdef.shape == "PING":
		if not _group_valid(data.get("pair"), ids) or data.pair.size() != 2 or receipt.source in data.pair:
			return false
		return data.get("yes") is bool
	elif rdef != null and rdef.shape == "SECRET_PAIR":
		return _group_valid(data.get("pair"), ids) and data.get("pair", []).size() == 2 and data.get("secret") in modifiers
	elif rdef != null and rdef.shape in ["SOCIAL_PAIR", "PSYCH_STATEMENTS"]:
		if data.has("subject"):
			return receipt.observed_at.phase == "night" and receipt.observed_at.day >= 1 and data.get("subject") in ids and data.subject != receipt.source and data.get("trusts") in ids and data.trusts != data.subject and data.get("suspects") in ids and data.suspects != data.subject
		if receipt.observed_at.phase != "night" or receipt.observed_at.day < 1:
			return false
		var p_mode: String = str(data.get("mode", ""))
		var dh: int = int(data.get("day_heard", -1))
		if dh != receipt.observed_at.day:
			return false
		if p_mode == "none_false":
			return true
		if p_mode == "pair" and data.get("statements") is Array and data.statements.size() == 2:
			var s0 = data.statements[0]
			var s1 = data.statements[1]
			if not (s0 is Dictionary and s1 is Dictionary):
				return false
			if str(s0.get("fact_id", "")) == "" or str(s1.get("fact_id", "")) == "" or str(s0.get("fact_id", "")) == str(s1.get("fact_id", "")):
				return false
			return [s0, s1].all(func(st): return str(st.get("kind", "")) in ["info", "sighting", "alibi"] and str(st.get("source", "")) in ids and str(st.get("source", "")) != receipt.source)
		return false
	match receipt.content.role:
		"warden":
			return data.get("target") in ids and data.target != receipt.source and receipt.observed_at.day >= 1 and receipt.observed_at.phase == "night"
		"veteran":
			return _count_valid(data.get("attacked"), receipt.observed_at.day) and data.attacked == receipt.observed_at.day and data.attacked >= 1 and data.get("block") in C.BLOCKS
		"martyr":
			return data.get("target") in ids and data.target != receipt.source and data.get("evil") == true
		"sexton":
			return _count_valid(data.get("night"), receipt.observed_at.day) and data.night == receipt.observed_at.day and data.night >= 1
		"chronicler":
			return _group_valid(data.get("trio"), ids) and data.trio.size() == 3 and receipt.source not in data.trio
		"augur":
			return str(data.get("level", "")) in ["hot", "warm", "cold"] and int(data.get("phase", -1)) in [0, 1, 2] and str(data.get("loc", "")) in C.LOCATIONS \
				and receipt.observed_at.phase == "evening" and receipt.observed_at.day >= 1
		"magistrate":
			return data.get("nominator") in ids and data.get("nominee") in ids and data.nominator != data.nominee and data.nominator != receipt.source and data.get("same") is bool and receipt.observed_at.phase == "night" and receipt.observed_at.day >= 1
		"coroner":
			if not (data.get("target") in ids and data.target != receipt.source):
				return false
			if not _count_valid(data.get("chosen"), receipt.observed_at.day) or data.chosen < 1:
				return false
			if data.get("assigned") == true:
				return not data.has("align") and not data.has("roles")
			if data.has("assigned") or receipt.observed_at.phase != "morning" or data.chosen >= receipt.observed_at.day or not (data.has("align") or data.has("roles")):
				return false
			if data.has("align") and not data.align in ["good", "evil"]:
				return false
			if data.has("partial") and data.partial != true:
				return false
			return not data.has("roles") or (data.roles is Array and data.roles.all(func(r): return r in C.ROLES and data.roles.count(r) == 1))
		"monitor":
			if not (data.get("block") in C.BLOCKS and data.get("walked") is bool and receipt.observed_at.day >= 1 and receipt.observed_at.phase == "night"):
				return false
			if bool(data.get("walked", false)):
				return data.get("role") in C.ROLES
			return not data.has("role")
		"confessor":
			if receipt.observed_at.day < 1 or receipt.observed_at.phase != "night":
				return false
			# The place it heard the confession (the Confessor rework), when the reading names one.
			if data.has("loc") and not C.LOCATIONS.has(str(data.get("loc", ""))):
				return false
			if bool(data.get("forgot", false)):
				return not data.has("target") and not data.has("good")
			return data.get("target") in ids and data.target != receipt.source and data.get("good") == true
		"gainsayer":
			# First night only; each fact may be missing when the script had nothing to name (docs/roles/gainsayer.md).
			if receipt.observed_at.day != 0 or receipt.observed_at.phase != "night":
				return false
			var gm: String = str(data.get("minion", ""))
			var gsec: String = str(data.get("secret", ""))
			var gp: String = str(data.get("person", ""))
			if gm == "" and gsec == "" and gp == "":
				return false
			return (gm == "" or gm in C.MINION_ROLES) and (gsec == "" or gsec in modifiers) and (gp == "" or (gp in ids and gp != receipt.source))
		"registrar":
			if not _registrar_roles_valid(data.get("roles")):
				return false
			if not data.has("target") and not data.has("yes"):
				return receipt.observed_at.day == 0 and receipt.observed_at.phase == "night"
			return data.get("target") in ids and data.target != receipt.source and data.get("yes") is bool and receipt.observed_at.day >= 1 and receipt.observed_at.phase == "night"
	return false

static func _registrar_roles_valid(value) -> bool:
	if not (value is Array) or value.size() != 3:
		return false
	var seen = {}
	var minion_cnt: int = 0
	for r in value:
		var rs: String = str(r)
		if seen.has(rs) or rs == "registrar" or C.is_demon(rs):
			return false
		if rs in C.MINION_ROLES:
			minion_cnt += 1
		elif rs not in C.GOOD_ROLES:
			return false
		seen[rs] = true
	return minion_cnt <= 1

## A Night Watch list: known people, each named at most twice. A face named twice says the
## Changeling wore it on that block that night (Michael, Dec 12: read it literally; the judge's
## reading is RoleConstraints' FlagSameFace).
static func _seen_valid(value: Array, ids: Array) -> bool:
	var counts: Dictionary = {}
	for id in value:
		if id not in ids:
			return false
		counts[id] = int(counts.get(id, 0)) + 1
		if int(counts[id]) > 2:
			return false
	return true

static func _group_valid(value, ids: Array) -> bool:
	if not value is Array or value.is_empty():
		return false
	var unique = {}
	for id in value:
		if id not in ids or unique.has(id):
			return false
		unique[id] = true
	return true
