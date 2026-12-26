## Presentation of the game's plain console output, enriched before any UI markup.
## Keeps speech portraits, headers, emphasis and card actions in the native text stack.
extends RefCounted

const C = preload("res://sim/content.gd")
const UITheme = preload("res://ui/theme.gd")
const Formatter = preload("res://ui/text_formatter.gd")
const Renderer = preload("res://ui/rich_text_renderer.gd")
const GameSettings = preload("res://ui/game_settings.gd")
const HintCaption = preload("res://ui/hint_caption.gd")

var formatter = Formatter.new()
var renderer = Renderer.new()
var _speech = RegEx.new()
var _cards = RegEx.new()
var _numbers = RegEx.new()
var _lead = RegEx.new()
## A quoted command, like 'vote yes' or 'go <place>': a quote not inside a word (so not the
## one in "Kiran's") opening one of the game's command verbs. Other quoted words, like the
## 'secret_mod' in a presentation's refusal, are not commands and stay (Codex on #847).
var _command = RegEx.new()
const COMMAND_VERBS = ["accept", "accuse", "apologise", "ask", "board", "bye", "call", "case", "clemency",
	"decline", "declare", "defend", "done", "go", "gossip", "grimoire", "guess", "hear", "help", "listen",
	"lookout", "nominate", "no", "offer", "present", "press", "promise", "records", "roles", "search",
	"sleep", "talk", "tell", "vigil", "vote", "vouch", "wait", "ward", "watch", "withdraw", "yes"]
## The release build has no command line, so the log drops what tells the player to type
## (Steward A14, Michael Dec 4). Tests set it; debug builds keep the hints.
var release: bool = GameSettings.release_ui()
## Card number -> card, for the caption under a role hint (ui/hint_caption.gd; U3). Unset in tests
## that don't need it.
var card_info: Callable
var case_script: Callable   # -> the case's script, for the caption's gifts on it

func _init() -> void:
	var names = PackedStringArray(C.CAST.map(func(n): return n["name"]))
	_speech.compile("^(\\s*)(" + "|".join(names) + "): (\".*)$")
	_cards.compile("\\s*\\[case board: (#[0-9]+(?:, #[0-9]+)*)\\]$")
	_numbers.compile("#([0-9]+)")
	_command.compile("(?<![A-Za-z])'(?:" + "|".join(PackedStringArray(COMMAND_VERBS)) + ")(?:[ <][^']*)?'")
	_lead.compile("^(\\s*)(Present:|Nearby[^:]{0,40}:|Actions:|Around town [a-z ]+:|You (?:spend|keep|search|draw|overhear|step|leave|promise|chalk|sleep|stand|take|lay|excuse|break|go over|think|find)\\b|Dawn breaks|Near the body|Votes to execute [^:]*:|The meeting closes)")

func append_to(label: RichTextLabel, text: String) -> void:
	for line in text.split("\n"):
		if release:
			var kept = for_release(line)
			if kept == null:
				continue
			line = kept
		_append_line(label, line)
		label.add_text("\n")

## A log line as a button-driven player sees it: null drops it. Echoed commands and the typed
## menus go (the conversation's questions, a place's actions, the night's work); otherwise every
## sentence or bracket that names a typed command ('vote yes', 'go <place>', "Type 'help'") is
## cut, and what's left stays: "Nominations are open (6 votes needed of 11)." The apology menu
## keeps its numbered incidents without the command (Steward A14 and #833 A12, Michael Dec 7).
## Speech is never touched.
func for_release(line: String) -> Variant:
	var t = line.strip_edges()
	if line.begins_with("> ") or t.begins_with("(3 questions:"):
		return null
	for menu in MENU_LINES:
		if t.begins_with(menu):
			return null
	# Release builds hide automatic end-of-case dev-log OS paths; testers use More > Save my case
	# log instead (Michael, Dec 9; release audit P1 item 8).
	if t.begins_with("Dev log written:"):
		return null
	if t.begins_with("('apologise <number>': "):
		return line.replace("'apologise <number>': ", "")
	var cut: int = line.find(" (3 questions:")
	if cut >= 0:
		line = line.substr(0, cut)
	if _command.search(line) == null:
		return line
	if _speech.search(line) != null:
		# Speech stays as said; only a bracket after it can name a command ("(You can say ...)").
		var close: int = line.rfind("\"")
		var tail: String = line.substr(close + 1)
		return line.substr(0, close + 1) + _drop_command_brackets(tail) if _command.search(tail) != null else line
	var lead: String = line.substr(0, line.length() - line.strip_edges(true, false).length())
	var kept: PackedStringArray = []
	for unit in _units(line.strip_edges()):
		var u: String = _drop_command_brackets(unit)
		if u.strip_edges() == "" or _command.search(u) != null:
			continue
		kept.append(u.strip_edges())
	var out: String = " ".join(kept)
	if out.strip_edges() == "" and t != "":
		return null
	return lead + out

## Lines that are only a typed menu, dropped whole in the release build.
const MENU_LINES = ["Actions: ", "In conversation: ", "Your turn: ", "Choose your night work: ", "Record privately with "]

## A line in sentence-sized units: a sentence ends at . ! or ? outside brackets, and a
## bracket that closes at the top level ends one too ("(That cost you nothing.) 'accept' ...").
func _units(text: String) -> Array:
	var out: Array = []
	var depth := 0
	var start := 0
	var i := 0
	while i < text.length():
		var ch: String = text[i]
		if ch == "(":
			depth += 1
		elif ch == ")":
			depth = max(depth - 1, 0)
		var at_end: bool = i + 1 >= text.length() or text[i + 1] == " "
		if at_end and ((depth == 0 and ch in [".", "!", "?"]) or (depth == 0 and ch == ")")):
			out.append(text.substr(start, i + 1 - start))
			start = i + 1
		i += 1
	if start < text.length():
		out.append(text.substr(start))
	return out

## Cuts each bracket (one level of nesting) that holds a typed command.
func _drop_command_brackets(text: String) -> String:
	var out: String = text
	var guard := 0
	while guard < 8:
		guard += 1
		var found := false
		var depth := 0
		var open := -1
		for i in range(out.length()):
			if out[i] == "(":
				if depth == 0:
					open = i
				depth += 1
			elif out[i] == ")" and depth > 0:
				depth -= 1
				if depth == 0 and open >= 0:
					var inner: String = out.substr(open, i + 1 - open)
					if _command.search(inner) != null:
						var from: int = open
						while from > 0 and out[from - 1] == " ":
							from -= 1
						out = out.substr(0, from) + out.substr(i + 1)
						found = true
						break
		if not found:
			break
	return out

## A Revenant's curse taking hold stands apart from the lines around it: space above and below, bold
## and bright red. Names and gifts in it keep their own colours and icons (Michael, Dec 22; playtest
## 38229, day 3).
const CURSE_LINE = "a cold wind moans through Vesper's Cross. A Revenant's curse has taken"   # wording approved (Michael, Dec 22)
const CURSE_RED = Color("ff5a4d")

func _append_line(label: RichTextLabel, line: String) -> void:
	if line.begins_with("> "):
		label.add_text("\n")
		_append(label, line, {"enabled": false, "base_color": Color("8a8f99")})
		return
	var cards = _cards.search(line)
	var body = line.substr(0, cards.get_start()) if cards != null else line
	var speech = _speech.search(body)
	if speech != null:
		var speaker = ""
		for person in C.CAST:
			if person["name"] == speech.get_string(2):
				speaker = person["id"]
		label.add_text(speech.get_string(1))
		_icon(label, "art/portraits/" + speaker, 24)
		_append(label, speech.get_string(2) + ": " + speech.get_string(3), {"speaker_id": speaker})
	elif body.begins_with("=== "):
		_icon(label, "ui/moon" if "Night" in body else "ui/wax_seal" if "meeting" in body else "ui/sun", 20)
		_append(label, body.trim_prefix("=== ").trim_suffix(" ==="), {"base_color": UITheme.color("accent"), "bold": true})
	elif CURSE_LINE in body:
		label.add_text("\n")
		_append(label, body, {"base_color": CURSE_RED, "bold": true})
	else:
		if "was killed" in body:
			_icon(label, "ui/raven", 20)
		var lead = _lead.search(body)
		if lead != null:
			_append(label, body.substr(0, lead.get_start(2)))
			_append(label, lead.get_string(2), {"bold": true})
			_append(label, body.substr(lead.get_end(2)))
		else:
			_append(label, body)
	if cards != null:
		label.add_text("  ")
		_icon(label, "ui/cards/card_04", 14)
		var hits = _numbers.search_all(cards.get_string(1))
		for i in range(hits.size()):
			if i > 0:
				label.add_text(", ")
			label.push_meta("card:" + hits[i].get_string(1))
			_append(label, hits[i].get_string(), {"enabled": false, "base_color": Color("8a8f99")})
			label.pop()
		# A role hint's family, as a caption under the line (Michael, Dec 21; playtest 35941, U3).
		var cap: String = HintCaption.for_numbers(hits.map(func(h): return int(h.get_string(1))), card_info, case_script.call() if case_script.is_valid() else null)
		if cap != "":
			label.add_text("\n    ")
			label.push_italics()
			_append(label, cap, {"base_color": Color("8a8f99")})
			label.pop()
	if CURSE_LINE in body:
		label.add_text("\n")

func _append(label: RichTextLabel, text: String, context: Dictionary = {}) -> void:
	var style = {"icon_size": 20}
	style.merge(context, true)
	renderer.append_to(label, formatter.format_text(text, style))

func _icon(label: RichTextLabel, path: String, height: int) -> void:
	var texture = UITheme.tex(path)
	if texture != null:
		label.add_image(texture, 0, height)
		label.add_text(" ")
