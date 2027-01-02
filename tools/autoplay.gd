## Headless test harness: a simple bot plays cases through the same command interface
## a human uses, then reports results and writes dev logs.
##
##   godot --headless --path . --script res://tools/autoplay.gd -- [--seed N] [--games G]
##         [--npcs 7] [--log-dir DIR] [--transcript] [--echo-log] [--passive] [--results FILE] [--no-trace]
##         [--insight 1.0] [--dynamic] [--results-jsonl FILE] [--sha SHA]
##         [--no-crosscheck] [--no-declare]
##
## The connections belief model (workshop/connections.gd) is the only one since purge phase
## 3 (Nov 18). --connections is accepted and ignored; --legacy-model stops with a note (the
## earlier model is on the branch archive/legacy-belief-final).
##
## Phase 5 (belief-model plan): the bot seeds cases with cross-check pairs (Analyst
## build_case) and declares the demon type on two-kind scripts (_declaration_command).
## --no-crosscheck and --no-declare give the earlier bot, for paired sweep cells.
##
## --force-town ID[,ID] deals those town gifts, adding them to the script (an experimental one: --force-town diviner).
## --force-demon ID deals that demon type (the Demon stays on the script too, so the
## solver weighs both): e.g. --force-demon daykiller for the Hexer. --only-demon leaves it alone on the script.
## --storyteller MODE sets the Storyteller's hand during play (sim/storyteller.gd): auto (play's
## default: it reads the town), off (no Storyteller), neutral (choices drawn evenly from its own
## stream), evil or good (lean that way on every night and choice). Michael's three-way test
## (Nov 29) plus the neutral arm. A mode other than auto is part of the sweep cell's name.
## --good-lies plays with "Good townsfolk may lie" on, the gifts with readings included (sim/safety_lie.gd). It's part of the cell's name.
## Balance sweep (docs/balance_sweep.md): --dynamic deals each case from
## ScriptBuilder.dynamic seeded by the case seed, so a game is reproducible from its seed.
## --starter deals the starter script (ScriptDef.starter_script), which is for 7 people only.
## --experimental town,minions,demons lets those sides draw experimental roles, as the New Case screen's "Allow Experimental?" does.
## --results-jsonl appends one flat `sweep_v1` record per finished game (tools/sweep_record.gd)
## and flushes after each, so a killed run keeps what it finished. --sha tags the records.
## Both read finished state only: no world RNG draws, no decisions changed.
## --probe res://tools/probes/x.gd[,...] runs read-only probes around each command (the agency
## review's instrumentation, Michael, Dec 14; tools/probes/probe_out.gd), writing JSONL rows to
## --probe-out (default res://logs/probe). Probes never change the game.
##
## --passive: a control player who does nothing (waits every phase, declines approaches,
## never nominates, votes no, sleeps). The town's win rate on its own: the floor.
## Otherwise the bot is the analyst (tools/analyst.gd): a neutral test juror reads the
## player's board through the shared model and gives everyone a posterior chance of being
## evil; the bot ranks, nominates, votes and builds Workshop cases from it. That is the
## ceiling, a near-ideal reader. --insight < 1.0 makes it miss that share of cards.
##
## --transcript prints everything the player would see. Logs go to <log-dir>/case_<seed>.*
## --no-trace skips detailed state sidecars; ordinary developer logs and metrics remain.
##
## The M4 policy (meeting plan slice M4; default): the bot presses the nominee at the
## podium, nominates less (and not below the one on the block), keeps vigils on the block of
## the people it suspects most (a vigil sees residents leaving home), lets exclusion cards (empty vigils, complete vigil lists) into its
## cases against claimed walkers, and names the Demon from P(Demon), not P(evil).
## --pre-m4 restores the earlier policy, for A/Bs.
##
## Silent-bot cells (belief-model direction, Phase 0): which of the bot's actions carry its
## edge? Both keep the default bot otherwise.
## --no-present: the bot still files cases, so its nominations rest on them (M2a), but never
##   presents one: no case at the meeting, no 'convince', no 'tell'. Asking someone about a
##   trace ('present <trace>' while talking) stays: it gathers information, not a case.
## --present-and-vote: the bot presents and votes as usual but keeps no vigils, wards or
##   scene searches (and offers or accepts no protection it would then have to keep).
##
## Suspicion scale: at the end of each day (entering night, or the game's end) every
## living good NPC's suspicion is summarised against the truth: their top suspicion,
## the Demon's and minions' suspicion and rank, their good-nomination threshold, and
## every vote's score against its need. Printed per day; stored per case in --results
## ("suspicion_days", "votes"). Reads state only: no RNG draws, no decisions changed.
## The bot only uses information a player could see, except that it knows which idle NPCs
## are at which exact location within a block (to keep it from wasting moves).
extends SceneTree

const GamePresentation = preload("res://game/game_presentation.gd")
const GameDayNight = preload("res://game/game_day_night.gd")
const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Mind = preload("res://sim/mind.gd")
const Stock = preload("res://sim/taking_stock.gd")
const Metrics = preload("res://game/case_metrics.gd")
const BotWorkshop = preload("res://tools/autoplay_workshop.gd")
const Analyst = preload("res://tools/analyst.gd")
const MindPodium = preload("res://sim/mind_podium.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const ScriptBuilder = preload("res://sim/script_builder.gd")
const Declaration = preload("res://game/demon_declaration.gd")
const SweepRecord = preload("res://tools/sweep_record.gd")
const SweepTaps = preload("res://tools/sweep_taps.gd")
const ValueTally = preload("res://sim/value_tally.gd")
const Storyteller = preload("res://sim/storyteller.gd")
const SafetyLie = preload("res://sim/safety_lie.gd")
const VoteShape = preload("res://tools/vote_shape.gd")
const EvidenceStats = preload("res://tools/evidence_stats.gd")
const ProbeOut = preload("res://tools/probes/probe_out.gd")

## Analyst decision thresholds on the juror's posterior P(evil) (bot policy, not game tuning).
const TELL_P = 0.55
const NOMINATE_P = 0.6
const ACCUSE_P = 0.6
const VOTE_P = 0.5
const DEFEND_P = 0.12
const CLEMENCY_P = 0.06
const CASE_P = 0.4
# M4 (meeting plan slice M4; --pre-m4 restores the old values and rules).
const M4_NOMINATE_P = 0.7      # half the bot's wrongful hangs were its own nominations
## Phase 5 demon-type declaration: declare once the board favours one kind by this Bayes
## factor (Analyst.demon_type_odds); change a declaration (it costs credibility) only at this.
const DECLARE_BF = 3.0
const DECLARE_CHANGE_BF = 10.0
const M4_BLOCK_MARGIN = 0.1    # don't nominate unless they're this far above the one on the block
const PRESS_INTEREST_P = 0.35  # press a nominee it suspects at least this much (always its own)
const DEMON_CANDIDATES = 3     # the Demon guess weighs P(Demon) for the top few by P(evil)

const NEW_ACTIONS = ["offer_ward", "offer_vigil", "ask_person", "answer_confidence", "answer_protection", "apologise", "request_check", "request_guard", "request_watch", "keep_ward", "keep_vigil"]
var talk_policy_used = {}
var new_talk_counts = {}
var g
var transcript = false
var passive = false
var no_present = false       # --no-present (Phase 0 silent-bot cell)
var present_and_vote = false # --present-and-vote (Phase 0 silent-bot cell)
var _no_present_filed_day: int = -1
var trace_enabled = false
var probe_specs: String = ""  # --probe a.gd,b.gd: read-only agency probes (tools/probes/probe_out.gd)
var probe_dir: String = ""    # --probe-out DIR (default res://logs/probe)
var no_workshop_cases = false
var no_hub = false
var talked = {}
var linked_pairs = {}
var blocked_cmds = {}
var probed_traces = {}
var filed_workshop_sigs = {}
var last_workshop_case_by_target = {}
var workshop_cases_filed: int = 0
var hub_cases_filed: int = 0
var cross_cases_filed: int = 0   # Phase 5: cases seeded by a cross-check pair
var declarations: Array = []     # Phase 5: [day, kind, right?] per declaration
var no_crosscheck = false        # --no-crosscheck: the pre-Phase-5 case builder
var no_declare = false           # --no-declare: never declare the demon type
var _declare_tried_day: int = -1
var rng = RandomNumberGenerator.new()
var insight: float = 1.0
var analyst = {}
var _belief_key = ""
var _belief_cache = {}
var dynamic_scripts = false
var starter = false
var experimental: Array = []   # --experimental SIDE[,SIDE]: with --dynamic, sides that may draw experimental roles
var force_town: Array = []     # --force-town ID[,ID]: deal these town gifts, adding them to the script
var only_demon = false          # --only-demon: the forced demon type is the only one on the script
var force_minion = ""         # --force-minion ID: deal this minion, adding it to the script
var storyteller_mode = ""     # --storyteller MODE (sim/storyteller.gd); "" = play's default
var good_lies: bool = false   # --good-lies: "Good townsfolk may lie", as built in full (Michael's off-and-on test, Jan 1)
var force_demon = ""          # --force-demon ID: deal this demon type, with the Demon also on the script (demon types step 3)
var m4 = true
var _demon_key = ""
var _demon_guess = ""
var last_commands: int = 0
var sweep_taps: bool = false  # --results-jsonl: the read-only belief-model taps (tools/sweep_taps.gd)
var last_guard: int = 0
## The Marked watch (tools/sweep_record.gd): the good town's mean evil chance for each person,
## sampled at each dawn and after each meeting. Reads only.
var mw_samples: Array = []
var _mw_last_key: String = ""
var ev_stats: Dictionary = {}

func _init() -> void:
	var args = _parse(OS.get_cmdline_user_args())
	var first: int = int(args.get("seed", "1"))
	var games: int = int(args.get("games", "1"))
	# Only the town sizes with a defined setup make real games (others silently play with
	# no working evil team: no kills, nothing to find).
	if not C.SETUPS.has(int(args.get("npcs", "7"))):
		push_error("--npcs must be one of %s (got %s)" % [str(C.SETUPS.keys()), args.get("npcs", "7")])
		quit(2)
		return
	transcript = args.has("transcript")
	insight = float(args.get("insight", "1.0"))
	passive = args.has("passive")
	trace_enabled = args.has("trace") and not args.has("no-trace")
	dynamic_scripts = args.has("dynamic")
	experimental = Array(str(args.get("experimental", "")).split(",", false))
	starter = args.has("starter")
	if starter and (dynamic_scripts or not int(args.get("npcs", "7")) in ScriptDef.STARTER_SIZES):
		push_error("--starter is a script of its own, for %s people" % [ScriptDef.STARTER_SIZES])
		quit(2)
		return
	if not experimental.is_empty() and (not dynamic_scripts or not experimental.all(func(side): return side in ["town", "minions", "demons"])):
		push_error("--experimental needs --dynamic, and sides from town, minions and demons (got %s)" % args.get("experimental", ""))
		quit(2)
		return
	force_demon = str(args.get("force-demon", ""))
	force_minion = str(args.get("force-minion", ""))
	only_demon = args.has("only-demon")
	if only_demon and force_demon == "":
		push_error("--only-demon needs --force-demon")
		quit(2)
		return
	force_town = Array(str(args.get("force-town", "")).split(",", false))
	storyteller_mode = str(args.get("storyteller", ""))
	if storyteller_mode != "" and not storyteller_mode in Storyteller.MODES:
		push_error("--storyteller must be one of %s (got %s)" % [str(Storyteller.MODES), storyteller_mode])
		quit(2)
		return
	Storyteller.mode_override = storyteller_mode
	good_lies = args.has("good-lies")
	if good_lies:
		SafetyLie.with_readings = true  # the gifts with readings too, whatever play's default is
	m4 = not args.has("pre-m4")
	no_present = args.has("no-present")
	present_and_vote = args.has("present-and-vote")
	no_crosscheck = args.has("no-crosscheck")
	no_declare = args.has("no-declare")
	if args.has("curate-deal") or args.has("no-curate-deal"):
		push_warning("autoplay: --curate-deal / --no-curate-deal are gone (Dec 6): every deal is the Storyteller's")
	if args.has("legacy-model"):
		push_error("autoplay: --legacy-model is gone (purge phase 3, Nov 18); the earlier belief model is on the branch archive/legacy-belief-final")
		quit(1)
		return
	var jsonl = null
	if args.has("results-jsonl"):
		var jpath = ProjectSettings.globalize_path(args["results-jsonl"])
		DirAccess.make_dir_recursive_absolute(jpath.get_base_dir())
		jsonl = FileAccess.open(jpath, FileAccess.READ_WRITE) if FileAccess.file_exists(jpath) else FileAccess.open(jpath, FileAccess.WRITE)
		if jsonl == null:
			push_error("Cannot open results-jsonl: " + jpath)
			quit(1)
			return
		jsonl.seek_end()
		sweep_taps = true
		ValueTally.on = true  # the source tracker for rapport, credibility and NPC trust (log-only)
	# Agency probes (tools/probes/probe_out.gd; Michael, Dec 14): read-only hooks around each command.
	if args.has("probe"):
		probe_specs = str(args["probe"])
		probe_dir = str(args.get("probe-out", ""))
	no_workshop_cases = args.has("no-workshop-cases")
	no_hub = args.has("no-hub")
	# The solver is C# only (Nov 4 cutover); --backend is accepted for old scripts and ignored.
	if args.has("backend") and str(args["backend"]).to_lower() != "csharp":
		push_warning("autoplay: --backend %s ignored; the solver is C# only." % args["backend"])
	var log_dir: String = ProjectSettings.globalize_path(args.get("log-dir", "res://logs"))
	var keys = ["days", "exec_evil", "exec_good", "kills", "lies", "nominations", "clemency", "reveals", "max_tier4", "pairs", "guards",
		"shares", "evil_shares", "approaches", "kill_on_threat", "deductions", "arguments", "matched_links", "links",
		"workshop_cases", "hub_cases", "cross_cases", "declarations", "declarations_right", "vigils", "vigils_seen", "vigils_demon"]
	keys.append_array(NEW_ACTIONS)
	keys.append_array(VoteShape.KEYS)
	var stats = {"good": 0, "evil": 0}
	var case_results: Array = []
	var scale_cases: Array = []
	for k in keys:
		stats[k] = 0
	for i in range(games):
		var seed_v = first + i
		print("SWEEP_BEGIN %d" % seed_v)
		var t0: int = Time.get_ticks_msec()
		var r = _play(seed_v, int(args.get("npcs", "7")), log_dir, args.has("echo-log"))
		if jsonl != null:
			var rec: Dictionary = SweepRecord.build(g, {"seed": seed_v, "mode": _mode_name(),
				"insight": insight, "sha": str(args.get("sha", "")), "dynamic": dynamic_scripts, "metrics": r["metrics"], "r": r,
				"commands": last_commands, "guard": last_guard, "marked_watch_samples": mw_samples, "evidence_stats": ev_stats, "stuck": r["metrics"].get("guard_exhausted", false),
				"wall_s": (Time.get_ticks_msec() - t0) / 1000.0})
			jsonl.store_line(JSON.stringify(rec))
			jsonl.flush()
		print("SWEEP_END %d" % seed_v)
		case_results.append(r["metrics"])
		scale_cases.append(r["metrics"])
		stats[r["winner"]] += 1
		for k in keys:
			stats[k] += r[k]
		print("case %d: %s wins on day %d | exec good=%d evil=%d | kills=%d | lies=%d | noms=%d | pairs=%d | unprepared=%d | %s" %
			[seed_v, r["winner"], r["days"], r["exec_good"], r["exec_evil"], r["kills"], r["lies"], r["nominations"], r["pairs"], r["metrics"].get("unprepared_refreshes", 0), r["reason"]])
	if games > 1:
		var gf = float(games)
		print("\n%sSUMMARY over %d cases: good %d / evil %d (%.0f%%), avg days %.1f, wrongful executions %.2f/case, evil executed %.2f/case," %
			["PASSIVE " if passive else "", games, stats["good"], stats["evil"], 100.0 * stats["good"] / gf, stats["days"] / gf, stats["exec_good"] / gf, stats["exec_evil"] / gf])
		print("  nominations %.1f/case, trait reveals %.1f/case, NPCs reaching tier 4 %.1f/case, NPC conversations %.1f/case, lies %.1f/case, stuck games %d" %
			[stats["nominations"] / gf, stats["reveals"] / gf, stats["max_tier4"] / gf, stats["pairs"] / gf, stats["lies"] / gf, stats["guards"]])
		print("  NPC shares %.1f/case, evil intel pools %.1f/case, approaches %.1f/case" %
			[stats["shares"] / gf, stats["evil_shares"] / gf, stats["approaches"] / gf])
		print("  links %.1f/case (%.1f matched), deductions %.1f/case (workshop %.1f, hub %.1f), NPC argument evaluations %.1f/case" %
			[stats["links"] / gf, stats["matched_links"] / gf, stats["deductions"] / gf, stats["workshop_cases"] / gf, stats["hub_cases"] / gf, stats["arguments"] / gf])
	print("  Phase 5: cross-check cases %d; demon-type declarations %d (%d right)" % [stats["cross_cases"], stats["declarations"], stats["declarations_right"]])
	print("  vigils: %d kept, %d saw someone, %d saw the Demon" % [stats["vigils"], stats["vigils_seen"], stats["vigils_demon"]])
	print("  vote shape: %d votes, unanimous but the nominee %d, only the nominator %d; evil nominations %d (carried %d, hanged %d), on good targets %d (carried %d, hanged %d)" %
		[stats["votes"], stats["votes_unanimous"], stats["votes_only_nominator"], stats["evil_nominations"], stats["evil_nominations_carried"], stats["evil_nominations_executed"],
		stats["evil_nominations_good_target"], stats["evil_nominations_good_target_carried"], stats["evil_nominations_good_target_executed"]])
	print("  New talk actions: " + ", ".join(PackedStringArray(NEW_ACTIONS.map(func(key): return "%s=%d" % [key, stats[key]]))))
	var summary = Metrics.aggregate(case_results)
	print("  identification: demon %d, minion %d, both %d; identified but lost %d; eligible recorded theories %d/%d" %
		[summary["demon_identified"], summary["minion_identified"], summary["both_identified"], summary["identified_but_lost"], summary["demon_recorded"], summary["complete"]])
	print("  wrongful executions %d/%d; player's stance: backed %d, opposed %d, mixed %d; good survivors in wins %s" %
		[summary["executions_good"], summary["executions_total"], summary["wrongful_backed"], summary["wrongful_opposed"], summary["wrongful_mixed"], str(summary["saved_good_surviving_average"])])
	_print_scale(scale_cases)
	if args.has("results"):
		var path = ProjectSettings.globalize_path(args["results"])
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		var file = FileAccess.open(path, FileAccess.WRITE)
		if file == null:
			push_error("Cannot write results: " + path)
			quit(1)
			return
		file.store_string(JSON.stringify({"schema_version": 2, "mode": "passive" if passive else "active", "beliefs": "shared", "workshop_cases": not no_workshop_cases, "circumstantial_hub": not (no_workshop_cases or no_hub), "seed_start": first,
			"npcs": int(args.get("npcs", "7")), "rng_note": "Same seed matches setup; player actions can change later random draws.",
			"summary": summary, "cases": case_results}, "\t"))
		file.close()
		print("  Results written: " + path)
	quit()

func _play(seed_v: int, npc_count: int, log_dir: String, echo: bool) -> Dictionary:
	g = Game.new()
	g.detailed_logging = trace_enabled
	g.log_dir = log_dir.path_join("passive" if passive else "active")
	rng.seed = seed_v * 7919
	talked = {}
	linked_pairs = {}
	blocked_cmds = {}
	probed_traces = {}
	filed_workshop_sigs = {}
	last_workshop_case_by_target = {}
	workshop_cases_filed = 0
	hub_cases_filed = 0
	cross_cases_filed = 0
	declarations = []
	_declare_tried_day = -1
	analyst = Analyst.new_state(insight)
	analyst["crosscheck"] = not no_crosscheck
	analyst["exclusion_cards"] = m4
	_belief_key = ""
	_belief_cache = {}
	_demon_key = ""
	_demon_guess = ""
	_no_present_filed_day = -1
	talk_policy_used = {}
	new_talk_counts = {}
	for key in NEW_ACTIONS: new_talk_counts[key] = 0
	var case_script = ScriptBuilder.dynamic({"seed": seed_v, "name": "Sweep #%d" % seed_v, "experimental": experimental}) if dynamic_scripts else (ScriptDef.starter_script() if starter else null)
	if force_demon != "":
		if case_script == null:
			case_script = ScriptDef.default_script()
		if not force_demon in case_script.demons:
			case_script.demons.append(force_demon)
		case_script.forced = case_script.forced.filter(func(r): return not r in case_script.demons) + [force_demon]
		if only_demon:   # the town weighs one Demon type, as on a script built with only this one (Seneschal, Dec 27)
			case_script.demons.assign([force_demon])
	if force_minion != "":
		if case_script == null:
			case_script = ScriptDef.default_script()
		if not force_minion in case_script.minions:
			case_script.minions.append(force_minion)
		# Whoever can't share a script with it goes: the Scion, for the Maniac (ScriptDef.JINXES; 16 of 60 forced deals had both, Dec 27).
		for j in ScriptDef.JINXES:
			if force_minion in j.roles:
				case_script.minions = case_script.minions.filter(func(r): return r == force_minion or not r in j.roles)
				case_script.forced = case_script.forced.filter(func(r): return r == force_minion or not r in j.roles)
		case_script.forced = case_script.forced + [force_minion]
	for gift in force_town:
		if case_script == null:
			case_script = ScriptDef.default_script()
		if not gift in case_script.town:
			case_script.town.append(gift)
		case_script.forced = case_script.forced + [gift]
	g.good_lies = good_lies
	_out(g.new_case(seed_v, npc_count, case_script))
	if sweep_taps:
		SweepTaps.attach(g)
	ValueTally.reset()  # after the deal: its social seeding (starting confides and bonds) is the starting state
	if echo:
		g.w.dlog.echo = true
	var guard = 0
	var scale_days: Array = []
	var recorded_day = -1
	mw_samples = []
	_mw_last_key = ""
	ev_stats = EvidenceStats.new_acc()
	_mw_sample()
	var probes: Array = ProbeOut.load_probes(probe_specs) if probe_specs != "" else []
	var probe_writer = ProbeOut.new(probe_dir, seed_v) if not probes.is_empty() else null
	for p in probes:
		if p.has_method("begin"):
			p.begin(g, seed_v, probe_writer)
	while g.state != "over" and guard < 600:
		guard += 1
		if g.state == "night" and recorded_day != g.w.day:
			recorded_day = g.w.day
			scale_days.append(_scale_snapshot())
		if not passive and g.state in ["meeting", "nomination", "night"]:
			_record_theory()
		var cmd = _decide()
		if blocked_cmds.has(cmd):
			cmd = _unblocked(cmd)
		_out("\n> " + cmd)
		var action_kind = new_action_kind(g, cmd)
		for p in probes:
			if p.has_method("before"):
				p.before(g, cmd, guard)
		var reply: String = g.command(cmd)
		for p in probes:
			if p.has_method("after"):
				p.after(g, cmd, reply, guard)
		if action_kind != "" and not g.last_events.any(func(e): return e.k == "error"):
			new_talk_counts[action_kind] += 1
		_out(reply)
		_mw_sample()
		if "Cannot present" in reply:
			blocked_cmds[cmd] = true # never retry a blocked presentation
	for p in probes:
		if p.has_method("finish"):
			p.finish(g)
	if probe_writer != null:
		probe_writer.close()
	last_commands = guard
	last_guard = guard
	var w = g.w
	if recorded_day != w.day:
		scale_days.append(_scale_snapshot())
	var r = {"winner": w.winner if w.winner != "" else "evil", "days": w.day, "reason": w.end_reason,
		"exec_good": 0, "exec_evil": 0, "kills": 0, "lies": 0, "nominations": 0, "clemency": 0, "reveals": 0,
		"max_tier4": 0, "pairs": 0, "guards": 1 if guard >= 600 else 0, "shares": 0, "evil_shares": 0, "approaches": 0, "kill_on_threat": 0, "deductions": 0, "arguments": 0, "matched_links": 0, "links": 0,
		"workshop_cases": workshop_cases_filed, "hub_cases": hub_cases_filed, "cross_cases": cross_cases_filed,
		"declarations": declarations.size(), "declarations_right": declarations.filter(func(d): return d[2]).size(),
		"vigils": 0, "vigils_seen": 0, "vigils_demon": 0}
	for key in NEW_ACTIONS: r[key] = new_talk_counts[key]
	r.merge(VoteShape.build(g.w))
	for e in w.executions:
		if w.by_id[e["id"]].is_evil():
			r["exec_evil"] += 1
		else:
			r["exec_good"] += 1
	for e in w.dlog.entries:
		match e["type"]:
			"player_vigil":
				var seen: Array = e["data"].get("seen", [])
				r["vigils"] += 1
				r["vigils_seen"] += 1 if not seen.is_empty() else 0
				r["vigils_demon"] += 1 if w.demon_id in seen else 0
			"kill":
				r["kills"] += 1
			"nomination":
				r["nominations"] += 1
			"trait_reveal":
				r["reveals"] += 1
			"npc_conversation":
				r["pairs"] += 1
			"npc_share":
				r["shares"] += 1
			"evil_share":
				r["evil_shares"] += 1
			"approach":
				r["approaches"] += 1
			"deduction":
				r["deductions"] += 1
			"argument":
				r["arguments"] += 1
			"player_link":
				r["links"] += 1
				if not e["data"]["matches"].is_empty():
					r["matched_links"] += 1
			"think":
				if e["data"].get("topic", "") == "lie":
					r["lies"] += 1
	for n in w.npcs:
		if n.max_tier >= 4:
			r["max_tier4"] += 1
	if g.log_paths.is_empty():
		g.command("log")
	r["metrics"] = g.case_summary.duplicate(true) if not g.case_summary.is_empty() else Metrics.summarize(w, {}, false)
	r["metrics"]["new_talk_actions"] = new_talk_counts.duplicate()
	r["metrics"]["mode"] = "passive" if passive else "active"
	r["metrics"]["guard_exhausted"] = guard >= 600 and g.state != "over"
	r["metrics"]["beliefs"] = "shared"
	r["metrics"]["suspicion_days"] = scale_days
	r["metrics"]["votes"] = _vote_records()
	var points = {}
	for f in g.unprepared_refreshes:
		points[f.point] = points.get(f.point, 0) + 1
	r["metrics"]["unprepared_refreshes"] = g.unprepared_refreshes.size()
	r["metrics"]["unprepared_refresh_points"] = points
	r["metrics"]["workshop_cases"] = workshop_cases_filed
	r["metrics"]["hub_cases"] = hub_cases_filed
	r["metrics"]["cross_cases"] = cross_cases_filed
	r["metrics"]["declarations"] = declarations
	r["metrics"]["analyst"] = {"insight": insight, "juror_evals": analyst.get("evals", 0), "juror_ms": analyst.get("eval_ms", 0),
		"accepted": analyst.get("accepted", []).size(), "set_aside": analyst.get("rejected", {}).size(), "missed": analyst.get("missed", {}).size()}
	return r

# ---------------------------------------------------------------- suspicion scale

## One day's suspicion picture for every living good NPC (real minds only), read
## against the truth. Uses the same bounded reads the simulation acts on.
## A Marked-watch sample at each dawn ("day") and after each meeting ("night"): for every
## person, the mean evil chance the good living NPCs hold for them (their last connections
## refresh, DemonCandidates.evil_chances_of_npc). Reads only: no draws, nothing written back.
## The dawn sample is the first look at a new day, whatever the interaction state: an NPC
## approaching at dawn leaves it "approach" or "talk", and waiting for "day" would sample
## after that conversation (Codex on #578). The after-meeting sample is the first "night", or
## "over" when that day's hanging ended the game (the meeting then never reaches "night").
func _mw_sample() -> void:
	if g == null or g.w == null:
		return
	if g.state == "over" and not (g.w.executions.size() > 0 and int(g.w.executions[-1].get("day", -1)) == g.w.day):
		return
	var phase: String = "after_meeting" if g.state in ["night", "over"] else "dawn"
	if phase == "dawn" and g.state in ["meeting", "nomination"]:
		return
	var key: String = "%d:%s" % [g.w.day, phase]
	if key == _mw_last_key or ("%d:after_meeting" % g.w.day) == _mw_last_key:
		return
	_mw_last_key = key
	var DC = preload("res://workshop/demon_candidates.gd")
	var sums: Dictionary = {}
	var counts: Dictionary = {}
	for n in g.w.living():
		if n.is_evil():
			continue
		var post: Dictionary = DC.evil_chances_of_npc(n)
		for pid in post:
			if str(pid) == n.id:
				continue
			sums[pid] = float(sums.get(pid, 0.0)) + float(post[pid])
			counts[pid] = int(counts.get(pid, 0)) + 1
	var mean: Dictionary = {}
	for pid in sums:
		mean[pid] = snappedf(float(sums[pid]) / float(counts[pid]), 0.0001)
	mw_samples.append({"day": g.w.day, "phase": phase, "mean_evil": mean})
	if phase == "after_meeting":
		EvidenceStats.sample(ev_stats, g)

func _scale_snapshot() -> Dictionary:
	var w = g.w
	var npcs: Array = []
	for n in w.living():
		if n.is_evil():
			continue
		var others: Array = w.living().filter(func(o): return o != n)
		if others.is_empty():
			continue
		others.sort_custom(func(a, b): return Mind.susp(n, a.id) > Mind.susp(n, b.id) if Mind.susp(n, a.id) != Mind.susp(n, b.id) else a.id < b.id)
		var top = others[0]
		var good_vals: Array = others.filter(func(o): return not o.is_evil()).map(func(o): return Mind.susp(n, o.id))
		var evil: Array = []
		for i in range(others.size()):
			var o = others[i]
			if o.is_evil():
				evil.append({"id": o.id, "demon": C.is_demon(o.role), "susp": Mind.susp(n, o.id), "action": Mind.action_susp(n, o.id), "rank": i + 1})
		var top_action = 0.0
		var top_nom_score = -1.0
		for o in others:
			var act: float = Mind.action_susp(n, o.id)
			top_action = maxf(top_action, act)
			var own_clear: float = load("res://sim/mind_meeting.gd").own_clear_relief(n, o.id)
			var cooloff: float = Mind.nomination_cooloff(w, n.id, o.id)
			top_nom_score = maxf(top_nom_score, act - own_clear - cooloff)
		# End-of-day score readiness, including cooloff and own-clear relief.
		# Meeting eligibility (already nominated, current block) is deliberately not replayed here.
		var thr: float = maxf(Tuning.Meeting.NOMINATION_FLOOR, Tuning.Meeting.NOMINATION_BASE - Tuning.Meeting.NOMINATION_DAY_SLOPE * w.day) - Tuning.Meeting.NOMINATION_CONFIDENCE_SCALE * (Mind.trait_of(n, "confidence") - 0.5) * 2.0 - Tuning.Meeting.NOMINATION_PARANOIA_SCALE * Mind.paranoia(w, n)
		var headroom: float = (top_nom_score - thr) if not n.silenced else -1.0
		npcs.append({"id": n.id, "top": Mind.susp(n, top.id), "top_is_evil": top.is_evil(), "top_action": top_action, "top_nom_score": maxf(0.0, top_nom_score),
			"good_mean": _mean(good_vals), "evil": evil, "nomination_threshold": thr, "nomination_headroom": headroom,
			"top3": others.slice(0, 3).map(func(o): return o.id), "top3_evil": others.slice(0, 3).filter(func(o): return o.is_evil()).size(),
			"rapport": n.trust, "credibility": n.credibility})
	# Agreement: how far the rest of the good town shares each NPC's suspects.
	for entry in npcs:
		var me = w.by_id[entry.id]
		var peers: Array = npcs.filter(func(o): return o.id != entry.id)
		var top_id: String = entry.top3[0]
		var shared_top: Array = peers.filter(func(o): return o.id != top_id).map(func(o): return Mind.susp(w.by_id[o.id], top_id))
		var overlaps: Array = peers.map(func(o): return entry.top3.filter(func(id): return id in o.top3).size())
		entry["peers_susp_of_my_top"] = _mean(shared_top)
		entry["peers_same_top"] = peers.filter(func(o): return o.top3[0] == top_id).size() / maxf(peers.size(), 1.0)
		entry["top3_overlap"] = _mean(overlaps)
	return {"day": w.day, "living": w.living().size(), "npcs": npcs}

## Every good NPC's vote evaluation (score, need) from the ordinary developer log,
## so it works with --no-trace.
func _vote_records() -> Array:
	var out: Array = []
	var current: String = ""  # votes follow their nomination entry
	for e in g.w.dlog.entries:
		if e["type"] == "nomination":
			current = e.get("target", "")
			continue
		if e["type"] != "think" or e["data"].get("topic", "") != "vote" or not e["data"].has("need"):
			continue
		var voter = g.w.by_id.get(e["actor"])
		var nominee = g.w.by_id.get(current)
		if voter == null or voter.is_evil():
			continue
		out.append({"day": e["day"], "voter": e["actor"], "nominee": current,
			"nominee_evil": nominee != null and nominee.is_evil(), "score": e["data"].get("total", 0.0),
			"need": e["data"]["need"], "yes": e["data"].get("total", 0.0) >= e["data"]["need"]})
	return out

func _mean(values: Array) -> float:
	if values.is_empty():
		return 0.0
	var t = 0.0
	for v in values:
		t += v
	return t / values.size()

## Per-day averages over every good NPC in every case.
func _print_scale(cases: Array) -> void:
	var by_day = {}
	for c in cases:
		for d in c.get("suspicion_days", []):
			var k: int = d.day
			if not by_day.has(k):
				by_day[k] = {"n": 0, "top": 0.0, "top_evil": 0, "good": 0.0, "demon": 0.0, "demon_n": 0, "demon_first": 0, "headroom": 0, "action": 0.0,
					"peer_susp": 0.0, "same_top": 0.0, "overlap": 0.0, "top3_evil": 0.0, "demon_top3": 0}
			var b = by_day[k]
			for n in d.npcs:
				b.n += 1
				b.top += n.top
				b.action += n.top_action
				b.good += n.good_mean
				b.top_evil += 1 if n.top_is_evil else 0
				b.headroom += 1 if n.nomination_headroom >= 0.0 else 0
				b.peer_susp += n.peers_susp_of_my_top
				b.same_top += n.peers_same_top
				b.overlap += n.top3_overlap
				b.top3_evil += n.top3_evil
				for e in n.evil:
					if e.demon:
						b.demon += e.susp
						b.demon_n += 1
						b.demon_first += 1 if e.rank == 1 else 0
						b.demon_top3 += 1 if e.rank <= 3 else 0
	print("\n  SUSPICION SCALE (%s beliefs; good NPCs, end of day)" % ("shared"))
	print("  day   NPCs  top   top+crowd  mean-good  demon  demon#1  top-is-evil  score-ready")
	var days: Array = by_day.keys()
	days.sort()
	for k in days:
		var b = by_day[k]
		var n = float(maxi(b.n, 1))
		print("  %3d  %5d  %.3f  %.3f      %.3f      %.3f  %5.0f%%  %8.0f%%  %10.0f%%" % [k, b.n, b.top / n, b.action / n, b.good / n,
			b.demon / maxf(b.demon_n, 1.0), 100.0 * b.demon_first / maxf(b.demon_n, 1.0), 100.0 * b.top_evil / n, 100.0 * b.headroom / n])
	print("\n  AGREEMENT (good NPCs, end of day)")
	print("  day  peers' susp of my top  peers with same top  top-3 overlap (of 3)  evil in my top 3  demon in top 3")
	for k in days:
		var b = by_day[k]
		var n = float(maxi(b.n, 1))
		print("  %3d  %12.3f  %18.0f%%  %17.2f  %16.2f  %13.0f%%" % [k, b.peer_susp / n, 100.0 * b.same_top / n, b.overlap / n,
			b.top3_evil / n, 100.0 * b.demon_top3 / maxf(b.demon_n, 1.0)])
	var votes = {"n": 0, "score": 0.0, "need": 0.0, "yes": 0, "evil_n": 0, "evil_yes": 0, "good_n": 0, "good_yes": 0}
	for c in cases:
		for v in c.get("votes", []):
			votes.n += 1
			votes.score += v.score
			votes.need += v.need
			votes.yes += 1 if v.yes else 0
			if v.nominee_evil:
				votes.evil_n += 1
				votes.evil_yes += 1 if v.yes else 0
			else:
				votes.good_n += 1
				votes.good_yes += 1 if v.yes else 0
	if votes.n > 0:
		print("  good NPC votes: %d, mean score %.3f vs need %.3f; yes on evil nominees %d/%d, on good nominees %d/%d" %
			[votes.n, votes.score / votes.n, votes.need / votes.n, votes.evil_yes, votes.evil_n, votes.good_yes, votes.good_n])

## A safe substitute for a presentation the game already blocked.
func _unblocked(cmd: String) -> String:
	if cmd.begins_with("case"):
		# The case was refused: proceed, then vote as the bot would have without it.
		var nm: Dictionary = g.w.meeting.get("pending", {})
		if not nm.get("proceeded", false):
			return "hear"
		return "vote yes" if _scores().get(nm.get("nominee", ""), 0.0) >= VOTE_P else "vote no"
	if cmd.begins_with("press"):
		return "press skip"
	if cmd.begins_with("present"):
		return "done" if g.town_quiet else "wait"
	return "ask today"

## Record the bot's existing heuristic ranking without consulting hidden identities.
## This adds no simulation RNG draws and doesn't alter its decisions.
func _record_theory() -> void:
	var scores = _scores()
	var candidates: Array = g.w.living()
	candidates.sort_custom(func(a, b): return scores[a.id] > scores[b.id] if scores[a.id] != scores[b.id] else a.id < b.id)
	if candidates.size() >= 2 and scores[candidates[0].id] > 0.0:
		var demon_id: String = _demon_pick(candidates.slice(0, DEMON_CANDIDATES)) if m4 else candidates[0].id
		var minion_id: String = candidates[0].id if demon_id != candidates[0].id else candidates[1].id
		g.set_guess(demon_id, "demon", 2)
		g.set_guess(minion_id, "poisoner", 1)

## M4: the likeliest Demon among the top suspects by P(evil), from the juror's P(Demon),
## so a confident Minion read isn't scored as the Demon guess. Cached per board state.
func _demon_pick(candidates: Array) -> String:
	if _demon_key == _belief_key and _demon_guess != "":
		return _demon_guess
	_demon_key = _belief_key
	_demon_guess = candidates[0].id
	var best: float = -1.0
	for n in candidates:
		var p: float = Analyst.demon_posterior(g, analyst, n.id)
		if p > best + 1e-9:
			best = p
			_demon_guess = n.id
	return _demon_guess

func _out(s: String) -> void:
	if transcript:
		print(s)

# ---------------------------------------------------------------- bot brain

## The analyst's picture: posterior P(evil) per person, from the juror's reading of the
## board (tools/analyst.gd). Recomputed only when the visible evidence changes.
func _scores() -> Dictionary:
	var w = g.w
	# The declared demon type changes the movement model, so a declaration re-reads too (Codex, #137).
	var key: String = "%d:%d:%d:%d:%d:%d:%s" % [g.board.size(), g.profile_receipts.size(), w.day, w.phase, w.executions.size(), w.living().size(), w.declared_demon_type]
	if key != _belief_key:
		_belief_key = key
		_belief_cache = Analyst.belief(g, analyst, rng)
	var sc: Dictionary = {}
	for n in w.npcs:
		sc[n.id] = float(_belief_cache.get(n.id, 0.0))
		if not n.alive and n.death_cause == "demon":
			sc[n.id] = 0.0
	return sc

func _top_suspect():
	var sc = _scores()
	var best = null
	var best_s = -99.0
	for n in g.w.living():
		if sc[n.id] > best_s:
			best_s = sc[n.id]
			best = n
	return [best, best_s]

## The active bot's honest answer to an NPC's question, from its reading of the board (_scores): its
## top suspect; someone proven good, or nobody; the likelier claimant; a vote it would cast; last
## night's first Lookout card; a hanging judged as it reads them; the hanged it reads as evil.
func _answer_question(rq: Dictionary) -> String:
	var sc: Dictionary = _scores()
	var w = g.w
	var t: String = str(rq.get("target", ""))
	match str(rq.get("q", "")):
		"suspect":
			var ts = _top_suspect()
			return "answer " + ts[0].id if ts[0] != null else "decline"
		"sure_good":
			for n in w.living():
				if w.proven_good(n.id):
					return "answer " + n.id
			return "decline"
		"claim":
			if str(rq.get("answers", "")) == "pair":
				var o: String = str(rq.get("other", ""))
				return "answer " + (t if sc.get(t, 0.0) <= sc.get(o, 0.0) else o)
			return "yes" if sc.get(t, 0.0) <= DEFEND_P else ("no" if sc.get(t, 0.0) >= VOTE_P else "unsure")
		"vote", "stock":
			return "yes" if sc.get(t, 0.0) >= VOTE_P else "no"
		"seen":
			var cards: Array = rq.get("cards", [])
			return "answer #%d" % int(cards[0].n) if not cards.is_empty() else "decline"
		"count":
			var k: int = Stock.executed(w).filter(func(d): return sc.get(d.id, 0.0) >= VOTE_P).size()
			return "answer %d" % mini(k, int(rq.get("most", 0)))
	return "decline"

## Public UI knowledge only. Deterministic simple rules avoid repeated free-action loops.
static func new_talk_option(game, used: Dictionary) -> String:
	if game.state == "approach" and game.approach.get("agenda", "") == "protect":
		var kind: String = game.approach.get("what", "vigil")
		return "yes" if game.offer.is_empty() and (kind != "ward" or game.w.tools.ward > 0) else "no"
	if game.state != "talk" or game.talk_with == null: return ""
	var n = game.talk_with
	if n.silenced: return ""
	if not game.pending_request.is_empty():
		# NPC questions (docs/design/npc_questions.md): the bot declines in stage 1 (Michael, Dec 16).
		if game.pending_request.kind == "question": return "decline"
		if game.pending_request.kind == "confidence": return "yes"
		var kind: String = game.pending_request.get("what", "vigil")
		return "yes" if game.offer.is_empty() and (kind != "ward" or game.w.tools.ward > 0) else "no"
	var prefix = "%s:%d:" % [n.id, game.w.day]
	if not Mind.open_grievances(n).is_empty() and not used.has(prefix + "apology"):
		used[prefix + "apology"] = true
		return "apologise 1"
	var known: bool = n.claim_public or n.max_tier >= 3
	var role: String = n.claimed_role if known else ""
	if game.offer.is_empty() and not used.has(prefix + "offer"):
		used[prefix + "offer"] = true
		return "offer ward" if game.w.tools.ward > 0 and role in C.INFO_ROLES else "offer vigil"
	if game.questions_left <= 0: return ""
	var others: Array = game.w.living().filter(func(person): return person != n)
	if others.is_empty(): return ""
	if game.questions_left <= 2 and role in ["seer", "warden", "nightwatch"] and not used.has(prefix + "gift_request"):
		used[prefix + "gift_request"] = true
		if role == "nightwatch": return "ask watch " + others[0].home_block
		return ("ask check " if role == "seer" else "ask guard ") + others[0].id
	if game.questions_left == 1 and not used.has(prefix + "person"):
		used[prefix + "person"] = true
		return "ask about " + others[0].id
	return ""

static func new_night_option(game) -> String:
	var ward: String = game.offer.get("ward", "")
	if ward != "" and game.w.tools.ward > 0 and game.w.by_id[ward].alive: return "ward " + ward
	for id in game.offer.get("vigil", {}):
		if game.w.by_id[id].alive: return "vigil " + game.offer.vigil[id]
	return ""

static func new_action_kind(game, command: String) -> String:
	if command == "offer ward": return "offer_ward"
	if command == "offer vigil": return "offer_vigil"
	if command.begins_with("apologise "): return "apologise"
	for verb in ["check", "guard", "watch"]:
		if command.begins_with("ask " + verb + " "): return "request_" + verb
	if command.begins_with("ask about ") and game.find_npc(command.trim_prefix("ask about "), true) != null: return "ask_person"
	if command in ["yes", "no", "accept", "decline"]:
		if game.state == "approach" and game.approach.get("agenda") == "protect": return "answer_protection"
		if game.state == "talk" and not game.pending_request.is_empty():
			# A declined NPC question isn't one of the counted actions (NEW_ACTIONS), so the reports keep their columns.
			if game.pending_request.kind == "question": return ""
			return "answer_confidence" if game.pending_request.kind == "confidence" else "answer_protection"
	if game.state == "night":
		if command == "ward " + str(game.offer.get("ward", "")): return "keep_ward"
		if command.begins_with("vigil ") and command.trim_prefix("vigil ") in game.offer.get("vigil", {}).values(): return "keep_vigil"
	return ""

func _mode_name() -> String:
	# A forced demon type is part of the cell too, so sweep records of a forced cell never
	# merge with the same mode and seed dealt normally (Codex, #138).
	var forced: String = "_force_" + force_demon + ("_only" if only_demon else "") if force_demon != "" else ""
	# And a forced Minion (Seneschal, Dec 27: the Maniac's cell beside the ordinary one).
	if force_minion != "":
		forced += "_minion_" + force_minion
	# So is a Storyteller mode other than play's (auto), for the three-way test.
	if storyteller_mode != "" and storyteller_mode != "auto":
		forced += "_st_" + storyteller_mode
	# And the script: a sweep cell on The Usual Sinners (no --dynamic) stays apart from the
	# dynamic-script cells (Michael, Dec 11: sweeps alternate the two).
	if not dynamic_scripts:
		forced += "_starter" if starter else "_sinners"
	elif not experimental.is_empty():
		forced += "_exp_" + "_".join(PackedStringArray(["town", "minions", "demons"].filter(func(side): return side in experimental)))
	# Last, good people lying: off and on play the same seeds and stay apart (Seneschal, Jan 2).
	if good_lies:
		forced += "_lies"
	if passive: return "passive" + forced
	var base: String = "bot" if m4 else "bot_pre_m4"
	if no_present: base = "no_present"
	elif present_and_vote: base = "present_vote"
	# Phase 5 switches, so sweep cells stay apart.
	if no_crosscheck: base += "_nocross"
	if no_declare: base += "_nodeclare"
	return base + forced

## The silent-bot cells' filter on a decided command: a presenting move (no-present) or a
## vigil, ward, search or protection offer (present-and-vote) is dropped. "" means pick
## again (the talk options mark themselves used, so the next pick is the bot's next choice);
## otherwise the quiet move to make instead.
func _silence(cmd: String) -> String:
	if no_present:
		if g.state == "meeting" and cmd.begins_with("present "): return "done" if g.town_quiet else "wait"
		if g.state == "talk" and (cmd.begins_with("convince ") or cmd.begins_with("tell ")):
			# The bot's own fallback question when it has nothing to tell.
			var others: Array = g.w.living().filter(func(m): return m != g.talk_with)
			return "ask about " + others[rng.randi_range(0, others.size() - 1)].id if not others.is_empty() else "bye"
	if present_and_vote:
		match g.state:
			"night":
				if cmd.begins_with("vigil ") or cmd.begins_with("ward "): return "sleep"
			"day":
				if cmd == "search": return "wait"
			"talk":
				if cmd in ["offer vigil", "offer ward"]: return ""
				if cmd == "yes" and not g.pending_request.is_empty() and g.pending_request.kind != "confidence": return "no"
			"approach":
				if cmd == "yes" and g.approach.get("agenda", "") == "protect": return "no"
	return cmd

func _decide() -> String:
	if passive or not (no_present or present_and_vote):
		return _decide_inner()
	for i in 4:
		var cmd: String = _silence(_decide_inner())
		if cmd != "":
			return cmd
	return "bye" if g.state == "talk" else "wait"

func _decide_inner() -> String:
	var w = g.w
	if passive:
		match g.state:
			"approach":
				return "decline"
			"day":
				return "wait"
			"talk":
				return "bye"
			"meeting":
				return "done" if g.town_quiet else "wait"
			"nomination":
				return "vote no" if w.meeting.pending.get("proceeded", false) else "hear"
			"night":
				return "sleep"
		return "look"
	# NPC questions (docs/design/npc_questions.md, stage 3): the active bot answers from its own reading,
	# as a player would; the passive one declines (Michael, Dec 17).
	if g.state == "talk" and not g.pending_request.is_empty() and str(g.pending_request.get("kind", "")) == "question":
		return _answer_question(g.pending_request)
	var new_option = new_talk_option(g, talk_policy_used)
	if new_option != "": return new_option
	match g.state:
		"approach":
			return "accept" if rng.randf() < 0.7 else "decline"
		"day":
			if not g.moved:
				return "go " + _pick_location()
			var here: Array = w.npcs_at(g.loc)
			if w.scenes.has(g.loc) and not w.scenes[g.loc]["searched"]:
				return "search"
			var fresh: Array = here.filter(func(n): return n.busy_with == "" and not n.silenced and talked.get(n.id, -1) != w.day)
			if fresh.is_empty():
				# Moving within the block is free (Nov 28): step over only to someone not yet
				# talked to today, so the bot can't bounce between two places.
				for l in w.locations_on(w.loc_block(g.loc)):
					if l != g.loc and not w.npcs_at(l).filter(func(n): return n.busy_with == "" and not n.silenced and talked.get(n.id, -1) != w.day).is_empty():
						return "go " + l
			if w.phase == C.EVENING and g.loc == "tavern" and rng.randf() < 0.4:
				return "gossip"
			if not fresh.is_empty():
				var n = fresh[rng.randi_range(0, fresh.size() - 1)]
				talked[n.id] = w.day
				return "talk " + n.id
			if w.phase == C.EVENING and g.loc == "tavern":
				return "gossip"
			if rng.randf() < 0.5:
				return "search"
			return "wait"
		"talk":
			var n = g.talk_with
			if n.silenced:
				return "bye"
			var asked: int = 3 - g.questions_left
			if asked == 0:
				return "ask gift"
			if asked == 1:
				# The talk menu asks about one stretch of time: last night, today, or yesterday.
				return "ask night" if rng.randf() < 0.5 else ("ask seen yesterday" if w.day > 1 and rng.randf() < 0.5 else "ask today")
			if asked == 2:
				var tr_num: int = BotWorkshop.unprobed_trace_for(g, n.id, probed_traces)
				if tr_num > 0 and rng.randf() < 0.45:
					probed_traces["%s:%d" % [n.id, tr_num]] = true
					return "present %d" % tr_num
				if rng.randf() < 0.5:
					var dd = _latest_deduction()
					if dd > 0:
						return "convince %d" % dd
			var ts = _top_suspect()
			if ts[0] != null and ts[1] >= TELL_P and ts[0] != n:
				# Tell them the latest card that points at the top suspect.
				var best_c = 0
				for c in g.board:
					if ts[0].id in c.get("subject", []) and c.get("source", "") != ts[0].id and not (c["kind"] in ["vote", "secret", "deduction", "conversation", "home", "haunt"]) and GamePresentation._presentation_rejection(g, c) == "":
						if Mind.card_implicates(w, c, ts[0].id):
							best_c = c["n"]
				if best_c > 0:
					return "tell %s %d" % [ts[0].id, best_c]
			if rng.randf() < 0.25:
				return "ask about " + C.role_name(C.GOOD_ROLES[rng.randi_range(0, C.GOOD_ROLES.size() - 1)]).to_lower()
			var others: Array = w.living().filter(func(m): return m != n)
			return "ask about " + others[rng.randi_range(0, others.size() - 1)].id
		"meeting":
			if not g.stock_beat.is_empty():
				# Taking stock of yesterday's hanging (2b): it says where its own reading puts them.
				return "agree" if _scores().get(str(g.stock_beat["target"]), 0.0) >= VOTE_P else "disagree"
			var decl: String = _declaration_command()
			if decl != "":
				return decl
			if not g.presented_today and not (no_present and _no_present_filed_day == w.day):
				var ded = _find_or_file_deduction()
				if no_present:
					_no_present_filed_day = w.day   # filed (it backs a nomination, M2a) but not presented
				elif ded > 0:
					return "present %d" % ded
			var ts = _top_suspect()
			var nominate_p: float = M4_NOMINATE_P if m4 else NOMINATE_P
			if ts[0] != null and ts[1] >= nominate_p and w.day >= 2 and w.can_nominate("player", ts[0].id) == "":
				var blk: String = w.meeting["block"]
				# M4: back the one already on the block unless this is clearly stronger.
				if blk != ts[0].id and (not m4 or blk == "" or ts[1] > _scores().get(blk, 0.0) + M4_BLOCK_MARGIN):
					return "nominate " + ts[0].id
			return "done" if g.town_quiet else "wait"
		"nomination":
			var sc = _scores()
			var nm: Dictionary = w.meeting["pending"]
			var s: float = sc.get(nm["nominee"], 0.0)
			if m4 and nm.get("press", "") == "open":
				return _press_choice(nm, s)
			if not g.statement_used and nm["by"] != "player" and (s <= DEFEND_P or s >= ACCUSE_P):
				# Option (b), Nov 19: the bot's word on a nomination is a filed case about the
				# nominee that speaks its way (newest first), or nothing.
				var want: String = "defend" if s <= DEFEND_P else "accuse"
				var cases: Array = g.GameMeeting.nomination_cases(g, nm["nominee"]).filter(func(c): return g.GameMeeting.case_direction(c, nm["nominee"]) == want)
				if not cases.is_empty():
					return "case %d" % int(cases[-1].n)
			if w.tools["clemency"] > 0 and nm["by"] != "player" and s <= CLEMENCY_P and rng.randf() < 0.5:
				return "clemency"
			if not nm.get("proceeded", false):
				return "hear"  # Proceed (Dec 1): the vote waits until the town has been heard
			return "vote yes" if s >= VOTE_P else "vote no"
		"night":
			var promised = new_night_option(g)
			if promised != "": return promised
			var sc = _scores()
			if w.tools["ward"] > 0 and w.day >= 2 and rng.randf() < 0.5:
				var cands: Array = w.living().filter(func(n): return n.claim_public and n.claimed_role in C.INFO_ROLES)
				if not cands.is_empty():
					cands.sort_custom(func(a, b): return sc[a.id] < sc[b.id])
					return "ward " + cands[0].id
			if m4:
				var blk: String = _vigil_block(sc)
				if blk != "":
					return "vigil " + blk
			var ts = _top_suspect()
			if ts[0] != null:
				return "vigil " + ts[0].home_block
			return "sleep"
	return "look"

## M4, the podium press: a card about the nominee (a sighting or trace) if it holds one,
## else their gift (or, once claimed, readings they haven't shared), else last night. Skip a nominee it doesn't
## suspect (unless it nominated them).
func _press_choice(nm: Dictionary, s: float) -> String:
	var t = g.w.by_id[nm["nominee"]]
	if nm["by"] != "player" and s < PRESS_INTEREST_P:
		return "press skip"
	for i in range(g.board.size() - 1, -1, -1):
		var c: Dictionary = g.board[i]
		if c["kind"] in ["sighting", "trace"] and t.id in c.get("subject", []) and c.get("source", "") != t.id \
				and GamePresentation._presentation_rejection(g, c) == "" and MindPodium.card_fits(g.w, t, c):
			return "press card %d" % c["n"]
	var opts: Dictionary = MindPodium.options(g.w, t)
	if opts.get("gift", "") != "":
		return "press role"
	if (g.w.day - 1) in opts.get("nights", []):
		return "press night %d" % (g.w.day - 1)
	return "press skip"

## M4: keep the vigil on the block of the people the bot suspects most (Michael, Nov 17,
## docs/design/vigil.md option A): a vigil sees residents leaving home, so it aims at
## suspects, not at the Demon's likely victim. The block whose living residents carry the most
## suspicion between them; an empty vigil there clears them all for that night. Returns ""
## when nobody is suspected at all.
func _vigil_block(sc: Dictionary) -> String:
	var by_block: Dictionary = {}
	for n in g.w.living():
		by_block[n.home_block] = float(by_block.get(n.home_block, 0.0)) + float(sc.get(n.id, 0.0))
	var best: String = ""
	var best_s: float = 0.0
	var blocks: Array = by_block.keys()
	blocks.sort()
	for blk in blocks:
		if float(by_block[blk]) > best_s:
			best_s = float(by_block[blk])
			best = blk
	return best

func _pick_location() -> String:
	var w = g.w
	for sid in w.scenes:
		if not w.scenes[sid]["searched"] and w.phase == C.MORNING:
			return sid
	if w.phase == C.EVENING and rng.randf() < 0.5:
		return "tavern"
	var best = "tavern"
	var best_n = -1.0
	for l in C.LOCATIONS:
		# Free people it can see there, plus the "someone's there" count for those it can't.
		var n: float = w.npcs_at(l).filter(func(m): return m.busy_with == "" and g.can_see(m) and talked.get(m.id, -1) != w.day).size() + 0.8 * GameDayNight.unseen_at(g, l)
		if n > best_n:
			best_n = n
			best = l
	return best

static func _parse(argv: PackedStringArray) -> Dictionary:
	var out = {}
	var i = 0
	while i < argv.size():
		var a = argv[i]
		if a.begins_with("--"):
			var k = a.substr(2)
			if i + 1 < argv.size() and not argv[i + 1].begins_with("--"):
				out[k] = argv[i + 1]
				i += 1
			else:
				out[k] = "true"
		i += 1
	return out

## Phase 5: declare the demon type (game/demon_declaration.gd) on a script that deals both
## kinds, once the board favours one by DECLARE_BF, and change it only at DECLARE_CHANGE_BF.
## Records whether each declaration was right, from the truth, for the summary only.
func _declaration_command() -> String:
	if no_declare or passive or _declare_tried_day == g.w.day or Declaration.blocked(g.w) != "":
		return ""
	_declare_tried_day = g.w.day   # one attempt a day, so a refused command can't loop
	var bf: float = Analyst.demon_type_odds(g, analyst)
	var now: String = g.w.declared_demon_type
	var want: String = ""
	var bar: float = DECLARE_BF if now == "" else DECLARE_CHANGE_BF
	if bf >= bar:
		want = "hexer"
	elif bf <= 1.0 / bar:
		want = "walker"
	if want == "" or want == now:
		return ""
	declarations.append([g.w.day, want, Declaration.type_of(g.w.by_id[g.w.demon_id].role) == want])
	return "declare " + want

## Build a Workshop case against the analyst's top suspects (the top two, if the first
## won't hold) and return its card number; else the latest filed case, or 0.
func _find_or_file_deduction() -> int:
	if no_workshop_cases:
		return _latest_deduction()
	var sc = _scores()
	var ranked: Array = g.w.living().filter(func(n): return sc.get(n.id, 0.0) >= CASE_P)
	ranked.sort_custom(func(a, b): return sc[a.id] > sc[b.id] if not is_equal_approx(sc[a.id], sc[b.id]) else a.id < b.id)
	for target in ranked.slice(0, 2):
		var built: Dictionary = Analyst.build_case(g, analyst, target.id, sc, not no_hub, filed_workshop_sigs, last_workshop_case_by_target)
		if int(built.get("card", 0)) > 0:
			workshop_cases_filed += 1
			if built.get("used_hub", false):
				hub_cases_filed += 1
			if built.get("cross", false):
				cross_cases_filed += 1
			return int(built.card)
	return _latest_deduction()

func _latest_deduction() -> int:
	for i in range(g.board.size() - 1, -1, -1):
		if g.board[i]["kind"] == "deduction" and GamePresentation._presentation_rejection(g, g.board[i]) == "":
			return g.board[i]["n"]
	return 0
