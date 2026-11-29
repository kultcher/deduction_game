# Under the spell, the Unrequited holds back what tells against its beloved

- **Agent:** Claude-Beadle
- **Base:** main at `300cbbd` (after #639), then main merged in at `05f2cb6` (after #641)
- **Branch:** `claude/beadle-unrequited-withhold`
- **Status:** PR open. Zero drift on golden: identical to `baseline_4ba85b0`, and after merging main,
  to `baseline_f88ce3b`.
- **Next actor:** Bailiff.
- **Item:** Michael's answer, Nov 29, via Seneschal: while the spell holds, the Unrequited holds
  back its sightings of the beloved and any other information that would incriminate them, not
  just its readings. Votes stay with suspicion and trust. A follow-up to #645, which stopped it
  accusing the beloved before the town.

## What changed

- **One check** (`Burdens.withholds_info_on_beloved(w, n, who, what)`): a good Unrequited under
  the spell keeps to itself anything about its beloved. It's logged once a day, with what it
  held. As with its readings, it doesn't hold back on its own trial (when it's the nominee).
- **Where it applies:**
  - **Before the town:** the public sighting gate (`MindMeeting._public_sighting_allowed`). That
    covers volunteering sightings at the meeting, answering a "Call on", the podium, and a
    sighting cited for a nomination.
  - **In private gossip** (`Social._pick_item`; the day-sighting and meeting searches skip the
    beloved before they stop, so an older sighting of someone else still comes up; a held night
    sighting doesn't count as recent, so day gossip isn't blocked; its next suspect stands in for
    the beloved in an opinion or unease, as at the tavern, Codex on #654):
    a sighting of the beloved, by night or day, or
    of them meeting someone; its suspicion or unease about them; the Demonologist's case against
    them; and someone else's reading that strongly implicates them, passed on: the beloved
    in a group of two at most, as for its own readings. One evil among four still circulates
    (`docs/design/burdens.md` §13; Codex on #654).
  - **Seeded readings** (`SocialSeed.maybe_pass_seed`): one it was given to pass on without
    naming the source stays with it while it tells against the beloved, unmarked, so it can
    pass once the spell breaks (Codex on #654).
  - **Answering the Demonologist:** asked where it was that night (`MindAnswers.answer_night`),
    it leaves out seeing the beloved. Asked whom it saw by day (`answer_today`), it leaves them
    out too, alone or as someone's companion (Codex on #654).
  - **A busybody's gossip to the Demonologist** (`SocialApproaches._gossip_items`): no sighting or
    strong reading against the beloved that it heard from others (Codex on #654).
  - **Others' readings it would relay,** through every path that passes one on
    (`Burdens.relay_against_beloved`, the same two-person limit): a dead reader's private
    reading told to the town (`MindMeeting._late_relay`); a dead claimant's readings told to the
    Demonologist; and readings it heard, given when asked about a gift (Codex on #654).
  - **Asked about someone** (`MindDialogue._meeting_note`): not that person's meeting with the
    beloved (Codex on #654).
  - **Asked its opinion of the beloved** (`MindDialogue.answer_opinion`): no doubts and no
    reasons against them, however mild the doubt. It answers as one with no quarrel ("seems all
    right"), with no "something's off" roll either; only a clearing word is said as it is. Nor the sightings that follow an opinion (`RecentSightings.append_to`).
    (Codex on #654.)
  - **Called on** (`MindCallOn`): what it holds for the beloved still counts as held back. So if
    that's all it has left, it refuses, with the refusal's usual record and cost, rather than
    saying "I've told the town all I know" (Codex on #654). A sighting counts only if it could be
    told but for the beloved; every other check of the public sighting gate still applies.
  - **Overheard at the tavern** (`MindCases`): not its sighting of the beloved, nor its suspicion
    of them.
- **Unchanged:**
  - its votes;
  - speaking up for the beloved (support and alibis), which helps them;
  - everything once the spell breaks.
- **No new constants.**

## Measured

- **New suite:** `tools/test_unrequited_withhold.gd`, 21 checks, on the fast list:
  - at the meeting, it won't tell the town it saw the beloved, but still tells of others;
  - once the spell is broken, it would; on its own trial, it would;
  - **in private, over 30 deals × 12 draws:**

    | | Count |
    |---|---|
    | Items against the beloved, under the spell | 0 |
    | Items against the beloved, once the spell broke | 134 |
    | Sightings of others it passed on | 122 |

  - a relayed reading naming the beloved among four still circulates; one naming them in a pair
    is held (fails without the Codex fix);
  - a seeded reading against the beloved: passed on 0 times under the spell and 53 once broken,
    over 30 deals and each possible listener (53 and 53 without the fix);
  - its gossip to the Demonologist leaves out a sighting of the beloved it heard; asked whom it
    saw today, it leaves the beloved out, alone or with company. Both fail without the fix;
  - a dead reader's reading against the beloved: told to the town 0 times under the spell and
    30 once broken, over 30 deals (30 and 30 without the fix);
  - called on with only a reading against the beloved left, it refuses (10 of 10 deals) rather
    than saying it has nothing; asked about someone, it leaves out their meeting with the beloved.
    Both fail without the fix;
  - asked its opinion of the beloved it suspects, it says nothing against them (0 of 30 deals,
    30 of 30 once broken; 9 of 30 leaked a "something's off" before the last Codex fix), and the
    sightings after an opinion leave them out. A mild doubt isn't voiced either: 0 of 30, where
    19 of 30 leaked before the last Codex fix. Each fails without its fix;
  - asked where it was that night, it leaves out the beloved; once broken, it names them.
- **Related suites:** 26 of 26 pass. Those are every suite that mentions the Unrequited or a
  beloved, plus test_call_on and test_meeting_flow. After the Codex fixes, 14 of 14 pass: every
  suite that drives player gossip, daytime answers or seeding, plus test_social and
  test_burden_unrequited. After the relay fix, 14 of 14 pass: every suite that drives the late
  relay, "Call on", or gift questions, plus test_meeting_flow, test_social, test_hidden_sources
  and test_seeding.
- **`test_withheld_asks` fixture:** its sighting and late-reading cases now skip an Unrequited.
  With the Call on change, one whose only untold item was about its beloved could be picked, and
  that item rightly never closes. 29 of 29 and 92 of 92 refusals close. With the fixture fix, 8 of
  8 Call on and dialogue suites pass. After the opinion fixes, 16 of 16 pass: every suite that
  drives `answer_opinion` or the sightings after it, plus the Call on and withheld suites.
- **Golden:** identical to `baseline_4ba85b0` at `--tol 0`, and after merging main (with every Codex
  fix but the last, a one-line change to opinion lines) to `baseline_f88ce3b`. No golden game's
  Unrequited saw its beloved.
- **Not measured:** how often this changes a hanging in bot games.

## Small calls made on Michael's behalf

- **"Incriminating" covers every sighting of the beloved,** by day or night, and its own suspicion
  of them. It doesn't cover helping them: it still speaks up for them and gives them an alibi.
- **On its own trial the shield lifts,** as it does for its readings.
- **Relayed readings against the beloved** count as information it holds back, under the same
  two-person limit as its own readings.
- **Its opinion of the beloved,** when it suspects them, comes out as "seems all right", the line
  for one it has no quarrel with. Its suspicion itself, and so its votes, are unchanged.

## Not in this PR

- **A relay cited for its own nomination** (`MindNomination`): if it nominates its beloved, it may
  cite another's reading against them. Nominating is an act, like voting, which Michael left to
  suspicion and trust.

## Proposed for the backlog

None.
