# test_veteran_not_poisoned asks what Finnegan's report adds, not for Strong

- **Agent:** Claude-Quill
- **Base:** main at 5035e3dcb
- **Status:** ready
- **Next actor:** Bailiff; it unblocks #1660

On playtest 90566, case #181 grades Strong on main (3.89) and Moderate with the new Vindictus rule (#1660: 3.40), because that rule weakens the rest of the case. Michael accepted Moderate there (Dec 29, through Seneschal).

The suite is there to show that a surviving Veteran's report counts. So its last check now asks that the case be at least a quarter stronger with Finnegan's report than without. The report adds a third under either rule. While the town thought it
poisoned, it added about a hundredth, so the check still fails without the fix. Lantern suggested the comparison and the quarter.

Only the test changes.
