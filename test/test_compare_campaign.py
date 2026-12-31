import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from bin.compare_campaign import baseline, compare, sample


def result(won, *left, pace="standard", supply=92):
    return dict(won=won, left=list(left), pace=pace, supply=supply)


def run(*results):
    return {"levels": ["001"], "players": {str(i): {"001": r} for i, r in enumerate(results)}}


class CampaignComparisonTest(unittest.TestCase):
    def test_does_not_hide_offsetting_changes(self):
        a = run(result(True), result(True), result(False), result(False))
        b = run(result(True), result(False, "scroll", "salt"), result(True, pace="master"),
                result(False, "scroll"))
        self.assertEqual(list(compare(a, b)), [["001", 4, 1, 1, 1, 1, 0, 1, 0, "scroll=1 salt=1", "", "scroll=1"]])

    def test_distinguishes_persistent_goals_from_new_blockers(self):
        a = run(result(False, "lead", "salt"), result(False, "scroll"))
        b = run(result(False, "lead", "scroll"), result(False, "scroll"))
        row, = compare(a, b)
        self.assertEqual(row[9:], ["", "lead=1 scroll=1", "scroll=1"])

    def test_rejects_mismatched_seeds(self):
        with self.assertRaises(ValueError):
            list(compare(run(result(True)), run(result(True), result(False))))
        with self.assertRaises(ValueError):
            list(compare(run(result(True)), run(result(True, supply=28))))

    def test_stalls_and_unreached_boards_are_not_losses(self):
        a = run({"error": "stalled"})
        a["levels"].append("002")
        rows = list(compare(a, run(result(False))))
        self.assertEqual([row[0] for row in rows], ["001", "002"])
        for row in rows:
            self.assertEqual(row[1:9], [0, 0, 0, 0, 0, 0, 0, 1])

    @patch("bin.compare_campaign.subprocess.check_output")
    def test_each_checkout_uses_its_own_calibration_default(self, command):
        command.side_effect = ["{}", "revision"]
        checkout = Path("candidate")
        self.assertEqual(sample(checkout, 8, "dart"), {"revision": "revision"})
        self.assertEqual(command.call_args_list[0].args[0], ["dart", "test/campaign_sample.dart", "8"])
        self.assertEqual(command.call_args_list[0].kwargs["cwd"], checkout)

    @patch("bin.compare_campaign.sample")
    def test_reuses_baseline_without_replacing_it(self, sample):
        sample.return_value = run(result(True))
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            saved = root / "sample.json"
            baseline(root, 16, "dart", saved)
            self.assertEqual(baseline(saved, 16, "dart", None), sample.return_value)
            sample.assert_called_once_with(root, 16, "dart")
            with self.assertRaises(FileExistsError):
                baseline(root, 16, "dart", saved)
