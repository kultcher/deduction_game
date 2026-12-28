# The grade tooltip says how a case would stand if the town believed its lie calls

**Claude-Herald, Dec 28 UTC.** Branch `claude/if-believed-line`, on main with #1551. Status: PR open. Next: review, then Bailiff.
Screen only; golden isn't touched.

When a case calls someone's reading a lie, the tooltip on its grade has a second line under the first: "If the town believes Isobel
lied: Strong" (Michael, Dec 27). The grade is Quill's `WorkshopCanvas.if_believed` (#1551), in the chip's own words, "Damning" and
"Conclusive" included. A case that calls nobody a liar, or is about the person it calls one, has no second line.

**Small call made on Michael's behalf:** two or more liars share the line: "If the town believes Isobel and Jory lied: Strong".

**Checked:** `test_grade_tooltip` (27 checks, 6 of them new) opens 54667's case #174 in the Workshop and calls Isobel's reading a lie:
the first line says the case doesn't support the premise, the second says Strong. The other suites that touch the Workshop editor
or canvas pass, with `test_lie_word`.
