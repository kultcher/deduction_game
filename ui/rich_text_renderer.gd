## Styled spans -> native RichTextLabel operations. Append-only; balances only its own
## pushes so callers can wrap a passage in an existing card link, bold or italic style.
extends RefCounted

const Pages = preload("res://ui/wiki/wiki_pages.gd")
const InlineIcons = preload("res://ui/inline_icons.gd")
var icons = InlineIcons.new()

func append_to(label: RichTextLabel, spans: Array, card_number: int = 0) -> void:
	for span in spans:
		label.push_font_size(span["font_size"])
		if span.get("bold", false):
			label.push_bold()
		var hint: String = span["tooltip"]
		if not hint.is_empty():
			label.push_hint(hint)
		var id: String = span["entity_id"]
		var linked := Pages.has_term_page(id)
		if linked:
			label.push_meta({"manual_id": id, "card": card_number}, RichTextLabel.META_UNDERLINE_ON_HOVER, hint)
		var texture = icons.texture(span["icon_path"], span.get("surface", "dark"), span["icon_size"])
		if texture != null:
			var height: int = span["icon_size"]
			var width = maxi(1, roundi(height * float(texture.get_width()) / texture.get_height()))
			label.add_image(texture, width, height, icon_color(span), INLINE_ALIGNMENT_CENTER, Rect2(), null, false, hint)
			label.add_text("\u00a0")
		label.push_color(text_color(span))
		label.add_text(span["text"]) # add_text treats brackets and BBCode-looking input literally.
		label.pop()
		if linked:
			label.pop()
		if not hint.is_empty():
			label.pop()
		if span.get("bold", false):
			label.pop()
		label.pop()

## The same opacity rule can be used by the later custom board/list renderers.
static func text_color(span: Dictionary) -> Color:
	var color: Color = span["color"]
	color.a *= span["opacity"]
	return color

static func icon_color(span: Dictionary) -> Color:
	return Color(1, 1, 1, span["opacity"])
