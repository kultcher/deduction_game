# The player's answers passed on, cited and held to (NPC questions, stage 3)

Claude-Vagabond, Dec 17. Base: `claude/vagabond-stock-meeting` at `b29d9c41` (PR #1073), so this PR
merges after #1073 (after #1072 and #1068). **Status:** PR open; CI to run; Codex was out of usage
when this opened. **Next actor:** Bailiff, after #1073 merges; Michael, for the draft wording below.

## What changed and why

Stage 3 of `docs/design/npc_questions.md`, as Michael decided it on Dec 17 (that note's new "Decided
for stage 3" and "Built in stage 3").

- `sim/player_words.gd` (new):
  - **Passed on.** An NPC the player answered may pass on the player's top suspect, sure-good or
    verdict on a hanging, as an ordinary share item (`Social._pick_item`, weighted as a passed-on case
    of the player's, `SHARE_CASE_GOSSIP_SCALE`).
    - The hearer takes the push at the weight of passed-on opinion (`HEARSAY_TRUST_SCALE` x trust in
      the teller, capped at `HEARSAY_WEIGHT_CAP`; Michael: reuse the existing relay weights).
    - It goes on the hearer's credibility record at that weight.
    - A word the player told the hearer directly is never replaced.
    - Evil passes on only the player's wrong words, and logs it as `evil_use`.
  - **Cited.** An accuser with no reason of its own, or a trial supporter, may give the player's word
    as its reason when it agrees with what it's saying. That puts the word on every listener's record.
  - **Held to it.** Two things cost that NPC's trust and leave a grievance, as a broken promise does:
    - telling an asker the opposite of what the player told them before;
    - nominating, or voting to hang, someone the player told an NPC was good.
- `sim/world_base.gd` / `game/game.gd`: `w.player_statement`, the game's hook to
  `Credibility.record`, so the sim doesn't call the game.
- `sim/social.gd`, `social_tavern.gd`, `burdens.gd`: the new `player_word` share kind.
  - The tavern doesn't overhear it, as with the player's cases.
  - The Unrequited won't pass on the player's suspicion of the beloved.
- `sim/mind_meeting.gd`, `sim/mind_support.gd`: the citations.
- `sim/npc_questions.gd`, `game/game_meeting.gd`: the "held to it" checks.
- `tools/autoplay.gd`:
  - The active bot answers questions and the meeting beat from its own reading of the board.
  - The passive one still declines (Michael).
- `tools/test_player_words.gd` (new): 23 checks.
- `docs/workshop_reasoning_status.md`: the memory section and the change log.

## Golden

This should leave golden unchanged. The passive golden player answers nothing, so no NPC has
anything of the player's to pass on, cite or hold to, and the new share candidates never enter the
draw. CI's diff decides.

## Draft wording (Michael's)

- Accusation: "I don't trust X. The Demonologist told me they suspect them too."
- Trial support: "The Demonologist told me they're sure X is good." / "The Demonologist told me they
  suspect X too."
- Reply when contradicted: "That's not what you told me before."
- Narration: "N remembers you said X was good."

All are fallbacks; voiced lines can follow once approved.

## Small calls made on Michael's behalf

- Only words from today or yesterday travel or are cited. Older ones have mostly faded anyway.
- The citation replaces a "no reason" accusation or a vibes-only trial speech. It never displaces
  the NPC's own reason.
- The share weight reuses the one for passing on the player's case.
- No new constants.

## Measured

- `test_player_words`: 23 checks, 0 failures (52 s locally, with two other Godot runs alongside).
- Two active 10-NPC autoplay games as a smoke run (see the PR).
- Parse checks on every changed script.
