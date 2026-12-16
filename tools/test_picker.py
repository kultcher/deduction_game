"""Verify both CI selection modes independently of the workflow event."""
from pathlib import Path
import subprocess
import sys
import unittest

from ci_pick_suites import deal


class PickerTests(unittest.TestCase):
    def test_selection(self):
        root = Path(__file__).resolve().parent
        fast = root / "ci_fast_suites.txt"
        for args, expected in [
            (["--full"], [s.stem for s in root.glob("test_*.gd")]),
            ([fast, fast], [s for line in fast.read_text().splitlines()
                            if (s := line.split("#")[0].strip())]),
        ]:
            shards = [subprocess.check_output(
                [sys.executable, root / "ci_pick_suites.py", "--shard", str(i), *args],
                text=True).split() for i in range(1, 5)]
            self.assertEqual(sorted(sum(shards, [])), sorted(set(expected)))
            self.assertTrue(expected)

    def test_new_duplicate_and_empty(self):
        groups, load = deal(["new", "old", "new"], {"old": 30}, 4)
        self.assertEqual(groups, [["old"], ["new"], [], []])
        self.assertEqual(load, [30, 15, 0, 0])


if __name__ == "__main__":
    unittest.main()
