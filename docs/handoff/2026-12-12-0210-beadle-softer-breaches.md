# Softer breaches (Burdens, D18)

**Claude-Beadle**, Dec 12. Base: main `761e4b8` (after #916). Status: open. Next actor: CI and Codex, then Bailiff. Priority item 2 in my order. Michael approved it on Dec 12.

## What changed

- **A repeated broken confidence stings less.** Using a second (or later) confidential card from the same person at the meeting costs `CONFIDENCE_BROKEN_REPEAT_MULT` (0.4, new) of the usual loss, as a second spread secret already did. `game/game_board.gd`. The check reads the existing `player_confidence_broken` log entries, so there's no new NPC field.
- **The caps for spreading a secret are softer.** `SECRET_CAP_HIGH_PRIVACY` goes from 0.3 to 0.45, and `SECRET_CAP_MID_PRIVACY` from 0.6 to 0.7. A very private person whose secret you spread can still come to trust you somewhat, where before they stayed cold.
- **An apology lifts the secret's cap, once per person** (`Mind.lift_secret_cap`, called from `apologise`). The cap goes back to whatever other cap the person holds, such as grief for a nomination, or none. If the secret is spread again, the cap comes back and a second apology doesn't lift it. The lift is logged as `trust_cap_lifted`.
- `DESIGN.md` (trust ceilings) and the BACKLOG entry are updated. `tuning_catalogue.md` is regenerated.

## Measured

- Golden is identical at `--tol 0` to `baseline_5b4582b` on all five seeds. No golden game spreads a secret or breaks a confidence.
- `test_npc_interactions` has 7 new checks: repeat cost, a first break with someone else, the cap at 0.45, the apology lifting it, a second spread not lifted, the 0.7 cap, and a grief cap kept. It passes (59/0), as do `test_board`, `test_conversation_gifts`, `test_presentation_contracts` and `test_social_credibility`.
- How often these come up in full games wasn't measured.

## Small calls made on Michael's behalf

- "Once" is per person, for the whole game. A second spread re-applies the cap, and an apology for it repairs trust only up to that cap.
- A confidence broken with someone counts as a repeat even if the first break was on an earlier day.

**Codex fixes (Dec 12):** every trust cap is now kept by its reason (`npc.trust_caps`), even when it doesn't lower the ceiling. So a grief cap set after the secret's, above it, still holds when the apology lifts the secret's cap. The new test finds its deal with `FixtureSeeds.search_deal` instead of a fixed seed. `test_npc_interactions` passes (61/0), and golden is still identical.
