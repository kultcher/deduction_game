## Keeps the screen off the game while a command runs on main.gd's worker thread (Argon, Dec 27): a read then can catch a list
## half changed, and crash Godot. Anything that runs every frame waits for the command (`running`). A picture that has to be drawn
## anyway, as when the window is resized, waits for the command where it is (`settle`): slower, but never wrong.
extends RefCounted

static var _main: WeakRef = null

## The main screen, as it opens.
static func watch(m) -> void:
	_main = weakref(m)

## Whether a command is on the worker thread now.
static func running() -> bool:
	var m = _main.get_ref() if _main != null else null
	return m != null and m._worker_thread != null

## Returns once nothing is running: first in every _draw that reads the game.
static func settle() -> void:
	if running():
		_main.get_ref()._join_worker()
