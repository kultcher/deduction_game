## One place to drop every memoised result the shared model keeps in static variables.
##
## The solver and evaluator memoise by their inputs, but tuning values (and probe overrides
## such as CaseEval.prior_k) are not part of those keys. Clearing at each new case keeps one
## case's results from leaking into the next and makes a tuning change take effect at once.
## Settings (reuse switches, engine choice) and id counters are left alone: counters only
## need to stay unique, and resetting them could collide with ids still held by a game.
extends RefCounted

const CaseEval = preload("res://workshop/case_eval.gd")
const CaseWhy = preload("res://workshop/case_why.gd")
const Connections = preload("res://workshop/connections.gd")
const Chronology = preload("res://workshop/chronology.gd")
const GhostJuror = preload("res://workshop/ghost_juror.gd")
const Jury = preload("res://workshop/jury.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const ReadingChallenges = preload("res://workshop/reading_challenges.gd")
const ReasonAttribution = preload("res://workshop/reason_attribution.gd")
const Reasoner = preload("res://workshop/reasoner.gd")
const RoleConstraints = preload("res://workshop/role_constraints.gd")
const SharedLedger = preload("res://workshop/shared_ledger.gd")
const Solver = preload("res://workshop/solver.gd")
const SupportModel = preload("res://workshop/support_model.gd")
const TraceSolver = preload("res://workshop/trace_solver.gd")
const WorldDomain = preload("res://workshop/world_domain.gd")

static func clear_all() -> void:
	CaseEval._valid_cache.clear()
	CaseEval._chance_content_cache.clear()
	CaseEval._index_cache.clear()
	CaseEval._premise_cache.clear()
	CaseEval._compiled.clear()
	CaseEval._cc_handles.clear()
	CaseEval._cc_handles_epoch = -1
	CaseEval._cc_movement_epoch = -1
	CaseEval._cc_generation += 1
	CaseEval.shortcut_mismatches = 0
	CaseEval.batch_swaps = {"batched": 0, "routed_out": 0, "with_route_reports": 0}
	CaseEval._coarse_cache.clear()
	CaseEval._own_cache.clear()
	CaseEval._own_checked_cache.clear()
	CaseEval._team_prior_cache.clear()
	CaseEval._fits_cache.clear()
	CaseEval._bare_fits_cache.clear()
	CaseEval._doubted_fits_cache.clear()
	CaseEval._own_delusion_weight_cache.clear()
	CaseWhy._mask_cache.clear()
	Connections._kept.clear()
	Chronology._cached_people = null
	Chronology._cached_idx = {}
	GhostJuror._live_cache.clear()
	Jury._eval_memo.clear()
	LiveActivity.cache.clear()
	LiveActivity.route_cache.clear()
	LiveActivity._route_night_cache.clear()
	LiveActivity._monitor_crossing_cache.clear()
	LiveActivity._scene_crossing_cache.clear()
	LiveActivity.demon_route_cache.clear()
	LiveActivity._factor_handles.clear()
	LiveActivity._mru_factor = null
	LiveActivity._mru_handle = -1
	LiveActivity._mru_norm = 0
	LiveActivity._mru_epoch = -1
	LiveActivity._factor_clear_pending = false
	LiveActivity._contests_result_cache.clear()
	LiveActivity._home_variant_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._core_cache.clear()
	LiveActivity._env_cache.clear()
	ReadingChallenges.cache.clear()
	ReadingChallenges.fraction_cache.clear()
	ReadingChallenges._index_cache.clear()
	ReasonAttribution._fits_cache.clear()
	Reasoner.matches.clear()
	Reasoner.preparations.clear()
	RoleConstraints.cache.clear()
	RoleConstraints._bluff_weights_cache.clear()
	RoleConstraints._names_evil_cache.clear()
	RoleConstraints._burden_share_cache.clear()
	SharedLedger.last_reason_ctx = {}
	SharedLedger.last_adjusted = {}
	Solver.universes.clear()
	Solver.report_matches.clear()
	Solver.movement_cache.clear()
	Solver.solve_cache.clear()
	Solver.conflict_cache.clear()
	Solver._cached_people = null
	Solver._cached_ids = []
	Solver._cached_idx = {}
	Solver._cached_block_masks = {}
	Solver._cached_cards_ref = null
	Solver._cached_cards_size = 0
	Solver._cached_card_idx.clear()
	Solver._bits.clear()
	Solver._sig_groups.clear()
	Solver.question_cache.clear()
	SupportModel.cache.clear()
	SupportModel.priors.clear()
	SupportModel.explanations.clear()
	TraceSolver._compiled_cache.clear()
	WorldDomain.cache.clear()
	WorldDomain._cached_people = null
	WorldDomain._cached_idx = {}
	SolverBackend.clear_context()
