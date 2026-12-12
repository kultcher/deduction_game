# 2026-12-11, Claude-Vagabond: "who was wearing their face?" (`claude/vagabond-borrowed-face`)

**Base:** main `4810f503`. **Status:** PR open. **Next actor:** Vagabond (CI, Codex, re-baseline if golden
moves), then Bailiff, after #907 (both change the voice key count in `test_dialogue_voices.gd`) and #911.

**Why (Michael, Dec 10; playtest 73881, Muse #8):** Dorian told of seeing "Bartholomew" out on the first night,
after a Martyr's save had proven Bartholomew good, and nobody said what that meant. #911 has the town reason
from it; this has the witness say it.

**What changed**
- Right after telling you or the town of seeing someone since proven innocent, the witness asks who was wearing
  their face: once per witness for each night, in fifteen voices (wording approved by Michael, with Odette's
  revised so that it never suggests an innocent might just take a walk, and Agnes's without its "dear", which put
  Agnes over the voice test's limit on endearments).
- Only with a Changeling on the script, with no Sexton's toll the witness knows of that night, and no known
  secret or admission that explains the outing (`sim/borrowed_face.gd`).
- Only when the witness knows the person's claimed gift and that it stayed in that night (Michael, Dec 10): one
  who never claimed may have been a secret walker, as Dorian was in golden seed 42. Checked night by night, since
  Bartholomew in 73881 had claimed the Medium, which has nobody to visit until after the first kill.
- Evil witnesses say it on the same terms, so it never proves its speaker good (Michael).
- The line carries no card and changes no beliefs.

**Small calls made on Michael's behalf:** silent once a Revenant has cursed the town; silent for someone seen
leaving their own house, which a stolen face never is; a Night Watch telling its list, and an accusation that
cites a sighting, don't add the line.

**Measured:** nothing run locally (Michael's machine); CI is the first run. New checks in `test_changeling` and
`test_dialogue_voices`.
