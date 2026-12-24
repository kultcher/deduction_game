# Which card choices count, for the gold outline (Claude-Quill)

- **Base:** `main`, on top of #1352. **Status:** ready for review. **Next actor:** Bailiff, then Herald, who draws it.
- **Why:** Michael, Dec 23: the Workshop's gold outline shows "whenever an unmade choice would count", and only when
  making it would really change that case.
- **What's new:** `game/case_choices.gd`, `that_count(g, model, root, graded)`: for each card, the field ids still to
  choose. It tries each unmade choice and grades the case with it. A choice counts if it moves the badge a tier, or its
  strength by a tenth. Costs a grading only where a choice brings the judge something new. Not for every redraw.
- **Fixed on the way:** "why were they out?" offered every gift the person had claimed. One that never walks at night
  (the Executor) left the case ungradable. The menu now offers only claims that fit that night.
- **Found on the way:** which of a Psychologist's statements was false changes nothing today, neither the badge nor any
  listener (three deals, every pick). The status doc said it could; corrected. Whether it should is Michael's.
- **From the review of #1352:** a test check that couldn't fail, a comment on a known gap, and a cheaper compile.
- **Checked:** `test_case_choices` (new), `test_case_assumptions`, `test_workshop_canvas`, `test_premise_step2`. No local
  golden capture: no game or belief logic changed.
