"""Run headless GDScript suites, including suites that print failures but exit 0.

Slow suites (SLOW below) are skipped in a full run unless --include-slow is given;
naming a suite explicitly always runs it. Run them before merging, and whenever a
change touches tracing, logging, determinism or whole-game flow.

--jobs N runs N suites side by side, each with a save folder (user://) and engine log of its own.
CI uses it: a suite keeps about one core busy, and CI's machines have four (Michael, Jan 1).
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import shutil
import os
from pathlib import Path
import re
import subprocess
import json
import threading
import time
import signal

# Suites skipped in a full run unless --include-slow or named. (test_trace was retired on
# 2026-11-04 with the trace tool parked; it is in git history if the tool comes back.)
SLOW = set()


FAILURE = re.compile(r"(?m)^(?:FAIL[ :]|ERROR: FAIL)|(?:FAILURES:\s*[1-9]|failures:\s*[1-9]|\b[1-9]\d* failures\b)")


def checkpoint(path, timings):
    if path:
        path.parent.mkdir(parents=True, exist_ok=True)
        tmp = path.with_suffix(path.suffix + ".tmp")
        tmp.write_text(json.dumps(timings, indent=1), encoding="utf-8")
        tmp.replace(path)


def stop_tree(proc):
    if os.name == "posix":
        try:
            os.killpg(proc.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass
    else:
        try:
            subprocess.run(["taskkill", "/PID", str(proc.pid), "/T", "/F"],
                           timeout=5, capture_output=True)
        except (OSError, subprocess.TimeoutExpired):
            pass
    if proc.poll() is None:
        proc.kill()
    proc.wait(timeout=5)


def run_suite(cmd, cwd, env, log, timeout, stall, stop=None):
    """`stop`: a threading.Event that ends the suite early, when the run is interrupted."""
    # Both streams go directly to disk. No pipe EOF wait if a descendant inherits them.
    with log.open("wb") as output, log.open("rb") as reader:
        proc = subprocess.Popen(cmd, cwd=cwd, env=env, stdout=output, stderr=subprocess.STDOUT,
                                start_new_session=os.name == "posix")
        start = last = time.monotonic()
        tail = b""
        script_error = False
        reason = ""
        stop_status = "timeout"
        try:
            while proc.poll() is None:
                chunk = reader.read(65536)
                now = time.monotonic()
                if chunk:
                    last = now
                    script_error |= b"\nSCRIPT ERROR:" in (tail + chunk if tail else b"\n" + chunk)
                    tail = (tail + chunk)[-16:]
                if now - start >= timeout:
                    reason = "suite timed out"
                elif script_error and stall and now - last >= stall:
                    stop_status = "script_error"
                    reason = "output stalled after SCRIPT ERROR"
                elif stop is not None and stop.is_set():
                    reason = "run interrupted"
                if reason:
                    break
                if len(chunk) < 65536:
                    try:
                        proc.wait(timeout=0.1)
                    except subprocess.TimeoutExpired:
                        pass
        finally:
            # On POSIX the process group can survive its leader and keep writing to the log.
            if os.name == "posix" or proc.poll() is None:
                stop_tree(proc)
        if reason:
            output.write(("\nTIMEOUT: " + reason + "\n").encode())
    text = log.read_text(encoding="utf-8", errors="replace")
    if reason:
        status = stop_status
    elif re.search(r"(?m)^SCRIPT ERROR:", text):
        status = "script_error"
    elif FAILURE.search(text):
        status = "assertion"
    elif proc.returncode:
        status = "exit_error"
    else:
        status = "pass"
    return status, proc.returncode


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", required=True, type=Path)
    parser.add_argument("--project", type=Path, default=Path.cwd())
    parser.add_argument("--output", type=Path, default=Path("logs/test-run"))
    parser.add_argument("--timeout", type=int, default=600)
    parser.add_argument("--script-stall", type=int, default=120,
                        help="seconds of silence after SCRIPT ERROR before termination (0 disables)")
    parser.add_argument("--include-slow", action="store_true", help="also run the slow suites in a full run")
    parser.add_argument("--timings", type=Path, help="also write per-suite seconds and results as JSON here")
    parser.add_argument("--jobs", type=int, default=1, help="suites to run at once, started in the order given")
    parser.add_argument("tests", nargs="*")
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error("--jobs must be at least 1")
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    user_data = output / "userdata"
    user_data.mkdir(exist_ok=True)
    env = {**os.environ, "APPDATA": str(user_data)}
    project = args.project.resolve()
    suites = [project / "tools" / (name.removesuffix(".gd") + ".gd") for name in args.tests] if args.tests else sorted((project / "tools").glob("test_*.gd"))
    skipped = []
    if not args.tests and not args.include_slow:
        skipped = [suite.stem for suite in suites if suite.stem in SLOW]
        suites = [suite for suite in suites if suite.stem not in SLOW]
    # C# solver kernel (migration slice C0+): build it first so suites load current code.
    # Debug is the configuration the editor binary loads (.godot/mono/temp/bin/Debug).
    csproj = project / "Demonologist.csproj"
    if csproj.exists():
        if shutil.which("dotnet") is None:
            print("WARNING: Demonologist.csproj present but dotnet is not installed; C# suites will skip", flush=True)
        else:
            build = subprocess.run(["dotnet", "build", str(csproj), "-c", "Debug", "--nologo", "-v", "q"], cwd=project,
                                   capture_output=True, text=True)
            if build.returncode != 0:
                print("FAIL dotnet build\n" + build.stdout[-4000:] + build.stderr[-4000:], flush=True)
                return True
    failed = []
    timings = {}
    stop = threading.Event()
    lock = threading.Lock()   # timings, failed and what's printed are shared between the jobs

    def run_one(suite):
        if stop.is_set():
            return
        suite_env, engine_log = env, output / "engine.log"
        if args.jobs > 1:
            # Side by side, one suite's settings, archive and logs mustn't show up in another's.
            own = user_data / suite.stem
            shutil.rmtree(own, ignore_errors=True)
            own.mkdir(parents=True)
            suite_env = {**env, "APPDATA": str(own), "XDG_DATA_HOME": str(own)}
            engine_log = own / "engine.log"
        cmd = [str(args.godot.resolve()), "--headless", "--path", str(project), "--log-file", str(engine_log), "--script", "res://tools/" + suite.name]
        started = time.monotonic()
        record = {"status": "running", "passed": None, "shard": env.get("CI_SHARD"),
                  "commit": env.get("GITHUB_SHA")}
        with lock:
            timings[suite.stem] = record
            print(f"START {suite.stem}", flush=True)
            checkpoint(args.timings, timings)
        log = output / (suite.stem + ".txt")
        try:
            status, code = run_suite(cmd, project, suite_env, log, args.timeout, args.script_stall, stop)
        except (OSError, subprocess.TimeoutExpired) as exc:
            with log.open("a", encoding="utf-8") as out:
                print(f"Runner error: {exc}", file=out)
            status, code = "infrastructure", None
        seconds = time.monotonic() - started
        label = status.upper() if status in ("pass", "timeout") else f"FAIL ({status})"
        with lock:
            record.update(status=status, passed=status == "pass", exit_code=code, seconds=round(seconds, 1))
            checkpoint(args.timings, timings)
            print(f"{label} {suite.stem} ({seconds:.1f}s)", flush=True)
            if status != "pass":
                failed.append(suite.stem)

    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        jobs = [pool.submit(run_one, suite) for suite in suites]
        try:
            for job in jobs:
                job.result()   # an error in the runner itself stops the run, rather than passing a suite that never ran
        except BaseException:
            # Ctrl-C lands here, not in the jobs: end the suites that are playing and start no more (Codex on #1797).
            stop.set()
            raise
    failed.sort(key=[suite.stem for suite in suites].index)
    print(f"{len(suites) - len(failed)}/{len(suites)} suites passed; failures: {', '.join(failed) or 'none'}", flush=True)
    checkpoint(args.timings, timings)
    if skipped:
        print(f"Skipped slow suites: {', '.join(skipped)} (use --include-slow, or name them)", flush=True)
    return bool(failed)


if __name__ == "__main__":
    raise SystemExit(main())
