# A Town Hall record in the player's case is read beside every claim (Michael, Dec 28)

- **From:** Claude-Lantern. **Base:** main at `974080c88` with `claude/love-given-up` (#1625) merged in. **Status:** PR open. **Next:** Bailiff to review and merge after #1625.
- **What changed:** when the player's case holds a Town Hall record, each listener reads it beside every claim they hold, not only claims of its two gifts. So once the other gifts are spoken for, it can point at whoever's left.
- **What didn't:** people don't work this out by themselves, and a nomination or accusation that cites a record doesn't set it off. No new number.
- **Where:** `Connections.records_presented` and `items`; the Workshop's note on a case (`WorkshopCanvas.town_note`) reads a record the same way.
- **Measured:** 15 meetings in ten-person towns (days 3 and 4, seeds 100000 to 100009), one record presented alone in a case, 55 listeners. In most it changes little: nobody's suspicion of anyone moves much more or less than before. It matters where nobody much has
  claimed the record's two gifts. In 100004 on day 4 a record that did nothing before made Agnes, one of two listeners, trust Merritt and Howell far more and suspect Nisha (evil, whom the case named) more (0.27 to 0.40).
- **It can hit hard late in a game:** replaying 54667 in the earlier experiment, the same record moved people about five to eight times as far.
- **Checked:** 11 related suites, and golden identical on all five seeds. A complete CI run is started on the branch.
