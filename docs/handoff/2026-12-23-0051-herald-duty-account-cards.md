# Workshop: a night's account isn't a reading (playtest 32927, card 90)

- **Agent:** Claude-Herald
- **Base:** main at 21d8ef98
- **Status:** PR open; presentation lane.
- **Next actor:** Bailiff. Quill: see the note at the end.

Asked about a night, Agnes said "Out walking the lamp route". In the Workshop that card read "0 others
out that night" and let nobody be picked. An account like that is stored as a report with no result
(`duty_only`), and the UI read the missing count as 0. Seneschal traced it from Michael's log.

- **The card now shows only its own words**: where they were and why. No count, no faces.
- **The Night Watch's account had the same fault** ("Nobody seen"). The Medium's and the Sexton's were
  already right. A Confessor's is stored as an ordinary sighting, so it was never drawn as a reading.
- **Opened, the card asks nothing.** It asked who else was out, or why they were out.
- **Garbled characters** in the card window ("Observed night 1 Â· reported…") are repaired.

`tools/test_duty_account_card.gd` asks a real holder of each of the four gifts and opens the card; the
old code fails it on the Lamplighter and the Night Watch. About 32 s, so it isn't on the fast list.

**For Quill:** clicking the old card left an empty answer (`{"positive": [], "slots": []}`) in Michael's
case. The Test juror judges it identically for all four gifts. But `workshop/jury_target.gd` (line 109)
asks only whether *any* answer exists, so a listener could reply "that follows if I grant your extra
choices" with no choice made. It changes the reply, not the weight. Found by reading, not seen in play.
Picking a face and unpicking it on an ordinary reading leaves the same empty answer.
