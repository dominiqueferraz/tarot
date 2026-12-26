import random
import unittest

from bin.mechanic_rotation import draw, rotation


def schedule(**debuts):
    return {
        name: {"kind": "obstacle" if name == "ink" else "element",
               "requires": "", "debut": debut}
        for name, debut in debuts.items()
    }


class MechanicRotationTest(unittest.TestCase):
    def test_one_ticket_per_eligible_mechanic(self):
        class Ticket:
            def __init__(self, index):
                self.index = index

            def randrange(self, size):
                if size != 4:
                    raise AssertionError(size)
                return self.index

        pool = ["salt", "sulfur", "stamp", "pope"]
        picks = [draw(pool + ["salt", "stamp"], 1, Ticket(i))[0] for i in range(4)]
        self.assertCountEqual(picks, pool)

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
        for level in (23, 24, 61, 62, 86, 87, 126, 127, 147, 148, 166, 167, 186, 187):
            rows = {i: [] for i in range(1, level)}
            fixed, _ = rotation(rows, level, 5 if level > 24 else 3, [], set(), random.Random(1))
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

    def test_variants_share_the_open_slot_odds_and_respect_supply(self):
        rules = schedule(numbered=1, salt=1, copper=1, lead=1, slope=1, seal=1)
        rules["slope"]["kind"] = "fixed_variant"
        rules["seal"].update(kind="card_variant", requires="numbered")

        class Ticket:
            def __init__(self, ticket):
                self.ticket = ticket

            def randrange(self, size):
                if size != 3:
                    raise AssertionError(size)
                return self.ticket

        for supply in (True, False):
            for ticket in range(3):
                fixed, drawn = rotation({}, 35, 1 + int(supply),
                                        ["numbered"] if supply else [],
                                        set() if supply else {"numbered"},
                                        Ticket(ticket), rules)
                self.assertEqual("numbered" in fixed, supply)
                self.assertEqual("slope" in drawn, ticket == 0)
                self.assertEqual("seal" in drawn, supply and ticket == 0)
                self.assertEqual(len(set(drawn) & {"salt", "copper", "lead"}), 1)
