import csv
import io
import random
import unittest

from bin.mechanic_balance import audit, trajectory
from bin.mechanic_rotation import directory, load_plan, priority, registry, rotation, validate_rates


def schedule(**debuts):
    return {
        name: {"kind": "obstacle" if name == "ink" else "element",
               "requires": "", "debut": debut, "boards20": 3, "uses20": 2}
        for name, debut in debuts.items()
    }


class MechanicRotationTest(unittest.TestCase):
    def test_a_streak_cannot_bank_credit_for_a_later_gap(self):
        rule = dict(kind="element", debut=1, boards20=4, uses20=2)
        rows = {i: ["salt"] if i <= 5 else [] for i in range(1, 21)}
        samples = {i: (10, {"salt": 8} if rows[i] else {}, {}) for i in rows}
        series = list(trajectory(rows, samples, "salt", rule))
        self.assertGreater(series[-1]["uses"], series[-1]["expected_uses"])
        self.assertAlmostEqual(series[-1]["use_gap"], 1.5)
        self.assertAlmostEqual(series[-1]["board_gap"], 3)

    def test_arcana_are_never_drawn_or_due_after_unlock(self):
        rules = registry()
        arcana = {k for k, v in rules.items() if v["kind"] == "arcana"}
        rows = load_plan()
        start = len(rows) + 1
        for n in range(start, start + 30):
            fixed, drawn = rotation(rows, n, None, [], set(), random.Random(n), rules)
            rows[n] = fixed + drawn
            debuts = {name for name in arcana if int(rules[name]["debut"]) == n}
            self.assertEqual(arcana.intersection(fixed), debuts)
            self.assertTrue(arcana.isdisjoint(drawn))
        fixed, _ = rotation(rows, start + 30, None, ["justice"], set(), random.Random(1), rules)
        self.assertTrue({"justice", "numbered"}.issubset(fixed))

    def test_low_arcana_activation_is_observational(self):
        rows = {i: ["fool", "tin"] for i in range(221, 261)}
        samples = {i: (128, {}, {}) for i in rows}
        rules = {k: dict(v, debut=221) for k, v in registry().items() if k in rows[221]}
        failures = audit(rows | {i: [] for i in range(1, 221)}, samples, rules, io.StringIO())
        self.assertEqual(len(failures), 1)
        self.assertIn("tin", failures[0])
        self.assertIn("improve use", failures[0])

    def test_extended_plan_keeps_older_mechanics_in_rotation(self):
        rows = load_plan()
        rules = registry()
        for i in range(len(rows) + 1, len(rows) + 101):
            fixed = ["companion"] if i % 5 == 2 else []
            required, optional = rotation(rows, i, None, fixed, set(), random.Random(i))
            rows[i] = required + optional
            kinds = {rules[m]["kind"] for m in rows[i]}
            self.assertTrue({"element", "obstacle"} <= kinds, i)
            self.assertLessEqual(len({"mercury", "ink", "vine", "flower"} & set(rows[i])), 1, i)
        samples = {i: (1, dict.fromkeys(row, 1), {}) for i, row in rows.items()}
        self.assertEqual(audit(rows, samples, rules, io.StringIO()), [])

    def test_new_entity_does_not_dilute_existing_rates(self):
        rows = load_plan()
        rules = registry()
        before = priority(rows, "tin", 221, rules["tin"])
        rules.update(schedule(future=221))
        rules["future"].update(boards20=1, uses20=1)
        validate_rates(rules)
        self.assertEqual(before, priority(rows, "tin", 221, rules["tin"]))
        self.assertIn("future", rotation(rows, 221, 5, [], set(), random.Random(1), rules)[0])
        rules["future"]["boards20"] = 20
        rules.update(schedule(extra=221, another=222))
        with self.assertRaisesRegex(ValueError, "slots"):
            validate_rates(rules)

    def test_seeded_draw_prefers_underused_and_ignores_future_boards(self):
        rows = {i: ["salt"] for i in range(1, 11)}
        rows[11] = ["silver"]
        rules = schedule(salt=1, silver=1)
        for seed in range(10):
            self.assertEqual(rotation(rows, 11, 1, [], set(), random.Random(seed), rules)[1],
                             ["silver"])

    def test_debut_and_repeat_hold_one_slot_each(self):
        rows = {1: ["salt", "stamp"], 2: ["salt"]}
        rules = schedule(salt=1, stamp=1, ink=3, pope=5)
        for level in (3, 4):
            fixed, chosen = rotation(rows, level, 3, [], set(), random.Random(3), rules)
            rows[level] = fixed + chosen
            self.assertEqual(fixed, ["ink"])
            self.assertCountEqual(chosen, ["salt", "stamp"])

    def test_no_fixed_element_after_practice(self):
        rows = {1: ["salt", "sulfur", "stamp", "pope"], 2: ["salt", "sulfur"]}
        fixed, chosen = rotation(rows, 3, 2, [], {"salt", "sulfur"}, random.Random(5), schedule(salt=1,sulfur=1,stamp=1,pope=1))
        self.assertEqual(fixed, [])
        self.assertCountEqual(chosen, ["stamp", "pope"])

    def test_practice_expires_and_never_duplicates_a_slot(self):
        rows = {i: [] for i in range(1, 27)}
        for i in (1, 2, 4, 6, 10):
            rows[i] = ["ink"]
        for i in (1, 2, 10, 14):
            rows[i].append("salt")
        rules = schedule(ink=1,salt=1)
        required, chosen = rotation(rows, 25, 2, [], set(), random.Random(1), rules)
        self.assertEqual(required, ["ink"])
        self.assertEqual(chosen, ["salt"])
        rows[25] = ["ink"]
        self.assertEqual(rotation(rows, 26, 1, [], set(), random.Random(1), rules)[0], [])

    def test_element_returns_after_nineteen_absences_with_its_supply(self):
        rules = schedule(numbered=1, gold=181, salt=1)
        rules["numbered"]["kind"] = "card"
        rules["gold"]["requires"] = "numbered"
        rows = {i: ["salt"] for i in range(181, 218)}
        for i in (181, 182, 186, 197):
            rows[i] += ["gold", "numbered"]
        self.assertEqual(rotation(rows, 216, 1, [], set(), random.Random(0), rules)[0], [])
        fixed, _ = rotation(rows, 217, 2, [], set(), random.Random(0), rules)
        self.assertCountEqual(fixed, ["gold", "numbered"])
        with self.assertRaises(ValueError):
            rotation(rows, 217, 2, [], {"gold"}, random.Random(0), rules)

    def test_cannot_exclude_a_debut(self):
        with self.assertRaises(ValueError):
            rotation({1: ["salt"]}, 1, 1, [], {"salt"}, random.Random(1), schedule(salt=1))

    def test_fresh_schedule_precedes_first_board(self):
        rules = schedule(salt=1, sulfur=1, future=201)
        for level in (201, 202):
            fixed, picks = rotation({}, level, 2, [], set(), random.Random(0), rules)
            self.assertEqual(fixed, ["future"])
            self.assertEqual(len(picks), 1)
        self.assertEqual(rotation({}, 203, 1, [], set(), random.Random(0), rules)[0], [])

    def test_numbered_is_optional_and_rank_practice_is_reserved(self):
        with (directory / "mechanic-plan.csv").open() as source:
            rows = {int(r["level"]): r["mechanics"].split() for r in csv.DictReader(source)}
        for level in (34, 35, 43, 44, 67, 68, 86, 87, 109, 110, 149, 150, 189, 190):
            fixed, _ = rotation(rows, level, None, [], set(), random.Random(1))
            self.assertIn("numbered", fixed)
        rules = schedule(numbered=1, salt=1, sulfur=1, tin=1)
        rules["tin"]["requires"] = "numbered"
        for seed in range(20):
            _, picks = rotation({}, 3, 2, [], {"numbered"}, random.Random(seed), rules)
            self.assertCountEqual(picks, ["salt", "sulfur"])
        fixed, _ = rotation({}, 3, 2, ["tin"], set(), random.Random(1), rules)
        self.assertCountEqual(fixed, ["tin", "numbered"])

    def test_practice_guard_ends_after_the_first_twenty_five(self):
        rules = schedule(new=201, old=1)
        rows = {201: ["new"], 202: ["new"]}
        for n in (216, 225):
            required, _ = rotation(rows, n, 1, [], set(), random.Random(4), rules)
            self.assertEqual(required, ["new"])
            rows[n] = required
        required, _ = rotation(rows, 226, 1, [], set(), random.Random(4), rules)
        self.assertEqual(required, [])

    def test_variants_repeat_without_displacing_core_or_inflating_redraw(self):
        rules = schedule(numbered=1, salt=1, slope=30, seal=30)
        rules["slope"]["kind"] = "fixed_variant"
        rules["seal"].update(kind="card_variant", requires="numbered")
        rows = {}
        for level in (30, 31, 45, 54):
            fixed, drawn = rotation(rows, level, 2, [], set(), random.Random(4), rules)
            self.assertCountEqual(fixed, ["slope", "seal", "numbered"])
            self.assertEqual(drawn, ["salt"])
            rows[level] = fixed + drawn
        fixed, drawn = rotation(rows, 54, None, [], set(), random.Random(4), rules)
        self.assertCountEqual(fixed + drawn, rows[54])
        with self.assertRaises(ValueError):
            rotation({}, 30, 2, [], {"numbered"}, random.Random(4), rules)

    def test_due_variants_respect_supply_without_displacing_core(self):
        rules = schedule(numbered=1, salt=1, slope=1, seal=1)
        rules["slope"]["kind"] = "fixed_variant"
        rules["seal"].update(kind="card_variant", requires="numbered")
        rows = {i: ["salt", "slope"] for i in range(1, 10)}
        _, drawn = rotation(rows, 10, 2, ["numbered"], set(), random.Random(1), rules)
        self.assertCountEqual(drawn, ["salt", "seal"])
        _, drawn = rotation(rows, 10, 1, [], {"numbered"}, random.Random(1), rules)
        self.assertEqual(drawn, ["salt"])
