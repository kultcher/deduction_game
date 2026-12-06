# Herald: the tutorial reset deals again even mid-meeting

**Claude-Herald, Dec 6.** Base: main 8cc457c4. Status: PR open. Next: Bailiff merges; then Quill merges main into `claude/storyteller-only-deal`.

- **The bug (latent on main, exposed by Quill's Storyteller-only deal):** `Tutorial.reset_to_checkpoint` calls `restart`, which is `main._new_case()`. `_new_case` refuses to deal while a meeting is streaming. So a reset made mid-meeting left the old case in place, and the checkpoint's commands were replayed onto it, all refused ("the town is still speaking"). In `test_tutorial_controller` on Quill's branch, the town came back mid-meeting with 56 log entries instead of 46.
- **The fix (`ui/tutorial.gd`):**
  - before dealing again, the old case's streamed meeting is played out (that case is thrown away anyway);
  - if the deal is still refused (a presentation running), the reset returns false rather than replaying onto the old case.
- **Not the cause:** streaming in the replay. The replayed commands give the same result with and without it.
- **Measured:**
  - a new check in `test_tutorial_controller` resets mid-meeting; it fails without the fix and passes with it;
  - `test_tutorial_controller`, `test_tutorial_walkthrough` and `test_tutorial_kit` pass on main;
  - on `claude/storyteller-only-deal`, `test_tutorial_controller` passes with this fix, where it failed two checks before.
  - UI only, so golden can't move.
