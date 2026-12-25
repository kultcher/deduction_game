"""Run with python tools/test_judge_inspector.py from the project root."""
import unittest

import judge_inspector as ji


def event(seq, kind, **data):
    return dict(seq=seq, type=kind, day=2, phase="Evening", data=data)


class InspectorTests(unittest.TestCase):
    def setUp(self):
        self.events = [
            event(1, "workshop_canvas_filed", card=81, case={"conclusion": {"target": "bart"}}),
            dict(event(2, "argument_stance"), actor="greta", target="bart"),
            event(3, "player_command", cmd="present #81"),
            event(4, "vote_tally", nominee="greta", no=["bart"]),
            event(5, "player_command", cmd="vote no"),
            event(6, "vote_tally", nominee="bart", no=["greta"], player_yes=True),
            event(7, "player_command", cmd="vote yes"),
            event(8, "player_command", cmd="wait")]

    def test_intervening_ballot(self):
        index, target, _ = ji.select(self.events, 81, "greta")
        end, ballot = ji.window(self.events, index, target, "greta")
        self.assertEqual((7, "no", True), (end, ballot["cast"], ballot["player_yes"]))

    def test_listener_and_sequence(self):
        for listener, seq in [("nisha", None), ("greta", 5)]:
            with self.assertRaises(ValueError):
                ji.select(self.events, 81, listener, seq)

    def test_repeat_and_day_boundary(self):
        self.events[5]["day"] = 3
        self.assertEqual((5, None), ji.window(self.events, 2, "bart", "greta"))
        self.events.extend([dict(event(9, "argument_stance"), actor="greta", target="bart"),
                            event(10, "player_command", cmd="case 81")])
        self.assertEqual(9, ji.select(self.events, 81, "greta", 10)[0])

    def test_warnings_independent_of_matching_suspicion(self):
        r = dict(digest={"checked": 3}, output_divergence=-1,
                 stance=dict(belief_before=.2, belief_after=.3),
                 rows=[{"effect": {"after": x}} for x in (.2, .3)])
        self.assertEqual([], ji.checks(r))
        r["digest"]["first"] = dict(seq=5, what="present")
        r["output_divergence"] = 8
        self.assertEqual(2, len(ji.checks(r)))
        r["rows"][0]["effect"]["after"] = .1
        self.assertEqual(3, len(ji.checks(r)))

    def test_escape_log_content_and_absent_vote(self):
        self.assertNotIn("<script>", ji.table(["A"], [["<script>"]]))
        self.assertEqual("—", ji.verdict({}))


    def test_stale_pressure_and_vote_cause(self):
        base = dict(seq=3, command="present 81", player_trust=.5, credibility=.5,
                    pressure=.0918, fresh_pressure=.0918, trust={"bart": .49},
                    items=[dict(cards=[{"id": "a"}], attention=.85)])
        after = dict(base, seq=5, selected=["a"], fresh_pressure=.0603, trust={"bart": .52})
        r = dict(listener="greta", rows=[base, after, dict(after, seq=6)])
        ji.audit(r, self.events)
        self.assertEqual(2, len(r["flags"]))
        self.assertIn("learned date", r["flags"][0])
        self.assertIn("recalculated", r["flags"][1])
        self.assertIn("spare", r["changes"][0]["reasons"][0])

    def test_change_without_cause(self):
        base = dict(seq=3, command="wait", player_trust=.5, credibility=.5,
                    pressure=.0918, fresh_pressure=.0900, trust={})
        r = dict(listener="greta", rows=[base, dict(base, seq=4, credibility=.6)])
        ji.audit(r, self.events)
        self.assertFalse(r["flags"])
        self.assertEqual("player credibility", r["changes"][0]["name"])
        self.assertEqual([], r["changes"][0]["reasons"])

    def test_world_conflict_and_escaping(self):
        evidence = dict(cards=[], sources=[], crossings=[], variants=[
            dict(labels=["All cited"], impossible=True),
            dict(labels=["Only <1>"], impossible=False, prob=.32)])
        report = ji.evidence_html(dict(target="bart", evidence=evidence))
        self.assertIn("Conflict", report)
        self.assertIn("No weighted world", report)
        self.assertIn("&lt;1&gt;", report)

    def test_vote_comparison_uses_pre_ballot_state(self):
        row = dict(seq=3, votes={"yes": {"margin": .1234}})
        r = dict(listener="greta", flags=[], ballot={"seq": 6, "vote": {}, "cast": "no"},
                 rows=[row, row, dict(row, seq=7, votes={"yes": {"margin": .9999}})])
        markup = ji.compare([r])
        self.assertIn("+0.1234", markup)
        self.assertNotIn("+0.9999", markup)
        self.assertIn('href="#person-0"', markup)


class SensitivityTests(unittest.TestCase):
    source = "class Meeting:\n\tconst VOTE_BASE_NEED = 0.45\n\tconst VIBES_SWAY = 0.04\n"

    def test_variants_use_fresh_source(self):
        from unittest.mock import patch
        seen = []

        def replay(folder):
            seen.append((folder / "sim/tuning.gd").read_text(encoding="utf-8"))
            return dict(path=[], listeners={}, output_divergence=-1)

        import tempfile
        from pathlib import Path
        with tempfile.TemporaryDirectory() as folder, patch.object(ji.sensitivity, "sandbox") as sandbox:
            root = Path(folder)
            (root / "sim").mkdir()
            (root / "sim/tuning.gd").write_text(self.source, encoding="utf-8")
            sandbox.side_effect = lambda src, dst: ji.shutil.copytree(src / "sim", dst / "sim")
            result = ji.sensitivity.run(root, ["VOTE_BASE_NEED=0.47", "VIBES_SWAY=0.02"],
                                        replay)
        self.assertEqual(len(result["sensitivity"]), 2)
        self.assertEqual(seen[1], seen[0].replace("VOTE_BASE_NEED = 0.45", "VOTE_BASE_NEED = 0.47"))
        self.assertEqual(seen[2], seen[0].replace("VIBES_SWAY = 0.04", "VIBES_SWAY = 0.02"))

    def test_invalid_inputs(self):
        for spec in ["VIBES_SWAY=nan", "VIBES_SWAY=inf", "VIBES_SWAY=-1", "BAD=2", "VIBES_SWAY=0.04",
                     "VIBES_SWAY=0.3+0.4", "VIBES_SWAY=0.2\npass"]:
            with self.subTest(spec=spec), self.assertRaises(ValueError):
                ji.sensitivity.variant(self.source, spec)

    def test_path_and_card_drift(self):
        def sample(path, card):
            return dict(path=[[1, path]], listeners={"greta": {"rows": [{}, {"selected": [card]}]}})
        with self.assertRaisesRegex(ValueError, "path"):
            ji.sensitivity.compare(sample("a", "x"), sample("b", "x"))
        with self.assertRaisesRegex(ValueError, "evidence"):
            ji.sensitivity.compare(sample("a", "x"), sample("a", "y"))

    def test_deltas_and_flip_at_zero(self):
        def sample(margin):
            row = dict(seq=4, command="present 81", selected=["x"], pressure=.02,
                       dry={"margin": margin})
            return dict(path=[], listeners={"greta": {"rows": [row, row]}})
        result = ji.sensitivity.compare(sample(0), sample(-.02))
        self.assertAlmostEqual(result["greta"]["rows"][1]["delta"]["margin"], -.02)
        trial = dict(name="VOTE_BASE_NEED", baseline=.45, value=.47, listeners=result)
        markup = ji.sensitivity_html([trial], [dict(listener="greta", ballot=None)])
        self.assertIn("flip", markup)
        self.assertIn("Comparison suppressed", ji.sensitivity_html(
            [dict(trial, error="Comparison suppressed")], []))


if __name__ == "__main__":
    unittest.main()
