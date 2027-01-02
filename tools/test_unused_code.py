"""The check for unused code (tools/unused_code.py) on a small made-up project: what it catches, and what it lets by.

    python3 tools/test_unused_code.py
"""
import contextlib
import io
from pathlib import Path
import tempfile
import unittest

import unused_code as uc

GAME = """extends "res://sim/base.gd"
const USED := 1
const SPARE := 2
func _ready() -> void:
	const INSIDE = 3
	var note := "not a # comment"; direct(USED)
	call("by_name")
func direct(_x) -> void: pass
func by_name() -> void: pass
func wired() -> void: pass
# left_over() was called here once
func left_over() -> void: pass
func hook() -> void: pass
func only_tests() -> void: pass
class Tile extends Control:
	const EDGE := 4
	const DUSTY := 5

	func _draw() -> void:
		if visible:
			const PEN = 1
		width(EDGE)
	const LATE := 6
func width(_x) -> void: pass
"""


class UnusedCodeTests(unittest.TestCase):
    def setUp(self):
        self._dir = tempfile.TemporaryDirectory()
        self.root = Path(self._dir.name)
        for path, text in {
            "sim/game.gd": GAME,
            "sim/base.gd": "extends Node\nfunc hook() -> void: pass\nfunc lost_hook() -> void: pass\nfunc turn(role) -> void:\n\trole.hook()\n",
            "sim/role.gd": "extends \"res://sim/base.gd\"\nfunc lost_hook() -> void: pass\n",
            "sim/tuning.gd": "class Roles:\n\tconst KEPT = 1\n\tconst FORGOTTEN = 2\n",
            "ui/screen.tscn": '[connection signal="pressed" from="A" to="." method="wired"]\n',
            "ui/screen.gd": "func _get_minimum_size(): return Tuning.Roles.KEPT\nfunc _init() -> void: turn(self)\n",
            "workshop/cs/Kernel.cs": "// FORGOTTEN is read here, it says\nclass Kernel {}\n",
            "tools/test_game.gd": "func _init() -> void: Game.only_tests()\n",
        }.items():
            (self.root / path).parent.mkdir(parents=True, exist_ok=True)
            (self.root / path).write_text(text, encoding="utf-8")

    def tearDown(self):
        self._dir.cleanup()

    def allow(self, text):
        (self.root / uc.ALLOW).write_text(text, encoding="utf-8")

    def verdict(self):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = uc.check(self.root)
        return code, out.getvalue()

    def test_finds_what_nothing_mentions(self):
        self.assertEqual(uc.unused(self.root), {"sim/game.gd:SPARE", "sim/game.gd:left_over", "sim/game.gd:DUSTY", "sim/game.gd:LATE", "sim/tuning.gd:FORGOTTEN", "sim/base.gd:lost_hook", "sim/role.gd:lost_hook"})

    def test_lets_by(self):
        found = {name.split(":")[1] for name in uc.unused(self.root)}
        for name, why in {"by_name": "called by its name in quotes", "wired": "wired to a signal in a scene", "hook": "an override, called through its base class",
                          "only_tests": "used by a test", "_ready": "the engine calls it", "_get_minimum_size": "the engine calls it", "INSIDE": "a constant inside a function", "PEN": "one inside a class's function",
                          "EDGE": "a class's constant, used there"}.items():
            self.assertNotIn(name, found, why)

    def test_new_one_fails(self):
        code, said = self.verdict()
        self.assertEqual(code, 1)
        self.assertIn("UNUSED sim/game.gd:left_over", said)

    def test_exceptions(self):
        listed = "# Kept for now\n" + "".join("%s  # kept, for the test\n" % name for name in sorted(uc.unused(self.root)))
        self.allow(listed)
        self.assertEqual(self.verdict()[0], 0)
        self.allow(listed + "sim/game.gd:direct  # used now\nsim/gone.gd:old  # its file has gone\n")
        code, said = self.verdict()
        self.assertEqual(code, 1)
        self.assertIn("NOT NEEDED sim/game.gd:direct", said)
        self.assertIn("NOT NEEDED sim/gone.gd:old", said)
        self.allow(listed.replace("  # kept, for the test", "", 1))
        code, said = self.verdict()
        self.assertEqual(code, 1)
        self.assertIn("NO REASON", said)


if __name__ == "__main__":
    unittest.main()
