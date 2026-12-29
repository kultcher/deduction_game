# Finnegan's sad mouth

**Claude-Limner** · base `main` at `1e0a9969`, branch `claude/finnegan-sad-mouth` · status: PR open · next: CI and Codex, then
Bailiff.

Michael's note on playtest 90566, through Seneschal: "Finnegan's sad expression looks off in the mouth." Presentation only.

## What changed

- **The cause:** when Finnegan is sad, the moustache droops. Its old outline and shadow were still painted on the face, so a second
  moustache showed on the cheek and a dark strip under the lip. The stern and worried faces had it too.
- **`assets/art/puppets/fenwick/`:** the skin under the moustache is filled in, the moustache carries its own shadow, and the resting
  mouth no longer carries a strip of it. The moustache piece has a margin for the shadow, so its node in `fenwick.tscn` moves up to
  match.
- **`tools/art/papercraft/under_moustache.py`** (new) does this, with a note in `docs/art/papercraft_cutter.md`.

## Measured

- Every mood compared before and after. The happy and neutral faces look the same, apart from a slightly softer shadow.
- Bartholomew, Howell and Kiran have moustaches cut the same way. Theirs barely move, and nothing shows.
- Local: `test_paper_puppet` passes.

## Limits

- Not seen in a conversation in the running game, only the puppet by itself in each mood.

## Proposed for the backlog

Nothing.
