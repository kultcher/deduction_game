## Where rapport, credibility and NPC-to-NPC trust come from (the balance sweep's source
## tracker; Lantern, Michael, Dec 20). Log-only: nothing reads it back, it draws nothing, and it
## is off unless the sweep turns it on (tools/autoplay.gd under --results-jsonl), so play and
## golden are untouched. Each change site names its source; the sweep record sums them per game.
##   rapport      an NPC's trust in the player (Mind.set_trust, keyed by its reason)
##   credibility  an NPC's view of the player's track record (Credibility.dawn, split by claim kind)
##   npc_trust    one NPC's trust in another (set_npc at each write)
extends RefCounted

static var on: bool = false
## kind -> source -> [count, sum of changes, sum of absolute changes]
static var rows: Dictionary = {}

static var _digits: RegEx = RegEx.create_from_string("[0-9]+")
static var _paren: RegEx = RegEx.create_from_string("\\s*\\([^)]*\\)")


static func reset() -> void:
	rows = {}


static func note(kind: String, source: String, delta: float) -> void:
	if not on or absf(delta) < 1e-9:
		return
	if not rows.has(kind):
		rows[kind] = {}
	var r: Array = rows[kind].get(source, [0, 0.0, 0.0])
	r[0] += 1
	r[1] += delta
	r[2] += absf(delta)
	rows[kind][source] = r


## One NPC's trust in another, set as before and noted under `source`. The value is computed by
## the caller exactly as it was; this only records the change, then assigns it. A shadow mind's
## copy isn't counted (its real self's change is).
static func set_npc(n, other_id: String, value: float, source: String) -> void:
	if on and not n.is_shadow:
		note("npc_trust", source, value - float(n.npc_trust.get(other_id, 0.5)))
	n.npc_trust[other_id] = value


## A rapport reason as a source: names (ids), numbers and anything in parentheses dropped, so
## "pressed again about night 2, when they were home" and "... night 3 ..." group together.
static func reason_key(w, why: String) -> String:
	var s: String = _paren.sub(why, "", true)
	s = _digits.sub(s, "#", true)
	for word in s.split(" "):
		var bare: String = word.strip_edges().trim_suffix(",").trim_suffix(".").trim_suffix(":")
		if bare != "" and w.by_id.has(bare):
			s = s.replace(bare, "<someone>")
	return s.strip_edges()
