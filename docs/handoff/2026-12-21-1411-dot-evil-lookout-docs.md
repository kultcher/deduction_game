# Core docs: evil strategy and Lookout

**Base:** main `4bcebfa5c5c43d4a244c1b14a3753dc0396e0d52`
**Updated base:** main `e35950e76f43b0fe509d8d262d90fb4dbdd4fc8e` (Dec 22 daily pass)
**Status:** Docs only, ready for review.
**Next actor:** CI/Codex, then Bailiff.

## What changed and why

- Document the Demon and Poisoner's shipped threat heuristics (#1180, #1187, #1199, #1206), the Lamplighter's claim-based false counts (#1198), invented relays from the dead (#1209), and the planted-sighting cooldown and resident preference (#1226).
- Record the named stay-home Lookout result (#1201), the bounds on player-facing conversation relays (#1191), and the visible vote explanations (#1204).
- Night-secret removal and speed review changes are already documented (#1227, #1179). The walking corroboration, quiet-night bluff and Night Watch split now have shipped DESIGN text from Vicar (#1243, #1246, #1254, #1259); preserve it and update the narrative.

### Dec 22 follow-up

- #1234 and #1224: contested late relays, one version per listener, and no confirmation trust merely for echoing a hanging.
- #1238/#1249: the revised movement model, credibility-scaled Lookout, Confessor possibility and broken watch-list handling. #1252 repairs the false-vouch likelihood; #1262 enforces hard deal restrictions in grouped worlds.
- Preserve the shipped evil decisions, and describe staged quiet nights, walking-claim backing, and the Night Watch split in the narrative. #1248 keeps spoken verdicts consistent and protects team-shielding lies; #1261 corrects evil's public estimate after a curse.
- #1239 clarifies what the sigil proves. #1240/#1241 document when the reveal can show the completed influence estimates. No open proposals treated as shipped.

## Measured

Cross-checked merged PRs and the pinned source. Only Markdown changed; no gameplay suites or golden captures run.
