## Central registry of RoleDef instances.
##
## Every role in `C.ROLES` is registered here and delegates its simulation, AI, and
## reading-shape hooks to `sim/roles/<role>.gd`.
extends RefCounted

const SeerDef = preload("res://sim/roles/seer.gd")
const WardenDef = preload("res://sim/roles/warden.gd")
const ClerkDef = preload("res://sim/roles/clerk.gd")
const ArchivistDef = preload("res://sim/roles/archivist.gd")
const GravediggerDef = preload("res://sim/roles/gravedigger.gd")
const DowserDef = preload("res://sim/roles/dowser.gd")
const DivinerDef = preload("res://sim/roles/diviner.gd")
const HearthwitchDef = preload("res://sim/roles/hearthwitch.gd")
const MediumDef = preload("res://sim/roles/medium.gd")
const SurveyorDef = preload("res://sim/roles/surveyor.gd")
const LamplighterDef = preload("res://sim/roles/lamplighter.gd")
const NightWatchDef = preload("res://sim/roles/nightwatch.gd")
const WakemanDef = preload("res://sim/roles/wakeman.gd")
const RumormongerDef = preload("res://sim/roles/rumormonger.gd")
const GainsayerDef = preload("res://sim/roles/gainsayer.gd")
const PsychologistDef = preload("res://sim/roles/psychologist.gd")
const VeteranDef = preload("res://sim/roles/veteran.gd")
const MartyrDef = preload("res://sim/roles/martyr.gd")
const SextonDef = preload("res://sim/roles/sexton.gd")
const ChroniclerDef = preload("res://sim/roles/chronicler.gd")
const AugurDef = preload("res://sim/roles/augur.gd")
const MagistrateDef = preload("res://sim/roles/magistrate.gd")
const ExecutorDef = preload("res://sim/roles/executor.gd")
const RegistrarDef = preload("res://sim/roles/registrar.gd")
const DemonDef = preload("res://sim/roles/demon.gd")
const PoisonerDef = preload("res://sim/roles/poisoner.gd")
const BreathstealerDef = preload("res://sim/roles/breathstealer.gd")
const VindictusDef = preload("res://sim/roles/vindictus.gd")
const RevenantDef = preload("res://sim/roles/revenant.gd")
const ScionDef = preload("res://sim/roles/scion.gd")
const ManiacDef = preload("res://sim/roles/maniac.gd")
const ChangelingDef = preload("res://sim/roles/changeling.gd")
const DaykillerDef = preload("res://sim/roles/daykiller.gd")
const MonitorDef = preload("res://sim/roles/monitor.gd")
const ConfessorDef = preload("res://sim/roles/confessor.gd")

static var _defs: Dictionary = {}
static var _initialized: bool = false


static func _ensure_init() -> void:
	if _initialized:
		return
	_initialized = true
	for script in [
		SeerDef, WardenDef,
		ClerkDef, ArchivistDef, GravediggerDef,
		DowserDef, DivinerDef, HearthwitchDef, MediumDef,
		SurveyorDef, LamplighterDef, NightWatchDef, WakemanDef,
		RumormongerDef, GainsayerDef, PsychologistDef, VeteranDef, MartyrDef, SextonDef,
		ChroniclerDef, AugurDef, MagistrateDef, ExecutorDef, RegistrarDef,
		MonitorDef, ConfessorDef,
		DemonDef, PoisonerDef, BreathstealerDef, VindictusDef, RevenantDef, ScionDef, ManiacDef, ChangelingDef, DaykillerDef,
	]:
		var def = script.new()
		_defs[def.id] = def


static func get_def(role_id: String):
	_ensure_init()
	return _defs.get(role_id, null)


static func has_def(role_id: String) -> bool:
	_ensure_init()
	return _defs.has(role_id)


static func all_defs() -> Dictionary:
	_ensure_init()
	return _defs
