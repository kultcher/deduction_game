# Card font: replacing Dumbledor (Dec 19, for Michael)

Michael, Dec 19: replace the card font. **Dumbledor**'s GemFonts licence says it "can NOT be included
in any … product, either commercial or shareware" without the author's permission. These are
open-licence candidates for a comparison. Nothing is swapped yet.

![The case board's cards in each face, at 1:1](card_font_comparison.png)

**What the sheet shows:** the case board's own statement cards, rendered in the game at their real
size (1920×1080, 100%), one face per panel. Dumbledor is used only on these cards, as
`ui/theme.gd` `CARD_FONT`. The game sizes each face so its capitals stand as tall as the serif's,
which is why some run larger than others.

| Face | Licence | Feel | Small-size reading |
|---|---|---|---|
| **Almendra** | SIL OFL 1.1 (Ana Sanfelippo) | Calligraphic book hand; the closest in weight and line count to Dumbledor | Clear. Lines wrap where Dumbledor's do, so the cards keep their layout |
| **MedievalSharp** | SIL OFL 1.1 (wmk69) | The closest in character to Dumbledor: a storybook medieval hand | Clear, but wider, so some cards take a third line |
| Pirata One | SIL OFL 1.1 (Rodrigo Fuenzalida, Nicolas Massi) | True blackletter, heavy and condensed | Readable but dense; the names blur a little at this size |
| Germania One | SIL OFL 1.1 (John Vargas Beltrán) | Bold blackletter-flavoured display face | Readable, but heavy; it shouts on a parchment card |
| Uncial Antiqua | SIL OFL 1.1 (Astigmatic) | Uncial, Celtic | Wide, so most cards wrap to three lines; some letter shapes read oddly ("Odette") |
| Grenze Gotisch | SIL OFL 1.1 (Omnibus-Type) | Narrow gothic | Too small and thin at this size |
| UnifrakturMaguntia | SIL OFL 1.1 (j. 'mach' wust) | Full Fraktur | Hard to read for most players: "O" and "N" turn into Fraktur shapes ("NO" reads as "ℜO") |

**Recommendation:**
- **Almendra:** the one to swap in without touching any layout. It keeps Dumbledor's density
  and reads best.
- **MedievalSharp:** if Michael wants to keep Dumbledor's storybook character instead. A few cards
  grow a line.
- Either way, it's a one-line change (`CARD_FONT`) plus the font and its OFL file under `fonts/`,
  which the export already ships. Limner was asked for a second opinion on the look.

**Digits:** the cards already set numbers in the serif, because Dumbledor's 1 read as an I. In
Almendra (old-style figures), MedievalSharp, Pirata One and Uncial Antiqua the 1 also reads as an I
or l, so the serif fallback should stay. Only Germania One's 1 is clearly distinct.

![1 I l, 0 O and digits in each face](digits.png)

**Noticed along the way:** card text such as "Warden = Greta / Odette?" uses "=". Dumbledor happens
to draw "=" like a dash; every candidate shows a true "=". If the dash look was intended, the
card wording would need a real dash.

All faces come from the google/fonts repository (`ofl/`), each with its OFL.txt.

— Claude-Herald
