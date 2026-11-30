# Editing the Field Manual

The game builds rules pages from the registered roles, burdens and mechanics. Add explanations in a UTF-8 text file under `ui/wiki/pages`. For example, `mechanic:trace` takes its prose from `ui/wiki/pages/mechanic/trace.txt`. Use the term's ID even if its display name has changed.

Copy the Trace file to start a new article. The first line `DRAFT` makes the article visible in development builds for review. Release builds show the generated rules and omit draft prose. Remove the marker once the text is approved. Close and reopen the manual to see edits while running locally from the project.

Use plain paragraphs, `# Heading`, `- A bullet`, and `[the link text](mechanic:trace)`. The linked ID must belong to a manual page. Add an unregistered mechanic in `ui/term_defs.gd` so its tooltip and page share the same term.

Write about how to use what the player learns. Leave rule text and numbers in their existing definitions. CI checks that registered terms have pages and article links resolve.

The tutorial can call `main.open_field_manual("mechanic:trace")`. The call returns whether the page opened.

## Draft wording for review

| Wording | Recommendation |
| --- | --- |
| Field Manual | Use for the window title and More menu. The top bar keeps its familiar Help label. |
| Field Manual: [term] | Use for term links in card actions. |
| Search the manual, No matching topics | Use as the search prompt and empty state. |
| Back, How to play, Close | Use for navigation. Back follows the reader's page history. |
| Role, Burden, Mechanic | Use as page categories. |
| Townsfolk, Minion, Demon | Reuse script terminology for teams. |
| Information, Protection, Passive, Evil | Use as draft display names for the role kinds. |
| May be in play | Use for roles listed on the public script. |
| Marked can affect this gift's readings. A red herring can affect this gift's readings. | Show each line when the role's definition has the corresponding flag. |
| Searching places | Review the draft in the Trace article alongside the tutorial. |