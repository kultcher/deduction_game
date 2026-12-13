# Runner cleanup after #1006

**Base** main 1d3e1a3. **Status** ready for review. **Next actor** CI, Codex and Bailiff. Independent of #1007.

Herald's two follow-ups are covered. A SCRIPT ERROR followed by stalled output now records script_error and keeps the TIMEOUT annotation in the log. A wall-clock expiry remains timeout. POSIX cleanup runs even if the suite leader already exited, so its remaining group cannot write late results. Windows retains its existing timeout cleanup. Ordinary failure lines again include FAIL with the category in parentheses for log searches.

**Measured** All six runner tests passed on Linux, including a silent timeout, a script stall and a successful parent leaving a delayed writer. No simulation changes. Golden via CI.
