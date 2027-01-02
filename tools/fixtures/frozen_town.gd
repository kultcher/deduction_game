## A town frozen at one moment of a played game: what the board held and what every mind knew, felt and
## had been told, with nothing worked out from it. Thawed, today's code reads it all afresh: it builds the
## evidence, judges it, and dry-runs the votes. A full replay drifts at the first change to what anyone
## does; this doesn't, because nothing before the moment is played again.
##
## Freeze at the build the game was played on (tools/freeze_town.gd). Fields are kept by name, so one added
## since then keeps the value a new mind starts with, and one removed or renamed is listed in `lost`.
extends RefCounted
const Evidence = preload("res://workshop/live_evidence.gd")
## SET BY HAND, NOT WHAT THE GAME WOULD GIVE (Michael, Dec 28: "we can set it by hand. Just make sure that the fact that it's set that way doesn't get
## lost in a way that fools us later"). In playtest 84166 the old Night Watch's lists cornered the Demon, by leaving Dorian out on nights Dorian claimed to
## have walked everywhere. Since Dec 28 a Night Watch names one person a night. For the night before the player arrived, Jory's would really say "I saw
## Nisha out", and then 1 good listener of 5 votes for Dorian on Day 3, where 4 are needed. With this in its place the town has the evidence again. So a
## test that uses it shows that the town reasons well from such evidence, never that a real game would supply it.
## Pass it to load_file. The saved towns themselves are untouched.
const JORY_84166_BY_HAND: Dictionary = {"square:0": {"who": "dorian", "out": false}}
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


## Fields taken out on purpose since a town was frozen, with why: what they held has nowhere to go and needs none. Name each; anything else is still lost.
const RETIRED: Dictionary = {
	"world.confides_made": "how many had confided on day 1, for a cap of its own. Since #1751 the need to tell somebody grows day by day, with no cap (Michael, Dec 29)",
}


static func _fill(o, from: Dictionary, what: String, lost: Array) -> void:
	var has: Array = _fields(o)
	for f in from:
		if f in has:
			o.set(f, from[f])
		elif not ("%s.%s" % [what, f]) in lost and not RETIRED.has("%s.%s" % [what, f]):
			lost.append("%s.%s" % [what, f])


## One compressed block: a town is mostly the same cards held by many minds, so it packs to a tenth.
static func save(d: Dictionary, path: String) -> void:
	var raw: PackedByteArray = var_to_str(d).to_utf8_buffer()
	var f = FileAccess.open(path, FileAccess.WRITE)
	f.store_64(raw.size())
	f.store_buffer(raw.compress(FileAccess.COMPRESSION_ZSTD))
	f.close()


## `watched`: what a Night Watch is made to have said instead, by block and night: as JORY_84166_BY_HAND, the only one. A test that uses it says so in what it prints.
static func load_file(path: String, watched: Dictionary = {}) -> Dictionary:
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var size: int = f.get_64()
	var text: String = f.get_buffer(f.get_length() - 8).decompress(size, FileAccess.COMPRESSION_ZSTD).get_string_from_utf8()
	# A role renamed since the town was frozen: everywhere it stands, in ids, card keys and field names. The Executor was given its person on night 0, and
	# the Coroner that replaced it chooses on day 1 at the earliest (Michael, Dec 25), so its early word is dated then.
	var raw: String = text
	text = text.replace(":0:executor", ":1:executor")
	for old in ScriptDef.RENAMED_IDS:
		text = text.replace(old, ScriptDef.RENAMED_IDS[old]).replace(old.capitalize(), ScriptDef.display(ScriptDef.RENAMED_IDS[old]))
	var d: Dictionary = str_to_var(text)
	_date_coroner(d)
	_yes_or_no(d)
	_one_name(d, d.minds, watched)
	return _same_cards(str_to_var(raw), d)


## A card is known by a mark made from what it says (LiveEvidence.normalize_card), which a filed case cites and every mind's memory keeps it
## under. One that says something new since the renaming gets its new mark, everywhere the old one stands.
static func _same_cards(was: Dictionary, now: Dictionary) -> Dictionary:
	var marks: Dictionary = {}
	for i in now.game.get("board", []).size():
		_note_mark(marks, Evidence.normalize_card(was.game.board[i]), Evidence.normalize_card(now.game.board[i]))
	_receipts(was, now, marks)
	return _marked(now, marks) if not marks.is_empty() else now


static func _note_mark(marks: Dictionary, was: Dictionary, now: Dictionary) -> void:
	if str(was.id) != str(now.id):
		marks[str(was.id).trim_prefix("fact:")] = str(now.id).trim_prefix("fact:")


## The cards minds hold, the two towns walked side by side: they differ in names and in what a card says, never in shape.
static func _receipts(was, now, marks: Dictionary) -> void:
	if was is Dictionary and was.get("content") is Dictionary and str(was.get("id", "")).begins_with("fact:"):
		if was.content != now.content:
			var marked := func(r: Dictionary) -> Dictionary: return {"id": "fact:" + JSON.stringify(Evidence.canonical(r.content)).sha256_text()}
			if marked.call(was).id == was.id:
				_note_mark(marks, was, marked.call(now))
		return
	var a: Array = was.values() if was is Dictionary else was
	var b: Array = now.values() if now is Dictionary else now
	for i in mini(a.size(), b.size()):
		if (a[i] is Dictionary and b[i] is Dictionary) or (a[i] is Array and b[i] is Array):
			_receipts(a[i], b[i], marks)


static func _marked(v, marks: Dictionary):
	if v is String:
		if v.length() >= 64:   # a mark's length
			for old in marks:
				if old in v:
					v = v.replace(old, marks[old])
		return v
	if v is Array:
		for i in v.size():
			if v[i] is String or v[i] is Array or v[i] is Dictionary:
				v[i] = _marked(v[i], marks)
		return v
	if v is Dictionary:
		for k in v.keys():
			var x = _marked(v[k], marks) if v[k] is String or v[k] is Array or v[k] is Dictionary else v[k]
			var key = _marked(k, marks) if k is String else k
			if key != k:
				v.erase(k)
			v[key] = x
	return v


## The Night Watch was given everyone who passed; since Dec 28 it learns of one person (Michael: "Make the switch"). A list becomes the first it
## names, by the watcher's own record: one reading a night is all the gift gives. An empty one becomes "I didn't see X", of somebody living there
## who truly stayed in, the first by id (Lantern).
static func _one_name(v, minds: Array, watched: Dictionary = {}) -> void:
	if v is Dictionary and str(v.get("role", "")) == "nightwatch" and v.get("data") is Dictionary and v.data.has("seen"):
		var block: String = str(v.data.block)
		var night: int = int(v.get("day", v.get("night", v.observed_at.day if v.get("observed_at") is Dictionary else -1)))   # a card a mind holds has its night in observed_at
		var set_by_hand: Dictionary = watched.get("%s:%d" % [block, night], {})
		var out: bool = bool(set_by_hand.get("out", not v.data.seen.is_empty()))
		var who: String = str(set_by_hand.who) if set_by_hand.has("who") else _first_named(minds, block, v.data.seen) if out else _stayed_in(minds, block, night)
		v["data"] = {"block": block, "who": who, "out": out}
		if v.get("subject") is Array:
			v["subject"] = [who]
		if v.get("subjects") is Array:
			v["subjects"] = [who]
		if v.has("text"):
			var name_of: String = str(minds.filter(func(m): return m.id == who)[0].name)
			v["text"] = RegEx.create_from_string("(I saw .* out|I saw nobody( else)?|nobody stirred)").sub(str(v.text), ("I saw %s out" if out else "I didn't see %s out") % name_of)
	elif v is Array and v.count("nightwatch") > 1:   # a list with both gifts (a hint's family, a script)
		v.remove_at(v.rfind("nightwatch"))
	for x in v.values() if v is Dictionary else (v if v is Array else []):
		if x is Dictionary or x is Array:
			_one_name(x, minds, watched)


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


## The first Dowser counted the evil people in the crowd. Since Dec 31 the gift says only whether a Minion was there (Michael), so one or more becomes
## "a Minion" and none "no Minion". In playtest 80217, the only town with any, all four were Merritt's bluffs: "1" among Finnegan, Greta and Howell was true
## (Howell, the Revenant) and still is; "1" between Finnegan and Greta was false and still is; "0" with Bartholomew in the crowd, twice, was false, and as "no
## Minion" it's true, and no longer clears the Demon.
static func _yes_or_no(v) -> void:
	if v is Dictionary and v.get("role") is String and v.role == "dowser" and v.get("data") is Dictionary and v.data.has("count"):
		v["data"] = {"block": v.data.block, "group": v.data.group, "yes": int(v.data.count) > 0}
	if v is Dictionary and v.get("text") is String:
		v["text"] = RegEx.create_from_string("sensed 0 evil among").sub(RegEx.create_from_string("sensed [1-9] evil among").sub(v.text, "sensed a Minion among", true), "sensed no Minion among", true)
	for x in v.values() if v is Dictionary else (v if v is Array else []):
		if x is Dictionary or x is Array:
			_yes_or_no(x)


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
