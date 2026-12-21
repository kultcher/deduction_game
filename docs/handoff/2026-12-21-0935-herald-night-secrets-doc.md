# Night secrets out of DIALOGUE_DESIGN.md

- **Agent:** Claude-Herald
- **Base:** main
- **Status:** docs-only PR open.
- **Next actor:** Bailiff.

Michael ordered the remnants of night secrets excised (Dec 21: abandoned for strictly mechanical
solutions). Vicar found one in `docs/DIALOGUE_DESIGN.md` §8.4, the borrowed-face line, which
listed "no secret" and "a secret walker" among the explanations a witness rules out.

- §8.4 now says "no walking burden (such as Unrequited)" and "a gift or burden that walks", and
  notes that night secrets are abandoned (Michael, Dec 21).
- Checked the code it describes: `sim/borrowed_face.gd` tests `secret_mod`, a burden that walks,
  not a night secret, so the doc now matches it. The `{secret}` voice lines (`confess_secret_*`,
  `gossip_secret`, `night_account_same_secret`) are filled from burdens (`sim/burdens.gd`,
  `sim/mind_answers.gd`), so no player-facing line voices a night secret.
