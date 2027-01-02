#!/usr/bin/env python3
"""Functions and constants in the game's scripts that nothing mentions.

Usage: python3 tools/unused_code.py [--list]

Scans the `func`s and `const`s written in sim/, workshop/, game/ and ui/ (.gd). A name counts as used if it appears as a whole word anywhere but
its own definitions and comments: in any script, C# file or scene, tools/ and the tests included. Text in quotes counts, so a function called by
name (`call("x")`, a signal wired in a scene, a role hook found with `has_method`) is used. Two things can't be seen:
  - a name put together from pieces ("step_" + name), which looks unused when it isn't: put it in the list of exceptions, with the reason;
  - a name shared with something else that is used, which hides one that isn't.
Engine callbacks (_ready, _draw...) are skipped (ENGINE). An override called through its base class, as a role's hooks are, goes by the same name, so
it's used when the base's is.

Exceptions are in tools/unused_code_allow.txt: `path:name  # reason`. A new unused name fails, and so does an exception no longer needed.
--list prints every unused name and ends with success. Standard library only; reads the repository and writes nothing.
"""
import argparse
import os
import re
import sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCANNED = ["sim", "workshop", "game", "ui"]
READ = SCANNED + ["tools", "addons", "assets"]
ALLOW = "tools/unused_code_allow.txt"
DEFINED = re.compile(r"^(?:static\s+)?(func|const)\s+(\w+)")
BLOCK = re.compile(r"^(?:static\s+)?(func|class)\b")
# A string first, so that a # or // inside one isn't taken for a comment.
TOKEN = re.compile(r'''("""(?:.|\n)*?"""|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*')|(#.*)''')
CS_TOKEN = re.compile(r'''("(?:\\.|[^"\\\n])*")|(//.*|/\*(?:.|\n)*?\*/)''')
WORD = re.compile(r"\w+")
ENGINE = {"_init", "_ready", "_process", "_physics_process", "_input", "_unhandled_input", "_unhandled_key_input", "_shortcut_input", "_gui_input",
          "_draw", "_notification", "_enter_tree", "_exit_tree", "_get", "_set", "_get_property_list", "_to_string", "_make_custom_tooltip",
          "_get_tooltip", "_get_drag_data", "_can_drop_data", "_drop_data", "_get_minimum_size", "_has_point", "_process_custom_fx",
          "_get_configuration_warnings", "_initialize", "_finalize", "_static_init", "_get_cursor_shape"}


def files(root, dirs, endings):
    for d in dirs:
        for at, subdirs, names in os.walk(os.path.join(str(root), d)):
            subdirs[:] = sorted(s for s in subdirs if not s.startswith(".") and s not in ("bin", "obj"))
            for name in sorted(names):
                if name.endswith(endings):
                    yield os.path.join(at, name)


def without_comments(text, path):
    if path.endswith(".gd"):
        return TOKEN.sub(lambda m: m[1] or "", text)
    if path.endswith(".cs"):
        return CS_TOKEN.sub(lambda m: m[1] or "", text)
    return text


def definitions(text):
    """[(name, whether it's a const inside a function)], in order. A const in an inner class is the class's, and counts."""
    out = []
    inside = []   # the classes and functions around this line: (indent, "class" or "func")
    for line in text.split("\n"):
        code = line.lstrip()
        if not code:
            continue
        indent = len(line) - len(code)
        while inside and inside[-1][0] >= indent:
            inside.pop()
        m = DEFINED.match(code)
        if m is not None:
            out.append((m[2], m[1] == "const" and bool(inside) and inside[-1][1] == "func"))
        block = BLOCK.match(code)
        if block is not None:
            inside.append((indent, block[1]))
    return out


def unused(root=ROOT):
    """{"path:name"} for every function and constant nothing mentions."""
    defined = []
    mentions = Counter()
    places = Counter()   # how many times each name is defined, tools/ included, so that a definition isn't taken for a use
    extra = [os.path.join(root, n) for n in os.listdir(str(root)) if n.endswith((".tscn", ".gd", ".cs")) or n == "project.godot"]
    for path in list(files(root, READ, (".gd", ".cs", ".tscn", ".tres"))) + extra:
        with open(path, encoding="utf-8", errors="replace") as f:
            text = without_comments(f.read(), path)
        mentions.update(WORD.findall(text))
        if not path.endswith(".gd"):
            continue
        rel = os.path.relpath(path, root).replace(os.sep, "/")
        for name, local in definitions(text):
            places[name] += 1
            # A const inside a function is the function's own business.
            if rel.split("/")[0] in SCANNED and name not in ENGINE and not local:
                defined.append((rel, name))
    return {"%s:%s" % (rel, name) for rel, name in defined if mentions[name] <= places[name]}


def allowed(root=ROOT):
    """{"path:name": reason}"""
    out = {}
    path = os.path.join(root, ALLOW)
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            for line in f:
                entry, _, reason = line.partition("#")
                if entry.strip():
                    out[entry.strip()] = reason.strip()
    return out


def check(root=ROOT):
    """Prints what's wrong; 0 if nothing is."""
    found = unused(root)
    known = allowed(root)
    new = sorted(found - set(known))
    stale = sorted(set(known) - found)
    bare = sorted(k for k, reason in known.items() if not reason)
    for name in new:
        print("UNUSED %s: nothing mentions it. Remove it, or add it to %s with the reason it stays." % (name, ALLOW))
    for name in stale:
        print("NOT NEEDED %s: in %s, but it's used now, or gone. Take it off the list." % (name, ALLOW))
    for name in bare:
        print("NO REASON %s: say in %s why it stays." % (name, ALLOW))
    print("Unused code: %d new, %d exceptions, %d exceptions to fix" % (len(new), len(known), len(stale) + len(bare)))
    return 1 if new or stale or bare else 0


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--list", action="store_true", help="print every unused name and succeed")
    if ap.parse_args().list:
        print("\n".join(sorted(unused())))
        return 0
    return check()


if __name__ == "__main__":
    sys.exit(main())
