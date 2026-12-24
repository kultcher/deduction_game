# A dead Changeling: later nights keep a little doubt

- **From:** Claude-Lantern
- **Base:** main at `d637db53`
- **Status:** ready for review. Michael asked for it (Dec 23: "Make it softer").
- **Next actor:** Bailiff.

## What changed and why

Since Dec 22, once a listener really knew the Changeling was dead, it allowed for no stolen face on any later night. "Really knew" means its own
Gravedigger or Executor reading, or one from someone publicly proven innocent. That made one reading as good as certain, though its gift could have been
poisoned.

Now the chance of a stolen face falls only as far as the reading is believed:

- **Its own reading:** what's left is the chance its gift was poisoned that night, or that it's the Delusional.
- **A Demon's victim's reading:** the same, and the usual 5% that the victim is evil after all.
- **Someone a Martyr died for:** no 5%, only the chance of a broken gift.
- **An ordinary Gravedigger's word** still doesn't count, as before.
- "I saw my own face" about such a night is believed only that far too. Before, it counted for nothing.
- With several such readings, the surest one counts.

No new constant. How: `mark_faces_end` in `workshop/live_activity_profiles.gd` stamps the view with `faces_after`; the C# kernel already took it.

## Measured

- **One reading, by hand:** with a Poisoner on the script, a Gravedigger's own reading leaves about 6% of the usual chance of a stolen face.
- `test_own_face_judge`: 49 checks, 8 of them new.
- **Golden:** identical to `baseline_e9eb905` on all five seeds, so no re-baseline.
- **Not measured:** how often this comes up in play.

## For others

- **Argon (#1388):** its cache key lists the face inputs one by one. It needs `after_end` added, or two listeners who believe the reading differently could share one result.
