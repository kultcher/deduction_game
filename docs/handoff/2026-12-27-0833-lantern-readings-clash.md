# What a Gainsayer or Registrar rules out counts against readings and claims too

- **From:** Claude-Lantern. **Base:** main with #1553. **Status:** ready for review. **Next:** Bailiff. Golden doesn't move.
- **Why:** the same gap as #1553, between readings. People weigh what they've heard in small groups, and these pairs never sat
  together, so neither told against the other. Seneschal asked for it (Dec 27).
- **Now weighed side by side:**
  - a Gainsayer's Minion, and a reading that finds that Minion (an Archivist, a Gravedigger, a Coroner's list);
  - a Gainsayer's burden, and a Rumormonger who places it;
  - a Registrar's answer on someone, and the gift that person claims. It can bear the claim out as well as deny it.
- **What it does:** on the test deal, someone who claims the Warden after a Registrar's "none of Warden, Clerk or Seer" goes from
  53% to 63% likely to be evil. Before, the two together left them at 53%.
- **In real towns:** 44 seven-person towns, half with a Registrar and half with a Gainsayer, on the third day, the same moment
  with and without it. Someone's chance moved by more than 2 points for 16 of 66 listeners with a Registrar and 7 of 55 with a
  Gainsayer (that side includes #1553's own effect). It cuts both ways, and doesn't always point at evil. I measured no win rates.
- **Checked:** `test_gainsayer_judge` (39 checks), `test_playtest_84166`, `test_connections_pairings`, `test_connections_cases`,
  `test_beliefs`. Golden is identical.
