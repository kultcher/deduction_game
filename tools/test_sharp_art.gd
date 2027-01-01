## Shrunk UI art on big screens (Michael, Nov 27 and Dec 29): it holds more pixels at 1440p and 4K, keeps its size in the
## layout, and is exactly what it always was at 1080p and below.
extends SceneTree

const UITheme = preload("res://ui/theme.gd")
const GameSettings = preload("res://ui/game_settings.gd")

var checks := 0
var fails := 0

func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: ", what)

## The four kinds of shrunk art: a plaque, an icon, a menu icon in its box, and a big frame.
func arts() -> Array:
	return [UITheme.nine("ui/plaque_cream", 34, [11, 9, 11, 9], [14, 5, 14, 5]).texture, UITheme.tex("ui/roles/seer", 0.1),
		UITheme.tex("ui/roles/seer", 0.06, UITheme.ROLE_MENU_BOX), UITheme.nine("ui/frame_titled", 320, [30, 46, 30, 30]).texture]

func sizes(of: Array) -> Array:
	return of.map(func(t): return t.get_size())

func pixels(of: Array) -> Array:
	return of.map(func(t): return t.get_image().get_size())

## The art at a density, made from nothing.
func fresh(screen_scale: float) -> Array:
	UITheme.set_density(screen_scale)
	UITheme._cache.clear()
	UITheme._nine_cache.clear()
	return arts()

func _initialize() -> void:
	var kept: Array = arts()
	var small: Array = sizes(kept)
	var data: Array = kept.map(func(t): return t.get_image().get_data())
	check(pixels(kept) == small.map(func(v): return Vector2i(v)), "at 1080p art holds the pixels it's shown at %s" % str(pixels(kept)))
	check(small[0].y == 34 and small[2] == Vector2(UITheme.ROLE_MENU_BOX), "a plaque is as tall as asked, and a menu icon fills its box")

	var big: Array = fresh(2.0)   # 4K
	check(sizes(big) == small, "4K leaves every size in the layout alone %s" % str(sizes(big)))
	check(UITheme.nine("ui/plaque_cream", 34, [11, 9, 11, 9], [14, 5, 14, 5]).get_minimum_size() == Vector2(28, 10), "and a button's smallest size")
	check(pixels(big)[0].y == 68 and pixels(big)[2] == UITheme.ROLE_MENU_BOX * 2, "a plaque and a menu icon hold twice the pixels %s" % str(pixels(big)))
	check(pixels(big)[3].y == int(UITheme.tex("ui/frame_titled").get_height()), "a frame stops at the pixels its art has")
	# The dead's grey plaque is cut where the living's is, whatever the screen (Codex on #1791).
	var grey: StyleBox = UITheme.grey_nine("ui/plaque_cream", 34, [11, 9, 11, 9])
	var living: StyleBox = UITheme.nine("ui/plaque_cream", 34, [11, 9, 11, 9])
	check(grey.texture.get_size() == living.texture.get_size() and pixels([grey.texture]) == pixels([living.texture]), "a grey plaque is the living one's size, with its pixels (%s, %s)" % [grey.texture.get_size(), pixels([grey.texture])])
	var mid: Array = fresh(1.3333)   # 1440p
	check(sizes(mid) == small and pixels(mid)[0].y == 45, "a plaque holds a third more at 1440p")
	for scale in [1.0, 0.8333]:   # 1080p, and the Steam Deck's 1280 x 800
		check(fresh(scale).map(func(t): return t.get_image().get_data()) == data, "at %.2f every pixel is as it always was" % scale)

	# Art already on the screen is made again when the window changes. Only a real renderer can swap a texture's picture, so
	# this part needs a screen: xvfb-run godot --path . --script res://tools/test_sharp_art.gd
	if DisplayServer.get_name() != "headless":
		var shown: Array = fresh(1.0)
		UITheme.grey_nine("ui/plaque_cream", 34, [11, 9, 11, 9])
		UITheme.set_density(2.0)
		check(pixels([UITheme.grey_nine("ui/plaque_cream", 34, [11, 9, 11, 9]).texture])[0].y == 68, "the grey copies with it")
		check(pixels(shown) == pixels(big) and sizes(shown) == small, "art on the screen sharpens when the window grows")
		UITheme.set_density(1.0)
		check(shown.map(func(t): return t.get_image().get_data()) == data, "and goes back when it shrinks")

	# The window drives it, once: a second call to the settings doesn't listen twice.
	GameSettings._fit_art(root)
	check(is_equal_approx(UITheme._density, clampf(ceilf(root.get_final_transform().get_scale().x * 3.0 - 0.02) / 3.0, 1.0, 4.0)), "the density follows the window")
	UITheme.set_density(1.0)

	# A long map zoom makes hundreds of sizes, and the list of what to make again stays short.
	for i in range(1500):
		UITheme.tex("ui/plaque_cream", 0.2 + i * 0.0004)
	check(UITheme._shrunk.size() <= UITheme.TEX_CACHE_MAX * 2, "the list of shrunk art stays bounded (%d)" % UITheme._shrunk.size())
	print("Sharp art: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
