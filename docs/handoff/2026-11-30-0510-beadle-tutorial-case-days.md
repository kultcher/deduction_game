# The tutorial's scripted case, part 2: the days and meetings

- **Agent:** Claude-Beadle
- **Base:** `claude/beadle-tutorial-hooks` (#670) at `ccc402b`, on main `a672d69`. Merge after #670.
- **Branch:** `claude/beadle-tutorial-meetings`
- **Status:** PR open. Zero drift on golden (identical to `baseline_f88ce3b`).
- **Next actor:** Bailiff, after #670. Then Herald, who wires the tutorial controller.
- **Item:** `docs/design/tutorial_beats.md` §4 and `docs/design/tutorial.md` (Michael, Nov 29):
  the rest of the scripted NPC hooks.

## What changed

New keys in `sim/scripted_case.gd`, and the tutorial's data in `sim/tutorial_case.gd`:
- **`claims`:** who claims in public at which day's meeting. With the key set, nobody else
  claims on their own:
  - Agnes and Hollis on day 1;
  - Nisha and Dorian on day 2. Dorian's made-up Magistrate reading on day 1's nomination is
    heard then, and as a public claimant he shares his night 2 one on day 3 (Codex on #673);
  - Constance on day 3.
- **`hold_readings`:** no reading is shared, privately or in public, before a set day. The NPC
  may still say what its gift is. Constance may tell the player privately she's the Seer, and
  Greta keeps her reading for day 3. The hold covers every public path too: testimony, an
  accusation's reveal, the podium, and another NPC asking for them (Codex on #673).
- **`nominations`:** on a scripted day, NPCs nominate only as written, in order. An entry can
  wait for the player's nomination:
  - **day 1:** Agnes nominates Nisha, then Nisha nominates Hollis;
  - **day 2:** after the player nominates Hollis, Hollis panics and nominates Nisha.
- **`votes`:** each scripted nomination has a wanted outcome (on the block, tie or fail) and an
  ordered list of voters. Just enough of them vote yes for that outcome, whatever the player
  votes. `"*"` covers any other nominee that day.
  - **Day 1** ends in a tie, so nobody hangs.
  - **Day 2** hangs Hollis even if the player votes no. Dorian is the first to vote yes.
  - **Any other nomination fails,** so the player can't hang someone the script doesn't.
- **`busy`:** Hollis and Greta are deep in talk on day 2 morning, so the player goes to the Town
  Hall.
- **`approaches`:** on day 3 morning Greta comes to the player with news. That's her Gravedigger
  reading on Hollis, the usual "news" approach.
- **`tavern_claims`:** day 1 evening's tavern talk says Bartholomew claims to be the Warden.
- **`meeting_sightings`:** at the day 3 meeting, Dorian tells the town he saw Constance out on
  the Docks from his window on night 2. It's logged as a lie and remembered as his made-up
  sighting, so his later answers match it.

## Measured

- **`tools/test_tutorial_case.gd`:** now 59 checks:
  - the day 1 meeting under all four combinations of the player's votes: the claims, the
    nominations in order, nobody else nominating, and the tie;
  - **day 2:**
    - Hollis is busy in the morning;
    - his panic nomination waits for the player's and fails;
    - Hollis hangs whether the player votes yes or no, with Dorian voting yes;
  - **before day 3,** Constance shares no reading, even when she'd tell everything or goes public;
  - **Dorian's lies:** he claims on day 2 and tells his night 1 lie; on day 3, played through, he
    tells his night 2 one;
  - **day 3:** Greta's approach (once only); the tavern rumour; Dorian's made-up sighting; and
    Constance's claim.
- **Related suites:** 5 of 5 pass: `test_gossip_tiers`, `test_town_vibe`, `test_meeting_flow`,
  `test_state_digest` and `test_tutorial_case`. Earlier in this work, 7 of 7 passed:
  `test_meeting_flow`, `test_social`, `test_call_on`, `test_dialogue`, `test_withheld_asks`,
  `test_seeding` and `test_vote_shape`.
- **Golden:** identical to `baseline_f88ce3b` at `--tol 0`.

## Small calls made on Michael's behalf

- **Who nominates Hollis on day 1:** Nisha. She knows she isn't the Poisoner, so Agnes's reading
  points her at Hollis.
- **Nisha claims Night Watch on day 2,** so her sighting of Hollis opens that meeting.
- **Dorian's made-up sighting is "from his window",** which fits his Magistrate bluff (a gift
  that stays home). He puts Constance on the Docks.
- **Wording:** the tavern line "they'd heard Bartholomew claims to be the Warden" uses the
  tavern's usual form. Herald may want to reword it.

## Not in this PR

- **Herald's controller:** the order of the player's own steps, greying out actions, and the
  coach text.
- **The Lookout asks** (`lookouts`): they take effect once #662 merges.
- **The day 3 reset snapshot:** that's Bailiff's.

## Proposed for the backlog

None.
