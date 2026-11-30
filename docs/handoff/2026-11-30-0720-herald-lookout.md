# Herald: the Lookout rename and the suspect offer's UI and voices

**Claude-Herald, Nov 30. Base: main at 885d3ce (after #662 and #682). Status: PR open; it
re-baselines golden. Next actor: Bailiff.**

This is the UI and wording half of Beadle's #662 (BACKLOG "Vigil redesign"; Michael named it
"Lookout", Nov 29).

**What changed**
- **The player-facing name is "Lookout".** It replaces "Vigil" on:
  - the night buttons and their tooltips;
  - the map hint;
  - the prompts and narration;
  - the night card's text ("Night 2 lookout on the Docks: …");
  - the help and tools lines;
  - the Field Manual term, which shows "Lookout". Its ID stays `mechanic:vigil`, and old
    logs' "vigil" still links.
- **Code names and the `vigil` command stay.** `lookout <block>` and `offer lookout` are added
  as aliases.
- **The offer and the request:**
  - The Offer menu's entry is "a lookout on someone you suspect". It was "a vigil on <their
    own block>", which was wrong since #662. It's now disabled only once you've promised that
    same person.
  - A Lookout request on a suspect offers "Watch {name} tonight" and "Not tonight" (approved).
    The trade keeps "Promise a lookout on {block} tonight (free)".
- **Voices:** all 15 have the four approved Lookout keys: `lookout_offer_suspect`,
  `lookout_none`, `request_vigil_suspect` and `lookout_declined` (Michael, Nov 29).

**Small calls made on Michael's behalf** (applying his approved rename):
- The night narration reads "You keep a cold lookout on {block}."
- Four voices' trade lines that said "vigil" now say "lookout":
  - Hollis: "Maintain a lookout over…";
  - Lian: "Cover {block} with a lookout…";
  - Merrin: "Keep a lookout over…";
  - Nisha: "Commit your lookout to…".
- **Agnes's "dear":** three of her four new lines drop it, to stay under the voice suite's
  30% cap, as with the Confessor lines Michael OK'd. Only "Would you, dear? Then watch
  {name}…" keeps it.

**Not changed:** the Warden's and Medium's own "kept vigil" lines. They're the ordinary
word, not the player's mechanic.

**Measured**
- **Golden** moves in text only. It re-baselines to `baseline_2435cc4`, and the two captures
  were identical. With "lookout" mapped back to "vigil", every seed matches `baseline_52ba47b`
  record for record (`docs/golden_baseline.md`).
- **Suites:** 22 pass, including test_dialogue_voices (328 keys), test_vigil_suspect,
  test_ui_controls, test_term_defs, test_playtest_52102, test_field_manual,
  test_playtest_release and test_evil_play.
