## The Changeling walks, but never as itself (Michael, Dec 12, Muse #7): a glimpse of someone
## points at "they are a Minion out walking" only by the script's other walking Minions; the
## Changeling's share goes to the stolen-face explanation instead (changeling_share).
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
	var with_cl: float = Profiles.minion_walk_rate({"script_minions": ["changeling", "poisoner"]})
	var without: float = Profiles.minion_walk_rate({"script_minions": ["brute", "poisoner"]})
	check(is_equal_approx(with_cl, roundf(1000.0 * (0.5 + 0.5 * ordinary)) / 1000.0), "Changeling and Poisoner: only the Poisoner's half walks as itself (%.3f)" % with_cl)
	check(is_equal_approx(without, 1.0), "Brute and Poisoner: both walk (%.3f)" % without)
	var only_cl: float = Profiles.minion_walk_rate({"script_minions": ["changeling", "scion"]})
	check(is_equal_approx(only_cl, ordinary), "Changeling and Scion: a Minion is out as itself no more than anyone (%.3f)" % only_cl)
	check(Base.changeling_share({"script_minions": ["changeling", "scion"], "evil_count": 2}) > 0.0, "and the Changeling still counts in the stolen-face explanation")
	print("Changeling walk rate: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
