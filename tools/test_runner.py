"""Run with python3 tools/test_runner.py. No Godot install required."""
import json
import os
import signal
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

    @unittest.skipUnless(os.name == "posix", "a script stands in for Godot")
    def test_jobs(self):
        """Side by side: every suite runs once, with a save folder of its own, and a failure in one is still reported."""
        fake = self.root / "godot"
        fake.write_text(f"""#!{sys.executable}
import os, sys, time, pathlib
name = pathlib.Path(sys.argv[-1]).stem
home = pathlib.Path(os.environ["XDG_DATA_HOME"])
assert not (home / "mine").exists()
(home / "mine").write_text(name)
open(name + ".started", "w").close()
# Each of the first two waits for the other, so they pass only if they overlap.
other = {{"a": "b", "b": "a"}}.get(name)
until = time.monotonic() + 5
while other and not os.path.exists(other + ".started"):
    assert time.monotonic() < until, "ran alone"
    time.sleep(.05)
assert (home / "mine").read_text() == name
print("FAIL: bad" if name == "c" else "fine")
""")
        fake.chmod(0o755)
        runner = str(Path(__file__).with_name("run_gd_tests.py").resolve())
        for _ in range(2):   # again: a save folder left by the last run isn't carried over
            for old in self.root.glob("*.started"):
                old.unlink()
            result = subprocess.run([sys.executable, runner, "--godot", str(fake), "--jobs", "2", "--timings", "times.json",
                                     "a", "b", "c", "d"], cwd=self.root, capture_output=True, text=True, timeout=20)
            self.assertEqual(result.returncode, 1, result.stderr)
            self.assertIn("3/4 suites passed; failures: c", result.stdout)
            times = json.loads((self.root / "times.json").read_text())
            self.assertEqual({k: v["status"] for k, v in times.items()}, {"a": "pass", "b": "pass", "c": "assertion", "d": "pass"})

    @unittest.skipUnless(os.name == "posix", "SIGINT")
    def test_interrupt(self):
        """Ctrl-C ends the suites that are playing and starts no more, alone or side by side (Codex on #1797)."""
        fake = self.root / "godot"
        fake.write_text(f"""#!{sys.executable}
import sys, time, pathlib
name = pathlib.Path(sys.argv[-1]).stem
open(name + ".started", "w").close()
time.sleep(4)
open(name + ".finished", "w").close()
""")
        fake.chmod(0o755)
        runner = str(Path(__file__).with_name("run_gd_tests.py").resolve())
        for jobs in (1, 2):
            for old in self.root.glob("*.started"):
                old.unlink()
            proc = subprocess.Popen([sys.executable, runner, "--godot", str(fake), "--jobs", str(jobs), "a", "b", "c"],
                                    cwd=self.root, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            until = time.monotonic() + 10
            while len(list(self.root.glob("*.started"))) < jobs and time.monotonic() < until:
                time.sleep(.05)
            proc.send_signal(signal.SIGINT)
            self.assertNotEqual(proc.wait(timeout=3), 0)
            time.sleep(4.5)
            self.assertEqual(len(list(self.root.glob("*.started"))), jobs)
            self.assertEqual(list(self.root.glob("*.finished")), [])


if __name__ == "__main__":
    unittest.main()
