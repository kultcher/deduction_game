"""The screen-and-art selection (ci_ui_suites.py) leaves out only suites that can't reach the change."""
import unittest
from pathlib import Path

from ci_ui_suites import read_project, select

SETTINGS = '[application]\nconfig/icon="res://assets/icon.png"\n[autoload]\nSfx="*res://ui/sfx.gd"\n[display]\n'
FILES = {
    "ui/sfx.gd": 'const Tones = preload("res://ui/tones.gd")',
    "ui/tones.gd": "",
    "ui/panel.gd": "",
    "ui/named.gd": "class_name Named",
    "sim/mind.gd": 'const Voice = preload("res://sim/voice.gd")',
    "sim/voice.gd": "class_name Voice",
    "game/case.gd": 'const Panel = preload("res://ui/panel.gd")',
    "tools/helper.gd": "var f = FileAccess.open(path, FileAccess.READ)",
    "tools/test_sim.gd": 'const Mind = preload("res://sim/mind.gd")\n# not preload("res://ui/panel.gd")',
    "tools/test_far.gd": 'const Case = preload("res://game/case.gd")',
    "tools/test_folder.gd": 'var p = load("res://ui/%s.gd" % name)',
    "tools/test_root.gd": 'var p = "res://" + name',
    "tools/test_computed.gd": "var p = load(path)",
    "tools/test_helped.gd": 'const Helper = preload("res://tools/helper.gd")',
    "tools/test_program.gd": "func _init(): OS.execute(a, b)",
    "tools/test_extends.gd": 'extends "test_sim.gd"',
}
SUITES = sorted(p[6:-3] for p in FILES if p.startswith("tools/test_"))
SURE = {"test_sim", "test_extends"}   # the two that reach nothing on the screen


class UiSuites(unittest.TestCase):
    def left_out(self, *changed):
        keep, _ = select(SUITES, FILES, SETTINGS, changed)
        return set(SUITES) - set(keep)

    def test_only_the_sure_ones_are_left_out(self):
        self.assertEqual(self.left_out("ui/panel.gd"), SURE)
        self.assertEqual(self.left_out("assets/new.png", "assets/new.png.import", "README.md"), SURE)

    def test_a_deleted_or_unlisted_suite_isnt_dropped_quietly(self):
        keep, _ = select(SUITES + ["test_gone"], FILES, SETTINGS, ["ui/panel.gd"])
        self.assertIn("test_gone", keep)

    def test_a_changed_test_runs_with_the_suites_built_on_it(self):
        self.assertEqual(self.left_out("ui/panel.gd", "tools/test_sim.gd"), set())

    def test_everything_runs_when_every_suite_opens_it(self):
        for changed in ("ui/sfx.gd", "ui/tones.gd", "ui/sfx.gd.uid", "assets/icon.png", "addons/stamp/plugin.cfg", "ui/named.gd"):
            self.assertEqual(self.left_out(changed), set(), changed)

    def test_this_project(self):
        # The real files: a screen change still leaves plenty out, and never a suite that names a screen.
        files = read_project()
        suites = sorted(p[6:-3] for p in files if p.startswith("tools/test_") and p.endswith(".gd"))
        keep, why = select(suites, files, (Path(__file__).resolve().parent.parent / "project.godot").read_text(), ["ui/case_view.gd"])
        self.assertEqual(why, "")
        out = set(suites) - set(keep)
        self.assertGreater(len(out), 100)
        for s in out:
            self.assertNotRegex("\n".join(l for l in files[f"tools/{s}.gd"].split("\n") if not l.strip().startswith("#")), r"res://(ui|assets|fonts|addons)\b", s)


if __name__ == "__main__":
    unittest.main()
