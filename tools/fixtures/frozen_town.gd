## A town frozen at one moment of a played game: what the board held and what every mind knew, felt and
## had been told, with nothing worked out from it. Thawed, today's code reads it all afresh: it builds the
## evidence, judges it, and dry-runs the votes. A full replay drifts at the first change to what anyone
## does; this doesn't, because nothing before the moment is played again.
##
## Freeze at the build the game was played on (tools/freeze_town.gd). Fields are kept by name, so one added
## since then keeps the value a new mind starts with, and one removed or renamed is listed in `lost`.
extends RefCounted
const Game = preload("res://game/game.gd")
const NPC = preload("res://sim/npc.gd")
const ScriptDef = preload("res://sim/script_def.gd")

## Worked out from the rest, or only for display: left out, so today's code works them out.
const SKIP_GAME: Array = ["_workshop_repeats", "_workshop_plans", "_workshop_evaluations", "_workshop_reason_ctx", "_workshop_responses"]
## (What the last refresh applied to a mind's suspicion stays: the next one takes it back first.)
const SKIP_STATE: Array = ["reasoning", "discussion", "delivered"]


static func _fields(o) -> Array:
	return o.get_property_list().filter(func(p): return p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE).map(func(p): return str(p.name))


## Whether `v` is plain data all the way down (no objects, no callables).
static func _plain(v) -> bool:
	if v is Object or v is Callable or v is Signal:
		return false
	if v is Array:
		return v.all(func(x): return _plain(x))
	if v is Dictionary:
		return v.values().all(func(x): return _plain(x))
	return true


static func _data(o, skip: Array = []) -> Dictionary:
	var out: Dictionary = {}
	for f in _fields(o):
		if f not in skip and _plain(o.get(f)):
			out[f] = o.get(f)
	return out


static func freeze(g) -> Dictionary:
	var minds: Array = []
	for n in g.w.npcs:
		var m: Dictionary = _data(n)
		m.workshop_state = m.workshop_state.duplicate()
		for k in SKIP_STATE:
			m.workshop_state.erase(k)
		minds.append(m)
	return {"seed": int(g.w.seed_value), "script": g.w.case_script.to_dict(), "game": _data(g, SKIP_GAME), "world": _data(g.w), "minds": minds}.duplicate(true)


## The game as it stood, on today's code: {"g", "lost": the frozen fields nothing holds any more}.
static func thaw(d: Dictionary) -> Dictionary:
	d = d.duplicate(true)
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(int(d.seed), d.minds.size(), ScriptDef.from_dict(d.script))   # for its hooks; the deal is replaced
	var lost: Array = []
	_fill(g, d.game, "game", lost)
	_fill(g.w, d.world, "world", lost)
	g.w.npcs.clear()
	g.w.by_id.clear()
	for m in d.minds:
		var n = NPC.new()
		_fill(n, m, "mind", lost)
		g.w.npcs.append(n)
		g.w.by_id[n.id] = n
	preload("res://workshop/caches.gd").clear_all()
	return {"g": g, "lost": lost}


static func _fill(o, from: Dictionary, what: String, lost: Array) -> void:
	var has: Array = _fields(o)
	for f in from:
		if f in has:
			o.set(f, from[f])
		elif not ("%s.%s" % [what, f]) in lost:
			lost.append("%s.%s" % [what, f])


## One compressed block: a town is mostly the same cards held by many minds, so it packs to a tenth.
static func save(d: Dictionary, path: String) -> void:
	var raw: PackedByteArray = var_to_str(d).to_utf8_buffer()
	var f = FileAccess.open(path, FileAccess.WRITE)
	f.store_64(raw.size())
	f.store_buffer(raw.compress(FileAccess.COMPRESSION_ZSTD))
	f.close()


static func load_file(path: String) -> Dictionary:
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var size: int = f.get_64()
	var text: String = f.get_buffer(f.get_length() - 8).decompress(size, FileAccess.COMPRESSION_ZSTD).get_string_from_utf8()
	# A role renamed since the town was frozen: everywhere it stands, in ids, card keys and field names. The Executor was given its person on night 0, and
	# the Coroner that replaced it chooses on day 1 at the earliest (Michael, Dec 25), so its early word is dated then.
	text = text.replace(":0:executor", ":1:executor")
	for old in ScriptDef.RENAMED_IDS:
		text = text.replace(old, ScriptDef.RENAMED_IDS[old]).replace(old.capitalize(), ScriptDef.display(ScriptDef.RENAMED_IDS[old]))
	var d: Dictionary = str_to_var(text)
	_date_coroner(d)
	_one_name(d, d.minds)
	return d


## The Night Watch was given everyone who passed; since Dec 28 it learns of one person (Michael: "Make the switch"). A list becomes the first it
## names, by the watcher's own record: one reading a night is all the gift gives. An empty one becomes "I didn't see X", of somebody living there
## who truly stayed in, the first by id (Lantern).
static func _one_name(v, minds: Array) -> void:
	if v is Dictionary and str(v.get("role", "")) == "nightwatch" and v.get("data") is Dictionary and v.data.has("seen"):
		var block: String = str(v.data.block)
		var out: bool = not v.data.seen.is_empty()
		var who: String = _first_named(minds, block, v.data.seen) if out else _stayed_in(minds, block, int(v.get("day", v.get("night", -1))))
		v["data"] = {"block": block, "who": who, "out": out}
		if v.get("subject") is Array:
			v["subject"] = [who]
		if v.has("text"):
			var name_of: String = str(minds.filter(func(m): return m.id == who)[0].name)
			v["text"] = RegEx.create_from_string("(I saw .* out|I saw nobody( else)?|nobody stirred)").sub(str(v.text), ("I saw %s out" if out else "I didn't see %s out") % name_of)
	for x in v.values() if v is Dictionary else (v if v is Array else []):
		if x is Dictionary or x is Array:
			_one_name(x, minds)


## The minds' own logs may be converted already, so a list is known again by its names, whatever order a card keeps them in.
static func _first_named(minds: Array, block: String, seen: Array) -> String:
	for m in minds:
		for e in m.info_log:
			if str(e.get("role", "")) == "nightwatch" and str(e.get("data", {}).get("block", "")) == block:
				var first: String = str(e.data.seen[0]) if e.data.has("seen") and not e.data.seen.is_empty() else str(e.data.get("who", ""))
				if first in seen:
					return first
	return str(seen[0])


static func _stayed_in(minds: Array, block: String, night: int) -> String:
	var home: Array = minds.filter(func(m): return m.home_block == block and str(m.history.get("%d:3" % night, "")).begins_with("home:") \
		and (m.alive or int(m.death_day) > night)).map(func(m): return str(m.id))
	home.sort()
	return home[0]


static func _date_coroner(v) -> void:
	if v is Dictionary and v.get("role") is String and v.role == "coroner" and v.get("data") is Dictionary and v.data.get("assigned", false) and not v.data.has("chosen"):
		v.data["chosen"] = 1
		v["day"] = 1
		# The first evening, when it was told.
		if v.has("phase"):
			v["phase"] = 2
		if v.get("when") is Dictionary:
			v["when"] = {"day": 1, "phase": 2}
		if v.get("observed_at") is Dictionary:
			v["observed_at"] = {"day": 1, "phase": "evening"}
	# The receipt around the card has the date again.
	elif v is Dictionary and v.get("observed_at") is Dictionary and v.get("content") is Dictionary and str(v.content.get("role", "")) == "coroner" \
			and v.content.get("data") is Dictionary and v.content.data.get("assigned", false) and int(v.observed_at.get("day", 1)) == 0:
		v["observed_at"] = {"day": 1, "phase": "evening"}
	for x in v.values() if v is Dictionary else (v if v is Array else []):
		if x is Dictionary or x is Array:
			_date_coroner(x)
