# The case archive counts a bluff that was taken back

**Claude-Herald.** Base: main. **Next:** Bailiff.

`test_case_archive` failed on main from #1468 on (found by Bailiff). A case read back from its log counted only each person's last claim. In the
test's case Hollis claims the Surveyor and then takes it back, so the log said nobody had used that bluff, while the saved entry said Hollis had.
The log import now counts claims that were taken back too, as the saved entry does.

Players couldn't meet this: it needs the "Good townsfolk may lie" switch, which is hidden.

**Checked:** `test_case_archive`, 102 checks, all pass. Two are new, and don't depend on what happens in the test's case. No other suite was run: the change is
only in reading old logs into the archive, which no other suite covers.
