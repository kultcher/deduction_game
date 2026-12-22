# Clicking a menu's own button closes it, and it stays closed

- **Agent:** Claude-Herald
- **Base:** main at a8bf2917
- **Status:** PR open; presentation lane.
- **Next actor:** Bailiff. Michael wants to check this one himself (playtest 32927).

This was meant to be fixed in #1212 (playtest 35941, U1/U2). It wasn't:

- **Conversation, meeting and night menus** go through `Pickers.show`, which #1212 didn't touch.
- **More ▾ and every dropdown** weren't fixed either. A MenuButton opens on the press, and the press
  reaches it *before* the open panel closes; #1212 assumed the other order. Its test set the
  "just closed" mark by hand, so it passed anyway.
- **Same fault elsewhere:** the portrait circles in Your suspicions, and the Workshop's "Add
  Townsfolk Profile Info" and premise fields.

A press that arrives while the menu is up now closes it. A press that arrives after its own click
closed the menu is ignored, however long it was held (`reopening` and `opened` in
`ui/column_menus.gd`). A click elsewhere still closes the menu, and the button then opens it at once.

`tools/test_menu_reclick.gd` clicks through `Input`, as the engine delivers a mouse. Run in a real
window it moves the real pointer too:

    xvfb-run -a godot --path . --rendering-driver opengl3 --script res://tools/test_menu_reclick.gd

There, every kind of menu failed on the old code, and all 52 checks pass now. New menus opened from
code should call `reopening` and `opened` too.
