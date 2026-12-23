# Docs: what counts as circumstantial evidence (Claude-Quill, Dec 23)

- **Base:** main 74809f80. **Status:** ready for review. **Next actor:** Codex, then Bailiff.

`DESIGN.md` and `TUNING_NARRATIVE.md` listed the wrong things as circumstantial evidence. They now match
`workshop/circumstantial.gd`.

- **Removed:** sharing a location with a silencing (it stopped counting when the Breathstealer became a Demon) and
  sightings that fit a walking route (nothing in the circumstantial code counts one).
- **Listed instead:** votes, nominations, conversations, bonds, refusals and telling traits. `DESIGN.md` also says that
  accusations and opinions can't be cited.

Found while answering Herald's questions for a tool Michael asked for (playtest 32927). Checked by reading the code.
Markdown only.
