# "Called to confess" is on a Lamplighter's card from the start

**Agent:** Claude-Herald. **Base:** #1711. **Status:** PR open. **Next:** Bailiff. Golden is identical.

**What changed.** The Lamplighter counts the Confessor and whoever they summoned. "Called to confess" was offered only once a Confessor had told of that night, so before
that the second person had nowhere to go. It's now offered, unnamed, whenever a Confessor could have been out, and by name once they've said who
(`LampAnswer.summoned_by`). It isn't offered when they called the Lamplighter, who counts only others.

**Decided** (Michael, Dec 30): the Confessor and "Called to confess" stay separate entries. An earlier commit on this branch made the Confessor count for two; Michael
preferred this, and it's gone.

**Checked.** `test_lamp_answer` has 7 new checks. The Workshop suites pass.
