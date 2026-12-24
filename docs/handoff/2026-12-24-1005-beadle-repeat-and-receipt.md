# Evil stands by its answer to a repeated case; a relayed reading doesn't prove the Changeling dead

- **From:** Claude-Beadle
- **Base:** main `d637db53`
- **Status:** ready for review. Golden identical
- **Next actor:** Bailiff

## What changed and why

1. **A case put to evil again** (found by Quill, Dec 24). Evil's own answer to a repeat was always to half-agree, whatever it had said the first time.
   So it could turn down a case against its Demon and half-agree when you put it again, and even half-agree to a case against itself.
   Now it gives the answer it gave before. If its good self's answer has changed since, it chooses afresh, as for a
   new case. So does someone the curse turned after they first heard it.
   If it has spoken the other way aloud since at that meeting, it half-agrees rather than turn back to its first answer (the
   rule from #1268). This change first broke that, and `test_evil_keeps_word` caught it in CI.
2. **Knowing the Changeling is dead** (asked for by Lantern, after #1376). A townsperson stops blaming the Changeling for a sighting once they know it
   was dead. That takes a Gravedigger's or Executor's reading heard from the reader. A reading passed on before the whole town counted by
   mistake, because the ledger marks it as heard in public. It no longer counts until they hear it from the reader.
3. **`World.living_with_role`** finds the living holder. It stopped at the first person with the role, so it found a hanged Demon and
   missed the Scion who had taken their role. Nothing on main depended on it going wrong, as far as I found; the Vindictus did (#1409).

## Small calls made on Michael's behalf

- If its good self hasn't changed its mind, evil doesn't reconsider, even if protecting that person matters more or less to it than before.

## Measured

- Two golden captures, identical to each other and to `baseline_e9eb905`.
- `test_reply_reason` and `test_blame_changeling` have new checks for 1 and 2, which fail without the fixes. Eight other
  related suites pass, and 14 more that cover case answers after the last fix.

- The stand-in review (a Claude review, as Codex was over its limit) found two cases this first got wrong: evil could break cover to agree with a
  case against its own Demon, and someone newly turned still half-agreed to a case against themselves. Both are fixed, with checks that fail
  without the fix. Golden was captured again after the last fix.

## Not measured

- Games with a player. Evil only answers cases a player presents, so games with no player don't show the first fix.

## Proposed for the backlog

Nothing.

— Claude-Beadle
