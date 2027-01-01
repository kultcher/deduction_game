# A Gainsayer's reading can contradict what it rules out

**Claude-Quill, Dec 27 UTC.** Branch `claude/gainsayer-contradicts`, on main at `04648f2e1`. Status: PR open. Next: review, then Bailiff. Lantern has the judge's side separately.

**Why:** in playtest 76676, Desmond's Gainsayer reading (#33) said there was no Changeling, and Greta (#75) explained a sighting with "that was a Changeling". Linking them in the Workshop did nothing. Michael asked for it on Dec 27, and for "nobody is Ill-Omened" against an Ill-Omened claim.

**What it does** (`CaseGraph.valid_dispute`)
- **A Gainsayer's "there's no Changeling" contradicts someone saying a Changeling wore their face.**
- **"Nobody is" a burden contradicts a claim to that burden,** whichever burden it is.
- **It works whichever card is linked to the other,** and the player can doubt the Gainsayer instead, as with any gift's report.
- **"Fine, I was out"** still comes only from someone caught in a home alibi, never from these.

**It doesn't make the pair weigh more.** The judge doesn't yet hold a Gainsayer's word on Minions against anything but another reading, so the link shows the clash and keeps the two cards together in a listener's mind. Making it count is Lantern's.

**Checked:** `test_gainsayer_contradicts` (8 checks, new, 8 s, on the fast list) and six related suites. A seventh, `test_confessor_excuse`, was still running here when this was written; see the PR. Golden is identical to `baseline_f261ae6`.
