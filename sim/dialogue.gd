## A bounded dialogue composer. Call only AFTER the simulation chooses what to disclose.
## statement is the already-approved factual sentence, retained as canonical content.
## Explicit presence slots permit bounded rephrasing/elision (including lies).
## Bounded forms can phrase a refusal, routine alibi, or reconsideration using authored equivalents;
## their canonical statement is constructed here and never changes the underlying facts.
## Context contains public/expressed delivery cues, never hidden truth or a whole world/NPC.
## memory is owned by one NPC, scoped to the case and listener; no gameplay RNG is used.
extends RefCounted

const Decisions = preload("res://sim/dialogue_decisions.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
const Observations = preload("res://sim/dialogue_observations.gd")
const Contract = preload("res://sim/dialogue_contract.gd")
const C = preload("res://sim/content.gd")
const INTENTS = ["report", "doubted", "friend", "rival", "conceal", "revise", "alibi"]

## Verbal tics: a signature word that reads as character once and as a template by the third
## time. Each entry caps how often the word may be spoken in one scope (a conversation with
## the player, or a town meeting); later uses are removed by the listed rewrites, which are
## ordered from most to least specific. Delivery only: the canonical statement is untouched.
const _ADDRESS = [
	[",\\s+%s,", ","],
	[",\\s+%s(?=[.!?:;\u2014])", ""],
	["\u2014%s\u2014", "\u2014"],
	["(^|(?<=[.!?]\\s))%s,\\s+", "$1"],
	["(^|(?<=[.!?]\\s))%s\u2014", "$1"],
]
const TICS = {
	"isolde": [{"word": "truly", "cap": 1, "rewrites": [
		[",\\s+truly I did,", ","], [",\\s+truly I do,", ","],
		[",\\s+truly,", ","], [",\\s+truly(?=[.!?:;\u2014])", ""],
		["(^|(?<=[.!?]\\s))Truly,\\s+", "$1"], ["\\btruly\\s+(?=[a-z])", ""]]}],
	"odette": [{"word": "miracul\\w*|miracles?", "cap": 1, "rewrites": [
		["(^|(?<=[.!?]\\s))Miraculously( enough)?,\\s+", "$1"], [",\\s+miraculously,", ","],
		["\\band miraculously,\\s+", "and "], ["(^|(?<=[.!?]\\s))Miracles (do happen|never cease)[:\u2014]\\s*", "$1"]]}],
	"edda": [{"word": "dear", "cap": 2, "rewrites": _ADDRESS}, {"word": "love", "cap": 1, "rewrites": _ADDRESS}],
	"agnes": [{"word": "love", "cap": 1, "rewrites": _ADDRESS}, {"word": "dear", "cap": 1, "rewrites": _ADDRESS}],
	"fenwick": [{"word": "my friend", "cap": 2, "rewrites": _ADDRESS}],
	"kiran": [{"word": "Demonologist", "cap": 2, "rewrites": _ADDRESS}],
	"merrin": [{"word": "heaven help (?:us|me)", "cap": 1, "rewrites": [
		["(^|(?<=[.!?]\\s))Heaven help (us|me)[,!]\\s+", "$1"], [",\\s+heaven help (us|me)(?=[,.!?\u2014])", ""]]}],
}

## Start a fresh tic scope (a town meeting). Conversations start one in begin_conversation.
static func begin_scope(memory: Dictionary) -> void:
	memory["tics"] = {}

static func _rx(pattern: String) -> RegEx:
	var re = RegEx.new()
	re.compile(pattern)
	return re

## Remove tics past their cap in this scope. Deterministic; no RNG; returns text unchanged
## for unvoiced speakers or when nothing is over the cap.
static func apply_tics(id: String, text: String, memory: Dictionary) -> String:
	if not TICS.has(id) or text.is_empty():
		return text
	var used: Dictionary = memory.get("tics", {})
	var out: String = text
	for tic in TICS[id]:
		var word: String = tic["word"]
		var finder: RegEx = _rx("(?i)\\b(?:" + word + ")\\b")
		var found: Array = finder.search_all(out)
		if found.is_empty():
			continue
		var allowed: int = maxi(int(tic["cap"]) - int(used.get(word, 0)), 0)
		used[word] = int(used.get(word, 0)) + mini(found.size(), allowed)
		if found.size() <= allowed:
			continue
		# Keep the first `allowed` uses; rewrite the rest of the line.
		var cut: int = 0 if allowed == 0 else found[allowed - 1].get_end()
		var head: String = out.substr(0, cut)
		var tail: String = out.substr(cut)
		for rw in tic["rewrites"]:
			var pattern: String = rw[0]
			if "%s" in pattern:
				pattern = pattern % ("(?i:" + word + ")")
			tail = _rx(pattern).sub(tail, rw[1], true)
		out = _tidy(head + tail)
	memory["tics"] = used
	return out

static func _tidy(s: String) -> String:
	var out: String = _rx(" {2,}").sub(s, " ", true)
	out = _rx(" +(?=[,.!?:;])").sub(out, "", true)
	out = _rx(",(?=[,.!?:;\u2014])").sub(out, "", true)
	out = out.strip_edges()
	# A removed sentence opener leaves a lowercase start.
	var re: RegEx = _rx("(^|(?<!\\.)[.!?]\\s+)([a-z])")
	var res = ""
	var cursor = 0
	for m in re.search_all(out):
		res += out.substr(cursor, m.get_start(2) - cursor) + m.get_string(2).to_upper()
		cursor = m.get_end(2)
	return res + out.substr(cursor)

static func has_voice(id: String) -> bool:	return Voices.VOICES.has(id)

static func whereabouts_intent(event_id: String) -> Dictionary:
	return {"kind": "conceal", "form": "whereabouts", "event_id": event_id,
		"statement": "Where I go at night is my own business."}

static func gift_refusal_intent(event_id: String = "gift_refusal") -> Dictionary:
	return {"kind": "conceal", "form": "gift_refusal", "event_id": event_id,
		"statement": "Whether I have a gift is my own business."}

static func alibi_intent(event_id: String = "alibi:1", when: String = "last night") -> Dictionary:
	return {"kind": "alibi", "form": "alibi", "event_id": event_id, "when": when,
		"statement": "At home all night, same as any honest soul."}

static func reconsideration_intent(argument: String) -> Dictionary:
	return {"kind": "revise", "form": "reconsideration", "event_id": "reconsider:" + argument, "argument": argument,
		"statement": "I didn't put much stock in %s. After all that's happened since... perhaps I should have." % argument}

static func compose(id: String, intent: Dictionary, context: Dictionary, memory: Dictionary) -> Dictionary:
	var delivery = Contract.context(context)
	return Contract.attach(_compose(id, intent, delivery, memory), intent, delivery)

static func _compose(id: String, intent: Dictionary, context: Dictionary, memory: Dictionary) -> Dictionary:
	if intent.get("kind", "") in ["argument", "nomination"] and context.get("decided", false):
		return decision(id, intent, context.get("audience", "player"), memory)
	var kind: String = intent.get("kind", "")
	var statement: String = intent.get("statement", "")
	var result = {"text": statement, "statement": statement, "event_id": intent.get("event_id", ""), "voice": id, "intent": kind, "cue": "", "repeated": false}
	# A generic stonewall still acknowledges an earlier refusal; it does not need a voice pack.
	if not has_voice(id) and kind == "conceal" and intent.get("form", "") in ["whereabouts", "gift_refusal"] and context.get("withholding", false) and not statement.is_empty():
		var event: String = intent.get("event_id", "")
		if not event.is_empty():
			var refusal_key = JSON.stringify([context.get("audience", "player"), kind, event, statement])
			var refusals: Dictionary = memory.get("seen", {})
			result.repeated = refusals.has(refusal_key)
			if result.repeated:
				result.text = "I told you already: " + statement
				result.cue = "repeat"
			refusals[refusal_key] = true
			memory["seen"] = refusals
		return result
	if statement.is_empty() or not has_voice(id) or not kind in INTENTS:
		return result
	# These are authorizations from the caller, not deductions made by the renderer.
	if kind == "friend" and (not context.get("close", false) or str(context.get("subject", "")).is_empty()):
		return result
	if kind == "rival" and (not context.get("rival", false) or str(context.get("subject", "")).is_empty()):
		return result
	if kind == "doubted" and not context.get("challenged", false):
		return result
	if kind == "conceal" and not context.get("withholding", false):
		return result
	if kind == "revise" and not context.get("reconsidered", false):
		return result
	if kind == "alibi" and intent.get("form", "") != "alibi":
		return result
	var audience: String = context.get("audience", "player")
	var event_id: String = intent.get("event_id", "")
	# Include exact content: a changed account is never described as a repetition.
	var identity: Array = [audience, kind, event_id, statement]
	if intent.get("form", "") == "presence": identity.append(intent.get("observation", {}))
	var key = JSON.stringify(identity)
	var seen: Dictionary = memory.get("seen", {})
	var repeated = not event_id.is_empty() and seen.has(key)
	var cue = kind
	# Relationship/reconsideration cues carry meaning; do not replace them with mood.
	if kind == "report":
		if repeated and audience != "town":
			cue = "repeat"
		elif context.get("pressure", 0.0) >= 0.8:
			cue = "pressure"
		elif context.get("trust", 0.5) < 0.3:
			cue = "guarded"
		# The caller identifies the speech act; audience alone is not a question.
		var act: String = context.get("speech_act", "")
		if act in ["answer", "volunteer"] and cue != "repeat":
			cue = ("report" if cue == "report" else cue) + "_" + act
			if cue == "report_" + act and context.get("warm", false): cue += "_warm"
	var counts: Dictionary = memory.get("counts", {})
	var spoken = statement
	if Observations.valid_presence(intent) and intent.observation.scene.source == id:
		var observation: Dictionary = intent.observation
		var shared_scene: bool = context.get("shared_presence", false)
		var template: String = Voices.VOICES[id]["presence_more" if shared_scene else "presence_first"]
		# One formatting operation: inserted display names cannot become new slots.
		if shared_scene:
			spoken = template % [observation.subject]
		elif Voices.VOICES[id].has("target_epithets") and template.count("%s") == 4:
			var epithets: Dictionary = Voices.VOICES[id]["target_epithets"]
			var epithet: String = str(epithets.get(observation.subject_id, "clear as the nose on your face"))
			spoken = template % [observation.subject, observation.place, observation.time, epithet]
		else:
			spoken = template % [observation.subject, observation.place, observation.time]
	var form: String = intent.get("form", "")
	var authored_form = (kind == "conceal" and form in ["whereabouts", "gift_refusal"]) or (kind == "alibi" and form == "alibi") or (kind == "revise" and form == "reconsideration" and not str(intent.get("argument", "")).is_empty())
	if authored_form:
		cue = form
	# A continuing report belongs to an already-open speaker turn. Suppress fresh
	# introductions, but still track the delivered event and per-audience repetition.
	# Relationship labels are caller-approved, not inferred from the report's text.
	if kind == "report" and context.get("flow_position", "standalone") == "continuation":
		var relation: String = context.get("flow_relation", "independent")
		var connective = ""
		if relation in ["development", "contrast", "transition", "correction"]:
			var flow_cue = "flow_" + relation
			var options: Array = Voices.VOICES[id].get(flow_cue, [])
			if not options.is_empty():
				var flow_key = audience + ":" + flow_cue
				connective = options[int(counts.get(flow_key, 0)) % options.size()]
				counts[flow_key] = int(counts.get(flow_key, 0)) + 1
		var parts: Array = []
		if connective != "":
			parts.append(connective)
		parts.append(spoken)
		if audience != "town" and context.get("request_privacy", false):
			var private_lines: Array = Voices.VOICES[id]["private"]
			parts.append(private_lines[int(counts.get(audience + ":private", 0)) % private_lines.size()])
			counts[audience + ":private"] = int(counts.get(audience + ":private", 0)) + 1
		result["text"] = " ".join(PackedStringArray(parts))
		result["cue"] = "flow_" + relation
		result["repeated"] = repeated
		if not event_id.is_empty():
			seen[key] = true
		memory["seen"] = seen
		memory["counts"] = counts
		return result
	if kind == "doubted" and context.get("visual", false) and Voices.VOICES[id].has("doubted_visual"):
		cue = "doubted_visual"
	elif kind == "friend" and context.get("bond_first", false) and Voices.VOICES[id].has("friend_suspected"):
		cue = "friend_suspected"   # an opening that leads into the fear, for a voice whose usual ones don't (Michael, Jan 1)
	var count_key = audience + ":" + cue
	var choices: Array = Voices.VOICES[id][cue]
	var extra: String = choices[int(counts.get(count_key, 0)) % choices.size()]
	# Single replacement, not general string formatting of player/evidence text.
	extra = extra.replace("{subject}", str(context.get("subject", "")))
	var chunks: Array = [extra, _continue_after(extra, spoken)]
	if authored_form:
		var rendered_form: String = extra.replace("{argument}", str(intent.get("argument", "")))
		var when_label: String = str(intent.get("when", "last night"))
		if form == "alibi" and when_label != "" and when_label != "last night":
			rendered_form = rendered_form.replace("last night", when_label)
		chunks = [rendered_form]
	elif kind in ["friend", "rival"]:
		# They own to the friendship first, then say what they fear (Michael, Jan 1; playtest 79944, Isobel on Constance).
		chunks = [extra, statement] if kind == "friend" and context.get("bond_first", false) else [statement, extra]
	elif kind == "report" and intent.get("own_line", false) and not repeated:
		chunks = [spoken]   # written whole in this voice, opening and all (the Gainsayer's)
	# Confidentiality must be requested explicitly and only in private conversation.
	if kind == "report" and audience != "town" and context.get("request_privacy", false):
		var private_lines: Array = Voices.VOICES[id]["private"]
		chunks.append(private_lines[int(counts.get(count_key, 0)) % private_lines.size()])
	result["text"] = " ".join(PackedStringArray(chunks))
	result["cue"] = cue
	result["repeated"] = repeated
	counts[count_key] = int(counts.get(count_key, 0)) + 1
	if not event_id.is_empty():
		seen[key] = true
	memory["seen"] = seen
	memory["counts"] = counts
	return result

## After a lead-in that runs on ("If it helps,", "...but", "Um, yes—"), the statement continues
## the sentence, so its first word takes a small letter (Coroner, playtests 23973 and 51795:
## "If it helps, Last night..."). "I" and names keep their capital.
static func _continue_after(lead: String, statement: String) -> String:
	var l: String = lead.strip_edges()
	if statement.is_empty() or l.is_empty():
		return statement
	var last: String = l[l.length() - 1]
	var runs_on: bool = last in [",", "—", "-"] or (last == last.to_lower() and last != last.to_upper())
	if not runs_on:
		return statement
	var first_word: String = statement.split(" ", false, 1)[0] if statement.contains(" ") else statement
	var bare: String = first_word.rstrip(",.;:!?'’")
	if bare == "I" or bare.begins_with("I'") or bare.begins_with("I’") or _is_name(bare):
		return statement
	return statement[0].to_lower() + statement.substr(1)

static func _is_name(word: String) -> bool:
	for p in C.CAST:
		if str(p["name"]) == word:
			return true
	for r in C.ROLES:
		if str(C.ROLES[r]["name"]) == word:
			return true
	return false

## Compose an uninterrupted NPC turn from already-approved utterances. Nothing here
## chooses disclosures or infers relationships from content. "preceded" means the caller
## has already put spoken material (such as a role claim) in the same speaker turn.
## Each result remains a distinct speech event with its exact statement and event ID.
static func compose_turn(id: String, intents: Array, context: Dictionary, memory: Dictionary, preceded: bool = false) -> Array:
	var results: Array = []
	var previous: Dictionary = {}
	var subjects: Array = []
	for i in range(intents.size()):
		var approved: Dictionary = intents[i]
		var cues: Dictionary = context.duplicate()
		cues["flow_position"] = "continuation" if preceded or i > 0 else "opening"
		cues["flow_relation"] = approved.get("relation", "independent")
		# Only adjacent, caller-approved direct presence claims with identical
		# scene/time/source/predicate may share a referent. Never cross a contrast,
		# correction, repeated subject, unstructured line, or separate speaker turn.
		var shared = Observations.same_presence(previous, approved) and cues["flow_relation"] in ["independent", "continuation", "development"]
		if shared and approved.observation.subject_id in subjects: shared = false
		if not shared: subjects = []
		cues["shared_presence"] = shared
		if shared: cues["flow_relation"] = "same_scene"
		if Observations.valid_presence(approved): subjects.append(approved.observation.subject_id)
		# A request for confidentiality belongs at the end of the turn, not after
		# each individual reading. Standalone compose() retains its existing behavior.
		cues["request_privacy"] = context.get("request_privacy", false) and i == intents.size() - 1
		var delivery: Dictionary = approved.duplicate()
		delivery.erase("relation")
		results.append(compose(id, delivery, cues, memory))
		previous = approved
	return results

## Immediate exchange continuity is deliberately separate from cross-day delivery memory.
## Start a fresh scope when a new talk opens, but keep seen reports/decisions intact.
static func begin_conversation(memory: Dictionary) -> void:
	memory["conversation"] = {"last_action": "", "last_subject": "", "asked_about": {}}
	begin_scope(memory)

## Record only the player's expressed action, never hidden reasons, trust, or alignment.
## Called after the NPC has actually spoken a reply to the player.
static func record_exchange(memory: Dictionary, action: String, subject_id: String = "") -> void:
	var current: Dictionary = memory.get("conversation", {})
	if current.is_empty():
		return # A scripted response outside a player conversation has no continuity scope.
	current["last_action"] = action
	current["last_subject"] = subject_id
	if action == "opinion" and subject_id != "":
		var asked: Dictionary = current.get("asked_about", {})
		asked[subject_id] = asked.get(subject_id, [])
		current["asked_about"] = asked
	memory["conversation"] = current

## Whether an answer about `subject_id` holds only what was already said of them in this conversation (Michael,
## Dec 27; playtest 54667). `said`: its statements and what the player learned from it. Kept for the next time.
static func said_before(memory: Dictionary, subject_id: String, said: Array) -> bool:
	var current: Dictionary = memory.get("conversation", {})
	if current.is_empty():
		return false
	var asked: Dictionary = current.get("asked_about", {})
	var again: bool = asked.has(subject_id)
	var known: Array = asked.get(subject_id, [])
	var fresh: Array = said.filter(func(x): return x not in known)
	asked[subject_id] = known + fresh
	current["asked_about"] = asked
	memory["conversation"] = current
	return again and fresh.is_empty()

## Returns a rhetorical relationship, not an assessment of the prior evidence.
static func exchange_cue(memory: Dictionary, action: String, subject_id: String = "") -> String:
	var current: Dictionary = memory.get("conversation", {})
	if current.is_empty():
		return ""
	var last_action: String = current.get("last_action", "")
	var last_subject: String = current.get("last_subject", "")
	if action == "gift" and last_action == "challenge_gift":
		return "gift_after_challenge"
	if action == "opinion" and subject_id != "":
		if last_subject == subject_id and last_action == "accusation":
			return "opinion_after_accusation"
		if current.get("asked_about", {}).has(subject_id):   # at any point in this conversation (Michael, Dec 27)
			return "opinion_again"
	return ""

## When an opinion was already refused, a repeated question should not launch
## the same boilerplate again. This renders the SAME refusal, not a new judgment.
static func repeated_opinion_refusal(id: String, subject_name: String, cue: String, original: String) -> String:
	if cue != "opinion_again" or not has_voice(id):
		return original
	return str(Voices.VOICES[id].get("conversation_opinion_refusal_again", original)).replace("{subject}", subject_name)

## A full alternate first-reveal sentence, selected only when the underlying
## disclosure logic has ALREADY approved the gift being named.
static func gift_reveal(id: String, role_name: String, cue: String) -> String:
	if cue != "gift_after_challenge" or not has_voice(id):
		return ""
	var template: String = Voices.VOICES[id].get("conversation_gift_after_challenge", "")
	return template.replace("{role}", role_name)

## Prefix an approved opinion after a prior spoken exchange about that SAME
## person. Never infer a stance from the prose or the subject's real role.
static func contextualize(id: String, statement: String, cue: String, subject_name: String) -> String:
	if not has_voice(id):
		return statement
	if not cue in ["opinion_after_accusation", "opinion_again"]:
		return statement
	var phrase: String = Voices.VOICES[id].get("conversation_" + cue, "")
	if phrase.is_empty():
		return statement
	return phrase.replace("{subject}", subject_name) + " " + statement

## Render a bounded single-slot or slotless voice line while preserving the canonical statement.
## Never accesses world/NPC state or RNG; returns fallback verbatim for unvoiced IDs.
## One of several generic wordings for a line no voice of its own covers, picked the way voice
## variants are (the speaker, the key and the slots; deterministic), so two speakers drawing the
## same generic line say it differently (Michael, Dec 20: "at least one variant for each"). Pass
## the result as say_voiced's fallback.
static func variant(id: String, key: String, options: Array, slots: Dictionary = {}) -> String:
	if options.is_empty():
		return ""
	return str(options[hash(id + ":" + key + str(slots)) % options.size()])


static func voice_line(id: String, key: String, fallback: String, slots: Dictionary = {}) -> String:
	if not has_voice(id):
		return fallback
	var entry = Voices.VOICES[id].get(key, "")
	# A key may hold variants: the speaker and the slots pick one, the same way every time
	# (deterministic). The speaker is in the pick so two people saying the same thing don't draw
	# the same wording (playtest 58715; Michael, Dec 20).
	if entry is Array:
		entry = entry[hash(id + ":" + key + str(slots)) % entry.size()] if not entry.is_empty() else ""
	var template: String = str(entry)
	if template.is_empty():
		return fallback
	var out: String = template
	for slot in slots:
		out = out.replace("{" + str(slot) + "}", str(slots[slot]))
	return out

## The simulation has already approved this descriptor. Never pass private decision logs.
static func decision(id: String, approved: Dictionary, audience: String, memory: Dictionary) -> Dictionary:
	return Contract.attach(Decisions.render(id, approved, audience, memory), approved, {"audience": audience})
