"""Run with python3 tools/test_runner.py. No Godot install required."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time
import unittest

from run_gd_tests import run_suite


class RunnerTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.log = self.root / "suite.txt"

    def probe(self, source, timeout=4, stall=1):
        return run_suite([sys.executable, "-u", "-c", source], self.root,
                         os.environ.copy(), self.log, timeout, stall)[0]

    def test_output_rules(self):
        for line, status in [("ERROR: 1 RID allocations leaked", "pass"),
                             ("FAIL: bad", "assertion"), ("ERROR: FAIL", "assertion"),
                             ("2 failures", "assertion"), ("0 failures", "pass")]:
            self.assertEqual(self.probe(f"print({line!r})"), status)
        self.assertEqual(self.probe("exit(3)"), "exit_error")

    def test_progress_after_error(self):
        self.assertEqual(self.probe("""
import time, sys
print('SCRIPT ERROR: broken', file=sys.stderr)
for i in range(5):
    time.sleep(.3)
    print('PASS:', i)
"""), "script_error")
        self.assertIn("PASS: 4", self.log.read_text())

    def test_stall(self):
        self.assertEqual(self.probe("import time; print('SCRIPT ERROR: bad'); time.sleep(8)"), "script_error")
        self.assertIn("TIMEOUT: output stalled", self.log.read_text())

    def test_silent_timeout(self):
        self.assertEqual(self.probe("import time; time.sleep(8)", timeout=1), "timeout")
        self.assertIn("TIMEOUT: suite timed out", self.log.read_text())

    @unittest.skipUnless(os.name == "posix", "POSIX process group")
    def test_cleanup_after_success(self):
        self.assertEqual(self.probe("""
import subprocess, sys
subprocess.Popen([sys.executable, "-c", "import time; time.sleep(1); open('escaped','w'); print('late')"])
print("finished")
"""), "pass")
        time.sleep(2)
        self.assertFalse((self.root / "escaped").exists())
        self.assertEqual(self.log.read_text().strip(), "finished")

    @unittest.skipUnless(os.name == "posix", "POSIX process group")
    def test_tree_and_checkpoint(self):
        fake = self.root / "godot"
        fake.write_text(f"""#!{sys.executable}
import sys, subprocess, time, json
if sys.argv[-1].endswith("hang.gd"):
    print("partial", file=sys.stderr, flush=True)
    subprocess.Popen([sys.executable, "-c", "import time; time.sleep(2); open('escaped','w')"])
    time.sleep(12)
else:
    snapshot = json.load(open("times.json"))
    assert snapshot["hang"]["status"] == "timeout"
    assert snapshot["good"]["status"] == "running"
    time.sleep(1.4)
""")
        fake.chmod(0o755)
        result = subprocess.run([sys.executable, str(Path(__file__).with_name("run_gd_tests.py").resolve()),
                                 "--godot", str(fake), "--timeout", "2", "--timings", "times.json",
                                 "hang", "good"], cwd=self.root, capture_output=True, text=True, timeout=7)
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn("TIMEOUT hang", result.stdout)
        self.assertIn("PASS good", result.stdout)
        self.assertIn("partial", (self.root / "logs/test-run/hang.txt").read_text())
        self.assertFalse((self.root / "escaped").exists())


if __name__ == "__main__":
    unittest.main()
