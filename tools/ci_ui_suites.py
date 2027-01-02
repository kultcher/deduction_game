#!/usr/bin/env python3
"""Leave out the suites that a screen-and-art pull request can't affect (Michael, Jan 1).

Usage: python3 tools/ci_ui_suites.py --changed <file of changed paths> tools/ci_fast_suites.txt

For the presentation lane only (ci.yml): every changed file is under ui/, assets/, fonts/ or
addons/, or is a test, the fast list or Markdown. Prints the listed suites that still have to
run, one a line, and on stderr says what was left out. The nightly run and main's run after a
merge leave nothing out.

It reads the files as they are on this pull request, and follows each suite's preloads, loads,
scene references and class names to everything it could open. A suite runs when:
  - it can reach anything under ui/, assets/, fonts/ or addons/, or a file this PR changes;
  - or it can't be told: it, or a helper of its under tools/, opens files or works out a path
    as it goes.
Every suite runs when the change could reach all of them: something project.godot names or the
autoloads open (ui/soundtrack.gd, ui/sfx.gd), anything under addons/, or a script with a
class_name, which every script can see.
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path, PurePosixPath

from ci_pick_suites import read_list

ROOT = Path(__file__).resolve().parent.parent
SCREEN = ("ui", "assets", "fonts", "addons")
CODE = (".gd", ".tscn", ".tres", ".gdshader", ".gdshaderinc", ".cs")
# Looks up the project's folder only to find .git, for the commit.
FINDS_GIT = "sim/build_info.gd"
# A load whose path isn't written out in full right there.
COMPUTED_LOAD = re.compile(r'\b(?:pre)?load\(\s*(?!["\'](?:res|user)://)|ResourceLoader\.\w+\(\s*(?!["\']res://)|change_scene_to_file\(\s*(?!["\'])')
STARTS_A_PROGRAM = re.compile(r"\bOS\.(?:execute|create_process|create_instance|execute_with_pipe)\b")
OPENS_FILES = re.compile(r"\b(?:FileAccess|DirAccess|ResourceLoader|ZIPReader|ConfigFile)\b|\bImage\.load")


class Project:
    def __init__(self, files):
        """files: {path: text}, paths relative to the project."""
        self.text = {p: self._code(p, t) for p, t in files.items()}
        self.classes = {}
        for path, text in self.text.items():
            if path.endswith(".gd"):
                for name in re.findall(r"^class_name\s+(\w+)", text, re.M):
                    self.classes[name] = path
        self._links = {}
        self._unsure = {}

    @staticmethod
    def _code(path, text):
        return re.sub(r"(?m)^\s*#.*$", "", text) if path.endswith(".gd") else text

    def links(self, path):
        """What a file names: whole paths, and folders (ending in /) where the rest is filled in later."""
        if path not in self._links:
            text = self.text.get(path, "")
            out = set()
            for ref in re.findall(r'res://([^"\'\s)]*)', text):
                part = re.split(r"[%*?{]", ref)[0]
                out.add(part if part == ref else part.rpartition("/")[0] + "/")
            for ref in re.findall(r'^extends\s+"(?!res://)([^"]+)"', text, re.M):
                out.add(str(PurePosixPath(path).parent / ref))
            words = set(re.findall(r"\w+", text))
            out |= {p for name, p in self.classes.items() if name in words and p != path}
            self._links[path] = out - {""} if path == FINDS_GIT else out
        return self._links[path]

    def reach(self, path):
        seen, todo = {path}, [path]
        while todo:
            for ref in self.links(todo.pop()):
                found = [p for p in self.text if p.startswith(ref)] if ref.endswith("/") and ref != "/" else []
                for p in [ref, *found]:
                    if p not in seen:
                        seen.add(p)
                        todo.append(p)
        return seen

    def unsure(self, path):
        """Whether a file may open something its text doesn't name."""
        if path not in self._unsure:
            text = self.text.get(path, "")
            self._unsure[path] = path in ("", "/") or bool(COMPUTED_LOAD.search(text) or STARTS_A_PROGRAM.search(text)
                                                          or path.startswith("tools/") and OPENS_FILES.search(text))
        return self._unsure[path]


def on_screen(path):
    return path.split("/")[0] in SCREEN


def select(suites, files, settings, changed):
    """(suites to run, why every one runs or "")"""
    project = Project(files)
    changed = {c for c in changed if c and not c.endswith(".md")}
    # An asset's .import and a script's .uid go with the file they describe.
    changed |= {re.sub(r"\.(import|uid)$", "", c) for c in changed}
    always = set()
    for ref in re.findall(r'res://([^"\'\s)]+)', settings):
        always.add(ref)
    section = re.search(r"^\[autoload\]$(.*?)(?=^\[|\Z)", settings, re.M | re.S)
    for ref in re.findall(r'res://([^"\'\s)]+)', section[1] if section else ""):
        opened = project.reach(ref)
        always |= opened
        if any(p.endswith("/") and any(c.startswith(p) for c in changed) for p in opened):
            return list(suites), "an autoload may open a changed file"
    hit = sorted(changed & always)
    if hit:
        return list(suites), "every suite opens " + hit[0]
    for c in sorted(changed):
        if c.startswith("addons/"):
            return list(suites), c + " is an add-on"
        if c.endswith(".gd") and on_screen(c) and re.search(r"^class_name\s", project.text.get(c, ""), re.M):
            return list(suites), c + " has a class_name"
    keep = []
    for s in suites:
        seen = project.reach(f"tools/{s}.gd")
        if f"tools/{s}.gd" not in project.text or seen & changed or any(on_screen(p) or project.unsure(p) for p in seen):
            keep.append(s)
    return keep, ""


def read_project():
    names = subprocess.check_output(["git", "ls-files", "-z"], cwd=ROOT, text=True).split("\0")
    return {n: (ROOT / n).read_text(encoding="utf-8", errors="replace")
            for n in names if n.endswith(CODE) and (ROOT / n).is_file()}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--changed", required=True, help="a file listing the changed paths, one a line")
    ap.add_argument("lists", nargs="+")
    args = ap.parse_args()
    suites = sorted({s for path in args.lists for s in read_list(path)})
    changed = Path(args.changed).read_text().split("\n")
    if not any(changed):
        sys.exit("no changed files given")
    keep, why = select(suites, read_project(), (ROOT / "project.godot").read_text(), changed)
    if why:
        print(f"All {len(suites)} suites run: {why}.", file=sys.stderr)
    else:
        left = sorted(set(suites) - set(keep))
        print(f"{len(keep)} of {len(suites)} suites run. The other {len(left)} can't reach the screens or art.", file=sys.stderr)
        print("Left out: " + " ".join(left), file=sys.stderr)
    print("\n".join(keep))


if __name__ == "__main__":
    main()
