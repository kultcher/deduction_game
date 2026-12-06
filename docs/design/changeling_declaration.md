# A player declaration for the Changeling (options)

**Status: decided by Michael (Dec 6, 2026), as recommended; see section 10. On hold (Michael, Dec 6, later). Nothing is built.** Written by
Claude-Vicar. It goes with [changeling.md](changeling.md) and the playable mock (#769,
`mock/changeling`).

## 1. The problem

With a Changeling on the script, any night sighting might be its stolen face. The mock's judge
gives every sighting that allowance, scaled by the chance a Changeling was dealt. So even a
proven lie about yourself softens: roughly 1 in 30 times, it was the face. Night sightings, and
the reaction to a lie about yourself (`lied_about_me.md`), lose some of their force on any
script that lists a Changeling, whether or not one is in play.

**Michael's idea (Dec 6):** a declaration, like the demon-type one, that lets the player steer
the town's focus. Saying "there's no Changeling", or naming it, makes sightings and proven lies
strong again, at the risk that the player is wrong and leads the town astray.

## 2. What exists: the demon-type declaration

On a script with both a walking Demon and a Hexer (DESIGN.md, the town meeting; #131):
- **What's declared:** `declare walker` or `declare hexer`, at the meeting, once a day.
- **NPCs don't judge it.** Every view weighs the evidence as if it were true.
- **Before a declaration,** the judge uses a mix of both.
- **The first declaration is free.** Each change after it costs 0.1 credibility with every living
  NPC (`Trust.CRED_DECLARATION_CHANGE`), and stays in their dawn track-record check.
- **A script with only one kind starts declared.**

The Changeling fits the same shape: it's a script-level unknown that changes how evidence
should be read.

## 3. What is declared

**Option A: present or absent (recommended to start).**
- "A Changeling walks among us" or "There is no Changeling".
- **Before a declaration:** the judge keeps the mock's default, a face allowance scaled by the
  chance a Changeling was dealt.
- **A script without the Changeling starts declared "absent",** so nothing changes for most
  cases.

**Option B: naming it.**
- "X is the Changeling."
- On its own, a name says little about sightings: the Changeling is never seen as itself, and
  any face could be worn.
- **It becomes strong only with the "faces it met that day" weakness** (changeling.md 3.1).
  Once a Changeling is named, a sighting of someone it met that day keeps the face allowance,
  and every other sighting is full strength.
- **Without that weakness,** naming is just an accusation, which a case and a nomination
  already cover.
- So B is worth building after 3.1, as a second form of the same declaration.

**Option C: "that sighting was the face".** The player vouches that one particular sighting
was false. It isn't needed: a Lookout that saw someone stay home already makes a card that
says so.

## 4. What it does to NPC beliefs

Two ways to weigh it:
- **(a) Taken as true, as with the demon type:**
  - **"absent"** sets the face allowance to zero, so sightings are full strength, and a proven
    lie about yourself is certain again (only the Confessor's summons still softens it);
  - **"present"** sets the allowance at the full "a Changeling is certainly dealt" value.
  - It's simple, consistent with the existing declaration, and makes the player's call matter.
- **(b) Weighed by the player's credibility with each NPC:** the allowance moves towards the
  declared value as far as that NPC believes the player.
  - It's gentler, and avoids the whole town swinging on one word.
  - But the town reads evidence in different ways, and the player can't tell how far a
    declaration took.

**Recommendation: (a),** the same as the demon type. The "NPCs aren't sheep" guardrail is about
votes and accusations. A declaration is a framing the player chooses and pays for if wrong, and
it already exists in this form.

**What it doesn't touch:**
- what NPCs saw;
- the Lookout, which always sees the real person;
- the Monitor and the Lamplighter, which read the real walker.

A declaration only changes how a sighting is weighed.

## 5. The cost of being wrong

1. **The game's own cost.** A wrong "absent" lets the town hang an innocent on a stolen face. That
   costs a day and a life, and it's explainable in the grim reveal. This is the main cost, and
   it needs no rule.
2. **Changing your mind:** the existing credibility cost for a change (0.1 with every living
   NPC), reused, with no new constant.
3. **Being shown wrong** (optional, a new rule):
   - **Signs that disprove "absent":**
     - a Gravedigger or Executor reads a Changeling;
     - an Archivist names one;
     - someone is seen on two blocks at once;
     - a Lookout proves someone home on a night they were "seen".
   - **What happens:** the declaration lapses back to undeclared, and the player loses more
     credibility than for a change.
   - **Caveat on the Lookout proof:** a lie can explain it as well as a face. So it should count
     only once a lie is ruled out, or the rule should rest on the harder proofs.
   - **Recommendation:** start without this rule. Let 1 and 2 carry the cost, and add 3 if
     playtests show players declaring "absent" with no risk.

## 6. Fit with the other declarations

- **Make the two one general mechanic, "the town's working assumptions".** One meeting action,
  one panel, and the same rules: once a day, the first free, changes cost credibility, and a
  script that can't have the unknown starts declared.
- **Today it would hold the Demon's kind and the Changeling.** Later it could hold any other
  script-level unknown that changes how evidence is read, such as a moving source of silence
  from the Breathstealer notes.
- **This follows the guardrail "general mechanics over per-role special cases".**
- **The Workshop could grade a case under the current assumptions,** as it does for the demon
  type, so the player sees that a case rests on "no Changeling".

## 7. NPCs and the declaration

- **NPCs don't declare,** as now.
- **An NPC excuse (Beadle, later):** an NPC caught by a sighting can say "it must have been the
  Changeling", like "perhaps the Confessor called me". It's only usable while "present" or
  undeclared, and it's a lie when evil uses it. That gives evil a reason to want the
  Changeling "present", and gives the player a reason to declare "absent" when sure.

## 8. Who would build it

- **Lantern:** the face allowance set by the declaration in the judge and in
  `SourceDoubt.innocent_share_of_claim`, alongside the existing demon-type switch.
- **Herald:** the meeting action and the assumptions panel, and the wording, for Michael.
- **Quill:** grading cases under the current assumptions in the Workshop.
- **Beadle:** NPC reactions, and the "it must have been the Changeling" excuse (later).

## 9. A related point for Michael

The mock's `CHANGELING_HONEST_SHARE = 0.8` is estimated from measured counts of false faces
against invented sightings in bot games. That's the kind of measured evil rate the Nov 30
principle ("NPCs don't know how the game is played") says to avoid. A rules-based figure
would fit the principle better. For example, it could come from one face a night among the
living, as the deal chance already does. This is Lantern's to weigh, and the exception would
be Michael's.

## 10. Decided (Michael, Dec 6)

1. **Option A to start:** present or absent. Naming the Changeling (B) comes after the "faces it
   met that day" weakness.
2. **NPCs take the declaration as true,** as with the demon type.
3. **No "shown wrong" rule for now.** Add it only if playtests show players declaring at no
   risk.
4. **One mechanic, "working assumptions":** merged with the demon-type declaration.
5. **`CHANGELING_HONEST_SHARE` (0.8) is replaced by a rules-based figure.** Lantern is
   reworking it.

**Who builds it** (section 8): Lantern leads (the judge and the lie-about-me share), with Herald
for the merged meeting action, panel and wording, and Quill for grading cases under the
assumptions. Beadle's "it must have been the Changeling" excuse comes later.
