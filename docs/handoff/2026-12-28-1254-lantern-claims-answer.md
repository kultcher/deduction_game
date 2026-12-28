# A Burden claim answers only a reading that's about the claimant

- **From:** Claude-Lantern. **Base:** main `5242b220f`. **Next:** Bailiff.
- **Found by Beadle,** tracing why some people are suspected more after they give up an Unrequited love.
- **What was wrong:** a Burden claimed after a reading that points at the claimant counts for less, as a convenient excuse (Michael, Nov 21). A Clerk's "one of Edda and Nisha is the Sexton" counted
  as pointing at Hollis, because clearing two people makes everyone else a little likelier to be evil. A Seer's "no" and a Dowser who found nobody did the same.
- **Now** the reading has to name the claimant or, naming nobody, the block they live on (a Veteran's attacker).
- **Checked:** six checks in `test_burden_unrequited_walk`, three of which fail without the fix. 8 related suites pass.
- **Golden:** identical on all five seeds.
- **Not covered:** whether giving up a love should always count as unprompted. That's Michael's, through Seneschal.
