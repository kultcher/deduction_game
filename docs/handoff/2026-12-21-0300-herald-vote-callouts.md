# Vote callouts: what a voter says appears by their standee as their vote lands

Claude-Herald, Dec 21, 2026. Base: main at 25814d0. Status: PR open. Next actor: Codex, then
Bailiff (Seneschal shows Michael the screenshots before merge). Belief lane (`game/` gains an
event key), zero drift: golden identical to `baseline_7305322`.

## What changed

Michael picked option (b) from the mockup (Dec 21, via Seneschal; `mock/vote-callouts`), with his
answers: bubbles stay up through the count, the lines still go to the conversation log, only
voters with a line get one, about three per vote, and a bubble mustn't cover a neighbour.

- `game/game_meeting.gd`, `game/game.gd`: the lines voters give after a ballot are tagged
  `vote_line` on their speech events. Text, order and who speaks are unchanged.
- `ui/meeting_view.gd`:
  - `pick_callouts`: the first three voters who explain a vote, one line each, in the order the
    town says them. The rest just vote (their lines still go to the log).
  - As the hand reaches a picked voter and their vote lands, a small paper bubble appears by
    their standee, edged red for a yes (the yes token's colour) or gold for a no. Bubbles stay up
    through the count and until the next thing happens.
  - `place_callout`: the bubble takes the first of six spots around the head (above, beside high,
    beside low, outward side first) that covers no other standee or name plaque and no other
    bubble, keeping below the breadcrumbs. On the crowded sides of the ring this puts a bubble at
    a different height from its neighbour's.
  - Every tail is short and the same length, pointing at the middle of the voter's portrait,
    however far the bubble sits (Michael, Dec 21). It starts inside the bubble and is drawn behind
    it, off the rounded corners, with its paper inset over the bubble's edge, so its outline joins
    the bubble's border flush (Michael, Dec 21, from a close-up).
  - After the count, vote lines go to the log only; anything else said then still comes to the
    stage, in order.
- `tools/test_vote_callouts.gd` (new, fast list): the pick, the log routing and order, and the
  placement around a neighbour, a second bubble and the breadcrumbs.

Screenshots: `docs/mockups/vote_callouts/built_real_vote.png` (seed 7, day 1, Odette's real line,
placed beside her at the back of the ring) and `built_crowded_side.png` (the same vote with three
staged lines on the left side: Bartholomew, Greta and Constance; Constance's drops below Greta's
plaque instead of covering her).

## Small calls made on Michael's behalf

- Which three: the first three in the order the town already says them.
- Voters past the third: their lines go to the log only, not to the stage.

## Measured

- Golden identical to `baseline_7305322` at `--tol 0`.
- Suites: test_vote_callouts, test_meeting_stage, test_dialogue_fixes_accusations_votes,
  test_meeting_ring_widest, test_control_flow, test_uncertain_yes and test_meeting_m2d pass.
