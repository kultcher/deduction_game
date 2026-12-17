"""One-constant sensitivity runs in a disposable headless Godot project."""
import math
from pathlib import Path
import re
import shutil
import tempfile

# Only floating-point knobs read by GDScript. No code or expressions from the CLI.
LIMITS = {
    "SHARED_EXECUTION_PRIORITY_WEIGHT": (0, 1),
    "TRUST_VOTED_AGAINST": (0, 1), "TRUST_VOTED_FOR": (0, 1),
    "VIBES_SWAY": (0, 1), "CONSENSUS_BASE": (0, 1), "CONSENSUS_FADE": (0, 1),
    "VOTE_BASE_NEED": (0, 1),
    "PLAYER_VOTE_YES_SLOPE": (0, 1), "PLAYER_VOTE_YES_OFFSET": (-1, 1),
    "PLAYER_VOTE_NO_SLOPE": (0, 1), "PLAYER_VOTE_NO_OFFSET": (-1, 1),
    "CONNECTIONS_ACT_SQUASH": (0, 1), "CONNECTIONS_ATTENTION_FLOOR": (0, 1),
    "CONNECTIONS_ATTENTION_DECAY_DULL": (0, 5), "CONNECTIONS_ATTENTION_DECAY_SHARP": (0, 5),
    "CONNECTIONS_LIFT_WEAK": (0, 1), "CONNECTIONS_LIFT_MODERATE": (0, 1),
    "CONNECTIONS_LIFT_STRONG": (0, 1), "CONNECTIONS_CASE_FADE": (0, 1),
    "JURY_BELIEF_SCALE": (0, 5), "JURY_ALIGNMENT_COEFF": (0, 1),
}


def variant(source, spec):
    key, _, number = spec.partition("=")
    key = key.strip().upper()
    if key not in LIMITS:
        raise ValueError(f"Unknown constant {key}. See --list-tuning")
    value = float(number)
    low, high = LIMITS[key]
    if not math.isfinite(value) or not low <= value <= high:
        raise ValueError(f"{key} must be between {low} and {high}")
    pattern = rf"(?m)^[ \t]*const[ \t]+{key}[ \t]*=[ \t]*(-?\d+\.\d+)[ \t]*(?:#.*)?$"
    matches = list(re.finditer(pattern, source))
    if len(matches) != 1:
        raise ValueError(f"Expected one decimal declaration of {key}")
    match = matches[0]
    old = float(match[1])
    if old == value:
        raise ValueError(f"{key} is already {value}")
    return (dict(name=key, baseline=old, value=value),
            source[:match.start(1)] + repr(value) + source[match.end(1):])


def sandbox(root, temp):
    # Only copy scripts, runtime data and the existing C# debug build. Never link
    # tuning.gd to the checkout. A fresh Godot process parses each constant.
    for name in ("project.godot", "Demonologist.csproj", ".godot/global_script_class_cache.cfg"):
        dest = temp / name
        dest.parent.mkdir(exist_ok=True, parents=True)
        shutil.copyfile(root / name, dest)
    runtime = ".godot/mono/temp/bin/Debug"
    shutil.copytree(root / runtime, temp / runtime)
    for folder in ("sim", "game", "workshop", "ui", "tools"):
        for path in (root / folder).rglob("*"):
            if path.suffix in {".cs", ".gd", ".gdshader", ".json", ".txt", ".tscn", ".tres"} and path.is_file():
                dest = temp / path.relative_to(root)
                dest.parent.mkdir(exist_ok=True, parents=True)
                shutil.copyfile(path, dest)


def metrics(row):
    return dict(judge=row.get("judge"), acting=row.get("acting"),
                suspicion=row.get("effect", {}).get("after"), pressure=row["pressure"],
                margin=row.get("dry", {}).get("margin"),
                player_yes=row.get("votes", {}).get("yes", {}).get("margin"),
                player_no=row.get("votes", {}).get("no", {}).get("margin"))


def compare(base, changed):
    if base["path"] != changed["path"]:
        step = next((a[0] for a, b in zip(base["path"], changed["path"]) if a != b), "unknown")
        raise ValueError(f"Replay path changed at event {step}. Comparison suppressed.")
    out = {}
    for name, original in base["listeners"].items():
        a, b = original["rows"], changed["listeners"][name]["rows"]
        if not a[1].get("selected") or sorted(a[1]["selected"]) != sorted(b[1].get("selected", [])):
            raise ValueError(f"Presented evidence changed or missing for {name}")
        values = []
        for left, right in zip(a, b, strict=True):
            if (left["seq"], left["command"]) != (right["seq"], right["command"]):
                raise ValueError(f"Command mismatch for {name}")
            before, after = metrics(left), metrics(right)
            diff = {k: after[k] - v if v is not None and after[k] is not None else None
                    for k, v in before.items()}
            values.append(dict(seq=left["seq"], command=left["command"], base=before,
                               changed=after, delta=diff))
        out[name] = dict(rows=values, grade=b[1].get("badge"), base_grade=a[1].get("badge"))
    return out


def run(root, specs, replay):
    source = (root / "sim/tuning.gd").read_text(encoding="utf-8")
    trials = [variant(source, spec) for spec in dict.fromkeys(specs)]
    if not trials:
        return replay(root)
    with tempfile.TemporaryDirectory(prefix="judge-") as folder:
        temp = Path(folder)
        sandbox(root, temp)
        print("Replaying unchanged baseline", flush=True)
        base = replay(temp)
        base["sensitivity"] = []
        for entry, modified in trials:
            print(f"Testing {entry['name']} = {entry['value']}", flush=True)
            (temp / "sim/tuning.gd").write_text(modified, encoding="utf-8")
            try:
                changed = replay(temp)
                entry["listeners"] = compare(base, changed)
                entry["output_divergence"] = changed["output_divergence"]
            except ValueError as exc:
                entry["error"] = str(exc)
            base["sensitivity"].append(entry)
        return base
