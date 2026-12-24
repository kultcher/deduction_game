## Whose saved things these are. Profiles are coming (Michael, Dec 23: "Per-user profiles are coming,
## and cases will belong to one"); until then there's one, "default". Anything kept per profile takes
## its folder from here, by the profile's id, never its name, so a profile can be renamed.
extends RefCounted

const ROOT := "user://profiles"
const DEFAULT_ID := "default"

static func current_id() -> String:
	return DEFAULT_ID

## A folder of the current profile's, such as "user://profiles/default/archive".
static func folder(what: String, profile_id: String = "") -> String:
	return "%s/%s/%s" % [ROOT, profile_id if profile_id != "" else current_id(), what]
