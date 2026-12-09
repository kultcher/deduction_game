# Editing the Diabologue

The in-game wiki, called the Diabologue (Michael, Dec 9; formerly the Field Manual). Code and file names still say `field_manual`.

The game builds rules pages from the registered roles, burdens and mechanics. Guide articles — broad game knowledge that is not a term — are listed in `ui/wiki/guide_defs.gd` (id, title, category, blurb, aliases) and take their page ID from it: `guide:<id>`. Their words are never highlighted or linked in ordinary game text. Add a category there and a display name in `ui/wiki/field_manual.gd` (`CATEGORY_NAMES`); every category needs one, or opening one of its pages errors.

The Diabologue opens on a landing page of section cards, with a table of contents down the left. Both come from `CONTENTS` in `ui/wiki/guide_defs.gd`: the top-level entries are the sections (each with a `thumb`, its card's picture; the current ones are placeholders), and their children give the numbering, the breadcrumbs and each page's "In this section" list. Add a new guide article to `CONTENTS` as well as `GUIDES`; the test fails if a listed page sits nowhere in the contents, or twice. Roles, burdens and leftover mechanics file themselves through the `{"auto": ...}` entries.

Add explanations in a UTF-8 text file under `ui/wiki/pages`. For example, `mechanic:trace` takes its prose from `ui/wiki/pages/mechanic/trace.txt`, and `guide:case_workshop` from `ui/wiki/pages/guide/case_workshop.txt`. Use the term's ID even if its display name has changed.

Copy the Trace file to start a new article. The first line `DRAFT` makes the article visible in development builds for review. Release builds show the generated rules and omit draft prose. Remove the marker once the text is approved. Close and reopen the manual to see edits while running locally from the project.

Use plain paragraphs, `# Heading`, `- A bullet`, a line that is just `{{image:res://path.png}}` for a picture, a line that is just `---` for a divider, `**bold**`, `*italic*`, `__underline__`, and `[the link text](mechanic:trace)`. The linked ID must belong to a manual page. Single underscores are never emphasis, so snake_case IDs stay literal. A marker only counts when a matching closer follows it on the same line. A marker may open before a link and close after it, e.g. `**[Delusional](secret:delusional)**`. Add an unregistered mechanic in `ui/term_defs.gd` so its tooltip and page share the same term.

Write about how to use what the player learns. Leave rule text and numbers in their existing definitions.

**No percentages for what the Storyteller adjudicates** (Michael, Dec 6): Marked registrations, mistaken readings, the Red Herring and the like. For other chances, such as sightings, use vague words like "a small chance". This replaces the Dec 5 option of stating the Marked odds. See `docs/design/storyteller.md`. CI checks that registered terms have pages and article links resolve.

The tutorial can call `main.open_field_manual("mechanic:trace")`. The call returns whether the page opened.

## Draft wording for review

| Wording | Recommendation |
| --- | --- |
| Diabologue | Use for the window title and More menu. The top bar keeps its familiar Help label. |
| Diabologue: [term] | Use for term links in card actions. |
| Search the Diabologue, No matching topics | Use as the search prompt and empty state. |
| Back, Contents, Close | Use for navigation. Back follows the reader's page history. Contents returns to the landing page. |
| Role, Burden, Mechanic | Use as page categories for term pages. |
| In this section | Heads the list of a page's children. |
| Section and article blurbs in `guide_defs.gd` | Draft wording, shown on landing cards and in "In this section" lists. |
| Townsfolk, Minion, Demon | Reuse script terminology for teams. |
| Information, Protection, Passive, Evil | Use as draft display names for the role kinds. |
| May be in play | Use for roles listed on the public script. |
| Marked can affect this gift's readings. A red herring can affect this gift's readings. | Show each line when the role's definition has the corresponding flag. |
| Searching places | Review the draft in the Trace article alongside the tutorial. |