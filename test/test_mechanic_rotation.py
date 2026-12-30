import unittest
from itertools import combinations

from bin.mechanic_rotation import CONTAMINANTS, SPREADERS, feasible_mix


class SpreaderTest(unittest.TestCase):
    def pair(self, a, b):
        options = tuple((name, "obstacle", .1, True, "") for name in (a, b))
        return feasible_mix(options, 2, False, True)

    def test_no_two_of_either_kind(self):
        self.assertEqual(CONTAMINANTS, {"ink", "vine", "mercury"})
        self.assertEqual(SPREADERS, {"gilding", "canal"})
        for group in (CONTAMINANTS, SPREADERS):
            for a, b in combinations(sorted(group), 2):
                with self.subTest(a=a, b=b), self.assertRaises(ValueError):
                    self.pair(a, b)

    def test_each_contaminant_can_share_a_board_with_a_spreader(self):
        for a in CONTAMINANTS:
            for b in SPREADERS:
                self.assertEqual(self.pair(a, b), {a: 1, b: 1})

    def test_flower_can_help_either_group(self):
        for name in CONTAMINANTS | SPREADERS:
            self.assertEqual(self.pair("flower", name), {"flower": 1, name: 1})
