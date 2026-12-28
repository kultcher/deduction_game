## The Storyteller's hand during play (Phase 2 framework; docs/design/storyteller.md).
##
## The deal (sim/storyteller_deal.gd) is the Storyteller's first act. This is the rest: once at
## the very start of each night it reads the town and settles a lean (evil, good or neutral)
## that holds for every choice until the next night. Role code that has a choice to make (a
## Red Herring, what a broken gift shows, whether a Marked soul registers) asks `choose` or
## `choose_chance`, giving each option a score: positive helps evil, negative helps good.
##
## - **The read** (Michael, Nov 29 and Dec 6): the town's view is the living good NPCs'
##   suspicion, averaged. Lean evil when at least two of the town's top three suspects are evil
##   or the Demon is first; lean good when no evil is in the top half; otherwise neutral. A
##   hanged evil always counts as one of the top three. The player's public cases aren't read
##   directly: they already move town suspicion (Michael, Dec 6).
## - **When:** night 0 (setup and first-night information) leans evil; nights 1 and 2 read the
##   town; from night 3 on the Storyteller is neutral.
## - **Modest:** while leaning, only a share of choices go the lean's way; the rest are drawn
##   evenly. Setup choices have their own, smaller share.
## - **Its own random stream,** apart from the world's, so the Storyteller's draws never shift
##   the rest of the case. With the Storyteller off, a choice falls back to the world's own
##   draw (what the sim did before Phase 2).
## - **Plausibility first:** callers pass only options that are legal and plausible. The
##   Storyteller only weighs them.
## - **Evil abilities help evil or stay neutral** (Michael, Dec 6). A mistaken reading (poison,
##   Delusion) is the evil side's ability, so its caller passes only wrong answers and marks the
##   choice `evil_ability`: leaning evil picks the wrong answer that feeds evil's world, and
##   otherwise (neutral, or leaning good until the good lean's content is built) it's generically
##   wrong, drawn evenly. It never becomes the gift working, which would make the Poisoner's
##   ability do nothing.
## - **The drama tracker:** every leaned choice, and every note a role makes about a reading
##   that went wrong (poison, Delusion, Marked, a Red Herring), is kept in `drama` and the dev
##   log, so the grimoire reveal can pick out the moments that made the case (Michael, Dec 4).
##   The judge never reads any of this (Michael, Dec 4).
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")

## auto: read the town (play). off: no Storyteller (each choice is the world's own draw, as
## before Phase 2). neutral: every choice drawn evenly from the Storyteller's stream. evil /
## good: lean that way on every night, on every choice (Michael's three-way test, Nov 29).
const MODES = ["auto", "off", "neutral", "evil", "good"]
const EVIL = "evil"
const GOOD = "good"
const NEUTRAL = "neutral"

## The choices the Storyteller makes while dealing out setup and first-night information, by the
## role whose gift needs it (docs/design/storyteller.md). Only roles held by a good soul count:
## an evil bluffer's "reading" is evil's choice. The deal's own choices (the town's roles, the
## bluffs, seating) are the deal's, not listed here. The Burden's holder and the Unrequited's
## beloved are the deal's draw, which the evil lean may override (batch 5, evil_pick).
const SETUP_CHOICES = {
	"seer": "the Red Herring",
	"clerk": "the pair named and the role heard",
	"archivist": "the pair named and the Minion role",
	"rumormonger": "the pair named",
	"gainsayer": "the Minion, burden and person named",
	"registrar": "the three roles on the list",
	"chronicler": "the trio",
}
## Setup choices that only arise with a Marked soul in the town: whether they register.
const SETUP_MARKED_CHOICES = {
	"surveyor": "whether a Marked resident registers as evil",
}

## The player's Storyteller setting (Michael, Dec 6; renamed Dec 7): chosen before the case on
## the options screen and fixed for it (Game.storyteller_setting -> World.storyteller_setting), by key:
## - friendly: lean good on every night and choice;
## - balanced: read the town each night (the dynamic lean; the default);
## - spiteful: lean evil on every night and choice;
## - impartial: no Storyteller, the old random draws ("off"). Internal only, for tests, tutorials
##   and sweeps: the player's picker shows the other three (Michael, Dec 7; PLAYER_SETTINGS).
## The display names are the UI's (Herald, Michael). The internal "neutral" mode (never lean)
## stays for tools and sweeps (autoplay --storyteller neutral), but no setting chooses it.
const SETTINGS = {"friendly": "good", "impartial": "off", "balanced": "auto", "spiteful": "evil"}
## The settings the player may pick, in the picker's order.
const PLAYER_SETTINGS = ["friendly", "balanced", "spiteful"]
## Keys saved before the Dec 7 rename, read as their new ones so older settings still load. An old
## "neutral" loads as Balanced, the default, since players can no longer pick a never-leaning
## Storyteller (Michael, Dec 7).
const LEGACY_SETTINGS = {"favours_good": "friendly", "favours_evil": "spiteful", "neutral": "balanced"}
const DEFAULT_SETTING = "balanced"


## A setting key as it's read now: a pre-rename key maps to its new one; an unknown key is
## left for resolve_mode to warn about.
static func setting_key(setting: String) -> String:
	return str(LEGACY_SETTINGS.get(setting, setting))

## The mode with no case to read a setting from.
const PLAY_MODE = "auto"
## Tools and sweeps set this (autoplay --storyteller MODE). "" = PLAY_MODE.
static var mode_override: String = ""

var mode: String = "auto"
var rng := RandomNumberGenerator.new()
var lean: String = NEUTRAL
var lean_night: int = -1
var reads: Array = []      # {night, lean, top3, top3_evil, demon_first, evil_in_top_half, why}
var drama: Array = []      # {day, phase, kind, ...} for the reveal
var choices: Dictionary = {}  # kind -> {made, favoured_evil, favoured_good, even}
var dealt: bool = false       # the deal is done (after_deal ran): setup choices are made at once
var lamp_offsets: Dictionary = {}  # broken Lamplighter id -> its kept offset from the claim baseline (Quill, Dec 21)


static func resolve_mode(w) -> String:
	var m: String = PLAY_MODE
	if mode_override != "":
		m = mode_override  # tools and sweeps (autoplay --storyteller)
	elif w != null:
		var setting: String = setting_key(str(w.storyteller_setting))
		if not SETTINGS.has(setting):
			push_warning("Storyteller: unknown setting %s, using %s" % [setting, DEFAULT_SETTING])
			setting = DEFAULT_SETTING
		m = SETTINGS[setting]
	if not m in MODES:
		push_warning("Storyteller: unknown mode %s, using auto" % m)
		m = "auto"
	# Scripted cases (tutorials, fixtures) are hand-made: the Storyteller stays out.
	if w != null and not w.scripted.is_empty():
		m = "off"
	return m


func _init(w = null) -> void:
	mode = resolve_mode(w)
	# The deal's setup choices come before night 0's read: setup leans as night 0 will (evil in
	# play; the forced arms their own way; Codex on #799).
	match mode:
		"auto", "evil": lean = EVIL
		"good": lean = GOOD
		_: lean = NEUTRAL
	if w != null:
		rng.seed = hash([w.seed_value, w.n_npcs, "storyteller"])


## Setup choices that need the whole deal (the Burden placed, the seats taken), made once the
## deal is done (World.setup, after StorytellerDeal.curate_setup): the Seer's Red Herring.
func after_deal(w) -> void:
	dealt = true
	if not is_active():
		return
	var seer_def = load("res://sim/content.gd").role_def("seer")
	for n in w.npcs:
		if str(n.role) == "seer" and n.red_herring == "":
			seer_def.choose_red_herring(w, n)


func is_active() -> bool:
	return mode != "off"


# ---------------------------------------------------------------- the nightly read

## Once, at the very start of each night (World.resolve_night). Settles the lean for that
## night and the day after it.
func read_town(w) -> void:
	var night: int = int(w.day)
	lean_night = night
	var rec: Dictionary = {"night": night, "mode": mode}
	match mode:
		"off", "neutral":
			lean = NEUTRAL
			rec["why"] = "the Storyteller is %s" % mode
		"evil", "good":
			lean = mode
			rec["why"] = "the Storyteller always leans %s (test arm)" % mode
		_:
			var view: Dictionary = town_view(w)
			rec.merge(view)
			if night == 0:
				lean = EVIL
				rec["why"] = "setup and the first night lean evil"
			elif night > Tuning.Storyteller.LEAN_LAST_NIGHT:
				lean = NEUTRAL
				rec["why"] = "night %d: past the nights the Storyteller leans" % night
			elif view.demon_first or view.top3_evil >= Tuning.Storyteller.LEAN_EVIL_TOP3:
				lean = EVIL
				rec["why"] = "the Demon leads the town's suspicion" if view.demon_first \
					else "%d of the town's top three suspects are evil" % view.top3_evil
			elif not view.evil_in_top_half:
				lean = GOOD
				rec["why"] = "no evil in the top half of the town's suspicion"
			else:
				lean = NEUTRAL
				rec["why"] = "the town's suspicion is mixed"
	rec["lean"] = lean
	reads.append(rec)
	w.dlog.add("storyteller_read", "world", "", rec, str(rec.get("why", "")))


## The town's view: living good NPCs' suspicion of each living soul, averaged, highest first.
## A hanged evil counts as one of the top three (Michael, Nov 29). Reads only; draws nothing.
static func town_view(w) -> Dictionary:
	var goods: Array = w.npcs.filter(func(n): return n.alive and not n.is_evil())
	var living: Array = w.npcs.filter(func(n): return n.alive)
	var scored: Array = []
	for c in living:
		var tot: float = 0.0
		var cnt: int = 0
		for g in goods:
			if g == c:
				continue
			tot += Mind.susp(g, c.id)
			cnt += 1
		scored.append([c.id, tot / maxf(1.0, float(cnt))])
	scored.sort_custom(func(a, b): return a[1] > b[1] if a[1] != b[1] else a[0] < b[0])
	var hanged_evil: Array = []
	for ex in w.executions:
		var hid: String = str(ex.get("id", ""))
		if w.by_id.has(hid) and w.by_id[hid].is_evil() and not hid in hanged_evil:
			hanged_evil.append(hid)
	var ranking: Array = hanged_evil + scored.map(func(s): return s[0])
	var top3: Array = ranking.slice(0, 3)
	var top3_evil: int = top3.filter(func(id): return w.by_id[id].is_evil()).size()
	var dm = w.demon()
	var demon_first: bool = not scored.is_empty() and dm != null and scored[0][0] == dm.id
	var half: int = int(ceil(living.size() / 2.0))
	var top_half: Array = hanged_evil + scored.slice(0, half).map(func(s): return s[0])
	var evil_in_top_half: bool = top_half.any(func(id): return w.by_id[id].is_evil())
	return {"top3": top3, "top3_evil": top3_evil, "demon_first": demon_first,
		"evil_in_top_half": evil_in_top_half,
		"scores": scored.slice(0, 5).map(func(s): return [s[0], snappedf(s[1], 0.001)])}


# ---------------------------------------------------------------- choices

## Which way this choice goes: EVIL, GOOD or "" (drawn evenly). `setup` marks a choice made
## while dealing out first-night information, which leans less often (Michael, Dec 6).
func _favour(setup: bool, evil_ability: bool = false) -> String:
	if lean == NEUTRAL:
		return ""
	# An evil ability never turns against evil: under a good lean it's drawn evenly.
	if evil_ability and lean == GOOD:
		return ""
	var share: float = 1.0
	if mode == "auto":
		share = Tuning.Storyteller.SETUP_LEAN_SHARE if setup else Tuning.Storyteller.LEAN_SHARE
	return lean if rng.randf() < share else ""


## Which way the last choice went: EVIL, GOOD or "" (drawn evenly).
var last_favour: String = ""

func _count(kind: String, favour: String) -> void:
	last_favour = favour
	if not choices.has(kind):
		choices[kind] = {"made": 0, "favoured_evil": 0, "favoured_good": 0, "even": 0}
	choices[kind].made += 1
	match favour:
		EVIL: choices[kind].favoured_evil += 1
		GOOD: choices[kind].favoured_good += 1
		_: choices[kind].even += 1


## Pick one of `options`. `score` maps an option to how much it helps evil (positive) or good
## (negative); 0 is neutral. Leaning evil takes the highest score, leaning good the lowest, ties
## drawn from the Storyteller's stream. With the Storyteller off this is exactly `w.pick`.
## `ctx` goes into the log: who it's for (`for`) and anything the reveal would want.
## `evil_ability`: the choice is an evil ability's (a mistaken reading); see the header.
## `weight`: an option's weight in the draw among the pool, whatever the lean (default: even).
## Used where Michael wants an option rarer by design (the Archivist's Revenant).
## `good_weight`: leaning good, a weighted draw among all the options instead of the lowest score,
## so the good lean isn't predictable (the Red Herring; Michael, Dec 22).
func choose(w, kind: String, options: Array, score: Callable = Callable(), ctx: Dictionary = {}, setup: bool = false, evil_ability: bool = false, weight: Callable = Callable(), good_weight: Callable = Callable()):
	if options.is_empty():
		return null
	if mode == "off":
		return w.pick(options)
	var favour: String = _favour(setup, evil_ability) if score.is_valid() else ""
	var pool: Array = options
	if favour == GOOD and good_weight.is_valid():
		weight = good_weight
	elif favour != "":
		var scores: Array = options.map(func(o): return float(score.call(o)))
		var best: float = scores.max() if favour == EVIL else scores.min()
		pool = []
		for i in options.size():
			if scores[i] == best:
				pool.append(options[i])
		if pool.size() == options.size():
			favour = ""  # every option scores alike: nothing to lean on
	var picked = _weighted(pool, weight) if weight.is_valid() else pool[rng.randi_range(0, pool.size() - 1)]
	_count(kind, favour)
	_log_choice(w, kind, favour, options.size(), picked, ctx)
	return picked


## `options` with the `rare` ones mostly left out: each is kept PROVES_ITSELF_WEIGHT of the time.
## Done before a choice is scored, so it holds whatever the lean: leaning evil takes the best
## score outright, and a draw's `weight` would never be asked (playtest 73881, note 3: the
## Clerk's "Martyr", chosen leaning evil). When fewer than `at_least` would be left, only the
## shortfall comes back, from the held-back rare options, after the kept ones: a caller that takes
## the first few (the Chronicler's ranked trio) still reaches a rare one last (Argon on #908: a
## whole revert named the Martyr every time in a seven-soul town).
## Draws only when a rare option is there. Off: the options as they are.
func hold_back(options: Array, rare: Callable, at_least: int = 1) -> Array:
	if mode == "off" or not options.any(rare):
		return options
	var kept: Array = []
	var held: Array = []
	for o in options:
		if not rare.call(o) or rng.randf() < Tuning.Storyteller.PROVES_ITSELF_WEIGHT:
			kept.append(o)
		else:
			held.append(o)
	var short: int = at_least - kept.size()
	if short > 0:
		kept.append_array(held.slice(0, short))
	return kept


## Whether `role`'s holder can prove itself before the town (RoleDef.proves_itself).
static func role_proves_itself(role: String) -> bool:
	var rd = load("res://sim/content.gd").role_def(role)
	return rd != null and rd.proves_itself


## The same for a person: what they are, not what they claim.
static func soul_proves_itself(m) -> bool:
	return role_proves_itself(str(m.role))


## A choice only the evil lean steers (batch 5: the Burdens' placement; Michael, Dec 7: "the
## good lean stays neutral for now"). Leaning evil (at the lean's share, the setup share for a
## setup choice), the best-scoring of `options`, ties drawn from the Storyteller's stream;
## otherwise `default`, drawn the old way by the caller, so a neutral or good lean, or the
## Storyteller off, changes nothing.
func evil_pick(w, kind: String, options: Array, score: Callable, default, ctx: Dictionary = {}, setup: bool = false):
	if mode == "off" or options.is_empty():
		return default
	# Every option alike (a Burden with no rule, a town all on one footing): nothing to lean on,
	# and no draw, so the Storyteller's stream runs on as before.
	var scores: Array = options.map(func(o): return float(score.call(o)))
	var best: float = scores.max()
	var pool: Array = []
	for i in options.size():
		if scores[i] == best:
			pool.append(options[i])
	if pool.size() == options.size():
		return default
	var favour: String = _favour(setup)
	var picked = default
	if favour == EVIL:
		picked = pool[rng.randi_range(0, pool.size() - 1)]
	else:
		favour = ""
	_count(kind, favour)
	_log_choice(w, kind, favour, options.size(), picked, ctx)
	return picked


## Whether a choice only the evil lean steers, drawn by the caller on its own stream, leans evil
## today (Michael, Dec 8: the Town Hall). Leaning evil at the lean's share (always on the evil
## setting); a neutral or good lean, or the Storyteller off, never. Counted and logged like any
## other choice.
func leans_evil(w, kind: String, ctx: Dictionary = {}) -> bool:
	if mode == "off":
		return false
	var yes: bool = _favour(false) == EVIL
	_count(kind, EVIL if yes else "")
	_log_choice(w, kind, EVIL if yes else "", 2, yes, ctx)
	return yes


func _weighted(pool: Array, weight: Callable):
	var ws: Array = pool.map(func(o): return maxf(0.0, float(weight.call(o))))
	var total: float = 0.0
	for x in ws:
		total += x
	if total <= 0.0:
		return pool[rng.randi_range(0, pool.size() - 1)]
	var r: float = rng.randf() * total
	for i in pool.size():
		r -= ws[i]
		if r < 0.0:
			return pool[i]
	return pool[-1]


## A yes-or-no choice with a set chance (a Marked soul registering, a broken gift's answer).
## `p` is the neutral rate: matched to the judge's where the judge has one (Michael, Dec 6).
## `evil_if_true`: whether a true result helps evil.
## - Given `p_evil` / `p_good` (>= 0), the lean sets the rate directly: leaning evil draws at
##   `p_evil`, leaning good at `p_good`, neutral at `p` (Michael, Dec 6: "an evil lean pushes
##   above" the judge's rate). No share on top.
## - Without them, a leaned choice comes out the lean's way (at the lean's share), otherwise
##   drawn at `p`.
## With the Storyteller off this is `w.chance(p)`: the neutral rate on the world's own stream.
func choose_chance(w, kind: String, p: float, evil_if_true: bool, ctx: Dictionary = {}, setup: bool = false,
		evil_ability: bool = false, p_evil: float = -1.0, p_good: float = -1.0) -> bool:
	if mode == "off":
		return w.chance(p)
	var result: bool
	var favour: String = ""
	if p_evil >= 0.0 or p_good >= 0.0:
		var rate: float = p
		if lean == EVIL and p_evil >= 0.0:
			rate = p_evil
		elif lean == GOOD and p_good >= 0.0 and not evil_ability:
			rate = p_good
		if rate != p:
			favour = lean
		result = rng.randf() < rate
	else:
		favour = _favour(setup, evil_ability)
		if favour == EVIL:
			result = evil_if_true
		elif favour == GOOD:
			result = not evil_if_true
		else:
			result = rng.randf() < p
	_count(kind, favour)
	_log_choice(w, kind, favour, 2, result, ctx)
	return result


## Whether a Marked soul registers for a reader's check: as the Demon to a Seer, as evil to a
## Gravedigger or Coroner. Neutral draws at the judge's rate (Setup.MARKED_CHECK_CHANCE);
## leaning evil at MARKED_CHECK_EVIL, leaning good at MARKED_CHECK_GOOD. Marked is a Burden on
## a good soul, not an evil ability, so a good lean may lower it. The role keeps it for the
## reveal (note_reading "marked") once its final reading actually uses it (Codex on #799).
## `off_rate`: the reader's own rate from before Phase 2, drawn when the Storyteller is off
## (tests, tutorials, sweeps: "each choice is the world's own draw, as before Phase 2"). Without
## one, off draws at the judge's rate. (Bailiff, Dec 7: since #799 an off Storyteller drew the
## Gravedigger's and Coroner's Marked charge at 65%, not their 30%.)
## The judge keeps the neutral rate for every reader, though a first-night reading usually falls
## under a lean, where a Marked soul registers more often (or less, for a Friendly Storyteller):
## left as it is on purpose (Michael, Dec 22).
func marked_check(w, reader, subject, _as_what: String, off_rate: float = -1.0) -> bool:
	if mode == "off" and off_rate >= 0.0:
		return w.chance(off_rate)
	return choose_chance(w, "marked_" + str(reader.role), Tuning.Setup.MARKED_CHECK_CHANCE, true,
		{"for": reader.id, "subject": subject.id}, false, false,
		Tuning.Storyteller.MARKED_CHECK_EVIL, Tuning.Storyteller.MARKED_CHECK_GOOD)


## A mistaken reading's content (poison, Delusion: an evil ability). `plausible` options feed a
## world evil could be building (a plausible Minion, a real evil's bluff); `arbitrary` ones are
## wrong but not wildly so. Leaning evil (at the lean's share) takes a plausible one; otherwise
## it's plausible about MISTAKEN_PLAUSIBLE_SHARE of the time and arbitrary the rest (Michael,
## Dec 6: a neutral lean "doesn't rule out a plausible result"). Never the gift working: callers
## pass only wrong answers. Off: the world's own pick among all of them.
func choose_mistaken(w, kind: String, plausible: Array, arbitrary: Array, ctx: Dictionary = {}):
	var all: Array = plausible + arbitrary
	if all.is_empty():
		return null
	if mode == "off":
		return w.pick(all)
	var favour: String = _favour(false, true)
	var pool: Array
	if favour == EVIL and not plausible.is_empty():
		pool = plausible
	else:
		favour = ""
		var want_plausible: bool = rng.randf() < Tuning.Storyteller.MISTAKEN_PLAUSIBLE_SHARE
		pool = plausible if (want_plausible and not plausible.is_empty()) or arbitrary.is_empty() else arbitrary
	var picked = pool[rng.randi_range(0, pool.size() - 1)]
	_count(kind, favour)
	var c: Dictionary = ctx.duplicate(true)
	c["plausible"] = pool == plausible
	_log_choice(w, kind, favour, all.size(), picked, c)
	return picked


## Whether `subject` reads as evil to `reader` (batch 3, the counting gifts): evil reads evil; a
## Marked soul registers by `marked_check`, at the per-lean rate, or MARKED_EVIL_CHANCE with the
## Storyteller off (the world's own earlier rate).
func registers_evil(w, reader, subject) -> bool:
	if subject.is_evil():
		return true
	return subject.secret_mod == "marked" and marked_check(w, reader, subject, "evil", Tuning.Setup.MARKED_EVIL_CHANCE)


## A broken count of evil among `size` people whose true count is `truth` (batch 3, the Dowser
## and the other counting gifts). Never the truth. Plausible counts are a bluffing Dowser's
## (Michael, Dec 7): one off the truth, and in a crowd of four or more only one over (it doesn't
## try hard to hide a real evil in a big crowd). Arbitrary ones are the other counts up to the
## town's evil (`cap`); beyond it only if nothing else is left. Off: `off_pick` (the reader's own
## earlier draw), so the world's stream is as before.
##
## `at_least` (A1; Michael, Dec 12): no count below it, so a broken Dowser with evil's Demon frame
## in the group never reads 0 and clears it, at any group size. Truth + 1 (2, when the truth is 1)
## stays among the plausible counts where the group and the town's evil allow it; with no broken
## count left at or above it, the true count (Michael's fallback), so the frame isn't cleared.
func mistaken_count(w, kind: String, reader, truth: int, size: int, cap: int, off_pick: Callable, at_least: int = 0):
	if mode == "off":
		return off_pick.call()
	var plausible: Array = []
	if truth + 1 <= mini(size, cap):
		plausible.append(truth + 1)
	if truth > 0 and (size <= 3 or plausible.is_empty()):
		plausible.append(truth - 1)
	var arbitrary: Array = []
	var wild: Array = []
	for c in range(0, size + 1):
		if c == truth or c in plausible:
			continue
		if c > cap:
			wild.append(c)
		else:
			arbitrary.append(c)
	if plausible.is_empty() and arbitrary.is_empty():
		arbitrary = wild
	if at_least > 0:
		var p2: Array = plausible.filter(func(c): return c >= at_least)
		var a2: Array = arbitrary.filter(func(c): return c >= at_least)
		if p2.is_empty() and a2.is_empty():
			# Nothing broken left at or above it (the Demon alone in a crowd with its frame, the
			# town's evil at 1): Michael's fallback, the true count, or 2 (Dec 12; Codex on #953).
			return truth if truth >= at_least else mini(2, size)
		plausible = p2
		arbitrary = a2
	return choose_mistaken(w, kind, plausible, arbitrary, {"for": reader.id, "truth": truth})


## A broken yes-or-no (batch 3: the Surveyor, Magistrate and Registrar; Michael, Dec 7: "the
## Seer's wrong three times in four"). Under neutral, wrong at SEER_BROKEN_WRONG; leaning evil,
## `evil_answer` when the gift gives one (it may be the truth: Michael's rule), else wrong at the
## same rate; never leaning good (an evil ability). Returns the answer heard, and keeps a wrong
## one for the reveal. Callers keep their own draw with the Storyteller off.
## `record`: false when the caller may still change the answer and keeps the note itself (the
## Registrar's Demon-frame guard; Codex on #987).
func broken_yes_no(w, kind: String, reader, truth: bool, evil_answer, subjects: Array, ctx: Dictionary = {}, record: bool = true) -> bool:
	var p_evil: float = Tuning.Storyteller.SEER_BROKEN_WRONG  # no answer of its own: as under neutral
	if evil_answer != null:
		p_evil = 1.0 if bool(evil_answer) != truth else 0.0
	var c: Dictionary = ctx.duplicate()
	c["for"] = reader.id
	var wrong: bool = choose_chance(w, kind, Tuning.Storyteller.SEER_BROKEN_WRONG, true, c, false, true, p_evil)
	var heard: bool = (not truth) if wrong else truth
	if wrong and record:
		note_reading(w, broken_cause(reader), reader, subjects, heard, truth)
	return heard


## The town's living, most suspected first (town_view's ranking: the mean suspicion of the living
## good). Batch 3's evil-lean rules read it: "highly suspected" is the town's top three, "trusted"
## its less suspected half (no new constants).
static func town_rank(w) -> Array:
	var goods: Array = w.npcs.filter(func(n): return n.alive and not n.is_evil())
	var scored: Array = []
	for c in w.npcs.filter(func(n): return n.alive):
		var tot: float = 0.0
		var cnt: int = 0
		for g in goods:
			if g != c:
				tot += Mind.susp(g, c.id)
				cnt += 1
		scored.append([c.id, tot / maxf(1.0, float(cnt))])
	scored.sort_custom(func(a, b): return a[1] > b[1] if a[1] != b[1] else a[0] < b[0])
	return scored.map(func(s): return s[0])


static func is_trusted(rank: Array, id: String) -> bool:
	var i: int = rank.find(id)
	return i >= 0 and i >= int(ceil(rank.size() / 2.0))


static func is_suspected(rank: Array, id: String) -> bool:
	var i: int = rank.find(id)
	return i >= 0 and i < 3


## Why a reader's gift is broken tonight, for the reveal: "poisoned" or "delusional".
static func broken_cause(n) -> String:
	return "delusional" if n.secret_mod == "delusional" and not n.poisoned else "poisoned"


## Keep a reading gone wrong for the reveal (`kind`: poisoned, delusional, marked, red_herring).
## Only while the Storyteller is active, like every other drama note.
func note_reading(w, kind: String, reader, subjects: Array, reported, truth) -> void:
	if not is_active():
		return
	note(w, kind, {"reader": reader.id, "role": str(reader.role), "subjects": subjects,
		"reported": reported, "truth": truth})


func _log_choice(w, kind: String, favour: String, n_options: int, picked, ctx: Dictionary) -> void:
	var data: Dictionary = ctx.duplicate(true)
	# A person is logged by id: an object would print differently in every run (Codex on #799's
	# CI, test_connections_cache).
	if picked is Object and "id" in picked:
		picked = picked.id
	data.merge({"kind": kind, "lean": lean, "favour": favour, "options": n_options, "picked": picked}, true)
	var who: String = str(ctx.get("for", ""))
	var why: String = ("the Storyteller, leaning %s, chose for %s" % [favour, favour]) if favour != "" \
		else "the Storyteller chose evenly (leaning %s)" % lean
	w.dlog.add("storyteller_choice", "world", who, data, why)
	if favour != "":
		note(w, "choice", data)


# ---------------------------------------------------------------- the drama tracker

## Keep a moment for the reveal. `kind` says what happened: "choice" (a leaned choice), or a
## reading gone wrong ("poisoned", "delusional", "marked", "red_herring"). `data` carries who
## read (`reader`), about whom (`subjects`), what they learned (`reported`), what was true
## (`truth`) and the reading's role (`role`), so a line like "On day 2, the Seer saw Bart as
## the Demon... but he was Marked" can be written from it (Herald; the wording is Michael's).
func note(w, kind: String, data: Dictionary) -> void:
	var rec: Dictionary = data.duplicate(true)
	rec.merge({"day": int(w.day), "phase": str(w.phase), "kind": kind, "lean": lean}, true)
	drama.append(rec)
	w.dlog.add("storyteller_drama", str(data.get("reader", "world")), "", rec, "kept for the reveal: %s" % kind)


## The setup choices this deal gives the Storyteller: [{role, holder, choice}], one per good
## holder of a role in SETUP_CHOICES (and SETUP_MARKED_CHOICES when a Marked soul is dealt).
static func setup_choices(w) -> Array:
	var marked: bool = w.npcs.any(func(n): return n.secret_mod == "marked")
	var out: Array = []
	for n in w.npcs:
		if n.is_evil():
			continue
		var role: String = str(n.role)
		if SETUP_CHOICES.has(role):
			out.append({"role": role, "holder": n.id, "choice": SETUP_CHOICES[role]})
		elif marked and SETUP_MARKED_CHOICES.has(role):
			out.append({"role": role, "holder": n.id, "choice": SETUP_MARKED_CHOICES[role]})
	return out


## A summary for sweep records: nights by lean, and choices by kind.
func summary() -> Dictionary:
	var by_lean: Dictionary = {EVIL: 0, GOOD: 0, NEUTRAL: 0}
	for r in reads:
		by_lean[r.lean] = int(by_lean.get(r.lean, 0)) + 1
	return {"mode": mode, "nights_by_lean": by_lean, "leans": reads.map(func(r): return r.lean),
		"choices": choices.duplicate(true), "drama": drama.size()}
