#!/usr/bin/env python3
"""Balance-sweep report: reads merged `sweep_v1` JSONL records and writes a markdown
report plus a JSON summary (docs/balance_sweep.md).

    python3 tools/sweep_report.py merged.jsonl --md sweep_report.md --json sweep_summary.json
        [--errors errors.jsonl]

Standard library only.
"""
import argparse
import json
import math
import re
import statistics
from collections import defaultdict

Z = 1.96


def wilson(k, n):
    if n == 0:
        return (0.0, 0.0, 0.0)
    p = k / n
    d = 1 + Z * Z / n
    c = (p + Z * Z / (2 * n)) / d
    h = Z * math.sqrt(p * (1 - p) / n + Z * Z / (4 * n * n)) / d
    return (p, max(0.0, c - h), min(1.0, c + h))


def diff_ci(k1, n1, k2, n2):
    """Difference of two proportions with a normal-approximation 95% interval."""
    if n1 == 0 or n2 == 0:
        return (0.0, 0.0, 0.0)
    p1, p2 = k1 / n1, k2 / n2
    se = math.sqrt(p1 * (1 - p1) / n1 + p2 * (1 - p2) / n2)
    d = p1 - p2
    return (d, d - Z * se, d + Z * se)


def pct(x):
    return "%.1f%%" % (100.0 * x)


def pts(x):
    return "%+.1f" % (100.0 * x)


def mean(xs):
    xs = list(xs)
    return sum(xs) / len(xs) if xs else 0.0


def cell_key(r):
    # A forced demon type is in the record's mode ("bot_force_daykiller"), so it keeps the
    # cell apart in grouping, deduplication and pairing.
    return (r["npcs"], r["mode"], float(r.get("insight", 1.0)) if not r["mode"].startswith("passive") else 1.0)


def cell_suffix(mode):
    """A cell's setting suffix: a forced demon type ("_force_daykiller"), a forced Minion ("_minion_maniac"), a Storyteller mode
    ("_st_evil", the three-way test) The Usual Sinners ("_sinners") and/or good lies on ("_lies"), from the first one
    on; "" for a plain cell."""
    cuts = [i for i in (mode.find("_force_"), mode.find("_minion_"), mode.find("_st_"), mode.find("_sinners"), mode.find("_lies")) if i >= 0]
    return mode[min(cuts):] if cuts else ""


def cell_label(k):
    npcs, mode, ins = k
    forced = lies = ""
    if mode.endswith("_lies"):
        mode = mode[: -len("_lies")]
        lies = ", good lies on"
    if mode.endswith("_sinners"):
        mode = mode[: -len("_sinners")]
        forced = ", The Usual Sinners"
    if "_st_" in mode:
        mode, st = mode.split("_st_", 1)
        forced = ", Storyteller %s%s" % (st, forced)
    # Only records from before Nov 18 carry a "_connections" mode; play is always on it now.
    if mode.endswith("_connections"):
        mode = mode[: -len("_connections")]
        forced = ", connections (pre-Nov 18 record)"
    if "_minion_" in mode:
        mode, d = mode.split("_minion_", 1)
        forced = ", %s forced%s" % (d, forced)
    if "_force_" in mode:
        mode, d = mode.split("_force_", 1)
        if d.endswith("_only"):
            d = d[: -len("_only")] + " alone on the script,"
        forced = ", %s forced%s" % (d, forced)
    names = {"bot_pre_m4": "bot (pre-M4)", "no_present": "bot, no presenting", "present_vote": "bot, present and vote",
             "bot_nocross": "bot, no cross-checks", "bot_nodeclare": "bot, no declaring"}
    return "%d NPCs, %s%s" % (npcs, mode if mode == "passive" else "%s insight %.1f" % (names.get(mode, mode), ins), forced + lies)


def good_win(r):
    return r.get("winner") == "good"


def load_runs(path):
    """Every record, once per (cell, seed, build): a deal played by several builds keeps them all."""
    recs = []
    with open(path, encoding="utf-8") as fh:
        for line in fh:
            line = line.strip()
            if not line:
                continue
            try:
                recs.append(json.loads(line))
            except ValueError:
                continue
    seen = {}
    for r in recs:
        seen[(cell_key(r), r["seed"], r.get("sha", ""))] = r
    return list(seen.values())


def load(path):
    return one_per_seed(load_runs(path))


def one_per_seed(recs):
    """One record per (cell, seed): keep the last."""
    seen = {}
    for r in recs:
        seen[(cell_key(r), r["seed"])] = r
    return list(seen.values())


def tagged_walkers(r):
    return r.get("night_walkers_dealt", 0)


def dealt_roles(r):
    return set(r.get("town_roles", [])) | set(r.get("minion_roles", [])) | set(r.get("demon_roles", []))


def effect_rows(games, feature_of, min_n=30):
    """Win rate with vs without each feature value. feature_of(r) -> set of labels."""
    present = defaultdict(lambda: [0, 0])
    labels = set()
    for r in games:
        for f in feature_of(r):
            labels.add(f)
    total_w = sum(1 for r in games if good_win(r))
    total_n = len(games)
    rows = []
    for f in labels:
        k1 = n1 = 0
        for r in games:
            if f in feature_of(r):
                n1 += 1
                k1 += 1 if good_win(r) else 0
        k2, n2 = total_w - k1, total_n - n1
        if n1 < min_n or n2 < min_n:
            continue
        d, lo, hi = diff_ci(k1, n1, k2, n2)
        rows.append({"feature": f, "with_n": n1, "with_win": k1 / n1, "without_n": n2,
                     "without_win": k2 / n2 if n2 else 0.0, "diff": d, "lo": lo, "hi": hi,
                     "significant": lo > 0 or hi < 0})
    rows.sort(key=lambda x: -abs(x["diff"]))
    return rows


def effect_table(rows, title, out):
    out.append("**%s**\n" % title)
    if not rows:
        out.append("_Not enough games._\n")
        return
    out.append("| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |")
    out.append("|---|---|---|---|---|---|")
    for x in rows:
        mark = " **\\***" if x["significant"] else ""
        out.append("| %s | %d | %s | %d | %s | %s (%s to %s)%s |" % (
            x["feature"], x["with_n"], pct(x["with_win"]), x["without_n"], pct(x["without_win"]),
            pts(x["diff"]), pts(x["lo"]), pts(x["hi"]), mark))
    out.append("")


def town_role_stats(games):
    stats = defaultdict(lambda: {"n": 0, "death_days": [], "early_kill": 0, "exec_good": 0, "claimed": 0})
    for r in games:
        for p in r.get("people", []):
            if p.get("evil_at_start"):
                continue
            s = stats[p["role"]]
            s["n"] += 1
            if p.get("death_day", -1) >= 0:
                s["death_days"].append(p["death_day"])
            if p.get("death_cause") == "demon" and 0 <= p.get("death_day", -1) <= 2:
                s["early_kill"] += 1
            if p.get("death_cause") == "executed" and p.get("alignment") == "good":
                s["exec_good"] += 1
            if p.get("claim_public"):
                s["claimed"] += 1
    return stats


def bluff_stats(games):
    stats = defaultdict(lambda: {"picked": 0, "contested": 0, "executed": 0, "demon": 0})
    for r in games:
        demons = set(r.get("demon_roles", []))
        for p in r.get("people", []):
            if not p.get("evil_at_start"):
                continue
            claim = p.get("claimed_role") or ""
            if not claim or claim == p.get("role"):
                continue
            s = stats[claim]
            s["picked"] += 1
            if p.get("role") in demons:
                s["demon"] += 1
            if p.get("claim_contested"):
                s["contested"] += 1
            if p.get("executed_while_bluffing"):
                s["executed"] += 1
    return stats



# ---------------- counters: what evil bluffs, or which Minion it has, against the good roles dealt

COUNTER_MIN = 30      # deals needed on each side of a comparison, as effect_rows has
COUNTER_LIST_P = 0.01  # a pair this unlikely by chance alone is listed
COUNTER_FDR = 0.10    # and marked when it holds up against the number of pairs compared


def good_lies_section(lied, by_cell, out, summary):
    """Cells with "Good townsfolk may lie" on, each against the same seeds with it off, and what the liars did
    (tools/sweep_record.gd, good_lies)."""
    if not lied:
        return
    out.append("## Good lies on and off\n")
    out.append("Games played both ways: the same seed, size, script and player.\n")
    out.append("| Cell | Paired games | Good wins, off | Good wins, on | Good wins only when off | Good wins only when on |")
    out.append("|---|---|---|---|---|---|")
    summary["good_lies"] = {}
    for k in lied:
        off = {r["seed"]: good_win(r) for r in by_cell.get((k[0], k[1][: -len("_lies")], k[2]), [])}
        pairs = [(off[r["seed"]], good_win(r)) for r in by_cell[k] if r["seed"] in off]
        row = {"pairs": len(pairs), "off": sum(1 for a, _ in pairs if a), "on": sum(1 for _, b in pairs if b),
               "only_off": sum(1 for a, b in pairs if a and not b), "only_on": sum(1 for a, b in pairs if b and not a)}
        summary["good_lies"][cell_label(k)] = row
        if pairs:
            n = len(pairs)
            out.append("| %s | %d | %d (%s) | %d (%s) | %d | %d |" % (cell_label(k), n, row["off"], pct(row["off"] / n), row["on"], pct(row["on"] / n), row["only_off"], row["only_on"]))
    out.append("")
    fates = [("made_up_told", "told a made-up reading"), ("took_back", "took it back"), ("hanged", "hanged"), ("killed_at_night", "killed at night")]
    for k in lied:
        recs = [r["good_lies"] for r in by_cell[k] if "good_lies" in r]
        total = {f: sum(r[f] for r in recs) for f in ["liars"] + [f for f, _ in fates]}
        claims = defaultdict(lambda: {"good": 0, "evil": 0, "true": 0})
        for r in recs:
            for gift, row in r["claims"].items():
                for who, n in row.items():
                    claims[gift][who] += n
        summary["good_lies"][cell_label(k)].update(total, claims={g: dict(c) for g, c in claims.items()})
        out.append("### %s\n" % cell_label(k))
        out.append("Good people who lied: %d, in %d of %d games. Of them: %s.\n" % (total["liars"], sum(1 for r in recs if r["liars"]), len(recs),
                   ", ".join("%d %s" % (total[f], says) for f, says in fates)))
        out.append("| Gift claimed before the town | Falsely, by someone good | Falsely, by someone evil | Truly |")
        out.append("|---|---|---|---|")
        for gift, c in sorted(claims.items(), key=lambda x: (-x[1]["good"], x[0])):
            out.append("| %s | %d | %d | %d |" % (gift, c["good"], c["evil"], c["true"]))
        out.append("")


def counter_group(r):
    """The size and player whose games are pooled: every Storyteller setting and build together, since
    each deals the same seeds. A forced demon type, The Usual Sinners and each Insight stay apart."""
    npcs, mode, insight = cell_key(r)
    return (npcs, re.sub(r"_st_[^_]+", "", mode), insight)


def deal_key(r):
    """The deal: the same people in the same roles on the same script, whichever build or setting played it."""
    return (r["npcs"], r["seed"], r.get("script_fingerprint", ""), tuple(p.get("role") for p in r.get("people", [])))


def two_sided_p(d, se):
    if se <= 0:
        return 1.0 if d == 0 else 0.0
    return math.erfc(abs(d) / se / math.sqrt(2))


def contrast(groups, signs):
    """The signed sum of the groups' means, as {"diff", "lo", "hi", "p"}. Its error is from the spread of
    the deals inside the groups, pooled: a deal played several times is an average, which strays less than a single win or loss."""
    ms = [mean(g) for g in groups]
    dof = sum(len(g) for g in groups) - len(groups)
    var = sum((x - m) ** 2 for g, m in zip(groups, ms) for x in g) / dof if dof > 0 else 0.0
    se = math.sqrt(var * sum(1 / len(g) for g in groups))
    d = sum(s * m for s, m in zip(signs, ms))
    return {"diff": d, "lo": d - Z * se, "hi": d + Z * se, "p": two_sided_p(d, se)}


def mark_standouts(rows):
    """Sorts by p, and sets "listed" (unlikely by chance alone) and "stands_out" (listed, and holds up against
    how many were compared: Benjamini-Hochberg, so of the marked at most about COUNTER_FDR would be chance). A row with "own_p"
    must also differ that clearly from the role's usual effect, or a strong role would be listed under every bluff."""
    rows.sort(key=lambda x: x["p"])
    last = max([i + 1 for i, x in enumerate(rows) if x["p"] <= COUNTER_FDR * (i + 1) / len(rows)] or [0])
    for i, x in enumerate(rows):
        x["listed"] = max(x["p"], x.get("own_p", 0.0)) < COUNTER_LIST_P
        x["stands_out"] = x["listed"] and i < last
    return rows


def public_bluffs(r):
    """(bluff, hanged) for each soul evil at the start that claimed a role not its own before the town."""
    return [(p["claimed_role"], p.get("death_cause") == "executed") for p in r.get("people", [])
            if p.get("evil_at_start") and p.get("claim_public") and p.get("claimed_role") and p["claimed_role"] != p.get("role")]


def bluff_counters(games, min_n=COUNTER_MIN):
    """Each public bluff against each good role dealt: {"hanged": rows, "won": rows}. A deal counts once
    for a bluff, as the average over the games of it in which the bluff was made."""
    town = {}
    seen = defaultdict(lambda: defaultdict(list))  # bluff -> deal -> [(hanged, good won)]
    for r in games:
        k = deal_key(r)
        town[k] = set(r.get("town_roles", []))
        for claim, hanged in public_bluffs(r):
            seen[claim][k].append((float(hanged), float(good_win(r))))
    roles = sorted(set().union(*town.values())) if town else []
    out = {}
    for i, what in enumerate(["hanged", "won"]):
        by = {c: {k: mean(x[i] for x in v) for k, v in deals.items()} for c, deals in seen.items()}
        rows = []
        for role in roles:
            split = {c: ([v for k, v in d.items() if role in town[k]], [v for k, v in d.items() if role not in town[k]]) for c, d in by.items()}
            for c, (a, b) in split.items():
                if len(a) < min_n or len(b) < min_n:
                    continue
                oa = [v for o, s in split.items() if o != c for v in s[0]]
                ob = [v for o, s in split.items() if o != c for v in s[1]]
                if not oa or not ob:
                    continue
                rows.append(dict(contrast([a, b], [1, -1]), own_p=contrast([a, b, oa, ob], [1, -1, -1, 1])["p"], bluff=c, role=role, with_n=len(a), with_rate=mean(a),
                                 without_n=len(b), without_rate=mean(b), usual=mean(oa) - mean(ob)))
        out[what] = mark_standouts(rows)
    return out


def minion_counters(games, min_n=COUNTER_MIN):
    """Good's win rate with each Minion and good role dealt together, against what the two do apart:
    (role alone) + (Minion alone) - (neither). What's left is the pairing's own effect."""
    deals = defaultdict(list)
    dealt = {}
    for r in games:
        k = deal_key(r)
        deals[k].append(float(good_win(r)))
        dealt[k] = (set(r.get("town_roles", [])), set(r.get("minion_roles", [])))
    won = {k: mean(v) for k, v in deals.items()}
    roles = sorted(set().union(*(d[0] for d in dealt.values()))) if dealt else []
    minions = sorted(set().union(*(d[1] for d in dealt.values()))) if dealt else []
    rows = []
    for m in minions:
        for role in roles:
            cells = [[], [], [], []]  # both, role alone, Minion alone, neither
            for k, (t, ms) in dealt.items():
                cells[(0 if role in t else 2) if m in ms else (1 if role in t else 3)].append(won[k])
            if min(len(c) for c in cells) < min_n:
                continue
            both, ro, mi, no = (mean(c) for c in cells)
            rows.append(dict(contrast(cells, [1, -1, -1, 1]), minion=m, role=role, n=len(cells[0]), win=both,
                             expected=ro + mi - no, role_alone_n=len(cells[1]), role_alone=ro, minion_alone_n=len(cells[2]), minion_alone=mi))
    return mark_standouts(rows)


def counter_note(rows, out):
    """The pairs worth listing, with how many chance alone would list."""
    listed = [x for x in rows if x["listed"]]
    if not rows:
        out.append("_Not enough deals to compare any pair._\n")
    else:
        out.append("%d pair%s compared; %d listed, where chance alone would list about %.1f at most; %d marked.\n" % (
            len(rows), "" if len(rows) == 1 else "s", len(listed), COUNTER_LIST_P * len(rows), sum(1 for x in rows if x["stands_out"])))
    return listed


def counters_section(label, games, out):
    deals = len({deal_key(r) for r in games})
    out.append("### %s\n" % label)
    out.append("%d games of %d deals.\n" % (len(games), deals))
    bluffs = bluff_counters(games)
    mark = lambda x: " **\\***" if x["stands_out"] else ""
    gap = lambda x: "%s (%s to %s)%s" % (pts(x["diff"]), pts(x["lo"]), pts(x["hi"]), mark(x))
    for what, title, col in [("hanged", "Evil's public bluff against a good role dealt: the bluffer hanged", "Hanged"),
                             ("won", "Evil's public bluff against a good role dealt: good won", "Good won")]:
        out.append("**%s**\n" % title)
        listed = counter_note(bluffs[what], out)
        if listed:
            out.append("| Bluff | Good role | %s with it (deals) | Without it (deals) | Difference (95%% CI) | The role's difference over other bluffs |" % col)
            out.append("|---|---|---|---|---|---|")
            for x in listed:
                out.append("| %s | %s | %s (%d) | %s (%d) | %s | %s |" % (x["bluff"], x["role"],
                    pct(x["with_rate"]), x["with_n"], pct(x["without_rate"]), x["without_n"], gap(x), pts(x["usual"])))
            out.append("")
    minions = minion_counters(games)
    out.append("**Minion against a good role dealt: good won**\n")
    listed = counter_note(minions, out)
    if listed:
        out.append("| Minion | Good role | Both dealt (deals) | Expected from each apart | Difference (95% CI) | Role alone (deals) | Minion alone (deals) |")
        out.append("|---|---|---|---|---|---|---|")
        for x in listed:
            out.append("| %s | %s | %s (%d) | %s | %s | %s (%d) | %s (%d) |" % (x["minion"], x["role"], pct(x["win"]), x["n"], pct(x["expected"]), gap(x),
                pct(x["role_alone"]), x["role_alone_n"], pct(x["minion_alone"]), x["minion_alone_n"]))
        out.append("")
    return {"games": len(games), "deals": deals, "bluffs": bluffs, "minions": minions}


def marked_watch(games):
    """The Marked watch (Michael, Nov 27): (a) Marked-dealt games where the real holder was
    never hanged, both among games with an evil Marked claim and among all Marked games; (b) once the holder was hanged, the evil
    claimer's change in the town's mean evil chance (last sample before the hanging against
    the first after it) and what became of them, by Demon or Minion. Records from before the
    watch (no `burden_claims`) are skipped."""
    watched = [g for g in games if "burden_claims" in g and g.get("secret") == "marked"]
    with_evil = [g for g in watched if any(c.get("kind") == "marked" and c.get("alignment_at_claim") == "evil" for c in g["burden_claims"])]
    never_all = [g for g in watched if g.get("after_holder", {}).get("holder_hanged_day", -1) < 0]
    never = [g for g in never_all if g in with_evil]
    rows = {"demon": [], "minion": []}
    for g in with_evil:
        ah = g.get("after_holder", {})
        hd = ah.get("holder_hanged_day", -1)
        if hd < 0:
            continue
        for c in ah.get("evil_claimers", []):
            series = g.get("claimer_suspicion", {}).get(c["id"], [])
            before = [x["mean_evil"] for x in series if x["day"] < hd or (x["day"] == hd and x["phase"] == "dawn")]
            after = [x["mean_evil"] for x in series if x["day"] > hd or (x["day"] == hd and x["phase"] == "after_meeting")]
            delta = (after[0] - before[-1]) if before and after else None
            won = g.get("winner") == "evil"
            rows["demon" if c.get("demon") else "minion"].append({"delta": delta, "hanged": c.get("hanged"), "survived": c.get("survived"), "won": won})
    return {"marked_games": len(watched), "with_evil_claim": len(with_evil), "holder_never_hanged": len(never), "holder_never_hanged_all": len(never_all), "after_holder": rows}


def _agg_evidence(games, field):
    """Sums one evidence section's buckets over the games (tools/evidence_stats.gd)."""
    acc = defaultdict(lambda: defaultdict(float))
    used = 0
    for r in games:
        m = r.get(field)
        if not isinstance(m, dict):
            continue
        used += 1
        for k, b in m.items():
            t = acc[k]
            for f, v in b.items():
                if f == "max_abs":
                    t[f] = max(t[f], float(v))
                else:
                    t[f] += float(v)
            # Records from before the Dec 4 fields (clears evil, the dead, chance) lack them:
            # those columns come only from records that have them (Codex on #736).
            # Records from before the Dec 6 teller split count leans on a card's own teller among
            # its clears and pushes; newer ones count them apart (n_self_*).
            if "n_self_neg" in b:
                t["_self_new"] += 1
            if "sum_chance_pos" in b:
                t["_new"] += 1
                t["_npos_new"] += float(b.get("n_pos_evil", 0)) + float(b.get("n_pos_good", 0))
                t["_nng_new"] += float(b.get("n_neg_good", 0))
    rows = []
    for k, b in acc.items():
        n = int(b["n"])
        if n <= 0:
            continue
        npe, npg = int(b["n_pos_evil"]), int(b["n_pos_good"])
        nne, nng = int(b["n_neg_evil"]), int(b["n_neg_good"])
        npos = npe + npg
        has_new = b["_new"] > 0
        npos_new, nneg_new = int(b["_npos_new"]), nne + int(b["_nng_new"])
        rows.append({
            "key": k,
            "n": n,
            "mean_abs": b["sum_abs"] / n,
            "max_abs": b["max_abs"],
            "n_pos_evil": npe,
            "mean_pos_evil": (b["sum_pos_evil"] / npe) if npe else None,
            "n_pos_good": npg,
            "mean_pos_good": (b["sum_pos_good"] / npg) if npg else None,
            "n_neg_evil": nne,
            "mean_neg_evil": (b["sum_neg_evil"] / nne) if nne else None,
            "n_neg_good": nng,
            # None when no record had the field (older records), shown as a dash.
            "n_dead": int(b["n_dead"]) if has_new else None,
            "evil_precision": (npe / npos) if npos else None,
            # What precision chance alone gives: the evil share among the listener's living
            # others when each push was held, over the records that carry it.
            "chance": (b["sum_chance_pos"] / npos_new) if npos_new else None,
            # Of the clearing leans, the share that cleared someone evil (a bluff that worked).
            "clears_evil_share": (nne / nneg_new) if has_new and nneg_new else None,
            # Leans on the evidence's own teller (Dec 6 records on): clears and pushes, or None.
            "n_self_neg": int(b["n_self_neg"]) if b["_self_new"] > 0 else None,
            "n_self_pos": int(b["n_self_pos"]) if b["_self_new"] > 0 else None,
            "mean_self_neg": (b["sum_self_neg"] / b["n_self_neg"]) if b["n_self_neg"] else None,
            "mean_self_pos": (b["sum_self_pos"] / b["n_self_pos"]) if b["n_self_pos"] else None,
        })
    rows.sort(key=lambda x: (-x["mean_abs"], -x["n"], x["key"]))
    return used, rows


def evidence_impact(games):
    """Belief log-odds swings by single evidence kind, joint combination, and presented case,
    each as card-days and (newer records) once per card, plus single kinds by teller."""
    used_k, kinds = _agg_evidence(games, "evidence_kinds")
    _, combos = _agg_evidence(games, "evidence_combos")
    _, cases = _agg_evidence(games, "evidence_cases")
    _, kinds_once = _agg_evidence(games, "evidence_kinds_once")
    _, by_teller = _agg_evidence(games, "evidence_kinds_by_teller_once")
    return {"games": used_k, "kinds": kinds, "combos": combos, "cases": cases,
            "kinds_once": kinds_once, "by_teller_once": by_teller}


def _fmt_mean(m, n):
    return ("%+.2f (%d)" % (m, n)) if m is not None else "–"


def _evidence_table(title, rows, out, min_n=1, limit=25):
    shown = [r for r in rows if r["n"] >= min_n][:limit]
    if not shown:
        return
    out.append("### %s\n" % title)
    out.append("| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |")
    out.append("|---|---|---|---|---|---|---|---|---|---|")
    for r in shown:
        ne = ("−%.2f (%d)" % (r["mean_neg_evil"], r["n_neg_evil"])) if r["mean_neg_evil"] is not None else "–"
        dead = str(r["n_dead"]) if r["n_dead"] is not None else "–"
        out.append("| %s | %d | %.2f | %.2f | %s | %s | %s | %s | %s | %s |" % (
            r["key"], r["n"], r["mean_abs"], r["max_abs"], _fmt_mean(r["mean_pos_evil"], r["n_pos_evil"]),
            _fmt_mean(r["mean_pos_good"], r["n_pos_good"]), ne,
            pct(r["evil_precision"]) if r["evil_precision"] is not None else "–",
            pct(r["chance"]) if r["chance"] is not None else "–", dead))
    out.append("")


def _teller_table(rows, out, min_n=1):
    """Single kinds, once per card, split by who told them: evil precision against chance, and
    how often the clearing leans cleared someone evil."""
    by_kind = defaultdict(dict)
    for r in rows:
        kind, _, cls = r["key"].partition("|")
        by_kind[kind][cls] = r
    shown = sorted(by_kind, key=lambda k: -sum(x["n"] for x in by_kind[k].values()))
    if not shown:
        return
    out.append("### Single-evidence kinds by teller (once per card)\n")
    out.append("Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. \"Clears evil\" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart (\"on itself\": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show \"on itself\" as a dash.\n")
    out.append("| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |")
    out.append("|---|---|---|---|---|---|---|---|---|")
    def cell(r):
        if r is None or r["evil_precision"] is None:
            return "–"
        return "%s / %s (%d)" % (pct(r["evil_precision"]), pct(r["chance"]) if r["chance"] is not None else "–", r["n_pos_evil"] + r["n_pos_good"])
    def clears(r):
        if r is None or r["clears_evil_share"] is None:
            return "–"
        return "%s of %d" % (pct(r["clears_evil_share"]), r["n_neg_evil"] + r["n_neg_good"])
    def on_self(r):
        if r is None or r["n_self_neg"] is None:
            return "–"
        neg = ("%d (−%.2f)" % (r["n_self_neg"], r["mean_self_neg"])) if r["mean_self_neg"] is not None else "0"
        pos = ("%d (+%.2f)" % (r["n_self_pos"], r["mean_self_pos"])) if r["mean_self_pos"] is not None else "0"
        return "%s / %s" % (neg, pos)
    for k in shown:
        d = by_kind[k]
        if sum(x["n"] for x in d.values()) < min_n:
            continue
        out.append("| %s | %s | %s | %s | %s | %s | %s | %s | %s |" % (k, cell(d.get("good")), cell(d.get("delusional")), cell(d.get("evil")), cell(d.get("public")), clears(d.get("good")), clears(d.get("evil")), on_self(d.get("good")), on_self(d.get("evil"))))
    out.append("")

WATCH_BUCKETS = [("strong", "Strong claim (worth 4+)", "65%"), ("mid", "Mid claim (worth 3)", "41%"), ("low", "Low claim (worth 2)", ""),
                 ("zero", "Claim worth nothing now (spent, Martyr, ...)", ""), ("warden", "The Warden", "22%"), ("unclaimed", "Never claimed", "8%")]


def watch_stats(games):
    """Sum each game's `watch` tallies (tools/sweep_record.gd _watch) over a cell."""
    n = len(games)
    kp = defaultdict(lambda: [0, 0])
    spared = defaultdict(lambda: [0, 0])
    wrong = defaultdict(int)
    counts = defaultdict(int)
    strong = [0, 0]
    lone = [0, 0]
    days = sum(r.get("days", 0) for r in games)
    for r in games:
        wt = r["watch"]
        for b, (e, k) in wt.get("kill_pick", {}).items():
            kp[b][0] += e
            kp[b][1] += k
        for b, (e, k) in wt.get("spared_frame", {}).items():
            spared[b][0] += e
            spared[b][1] += k
        for b, c in wt.get("wrongful_by_frame", {}).items():
            wrong[b] += c
        for b, c in wt.get("counts", {}).items():
            counts[b] += c
        s = wt.get("strong_claimants", [0, 0])
        strong[0] += s[0]
        strong[1] += s[1]
        bp = wt.get("bluff_pool", {})
        if bp.get("pool_walkers", 0) == 1 and bp.get("demon_bluff"):
            lone[0] += 1
            lone[1] += 1 if bp.get("demon_bluff_walks") else 0
    for f in ["lies", "vigils", "vigils_seen", "vigils_demon", "exec_good"]:
        counts[f] = sum(r.get(f, 0) for r in games)
    # Michael's Dec 20 additions: summed tallies, and the games that carry them (older records don't).
    dec20 = {}
    for key in ["kill_switch", "lie_rework", "block_pref", "cant_follow", "bare_accuse", "revenant_frame", "spare_delusional", "poison_keep", "failed_kill", "walker_read", "dead_invention", "relay_contest", "fake_quiet", "walk_backing"]:
        rows = [r["watch"][key] for r in games if key in r["watch"]]
        tot = defaultdict(int)
        for row in rows:
            for f, c in row.items():
                tot[f] += c
        dec20[key] = {"games": len(rows), "tally": dict(tot)}
    dec20["block_pref"]["games_withheld"] = sum(1 for r in games if r["watch"].get("block_pref", {}).get("withheld", 0) > 0)
    reach = defaultdict(lambda: defaultdict(float))
    grades = defaultdict(lambda: [0, 0])
    truth = defaultdict(lambda: [0, 0, 0.0, 0])
    for r in games:
        wt = r["watch"]
        for b, row in wt.get("case_reach", {}).items():
            for f, v in row.items():
                reach[b][f] += v
        for g, (k, y) in wt.get("nomination_grades", {}).items():
            grades[g][0] += k
            grades[g][1] += y
        for role, row in wt.get("fake_truth", {}).items():
            for i in range(4):
                truth[role][i] += row[i]
    return {"games": n, "days": days, "kill_pick": dict(kp), "spared_frame": dict(spared), "wrongful_by_frame": dict(wrong),
            "strong_claimants": strong, "demon_lone_walker": lone, "counts": dict(counts), "dec20": dec20,
            "case_reach": {b: dict(v) for b, v in reach.items()}, "nomination_grades": dict(grades), "fake_truth": dict(truth)}


BADGES = ["strong", "damning", "moderate", "weak", "negligible", "contradicts", "ungraded", "none"]


def evidence_watch_section(wt, out):
    """The evidence side's watch counters (Michael, Dec 20; tools/sweep_record.gd _evidence_watch)."""
    reach, grades, truth = wt.get("case_reach", {}), wt.get("nomination_grades", {}), wt.get("fake_truth", {})
    order = lambda keys: sorted(keys, key=lambda b: BADGES.index(b) if b in BADGES else len(BADGES))
    if reach:
        out.append("**Case reach by badge** (each listener's first hearing of a presented case)\n")
        out.append("| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |")
        out.append("|---|---|---|---|---|---|---|---|---|")
        for b in order(reach):
            r = reach[b]
            h = int(r.get("hearings", 0))
            if not h:
                continue
            pn, vt = int(r.get("push_n", 0)), int(r.get("voted", 0))
            out.append("| %s | %d | %d / %d / %d | %+.3f | %s | %s | %d | %s | %s |" % (
                b, h, r.get("accept", 0), r.get("partial", 0), r.get("reject", 0), r.get("move_sum", 0.0) / h,
                pct(r.get("moved_against", 0) / h), pct(r.get("push_against", 0) / pn) if pn else "–",
                vt, pct(r.get("voted_yes", 0) / vt) if vt else "–", pct(r.get("close", 0) / vt) if vt else "–"))
        out.append("\nNear-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.\n")
    if grades:
        out.append("**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)\n")
        out.append("| Grade | Nominations | Yes votes drawn | Per nomination |")
        out.append("|---|---|---|---|")
        for g in order(grades):
            k, y = grades[g]
            out.append("| %s | %d | %d | %s |" % (g, k, y, ("%.2f" % (y / k)) if k else "–"))
        out.append("")
    if truth:
        out.append("**Evil's made-up readings that come out true** (the latest version of each)\n")
        out.append("| Faked gift | Judged | True | A random answer would be |")
        out.append("|---|---|---|---|")
        for role in sorted(truth, key=lambda x: -truth[x][0]):
            j, t, cs, cn = truth[role]
            out.append("| %s | %d | %s | %s |" % (role, j, pct(t / j) if j else "–", pct(cs / cn) if cn else "–"))
        out.append("")


def watch_section(label, wt, out):
    n, c = wt["games"], wt["counts"]
    frac = lambda a, b: "%d of %d (%s)" % (a, b, pct(a / b)) if b else "– (none)"
    per = lambda a: "%.2f a game" % (a / n) if n else "–"
    out.append("### %s (n=%d)\n" % (label, n))
    out.append("**Spared suspicion**\n")
    out.append("| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |")
    out.append("|---|---|---|---|")
    for b, name, ref in [("0", "No kill night survived since the claim", ""), ("1", "One kill night survived", "36%"), ("2", "Two or more", "49%")]:
        e, k = wt["spared_frame"].get(b, [0, 0])
        out.append("| %s | %d | %s | %s |" % (name, e, pct(k / e) if e else "–", ref or "–"))
    out.append("")
    out.append("| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |")
    out.append("|---|---|---|---|---|")
    for b, name, ref in WATCH_BUCKETS:
        e, k = wt["kill_pick"].get(b, [0, 0])
        out.append("| %s | %d | %d | %s | %s |" % (name, e, k, pct(k / e) if e else "–", ref or "–"))
    out.append("")
    s = wt["strong_claimants"]
    out.append("- Strong good claimants hanged: %s; reference 3 of 67 (4%%)." % frac(s[1], s[0]))
    wf = wt["wrongful_by_frame"]
    out.append("\n**Two frames**\n")
    out.append("- Wrongful hangings: %s (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon %d, Minion %d, both %d, neither %d (reference: the Demon frame hanged 17 times in 30 games)."
               % (per(c.get("exec_good", 0)), wf.get("demon", 0), wf.get("minion", 0), wf.get("both", 0), wf.get("unframed", 0)))
    out.append("\n**New behaviours**\n")
    days = wt["days"]
    out.append("- Lookout asks: %d (%s a day across the town; reference about 0.4). Good askers naming evil: %s (reference 81%%)."
               % (c.get("lookout_asks", 0), ("%.2f" % (c.get("lookout_asks", 0) / days)) if days else "–", frac(c.get("lookout_asks_good_on_evil", 0), c.get("lookout_asks_good", 0))))
    out.append("- Lookouts kept by the player (bot cells only): %d; saw someone %d; saw the Demon %d." % (c.get("vigils", 0), c.get("vigils_seen", 0), c.get("vigils_demon", 0)))
    out.append("- Vouches for a claim: %s; window alibis for the nominee: %s; other exonerations: %s." % (per(c.get("vouches", 0)), per(c.get("exonerate_alibi", 0)), per(c.get("exonerate_other", 0))))
    out.append("- Vouches caught (someone saw the subject out): %d, in %d catches; lies about another rebutted at the meeting: %d."
               % (c.get("vouches_caught", 0), c.get("vouch_catches", 0), c.get("rebut_lie_other", 0)))
    out.append("- Readings about others doubted: %s." % per(c.get("readings_doubted", 0)))
    out.append("- Confronting a secret: %s (%d honest answers, %d evil denials, %d admissions of the Mark). Lies: %s, of which confrontation denials %s."
               % (per(c.get("confronts", 0)), c.get("confront_honest", 0), c.get("confront_lies", 0), c.get("confront_admissions", 0), per(c.get("lies", 0)), per(c.get("confront_lies", 0))))
    out.append("- Evil alibi lies: %s." % per(c.get("alibi_lies", 0)))
    lone = wt["demon_lone_walker"]
    out.append("\n**Bluffs**\n")
    out.append("- The Demon bluffing the only walking gift in its pool: %s (target about 65%%, #966)." % frac(lone[1], lone[0]))
    dec20_section(wt.get("dec20", {}), frac, out)
    out.append("")
    evidence_watch_section(wt, out)


def dec20_section(d, frac, out):
    """Michael's Dec 20 watch items (tools/sweep_record.gd _watch_dec20). No reference figures yet."""
    if not any(v.get("games") for v in d.values()):
        return
    out.append("\n**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**\n")
    ks = d.get("kill_switch", {})
    if ks.get("games"):
        t = ks["tally"]
        tested = t.get("choices", 0) - t.get("zag", 0)
        out.append("- The Demon changing its kill: of %d kill choices (%d unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in %s, and to spare its Demon frame in %s."
                   % (t.get("choices", 0), t.get("zag", 0), frac(t.get("proof", 0), tested), frac(t.get("frame", 0), tested)))
    lr = d.get("lie_rework", {})
    if lr.get("games"):
        t = lr["tally"]
        vetted = t.get("readings", 0) - t.get("unvetted", 0)
        out.append("- Evil reworking a made-up reading: %s of the checked readings (%d made up, %d never checked). Of the rest: kept %d, slipped through unnoticed %d, held back %d, told true instead %d. Lies that did little against the frame but were kept to shield a teammate: %d."
                   % (frac(t.get("reworked", 0), vetted), t.get("readings", 0), t.get("unvetted", 0), t.get("ok", 0), t.get("slipped", 0), t.get("held", 0), t.get("truth", 0), t.get("shielded", 0)))
    cf = d.get("cant_follow", {})
    if cf.get("games"):
        t = cf["tally"]
        if t.get("heard", 0):
            out.append("- \"I lost the thread\" in answer to a presented case: %s of fresh hearings (\"that doesn't square with what I know\": %d, apart)."
                       % (frac(t.get("lost_thread", 0), t.get("heard", 0)), t.get("clashes_own", 0)))
        else:
            out.append("- \"I lost the thread\": no presented cases heard in this cell.")
    sd = d.get("spare_delusional", {})
    if sd.get("games"):
        t = sd["tally"]
        inf = t.get("inferred_real", 0) + t.get("inferred_wrong", 0)
        real = t.get("inferred_real", 0) + t.get("missed_real", 0)
        out.append("- Spare the Delusional (smarter evil 3.1): evil took %d kill candidates to be Delusional, %s of them rightly; it saw through %s of the real Delusional's candidacies. The spare changed the pick %d times; %d taken for Delusional were killed all the same."
                   % (inf, frac(t.get("inferred_real", 0), inf), frac(t.get("inferred_real", 0), real), t.get("changed_pick", 0), t.get("killed_inferred", 0)))
    pk = d.get("poison_keep", {})
    if pk.get("games"):
        t = pk["tally"]
        out.append("- Poison rather than kill (smarter evil 3.2): evil committed to keeping %d claimants poisoned (%d after a wrong poisoned reading, %d after only true clears), declined %d, broke off %d. Kept poisoned %d nights; of the %d readings shared from them, %s misled. Killed all the same while kept: %d."
                   % (t.get("committed_wrong", 0) + t.get("committed_clears", 0), t.get("committed_wrong", 0), t.get("committed_clears", 0), t.get("declined", 0), t.get("broken", 0),
                      t.get("kept_nights", 0), t.get("readings_shared", 0), frac(t.get("readings_misled", 0), t.get("readings_shared", 0)), t.get("killed_while_kept", 0)))
    fkd = d.get("failed_kill", {})
    if fkd.get("games"):
        t = fkd["tally"]
        out.append("- A failed kill's penalty lifted once its protector was gone: %d candidacies; the Demon went back for them %d times."
                   % (t.get("lifted", 0), t.get("reattempted", 0)))
    uw = d.get("walker_read", {})
    if uw.get("games"):
        t = uw["tally"]
        g = t.get("given", 0)
        out.append("- Reading an unclaimed walker (smarter evil 3.5): %d kill candidacies carried the walker bonus. Really a walking gift: %s; the Unrequited: %d; anything else: %d. The bonus changed the pick %d times; %d of those candidates were killed."
                   % (g, frac(t.get("real_gift", 0), g), t.get("real_unrequited", 0), t.get("other", 0), t.get("changed_pick", 0), t.get("killed", 0)))
    di = d.get("dead_invention", {})
    if di.get("games"):
        t = di["tally"]
        g, ev = di["games"], t.get("evil_souls", 0)
        out.append("- A reading invented for the dead (smarter evil 3.3): %d opportunities in %d games (%.2f a game, %.2f per evil soul); evil took %s. Told by gossip %d times, at the meeting %d. Listeners noticed the swap %d times (and an honest relay clashed %d times)."
                   % (t.get("opportunities", 0), g, t.get("opportunities", 0) / g if g else 0, t.get("opportunities", 0) / ev if ev else 0,
                      frac(t.get("fabricated", 0), t.get("opportunities", 0)), t.get("told_gossip", 0), t.get("told_meeting", 0),
                      t.get("caught_evil_teller", 0), t.get("caught_good_teller", 0)))
    rc = d.get("relay_contest", {})
    if rc.get("games"):
        t = rc["tally"]
        parts = []
        for c, cn in (("good", "a good soul"), ("evil", "evil")):
            for r, rn in (("true", "a true relay"), ("false", "an invented one")):
                p = "%s_%s_" % (c, r)
                n = t.get(p + "answers", 0)
                if n:
                    parts.append("%s answered %s %d times (the town sided with the teller %d, the answer %d, neither %d)"
                                 % (cn, rn, n, t.get(p + "sided_teller", 0), t.get(p + "sided_answer", 0), t.get(p + "sided_neither", 0)))
        out.append("- Contesting a relayed dead reading (Michael, Dec 21) in %d games: %s. Evil had %d chances to answer a true relay and took %d."
                   % (rc["games"], "; ".join(parts) if parts else "no answers", t.get("evil_chances", 0), t.get("evil_took", 0)))
    wb = d.get("walk_backing", {})
    if wb.get("games"):
        t = wb["tally"]
        out.append("- Backing the Demon's walking claim (Michael, Dec 22) in %d games: the Demon told the town a walking story in %d; a Minion had %d nights it could back one and backed %d, telling the town of %d. Good souls caught it lying %d times. In games with a backing the Demon was hanged in %d and the backer in %d."
                   % (wb["games"], t.get("claim_games", 0), t.get("chances", 0), t.get("backed", 0), t.get("told_town", 0), t.get("caught", 0), t.get("demon_hanged", 0), t.get("backer_hanged", 0)))
    fq = d.get("fake_quiet", {})
    if fq.get("games"):
        t = fq["tally"]
        out.append("- A faked quiet night (Michael, Dec 22) in %d games: evil held a Warden or Veteran bluff in %d, had %d nights it could fake, and faked %d (Warden %d, Veteran %d; %d the Demon's own bluff). The bluffer claimed the gift in %d, was hanged within two days in %d, and evil won %d. The good's mean suspicion of the bluffer went %s -> %s from the fake to the end, and their trust %s -> %s."
                   % (fq["games"], t.get("bluff_games", 0), t.get("chances", 0), t.get("faked", 0), t.get("for_warden", 0), t.get("for_veteran", 0), t.get("own_bluff", 0),
                      t.get("claimed", 0), t.get("hanged_2d", 0), t.get("evil_won", 0),
                      *["%.2f" % (t.get(k, 0) / 100.0 / t["faked"]) if t.get("faked") else "-" for k in ("susp_then", "susp_end", "trust_then", "trust_end")]))
    ba = d.get("bare_accuse", {})
    if ba.get("games"):
        t = ba["tally"]
        ee, ge = t.get("evil_evenings", 0), t.get("good_evenings", 0)
        er = t.get("evil_bare", 0) / ee if ee else None
        gr = t.get("good_bare", 0) / ge if ge else None
        ratio = ("%.2f×" % (er / gr)) if er is not None and gr else "–"
        out.append("- Bare accusations (\"something's off\", no reason) per living NPC-evening: evil %s, good %s, evil/good %s (target about 1.5×, #1106). Of all accusations: evil %s, good %s. Evil borrowed the town's reason: %d; held its tongue: %d."
                   % (("%.3f" % er) if er is not None else "–", ("%.3f" % gr) if gr is not None else "–", ratio,
                      frac(t.get("evil_bare", 0), t.get("evil_accusations", 0)), frac(t.get("good_bare", 0), t.get("good_accusations", 0)),
                      t.get("borrowed", 0), t.get("held", 0)))
    rv = d.get("revenant_frame", {})
    if rv.get("games"):
        t = rv["tally"]
        out.append("- The Revenant as evil's frame (#1107): dealt in %d game(s); evil switched to it in %s; hanged in %d, with its curse ready in %d; evil won %d of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19)."
                   % (t.get("dealt", 0), frac(t.get("frame_on", 0), t.get("dealt", 0)), t.get("hanged", 0), t.get("hanged_cursed", 0), t.get("evil_won", 0)))
    bp = d.get("block_pref", {})
    if bp.get("games"):
        t = bp["tally"]
        out.append("- The block preference costing a yes: %s of good votes (%d carried the preference); in %s."
                   % (frac(t.get("withheld", 0), t.get("votes", 0)), t.get("with_pref", 0), frac(bp.get("games_withheld", 0), bp["games"]) + " games"))


def vote_attribution_stats(games):
    tot = defaultdict(int)
    flips = defaultdict(int)
    pflips = defaultdict(int)
    for r in games:
        va = r["vote_attribution"]
        for f in ["votes", "yes", "close", "pivotal", "close_pivotal", "after_case", "after_case_yes"]:
            tot[f] += va.get(f, 0)
        for t, c in va.get("flips_alone", {}).items():
            flips[t] += c
        for t, c in va.get("pivotal_flips_alone", {}).items():
            pflips[t] += c
    return {"games": len(games), "totals": dict(tot), "flips_alone": dict(flips), "pivotal_flips_alone": dict(pflips)}


def vote_attribution_section(label, va, out):
    t = va["totals"]
    v = t.get("votes", 0)
    frac = lambda a, b: "%d (%s)" % (a, pct(a / b)) if b else "–"
    out.append("### %s (n=%d games, %d good votes)\n" % (label, va["games"], v))
    out.append("- Yes: %s. Close: %s. Pivotal: %s; close and pivotal: %s." % (frac(t.get("yes", 0), v), frac(t.get("close", 0), v),
               frac(t.get("pivotal", 0), v), frac(t.get("close_pivotal", 0), v)))
    out.append("- After a case about the nominee that day: %s votes, %s of them yes." % (t.get("after_case", 0), frac(t.get("after_case_yes", 0), t.get("after_case", 0))))
    if va["flips_alone"]:
        out.append("")
        out.append("| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |")
        out.append("|---|---|---|")
        for term, c in sorted(va["flips_alone"].items(), key=lambda x: -x[1]):
            out.append("| %s | %d | %d |" % (term, c, va["pivotal_flips_alone"].get(term, 0)))
    out.append("")


def belief_taps_stats(games):
    """Sum each game's `vote_gap` and `killer_traces` (tools/sweep_taps.gd) over a cell."""
    vg = defaultdict(float)
    side = {"on_evil": defaultdict(float), "on_good": defaultdict(float)}
    kt = defaultdict(int)
    for r in games:
        g = r.get("vote_gap", {})
        for f in ["n", "abs_gap_sum", "gap_sum", "split", "split_acting_higher"]:
            vg[f] += g.get(f, 0)
        for s in side:
            for f in ["n", "judge_sum", "acting_sum"]:
                side[s][f] += g.get(s, {}).get(f, 0)
        for f in ["searched", "seen", "unseen", "no_fit"]:
            kt[f] += r.get("killer_traces", {}).get(f, 0)
    return {"games": len(games), "vote_gap": dict(vg), "on_evil": dict(side["on_evil"]), "on_good": dict(side["on_good"]), "killer_traces": dict(kt)}


def belief_taps_section(label, bt, out):
    vg = bt["vote_gap"]
    n = int(vg.get("n", 0))
    frac = lambda a, b: "%d (%s)" % (a, pct(a / b)) if b else "–"
    out.append("### %s (n=%d games, %d good ballots read)\n" % (label, bt["games"], n))
    if n:
        out.append("- Acting value minus the judge's on the nominee: mean %+.3f, mean size %.3f. On opposite sides of even odds: %s, the acting value the higher in %d." % (
            vg["gap_sum"] / n, vg["abs_gap_sum"] / n, frac(int(vg["split"]), n), int(vg["split_acting_higher"])))
        for s, name in [("on_evil", "evil"), ("on_good", "good")]:
            d = bt[s]
            if d.get("n", 0):
                out.append("- On %s nominees (%d ballots): judge %.3f, acting %.3f." % (name, int(d["n"]), d["judge_sum"] / d["n"], d["acting_sum"] / d["n"]))
    kt = bt["killer_traces"]
    if kt.get("searched", 0):
        out.append("- Searched killer place-traces: %d. The killer's match visible to the town: %s; only through a haunt no card shows: %s; no match at all: %s." % (
            kt["searched"], frac(kt["seen"], kt["searched"]), frac(kt["unseen"], kt["searched"]), frac(kt["no_fit"], kt["searched"])))
    out.append("")
VALUE_KINDS = [("rapport", "Rapport (NPCs' trust in the player)"), ("credibility", "Credibility (the player's track record)"),
               ("npc_trust", "NPCs' trust in each other")]
DOMINANT = 0.40   # a source with this share of a value's movement or more is flagged
NEGLIGIBLE = 0.01  # under this share, flagged as near zero


def value_source_stats(games):
    """Sum each game's `value_sources` (sim/value_tally.gd) over a cell: kind -> source -> totals."""
    out = {}
    for kind, _ in VALUE_KINDS:
        srcs = defaultdict(lambda: [0, 0.0, 0.0])
        for r in games:
            for src, row in r.get("value_sources", {}).get(kind, {}).items():
                t = srcs[src]
                t[0] += row[0]
                t[1] += row[1]
                t[2] += row[2]
        out[kind] = {k: list(v) for k, v in srcs.items()}
    return {"games": len(games), "kinds": out}


def value_source_section(label, vs, out):
    n = vs["games"]
    out.append("### %s (n=%d games)\n" % (label, n))
    for kind, title in VALUE_KINDS:
        rows = vs["kinds"].get(kind, {})
        moved = sum(v[2] for v in rows.values())
        net = sum(v[1] for v in rows.values())
        if not rows or not n:
            out.append("**%s:** no changes recorded.\n" % title)
            continue
        out.append("**%s:** per game, net %+.3f, total movement %.3f.\n" % (title, net / n, moved / n))
        out.append("| Source | Share of movement | Times per game | Mean change per event | Net change per game | |")
        out.append("|---|---|---|---|---|---|")
        for src, (k, s, a) in sorted(rows.items(), key=lambda x: -x[1][2]):
            share = a / moved if moved else 0.0
            flag = "dominant" if share >= DOMINANT else ("near zero" if share < NEGLIGIBLE else "")
            out.append("| %s | %s | %.2f | %+.4f | %+.4f | %s |" % (src, pct(share), k / n, s / k if k else 0.0, s / n, flag))
        out.append("")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("jsonl")
    ap.add_argument("--md", default="sweep_report.md")
    ap.add_argument("--json", default="sweep_summary.json")
    ap.add_argument("--errors", default="")
    ap.add_argument("--title", default="Balance sweep report")
    a = ap.parse_args()
    runs = load_runs(a.jsonl)
    recs = one_per_seed(runs)
    failed = [r for r in recs if r.get("failed")]
    # Stuck games (the bot hit the command guard) have no real winner: autoplay records
    # them as evil, so they are left out of every rate and listed under Health instead.
    stuck = [r for r in recs if not r.get("failed") and r.get("stuck")]
    games = [r for r in recs if not r.get("failed") and not r.get("stuck")]
    errors = []
    if a.errors:
        try:
            with open(a.errors, encoding="utf-8") as fh:
                errors = [json.loads(l) for l in fh if l.strip()]
        except (OSError, ValueError):
            errors = []
    by_cell = defaultdict(list)
    for r in games:
        by_cell[cell_key(r)].append(r)
    cells = sorted(by_cell)
    shas = sorted({r.get("sha", "") for r in recs})
    out = ["# %s" % a.title, ""]
    out.append("Records: %d games, %d failed, %d stuck (left out of the rates). Commit(s): %s." % (len(games), len(failed), len(stuck), ", ".join("`%s`" % s[:10] for s in shas if s) or "unknown"))
    out.append("")
    summary = {"cells": {}, "games": len(games), "failed": len(failed), "shas": shas}

    # ---------------- per cell
    out.append("## Win rate by cell\n")
    out.append("| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |")
    out.append("|---|---|---|---|---|---|---|---|---|")
    for k in cells:
        g = by_cell[k]
        n = len(g)
        w = sum(1 for r in g if good_win(r))
        p, lo, hi = wilson(w, n)
        firsts = [r["first_evil_exec_day"] for r in g if r.get("first_evil_exec_day", -1) >= 0]
        day1 = sum(1 for r in g if r.get("first_evil_exec_day", -1) == 1)
        walk_hang = mean(r.get("good_gift_walkers_executed", 0) + r.get("good_secret_walkers_executed", 0) for r in g)
        out.append("| %s | %d | %s (%s–%s) | %.2f | %.2f | %.2f | %s | %s | %.2f |" % (
            cell_label(k), n, pct(p), pct(lo), pct(hi), mean(r["days"] for r in g),
            mean(r.get("exec_good", 0) for r in g), mean(r.get("exec_evil", 0) for r in g),
            ("%.2f" % mean(firsts)) if firsts else "–", pct(day1 / n) if n else "–", walk_hang))
        summary["cells"][cell_label(k)] = {"n": n, "good_wins": w, "win_rate": p, "ci": [lo, hi]}
    out.append("")

    # Vote shape (belief-model guardrail). Records from before tools/vote_shape.gd lack the
    # fields; such cells are skipped.
    shaped = [k for k in cells if any("votes" in r for r in by_cell[k])]
    if shaped:
        out.append("### Vote shape\n")
        out.append("Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.\n")
        out.append("| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |")
        out.append("|---|---|---|---|---|---|---|---|")
        for k in shaped:
            g = [r for r in by_cell[k] if "votes" in r]
            tot = lambda f: sum(r.get(f, 0) for r in g)
            votes, en, eng = tot("votes"), tot("evil_nominations"), tot("evil_nominations_good_target")
            frac = lambda a, b: pct(a / b) if b else "–"
            out.append("| %s | %.2f | %s | %s | %.2f | %s | %s | %s |" % (
                cell_label(k), votes / len(g), frac(tot("votes_unanimous"), votes), frac(tot("votes_only_nominator"), votes),
                en / len(g), frac(tot("evil_nominations_carried"), en), frac(tot("evil_nominations_good_target_carried"), eng),
                frac(tot("evil_nominations_good_target_executed"), eng)))
            summary["cells"][cell_label(k)]["vote_shape"] = {f: tot(f) for f in ["votes", "votes_unanimous", "votes_only_nominator", "evil_nominations",
                "evil_nominations_carried", "evil_nominations_executed", "evil_nominations_good_target", "evil_nominations_good_target_carried", "evil_nominations_good_target_executed"]}
        out.append("")

    out.append("### End reasons and solvability\n")
    for k in cells:
        g = by_cell[k]
        n = len(g)
        reasons = defaultdict(int)
        for r in g:
            reasons[r.get("reason", "")] += 1
        on_board = [r for r in g if r.get("demon_evidence_on_board")]
        reach = [r for r in g if r.get("demon_evidence_reachable")]
        neither = [r for r in g if not r.get("demon_evidence_on_board") and not r.get("demon_evidence_reachable")]
        out.append("**%s** (n=%d)\n" % (cell_label(k), n))
        for reason, c in sorted(reasons.items(), key=lambda x: -x[1]):
            out.append("- %s: %d (%s)" % (reason or "(none)", c, pct(c / n)))
        def wr(sub):
            return "%s of %d" % (pct(sum(1 for r in sub if good_win(r)) / len(sub)), len(sub)) if sub else "–"
        out.append("- Demon evidence on the board: %s of games; good win rate %s" % (pct(len(on_board) / n), wr(on_board)))
        out.append("- Demon evidence reachable: %s of games; good win rate %s" % (pct(len(reach) / n), wr(reach)))
        out.append("- Neither: %s of games; good win rate %s" % (pct(len(neither) / n), wr(neither)))
        out.append("- Deal fallback (guarantees or night-walker band not met): %d games" % sum(1 for r in g if r.get("deal_fallback")))
        out.append("")

    # ---------------- role effects
    out.append("## Role effects\n")
    out.append("Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; "
               "**\\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games "
               "(or missing from fewer than 30) are left out. These are associations, not causes: roles "
               "travel with the deal rules.\n")
    summary["effects"] = {}
    for k in cells:
        g = by_cell[k]
        out.append("### %s\n" % cell_label(k))
        town = effect_rows(g, lambda r: set(r.get("town_roles", [])))
        mins = effect_rows(g, lambda r: set(r.get("minion_roles", [])))
        demons = effect_rows(g, lambda r: set(r.get("demon_roles", [])))
        secrets = effect_rows(g, lambda r: {r.get("secret") or "(none)"})
        effect_table(town, "Town gifts", out)
        effect_table(mins, "Minions", out)
        if len({d for r in g for d in r.get("demon_roles", [])}) > 1:
            effect_table(demons, "Demons", out)
        else:
            out.append("_One demon type in every game: no demon comparison._\n")
        effect_table(secrets, "Secrets", out)
        walk_rows = effect_rows(g, lambda r: {"%d night-walkers" % tagged_walkers(r)})
        effect_table(walk_rows, "Night-walkers dealt (including the Demon)", out)
        summary["effects"][cell_label(k)] = {"town": town, "minions": mins, "secrets": secrets, "walkers": walk_rows}

        # town role detail
        ts = town_role_stats(g)
        out.append("**Town gifts in play: fate**\n")
        out.append("| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |")
        out.append("|---|---|---|---|---|---|")
        for role, s in sorted(ts.items(), key=lambda x: -x[1]["n"]):
            if s["n"] < 20:
                continue
            out.append("| %s | %d | %s | %s | %s | %s |" % (
                role, s["n"], ("%.1f" % mean(s["death_days"])) if s["death_days"] else "–",
                pct(s["early_kill"] / s["n"]), pct(s["exec_good"] / s["n"]), pct(s["claimed"] / s["n"])))
        out.append("")
        bs = bluff_stats(g)
        if bs:
            out.append("**Evil bluffs claimed**\n")
            out.append("| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |")
            out.append("|---|---|---|---|---|")
            for role, s in sorted(bs.items(), key=lambda x: -x[1]["picked"]):
                if s["picked"] < 10:
                    continue
                out.append("| %s | %d | %d | %s | %s |" % (role, s["picked"], s["demon"], pct(s["contested"] / s["picked"]),
                                                         pct(s["executed"] / s["picked"])))
            out.append("")

        # pairs
        pairs = defaultdict(lambda: [0, 0])
        for r in g:
            roles = sorted(dealt_roles(r))
            for i in range(len(roles)):
                for j in range(i + 1, len(roles)):
                    pairs[(roles[i], roles[j])][0] += 1
                    pairs[(roles[i], roles[j])][1] += 1 if good_win(r) else 0
        total_w = sum(1 for r in g if good_win(r))
        prow = []
        for (x, y), (n1, k1) in pairs.items():
            n2 = len(g) - n1
            if n1 < 200 or n2 < 200:
                continue
            d, lo, hi = diff_ci(k1, n1, total_w - k1, n2)
            if abs(d) >= 0.10:
                prow.append((x, y, n1, k1 / n1, n2, (total_w - k1) / n2, d, lo, hi))
        out.append("**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)\n")
        if prow:
            out.append("| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |")
            out.append("|---|---|---|---|---|---|")
            for x, y, n1, w1, n2, w2, d, lo, hi in sorted(prow, key=lambda t: -abs(t[6])):
                out.append("| %s + %s | %d | %s | %d | %s | %s (%s to %s) |" % (x, y, n1, pct(w1), n2, pct(w2), pts(d), pts(lo), pts(hi)))
        else:
            out.append("_None._")
        out.append("")

    # ---------------- counters
    out.append("## Counters: evil's bluffs and Minions against the good roles dealt\n")
    out.append("Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the "
               "average of its games. Pairs need %d deals on each side. Listed: under a %d%% chance of a gap this big if the pair did nothing, and for a "
               "bluff, as clearly apart from what the role does to evil's other bluffs. "
               "**\\***: it holds up against the number of pairs compared (about 1 marked pair in %d would be chance). An unmarked pair is a lead to check, "
               "not a finding. Every pair is in the summary JSON.\n" % (COUNTER_MIN, round(100 * COUNTER_LIST_P), round(1 / COUNTER_FDR)))
    summary["counters"] = {}
    pooled = defaultdict(list)
    for r in runs:
        if not r.get("failed") and not r.get("stuck"):
            pooled[counter_group(r)].append(r)
    for k in sorted(pooled):
        summary["counters"][cell_label(k)] = counters_section(cell_label(k), pooled[k], out)

    # ---------------- paired passive vs bot
    out.append("## Does the player matter? Paired seeds\n")
    out.append("Same seed and size means the same script and deal, so each bot game has a passive twin.\n")
    out.append("| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |")
    out.append("|---|---|---|---|---|---|---|")
    for npcs in sorted({k[0] for k in cells}):
        for k in cells:
            if k[0] != npcs or k[1].startswith("passive"):
                continue
            # A forced cell's twin is the passive cell with the same forced demon type and
            # Storyteller mode.
            forced = cell_suffix(k[1])
            passive = {r["seed"]: r for r in by_cell.get((npcs, "passive" + forced, 1.0), [])}
            flips = [0, 0, 0, 0]
            for r in by_cell[k]:
                p = passive.get(r["seed"])
                if p is None:
                    continue
                b, q = good_win(r), good_win(p)
                flips[0 if b and not q else 1 if q and not b else 2 if b and q else 3] += 1
            n = sum(flips)
            if n:
                out.append("| %d | %s | %d | %d (%s) | %d (%s) | %d | %d |" % (npcs, cell_label(k), n, flips[0], pct(flips[0] / n),
                                                                            flips[1], pct(flips[1] / n), flips[2], flips[3]))
    out.append("")

    good_lies_section([k for k in cells if k[1].endswith("_lies")], by_cell, out, summary)

    # ---------------- the watch list
    summary["watch"] = {}
    watched_cells = [k for k in cells if any("watch" in r for r in by_cell[k])]
    if watched_cells:
        out.append("## Watch list (Michael, Dec 13)\n")
        out.append("The items under \"Watch in the next sweeps\" in docs/balance_sweep.md, with the reference figure where there is one. "
                   "Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.\n")
        for k in watched_cells:
            wt = watch_stats([r for r in by_cell[k] if "watch" in r])
            summary["watch"][cell_label(k)] = wt
            watch_section(cell_label(k), wt, out)
    attributed = [k for k in cells if any("vote_attribution" in r for r in by_cell[k])]
    if attributed:
        out.append("## How good votes were decided\n")
        out.append("Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). "
                   "Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "
                   "\"Decided by\" counts the votes a single term flips on its own when removed (a vote can count under several). "
                   "After a case: the voter heard a case about that nominee the same day.\n")
        summary["vote_attribution"] = {}
        for k in attributed:
            va = vote_attribution_stats([r for r in by_cell[k] if "vote_attribution" in r])
            summary["vote_attribution"][cell_label(k)] = va
            vote_attribution_section(cell_label(k), va, out)
    tapped = [k for k in cells if any("vote_gap" in r for r in by_cell[k])]
    if tapped:
        out.append("## The belief model at the vote, and the killer's traces\n")
        out.append("For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it "
                   "(after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). "
                   "Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it "
                   "(their work, or a haunt the player had learned by the end; a passing walker's trace is left out).\n")
        summary["belief_taps"] = {}
        for k in tapped:
            bt = belief_taps_stats([r for r in by_cell[k] if "vote_gap" in r])
            summary["belief_taps"][cell_label(k)] = bt
            belief_taps_section(cell_label(k), bt, out)
    sourced = [k for k in cells if any("value_sources" in r for r in by_cell[k])]
    if sourced:
        out.append("## Where rapport, credibility and NPC trust come from\n")
        out.append("Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's "
                   "absolute change over the value's total; a source at %d%% or more is flagged dominant, under %d%% near zero. "
                   "Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility "
                   "rows show the town's own drift, not \"no effect\". Credibility moves only at dawn, toward the track record's "
                   "target; \"track record: <kind>\" is each kind of claim's exact share of that move, beside the pull toward the "
                   "middle, the declaration offset and the clamp.\n" % (int(DOMINANT * 100), int(NEGLIGIBLE * 100)))
        summary["value_sources"] = {}
        for k in sourced:
            vs = value_source_stats([r for r in by_cell[k] if "value_sources" in r])
            summary["value_sources"][cell_label(k)] = vs
            value_source_section(cell_label(k), vs, out)
    # ---------------- the Marked watch
    mw = marked_watch(games)
    summary["marked_watch"] = mw
    if mw["marked_games"]:
        out.append("## Marked watch\n")
        out.append("- Games with Marked dealt: %d; with an evil Marked claim: %d." % (mw["marked_games"], mw["with_evil_claim"]))
        out.append("- (a) The real holder was never hanged: %d of %d games with an evil Marked claim; %d of %d Marked games in all." % (mw["holder_never_hanged"], mw["with_evil_claim"], mw["holder_never_hanged_all"], mw["marked_games"]))
        out.append("- (b) After the holder's hanging, the evil claimer:\n")
        out.append("| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |")
        out.append("|---|---|---|---|---|---|")
        for kind in ["demon", "minion"]:
            rs = mw["after_holder"][kind]
            ds = [r["delta"] for r in rs if r["delta"] is not None]
            out.append("| %s | %d | %s | %d | %d | %d |" % (kind.capitalize(), len(rs), ("%+.3f" % mean(ds)) if ds else "—",
                sum(1 for r in rs if r["hanged"]), sum(1 for r in rs if r["survived"]), sum(1 for r in rs if r["won"])))
        out.append("")

    # ---------------- evidence impact
    ev = evidence_impact(games)
    summary["evidence_impact"] = ev
    if ev["games"] > 0 and (ev["kinds"] or ev["combos"] or ev["cases"]):
        out.append("## Evidence impact\n")
        out.append("After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (%d games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.\n" % ev["games"])
        min_combo = 1 if ev["games"] < 30 else 10
        _evidence_table("Single-evidence kinds (card-days: counted at every meeting while held)", ev["kinds"], out, min_n=1, limit=30)
        _evidence_table("Single-evidence kinds (once per card, listener and target)", ev["kinds_once"], out, min_n=1, limit=30)
        _teller_table(ev["by_teller_once"], out)
        _evidence_table("Top joint combinations (`item:` and `core:`)", ev["combos"], out, min_n=min_combo, limit=25)
        _evidence_table("Top presented cases", ev["cases"], out, min_n=min_combo, limit=25)

    # ---------------- health
    out.append("## Health\n")
    out.append("- Stuck games (guard exhausted): %d%s" % (len(stuck), (" — seeds " + ", ".join("%d (%d NPCs, %s)" % (r["seed"], r["npcs"], r["mode"]) for r in stuck[:30])) if stuck else ""))
    # Seeds a cell should have (every cell shares the same seed range) but has no record of.
    all_seeds = sorted({r["seed"] for r in recs if "seed" in r})
    gaps = {}
    if all_seeds:
        expected = set(range(all_seeds[0], all_seeds[-1] + 1))
        for k in cells:
            have = {r["seed"] for r in recs if cell_key(r) == k}
            lost = sorted(expected - have)
            if lost:
                gaps[cell_label(k)] = lost
    out.append("- Seeds with no record: %s" % ("; ".join("%s: %d (first %s)" % (c, len(v), ", ".join(str(x) for x in v[:10])) for c, v in gaps.items()) if gaps else "none"))
    out.append("- Failed games (crash or timeout): %d%s" % (len(failed), (" — seeds " + ", ".join("%d (%s)" % (r["seed"], r.get("failed")) for r in failed[:30])) if failed else ""))
    err_seeds = defaultdict(int)
    for e in errors:
        if e.get("kind") == "engine_errors":
            err_seeds[(e.get("cell"), e.get("seed"))] += e.get("count", 0)
    out.append("- Games with engine errors: %d" % len(err_seeds))
    if err_seeds:
        sample = defaultdict(int)
        for e in errors:
            for line in e.get("lines", [])[:3]:
                sample[line[:160]] += 1
        out.append("  - Most common lines:")
        for line, c in sorted(sample.items(), key=lambda x: -x[1])[:8]:
            out.append("    - %d× `%s`" % (c, line.replace("`", "'")))
    # Records from before Nov 20 carry the old key, legacy_fallbacks.
    out.append("- Unprepared refreshes: %d games with any" % sum(1 for r in games if r.get("unprepared_refreshes", r.get("legacy_fallbacks", 0))))
    out.append("")
    out.append("| Cell | Median wall (s) | p90 | Max |")
    out.append("|---|---|---|---|")
    for k in cells:
        walls = sorted(r.get("wall_s", 0.0) for r in by_cell[k])
        if walls:
            out.append("| %s | %.1f | %.1f | %.1f |" % (cell_label(k), statistics.median(walls), walls[int(0.9 * (len(walls) - 1))], walls[-1]))
    out.append("")
    slow = sorted(games, key=lambda r: -r.get("wall_s", 0.0))[:20]
    out.append("Slowest seeds: " + ", ".join("%d (%d NPCs %s, %.0f s)" % (r["seed"], r["npcs"], r["mode"], r.get("wall_s", 0.0)) for r in slow))
    out.append("")
    summary["health"] = {"stuck": [r["seed"] for r in stuck], "failed": [r["seed"] for r in failed], "missing": gaps,
                         "error_games": len(err_seeds)}

    with open(a.md, "w", encoding="utf-8") as fh:
        fh.write("\n".join(out) + "\n")
    with open(a.json, "w", encoding="utf-8") as fh:
        json.dump(summary, fh, indent=1)
    print("wrote %s and %s (%d games)" % (a.md, a.json, len(games)))


if __name__ == "__main__":
    main()
