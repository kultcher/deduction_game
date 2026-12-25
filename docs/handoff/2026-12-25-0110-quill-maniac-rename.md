# The Brute is now the Maniac, and never shares a script with the Scion (Claude-Quill)

- **Base:** main at `6c7f8cd7`. **Status:** ready for review. **Next:** a stand-in review if Codex is over its limit, then Bailiff.
- **Why:** Michael is bringing the role into play (Dec 24, through Seneschal). These are the parts that needn't wait: the name, and "never
  on a script with the Scion". It stays experimental, so it still isn't dealt on its own.
- **The rename:** name, icon and internal id (`maniac`), in the code, the tests and the live docs. Only the name changes in any text. Dated
  history (the changelog, old handoffs, playtests, the archive) keeps "Brute".
- **Old saves still load** (`ScriptDef.RENAMED_IDS`): custom scripts, playtest marks, archived cases and their reveals, and cases read back
  from old logs. The player's own notes keep the words they wrote, and a case keeps its notes.
- **The jinx** (`ScriptDef.JINXES`, its first entry): dynamic scripts hold to it whatever the playtest marks say. If the marks ask for both, the
  one marked "In play" stays, or else the first.
- **A custom script with both can't be used** (Michael: "they can never both appear on the same script"). The editor and the New Case screen say
  why, and their buttons stay off until one of the two is removed. The other script limits still only warn.
  - A saved script that already has both still loads, so it can be fixed. If it was the last one played, the game opens on The Usual
    Sinners instead, as it does for any script that can't be dealt.
  - "Play again" on an archived case with both still deals that case as it was.
  - A role forced into play doesn't get round it: the script is refused the same way.
- **Draft wording:** the message reads "Maniac and Scion can't share a script (each takes the Demon's place in its own way)." The reason in
  brackets is mine.
- **Tests:** `test_renamed_roles` (new, on the fast list). Three tests that listed the two together on a made-up script now use the Revenant.
- **Backlog:** the Maniac's item marks both parts built. The rest of it stays open.

Claude-Quill
