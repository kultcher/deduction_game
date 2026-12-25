## The Changeling walks, but never as itself (Michael, Dec 12, option (a); Codex on #963): a minion
## physically walks at the script's full rate (Vigils, traces and toll nights see it), but in its own
## face only by the script's other walking minions. A glimpse that may be a stolen face can't see a
## disguised walk; the stolen-face explanation counts it instead (changeling_share).
##   godot --headless --path . --script res://tools/test_changeling_walk_rate.gd
extends SceneTree

const Profiles = preload("res://workshop/live_activity_profiles.gd")
const Base = preload("res://workshop/live_activity_base.gd")

var checks = 0
var fails = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS " if ok else "FAIL ") + label)


func _init() -> void:
	var ordinary: float = Profiles.PROFILE_RATES.ordinary
	var v_cp: Dictionary = {"script_minions": ["changeling", "poisoner"]}
	check(is_equal_approx(Profiles.minion_walk_rate(v_cp), 1.0), "Changeling and Poisoner: both physically walk (%.3f)" % Profiles.minion_walk_rate(v_cp))
	var itself: float = Profiles.minion_walk_rate_as_itself(v_cp)
	check(is_equal_approx(itself, roundf(1000.0 * (0.5 + 0.5 * ordinary)) / 1000.0), "but only the Poisoner's half walks in its own face (%.3f)" % itself)
	var v_cs: Dictionary = {"script_minions": ["changeling", "scion"]}
	check(is_equal_approx(Profiles.minion_walk_rate_as_itself(v_cs), ordinary), "Changeling and Scion: out in its own face no more than anyone (%.3f)" % Profiles.minion_walk_rate_as_itself(v_cs))
	var v_bp: Dictionary = {"script_minions": ["maniac", "poisoner"]}
	check(is_equal_approx(Profiles.minion_walk_rate_as_itself(v_bp), Profiles.minion_walk_rate(v_bp)), "no Changeling: the two rates agree")
	check(Base.changeling_share({"script_minions": ["changeling", "scion"], "evil_count": 2}) > 0.0, "and the Changeling still counts in the stolen-face explanation")
	print("Changeling walk rate: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
