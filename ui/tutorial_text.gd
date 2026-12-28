## Everything the tutorial's narrator says, in Michael's words (Dec 26): don't reword a line without him. Each key is a step's id in
## ui/tutorial_steps.gd:
## COACH is the narrator panel's text as the step begins; REASON is the one line on a
## greyed-out button or a refused command during that step. A step with no COACH
## entry keeps the last note on screen; a step without a REASON uses DEFAULT_REASON.
extends RefCounted

const SKIP_LABEL := "Skip tutorial"
const SKIP_CONFIRM_TEXT := "End tutorial? Your progress won't be saved."
const SKIP_OK_LABEL := "Ok"
const SKIP_CANCEL_LABEL := "Cancel"
const CONTINUE_LABEL := "Continue"
const END_TUTORIAL_LABEL := "Hide note"   # hides the note; the tutorial carries on (Michael, Dec 11)
const DEFAULT_REASON := "Not yet: the tutorial will come to it."   # approved by Michael, Dec 26
## On buttons and commands turned off for the whole tutorial: the ward, Clemency, searching a
## place and the daily guess (tutorial_beats.md §1).
const OFF_REASON := "Not in this first case. You'll meet it later."   # DRAFT prefix dropped (Michael, Dec 20)

const SHOW_LABEL := "Show note"     # brings a hidden window back (Michael, Dec 26)
const BACK_LABEL := "Back"          # from a hint to the list of them

## Optional hints: once a step's note has been read, the window offers these, each on a button (Michael, Dec 26, who approved the words). They ask
## what to think about and never say who. tools/test_tutorial_walkthrough.gd checks that the case still says what they lean on.
const HINTS := {
	"d3": [
		{"ask": "What did my lookouts show?", "say": "The Demon has to walk to its victim's block to kill. On the first night, only Howell left the Market, and Bartholomew died on the Docks. On the second, nobody left Chapel Hill, and Nisha died on the Square. Who does that rule out, and who's left?"},
		{"ask": "Can I trust Desmond's claim?", "say": "Howell claimed the Clerk, and said that either Desmond or Greta was the Magistrate. Greta is the Gravedigger, so he was really vouching for Desmond. Why would the Poisoner do that?"},
		{"ask": "What do Constance's readings mean?", "say": "Once you've heard all of Constance's readings, compare the first with the last. She checked Desmond and Agnes both times, but got a No and then a Yes. Howell could only have poisoned her while he was alive. Which reading can you trust?"},
	],
}

const COACH := {
	# ---- Before day 1: the script ---------------------------------------------------------
	"welcome": "A Demon hides among the townsfolk of Vesper's Cross, killing by night. Your goal is to find it and see it hanged while there are still townsfolk left to save. This first case walks you through three days.",
	"win_lose": "Hang the Demon and you (and the good townsfolk) win. If the Demon kills enough good townsfolk, or still lives after 6 days, evil wins.",
	"script": "The Roles button opens the script. It lists every gift that may be in play: the town's Gifts, the Minions and the Demon. Each role has an ability that helps whoever has that role gain information or disrupt the other team.",
	"script_2": "Each role is only assigned to one townsfolk per game, and not every role on it is dealt. Later cases bring bigger scripts with more possible roles, and a new class of special modifiers called burdens.",

	# ---- Day 1 ----------------------------------------------------------------------------
	"d1_morning": "The town is split into blocks. Each phase you go somewhere and do one thing there, usually talking to a townsfolk or searching the area. Agnes, the priest, has something to tell you: find her at the chapel and talk to her.",
	"d1_talk": "Each conversation allows you to ask three questions. Ask about her gift, then about the others. Each person has pre-existing relationships with other townsfolk, and haunts, where they like to go when they aren't working.",
	"d1_promise": "Agnes wants your help: a promise is free, and keeping it earns trust. Agree to watch Howell tonight.",
	"d1_traits": "You learned something of Agnes' nature: a trait. Traits shape how people judge what they hear and how willing they are to share information.",
	"d1_afternoon": "The afternoon is yours. Talk to anyone you like. Remember: don't take anything at face value. Anyone can lie, and some abilities can even cause a reading shared honestly to be wrong.",
	"d1_evening": "Evenings, the tavern trades gossip, some of it second-hand. Go and listen. Tavern gossip is unsourced so you can't build a case on it, but it can sometimes turn up useful leads.",
	"d1_meeting": "The town meets each evening to decide if anyone will be executed that day. For now, let the town speak: someone will soon put a name forward.",
	"d1_nomination": "A nomination puts someone on trial. Hear the case for and against, then cast your vote. The most votes puts them on the block.",
	"d1_meeting_end": "The votes are in. A tie clears the block, and at the first meeting there's often not enough information to confidently hang anyone. Close the meeting when you're ready.",
	"d1_guesses": "On anyone's profile you can note your guess at their role.",
	"d1_night": "At night you keep a Lookout on one block, and see who leaves home there. You promised Agnes, so follow through: watch the Market, where Howell lives.",

	# ---- Day 2 ----------------------------------------------------------------------------
	"d2_dawn": "The Demon leaves its home to kill by night. Someone didn't wake. Note that other roles can also leave their homes at night.",
	"d2_morning": "You saw Howell out last night, but the role he claimed, Clerk, does not leave their home at night. You should follow up on this inconsistency, but he's deep in talk with Greta: people talk to each other, and can be busy. Go to the Town Hall instead.",
	"d2_records": "The Town Hall's records narrow which gifts are in play. Each one names two gifts: one is in play, and the other isn't. Set this beside what you heard at the tavern: a Warden was mentioned. If that is true, then no one has the Lamplighter role this game.",
	"d2_afternoon": "Find Howell. He isn't in sight, but he's often at the tavern. Ask him about last night.",
	"d2_talk": "Ask Howell where he was last night. Your Lookout ability saw him leave home.",
	"d2_talk_rest": "Howell says he stayed home, though your Lookout saw him leave. Use your remaining questions if you'd like, then leave the conversation.",
	"d2_board": "Everything you've learned is on the Case Board. There's something suspicious going on with Howell, so it's time to build a case against him.",
	"d2_board_sections": "The Case Board is divided into 2 sections: Places & Sightings for where everyone was, and Statements for claims, readings, nominations, votes, and deaths.",
	"d2_board_add": "Here on the Market on the first night are your lookout reading on Howell and his claim that he stayed home. Double-click or right-click each one to add this evidence to the Case Workshop.",
	"d2_board_drawer": "Click and drag the Case Workshop pullout on the right to open the Case Workshop at least half way.",
	"d2_workshop_premise": "This is a Premise — the claim your case argues. Click its fields to select Howell and 'is evil'.",
	"d2_workshop_link": "Click 'Link' on each evidence card you added and connect them to the premise card. (You can also double-click on a card to start drawing a link from it.)",
	"d2_workshop_badge": "This badge shows how strong your case would seem to an ordinary townsperson. Hovering over it can give you some insight into why the case is rated that way.",
	"d2_workshop_file": "File the case. We'll present it later, during the meeting.",
	"d2_board_statements": "Let's look at the Statements board next.",
	"d2_evening": "Here you can see everyone's claims, readings, and statements. When you're done, return to the town map and finish the evening.",
	"d2_meeting": "Hear the town, then nominate Howell and put your case to them.",
	"d2_vote": "Pay attention to how the town votes. Evil will usually avoid voting against their own if they can, but they'll often vote with the town to maintain their cover.",
	"d2_counter_nom": "Howell has nominated Nisha in return, trying to shift suspicion onto her. Notice the difference: the Night Watch walks at night by duty, while the Clerk never leaves home. He claimed the Clerk, yet your lookout saw him go out. There's nothing else that would cause someone with his role to go out at night, so he must be lying.",
	"d2_hanging": "Howell is dead. We can be confident that he was lying, but not all executions are so clean cut. You, and the town, will get it wrong sometimes, and sometimes you won't learn if the people you executed were good or evil until the case ends.",
	"d2_night": "Constance has been quiet. She's shared no readings, and claimed her gift only in private, if at all. Keep a lookout on Chapel Hill tonight and see if she goes out.",

	# ---- Day 3 ----------------------------------------------------------------------------
	"d3_greta": "Constance stayed home, so it's impossible for her to be the Demon. Greta is waving you down with news from her gift. Hear her out before starting your day.",
	"d3_greta2": "This all but confirms our suspicion: Howell was evil, but not the Demon. It also means we can likely trust Greta as she appears to be telling the truth.",
	"d3": "The rest is yours. Your own lookouts are always true; what others say they saw can be made up. Find the Demon and see it hanged. Crime scenes can be searched too: the Diabologue explains how.",
	"d3_reset": "That was the wrong person. The day begins again: think it over and try once more.",
	# Only when evil wins with nobody hanged since the checkpoint (Michael, Dec 28).
	"d3_unhanged_reset": "The Demon was never hanged, and the town is lost. The day begins again: think it over and try once more.",
	"end": "Congratulations! The Demon is dead and the town is saved. Try playing the \"Lesser Evils\" script next. It expands on this tutorial's role list, and adds some new complications to the mix. Good luck!",
}

const REASON := {
	"d1_morning": "Talk to Agnes this morning.",
	"d1_talk": "Ask Agnes about her gift first.",
	"d1_talk_rest": "Finish your questions with Agnes before leaving.",
	"d1_promise": "Agree to keep a lookout on Howell tonight.",
	"d1_afternoon": "The Town Hall comes tomorrow.",
	"d1_evening": "Listen to the gossip at the tavern tonight.",
	"d1_meeting": "Let the town make its nominations first.",
	"d1_nomination": "Hear the nominations and cast your vote first.",
	"d1_meeting_end": "Close the meeting when the town has finished.",
	"d1_night": "Keep your lookout on the Market tonight.",
	"d2_morning": "Howell is busy. Go to the Town Hall this morning.",
	"d2_records": "Read the Town Hall's records.",
	"d2_afternoon": "Find Howell at the tavern this afternoon.",
	"d2_talk": "Ask Howell about last night.",
	"d2_board": "Open the Case board first.",
	"d2_board_sections": "Read this note and press Continue first.",
	"d2_board_add": "Add Howell's alibi for the first night and your lookout reading on him to the Case Workshop.",
	"d2_board_drawer": "Open the Case Workshop pullout at least half way.",
	"d2_workshop_premise": "Set the premise to 'Howell is evil' first.",
	"d2_workshop_link": "Link both of Howell's cards from the first night to the premise first.",
	"d2_workshop_badge": "Review the badge note and press Continue.",
	"d2_workshop_file": "File the case against Howell first.",
	"d2_board_statements": "Switch to the Statements board first.",
	"d2_meeting": "Nominate Howell with your case.",
	"d2_counter_nom": "Hear the vote on Nisha and close the meeting.",
	"d2_night": "Keep your lookout on Chapel Hill tonight.",
	"d3_greta": "Hear Greta out first — she has something important to share.",
}
