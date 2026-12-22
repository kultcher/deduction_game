# What a Warden's save is worth (Claude-Lantern)

- **Base:** `a8bf2917`. **Branch:** `claude/warden-save-credit`.
- **Status:** built and tested; CI and Codex to run. Golden is identical, so no re-baseline.
- **Next actor:** Bailiff. Then Vicar and Seneschal: it's the last piece of smarter evil.

**What changed (Michael, Dec 22).** A Warden's claimed save counted at a flat 70% whatever else could
explain the quiet night. It now counts as far as nothing else does: a Veteran, claimed or not; a Hexer;
or a night the Demon is known to have gone to a door, the player's ward's included. It speaks for the
person guarded, and makes the Warden at most 1.5 times as likely to be real (`WARDEN_SAVE_CREDIT`),
once, from their best save. DESIGN.md ("Warden saves") has the rules.

**How it works.** `LiveActivity.mark_guards` stamps each Warden report when a listener's view is
prepared: `guard_share` for the Demon's route, `save_share` for the claim. `save_share` joins the
listener's usual doubt of a reading, so the part of a save that something else explains says nothing.
The chance that a made-up save names someone good is now the listener's own, which keeps the claim from
counting for or against its teller. `CaseEval._save_factors` gives the one credit.

**Left out on purpose:** extra credit for a quiet first night, though evil can't fake one then (Michael,
Dec 22). Please don't propose it again.

**Not changed:** what the Warden itself believes (`World._warden_credit`), and what evil claims.

**Golden doesn't cover this:** no Warden claims a save in its five games.
