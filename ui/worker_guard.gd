## Keeps the screen off the game while a command runs on main.gd's worker thread (Argon, Dec 27): a read then can catch a list
## half changed, and crash Godot. Anything that runs every frame waits for the command (`running`). A view that has to be drawn
## meanwhile, as when the window is resized, shows itself as it was when the command began (`stands_in`), and is drawn properly
## once it's done.
extends RefCounted

static var _main: WeakRef = null
static var _views: Dictionary = {}     # instance id -> true, for every view that has asked
static var _was: Dictionary = {}       # instance id -> where it was in the picture, in pixels
static var _picture: Texture2D = null  # the screen as the command began
static var _stale: Dictionary = {}     # instance ids to draw again after

## The main screen, as it opens.
static func watch(m) -> void:
	_main = weakref(m)

## Whether a command is on the worker thread now.
static func running() -> bool:
	var m = _main.get_ref() if _main != null else null
	return m != null and m._worker_thread != null

## Just before the worker starts: keeps the screen as it is.
static func starts(screen: Viewport) -> void:
	_was = {}
	_picture = null
	var seen: Vector2 = screen.get_visible_rect().size
	if DisplayServer.get_name() == "headless" or seen.x <= 0.0 or seen.y <= 0.0:   # nothing to see, or a minimised window (Argon on #1583)
		return
	var image: Image = screen.get_texture().get_image()
	if image == null or image.is_empty():
		return
	_picture = ImageTexture.create_from_image(image)
	var px: Vector2 = Vector2(image.get_size()) / seen
	for id in _views.keys():
		var view = instance_from_id(id)
		if view == null:
			_views.erase(id)
		elif view.is_visible_in_tree() and view.get_viewport() == screen:
			var r: Rect2 = view.get_global_rect()
			_was[id] = Rect2(r.position * px, r.size * px)

## First in every _draw that reads the game or the solver: true while a command runs, when the view has been drawn as it was (or left
## empty, if it wasn't on screen) and must read nothing.
static func stands_in(view: Control) -> bool:
	var id: int = view.get_instance_id()
	_views[id] = true
	if not running():
		return false
	_stale[id] = true
	if _picture != null and _was.has(id):
		view.draw_texture_rect_region(_picture, Rect2(Vector2.ZERO, view.size), _was[id])
	return true

## The command is done.
static func done() -> void:
	_picture = null
	_was = {}
	for id in _stale:
		var view = instance_from_id(id)
		if view != null:
			view.queue_redraw()
	_stale = {}
