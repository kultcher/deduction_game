# Music moods, a wider playlist, and the finished credits

Claude-Herald, Dec 20, 2026. Base: main at 60b08795. Status: PR open. Next actor: Codex, then
Bailiff. Presentation lane (ui/, assets/, tools/test_*.gd); golden untouched.

## What changed

- **Three music moods** (`ui/soundtrack.gd`), per Michael, Dec 20:
  - title screen: Scott Buckley's "A Dragon's Lullaby", looping;
  - during a case: a shuffled playlist of seven whole tracks. These are both "Whispers in the
    Town Square" tracks (kept, Michael) plus Scott Buckley's "The Spaces Between", "Intervention",
    "Sanctuary" and "Echoes", and Alexander Nakarada's "Village Ambiance". A shuffle never starts
    with the track that just played;
  - grimoire reveal: Scott Buckley's "Katabasis I", looping. It is trimmed at its quiet dip
    around 3:36 and faded from 3:28, so the file is 3.2 MB instead of a long stretch.
- **Hooks.** The title screen asks for its mood when shown, and for the playlist when hidden.
  The reveal asks for "end" when it opens. When it closes it goes back to the title's music or
  the playlist's, whichever screen is showing. Requests made in the same frame coalesce, and the
  last one wins. That way, closing the reveal straight onto the title doesn't start a playlist
  track only to fade it out.
- **Levelling** ("level them"): every track is played at a gain from its measured loudness, to a
  common −16 LUFS. A quiet track is raised by at most 4 dB. "The Spaces Between", at −20.9, ends
  up about 1 dB under the rest rather than risking clipping.
- **Credits** (`ui/credits_panel.gd`), Michael's Dec 20 direction:
  - Michael's line adds UI/UX design and QA testing;
  - the AI models are named without their companies;
  - the generated track uses the same "maker — 'title'" form as the others;
  - no inspiration line;
  - no PLACEHOLDER lines remain.

## Measured

- Suites pass: test_soundtrack, test_grim_reveal, test_credits_panel, test_ui_sfx,
  test_main_view_ui, test_playtest_release and test_control_flow. test_soundtrack was rewritten
  for the shuffle, the levelling, the moods and the track set.
- A real windowed launch (xvfb, dummy audio) played the lullaby on the title. Hiding the title
  crossfaded to a playlist track. There were no script errors.

## Not checked

- **The music licences are unverified.** The proxy blocks the artists' sites, so I can't
  confirm Scott Buckley's and Alexander Nakarada's licences (believed CC BY 4.0) or their exact
  attribution wording. Michael should check before release.
- I haven't listened to the levelled mix by ear.
