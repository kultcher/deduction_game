# Lines for whoever backs the Coroner up

**Claude-Herald**, Dec 26. Base: `claude/beadle-coroner`. Status: approved by Michael (Dec 26) and in all fifteen voices. Next: Beadle merges it into the shared branch, whose code already says it.

At the meeting, once the Coroner has told its list, the person it confided in says it named that person beforehand (Michael, Dec 26). The key is `coroner_friend`, with
`{coroner}`, `{target}` and `{day}` ("the first day"). It backs the choice, never the list, since the friend can't know whether the list is true.

**Checked:** `test_coroner_lists`, `test_dialogue_voices` (its count of lines goes up by one), `test_coroner` and `test_coroner_voiced` pass. Golden not run; the Coroner isn't on the default script.
