import csv
import json
import unittest

from bin.mechanic_rotation import VARIANTS, directory


SUITS = {"cups", "coins", "swords", "wands"}
GOALS = dict(zip(
    "CSOWaumrtzp@n#I|~+",
    "cups swords coins wands salt sulfur mercury copper tin silver lead "
    "antimony gold stone iron bell phosphorus zinc".split(),
    strict=True,
))
EARLY = dict(knot=6, stone=10, seal=14, sluice=18, shield=23, clasp=28)


class ObstacleProposalTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        fixture = directory.parents[1] / "test/fixtures/obstacle-study.json"
        data = json.loads(fixture.read_text())
        cls.rules = {
            name: dict(debut=start, kind=kind, requires=dependency)
            for name, (start, kind, dependency) in data["rules"].items()
        }
        cls.original = {int(i): set(row[0].split()) for i, row in data["boards"].items()}
        cls.boards = {
            int(i): {"goals": dict.fromkeys(goals), **(
                {} if overrides is None else {"companion": {"goals": dict.fromkeys(overrides)}}
            )}
            for i, (_, goals, overrides) in data["boards"].items()
        }
        cls.plan = {i: row.copy() for i, row in cls.original.items()}
        cls.before = {
            i: {GOALS.get(k, k) for k in p["goals"]}
            for i, p in cls.boards.items()
        }
        cls.after = cls.before.copy()
        with (directory / "obstacle-proposal.csv").open() as source:
            cls.rows = list(csv.DictReader(source))
        for row in cls.rows:
            i = int(row["level"])
            cls.plan[i].difference_update(row["remove"].split())
            cls.plan[i].update(row["add"].split())
            cls.after[i] = set(row["proposed_goals"].split())

    def test_changes_are_relative_to_the_original_plan(self):
        self.assertEqual(self.plan.keys(), self.boards.keys())
        self.assertEqual(len(self.boards), 260)
        self.assertEqual(len({r["level"] for r in self.rows}), len(self.rows))
        for row in self.rows:
            i = int(row["level"])
            self.assertEqual(set(row["remove"].split()), self.original[i] - self.plan[i], i)
            self.assertEqual(set(row["add"].split()), self.plan[i] - self.original[i], i)
        for i, mix in self.plan.items():
            self.assertEqual("companion" in mix, "companion" in self.boards[i], i)
            for m in mix:
                if m in EARLY:
                    self.assertGreaterEqual(i, EARLY[m])
                else:
                    self.assertGreaterEqual(i, int(self.rules[m]["debut"]))
                dependency = self.rules.get(m, {}).get("requires")
                if dependency:
                    self.assertIn(dependency, mix, i)

    def test_replace_all_ranks_without_adding_suits_or_repeating_goal_sets(self):
        ranked = 0
        for i, goals in self.after.items():
            overrides = self.boards[i].get("companion", {}).get("goals", {})
            self.assertLessEqual(overrides.keys(), self.boards[i]["goals"].keys(), i)
            original = self.before[i]
            self.assertEqual(len(goals), len(original), i)
            self.assertEqual(goals & SUITS, original & SUITS, i)
            self.assertLessEqual(goals - SUITS, self.plan[i], i)
            for goal in goals - SUITS - EARLY.keys():
                self.assertIn(self.rules[goal]["kind"], {"element", "obstacle"})
            if original & set("23456789X"):
                ranked += 1
                self.assertTrue(goals - original - SUITS, i)
            else:
                self.assertEqual(original, goals, i)
            if i > 1 and goals == self.after[i - 1]:
                self.assertEqual(original, self.before[i - 1], i)
        self.assertEqual(ranked, 113)
        for family, limit in [({"salt"}, 108), ({"sulfur"}, 101), ({"salt", "sulfur"}, 32)]:
            self.assertLessEqual(sum(family <= g for g in self.after.values()), limit)

    def test_count_every_level_including_the_unresolved_opening(self):
        variants = {m for m, row in self.rules.items() if row["kind"] in VARIANTS}
        counts = {i: len(mix - variants) for i, mix in self.plan.items()}
        self.assertEqual([i for i, n in counts.items() if n < 5],
                         [*range(1, 17), 18, 19, 20])
        self.assertLessEqual(max(counts.values()), 7)
        for start in range(101, 181, 20):
            self.assertEqual(sum(counts[i] == 5 for i in range(start, start + 20)), 18)

    def test_practice_and_rotation(self):
        regular = {m for m, row in self.rules.items() if row["kind"] == "element"}
        for m in regular | set(EARLY) | {"iron"}:
            start = EARLY[m] if m in EARLY else int(self.rules[m]["debut"])
            visits = [m in self.plan[i] for i in range(start, len(self.plan) + 1)]
            if m in EARLY:
                self.assertEqual(visits[:2], [True, True], m)
                self.assertTrue(any(visits[8:16]), m)
                self.assertTrue(any(visits[16:25]), m)
                self.assertIn(sum(visits[:25]), range(6, 9), m)
            for j in range(len(visits) - 19):
                window = sum(visits[j:j + 20])
                self.assertGreater(window, 0, (m, start + j))
                if m in EARLY:
                    self.assertLessEqual(window, 8, (m, start + j))

    def test_opening_capacity_with_authored_trumps_and_companions_fixed(self):
        def shortfall(i):
            available = {
                name for name, row in self.rules.items()
                if row["kind"] in {"card", "element", "obstacle"}
                and int(row["debut"]) <= i
            }
            fixed = {
                name for name in self.original[i]
                if self.rules[name]["kind"] in {"layout", "arcana"}
            }
            return max(0, 5 - len(available | fixed))

        demand = sum(shortfall(i) for i in range(11, 31))
        self.assertEqual(demand, 48)
        self.assertGreater(demand, 8 * (len(EARLY) - 1))
        self.assertEqual(demand, 8 * len(EARLY))
        offered = sum(m in self.plan[i] for m in EARLY for i in range(11, 31))
        self.assertEqual(offered, 30)

    def test_variety_does_not_depend_on_trumps(self):
        trumps = {m for m, row in self.rules.items() if row["kind"] == "arcana"}
        for i in range(2, len(self.plan) + 1):
            if self.plan[i] == self.plan[i - 1]:
                self.assertNotEqual(self.after[i], self.after[i - 1], i)
        changes = sum(
            self.plan[i] - trumps != self.plan[i - 1] - trumps
            for i in range(2, len(self.plan) + 1)
        )
        self.assertGreaterEqual(changes / (len(self.plan) - 1), 0.90)
