# What a case takes for granted, as data for the Workshop (Claude-Quill)

- **Base:** `main`. **Status:** ready for review. **Next actor:** Bailiff, then Herald, who draws from it.
- **Why:** Michael, Dec 23 (Workshop cleanup): assumption cards for Demon kills, people proven innocent and the
  public role claims a case relies on, and a gold outline on a choice the case needs.
- **What's new:** `workshop/case_assumptions.gd`. Nothing on screen uses it yet, and nothing about judging changes.
  - `of_case(model, root)`: each assumption once, with a stable id, the person, the kind, the day, the role
    claimed, the canvas card that brought it in, and the other cards that would have.
  - `needed_fields(model, node_id)`: the field ids still to be chosen before the case can be filed.
- **My choices:**
  - A card brings in the people it names as well as whoever told it: "Agnes or Jory is the Scion" leans on
    the Demon having killed Jory.
  - Someone the Demon came for but who was warded is its own kind (`demon_came`), since the judge weighs it the same.
  - A public claim is listed only for a reading's teller, the Medium who passed one on, or someone placed somewhere
    at night. What the case already shows as its own card (that claim, that death) isn't listed as well.
  - The person a premise is about is listed too, once the case has a card: the judge weighs their killing most of all.
  - A vote brings in who was nominated and by whom, not every voter.
- **Review:** Codex was over its limit, so a Claude review stood in (Dec 23). All seven findings were real and are fixed.
- **For Michael, through Seneschal:** under this rule the outline is rare. Today only a challenge moved to a
  Medium's side with nothing chosen blocks a case.
- **Checked:** `test_case_assumptions` (new, on the frozen 84166 town) and `test_relay_side_switch`. No local
  golden capture: the only judged path touched is the Workshop's filing check, reworded to share one test.
