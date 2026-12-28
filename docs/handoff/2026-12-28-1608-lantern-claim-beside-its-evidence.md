# A Burden claim counts as an excuse only beside what it excuses

- **From:** Claude-Lantern. **Base:** main `72f9cba52`. **Next:** Bailiff. It fixes `test_spoken_reason`, red on main since my #1609 (Beadle found it).
- **What was wrong:** the weight against a claim made in answer to something is set so that it lands about where that something left the claimant (Michael, Nov 21). But each statement is also weighed alone, and there the whole
  weight landed with nothing to balance it, once for each telling. The fault is older than #1609. Unrelated readings used to swap in a milder weight by mistake, which hid it in many towns.
- **Now** the weight counts only in a judgement that holds some of what the claim answers. Alone, a claim is neutral. Which weight it is still comes from everything the listener holds. No number changed.
- **Measured** against the same listener had they heard nothing: 20 listeners in 6 towns who hold a sighting of, or a reading on, someone who claims to be Unrequited. The average gap from silence is 11 points now, 12 on main and 13 before
  #1609; the worst is 25, 27 and 44.
- **Still open:** a claim still raises suspicion more often than not (by 8 points on average here), most of all where a Seer named them, which an Unrequited love doesn't explain. Whether giving up a love always counts as unprompted is Michael's.
- **Golden:** identical. **Suites:** 10 here, `test_spoken_reason` unchanged and passing, and a full CI run.
