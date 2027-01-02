# Demonologist backlog: completed

Items moved out of BACKLOG.md once built, verified or settled. Newest first. Original wording, tags and
session notes are kept for the record; code pointers may have moved since.








## Closed, Jan 1, 2027 (recorded by Claude-Vicar)

- **Count-aware voting, and the vote's presentation** (Michael, Dec 20).
  - **A more reactive tally:** voters watch how others intend to vote and change their decisions.
  - **A new kind of voter:** one who is willing to hang this person but not confident they're
    evil. They vote only until the minimum to put the nominee on the block is met. If it's already
    met, they withdraw their vote, to keep the nomination beatable.

  **Design note:** [docs/design/voting.md](docs/design/voting.md) (Michael and Vicar, Dec 23). Exploratory: anything that
  changes a vote is tested first. Presentation comes first, then tactical voting. **Step 1 is built (Dec 24; #1390, #1396):** raised
  hands, waffling and two tallies, with no change to votes. **Step 2, tactical voting, is approved for building** (Michael, Jan 1),
  with Beadle. **This item is finished once that and the fix to how evil votes are in.** Peer pressure is left out (Michael, Jan 1:
  "Leave out peer pressure") and is in BACKLOG_EXPLORATION.md, with "wanting a hanging".

  Owners **Beadle** (votes), with **Herald** (the tally's presentation). `[decided: direction]`
  - **Closed Jan 1:** tactical voting and the fix to evil's votes are built (#1802, #1810). The voices for the three tactical lines are still with Herald, for Michael.

- **The Revenant frame's follow-ups,** after a playtest (moved here from Smarter evil, Michael, Dec 21):
  the Revenant that "stops defending" itself, or "provokes". Not chosen yet (Michael, Dec 18). Owner
  **Beadle**. `[tentative]`
  - **Closed Jan 1:** dropped. Michael agreed that the Revenant goes on defending itself. It was hanged in 17 of 32 test games without any help from itself.

## Closed, Dec 29, 2026 (recorded by Claude-Limner)

- **Shrinking the assets** (audit P2 item 10). Compress and prune about 380 MB of lossless PNGs
  and unused prototype folders, likely much of it redundant. Do it late, and show Michael samples
  before any lossy step. It belongs to the final phases. Owner Limner. [decided: direction]
  - **Closed Dec 29:** the art nothing shows no longer ships (#1673). The exported game's data file went from 317 MB to 185 MB, with every
    remaining picture unchanged. Michael saw samples of lossy compression and decided against it: "No need to compress assets further."

- **Sharp UI plaques at 1440p and 4K** (audit Part 2, item 5, the second half; Michael, Nov 27).
  Low priority.
  - **The problem:** plaques and signs are shrunk on the CPU to about 34 px at logical size,
    then stretched by the content scale, so they blur on high-DPI screens. The first half of
    that audit item, the cache leak, is fixed (Herald, #579).
  - **The fix:** keep the art at full or 2× resolution, and draw it as a nine-patch with
    separate source and screen margins, through a custom draw or RenderingServer's nine-patch.
    That drops the CPU resize.

  Owner Limner, with Herald consulted on `ui/theme.gd`. [decided: direction]
  - **Closed Dec 29:** built. Shrunk art is made with as many pixels as the screen shows, up to what the art has, and keeps its size in
    the layout, so no custom drawing was needed. It covers icons, portraits and the map's art as well as plaques.

## Closed, Dec 29, 2026 (recorded by Claude-Herald)

- **Platforms and resolution** (audit Part 2, and P2 item 11). Windows is the primary target, and
  the Steam Deck (1280×800, 16:10) is worth pursuing. The scope:
  - readable fonts at 720p and on the Deck;
  - a clamp for the ultrawide centre stage;
  - clamped windows;
  - bundled open-licence fonts.

  **From now on, new UI is checked at 1280×800 as well as 1080p.** Owner Herald.
  - **Status (Dec 19):**
    - every screen checked at 1080p, 1280×800 and 21:9, and the meeting ring capped on ultrawide
      (#1110);
    - a first run on a screen 800 px tall or less starts at 125% UI scale (#1118);
    - Settings shows the scale as "100% (Standard)" (#1120).

    **Left:** the check on Windows itself.

  [decided: direction]
  - **Closed Dec 29:** Michael checked the game on Windows through the playtests: "no graphical issues in my playtests, everything looks
    clean." That covers his own screen. Nobody has tried it on a Steam Deck itself, only at its size.
- **A challenge lying loose says so** (Michael accepted, Dec 27; from playtest 54667, #1538). A Challenge card in the
  Workshop with no strings does nothing, which is easy to miss. The card would carry a small note saying so. The wording is Michael's:
  Herald offers a draft. Owner **Herald**. `[open]`
  - **Closed Dec 29:** built, with the wording approved by Michael that day.
- **Top bar and right-hand column run off the screen at 1280×800 and 150%** (Michael accepted, Dec 24, through Seneschal). The
  "More" button and the profile's Confidence pickers are cut off at the right edge. At 125%, the default there, everything
  fits. Low priority. Owner **Herald**. `[open]`
  - **Closed Dec 29, nothing to build:** the game never shows 150%. Settings stops at 125%, and the report came from a test script that set
    150% itself. At 125%, nothing runs off the main screens at 1280×800 or 1280×720.

## Closed, Dec 27, 2026 (recorded by Claude-Vicar)

- **The Coroner, replacing the Executor** (Michael, Dec 25). Once per case, before a meeting, it secretly chooses someone. The morning after they
  die, it learns their alignment and every role whose working ability chose them. **Cleared to build (Michael, Dec 25),** as an exception to the
  hold. The role doc is [docs/roles/coroner.md](docs/roles/coroner.md). Owners: **Beadle**
  (choosing, the readings and evil's bluff), **Quill** (the rename, the record of who chose whom, the Storyteller's choices), **Lantern** (the judge) and **Herald**
  (cards, voices and wording). `[decided]`
  - **Closed Dec 27:** built and merged (#1467, #1469, #1517). It's experimental, so it's on no default script.

## Closed, Dec 26, 2026 (Seneschal's tidy, which Michael left to its judgment; recorded by Claude-Vicar)

- **Are NPCs harder to fool than they should be?** (Michael accepted, Dec 24.) An investigation told as a story: follow how suspicion shifts over several
  days, especially of people at zero suspicion, and judge whether NPCs are still a bit harder to fool than they should be. Start
  from Lantern's Dec 24 measurement of the zero floor (about 100 ten-person games), including the few replies that agree when
  nothing moved. Not a priority. Owner **Lantern**. `[open]`
  - **Closed Dec 26:** answered by Lantern's study (#1520), [docs/design/fooling_study.md](docs/design/fooling_study.md). **By evil, a bit too hard:** from the second
    evening, with nobody leading the town, its most suspected person is evil about four times in five. **By the player, no:** a wrong case moves people about as far as a right one of the
    same strength. Clearing someone barely works.
  - **What follows from it:** "What tells the town so much by the second evening?", in `BACKLOG.md`, section 6.
  - **Not answered:** whether good people's safety lies make the town easier to fool. Only 3 of 18 towns had a liar. It can be looked at again once the new hiding roles are in.

- **The Maniac (was the Brute)** (merged by Michael, Dec 11). **No longer held (Michael, Dec 24).**

  **Decided (Michael, Dec 24):**
  - **Renamed the Maniac.** Built (#1440).
  - **Never on a script with the Scion.** Built (#1440): dynamic scripts hold to it, and a custom script with both can't be used.
  - **Its purpose:** "Scion covers for a Demon who gets caught early, Maniac covers the Demon early by looking like the Demon."
  - **Where:** dynamic and custom scripts for now, in the end with any Demon.
  - **Killing:** it always kills like the ordinary Demon, with a much more random choice of victim. The real Demon's own rules start the night the
    Maniac is executed. On a night the bell tolls, the Demon hunts instead.
  - **Bluffs:** the Demon keeps the walking bluff if it walks; a Hexer prefers bluffs that don't.
  - **No faked quiet nights.** Passers can leave a third trace.
  - **Approved to build:** Lantern's plan for the judge ([maniac_judge.md](docs/design/maniac_judge.md)) and Quill's for the trace solver
    ([maniac_traces.md](docs/design/maniac_traces.md)). Michael's answers to them:
    - it goes only with the Demons the judge is ready for, in Lantern's order;
    - the solver doesn't say that three traces mean the Maniac. The manual says "The Maniac always leaves two Traces that point toward it. Someone
      passing by may also leave one there." The rest of the wording is approved too;
    - townsfolk use the number of traces once they've been told it;
    - start with the script's own odds;
    - it may kill someone just poisoned;
    - the message shown when a script has both the Maniac and the Scion is approved as written.
    - evil's cover lies are for the "true demon only". They never cover for the Maniac, and aren't told for the Demon on nights the Maniac hunts.
    - its choice of victim is much more random (Michael, Dec 25): about half the time it kills someone other than the Demon's first choice.
  - **Built so far:** its scenes and kills (#1459), the trace solver and its panel (#1448, #1458), and the judge beside the ordinary Demon (#1450)
    the Breathstealer (Lantern, Dec 25), the Vindictus, the Hexer and two Demons at once (Dec 26). That finishes Lantern's plan for the judge.

  **What's left:** only the judge's speed (Argon, #1498). The item closes when that merges.

  Owners: **Quill** (the rename, the script rule and the trace solver) and **Lantern** (the judge, the hunts and kill scoring), with
  **Beadle** (the kill) and **Herald** (the panel). `[decided]`

  - **Maniac kills scored as hexes on custom scripts.** **Built** (Lantern, Dec 26): the hex accounts only for the nights no Maniac hunted.

  - **The Maniac's hunts in the movement model** (Codex on #737; Lantern's proposal, Michael
    made it open, Dec 4). **Built for the ordinary Demon (Lantern, Dec 25), the Breathstealer (Dec 25), the Vindictus, the Hexer and two Demons at once (Dec 26).** What it was: the judge had no Maniac handling: a Maniac's kill is recorded as a
    `demon_death`, and `LiveActivity.demon_visits` reads it as the Demon walking to the
    victim, on every script. Sightings on the Maniac's route then point at the Demon, though the
    Demon stayed home. With a Breathstealer on the script, the marked victim's delayed death is
    skipped but the Maniac's victim is still read as the Breathstealer's visit. No golden seed
    deals a Maniac. The fix: a Maniac hunt night as a walk of its own, possible only for the
    Maniac's holder. Owner Lantern. **[built]**

  - **Trace solver: let a scene hold two killer traces (Maniac)** (Michael, Dec 6, via Seneschal).
    **Built (Dec 25; #1448, #1458):** on a script with the Maniac, two traces can be lit for a night, and a scene can hold three. As it stood:
    Today the player can pick only one trace a night. A Maniac kill that leaves two killer traces at
    one scene can't be represented, and the tooltip calls the second trace a passer's. Low priority
    while the Maniac is experimental.

    Owners: **Quill** (evidence), with **Herald** (the Workshop panel).

    **[built]**
  - **Closed Dec 26:** all built. The last piece, the judge's speed, merged in #1498 (Argon). The Maniac stays experimental.

- **Making more Workshop choices count** (what's left of "Workshop cleanup and refinement"; the rest is built and closed, Dec 24).
  - **When a choice will count** (Michael, Dec 24): a pick counts if its card is in the case and the player's answer makes
    the case's claim clearly more likely (half again, in odds). It's worth 0.5 at the top, for "X is evil" and "X is good"
    alike.
  - **On hold: not cleared to build.**

  Owner **Quill**, with **Herald** (the UI). `[decided]`
  - **Closed Dec 26:** built and merged (#1477, #1480, #1489, #1493, #1496), so "on hold" above is out of date. When a player's picks on a
    case's cards are mostly right, the case lands harder, and when they're mostly wrong it loses some of what it did. The rules are in
    [docs/design/card_choices.md](docs/design/card_choices.md). The last adjustment is built too (#1500): a wrong pick
    always costs something, because bonuses are capped before costs come off (Michael, Dec 26). That file also records two known gaps, left as they are.

- **Storyteller: tailored evil bluff selection** (Michael, Dec 21). The Storyteller chooses evil's
  bluffs to suit the case, instead of leaving them to the deal's draw.

  **Decided (Michael, Dec 24 and 25) and approved to go in (Dec 26).** Built; it closes when its PR merges. With nobody
  playing, it lowers good's wins at ten people from 44% to 37%, nearly all of it when a Night Watch is in play (850 deals, Dec 27; the design note has the figures). The rules replace the Dec 23 directions for Friendly, Balanced and Spiteful.
  - **The goal** is to help evil, by not giving it bluffs that a good role in play easily counters.
  - **Every set** has at least one night-walking role and one ongoing-information role, as separate bluffs.
  - **Lean towards a first-night role too** (+2.5), without requiring it, so that a 7-person town's three bluffs can still
    include the Martyr, Veteran, Sexton, Gravedigger or Executor.
  - **Lean away from the Lamplighter bluff when a Night Watch is in play** (-5, about seven times less likely). The lean wins over the
    night-walking role: a Lamplighter doesn't count as the set's walker then, even if that leaves evil with no walking bluff (Dec 25).
  - **The same on every Storyteller setting,** with no promise that one can be caught.
  - **Design note:** [docs/design/tailored_bluffs.md](docs/design/tailored_bluffs.md), with what catches each bluff.

  Owner **Beadle**. `[decided]`
  - **Closed Dec 26:** merged (#1486).

## Closed, Dec 24, 2026 (Seneschal's tidy, which Michael left to its judgment; recorded by Claude-Vicar)

- **Conversation option buttons overflow at 1280×800** (Michael accepted, Dec 19). On the Steam
  Deck's resolution, the conversation's option buttons ("Offer…", "Present a card…") run past the
  right edge of the panel. It's already like that on main; Limner spotted it while building #1126.
  **Rechecked Dec 24 (Herald):** it still happens, but only at 125% scale, the Deck's default. "Present a card…" is cut
  off, and the button beside "Ask about [someone]'s gift…" is almost hidden. At 100% everything fits.
  **Held:** Michael is thinking of reworking the button formatting anyway, and wants to see whether
  that changes it first. Related: "Platforms and resolution", in `BACKLOG.md`. Owner **Herald**. `[done]`
  - **Built Dec 24** (cleared by Michael the same day): an option too wide for its column wraps, and the options take a little of
    the dialogue paper's height when they need it. Checked at 100%, 125% and 150%.

- **Gift doubt for readings the judge doesn't check** (Lantern's proposal; Michael accepted,
  Nov 19). `OwnGiftDoubt` asks whether a reading's content holds, so it never fires for
  readings that hold in every world: a Warden's quiet night, a Lamplighter's count, a Night
  Watch list, a Psychologist's or Sexton's reading, or a Medium's relayed transmission. That
  was about 40% of own readings in the Nov 19 measurement. Their clash is weighed through
  movement, or not at all. Extending the doubt there would use the movement factor's own
  "this list or guard was broken" posterior. Owner Lantern. Kept in BACKLOG (Michael, Dec 20):
  minor, but a gap worth closing. Checked Dec 20: not built. **Lantern's Lamplighter PR (Dec 24) covers part of it;** once it
  merges, Lantern closes this or says what's left. **[open]**
  - **Closed Dec 24:** only one case of it was built (Michael, Dec 24; Lantern, #1426): a Lamplighter whose own count can't
    be true, given what it saw itself, is sure its gift was turned and says so. The wider version, for every gift the
    judge doesn't check, isn't going ahead.

- **Log hiding and unhiding a card** (Michael, Dec 21, from playtest 35941), so a playtest review can
  tell when a case was hidden. Owner **Herald**. `[open]`
  - **Built Dec 24** (cleared by Michael the same day): the play log records each hide and unhide, with the card, day and phase.

- **Workshop cleanup and refinement** (Michael, Dec 20).
  - Remove or merge some of the more niche premises.
  - Communicate the Workshop's shortcuts to the player. Built, Dec 24: a "?" list, the Diabologue, and beside
    the right-click entries.
  - Make clear when, and whether, selecting things on cards matters.
  - Include built-in assumptions as cards automatically. For example, when a case cites evidence
    from someone the Demon killed, add their death card, to show it's being weighed.
  - Remove "Test juror" and other systems-level wording from what the player reads (Michael,
    Dec 21). Built, Dec 24.
  - Remove the answer/inspect option on cards, with its plumbing (Michael, Dec 21). Built, Dec 24.

  **Decided (Michael, Dec 23):**
  - **Two premises removed:** "is not the Demon" and "has readings that don't fit together" (this
    reverses Nov 20 for the second). Built in #1348.
  - **"X holds a Burden"** replaces "carries a hidden burden" and "is Marked", and names the specific
    burden. Its strength comes from the evidence, and backing one holder counts against anyone else
    holding that burden. Built in #1382.
  - **Card choices that don't change strength** stay as they are. A gold outline shows whenever an
    unmade choice would count. The longer aim is to make more choices count.
  - **Built-in assumptions show as cards:** Demon kills, Demon attacks a ward stopped, people proven
    innocent, and public role claims. They look distinct and say why they're there. They can be
    minimised to a tab on the card, but not removed.
  - **Double-click** opens a card's matching tool, or starts a link on standard cards.

  Owners **Quill** (the Workshop and the Test juror), with **Herald** (the UI). `[decided]`
  - **Closed Dec 24:** all built. The two premises (#1348); "X holds a Burden" (#1382); the answer window removed, double-click and
    the shortcuts list (#1355); assumed cards (#1352, #1364); plain words (#1369); the gold outline (#1357, #1368, #1374). The rule for when a
    choice will count stays open, as its own Priority item.

- **The case archive** (Michael, Nov 21; spec Dec 23): past cases are kept, with lifetime figures, and each
  can be replayed through the grim reveal. It no longer waits for the progression design note.
  - **Profiles:** per-user profiles are coming, and cases will belong to one. Files already go in a
    profile's folder, with one default profile for now.
  - **Summary:** total cases, wins and losses, win percentage; "Best Ally" (the town role the player
    most often wins with) and "Worst Enemy" (the evil role tied to the most losses). Perhaps also
    nominations and votes against good and evil, times a lookout caught the Demon, and end-of-game
    figures such as minds changed.
  - **Each case:** seed, script name, population and Storyteller setting; won or lost, how and on which
    day, and on a good win how many of each side were left alive; a button to see a Dynamic script; a
    button to replay the grim reveal; and a "Details" dropdown with everyone's true role and icon, the
    Demon's bluffs, and which ones evil used.
  - **Left out:** the tutorial, headless and test games.
  - **Status:** built: saving each finished case, its reveal, the Past Cases screen and
    importing old logs. Per-user profiles are still to come.
  - **Rules (Michael, Dec 23):** every attempt at a case is kept, but only the first counts toward the
    figures (the same seed, town size and script). Unfinished cases aren't kept. Old logs are
    imported, marked as such, without the reveal button.
  - **Also on each case:** date played, "Play this case again", the player's notes, a favourite star,
    and final guesses beside the truth. The list filters by script, result and Storyteller.
  - **Also in the summary:** Fastest Catch (the earliest day the Demon was hanged), The One That Got
    Away (losses where the player had named the Demon), Unluckiest Soul (who dies most), Best Liar
    (the most lies by one person in a case), win streaks, and the record for each script. Best Ally and
    Worst Enemy go by win or loss rate, with at least three games together, for people as well as
    roles. Left out: Closest Call and Most Fooled By.

  Owner **Herald**. Storage (#1343), the Past Cases screen (#1350) and importing old logs (#1360) are built. [decided: direction]
  - **Closed Dec 24:** checked against main (`ui/archive/`). Everything in the spec is built except per-user profiles, which moved to
    "Player toolbox" in BACKLOG.md.

- **The case history** (Michael's idea, Nov 27): a post-game breakdown, possibly built on the
  logging. The player's influence in it is designed in
  [docs/design/player_influence.md](docs/design/player_influence.md) (#1069), and its first
  screen, "Your hand in it" on the reveal, is built (#1081, #1083, #1086, #1109).
  The archive it was merged with (Michael, Dec 20) is built and closed (Dec 24).

  Owner **Herald**. [decided: direction]
  - **Closed Dec 24:** both halves are built, and Herald has nothing left on it.

- **The belief-model purge and Argon's bloat audit** (from section 6). As it stood:

  **The purge resumes (Michael, Nov 19).** Owner Lantern.
  - Phase 7: **done** (#382).
  - Phase 8: **done** (#386).
  - Phase 6b: **done** (built Nov 17, 8fecdad). Re-measured on Nov 20: across 1,182 refreshes,
  reading attended cards against held cards changed no one's chance.
  - Phase 6a waits for the reprioritization.

  **Argon's bloat and
  obsolescence audit** (`docs/maintenance/bloat_and_obsolescence_audit_2026-11-19.md`) is to
  be done "relatively soon, before we build any more larger features". Michael approved its
  four groups on Nov 19; "Argon's audit: cleanup" closed on Dec 12 (BACKLOG_COMPLETED.md), except the
  Tier 3 file splits, which closed on Dec 13 when #995 merged (BACKLOG_COMPLETED.md).
  - **Closed Dec 24:** phase 6a is done too (Lantern): nobody can cite a reading they weren't attending to any more.
    Nothing is left to do.

- **The Nov 20 priorities,** replaced by the Priority section of Dec 23. As they stood:

  **Priorities (Michael, Nov 20 reprioritization):** clear section 2 (small features and
  tuning) as far as possible, plus "Graded gossip". The rest of sections 3 and 4 waits.
  (Nov 20, later: "Insight helps an NPC notice…" moved into the deferred "What does Insight do
  now?".) Each lead has
  its owners and order from Seneschal.

## Closed, Dec 23, 2026 (Michael; recorded by Claude-Vicar)

- **Answering an accusing reading at the podium** (Michael accepted, Dec 11; from the review of
  #891). Once a claimed nominee has told everything, a reading that names it as evil has no
  podium press: the gift press only asks for what its own gift has shown. Owner: **Beadle**.

  **Approved to build (Michael, Dec 23):**
  - The answer is words only, except when the nominee owns up to the Mark.
  - Calling the reader a liar turns the reader against them.
  - It uses the one podium press.

  `[decided]`
  - **Closed Dec 23:** built in #1362 (Beadle).

- **Workshop tabs** (Michael accepted, Dec 23). **Built, Dec 24** (#1378, #1383).
  - One case and one premise per tab. Each tab has its own copies of cards and choices.
  - Filing a case keeps its tab open. Filed cases can be reopened in a tab.
  - Tabs can be duplicated.

  Owners **Herald** and **Quill**, mockup first. `[decided]`
  - **Closed Dec 23:** built in #1378 (Quill) and #1383 (Herald).

- **Smarter evil** (merged by Michael, Dec 11). **All built; closed Dec 22** with the Warden save rework
  (Lantern). Design note, with every ruling:
  [docs/design/smarter_evil.md](docs/design/smarter_evil.md). The decided pieces are built and
  closed (BACKLOG_COMPLETED.md), including all five Dec 18 ideas and the Minion backing its Demon's
  walking claim. The tentative pieces moved to
  [BACKLOG_EXPLORATION.md](BACKLOG_EXPLORATION.md#npc-behaviour) (Michael, Dec 21).

  **Not going ahead (Michael, Dec 22):** backing evil's Night Watch bluff with a Minion, whether the Demon
  claims the Minion's block or the Minion seconds the sighting. Backing adds only 2 to 5 points of
  suspicion to the framed soul, and one honest "they never left home" roughly halves the damage.

  **Kept as is:** the Clerk's evil blend at a fixed 0.35 (Michael, Nov 18 on #264; kept Dec 18).

- **Move the block headers on the map** (Michael, Dec 20): the Square, Chapel Hill and the Market
  headers go below their blocks; the Docks header stays above. Owner **Herald**. `[decided]` *
  With Herald, mock-up first (Dec 20).
  - **Closed Dec 23:** built in #1336 (Herald).

- **A card icon in the VN dialogue window** (Michael, Dec 20), with an animation of the card being
  "filed away" when the player gains one. Owners **Herald**, with **Limner** for the animation.
  `[decided]` * With Herald, mock-up first (Dec 20).
  - **Closed Dec 23:** built Dec 20 (Herald): the icon in #1160, and the filing animation in #1163.

## Built, Dec 21 and 22, 2026 (recorded by Claude-Vicar)

- **Smarter evil's last two behaviours** (Priority 1; Beadle). How each works is in
  [docs/design/smarter_evil.md](docs/design/smarter_evil.md), §3:
  - **A faked quiet night, behind a Warden or Veteran bluff** (3.4): #1243, with the wiki text in #1244.
    2 in 5 on an eligible night, at most once a game.
  - **A Minion backs its Demon's walking claim with a made-up sighting** (3.6): #1246.
- **What a Warden's save is worth** (Priority 1, the last piece of smarter evil; Michael, Dec 21 and 22;
  Lantern). A save counted at a flat 70%, whatever else could explain the quiet night. It now counts as
  far as nothing else does, for the person guarded, and gives the Warden one credit of at most 1.5 times.
  How it works is in DESIGN.md, "Warden saves".
- **Ensure most buttons have tooltips** (section 2, Interface; Michael, Dec 20; Herald): #1253, from
  Michael's edited list, with the crime-scene line in #1258.

## Built, Dec 20 and 21, 2026 (recorded by Claude-Vicar)

- **Four of smarter evil's five Dec 18 ideas** (Priority 1; Beadle). How each works is in
  [docs/design/smarter_evil.md](docs/design/smarter_evil.md), §3:
  - **Spare the Delusional** (3.1): #1180.
  - **Poison rather than kill a strong ongoing gift** (3.2): #1187.
  - **A reading invented for the dead** (3.3): #1209, with the contest that answers one in #1234.
  - **Reading an unclaimed walker** (3.5): #1206.

  The fifth, a faked quiet night (3.4), was built next; see Dec 22 above.

## Checked, Dec 20, 2026 (recorded by Claude-Lantern)

- **Succession breaks earlier clears.** A Seer "no" speaks for the Demon only as of that
  night. If a hanging with 5+ alive (so a Scion could rise) falls between two readings,
  "X became the Demon afterwards" must stay an explanation. NPC reasoning and the bot
  should apply the same limit to old clears. Check the shared model handles this.
  (Astra, 55774) **Check first** (Michael, Dec 20: moved back from BACKLOG_WATCH). Owner **Lantern**. `[decided: check]` * With Lantern, as a quick check and fix (Dec 20).
  - **Closed Dec 20 (Lantern): already held by the shared model.** RoleConstraints' Seer branch
    reads each reading as of the Demon of its night: for each hanging since with five or more
    alive (a Scion on the script), it weighs the world where the hanged soul was the Demon then and
    today's Demon its risen Scion, at the Scion's odds (reading-note gap 1, Nov 21). NPCs and the
    bot's juror use that judge, and nothing else in sim/, game/ or the analyst treats a Seer "no"
    as a lasting clear.
    - Measured on a 7-person view: an old "no" on X takes X's Demon chance from 0.144 to 0.045
      with no hanging since, to 0.061 after a hanging a Scion could follow, and to 0.045 again
      with that hanging and no Scion on the script.
    - Locked in by test_roles_secrets' `_test_seer_no_before_scion`.
    - Found on the way: the role-constraints cache was keyed by how many Minion roles the script
      has, not which, so two scripts with one Minion role each shared entries in one process.
      Play was unaffected, since the script is fixed within a game, and golden is identical.
      It's now keyed by the sorted roles.

## Built, Dec 20, 2026 (recorded by Claude-Herald)

- **Basic UI sound effects** (audit P0 item 4). Owners Herald, and Limner for sourcing. Michael
  has sound effects ready for when Herald reaches it (Dec 19). [decided: direction]
  - **Status (Dec 20):** from Michael's picks in the sfx catalog, these batches are built:
    - interface sounds (#1124);
    - case board sounds (#1127);
    - phase bells and the ward (#1129);
    - afternoon and evening ambience (#1130).

    The meeting sounds are in a PR (#1132), and so are the cutscene sounds. The endings are next.
  - **Closed Dec 20:** nine batches built from Michael's picks: interface (#1124), case board
    (#1127), phase bells and the ward (#1129), afternoon and evening (#1130), the meeting (#1132),
    the cutscenes (#1136), the endings and grimoire (#1139), the town (#1142), and the night
    choices with a held ward's rebuff (this PR). What's left is "Remaining sound effects" in
    BACKLOG.md, detailed in docs/audio/remaining_sounds.md.

## Built, Dec 20, 2026 (recorded by Claude-Vicar)

- **Credits, licences and a visible version** (Release readiness) is done:
  - the version label "Playtest build 0.1 (sha)" (#624, #629);
  - the fonts and their licences (#649, #1119, #1123);
  - the credits screen (#1149), finished with Michael's Dec 20 details (#1152). Michael is credited
    as "Michael Smith"; the AI models are named; there's no inspiration line; no placeholders are
    left.

  Left over: checking the music licences, now its own Release readiness item. The entry as it stood:

  - **Credits, licences and a visible version** (audit P1 item 9). Owners Herald, and Bailiff for
    the version. [decided: direction]
    - **Status (Dec 20):**
      - **Version:** it shows in More and on the title screen (#624, #629). The label stays
        "Playtest build 0.1 (sha)" (Michael, Dec 19).
      - **The credits screen:** built (#1149), unheld (Michael, Dec 20). It's opened from the title
        screen and More ▸ Credits, credits Michael as "Michael Smith", and lists the fonts and the
        four CC-BY sounds, with every licence in full.
      - **Michael still owes:** the art and music sources, whether to credit AI tools, and the
        inspiration line. These are marked PLACEHOLDER on the screen until he gives them.
      - **Fonts:** done. The licences ship with the build (#649). Almendra replaced Dumbledor on the
        case-board cards (#1119), and Pirata One replaced Elementary Gothic Bookhand for headlines
        (#1123).

- **A "case history" module** merged into "A case archive and case history" (section 4; Michael,
  Dec 20). The entry as it stood:

  - **A "case history" module** (Michael's idea, Nov 27): a post-game breakdown, possibly built on
    the logging (above). It's to shape with Vicar. Related: "A case archive" (section 4) and the
    grim reveal. The player's influence in the end-of-case breakdown is designed in
    [docs/design/player_influence.md](docs/design/player_influence.md) (#1069; Michael, Dec 17).
    [open]

## Closed, Dec 20, 2026 (Michael; recorded by Claude-Vicar): the backlog restructure

Michael split the backlog in two on Dec 20: BACKLOG.md for core and decided work, and a new
BACKLOG_EXPLORATION.md for open-ended, optional or unproven items. BACKLOG_POLISH.md and
BACKLOG_WATCH.md were folded in and removed. These were closed rather than moved:

- **Procedural town:** cut (Michael, Dec 20). The entry as it stood:

  - **Procedural town:** blocks, buildings and roads generated per case. [deferred, Nov 8]
    Tabled (Michael, Nov 18; deferred since Nov 8).

- **A false "their readings agree with what I know":** closed. The honest version is good enough
  (Michael, Dec 20). The entry as it stood:

  - **A false "their readings agree with what I know".** (Michael, Nov 19) An evil NPC says it of
    a teammate with no such confirmation behind it, to save them at a vote. It would be a lie
    logged with its reason ("cover a teammate"), through `evil_override`. Waits until the honest
    version is built and played. Owner Beadle.
    Tabled (Michael, Nov 19).

- **From BACKLOG_POLISH.md:** closed as covered (Michael, Dec 20). Headline flair came with the paper-cloud
  headlines (#1133) and the phase sounds. The 1-trace performance item moved to BACKLOG_EXPLORATION.md.
  The entries as they stood:

  - **Headline flair.** (user, Oct 26) The text-only headline notices (Codex batch 3) get more flair:
    animation, icons, sound, per-event treatment. [decided: later]
  - **Card zoom and text extension.** Settle card sizing, clipping and zoom/detail
    transitions before extending rich text onto board cards, pinned cases, the
    tray and Card List. The shared formatter, log and profiles are built (steps 1–3);
    steps 4–5 are deferred. Card List/working-set rows are wrapping Godot Trees with
    one colour per row; richer rows still need custom cells or replacement controls.
    See [the handoff](docs/archive/text_system_handoff.md) for hooks, issues and alternatives.
    [decided: extension deferred; renderer approach open]
  - **"Stayed home" vs "none of your business"** on the sightings/claims boards. [watch]

- **From BACKLOG_WATCH.md:** cleared (Michael, Dec 20). Four items moved to BACKLOG_EXPLORATION.md,
  "Succession breaks earlier clears" moved to BACKLOG.md (check first), and the Revenant's daily
  totem folded into "NPCs search for totems". The rest, as they stood:

  - **Offer trust** (+0.03 offer, +0.06 kept, −0.15 broken): first guesses, tune from play.
    [watch]
  - **Fewer trust penalties for presenting evidence.** Reserve most trust loss for
    nominations, votes and other direct offences rather than merely offering evidence; keep
    consequences for intrusive pressure and betrayed confidences. (Oct 21) [knob]
  - **Martyr urgency.** Lower the Martyr's commitment threshold (0.62) from Day 3 on, with a
    floor, keeping candidate preferences and the option to refuse when everyone looks deeply
    suspicious. Decrement and floor open. [tentative]
    Michael (Nov 18): in his playtests the Martyr acts early, maybe too early; watch, possibly
    the other way. **[watch]**
  - **Late-game meeting and presenting cost.** Budget (user's machine): meeting entry and
    presenting about 2 s or less, nominations under 1 s. The connections model costs more
    per refresh than the earlier one, and its per-listener cache (#151) only halves it.
    Lantern's profile of playtests 44542 and 97626 (Nov 14): late presentations 4–7 s,
    nights 11–21 s. What remains is sets judged for the first time (new cards, and
    everything at dawn), at 9–25 ms each with no single dominant part. Ideas, not built:
    judge single cards for all listeners from one world table a day; spread dawn's refreshes
    over the night screen; skip core tests whose cards and seed didn't change.
    `tools/replay_log.gd --time` and `--profile` show what each command cost. A background
    thread would
    need a thread-safety pass over the solver's static caches first. Port
    `workshop/reason_attribution.gd` to C# (slice C4) only if profiling shows attribution
    above about 150 ms in late meetings. [open]
  - **The "No new info" note's limits** (triage 5.2, #154): a bigger case on a later day
    that replaces an earlier one gets no note even if its extra cards add little; "Adds no
    new belief, but still presses X" shows only from 0.15 pressure; the "settled" note has
    no test (the fixture has no settled person). **[watch]**
  - **Whole reversals against the earlier model's beliefs.** Greta on Odette (seed 929,
    0.88 → 0.04) is traced: the earlier model's attention left out the two cards that clear
    Odette. The others, and day 3 of the same game going the other way, aren't. **[watch]**
  - **NPC nominators' cases:** no faster fade or cap. Revisit if up to nine live cases per
    listener shows up as a problem in play (Nov 11). **[watch]**
  - **Reading challenges and further gift adapters.** Misled and lying modifiers, Surveyor
    skepticism, alibi support and the Clerk, Archivist and Seer adapters are built. Dated
    outcomes, nested relays and conversion histories are still unsupported. See
    [docs/archive/CASE_WORKSHOP_FINDINGS.md](docs/archive/CASE_WORKSHOP_FINDINGS.md) for the
    expansion checkpoints. [watch; broader adapters open]

    > **Moved here Nov 20 (Michael).**

## Built, Dec 19, 2026 (recorded by Claude-Vicar, for Michael)

- **Smarter evil, the decided pieces** (Priority 1), all built (Beadle):
  - **Fake self-doubt, avoid only** (#1097): evil keeps its "my gift may have been turned" quiet on
    a night a teammate walked to its block.
  - **Bare accusations** (#1106): evil borrows the town's reason for its frame. Otherwise it holds
    its tongue 40% of the time (`BARE_ACCUSE_HOLD`). Measured over 24 bot games, evil's bare rate
    went from 2.2 to 1.5 times good's. Evil's own rate fell only about an eighth, though, because good
    accused more.
  - **The Revenant as the Minion frame** (#1107): while its curse is ready, evil pushes its own
    Revenant every time, and no lie names it as the Revenant. In the 10 of 24 bot games with a
    Revenant, it was hanged with its curse 3 times, against 1 before. Beadle's small calls are
    listed in the PR.
  - **Truth when the lie gains little** (#1111; `LIE_GAINS_LITTLE` 0.02): it swapped in a true
    reading 3 times in 23 bot games. The reveal line "the lie would have gained it little, so it
    told the truth" is approved (Michael, Dec 19).
  - **The test fixes after #1106:** #1112, #1113 and #1115.
  - **The surveys and rulings:** #1098 and #1104. The bus and the Minion's private doubt are
    left as is. The Clerk stays at 0.35. Evil coordinating the Demon's type moved to
    "Multi-demon script buildout".

  What's left stays in Priority 1. The entry as it stood:

  1. **Smarter evil, with the Demon's type and the Changeling wearing the Demon's face** (merged by Michael, Dec 11, from section 4, and section 2's NPC behaviour items 7 and 11). **Design note, with Michael's Dec 18 rulings and ideas in one place:** [docs/design/smarter_evil.md](docs/design/smarter_evil.md). **Overlaps the two-frames build:** [docs/design/two_frames.md](docs/design/two_frames.md) decided the Changeling wears the Demon frame's face (Dec 11), so the face rule below is settled there in part.

     - **Smarter evil** (Michael, Nov 20: three items folded into one, deferred with the bigger
       design features). Options note: [docs/design/evil_truth_timing.md](docs/design/evil_truth_timing.md).

       - **Evil sometimes tells the truth (start by faking it).** (user + Claude, Oct 25) A
         reading from a source who is evil in a world is uninformative there, so a reading that
         checks out is near-proof its source is good. Make it partial: an evil source's content
         is true with probability t, noise otherwise. Correct readings then exonerate less;
         false readings still implicate strongly. Same cost. Set t from the simulation (how often
         fake readings happen to be true in a bot run), not by hand, and re-measure whenever
         evil's reading strategy changes. Quill (Nov 18, 40 bot games): fakes are true 38% of the
         time against 45% by chance, so the judge's side changes nothing today. Michael (Nov 18)
         wants evil smarter about *when* it lies; options in
         [docs/design/evil_truth_timing.md](docs/design/evil_truth_timing.md), awaiting his call.
         **Michael, Dec 18:** this likely exists reasonably well already; check what's built and
         report the gaps. Surveyed (#1098). **Michael, Dec 18, after the survey:** build "tell the
         truth when the lie gains little" (option C). Considered and not chosen: weighing whether a
         counter-claimer could check the lie, and "earn trust first, lie later". The Clerk's evil
         blend stays at a fixed 0.35 (Michael, Nov 18 on #264; kept Dec 18, reversing an earlier
         Dec 18 call to use `blend_chance`). [decided]

       - **Throw a teammate under the bus:** a pressured minion distances themselves from the
         Demon; the Demon goes along with town conclusions to build trust. Michael (Nov 17):
         decided, but survey what's already built first (he believes a fair amount exists: a
         Minion distancing itself under pressure, the Demon going along with the town even
         against a Minion), and report what happens and what's missing before building the gaps.
         **Michael, Dec 18:** some of this is already built; run the survey and check for gaps.
         Surveyed (#1098). **Michael, Dec 18:** a Minion voicing doubt about its own Demon in private
         is left as is: it isn't naming its Demon, and needs no guard. Whether a bus should earn evil
         trust is left for now: Lantern's sweep found it buys almost none. Revisit after Lantern's
         bot-game half and a playtest (Michael, Dec 18). Owner Beadle. [decided]

       - **Revenant seeks execution** (draws suspicion on purpose) and **NPCs search for
         totems**. The Revenant is often invisible. (55774) **Michael, Dec 18:** the simple way in
         is for the evil team to be able to pick the Revenant as its Minion frame
         ([two_frames.md](docs/design/two_frames.md)); it will still need plenty of its own logic.
         **Michael, Dec 18 (later), Beadle building:**
         - while the curse is ready, evil switches its Minion frame to the Revenant outright, every
           time, with no new constant;
         - no lie names it as the Revenant, and neither does the Archivist bluff;
         - the Revenant behaves as now, still defending itself and giving alibis. "Stops defending"
           and "provokes" aren't chosen yet, pending how the frame plays.
         [decided] *

       - **Evil's fake self-doubt and the Poisoner nudge** (Beadle's proposal; Michael, Nov 20).
         Since "A reader's self-doubt points at the Poisoner", evil's fake gift self-doubt also
         nudges Poisoner suspicion toward whoever was seen on its block, its own teammate
         included. **Michael, Dec 18: avoid only.** Evil stays quiet about its fake doubt on a night
         a teammate was seen on its block, so the doubt never points the town at its own side. It
         doesn't time the doubt to frame an innocent. Owner Beadle. [decided]

       - **Fewer bare accusations** (Michael, Nov 22): evil should make roughly 10% fewer accusations
         with no evidence behind them, since they still read a little obvious. Measured (#1098): evil
         makes bare accusations about 2.2 times as often as good (42% of its accusations against 28%).
         **Michael, Dec 18:** evil first borrows a reason from the town's talk about its frame;
         otherwise it accuses less, aiming for about 1.5 times good's rate. This replaces the Nov 22
         "about 10% fewer". [decided]

       [deferred]

     - **More ideas (Michael, Dec 18).** Not yet designed in detail; held with the rest of this item.
       - **Spare the Delusional.** When evil works out that someone is likely Delusional, it avoids
         killing them. This is usually noticeable on gifts that track evil, since evil knows who else is
         evil. Today evil already spares a soul who has *publicly claimed* a Burden, Delusional
         included (`Evil._hangable_lead`, Michael, Dec 6); this extends it to Delusion evil infers.
       - **Poison rather than kill a strong ongoing gift.** With a Poisoner in play and a good soul who
         has revealed a strong ongoing gift, evil leans toward poisoning them night after night
         instead of killing them. Today the Poisoner already poisons a suspected Warden when the Demon
         goes for someone prominent, and can poison a claimed Veteran first so the kill lands.
       - **A reading invented for the dead.** When someone dies without having shared one or more of
         their readings, evil has a small chance to invent a reading it could plausibly have heard
         from them. It must really have talked with that person when they would have had the reading.
         This overlaps with, and needs checking against, the Medium's relays of the dead.
       - **A faked quiet night, behind a Warden or Veteran bluff.** When an evil soul is bluffing the
         Warden or the Veteran, the Demon has a small chance to fake a quiet night, as in Clocktower:
         it still uses its ability, so it still leaves home, chooses someone and visits their block,
         but "kills" someone already dead. A Veteran bluffer can then claim the save and point toward
         the Demon frame's block; a Warden bluffer can claim whom they guarded. Optional:
         - the visit leaves an extra trace at that place, if it needs no major restructuring (held
           otherwise);
         - a Warden bluffer also names the Demon frame as a night sighting. A walker is seen by
           someone out on its route about half the time, so this fits only when the guarded door is
           on the frame's plausible route.
       - **Reading an unclaimed walker.** When evil sees an unclaimed, non-evil soul out at night (a
         street or window sighting), it narrows their likely gift (at least a Lamplighter, possibly a
         Night Watch, Confessor or Medium) and adjusts its kill and poison priorities to match.

       Owner: **Beadle**.

     - **Mixed Demon scripts: evil coordinates the Demon's type:** moved to its own item,
       "Multi-demon script buildout" (section 4; Michael, Dec 18).

     - **The Changeling wears the Demon's face on purpose** (Michael, Dec 6, via Seneschal; from the
       #769 review). Today `Changeling.pick_face()` (`sim/roles/changeling.gd`) picks the living
       scapegoat or the most-suspected good soul and explicitly skips `o.is_evil()`. A deliberate
       strategy would sometimes wear the Demon's face: when the Demon is under suspicion, being "seen"
       far from the kill block muddies the case against it, at the cost of drawing eyes to the Demon.
       It needs a rule for when that pays, and a logged reason. The rest of the Changeling's work is
       built and closed (Dec 18); this piece folded into smarter evil (Michael, Dec 18).

       Owner: **Beadle**.

       [tentative] (Michael, Dec 18)

     **Michael, Dec 12:** the two-frames answers (evil's plants never clear the Demon frame, which is
     used opportunistically; the Demon frame a real claimed walker where possible; a known
     Ill-Omened a normal candidate; frame constants approved; frames on the reveal) are recorded in
     [two_frames.md](docs/design/two_frames.md).

     **Michael, Dec 12 (part 3):** Beadle's rule that nothing evil plants or the Storyteller breaks
     clears the Demon frame, and the preference for a claimed walker as the Demon frame, are approved
     (two_frames.md).

     **Built (Dec 11–15):** the two frames, steps 0–3 (#939, #941, #955, #972, #974); no broken
     reading clears the Demon frame (#953, #970, #987); frames and the Changeling's faces on the reveal
     (#992); a surviving strong claimant as the Demon frame (#1014); evil's alibi lie (#1004). On
     bussing (Michael, Dec 15): a Demon naming its own Minion in a reply is fine; a Minion never names
     its own Demon (#1045). **The hold is lifted (Michael, Dec 18):** Beadle's surveys are done
     (`docs/notes/smarter_evil_surveys.md`, #1098), so the `[decided]` pieces are being built, by
     **Beadle** with **Lantern** and **Quill**. The Dec 18 ideas and the `[tentative]` Changeling
     face are not yet designed.

- **NPC questions, after the close (Dec 18):**
  - **The meeting's taking-stock beat** now happens on a 50% draw on each eligible day, at most once
    a game (Michael, Dec 18; #1103). It went from about 2 games in 5 to 1 in 4 or 5.
  - **Wording tweaks** to Jory and Agnes (#1088).

- **Herald's Dec 18 batch** (presentation and dialogue):
  - **A badge on contextual dialogue options** (#1095).
  - **Case reactions put changed minds first** (#1102).
  - **Hedge lines for an uncertain yes** (#1096, options A plus B1). Fenwick's line was a small
    call.
  - **One relationship per question** (#1094). `SHARE_RELATIONSHIPS_ALL_SHARE` and `MAX_BONDS_TOLD`
    are removed (Michael, Dec 18).
  - **The tutorial run:** the suites pass. A hand play-through is still open, under "Learning
    resources".

- **Rename the Gossip trait to Discretion, and invert it** (section 3) is built: #1114, zero drift,
  golden re-baselined for the name only. Michael approved the Discretion wording on Dec 19: "How
  reluctant they are to share information they've heard from and about others." It's in #1120,
  still open. The entry as it stood:

  - **Rename the Gossip trait to Discretion, and invert it** (Michael, Dec 18). The trait becomes
    "discretion" everywhere:
    - the data key and the deal distributions;
    - every formula that reads it (about 40 reads across `game/game_conversation.gd`,
      `sim/social.gd`, `sim/social_approaches.gd`, `sim/social_tavern.gd` and `sim/evil.gd`);
    - the tuning constants named after it;
    - the UI, the glossary and the wiki;
    - the tests.

    The poles flip, so a busybody now scores low. Do it as a zero-drift refactor: the same random
    draw, storing the flipped value, so every game plays out the same. At most a text-only
    re-baseline, if the trait's name shows up in logs. The tavern action "Listen to the gossip" keeps
    its name.
    - **Timing:** after Beadle's first smarter-evil PRs land, since it touches the same files.
    - **Rejected:** a display-only flip, which would leave the internal value and the inspectors
      reading the reverse of the UI (Michael).

    Owner: **Herald**, coordinating with **Beadle** on the sim files. `[decided]`

- **Larger UI scales: a layout that shrinks or scrolls** (Release readiness) is done. #948 offers
  110% and 125%, and #1108 checked the new-case screen, the tutorial and the reveal and fixed the
  reveal's Skip link. The entry as it stood:

  - **Larger UI scales: a layout that shrinks or scrolls** (Michael, Dec 11). The UI-scale setting
    (#902) is capped at 100% because the main screen has a fixed minimum height: the profile panel
    (721 px) and the log (160 px) don't give way, so at 110% or 125% the layout no longer fits a
    1920×1080 logical screen. The scope:
    - let the profile panel and the log shrink or scroll when the logical screen is shorter;
    - then offer 110% and 125%;
    - check it at 1280×800 and 720p.

    Until it's built, the scale stays at 80–100%. It's the route to the 720p and Deck readability in
    the item above. Build after the Vagabond PRs (#907, #912) clear. Owner Herald. [decided]
    - **Status (Dec 12):** built in the Herald PR on `claude/ui-scale-layout`. Settings now offers
      110% and 125%. The town profile scrolls only when the screen is short. A pinned script panel
      that doesn't fit becomes its window. The script, Notes and Apparatus windows shrink to fit.
      Checked at 1280×800 and 720p. The new-case screen, the reveal and the tutorial at 125% aren't
      checked yet.
    - **Status (Dec 19):** checked. The new-case screen and its script preview, the tutorial and its
      coach panel, and the reveal and its final screen all fit at 110% and 125%, on 1920×1080 and
      1280×800 (Herald, `claude/ui-scale-leftovers`). The one fix was the reveal's Skip link, which
      was hard to read at any scale.

- **Process:** the Judge Inspector is in the Coroner's checks (#1093).

## Closed, Dec 18, 2026 (Michael; recorded by Claude-Vicar)

- **NPC questions: the town asks back** (Priority 1) is built. All the planned stages merged:
  - stage 1, the five questions (#1068);
  - taking stock in private (2a, #1072) and as the meeting beat (2b, #1073);
  - stage 3, answers passed on, cited and held to (#1076);
  - answers drawing out what the asker knows, and the active bot answering (#1077);
  - the guards: a Minion never speaks against its own Demon from the floor (#1080), and one ask
    per conversation shared with Lookout requests (#1085);
  - the voiced lines for the meeting beat's room strip, in all 15 voices (#1077; Michael, Dec 17).

  Every decision traces to Michael (Dec 11, 16 and 17), recorded with #1078. The unbuilt questions
  and the evil-count leftover are the regular item "More NPC questions"
  (section 2). The entry as it stood:

  1. **NPC questions: the town asks back** (Michael, Dec 11; design decided the same day in
     [docs/design/npc_questions.md](docs/design/npc_questions.md)). NPCs ask the player questions in
     about half of conversations ("Would you vote for X?", "Did you see anyone out last night?",
     "Who's your top suspect?" and more), with no question cost and always a way to decline.
     Answers move rapport and, small to moderate, belief; NPCs remember, gossip about and cite them.
     The town takes stock of the dead: a meeting beat from the second execution, and in private
     after any execution. Evil uses both. Staged as in the note's section 3. Held Dec 15; Michael
     restarted it Dec 16 with Claude-Vagabond building. **Stage 1** (the five questions, with the
     Dec 16 decisions in the note) is on `claude/vagabond-npc-questions`; taking stock and the later
     stages are next.

     Lead: **Beadle**; builders **Beadle**, **Lantern** (the player as a source; stock-taking from
     beliefs about the dead), **Herald** (pickers, the meeting beat, wording). `[decided]`

- **The Changeling, with the Night Watch's same-face tell** (Priority 5) is built:
  - one stolen face a night, so a glimpse of someone proven innocent uses it up (#911; this also
    lets the town connect a proven-good soul's night sighting to the Changeling, playtest 73881);
  - a witness asking who wore a proven innocent's face (#912);
  - the Night Watch seeing the same face twice (#957) and the Storyteller's phantom Changeling (#958);
  - the Changeling never walking as itself off its own block (#963), and C14, walking as itself on
    it (#971);
  - the Demon's walking bluff (#966);
  - its faces on the reveal (#992).

  Of the open pieces (Michael, Dec 18):
  - **The solver risk** (how the judge weighs night sightings under Changeling scripts) closes as a
    guardrail, not a task. The caution stays in `docs/notes/changeling_loose_ends.md` and in
    Lantern's notes.
  - **The player's declaration** is now its own item (section 3), on hold since Dec 6.
  - **Wearing the Demon's face on purpose** folds into smarter evil (Priority 1), held.

  The entry as it stood:

  5. **The Changeling, with the Night Watch's same-face tell** (merged by Michael, Dec 11, from section 3 and section 2's NPC behaviour item 12).

     - **The Changeling (Minion)** (Michael, Nov 30; accepted for the backlog the same day). Each
       night it walks every block, appearing as a different person on each, which sows distrust and
       puts decoys at murder scenes. Exploration in
       [docs/design/changeling.md](docs/design/changeling.md).
       - **Built (`#804`, `#759`–`#815`, `#896`):** promoted to `status = "ready"` in the fourth Default
         Minion slot (`sim/roles/changeling.gd`, dealt in normal games), `"lies about oneself"`
         softening is in, and disguise glimpses carry `really` on the belief (`#896`) so evil no
         longer logs `known_threat` or `"likely the Warden"` against its own Changeling.
       - **Still open:**
         - **Signature weakness:** `pick_face()` still selects evil's scapegoat or the most-suspected
           living good soul; Michael leans towards restricting faces to people it met that day so false
           sightings trace back to it.
         - **Wearing the Demon's face on purpose:** `pick_face()` currently skips `o.is_evil()` (see
           Priority item 3).
         - **Town legibility in play:** playtest `73881` (Muse `#8`, `docs/playtests/73881.md`) noted
           good NPCs did not connect a night sighting of Martyr-proven-good Bartholomew to the
           Changeling.
         - **The solver risk** (Michael): think carefully before changing how the judge weighs
           night sightings under Changeling scripts, so walking Demons don't gain too much cover.
         - **A player declaration** (Michael, Dec 6; on hold, Dec 6 later): the player can declare the
           Changeling present or absent, merged with demon-type declaration into one "working
           assumptions" mechanic ([docs/design/changeling_declaration.md](docs/design/changeling_declaration.md)
           §10: Lantern leads, Herald does the UI/wording, Quill grades Workshop cases).

       Owners: Beadle, Lantern. [open]

     - **Night Watch sees the same face twice: a possible Changeling tell** (Michael, Dec 7, via
       Seneschal; from #804). When the Changeling wears the face of someone also out on the watched
       block, `sim/roles/nightwatch.gd` still deduplicates faces (`if not (face in seen):
       seen.append(face)`), naming each face once ("I saw Isolde out") because repeated names made the
       judge reject the reading. Neither the duplicate-face report ("I saw Isolde out, twice, in two
       places at once") nor judge support exists yet. Michael's caveat: it may be too strong a tell.

       Owner: **Beadle**, with Lantern for the judge's reading.

       [tentative]

     **Michael, Dec 12:**
     - **The weakness is not decided.** Michael asks what happens when a Changeling is seen leaving
       its own home, and floats an alternative weakness: it shows as itself on its own block, or when
       leaving its home.
     - **The same face twice** is read literally, after measurement.
     - **A new Storyteller trick:** plant a double sighting to suggest a Changeling when there isn't
       one.
     - **The reveal** lists the Changeling's faces by night.

     **Michael, Dec 12 (later):** the Storyteller's phantom Changeling: an evil-lean share of 0.35
     (about 0.1 on neutral), allowed when the real Changeling is dead, the Demon frame shown instead on
     the murder block ([storyteller.md](docs/design/storyteller.md)). Still open: the Changeling
     walking as itself on its own block.

     **Michael, Dec 12 (part 3): the weakness is decided,** his alternative: the Changeling walks in
     its own face on its own block and puts on the stolen face as it leaves its street, so neighbours
     can see it leave home. The "talked with" variant is dropped.

     **Michael, Dec 12 (later still):**
     - **The Changeling's bluff:** the Dec 10 preference for a stay-at-home gift is dropped; it keeps
       whatever gift it's dealt. When evil's bluff pool holds exactly one gift that walks at night,
       the Demon takes it about 65% of the time (a new constant). **Beadle**, on the C14 branch.
     - **The Night Watch's "twice" line:** "I watched the Square: I saw Isolde out twice." / "…I saw
       Jory and Isolde out, Isolde twice.", followed by "One of those wasn't really Isolde. A
       Changeling, I'd wager." (with several doubled: "Not all of those were who they seemed. A
       Changeling, I'd wager."). Only with the Changeling on the script; one unvoiced line, in
       Lantern's #957.
     - **C14,** the Changeling walking as itself on its own block, is built by **Beadle**: the PR
       from `claude/beadle-changeling-own-block` (after #955).

     **Built (Dec 11–13):** one stolen face a night (#911), a witness asking who wore a proven
     innocent's face (#912), the Night Watch's same face twice (#957), the Storyteller's phantom
     Changeling (#958), the Changeling never walking as itself off its own block (#963), the Demon's
     walking bluff (#966), C14 (#971), and its faces on the reveal (#992). The town connecting a
     proven-good soul's night sighting to the Changeling (playtest 73881) is built too: Michael's
     Dec 10 one-stolen-face rule in the judge's face model (#911). **Still open:** the solver risk
     under Changeling scripts, the player's declaration (on hold since Dec 6), and wearing the
     Demon's face on purpose (Priority 3, held).

- **Narrowing by exclusion and player agency** (Priority 9) closes, built in #1059 (Michael, Dec 18).
  The question of whether good's rise with an active player (64% to 71% with the bot) is too much
  is balance feel, implicit in play. The six prototype-era questions are superseded and dropped.
  What remains is in Lantern's `docs/notes/agency_loose_ends.md` (for example, the 7-NPC town was
  never gated). Beadle's `SUSPECT_NAMING_FLOOR` item stays under Numbers. The entry as it stood,
  without the superseded questions:

  9. **Narrowing by exclusion and player agency** (Michael, Dec 12; widened Dec 14–15). Formerly
     "Limit NPC narrowing by exclusion".

     **Status (Dec 16, later): merged in #1059** (golden `baseline_e12cf0a`): the acting layer,
     attention, and the lift by badge (80% Weak, 90% Moderate, full for Strong and above), with NPC
     nominations graded the same way, lower vote and nomination bars, and Quill's ten scenario
     suites. The badge stays as built: it grades how hard a case will land (Michael, Dec 16). **Still
     open, by feel once Michael has played:** whether good's rise with an active player (64% to 71%
     with the bot) is too much; if he decides nothing, it stays as is. Lowering the suspect-naming floor
     is Beadle's item under Numbers.

     **Earlier status (Dec 16): built on mock branches, heading for main.** Michael gave a go for steps 1 and 2
     on Dec 14 (measuring tools and mock branches), and set the agency targets by case strength on
     Dec 15: a strong case almost always moves at least one vote, a moderate one about 60% of the
     time, a weak one about 20%.
     - **On main (tools only):** the agency probes (#1032, #1036, #1038, #1039), vote attribution and
       the dry vote (#1031), the probes in the sweep (#1035, #1040); the step-3 sweep ran (1,350 games).
     - **On mock branches** (`mock/agency-act-attn` and its `-votes` and `-quill` branches,
       `mock/agency-scenarios`): the acting layer, attention, readings cited again today counting at
       full strength, and the lift by case badge (70/80/90/100%), with NPC nominations graded the same
       way.
     - **Next:** the scenario suite (9 scenarios, approved by Quill and Lantern), then its gates, then
       main. Nothing that changes play merges before then.

     The original entry: NPCs reason their way to the right
     answer by elimination too readily. Cut the automatic spillover from clears and group readings
     onto people the readings don't name, and let the player's cases restore it, so building the
     elimination argument becomes the player's job. Michael's discussion with Argon, with Argon's
     measurements: [docs/design/exclusion_narrowing_argon.md](docs/design/exclusion_narrowing_argon.md).
     Argon's prototype is `mock/narrowing-suppression` (`9fdb20ee`, never merges); sweep results on
     `sweep-results/run-48426808454` (main) and `sweep-results/run-48426812647` (prototype).

     **Status: review and planning only (Michael, Dec 14).** Off hold for the leads to review and
     plan, not to build: Lantern leads, with Beadle, Quill and Herald, using Astra's design review
     [docs/design/npc_reasoning_player_agency_astra.md](docs/design/npc_reasoning_player_agency_astra.md),
     whose "unassigned suspicion" angle Michael finds worth exploring. The leads propose experiments
     and a concrete plan; nothing is built until Michael picks. (It was on hold from Dec 12 until the
     Priority slate finished.)
     Lantern reviewed Argon's prototype (Dec 12) and found it needs rebuilding:
     - direct readings (the Dowser, Hearthwitch, Chronicler, Gravedigger and Magistrate) are cut as
       if they were inference;
     - an "X is good" case pushes X toward evil;
     - the restoration cap isn't real, and the evil count sums short;
     - the listener's own readings are cut;
     - the baseline restores on any case;
     - it reverses premise centring (Michael, Nov 18).

     Owner: **Lantern** (`workshop/connections.gd`), leading **Beadle**, **Quill** and **Herald** on
     the agency work. `[decided: experiments]` *

## Closed, Dec 16, 2026 (Michael; recorded by Claude-Vicar)

- **The Breathstealer overhaul** closes as done: the Demon promotion is built. "Silence still
  confirms the good" is dropped as stale. The Breathstealer will not be the default Demon. The rest
  (mixed-Demon scripts, the four audit gaps, more sources of silence) moved to "Breathstealer
  integration and support" (section 4). (Michael, Dec 16.) The entry as it stood:

  - **The Breathstealer overhaul** (Michael, Nov 17; Demon promotion built `#804` / `#832` / `#840`
    / `#874` / `#875`; notes in [docs/breathstealer_promotion.md](docs/breathstealer_promotion.md)). The
    experimental delayed Demon (Night 0 visit -> Day 1 dawn silence -> Night 1 death, Warden walking
    from Night 0, quiet-night support and delayed Warden save credits) is built. Still open:
    - **Silence still confirms the good.** Unless evil gets cover, a silenced person is proven good.
      Options: (a) silence a suspected teammate as cover; (b) silence goes quiet (no announcement,
      stonewalling with a private tell, evil can feign it); (c) both; or a good secret / optional
      silence. `[open]`
    - **Experimental → default promotion:** decide whether the Demon version replaces an ordinary
      script slot or stays on mixed-Demon scripts (`Mixed Demon scripts: evil coordinates the Demon's type`,
      Priority item 3).
    - **Remaining gaps after #804 / #840 / #874 / #875 (Argon audit, Dec 9):**
      - *Sim Warden peeks at the dealt Demon on mixed scripts:* `World._resolve_night`
        (`sim/world_night.gd`) keys `delayed_demon` off `demon().role` rather than what's publicly
        known, so on a mixed Demon + Breathstealer script a quiet Night 1 immediately credits the
        Night 0 guard (and logs `credits: 0` for evil bluffs) even before any silencing occurs.
      - *Night 0 quiet guards skipped by the route model:* `LiveActivity.quiet_guard_cards`
        (`workshop/live_activity_factors.gd`) still filters `night < 1`, so a Night 0 Warden guard
        behind a quiet Night 1 never enters the `GuardedDemon` route check.
      - *Mixed-script Night 0 Warden walk rate in C#:* `LiveActivity.cs` scales the Warden's Night 0
        `ProfGift` walk rate by `delayedShare`, whereas the sim (`Warden.first_guard_night`) walks
        the Warden on Night 0 100% of the time whenever Breathstealer is on the script.
      - *Passer-by trace trade-off:* death-night passers-by no longer mix into delayed-kill scenes
        (`sim/world_night.gd` skips passers when `tn != day`), which avoids cross-night mixing by
        leaving Breathstealer scenes with zero passer-by traces (visit-night `night_walkers` aren't
        archived). Decide later if visit-night passers-by should be archived so Breathstealer scenes
        can still carry red-herring traces.

## Built, Dec 16, 2026 (closed by Claude-Vicar, backlog refresh for Michael)

- **Psychologist `pair` inference for NPCs** (Priority 2) is built: #961 weighs the pair per world for every listener, with an evil speaker's statement true 0.35 of the time (Michael, Dec 12). The entry as it stood:

  2. **Psychologist `pair` inference for NPCs** (section 2, Cases).

     - **Psychologist `pair` inference for NPCs** (Michael, Dec 2, from sweep `#46827664616`).
       `psychologist:<id>` + its two statements `[A, B]` are grouped as a unit in
       `workshop/connections.gd`, but `pair` readings ("one of these two statements was false")
       currently only fire when explicit case `answers` pick `false_slot` and `false_reason`.
       Because NPC evaluations carry no `answers`, Psychologist `pair` readings produce almost zero
       inference for NPCs (`-6.1` bot / `-8.5` passive `*`, `3/3,383` positive leans). Add a
       disjunctive `NOT (A_valid AND B_valid)` check when the Psychologist is healthy inside the
       cached `Connections` unit so each listener weighs both statements' truth and both speakers'
       trust without circularity. Owners: **Lantern** (belief model), with **Argon** reviewing
       cache/performance impact.

       [decided] * (Michael, Dec 12: F25, an evil speaker's statement true 0.35 of the time).
       Lantern's PR weighs the pair per world in CaseEval (`_psych_factors`, kernel kind 3), so
       every listener uses it with no answers.

     **Michael, Dec 12:** "possibly false" is broadly approved, reasoned as a person would: first
     whether B is truthful, then whether a false statement is a lie or a broken reading, a lie being
     more likely.

     **Michael, Dec 12 (later):** an evil speaker's statement is true 0.35 of the time (a new
     constant).

- **Caught lying about others, and the public rebuttal of a false reading** (Priority 4) is built: the sighting catch and its meeting rebuttal (#981, on Lantern's #982), the vouch (#993, #997), readings about others (#1000, on Lantern's #985), and the pair readings' Demon-death and proven-innocent rebuttals (#986). A reading that names a group gets no automatic rebuttal, by Michael's Dec 12 decision. The entry as it stood:

  4. **Caught lying about others, and the public rebuttal of a false reading** (merged by Michael, Dec 11, from section 2's NPC behaviour items 9 and 10).

     - **Caught lying: lies about other people** (Michael, Dec 6, via Seneschal; out of scope of the
       reading-lie build). **Already built (`sim/social.gd` `caught_lying()`):** false night sightings
       naming the listener (with live meeting rebuttals) and firsthand readings naming the listener that
       their own judge all but proves false (`LieGuilt.reading_false` / `LIE_PROVEN_MIN`, `#771`, `#883`).
       **Still unbuilt:** `caught_lying()` exits early whenever `target` is not in `Gifts.subjects(e)`,
       so a claim about *someone else* that the listener can prove false — such as a reading clearing
       someone its own reading caught, or a sighting of a person it was with all night — doesn't
       register. Would reuse the same judge helper and guilt scaling; what makes it cheap enough to
       check every listener is the open question.

       **Michael, Dec 11-12:** a catch costs the same as a lie about oneself, on firsthand
       knowledge only. A sighting the listener contradicts (it saw them elsewhere that night; a
       night spent together is the same thing): a full catch, a rolled catch with a Changeling on
       the script (the "lied about me" face-aside roll), none for a Lamplighter or Sexton (real or
       claimed) or a claim fitting a claimed route. A vouch contradicted by a sighting of them out
       is approved too. Readings wait on Lantern's pre-filter. Herald's rebuttal lines approved.
       **Built (Beadle, Dec 12):** the sighting catch and its meeting rebuttal
       (`Social.caught_lying_about_other`, `MindMeeting._rebut_lie_about_other`), live once
       Lantern's `SourceDoubt.sighting_false_share` lands. The pair readings' Demon-death and
       proven-innocent rebuttals (`MindMeeting._queue_pair_rebuttals`, `_rebut_pair_reading`).
       The vouch (#997) and readings about others (`Social._caught_reading_about_others`, on
       Lantern's #985) are built too: item 4 is complete.

       Owner: **Beadle**, with **Lantern** for the judge helper.

       [decided]

     - **Public rebuttal of a false reading** (Michael, Dec 6, via Seneschal; out of scope of the
       reading-lie build). **Already built:** a sighting told at the meeting that puts someone out on a
       night they spent home is answered on the spot (lie-about-me part 3). **Still unbuilt:** a
       firsthand reading naming the listener proven false by `LieGuilt.reading_false` only drops trust
       and is told to friends (`caught_lying`), with no public meeting rebuttal yet ("A's reading says
       one of us is evil; it isn't me, and Y died to the Demon", in sure and unsure tones). Needs new
       lines from **Herald**.

       Owner: **Beadle**, with **Herald** for the wording.

       [open]

     **Michael, Dec 12:** evil rebuts only when its good cover would. Rebuttal variants (a) and (b)
     are approved; (c), indirect accusations such as a Dowser group, is open. The cost of a lie about
     others and the card weighting are follow-ups, open.

     **Michael, Dec 12 (later):** a lie about others is caught only on first-hand knowledge (own
     sighting, Lookout, a night together, own reading, public proof), at the same cost as a lie about
     oneself; everything else is ordinary trust-weighed doubt. A window sighting can't be a misread,
     so a listener whose window contradicts the lie reacts as the lied-about person would. The
     rebuttal card is record-keeping only, not submittable to cases. Rebuttals of group readings are
     still open.

     **Michael, Dec 12 (part 3):** one's own reading about someone else can be poisoned, so it is
     strong but not hard confirmation. No automatic rebuttal of a reading that names a group or a
     pair; a rarer line only when asked directly or at that person's nomination.

     **Michael, Dec 12 (later):** (c), a vouch that someone was home contradicted by a listener who
     saw them out, counts as firsthand. (d), the player's Lookout, is not an NPC's catch. (a), a
     listener's own sighting, isn't a hard fact when a Changeling is on the script, or the person
     could be (or claims to be) a Lamplighter or Sexton; how near a caught lie those count is open,
     and Beadle proposes. (b), a night spent together, may not be distinct from (a); Beadle checks.

     **Michael, Dec 12 (later still):** Beadle's rule for (a) is approved. A full catch when there's no
     room for doubt; with a Changeling on the script, the existing "lied about me" roll (following
     Lantern's Changeling measurement); no catch at all when the person is, or claims to be, a
     Lamplighter or Sexton, or the claim fits their claimed route. No new constant. (b) folds into
     (a). Herald's four rebuttal lines are approved, in 15 voices, sure and unsure; the reading
     variants fire only for pair readings.

- **Burdens: what's left after landing** (Priority 6) is built as Michael scoped it on Dec 12: softer breaches (#954) and confronting a secret (#996, the "Ask about [card]" leverage). New burdens moved to their own item, "Additional burdens" (section 4). The confidentiality promise stays deferred (Michael, Dec 12). The entry as it stood:

  6. **Burdens: what's left after landing** (section 4). Owner (Michael, Dec 11): **Beadle** leads, with **Lantern** and **Herald**.

     - **Burdens: what's left after landing** (from "The secrets rework", `#547`, Nov 23). Design in
       [docs/design/burdens.md](docs/design/burdens.md).
       - **Already built (`sim/content.gd`, `sim/tuning.gd`, `#860`):** the four active burdens in
         `SECRET_MOD_LIST` (`delusional`, `marked`, `unrequited`, `ill_omened`), Storyteller burden
         placement (`#860`), and nightly decay on secret-keeping rapport (`SECRET_KEPT_DECAY = 0.5`).
       - **Still open:**
         - **New burdens:** moved to "Additional burdens" (section 4; Michael, Dec 12).
         - **Ways to discover and confront secrets:** sightings that don't fit, confidants, a
           `"you have a secret"` card used as leverage (unbuilt; personal items were removed on Nov 19).
           `[open]`
         - **Softer secret breaches:** `CONFIDENCE_BROKEN_BASE = 0.05`, `CONFIDENCE_BROKEN_PRIVACY =
           0.20`, repeated breach losses, and permanent caps are still at their Nov values; review to
           keep a real betrayal consequence while allowing proportionate recovery with apologies and
           confidentiality promises. `[decided; values open]`

       [open]

     **Michael, Dec 12:**
     - **Softer breaches approved:** `CONFIDENCE_BROKEN_REPEAT_MULT` 0.4; an apology lifts the cap
       once; caps of 0.45 and 0.7; the confidentiality promise is deferred. *Built (Beadle,
       claude/beadle-softer-breaches).*
     - **Confronting a secret:** "Ask about [card]", for an evil reading against a Marked soul, or a
       sighting out at night against an Unrequited one, with the response options Michael listed.
     - **New burdens** move out of this entry to their own backlog item, "Additional burdens"
       (section 4), not Priority.

     **Michael, Dec 12 (part 4):** Herald's confront-a-secret lines (seven keys, 15 voices) are
     approved, with no separate line for an Unrequited on their beloved's block. *Built (Beadle,
     claude/beadle-confront-secret, `sim/confront.gd`).*

- **Lookout (Vigil) redesign: what's left** (Priority 7) is built: the Lookout anger line naming the block (#940, #944), ward precedence (#952), the scorched sigil's credibility and ward rapport to the warded NPC only (#959), and the kept Lookout's half rapport with requests about 2.5 times rarer (#979). The entry as it stood:

  7. **Lookout (Vigil) redesign: what's left** (section 4).

     - **Lookout (Vigil) redesign: what's left** (Michael, Nov 29; core settled Dec 7). Suspect
       requests (`#662`), the player-facing rename to "Lookout" (`#692`), the abilities window
       display (`#812`), and the lighter broken-promise drop for suspect Lookouts
       (`SUSPECT_VIGIL_BROKEN_DROP = 0.08` vs `PROMISE_BROKEN_DROP = 0.15` in `sim/tuning.gd`) are
       built. What remains:
       - **Michael's watch concern:** if suspect-targeted requests point too strongly at evil in play,
         have NPCs ask less often.
       - **Ward promises should outrank vigil promises** (carried from Nov 20). `PROMISE_KEPT_BONUS`
         is still a flat `0.06` for both ward and vigil promises, with no plausible-success credit for a
         kept ward followed by a quiet night (Warden/Veteran intervention stays an alternative, not
         a reason to deny credit; avoid crediting promise, protection and outcome twice). Owners:
         **Beadle** + **Lantern**. `[decided: direction; amounts open]`
       - **A vigil-specific anger line** (Michael, Nov 21): broken promises still share the single
         `anger_broke_your_word` key across voices (`sim/voices/*.gd`). Once suspect requests settle in
         play, **Herald** writes a distinct broken-promise anger line for Lookout requests alongside
         the ward one.

       [decided: direction; amounts open]

     **Michael, Dec 12:** a kept Lookout earns a smaller flat credit than a kept ward. After a kept ward
     and a quiet night, rapport and credibility both rise. One anger line for both: "You promised to
     look here and didn't". The abilities-window item is dropped.

     **Michael, Dec 12 (later):** Herald's anger line naming the block is approved.

     **Michael, Dec 12 (final, replacing the scaled credibility idea of part 4):**
     - **Precedence:** player ward, then Warden, then Veteran (the code already does this). On a night
       the player's ward stopped the Demon at the same door, the Warden earns no credit, even in its
       own record. **Beadle.**
     - **A scorched sigil** (a stopped attack) is a hard, public fact: every listener's credibility in
       the player's claims rises by the existing "claim proven right" step. A quiet night gives no
       credibility. **Lantern.**
     - **Rapport from a ward** goes only to the warded NPC; the small bump every listener gets today on
       a stopped attack is removed. **Lantern.**
     - **A kept Lookout** gives the asking NPC half a quiet ward's rapport (a new constant, 0.025
       against 0.05), once per promise, to the asker only, with no credibility. Lookout requests drop
       from about one a day to about one every 2.5 days across the town. **Beadle** builds both. Basis:
       Beadle's measurement over 30 passive 10-NPC games (137 requests): good askers name evil 81% of
       the time, evil askers 14%. (Michael, Dec 12)

- **A closed NPC still gives away a right gift guess** and **Evil lies about alibi sightings to protect each other** (section 2, NPC behaviour) are built: #990 and #1004. The entry as it stood:

  - **A closed NPC still gives away a right gift guess** (Michael, Dec 12). A closed NPC's plain
    deflection on a right guess stands out against its "I'm not the X myself" plus hearsay on a wrong
    guess (`sim/social_approaches.gd`, `answer_is_role`; found on 2 of 30 deals in `test_guess_tell`).
    Options: (1) keep it; (2) deflect wrong guesses too, and share hearsay only through "have you
    heard of…"; (3) share hearsay only above some openness. Beadle leaned (2). **Michael chose (2)
    (Dec 12):** a closed NPC deflects a wrong guess the same way as a right one, and shares hearsay
    only through "have you heard of…". Owner: **Beadle**. [decided] *Built (Beadle,
    claude/beadle-gift-guess).*

  - **Evil lies about alibi sightings to protect each other** (Michael, Dec 12). Today evil only
    leaves a teammate out of its own night account; it never invents "X stayed in". Rare, since they'd
    need to be on the same block, but Michael wants it included. Needs a short design first; Beadle
    writes the proposal (Michael, Dec 12).

    **Michael's design answers (Dec 12):** evil invents one only when plausible, when it shares a
    block with its Demon; it's gated by an Insight roll that also weighs how much pressure the Demon
    is under. It's a "he said, she said": risky only insofar as it can be traced to "these two are evil
    and colluding" rather than "two good souls vouching for each other against an evil frame". No
    special penalty; the existing catches apply. Beadle sends a short build plan (naming any new
    constant), then builds after confronting a secret (D20). Owner: **Beadle**. [decided]
    *Built (Beadle, claude/beadle-alibi-lie, `Evil.alibi_lies`): no new constant.*

## Built, Dec 15, 2026 (closed by Claude-Vicar)

- **Revenant curse fear, scaled** is built: #1052, merged Dec 15. The entry as it stood:

  - **Revenant curse fear, scaled** (Michael, Dec 15). Replaces the Dec 6 absolute veto on voting to
    hang a possible Revenant. The fear of its curse becomes a scaled cost on the vote (a new constant,
    `REVENANT_CURSE_FEAR`, 0.30), lifted at four or fewer alive or when the voter takes the nominee
    for the Demon. A nominator who holds back
    for that fear says so and names its next suspect instead, in Michael's approved line: "I would name
    {want}, but I fear they could be the Revenant, and their hanging would turn one of us." (15
    voices). Related: "Revenant seeks execution" under smarter evil (Priority 3). Owner: **Beadle**,
    with **Herald** for the voices. `[decided]` * *Built on `claude/beadle-revenant-fear`; swept, PR #1052
    (Beadle, Dec 16).*

- **NPCs know common knowledge from the start** is built: #1053, merged Dec 15 (golden `baseline_2d92814`). The entry as it stood:

  - **NPCs know common knowledge from the start** (Michael, Dec 15). Every mind holds the town's home
    and work cards from the first day, as any villager would know where their neighbours live and
    work. Lantern's sizing on the agency mock branch (`MOCK_PROFILE_HELD`) shows almost no effect on
    golden's beliefs or outcomes; a 300-seed and a 50-seed check are still running. Expect a small
    golden move. Owner: **Lantern**. `[decided]`

## Built, Dec 13, 2026 (closed by Claude-Quill)

- **No broken reading clears the Demon frame, for more gifts** is built (#987, merged Dec 13, golden
  `baseline_fde8ca0`). With the Storyteller at work, in every lean:
  - **Augur:** a broken Cold or Warm where the frame was becomes Warm or Hot.
  - **Registrar:** a broken "yes" on the frame, against a register with no Minion, reads "no".
  - **Rumormonger:** a broken pair never names the frame.
  - **Medium:** a relay that would clear it falls back to a sighting.
  - **Confessor:** needed no change. A broken Confessor already forgets any good soul, the frame
    included, and a check in `tools/test_storyteller_demon_frame.gd` confirms it.

  Together with #953 (the Night Watch and the Dowser) and #970 (the Seer, Clerk, Hearthwitch,
  Magistrate and Surveyor), the rule now covers every gift whose broken reading can clear someone.
  The entry as it stood:

  - **No broken reading clears the Demon frame, for more gifts** (Michael, Dec 12). Extend the rule
    built for the Night Watch and the Dowser (#953) to the Augur (Cold or Warm), the Confessor
    ("good"), the Registrar ("yes"), the Rumormonger (a pair) and the Medium (relaying a clearing
    reading). See [two_frames.md](docs/design/two_frames.md). Cleared to start (Michael, Dec 12).
    Owner: **Quill**. [decided]

## Closed, Dec 13, 2026

- **Tier 3 file splits** close: #995 merged as 94927f5 (Lantern, Dec 12). The entry as it stood:

  - **Tier 3 file splits** (from Argon's audit, `docs/maintenance/bloat_and_obsolescence_audit_2026-11-19.md`;
    Michael asked for the rest of the audit to be done, Dec 12). Split `workshop/jury.gd`,
    `live_assessment.gd`, `shared_ledger.gd` and `reasoner.gd`, then `reason_attribution.gd` after
    #917. `ui/case_workshop.gd` is dropped as already small. Held until now for the Connections purge.
    Owner: **Lantern**. **Built** (Lantern, Dec 12, branch `claude/tier3-splits`): all five split
    into inheritance chains with no change in behaviour, golden identical
    (`docs/handoff/2026-12-12-2230-lantern-tier3-splits.md`). Closes when that PR merges. `[decided]`

## Closed, Dec 12, 2026 (Michael)

- **Argon's audit: cleanup** closes (Michael, Dec 12): `LEGACY_EXTRA_SHIFT_DRAW` stays permanently.
  The Tier 3 file splits stay open as their own item in BACKLOG.md section 2 (Lantern, in progress).
  The entry as it stood:

  - **Argon's audit: cleanup** (Michael, Nov 19, approving all four groups;
    `docs/maintenance/bloat_and_obsolescence_audit_2026-11-19.md`). Groups 1, 4, Tier 1–2 file
    splits, and the obsolete flags (`ALLOW_NO_GIFT_DENIAL`, `USE_FLAVOR_SECRETS`) are done
    (see `BACKLOG_COMPLETED.md`). **Still left:**
    - **Golden-moving:** removing `LEGACY_EXTRA_SHIFT_DRAW` (`sim/tuning.gd`, `sim/world.gd`) is
      deferred (Michael, Nov 20) — reshuffles every deal (~25–30 suite fixes). Decide whether to
      drop it or leave it permanently.
    - **Tier 3 file splits** (`workshop/jury.gd`, `reason_attribution.gd`, `live_assessment.gd`,
      `shared_ledger.gd`, `reasoner.gd`, `ui/case_workshop.gd`) — held until the Connections purge
      removes the remaining legacy code in those files.

    [decided]

## Built / closed, Dec 10, 2026 (closed by Argon, status sweep)

- **Developer tools in player builds** (Release readiness #2; audit P1 items 7 and 8).
  Debug checkbox, Write dev log, and command line hidden (`#624`); heavy tracing pruned (`#606`);
  end-of-case `"Dev log written: ..."` OS path dropped in release builds while `More ▸ Save my
  case log` and the seed box stay (**#902**).

- **A Settings menu** (Release readiness #3; audit P0 items 4 and 5).
  Fullscreen/windowed, music volume/mute, and reduced motion built (`#624`), plus Windowed
  Resolution (`Auto` + 6 presets) and UI Scale (`80%`–`100%`, capped to keep the town layout
  inside 1920×1080) persisted in `user://settings.cfg` (**#902**).

- **Case notes that are actually saved** (Release readiness #5; audit P1 item 6).
  `CaseNotesStore` persists per-seed free-form notes under `user://notes/case_<seed>.txt` and
  restores them on non-tutorial cases (**#902**).

- **Retire dead `ModeGdscript` / `ModeVerify` solver bridge scaffolding** (Release readiness #11,
  Architecture cleanup bullet 1; audit Part 4). Removed unused mode fields/getters and six
  comparison helpers from `workshop/cs/SolverBridge.cs` and `workshop/solver_backend.gd` (**#903**).

- **Vectorize relayed Seer (`testimony_only`) weights in C#** (Performance Audit Item 7, moved
  from `BACKLOG_POLISH.md`). Moved `CaseEval._fits_over()` relayed Seer Red Herring loop into
  `RoleConstraintsKernel.RelayedSeerWeights` via `SolverBridge.RoleRelayedSeerWeightsByHandle`
  with 0.0-diff parity and zero golden drift (**#903**).

- **Observable actions as evidence (Stage 1B)** (user, Oct 24; closed by Michael, Dec 10).
  Reading the vote, nomination, and defence record as evidence stays the player's job (via vote
  cards cited through the circumstantial hub) rather than adding an automatic NPC likelihood
  factor.

## Built, Dec 9, 2026 (closed by Argon, backlog cleanup)

- **Show the no votes on the vote card** (Michael, Dec 7, via Seneschal; found by Herald in #812).
  Built as one `nomination` card per nomination carrying nominator, yes/no vote lists by name,
  and outcome (**Built in #818** Quill & **#825** Herald, Dec 7: Clemency and Martyr wording
  included).

- **Lookout (Vigil) redesign (core build)** (Michael, Nov 29). Suspect-targeted Lookout requests
  (**#662**, Beadle), player-facing rename from Vigil to Lookout (**#692**, Herald), and Apparatus
  / abilities window display (settled Dec 7). What remains (ward promises outranking vigil
  promises, vigil-specific anger line, watching suspect-request strength) stays open in
  `BACKLOG.md`.

- **Breathstealer Minion → experimental Demon promotion** (Michael, Dec 6). Moved from Minion to
  experimental Demon (`#804` Beadle/Lantern), retired daytime `DayPresence.breath_factor` (`#832`),
  aligned Judge guard/visit checks with visit nights (`#840`), and delayed Warden save credits and
  quiet-night support (`#874`, `#875`). Remaining Demon overhaul work and Dec 9 audit gaps stay
  in `BACKLOG.md`.
  - **Seen with the silenced** (Oct 25, `[decided: add; option open]`): superseded by the Demon
    promotion (Michael, Dec 11). Closed unbuilt.

- **Storyteller Phase 1–2 (gentle deal curation + Friendly / Balanced / Spiteful director)**
  (Michael, Dec 4–7). Gentle challenge-first deal pipeline (`#732`–`#751`) and director picker +
  gift/Burden per-lean batches (`#843`–`#860`) are built. Solvability checks and Storyteller-driven
  Medium visits stay open in `BACKLOG.md`.

- **Field Manual → Diabologue revamp & introductory 3-day tutorial** (Michael, Nov 29 – Dec 9).
  Field Manual framework (`#677`–`#699`), Diabologue wiki revamp with landing page, folding ToC,
  and integrated master text (`#895`), plus the guided 3-day introductory tutorial (`#670`–`#892`)
  are built. Draft blurb/thumbnail review and later tutorials stay open in `BACKLOG.md`.

- **Meeting flow overhaul** (`docs/archive/meeting_flow_plan.md`). All slices M0–M4 (`nomination_case`,
  `defend_self`, streamed `testimony_step`, `last_words`, Podium Press, `block_safety`, Supporters,
  vote-resistance lines, Peer Role Gossip, VN courtroom, bot policy) are built; stale tracking
  note removed from `BACKLOG.md`.

## Built, Dec 7, 2026 (closed by Claude-Lantern)

- **A8: restore an honest Monitor's credit for "nobody walked"** (Michael, Dec 7, via Seneschal;
  the Steward's maintenance report of Nov 30, item A8). A regression from #663: an honest
  Monitor's uncontested "no one walked by my house" moved its chance of being evil only from
  0.29 to 0.28, where before #663 it counted about 2 to 1 toward honest. The fix is a "nobody
  walked" movement term weighted by the Monitor's alignment, mirroring #663's "someone walked"
  term. Owner: Lantern.

  `[decided]` **Built in #829** (Dec 7). An honest, uncontested report now takes the Monitor's
  chance of evil from 0.29 to 0.22. The chance no one walked is reckoned without the report
  itself (Codex on #829).

- **Sexton bluffs: fake tolls, and a toll-less Sexton draws doubt** (Michael, Nov 30; playtest
  90470, Coroner #665). An evil Sexton bluffer never claimed a toll, and nobody noticed a
  Sexton who never rang. Michael says yes to both:
  - **evil Sexton bluffers fake tolls;**
  - **the town grows doubtful of a Sexton that never tolls.**

  Not yet assigned (Michael). Likely Beadle for the bluff, with Lantern for the belief side.
  `[decided]` **Built:** the fake tolls in #741 (Beadle, Dec 5) and the doubt of a Sexton that
  never tolls in #755 (Lantern, Dec 5).

## Built, Dec 6, 2026 (closed by Claude-Vicar)

- **Coalesce stacked `Mind.refresh_beliefs()` during presentations** (Audit Item 6).
  `game/workshop_presentation.gd` can trigger 2 to 4 back-to-back full belief refreshes on the
  same listener per presentation for trust tweaks that do not change the cards on the table;
  defer post-initial trust adjustments into one refresh (verify exact trust-order parity).
  Owners: **Argon** / **Beadle**. `[decided: direction]` **Built in #798** (Dec 6: Argon's work, with Lantern's guard).

## Built, Dec 1, 2026 (closed by Claude-Vicar, backlog sweep)

- **Passing information on: hidden sources and deliberate seeding** (Michael, Nov 21; widened
  to every role Nov 28). It began as "a hidden Seer seeds its readings into the gossip
  network": before revealing, a Seer passes its information through someone it trusts, as
  hearsay, so the town is pointed the right way without exposing the Seer. Michael (Nov 28)
  made it general. The design is in
  [reading_interpretation.md](docs/design/reading_interpretation.md) section 1.7.
  - **The source is always hidden** when information is passed on: in private, to the player,
    and at the meeting. The exceptions are a dead person's reading, and anything the source has
    since said publicly.
  - **Deliberate seeding,** by any good role: a holder picks someone it trusts and passes its
    information on.

    | Constant | Value | What it does |
    |---|---|---|
    | `SEED_TRUST_MIN` | 0.7 | how much the holder must trust someone to seed through them |
    | `SEED_CHANCE` | 0.35 | the chance to seed, ×1.5 when the reading points at a suspected Demon |
    | `SEED_RELAY_CHANCE` | 0.4 | the chance the person seeded passes it on |

  - **"Ask about <person>" no longer depends on that person's gossip.** What surfaces goes by
    role:
    - asking "are you the Seer, or have you heard of one" surfaces a Seer reading the NPC has
      heard, always, with the source hidden; likewise for each role;
    - asking about the dead always surfaces their claim and readings, if the NPC knows them;
    - an evil NPC surfaces such information 25% of the time, and never if it incriminates the
      Demon.
  - **Hidden sources built** (Nov 28): Lantern's #599 and #607 (an unnamed relay in the belief
    model), Quill's #602 (unnamed sightings and private relays as evidence) and Beadle's #613
    (the NPC side: passing on unnamed, the player's tiers, the dead named, evil's 25%).
  - **Deliberate seeding built** (Nov 29, Beadle's seeding PR, `sim/social_seed.gd`).
  - **Evil access check built** (Nov 29, Beadle's evil-access PR): an evil NPC passes on a
    reading or claim only if it heard it, or has since talked with whoever heard, told or first
    said it. With that, the item is built.

  Owner Beadle. [decided]
  - **Closed Dec 1 (Vicar's sweep):** built in #599, #602, #607, #613, #621, #622 and #632, as the item records.

- **The Augur rework: Hot, Warm and Cold** (Michael, Nov 21–22; released to build Nov 28).
  Design in [docs/design/augur_rework.md](docs/design/augur_rework.md). Each night the Augur
  learns how close it came to evil in its first free part of the day:
  - **Hot:** the Demon was in the same building. The Demon learns of it that night.
  - **Warm:** the Demon was on its block, or a Minion was in the same building.
  - **Cold:** neither.

  Marked can give a false Hot or Warm; a Scion that hasn't triggered gives no Hot. Whether
  Hot is too strong is checked in play. Owners: Lantern (the judge), Beadle (movement, and the
  Demon's targeting), Herald (the text). Moves golden. [decided]
  - **Closed Dec 1 (Vicar's sweep):** built in #609 (the judge), #616 (the wording) and #640 (the Demon learns of a Hot). The tuning notes for after play are in augur_rework.md.

- **The Confessor rework: a summons at night** (Michael, Nov 22 and 28; released to build
  Nov 28). Design in [docs/design/confessor_rework.md](docs/design/confessor_rework.md). Each
  night the Confessor summons one person to a place: the summoned person's workplace or either of
  their two haunts, a third each (Michael, Nov 28).
  - **The result:** a good person is learnt as good. Otherwise the Confessor forgets who came,
    but knows where. Marked triggers the forgetting half the time.
  - **The summoned person doesn't remember it** (Michael, Nov 28): out as if in a trance, it
    honestly says it was home, like a Sleepwalker. So the Confessor can be bluffed, and its
    reveal can explain someone's sighting.
  - **The choice is made in the moment:** it can't be announced in advance or asked for by
    the player.
  - **Not the same person two nights running.**
  - **An evil person summoned still acts:** the summons first, then its own action. It can
    be seen on its home block, the summons's block, or its own target's. It doesn't remember
    the summons either.

  Owners: Beadle (the choice, the accounts, evil's excuses), Lantern (being summoned as a
  reason to be out), Herald (the text and lines). Moves golden. [decided]
  - **Closed Dec 1 (Vicar's sweep):** built in #614, #617, #619, #642, #643, #657, #659 and #696, including the trance rule and the early-game withholding.

- **The Martyr rework: a public declaration** (Michael, Nov 22 and 28; released to build
  Nov 28). Design in [docs/design/martyr_rework.md](docs/design/martyr_rework.md).
  - **The declaration:** once per case, at the meeting's end, once a hanging is decided, the
    Martyr may declare. If the condemned is good, the Martyr hangs instead, proving both good.
  - **When it can't:** for a nomination it voted yes on.
  - **When it fails:** when the Martyr is poisoned or Delusional.
  - **Bluffing:** evil may bluff a declaration.
  - **When an NPC declares:** Beadle proposes the thresholds. They weigh its trust in the
    condemned, the value of the condemned's gift (a first-night-only gift, such as the
    Clerk's, rarely), and the state of the game (less picky as the town shrinks).
  - **It retires** today's Martyr-bluff behaviour (#412).
  - **Built (Nov 29, Beadle's Martyr PR, `sim/martyr_declare.gd`),** held for Michael's OK on
    the thresholds (`Tuning.Roles.MARTYR`). Still to come: Herald's cutscene and narration, and
    accusations that cite a failed declaration.

  Owners: Beadle (declaring and bluffing), Lantern ("nothing happened" in the judge), Herald
  (the declaration and its lines), Herald and Limner (the execution cutscene, for a save and
  for a failed or bluffed declaration). Moves golden. [decided]
  - **Closed Dec 1 (Vicar's sweep):** built in #612, #618, #641, #660, #681, #689 and #690, with lever (b) and Argon's declaration tuning.

- **A title screen, or main menu** (audit P1 item 9). Owner Herald. [decided: direction]
  - **Closed Dec 1 (Vicar's sweep):** built in Herald's playtest-release PR (#624): New case, How to play, Settings and Quit, with the version in the corner; Limner's vignette (#626).

- **How to Play** (audit P1 item 9): after the mechanics settle, under onboarding ("Learning
  resources", section 4). Owner Herald. [decided: direction]
  - **Closed Dec 1 (Vicar's sweep):** the title's How to play opens the Field Manual (#677, #680, #683, #699).

- **Quit confirmation**, including the window's close button (audit P1 item 6). Owner Herald.
  [decided: direction]
  - **Closed Dec 1 (Vicar's sweep):** built in #624, for Exit Game, the title's Quit and the window's close button.

## Dropped, Nov 28, 2026 (Michael; recorded by Claude-Vicar)

Four Tabled entries Michael had Argon remove in #615. Their text is kept here for the record.

- **Named corroborators in alibis** ("I was with Jory"), word-against-word cards; evil
  fake secrets that name someone they really met. Michael (Nov 17): stays open; it
  overlaps the backlogged secrets rework. Tabled Nov 18: at night everyone is either home or
  out walking, and walkers have no guarantee of seeing each other, so a named corroborator has
  no place as things stand.
  - **Dropped (Michael, Nov 28).** The fake-secrets half was already moot, since flavour
    secrets retired with the burdens work.
- **Evidence chains:** a trace leads to a second clue at the killer's evening spot. (Open since
  playtest 1.) Tabled Nov 18.
  - **Dropped (Michael, Nov 28).**
- **A false name in the daytime-whereabouts defence.** (Michael, Nov 19) An evil defender
  answering a daytime-whereabouts case names someone who wasn't there. The place and time stay
  true; only the names are false, a lie logged with its reason ("spread the suspicion"). It was
  to wait until the true-line defence was built and played. Owner Beadle. Tabled Nov 19.
  - **Dropped (Michael, Nov 28).**
- **Relationships:** Bonded, Unrequited, Feuding, Hater (role_exploration), and the Lovers'
  relationship mods, including the Lovers downside (when one dies, the other withdraws
  visibly). Tabled Nov 20.
  - **Dropped (Michael, Nov 28).** Unrequited had already become a burden, and the Lovers
    retired with the burdens work. DESIGN.md's roles list and `docs/design/progression.md`
    ("Character depth") still mention relationships as an idea.

## Built / closed, Nov 28, 2026 (Argon — Workshop & backlog cleanup)

- **Drive "points elsewhere" from `heard` (`ProfileJudge`) instead of full-weight `CaseEval`**
  (Michael, Nov 23, case `#21798`).
  - **Built** (Argon, Nov 28): `ProfileJudge.judge_for_profile` now exposes `prior` alongside
    `posterior_before` / `posterior_after`, and `WorkshopCanvas.test_juror` computes
    `points_elsewhere` directly from `heard` via `_heard_points_elsewhere` (rival odds-ratio
    shift `>= Tuning.Workshop.LR_WEAK` (1.25) and `> target_lr * 1.5`), removing the last
    full-weight `CaseEval` dependency from the Test juror's flags while preserving the Case
    `#21798` regression guard (`tools/test_points_elsewhere.gd`).

- **Show answers carried into the next case when filing** (Michael, Nov 22; playtest 23973).
  - **Already built** (`ui/live_case_workshop.gd`): `board.carried_answers` and `carried_note`
    record answers carried over from earlier filed cases, append the note to the filing status
    bar, and repeat it at the top of the presentation result window. Closed Nov 28.

- **Duty claim vs reading:** the hearth in the Medium's *reading* ("at Dorian's hearth") as a
  destination, so a reading and a sighting can conflict, not only the alibi and a sighting.
  - **Already built** (`workshop/live_activity_profiles.gd:66-68`): a Medium's relayed reading
    (`card.has("relay_source")`) constrains the Medium's night path to end at the speaker's
    hearth (`out and path.back() == hearth`). Closed Nov 28.

- **Presenting a card to one NPC** (triage 5.8): pointed to "Secret awareness and bluffing" in
  section 2.
  - **Closed** (Nov 28). Michael's triage call (5.8) was that a single NPC is shown either a
    case or a card with a defined interaction. Both exist: a case presented in private, and
    "Show which trace card?" in private conversation (`game/game_conversation.gd`). The
    secret-awareness half went with the Lovers when "Secret awareness and bluffing" closed
    (Nov 27, when burdens landed).

## Built, Nov 28, 2026 (closed by Claude-Vicar, backlog sweep)

- **A friend's doubtful defence** (Michael, Nov 22). When a friend of the nominee is close to
  voting yes, it voices a doubtful defence: "I've known Kiran for a long time. He wouldn't be
  capable of something like this... would he?" (Michael's line, approved). It's a new voice tier.
  It replaces the proposal "a same-day defence holds back the vote", which Michael declined.
  Grief not fading stays as intended (Oct 30). Owners: Beadle (the trigger), Herald (the lines
  for each voice).
  - **Revised (Michael, Nov 22): two parts.**
    1. **The line tier,** as above (`support_doubt_for`, triggered for a friend close to yes).
    2. **Social pressure is damped for a voter who strongly trusts the nominee,** above a trust
       level. That covers the player's vote and consensus; evidence-based suspicion isn't
       damped.
  - **Why:** the Coroner found Isolde, at trust 0.95 and suspicion 0.18 toward Kiran, pushed to
    the edge of voting yes by Michael's vote and the consensus.
  - **Next:** Beadle proposes the shape and the constants.
  - **Lines** (Michael, Nov 22): the doubtful-defence lines for all 15 voices are approved, and
    use "they" for the nominee. A yes-side line is added for a friend who votes yes despite the
    bond (the "forgive me, Kiran" beat). Herald drafts it, and Michael approves the wording.

  [decided]
  - **Built** (Beadle, Nov 22, merged with #547): the `support_doubt_for` line tier in
    `sim/mind_support.gd`, the reluctant friend's yes (`vote_yes_doubtful_friend`), and the damping
    in `sim/mind_vote.gd`. Above trust `VOTE_TRUST_DAMP_START` 0.75 in the nominee, the town's
    pressure and the player's yes count for less, up to `VOTE_TRUST_DAMP_MAX` 0.6 less at full
    trust. Those two values were set at build time; no approval of them is recorded. Closed
    Nov 28 (Vicar's sweep).

- **A reason citing a pairing the model didn't weigh.** Attention picks what is cited, the
  connections model what is believed, so a reason can name cards the belief didn't combine.
  **[polish]**
  - **Built** (Lantern, #444, Nov 20): a joint reason pairs two cards only if the belief model
    weighed them together. Closed Nov 28 (Vicar's sweep).

- **Withheld readings: asking for what someone hasn't said** (Michael, Nov 22; playtest 51795).
  Design in [docs/design/withheld_readings.md](docs/design/withheld_readings.md).
  - **NPCs ask in private:** now and then, an NPC asks a claimant for a reading it should
    already have, such as a first-night gift's.
  - **NPCs press at the meeting:** rarely, a confident NPC presses someone it suspects of
    holding back.
  - **The cost:** a deferral with a reason costs a little, a bare deflection more, and the cost
    builds by day.
  - **The player's version:** one softer ask per meeting, outside a nomination. Refusing costs
    some suspicion and makes a circumstantial card.

  Owners: Beadle (behaviour), Lantern (the cost), Herald (the UI and lines), Quill (the card).
  [decided]

  - **Un-held (Michael, Nov 28),** after a hold from Nov 23. The player's "Call on" is built
    (#542, #545); the NPC asking, pressing and cost are now to be built, to the shape and
    values below.
  - **Beadle's shape (approved, Nov 28):**
    - **Asking in private:** in an NPC-to-NPC conversation, a good NPC that heard someone claim
      an information gift at least a day ago, and has heard no reading from them since, may
      ask for it (Herald's `ask_reading_private` line). At most once per pair per day. A
      first-night gift is owed from day 1; an ongoing one once a night has passed since the
      claim.
    - **Pressing at the meeting:** a confident NPC that suspects a public claimant who has gone
      a day without a reading may press them (Herald's `press_withheld` line), at the existing
      accusing level of suspicion. At most once per meeting.
    - **The answer:** the "Call on" rules. The holder gives the reading; defers with a reason
      (a friend, a burden, or distrust of the asker); or deflects. A bluffer with a fabricated
      reading mostly answers. A private ask is answered to the asker only. Both pushes reuse
      `CALL_ON_PRESSURE_BUMP`.
    - **Five new constants (approved, Michael, Nov 28):**

      | Constant | Value | What it does |
      |---|---|---|
      | `ASK_PRIVATE_BASE` | 0.10 | the base chance to ask, per conversation with the claimant |
      | `ASK_PRIVATE_WARY` | 0.30 | added per unit of the asker's suspicion of the claimant |
      | `ASK_PRIVATE_INSIGHT` | 0.10 | added per unit of the asker's Insight |
      | `PRESS_WITHHELD_CONFIDENCE_MIN` | 0.6 | how confident an NPC must be to press |
      | `PRESS_WITHHELD_SCALE` | 0.25 | multiplied by confidence: the chance to press |

      That's about 0.15 for an average asker and 0.35 for a wary, sharp one; a press about
      0.15–0.25 when someone qualifies.
  - **The refusal record (agreed with Lantern, Nov 23)**, for Lantern's cost:
    - one entry per refusal: asker (an NPC, or "player" for "Call on"), claimant, the claim
      dodged (its fact id, or its day and role), the statement tick, private or meeting,
      deferred or deflected, and the reason ("friend", "burden", "distrust" or none);
    - `known_to`: the asker alone for a private ask, "public" at the meeting;
    - `shared_at`, set when the claimant later gives that reading.
    - Settled with Lantern (Nov 28): the claim is always `{day, role}` (the night of the dodged
      reading and its gift), with `fact_id` added alongside once one exists; `known_to` is
      always a list (`[asker]` or `["public"]`); `shared_at` is set on every entry for that
      claimant and claim.
  - **Asking and answering: built** (Beadle, Nov 28; `sim/mind_withheld.gd`, `MindCallOn.respond`
    with an asker, `w.withheld_refusals`). The cost is Lantern's, next.
  - **The cost (approved, Michael, Nov 28):** Lantern's fixed refusal cost, rather than one
    sized from bot runs.

    | Constant | Value | What it does |
    |---|---|---|
    | `WITHHELD_DEFER_FACTOR` | 1.15 | the cost of a deferral with a reason |
    | `WITHHELD_DEFLECT_FACTOR` | 1.6 | the cost of a bare deflection |
    | `WITHHELD_DAY_STEP` | 1.25 | how much more it costs for each day the reading stays out |

    - **Alignment-blind** (Michael): the cost doesn't depend on whether good or evil is likelier
      to dodge, so there's no metagaming of who defers.
    - **It doesn't stack:** several refusals over the same claim don't add up.
    - **Trust-discounted:** it costs less when the asker trusts the holder.
    - **Once the reading is shared,** a deferral's cost is removed; a deflection's stays.
  - **Built:** the player's "Call on" (#542, #545); NPCs asking, pressing and answering, and
    the refusal record (Beadle, #588); the cost (Lantern, #592). Closed Nov 28 (Vicar's sweep).

- **Graded gossip.** Each gossip occasion has a budget of mixed-value items, so the player
  usually gets at least two useful pieces. (Michael, Nov 19) Owner Beadle, with Quill on the
  value tiers; plan first. [decided]
  - **Approved (Michael, Nov 19):** new constants `TAVERN_TIER1_TARGET` = 2 and
    `TAVERN_TIER2_TARGET` = 1. Tavern readings stay anonymous.
  - **The tiers (Michael, Nov 20, later):**
    - **Tier 1:** a reading or other stated information, or a night sighting that names a
      place;
    - **Tier 2:** role claims, hints and secrets;
    - **Tier 3:** everything else.

    The targets stay at 2 and 1, and Beadle's budget calls are approved.
  - **Value tiers built** (Quill, Nov 20, `claude/gossip-tiers`; handoff
    `2026-11-20-1215-quill-gossip-tiers.md`), as approved above. Measured: the targets are
    both met on about 4% of tavern evenings today, though the town's news would allow it on
    about 84%. Merged (#431, Nov 20).
  - **Budget built** (Beadle, Nov 20, #437; handoff `2026-11-20-1400-beadle-gossip-budget.md`):
    each evening fills its tier-1 and tier-2 targets first, then draws as before. Both targets
    are met on about 73% of evenings (from 3%). Merged (#437, Nov 20).
  - **Closed Nov 28** (Vicar's sweep): both parts merged (#431, #437); nothing was left open.

- **Movement wording: "pass by" and "road"** (Michael, Nov 20). The town moves block to
  block, so:
  - the Night Watch card's "pass by" is reworded, along with the Vigil tooltip's "passing
    through": Herald #448;
  - no voiced line says "road": Herald #446, merged.

  **Wording approved (Michael, Nov 20):**
  - **#446, the no-roads rewording:** approved as drafted, with its kept phrases: the
    Lamplighter's "lamp route", the Augur's "crossed paths", the idiom "a long road from
    murder", and general street flavour.
  - **The Night Watch card:** "I watched {block}: I saw A and B out." With one person, "I saw
    A out." With nobody, "nobody stirred".
  - **The Vigil tooltip:** "You only see if its residents leave home. You do not see people
    arrive on this block from elsewhere."

  The Night Watch card and Vigil tooltip are in Herald's #448, first in the golden queue;
  the item closes when #448 merges. Owner Herald. [decided]
  - **Closed Nov 28** (Vicar's sweep): #446 and #448 are both merged.

## Built, Nov 28, 2026 (closed by Claude-Beadle)

- **Caught out and pressed again: what's left.** (Michael, Nov 20: one item from two
  remainders.) Owner Beadle.
  - **From "Follow-up after a false alibi is established"** (44814): pressure checks, and a
    possible forced reveal of the hidden gift or secret, handling genuine home accounts,
    unremembered outings and evil cover.
  - **From "More rebuttals after a caught lie"** (closed Nov 20; its decisions are in
    BACKLOG_COMPLETED.md):
    - when pressed again, evil backs into a spare or unknown walking gift (the ladder's step
      3, with the Demon and Scion careful and a Minion bolder);
    - the podium path: the same ladder at the meeting, not only in private.

  The first response, "Fine, I was out", is built (#368), and so is the private ladder that
  follows it.
  - **Plan approved (Michael, Nov 20):**
    - a good NPC that owned the night but kept the reason gets pressure checks that rise
      with each press, and a pass forces the gift or secret reveal;
    - a truly-home NPC stays home and grows irritated;
    - the Sleepwalker keeps its usual "I was at home" lines, and grows irritated the same
      way;
    - evil backs into a spare walking gift, the Demon included rather than stonewalling.
      With no spare, it's wary of a double claim. The Demon and a Scion are careful; a
      Minion is bolder;
    - the same ladder runs at the podium: private first, then the podium.
  - **The podium part (#580)** keeps the shared 0.15 per press (Michael, Nov 28).

  [decided]
  - **Built:** Beadle, #560 (private presses) and the podium PR that closes this item.
    `Tuning.Dialogue.PRESSED_AGAIN_OPENNESS` 0.15, `PRESSED_AGAIN_BACKUP_MINION` 0.6 and
    `PRESSED_AGAIN_BACKUP_CAREFUL` 0.3 (Michael, Nov 27). The Sleepwalker part was dropped: Burdens
    retired Sleepwalker 1.0. "Gift or secret errand" became "gift or known burden".

## Built, Nov 23, 2026 (closed by Claude-Beadle)

- **The Gravedigger in a reluctant town.** (54875) With no executions the Gravedigger has
  nothing to read. A Gravedigger who knows this could push the town to hang someone ("so
  I can tell you what they were"), which also gives a cautious town a reason to act.
  Michael (Nov 17): as a hidden motive only. A good Gravedigger with nothing to read leans
  a little more toward nominating and voting to hang, but never says so: these are real
  people who wouldn't hang a neighbour to read the body. No new lines; a logged reason
  for the lean, as for any decision. Keep the lean modest. Owner Beadle. [decided]
  - **Approved (Michael, Nov 20, later):** `GRAVEDIGGER.nothing_to_read_lean` = 0.08. The
    lean is **permanent** for a good Gravedigger: it doesn't wear off.
  - **Built:** Beadle, PR #413 (`claude/beadle-gravedigger-lean`), merged. The value is
    `Tuning.Roles.GRAVEDIGGER.hanging_lean` (0.08; renamed from `nothing_to_read_lean`), and the
    vote part is logged as `gravedigger_wants_hanging`. The item was left open by mistake.

## Built, Nov 23–27, 2026 (closed by Claude-Vicar)

- **The secrets rework.** (Michael with Claude-Vicar, Nov 17; design note
  [docs/design/secrets_rework.md](docs/design/secrets_rework.md)) Two kinds: the
  self-unaware secrets (Marked, Delusional, Sleepwalker) stay enumerated by the judge; the
  ones the holder knows about become ordinary claims, which evil can bluff, and the player
  can argue an unclaimed one per case. The Muddler is cut (Michael, Nov 20; "Remove the
  Muddler", section 2). **Scoping under way (Michael, Nov 20):** secrets become
  "burdens"; at most one hidden burden per script; a first slate of Delusional (hidden),
  Marked, Unrequited and Ill-Omened (known); one burden per script for now. Michael
  answered every open question the same day, and chose judge model A. **Prototype stage 1
  started** (Michael approved, Nov 20) on `mock/burdens-slot`: Lantern on the slot world domain
  with Marked known, Beadle on Marked's disclosure, defence and bluff, and both retiring the
  Lovers and Sleepwalker 1.0. All in
  [docs/design/burdens.md](docs/design/burdens.md). Backlogged by
  Michael (Nov 17) in favour of smaller items first; the note's section 9 has the staged
  plan for when it's picked up. Decide it alongside the Breathstealer overhaul: the room
  it frees could go to telling Minions apart. Michael (Nov 18), in the note's section 2:
  good NPCs may lie about their gift with a reason; every secret is unique; the hidden kinds
  (probably Delusional and Sleepwalker) are mutually exclusive by script. Not decided yet:
  plain folk and confidants (section 10). [open]
  - **Values set (Michael, Nov 21; burdens.md section 14):**
    - the Unrequited walks 65% of nights, at least every other night;
    - the generic 10% secret-errand allowance retires;
    - an Unrequited reveal costs good listeners' trust like a spread secret;
    - the spell breaks at "truly suspects".

    The stage-2 judge model is held for Argon's report.
  - **Lovers as an excuse** ("I was with X"). Evil pairing two of its own is a two-for-one;
    pairing with a good person only works if real Lovers sometimes leave each other out to
    dry. **If evil ever fakes a Lovers confession**, `Solver.lovers_needs` (and its use in
    `Solver._solve` and `CaseEval._compile_impl`) must stop treating a confession as proof.
    [open] (Folded in Nov 18, Michael.)
  - **Secret awareness and bluffing.** Lovers' confessions carry a usable secret type and
    can explain night movement. Since #162 (triage 5.9) a Lovers confession also names the
    partner, and the solver treats it as proof of both, because evil never fakes one
    (`Solver.lovers_needs`). Triage 5.8 belongs here too: presenting a card about someone's
    secret to that person got Lian to disclose her gift. Michael: to an individual, present
    either a case or a card with a defined interaction. Decide whether holders know they're Marked, how one asks
    about it, and how evil can claim it too. Keep these as attributed claims, not alignment
    confirmations. (61251/25923) [open] (Folded in Nov 18, Michael.)
  - **Ways to discover and confront secrets:** sightings that don't fit, confidants, a
    "you have a secret" card used as leverage. (Personal items came out on Nov 19, when
    Michael decided to remove them.) [open] (Folded in Nov 18, Michael.)
  - **Softer secret breaches.** Secret-keeping rapport now decays nightly. Still to review:
    first-use and repeated breach losses and the permanent caps, keeping a real betrayal
    consequence while allowing proportionate recovery, with apologies and confidentiality
    promises. [decided; values open] (Folded in Nov 18, Michael.)

  > **Closed Nov 27:** built. Burdens landed on main in Lantern's #547 (cut from `mock/burdens-slot`), with the Marked middle option in Argon's #555. The Lovers and Sleepwalker 1.0 retired, so "Lovers as an excuse" and the Lovers half of "Secret awareness and bluffing" are moot; the Marked half was decided in burdens.md. "Ways to discover and confront secrets" and "Softer secret breaches" carry over to the new item "Burdens: what's left after landing".

- **Per-person Demon odds for gifts that target the Demon** (Michael, Nov 21). A Seer picks
  the person most likely to be the Demon, not the most likely evil. That needs each NPC to hold
  a per-person chance of being the Demon specifically. Being built on the Burdens prototype. From
  [reading_interpretation.md](docs/design/reading_interpretation.md) section 2.1. Owner Lantern;
  Beadle uses it for the Seer's picks. **[decided]**

  > **Closed Nov 27:** built. Lantern #550 (`DemonCandidates.demon_chances_of_npc`) and Beadle #549 (the Seer picks by it).

- **Being lied about can pull in evidence that clears the liar** (Michael, Nov 20; seed
  100002).
  - **What happened:** Edda's core, re-anchored on the night she was lied about, takes in a
    rumour that "one of Bart and Jory is Delusional". That undercuts Jory's watch of Hollis,
    and Hollis falls 78% → 71% overall.
  - **Seed 100002 was resolved by #474** ("A sighting places its teller"): Hollis's lie now
    counts against him by about 7 points.
  - **Moved here (Michael, Nov 21),** since it's unlikely to matter much in most games. It's a
    belief item, not presentation, so it's the exception to this file's rule, kept here as
    low priority.
  - **Interim:** #454's check (#139) uses Michael's option (a). It reads the card's effect
    within its own night, and its comment points to this item.

  - **Decided (Michael, Nov 21):** firsthand means only what the NPC itself read, saw or did.
    Someone else's sighting of it on a night it was home no longer seeds its core, but still
    counts fully against the teller. Lantern's figures, as relayed: Lian 82% → 92% on 100100,
    and 62% → 99% on 100027. Built on `mock/burdens-slot`; it lands with Burdens, and
    this item closes then. Still being measured: whether the NPC's own sightings and vigils
    should seed its core. See `docs/belief_model.md`.

  Owner Lantern. [decided; lands with Burdens]

  > **Closed Nov 27:** built; it landed with Burdens (#547), as its entry said it would.

## Built, Nov 22, 2026 (closed by Claude-Vicar)

- **Rapport and Warden-credit leftovers** (social trust pass, Oct 30; Michael, Nov 20, on
  Beadle's proposals):
  - (a) "caught lying about me" as an NPC-to-NPC trust loss: waited for "Anger reasons",
    which is now built (Beadle #487, Nov 21). **[decided]** (Michael, Nov 21):
    - **What counts:** a claim about the NPC that its own knowledge proves false. That's a
      sighting of it, or "they were out", on a night it was home, or a fabricated evil reading
      of a good NPC;
    - **who loses trust:** only the teller, not someone relaying it;
    - **how much:** the same as the existing loss for a public accusation;
    - **scope:** trust between NPCs only. A voiced line comes later. Owner Beadle;
  - (b) evil Wardens faking saves, and (c) the Warden's save as a reason to go public at the
    meeting: **[decided]**, one PR, owner Beadle. `WARDEN.save_claim_bonus` = 0.3 approved
    (Michael, Nov 20, later);
  - (d) player wards the Warden knows about counting as an alternative explanation: closed,
    already built.

  [decided: direction]

  > **Closed Nov 22:** built. Parts (b) and (c), Beadle #409 (evil Wardens fake saves; a real save is a reason to come out). Part (a), Beadle #506 ("caught lying about me" as an NPC-to-NPC trust loss). Part (d) was already built. The voiced line for (a) is left for later, as decided.

## Built or cut, Nov 21, 2026, later (closed by Claude-Vicar)

- **Evil Martyr bluff can frame a good scapegoat.** (user, Oct 27) Audit the current
  choice policy (the user suspects evil often chooses evil). Make choosing a good person,
  helping execute them and claiming non-substitution as evidence against them an active
  scapegoat route. Depends on the item above. An evil-strategy change: design and measure
  separately. [decided]
  - **Michael (Nov 20):** today, Martyr bluffers only ever pick evil teammates. It should be
    the opposite: they always pick a good NPC, ideally one with some heat on them, so that if
    that NPC is executed the bluffer can frame it as evil. They shouldn't be loud about
    pushing that person's execution, since that would be an obvious tell. Owner Beadle.
  - **Michael (Nov 20, later):** the bluffer also copies a real Martyr's reluctance to vote to
    hang the person it chose.

  > **Closed Nov 21:** built, Beadle #412. A Martyr bluffer now picks a good NPC, ideally one already under some suspicion, and doesn't press for that person's hanging. It also copies a real Martyr's reluctance to vote to hang its chosen. Golden moved on one seed's votes; no outcome changed.

- **Accusations from starting suspicion read as clues.** (13910) Constance accused Isolde
  on Day 1 at suspicion 0.13 against a 0.10 start: a 12% roll with no reason behind it,
  and the player took it as a lead. A 0.2 floor on good NPCs' accusations was tried and
  reverted (Nov 5): those openers also start the meeting. Naming someone gives them +0.35
  on their turn, which sets off the claims, rebuttals and bluffs, and the loud accuser
  draws the Demon's kill. With the floor, some Day-1 meetings went silent (seed 2011:
  3 reactive turns instead of 20; the Demon then killed the Seer who'd otherwise have
  caught it). A 12-game passive A/B was inconclusive, because skipping a roll reshuffles
  every later random draw. Idea on the table: keep the floor, and while nothing
  substantive has been said, let one speaker voice unease at the old odds ("Something
  about Isolde sits wrong with me"). That gives the target the +0.35 but no pressure,
  chorus, accusation event, trust cost or "ask why". Measure it with a sweep against main.

  Michael (Nov 17), in place of the voiced-unease idea: a "pressure of silence" check. If
  everyone has had their turn and the meeting has produced little useful information
  (roughly fewer than 3 claims or readings), go through the speaking order again with a
  bonus to speak that rises as Composure falls: less composed characters speak up to fill
  the silence, even when it isn't the best idea. A full pitch goes to Michael (through
  Seneschal) before building: how it meets the day-1 accusation floor, what counts as
  useful information, the bonus size, what the extra speakers say (Herald writes any new
  lines), and what it does in play, measured on a `mock/` branch if possible. Owner Beadle.
  [decided]
  - **Pitch approved (Michael, Nov 20), "pressure of silence":**
    - the 0.2 floor on good NPCs' accusations, in the first pass;
    - a silence check after everyone's turn: with fewer than 3 useful items (claims, shared
      readings, volunteered sightings, accusations with a reason), the order runs once more;
    - in that pass, a bonus to speak scaled by low Composure, with the floor waived and no
      bonus for evil;
    - constants approved: `GOOD_ACCUSE_MIN_SUSP` 0.2, `SILENCE_USEFUL_MIN` 3,
      `SILENCE_SPEAK_BONUS` 0.6;
    - a silence-breaker opener per voice (Herald). **Herald's 15 lines approved** (Michael,
      Nov 20; fallback "Well, someone ought to say something."). The opener plays for any NPC
      speaking in the second pass, good or evil, once per meeting, so it isn't a tell;
    - Beadle measures it on a `mock/` branch first.
  - **Approved after the A/B (Michael, Nov 20, evening):** build it, with no cap on the second
    round.
  - **Built and measured** (Beadle, Nov 20, #454; handoff `2026-11-20-1940-beadle-silence.md`).
    With the player, day-1 accusations without a reason fall from 24 to 10 in 36 games; day-1
    claims rise by a third. [in review]

  > **Closed Nov 21:** built, Beadle #454 (the pressure of silence, with Herald's silence-breaker openers). With the player, day-1 accusations without a reason fell from 24 to 10 in 36 games, and day-1 claims rose by a third.

- **A reader's self-doubt points at the Poisoner** (Michael, Nov 20). When an NPC voices
  "my readings may have been tampered with" (gift self-doubt), listeners who hear it focus
  Poisoner suspicion on anyone seen on that reader's block on any night it read.
  - It works the same way as a Mistaken call's nudge.
  - It applies even if the reader is Delusional, or wrong to be suspicious.
  - It reuses the existing weight, scaled by the listener's trust in the reader.

  Owner Quill, with Lantern and Beadle reviewing. [decided]
  - **Built** (Quill, Nov 20, `claude/self-doubt-poisoner`, stacked on #445; handoff
    `2026-11-20-1945-quill-self-doubt-poisoner.md`). With it, both Poisoner floors add to
    a clear rather than override it (Lantern). [in review]

  > **Closed Nov 21:** built, Quill #455, with Lantern and Beadle reviewing. Both Poisoner floors add to a clear rather than override it.

- **Anger reasons.** NPCs track why they're angry at the player and say a fitting line.
  (Michael, Nov 19) Owners: Beadle (the tracking), Herald (the lines). [decided]
  - **Approved (Michael, Nov 19):** the NPC voices the standing grievance the player has
    repaired least, and the line replaces its refusal line.
  - **Lines approved (Michael, Nov 21):** Herald's 17-reason batch, as drafted. The
    broken-promise line stays generic for wards and vigils; a vigil-specific line waits for
    "Vigil request and reward rework" (section 4).
    - The broken promise keeps "You promised me a {promise}…" for both wards and vigils.
    - `spread_my_secret` keeps "I won't forget that easily".
    - `nominated_my_friend` keeps "I can't look at you the same".
    - **When it's built:** when Beadle's anger hook lands, in batches if that's easier. Herald is
      writing the other 14 voices now.

  > **Closed Nov 21:** built, Beadle #487, with Herald's lines for all 15 voices. A refusing NPC now names the grievance the player has repaired least. Golden is unchanged, since the golden games never reach such a refusal.

- **The Sleepwalker's doubt, from what the Rumormonger tells her** (Michael, Nov 20). The
  flat doubt itself stays as it is (`Workshop.SLEEPWALK_SELF_DOUBT`, not scaled by
  confidence; moved to BACKLOG_COMPLETED.md). What's left:
  - **What the Rumormonger tells her.** A Rumormonger she trusts naming
    her as a possible sleepwalker should raise her own doubt, so a sighter who saw her out
    looks less evil to her. A Rumormonger naming a different secret, which implies no
    Sleepwalker is in play, should make that sighter look more evil. Both depend on her trust
    in the Rumormonger. Owner Lantern. **[decided]**, built after the reprioritization.
    - **Not working today** (Lantern, Nov 20): the Sleepwalker's own home doubt is fixed per
      game and never reads what she believes about secrets.
    - **Scope:** her doubt scales with her belief that she holds the Sleepwalker secret:
      - today's value when she has no evidence;
      - higher when a Rumormonger she trusts names her;
      - near zero when another secret is named, or the Sleepwalker is shown to be someone
        else.
    - **Golden** moves only in games with a Sleepwalker on the script and a Rumormonger
      reading.
    - **Approved (Michael, Nov 20), as built in Lantern's #459:** her doubt that she stayed
      home scales with her belief that she holds the Sleepwalker secret. It's capped at a coin
      flip (reusing `SLEEPWALK_CHANCE`, 0.5), and its floor is the own-reading error. No new
      constant. This item closes when #459 merges.

  > **Closed Nov 21:** built, Lantern #459, as approved: her doubt that she stayed home scales with her belief that she holds the Sleepwalker secret, capped at a coin flip. Outcomes unchanged on every golden seed.

- **Lian's stonewall after "let me tell you in my own words"** (triage 2.7): struck by
  Michael on Nov 16. The line isn't in the code as quoted, so it may have changed already;
  revisit if it turns up again.

  > **Closed Nov 21:** cut by Michael (Nov 21).

- **Honest mistakes against lies in challenges.** "Misled" and "failed gift" land 3–12% of
  the time on honest mistakes; to a listener an honest mistake and a lie are the same
  cards, so no rule separates them. It would need evidence that does (the teller's
  history, signs of poisoning). Since #296, misled and failed gift are one honest-mistake
  label, "Mistaken". **[open; Michael]**

  > **Closed Nov 21:** cut by Michael (Nov 21).

## Built, Nov 21, 2026 (closed by Claude-Vicar)

- **A sighting places its teller** (Michael, Nov 20; from seed 100002, found on #454).
  - **The change:** an honest street sighting places its teller on that block that night, and
    a window sighting places them at home. It's a hard fact in the movement check, in both
    the GDScript and C# paths.
  - **Why:** today a sighting constrains only the person seen. On 100002, Hollis (the Demon,
    who lives on the Hill) "saw" Edda on the Market, the block where Agnes was killed that
    night. Unless he lied, that puts him at the scene, but the judge never sees it, so his lie
    hardly counts against him: 43% → 45% without Jory's watch.
  - **Measure, in game terms:**
    - how much a fake sighting now counts against its teller;
    - seed 100002, before and after;
    - the win and hanging shifts over 40 games.

    Re-baseline golden.

  Owner Lantern. [decided]

  > **Closed Nov 21:** built, Lantern #474 (f8bc26d). On 100002 the teller's lie now counts against them by about 7 points.

## Built, Nov 20, 2026, late (closed by Claude-Vicar)

- **Explicit night-sighting rebuttals.** Let NPCs argue "I was seen out, but no one died
  that night" or "the death happened on another block", as attributed defences rather
  than hidden scaling. Don't clear all movement or ignore thwarted attacks. [decided]
  - **Approved (Michael, Nov 20, later):** speech only. The wording never says "road", since
    the town moves block to block.
  - **Built Nov 20** (Quill, `MindDefence.night_route_rebuttal`): said at the meeting defence,
    the podium press of a sighting and the private press, as speech with no weight; a quiet
    night isn't argued when the defender knows of a possible thwart. Approved block wording in
    (Herald). See `docs/handoff/2026-11-20-0815-quill-night-rebuttals.md` and
    `docs/handoff/2026-11-20-1807-herald-night-rebuttal-lines.md`.
   

  > **Closed Nov 20 (Quill confirmed):** built, #415 (49e1530). Speech only, with the approved block wording.

- **Minion gifts: the Poisoner's visit.** A reading that failed on a night someone was near
  the reader's home. Half built: the doubt and the Mistaken call's candidates exist, and
  Quill is narrowing the candidates to people seen on the way to the reader's home (a bug
  fix Seneschal approved; the route version merged in #429). **Michael (Nov 20, later):** a
  candidate is a person spotted whose destination was on the failed reader's block, not
  anyone whose route passed it. Quill is applying that rule to the existing filter (#445).
  **Michael (Nov 20, evening):** only the Mistaken candidate list uses that strict rule. The
  Poisoner doubt itself (`_outing_poison_chance`) stays destination-based, and an unknown
  destination is spread over the town. **Declined (Michael, Nov 20):** the fuller
  Poisoner-presence factor in the judge. Nobody can verify that a reading was mistaken, so the
  judge shouldn't automate it. The player's Mistaken call keeps focusing suspicion (#445).
   The other two Minion gifts are
  built and closed (Quill, Nov 20). Owner Quill. [decided]
  - **Destination rule for the Mistaken call's candidates built** (Quill, Nov 20,
    `claude/poisoner-destination`; handoff `2026-11-20-1834-quill-poisoner-destination.md`).
    The reading's doubt already reads destinations and is unchanged.

  > **Closed Nov 20 (Quill confirmed):** built, #445 (ce5e127). The fuller presence factor was declined; the self-doubt follow-on is "A reader's self-doubt points at the Poisoner" (#455).

## Settled, Nov 20, 2026, night (closed by Claude-Vicar)

- **The Seer's rise looks small.** A constructed true Seer "yes" on Day 1 raises the
  pair's combined P(evil) by about +0.11 to +0.14; a hand calculation gives about +0.22.
  Some true Seer pairs don't rise at all in the holder's own view (Day 3, seeds 6, 9, 24).
  Check against the current prior mapping. (Oct 30) Michael (Nov 18): saved for a dedicated
  role-tuning pass. [later: role tuning pass]

  > **Closed Nov 20 (Michael, through Seneschal): no change.** Quill's tuning pass: the "+0.22"
  > hand calculation left out the red herring. The exact rise is +0.14, and NPCs take about
  > three quarters of it.

- **Dowser clearing strength.** Evaluate firing only on a positive ping instead of
  producing zero-count group clears. Specify whether "evil" means registered evil
  (including Marked), how poison and Delusional results behave, and when an absent ping
  is observable.
  Michael (Nov 18): moved to the role-tuning pass with "The Seer's rise looks small".
  [later: role tuning pass]

  > **Closed Nov 20 (Michael, through Seneschal): no change.** Quill's tuning pass: a Dowser's 0
  > clears hard, but it can only be wrong through poison or Delusion. "Fire only on a positive
  > ping" isn't adopted unless Michael asks for it.

## Built or dropped, Nov 20, 2026, evening (closed by Claude-Vicar)

- **NPC defenders weigh secrets the game can't deal.** `workshop/reason_attribution.gd`
  builds the defence view from the whole roster of secrets (`C.SECRET_MOD_LIST`), not from
  the game's `case_script.secrets`. Fix: read the script's secrets, as the rest of the judge
  does. It moves golden wherever a defence is scored. Its own small PR, after Quill's #405
  re-baseline, Lantern's scaffolding PR and the "not the Demon" badge fix. Owner Lantern;
  approved as a bug fix by Seneschal (Nov 20). [decided]

  > **Closed Nov 20:** fixed, Lantern #432 (zero drift).

- **The spoken reply to a later-day repeat.** Re-presenting a faded case restores its
  weight, but the reply may still say the assessment is unchanged. **Built** on
  `claude/repeat-reply` (Quill, Nov 20; handoff `2026-11-20-1130-quill-repeat-reply.md`).

  > **Closed Nov 20:** built, Quill #428.

- **A Medium's relayed sighting vs the dead's known vantage:** the dead watched or
  guarded a different block that night, so couldn't have seen what the Medium says.
  Still a gap (Quill and Lantern, Nov 20): the movement model checks a sighting against the
  route of the person seen, never against where the sighter was. **Michael (Nov 20,
  later):** it needs more detail before it's built; Quill is scoping it.

  > **Closed Nov 20 (Michael dropped it):** Quill measured 20 games. None of 125 told
  > sightings came from somewhere the teller couldn't have seen it, because the sim only lets
  > an NPC tell sightings that fit its own account, evil fakes included (65 of the 125 were
  > evil fakes; 10-NPC town, passive play). The one opening left, not measured: an NPC tells a
  > window sighting and later admits being out elsewhere that night, which needs the player to
  > ask the right question.

## Built, Nov 20, 2026, afternoon (closed by Claude-Vicar)

- **Argon's audit, group 4: point `game.gd`'s remaining passthroughs at their modules**
  (Herald). Callers were repointed to the modules and the one-line forwards deleted, in
  #385, #424 and #435, with zero drift. `game.gd` keeps only the 23 public forwards the UI
  and CLI use, and its header names them.

  > **Closed Nov 20 (through Seneschal).** Groups 2 and 3 of the item stay in BACKLOG.md.

- **Argon's audit, group 1: dead code, zero drift.**
  - The Workshop scaffolding used only by fixtures was removed and
    `tools/connections_prototype.gd` retired (Lantern, Nov 20,
    `docs/handoff/2026-11-20-0930-lantern-workshop-scaffolding.md`).
  - Bailiff swept the one-off scripts in `tools/`. #379 dropped the Oct 30 prior experiment;
    the rest are still in use, as the table in its handoff shows.

  > **Closed Nov 20 (through Seneschal).**

- **Kill-score pass on every role.** (Nov 10, Michael) The Demon's target score
  (`Evil._kill_score`, `sim/evil.gd`) gives every publicly claimed info gift the same +3.0.
  It drops to 0 after day 1 for first-night gifts (triage 3.4, Nov 16; was +1.0). Only the Seer (+1.0 more) and the
  Registrar (+0.75 more) have their own bonus. To review role by role:
  - one-shot gifts that keep the full score after their information is spent: the
    Chronicler after night 3, the Executor after its assigned person dies;
  - the Augur, a Demon-identifier like the Seer, has no bonus;
  - protective gifts (Warden, Martyr, Sexton) aren't on the info list. The Veteran is
    handled separately.
  - **In this round (Michael, Nov 20), as a naive eyeball pass:** Beadle lists the current
    ratings, and Michael gives quick guidance.
  - **Values approved (Michael, Nov 20), in Beadle's #421:**
    - `KILL_IDENTIFIER_BONUS` 1.0 for the Seer, Augur, Dowser and Confessor (shared for now;
      per-role ratings may come later);
    - `KILL_CLAIM_BY_ROLE`: Lamplighter and Psychologist 2.0, Warden 3.0, Sexton 2.0;
    - a spent Chronicler and a spent Executor at 0, with the Gravedigger staying at 3.0;
    - `REGISTRAR.public_threat_bonus` stays at 0.75.

  Use the measured strengths in `docs/evidence_catalog_measured.md` as a guide to which
  gifts actually threaten evil. Michael (Nov 17): review and tune. Adjusting existing
  values is the owner's call; a new per-role bonus constant is new, so propose it through
  Seneschal first. Owner Beadle. [decided]

  > **Closed Nov 20:** built, Beadle #421.

## Built, Nov 20, 2026, later (closed by Claude-Vicar)

- **Minion gifts, the two built parts** (from the Workshop gaps item):
  - **Someone silenced, and who was on their block (the Breathstealer):** built.
    `DayPresence.breath_factor`, applied in CaseEval, weighs who could have been on the
    victim's block across the three day phases.
  - **A totem found, and those living where its material is from (the Revenant):** built
    since Nov 6 (5048c081). The totem card names the residents of its material's block, and
    the judge makes one of them the Revenant. The old "54875: the totem card had no Workshop
    adapter" note was stale. Quill is adding a regression test.

  > **Closed Nov 20 (Quill confirmed).** The Poisoner part stays in BACKLOG.md.

- **The premise menu, trimmed** (Michael, Nov 20, approving Quill's premise check):
  - (a) remove "these reports conflict" (Quill, with Herald and Lantern);
  - (b) keep "readings don't fit together";
  - (c) fold "Minion" into "evil", keeping "Demon" and "not the Demon"; revisit with
    premises step 4;
  - (d) merge "holds their gift" into "good"; revisit if "Good NPCs lie tactically" is
    decided.

  Owner Quill. **Built** on `claude/premise-trim` (Quill, Nov 20; handoff
  `2026-11-20-0745-quill-premise-trim.md`).

  > **Closed Nov 20 (Quill confirmed, through Seneschal):** merged in #416.

- **Remove the Muddler** (Michael, Nov 20): the role and its cards. Owner Quill, with Beadle
  and Lantern reviewing. **Built** on `claude/remove-muddler` (Quill, Nov 20; handoff
  `2026-11-20-0725-quill-remove-muddler.md`).

  > **Closed Nov 20 (Quill confirmed, through Seneschal):** merged in #405.

## Built, Nov 20, 2026 (closed by Claude-Vicar)

- **Possible bug: the "not the Demon" badge.** It shows the chance of being good, but it's
  ranked as a conclusive clear. (Michael, Nov 20, from Quill's premise check) Owners Lantern
  and Herald. [decided]

  > **Closed Nov 20:** fixed, #410.

- **The misframed-case hint** (what's left of "The premise should matter", point 3). When a
  case's evidence points at someone other than the premise's subject, the Workshop preview
  says so without naming them ("this evidence may say more about someone else"). Never
  built. Lantern owns the belief side (does the case's weight fall more on someone other than
  the subject?), Herald the hint, and Michael the wording. Whether it's still wanted is
  Michael's call; Lantern would keep it. The rest of the item, centring B at 1/3, is built
  (#246) and moved to BACKLOG_COMPLETED.md. [decided]
  - **Decided (Michael, Nov 20): a variant of the Test juror chip.** The chip keeps its band
    and adds "· points elsewhere", with the tooltip "This evidence may say more about someone
    else than about <target>." It names no one, and it shows at the same threshold as NPCs'
    "points elsewhere" line. Owner Herald.

  > **Closed Nov 20:** built, Herald #398.

- **Summarised answers at a nomination.** A case presented at a nomination gets
  summarised answers, the same as at the meeting. **Not built:** #373 covered the meeting
  only. (Michael, Nov 19) Owner Herald, held for the reprioritization. [decided]

  > **Closed Nov 20:** built, Herald #411.

- **Remove drops altogether.** (Michael's own item, Nov 19) Remove:
  - walkers dropping anything on their route, both personal items and the home-block
    material drops (already dead);
  - the search finding them;
  - the night "out" card a personal item makes for its owner;
  - every mechanic that weighs a drop as evidence.

  No measurement first (Michael). It moves golden and ships alone: `LEGACY_EXTRA_SHIFT_DRAW`
  is split off and deferred (Nov 20; see "Argon's audit: cleanup"). Owner Quill, with
  Beadle reviewing the sim side.
  **`search` stays at the eight town locations** (Michael, Nov 19). It still finds the
  Revenant's totem and the place's regulars. **Built** in the drop-removal PR (Quill, Nov 20;
  handoff `2026-11-20-0251-quill-remove-drops.md`). [in review]

  > **Closed Nov 20:** built, Quill #397 (with `LEGACY_MUD_DROPS_ENABLED`).

- **The social presentation route.** (Michael, Nov 20) What's weighed socially when the
  player presents should move onto the current social plumbing, not the old
  `PresentationReply._social` route. Michael doubts the town-wide "protect this person" path
  is worth keeping. Herald scopes it, and a decision follows the scope.
  - **Decided (Michael, Nov 20): remove it.** Herald's scope found the route unreachable in
    play: there are no protect or spare cases and no bare beliefs, and the evil fallback
    only follows from those. Herald deletes it in a zero-drift PR. **[decided]** **In review:**
    Herald's #395, which also purges every presentation fallback (Michael). Close this item
    when it merges.

  > **Closed Nov 20:** removed, Herald #395, which also purged every presentation fallback.

## Closed Nov 20, 2026, section 2 answers (Michael; recorded by Claude-Vicar)

- **Night sightings are too decisive.** (user, Oct 25, case 22485) A good person is out on
  an ordinary night only about 5% of the time, against the Demon heading for the victim's
  house on kill nights, so one sighting is a large likelihood ratio, and "claimed a day
  role, seen out at night" reads as open-and-shut. Don't fix it by biasing the Demon
  toward night-walking roles. Levers, measured with the bot A/B: a higher ordinary
  out-rate, more good NPCs with secret errands, softer Demon routes, vigil yield.
  [decided: tune in the balance pass]

  > **Closed Nov 20 (Michael):** ongoing and known.

- **Evil backs into a bluff.** An evil NPC that hasn't claimed yet can switch its planned
  bluff when another unclaimed gift would serve better (the Poisoner planned Seer, is
  seen out at night, and nobody has claimed Night Watch). This opens double claims (the
  real Night Watch may just be quiet), which need their own logic; once handled, fake
  Mediums and evil generally can make bolder lies. (Oct 19) **On hold** (Michael, Nov 19)
  until "Good NPCs lie tactically" is designed and decided. [decided; on hold]
  - **Hold lifted for one case (Michael, Nov 19):** when someone else claims evil's planned
    bluff first, evil switches to a spare from its bluff list. The list holds only gifts not
    in play, so a spare has no real holder. Owner Beadle. The rest (backing into a walker
    when caught out, and double claims) is in "More rebuttals after a caught lie".
    **Built** (Beadle, #390).

  > **Closed Nov 20 (Michael):** the case where the hold was lifted (switching when pre-empted) is built in #390. The rest is in "Caught out and pressed again: what's left".

## Closed Nov 20, 2026, reprioritization (Michael; recorded by Claude-Vicar)

- **The Lamplighter's count against alibis and sightings: add a test.** Quill and Lantern
  (Nov 20) read both old gaps as covered by the joint model. The count is weighed world by
  world with everyone's routes, so "N others out, and everyone but one home" already points
  at the one unaccounted, and more people reported out than counted already clashes. Neither
  case has been measured on its own, so what's left is a test that shows it. Owners Quill
  and Lantern. "Counted others but was seen nowhere" stays weak evidence by design, unless
  Michael wants it stronger.

  > **Closed Nov 20 (Lantern):** already tested. `test_lamplighter_count_mix` (#346, on the fast list) covers the accounting case (a count plus everyone else's home alibi supports a case about the one left over, ×1.81), a third party's clashing sighting (it doesn't convict the Lamplighter, ×0.92), the listener's own sighting ruling a count out, and a true count against a lying home alibi. "Seen nowhere" uses the same joint factor, so no item is kept for it.

- **Misled versus reading-lie strength.** Compare how far "misled" and "lying" challenges
  move a reading at equal effective weight, with night scope and self-knowledge included.
  [open]
  Michael (Nov 18): being handled now, with "Recovering from a wrong 'lying' call" and
  "The player's 'poisoned, not lying' call" (section 2, Cases and the Workshop).
  Quill (Nov 18): Michael chose three labels after the label audit. "Misled" and "failed
  gift" are now one honest mistake (honest doubt at the player's credibility, "the reader is
  good"), labelled "Mistaken". Delusional is unchanged. Measurements are in
  `docs/handoff/2026-11-18-2331-quill-honest-mistake.md`.

  > **Closed Nov 20 (Quill; Michael confirmed the Lying strength):** settled by the Mistaken merge and the Lying retune (#296, Nov 18). Both calls were measured side by side; the table is in `docs/handoff/2026-11-18-2331-quill-honest-mistake.md`.

- **The Muddler rarely has anything to muddle** (Quill, Nov 17; playtest 26532; details in
  Quill's handoff entries on #173 and #177). In 40 games with the Muddler forced in (seeds
  1–40, 10 NPCs, passive player), the Muddler passed on a reading or night sighting in only
  5. When it did, items were garbled at about the designed rate. The limit is supply: news
  is announced at the meeting and nobody repeats what everyone heard, so NPCs hear under
  one private reading or sighting a game. Letting everyone pass on more gave no more
  relays (52 against 60 in 40 games) unless some news also stays private for a while.
  Options measured or estimated: garble the Muddler's retellings at the meeting; keep
  night sightings private for a day (Muddler in about half of games, estimated, but news
  spreads earlier for both sides and the meeting is less of a reveal); garble day
  sightings and alibis too (about one more garble per 40 games). Michael (Nov 17): leave
  it for now; he isn't sure the Muddler can work as written without warping the game
  around it. [open]

  > **Closed Nov 20 (Michael, reprioritization):** the Muddler is removed: the role and its cards ("Remove the Muddler", section 2).

- **Adjudicating a muddled card** (the Muddler secret). Tied to the secrets rework, since the
  Muddler may go (Lantern, Nov 20). **[later]**

  > **Closed Nov 20 (Michael, reprioritization):** the Muddler is removed.

- **Roster expansion.** Lantern's shortlist from the Clocktower passes (ideas only):
  `docs/archive/project-docs/role-shortlist-2026-11-11.md`. Built since Oct 30: Augur, Chronicler, Executor, Magistrate,
  Registrar, Psychologist, Monitor, Confessor, Sexton and the Brute. Still to come: On Deck
  gifts (Tracker, Clairvoyant, Beckon, Tallyman, Bellringer, Bellwether…), minions
  (Framer/Forger with evidence planting, Blackmailer, a two-curse Minion (once
  called the Hexer; that name now belongs to the day-killing Demon), Informant, the Sower), the Debtor secret, and Demon resilience (Dusk Compulsion /
  Mesmerize, a daytime "rouse"). Bellwether, the Sower and Dusk Compulsion come from the
  Nov 3 orchestration plan (v8); their designs aren't written up in role_exploration.md
  yet. Each needs a hint package and solver support before it goes live. [open]

  > **Closed Nov 20 (Michael, reprioritization):** closed as ongoing.

- **From Playtest Notes 12553**, still unclear or unchecked: pin cards to the main view;
  people who aren't talking or working showing on the map; a wrong role guess blocking
  process of elimination.

  > **Closed Nov 20 (Michael, reprioritization):** closed.

## Closed Nov 20, 2026, second pass (Michael; recorded by Claude-Vicar)

- **Privacy without compounding trust penalties.** Remove Privacy from initial player
  trust and benign trust changes; let high Privacy scale only what a private person would
  resent (intrusive pressure, revealing secrets). Keep the disclosure gates. Distinguish
  ordinary questions on different topics from repeating a refused question. (54875: on
  Day 1 three of three people stonewalled; Privacy counts in both openness and starting
  trust. The first day swings a lot on how many private characters are dealt.) Consider
  removing the double count or dealing at least one openish person per phase. [tentative]
  - **Mostly done (Beadle, Nov 20).** #258 took Privacy out of civil talk, and starting trust
    stopped using Privacy itself on Oct 30. Privacy still scales what a private person would
    resent, as the item asks.
  - **Left, Michael's call:**
    - a newcomer's starting trust still has an openness term, 1 − Privacy
      (`PLAYER_TRUST_OPENNESS_SCALE`), so a private person starts a little cooler while
      Privacy also gates disclosure. That's the 54875 double count, smaller;
    - "deal at least one openish person per phase" was never built.

    Close the item if Michael counts the openness term as fine.

  > **Closed Nov 20 (Michael):** the openness term in starting trust is fine as it is, and "an openish person per phase" is dropped.

- **More rebuttals after a caught lie.** Beyond admitting or stonewalling: concealed
  walking duties, personal secrets, protecting a confidence. Conceding the statement was
  false need not concede evil. Evil gets the same excuses, open to later corroboration;
  the caught lie itself stays. [decided; options open]
  - **Michael (Nov 19), on Beadle's options:**
    - **Yes:** an evil NPC borrows the excuses. It claims a walking duty that fits its bluff
      ("I was keeping the watch"), or says "being out isn't wicked". Each gets a logged
      reason and a reveal line.
    - **Yes, as the first line of defence: own the night, keep the gift.** See the shared
      ladder below. Michael: "duties that aren't mine to tell" isn't the right wording; the
      default "I'm not ready to share my gift" line (`gift_refusal`) should work in most
      cases. Herald's call on the final wording.
    - **After the secrets rework:** a vague errand of its own, which becomes "claim a
      knowing secret".
    - **No:** "I gave my word I wouldn't say why". It has no place in the current mechanics.
    - **How much an excuse softens the caught lie:** a little, until something contradicts
      the excuse, such as a claimed watch with no watch report. Then the excuse counts as a
      second caught lie. This needs a new constant; Beadle proposes about half a caught
      lie's weight.
    - **Scope:** lies about being home only. Caught reading lies already have "my gift may
      have been turned".
  - **When to risk a walking-gift claim (Michael, Nov 19): one ladder for good and evil.**
    A good walker who hides its gift should behave the same way, so the response isn't a
    tell.
    - **What exists (read from main):**
      - **Evil whose planned bluff walks** already owns the outing with that duty, as a good
        walker does (`MindDialogue._bluff_outing`).
      - **A good hidden walker** asked about the night can refuse honestly, lie "home", or
        stonewall (`lie_or_stonewall`).
      - **Caught out of a home alibi in private,** a good hidden walker reveals its gift
        outright (`trapped_explanation` to `answer_gift`). No tier sits between stonewalling
        and revealing.
    - **New soft tier, for both:** "Fine, I was out", then the default gift refusal. It
      claims a night duty without saying which. This keeps 78148's fix: the night is owned
      first, never a bare gift refusal to a whereabouts case.
    - **The ladder**, for an NPC caught out of its home alibi:
      1. If its gift (or evil's bluff) already walks and is claimed, it gives that duty.
      2. Not yet claimed: the soft tier above.
      3. Pressed again, in private by the player or at a nomination, it names a gift:
         - a good walker reveals its real gift;
         - evil takes the safe spare from its bluff list, if one walks (that list holds only
           gifts not in play, with one spare beyond the gifts the team uses, `world.gd`
           `bluffs`), for any evil type;
         - evil takes an unknown walking gift: the Demon or a Scion only when badly exposed,
           a Minion when exposed, at the existing blend-or-disrupt odds;
         - a Minion takes a walking gift someone has already claimed: a deliberate double
           claim, when confronted privately by the player or nominated. Michael widened this
           from "nominated only".
      4. Already claimed a non-walking gift: "being out isn't wicked", the sleepwalk bluff, or
         a stonewall.
    - **New: a Minion entering a double claim unprompted.** There's a small chance that an
      unclaimed Minion, never a Scion, claims a gift someone else has claimed, not because
      it's caught out. The rate would be a new constant, for Beadle to propose with a
      measurement.
      - **Michael (Nov 19):** about 0.05 if it's a deliberate opt-in to a double claim, or
        about 0.15 if it's a Minion accepting the risk that its bluff ends in one. Beadle is
        confirming which applies, and the value follows from that.
    - **Retracting a public claim to back into a walker:** Michael (Nov 19) moves it to "Good
      NPCs lie tactically", since the two share the same space.
  - **The town's response to a double claim (Michael, Nov 19).** The true holder counterclaims
    immediately. A Minion's active double claim works in the same framework.
    - **What exists (read from main):**
      - **At a meeting,** a public claim of someone's gift moves that person up to speak next,
        with an openness bonus (`MindMeeting._queue_reactions`, trigger 1;
        `REACTIVE_OPENNESS_BONUS`). Whether they then claim is still the ordinary
        `_public_claim_decision` roll, so it isn't certain. An evil NPC whose planned bluff
        was just claimed gets the same trigger.
      - **At a nomination,** a hidden holder of the gift the nominee claims comes out: "X is
        lying. That gift is mine." (`MindSupport`, `counter_claim`).
      - **Pressed in private** with a rival's claim, a claimant answers "I am the X. If Y says
        otherwise, Y is lying."
      - **Belief:** the two claims of one gift are one pairing that raises both claimants and
        shifts onto the other when one is shown good (#198).
    - **Proposed (Vicar), for Michael:**
      - **The true holder counterclaims at once:** at the same meeting, as the next speaker,
        unless silenced. The trigger-1 reaction becomes a claim, not a roll. If the claim
        reached it outside a meeting (in private, or through gossip), it counterclaims at the
        next meeting. A holder hiding its gift for a reason is "Good NPCs lie tactically"
        territory, not an exception here.
      - **The Minion's active double claim uses the same trigger:** when a good NPC claims a
        gift, an unclaimed non-Scion Minion may treat it as "a rival claim on my gift" and
        counterclaim with the same line, at the small new rate. The rest follows the
        existing pairing and counter-claim reactions.
      - **Evil whose planned bluff is claimed by someone else** drops that bluff for a spare,
        rather than counterclaiming. A Minion may instead take the active double claim above.
    - **Michael (Nov 19):**
      - **Immediately, where possible.** A silenced holder counterclaims at its first chance,
        the next meeting. That's the same rule as for a claim heard outside a meeting.
      - **Heat lowers a Minion's willingness to risk a double claim,** both the active one and
        backing into a claimed or unknown gift. Heat here means already being implicated as
        evil (mainly a Dowser reading, possibly a Surveyor's). Use the general "heat on me"
        calculation, not special logic: `Evil.exposure`, whose public talk includes the
        town's reading of those claims.
      - **A note for the build:** in the ladder, being pressed or nominated is what makes
        evil answer. The heat already on it is what makes a double claim a poor bet. So the
        same exposure parts play two roles: the pressure and on-the-block parts push it to
        answer, and the public-talk part holds it back from a double claim. Beadle to propose
        how they combine.
    - **Evil whose planned bluff is claimed first switches to a spare** (Michael, Nov 19:
      yes). See "Evil backs into a bluff", whose hold is lifted for this case.
    - **The private "they're lying" refutation** (Michael, Nov 19): a caught-out NPC may call
      the witness against it a liar in a private press too. Today it does so only in the
      meeting defence (`mind_meeting.gd`, for Confidence above 0.6). It's a line only, with
      no extra doubt on the witness. Owner Beadle; Herald's `press_witness_lying` lines are
      approved.
    - Owner Beadle; Herald for any new lines.

  Owner Beadle; Herald for the lines.
  - **Progress (Beadle and Lantern, Nov 20):**
    - **Built** (moved to BACKLOG_COMPLETED.md, Nov 20): #367, #368, #372.
    - **Built** (Beadle, #390):
      - the town's answer to a double claim: the true holder always counterclaims;
      - evil switches a bluff someone else took;
      - a Minion double-claims on purpose, from one 5% roll per Minion per game;
      - the private "<witness> is lying about seeing me" line.
    - **Left, on hold until Michael reprioritises:** the podium path (the ladder at the
      meeting, not only in private). Backing into a spare or unknown gift moved to "Caught
      out and pressed again: what's left" (Nov 20).

  > **Closed Nov 20 (Beadle confirmed):** built in #368, #372, #367 and #390. The two remainders, the podium path and backing into a spare or unknown gift, are in "Caught out and pressed again: what's left". The decisions above still govern them.

- **NPCs voice doubt about their own readings.** Notice apparently inconsistent results
  (repeated Seer checks of the same pair changing yes/no) and let the NPC say something's
  unusual; higher Insight helps notice a mismatch with their leading explanation. Use only
  what they know, allow legitimate changes such as succession, and keep suspicion of
  misdirection apart from admitting a lie. (Oct 21) [decided; triggers open]

  > **Closed Nov 20 (Lantern and Herald confirmed):** built, except Insight's part. OwnGiftDoubt (#320) weighs whether a reading still holds, which catches a repeated pair flipping and allows succession. The NPC says so to the town (#316), in lines all 15 voices have. Readings the judge can't check are their own item, "Gift doubt for readings the judge doesn't check". Lines naming the specific oddity ("my two readings of the same pair disagree") were declined by Michael on Nov 20: not needed. Beadle (Nov 20) points out that the Insight part was never built (the trigger is a flat 30%), so that remainder stays in BACKLOG.md as "Insight helps an NPC notice its own readings don't fit".

- **Accounting:** a Lamplighter's "N others out" plus home alibis for everyone but one →
  the unaccounted person was out.

- **Walker sightings vs the Lamplighter count:** more people reported out than the
  Lamplighter counted, or a Lamplighter who counted others but was seen nowhere.

  > **Merged Nov 20 (Quill and Lantern):** both read as covered by the joint model. They're one item in BACKLOG.md now, "The Lamplighter's count against alibis and sightings: add a test".

- **NPCs find evidence** (traces). [decided] Personal items are no longer part of it: they're
  being removed (Michael, Nov 19; "Remove drops altogether", section 2).

  > **Closed Nov 20 (Michael):** closed.

- **Night companions of the proven evil:** out on the same block on the same nights as
  someone proven evil → likely their teammate. (96773: Isolde out with Greta on nights 1
  and 2; Greta was shown to be the Poisoner, but nothing linked Isolde to her.)

  > **Closed Nov 20 (Michael):** closed.

- **The demon lures a victim elsewhere** (user idea, Oct 23): once per case, or under a
  condition, the kill happens somewhere other than the victim's cottage. "Found dead at
  the well" is itself a clue, and it gives location-based night tools something to
  target. [open]

  > **Closed Nov 20 (Michael):** closed.

- **Scripts, follow-ups** (script builder plan, Nov 4):
  - **Multiple demon types:** step 1 is on main (#105: `C.is_demon` / `C.is_day_demon` and the
    solver's demon-type mix); steps 2 and 3 (daytime presence and the Hexer, experimental)
    merged with #111, and the player's demon-type declaration with #131
    (`docs/demon_types_plan.md`). The Hexer stays experimental. On hold until Michael's
    playtests: the declaration's default and the bot's Hexer call (it calls a Hexer right
    only 54% of the time; every miss is "walker").
  - **Builder rules** beyond tag counts (requires/excludes "jinxes", weights) once the
    roster outgrows one script.

  [decided]

  > **Closed Nov 20 (Michael):** closed: the framework is built, and the work is ongoing.

- **Sleepwalker self-doubt scaled by confidence** (10% flat, `Workshop.SLEEPWALK_SELF_DOUBT`).

  > **Settled Nov 20 (Michael):** no change. A Sleepwalker "should be aware it's a possibility, but I think the odds are more likely it's a frame." The flat doubt stays, and it won't be scaled by confidence. The Rumormonger sub-point stays in BACKLOG.md as its own item.

## Moved Nov 20, 2026 (latest merges; recorded by Claude-Vicar)

- **More rebuttals after a caught lie: the parts built by Nov 20.** (The item stays in
  BACKLOG.md with the in-review and on-hold parts.)
  - Lantern's #367: a sleepwalk claim excuses a caught "I was home" only as far as its
    claimant may be good.
  - Beadle's #368: the private caught-out ladder. A good NPC concedes it was out; the
    admission is tied to a walking duty; evil gets the same excuses; a gift named in private
    counts as disclosed.
  - Lantern's #372: excuses soften a caught "I was home", and an NPC's "I was out" reads as
    what it says.

- **Follow-up after a false alibi is established: the part built.** The first response,
  "Fine, I was out. Doesn't mean I was doing anything wrong", which concedes the night
  without conceding evil (Beadle, #368). The rest merged into "Caught out and pressed again:
  what's left" (Michael, Nov 20).

- **Argon's audit: cleanup, the parts done by Nov 20.** (The item stays in BACKLOG.md with
  what's left.) The full text before the trim:

  - **Argon's audit: cleanup** (Michael, Nov 19, approving all four groups;
    `docs/maintenance/bloat_and_obsolescence_audit_2026-11-19.md`). Before any more larger
    features.
    1. **Dead code, zero drift:**
       - the Workshop scaffolding used only by fixtures (Lantern: the movement fixture,
         `ledger_audit` and `legacy_evidence`, and the `legacy_path` stub). It starts once
         Quill's drops PR merges;
       - retired flags and constants that nothing reads (Beadle): **Beadle's part done**
         (#380). `STRICT_EVALUATOR` went to Herald. `LEGACY_MUD_DROPS_ENABLED` goes with Quill's
         drops PR. (`LEGACY_EXTRA_SHIFT_DRAW` stays deferred, below.)
       - ~~the dev labs and the trace viewer (Herald)~~ **done** (#381; #391 removed the
         Workshop's fixture-only code they used);
       - the one-off scripts in `tools/` (Bailiff sweeps).

       Keep `ALLOW_NO_GIFT_DENIAL` and `USE_FLAVOR_SECRETS` until the secrets rework decides.
    2. **Golden-moving:**
       - **Removing `LEGACY_EXTRA_SHIFT_DRAW` is deferred** (Michael, Nov 20). It's split from
         the drops PR, because it reshuffles every deal and would mean about 25 to 30 suite
         fixes. Michael decides at the reprioritization whether to do it at all.
       - Deleting the Muddler is held for the secrets rework.
    3. **The `channel_*` factored-evidence stack:** about 2,400 lines with no live caller.
       Deleting it removes `test_workshop_channels`, `test_workshop_channel_likelihood` and
       `profile_channel_likelihood`. Lantern, alongside the purge phases; Argon is told about
       the profiler. **Done** (Lantern, Nov 20, `claude/delete-channel-stack`): also took
       `test_channel_sum_product`, `test_workshop_class_parity`, and the oracle parity checks in
       four role suites.
    4. **File splits,** one file per PR, with no change to play:
       - **Tier 1** follows Beadle's in-flight work (#365, #327, #368, the symmetric vote,
         the double claims): `mind_meeting.gd`, `mind_dialogue.gd`, `world.gd` and `mind.gd`
         (Beadle, with Lantern on `mind.gd`'s case side). Herald's `ui/main.gd` is **done**
         (#387).
       - **Tier 2** follows Tier 1: the voices (Herald), `social.gd` (Beadle), the Workshop UI
         (Herald), `live_activity` and `case_eval` (Lantern).
       - **Tier 3** waits for the purge.
    5. **Point `game.gd`'s passthroughs straight at their modules** (Michael, Nov 19). When
       `game.gd` was split, it kept forwarding functions. About 138 of its 159 functions are
       one-line forwards to `GameBoard`, `GamePresentation` and the other `game_*` modules.
       Callers should use the module directly, and the forwards should go.
       - **Owner:** Herald (`game/` and the UI), with each lead updating callers in its own
         files where that's simpler.
       - **Zero drift.**
       - **Scheduled with the file splits:** it touches many callers (`add_card` alone has
         about 325 call sites, many in tests), so the merge-conflict risk is the same.
       - **Scoped and partly done (Herald, Nov 20):** 131 one-line forwards. #385 removed the 25
         that nothing called. **Left:** repoint the remaining ~106 forwards' callers to their
         modules and delete the forwards, in two PRs (game, sim and ui callers; then tests and
         tools). About 18 that the UI and CLI call stay as the game's interface. Waits for
         Seneschal's go, after Beadle's in-flight PRs merge.
    6. **Two more (Michael, Nov 20):**
       - (a) Retire `tools/connections_prototype.gd`. Owner Lantern, in the same PR as the
         Workshop scaffolding.
       - ~~(b) Merge `game.gd`'s `_workshop_native_submission` into `_workshop_native_social`,
         and drop the dead branch.~~ **Done** (Herald, #391). The social-route PR then removes
         the flag entirely.
    7. **Strict mode, removed** (Herald's #384; Michael, Nov 20). A partly-ready case is moot:
       in play, no listener fails to weigh a case on its own (Herald's check of golden and
       autoplay). The preview's false "fallback" sentence goes, and the preview shows only the
       case's issues.

    [decided]

  > **Moved Nov 20 (the owners confirmed):** done:
  > - the `channel_*` stack (Lantern, #383);
  > - Beadle's retired flags (#380), with `STRICT_EVALUATOR` to Herald;
  > - the dev labs and the trace viewer (Herald, #381, #391);
  > - the `ui/main.gd` split (#387);
  > - the 25 uncalled `game.gd` forwards (#385);
  > - 6(b), the two native submission paths merged (#391);
  > - strict mode removed (#384).

## Closed Nov 20, 2026 (Michael's calls and the leads' confirmations; recorded by Claude-Vicar)

- **Demon detours exist in inference but not in actual movement.** (77388) The movement
  model gives the Demon a 5% detour, and listeners are told a detour is possible, but the
  Demon never actually detours. Decide which is authoritative, then reconcile the
  evaluator, the movement and the explanatory dialogue; compare inference, votes, RNG
  and timings on fixed replays. Michael (Nov 17): the Demon still never detours, so
  remove the detour from inference: drop it from what NPCs assume and from the
  explanatory dialogue (Herald for any wording), and compare inference and votes on fixed
  replays. Owner Beadle. [decided] **In flight:** Beadle's #365 (open).

  > **Closed Nov 20 (Beadle confirmed):** built. Beadle, #365.

- **A daily nudge to share a gift privately.** Each day past day 1, NPCs who haven't claimed
  a gift publicly get a small boost towards sharing it privately, to feed the gossip
  network. (Michael, Nov 19) Owner Beadle, who proposes the size. **In flight:** Beadle's
  #327 (open). Michael approved its new constant, `Social.SHARE_UNCLAIMED_DAY_BOOST` = 0.15, on
  Nov 19: from day 2, good NPCs share privately about a fifth more often. [decided]
  Built (Nov 19, `claude/beadle-private-share`): the weight of an unclaimed NPC's gift topic
  and its own readings in private NPC talk is multiplied by 1 + 0.15 x (day - 1). NPC-to-NPC
  only; evil's bluffed gift and fake readings get the same. Measured on 40 games: see the PR's
  handoff.

  > **Closed Nov 20 (Beadle confirmed):** built. Beadle, #327 (re-baselined to baseline_9ea3f99).

- **One pass over every bluffer** for the "too clean when an ally is involved" tell that
  gave Kiran's Dowser away in 97626 (the Dowser itself was reworked in #160 to Michael's
  guidelines: within about 1 of the truth, the group size setting the room). For
  comparison, the Surveyor frames the scapegoat's block 60% of the time, clears a
  teammate's block half the rest, or picks at random; the Seer never gives a "no" that
  covers the scapegoat. Michael (Nov 17): review every bluff rule against the Dowser's
  #160 guideline (stay close to the truth; the situation sets the room) and fix the tells.
  Pairs with the better-lie rework, which touches every bluff's alternatives. Owner
  Beadle. **[decided]** A pass was built in #264 (Beadle). Close once Beadle confirms it
  covered every bluff rule.

  > **Closed Nov 20 (Beadle confirmed):** built. Beadle, #264, with Michael's Nov 18 blend-in-or-disrupt follow-up.

- **The premise should matter.** (user + Claude, Oct 25, case 22485) A case's premise
  changes only the reply and a small trust reward: the belief update re-weighs all the
  listener's evidence regardless, so "Isolde is evil" with cards pointing at Dorian raises
  suspicion of Dorian as much as "Dorian is evil" would. Wanted: the town can notice what
  the player missed, but not solve the case solo or by accident.
  1. Listeners update mainly on what was argued: full weight on the premise target,
     reduced spillover on others scaled by Insight (a sharp NPC notices "this actually
     points at Dorian").
  2. A clearly wrong premise costs a little trust ("you're accusing the wrong person").
  3. The preview shows qualitative strength for the premise and, when the evidence points
     elsewhere, a hint ("this evidence may say more about someone else") without names.

  Measure with the bot A/B; check this doesn't let moderately supported wrong
  nominations through. [decided: direction; numbers open]

  Built Nov 6 as premises steps 1–3 (PRs #92, #93, #95; `docs/premises_plan.md`). Tally's
  A/B (Nov 7) found no outcome change. Under the connections model (in play since Nov 16)
  the premise type changes what's asked, not how cards are weighed, and people a case
  doesn't touch don't move by construction. Presented cards are still heard at the case's
  agreement (Michael, Nov 13, triage 5.3: keep it), so a weaker framing of the same facts
  lands weaker. [watch]

  **Direction (Michael, Nov 17, from his answer on "Say what a card is offered for"):** when
  a case has a premise, the case's effect should centre on its subject. In a case "Constance
  is evil" that cites a vigil sighting contradicting her alibi, any suspicion the case moves
  onto other people in that sighting should be scaled down, with full weight on Constance.
  This would also cover most of what "Say what a card is offered for" asks. Under the
  connections model it sits in how a stored case adds its joint value (Lantern).

  **Centre a case on its premise (Michael, Nov 17).** Two ways, to be chosen after
  measurement:
  - **A, the joint value only:** on the premise's subject a case adds its joint value (what
    its cards say together, beyond each alone) in full, and on everyone else at a fraction;
    brought cards keep counting in full for everyone they name.
  - **B, the brought cards too:** a card a listener holds only because a case brought it
    also counts in full on the subject and at a fraction on everyone else; cards held some
    other way count as usual.
  In both, there's no centring without a premise, and a "suspicious" premise centres the
  same way. The bystander fraction is a new constant, approved with this decision. Measure
  A and B on the same bot games, at 0.5 and one other value: bystander movement per
  presentation, the subject's own movement, and the others in a vigil sighting like
  Michael's example. Report side by side, then Michael picks. Owner Lantern.
  **Michael (Nov 18): build B at a bystander share of 1/3,** reusing step 1's
  `premise_shaping` selection (`docs/design/premise_centring.md`; built as
  `Shared.brought_by_premise`, and `premise_shaping` itself was deleted in purge phase 5). No extra trust cost for a
  misframed case: the case not landing is the cost (Michael, Nov 18). Owner Lantern.
  **[decided]: B at a share of 1/3** **Built** (Lantern, #246; Marked's knock-on is in the
  secrets rework). What's left is point 3's preview hint for a misframed case, never built.
  Close once Lantern confirms.

  > **Moved Nov 20 (Lantern confirmed):** centring B at 1/3 is built (#246). Point 3, the misframed-case hint, stays in BACKLOG as its own item.

- **Breathstealer by presence:** built (#111, Nov 10; a joint factor over the presence
  table), and since #157 (Nov 14) it assumes the Breathstealer hunts. The Breathstealer
  decision (does silence prove the victim good?) is still open, in section 4.

  > **Closed Nov 20 (Quill confirmed):** built. The open question lives in "The Breathstealer overhaul", section 4.

- **Evil coordination you can see:** daytime evil meetups, with friends and Lovers meeting
  too as noise. Michael (Nov 17): stays open; finish the [decided] "Evil meetings are
  over-weighted and always visible" first, then see what's left. [open]

  > **Closed Nov 20 (Michael):** closed, through Seneschal.

- **Passing through vs stopping.** Sightings say whether someone was passing through a
  block or out on it ("heading toward the Docks" vs "out on the Docks"). Two "out on"
  sightings on different blocks are a real contradiction; "passing through" fits a route.
  Open: who can tell the difference (street observers and vigils, not window glimpses).
  [open]

  > **Closed Nov 20 (Michael):** closed, through Seneschal.

## Built, reconciled Nov 19, 2026, evening (Michael via Seneschal; recorded by Claude-Vicar)

Checked against main at e517a66.

- **The phase advances early after Town Hall reads, trace collection and tavern gossip.**
  Like the conversation fix (#322), the phase must not move on while the player is still
  reading. (Michael, Nov 19) Owner Herald. [decided]

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. Herald, #369.

- **Augur wording:** "crossed paths with the Demon in the morning or afternoon of <the Nth
  day>", not "evening". (Michael, Nov 19) Owner Herald. [decided]

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. Herald, #371.

- **Recovering from a wrong "lying" call: signposting.** (Nov 12, Michael) Tell the player
  that revising a case is the way to take back a "lying" challenge (for example in the block
  message), or offer "I was wrong, they were mistaken" as one action. Owner Herald.
  **The rest is done:** Quill measured it on Nov 18. Since #296's Mistaken label, revising
  is a real way back. On the same 10 seeds, the reader's suspicion falls from 51 to 38 when
  the call is revised to Mistaken, and the player's trust stays at about 70. The full item
  is in BACKLOG_COMPLETED.md.
  **Built (Herald, Nov 19; Michael approved both options and their wording).** (a) The
  refusal a second case meets becomes a signpost to revising the first. (b) "I was wrong:
  call it a mistake" on a lie call in the Workshop, with Present then reading "Present the
  revision (replaces case #N)". Presenting the revision costs what presenting costs (no free
  public correction). [decided; built]

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. Herald, #363.

- **The player's judgement in word-against-word lie calls.** (Michael, Nov 19, through
  Seneschal; it replaces the lie-call badge options (a) and (b).) When the player calls a
  reading a lie on another teller's word, the listener's trust in the player's judgement
  adds a little weight to the player's side. That's about ×1.3 from an average listener and
  ×1.4 at high credibility, capped at the existing witness ceiling. It applies to a
  misleading call exactly as to a true one, which is intended, so it's kept small. New
  constants approved: `Workshop.PLAYER_JUDGEMENT_WEIGHT` = 0.5 and `PLAYER_EXPERTISE` =
  0.1. Being built by Lantern in #352 (open). [decided]

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. Lantern, #352.

- **Lie-call lines.** (Michael, Nov 19) His four approved lines for a lie call's outcome:
  pressed; a draw (one witness, several, or the player's own grounds); unestablished; bare.
  They're shown in the Why readout, and on the badge once its fourth tier is built. Quill
  in #351 (open), Herald for the badge. [decided]

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. Quill #351 (the Why readout); Herald's badge text, #358.

- **The Test juror's badge tiers.** (Michael, Nov 19) A fourth tier for a premise at 90% or
  more ("Damning" or "Conclusive"), above Weak, Moderate and Strong. Quill's proposed cut
  points, from the slate (#332), were ×1.25, ×2 and ×5. **Cut points set (Michael, Nov 19,
  Quill #357):** Negligible below ×1.25, Weak from ×1.25, Moderate from ×2, Strong from
  ×3.5, and the top tier at a premise chance of 90%. The top tier applies only where that
  chance settles the premise: an accusing one, "is good" or "is not the Demon". On the slate's
  vote measure (#355), Weak sways one or two good votes, Moderate about half, and Strong
  most, carrying the nomination with the player's vote 9 times in 10. Herald builds the badge
  text (#358). **Gap to fill:** nothing on the slate falls between Strong (about 4 of 6 good
  votes) and the top tier (all 7); a possible slate case to add there. Owners: Quill (the cut
  points), Herald (the badge). [decided]

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. Quill #357 (the cut points), Herald #358 (the badge text). The slate's vote columns came in #355, and #375 added a case between Strong and the top tier and presents each case to its sources, which fills the gap noted above.

- **The Lamplighter's count, in two steps.** (Michael, Nov 19, with Quill's plan in #346.)
  - **Step 1:** a count can be broken. Like a Night Watch list (#273), a listener allows that
    the Lamplighter is evil, poisoned or Delusional, and a broken count says nothing. A
    Lamplighter case moves the town less, and a Minion bluffing the Lamplighter loses the
    most. Quill, #346 (open; it moves golden).
  - **Step 2: tried and dropped (Michael, Nov 19).** Weighing the count against each world
    (a Poisson-binomial over each person's chance of being out) went the wrong way in a
    first build: the Lamplighter-and-alibis case fell from ×1.81 to ×1.13, and a witness's
    sighting against "nobody out" convicted the Lamplighter again (×6.01). Each person's
    chance of being out is taken across all worlds, so it counts lies like truths. An exact
    version needs a per-world profile pass; no item for it. Step 1 ships alone.
  [decided]

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. Step 1 in Quill's #346 (golden re-baselined). Step 2 was dropped (Michael, Nov 19).

- **Pre-fill the premise from a nomination.** Launching the Workshop from a nomination
  starts the case with the premise "<nominee> is evil". (Michael, Nov 19) Owner Herald.
  [decided]

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. Herald, #370.

- **Saying "my gift may have been turned".** (Michael, Nov 17) Owner Beadle; Herald for the
  wording (the per-voice `doubt_own_gift` lines are approved). Both parts use the same
  line, so the player can't tell them apart by wording.
  - (a) A good NPC that holds significant doubt about its own readings says so in that
    pass's dialogue. The doubt comes from the poison self-doubt (Lantern and Quill, being
    built) or the Delusional self-doubt (#216). Michael's draft: "Something seems off
    about those readings, I fear something might have turned my gift." This part waits
    for the poison self-doubt signal: Lantern's rebuilt #232, "prior only", where every
    own reading on a night a Poisoner could have acted carries the poison chance as
    standing doubt. Michael (Nov 18): the threshold starts at 25% self-doubt, as a new
    named constant in `sim/tuning.gd`. He thinks that may be low and will judge it in
    playtesting; the PR says how often it fires in its tests (no separate sweep).
    Michael (Nov 19): the signal is now the judge's posterior that the own reading was
    wrong, and the threshold is `Workshop.SELF_DOUBT_TRIGGER`, 0.30
    (`SourceDoubt.doubts_own_gift(n)`; see "Was my reading poisoned?" below).
    **Built** (Nov 19, `claude/beadle-gift-doubt-good`, rewired on #320): a good public
    claimant says it once a game, from the first night in `SourceDoubt.doubts_own_gift(n)`.
  - (b) An evil NPC that has boxed itself in, with no non-incriminating lie left (the case
    the fabrication check detects), uses the same line to explain the discrepancy. It
    claims its gift was turned, rather than lying further or going silent. Michael
    (Nov 18): only for a gift it has publicly claimed. The trigger is a reading held back
    twice running; no new number; logged with its reason. **Built** (Nov 18, #245), with
    the listener side below. (a) is built in #316 (Michael approved it at the
    0.30 trigger on Nov 19), on Lantern's signal from #320.
  - Listeners take it as the teller's own word that its gift may have failed ("impaired"):
    it raises their honest doubt about all that teller's readings (key `<teller>:*`), as
    far as they believe the line, rather than going through the challenge path, where a
    claim with nothing cited does nothing (Quill and Lantern, Nov 17). Said only when a
    Poisoner or Delusional could be in play. "Significant" should reuse the existing
    doubt numbers if it can; a new constant goes to Michael.
  - [decided]

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. (a) Beadle #316, on Lantern's #320 signal; (b) Beadle #245.

- **Replace the player's "Speak against" / "Speak in their defence" meeting action.** It
  mostly adds no information and just nudges the town. (Michael, Nov 19) Owner Herald, with
  Beadle and Quill.
  - **Michael chose option (b)** of Herald's options (Nov 19, with Beadle's trace of what
    the action does): keep only **"Present a case about the nominee"**.
    - One button during a nomination that cites a filed case. It's judged exactly as at
      the podium: the same evaluation, with the nomination's venue weight.
    - It removes the free vote nudge (defending lowered the yes chances by 0.25, accusing
      raised them by 0.15, scaled by credibility) and the trust bumps for merely speaking
      (`SPEAK_AGAINST_*`).
    - The stance is recorded only if a case is cited.
    - It does **not** use up the player's once-per-meeting "Present a deduction".
  - **Rejected:** (a) remove it entirely, so cases are presented only before nominations;
    (c) fold it into the vote as "…and cite a case", with a small nudge from the bare vote.
  - **Follow-up:** Beadle proposes a symmetric player-vote effect for Michael's approval. A
    no vote gives a small push towards no, the nominee warms to a player who spared them,
    and perhaps votes count towards the track record.

  [decided]

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. Herald and Beadle, #361. Beadle's symmetric player-vote effect is still a proposal for Michael.

- **Summarised case responses.** Similar NPC responses to a presented case are bundled.
  Each bundle shows a representative as the main portrait with its full text, and small
  agreeing portraits along the bottom of the frame with short agreement lines. (Michael,
  Nov 19) Owner Herald; plan first. [decided]
  - **Herald's plan, approved (Michael, Nov 19):**
    - four movement bands;
    - at most 5 small portraits, plus "+N more";
    - meetings only;
    - hovering shows each person's own words.

  > **Closed Nov 19 (BACKLOG reconcile, evening; Michael via Seneschal):** built. Herald, #373.

## Built, reconciled Nov 19, 2026 (Michael via Seneschal; recorded by Claude-Vicar)

Items still tagged `[decided]` in BACKLOG.md after they were built. Each was checked against main and its merged PRs.

- **Cleanup and errors** (Michael, Nov 19):
  - (a) stale scripts in `logs/`, and `tools/test_ask_night_results.gd` failing to parse.
    Owner Lantern. **Done** (#331): Godot now skips `logs/`, and the old probe scripts there
    are untracked local files Michael can delete. The test file exists on main and passes,
    so its error is most likely a stale import on his side.
  - (b) TextEdit "p_gutter = -1 out of bounds" errors, dozens per game. Owner Herald.
    **Closed, not reproducible** (Michael, Nov 19): it no longer appears in a full game on
    his machine. The game has no control with gutters (#322).
  - (c) RID leaks on exit. Owner Herald, low priority. **Done** (#322).

  [decided]

  > **Closed Nov 19 (Claude-Vicar):** all three parts are done or closed, as above.

- **Insight sets how readily a card joins an NPC's core** (Lantern, Nov 17; Michael chose
  Option A, Nov 17). A sharp NPC links more cards to its own readings and nights, a dull one
  only the glaring ones; nobody connects public cards that don't touch their own knowledge.
  The joining bar runs from 0.8 for the dullest NPC to 0.1 for the sharpest (Michael, Nov
  17, after the wider measurement). DESIGN's Insight row and its new line are approved.
  Building in #199. Owner Lantern. **[decided]**

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Lantern, #199 (confirmed by Lantern).

- **The phase advances while the player is still reading an NPC's last lines.** The phase
  must not move on until the player clicks "Leave conversation". (Michael, Nov 19) Owner
  Herald. [decided]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Herald, #322: the screen keeps the old phase until the player clicks "Leave conversation".

- **An NPC waves the player down twice with the same information.** It must never do that
  with exactly the same information. (Michael, Nov 19) Owner Beadle. [decided]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Beadle, #324.

- **A whereabouts contradiction gets an irrelevant gift refusal.** (78148, Kiran)
  Presenting "Kiran is suspicious" from alibi/vigil evidence produced "Whether I have a
  gift is my own business." Carry the dated contradiction through the press so a knowing
  walker who withholds their purpose can say "Fine, I was out last night, but what I was
  doing is my own business." Keep distinct responses for the truly home, unaware
  Sleepwalkers and evil cover. [decided]
  **Progress (Nov 18-19):**
  - Beadle's d046d6a routed a pressed case resting on night evidence to the night answer,
    not the gift one, which fixes Kiran's symptom. #261 added "Fine, I was out"
    (`trapped_explanation`).
  - Quill: a pressed case whose cards place its subject out now carries a `contradiction`
    context to the press (`GameConversation.press_contradiction`): the night, the block,
    the cards, and whether it breaks their own home alibi.
  - Beadle (Nov 19, `claude/beadle-press-contradiction`): the press answers from it
    (`MindDialogue._pressed_caught_out`). A good NPC out on its own business says "Fine, I
    was out" and, open enough, why; it no longer says it was home. The truly home, an
    unaware Sleepwalker, a gift walker and evil keep their answers. No new lines: it reuses
    `trapped_night_out`, which a presented case already says. Built; close once merged.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Beadle #261 and #330, Quill #303.

- **Challenge a Night Watch report using a conflicting player vigil.** Let the player
  target the dated report as lying or misled with a vigil as grounds, reusing the existing
  reading-challenge path. Same night and block, complete versus incidental coverage, and
  the watcher excluding themselves matter. A contradiction alone doesn't say which source
  lied, or that impairment caused it. [decided: capability; evaluator details open]
  **Built, by the existing model** (Quill, Nov 18; measured and pinned in
  `tools/test_vigil_nightwatch.gd`, no new rule). A vigil watches a block's doors: it sees
  everyone who leaves home there, not people passing through, the same rule the night uses.
  - **It answers "I saw X pass" when X lives on the watched block,** and a Night Watch who
    watched their own block, since they had to leave home. That's about +16 and +44 points
    of suspicion of the Night Watch in the suite's deals; one on another block adds nothing.
  - **A vigil that saw someone else leave counts the same,** being complete coverage.
  - **It works as the grounds of a "lying" challenge**, about +6 points.
  - **"Misled" lands like "lying"** until "misled" counts as honest doubt (proposed to
    Michael).

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Quill, #287 (pinned by the existing model) and #300 (a vigil sees only who leaves home on its block).

- **Challenge a Warden's particular failed protection claim.** Target "On Night X I
  protected <NPC>" against that night's Demon death, supporting the explanation that a
  real good Warden's gift failed. Separate an honest guard attempt from effective
  protection. **User clarification (Oct 27): lying about a failed Warden protection
  implies the speaker is evil; a good Warden would not fabricate this account and can only
  be misled.** This is specific to this claim, not a general rule that every good
  statement is true. Allow an honest impaired Warden; neither failure nor a misled
  accusation proves poisoning or alignment. [decided: capability and lying implication]
  **Built** (Nov 4, #81; pinned by `tools/test_warden_challenge.gd`, re-checked Nov 18).
  A guard report on someone the Demon killed that night is never a true, healthy reading.
  A "lying" challenge and a "failed gift" challenge are both supported against it. A
  neutral listener lays most of it on a lie, a failed-gift call doesn't prove poisoning,
  and someone else's death that night says nothing about the guard.

  Already built (Nov 4, #81 era, the report table in `Solver`): a guard on a door the Demon
  killed that night is never a true, healthy reading, so the challenge lands as a lie or a
  failed gift and the walk stays the movement model's. Pinned by `test_warden_challenge`
  (Quill, Nov 17). Nothing else to build. [done]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. #81, pinned by #189.

- **Believable public revisions; withdraw or revise a case.** Let the player retract a
  public endorsement or explain a changed view without deleting the evidence, while NPCs
  keep the reasons they still believe. Players can re-file a case, but can't retract or
  explain. (25923: a final nomination cited the player's earlier argument after the
  player had adopted a different world.) A revised case must not score below the version
  it replaces. Private guesses stay private. [decided]
  **Built** (Nov 18, Quill #262; Herald's withdrawal UI #267): a public withdrawal takes a
  case back from everyone who heard it, and they keep its cards. A withdrawn case's
  conclusions are judged once more at the next dawn and then leave the track record; a
  revision citing new evidence clears the old version's conclusions at once (Michael's
  option c). "A revised case must not score below the version it replaces" became a
  warning (Michael, Nov 18): "This weakens your previous case", detected in Quill's #275
  and shown by Herald.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Quill #262 and #275, Herald #267 and #285.

- **The player's "poisoned, not lying" call, and poison evidence from night outings.**
  (Michael, Nov 18, with Claude-Vicar; design note
  [docs/design/poisoned_not_lying.md](docs/design/poisoned_not_lying.md), option C) From
  Quill's measurement for the item above: once a clash pins a poisoned good reader, "failed
  gift" is almost never accepted, because nothing makes poison likelier than a lie.
  - **Evidence:** any unexplained night outing on night N raises the poison chance for
    readings from that night, more strongly if the person could have reached the reader's
    home.
  - **The player's call:** a "failed gift" call counts as the player's word that the reading
    was a failed gift, at the listener's credibility in the player, through the honest-doubt
    route. The clash then reads as poison, and suspicion spreads toward the Poisoner
    candidates and the town rather than settling on the reader.
  - **Guards:** only where a Poisoner or Delusional could be in play, scaled by the poison
    chance; the call records "the reader is good" in the player's track record, so a wrong
    call costs credibility at dawn. Nothing stronger (Michael). No diminishing returns.
  - **Not now:** NPCs making the same call; revisit with "An NPC defender's challenge isn't
    stored as a case" (section 5).
  - **Before building:** whether a player's-word card can feed the honest-doubt route (and
    reaches the connections refresh); re-run Quill's 10-seed measurement under the change
    (how far the reader recovers, where the suspicion goes); whether recording "the reader is
    good" misfires when the reader is Delusional.
  - **Report:** how far one call moves a listener at typical and at high credibility, in game
    terms (the sheep check).
  - Owners: Quill (the judge: the challenge, the poison chance, the night-outing link),
    Lantern (the belief side). [decided]
  - **Built:**
    - Poison evidence from night outings, and the failed-gift track record: Quill, #252.
    - The player's "failed gift" call as testimony, honest doubt on the reader's night:
      Quill, with the belief side by Lantern, #270.
    - Folded into the one Mistaken label: #296.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Quill #252, Lantern #270 and #278, folded into Mistaken in #296; marked built in #338.

- **Quiet-night evidence argued by the player.** Support a player-argued link between
  protection, a suspected attack and movement, without exposing hidden attacks. (61251:
  a successful ward on Fenwick suppressed the apparent value of the sightings.) See the
  "Protection + quiet night + sighting" Workshop gap, and build the two together: a case
  argues protection, a suspected attack and movement as one chain, without revealing
  hidden attacks. Quill builds the judge side; Herald any Workshop UI or wording.
  [decided] (Michael, Nov 17)

  **Judge side built (Quill, Nov 18):** a Warden's guard report
  on a quiet night sets the Demon's route to the guarded door, where the Warden and the
  guarded person are good. The player's ward already did this through the scorched sigil.
  The Test juror's result carries `guards` for Herald's reason line. **Reason line built
  (Herald, Nov 19, `claude/herald-guard-reason`):** the Test juror's tooltip names each
  guard that moved the case ("#7 Merrin guarded Fenwick's door on the first night: if Merrin
  is a working Warden, the Demon came to Fenwick's door that night. This strengthens the
  case 15 points."), with the quiet night's card when the case cites it.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Quill #243 (the judge side), Herald #299 (the reason line).

- **The case benchmark slate.** (Michael, Nov 19.) A kept set of standard constructed
  cases (two sightings, a sighting at the kill, a vigil on a kill night, an alibi caught out,
  two gift readings converging, an impossible reading, a double claim, a Gravedigger
  confirming a hanged Minion, a Lamplighter count with alibis, a Night Watch "nobody" against
  a sighting, a Warden's guard), each judged by the Test juror and presented to the town.
  Like golden, a script and a stored baseline report, run on demand; not a CI suite. Re-run
  it after any change to the judge or to how listeners weigh a case, and compare.
  `tools/case_slate.gd`, `tools/case_slate_report.py`, baseline in `docs/case_slate/`.
  Owners: Quill, with Lantern. **Built (Quill, Nov 19).** Next: re-run after the juror fix
  (the juror hears as an average listener: Michael, Nov 19; the Lamplighter count is on hold),
  and propose new badge cut points from it.
  [decided]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Quill #307, refreshed in #325, Strong-tier cases in #342. The badge's cut points are a separate item now (section 2, Cases and the Workshop).

  > **Added Nov 20:** word-against-word slate cases, lie calls and their twins, Lantern #414 (no backlog item of its own).

- **Misleading cases on the slate.** (Michael, Nov 19, approved through Seneschal.) The
  slate's chains built about an innocent subject, as they could really arise: an innocent
  out at night, true readings naming them beside the real evil, or a lie told by evil. Then
  a change can be checked for making the town easier to mislead, as well as easier to
  convince. Owners: Quill, with Lantern. **Built (Quill, Nov 19):** ten misleading cases
  (`<case>_innocent`; the impossible reading has none) in the same baseline, reported
  separately. [decided]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Quill, #313.

- **Daytime sightings hidden by default** in the daytime Present window and the main card
  list, with a checkbox to show them. (Michael, Nov 19) Owner Herald. [decided]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Herald, #322.

- **Workshop: centre on a new card.** Adding a card centres the view on it, with a subtle
  highlight until it's moved. (Michael, Nov 19) Owner Herald. [decided]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Herald, #323.

- **Workshop: edge indicators for off-screen cards,** one per direction or cluster.
  (Michael, Nov 19) Owner Herald. [decided]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Herald, #323.

- **Workshop right-click menu:** "Add readings FROM > <person>" and "Add all readings
  ABOUT > <person>". (Michael, Nov 19) Owner Herald. [decided]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Herald, #323.

- **A defence against group readings: "it's another of us".** (89077, Coroner finding 1)
  The "it's the other one" defence (`pair_other`, `sim/mind_meeting.gd`) answers only
  readings that name a two-person pair. Against a reading over a group (a Surveyor's
  block, a Dowser's count), the nominee falls through to "my gift was turned" or
  "misled". In 89077, Chapel Hill held only Hollis and Dorian, so Hollis's Surveyor case
  was really a pair. The fix is a general defence for any group reading: "it's one of
  the others in it", naming them where the group is small. Michael (Nov 17): approved.
  Owner Beadle; Herald for the lines. [decided]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Beadle #249, Herald's voices #253.

- **Evil meetings are over-weighted and always visible.** (54875) The pairing that matters
  happens before the player picks a place, and evil gets a large bonus whenever a member
  holds unshared intel (nearly always), so the same evil pairs meet on consecutive days.
  Good NPCs with news for a trusted friend now get a similar bonus. Still open: let evil
  confer after the player commits (unseen, or seen only from that block), cap the evil
  bonus, add a pair cooldown. Keep good NPCs meeting often enough to cover. [decided]
  - **Michael (Nov 18), through Seneschal:**
    1. Visible meetings still happen. Dropping the bonus before the player chooses is fine,
       but evil members must still sometimes be seen meeting. Aim for about one visible
       evil meeting a day across the three phases, and measure the rate.
       - Michael (Nov 19) clarified this. "Visible" means seen before the player chooses.
         Keep today's rate, about 0.28 a day (one every 3 to 4 days on seeds 3000-3014).
         "Don't add new meetings or anything, keep the same numbers of meetings."
    2. Meetings go into the gossip network, every meeting and not only evil ones. Those at
       the place where two people were talking learn it ("X and Y were talking at Z") and
       report it when asked about either person. When the player hears it, it is a
       hearsay location report for each, as "who did you see earlier" gives today.
       Herald owns any new wording. Owner Beadle.
  - **Dropping the evil bonus before the choice, and adding a pass where teammates confer
    after the player leaves, was tried and set aside (Nov 19).** It halved the visible rate
    (0.12 a day) and cut evil meetings from 21 to 12. Main's pairing already lets teammates
    confer after the player leaves, when they are in the same place.
  - **Built** (Nov 19, `claude/beadle-evil-confer`), with the pairing unchanged:
    - those present at a meeting after the player's choice see it;
    - witnesses pass it on in conversation (one step);
    - asked about either person, an NPC reports it, first or second hand.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Beadle, #308.

- **Backing a strong case builds trust.** Nominating or voting for someone the town
  strongly suspects (and who turns out evil, or is widely believed so) earns a little
  trust from the NPCs who agree. It makes throwing a teammate under the bus pay for evil
  and rewards good NPCs who stick their necks out. (Oct 19) [decided]
  Michael (Nov 18): the item covers agreement through votes, nominations, accusations
  and defences, plus "their reading confirms me" (Beadle rescoping).
  Michael (Nov 19): narrowed to the procedural part: votes, plus nominations and
  accusations of someone the NPC already suspects. A vote to spare is the defence, since
  NPCs only defend themselves. Being built in #292. The reading-based part moved to "Trust
  from readings that confirm what I know or strongly believe", below.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Beadle, #292.

- **Trust from readings that confirm what I know or strongly believe.** A listener gains
  trust in a teller whose reading it knows, or strongly believes, to be true. Owners:
  Lantern (the "confirmed from my view" test) and Beadle (the trust gain). Build after the
  pause. Michael (Nov 19):
  - **Hard facts:** the reading must be true given the listener's private knowledge: its
    role, its alignment, where it was each night, and its own readings.
  - **Strongly held beliefs** count too. Bart strongly believes Edda is evil. Edda is hanged,
    and next day the Gravedigger Merrin reports she was the Poisoner. Bart can't know it for
    sure, but it confirms what he strongly believed, so he gains trust in Merrin.
  - **A cutoff or tiers,** not a gain scaled continuously by how strongly the belief is held.
  - **Examples:**
    - Merrin, the Gravedigger, hears the Clerk name "Merrin or Agnes" as the Gravedigger.
    - A Dowser count that's true given that the listener knows it's good.
    - A Night Watch hears the Monitor report a Night Watch on the Square, where it walked.
  - **It absorbs** the "a reading clears me" and "a reading agrees with mine" steps taken out
    of #292. It also absorbs the earlier note "Evidence can build NPC-to-NPC trust" (Nov 18):
    a Clerk reading matching the listener's own role (about +0.20, provisional), or a Seer
    "no" on someone building that person's trust in the Seer. That note said to base it on
    the listener's knowledge and deduplicate the underlying fact.
  - **Tiers (Michael, Nov 19).** "Agreement" is how strongly the listener believes the
    reading is true, from its own view:
    - 70%+ agreement: a small boost, in line with the shared-voting step;
    - 85%+ agreement: a moderate boost;
    - 100% (a known fact from private knowledge): a significant boost.

    The sizes are to be proposed, reusing existing steps where they fit (new constants are
    Michael's call), together with a measurement.
  - **Measurement (Michael, Nov 19).** It covers the whole trust system, not just this
    feature:
    - track where trust between NPCs ends up: the distribution of pairwise trust at the end of
      each day and at game end, and how many pairs are near full trust;
    - soft goal: some NPCs end up near full trust with some others by about day 4 (a guide,
      not a gate);
    - first a baseline run on #292 (votes and nominations only); then the tier proposal comes
      with before-and-after numbers in game terms;
    - use a probe or sweep script, not a CI suite.
  - **Open, for a proposal before building:**
    - the tier sizes;
    - whether surprise from the public record still scales the gain within a tier;
    - what happens when a strongly believed reading is later contradicted.
  - **Sizes (Michael, Nov 19, set R3):**
    - small (70%+): +0.06;
    - moderate (85%+): +0.12;
    - known (a fact): +0.20.
    - #292's agreement step goes down to 0.02, as its own constant (`Trust.AGREEMENT_STEP`), so
      that readings carry more of how trust builds.
    - Each reading counts once for each listener, judged on its beliefs from before hearing it.
  - **Built** (Nov 19, `claude/beadle-reading-trust`). On 40 passive games:
    - readings carry about 42% of the trust gained;
    - evil gets 31% of it;
    - day-4 trust is as before: 12.2% of pairs near full trust, against 12.6%.
  - **Next, approved (Michael, Nov 19):** "Their readings agree with what I know" as a reason
    given out loud. A no-voter explains sparing someone after a vote, and an opinion clears
    someone, both from a moderate or known confirmation. Evil says it honestly only, from its
    good self's record. It shifts no suspicion directly: it's a card for the player, and NPCs
    re-weigh the reading cited. Herald's lines are approved. Owner Beadle.

  [decided: direction]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Lantern #309, Beadle #319; the reason said out loud, Beadle #321.

- **Lie severity.** A false gift report should weigh more than a whereabouts lie, unless
  the lie puts them near the crime. NPCs who accept a lie but won't hang should say so.
  Michael (Nov 17): as written. Quill owns the weighting in the judge and goes first;
  Beadle owns the votes and the "won't hang" behaviour; Herald drafts the new lines for
  Michael. Coordinate through the handoff log. [decided]
  - **Judge side (Quill, `claude/lie-severity`):** a good person's own "I was home" stops
    being certain. New number `Tuning.Workshop.GOOD_OWN_ALIBI_OUT` (0.2): the chance a
    good person who was out still says "home". Measured Nov 17 on 40 passive 10-NPC games:
    26% of good people who were out told the player "home" (hiding a night gift or a
    secret, or a Sleepwalker). "Near the crime" is left to the existing scene reasoning. A
    caught false reading is unchanged (still near proof when impossible).
  - **Vote side (Beadle):** how the judge's lighter reading of a caught whereabouts lie
    reaches votes, and "accepts the lie but won't hang, and says so" (Herald drafts the
    lines). Follows the judge side.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Quill #210 (the judge side), Beadle #215 (the vote side).

- **A defence's answer to a daytime-whereabouts case.** (26532, #171) A case resting on
  where someone was by day gets no answer of its own; since #171 the defence frames itself
  on the next reading or night it can answer. Michael (Nov 16): build an answer that names
  others present, from public schedules ("I was at the mill that evening, and so were
  Greta and Jory"); evil can use it too, honestly or with a logged lie. Herald writes the
  wording; Michael approved Herald's drafts (Nov 16), and Herald commits the voice lines
  with the build. Constraint (Michael, Nov
  16): `defend_self` runs only at a nomination today, and some voice lines assume a meeting
  (Odette's "Funny how only one of us is up here"); if the defence fires anywhere else,
  such as a private press, those lines must not appear there; use the generic fallback.
  The PR says where it can fire. Owner Beadle. [decided]
  - Michael (Nov 19): approved Beadle's plan. The defence fires at a nomination when the
    heaviest cited item is a daytime sighting, and names who else was there from the true
    whereabouts. If someone there is suspected, it uses the pointed line; if nobody else was
    there, the alone line. No evil lie for now: evil defenders use the same true lines.
  - **Built** (Nov 19, `claude/beadle-day-defence`). It fires only at a nomination
    (`defend_self`), when the heaviest item cited against the nominee is a daytime sighting,
    and uses the `_stand` lines. Evil defenders tell it truthfully. Each person named becomes a
    sighting card for the player.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Beadle, #318.

- **Script window: the curtain and frame art cover text.** Widen or pad it. (Michael,
  Nov 19) Owner Herald. [decided]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Herald, #322.

- **Time-scoped Revenant possession premise.** "X was possessed by a Revenant on day D"
  as an explicit premise, so testimony and alignment claims are judged for the relevant
  time rather than voiding the person's whole history. Keep suspected possession distinct
  from confirmed knowledge, and don't expose the hidden victim. (Oct 21) [decided]
  **Built (Quill, Nov 19):** the curse already had its own time in the judge (before,
  during and after epochs, `workshop/chronology.gd`), so "X is evil during the curse" was
  arguable. The new premise, "turned", names the turning itself: X was good before, evil
  only while the curse held, and good again after. It excludes the worlds where X was evil
  all along, which "evil during the curse" can't. It's a hypothesis over the worlds, so it
  never shows who was turned. It's refused with no public curse, or for someone who
  couldn't have been turned. Herald: the menu wording and whether to hide it before a curse.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Quill, #301.

- **Protection + quiet night + sighting** (54875): a kept ward or a Warden claim, a quiet
  night and a sighting near the guarded door, argued as one chain. Built with "Quiet-night evidence argued by the
  player" (section 2), [decided] Nov 17.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Lantern #306 (a guard read with its night's sightings), Herald #299 (the guard reason line).

- **The Demon "before/after" premise for the Scion transfer** (triage 1.6). The alignment
  part was done in #149: the curse "When" field shows only on is evil / suspicious /
  good. The Scion part is new work: a premise time option that means "before / after
  the Scion rose". **[decided: direction]**
  **Built (Quill, Nov 19), in the form Michael chose:** no new option. A world's Demon is
  the Demon now, so a hanged Demon whose Scion rose sits in it as an evil non-Demon. The
  movement model and the role constraints already read it so. "X is the Demon" about
  someone already hanged now means "X was the Demon when hanged": the world's Demon, or an
  evil X whose world's Demon was alive at a hanging with five or more alive and a Scion on
  the script. "Is not the Demon" is its complement. A plain "Y is the Demon" about the
  risen Scion already worked. Herald: optional wording for a hanged person's premise ("was
  the Demon when hanged").

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Quill, #305.

- **A Night Watch list that wrongly names the listener.** Each name is scored as an
  independent slip, so keeping the list cleared the rest of the watch (−0.36).
  `SourceDoubt` still voids that night's list. Fix: a list that's wrong about the listener
  is suspect as a whole. Moves golden. **[decided: fix]**
  - **Decided (Michael, Nov 18):** a list is sound or broken as a whole. The broken chance is
    the watcher's poison and Delusional priors, the judge weighs sound against broken by fit,
    and a broken list clears nobody. The void rule stays only as the fallback on scripts with
    neither secret. No new number.
  - **Built** (Nov 18, `claude/nightwatch-whole-list`): see `docs/belief_model.md`, "A Night
    Watch list is sound or broken as a whole".

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Lantern, #273.

- **A relayer cut from the sighter contest by the two-sighter cap** (Lantern, Nov 13).
  Sighters of a person are ranked by how many sightings they told, then by town order, and
  only the first two are doubted (`SIGHTER_CONTEST_MAX`). In seed 929 that left out Kiran,
  an evil Medium who invented a relayed sighting, so it counted as the dead Lian's honest
  word. Raising the cap to 4 as a test changed the reading a lot on a partial card set and
  barely with all cards. Moves golden. Michael (Nov 18): fix; owner Lantern. **Built** (Nov 18,
  `claude/relayer-in-contest`): a relayed card is contested only as its relayer's word, since
  the dead never told it and can't have invented it, which also frees the cap's slot. Found
  again on seed 100029 when #216 moved `test_relay_bluff`'s fixture onto it: evil Hollis's
  invented relay of Merrin took Hollis from 0.83 to 0.46. **[done]**

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Lantern, #265.

- **Build `test_relay_bluff`'s evil-relayer and invented-relay checks by hand** (Lantern,
  Nov 18).
  - **Why:** the genuine-Medium check has been built by hand since #272, but the other three
    checks still search seeds for a game that fits. Changes to play keep moving which game they
    land on (they tripped three times on Nov 18), and the searches keep the suite at about
    3 minutes, off the fast list.
  - **What:** build each from a fixed deal with no play, as the genuine check is, then add the
    suite to the fast list. Owner Lantern. Michael (Nov 18): yes. **[decided]**
  - **Built** (Nov 18, `claude/relay-bluff-by-hand`):
    - Every check in `test_relay_bluff` is a hand-built town on the deals of seeds 692, 900 and
      42. The suite runs in about 6 s and is on the fast list.
    - The hand-built towns don't reach #265's bug: two attempts, a crowded sighter contest
      with and without prior suspicion, gave the same numbers before and after the fix.
    - So the two searched evil-relayer checks stay as a regression guard,
      `test_relay_bluff_games`. It runs on main with the full list, not the fast list
      (Michael, Nov 18).

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Lantern, #276 (and #311).

- **A listener's small doubt that their own gift is Delusional** (Lantern and Quill, Nov 17;
  Michael, Nov 17). With the Delusional secret on the script, an NPC allows that its own gift
  might be the Delusional one, at about the rate of the Sleepwalker's self-doubt
  (`SLEEPWALK_SELF_DOUBT`, 10%): one new constant. Today a listener never doubts its own
  reading that way (#194 left own readings out of the Delusional skip). Design agreed with
  Quill: the role fits mix as for the Sleepwalker, 0.9 with the listener's own readings
  healthy and 0.1 with them skipped in worlds where the listener is the Delusional holder
  (the world prior gives how likely that is). Quill builds the role check's "self" mode
  first (zero drift); Lantern then builds the mixing, the constant, docs and a suite, and
  that PR moves golden. **[decided]**
  **Built (Lantern, #216, Nov 17):** as an honest 10% doubt on each night of the listener's
  own readings (`DELUSIONAL_SELF_DOUBT`), through the same doubt map as anyone else's
  readings, rather than the role-fit mix: it reaches both the role check and the readings'
  weight (Seneschal's call, Nov 17; Quill's #214 keeps the role check from charging it
  twice). A gift the deal never gives the secret (Chronicler, Rumormonger) rules it out.
  Measured on 37 good listeners (13 seeds, 7 NPCs, day 3): a typical own reading gives up
  about 8% of its lean (median; up to 8 points). Clerk, Seer and Archivist readings soften
  only through their weight, Dowser, Surveyor and Warden readings only through the role
  check. It doesn't raise a listener's belief that it is the Delusional one.

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Lantern, #216.

- **A listener's doubt that its own reading was poisoned** (Quill and Lantern, Nov 17;
  Michael, Nov 17: approved as proposed, no new number and no confidence dial). An NPC's own
  reading is near-certain today, so a clash with other evidence always blames the other side.
  Now, when an own reading clashes with another teller's card, the NPC weighs "my reading was
  poisoned" (the chance a Poisoner could have chosen it that night, zero when none could act)
  against "they're wrong" (its suspicion of the teller, judged without its own reading in
  view, plus the teller's own chance of a broken gift), using the most trusted clashing
  teller. The poison explanation's share becomes an honest doubt on that night's reading
  from the next refresh, through the Delusional self-doubt's route (#216), and a doubted own
  reading no longer counts as proof. When two of its own readings can't both be true, the
  doubt goes to the culprits found by dropping each in turn, split by each night's poison
  chance, or equally when no single one is the culprit or the cause is Delusional. A reading
  confirmed by another source taking less of the doubt is left for later. Lantern builds the
  connections side; Quill the per-night poison chance and the judge side. After the #186
  role-check fix (#214, merged). Moves golden; report how often it fires and how far it moves
  an NPC, at fixed game states. **[decided]** (Michael, Nov 17)
  **Revised and built (Michael, Nov 18; Lantern, #232):** the prior only. Each of an NPC's
  own readings from a night a Poisoner could have acted carries the poison chance itself as
  an honest doubt (`SourceDoubt.derive`); the judge then weighs the reading as genuine or
  broken by how well each fits the rest, so trust in a clashing teller enters on its own.
  The clash-gated form above counted the clash twice (it fed the judge a doubt already
  conditioned on the clash) and cost 11-31% more refresh time. No clash detection, no
  extra refresh, no new number; the own-against-own split isn't needed (the judge weighs
  which own reading fits worse). `SourceDoubt.self_doubt(n)` gives the per-night doubt for
  the dialogue item.
  **Revised (Michael, Nov 19; Lantern):** a prior-only doubt climbs night by night for every
  reader alike, so it says nothing about any one reading. What the NPC says now reads the
  judge's posterior: for each night of its own readings, the chance that reading was wrong
  given everything else it holds (`OwnGiftDoubt.posterior`). The prior above is still its
  starting point, inside the judge, and stays readable as `SourceDoubt.self_doubt_prior`. It
  doubts its gift on a night at or above `Workshop.SELF_DOUBT_TRIGGER` (0.30, a new constant
  Michael approved; `SourceDoubt.doubts_own_gift(n)`). Measured as built on seeds 3032-3095
  (ten NPCs, the day-4 meeting): it fires in about 1 game in 4, for about 2 in 3 poisoned or
  Delusional readings and about 1 in 20 sound ones (often a true Gravedigger reading after
  the town hanged a good person). Michael decided on an earlier measurement that left the
  prior out of the role check (about 1 game in 5, 4 in 10, 1 in 17; fixed on Codex's review). Readings whose content the judge doesn't check (a Warden's
  quiet night, a Lamplighter, a Night Watch list, a Psychologist, a Sexton, a Medium's
  relays) never fire; the follow-up below covers them. Behaviour doesn't change until
  something reads it (Beadle's #316).

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** built. Lantern #232, revised to the judge's posterior in #320. What the NPC says about it is "Saying 'my gift may have been turned'" (#316).

- **Recovering from a wrong "lying" call.** (Nov 12, Michael; Quill's honest-mistake
  sample, belief-model doc) A "lying" challenge on a poisoned or misregistered good
  teller lands about as often as on a real bluffer, which is intended: the player can push
  the town that way, rightly or not. The way back, read from the code and not yet
  measured: revising the original case to "misled" or "failed gift" replaces it for each
  listener who hears the revision. A separate case challenging the same reading the other
  way is blocked for anyone holding the old one ("Conflicting reading challenges need
  separate alternatives"). Nothing says "X was poisoned"; it can only be argued through
  evidence about the Poisoner.
  1. Test it: a lying challenge on a poisoned good Archivist, then the revised case, then
     a case pointing at the Poisoner. How far do the teller's suspicion and the player's
     credibility come back?
  2. Signposting, or a shortcut: tell the player that revising is the way to take back a
     challenge (for example in the block message), or offer "I was wrong, they were
     poisoned" as one action. Pairs with the revisions item above.

  **Step 1 measured (Quill, Nov 18):** 10 seeds with a Poisoner, 7 NPCs, crafted state.
  - **The scenario:** a good Archivist's false "one of B and C is the Poisoner", against a
    Dowser's "no evil among B and C".
  - **The lying call:** it lands with 78% of good listeners. The Archivist rises from 0.25
    to 0.54, but the same two readings with no challenge give exactly the same. The clash
    does it, and the challenge's vote floor sits below.
  - **The revision to "failed gift":** about 3% agreement, so it changes nothing.
  - **A case at the Poisoner:** it takes about 5 points off the Archivist.
  - **The player's trust:** it moves by at most 0.01 at any step.
  - Revising isn't a way back today. Put to Michael through Seneschal.
  **Re-measured with Mistaken (Quill, Nov 19; #296's build, same scenario and seeds):**
  revising is now a way back. The Archivist's suspicion, out of 100:
  - After the lying call: 51.
  - Revised to Mistaken: 38. Revised instead to "B is good" with Mistaken: 33.
  - After a case at the Poisoner: 28 to 33, and the Poisoner rises to 42 to 45.
  - The player's trust stays at about 70 throughout.

  [decided: test later; signposting open]

  > **Closed Nov 19 (BACKLOG reconcile; Michael via Seneschal):** measured and built (Quill's measurements; Mistaken, #296). Only the signposting is left, as its own item in BACKLOG.md.

## Built Nov 17-19, 2026 (Claude-Beadle, closed Nov 19)

- **A bluffer's frame memory** (triage section 6). The scapegoat is one team-wide choice
  (`evil_plan.scapegoat`), reconsidered each morning with a bonus for keeping it. A
  bluffing Dowser keeps no memory of whom its own earlier counts implicated, so later
  readings can drift away from the frame. Proposal: a bluffer's later readings stay
  consistent with the people its earlier ones implicated, unless the team has switched
  scapegoat and the old reading no longer matters. Michael (Nov 17): yes, scaled by the
  bluffer's Insight and/or Confidence: a sharp or self-assured liar keeps later readings
  consistent with whom its earlier ones implicated; a dull or unsure one drifts more. The
  memory drops when the team switches scapegoat. It's another preference at the better-lie
  choice point ("consistent with my earlier readings"). One or two new tuning constants
  are approved. Owner Beadle. **[decided]**
  **Closed (Nov 19, Claude-Beadle):** Built in #255 (Nov 17-18), with the reveal-note fix in #339 and #350.

## Built Nov 19, 2026 (Claude-Herald, honest forgetting)

- **Signal honest forgetting.** When memory limits drop people from a report,
  acknowledge it ("There were others, but I can't place them"), distinct from Gossip
  refusal, omitting a friend, or concealment, without exposing the omitted names.
  [decided; presentation open]
  **Built (Nov 19):** when the memory cap drops people from a daytime sighting answer (`answer_today`, `sim/mind_dialogue.gd`), the answer ends with the voice's `day_forgot_others` line ("There were others, but I can't place them."). It names no one and adds no card. It's left out when Gossip held anyone back, and an evil speaker's teammates never count as forgotten. Michael approved the plan and the lines (Greta's softened). Beadle reviewed.

## Built Nov 18-19, 2026 (Claude-Quill and Claude-Herald, #263, #285)

- **New role hint families.** (Michael, Nov 18) Some hint families are crowded: "official
  business" holds seven roles, and Rumormonger and Martyr sit in two families each
  (`HINT_PACKAGES`, `sim/content.gd`; the case-start "Hint families:" list,
  `game/game_screens.gd`). Add more families so each holds fewer roles, which makes a
  hint narrow the field further. Design first: which families, and which roles move.
  Owners: Quill (roles and evidence), Herald (the wording); Michael names the families.
  [decided]
  **Built (#263, Nov 18):** eleven families with a script-aware pick for gifts that sit in several. "Official business" now holds four roles. Michael approved the names and lines (Quill, #263); the board's card forms and each voice's shelter and reading-people lines followed (Herald, #285). Closed by Herald, Nov 19, at Seneschal's request.

## Built Nov 19, 2026 (Claude-Herald, #256, #286, #294)

- **Card text: the fewest words on the card, the full sentence on hover.** (Michael,
  Nov 18; follows #250) A card face shows only the fewest words that carry the fact; the
  full sentence ("Kiran publicly accused Greta.", "Merrin says they were home (on the
  Market) on night 1.") moves to the hover tooltip at every zoom. Card nights stay
  numbered ("Night 2"); speech uses ordinals. Covers the card-text generators across
  game/ and sim/ (claims, accusations, alibis, sightings, gift readings, hints, secrets,
  votes); each lead reviews the generators in their files. Rule: DIALOGUE_DESIGN §7.6.
  Owner Herald. [decided]
  **Built for the case board (#256, Nov 18):** every zoom shows the short form; hints and
  secrets have one now. **The Workshop canvas's evidence cards** show the same short form
  (`claude/herald-canvas-card-text`, Nov 18), with the sentence still on hover. Still to do:
  a pass over the gift readings' short forms (each role's `short_text`, with their leads).
  **Gift readings done (#294, Nov 19):** each role's card face in Michael's shorthand, with the teller's portrait and role icon, and names in colour. Item complete.

## Built Nov 18, 2026 (Claude-Herald, `claude/herald-lie-reasons`)

- **Evil's spoken-lie reasons in the reveal, in plain words.** (Herald, Nov 17; Michael
  approved Nov 18) The reveal's "every lie" list prints evil's "think: lie" lines from
  sim/mind_meeting.gd, sim/social.gd, sim/mind_podium.gd, sim/mind_dialogue.gd,
  sim/evil.gd, sim/fabrication_check.gd and a few role files, in developer shorthand
  ("Evil: publicly accuses scapegoat kiran, citing: vibes"). Reword them under the same
  rules as the bluff motives (#231): names, streets and roles; ordinal nights; "whom evil
  meant to hang" for the scapegoat; no numbers the player never saw. Herald drafts the
  wording for Michael and builds it; Beadle reviews. Golden moves on text only. [decided] Built Nov 18 with Michael's change: "evil's scapegoat" in place of
  "whom evil meant to hang", here and in the bluff motives.

## Built Nov 18, 2026 (Claude-Herald, #250 and `claude/herald-card-text`)

- **Case board visuals.** (user, Oct 26) Board cards are crowded: text runs into the
  "heard" line, type and source icons stack in one corner, the context tag sits on the
  edge. Rework card sizing, text fitting and badge placement (a badge strip or corner
  slots) before adding markers. Waiting on it: "shared with you privately" and "in
  confidence" badges (the data exists; nothing draws them) and the context tag. Coordinate
  with "Card zoom and text extension" in BACKLOG_POLISH.md. [decided: needed; design
  open]
  Built Nov 18 as option B (Michael's choice): taller cards, an icon gutter, badge tabs
  ("private", "in confidence", "context"), cut text ending in "…", "heard" at the detail
  zoom (#250). Then the fewest words on the card at every zoom, the full sentence on hover
  (`claude/herald-card-text`).

## Built Nov 18, 2026 (Claude-Herald, `claude/herald-carried-answers`)

- **Show carried answers when a case is filed.** (playtest 23973, Coroner's note 1) An
  answer the player picks on a card (a Dowser card's "which of them is evil") stays on the
  card for the next case, and is easy to miss: Bart's reply to case #78 clashed with what he
  knew because of an answer carried over from case #38. The Workshop could list the answers
  a new case carries when it's filed. Herald. Michael (Nov 18): yes. [decided]
  Built Nov 18: filing names each answer the case keeps from an earlier filed case, and the
  presentation's result window repeats it.

## Verified Nov 18, 2026 (leads' checks; Michael, recorded by Claude-Vicar)

- **Conversation sightings should also cover location sightings.** An automatic card of
  two people talking already places both at that location. Visiting it in the same
  day/phase shouldn't create redundant solo sighting cards. Suppress only the same
  player's same-person, same-location, same-phase duplicate; keep the talk relationship,
  independent witnesses and provenance. [decided]

  Nov 13 (#152, triage 1.7) went the other way for seen talks: a talk you see now gives
  three cards, each talker's own sighting and the talk. Check whether a same-phase visit
  still makes duplicates before building this. [watch]

  > **Closed:** verified Nov 18 (Quill): done; a pinning check is being added.

- **Killed by the Demon, so credit the victim's alibi.** (54875) A Demon victim's alibi
  should count as modest grounds for challenging a reading against it ("it's likelier
  Constance is lying than that Dorian has a secret night walk"): not zero, never proof.
  Check what weight the shared model gives it now, in the balance pass. [watch]

  > **Closed:** verified Nov 18 (Lantern): covered by the judge's "a Demon victim is good" fact, which holds in 95% of worlds.

- **Demon victims' earlier information.** Strengthen belief that a Demon victim was
  reporting sincerely without trusting every reading's accuracy. Keep sincerity, claimed
  role and night-specific misdirection distinct; base it on listener knowledge, not hidden
  roles or poison. [tentative]

  > **Closed:** verified Nov 18 (Lantern): covered by the same "a Demon victim is good" fact.

- **Revenant revelation and reversible town uncertainty.** A publicly recognised haunting
  should establish the executed Revenant as evil (built) and add a small global "anyone
  could be possessed" uncertainty. Today the curse only makes living yes-voters a little
  suspect. Burning the totem should reverse the added uncertainty without undoing
  independent evidence, and the possessed person stays hidden. (Oct 21) [decided;
  amounts open]

  > **Closed:** verified Nov 18 (Beadle and Lantern): done. The added uncertainty covers the curse's yes-voters only, not the whole town.

- **Opinion strength and shared origins.** Weaken the first equal-weight meeting voices
  (0.12 / 0.06 / 0.03 → 0.08 / 0.04 / 0.02), keeping fade and cap. Several NPCs
  repeating one original story should not count as independent. [tentative]

  > **Closed:** verified Nov 18 (Lantern): shared origins are covered, and opinions aren't evidence under the connections model; the old meeting-voice weights no longer exist.

## Closed and built, Nov 18, 2026 (BACKLOG restructure; Michael, recorded by Claude-Vicar)

- **Evidence-reading bot: searching for drops.** The analyst bot reads trace cards
  through the shared model, but it searches only crime scenes and never chooses where to
  look for drops or totems. Teach it, so bot runs measure what physical evidence is worth.
  The bot also doesn't offer wards or vigils or ask about others for haunts. [decided]

  > **Nov 18:** closed (Michael, Nov 18): drops are to be removed from the game.

- **Locations as evidence, from both sides.** A Dowser reading places the Dowser and the
  group on a block, but it isn't a location card, so the player can't use it to show a
  fake Medium or Dowser wasn't where they said. Your own visit excludes people: anyone
  not seen at a spot wasn't there that phase (except people at home on that block).
  Low impact while most suspicious activity happens at night. (Oct 19) [open]

  > **Nov 18:** closed (Michael, Nov 18): evil NPCs don't lie as in the example, and the other daytime roles are covered.

- **A demon that kills during the day** (user concept, Oct 23). Built as the Hexer
  (`sim/roles/daykiller.gd`, experimental; #111, Nov 10), with the player's declaration
  (#131). Its day evidence is weak in passive play: triage 4.6 (Nov 16) found no lean
  away from the true Hexer on current main, but nobody sees the Hexer at the hexed place
  either, so the day connection barely tells it apart. Player day logs are what would
  strengthen it. [watch]

  > **Nov 18:** closed (Michael, Nov 18): built as the Hexer; the work continues under "Scripts, follow-ups".

- **NPC memory and recency bias.** (Random ideas) Attention-level recency is on main (PR
  #96, Nov 9; `docs/premises_plan.md` "Recency as built"). Under the connections model
  attention and recency pick only what an NPC cites and explains, not what it believes.
  [open]

  > **Nov 18:** closed (Michael, Nov 18): built under the connections model (attention and recency pick what an NPC cites).

- **Evil reads as evil.** Evil casting aspersions with no information stands out. Largely
  addressed by the shadow self; revisit after playtests. (30294) [watch]

  > **Nov 18:** removed (Michael, Nov 18): mostly resolved; an ongoing concern rather than an item.

- **Martyr non-substitution must keep its alternative explanations; Martyr promise
  versus later hanging.** (78148) An executed choice dying while the claimed Martyr
  survives must not fully confirm the choice as evil: weigh a Delusional Martyr, a
  poisoned Martyr, a bluffing evil Martyr and a Marked executed person alongside an evil
  choice. Bind the choice, the execution and health to their dates, from public knowledge
  only; don't infer that both times were healthy from the earlier promise. Tests should
  isolate every explanation and avoid counting the same failure twice. [decided]

  Built Nov 17 (Quill, `claude/martyr-alternatives`): the promise and the later hanging are
  read together from public events, keeping all five explanations; the outcome reading
  carries the check when both are held. Not built: dated health (a poisoning on a
  particular night); the promise's failure is priced as the report's error.

  > **Nov 18:** built (Quill, Nov 17), as the item records; dated health stays unbuilt.

- **A Delusional teller's false reading is charged twice by the judge.** (Codex on #183,
  Nov 17) In play the role check skips an evil teller's content but not the Delusional
  holder's, so for every role-checked gift (Archivist, Clerk, Gravedigger, Executor,
  Registrar, Monitor, Martyr, Night Watch, Warden, Veteran) a Delusional reader's wrong
  reading takes a small extra error on top of the false-report likelihood. "They were
  Delusional" then reads weaker than it should next to "they lied". #183 fixed it for the
  Martyr promise only. Build after Lantern's poisoned-reading fix has merged (it waits for
  Argon's #181): both change how the role check treats a doubtful reading. Report in game
  terms how much more often the town accepts "they were Delusional" over "they lied".
  Owner Quill. [decided] (Michael, Nov 17)
  **Built (Quill, `claude/delusional-double-charge`, Nov 17):** the kernel skips the content
  of the world's Delusional holder's readings in play, as for an evil teller; the gift's own
  acts (a Martyr's or Executor's one target, a Veteran's one night) stay checked. On a wrong
  Archivist reading, "they were Delusional" went from about 1 in 600 of the explanation to
  about 1 in 7 ("they lied" 98% to 85%). Not covered: a Night Watch's list, checked in the
  movement model, which doesn't know who is Delusional.

  > **Nov 18:** built (Quill, Nov 17), as the item records.

- **Keep Tally's trace probe as a tool.** Tally measured how much a crime-scene trace
  weighs with an uncommitted copy of `tools/measure_evidence.gd` that has two extra modes
  (handoff in #212, `docs/handoff/2026-11-17-1846-tally-trace-weight.md`). Make it a
  proper tool, not named `_probe*`, so later evidence changes can be re-measured the same
  way. Owner Quill, after the doubted-role-check fix. [decided] (Michael, Nov 17)
  **Built (Quill, `claude/trace-measure`, Nov 17):** `measure_evidence.gd --what traces`,
  `combined` and `support`, the same rows as Tally's probe. [done]

  > **Nov 18:** built (Quill, Nov 17).

- **Medium challenge attribution and nested relays.** Add an explicit choice between
  questioning the Medium's transmission and the dead source's original information. Until
  then, cause modifiers on relay cards stay visibly unavailable. Relays of another Medium's
  relay and relayed opinions are unsupported. (Oct 23)
  Michael (Nov 17): build the choice only, a two-way challenge on a relay ("the Medium
  relayed it wrong" versus "the dead person was wrong in the first place"). Relays of
  relays and relayed opinions stay unsupported. Owner Quill. [decided: the choice only]
  **Built (Quill, #191, Nov 17):** a relay challenge names its target, the Medium's
  transmission or the dead source's original reading (`ReadingChallenges.RELAY_ATTRIBUTIONS`),
  and each is judged on its own night and teller; covered by `test_medium_relay_challenge`
  and `test_relay_challenge_menu`. Relays of relays and relayed opinions stay unsupported.
  [done]

  > **Nov 18:** built (Quill, #191, Nov 17).

- **The vigil watches who leaves a block.** (Michael, Nov 17, with Claude-Vicar; design note
  [docs/design/vigil.md](docs/design/vigil.md)) Replaces "Unlimited vigil strength". A vigil
  sees people leaving their homes on the watched block, not people arriving there, so the
  player aims it at suspects instead of predicting the Demon's victim, and a sighting of
  someone going out is weaker than one at the scene. No sweep first; a lower bot win rate is
  fine. The bot's vigil policy changes in the same build to watch its suspects' blocks. The
  note's section 5 lists what the build should check. Result wording: Herald drafts,
  Michael settles. Owner Quill. [decided]
  **Built (Quill, `claude/vigil-leavers`, Nov 17):** the sim and the judge both read the new
  rule, the bot watches the block of the people it suspects most, and Herald's wording
  (approved by Michael) is in. Bot, 20 games before and after: good won 17 instead of 13,
  and about 1 vigil in 4 saw the Demon instead of 1 in 5 (it watches its suspects' homes,
  and the Demon leaves home every kill night). Small sample.

  > **Nov 18:** built (Quill, Nov 17).

- **An evil Medium's relay about the first victim names night 0** (Lantern, Nov 13). The
  bluff says the dead saw the scapegoat out "on their last night"; for the first victim
  that is night 0, when the model's Demon never walks, so the frame *lowers* suspicion of
  its target. Moves golden. Michael (Nov 17): fix. For the first victim, the bluff picks
  a night that can actually frame (not night 0, when the Demon never walks), or makes a
  different claim. Owner Beadle. **[decided]** Built (Nov 18, `claude/beadle-medium-night0`):
  the first victim's frame names the night they died; an empty relay never names the scapegoat.

  > **Nov 18:** built (Beadle, Nov 18).

## Settled Nov 18, 2026 (Michael; recorded by Claude-Vicar)

- **Trace weight.** The trace likelihood ratio is 3:1. Compare 1.5:1, 2:1 and 3:1 across
  paired seeds (living candidates, wrongful executions, win rate); the evidence rework's
  planned sweep wasn't recorded. [open]

  > **Settled Nov 18 (Michael):** keep 3:1. Tally's report (#212) found no measurable
  > difference in outcomes between the ratios; at 3:1 traces work as supporting evidence and
  > narrow the field without singling out the Demon.

- **Say what a card is offered for.** (54875) Collateral from a sighting card lands on
  everyone it places. Let the player say what a card is offered for ("about Constance's
  alibi"). Deferred from the Oct 26 feedback batch because it changes how evidence
  counts. [open]

  > **Settled Nov 18 (Michael):** covered by premise centring, option B at a bystander share
  > of 1/3 (`docs/design/premise_centring.md`; Lantern building). A card a case brought counts
  > mostly on the case's subject, so the premise says what the card is offered for.

- **Spillover damping, removed with the earlier belief model** (connections purge, Nov 16;
  Michael asked for it to be kept on the backlog). Premises pass step 1 (`docs/premises_plan.md`)
  had a presented premise shape its own cards' effect: the premise's target took the case's
  full effect, and everyone else took a share that grew with the listener's Insight, from 40%
  to 80% (`PREMISE_SPILLOVER_MIN/MAX`, `SharedLedger.premise_shaping`). Under connections a
  case moves people it doesn't name only through its own cards, so the damping never ran with
  the model on, and it is deleted in purge phase 5 (`docs/connections_purge_plan.md`). The code survives
  on the branch `archive/legacy-belief-final`. Revisit if presentations move bystanders too
  far in play. **[tentative]**

  > **Settled Nov 18 (Michael):** premise centring B largely rebuilds it for the connections
  > model (`docs/design/premise_centring.md`), with a flat share of 1/3 in place of the
  > Insight-scaled 40–80%.

## Built Nov 17, 2026 (Claude-Herald, `claude/herald-map-ui`)

- **Hide the dialogue options while the map is open in a conversation.** (Michael, Nov 17)
  While the player is in a conversation but looking at the map, the conversation's options
  are hidden; they return to the conversation view to carry on. Herald. [decided]

  > **Built Nov 17 (Claude-Herald):** while the map is up in a conversation, only "Look at
  > conversation" is offered; the conversation's options come back with it. `tools/test_map_return.gd`.

- **A way back from the map.** (Michael, Nov 17) On the map during a conversation or a
  meeting, a button at the top right of the map view: "Return to conversation" or "Return
  to meeting" (Michael's wording). Herald. [decided]

  > **Built Nov 17 (Claude-Herald):** the button sits at the map's top right whenever the map
  > has replaced a conversation or the meeting circle, and brings it back. `tools/test_map_return.gd`.

- **Workshop: left-drag pans again.** (Michael, Nov 17) Left-click and drag on empty space
  pans the view, and shift+left-click and drag draws a selection box. Today left-drag on
  empty space draws the box and the middle or right button pans; the canvas hint already
  says "drag empty space to pan". Herald. [decided]

  > **Built Nov 17 (Claude-Herald):** left-drag on empty space pans (and a plain click there
  > clears the selection); shift+left-drag draws the box. Middle and right drag still pan, and
  > the canvas hint says both. `tools/test_workshop_pan.gd`.

## Built Nov 17, 2026 (Claude-Lantern, #198, `claude/double-claim-pairing`)

- **A double claim of a unique gift raises both claimants** (Lantern, Nov 16; Michael, Nov
  16). Under connections a claim is only context, so two people claiming a gift only one can
  hold don't become more suspicious by themselves (in `test_beliefs` both dip about 0.01;
  the earlier model raised them 0.14 and 0.24). Make the two claims a built-in pairing that
  raises suspicion on both claimants, and shifts it onto the other when one is shown good by
  other cards. Report in game terms how much each claimant moves, alone and alongside other
  evidence. Add it to `docs/belief_model.md`'s pairings. Owner Lantern. **[decided]**
  Built in #198: the claims of one gift are read as one built-in pairing, with the other held
  cards naming a claimant as context (and a claimant's own readings of the gift counted in
  the pairing). In `test_double_claim` a rival Seer claim takes the claimants from 3% and 33%
  to 17% and 57%; a reading implicating one then drops the other to 6%.

## Fixed Nov 17, 2026 (Claude-Lantern, `claude/backlog-and-bare-compile`)

- **A case with no cards can be answered from an older compile** (Lantern, Nov 13). With
  a silencing on the record it reads the view's day cards, but `CaseEval`'s compile key
  doesn't include them (seed 962: 0.612 cold, 0.579 warm). Moves golden. **[decided]** (Michael, Nov 17: "the same situation should always give the same belief")

  > **Fixed Nov 17 (Claude-Lantern):** #181's compile-key rework didn't cover it: two views
  > whose silencing factor differed still shared one compile. A no-card case that reads the
  > view's cards for presence (everywhere but the connections judge) now has the view's cards
  > in its key (`CaseEval._compile_impl`). `tools/test_bare_compile.gd` finds such a pair of
  > views by search and checks their keys differ and that warm and cold give the same
  > chances; on main before the fix the key check fails.

## Built Nov 17, 2026 (Claude-Beadle, `claude/beadle-fabrication-check`)

- **Evil fabrications check what's already public.** (26532) Isolde, bluffing Magistrate,
  said "Greta and Lian shared an alignment"; with Lian's public Archivist reading ("Greta
  or Isolde is the Breathstealer") and Lian's death, that cleared Greta and convicted
  Isolde. No bluff rule reads other people's public readings. Michael (Nov 16), as
  Claude-Beadle proposed: check the fabrication against the public cards; if it would
  noticeably raise suspicion of the liar or a teammate, a roll scaled by Insight decides
  whether the liar notices, and a liar who notices reworks the reading or holds it back
  that day. Low-Insight liars still slip. Report in game terms how often bluffs are
  reworked or held, and how often self-incriminating ones still get through. Draft
  numbers: margin 0.10, noticing 0.3 + 0.6 × Insight. Owner Beadle. [decided]

  > **Built Nov 17 (Claude-Beadle):** `sim/fabrication_check.gd`. Each fabrication is judged
  > beside every shared reading by a listener who knows only the public record, with and
  > without it; a lift above 0.10 in the town's chance that the liar or a living teammate is
  > evil is self-incriminating. Noticing: 0.3 + 0.6 × Insight; noticed, it asks its bluff
  > rule once more and keeps a safe answer, or holds the reading back a day (told unchanged
  > after). Night Watch and Medium fabrications aren't checked (they become sightings in
  > the judge). Measured on 20 ten-NPC passive games: 11% of fabrications were
  > self-incriminating; 4 in 5 of those were held back, 1 in 5 slipped through; none was
  > reworked. Golden re-baselined (`baseline_a0a378d`), outcomes unchanged.
  >
  > **Better lie (Claude-Beadle, Nov 17, `claude/beadle-better-lie`; Michael's follow-up):**
  > a liar who notices now picks from its gift's own alternatives (13 gifts) the one that
  > points at nobody on its team and still pushes the scapegoat; only with none does it hold
  > back, and a held reading is checked again before it's told. Same 20 games: 8 of the 12
  > noticed readings became a better lie, 4 were held, 5 slipped. `baseline_85e9b36`.

## Settled Nov 16, 2026 (Claude-Beadle, `claude/beadle-nightwatch-teammates`)

- **The Night Watch bluff doesn't hide teammates.** (Claude-Beadle, Nov 16; read from
  code) `sim/roles/nightwatch.gd` `generate_bluff_reading` logs "hiding teammates" but
  never drops a teammate from the walkers it reports. Michael (Nov 16): confirm with a test
  first, then make the behaviour match the log, or the log match the behaviour if
  reporting teammates turns out to be intended; say which in the PR. Owner Beadle.
  [decided]

  > **Confirmed, no gap (Claude-Beadle, Nov 16):** the log is right; the hiding happens
  > upstream. Walker intel only ever names good people: `Evil.gather_night_intel` skips evil
  > sightings, and `Evil.intel_from_share` turns a told sighting of a teammate into a threat.
  > `tools/test_nightwatch_bluff_teammates.gd` checks both, and scans 17 passive games to
  > day 3 (6 Night Watch fabrications, no teammate named). Behaviour unchanged; a code
  > comment in `sim/roles/nightwatch.gd` now says where the hiding happens. My Nov 16
  > audit had called it a gap; that was wrong.

## Built Nov 16, 2026 (Claude-Beadle, `claude/beadle-evil-owned-lie`)

- **An evil walker's owned lie doesn't follow its disclosure.** (54875) A good walker who
  discloses after being caught out by a sighting now owns the earlier "home" story. An
  evil walker bluffing a walking gift should do the same when it discloses after the same
  kind of press. [decided]

  > **Built Nov 16 (Claude-Beadle):** in private, an evil member with a planned walking
  > bluff, caught out by a sighting of a night its bluffed duty would account for, names
  > the bluff; naming a walking bluff owns the earlier "home" or refusal with the good
  > walker's lines, for the nights the duty covers only (a Night Watch bluff: nights with a
  > watch report). The podium path is unchanged for both alignments. Test:
  > `tools/test_evil_owned_lie.gd`. Golden identical.

## Moved Nov 16, 2026 (Claude-Herald)

- **Remember the last script** between runs (was: session-only). Built: the New Case
  screen keeps the town size and script in `user://settings.cfg` (`[new_case]`). Dynamic
  is remembered as the mode (each case number still deals its own script); a custom or
  loaded script is kept whole, and falls back to Default if it no longer reads.
  `tools/test_new_case_memory.gd`.

## Moved Nov 8, 2026 (Michael's review)

### Settled

Michael: NPCs carrying agreement through to their votes, and evil's voting strategy, are in a
good place after the late-game urgency and execution-priority terms, the M2d resistance lines
and the M4 sweeps. Moved off the list as they stood.

- **Agreement has to reach the vote.** (54875) Six or seven good NPCs said "That makes
  sense to me: Constance is evil" at three meetings and voted no. Late-game urgency and
  the execution-priority vote term are now built; still open:
  - **Acceptance doesn't hold.** The voiced stance now follows the belief change, but an
    accepted "X is evil" still fades into the general suspicion score. It should set a
    floor (or a vote term) while its support stands.
  - **"I'm more suspicious of Edda" is relative** (top suspect more than 0.05 above), so
    it's said by people who won't vote for Edda either. Say it only when the preference
    would change a vote.

  [decided; amounts open]

- **Evil's cover priorities are backward.** (54875) Arguing against a case on a teammate
  breaks cover, while a vote that isn't close keeps it. Words don't hang anyone, so cover
  is cheap to keep there; votes are what matter. Scale argument stakes by how pivotal the
  listener's agreement is, or keep the stance consistent with the vote that follows. When
  an evil listener is named in the same reading as the accused, its rejection should use
  the implicated-listener voice ("it's about me too, and I know I'm good"). (user,
  Oct 23) [decided]

- **Evil vote stakes beyond the Demon.** Evil already avoids nominating or voting for its
  Demon, and the Scion-aware rules cover a live Scion. Future tactical bussing (including
  deliberate Scion succession) needs remaining-voter estimates and a team-benefit policy;
  keep ordinary minion bussing meanwhile. (25923) [open]

### Dropped

- **The off-script tell** (from "Scripts, follow-ups"): "NPC reasoning and the solver
  should treat a claim to an off-script role as a lie; the solver's role options still
  cover the whole roster." Michael: an off-script claim should simply never happen, and he
  hasn't seen one. Dropped rather than built.

## Moved Nov 4, 2026 (documentation audit, Claude-Tally)

Checked against `main` at `e54c2fd`. Original wording kept; each entry ends with a closing note.

### Built

- **From playtest 54875: case-workshop links that were missing or misread.** [decided]

  - **A reading against an alibi is filed as "Contradicted home alibi"** with the
    reading as the trusted observation, so its only explanation is "the alibi is false".
    A gift reading is a claim and should be the doubtable side, or the card should offer
    both explanations ("Dorian's alibi is false" / "Constance's report is false"). My own
    vigil really is an observation; Constance's Night Watch report isn't.

  - **One person's two accounts of the same night** (Constance told me "I saw Isolde",
    then told the town "I saw Jory" for night 1) should be linkable as a conflict.

  - **"Killed by the demon, so good" should give credence to the victim's alibi** as
    grounds for challenging a reading ("it's likelier Constance is lying than that
    Dorian has a secret night walk"): modest weight, not zero, and never proof. (Dorian
    really was the Sleepwalker here, so the doubt was right by luck.)

  - **Surveyor answers** should let the player pick the evil blocks and a suspect on each
    (it can't express "the Square via Constance, Chapel Hill via Edda"). A block whose
    residents are all demon victims drops out of the count: with the Market clean, Jory's
    "2 blocks" plus Constance and Edda cleared the Docks, which the evaluator did work out
    (Hollis and Lian −0.446) but couldn't say.

  - **A claimed day gift but seen out at night** (Greta claimed Dowser after Isolde saw
    her on the Docks) is a reasonable suspicion pattern.

  > **Decided (user, Oct 26); Claude batch:** a gift reading against an alibi offers both explanations
  > (alibi false / report false; your own vigil stays an observation); one person's two accounts of the
  > same night link as a conflict; "claimed a day gift, seen out at night" becomes a recognised pattern.
  > "Killed by the Demon, so credit the victim's alibi" needs a weight: left for the balance pass.
  > Surveyor answers (blocks and residents) are already built (Workshop overhaul, Oct 25).

  > **Built (Claude, branch `claude/batch-oct26`, Oct 26):** 'Doubt the report instead' on an alibi-vs-report
  > contradiction (`CanvasModel.doubt_report`); someone's own walking report against their own home alibi
  > links as a contradiction (`CaseGraph.valid_dispute`; the model reads it honestly: a hidden good Night
  > Watch lies about being home too). 'Claimed a day gift, seen out at night' was already weighed by the
  > movement model in live games.

  > **Closed Nov 4 (audit):** Built Oct 26 (Claude batch): both explanations on an alibi-vs-report clash, one person's two accounts linked, 'claimed a day gift, seen out at night' weighed by the movement model; Surveyor answers built Oct 25. The victim-alibi weight stays in BACKLOG (Cases and the Workshop) as a [watch].

- **From playtest 54875: case-workshop feedback.** [decided]

  > **Session 2026-10-25 (B036): model/warning wording fixed; partial closure proposed.** Shared,
  > unsupported, and explicitly selected existing-rule modes are distinguished. Unsupported-card
  > help no longer advertises ordinary fallback presentation or hard-codes obsolete capability
  > lists. The live support result still decides behavior. Assumption-origin and collateral
  > explanations remain separate work; no evaluator, ownership, or submission rules changed.

  > Focused UI checks: 2/2. Full runner: 73/75; only the two permitted failures.

  - When adding a card lowers agreement, say why ("this also places Isolde on the kill
    block; nothing explains her being there") and what kind of card would help. Adding
    my second vigil dropped the case from 0.68 to 0.57 until Isolde's Lamplighter claim
    sealed it (1.000): correct reasoning, but a player would delete the card.
  - Assumptions are hypotheses, not evidence ("Isolde assumed good" did nothing; her
    claim card did). Say so when an assumption isn't doing any work.
  - A rejected case's supports still push their own way (rejecting my mis-specified case
    raised Isolde +0.379, the person evil was framing). Warn before presenting: "if
    presented, this mostly raises suspicion of Isolde".
  - Collateral from a sighting card lands on everyone it places (my vigil card raised
    Isolde too). Consider letting the player say what a card is offered for ("about
    Constance's alibi").
  - "Answer validity: the selected explanation does not fit" was the real diagnosis but
    sat mid-text; make it the headline and highlight the card.
  - "Assume Edda: evil" appeared on the premise without the player adding it. Show where
    each assumption came from (the board, a derived inference, the private guess).

  > **Decided (user, Oct 26); Claude batch:** all six bullets, presentation only. Deferred: saying what a card is
  > offered for (it changes how evidence counts).

  > **Built (Claude, branch `claude/batch-oct26`, Oct 26):** clash headline and red-outlined clashing cards,
  > collateral ("mostly raises suspicion of X"), the weakening card named with who it brings in, idle
  > assumptions, and assumption origins (`WorkshopCanvas.feedback`, `LiveCaseWorkshop._explain_change`,
  > `_idle_assumptions`).

  > **Closed Nov 4 (audit):** Built Oct 26 (Claude batch). 'Say what a card is offered for' stays in BACKLOG.

- **From playtest 54875: Insight and Confidence barely shaped reactions.** Every good
  listener's agreement was 0.92–1.0. [open]

  - The canvas case had no root template, so it took the generic-support route, which
    ignores Insight. Insight only discounts speech and circumstantial supports, and the
    case was built from the player's own sightings: concrete, from source "player",
    which `_cred` credits at 1.0 regardless of trust.
  - Insight plays no part where it should differ: defences (weighted by trust in the
    defender), crowd accusations (trust in the accuser) and pleas like "it's a lie".
  - Confidence doesn't set how far an argument moves them, though DESIGN says it should.
  - Directions: Insight discounts speech-only moves; sharp listeners weigh the rival
    explanations, dull ones take the headline; Confidence sets the step size; the
    player's sightings are the player's word to the listener and scale with trust
    (DESIGN's corroboration rule, 0.5 + trust).

  > **Closed Nov 4 (audit):** Built: Insight now sets each listener's attention (bounded reasoning) and how far a dull listener takes a strong headline at its word; Confidence resists only moves against the listener's lean (social pass phase 2); evidence from the player scales with source trust.

- **From playtest 54875: a hidden walker caught out should explain.** Isolde (Lamplighter,
  low Composure) was seen on the kill block on two kill nights, pressed with my sighting,
  and still stonewalled until I guessed "are you the Lamplighter?". Once a walker has been
  caught on a kill block, the reveal cost should collapse: they have nothing left to hide
  and everything to explain. The defence moves do this at the meeting; a private press
  with a sighting card should trigger it too. Ties to Rebuttals and excuses. [decided]

  > Private side covered by the batch-3 pressing item in section 1 ("A press with a sighting…").

  > **Closed Nov 4 (audit):** Built: a press with a sighting triggers the reveal privately (batch 3), and the defence's walking-gift reveal does it at the meeting.

- **"I've been known to sleepwalk."** (user + Claude, Oct 26) An excuse for being seen out at
  night, open to both the real Sleepwalker and evil bluffers. Cheap for the shared model: worlds already
  enumerate the modifier and its holder, so the claim is a mask over existing worlds (true if they're the
  Sleepwalker, or evil). Rules: a real Sleepwalker uses it only under pressure (it gives the secret type
  away); an evil bluffer only when its bluff doesn't already explain being out; two claimants prove a
  liar (one secret per case). Needs a shared-model adapter, so Claude builds it. [decided; Claude]
  - **Lovers as an excuse** ("I was with X"): evil pairing two of its own is a two-for-one; pairing
    with a good person only works if real Lovers sometimes leave each other out to dry. Parked. [open]

  > **Decided (user, Oct 26); Claude batch:** build after Codex batch 3 (it overlaps last words and pressing).

  > **Built (Claude, Oct 26):** `Mind.sleepwalk_excuse` (pressed with a sighting, or a nomination defence); shared model: role check plus the claimants' holder bits in `RoleConstraints.coarse_mask`. Lovers (below) stays open.

  > **Closed Nov 4 (audit):** Built Oct 26 (`Mind.sleepwalk_excuse`). Lovers as an excuse stays in BACKLOG as its own item.

- **Nisha's reticence.** 25923 used Gossip 0.11, Privacy 0.60, Trust 0.38. The shared
  gossip rule returns zero below Gossip 0.20 unless pressure reaches 0.50; her pressure
  stayed around 0–0.21. This explains repeated refusals without an evil-only penalty.
  Consider a softer minimum-information policy separately from the bug fixes. [watch]
  54875: Hollis (Gossip 0.01) answered "It's not my place to say" about Constance right
  after agreeing with the case against her in public, and Lian (0.18) the same. A stance
  already given in public should be exempt from the gate. [decided for that exemption]

  > **Closed Nov 4 (audit):** Built: there's no hard Gossip cutoff on a direct opinion question any more; even discreet townsfolk give an opinion when asked.

- **From playtest 61251** (an evil team the player had identified won anyway). [decided]

  - **A proven lie should hurt an info claimant's credibility hard.** Constance (the
    Breathstealer bluffing Seer) was caught in an off-route lie on day 2, and listeners
    still credited her at about 90% (from 94%). Her fake "yes" readings then hanged Lian
    (+3.1 suspicion across the town) and Edda (+2.6), and a fake "no" cleared the demon.
    A proven whereabouts lie by a public info claimant should cut their readings to
    around 50% credibility. This turns "lie severity" around: the lie itself was minor,
    but it says the claimant's readings can't be trusted.

  - **A Seer's record.** Each "yes" pair that's hanged and shown good (by the
    Gravedigger, the Martyr, or a public clear) should discount that Seer's later
    readings, not just add red-herring talk. In 61251, Lian was shown to be the Warden,
    but only the Gravedigger updated (−0.4), and he was killed that night.

  - **Repeated trace matches add up.** Three kill nights in a row had a trace on the
    Docks with Greta there each time. Each was judged alone ("more likely someone else
    on the Docks"), at about 0.3 agreement. The same suspect matching across several
    nights should compound. This is a natural first test case for the theory and fit
    checks (section 4), and the same shape as the Breathstealer-by-presence pattern.

  - **The player's voice in votes is small at ordinary trust.** At trust 0.3–0.5, "the
    player accuses" added only 0.05–0.14 to votes, while non-template cases got 0.19
    agreement. This is the execution-priority idea (section 4) applied to the player's
    own nominations.

  - **Not the cause:** a failed nomination costs trust only with the nominee (−0.15).
    There's no town-wide penalty, so the early lark nomination of Bart didn't cascade.
    Worth confirming in a conservative playthrough.

  > **Closed Nov 4 (audit):** Built: caught lies feed source doubt for that source's readings (`workshop/source_doubt.gd`); a Seer's 'yes' pairs shown good weigh against the Seer in the joint possible-worlds model; repeated trace matches compound (evidence rework, Oct 30); the player's nominations now rest on a case (M2a) and votes carry the execution-priority term.

- **Medium relay credibility at both sources.** Audit/fix relayed readings so full
  credence requires trusting both the Medium and the dead source. Current
  `Mind.apply_info` stores the Medium as the ledger reliability source; the Medium
  branch expands the dead reader's effects at 60% but does not retain a separate
  live reliability dependency on that reader. Cover relayed readings, sightings and
  opinions, both sources' sincerity, and each relevant reading's own night-specific
  doubt without double-discounting. Keep relationship hearing weight distinct from
  source honesty; never consult hidden actual poison/alignment for acceptance.
  (Oct 21 code audit) [decided; exact combination open]

  > **Closed Nov 4 (audit):** Built: a relayed reading's reliability depends on doubt about both the Medium and the dead source (`SharedLedger`).

- **Confidence should protect convictions, not create general resistance.** A
  confident NPC without an established view should consider fresh evidence at normal
  strength. Scale resistance with the strength of the belief being challenged; low
  suspicion alone does not establish belief in innocence. Include evidence-based
  convictions, relationships and firsthand knowledge without giving NPCs hidden truth.
  Audit direct adjustment, ledger recomputation, trust-based reconsideration,
  own-reading/conflict agreement, and role-specific effects/flags (including Medium
  relays and own versus heard readings), so a global fix does not leave inconsistent
  role paths. Reinforcing evidence should not receive a blanket Confidence penalty.
  Direction [decided]; conviction representation and curve [open].

  > **Closed Nov 4 (audit):** Built Oct 30 (social pass phase 2): Confidence resists only moves against the listener's lean, frozen per day.

- **Bot builds Case Workshop cases.** (user + Claude, Oct 25; deferred) The bot ranks
  suspects with a hand-built heuristic (`autoplay.gd::_scores`, including the legacy
  night-sighting scale) and builds cases only from two-card template matches
  (`_find_or_file_deduction`). Proposal: rank suspects by a neutral test juror's
  posterior over the player's board; build a workshop case against the top suspect
  greedily (add a supported card when it raises the test juror's strength, try the
  card answers, cap about 8 cards, once a day); use the juror for nominations, votes
  and defences. Expect a much stronger bot (near-ideal reader) and slower bot games
  (about 10-30 test-juror evaluations a day); re-baseline old vs new bot on the same
  seeds. Then the `link` / `conclude` text commands can be retired with the templates.
  [done]

  > **Done (Claude, Nov 3, legacy purge Phase 4c):** `tools/analyst.gd`. The juror reads
  > the player's board through the shared model, the bot builds greedy Workshop cases
  > (conclusion "evil" only), and `--insight` degrades it. `link` / `conclude` / `deduce`
  > and the templates are deleted. Old vs new baselines are in `docs/handoff_log.md`, Nov 3.

  > **Closed Nov 4 (audit):** Done Nov 3 (analyst bot).

- **Fading into the crowd.** NPCs weigh how much talking is already going on before
  speaking or disclosing. When the town is already moving in a direction, a private
  character may just bide their time and listen. (Oct 19) [decided]

  > **Closed Nov 4 (audit):** Built Nov 4 (meeting plan M2a): private people fade once claims pile up.

- **Reactive meetings: speak up when the last statement concerns you.** (user, Oct 24)
  After each meeting statement, every listener runs cheap yes/no checks: does it name
  me, or name a person or role that's part of my private information (my own gift,
  someone I have a reading about, a claim of my role)? If so, add a situational bonus to
  the usual disclosure decision, so they may respond on the spot: confirm, contradict,
  claim, or defend. Uses the existing disclosure checks (privacy, trust, pressure),
  not a new evaluation, so it's cheap and makes the meeting feel like a conversation.
  Pairs with pacing refreshes behind dialogue. [decided: add; bonus size open]

  > **Closed Nov 4 (audit):** Built Nov 4 (meeting plan M2a): reactive testimony moves a rival claimant, a person named, or the holder of a clearing reading up the queue, once each per meeting.

- **Seen at night away from the murder.** (user, Oct 24) Being seen on a block the
  killer couldn't have used is evidence against being the Demon that night. The two
  models disagree today. Legacy `Mind.night_sighting_scale` only ever *raises* suspicion
  (×0.12 of a near-death sighting, less for claimed walkers), so it's never
  exculpatory. The shared movement model gives the Demon only the route to the victim's
  home on a kill night, so an off-route sighting makes the Demon nearly impossible for
  that person: probably too strong (the Demon could walk elsewhere first), and the
  player can't argue it on the case board or hear NPCs say it. Wanted: a softer Demon
  profile (some chance of a detour), and the "seen elsewhere, so not the killer"
  relationship visible in previews and replies. A Minion stays possible. [decided:
  add; strength open]

  > **Closed Nov 4 (audit):** Built: the movement model gives the Demon a 5% detour, and previews and replies name 'seen elsewhere'. Live Demon movement still never detours: see the 78148/77388 detour item.

- **Corroborated walking-gift claims.** (user, Oct 24) In a playtest, Odette claimed
  Lamplighter and was seen on several different blocks across the town, which lent her
  claim credence. In the shared movement model a claimed Lamplighter's path covers every
  block, so several scattered sightings fit her claim better than a Minion's single
  errand: the support exists numerically but is invisible. Make it visible ("seen all
  over town, as a Lamplighter would be") in previews and replies, and decide whether it
  should also count as support for the claim in the vibes stage (see "Supporting evidence
  in a case" below). [decided: surface it; weight open]

  > **Closed Nov 4 (audit):** Built: scattered sightings support a walking-gift claim and replies name it ('Scattered sightings').

- **Votes and nominations ignore rank (Q3 pass).** (user question, Oct 24) Code check:
  a good vote is an absolute bar (`Mind._vote_impl`: suspicion of the nominee + crowd
  pressure + small terms ≥ about 0.43). The nomination walks `ranked_suspects` in order
  and nominates the first not-yet-nominated person over its own absolute threshold, so a
  second or third choice can be nominated if the first is taken. The only relative term
  is `prefers_block` (−0.4 when the person already on the block is suspected at least as
  much). Nothing lets an NPC say "not my first choice, but among my top suspects, so I'll
  back the town's pick": an NPC with diffuse suspicion (0.3 on three people) can't vote for
  any of them. Candidate: a rank-aware term for a nominee in the voter's top 3 at a
  reasonable share of their top suspicion, through the shared execution-priority input
  (wired at zero weight). Measure first: `autoplay.gd`'s AGREEMENT table (top-3 overlap,
  peers' suspicion of each NPC's top suspect), after the impossible-refresh fix, since
  that bug currently zeroes many voters. [decided: measure; design open]

  > **Closed Nov 4 (audit):** Built: the shared execution-priority term (weight 0.22) is centred on the listener's mean posterior with a bonus for their top two suspects.

- **Cases instead of proofs: the player argues a theory** (Oct 19–20 discussion; next up
  after the usage reset, ahead of meeting-flow step 5). [decided, design first]

  - **The problem:** deductions are "these cards prove this", gated by templates. Most
    Clocktower reasoning is cumulative and probabilistic, so a strong case like "Seer
    pair + near a murder + caught in a lie" gets filed as a weak "your inference". The
    space of evidence interactions is too large for templates, and some that fit are
    unintuitive to build.

  - **The direction:** the player proposes a theory, which can be partial:

    - the demon candidate and the suspected evil;
    - optional assumptions ("Edda is the red herring", "Constance's reading was
      poisoned").

    The game scores each card on how well it fits that theory: supports, contradicts,
    or doesn't bear. This answers the question the evidence poses (the Surveyor's "3":
    mark who the evil are, and see if the count fits).
  - **One fit check per evidence type** instead of templates for pairs:

    - Surveyor: N blocks with an evil resident;
    - Seer yes: the demon, the red herring or a Marked person is in the pair;
    - Dowser and Hearthwitch: N evil among a group;
    - Archivist: one of two is that minion;
    - Gravedigger: the hanged person was that role;
    - sightings near deaths: soft fits.

    Partial theories need "fits / could fit / contradicts" (is the count still
    reachable?). Demon victims count as good by default, so a Surveyor check includes
    the dead without extra steps.
  - **Against flooding the zone:** score fit weighted by how surprising it is.
    Irrelevant cards add nothing, loose fits little (a Surveyor count fits many
    theories), tight fits a lot (a Seer yes on the pair), contradictions cost.
    Same-source cards count once. Every assumption weakens the case by the listener's
    doubt in it.

  - **NPCs judge the player's theory; they don't search for theories.** Each listener
    checks it against what they know, at their own credibility weights, and answers two
    questions: does it make it more likely (belief), and is it enough to act on
    (execution priority: urgency, trust in the player, counterevidence)? An accepted
    assumption can become a working belief that later arguments build on, and it's undone
    if it collapses. That keeps the player as the detective and NPCs persuadable and
    plausibly wrong (accidental misdirection and deliberate manipulation, such as
    getting someone hanged for a Gravedigger read, both still work).

  - **Keep:** templates, now as bonuses for rigorous links rather than gates; the evidence
    ledger; cards; provenance; the shadow self. The per-card weighing that private cases
    already use is the starting point for scoring.

  - **Bonuses:** a supports/contradicts view of the board is a strong player tool on its
    own. The private-theory panel (demon and minion guesses) is the natural entry point.
    The bot can use the same checks.

  - **Where it plugs in:** the player's turn in the meeting flow becomes "make a case".

  - **Considered and not chosen:** Astra's full competing-hypotheses rework (every NPC
    tracking demon, minion, red herring and Marked beliefs for everyone). It's sound,
    but it makes NPCs better reasoners, which is the wrong direction, and it's a large
    open-ended core rewrite. Revisit only if playtests keep pointing at "one suspicion
    score" problems, and then as a log-only prototype first.

  - **Related cheap idea, can come first:** an execution-priority term in nominations and
    votes. A credible lead (a Seer yes, a trusted player's case) makes a target
    actionable without inflating belief, scaled by urgency.

  > **Closed Nov 4 (audit):** Built Oct 23–25 (Case Workshop and the possible-worlds judge); templates removed Nov 3. The execution-priority idea is built too.

- **Night movement and trace model.** One package of related items:

  - the deferred night-proximity rule for sightings (route from home to the death
    block);
  - the proposed route limit (home → at most one detour → victim);
  - traces based on where the killer *started* rather than their evening block (this
    fixes the evening-shift demon problem);
  With every block joined, a walker is seen only at home (leaving) or at their
  destination, so "passing vs stopping" mostly collapses into "seen on their own block
  (they went out)" vs "seen elsewhere (where they went)"; homes are what tells the two
  apart.
  When this is settled, check whether the home cards and haunt cards still earn their
  place (with every block joined, a route is just home → destination and homes may say
  little a template needs); remove them if not. The
  evidence-chain item, and the watchtower idea in role_exploration.md, depend on this
  package. (DESIGN) [open]

  > **Closed Nov 4 (audit):** Built Oct 30 (evidence rework): multi-category traces at 3:1 replace the evening-block trace (fixing evening shifts), hidden profile receipts replace the home and haunt cards, and a passer's second trace is scored jointly. Passing through vs stopping stays in BACKLOG.

- **The Lamplighter contaminates vigils and traces.** It walks every block, so it shows
  up on every vigil of a kill block and is the usual second walker that makes a scene
  trace misleading (54875: Jory's trace pointed at the Square because Isolde passed; the
  demon had spent the evening on the Docks). Fine when the Lamplighter can prove itself;
  hard on a hidden one. [watch]

  > **Closed Nov 4 (audit):** Addressed: destination-only vigils (PR #29) and joint two-trace scoring (evidence rework).

- **Supporting evidence in a case: logical where possible, vibes where not.** After the
  legacy migration. Example: an accusation that cites the accused's voting history ("she
  voted to hang people you think are good"). (user, Oct 24) [decided: the split;
  details open]

  - **Observable actions go in the evaluator as soft evidence:** votes, nominations,
    who defended whom, tie-breaks. "Voted to execute someone who is good in this world"
    needs only each world's evil mask, so it adds no hidden dimension (cheap; see
    Architecture rules in docs/LEGACY_MIGRATION.md). Each action is a likelihood factor:
    the rate at which evil and good players take it against good targets, measured
    from bot runs, not hand-set. The interaction the user wants ("if the case raises my
    suspicion, her votes against people I trust count more") then follows from the
    joint evaluation: no ordering, no feedback loop, no double counting. This is a
    new decision: Q1 put accusations (speech) outside evidence; votes are actions.

  - **Listener impressions go in a second stage gated on the first:** demeanour,
    nervousness under pressure, "oddly quiet", trust in the presenter. Stage 1 (the
    logical case) runs and is applied. Stage 2 then scores these cards from a snapshot
    of the listener's updated beliefs, scaled by how far stage 1 moved them, so vibes
    can't carry a case alone. Guardrails:

    - read stage 1 once and never iterate;
    - judge the cards by beliefs about *other* people (the targets), never the accused's
      own raised suspicion;
    - keep stage 2 a separate, retractable contribution (like the ownership layer
      today), so the next belief refresh doesn't treat it as a prior and count it
      twice.

    Accept that stage 2 depends on order: the same cards split across two cases can
    total differently from one case.
  - **Existing hook:** `_consequences_eval` already has a circumstantial route
    (`_pattern`), but it takes the larger of the logical and circumstantial signals.
    The gated stage-2 term should add to the logical one instead.

  - Open: which actions qualify, the measured rates, stage-2 weights (ties into the
    deferred Q6 Insight/Confidence pass), and the NPC lines ("your case convinced me,
    and now her votes look worse").

  > **Closed Nov 4 (audit):** Stage 2 (the circumstantial hub) built Oct 30. Stage 1B (observable actions as evidence) stays in BACKLOG.

### Absorbed by docs/meeting_flow_plan.md

- **Vote resistance feedback.** Distinguish disbelief from execution priority and
  distrust of the player. In 25923 the -0.4 preference for Lian already on the block
  stopped several good NPCs voting for Nisha despite substantial suspicion. Revisit
  with meeting/vote talk; do not turn every plausible alternative into inaction. [open]
  54875 is the clearest case yet; see "agreement has to reach the vote" above.

  > **Closed Nov 4 (audit):** Now meeting plan M2d (resistance lines).

- **NPCs push back on nominations their own information contradicts** (a player-led
  nomination of the true Seer passed 7/8). (DESIGN playtests) [open]

  > **Closed Nov 4 (audit):** Now meeting plan step 4 (supporters, M2c).

- **Rebuttals and excuses.** Someone accused explains with their gift ("I was out
  because I'm the Lamplighter"; own-lie admissions are built), which buys some grace with listeners; evil without a
  fitting bluff can claim a fake secret. Biggest open hole: hidden night walkers frame
  themselves (Isolde 55774, Constance 96773; Lamplighter/Veteran/Sleepwalker/Warden hang rates). (DESIGN)
  Now part of the meeting-flow plan (docs/meeting_flow_plan.md, step 2). [decided]

  > **Closed Nov 4 (audit):** Now meeting plan steps 2–4.

- **Meeting and vote talk** (returns with the rebuttal work). Votes are silent for now;
  PR #3's vote explanations were removed. When vote talk comes back: evil voters must
  draw from the same spread of reasons as good ones (in PR #3 they all said "the case is
  strong enough"), and only lines that tell you something should be spoken (a reason
  that differs from the crowd, a vote against a stated stance, a swing vote). [decided]

  > **Closed Nov 4 (audit):** Now meeting plan M2d.

- **Outing yourself to defend someone.** The flip side of the accusation tiers: when an
  NPC holds information that could clear someone on the block (a Seer "no", a Night
  Watch who saw them stay in), when are they willing to come out to defend them? The
  same weighing as accusing (how strong the clearing is, what the reveal costs, how
  close the vote is). (Oct 19) [decided]

  > **Closed Nov 4 (audit):** Now meeting plan step 4 (M2c).

- **More talk in town, especially in bigger towns.** 96773 (10 townsfolk, 4 days): 7
  conversations, 7 shares; three conversations passed nothing on, and one pair swapped
  the same sighting back and forth. Scale conversations with population, let each pass
  on the one or two most newsworthy things the other hasn't heard, never echo back what
  you were just told. Check with bot runs. [decided]

  > **Closed Nov 4 (audit):** Partly built in meeting plan M1 (peer role gossip, no A→B→A echo); the plan absorbs the rest.

### Superseded by the shared possible-worlds model (templates deleted Nov 3)

- **One evaluation path for generic and structured cases.** In 25923, vigil sighting
  #86 + death #87 (Nisha at Merrin's murder block that night) had no template, while
  the generic support sum capped at 1.0 agreement. `trace_match` is specifically an
  evening trace + evening presence, and faces competing explanations. Add the missing
  night-sighting + murder relationship (the death assertion also needs its location)
  with the broader fit-check work, so recognizing a case cannot make it weaker. [decided]

  > **Closed Nov 4 (audit):** There is one path now: the Workshop and CaseEval.

- **Independent support versus repetition.** The ledger currently takes the strongest
  justification for a conclusion. Preserve duplicate-evidence suppression, but let
  separate nights and independent sources build a cumulative case. Tie this to the
  repeated-trace item below and the belief/action split, rather than raising every
  suspicion increment. (61251) [decided] 54875: repeated presentations of a growing case
  scored lower each time; see the novelty bug in section 1.

  > **Closed Nov 4 (audit):** The joint evaluation counts separate nights and sources once each; the legacy 'strongest justification' ledger is gone.

- **Template generalization** (now part of "Cases instead of proofs" in section 4: one fit check per evidence type;
  originally: one translation table per role, so pair elimination
  etc. work for any gift that makes the same kind of statement). (DESIGN, deferred to
  roster expansion) [decided]

  > **Closed Nov 4 (audit):** Templates are gone; each evidence type has its own fit check in the shared model.

- **Track incrimination versus a suspected misread explanation?** Evaluate a separate
  representation for "a Seer yes implicates this person, but I favor red herring or
  Marked" rather than collapsing everything into net suspicion. It may be competing
  hypotheses rather than another additive suspicion score. Explain apparent
  incrimination, likely cause, and remaining uncertainty; reweight consistently when
  either hypothesis loses support and avoid double-counting. Use accepted evidence,
  never the actual hidden modifier. [open]

  > **Closed Nov 4 (audit):** Red herring and Marked are hypotheses in the enumerated worlds, so incrimination and misread are weighed jointly.

- **Accumulate discrete independent instances.** Multiple caught lies, trace matches,
  and independent nights should strengthen a case with diminishing returns. Preserve
  event/night/card identities and source provenance; distinguish independent facts
  from several retellings of one origin. Audit conclusion IDs, strongest-justification
  selection, and justification keys based on source/night/kind. In particular, the
  reproduced generic two-card case can beat its better-supported template because
  they use different agreement routes; align those semantics with the section-4
  cases/evidence-fit work. [decided; aggregation design open]

  > **Closed Nov 4 (audit):** Joint evaluation over the receipts; the generic-vs-template mismatch is gone with the templates.

- **Pattern-based cases.** Alongside existing deductions, build a case from many
  cards, without the three-card limit: repeated encounters, conflicting stories, or
  other patterns. Offer small observation cards automatically ("Bart was near a
  silencing"), then let the player name a suspect and a role or explanation. Show
  support, counterevidence, gaps, and other people who fit. Unknown whereabouts are
  not an alibi; retellings and observation cards don't count the same evidence again.
  NPCs weigh what was actually presented plus what they know, considering sources
  and alternatives, and explain their response. Reassess when evidence becomes
  doubtful. Use plain-language strength, not exact odds. Prototype one pattern first,
  initially reporting assessments without changing votes. Breathstealer contact is
  one example, not the scope; use actual possible action times (currently any daytime
  phase, with silence starting at the meeting). [decided: prototype; broader design
  open; discussed 2026-10-19]

  > **Closed Nov 4 (audit):** Workshop cases take any number of cards, and the circumstantial hub covers soft patterns.

- **Same person in repeated Seer yeses, later proven good** → that person is the
  red herring; drop them from the Seer's later readings. (55774: Jory)

  > **Closed Nov 4 (audit):** The joint model marginalizes the red herring, so a proven-good repeat yes already points at it.

- **Evil reading on a proven-good person** (Dowser count, Archivist pair) → Marked.

  > **Closed Nov 4 (audit):** The joint model weighs Marked against the reading.

- **Role confirmations:** a Clerk or Gravedigger confirming someone's gift → that claim
  is backed (claim_backed covers the Clerk; the Gravedigger on a living rival claim
  does not).

  > **Closed Nov 4 (audit):** Clerk readings and Gravedigger results bind role claims in the joint model.

- **NPC at evening location vs. murder evidence trace originating from a different location.**

  > **Closed Nov 4 (audit):** Traces no longer point at the killer's evening block.

- **Evening sightings and conversations vs the scene trace** (54875). Seeing someone at
  the tavern in the evening, or two people talking there, should be a location sighting
  that links to "the killer spent the evening on the Square". Conversation cards don't
  count as location sightings today, so the best evening alibis on the board can't touch
  the trace (tried: "Odette and Constance talking at the tavern" with the Square trace at
  Hollis's death scene).

  > **Implemented in Codex batch 2 (Oct 25):** fix the native dedup found below: `Argue.check`'s
  > template-plus-cards key omits the subject, so a trace match against two people in one
  > conversation offers only one. Include the subject in the key; test two participants on one card.

  > **Batch 2 verification:** the native key now includes the subject. One conversation
  > combined with one trace offers both participants, while duplicate matches for the same
  > person still collapse. Focused checks cover both input orders and a repeated receipt.
  > The wider trace-linking/preview item remains open; no evidence weights changed.

  > **Closed Nov 4 (audit):** Traces no longer point at the killer's evening block.

### From BACKLOG_POLISH.md

- **Dialogue voices for the rest of the cast.** The composer is merged (Agnes,
  Bartholomew, Constance × five situations; dialogue lab at `ui/dialogue_lab.tscn`).
  Everyone else uses the plain lines until they get a voice. [decided, later] 54875: on
  day 1 Dorian and Odette gave word-for-word identical gift refusals and night alibis
  ("Whether I have a gift is my own business"; "At home all night, same as any honest
  soul"), which makes the town read as one person.

  > **Closed Nov 4 (audit):** Done: all fifteen characters have voice packs (dialogue batches 2–7, no `[PH]` left).

- **Nominations make a case.** The nominator cites several cards, even weak ones.
  Mostly flavour; it only moves NPCs if it brings new information. [decided]

  > **Closed Nov 4 (audit):** The nominator's case is built (`MindMeeting.nomination_case`, on the shared model's reasons); further trial work is tracked in docs/meeting_flow_plan.md.

## Built Oct 26, 2026 (Codex batch 3 and Claude batch)

Built on `codex/backlog-batch-3` (Codex), `claude/batch-oct26` and `claude/sleepwalk-ward` (Claude), all merged
into main on Oct 26 after review. Full suite at merge: 82/82 suites, plus test_trace. Partly-built entries stay in
BACKLOG.md with notes (meeting speed, Workshop links/feedback, the sleepwalk excuse with its open Lovers part,
the totem balance, the evil-walker side of owned lies).

<!-- was in UI -->
- **Headline notices.** (user, Oct 26) Milestones that get lost in the text window, shown as a
  short headline over the game, one at a time from a queue. Text only for now (flair is in
  BACKLOG_POLISH.md). [decided]

  > **Decided (user, Oct 26); Codex batch 3:** the game emits a `headline` event next to the usual
  > log line; a mouse-transparent overlay plays a queue, one at a time; a click skips; with more than
  > two waiting, durations shorten; never blocks input. Styles (size, colour, duration per kind) in one
  > table that `user://settings.cfg` can override (no settings screen yet). Notices:
  > - dawn ("Day 4 Dawns", big, ~2.5 s, gold); nightfall (big, blue); other phase changes (small, ~1.2 s);
  > - each death at dawn: "<name>, who claimed to be the <gift>, died in the night" (public claim) or
  >   "who told you they were the <gift>" (private), or the name only; subtitle "A Demon hides among
  >   N remaining townsfolk" (red); "No one died in the night" on a quiet night;
  > - nominations and "now on the block" (amber); executions (crimson); the Martyr dying in someone's
  >   place; a curse taking hold (purple); a totem burned (green); your ward holding; the case ending.

  > **Implemented (Codex batch 3):** Game events feed a mouse-transparent queue; click-through skip, queue catch-up, claim-safe text, and settings overrides are covered by focused checks. Presentation defaults were approved in chat. Original log rendering and RNG stay unchanged; baseline and headline-only replay measurements are retained in logs/batch3.

<!-- was in Deduction types and templates -->
- **Starting secret-count card.** Generate a public setup card stating how many secrets
  are in town. Decide whether the count means modifier types, holders (Lovers count
  twice), or includes ordinary personal secrets; do not expose assignments. (61251/25923)
  [decided: card; count definition open]

  > **Decided (user, Oct 26); Codex batch 3:** don't reveal the nature of the secrets. Add one line at the bottom of the
  > script (the roles window, `ui/main.gd::_open_roles`, which already gives the minion count and "one
  > in play" for secrets), counting secrets, not people (Lovers are one secret, two people):
  > "Good: 5 gifted townsfolk / 1 secret · Evil: 1 minion / 1 demon" (7 townsfolk) and
  > "Good: 7 gifted townsfolk / 1 secret · Evil: 2 minions / 1 demon" (10). Counts come from the setup
  > rules, not the assignments. No board card, nothing for the shared model.

  > **Implemented (Codex batch 3):** The roles window ends with the specified good/secret/minion/demon counts from C.SETUPS. Lovers count as one secret; no assignments, board cards or shared-model data are used. Focused checks cover both town sizes and unchanged cards/RNG.

<!-- was in UI -->
- **Limited-use tool warnings.** Clearly warn before spending Ward and other
  limited-use abilities; show remaining uses and that spending one is irreversible.
  Current help and some labels already say "once per case", but the generic
  "Ward someone..." and promise paths do not consistently communicate the limit
  before selection/use. Cover direct targeting and promises; distinguish promising
  a tool from actually consuming it. (Oct 21) [decided; warning presentation open]

  > **Decided (user, Oct 26); Codex batch 3:** every Ward button shows what's left ("1 left, once per case"). Warding someone
  > directly from the UI asks for confirmation ("This spends your only ward. Ward X?"); the typed command
  > goes straight through. Promise text says a promise doesn't spend the ward; keeping it does.

  > **Implemented (Codex batch 3):** Every Ward UI path shows remaining uses, direct UI targeting asks the specified confirmation, and typed commands stay immediate. Promise wording distinguishes offering from spending. Focused checks cover labels, cancel, promises and typed consumption.

<!-- was in UI -->
- **Hide Unselected.** Add a case-board toggle to hide rows not explicitly selected
  by the active person/place filters. Keep this distinct from hiding evidence cards,
  showing hidden cards, and the currently focused card/profile; define the
  no-selection behavior and retain pinned-card/filter consistency.
  (Oct 21) [decided; edge cases open]

  > **Decided (user, Oct 26); Codex batch 3:** nothing selected: the toggle is disabled (with a tooltip). Several filters: show
  > rows matching any of them. Pinned cards on hidden rows stay visible. Hiding never removes cards or links.
  > (Selected-first ordering is already built: B110, BACKLOG_COMPLETED.md.)

  > **Implemented (Codex batch 3):** The row-only toggle reuses B110 selection/order exactly (confirmed in chat): people filters for person rows, places for place rows. It disables without that row selection, ORs selected rows, and preserves pins, cards and links. Focused layout/UI checks cover these cases.

<!-- was in UI -->
- **Long dropdowns in columns.** Once a dropdown exceeds roughly eight options,
  consider multiple columns: at most eight options per column for an uncategorized
  list, or columns grouped by existing categories. Example: the deduction planner's
  "is the <blank>" selector has about twenty options across roughly four categories.
  Prefer meaningful existing groups where available; exact threshold/layout remains
  open. Keep category labels, keyboard navigation, and screen bounds usable.
  (Oct 20) [tentative]

  > **Decided (user, Oct 26); Codex batch 3:** at most 8 options per column; group by the existing categories where there
  > are any, otherwise split evenly. Keep labels, keyboard navigation and screen bounds usable.

  > **Implemented (Codex batch 3):** Shared menu presentation keeps native IDs, indices, metadata and callbacks. Existing categories are retained; uncategorized groups split evenly with at most eight options per column. Both native dropdowns and handcrafted pickers fit in a scrolling screen-bounded popup. Focused checks cover grouping, disabled choices, arrows, bounds and selection parity.

<!-- was in 3. Medium features (several days; touch a few systems) -->
- **Last words.** A condemned NPC gets some final words before the hanging (flavour). (Oct 19) [decided]

  > **Decided (user, Oct 26); Codex batch 3:** one or two lines before the hanging (after Martyr substitution, so whoever actually
  > hangs speaks). With nothing left to hide they may claim a gift: good their true gift, evil their bluff;
  > and they name their top suspect (evil: the scapegoat, via the existing plan). Nothing reveals
  > alignment. The claim is an ordinary public claim card; execution and aftermath happen exactly once.

  > **Implemented (Codex batch 3):** After Martyr substitution is decided, the actual condemned speaks before death: true gift or existing bluff as an ordinary public claim, then top suspect or existing scapegoat. Silenced NPCs only try to speak (confirmed in chat). Readings remain withheld. Focused outcome tests verify ordering, substitution, silence and one-time execution/aftermath.

<!-- was in 3. Medium features (several days; touch a few systems) -->
- **Bot coverage of the new talk options:** the bot doesn't offer wards or vigils or ask
  about others to learn haunts, so bot runs don't measure them. [decided]

  > **Decided (user, Oct 26); Codex batch 3:** the bot offers wards/vigils, asks about others (haunts,
  > traits, relationships), answers NPC requests (confidence, protection), apologises and makes gift requests,
  > with simple rules, and its run summary counts each. `tools/` only; note that bot baselines shift.

  > **Implemented (Codex batch 3):** tools/autoplay.gd adds public-knowledge rules for offers, request answers, apologies, asking about people and gift requests, and keeps protection promises at night. Each new action is counted in printed/JSON summaries. Focused policy checks and a seed-4242 smoke game pass without guard exhaustion. Bot baselines will shift.

<!-- was in 3. Medium features (several days; touch a few systems) -->
- **The ward as evidence, and a visible save.** Your ward isn't a card today, and a ward
  that stops an attack leaves no sign. Make the ward a card (who, door, night) and let a
  held ward leave a mark (a scorched sigil) as physical proof the demon came to that
  door. Feeds the "Protection + quiet night + sighting" template gap. (user, Oct 23)
  [decided]

  > **Decided (user, Oct 26); Codex batch 3:** spending your ward makes a card (who, which door, which
  > night). If it stops an attack, the next morning you alone find a scorched sigil: a card saying the Demon
  > came to that door that night (player-only until shown). Presenting it: at the meeting, +0.05 trust with
  > every living NPC and +0.15 with the protectee; privately, +0.05 with the listener (+0.15 if it's the
  > protectee). Once per sigil, caps hold, evil reacts the same. No adapter for the shared model in this
  > batch (Claude adds it; the card is context until then).

  > **Decided (user, Oct 26); Claude batch:** the shared-model side (after Codex's cards): a held ward counts as a
  > Demon attack at that door that night, with the same route reasoning as a murder. No new weights.
  > Fills the "Protection + quiet night + sighting" template gap.

  > **Implemented (Codex batch 3):** Ward spending records person, door and night; an actual stopped attack yields a private next-morning sigil. Presentations reward each NPC once per sigil (confirmed in chat), +0.05 normally or +0.20 total for the protectee, with caps and equal evil handling. Cards are UI context only; no shared-model adapter or evidence numbers were added. Tests cover an actual save, private-then-public repeats, silent/evil listeners, caps and reset.

  > **Built (Claude, Oct 26):** the sigil becomes a Demon attack on the shared view's timeline (routes as for a murder; knell and Veteran nights checked); the ward receipt is context.

<!-- was in NPC behaviour -->
- **Case 44814: asking about an already disclosed gift.** Currently "are you the X?"
  repeats confirmation and consumes a question, without requesting withheld results;
  a profile role guess is private bookkeeping only. Decide whether the dialogue
  question should offer a useful route to the withheld readings or clearer feedback
  about asking for them. No automatic extra disclosure from recording a guess. [open]

  > **Decided (user, Oct 26); Codex batch 3:** "are you the X?" when they've already told
  > you they're the X is treated as "ask gift": same cost and rules, readings if they're willing. Not counted
  > as a wrong guess.

  > **Implemented (Codex batch 3):** Matching an already disclosed role routes directly to ask gift before fatigue is counted. Public/private and good/evil parity tests cover full replies, readings, trust, fatigue, wrong-guess count and RNG.

<!-- was in NPC behaviour -->
- **Case 44814: readings after role disclosure.** Once a gift is officially claimed,
  ordinarily share available readings unless trust is very low. Current public
  disclosure guarantees only tier 3 (the role), so fresh readings can remain withheld
  at ordinary trust and then be announced publicly moments later. Preserve valid
  privacy/provenance boundaries when changing the policy. [decided; tuning open]
  54875: nobody reached the readings tier (openness > 0.75) all case, so every private
  claim (Edda, Constance, Isolde, Lian) came with "I'll keep what it's shown me to
  myself". Edda told the player that, then announced the reading at the meeting an hour
  later: the gift-type terms (`one_shot_gift` +0.3, `hides_from_demon`) exist only in the
  public claim roll, not in the private disclosure roll. Give the private roll the same
  terms, and if an NPC will announce something anyway, the player who asked hears it
  first.

  > **Decided (user, Oct 26); Codex batch 3:** give the private disclosure roll (`_target_tier`'s
  > openness) the same gift-type terms the public-claim roll has: `one_shot_gift` +0.3, `gift_keeps_giving`
  > -0.4 (repeating info gifts, day <= 2), `hides_from_demon` -0.5 (non-info gifts), with the same conditions.
  > Drop "the player hears it first" for now. Approved disclosure tuning (user).

  > **Implemented (Codex batch 3):** Private openness adds only the approved +0.3 one-shot, -0.4 early repeating-info and -0.5 non-info terms under the public-roll conditions. All existing base terms, thresholds and the single jitter draw remain; focused good/evil role/day checks verify them.

<!-- was in 1. Bugs and quick fixes (hours, low risk) -->
- **A press with a sighting replayed the alibi word for word.** `present 48` to
  Constance (my vigil, against her "home") repeated "Home. Where else would I be?" and
  the same window sighting, behind a new lead-in, and cost a question. Pressing should
  change the story, harden it or stonewall in a new line. [decided]

  > **Decided (user, Oct 26); Codex batch 3, one item with the next two entries:** pressed with a sighting that contradicts
  > their alibi, nobody repeats the alibi word for word. A good person secretly out on gift business admits
  > it and tells their gift with the owned-lie line ("So yes: I was out…"; the reveal cost collapses, as at
  > the meeting). A good person who really was home stands firm with a new line. Evil gets a new line with
  > the same cover facts (wording only; no change to cover choices).

  > **Implemented (Codex batch 3):** Caught good gift walkers disclose through the existing gift/admission path. Home accounts, evil cover and refusals receive fresh deterministic wording; personal-secret and Sleepwalker choices remain unchanged (confirmed in chat). Paired checks preserve facts, fatigue, trust and RNG for wording-only cases. Broader evil Night Watch consistency stays open.

<!-- was in NPC behaviour -->
- **Replies must match beliefs.** (Claude, Oct 25; 54875 replay) Jory and Agnes accept
  case #85 numerically (their suspicion moves as if convinced) while their replies say
  they couldn't follow it. What an NPC says has to come from the same computation as what
  it believes (LEGACY_MIGRATION lesson 6). The scoped reply and the belief refresh are
  separate jury runs with different attention; decide which one owns the stance wording,
  or derive the reply's stance from the refresh's movement on the premise target.
  Overlaps "Accept is wording, not belief" above and reply-only Insight budgeting below.
  Fix before the next playtest is used to judge persuasion. [decided: direction; approach open]

  > **Decided (user, Oct 26); Claude batch:** the spoken stance comes from the belief refresh itself (how far
  > the target actually moved); the scoped reply only supplies the reasons. No belief changes, only
  > what they say.

  > **Built (Claude, branch `claude/batch-oct26`, Oct 26):** `WorkshopPresentation._belief_stance_text`: the voiced
  > stance follows how far the refresh moved the subject (0.06 toward the claim: accept; 0.02: partly);
  > the scoped reasons stay; a retold case says it was already taken into account.

<!-- was in NPC behaviour -->
- **From playtest 54875: evil frames should cohere.** Constance's private night-1 story
  ("I saw Isolde", from the alibi-hiding window sighting) and her public Night Watch
  reading ("I saw Jory") came from separate generators and conflicted; that crack is
  what unravelled her. Decide whether it's a deliberate crack or should come from one
  plan per scapegoat per night that every bluff draws from. Likewise a side frame
  through one gift (an Archivist or Rumormonger pair) shouldn't be undercut by invented
  night walks aimed at someone else. (user, Oct 23) [open]

  > **Decided (user, Oct 26); Claude batch:** one night-story per evil member per night, shared by private answers,
  > public readings and frames; old reports are never rewritten. Natural cracks remain (a changed
  > scapegoat; teammates covering a night separately). A bug fix, not tuning. Fixes the `test_social`
  > failure (section 1).

  > **Built (Claude, branch `claude/batch-oct26`, Oct 26):** an evil member's made-up night sighting repeats that
  > night's own fake watch report (`Evil.fake_night_sighting`). test_social passes (its check predated the
  > watch-result disclosure gate).

<!-- was in 1. Bugs and quick fixes (hours, low risk) -->
- **Case 44814: inconsistent pair-reading defenses.** NPCs can both redirect a
  reading toward the other candidate and declare its source a liar, with separate
  mechanical effects. Choose one explanation, or explicitly frame alternatives
  without awarding both as independent defenses. [decided]

  > **Decided (user, Oct 26); Claude batch:** one incident, one hearing: the NPC picks the explanation that best fits
  > what it knows (redirect to the other person, or the source is lying); the other, if said at all,
  > is wording only.

  > **Built (Claude, branch `claude/batch-oct26`, Oct 26):** one hearing per incident (`Mind.defend_self`).

<!-- was in 1. Bugs and quick fixes (hours, low risk) -->
- **Related inconsistency:** legacy honesty doesn't exempt demon victims. Evidence
  against Dorian (Constance's frame that he was out on night 0) still lowered how
  much listeners credited his own word after his death, while his suspicion said
  "known good". Decide which one wins. [open]

  > **Decided (user, Oct 26); Claude batch:** death settles sincerity: a known-good victim wasn't lying, so
  > evidence against them no longer lowers how far their word is credited. Accuracy stays doubtable
  > (poisoned readings). A consistency fix, no new numbers.

  > **Built (Claude, branch `claude/batch-oct26`, Oct 26):** Demon victims are exempt from honesty discounts (`Mind._honesty`
  > `settled`).

<!-- was in 1. Bugs and quick fixes (hours, low risk) -->
- **Rumormonger as the sole modifier holder.** The gift excludes its own holder from
  its candidate pool. When a healthy Rumormonger is the sole Marked or Sleepwalker,
  the current fallback produces an arbitrary false pair/secret instead of useful
  information. Decide whether it should explicitly report no valid result or whether
  setup/gift rules should change. This needs coordinated reading/UI/belief handling;
  do not silently assume a healthy report always identifies someone else. The live
  comparison currently preserves the native fallback, with a generator-backed test.
  Found during Oct 22 integration. [open]

  > **Decided (user, Oct 26); Claude batch:** a setup rule: the secret is never given to the Rumormonger unless it's
  > Lovers (which always involve someone else); the solver's world domain learns the rule. No
  > "no result" reading.

  > **Built (Claude, branch `claude/batch-oct26`, Oct 26):** `World._assign_secret_mod` and `WorldDomain.rumor`.

<!-- was in UI -->
- **Find Links and Hints inside the Case Workshop.** (user, Oct 25) The case board's
  right-click Find Links and Hints were removed with the old Build case builder: both
  were template helpers that wrote into that panel. Bring the idea back in the Workshop
  as "what connects to this card?" using the shared model (which cards bear on a
  premise, which would merge into a contradiction), not the old template library.
  [decided: direction; design open]

  > **Decided (user, Oct 26); Claude batch:** a "Connections" button on a Workshop card, on demand (no live cost):
  > up to 5 board cards bearing on the same premise, ranked by how far each would move it, contradicting
  > ones marked; one click adds a card.

  > **Built (Claude, branch `claude/batch-oct26`, Oct 26):** `WorkshopCanvas.connections` and the Connections
  > button in a premise's details.

<!-- was in 1. Bugs and quick fixes (hours, low risk) -->
- **`tools/test_social.gd` fails on main:** "a false Night Watch's night story matches
  their fake report (20 cases)". It passes on `claude/case-reasoning` and fails on main
  since the 61251/25923 pass, so the merge carries it. It's the same family as
  Constance's two night-1 stories (private "Isolde", public "Jory"); fix together with
  "evil frames should cohere" in section 2. All 45 test scripts were run on the merge
  (Godot 4.4.1 headless); this is the only failure. [decided]

  > **Built (Claude, branch `claude/batch-oct26`, Oct 26):** fixed with "evil frames should cohere".

<!-- was in Template gaps (NYI) -->
- **Protection + quiet night + sighting** (user, Oct 23). [decided]

  - Ward + "nobody died that night" + someone seen out on the warded block (Night Watch
    report, window sighting, vigil) → strong evidence that walker was the demon at the
    door. The same shape for a Warden (its statement of whose door it guarded, or a claim
    plus a quiet night) and a Veteran (claim + quiet night, or its "came by way of"
    report). Explanations to keep: another walker with an innocent reason (Lovers,
    Sleepwalker, a walking gift), the demon held back, a false protection claim.
  - Today the quiet-night template covers Warden/Veteran claims only, with "your ward" as
    a rival explanation; the ward itself is not a card (section 3).
  - Re-weigh if a day-killing demon is added (section 4).

---

  > **Built (Claude, Oct 26):** via the scorched sigil (see "The ward as evidence" in BACKLOG_COMPLETED.md).

## Closed Oct 26, 2026

<!-- was in 3. Medium features -->
- **Claims/reveals timeline** next to the location timeline. (DESIGN) [open]

  > **Closed (user + Claude, Oct 26):** already covered by the case board's Statements view (claims,
  > hints, refusals, home claims, opinions, accusations per person over time). The one gap, telling
  > a claim told only to you from a public one, has a hook (`CardModel.disclosure_scope`) and waits on
  > "Case board visuals" in BACKLOG.md.

## Built Oct 25, 2026 (NPC interactions and Codex batch 2)

Built on `npc/interactions` (Claude) and `codex/backlog-batch-2` (Codex), both merged into main on
Oct 25 after review. Full suite at merge: 78/79 suites passed, the one failure being the known
`test_social`; `test_text_ui` now passes. New suites: `test_npc_interactions`, `test_backlog_batch2`,
`test_evidence_context`.

<!-- was in 1. Bugs and quick fixes (playtest 54875) -->
- **Wording: a claimed walker's sighting told "from my window".** [decided]
  > **Implemented (Codex batch 2, Oct 25):** wording only, in `Evil` fake sightings (around line 888): a
  > claimed walker tells a sighting as seen while out on their duty, and every fake sighting
  > names its night like real ones do. No change to who evil frames or when.
  > **Batch 2 item 2:** `Evil.bluff_reason` dates fake-sighting reasons and uses
  > duty wording for an already claimed walker. Cached sightings, available frames,
  > their selection and RNG use are unchanged; focused regression checks cover each.

  A claimed Night Watch says "I watched the Market…" and then "I saw them … from my
  window": a walker's sighting should be told as seen while out.
  (The other wording lines in this entry were fixed Oct 25; see BACKLOG_COMPLETED.md.)

<!-- was in 1. Bugs and quick fixes (playtest 54875) -->
- **`tools/test_text_ui.gd` fails on main (two role-hover checks).** Known failure since
  at least Oct 24. Find whether the checks or the UI are wrong; fix the test if it's stale,
  or the hover if it's a real bug, and report which. [decided] (Implemented in Codex batch 2, Oct 25.)

  > **Batch 2 verification:** stale headless fixture, not a UI hover bug. The old test laid out
  > the profile around x=1395 in a 64x64 viewport, and `Viewport.push_input` left the hover
  > pointer at (0, 0). Use a 1920x1080 viewport and `Input.parse_input_event` with real pointer
  > coordinates. All original assertions remain, plus viewport/pointer checks; the suite passes.
  > Full default runs require `test_text_ui` green from this item onward.

<!-- was in 1. Bugs and quick fixes (hours, low risk) -->
- **Fear barely changes from day to day.** `Mind._afraid` rolls on `hash(id + ":" + day)`, but
  Godot's string hash changes only in its low digits when the last character changes, so the
  roll is near-constant for a person across the whole case (e.g. 0.066, 0.067, 0.068 on days
  0-2). "Ask me again when it's safer" is effectively never true. Fix: mix the hash (e.g.
  `hash(str(hash(id)) + ":" + str(day))` or a seeded RNG per person and day). Changes
  trajectories, so do it with the balance pass. (Oct 25, found building protection requests)
  [needs decision: fix now or with the balance pass]

  > **Fixed (Claude, Oct 25, at merge; user decision):** the roll now mixes the person and day
  > properly (`Mind._day_roll`), and fear is tied to pressure and paranoia instead of rising with
  > the dead: `Mind.fear_chance` = 0.2 + 0.3 x (1 - Composure) - 0.5 x Pressure - paranoia,
  > halved after a kept ward/vigil promise, clamped 0-0.85. Pressure: keep withholding and they
  > risk being falsely accused. Paranoia: the town opens up as the dead pile up.

<!-- was in NPC behaviour -->
- **A genuinely neutral opinion.** Add "I'm not sure what to think" between trust
  and suspicion for both good and evil NPCs. `answer_opinion` has several suspicion
  bands, but its middle replies still choose between "seems all right" and
  "something's off"; distinguish uncertainty from a refusal or a veiled accusation.
  Do not create incriminating opinion evidence solely from neutrality.
  (Oct 21) [decided; boundaries/wording open]

  > **Decided (user, Oct 25); implemented in Codex batch 2:** in `Mind.answer_opinion`'s 0.25-0.45 band, keep the existing
  > "something's off" roll; when it doesn't fire, say "seems all right" below 0.35 and "I'm not sure
  > what to think of X yet" from 0.35. Wording only: no change to levels, the roll, what's logged or
  > any evidence (opinions aren't evidence). Same for good and evil.

  > **Prep B052 (9cb8782; open):** `sim/mind.gd::answer_opinion` currently chooses reassuring/suspicious
  > wording after willingness gates. Add a neutral perceived state; test uncertainty and middle suspicion
  > without exposing hidden alignment or turning an opinion into evidence.

  > **Batch 2 verification:** the non-suspicious reply now says "I don't really know X that well"
  > from 0.35, per the user clarification. Both alignments retain the original roll, levels and facts;
  > focused boundary/RNG checks cover 0.34, 0.35 and 0.44.

<!-- was in NPC behaviour -->
- **Explain distrust of the player.** Good and evil NPCs with low player trust should
  be able to say so and, where remembered, cite the reasons: misguided executions,
  accusations, nominations, votes or broken confidences/promises. Use their known
  history and beliefs, with the same presentation options for evil; a refusal alone
  should not be the only signal. Coordinate with apologies and vote-resistance
  feedback. (Oct 21) [decided; delivery/frequency open]

  > **Decided (user, Oct 25); implemented in Codex batch 2:** when an NPC's trust in the player is low (below 0.35) and
  > they refuse the player something (gift, opinion, whereabouts), add one line citing the player
  > action that cost the most trust that they remember (from the reasons already passed to
  > `Mind.set_trust`: a wrong guess, a broken promise, a nominated friend...). At most once per NPC
  > per day. Only the player's own actions are cited, so nothing hidden leaks; evil uses the same
  > rule. Wording only: no new trust change.

  > **Prep B053 (9cb8782; open feedback):** `sim/mind.gd::_vote_impl`, `word_factor`, and `card_weight`
  > already use player trust. Surface relevant resistance through dialogue; distinguish distrust of
  > testimony from dislike of execution. Explaining an existing penalty should not create a new one.

  > **Batch 2 verification:** presentation memory records the strongest actual trust loss for a
  > recognized player action. Gift/opinion/night refusals explain it at most once per NPC/day,
  > using safe action wording or the outsider fallback; no arbitrary private reason is quoted.
  > Focused tests cover both alignments, clamping, all three refusal paths and the daily limit.

<!-- was in NPC behaviour -->
- **Medium visits only Demon victims.** Restrict the gift's eligible dead to people
  killed by the Demon, and update role descriptions, dialogue, target selection
  and real/fake report consistency. Current `_medium_choice` considers every
  unvisited dead person; a same-day tie favors Demon victims, so the requested
  restriction is not implemented. Coordinate with the existing director-driven
  visit proposal and keep misleading results possible. (Oct 21) [decided]

  > **Decided (user, Oct 25); implemented in Codex batch 2:** eligible hearths are Demon victims only. On a night with no
  > unvisited Demon victim, the Medium revisits the most recent Demon victim's hearth (so a real
  > Medium still walks every night after the first kill, as the movement model expects) and learns
  > something new if that person still has unrevealed information; otherwise "nothing they hadn't
  > already told us". Before any Demon kill, no visit (as today). Update the gift text, `World._medium_choice`,
  > `World._medium_item` and the fake Medium (`Evil._fake_medium_item`) so fakes only name Demon
  > victims too. Tests: executed dead never visited; revisit when none are unvisited; a revisit can
  > still surface an untold reading; fakes match.

  > **Prep B054 (9cb8782; open):** `sim/world.gd::_medium_choice` considers all unvisited dead, sorted by
  > recency with same-day Demon-victim preference. Apply the eligibility decision to fake Medium paths
  > too; test executed dead, equal-day ordering, and exhausted eligible hearths.

  > **Batch 2 item 1:** real and fake visits share public Demon-victim eligibility,
  > visit unvisited hearths first, then revisit the latest. Untold readings still surface;
  > exhausted hearths report nothing new. Fake-hearth eligibility was explicitly authorized
  > in chat; fabrication/frame weights remain unchanged. The role description and old
  > once-only fixture now reflect the approved revisit policy.

<!-- was in NPC behaviour -->
- **Offering protection eases fear.** Someone you've offered your ward or a vigil (and
  kept your word to) should be less afraid to say what they are. (96773) [decided]

  > **Decided (user, Oct 25); built (Claude, branch npc/interactions; move to BACKLOG_COMPLETED on merge):** one feature with "The fearful ask for protection". A kept
  > ward/vigil promise halves the fear term in that NPC's disclosure for the rest of the case.

  > **Prep B069 (9cb8782; open; promise overlap):** `game/game.gd::_offer_command`/`_settle_offers` track
  > promises. Base fear relief on what the NPC heard, keyed once per promise; an offer neither spends a
  > ward nor proves a successful save.

<!-- was in NPC behaviour -->
- **The fearful ask for protection.** NPCs afraid their gift makes them a target appeal
  to the Demonologist (a ward, a vigil) and/or the Warden for protection, instead of
  only clamming up. Ties into offers easing fear. (Oct 19) [decided]

  > **Decided (user, Oct 25); built (Claude, branch npc/interactions; move to BACKLOG_COMPLETED on merge):** asking is free to hear and answer (yes becomes the usual
  > vigil/ward promise); no conversation lock-in. In conversation, where they'd give the fear
  > refusal, they may ask instead. A trust x Composure roll decides whether they tell their gift on
  > the promise alone; otherwise the next day, after the promise is kept, they approach the player
  > for free to tell at least their gift (readings if their usual willingness allows). While a
  > promise is pending, their public-claim roll is harder unless they're under serious pressure (a
  > nomination). Broken promise: the existing trust loss, and the fear returns. Evil uses the same
  > flow as cover, except evil that walks at night (Demon, Poisoner) never asks for a vigil unless
  > it bluffs a night-walking gift. Gossip/frame approaches become a free teaser; following up
  > spends the phase as before.

  > **Prep B071 (9cb8782; open):** Add bounded requests through meeting/approach dialogue, reusing
  > `game/game.gd::_offer_command` settlement. Keep requests based on perceived danger; do not reveal
  > secret targets or real gifts just to make the request available.

<!-- was in Social tuning and evidence follow-ups (Oct 20) -->
- **Town knowledge of friends and rivals.** NPCs should know other people's public
  friendships/rivalries and sometimes disclose them in the same style as haunt
  locations. Separate that knowledge from exact private trust scores and hidden Lover
  status. Track which relationships the player has learned; avoid duplicate reveals.
  Add conversational wording and useful attribution. [decided; sharing rates open]

  > **Decided (user, Oct 25); implemented in Codex batch 2:** a profile note only, no board card (the shared model can't
  > read relationship cards). Every rolled friendship and rivalry counts as public town knowledge;
  > Lovers stay secret. Learned the same way and at the same chance as haunts, when the player asks
  > someone about a person, and attributed ("Agnes says Hollis and Merrin are close"). Track what
  > the player has learned; no duplicate reveals; never show trust scores.

  > **Prep B097 (9cb8782; open):** `sim/world.gd::_assign_relationships` stores true relationships, not
  > player knowledge. Add attributed learned facts alongside `sim/mind.gd::reveal_trait`/social
  > disclosures; never render private bond scores or hidden Lovers directly from setup arrays.

  > **Batch 2 verification:** public setup bonds are captured before secret Lovers can add a
  > friendship. Asking about a person uses the haunt disclosure chance and records attributed
  > notes on both profiles, once per bond, with no cards or trust scores. Focused checks cover
  > chance, attribution, duplicate prevention, reset and secret-added bond exclusion.

<!-- was in Social tuning and evidence follow-ups (Oct 20) -->
- **Warn about repeated role guessing.** Before the player continues the escalating
  wrong-guess/patience spiral, have the NPC say something like "Clearly you're just
  grasping at straws, and I'm running out of patience." Make the warning communicate
  their patience without revealing whether a particular bluff/guess is true. Keep
  conversation slots, daily fatigue, and the across-days wrong-guess counter distinct.
  [decided; warning cadence open]

  > **Decided (user, Oct 25); implemented in Codex batch 2:** on the second wrong guess to the same NPC, the reply is the
  > patience warning ("You're grasping at straws, and I'm running out of patience."); from the
  > third, the existing "Why do you keep asking me that?". Wording only: costs and counters
  > unchanged, and the warning never confirms or denies the guess.

  > **Prep B100 (9cb8782; partial):** `sim/social.gd::answer_is_role` already counts wrong guesses and
  > gives a generic repeat response. Add anticipatory patience wording without confirming a guess;
  > distinguish slots/fatigue from this counter and private `game/game.gd::set_guess` guesses.

  > **Batch 2 verification:** the second-guess non-answer warns about patience; first and
  > third-onward replies, costs and counters retain their existing behavior. Focused checks
  > cover both alignments, all three replies, unchanged costs, facts and RNG.

<!-- was in UI -->
- **Mark circumstantial evidence visually.** (user, Oct 25) Circumstantial or
  vibes-stage case items (co-location with the silenced, demeanour, votes as soft
  evidence, pattern-based support) should look different from hard-logic items:
  readings, sightings and claims the evaluator checks against each possible world. At
  least a different colour on the board, in the case builder and in the preview, so the
  player can tell how a case is made up. [decided]

  > **Decided (user, Oct 25); implemented in Codex batch 2:** circumstantial means the cards the shared model treats as
  > context that can't establish guilt alone: those whose live adapter is `context` or `location`
  > (`game/workshop_canvas.gd::view` already labels them "location context; this does not establish
  > guilt"). Everything else the model reads is hard logic. Mark them with a shape, not only a
  > colour: a dashed border plus a small "context" tag, on the board, in the Card List and on
  > Workshop cards, with a tooltip explaining it. Reads the existing adapter result; no judge change.

  > **Session scope 2026-10-25 (B108):** Skipped: the proposed action-factor/vibes-stage split is
  > still a listed design decision and is not a reliable existing display classification. Adding
  > that semantic boundary would require protected evaluator changes; legacy card class is not
  > substituted for it.

  > **Prep B108 (9cb8782; open UI):** `game/card_model.gd`, `game/board_model.gd::layout`,
  > `ui/board_view.gd`, and `ui/card_list.gd` share rendering inputs. Define a visible evidence-class
  > marker with source/time detail; circumstantial is not unsupported, and color alone should not
  > communicate the distinction.

  > **Batch 2 verification:** `ui/evidence_context.gd` reads the existing live adapter result.
  > Board cards/dots, all Card Lists and Workshop evidence cards show dashed borders, a
  > context tag and an explanatory tooltip. Classification is built once per library refresh;
  > evidence identities, judge inputs and simulation randomness are unchanged.

<!-- was in 3. Medium features (several days; touch a few systems) -->
- **Apologize for a specific incident:** add Apology under the existing Offer...
  dialogue menu. Cover accusations, nominations against them, votes against them,
  contributing to a loved one's execution, exposed confidence and broken promises.
  (Menu placement and vote/loved-one examples added Oct 21.) Scale forgiveness by actual
  harm/danger (a failed nomination versus nearly being executed), the evidence
  available at the time, and responsibility taken. Insight can recognize either
  an understandable mistake or ignored contradictions; it is not automatic
  forgiveness. Allow partial repair once per incident; serious trust caps may
  recover gradually through later conduct. An apology for treatment need not
  require falsely withdrawing an ongoing suspicion.

  > **Decided (user, Oct 25); built (Claude, branch npc/interactions; move to BACKLOG_COMPLETED on merge):** incidents are the reasons already recorded on that
  > NPC's trust drops. Once per incident: repairs half the trust lost for a minor incident, a quarter
  > for a serious one; a high-Insight NPC forgives less when the player had evidence against what they
  > did. No suspicion is withdrawn; permanent caps hold.

  > **Prep B117 (9cb8782; design):** `sim/mind.gd::set_trust`/`cap_trust` and
  > `game/game.gd::_settle_offers` lack a general apology incident ledger. Record perceived
  > harm/responsibility/repair once; a positive delta cannot restore a permanently lowered ceiling
  > without a recovery policy.

<!-- was in 3. Medium features (several days; touch a few systems) -->
- **Suggest actions based on claimed role:** ask a Warden to protect a person, a
  Seer to check a person/pair, or a Night Watch to watch a block. Track request,
  response/commitment, intended action, actual action, and follow-up separately.
  Trust, Confidence, Composure, danger, competing priorities, and the NPC's
  relationship with the requested target can affect compliance; allow refusal
  or a counterproposal. (Target relationship added Oct 21.) Offer the same dialogue to evil
  bluffers, who can lie about compliance/results, so requests do not verify roles.
  Exact trait interactions remain open.

  > **Decided (user, Oct 25); built (Claude, branch npc/interactions; move to BACKLOG_COMPLETED on merge):** Seer (check a person or pair), Warden (guard
  > someone), Night Watch (watch a block), asked of someone who claimed the gift to the player. Costs a
  > question; private only (asking at the meeting waits for the meeting-flow work). Agree, refuse or
  > counter-propose from trust, the target relationship and their own preference; an agreed request
  > replaces their pick for that night only. Evil bluffers get the same surface and fake results.

  > **Prep B118 (9cb8782; design):** Use `game/game.gd::_offer_command`, `sim/world.gd::_receive_info`,
  > and `sim/evil.gd::make_fake_info`. Keep heard/accepted/acted/reported states separate. Hidden
  > actual compliance must not become a dialogue role-verification oracle; bluffers need the same
  > request surface.

<!-- was in 3. Medium features (several days; touch a few systems) -->
- **Promise confidentiality:** one straightforward promise option that can support
  private disclosure, with consequences for keeping or breaking it. Avoid a
  negotiation tree or multiple branching confidentiality terms; coordinate with
  existing confidence/secret-keeping rules rather than awarding duplicate credit.

  > **Decided (user, Oct 25); built (Claude, branch npc/interactions; move to BACKLOG_COMPLETED on merge):** an NPC request, not a player offer. Asked something they'd
  > withhold, a nervous NPC may say "I'll tell you, but only if you promise not to reveal it yet." Yes
  > or no is free. Cards from that answer are confidential; using one at a meeting breaks the promise.
  > One penalty for all confidential cards (including "ask why"): 0.05 + 0.2 x Privacy (0.05 open,
  > 0.15 typical, 0.25 very private). The promise lapses when they go public. Private use stays allowed.

  > **Prep B125 (9cb8782; design):** `game/game.gd::_disclose`/`_break_confidences` and
  > `sim/mind.gd::end_of_day_trust` already handle confidence consequences. Add one explicit
  > promise/settlement identity; avoid duplicate daily reward/loss for the same protected disclosure.

<!-- was in 3. Medium features (several days; touch a few systems) -->
- **Learn personality through other NPCs.** Asking about someone can reveal one of
  that person's traits and unlock its actual score in their profile, using the
  existing learned-trait presentation. Example: Agnes calls Bartholomew stubborn,
  revealing Confidence. Filter descriptions through the speaker's relationship:
  a confident friend is "principled", a rival "pigheaded". Separate the revealed
  trait/score from that subjective wording, and define which traits the speaker
  can reasonably know and how often this occurs. Coordinate with public
  friends/rivals and haunt disclosure; do not reveal hidden relationships.
  (Oct 21) [decided; discovery rules open]

  > **Decided (user, Oct 25); built (Claude, branch npc/interactions; move to BACKLOG_COMPLETED on merge):** opinion answers sometimes reveal one trait,
  > unlocking its bar in the profile. Friends can reveal any trait; others only the observable ones
  > (Privacy, Gossip, Confidence, Composure). Wording follows the relationship (friend "principled",
  > rival "pigheaded").

  > **Prep B126 (9cb8782; open):** `sim/mind.gd::reveal_trait` and profile rendering supply the target
  > surface; `sim/mind.gd::answer_opinion` is a possible route. Define speaker knowledge before numeric
  > trait reveals; subjective wording must not expose private bonds/Lovers.

<!-- was in 3. Medium features (several days; touch a few systems) -->
- **Lovers downside:** when one dies, the other becomes withdrawn: Privacy to max,
  Gossip to min, and whichever other shifts hurt the player most (e.g. Composure up so
  they're harder to read). Visible, so the player can notice the change. [decided]

  > **Decided (user, Oct 25); built (Claude, branch npc/interactions; move to BACKLOG_COMPLETED on merge):** Lovers only (the friends version is tabled): Privacy max, Gossip
  > min, Composure up, with a profile note. Revealing the Lovers this way is acceptable.
  > 
  > [knob] Evil could fake a bereavement withdrawal; a balance knob, not planned.

  > **Prep B139 (9cb8782; open; distinguish grief):** `sim/world.gd::_grief` applies resentment/caps but
  > does not generally maximize Privacy/minimize Gossip. Decide persistent traits and visibility
  > separately; a visible bereavement shift should be a clue, not guaranteed hidden-Lover verification.


## Verified Oct 25, 2026

Fixed in Codex's small-fixes session (`codex/backlog-small-fixes`, merged into main) or found already
fixed on main. Each closure was checked by Claude against the code and the tests cited in its notes,
with the full test suite passing apart from the two known failures (`test_social`, `test_text_ui`).
Not closed after checking: B122 (withdraw or revise a case). The withdrawal Codex tested is the
developer tool in the Debug menu, not a player-facing retraction. Also not closed: B181 and B200
(partial, per Codex), the rest of B036, and B008.

<!-- B002 · was in Section 1, bugs and quick fixes -->
- **Case 44814: relayed role claims in the cast list.** Hearing a claim through
  another NPC should appear as an attributed hearsay claim, distinct from direct or
  public disclosure. Do not silently turn a relay into a direct confirmation. [decided]

  > **Session 2026-10-25 (B002): implemented; closure proposed.** The cast list now
  > shows player-known relayed claims with a `~` hearsay marker and a tooltip naming
  > the relayer. Direct/public disclosure takes precedence; hidden NPC knowledge is
  > not consulted. `test_town_ui` checks attribution, deletion, promotion, and no
  > mutation of role disclosure, evidence, or RNG. Full runner: 73/75 suites passed;
  > only the permitted `test_social` and `test_text_ui` failures. Entry retained for review.

  > **Prep B002 (9cb8782; open):** `sim/social.gd::answer_about_role` carries `via`;
  > `ui/cast_list.gd::_claimed` reads direct disclosure only. Reuse
  > `ui/profile_panel.gd::_render_entries` history. Check hearsay, direct confirmation, and public
  > promotion without losing attribution.

<!-- B004 · was in Section 1 -->
- **Voting text when a block already exists.** Replace the generic majority message
  with the actual replacement/tie counts in both the nomination prompt and meeting
  view: "X to put [nominee] on the block instead of [current nominee]; X-1 to tie
  (no one will be executed)." Use the recorded highest vote count plus one for X,
  subject to the normal minimum. Also handle an empty block after an earlier tie,
  where the high count still matters. Current UI and text prompts still display
  only `vote_threshold()`; voting logic already distinguishes these outcomes.
  (Oct 21) [decided]

  > **Session 2026-10-25 (B004): implemented; closure proposed.** The prompt and
  > meeting tally share read-only replacement/tie wording, including the empty block
  > after a tie. The tally captures requirements before counting and wraps inside
  > the panel. `test_ui` checks initial, replacement, post-tie, and unchanged state/RNG.
  > Voting and nomination formulas are unchanged. Full runner: 73/75 passed, with
  > only the permitted `test_social` and `test_text_ui` failures.

  > **Prep B004 (9cb8782; open):** `sim/world.gd::vote_pending` retains `block_count` even after a tie
  > empties the block. Share replacement-count logic between `game/game.gd::_show_nomination` and
  > `ui/meeting_view.gd::_draw_tally`; check initial, replacement, tie, and post-tie votes.

<!-- B006 · was in Section 1, from playtest 54875 -->
- **The case workshop's evaluator never ran in play.** Every presentation fell back to
  the legacy argument rules (`workshop_delivery`: "could not use the shared
  assessment"). `Shared.prepare` refuses to take over a listener's legacy ledger when
  an entry it would own has touched someone at suspicion 0.0 or 1.5 ("Saturated legacy
  beliefs need a reversible baseline") or was clipped. Demon victims sit at 0.0, and
  Constance's night-0 reading named Dorian, so every listener was blocked from the Day 2
  meeting on. This will happen in most games. [decided]

  > **Session verification 2026-10-25 (B006):** Verified test_legacy_migration: saturation no
  > longer prevents shared ownership. Propose closure of the takeover/saturation failure. Full
  > default runner: 73/75; only permitted test_social/test_text_ui failures.

  > **Prep B006 (9cb8782; candidate to narrow):** `sim/mind.gd::adjust` now stores unclamped sums;
  > `game/workshop_ownership.gd::_refresh` replaces one reversible joint vector. Verify
  > ownership/revision tests first: unsupported cards remain capability gaps, but the original
  > saturation gate is historical.

  - **Quick fix:** skip **demon victims** (not all the dead) in the saturation check.
    Their suspicion number is pinned at 0.0 when they die (`World._kill`) and
    `Mind.adjust` ignores every later change, so an entry's recorded effect on them
    never actually landed and there's nothing to reverse. The shared model learns
    they're good from the public `demon_death` event, not from that number. What
    their earlier readings and claims are worth is a different quantity (honesty
    plus reading doubt, recomputed from the ledger) and isn't touched by this. The
    executed dead must stay in the check: their suspicion still changes and still
    matters (legacy `Argue._cred` weighs their old claims by it). Caveat: this relies
    on "killed by the demon = good" being certain, which DESIGN says should one day
    be only strong evidence (a demon that kills its own minion); the real fix below
    doesn't.

    > **Session verification 2026-10-25 (B007):** The victim-exemption patch is superseded by
    > reversible storage. Propose retiring this historical workaround; finite death evidence is
    > retained. Full default runner: 73/75; only permitted test_social/test_text_ui failures.

    > **Prep B007 (9cb8782; superseded proposal):** Do not add this exemption: unclamped storage
    > already addresses reversibility. Death is finite evidence in
    > `workshop/live_assessment.gd::activity_card`, consistent with the agreed 95:5 interpretation; the
    > old certainty assumption is stale.


  - **Real fix:** the check exists because suspicion is a clamped running sum: each
    recompute applies differences to a value clamped to [0, 1.5], so removing an entry
    can't restore the value it had before the clamp. Keep the unclamped sum (base +
    contributions) and clamp only when reading it; then any entry can be removed
    exactly, and the reversibility checks, the "clipped" flag and the fallback can go.

    > **Session verification 2026-10-25 (B009):** Verified exact withdrawal beyond both display
    > bounds and victim counterevidence. Propose closure of unclamped-storage work; no belief
    > implementation changed. Full default runner: 73/75; only permitted test_social/test_text_ui
    > failures.

    > **Prep B009 (9cb8782; candidate to close):** `sim/mind.gd::adjust`/`susp` implement unclamped
    > storage and clamped reads. Validate withdrawal/recompute reversibility in
    > `tools/test_legacy_migration.gd`; do not build a second baseline scheme.

  - **No silent fallback (decided Oct 23, at least while testing).** If the evaluator
    can't take a case, block the submission and say why, in the preview and at
    presentation. Never quietly run the legacy rules instead. `_present` has three
    silent `return {}` exits; until they're gone, log which one fired.

    > **Session verification 2026-10-25 (B010):** test_legacy_migration._strict_submission
    > verifies blocking without spending the floor/statement or leaking facts. Propose closure of
    > the core silent-fallback bug; UI wording is covered by B036. Full default runner: 73/75;
    > only permitted test_social/test_text_ui failures.

    > **Prep B010 (9cb8782; partial):** `game/game.gd::_presentation_gate` blocks unsupported normal
    > submissions, with explicit unsupported-conclusion/disabled routes. Audit current
    > readiness/preview labels before changing old exits; the hybrid intentionally keeps native social
    > behavior.

  - The preview judges a neutral reference listener, so it showed "accept 1.000,
    Constance +0.450, Edda +0.450" while the real listeners got about +0.10 from the
    legacy rules. The preview should judge with the real listeners' ability to run.

  > **Closure check (Claude, Oct 25):** Verified (Claude, Oct 25): shared ownership takes over saturated listeners (no saturation gate remains in the code); unclamped storage with clamped reads (`Mind.adjust` / `Mind.susp`); presentations never fall back silently (blocked with reasons, MECHANICS_SUPPORT item 7). The victim-exemption quick fix is superseded, not built. The preview point is settled by decision: strength is judged by a neutral test juror by design, and per-listener readiness is shown separately. Sub-item B008 (demon victims' honesty) stays open in BACKLOG.

<!-- B011 · was in Section 1, from playtest 54875 -->
- **Revising a case makes it weaker.** Re-presenting a revised case retires the old
  entry (`_workshop_retract`), then the legacy `Argue.evaluate` applies novelty:
  `used_facts` (per listener, keyed fact>target, set by any earlier argument or direct
  tell, never cleared) counts each previously used fact at 0.35. The richer case
  replaced the old one at a lower weight (Hollis 0.128 → 0.105 → 0.091 as the case grew
  from 2 to 4 to 6 reports). A revision is the old case plus new support: old facts keep
  what they earned, new facts count in full, and only an identical re-presentation is a
  repeat. The ledger reason also keeps the first version's text ("2 original reports").
  [decided]

  > **Session scope 2026-10-25 (B011):** Normal shared revision parity is verified with B012. Any
  > separate disabled/native novelty retuning is skipped because belief/suspicion behavior is
  > outside this session.

  > **Prep B011 (9cb8782; partial):** `game/workshop_canvas.gd::file` and
  > `tools/test_legacy_migration.gd::_revisions_and_repeats` cover preserved support on shared
  > revisions. Native `sim/argue.gd::evaluate` has separate novelty semantics; identify the actual
  > delivery path before declaring this entirely unresolved.

  > **Closure check (Claude, Oct 25):** Verified for normal play: every presentation goes through the shared model, where a revision equals a fresh hearing of the complete support. The native novelty rule only runs with the shared evaluator switched off (Debug).

<!-- B012 · was in Section 1, from playtest 54875 -->
- **A revised case gets a new card number,** so it sorts to the top of the newest-first
  lists; the old version stays, marked superseded. [decided]

  > **Session 2026-10-25 (B012): completed; closure proposed.** Existing filing
  > already preserves numbers and heard versions. Card List/working-set rows now
  > label both “revision of #N” and “superseded by #N”; current lists are newest
  > first. `test_board` checks readable immutable history; `test_legacy_migration`
  > and `test_workshop_live_canvas` verify preserved strength and heard revisions.
  > No filing, novelty, belief, or ownership implementation was changed. Focused
  > checks: 3/3. Full runner: 73/75; only the permitted two failures.

  > **Prep B012 (9cb8782; candidate to close):** `game/workshop_canvas.gd::file` allocates a new card
  > with `revises`/`superseded_by`; migration tests assert preserved numbers. Check newest-first lists
  > and labels. Never mutate a version already heard by NPCs.

<!-- B013 · was in Section 1, from playtest 54875 -->
- **Defence moves stack every day.** They're keyed `def:<id>:<day>:<move>`, so the
  same plea ("look at the other one in the pair", "it's a lie") was counted again at
  each meeting (-0.03 and -0.025 per listener each time), while accusations fade about
  0.05 a day. One entry per move per nominee, refreshed and fading like accusations.
  [decided]

  > **Session verification 2026-10-25 (B013):** Native test_defence_repeats and shared
  > test_mechanics_defences verify stable cross-day identity, strongest complete hearings, and no
  > repeat stacking. Propose closure of the day-key sub-bug only. Full default runner: 73/75; only
  > permitted test_social/test_text_ui failures.

  > **Prep B013 (9cb8782; partial; stale diagnosis):** `sim/mind.gd::defend_self` now keys
  > person/scope/canonical hash without day. Verify refreshed hearing strength and repeats; the
  > separate shared-defence/alternative-choice work remains open, but deleting a day key is no longer
  > needed.

<!-- B014 · was in Section 1, from playtest 54875 -->
- **Free repeats.** A card the listener already heard is free once per conversation
  (`free_repeats`); the second repeat costs a question. Presenting costs a question
  unless the listener has already heard it, which is the rule the user wants, but the
  reply doesn't say so ("You've heard this from me already"), and the free repeat
  still re-runs the argument. Hollis's `present 119` was the second repeat and cost
  his last question with no explanation. When the earlier hearing was public, say so
  ("I heard you say that at the meeting"). [decided]

  > **Session verification 2026-10-25 (B014):** test_legacy_migration verifies public-hearing
  > acknowledgement, one free repeat, no repeated judge work or belief/trust/RNG change, and
  > second-repeat cost. Propose closure; no repeat accounting changed. Full default runner: 73/75;
  > only permitted test_social/test_text_ui failures.

  > **Prep B014 (9cb8782; partial):** `game/game.gd::_talk_command` already tracks per-conversation
  > `free_repeats`. Explain private/public earlier hearings while preserving the second-repeat cost;
  > migration tests should also confirm a free replay adds no shared effect.

<!-- B015 · was in Section 1, from playtest 54875 -->
- **Own gift, "ask about <gift>".** A holder who declines to own up falls through to
  "I couldn't tell you who the Archivist is" (`Social.answer_about_role`), which is a
  lie about their own gift. Use the refusal line ("That's not for me to say"). Dorian,
  day 1. [decided]

  > **Session 2026-10-25 (B015): implemented; closure proposed.** If the existing
  > disclosure roll declines, the final empty-answer wording refuses rather than
  > claiming ignorance about the holder's own gift. Chance, knowledge sharing,
  > question cost, and facts are unchanged; `test_fixes` covers declined disclosures.
  > Full runner: 73/75 passed, with only the permitted two failures.

  > **Prep B015 (9cb8782; open):** The own-holder decline branch in `sim/social.gd::answer_about_role`
  > can fall through to generic ignorance. Use a refusal without disclosing the actual gift; check
  > repeated-question wording too.

<!-- B018 · was in Section 1, from playtest 54875 -->
- **Repeated stonewalls.** Isolde's press and the following `ask night` got the same
  line and the same card (#96): two questions for nothing. A second identical refusal
  should escalate ("I told you already…") or cost no question. [decided]

  > **Session 2026-10-25 (B018): implemented; closure proposed.** Generic voices
  > now acknowledge a second same-night refusal (“I told you already”), scoped to
  > its audience and approved statement. Authored voices, question costs, refusal
  > facts, trust, beliefs, and RNG are unchanged. `test_dialogue` covers repeat,
  > new-night, other-listener, and unauthorized-context cases. Full runner: 73/75
  > passed, with only the two permitted failures.

  > **Prep B018 (9cb8782; partial):** `sim/mind.gd::whereabouts_refusal` uses dialogue memory, while
  > repeat costs live in `game/game.gd::_talk_command`. Test ask/press/ask sequences; wording variation
  > alone does not fix paying twice for identical information.

<!-- B019 · was in Section 1, from playtest 54875 -->
- **Missing and duplicate cards.**

  > **Session verification 2026-10-25 (B019):** Verified reticent whereabouts in
  > test_playtest_regressions and private/relay/public history in test_board. Added dated-sighting
  > and public-holder confidence checks. Propose closure of the listed card examples; spoken dates
  > were fixed in B020. No disclosure/trust implementation changed. Full default runner: 73/75;
  > only permitted test_social/test_text_ui failures.

  > **Prep B019 (9cb8782; partial):** `sim/mind.gd::answer_today` emits whereabouts cards;
  > `game/game.gd::add_card`/`_disclose` merge facts and disclosure history. Verify those first two
  > examples as closure candidates; keep dated window reports with chronology/wording work.

  - Lian's "Yesterday evening I was at home" (asked about yesterday evening) made no
    card; a stated whereabouts is a card even when they share nothing else.
  - Isolde's private Lamplighter claim made a card; her public claim at the meeting
    didn't update it. One card with a disclosure history (private, then public);
    going public lifts the confidentiality cost.
  - Constance's "I saw them out in the street from my window at night" reused card
    #84 on later days with no night named.
  [decided]

<!-- B020 · was in Section 1, from playtest 54875 -->
- **Wording.** [decided]

  > **Session 2026-10-25 (B020): wording fixed; closure proposed for these lines.**
  > Spoken sightings name their receipt's night; street reports remain street reports.
  > Vigil narration says “out on”; overview totals explicitly include the anonymous
  > counts; the cast says “location unknown”; vote buttons say execute/spare. Guarded
  > report openings no longer imply a preceding question. No evidence metadata or
  > decision formulas changed. The allowed failing false-Night-Watch consistency
  > case is still separate evil-story work and is skipped under this session's rules.
  > Focused checks: 4/4. Full runner: 73/75; only the two permitted failures.

  > **Prep B020 (9cb8782; mixed):** Check `sim/mind.gd::sighting_report`,
  > `ui/main.gd::_refresh_actions`, and `game/game.gd::_show_nomination`. Card dates already exist.
  > Distinguish spoken text, UI labels, and evidence identity; do not change mechanics just to repair
  > prose.

  - Night sightings in answers say "that night"; say which night (the card does).
  - A vigil "sees X moving through the Market"; with every block joined nobody passes
    through. "Out on the Market".
  - The town overview's "(1 more at wharf)" followed by "1 other out of sight" reads as
    two people. The cast list's "at Unknown" reads like a place name.
  - At a meeting, a speaker opened with "I will answer that much" with nothing put to
    them.
  - "vote yes / vote no" sits next to "present … for/against", which invites the wrong
    reflex. "Vote to execute / Vote to spare".

  > **Closure check (Claude, Oct 25):** Verified: all lines below fixed except the claimed Night Watch told "from my window", which stays open in BACKLOG (it is evil's fake-sighting wording, `Evil` line 888).

<!-- B030 · was in Section 2, deduction types -->
- **A watcher's report against the player's vigil of the same block and night**
  (Constance: "I watched the Market and saw Jory"; my vigil saw only Constance and
  Isolde) had no link. A false gift report is the strongest kind of lie.

  > **Session verification 2026-10-25 (B030):** Added the exact named-set mismatch to test_argue:
  > watcher present, an omitted person, and a different-night control. Propose closure of the
  > missing link; no judge, doubt, or effect weights changed. Full default runner: 73/75; only
  > permitted test_social/test_text_ui failures.

  > **Prep B030 (9cb8782; candidate to narrow):** `sim/argue.gd::_match_pair` now has vigil/watch and
  > omission branches. Verify the exact named-set mismatch, including a watcher present in the vigil;
  > native choices and shared Night Watch content must agree.

<!-- B034 · was in Section 2, deduction types -->
- **The totem has no adapter:** it should read "a Revenant is in play and lives on
  Chapel Hill", which crossed with an Archivist pair names one person.

  > **Session verification 2026-10-25 (B034):** test_workshop_card_adapters._totem verifies public
  > home/material candidates and shared delivery. Propose closure of the no-adapter report, not
  > revelation of the hidden owner. Full default runner: 73/75; only permitted
  > test_social/test_text_ui failures.

  > **Prep B034 (9cb8782; candidate to close):** `workshop/live_assessment.gd::activity_card` now
  > adapts totems; `tools/test_workshop_card_adapters.gd::_totem` checks public home/material
  > candidates and shared presentation. This is conditional role consistency, not hidden-owner
  > revelation.

<!-- B110 · was in Section 2, UI -->
- **Selected filter rows first.** On the case board, promote rows explicitly selected
  in the person/place filters above unselected rows; e.g. filtering for Agnes,
  Constance and Dorian puts those three first. Preserve predictable order within
  both groups and coordinate with all/any/exclusion and timeline layout.
  (Oct 21) [decided]

  > **Session 2026-10-25 (B110): implemented; closure proposed.** Explicit person
  > and place filters promote their rows through a stable partition; a selected
  > location promotes its block. No selection restores normal order. Card membership,
  > cell identities, pins, and any/all filter semantics are unchanged. `test_board`
  > checks every view and stable groups; `test_ui` checks actual filter wiring.
  > Focused checks: 2/2. Full runner: 73/75; only the two permitted failures.

  > **Prep B110 (9cb8782; open; layout batch):** `ui/case_state.gd::apply` filters cards;
  > `game/board_model.gd::layout` builds rows. Put selected-first ordering in shared row layout with
  > stable ties and pinned anchors; this is not only a list sort.

<!-- B036 (part) · was in Section 1, from playtest 54875: case-workshop feedback -->
- **Case-workshop feedback: the evaluator toggle.** (from "From playtest 54875: case-workshop feedback"; the entry's other bullets stay open)
  - The evaluator toggle is easy to flip unnoticed; the preview headline should say which
  model produced it.

## Closed earlier


- **Case 22485 quick fixes (Oct 25, Claude).**
  - **Breathstealer:** she must be out in a public place to use the ability; the
    target can be anywhere on the same block (`Evil.breath_target`). In 22485 Odette did
    it from her house on Chapel Hill.
  - **Claimed night roles keep their story** (`Mind.answer_night`): someone who claimed
    Lamplighter, Medium or Warden never answers "home all night" for a night their gift
    had them out. An evil bluff always tells the duty; a real holder tells it whenever
    they were actually out, and still says "home" truthfully if they weren't. The "home"
    branch used to run before the claimed-duty branches.
  - **Sleepwalker and Lovers** go only to holders whose role isn't a night-walking gift
    (`World._assign_secret_mod`).
  - **Approaches give a location card:** accepting an approach adds the same sighting
    card a normal visit gives.
  - **Belief refreshes have no placeholder target** (`Jury.refresh` clears it), so
    attention ranks cards neutrally and no "you're accusing me" check fires on whoever
    is first in the town list.


- **Player-nominated NPCs already defend themselves (verified Oct 21).**
  Player nominations call `Game._defend_pending` before voting, just as NPC
  nominations do. With `C.DEFENCE_MOVES=true`, this invokes `Mind.defend_self`;
  silenced nominees deliberately cannot speak. The idea-dump request is already
  implemented, so no duplicate open task is added. Any observed missing defence
  should be investigated as a reproduction-specific bug.

- **61251/25923 concrete fixes (Oct 20):** private card targets include the listener;
  speaking for their own claim acknowledges support and grants +0.03 trust once per
  fact, instead of pressing them. Supportive deductions are routed as defence too.
  Verified on current main Oct 21 (`_route_present`, `hear_defence`, private target
  picker); no new support feature needed. Daytime whereabouts produce attributed cards even
  when the speaker withholds other sightings. Publicly cited night sightings produce
  the same evidence cards as private testimony, including evil fabrications.
- **Disclosure consistency:** a Night Watch's withheld reading cannot be obtained by
  switching to whereabouts or person-specific follow-ups. Repeating old readings
  before withholding newer ones now says "the rest of my readings" when citing fear.
- **Secrets as evidence:** existing private, public-defence and gossip confessions
  carry secret metadata; linking a confessed personal secret with night movement
  offers a defeasible explanation. Marked-report support is wired for future disclosure.
- **Own knowledge and evil cover:** NPCs do not entertain another gift as their own
  identity; ordinary sightings can be on their route rather than only at their final
  destination. Evil cover cannot nominate or vote to execute its Demon. A Warden
  bluff may claim to protect a teammate, avoiding a metagame alignment tell.
- **UI and phrasing:** spent nomination button disabled with tooltip; blue X on homes
  of the dead without crime scenes; circular nominee portrait crop; consistent Clear
  filters hover/pressed styles. Alternative-explanation replies label a subsequent
  preferred suspect as a judgement about the whole case, not a trace-specific match.

Settled decisions, built work and parked levers, kept for the record.

- **Checked Oct 23 (54875 questions), working as built:** "are you the X?" already gives
  a right first guess a 50% chance of one extra disclosure tier (`answer_is_role`);
  "ask about X" for their own gift owns up at 0.15 + 0.2 × trust. Night walkers can be
  seen anywhere on their path: leaving home (from a neighbour's window or by someone
  out on that block) and at their destination (`_night_sightings` checks the whole
  path). The demon's night-3 kill of Agnes was the "hungry" temperament, not a plan to
  lower the vote threshold.

- **Evil voting to execute its own demon** (seen in 54875: Edda voted yes on Constance
  on Days 2 and 4). The played branch predated the 61251/25923 fixes on main ("Evil cover
  cannot nominate or vote to execute its Demon"); merged Oct 23. Re-check in the next
  playtest.

- **Oct 22: Lamplighter drop path order.** `_walk` now receives the completed lamp
  route before sampling a drop. Lamp drops can use public locations on all four
  blocks; ordinary walkers retain their shortest routes and one drop roll. Seeded
  route/drop checks cover both paths. No drop probability or inaccessible-home rule
  was changed.

- **Oct 19: relaying another's private reading** is gossip with the source unnamed ("Word reached me from the Seer"). See DESIGN, "The town meeting" (Citing reasons: relays).

- **Oct 19: shadow good self for evil,** steps 1, 2, 4 and 5 of docs/shadow_self_plan.md (step 3, rebuttals, is on hold in section 3). Evil's public acts follow its good self unless breaking cover beats caution; refined heat; daily scapegoat re-pick. See DESIGN, "Shadow good self".
- **Oct 19: Mediums,** a shared menu for real and fake: fake readings fit the dead's public record and claimed gift, frame only some nights, "nothing new" and empty answers for both. See DESIGN, "Mediums".
- **Oct 19: hints at the meeting and following up on them** ("ask why", confidences). See DESIGN, "Citing reasons".

- **Oct 19: meeting opinions cite only what the audience has.** Reasons carry their source; private readings become a hint or a reveal (see DESIGN, "Citing reasons").

- **Oct 18 quick-fix pass:** everything then in this section (see DESIGN, "History and measurements"; the full notes are in git history before Oct 20).
- **Deduction types built Oct 18:** Martyr facts in templates, the Martyr who doesn't die, pair with both proven good, Misread (Marked, red herring), suspicious, hiding a secret, secrets and evil roles as conclusions, builder headings; NPCs owning their own lies; fear as cover.
- **Day limit by town size:** settled, kept as is (6 days for 7 townsfolk, 8 for 10).
- **"Maybe" conclusions** [knob]: half the persuasion and half the trust consequences, if committed conclusions turn out too punishing. If used: "maybe" can't support further deductions or be cited in accuse/defend.
- **Initial general skepticism** [knob]: a lever to pull only if the early game gets too decisive.
- **"No gift" denials** [knob] (C.ALLOW_NO_GIFT_DENIAL, off since Oct 18): evil almost never bluffed it, so a denial was near-proof of good at the cost of the gift.
- **Playtest Notes 12553, done:** "I agree with X", "from my window", home on "was home" cards, pressure in the debug view, combined and excluding filters ("greta+night" / "-sighting"), clicking a timeline cell again clears it.
- **Timing within the night:** settled, not modelled (a night stays one instant).
- **Template gaps built Oct 18:** Martyr saves as proof of good; the chosen hanged with the Martyr standing; a pair reading naming two proven-good people; filed good / Marked / red herring deductions as template inputs; a Seer pair with one proven good.
- **Vigil deterrent:** tried and removed Oct 18 (it cost the bot's vigil catches). Offered vigils build trust only.
- **An open Warden: "I saw X out while I stood guard":** dropped Oct 19.
- **Oct 19: silenced NPC eligibility.** Silenced NPCs are excluded from player
  approaches and tavern gossip. They become eligible again when silence ends. (96773)
- **Oct 19: victim trace filter.** A victim's own night walk cannot supply the
  misleading trace at their cottage. Other passers still can; no balance tuning. (96773)
- **Oct 19: full-screen case board.** The grid fills the canvas. Cards & filters,
  Build case, and Profile start minimized and open as movable, resizable overlays.
  Opening or minimizing them preserves the board's pan/zoom and the working set;
  staging cards opens Build case, and Record theory opens Profile. The deduction
  tray also overlays the grid. Initial zoom waits for the visible layout to settle.
  Checked with rendered views and mouse drags; regression checks: 71 fixes, 28 social,
  and 63 UI checks passed on standard Godot 4.4.1. The UI test's existing synthetic
  card-drag preview and shutdown resource diagnostics remain.
- **Oct 19: case-board layout and filter follow-up.** Fixed recognized text filters
  resizing initially closed tools: filter chips/status keep a stable dock height,
  and overlay sizing waits for container layout to settle. Shared text, kind,
  person, place and any/all filters now live only on the main screen and apply to
  both the grid and Cards. Added the centered title and view tabs, filters with
  day/fit controls below, and a bottom-left dock for Cards, Build case, Profile,
  Notes and Roles, retaining the existing visual style. Timeframes have stronger
  separators and subtle distinct tints, darkest at night; morning/evening use
  sunrise/paler sunset icons. Statement, reading and accusation glyphs supplement
  role icons; no legend. In Statements, left-clicking a name only filters;
  right-click opens its profile, switches to another person, or minimizes the
  already displayed person's profile. Checked rendered layouts and panel mouse
  movement/resizing; 81 UI and 25 board checks passed on standard Godot 4.4.1,
  including recognized/misspelled filters before opening tools and profile toggles.
  The UI test's existing synthetic drag-preview and shutdown diagnostics remain;
  the rendered check completed without errors.
- **Oct 19: case-board UI phase 2.** Bottom rows now run from the grid to removable
  filter chips, the popup toolbar, then the deduction tray. Filter chips wrap in
  their own row without stretching the toolbar buttons; deductions expand beneath
  both rows. Renamed Cards to Card List, starting at its minimum width (340), and
  removed its action buttons. All three board windows use a visible flat line to
  minimize. A shared right-click menu on grid cards, list entries, tray deductions
  and profile card links offers Add to Deduction, Hide/Unhide, Find Links and Hints;
  deductions also offer Delete, with Unpin retained for pinned deductions. Actions
  target the clicked card; Find Links searches for links involving that card.
  Hidden deductions now respect Show hidden in both the grid and tray. Moved Show
  hidden after Clear filters and gave Clear filters a gold border. Verified 108 UI
  and 25 board checks on standard Godot 4.4.1, plus rendered layouts, the card menu,
  and panel mouse movement/resizing. The UI test's previously recorded synthetic
  drag-preview and shutdown diagnostics remain.
- **Oct 19: continuous social bars and town selection.** Learned social traits now
  display their actual scores, filling from the midpoint toward the value; 0.5 is
  a thin center marker. Undiscovered traits remain unknown. Privacy runs from Open
  Book (0) to Secretive (1), matching its actual score. Townsfolk rows have more
  padding, reserve only occupied role-icon slots, and elide long text inside the
  plaque. Living townsfolk show Location: followed by the visible location or
  Unknown, instead of falling back to their occupation. Circular portrait masks
  prevent artwork spilling past its frame; face crops were adjusted, including
  Hollis, Odette and Constance. Only townsfolk-panel clicks own the map highlight:
  select home, workplace, visible icon and known haunts; click again to clear, or
  another person to switch. Map hover, map clicks, profile changes and conversation
  focus cannot take it over. Night ward targeting remains available separately.
  Verified 25 focused town-UI, 108 existing UI and 71 fixes checks on standard Godot
  4.4.1, plus rendered town, portrait and trait-bar views. The existing UI test's
  synthetic drag-preview and shutdown diagnostics remain; rendered checks had no
  errors.
- **Oct 19: hidden-card fading and recent sightings** (`codex/ui-sightings-followup`).
  Shown hidden cards now draw at 42% opacity across board cards, place markers,
  pinned/tray deductions and text card lists, including staged cards. Cast-list
  locations now use "at". Asking about a person can add remembered sightings of
  that specific person from the current and previous two timeframes, keeping their
  original times and speaker attribution. Gossip controls willingness to share;
  the addition uses no extra question. Night reports require a disclosed walking
  gift and respect existing alibis/refusals; evil Night Watch claims reuse their
  approved fake report, and other night bluffs only repeat committed sightings.
  No new bluff generation or shadow-self decision changes. Each daytime phase,
  including the first morning and later dawns, automatically records people
  visibly working at their actual workplace as firsthand sighting cards and
  timeline markers. Repeated looks merge rather than duplicate observations;
  hidden idlers, dead people and night work are excluded. Verified 37 focused
  sighting checks, 110 UI, 25 town UI, 25 board, 89 fixes, 28 social, 102 shadow,
  138 dialogue and 20 dialogue-decision checks on standard Godot 4.4.1, plus
  rendered town, hidden-card and timeline views. The UI test's previously
  documented synthetic drag-preview and shutdown diagnostics remain.
- **Oct 19: shared text system, step 1** (`codex/text-term-registry`). Added a
  public display-term registry seeded from the cast, character colors, role
  descriptions and existing role icons. Stable person/role IDs carry optional
  color, icon and tooltip metadata; other term kinds can register through the
  same API. Matching returns original character ranges, preserves capitalization,
  supports possessives and Unicode word boundaries, and prefers the longest
  phrase. Ambiguous lowercase words such as medium/clerk require explicit role
  context; callers can limit eligible term kinds or opt out. Registry lookups
  return copies. No world/secret-role state is read. API and remaining steps are
  documented in `docs/text_formatting.md`. This is the registry/matching foundation;
  UI formatting and tooltips will be integrated in later steps. Verified 25 focused
  checks and a clean Godot 4.4.1 editor import.
- **Oct 19: shared text system, step 2** (`codex/text-formatter`). Added a formatter
  that covers original plain text with styled spans, preserving source ranges,
  wording and whitespace. A known speaker supplies the surrounding color; named
  characters override only their own spans. Parchment uses readable ink variants,
  and role spans carry public icon/hint metadata with configurable sizes and
  decorations. Overall opacity applies once to text and icons. An isolated native
  RichTextLabel adapter appends literal text, hints and inline images, preserves
  outer formatting contexts and falls back to readable text for missing icons.
  Original text can be reconstructed exactly from the spans. Extended the API
  notes in `docs/text_formatting.md`; game-panel integration remains step 3.
  Verified 24 formatter/adapter and 25 registry checks, a clean Godot 4.4.1 editor
  import, and rendered dark, parchment, faded, compact and literal-text samples.
- **Oct 19: shared text system, step 3 and entity styling**
  (`codex/text-log-profiles`). Names and roles are bold. Good role words use a
  reserved blue darker than Nisha's; evil roles use a reserved red, with ink
  variants on parchment. The speech log now enriches plain passages through the
  shared formatter, keeping speaker colors, portraits, headers, emphasis and
  clickable card references. Typed commands stay literal. Both profile panels
  enrich About, readings, disclosed claim headers, Their claims and About them;
  original times and private/public provenance remain visible. Role icons and
  wrapping paper tooltips supplement role words. Native role hints inside card
  links preserve left-click navigation and right-click card actions. Hidden
  profile entries use the shared fade. Matching font faces preserve the existing
  serif/monospace families when bold or italic. Updated the API notes. Verified
  27 registry, 26 formatter, 17 text-UI, 110 existing UI and 25 town-UI checks,
  including real mouse interaction through role hints and unchanged evidence/RNG
  state, plus editor import and rendered 1920x1080/1280x720 town, profile and
  tooltip views. Existing UI smoke-test drag-preview/shutdown diagnostics remain.
- **Oct 19: small inline icons on dark surfaces.** The shared formatter now carries
  its display surface into the renderer. Dark backgrounds use a cached warm
  light-ink version of each small inline icon, made by inverting luminance while
  preserving transparency; parchment keeps the original art. Processing happens
  once per icon/size on a small image copy, preserving source resources and the
  existing opacity behavior. Portraits and decorative log art retain their
  existing presentation. Documented the variant selection. Verified 29 formatter
  checks (including source/alpha preservation and separate caches), 17 live text-UI
  checks, editor import and rendered log/profile views on Godot 4.4.1.
- **Oct 20: text-system handoff; card extension deferred.** Added
  `docs/archive/text_system_handoff.md` with completed steps 1–3, API/integration hooks,
  remaining steps, existing verification and a resume checklist. Reviewed the
  board/tray/list renderers and documented fixed card heights versus font/line
  budgets, detail thresholds, zoom-dependent row geometry, input and caching
  concerns. Compared custom drawing, reusable native cards, a hybrid and a compact
  board/detail view. Linked the handoff from the API notes and deferred steps 4–5
  until card zoom/presentation is settled. Documentation only; no runtime changes.
