## The display faces (Michael, Dec 19): Almendra on the case board's cards, open-licensed, with its
## long-s "ſt" ligature off, in place of Dumbledor, whose licence barred a product; and Pirata One
## for headlines, in place of Elementary Gothic Bookhand.
extends SceneTree

const UITheme = preload("res://ui/theme.gd")

var fails := 0

func check(ok: bool, what: String) -> void:
	if ok:
		print("PASS: ", what)
	else:
		fails += 1
		print("FAIL: ", what)

func _glyphs(font: Font, text: String) -> int:
	var tl := TextLine.new()
	tl.add_string(text, font, 20)
	return TextServerManager.get_primary_interface().shaped_text_get_glyph_count(tl.get_rid())

func _init() -> void:
	check(UITheme.CARD_FONT.begins_with("res://fonts/almendra/"), "the card face is Almendra")
	check(ResourceLoader.exists(UITheme.CARD_FONT), "and its font file is in the project")
	var lic: String = UITheme.CARD_FONT.get_base_dir() + "/OFL.txt"
	check(FileAccess.file_exists(lic) and "SIL Open Font License" in FileAccess.get_file_as_string(lic), "its OFL licence ships beside it (fonts/*.txt is exported)")
	check(not DirAccess.dir_exists_absolute("res://fonts/dumbledor"), "Dumbledor is gone from the project, so it can't ship")
	# One glyph per letter: "Constance" isn't drawn "Conſtance", nor "first" with an fi ligature.
	check(_glyphs(UITheme.card_font(), "Constance") == 9, "no long-s ligature in \"Constance\" (%d glyphs)" % _glyphs(UITheme.card_font(), "Constance"))
	check(_glyphs(UITheme.card_font(), "first") == 5, "nor any other standard ligature")
	var raw := FontFile.new()
	raw.load_dynamic_font(ProjectSettings.globalize_path(UITheme.CARD_FONT))
	check(_glyphs(raw, "Constance") < 9, "(the face does join them by default, so the setting matters)")
	check(UITheme.card_size(16) > 0, "card text sizes against the serif as before")
	# The headline face (Michael, Dec 19): Pirata One, open-licensed, in place of Elementary Gothic Bookhand.
	check(UITheme.HEADLINE_FONT.begins_with("res://fonts/pirata_one/") and ResourceLoader.exists(UITheme.HEADLINE_FONT), "the headline face is Pirata One")
	var hlic: String = UITheme.HEADLINE_FONT.get_base_dir() + "/OFL.txt"
	check(FileAccess.file_exists(hlic) and "SIL Open Font License" in FileAccess.get_file_as_string(hlic), "its OFL licence ships beside it")
	check(UITheme.headline_size(26) > 0, "headlines size against the serif as before")
	print("%d failures" % fails)
	quit(1 if fails > 0 else 0)
