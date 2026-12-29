## The 15-cast VN portraits and their five expressions, shared by the daytime conversation
## view and the meeting's courtroom stage (meeting plan M3a, section 5.1). Presentation
## only: callers pass a public expression cue, never hidden game state.
extends RefCounted

const UITheme = preload("res://ui/theme.gd")

const EXPRESSIONS = ["neutral", "warm", "harsh", "concerned", "sorrowful"]
## Temporarily disconnected (Michael, Dec 8): expression cues still arrive, but every VN
## portrait stays on its neutral face until this is switched back on. The paper puppets in the
## conversation view do show them, by moving their own pieces (Michael, Dec 24).
## An export leaves the expression pictures out while this is off (release size; Michael, Dec 29).
## Before switching it on, take their two folders off every exclude_filter in export_presets.cfg.
const EXPRESSION_SWITCHING_ENABLED = false
const CONSTANCE_EXPRESSIONS = {
	"warm": "res://assets/art/portrait_expression_poc/constance-warm-v1.png",
	"harsh": "res://assets/art/portrait_expression_poc/constance-harsh-v2.png",
	"concerned": "res://assets/art/portrait_expression_poc/constance-worried-v1.png",
	"sorrowful": "res://assets/art/portrait_expression_poc/constance-sorrowful-v1.png",
}


## The papercraft portraits (Michael, Nov 22): each person's neutral face. Their other
## expressions are still the older art until papercraft ones exist; switching to them is
## temporarily disconnected above. The older neutral faces were deleted on Dec 6 (Michael:
## "delete the unused portraits").
const PAPER_DIR = "res://assets/art/portraits_paper/%s.webp"


## The head and shoulders at full size, for a scene that shows one large: the same picture as
## art/portraits/, which is only 440 px tall (tools/art/small_portraits.py makes both).
const LARGE_DIR = "res://assets/art/portraits_large/%s.webp"

static func large(id: String) -> Texture2D:
	return load(LARGE_DIR % id) if ResourceLoader.exists(LARGE_DIR % id) else UITheme.tex("art/portraits/" + id)


## The portrait for `id` wearing `expression` (falls back to neutral, then the small portrait).
static func texture(id: String, expression: String = "neutral") -> Texture2D:
	var fallback: Texture2D = UITheme.tex("art/portraits/" + id)
	if not EXPRESSION_SWITCHING_ENABLED or expression not in EXPRESSIONS:
		expression = "neutral"
	if expression == "neutral" and ResourceLoader.exists(PAPER_DIR % id):
		return load(PAPER_DIR % id)
	var path: String = CONSTANCE_EXPRESSIONS.get(expression, "") if id == "constance" else "res://assets/art/cast_expressions/%s/%s-v1.png" % [id, expression]
	if ResourceLoader.exists(path):
		return load(path)
	if expression != "neutral":
		return texture(id, "neutral")
	return fallback
