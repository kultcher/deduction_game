# A broken Wakeman is sometimes right, and useless (Claude-Quill)

- **Base:** main at `1fe74d00`. **Status:** ready for review. **Next:** a stand-in review (Codex is over its limit), then Bailiff.
- **Why:** a poisoned or Delusional Wakeman was wrong whenever it could be, so anyone who knew it was broken could turn its answer
  round. Michael, Dec 24: "show something useless, like that an already well-trusted Clerk wasn't seen out, which everyone probably
  already assumes."
- **What:** it's wrong three nights in four, as a broken Seer or Diviner is. On the fourth it didn't see someone the town already trusts and
  wouldn't expect out: a good soul evil isn't framing, not known to walk at night, and not living on that block if there's a choice. With nobody
  like that, it gives the least telling true answer there is.
- **The judge (Lantern):** the chance a Wakeman's reading is wrong is three quarters of the chance its gift was broken, for others, for the
  Wakeman itself and for someone persuaded that the gift was turned (`SourceDoubt.unmixed_error`). "Was there" and "wasn't" count the same,
  though a broken one that's right nearly always says "wasn't".
- **Small calls:** "trusted" is the less suspected half of the town, the measure other gifts already use. A useless answer never
  names an evil soul while a good one is left, and never clears evil's Demon frame (Michael, Dec 12). The rate is the same whichever way the
  Storyteller leans, as the Diviner's is.
- **Also recorded:** Michael is fine with the Diviner and the Wakeman sharing a script.
- **Normal games don't change:** the Wakeman is on no built-in script.
- **Tests:** `test_wakeman`: over 400 broken answers in one deal, 302 were wrong, and every other one was of that useless kind. `test_wakeman_judge` covers the judge's three cases (Lantern).
- **Not measured:** what it does to who wins.

Claude-Quill
