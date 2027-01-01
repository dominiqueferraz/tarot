import csv
import io
import json
import random
import tempfile
import unittest
from collections import Counter
from unittest.mock import patch

from bin.mechanic_rotation import check_quantities, goal_count, introduction, main, paced_draw

from bin.mechanic_balance import audit, targets, trajectory, variety_issues
from bin.mechanic_rotation import board_sizes, distribution, goal_mix, practice_limit, rank_schedule, rate_at
from bin.mechanic_rotation import CONTAMINANTS, FULL_SIZE, COMPANION_EXCLUSIONS, SPREADERS
from bin.mechanic_rotation import directory, load_plan, priority, registry, rotation, slot_shares, validate_rates


def schedule(**debuts):
    return {
        name: {"kind": "obstacle" if name == "ink" else "element",
               "requires": "", "debut": debut, "boards20": 3, "uses20": 2}
        for name, debut in debuts.items()
    }


class MechanicRotationTest(unittest.TestCase):
    def test_draw_uses_all_history_and_can_change_both_partners(self):
        rules = schedule(salt=1, copper=1, stone=1, scroll=1)
        for key in ("stone", "scroll"):
            rules[key]["kind"] = "obstacle"
        plan = {1: ["salt", "stone"], 2: ["salt", "scroll"], 3: ["copper", "stone"]}
        with patch("bin.mechanic_rotation.distribution", return_value={}), \
                patch("bin.mechanic_rotation.priority", side_effect=lambda rows, key, *args: 1 if key in ("stone", "salt") else 0), \
                patch("bin.mechanic_rotation.terrain_obstacle", return_value=False):
            draw = paced_draw(plan, 25, rules, set(), list(rules), set(), 2, random.Random(1), True)
        self.assertEqual(set(draw), {"copper", "scroll"})

    def test_draw_stops_before_selecting_mechanics_on_invalid_quantities(self):
        with patch("sys.argv", ["mechanic_rotation.py", "2", "--seed", "17"]), \
                patch("bin.mechanic_rotation.check_quantities", side_effect=SystemExit("invalid")), \
                patch("bin.mechanic_rotation.rotation") as draw:
            with self.assertRaisesRegex(SystemExit, "invalid"):
                main()
            draw.assert_not_called()

    def test_candidate_includes_existing_levels_and_checks_the_first_pair(self):
        catalog = json.loads((directory.parents[1] / "assets/puzzles/elements.json").read_text())
        rows = catalog["puzzles"]
        with tempfile.NamedTemporaryFile(mode="w", suffix=".json") as candidate:
            json.dump({**catalog, "puzzles": rows[:-1]}, candidate)
            candidate.flush()
            with self.assertRaisesRegex(SystemExit, "omits levels"):
                check_quantities(candidate.name)
            rows[0]["goals"] = {"C": next(iter(rows[1]["goals"].values()))}
            candidate.seek(0)
            candidate.truncate()
            json.dump(catalog, candidate)
            candidate.flush()
            with self.assertRaisesRegex(SystemExit, "Puzzle 002.*Repeated starting quantities"):
                check_quantities(candidate.name)

    def test_availability_needs_no_player_or_solution(self):
        rules = schedule(salt=1)
        rows = {i: ["salt"] for i in range(1, 21)}
        report = io.StringIO()
        self.assertEqual(audit(rows, None, rules, report), [])
        fields = csv.DictReader(io.StringIO(report.getvalue()))
        self.assertNotIn("use_pct", fields.fieldnames)
        self.assertEqual(float(list(fields)[-1]["offer_pct"]), 100)
        ignored = {i: (16, {}, {}) for i in rows}
        self.assertTrue(any("improve use" in f for f in audit(rows, ignored, rules, io.StringIO())))
        empty = {i: [] for i in rows}
        self.assertTrue(any("offer more" in f for f in audit(empty, None, rules, io.StringIO())))

    def test_unlocked_refills_do_not_count_as_planned_openings(self):
        rows = {i: ["numbered"] for i in range(1, 40)}
        obs = {i: (1, {"stamp": 1} if i == 39 else {}, {}) for i in rows}
        series = list(trajectory(rows, obs, "stamp", registry()["stamp"]))
        self.assertEqual(series[-1]["offered"], 0)
        self.assertEqual(series[-1]["players"], 1)
        rows[39] = []
        with self.assertRaises(ValueError):
            list(trajectory(rows, obs, "stamp", registry()["stamp"]))

    def test_numbered_drops_count_as_use_without_an_opening_slot(self):
        rows = {i: [] for i in range(1, 19)}
        obs = {i: (1, {"numbered": 1} if i == 18 else {}, {}) for i in rows}
        series = list(trajectory(rows, obs, "numbered", registry()["numbered"]))
        self.assertEqual(series[0]["level"], 5)
        self.assertEqual(series[-1]["boards"], 0)
        self.assertEqual(series[-1]["uses"], 1)

    def test_rank_use_is_observed_without_affecting_balance(self):
        plan = load_plan()
        rules = targets()
        for rank in rank_schedule():
            self.assertNotIn("uses20", rules[f"rank{rank}"])
        results = []
        for count in (0, 1):
            observations = {i: (1, {"rank10": count} if i >= 189 and "numbered" in row else {}, {})
                            for i, row in plan.items()}
            report = io.StringIO()
            failures = audit(plan, observations, rules, report)
            self.assertNotIn("rank10,", report.getvalue())
            self.assertIn("numbered,", report.getvalue())
            results.append((failures, report.getvalue()))
        self.assertEqual(*results)

    def test_every_pool_matches_the_available_slots_and_lessons(self):
        plan, rules, sizes, ranks = load_plan(), registry(), board_sizes(), rank_schedule()
        core = {m for m, r in rules.items() if r["kind"] in {"element", "obstacle", "floor", "card"}}
        pools = distribution(plan, rules, sizes, ranks)
        for name, rule in rules.items():
            if rule["kind"] not in {"obstacle", "floor"}:
                continue
            start = int(rule["debut"])
            levels = range(start, min(start + 25, max(plan) + 1))
            expected = sum(pools[i][name] for i in levels)
            self.assertLessEqual(expected, practice_limit(name, rules) + 1e-6)
            self.assertGreaterEqual(expected + 25 - len(levels), 6 - 1e-6)
        for i, row in plan.items():
            with self.subTest(level=i):
                pool = pools[i]
                self.assertAlmostEqual(sum(pool.get(m, 0) for m in core), len(core.intersection(row)))
                for name, share in pool.items():
                    self.assertLessEqual(int(rules[name]["debut"]), i)
                    self.assertTrue(0 <= share <= 1 + 1e-9)
                if sizes[i] != (8, 8):
                    self.assertFalse(any(pool.get(m) for m in FULL_SIZE))
                if "companion" in row:
                    self.assertFalse(any(pool.get(m) for m in COMPANION_EXCLUSIONS))
                if "numbered" not in row:
                    self.assertFalse(any(pool.get(m) for m in ("press", "stamp", "cracked")))
                if 13 <= i <= 20:
                    self.assertAlmostEqual(pool["scroll"], 1)
                if i in (21, 23):
                    self.assertAlmostEqual(pool["gilding"], 1)

    def test_published_distribution_covers_every_rolling_window(self):
        plan, rules = load_plan(), registry()
        pools = distribution(plan, rules, board_sizes(), rank_schedule())
        deviations = []
        for name, rule in rules.items():
            if rule["kind"] in {"arcana", "layout"}:
                continue
            first = int(rule["debut"])
            for end in range(first, max(plan) + 1):
                levels = range(max(first, end - 19), end + 1)
                deviation = sum((name in plan[i]) - pools[i].get(name, rate_at(rule, i))
                                for i in levels)
                deviations.append(deviation)
        metrics = (min(deviations), max(deviations),
                   sum(abs(v) for v in deviations) / len(deviations))
        notes = (directory / "README.md").read_text()
        self.assertIn("Rolling deviations (minimum, maximum, mean absolute) | "
                      + " | ".join(f"{v:.4f}" for v in metrics) + " |", notes)

    def test_published_return_windows_match_the_live_campaign(self):
        plan, rules = load_plan(), registry()
        pools = distribution(plan, rules, board_sizes(), rank_schedule())
        notes = (directory / "README.md").read_text()
        table = notes.split("| Mechanic | Levels | 104 offers |", 1)[1].split("\n\n", 1)[0]
        rows = table.splitlines()[2:]
        self.assertTrue(rows)
        for row in rows:
            name, span, _, _, count, expected = row.strip("| ").split(" | ")
            with self.subTest(mechanic=name, levels=span):
                start, end = map(int, span.split("–"))
                self.assertEqual(start, max(end - 19, int(rules[name]["debut"])))
                levels = range(start, end + 1)
                self.assertEqual(int(count), sum(name in plan[i] for i in levels))
                target = sum(pools[i].get(name, rate_at(rules[name], i)) for i in levels)
                self.assertEqual(expected, f"{target:.2f}")

    def test_rolling_report_distinguishes_excess_from_minimum_coverage(self):
        plan = {i: ["salt"] for i in range(1, 22)}
        observations = {i: (1, {"salt": 1}, {}) for i in plan}
        report = io.StringIO()
        audit(plan, observations, schedule(salt=1, sulfur=11), report)
        rows = {(r["entity"], int(r["level"])): r
                for r in csv.DictReader(io.StringIO(report.getvalue()))}
        self.assertEqual(rows["salt", 10]["distribution"], "at pool")
        self.assertEqual(rows["salt", 21]["distribution"], "above pool")
        self.assertEqual(rows["salt", 21]["review"], "minimum met")
        self.assertEqual(float(rows["salt", 21]["offer_delta"]), 5.5)
        self.assertEqual(float(rows["sulfur", 21]["offer_delta"]), -5.5)

    def test_core_mix_varies_between_deals_and_across_recent_windows(self):
        rules = registry()
        core = {m for m, r in rules.items() if r["kind"] in {"card", "element", "obstacle", "floor"}}
        mixes = [frozenset(core.intersection(row)) for row in load_plan().values()]
        changes = sum(a != b for a, b in zip(mixes, mixes[1:]))
        diversity = [len(set(mixes[end - 20:end])) for end in range(20, len(mixes) + 1)]
        self.assertGreaterEqual(changes, 0.9 * (len(mixes) - 1))
        self.assertGreaterEqual(sum(diversity) * 241, 4115 * len(diversity))

    def test_planner_varies_a_recent_mix_without_displacing_required_families(self):
        rows = load_plan()
        rules = registry()
        rows[261] = ["companion", "salt", "stone"]
        fixed = ["copper", "ink", "salt", "shutter", "zinc"]
        required, chosen = rotation(rows, 262, 6, fixed, {"numbered"}, random.Random(0))
        mix = goal_mix(required + chosen, rules)
        self.assertTrue(set(fixed) <= mix)
        self.assertNotIn(mix, [goal_mix(rows[i], rules) for i in range(243, 262)])
        required, chosen = rotation(rows, 262, 6, fixed + ["stone"], {"numbered"}, random.Random(0))
        self.assertEqual(goal_mix(required + chosen, rules), set(fixed + ["stone"]))

    def test_future_counts_continue_across_chapters_and_new_debuts(self):
        rows = load_plan()
        rules = registry()
        rules["future"] = dict(rules["salt"], mechanic="future", debut="267")
        ranks = dict(rank_schedule(), **{"11": 274})
        counts = Counter()
        with patch("bin.mechanic_rotation.registry", return_value=rules), patch(
            "bin.mechanic_rotation.rank_schedule", return_value=ranks
        ):
            for level in range(261, 375):
                fixed, chosen = rotation(rows, level, None, [], set(), random.Random(level))
                rows[level] = fixed + chosen
                count = goal_count(rows[level], rules)
                if level % 20 == 1 or level in (267, 274):
                    self.assertEqual(count, 3)
                    self.assertIn({267: "future", 274: "numbered"}.get(level, "companion"), fixed)
                else:
                    self.assertIn(count, (4, 5, 6, 7))
                    counts[count] += 1
                if sum(counts.values()) == 100:
                    break
        self.assertEqual(counts, {4: 20, 5: 35, 6: 30, 7: 15})

    def test_all_existing_introductions_and_aids(self):
        rows, rules, ranks = load_plan(), registry(), rank_schedule()
        for level in range(25, len(rows) + 1):
            if introduction(level, rules, ranks):
                self.assertEqual(goal_count(rows[level], rules), 3, level)
        with self.assertRaisesRegex(ValueError, "three goals"):
            rotation(rows, 261, 4, [], set(), random.Random(1))
        fixed, chosen = rotation(rows, 260, 7, ["numbered", "fool"], set(), random.Random(1))
        self.assertEqual(goal_count(fixed + chosen, rules), 7)

    def test_redraw_every_existing_goal_count_and_respect_practice_limits(self):
        plan, rules = load_plan(), registry()
        for level in range(25, len(plan) + 1):
            with self.subTest(level=level):
                fixed, picks = rotation(plan, level, None, [], set(), random.Random(17))
                draw = fixed + picks
                self.assertEqual(goal_count(draw, rules), goal_count(plan[level], rules))
                for name in set(draw) - set(plan[level]):
                    start = int(rules[name]["debut"])
                    if rules[name]["kind"] in {"obstacle", "floor"} and level < start + 25:
                        previous = sum(name in plan.get(i, ()) for i in range(start, start + 25))
                        self.assertLess(previous, practice_limit(name, rules))
        with self.assertRaisesRegex(ValueError, "four to seven"):
            rotation(plan, 35, 3, [], set(), random.Random(17))

    def test_goal_variety_excludes_numbered_supply_trumps_and_variants(self):
        plan = {1: ["salt"], 2: ["salt", "numbered", "fool", "stamp"]}
        issues = variety_issues(plan, registry())
        self.assertEqual(len(issues), 1)
        self.assertIn("0 of 1 transitions", issues[0])

    def test_alternating_two_sets_fails_the_first_full_variety_window(self):
        plan = {i: ["salt" if i % 2 else "sulfur"] for i in range(1, 21)}
        issues = variety_issues(plan, registry())
        self.assertEqual(len(issues), 1)
        self.assertIn("2.00 distinct goal sets", issues[0])

    def test_campaign_has_varied_goals_and_sustained_practice(self):
        plan = load_plan()
        self.assertEqual(variety_issues(plan, registry()), [])
        observations = {i: (1, dict.fromkeys(row, 1), {}) for i, row in plan.items()}
        self.assertEqual(audit(plan, observations, registry(), io.StringIO()), [])

    def test_published_offers_follow_the_live_plan(self):
        plan = load_plan()
        last = max(plan)
        notes = (directory / "README.md").read_text()
        section = notes.split("## Mechanic rotation\n", 1)[1].split(" offers\n", 1)[1]
        table = section.split("\n### ", 1)[0]
        rows = [line.strip("|").split("|") for line in table.splitlines()
                if line.startswith("| ")][1:]
        scheduled = [(key, int(rule["debut"])) for key, rule in registry().items()
                     if int(rule["debut"]) <= last]
        self.assertEqual(len(rows), len(scheduled))
        for (name, first), row in zip(scheduled, rows):
            with self.subTest(mechanic=name):
                levels = sorted(i for i, mix in plan.items() if name in mix)
                self.assertEqual(levels[0], first)
                gap = max(b - a - 1 for a, b in zip(levels, levels[1:] + [last + 1]))
                self.assertEqual([cell.strip() for cell in row[1:]], [
                    f"{first:03}", str(len(levels)), f"{len(levels)/(last-first+1):.1%}",
                    str(sum(i >= 101 for i in levels)), str(gap),
                ])

    def test_a_streak_cannot_bank_credit_for_a_later_gap(self):
        rule = dict(kind="element", debut=1, boards20=4, uses20=2)
        rows = {i: ["salt"] if i <= 5 else [] for i in range(1, 21)}
        samples = {i: (10, {"salt": 8} if rows[i] else {}, {}) for i in rows}
        series = list(trajectory(rows, samples, "salt", rule))
        self.assertGreater(series[-1]["uses"], series[-1]["expected_uses"])
        self.assertAlmostEqual(series[-1]["use_gap"], 1.5)
        self.assertAlmostEqual(series[-1]["board_gap"], 3)

        self.assertEqual(audit(rows, samples, {"salt": rule}, io.StringIO()),
                         ["salt at 16: offer more"])

    def test_original_campaign_droughts_fail_before_the_old_cutoff(self):
        for name, first, last, missed in [
            ("gilding", 127, 230, 140),
            ("scroll", 176, 223, 189),
        ]:
            with self.subTest(mechanic=name):
                rule = registry()[name]
                rows = {
                    i: [name] if int(rule["debut"]) <= i < first or i > last else []
                    for i in range(1, 261)
                }
                samples = {i: (1, dict.fromkeys(row, 1), {}) for i, row in rows.items()}
                self.assertEqual(
                    audit(rows, samples, {name: rule}, io.StringIO()),
                    [f"{name} at {missed}: offer more"],
                )

    def test_use_and_planner_debt_cross_the_old_cutoff(self):
        rule = dict(kind="element", debut=205, boards20=4, uses20=4)
        rows = {i: ["salt"] for i in range(1, 222)}
        samples = {i: (1, {} if 211 <= i <= 220 else {"salt": 1}, {}) for i in rows}
        self.assertEqual(audit(rows, samples, {"salt": rule}, io.StringIO()), [])
        samples[221] = (1, {}, {})
        self.assertEqual(audit(rows, samples, {"salt": rule}, io.StringIO()),
                         ["salt at 221: improve use"])
        for i in range(211, 221):
            rows[i] = []
        self.assertGreater(priority(rows, "salt", 221, rule), 10)

    def test_rolling_rates_follow_chapter_lengths_without_resetting(self):
        rows = load_plan()
        observations = {i: (1, dict.fromkeys(v, 1), {}) for i, v in rows.items()}
        series = {r["level"]: r for r in trajectory(
            rows, observations, "companion", registry()["companion"])}
        self.assertEqual(series[3]["window_levels"], 1)
        self.assertEqual(series[25]["window_start"], 6)
        self.assertAlmostEqual(series[25]["target_pct"], 5 * (19 * 4 / 24 + 4 / 26))
        self.assertEqual(series[25]["offer_pct"], 20)
        self.assertAlmostEqual(series[120]["use_target_pct"], 20)
        self.assertAlmostEqual(series[260]["expected_boards"], 48 - 2 * 4 / 24)

    def test_early_slot_shares_count_only_unlocked_core_mechanics(self):
        rules = registry()
        early = slot_shares(13, load_plan()[13], rules)
        self.assertEqual(early, {"salt": 1, "scroll": 1, "numbered": 1})
        later = slot_shares(26, ["salt", "scroll", "numbered", "slide", "fool"], rules)
        self.assertAlmostEqual(sum(later.values()), 3)
        self.assertEqual(later["salt"], later["sulfur"])
        self.assertLess(later["salt"], early["salt"])

    def test_mixed_traces_are_measured_as_a_shared_action(self):
        rule = targets()["spark"]
        self.assertEqual(rule["kind"], "shared_action")
        self.assertNotIn("spark", registry())
        rows = {i: [] for i in range(1, 51)}
        samples = {i: (2, {"spark": 1} if i == 50 else {}, {}) for i in rows}
        output = io.StringIO()
        self.assertEqual(audit(rows, samples, {"spark": rule}, output), [])
        result = list(csv.DictReader(io.StringIO(output.getvalue())))
        self.assertEqual(result[0]["level"], "26")
        self.assertEqual(float(result[-1]["use_pct"]), 2.5)
        self.assertEqual(result[-1]["use_target_pct"], "")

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

    def test_authored_trumps_leave_all_core_slots_available(self):
        rules = schedule(numbered=1, salt=1, bell=1, justice=2)
        rules["justice"].update(kind="arcana", requires="numbered", boards20="", uses20="")
        for size in (3, None):
            fixed, drawn = rotation({2: list(rules)}, 2, size, [], set(), random.Random(1), rules)
            self.assertCountEqual(fixed + drawn, rules)

    def test_low_arcana_activation_is_observational(self):
        rows = {i: ["fool", "tin"] for i in range(221, 261)}
        samples = {i: (128, {}, {}) for i in rows}
        rules = {k: dict(v, debut=221) for k, v in registry().items() if k in rows[221]}
        failures = audit(rows | {i: [] for i in range(1, 221)}, samples, rules, io.StringIO())
        self.assertEqual(len(failures), 1)
        self.assertIn("tin", failures[0])
        self.assertIn("improve use", failures[0])

    def test_gilding_does_not_require_a_full_size_board(self):
        self.assertEqual(SPREADERS, {"gilding", "canal"})
        self.assertEqual(COMPANION_EXCLUSIONS, {"vine", "ink", "gilding"})
        self.assertEqual(FULL_SIZE, {"vine", "ink", "mercury", "flower"})

    def test_growth_is_available_on_its_own_debut_only_among_introductions(self):
        plan, rules, ranks = load_plan(), registry(), rank_schedule()
        for level, row in plan.items():
            if not introduction(level, rules, ranks):
                continue
            with self.subTest(level=level):
                allowed = {m for m in SPREADERS | CONTAMINANTS if int(rules[m]["debut"]) == level}
                self.assertEqual(set(row) & (SPREADERS | CONTAMINANTS), allowed)
                fixed, chosen = rotation(plan, level, None, [], set(), random.Random(level))
                self.assertEqual(set(fixed + chosen) & (SPREADERS | CONTAMINANTS), allowed)
        for level, name in [(26, "gilding"), (72, "mercury"), (189, "vine"), (235, "ink"), (261, "canal")]:
            with self.assertRaisesRegex(ValueError, name):
                rotation(plan, level, None, [name], set(), random.Random(1))

    def test_growth_cannot_debut_with_another_lesson(self):
        for level, rules in [(34, schedule(ink=34)), (33, schedule(ink=33, salt=33))]:
            with self.assertRaisesRegex(ValueError, "ink"):
                rotation({}, level, 2, [], set(), random.Random(1), rules)

    def test_animal_compatibility_and_gilding_practice(self):
        rows = load_plan()
        for i, mix in rows.items():
            if "companion" in mix:
                self.assertFalse({"vine", "ink", "gilding"}.intersection(mix), i)
        for growth in ("mercury", "flower"):
            required, _ = rotation(rows, 265, None, ["companion", growth], set(), random.Random(2))
            self.assertIn(growth, required)
        for blocked in ("ink", "vine", "gilding"):
            with self.assertRaisesRegex(ValueError, blocked):
                rotation(rows, 265, None, ["companion", blocked], set(), random.Random(2))
        required, optional = rotation(rows, 22, None, [], set(), random.Random(2))
        self.assertIn("companion", required)
        self.assertNotIn("gilding", required + optional)
        required, _ = rotation(rows, 23, None, [], set(), random.Random(2))
        self.assertIn("gilding", required)

    def test_extended_plan_keeps_older_mechanics_in_rotation(self):
        rows = load_plan()
        rules = registry()
        for i in range(len(rows) + 1, len(rows) + 101):
            fixed = ["companion"] if i % 5 == 2 else []
            required, optional = rotation(rows, i, None, fixed, set(), random.Random(i))
            rows[i] = required + optional
            if fixed:
                self.assertFalse({"vine", "ink", "gilding"}.intersection(rows[i]), i)
            kinds = {rules[m]["kind"] for m in rows[i]}
            self.assertIn("element", kinds, i)
            self.assertTrue("obstacle" in kinds or "slide" in rows[i], i)
            self.assertLessEqual(len(SPREADERS & set(rows[i])), 1, i)
            self.assertLessEqual(len({"mercury", "ink", "vine"} & set(rows[i])), 1, i)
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
        with self.assertRaisesRegex(ValueError, "ink"):
            rotation(rows, 25, 2, [], set(), random.Random(1), rules)
        rows = {i + 2: row for i, row in rows.items()}
        rules = schedule(ink=3, salt=3)
        required, chosen = rotation(rows, 27, 2, [], set(), random.Random(1), rules)
        self.assertEqual(required, ["ink"])
        self.assertEqual(chosen, ["salt"])
        rows[27] = ["ink"]
        self.assertEqual(rotation(rows, 28, 1, [], set(), random.Random(1), rules)[0], [])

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
