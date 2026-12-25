"""Offline report for an actual Workshop presentation. Python 3.10+, standard library."""
import argparse
import html
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

import judge_sensitivity as sensitivity

ROOT = Path(__file__).resolve().parents[1]


def read_log(path):
    events = []
    with path.open(encoding="utf-8-sig") as stream:
        for number, line in enumerate(stream, 1):
            if not line.strip():
                continue
            e = json.loads(line)
            if not isinstance(e, dict) or not {"type", "seq", "data"} <= e.keys() or not isinstance(e["data"], dict):
                raise ValueError(f"Invalid dev log event at line {number}")
            if events and e["seq"] <= events[-1]["seq"]:
                raise ValueError("Expected one game with increasing sequence numbers")
            events.append(e)
    if not events or events[0]["type"] != "case_start":
        raise ValueError("Expected a developer JSONL log starting with case_start")
    return events


def select(events, number, listener, seq=None):
    """Command records close a step. Associate preceding stances with that command."""
    filed = None
    pending = []
    for i, e in enumerate(events):
        data = e["data"]
        if e["type"] == "workshop_canvas_filed" and data["card"] == number:
            filed = data["case"]
        if e["type"] == "argument_stance" and e.get("actor") == listener:
            pending.append(e)
        if e["type"] not in ("player_command", "player_testimony"):
            continue
        words = data.get("cmd", "").lower().split()
        if (filed and words and words[0] in {"present", "show", "case", "convince", "argue", "nominate"}
                and str(number) in [w.lstrip("#") for w in words[1:]]
                and (seq is None or seq == e["seq"])):
            target = filed["conclusion"].get("target")
            stance = next((x for x in pending if x.get("target") == target), None)
            if stance and target:
                return i, target, stance["data"]
        pending = []
    raise ValueError(f"No recorded presentation of #{number} assessed by {listener}. "
                     "Use an explicit numbered command and a good NPC ID.")


def window(events, i, target, listener):
    """Follow the same meeting through the first ballot on this target."""
    end = events[i]["seq"]
    ballot = None
    for e in events[i+1:]:
        if (e.get("day"), e.get("phase")) != (events[i].get("day"), events[i].get("phase")):
            break
        if e["type"] == "vote_tally" and e["data"].get("nominee") == target:
            d = e["data"]
            ballot = {"seq": e["seq"], "by": d.get("by"), "player_yes": d.get("player_yes"),
                      "vote": d.get("voter_parts", {}).get(listener, {}),
                      "cast": next((side for side in ("yes", "no") if listener in d.get(side, [])), None)}
        if e["type"] in ("player_command", "player_testimony"):
            end = e["seq"]
            if ballot:
                break
    return end, ballot


def replay(args, target, start, end, nominator, root=ROOT):
    binary = args.godot or os.getenv("GODOT") or shutil.which("godot")
    if not binary:
        raise ValueError("Set GODOT or pass --godot with your Godot 4 .NET executable")
    with tempfile.TemporaryDirectory() as temp:
        result = Path(temp) / "result.json"
        cmd = [binary, "--headless", "--path", str(root), "--script", "tools/judge_inspector.gd",
               "--", str(args.log.resolve()), args.listener, target, str(start), str(args.card), str(end), str(result), nominator or "-"]
        proc = subprocess.run(cmd, capture_output=True, encoding="utf-8", errors="replace", timeout=args.timeout)
        if proc.returncode or not result.exists() or "SCRIPT ERROR" in proc.stderr + proc.stdout:
            msg = proc.stderr + proc.stdout
            raise ValueError((msg[:1000] + msg[1000:][-800:]) or "Replay failed")
        return json.loads(result.read_text(encoding="utf-8"))


def checks(report):
    issues = []
    first = report["digest"].get("first")
    if first:
        issues.append(f"First state mismatch at event {first['seq']} ({first['what']}).")
    elif not report["digest"]["checked"]:
        issues.append("No state digests checked.")
    if report["output_divergence"] >= 0:
        issues.append(f"Command output first differs at event {report['output_divergence']}.")
    for key, row in zip(("belief_before", "belief_after"), report["rows"]):
        logged = report["stance"].get(key)
        replayed = row.get("effect", {}).get("after")
        if logged is None or replayed is None or abs(logged - replayed) > 0.0001:
            issues.append(f"Could not match {key} to the log.")
    return issues


def esc(x):
    return html.escape(str(x))


def pct(x):
    return "—" if x is None else f"{100*x:.2f}%"


def delta(x):
    return "—" if x is None else f"{x:+.4f}"


def table(headers, rows):
    header = "".join(f"<th>{esc(h)}</th>" for h in headers)
    body = "".join("<tr>" + "".join(f"<td>{esc(v)}</td>" for v in row) + "</tr>" for row in rows)
    return f"<div><table><thead><tr>{header}</tr></thead><tbody>{body}</tbody></table></div>"


def verdict(v):
    if v.get("yes") is None:
        return "—"
    return "Yes" if v["yes"] else "No"


def describe(row, previous, selected):
    effect = row.get("effect", {})
    b = row.get("breakdown", {})
    dry = row.get("dry", {})
    changes = [f"{name} {pct(previous[name])} → {pct(val)}" for name, val in row["trust"].items()
               if name in previous and val != previous[name]]
    lines = [f"<details><summary>{row['seq']} · {esc(row['command'])} · projected {verdict(dry)}</summary>",
             "<p>Accusers " + esc(", ".join(row["accusers"]) or "—") +
             " · Defenders " + esc(", ".join(row["defenders"]) or "—") + "</p>",
             "<p>Trust changes " + esc(", ".join(changes) or "—") + "</p>"]
    if row.get("logged_output"):
        lines.append("<details><summary>Original log text</summary><p style=\"white-space:pre-wrap\">" +
                     esc(row["logged_output"]) + "</p></details>")
    if b:
        lines.append(table(["Prior", "Public baseline", "Named", "Indirect", "Core", "Cases", "Withheld", "Spared", "Common shift"],
                           [[pct(b["prior"]), pct(b["baseline"])] + [delta(b[k]) for k in
                            ("l2_named", "l2_unnamed", "core", "cases", "withheld", "spared", "l1_shift")]]))
        lines.append("<p>Signed evidence values are log-odds. Attention is already included in each item. "
                     "Lift is the fraction exempt from softening.</p>")
        items = []
        for item in row["items"]:
            cards = item["cards"]
            cited = any(c["id"] in selected for c in cards)
            labels = [c.get("text") or c["id"] for c in cards]
            items.append((("★ " if cited else "") + item["kind"], " / ".join(labels),
                          pct(item["attention"]), pct(item["lift"]), delta(item["lean"])))
        lines.append(table(["Item", "★ includes cited evidence", "Attention", "Lift", "Weight"], items))
        lines.append(table(["Judge", "Acting", "Relative change", "Signal", "Applied", "Suspicion"],
                           [[pct(row["judge"]), pct(row["acting"]), delta(effect.get("evil_change")),
                             delta(effect.get("alignment_signal")), delta(effect.get("applied")), pct(effect.get("after"))]]))
    if dry.get("parts"):
        lines.append(table(["Vote component", "Points"], [(k, delta(v)) for k, v in dry["parts"].items()]))
    lines.append("</details>")
    return "".join(lines)

def audit(r, events):
    """Associate source events with the command that closed each step."""
    rows = r["rows"]
    changes, flags = [], []
    selected = rows[1].get("selected", [])
    for item in rows[0].get("items", []):
        for c in item["cards"]:
            if c["id"] in selected and not c.get("learned"):
                flags.append(f"Card {selected.index(c['id'])+1} has no learned date in the prepared view. "
                             f"Pre-case attention {pct(item['attention'])}. Check the observation-date fallback.")
    previous = None
    stale = None
    for x in rows:
        pressure = (x["fresh_pressure"], x["pressure"])
        if stale != pressure and abs(x["fresh_pressure"] - x["pressure"]) >= .002:
            flags.append(f"Event {x['seq']} ({x['command']}) · stored pressure {delta(x['pressure'])}, "
                         f"recalculated {delta(x['fresh_pressure'])}. Check when consensus refreshed.")
        stale = pressure
        if previous:
            step = [e for e in events if previous["seq"] < e["seq"] <= x["seq"]]
            reasons = [e for e in step if e.get("actor") == r["listener"]]
            trials = [e["data"] for e in step if e["type"] == "vote_tally"
                      and e["data"].get("nominee") == r["listener"]]
            for name, old, new in [
                ("player trust", previous["player_trust"], x["player_trust"]),
                ("player credibility", previous["credibility"], x["credibility"]),
                *((key, previous["trust"].get(key), val) for key, val in x["trust"].items())
            ]:
                if old == new:
                    continue
                matching = [e for e in reasons if
                            (e["type"] == "npc_trust" and e.get("target") == name)
                            or (e["type"] == "trust" and name == "player trust")
                            or (e["type"] == "credibility" and name == "player credibility")]
                causes = [e["reason"] for e in matching if e.get("reason")]
                for trial in trials:
                    if name in trial.get("yes", []):
                        causes.append("Voted to execute this listener (ballot record)")
                    elif name in trial.get("no", []):
                        causes.append("Voted to spare this listener (ballot record)")
                changes.append(dict(seq=x["seq"], command=x["command"], name=name, old=old, new=new,
                                    reasons=causes))
        previous = x
    r["changes"], r["flags"] = changes, flags


def evidence_html(r):
    ev = r["evidence"]
    if "warning" in ev:
        return "<aside>" + esc(ev["warning"]) + "</aside>"
    out = ["<h2>Evidence experiments</h2><p>Each row reweighs the same listener’s context after presentation. "
           "The test varies cited cards and keeps the other context cards fixed. These are local solver probabilities, "
           "before other deductions, attention and voting. Card numbers follow the list above.</p>"]
    full = next(x for x in ev["variants"] if "All cited" in x["labels"])
    def variant(x):
        diff = None
        if "prob" in x and "prob" in full:
            diff = x["prob"] - full["prob"]
        return [" / ".join(x["labels"]), "Conflict" if x["impossible"] else pct(x.get("prob")),
                "—" if diff is None else f"{100*diff:+.2f} pts",
                *[pct(x.get("sources", {}).get(s)) for s in ev["sources"]]]
    out.append(table(["Cards", r["target"] + " evil", "vs all", *[s+" evil" for s in ev["sources"]]],
                     [variant(x) for x in ev["variants"]]))
    for i, c in enumerate(ev["cards"], 1):
        if c.get("excluded"):
            out.append(f"<aside>Card {i} is outside this listener’s scored items and was omitted.</aside>")
        if c["id"] in ev.get("accuracy", {}):
            out.append(f"<p>Card {i} · report accuracy given the set {pct(ev['accuracy'][c['id']])}</p>")
    if ev["crossings"]:
        out.append("<p>Chance the target went out and crossed the named block under each role assumption. "
                   "This movement check cannot establish an intentional lie.</p>")
        out.append(table(["Night", "Block", "If good", "If Minion"],
                         [[c["night"], c["block"], pct(c["good"]), pct(c["minion"])] for c in ev["crossings"]]))
    w = ev.get("worlds", {})
    out.append("<h2>Which worlds fit?</h2>")
    if not w.get("groups"):
        return "".join(out) + "<aside>" + esc(w.get("warning", "No weighted world sample available.")) + "</aside>"
    out.append(f"<p>{w['positive']:,} of {w['universe']:,} modeled worlds have positive weight with all cited evidence. "
               "Shares sum the probability of each group. The first role belongs to the target. "
               "Demon refers to the original assignment.</p>")
    for label, bucket in [("Explanation", w["groups"]), ("Demon candidate", w["demons"])]:
        if bucket:
            out.append(table([label, "Weight"], [[k, pct(v)] for k, v in
                             sorted(bucket.items(), key=lambda pair: -pair[1])]))
    return "".join(out)


def social_html(r):
    by = (r["ballot"] or {}).get("by") or "unspecified"
    lines = [f"<h2>Player vote experiments</h2><p>Hold the state at each step fixed with nominator "
             f"{esc(by)}. Each cell shows the listener’s projected vote and margin if the player changes "
             "only their voting signal. No intervening events are simulated.</p>"]
    def cell(v):
        return verdict(v) + " " + delta(v.get("margin"))
    lines.append(table(["Event", "Step", "Undeclared", "Player yes", "Player no"],
                       [[row["seq"], row["command"], *[cell(row["votes"][k]) for k in ("neutral", "yes", "no")]]
                        for row in r["rows"] if "votes" in row]))
    lines.append("<h2>Trust and credibility</h2>")
    if r["changes"]:
        lines.append(table(["Event", "Step", "Relationship", "Before", "After", "Reason or ballot evidence"],
                           [[x["seq"], x["command"], x["name"], pct(x["old"]), pct(x["new"]),
                             " / ".join(x["reasons"]) or "No explicit reason logged"] for x in r["changes"]]))
    else:
        lines.append("<p>No changes recorded in this window.</p>")
    return "".join(lines)


def compare(reports):
    rows = []
    for r in reports:
        a, b = r["rows"][:2]
        ballot = r["ballot"] or {}
        rows.append([r["listener"], pct(a.get("judge")), pct(b.get("judge")), pct(b.get("acting")),
                     pct(b.get("effect", {}).get("after")), verdict(a.get("dry", {})) + " → " + verdict(b.get("dry", {})),
                     ballot.get("cast") or verdict(ballot.get("vote", {})), len(r["flags"])])
    nav = " ".join(f'<a href="#person-{i}">{esc(r["listener"])}</a>' for i, r in enumerate(reports))
    votes = []
    for r in reports:
        ballot = r["ballot"]
        if not ballot or ballot["seq"] > r["rows"][-1]["seq"]:
            continue
        step = r["rows"][-2]
        margins = step.get("votes", {})
        votes.append([r["listener"], *[delta(margins.get(k, {}).get("margin")) for k in ("neutral", "yes", "no")],
                      delta(ballot["vote"].get("margin")), ballot.get("cast") or verdict(ballot["vote"])])
    comparison = ""
    if votes:
        comparison = ("<h2>Immediately before the ballot</h2><p>Simulated margins hold the nominator fixed. "
                      "The recorded margin can also reflect a final belief refresh. Zero or higher favors execution.</p>"
                      + table(["Listener", "Undeclared", "Player yes", "Player no", "Recorded", "Ballot"], votes))
    return ("<h2>Listener comparison</h2>" + table(
        ["Listener", "Judge before", "Judge after", "Acting after", "Suspicion after", "Projected", "Ballot", "Flags"], rows)
        + comparison + "<nav>Jump to " + nav + "</nav>")



def sensitivity_html(trials, reports):
    if not trials:
        return ""
    out = ["<h2>One constant at a time</h2><p>Each run starts at the deal. "
           "Changes include earlier effects on the same command path. Suspicion and acting changes "
           "are percentage points against the unchanged replay. Margins show baseline → trial. "
           "The last column uses the recorded player signal just before the ballot.</p>"]
    def margin(row, key):
        a, b = row["base"][key], row["changed"][key]
        if a is None or b is None:
            return "—"
        flip = " · flip" if (a >= 0) != (b >= 0) else ""
        return f"{a:+.4f} → {b:+.4f}{flip}"

    def pts(v):
        return "—" if v is None else f"{100*v:+.2f}"

    for trial in trials:
        out.append(f"<h3>{esc(trial['name'])} · {trial['baseline']} → {trial['value']}</h3>")
        if "error" in trial:
            out.append("<aside>" + esc(trial["error"]) + "</aside>")
            continue
        summary, details = [], []
        for report in reports:
            who = report["listener"]
            data = trial["listeners"][who]
            rows = data["rows"]
            before, after = rows[0], rows[1]
            b = report["ballot"]
            final = "—"
            if b and b["seq"] <= rows[-1]["seq"] and b["player_yes"] is not None:
                final = margin(rows[-2], "player_yes" if b["player_yes"] else "player_no")
            grade = data["base_grade"]
            if grade != data["grade"]:
                grade += " → " + data["grade"]
            summary.append([who, grade, pts(before["delta"]["suspicion"]), pts(after["delta"]["suspicion"]),
                            pts(after["delta"]["acting"]), margin(after, "margin"), final])
            for row in rows:
                d = row["delta"]
                details.append([who, row["seq"], row["command"], pts(d["judge"]), pts(d["acting"]),
                                pts(d["suspicion"]), delta(d["pressure"]), delta(d["margin"]),
                                delta(d["player_yes"]), delta(d["player_no"])])
        out.append(table(["Listener", "Grade", "Δ suspicion before", "Δ suspicion after",
                          "Δ acting after", "Dry margin after", "Pre-ballot margin"], summary))
        out.append("<details><summary>All step changes</summary>" +
                   table(["Listener", "Event", "Step", "Judge (pts)", "Acting (pts)", "Suspicion (pts)",
                          "Pressure", "Dry margin", "Yes margin", "No margin"], details) + "</details>")
    return "".join(out)



def render(r, reports, trials=()):
    rows = r["rows"]
    selected = rows[1].get("selected", [])
    title = f"Case #{r['card']} · {r['target']}"
    out = [f"""<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{esc(title)}</title><style>
body{{margin:3% auto;padding:1rem;max-width:1120px;background:#f7f4ec;color:#273638;font:16px/1.5 system-ui}}
h1,h2{{font-family:Georgia,serif}} h1{{font-size:2.3rem;margin:.4em 0}} small{{letter-spacing:.08em}}
div{{overflow:auto}}table{{border-collapse:collapse;width:100%;font-size:.9rem;font-variant-numeric:tabular-nums}}
td,th{{padding:.55rem;text-align:left;border-bottom:1px solid #d6d4c8}}th{{background:#224746;color:white}}
tr:nth-child(even){{background:#efede5}}details,section{{padding:1rem;background:white;margin:.6rem 0;border-radius:.4rem}}
nav a{{display:inline-block;background:#224746;color:white;padding:.45rem 1rem;margin:.4rem}}summary{{font-weight:650;cursor:pointer}}aside{{padding:1rem;background:#ffe6b8}}td{{overflow-wrap:anywhere;min-width:4em}}
</style><body><small>JUDGE INSPECTOR · SEED {esc(r['seed'])} · DAY {rows[0]['day']}</small>
<h1>{esc(title)}</h1>"""]
    if reports:
        if any(x["warnings"] for x in reports):
            out.append("<aside>Replay differences detected. See the checks under each listener before interpreting the projections.</aside>")
        out.append(compare(reports))
        out.append(sensitivity_html(trials, reports))
    else:
        out = []
    out.append(f'<h2 id="person-{r["index"]}">{esc(r["listener"])}</h2>')
    if r["warnings"]:
        out.append("<aside><b>Replay caveat</b> " + esc(" ".join(r["warnings"])) +
                   " Treat the trace as a reconstruction. The ballot below comes from the source log.</aside>")
    out.append(f"<section><b>Stored grade · {esc(rows[1].get('badge') or 'unavailable')}</b>")
    cards = {c["id"]: c for row in rows[:2] for it in row.get("items", []) for c in it["cards"]}
    for number, cid in enumerate(selected, 1):
        c = cards.get(cid, {})
        out.append(f"<p><b>{number}.</b> " + esc(c.get("text") or cid) + "<br><small>Observed " +
                   esc(c.get("observed") or "unknown") + " · Learned " + esc(c.get("learned") or "unknown") + "</small></p>")
    out.append("</section>")
    if r["flags"]:
        out.append("<aside><b>Data checks</b>" + "".join(f"<p>{esc(x)}</p>" for x in r["flags"]) + "</aside>")
    out.append(evidence_html(r))
    out.append("<h2>What changed at presentation?</h2>")
    breakdown = []
    for row in rows[:2]:
        cited = [it for it in row.get("items", []) if any(c["id"] in selected for c in it["cards"])]
        joint = next((cs.get("lean", {}).get(r["target"], 0) for cs in row.get("cases", [])
                      if cs["key"] == f"case:{r['card']}"), None)
        breakdown.append([row["command"], ", ".join(pct(it["attention"]) for it in cited) or "—",
                          delta(sum(it["lean"] for it in cited) if cited else None), delta(joint),
                          pct(row.get("judge")), pct(row.get("acting")), pct(row.get("effect", {}).get("after"))])
    out.append(table(["Step", "Attention per item", "Item weight", "Case joint weight", "Judge",
                      "Acting", "Suspicion"], breakdown))
    out.append("<p>Weights are log-odds. An item may group cited cards with other evidence. "
               "The joint weight is the extra inference beyond those items. A dash means unavailable.</p>")
    out.append("<h2>Decision timeline</h2><p>Dry votes assume no declared player vote or named nominator. "
               "Margins above zero favor execution. Changes within one command can have several causes.</p>")
    timeline = []
    for row in rows:
        v = row.get("dry", {})
        timeline.append([row["seq"], row["command"], pct(row.get("judge")), pct(row.get("acting")),
                         pct(v.get("parts", {}).get("suspicion", row.get("effect", {}).get("after"))),
                         delta(row["pressure"]), delta(v.get("margin")), verdict(v)])
    out.append(table(["Event", "Command", "Judge", "Acting", "Suspicion", "Pressure", "Margin", "Dry vote"], timeline))
    ballot = r["ballot"]
    out.append("<h2>Recorded ballot</h2>")
    if ballot:
        vote = ballot["vote"]
        out.append(f"<p>Event {ballot['seq']} · Nominated by {esc(ballot['by'])} · "
                   f"Player yes {esc(ballot['player_yes'])} · Listener <b>{esc(ballot['cast'] or verdict(vote))}</b> "
                   f"· Margin {delta(vote.get('margin'))}</p>")
        if vote.get("parts"):
            out.append(table(["Recorded component", "Points"], [(k, delta(v)) for k, v in vote["parts"].items()]))
    else:
        out.append("<p>No later ballot on this target in the same phase.</p>")
    out.append(social_html(r))
    out.append("<h2>Inspect each step</h2>")
    previous = {}
    for row in rows:
        out.append(describe(row, previous, selected))
        previous = row["trust"]
    out.append("<p>Logged suspicion at presentation " + pct(r["stance"].get("belief_before")) +
               " → " + pct(r["stance"].get("belief_after")) +
               f" · State digests checked {r['digest']['checked']}</p>")
    return "\n".join(out)


def assemble(raw, events, i, end, target, card, stances):
    commands = {e["seq"]: e["data"].get("output", "") for e in events[i:] if e["seq"] <= end}
    reports = []
    for index, (name, stance) in enumerate(stances.items()):
        item = raw["listeners"][name]
        for row in item["rows"][1:]:
            row["logged_output"] = commands.get(row["seq"], "")
        item.update(card=card, listener=name, target=target, seed=events[0]["data"]["seed"],
                    stance=stance, ballot=window(events, i, target, name)[1], index=index,
                    digest=raw["digest"], output_divergence=raw["output_divergence"])
        item["warnings"] = checks(item)
        audit(item, events)
        reports.append(item)
    markup = "".join(render(r, reports if i == 0 else None, raw.get("sensitivity", [])) for i, r in enumerate(reports))
    raw["warnings"] = list(dict.fromkeys(w for r in reports for w in r["warnings"]))
    return raw, markup + "</body></html>"


class ListTuning(argparse.Action):
    def __call__(self, parser, namespace, values, option_string=None):
        source = (ROOT / "sim/tuning.gd").read_text(encoding="utf-8")
        for key, (low, high) in sensitivity.LIMITS.items():
            line = next((line for line in source.splitlines() if line.strip().startswith(f"const {key} = ")), "")
            print(f"{line.strip() or key}   [{low}, {high}]")
        parser.exit()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("log", type=Path)
    parser.add_argument("--card", type=int, required=True)
    parser.add_argument("--listener", required=True, type=str.lower, help="Comma-separated living good NPC IDs")
    parser.add_argument("--seq", type=int, help="Select a specific player_command event")
    parser.add_argument("--godot", help="Path to Godot .NET, defaults to GODOT or godot on PATH")
    parser.add_argument("--timeout", type=int, default=600)
    parser.add_argument("--out", type=Path, help="New .html file, also creates a .json sidecar")
    parser.add_argument("--vary", action="append", default=[], metavar="CONSTANT=VALUE",
                        help="Replay one alternative value, repeat for independent trials")
    parser.add_argument("--list-tuning", action=ListTuning, nargs=0, help="Show supported settings and exit")
    args = parser.parse_args()
    try:
        events = read_log(args.log)
        who = list(dict.fromkeys(x.strip() for x in args.listener.split(",") if x.strip()))
        if not who:
            raise ValueError("Provide at least one NPC ID")
        args.listener = ",".join(who)
        i, target, _ = select(events, args.card, who[0], args.seq)
        start = events[i]["seq"]
        stances = {name: select(events, args.card, name, start)[2] for name in who}
        end, ballot = window(events, i, target, who[0])
        path = args.out or Path(f"judge-{args.log.stem}-{args.card}-{start}.html")
        if path.suffix.lower() != ".html" or path.exists() or path.with_suffix(".json").exists():
            raise ValueError("Choose a new .html path with an unused .json sidecar")
        raw = sensitivity.run(ROOT, args.vary, lambda root: replay(
            args, target, start, end, (ballot or {}).get("by"), root))
        report, markup = assemble(raw, events, i, end, target, args.card, stances)
        path.parent.mkdir(exist_ok=True, parents=True)
        with path.with_suffix(".json").open("x", encoding="utf-8") as stream:
            json.dump(report, stream, indent=2, ensure_ascii=False)
        with path.open("x", encoding="utf-8") as stream:
            stream.write(markup)
        for warning in report["warnings"]:
            print("WARNING:", warning)
        for trial in raw.get("sensitivity", []):
            if "error" in trial:
                print(f"SKIPPED {trial['name']}: {trial['error']}")
        print(path.resolve())
    except (ValueError, KeyError, OSError, subprocess.TimeoutExpired) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
