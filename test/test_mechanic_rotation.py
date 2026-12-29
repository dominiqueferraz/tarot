import unittest
from itertools import combinations

from bin.mechanic_rotation import CONTAMINATORS, SPREADERS, feasible_mix


class SpreaderTest(unittest.TestCase):
    def pair(self, a, b):
        options = tuple((name, "obstacle", .1, True, "") for name in (a, b))
        return feasible_mix(options, 2, False, True)

    def test_spreaders_are_mutually_exclusive(self):
        for a, b in combinations(sorted(SPREADERS), 2):
            with self.subTest(a=a, b=b), self.assertRaises(ValueError):
                self.pair(a, b)

    def test_gilding_can_accompany_contaminators(self):
        for name in CONTAMINATORS:
            self.assertEqual(self.pair("gilding", name), {"gilding": 1, name: 1})
