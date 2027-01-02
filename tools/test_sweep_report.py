"""The sweep report's counter tables (docs/balance_sweep.md) on made-up records: a planted counter is found, a role that is
simply strong isn't taken for one, and a deal played several times counts once.

    python3 tools/test_sweep_report.py
"""
import argparse
import json
from pathlib import Path
import random
import sys
import tempfile
import unittest

import sweep_report as sr
import sweep_shard

GIFTS = ["seer", "dowser", "clerk", "medium", "warden", "augur"]


def game(seed, rng, hang, win, mode="bot", sha="a"):
    """A deal from `seed` (the same for every build), played with `rng`. hang(town, bluff) and win(town, minion) are chances."""
    deal = random.Random(seed)
    town = deal.sample(GIFTS, 3)
    minion = deal.choice(["poisoner", "scion"])
    bluff = deal.choice(["lamplighter", "sexton"])
    people = [{"role": r, "evil_at_start": False, "claimed_role": r, "claim_public": True, "death_cause": "executed"} for r in town]
    people.append({"role": minion, "evil_at_start": True, "claimed_role": bluff, "claim_public": True,
                   "death_cause": "executed" if rng.random() < hang(town, bluff) else ""})
    return {"npcs": 10, "mode": mode, "insight": 1.0, "seed": seed, "sha": sha, "town_roles": town, "minion_roles": [minion],
            "people": people, "winner": "good" if rng.random() < win(town, minion) else "evil"}


class CounterTests(unittest.TestCase):
    def games(self, hang=lambda t, b: 0.5, win=lambda t, m: 0.5, n=800, **kw):
        rng = random.Random(7)
        return [game(s, rng, hang, win, **kw) for s in range(n)]

    def test_planted_bluff_counter(self):
        rows = sr.bluff_counters(self.games(hang=lambda t, b: 0.9 if b == "lamplighter" and "seer" in t else 0.5))["hanged"]
        top = rows[0]
        self.assertEqual((top["bluff"], top["role"], top["stands_out"]), ("lamplighter", "seer", True))
        self.assertAlmostEqual(top["with_rate"], 0.9, delta=0.08)
        self.assertAlmostEqual(top["usual"], 0.0, delta=0.12)

    def test_strong_role_is_no_counter(self):
        games = self.games(hang=lambda t, b: 0.9 if "seer" in t else 0.4, win=lambda t, m: (0.8 if "seer" in t else 0.5) - (0.3 if m == "scion" else 0.0))
        hanged = [x for x in sr.bluff_counters(games)["hanged"] if x["role"] == "seer"]
        self.assertTrue(hanged and all(x["p"] < 0.001 and not x["listed"] and not x["stands_out"] for x in hanged))
        pair = [x for x in sr.minion_counters(games) if (x["minion"], x["role"]) == ("scion", "seer")][0]
        self.assertFalse(pair["listed"])
        self.assertAlmostEqual(pair["win"], pair["expected"], delta=0.12)

    def test_planted_minion_counter(self):
        rows = sr.minion_counters(self.games(win=lambda t, m: 0.1 if m == "scion" and "seer" in t else 0.6, n=1200))
        # With two Minions, one dealt every time, each pair is the other's mirror.
        top = [x for x in rows if x["role"] == "seer"]
        self.assertTrue(all(x["stands_out"] for x in top))
        self.assertLess([x for x in top if x["minion"] == "scion"][0]["diff"], -0.3)

    def test_a_deal_counts_once(self):
        once = self.games(n=300)
        again = [dict(g, sha=s, mode=m) for g in once for s, m in [("a", "bot"), ("b", "bot"), ("b", "bot_st_evil")]]
        self.assertEqual({sr.counter_group(g) for g in again}, {(10, "bot", 1.0)})
        for a, b in [(sr.bluff_counters(once)["hanged"], sr.bluff_counters(again)["hanged"]), (sr.minion_counters(once), sr.minion_counters(again))]:
            self.assertEqual(json.dumps(a), json.dumps(b))
        self.assertNotEqual(sr.counter_group(dict(once[0], mode="passive_st_good_sinners")), sr.counter_group(dict(once[0], mode="passive")))

    def test_too_few(self):
        few = self.games(n=20)
        self.assertEqual((sr.bluff_counters(few), sr.minion_counters(few)), ({"hanged": [], "won": []}, []))
        self.assertEqual(sr.minion_counters([]), [])

    def test_private_and_true_claims_dont_count(self):
        g = self.games(n=1)[0]
        self.assertEqual(len(sr.public_bluffs(g)), 1)
        g["people"][-1]["claim_public"] = False
        self.assertEqual(sr.public_bluffs(g), [])

    def test_builds_kept_apart_on_load(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "m.jsonl"
            g = self.games(n=1)[0]
            path.write_text("\n".join(json.dumps(x) for x in [g, dict(g, sha="b"), dict(g, sha="b")]))
            self.assertEqual((len(sr.load_runs(path)), len(sr.load(path))), (2, 1))

    def test_good_lies_cells(self):
        # The runner names a cell as autoplay does, and the report reads the name back.
        a = argparse.Namespace(mode="bot", npcs=10, insight=1.0, script="default", good_lies=True, storyteller="evil")
        self.assertEqual(sweep_shard.record_mode(a), "bot_st_evil_sinners_lies")
        self.assertEqual(sweep_shard.cell_name(a), "10_bot_1_st_evil_sinners_lies")
        self.assertEqual(sr.cell_label((10, sweep_shard.record_mode(a), 1.0)), "10 NPCs, bot insight 1.0, Storyteller evil, The Usual Sinners, good lies on")
        self.assertEqual((sr.cell_suffix("bot_sinners_lies"), sr.cell_suffix("bot_lies")), ("_sinners_lies", "_lies"))
        off = [dict(g, winner=w) for g, w in zip(self.games(n=3), ["good", "good", "evil"])]
        lied = {"claims": {"martyr": {"good": 1, "evil": 2, "true": 0}}, "liars": 1, "made_up_told": 0, "took_back": 1, "hanged": 0, "killed_at_night": 1}
        on = [dict(g, mode="bot_lies", winner=w, good_lies=lied) for g, w in zip(off, ["good", "evil", "good"])]
        summary, out = {}, []
        sr.good_lies_section([(10, "bot_lies", 1.0)], {(10, "bot", 1.0): off, (10, "bot_lies", 1.0): on}, out, summary)
        row = summary["good_lies"]["10 NPCs, bot insight 1.0, good lies on"]
        self.assertEqual([row[k] for k in ["pairs", "off", "on", "only_off", "only_on", "liars", "took_back"]], [3, 2, 2, 1, 1, 3, 3])
        self.assertEqual(row["claims"], {"martyr": {"good": 3, "evil": 6, "true": 0}})


if __name__ == "__main__":
    unittest.main()
