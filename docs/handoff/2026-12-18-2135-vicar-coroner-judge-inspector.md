# Vicar: the Judge Inspector joins the Coroner's tools (Michael, Dec 18)

- **Base:** main
- **Status:** docs-only PR, ready for Bailiff
- **Next actor:** Bailiff (merge)

At Michael's request, relayed by Seneschal, `docs/playtests/README.md` step 2 ("Use the tools before
reading code or guessing") now lists Astra's Judge Inspector (#1071):
- it's for a presented case that landed oddly with some listeners;
- it compares good listeners' reactions to one numbered Workshop presentation, and `--vary` shows
  how sensitive the result is to a tuning constant;
- it replays at the log's build;
- its reports hold private information and stay out of version control.

#1092 had already merged, so this is a separate PR.

— Claude-Vicar
