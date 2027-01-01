## Learning resources, layer 1 (BACKLOG "Learning resources", [decided: direction]): the
## mechanics terms that the text formatter marks with a tooltip, and the tooltips on UI
## controls. One registry, so the later field manual (layer 2) reads the same words.
## Wording approved by Michael, Nov 18.
extends RefCounted

## Each term: id, label, aliases (as in TextTerms.register_term) and a tooltip.
## Common words match only capitalized, so ordinary prose ("a ward of the parish") is left alone.
const MECHANICS = [
	{"id": "on_the_block", "label": "On the Block", "aliases": [{"text": "on the block"}],
		"tooltip": "On the Block: the person the town will hang at the day's end, unless a later nomination draws more votes. A tie clears the block."},
	# Shown as "Lookout" (Michael, Nov 29); the ID stays "vigil", and old logs' "vigil" still links.
	{"id": "vigil", "label": "Lookout", "aliases": [{"text": "Lookout", "case_sensitive": true}, {"text": "lookout", "case_sensitive": true},
		{"text": "Vigil", "case_sensitive": true}, {"text": "vigil", "case_sensitive": true}],
		"tooltip": "Lookout: you spend the night watching one block. You only see if its residents leave home. You do not see people arrive on this block from elsewhere."},
	{"id": "ward", "label": "Ward", "aliases": [{"text": "Ward", "case_sensitive": true}],
		"tooltip": "Ward: Once per case, you chalk a warding sigil at someone's door. If anyone tries to kill them that night, the kill fails and you learn that an attack came to that door."},   # Michael, Nov 29; "an attack", since a Hexer or a Maniac can be stopped too (Dec 21)
	{"id": "call_on", "label": "Call on", "aliases": [{"text": "Call on", "case_sensitive": true}],
		"tooltip": "Call on: ask one person at the meeting to share what they haven't said. They may still hold back, and a refusal is noted."},
	{"id": "clemency", "label": "Clemency", "aliases": [{"text": "Clemency"}],
		"tooltip": "Clemency: once per case, you cancel a nomination as it is made. The one you spare trusts you more; the others judge you by what they think of them."},
	{"id": "trace", "label": "Trace", "aliases": [{"text": "Trace", "case_sensitive": true}, {"text": "Traces", "case_sensitive": true}],
		"tooltip": "Trace: something the killer left at the scene. A token names two places and a scent names three; it points at whoever frequents them."},
	{"id": "speech", "label": "Speech", "aliases": [{"text": "Speech", "case_sensitive": true}],
		"tooltip": "Speech: what someone said, whether a claim, an opinion, an accusation or an alibi. Easy to say, so it weighs least."},
	{"id": "circumstantial", "label": "Circumstantial", "aliases": [{"text": "Circumstantial", "case_sensitive": true}, {"text": "circumstantial", "case_sensitive": true}],
		"tooltip": "Circumstantial: what others report having seen or read, and the traces at a scene. It weighs more than talk, less than what you saw yourself."},
	{"id": "concrete", "label": "Concrete", "aliases": [{"text": "Concrete", "case_sensitive": true}],
		"tooltip": "Concrete: what you witnessed yourself, items that name their owner, and the Town Hall's records."},
	{"id": "night_order", "label": "Night order", "aliases": [{"text": "night order"}],
		"tooltip": "Night order: walkers set out, then the gifts give their readings, then the Demon kills. So a reading from the night someone died was taken while they lived."},
	{"id": "trait_privacy", "label": "Privacy", "aliases": [{"text": "Privacy", "case_sensitive": true}],
		"tooltip": "Privacy: how readily they talk about their own affairs."},
	# Michael, Dec 19 (Gossip renamed Discretion and inverted, Dec 18).
	{"id": "trait_discretion", "label": "Discretion", "aliases": [{"text": "Discretion", "case_sensitive": true}],
		"tooltip": "Discretion: how reluctant they are to share information they've heard from and about others."},
	{"id": "trait_confidence", "label": "Confidence", "aliases": [{"text": "Confidence", "case_sensitive": true}],
		"tooltip": "Confidence: how firmly they hold their views once formed."},
	{"id": "trait_insight", "label": "Insight", "aliases": [{"text": "Insight", "case_sensitive": true}],
		"tooltip": "Insight: how hard they are to sway with a weak argument."},
	{"id": "trait_composure", "label": "Composure", "aliases": [{"text": "Composure", "case_sensitive": true}],
		"tooltip": "Composure: how much their face gives away."},
	# Burdens (Michael, Nov 21: approved).
	{"id": "burden", "label": "Burden", "aliases": [{"text": "Burden", "case_sensitive": true}, {"text": "Burdens", "case_sensitive": true},
		{"text": "burden", "case_sensitive": true}, {"text": "burdens", "case_sensitive": true}],
		"tooltip": "Burden: something that weighs on a townsperson, on top of their gift. The script lists the possible burdens and how many are in play. A hidden burden's holder doesn't know they carry it."},
	# The Ill-Omened board marker's tooltip is the burden's rules text (Michael, Nov 21).
	# Only the marker's own phrase: an "omen" in someone's speech is just a word (Michael,
	# Nov 29: Merrin's "I cannot carry this omen alone" linked to the burden).
	{"id": "omen", "label": "Ill-Omened", "aliases": [{"text": "omen claimed by", "case_sensitive": true}],
		"tooltip": "Ill-Omened: The holder must claim this burden when nominated. If they are executed after claiming, every good person is poisoned that night. The evil team knows who the Ill-Omened is."},
]

## The words with an exact meaning in the roles' rules text, for the script sheet alone (Michael, Jan 1: "add keyword linking/tooltips where
## appropriate"): what matches (a pattern), the tooltip, and its page in the Diabologue. Anywhere else these are ordinary words.
## Entranced and Undetectable are Michael's words (Jan 1); the rest follow the Diabologue's glossary.
const SCRIPT_TERMS = [
	{"words": "Night Walker", "page": "guide:night_walking", "tip": "Night Walker: leaves home at night to use an ability, so others may see them out."},
	{"words": "[Nn]ight 0", "page": "guide:game_flow", "tip": "Night 0: the night before you arrive."},
	{"words": "[Pp]oisoned", "page": "guide:poisoned", "tip": "Poisoned: a character whose ability doesn't work correctly, without them knowing."},
	{"words": "Silenced", "page": "guide:silenced", "tip": "Silenced: unable to speak, share information, nominate or defend oneself, but still able to vote."},
	{"words": "Entranced", "page": "guide:entranced", "tip": "Entranced: while Entranced, a character does not learn, see or remember anything. It lasts only while they answer the summons."},
	{"words": "Undetectable", "page": "guide:undetectable", "tip": "Undetectable: while Undetectable, a character cannot be seen by normal night sight or by abilities such as the Night Watch's gift or the Demonologist's Lookout."},
	{"words": "haunts", "page": "guide:workplaces_haunts", "tip": "Haunt: a favorite place a character frequents when not working."},
	{"words": "traces", "page": "mechanic:trace", "tip": "Trace: something the killer left at the scene. A token names two places and a scent names three; it points at whoever frequents them."},
	{"words": "totem", "page": "guide:searching", "tip": "Totem: you can find it by searching the place where it's hidden."},
	{"words": "register", "page": "guide:glossary", "tip": "Register: how a character appears to a gift that reads alignment, role or Demonhood."},
	{"words": "alignment", "page": "guide:alignments", "tip": "Alignment: whether a character is Good or Evil."},
]

## Mistaken (Michael, Nov 19): the honest-failure label for a reading. Its tooltip names
## only the causes this town's script allows (ReadingChallenges.game_honest_causes), so it
## is built per game: TextTerms.set_honest_causes.
const MISTAKEN = {"id": "mistaken", "label": "Mistaken", "aliases": [{"text": "Mistaken", "case_sensitive": true}]}
const CAUSE_NAMES = {"poison": "poison", "delusion": "delusion", "red_herring": "a Red Herring", "marked": "a Marked soul"}

## The Mistaken tooltip for these causes (ReadingChallenges.HONEST_CAUSES ids, in order).
static func mistaken_tip(causes: Array) -> String:
	var names: Array = []
	for c in causes:
		if CAUSE_NAMES.has(c):
			names.append(CAUSE_NAMES[c])
	var head = "Mistaken: a reading that was wrong but honestly told."
	if names.is_empty():
		return head + " Nothing in this town can fool a gift."
	var listed: String = names[0] if names.size() == 1 else "%s or %s" % [", ".join(PackedStringArray(names.slice(0, names.size() - 1))), names[-1]]
	return head + " Something fooled the gift; in this town that could be %s." % listed

## Tooltips for action buttons, by the start of the button's label; the first match wins, so a
## longer label goes above a shorter one it starts with. Wording edited and approved by Michael,
## Dec 22 (playtest_inputs/tooltips_2026-12-22), who also chose which buttons stay bare. The rule
## for those: the label says it all, with no hidden cost.
const CONTROLS = [
	["Nominate on case", "Nominate them on this filed case. The town hears it before the vote."],
	["Nominate on another case", "Choose a different filed case to nominate on."],
	# The day.
	["Find", "Show their block on the map. This spends nothing."],
	["Visit", "Spend the phase on this block. You can't move to a different block until next phase."],
	["Examine", "Look closer at this block. Does not commit you to spend the phase there."],
	["Wait", "Pass the phase without doing anything."],
	["Listen to the gossip", "Learn a mix of random unsourced information. Spends the current phase."],
	["Check the Town Hall records", "Learn two roles, one of which is in play. Spends the phase. 3 uses per case."],
	["Search", "Search this place for traces or information about haunts. Spends the phase."],
	# A conversation.
	["Ask about others", "Ask what they make of the case or of someone, or whether they've heard of a gift. Costs a question."],
	["Ask about", "Ask what their gift is, or whether they hold a particular one. Costs a question."],
	["Offer", "Offer to use your Apparatus to help them, or offer an apology."],
	["Ask where they were", "Ask where they were at a given time, and whom they saw. Costs a question."],
	["Ask them to use their gift", "Ask them to aim their gift where you choose tonight. Costs a question."],
	["Ask why they suspect", "Ask for the reason they only hinted at in the meeting. Costs a question."],
	["Present a card", "Ask them to answer or opine on a piece of evidence. Costs a question."],
	["Watch", "Agree to keep a lookout on them tonight."],
	["Promise", "Give your word. They will trust you less if you break the promise."],
	["Name someone", "Choose whom to name in your answer."],
	["Tell them what your Lookout saw", "Share that night's sighting as your answer."],
	["a lookout on someone you suspect", "Promise to watch whomever they name tonight."],
	["Without a card", "Go ahead without showing a card."],
	# The meeting and the vote.
	["Finish the count", "Skip ahead to the vote's result."],
	["Update case", "Open the Workshop to revise your case before presenting it."],
	["File a case against", "Open the Workshop with a case against them already begun."],
	["Press a card from case", "Choose a card from the case before the town to put to them."],
	["Press them with a card", "Choose any card that gives them something to answer."],
	# The night.
	["Keep your word: ward", "Spend your ward on the door you promised. One use per case."],
	["Keep your word: lookout", "Watch the block you promised to watch. You see who leaves their homes in the night."],
	# The case closed.
	["The grim reveal", "Watch the reveal of who everyone truly was, again."],
	["Show every lie", "List every lie told this case, and why, in the log."],
	["Show who told whom what", "List what was said to whom this case, in the log."],
	["Let the town speak", "Let the next townsperson have their say. It costs you nothing."],
	["Nominate", "Put someone forward to be hanged. The town then votes."],
	["Close the meeting", "End the meeting, once the town has fallen quiet."],
	["Vote to execute", "Your vote counts like anyone's."],
	["Vote to spare", "Your vote counts like anyone's."],
	["Present a case about them", "Put one filed case about the nominee to the town before the vote. It doesn't use your Present."],
	["Invoke Clemency", "Cancel this nomination. Once per case; the one you spare trusts you more."],
	["Keep a lookout on", "Watch one block tonight: you see its residents leave home."],
	["Ward", "Sign a door tonight so the Demon cannot kill there. Once per case."],
	["Sleep", "Spend the night at home."],
	["Present a case…", "Put a filed case to the whole town. Once per meeting."],
	["Call on", "Ask someone to share anything they haven't told the town: a reading, a night sighting, or something they've heard. It isn't an accusation. Once per meeting."],
	["Take back a case", "Withdraw a case you've presented, in public. If the town still thinks it wrong at dawn, it may cost you some of their trust."],
	["Show the grimoire", "See who everyone truly was."],
]

## Tooltips the screens set themselves: buttons outside the action pane, and labels that mean
## different things in different places ("Talk to Agnes"). Wording as above (Michael, Dec 22).
## The Workshop's mouse and key shortcuts: [what you do, what it does]. The Workshop's "?" shows them,
## and the Diabologue's Workshop page lists the same ones (tools/test_workshop_menu.gd compares them).
## Approved by Michael, Dec 23.
const WORKSHOP_SHORTCUTS = [
	["Double-click a card in your case", "open the tool it came from, or start a link"],
	["Right-click a card", "see everything you can do with it"],
	["Right-click a string", "cut it"],   # asked for and approved by Michael, Dec 26
	["Drag a card out to the left", "take it out of the Workshop"],
	["Shift + drag", "select several cards; drag one to move them all"],
	["Delete", "take out the cards you’ve selected"],
	["Drag the background", "move around"],
	["Mouse wheel", "zoom in or out"],
	["Click a marker at the edge", "go to the cards it points to"],
	["Esc", "cancel a link, or clear your selection"],
]

const TIPS = {
	# Title, new case and script editor.
	"title_tutorial": "Play a short, guided first case.",
	"title_archive": "A record of every case you've finished.",   # Michael, Dec 23
	"archive_play_again": "Deal this case again, with the same number, script and Storyteller. A newer version of the game may play it differently.",   # Michael, Dec 23
	"town_size": "Seven townsfolk is the gentler start. Ten is the full town, with two minions.",
	"start_blocked": "Fix the script's errors first.",
	"role_filter": "Show only roles with this tag.",
	"script_reset": "Throw away your changes and start again from The Usual Sinners.",
	# The top bar and the More menu.
	"town_tab": "The town: where you are now.",
	"case_board": "Every card you've gathered, laid out by day, place and person.",
	"apparatus": "Your tools, how they work, and how many uses of each are left.",
	"roles": "The script: every gift, burden, minion and demon that may be in play.",
	"help": "Open the Diabologue: the in-game Wiki.",
	"more_new_case": "Leave this case and set up a new one. Progress will be lost!",
	"more_sidebar": "Show or hide the cards selection by the text log.",
	"more_suspicions": "Record whom you think the Demon and the Minion(s) are.",
	"more_manual": "The in-game Wiki.",
	"more_save_log": "Save a record of this case to a file, to send with playtest notes.",
	"more_main_menu": "Return to the title screen. Progress will be lost!",
	# The day.
	"travel": "Go to this block. Spends the phase.",
	"talk_chosen": "Walk over and talk to them. Spends the phase.",
	"talk_busy": "They're talking with someone else.",
	"talk_here": "Talk to them. Spends the phase.",
	"talk_busy_here": "They're talking with someone else. Try them later.",
	"talk_across": "Approach them and start a conversation. Spends the phase.",
	"go_to_scene": "Go to the scene of the killing. You can search it once you're there. Spends the phase.",
	# Townsfolk and profile.
	"tab_claims": "Everything you've heard them say.",
	"tab_about_them": "What others have said about them.",
	"profile_card_link": "Click to find this card on the case board. Right-click for more.",
	"log_card_link": "Open this card on the case board.",
	# Conversation pickers.
	"apologise": "Make amends for this. Costs a question.",
	# The meeting.
	"say_evil": "Tell the town you think the hanged soul was evil. The town remembers who said what.",
	"say_good": "Tell the town you think the hanged soul was good. The town remembers who said what.",
	"circle_person": "Click to see their profile.",
	"speech_next": "Click to go on.",
	# The reveal and the cutscenes.
	"reveal_skip": "Skip the rest of the reveal.",
	"reveal_details": "The day-by-day record of whom each case and claim swayed.",
	"cutscene_skip": "Skip the rest of this scene. (Esc does the same.)",
	# Your suspicions, confirmations and settings.
	"guess_kind": "Your private guess at which kind they are. The town never sees it.",
	"one_demon_kind": "This script has only one kind.",
	"guess_confirm": "Lock in your guesses. You can change the Demon only twice a case.",
	"guess_skip": "Close without changing your guesses.",
	"guess_dont_ask": "Stop this opening after each meeting. You can still open it from the More menu.",
	"dont_ask": "You can turn this back on in More > Settings.",
	"ui_scale": "Make every word and button larger or smaller.",
	"reduced_motion": "Reduce animations on the map, scene changes and character portraits.",
	# The case board.
	"view_places": "Who was seen where, laid out by place and day.",
	"view_statements": "What people have said and what the town has done: claims, readings, accusations, nominations, hangings and deaths.",   # approved (Michael, Dec 26)
	"nominations_open": "Show or hide everything said and done during each nomination.",   # approved (Michael, Dec 26)
	"filter_kinds": "Show only the kinds of card you tick.",
	"filter_people": "Show only cards about the people you tick.",
	"filter_places": "Show only cards about the places you tick.",
	"show_hidden": "Also show the cards you've hidden.",
	"day_before": "The day before.",
	"day_after": "The day after.",
	"fit_day": "Fit the whole of this day on screen.",
	"fit_selection": "Zoom to the cards you've selected.",
	"whole_case": "Fit every day of the case on screen.",
	"dock_cards": "A list of every card, to search and sort.",
	"dock_profile": "The chosen person's profile, as a panel you can move.",
	"where_question": "Choose whose movements, and on which day.",
	"where_place": "Choose the place to check.",
	"where_person": "Show their profile.",
	# The Case Workshop.
	"add_circumstantial": "See how someone has behaved (votes, nominations and more) and add it to your case as one card.",   # approved by Michael, Dec 22
	"circ_face": "See how this person has behaved.",   # the Circumstantial Evidence panel: approved by Michael, Dec 22
	"circ_toward": "Show only what they did toward one person.",
	"circ_kind": "Show or hide these.",
	"circ_item": "Include this in the card.",
	"circ_tick": "Tick everything the filters are showing.",
	"circ_clear": "Untick everything the filters are showing.",
	"circ_add": "Put what's ticked into your case as one card.",
	"circ_change": "Open the panel to choose what this card holds.",
	"circ_card": "How they've behaved, as one card. It adds a little weight to a case that already gives grounds to suspect them.",
	"circ_orphan": "Link this card to a premise that accuses them.",
	"open_trace_solver": "Open the Trace Solver: match each night's traces to who could have left them, then add the chain to your case.",
	"undo_remove": "Bring back what you last removed or cleared.",   # approved by Michael, Dec 22
	"tab_new": "Start another case in its own tab.",   # approved by Michael, Dec 23
	"tab_close": "Close this tab. A filed case stays filed, and Filed cases opens it again.",   # approved by Michael, Dec 23
	"tab_duplicate": "Copy this case into a new tab. The copy isn't filed.",   # approved by Michael, Dec 23
	"filed_cases": "Every case you've filed. Click one to open it in a tab.",   # approved by Michael, Dec 23
	"clear_workshop": "Take every card off this tab. Filed cases stay filed, and Undo brings it all back.",   # approved by Michael, Dec 22 and 23
	"solver_tools": "Tools that gather evidence into one card for your case.",   # approved by Michael, Dec 22
	"all_cards": "Zoom out to show every card in the Workshop.",
	"fit_case": "Zoom to the case you've selected.",
	"file_case": "File this case so you can present it at the meeting. Filing again after a change updates it.",
	"card_open": "Open the tool that made this card, to look closer or change it.",   # approved by Michael, Dec 23
	"was_there": "A Hot reading says the Demon was at the same place as the Augur. Name who you think it was.",   # approved by Michael, Dec 23
	"workshop_shortcuts": "Mouse and key shortcuts for the Workshop.",   # approved by Michael, Dec 23
	"assumed_away": "Put this away. Its tab opens it again.",   # approved by Michael, Dec 23
	"card_link": "Link this card to another: click here, then on the card it bears on.",
	"cut_string": "Right-click to cut this string.",   # approved by Michael, Dec 26
	"unmerge": "Split this back into its two cards.",
	"doubt_report": "Doubt the report, rather than the reading it contradicts.",
	"why_not_mistaken": "Nothing in this script could have fooled this reading.",
	"why_not_delusional": "This script has no Delusional burden.",
	"why_not_relayed": "Only for the reading itself, not how it was passed on.",
	# The Diabologue and the tutorial.
	"replay_tutorial": "Close the Diabologue and play the guided first case again.",
	"notes_again": "The short notes on minions, traces, burdens and guesses will each come up once more.",   # approved by Michael, Dec 26
	"note_drag": "Drag to move this note.",
}

## The tooltip for a button labelled `text`, or "". A prefix matches only as whole words, so
## the role "Warden" in a picker no longer takes the Ward tooltip (Michael, Dec 20, tooltip catalog).
static func control_tip(text: String) -> String:
	for pair in CONTROLS:
		var head: String = pair[0]
		if text.begins_with(head) and (text.length() == head.length() or not _is_letter(text[head.length()])):
			return pair[1]
	return ""


static func _is_letter(ch: String) -> bool:
	return ch.to_lower() != ch.to_upper()
