## Home refusals (Michael, Dec 4): an NPC who stayed home now and then declines to say where it
## was, on a privacy roll that's the same for good and evil, so a refusal from home is never a
## tell; it keeps to its first answer for the night; and nobody without privacy refuses.
##   godot --headless --path . --script res://tools/test_home_refusals.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Answers = preload("res://sim/mind_answers.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL ", label)

func _init() -> void:
	var g := Game.new()
	g.detailed_logging = false
	g.new_case(FixtureSeeds.SEEDS_FROM, 10)
	var w = g.w
	w.day = 2
	var nd: int = 1
	var good = w.living_good()[0]
	var evil = w.evil_team()[0]
	for n in [good, evil]:
		n.history[w.time_key(nd, C.NIGHT)] = "home:" + n.home_block
	# The same privacy gives the same rate, good or evil.
	var rate: Callable = func(n, privacy: float) -> float:
		n.traits["privacy"] = privacy
		var hits: int = 0
		for i in 600:
			n.dialogue_memory["night_accounts"] = {}
			if Answers._home_refuses(w, n, nd):
				hits += 1
		return float(hits) / 600.0
	var want: float = Tuning.Dialogue.HOME_REFUSAL_CHANCE * 2.0
	var g_hi: float = rate.call(good, 1.0)
	var e_hi: float = rate.call(evil, 1.0)
	check(absf(g_hi - want) < 0.05 and absf(e_hi - want) < 0.05, "at full privacy, good and evil at home refuse about %.0f%% of the time (good %.3f, evil %.3f)" % [want * 100.0, g_hi, e_hi])
	check(rate.call(good, 0.0) == 0.0 and rate.call(evil, 0.0) == 0.0, "with no privacy, nobody at home refuses")
	# It keeps to its first answer for the night.
	good.traits["privacy"] = 1.0
	good.dialogue_memory["night_accounts"] = {str(nd): {"kind": "alibi", "home": true}}
	var flips: int = 0
	for i in 200:
		if Answers._home_refuses(w, good, nd):
			flips += 1
	check(flips == 0, "having said it was home, it never refuses that night later")
	good.dialogue_memory["night_accounts"] = {str(nd): {"kind": "refusal"}}
	check(Answers._home_refuses(w, good, nd), "having refused, it refuses again")
	# Through answer_night: a refusal fact, recorded as the night's account; no lie logged.
	good.dialogue_memory["night_accounts"] = {}
	var got_refusal: bool = false
	for i in 300:
		good.dialogue_memory["night_accounts"] = {}
		var r: Dictionary = Answers.answer_night(w, good, nd)
		if r.facts.any(func(f): return f.get("kind", "") == "refusal"):
			got_refusal = true
			check(str(good.dialogue_memory["night_accounts"][str(nd)].get("kind", "")) == "refusal", "the refusal is the night's account")
			break
	check(got_refusal, "a private soul at home sometimes answers with a refusal")
	# Codex on #746: an evil NPC at home with a disclosed night-duty bluff (a Confessor) rolls the
	# same refusal before telling its duty story, so it refuses as often as a good NPC at home.
	evil.claimed_role = "confessor"
	evil.claim_public = true
	evil.traits["privacy"] = 1.0
	var e_ref: int = 0
	var e_duty: int = 0
	for i in 600:
		evil.dialogue_memory["night_accounts"] = {}
		var r2: Dictionary = Answers.answer_night(w, evil, nd)
		if r2.facts.any(func(f): return f.get("kind", "") == "refusal"):
			e_ref += 1
		else:
			e_duty += 1
	check(absf(float(e_ref) / 600.0 - want) < 0.05 and e_duty > 0, "an evil Confessor bluffer at home refuses at the same rate, else tells its duty (%d of 600 refused)" % e_ref)
	# After refusing, nobody adds that they saw no one, at home or out, good or evil (playtest 70821: "Empty streets, didn't see a soul" from the Demon).
	# Placed: that they refused about that night before, that evil was out, and that nobody saw anyone.
	for n in [good, evil]:
		n.beliefs = []
		n.claimed_role = ""
		n.dialogue_memory["night_accounts"] = {str(nd): {"kind": "refusal"}}
		if n.is_evil():
			n.history[w.time_key(nd, C.NIGHT)] = "night:" + n.home_block
		var said: Dictionary = Answers.answer_night(w, n, nd)
		var nobody: String = load("res://sim/dialogue.gd").voice_line(n.id, "night_saw_nobody", "I saw nobody.")
		check(said.facts.any(func(f): return f.get("kind", "") == "refusal") and not said.lines.any(func(l): return nobody in str(l.get("text", ""))), "%s refuses, and doesn't add that it saw nobody" % ("evil" if n.is_evil() else "a good person at home"))
	print("Home refusals: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
