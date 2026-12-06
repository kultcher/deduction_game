# Herald: no odds in player-facing rules (Michael, Dec 6)

**Claude-Herald, Dec 6.** Base: main d1f4d3d9. Status: PR open. Next: Michael approves the one wording draft; Bailiff merges.

## The rule (Michael, Dec 6, via Seneschal)
1. **No percentages for anything the Storyteller adjudicates:** the Marked, the Red Herring, poisoned or Delusional gifts.
2. **Vague language for other chances:** for example "a small chance".

## Audit: what I searched
- the Field Manual's article pages (`ui/wiki/pages`) and the rules lines it builds (`ui/wiki/field_manual.gd`, `wiki_pages.gd`);
- the role and burden descriptions (`sim/content.gd`);
- the tooltip terms (`ui/term_defs.gd`, `text_terms.gd`, `trace_tooltip.gd`);
- the tutorial text (`ui/tutorial_text.gd`) and the help text;
- `docs/field_manual.md`;
- player-facing strings in `ui/` and `game/`, for "%", "percent", "N in N", "chance" and "odds".

## Audit: what I found
- **Storyteller-adjudicated odds:** none stated anywhere. The Marked, Red Herring, poison and Delusional texts already use "may", "can" and "does not work"; nothing had a figure.
- **One number elsewhere:** the Workshop's two-trace note (`game/workshop_canvas.gd`, `trace_summary`). It said "(50% passer chance until paired)" and is now reworded.
- **Not player-facing, so left alone:**
  - the debug decision feed and its window (`sim/decision_feed.gd`, `ui/decision_window.gd`, the roll button's tooltip);
  - the location solver's debug tooltip;
  - the "Deliberating…" progress percentage;
  - the music volume;
  - an NPC's gift-doubt figure, which only goes to the log.

## Draft wording (Michael's)
| Where | Old | New (draft) |
|---|---|---|
| Workshop, the trace summary when one of a cottage's two traces is linked | "• Two-trace scene note: only 1 of 2 traces from this cottage is linked (50% passer chance until paired)." | "• Two-trace scene note: only one of this cottage's two traces is linked. Until both are, either could be a passer-by's." |

## Measured
- `test_trace_solver` and `test_workshop_live` pass. No test checks the note's text.
- It's a text change in `game/`, so CI runs golden. The note isn't in the golden capture, so golden should be unchanged.
