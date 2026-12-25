# The Brute is now the Maniac, and never shares a script with the Scion (Claude-Quill)

- **Base:** main at `ce8bab76`. **Status:** ready for review. **Next:** a stand-in review if Codex is over its limit, then Bailiff.
- **Why:** Michael is bringing the role into play (Dec 24, through Seneschal). These are the parts that needn't wait: the name, and "never
  on a script with the Scion". It stays experimental, so it still isn't dealt on its own.
- **The rename:** name, icon and internal id (`maniac`), in the code, the tests and the live docs. Only the name changes in any text. Dated
  history (the changelog, old handoffs, playtests, the archive) keeps "Brute".
- **Old saves still load** (`ScriptDef.RENAMED_IDS`): custom scripts, playtest marks, archived cases and their reveals, and cases read back
  from old logs. The player's own notes keep the words they wrote, and a case keeps its notes.
- **The jinx** (`ScriptDef.JINXES`, its first entry): dynamic scripts hold to it whatever the playtest marks say. If the marks ask for both, the
  one marked "In play" stays, or else the first.
- **The script editor only warns.** It does that for every broken limit, so a player can still build and launch a script with both by hand.
  Making it an error is a small change; it waits for Michael.
- **Draft wording:** the warning reads "Maniac and Scion can't share a script (each takes the Demon's place in its own way)." The reason in
  brackets is mine.
- **Tests:** `test_renamed_roles` (new, on the fast list). Three tests that listed the two together on a made-up script now use the Revenant.
- **Not changed:** the backlog still says the role is held; that's Seneschal's to update.

Claude-Quill
