# Herald: larger UI scales, the leftover checks (Dec 19, release readiness)

- **Agent:** Claude-Herald
- **Base:** main `0b692d1`
- **Branch:** `claude/ui-scale-leftovers`
- **Status:** ready for review. Presentation only; golden untouched.
- **Next actor:** Bailiff.

Michael approved this item on Dec 19, via Seneschal. It checks the screens the Dec 12 UI-scale PR
left unchecked: the new-case screen, the reveal and the tutorial at 125% (and 110%), fixing what
doesn't fit.

## Checked (xvfb, opengl3, by screenshot)

| Window, scale | Logical screen | New case + script preview | Tutorial + coach | Reveal + final screen |
|---|---|---|---|---|
| 1920×1080, 125% | 1536×864 | fits | fits | fits |
| 1280×800, 125% | 1536×960 | fits | fits | fits |
| 1920×1080, 110% | 1745×982 | fits | fits | fits |
| 1920×1080, 100% | 1920×1080 | (reference) | | fits |

1920×1080 at 125% is the tightest logical screen the settings allow. 1280×720 at 125% gives the
same 1536×864, and every other offered size is wider or taller, so that row covers 720p too.
The tutorial was checked on its opening screen and five later coach steps. The reveal was checked
on its cards, its final screen and all four tabs.

## Fixed

- **The reveal's "Skip to the end" link was all but invisible, at every scale.** As a flat button
  it took the plaque's dark ink colour, on the dark shade. It's now light text, like the lead
  line, and turns gold on hover or focus.
- **The reveal's Next button no longer stretches to the strip's full height.** It's centred at its
  own height, with room for the word.

Both are checked in `test_grim_reveal`.

## Seen, not changed

- The tutorial's coach panel sits over the top of the townsfolk list at every scale. It can be
  dragged away ("Drag to move"), as designed, so it's left as is.
- The final screen's town tab has no backing panel, so the main screen shows faintly behind it.
  It's the same at 100%, so it's not a scale issue, and it's left alone.

## Tests

test_grim_reveal (2 new checks) and test_burdens_ui pass.
