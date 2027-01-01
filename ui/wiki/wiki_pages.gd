## Public reference pages. The caller supplies only the role IDs printed on the script.
## Guide articles (ui/wiki/guide_defs.gd) are listed and resolved here too, but
## they are not terms: nothing links them from ordinary game text.
extends RefCounted

const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const TextTerms = preload("res://ui/text_terms.gd")
const GuideDefs = preload("res://ui/wiki/guide_defs.gd")
const PAGE_ROOT = "res://ui/wiki/pages"

var _terms = TextTerms.new()
var _script_roles: Array
var _include_drafts: bool
var _links = RegEx.create_from_string("\\[([^\\]\\n]+)\\]\\(([a-z_]+:[a-z0-9_]+)\\)")
var _separators = RegEx.create_from_string("[^\\p{L}\\p{N}\\p{M}]+")

func _init(script_roles: Array = [], include_drafts: bool = false) -> void:
	_script_roles = script_roles.duplicate()
	_include_drafts = include_drafts

func ids() -> PackedStringArray:
	var result := PackedStringArray()
	var named := {}   # role and burden titles: a mechanic with the same name is its marker
	for id in _terms.ids(["role", "secret"]):
		if has_term_page(id):
			result.append(id)
			named[_terms.lookup(id).label] = true
	for id in _terms.ids(["mechanic"]):
		# The Ill-Omened board marker's term (mechanic:omen) shares the burden's name and rules:
		# one page, the burden's (Herald, after #677). Its page() still resolves for links.
		if not named.has(_terms.lookup(id).label):
			result.append(id)
			named[_terms.lookup(id).label] = true
	for guide in GuideDefs.GUIDES:
		# Guide titles must not repeat a term page's title (the test forbids it).
		if not named.has(guide.title):
			result.append("guide:" + guide.id)
			named[guide.title] = true
	return result

## The table of contents: each section is {id, title, number, thumb, landing, children},
## and each child {id, title, number, children}. Term pages an "auto" entry gathers carry
## no number: they're a list in that page, not chapters of the book.
func toc() -> Array:
	var listed: Array = []
	for section in GuideDefs.CONTENTS:
		listed.append(section.page)
		_collect_listed(section.children, listed)
	var result: Array = []
	var index := 0
	for section in GuideDefs.CONTENTS:
		index += 1
		var node := _toc_node(section.page, str(index), section.children, listed)
		node["thumb"] = section.get("thumb", "")
		node["landing"] = section.get("landing", true)
		result.append(node)
	return result

func _collect_listed(children: Array, listed: Array) -> void:
	for child in children:
		if child is String:
			listed.append(child)
		elif child.has("page"):
			listed.append(child.page)
			_collect_listed(child.get("children", []), listed)

func _toc_node(id: String, number: String, children: Array, listed: Array) -> Dictionary:
	var entry := page(id)
	var node := {"id": id, "title": entry.get("title", id), "number": number, "children": []}
	var index := 0
	for child in children:
		if child is Dictionary and child.has("auto"):
			for auto_id in _auto_pages(child.auto, listed):
				node.children.append({"id": auto_id, "title": page(auto_id).title, "number": "", "children": []})
			continue
		index += 1
		var child_id: String = child if child is String else child.page
		var grandchildren: Array = [] if child is String else child.get("children", [])
		node.children.append(_toc_node(child_id, "%s.%d" % [number, index], grandchildren, listed))
	return node

## Term pages by kind, by title. "terms" is every mechanic the contents names nowhere else.
func _auto_pages(kind: String, listed: Array) -> Array:
	var result: Array = []
	for id in ids():
		var entry := page(id)
		var wanted := false
		match kind:
			"gifted": wanted = entry.category == "role" and entry.team == "Townsfolk"
			"minions": wanted = entry.category == "role" and entry.team == "Minion"
			"demons": wanted = entry.category == "role" and entry.team == "Demon"
			"burdens": wanted = entry.category == "secret"
			"terms": wanted = entry.category == "mechanic" and id not in listed
		if wanted:
			result.append(id)
	result.sort_custom(func(a, b): return page(a).title.naturalnocasecmp_to(page(b).title) < 0)
	return result

## The sections above a page, outermost first: [{id, title}]. Empty for an unlisted page.
func trail(id: String) -> Array:
	var path: Array = []
	for node in toc():
		if _find_trail(node, id, path):
			return path
	return []

func _find_trail(node: Dictionary, id: String, path: Array) -> bool:
	if node.id == id:
		return true
	path.append({"id": node.id, "title": node.title})
	for child in node.children:
		if _find_trail(child, id, path):
			return true
	path.pop_back()
	return false

## A page's own children in the contents.
func children_of(id: String) -> Array:
	for node in toc():
		var found := _find_node(node, id)
		if not found.is_empty():
			return found.children
	return []

func _find_node(node: Dictionary, id: String) -> Dictionary:
	if node.id == id:
		return node
	for child in node.children:
		var found := _find_node(child, id)
		if not found.is_empty():
			return found
	return {}

## Call with an ID returned by TextTerms. People and retired burdens have no page.
static func has_term_page(id: String) -> bool:
	return id.begins_with("role:") or id.begins_with("mechanic:") or (
		id.begins_with("secret:") and id.trim_prefix("secret:") in C.SECRET_MOD_LIST)

func page(id: String) -> Dictionary:
	if id.begins_with("guide:"):
		return _guide_page(id)
	var term: Dictionary = _terms.lookup(id)
	if term.is_empty() or not has_term_page(id):
		return {}
	var content_id: String = term.content_id
	var result := {
		"id": id, "title": term.label, "category": term.kind, "icon_path": term.icon_path,
		"aliases": term.aliases, "description": term.tooltip, "tags": PackedStringArray(),
		"team": "", "kind": "", "marked": false, "red_herring": false, "on_script": false,
		"prose": read_prose(id),
	}
	match term.kind:
		"role":
			var role = C.role_def(content_id)
			result.description = ScriptDef.rules_text(content_id)
			result.team = "Townsfolk" if role.align == "good" else ("Minion" if role.minion else "Demon")
			result.kind = role.kind
			for tag in role.tags:
				if ScriptDef.TAG_NAMES.has(tag):
					result.tags.append(ScriptDef.TAG_NAMES[tag])
			result.marked = role.marked_registers
			result.red_herring = role.red_herring_registers
			result.on_script = content_id in _script_roles
		"secret":
			result.description = ScriptDef.rules_text(content_id)
	return result

## Guide articles carry no role data: the blurb is the description, the prose
## file is the article. Unknown guide IDs resolve to nothing, like unknown terms.
func _guide_page(id: String) -> Dictionary:
	for guide in GuideDefs.GUIDES:
		if "guide:" + str(guide.get("id", "")) == id:
			return {
				"id": id, "title": guide.title, "category": "guide", "icon_path": "",
				"aliases": guide.get("aliases", []), "description": guide.get("blurb", ""),
				"tags": PackedStringArray(), "team": "", "kind": "", "marked": false,
				"red_herring": false, "on_script": false, "prose": read_prose(id),
			}
	return {}

## Paths mirror the registry ID without putting a colon in Windows filenames.
func read_prose(id: String, include_all: bool = false) -> String:
	var path := "%s/%s.txt" % [PAGE_ROOT, id.replace(":", "/")]
	if not FileAccess.file_exists(path):
		return ""
	return shown(FileAccess.get_file_as_string(path).replace("\r\n", "\n").strip_edges(), _include_drafts or include_all)

## An article's words as this build shows them: one marked DRAFT on its first line stays out of a release.
static func shown(prose: String, drafts: bool) -> String:
	return "" if prose.get_slice("\n", 0) == "DRAFT" and not drafts else prose

func link_matches(prose: String) -> Array[RegExMatch]:
	return _links.search_all(prose)

func search(query: String) -> Array[Dictionary]:
	var needle := _normalize(query)
	var titles: Array[Dictionary] = []
	var details: Array[Dictionary] = []
	for id in ids():
		var entry := page(id)
		if needle.is_empty() or _matches(entry.title, needle):
			titles.append(entry)
			continue
		var matching_alias := false
		for alias in entry.aliases:
			if _matches(alias if alias is String else alias.text, needle):
				matching_alias = true
				break
		var prose := _links.sub(entry.prose.trim_prefix("DRAFT\n"), "$1", true)
		if matching_alias or _matches(entry.description + "\n" + prose, needle):
			details.append(entry)
	# A title that starts with the query outranks one that merely contains it ("The Trace Solver").
	var starts: Array[Dictionary] = titles.filter(func(entry): return _normalize(entry.title).begins_with(needle))
	var inside: Array[Dictionary] = titles.filter(func(entry): return not _normalize(entry.title).begins_with(needle))
	starts.sort_custom(_by_title)
	inside.sort_custom(_by_title)
	details.sort_custom(_by_title)
	starts.append_array(inside)
	starts.append_array(details)
	return starts

func _normalize(value: String) -> String:
	return _separators.sub(value.to_lower(), " ", true).strip_edges()

func _matches(value: String, needle: String) -> bool:
	return (" " + _normalize(value)).contains(" " + needle)

static func _by_title(a: Dictionary, b: Dictionary) -> bool:
	var order: int = a.title.naturalnocasecmp_to(b.title)
	return order < 0 if order != 0 else a.id < b.id