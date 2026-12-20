## Everything the tutorial's narrator says, in one place for Michael's wording pass.
## Every line here is a placeholder (DRAFT). Each key is a step's id in ui/tutorial_steps.gd:
## COACH is the narrator panel's text as the step begins; REASON is the one line on a
## greyed-out button or a refused command during that step. Delete a COACH entry to show no
## panel for that step; a step without a REASON uses DEFAULT_REASON.
extends RefCounted

const SKIP_LABEL := "Skip tutorial"
const SKIP_CONFIRM_TEXT := "End tutorial? Your progress won't be saved."
const SKIP_OK_LABEL := "Ok"
const SKIP_CANCEL_LABEL := "Cancel"
const CONTINUE_LABEL := "Continue"
const END_TUTORIAL_LABEL := "Hide note"   # hides the note; the tutorial carries on (Michael, Dec 11)
const DEFAULT_REASON := "DRAFT: Not yet: the tutorial will come to it."
## On buttons and commands turned off for the whole tutorial: the ward, Clemency, searching a
## place and the daily guess (tutorial_beats.md §1).
const OFF_REASON := "Not in this first case. You'll meet it later."   # DRAFT prefix dropped (Michael, Dec 20)

const COACH := {
	# ---- Before day 1: the script ---------------------------------------------------------
	"welcome": "DRAFT: A Demon hides among these townsfolk, killing by night. Find it and see it hanged before evil wins. This first case walks you through three days.",
	"win_lose": "DRAFT: Hang the Demon and the town wins. If the Demon outlasts the town, evil wins.",
	"script": "DRAFT: Roles opens the script. It lists every gift that may be in play: the town's gifts, the Minions and the Demon. Not every role on it is dealt: here the Lamplighter isn't. Later cases bring bigger scripts, and burdens.",

	# ---- Day 1 ----------------------------------------------------------------------------
	"d1_morning": "DRAFT: The town is split into blocks. Each phase you go somewhere and do one thing there. Agnes, the priest, has something to tell you: find her at the chapel and talk to her.",
	"d1_talk": "DRAFT: Agnes wants your help: a promise is free, and keeping it earns trust. A talk is three questions. Ask about her gift, then about the others. Each person also has haunts, where they like to be.",
	"d1_promise": "DRAFT: Agnes wants your help: a promise is free, and keeping it earns trust. Agree to watch Hollis tonight.",
	"d1_traits": "DRAFT: You learned something of their nature: a trait. Traits shape how people judge what they hear.",
	"d1_afternoon": "DRAFT: The afternoon is yours. Talk to anyone you like: Hollis, perhaps. Anyone can lie, and a reading can be wrong.",
	"d1_evening": "DRAFT: Evenings, the tavern trades gossip, some of it second-hand. Go and listen.",
	"d1_meeting": "DRAFT: The town meets each evening. Let the town speak: someone will soon put a name forward.",
	"d1_nomination": "DRAFT: A nomination puts someone on trial. Hear the case for and against, then cast your vote. The most votes puts them on the block.",
	"d1_meeting_end": "DRAFT: The votes are in. A tie clears the block, and the first meeting often hangs no one. Close the meeting when you're ready.",
	"d1_guesses": "DRAFT: On anyone's profile you can note your guess at their role. It costs nothing.",
	"d1_night": "DRAFT: At night you keep a lookout on one block, and see who leaves home there. You promised Agnes: watch the Market, where Hollis lives.",

	# ---- Day 2 ----------------------------------------------------------------------------
	"d2_dawn": "DRAFT: The Demon kills by night. Someone didn't wake.",
	"d2_morning": "DRAFT: You'd like a word with Hollis, but he's deep in talk with Greta: people talk to each other, and can be busy. Go to the Town Hall instead.",
	"d2_records": "DRAFT: The Town Hall's records narrow which gifts are in play. Set this beside what you heard at the tavern.",
	"d2_afternoon": "DRAFT: Find Hollis. He isn't in sight, but he's often at the tavern. Ask him about last night.",
	"d2_talk": "DRAFT: Ask Hollis where he was last night. Your lookout saw him leave home.",
	"d2_talk_rest": "DRAFT: Hollis says he stayed home, though your lookout saw him leave. Use your remaining questions if you'd like, then leave the conversation.",
	"d2_board": "DRAFT: Everything you've learned is on the case board. Open the Case board to build your case against Hollis.",
	"d2_board_sections": "DRAFT: The case board is divided into 3 sections: Places & sightings for where everyone was, Statements for claims and readings, and Process for nominations, votes, and deaths.",
	"d2_board_add": "DRAFT: Here on the Market on the first night are your lookout reading on Hollis and his claim that he stayed home. Double-click or right-click each one to add this evidence to the Case Workshop.",
	"d2_board_drawer": "DRAFT: Click and drag the Case Workshop pullout on the right to open the Case Workshop at least half way.",
	"d2_workshop_premise": "DRAFT: This is a premise — the claim your case argues. Click its fields to select Hollis and 'is evil'.",
	"d2_workshop_link": "DRAFT: Click 'Link' on each evidence card you added and connect them to the premise card.",
	"d2_workshop_badge": "DRAFT: This badge shows how well the evidence fits your case according to a neutral test juror. Hover over it to see the details.",
	"d2_workshop_file": "DRAFT: File the case. We'll present it later during the meeting.",
	"d2_board_statements": "DRAFT: Let's look at the Statements board next.",
	"d2_evening": "DRAFT: Here you can see everyone's claims, readings, and statements. When you're done, return to the town map and finish the evening.",
	"d2_meeting": "DRAFT: Hear the town, then nominate Hollis and put your case to them.",
	"d2_vote": "DRAFT: Watch whom the town trusts. Even the evil may vote against their own.",
	"d2_counter_nom": "DRAFT: Hollis has nominated Nisha in return, trying to shift suspicion onto her. Notice the difference: the Night Watch walks at night by duty, while the Clerk never leaves home. He claimed the Clerk, yet your lookout saw him go out. His claim and his walk don't fit.",
	"d2_night": "DRAFT: Constance has been quiet. She's shared no readings, and claimed her gift only in private, if at all. Keep a lookout on Chapel Hill tonight and see if she goes out.",

	# ---- Day 3 ----------------------------------------------------------------------------
	"d3_greta": "DRAFT: Greta is waving you down with news from her gift. Hear her out before starting your day.",
	"d3": "DRAFT: The rest is yours. Your own lookouts are always true; what others say they saw can be made up. Find the Demon and see it hanged. Crime scenes can be searched too: the Diabologue explains how.",
	"d3_reset": "DRAFT: That was the wrong person. The day begins again: think it over and try once more.",
	"end": "DRAFT: The Demon is dead and the town is saved. That's your first case.",
}

const REASON := {
	"d1_morning": "DRAFT: Talk to Agnes this morning.",
	"d1_talk": "DRAFT: Ask Agnes about her gift first.",
	"d1_talk_rest": "DRAFT: Finish your questions with Agnes before leaving.",
	"d1_promise": "DRAFT: Agree to keep a lookout on Hollis tonight.",
	"d1_afternoon": "DRAFT: The Town Hall comes tomorrow.",
	"d1_evening": "DRAFT: Listen to the gossip at the tavern tonight.",
	"d1_meeting": "DRAFT: Let the town make its nominations first.",
	"d1_nomination": "DRAFT: Hear the nominations and cast your vote first.",
	"d1_meeting_end": "DRAFT: Close the meeting when the town has finished.",
	"d1_night": "DRAFT: Keep your lookout on the Market tonight.",
	"d2_morning": "DRAFT: Hollis is busy. Go to the Town Hall this morning.",
	"d2_records": "DRAFT: Read the Town Hall's records.",
	"d2_afternoon": "DRAFT: Find Hollis at the tavern this afternoon.",
	"d2_talk": "DRAFT: Ask Hollis about last night.",
	"d2_board": "DRAFT: Open the Case board first.",
	"d2_board_sections": "DRAFT: Read this note and press Continue first.",
	"d2_board_add": "DRAFT: Add Hollis's alibi for the first night and your lookout reading on him to the Case Workshop.",
	"d2_board_drawer": "DRAFT: Open the Case Workshop pullout at least half way.",
	"d2_workshop_premise": "DRAFT: Set the premise to 'Hollis is evil' first.",
	"d2_workshop_link": "DRAFT: Link both of Hollis's cards from the first night to the premise first.",
	"d2_workshop_badge": "DRAFT: Review the badge note and press Continue.",
	"d2_workshop_file": "DRAFT: File the case against Hollis first.",
	"d2_board_statements": "DRAFT: Switch to the Statements board first.",
	"d2_meeting": "DRAFT: Nominate Hollis with your case.",
	"d2_counter_nom": "DRAFT: Hear the vote on Nisha and close the meeting.",
	"d2_night": "DRAFT: Keep your lookout on Chapel Hill tonight.",
	"d3_greta": "DRAFT: Hear Greta out first — she has something important to share.",
}
