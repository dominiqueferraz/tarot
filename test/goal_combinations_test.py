import json
from pathlib import Path
import unittest

from bin.goal_combinations import candidates, review
from bin.mechanic_rotation import board_sizes, load_plan, pip_fallback, registry


class GoalCombinationsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.plan = load_plan()
        cls.rules = registry()
        cls.sizes = board_sizes()

    def choices(self, level, **options):
        history = {i: row for i, row in self.plan.items() if i < level}
        return list(candidates(history, level, self.plan[level], self.sizes[level],
                               self.rules, **options))

    def test_current_families_are_schedulable_on_every_deal(self):
        puzzles = json.loads(Path('assets/puzzles/elements.json').read_text())['puzzles']
        rows = list(review(self.plan, self.sizes, self.rules))
        self.assertEqual(len(rows), len(self.plan))
        for level, count, unused, present, repeat in rows:
            with self.subTest(level=level):
                self.assertTrue(present)
                goals = puzzles[level - 1]['goals']
                if level >= 13 and set(goals).intersection('COWS'):
                    if level < 25:
                        self.assertEqual(unused, 0)
                    else:
                        self.assertTrue(pip_fallback(self.plan, level, self.rules))
                self.assertGreaterEqual(count, 1)
                self.assertLessEqual(unused, count - int(repeat))

    def test_a_suit_cannot_displace_a_fourth_eligible_family(self):
        self.assertTrue(pip_fallback(self.plan, 27, self.rules))
        freed = dict(self.plan)
        freed[41] = [name for name in freed[41] if name != "gilding"]
        self.assertFalse(pip_fallback(freed, 27, self.rules))

    def test_only_unlocked_families_and_companion_compatible_sets(self):
        self.assertEqual(self.choices(11), [{"salt"}])
        self.assertEqual(self.choices(13), [{"salt", "scroll"}])
        self.assertEqual(self.choices(21), [{"salt", "gilding"}])
        self.assertEqual(self.choices(22), [{"salt", "scroll"}])

    def test_numbered_prerequisite_and_mutually_exclusive_growth(self):
        for group in self.choices(260):
            self.assertFalse(group & {"tin", "silver", "gold"})
            self.assertLessEqual(len(group & {"vine", "ink", "mercury"}), 1)
            self.assertLessEqual(len(group & {"gilding"}), 1)
        self.assertFalse(self.choices(260, required={"tin"}))

    def test_authored_constraints_filter_before_counting(self):
        choices = self.choices(247, required={"bell"}, excluded={"tin"})
        self.assertTrue(choices)
        self.assertEqual(len(choices), len(set(choices)))
        for group in choices:
            self.assertIn("bell", group)
            self.assertNotIn("tin", group)
