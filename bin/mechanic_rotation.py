import argparse
import csv
import json
import re
import subprocess
from collections import Counter
from functools import lru_cache
from itertools import combinations
import random
from pathlib import Path


if __package__:
    from .object_types import OBJECTS, matching
else:
    from object_types import OBJECTS, matching


directory = Path(__file__).resolve().parents[1] / "docs/levels"


@lru_cache(maxsize=1)
def rank_schedule():
    with (directory / "ranks.csv").open() as source:
        return {int(r["rank"]): int(r["debut"]) for r in csv.DictReader(source)}


def registry():
    with (directory / "mechanics.csv").open() as source:
        records = list(csv.DictReader(source))
    rules = {r["mechanic"]: r for r in records}
    if len(rules) != len(records):
        raise ValueError("Duplicate scheduled mechanic")
    if missing := rules.keys() - OBJECTS.keys():
        raise ValueError(f"Unclassified mechanics: {sorted(missing)}")
    validate_rates(rules)
    return rules


CONTAMINANTS = matching("role", "contaminant")
SPREADERS = matching("role", "spreader")
COMPANION_EXCLUSIONS = matching("companion", "no")
FULL_SIZE = matching("footprint", "full")
VARIANTS = {"fixed_variant", "card_variant"}


@lru_cache(maxsize=1)
def hatched_levels():
    with (directory.parents[1] / "assets/puzzles/elements.json").open() as source:
        return {int(p["id"]) for p in json.load(source)["puzzles"]
                if any("." in row for row in p["board"])}


def terrain_obstacle(level, mechanics):
    return level in hatched_levels() or "slide" in mechanics


def goal_mix(row, rules):
    return frozenset(name for name in row if rules[name]["kind"] in {"element", "obstacle", "floor"})


GOAL_WEIGHTS = {4: 4, 5: 7, 6: 6, 7: 3}


def goal_count(row, rules):
    return len(goal_mix(row, rules)) + int("companion" in row)


def chapter_opener(level):
    return level in (25, 51, 76) or level >= 101 and level % 20 == 1


@lru_cache(maxsize=1)
def action_debuts():
    with (directory / "actions.csv").open() as source:
        return frozenset(int(row["debut"]) for row in csv.DictReader(source))


def scheduled_lesson(level, ranks):
    return chapter_opener(level) or level in ranks.values() or level in action_debuts()


def introduction(level, rules, ranks):
    return (scheduled_lesson(level, ranks)
            or any(int(rule["debut"]) == level for rule in rules.values()))


def next_goal_count(rows, level, rules, ranks):
    if introduction(level, rules, ranks):
        return 3
    counts = Counter(max(4, goal_count(row, rules)) for i, row in rows.items()
                     if 25 <= i < level and not introduction(i, rules, ranks))
    total = sum(counts.values()) + 1
    return max(GOAL_WEIGHTS, key=lambda n: total * GOAL_WEIGHTS[n] - 20 * counts[n])


def candidates(history, level, row, size, rules, required=(), excluded=(), slots=None, *, hatched=None):
    families = {name for name, rule in rules.items()
                if rule["kind"] in {"element", "obstacle", "floor"}}
    fixed = set(row) - families
    if slots is None:
        slots = len(set(row) & families)
    unavailable = set(excluded)
    if size != (8, 8):
        unavailable.update(FULL_SIZE & rules.keys())
    must, unlocked, banned = availability(
        history, level, fixed.union(required), unavailable, rules)
    forced = must & families
    if any(rules[name]["requires"] and rules[name]["requires"] not in fixed
           for name in forced):
        return
    if len(forced) > slots:
        return
    pool = sorted(name for name in families & unlocked - banned - forced
                  if not rules[name]["requires"] or rules[name]["requires"] in fixed)
    for extra in combinations(pool, slots - len(forced)):
        group = forced.union(extra)
        kinds = {rules[name]["kind"] for name in group}
        if level >= 11 and "element" not in kinds:
            continue
        has_terrain = terrain_obstacle(level, fixed) if hatched is None else hatched or "slide" in fixed
        if level >= 13 and "obstacle" not in kinds and not has_terrain:
            continue
        if not conflicts(group):
            yield frozenset(group)


def reserved_practice(rows, level, rules):
    reserved = set()
    for name, rule in rules.items():
        start = int(rule["debut"])
        if rule["kind"] in {"obstacle", "floor"} and start <= level < start + 25:
            other = sum(name in rows.get(i, ()) for i in range(start, start + 25) if i != level)
            if other >= practice_limit(name, rules):
                reserved.add(name)
    return reserved


def pip_fallback(rows, level, rules):
    row = rows[level]
    history = {i: v for i, v in rows.items() if i < level}
    groups = candidates(history, level, row, board_sizes()[level], rules,
                        excluded=reserved_practice(rows, level, rules), slots=len(goal_mix(row, rules)) + 1)
    return not any(groups)


def conflicts(selected):
    return any(len(group & selected) > 1 for group in (CONTAMINANTS, SPREADERS))


def validate_rates(rules):
    total = 0
    for name, rule in rules.items():
        if rule["kind"] == "arcana":
            if rule["boards20"] or rule["uses20"]:
                raise ValueError(f"Arcana cannot have rotation targets: {name}")
            continue
        boards = float(rule["boards20"])
        if not 0 < float(rule["uses20"]) <= boards:
            raise ValueError(f"Invalid use rate for {name}")
        if not 0 < boards <= 20:
            raise ValueError(f"Invalid appearance or use rate for {name}")
        dependency = rule["requires"]
        if dependency and boards > float(rules[dependency]["boards20"]):
            raise ValueError(f"{name} needs more {dependency} boards")
        if rule["kind"] not in VARIANTS:
            total += boards
    if total > 100:
        raise ValueError(f"Core targets need {total:g} slots per 20 levels, exceeding 100")


def load_plan():
    with (directory / "mechanic-plan.csv").open() as source:
        return {int(r["level"]): r["mechanics"].split() for r in csv.DictReader(source)}


def rate_at(rule, level, field="boards20"):
    if rule.get("mechanic") == "companion":
        length = 24 if level <= 24 else 26 if level <= 50 else 25 if level <= 100 else 20
        return 4 / length
    return float(rule[field]) / 20


def slot_shares(level, mechanics, rules):
    weights = {n: rate_at(r, level) for n, r in rules.items()
               if r["kind"] in {"card", "element", "obstacle", "floor"} and int(r["debut"]) <= level}
    remaining = sum(n in weights for n in mechanics)
    shares = {}
    while weights:
        scale = remaining / sum(weights.values())
        full = [n for n, weight in weights.items() if weight * scale >= 1]
        if not full:
            shares.update({n: weight * scale for n, weight in weights.items()})
            break
        for n in full:
            shares[n] = 1
            remaining -= 1
            del weights[n]
    return shares


def board_sizes():
    path = directory.parents[1] / "assets/puzzles/elements.json"
    with path.open() as source:
        puzzles = json.load(source)["puzzles"]
    return {int(p["id"]): (len(p["board"]), len(re.sub(r"#[0-9]+", "#", p["board"][0])))
            for p in puzzles}


@lru_cache(maxsize=1024)
def feasible_mix(options, slots, need_element, need_obstacle):
    @lru_cache(None)
    def totals(index, left, element, obstacle, growth, numbered):
        if not left:
            valid = not (element or obstacle or any(o[3] for o in options[index:]))
            return int(valid), (0,) * (len(options) - index)
        if len(options) - index < left:
            return 0, (0,) * (len(options) - index)
        name, kind, rate, fixed, prerequisite = options[index]
        without, a = (0, (0,) * (len(options) - index - 1)) if fixed else totals(
            index + 1, left, element, obstacle, growth, numbered)
        combined = growth | {name} if name in CONTAMINANTS or name in SPREADERS else growth
        if conflicts(combined) or prerequisite and not numbered:
            return without, (0, *a)
        with_it, b = totals(index + 1, left - 1, element and kind != "element",
                            obstacle and kind != "obstacle", combined,
                            numbered or name == "numbered")
        weight = rate / (1 - rate) if rate < 1 else 1
        return (without + weight * with_it,
                (weight * with_it, *(x + weight * y for x, y in zip(a, b))))

    total, mass = totals(0, slots, need_element, need_obstacle, frozenset(), False)
    if not total:
        raise ValueError("No feasible mix for the scheduled supply and footprint")
    return {option[0]: value / total for option, value in zip(options, mass)}


def campaign_shares(rows, level, rules, sizes, ranks, factors=None):
    row = rows[level]
    core = {n: rule for n, rule in rules.items()
            if rule["kind"] in {"card", "element", "obstacle", "floor"} and int(rule["debut"]) <= level}
    fixed = {rules[n]["requires"] for n in row if n in rules and rules[n].get("requires")}
    if any(level - debut in (0, 1) for debut in ranks.values()):
        fixed.add("numbered")
    excluded = FULL_SIZE & rules.keys() if level in sizes and sizes[level] != (8, 8) else set()
    required, unlocked, unavailable = availability(rows, level, fixed, excluded, rules)
    available = unlocked - unavailable
    options = tuple((n, core[n]["kind"], rate_at(core[n], level), n in required, core[n]["requires"])
                    for n in sorted(core.keys() & available, key=lambda k: (k != "numbered", k)))
    if factors:
        options = tuple((n, kind, rate * factors[n] / (1 - rate + rate * factors[n]), fixed, parent)
                        if n in factors else (n, kind, rate, fixed, parent)
                        for n, kind, rate, fixed, parent in options)
    shares = dict.fromkeys(core, 0.0)
    try:
        shares.update(feasible_mix(options, len(core.keys() & set(row)), level >= 11,
                                   level >= 13 and not terrain_obstacle(level, row)))
    except ValueError as error:
        raise ValueError(f"Level {level}: {error}") from error
    for name in unlocked:
        rule = rules[name]
        if rule["kind"] in VARIANTS:
            parent = rule["requires"]
            if name in required:
                shares[name] = 1
            elif parent:
                shares[name] = (min(1, rate_at(rule, level) / rate_at(rules[parent], level))
                                if parent in row else 0)
    return shares


def practice_limit(name, rules):
    if name == "scroll" and "gilding" in rules:
        return 8 + max(0, int(rules["gilding"]["debut"]) - int(rules[name]["debut"]) - 2)
    return 8


def distribution(rows, rules, sizes, ranks, window=None):
    included = set(rows if window is None else window)
    practice = {}
    for name, rule in sorted(rules.items(), key=lambda pair: -int(pair[1]["debut"])):
        if rule["kind"] in {"obstacle", "floor"}:
            start = int(rule["debut"])
            levels = range(start, start + 25)
            if included.intersection(levels):
                practice[name] = [i for i in levels if i in rows]
                included.update(practice[name])
    factors = {i: {} for i in included}
    pools = {i: campaign_shares(rows, i, rules, sizes, ranks) for i in included}
    for _ in range(160):
        changed = False
        for name, levels in practice.items():
            if not levels:
                continue
            values = [min(1, pools[i][name]) for i in levels]
            lower = max(0, 6 - (25 - len(levels)))
            upper = practice_limit(name, rules)
            total = sum(values)
            target = max(lower, min(total, upper))
            if abs(total - target) < 1e-6:
                continue
            low, high = 1e-7, 1e7
            for _ in range(40):
                ratio = (low * high) ** 0.5
                if sum(v * ratio / (1 - v + v * ratio) for v in values) < target:
                    low = ratio
                else:
                    high = ratio
            for i in levels:
                factors[i][name] = factors[i].get(name, 1) * ratio
                pools[i] = campaign_shares(rows, i, rules, sizes, ranks, factors[i])
            changed = True
        if not changed:
            return pools
    raise ValueError("No convergent practice distribution for the available boards")


def priority(rows, name, level, rule):
    rate = rate_at(rule, level)
    debt = 0
    for i in range(int(rule["debut"]), level):
        debt = max(0, debt + rate_at(rule, i) - int(name in rows.get(i, ())))
    limit = min(1, float(rule["boards20"]) * 0.75)
    due = debt + rate
    lead = len(CONTAMINANTS) - 1 if name in CONTAMINANTS else 1
    if due + lead * rate > min(2, rate * 15) + 1e-8:
        return 10 + due / min(2, rate * 15)
    return min(1.5, due) / limit


def paced_draw(rows, level, rules, required, eligible, variants, slots, rng, mix=False):
    scores = {}
    previous = set(rows.get(level - 1, ()))
    sizes, ranks = (board_sizes(), rank_schedule()) if mix else ({}, {})
    prior = {i: row for i, row in rows.items() if i < level}
    window = [i for i in range(max(1, level - 19), level) if i in prior]
    pools = distribution(prior, rules, sizes, ranks, window) if mix else {}
    history = [(i, prior[i], pools[i] if mix else slot_shares(i, prior[i], rules))
               for i in window]
    for m in sorted(set(eligible) | variants):
        score = priority(rows, m, level, rules[m])
        recent = sum((m in row) - shares.get(m, rate_at(rules[m], i))
                     for i, row, shares in history
                     if i >= int(rules[m]["debut"]))
        if score < 10:
            score -= max(-1, min(1, recent * 0.25))
            if m in previous:
                score -= 0.5
            elif all(m not in row for _, row, _ in history[-4:]):
                score += 0.25
        scores[m] = score + rng.random() * 0.1
    seen = {goal_mix(row, rules) for row in prior.values()} if mix else set()
    options = []
    for numbered in (False, True):
        if "numbered" in required and not numbered:
            continue
        if numbered and "numbered" not in required and "numbered" not in eligible:
            continue
        selected = ["numbered"] if numbered and "numbered" not in required else []
        target = slots + int(mix and level >= 25 and bool(selected))
        pool = [m for m in eligible if m != "numbered" and
                (not rules[m]["requires"] or rules[m]["requires"] in required.union(selected))]
        pool.sort(key=scores.get, reverse=True)
        slide = mix and "slide" in variants and scores["slide"] >= 0.5
        if mix:
            needed = {"element"}
            if not slide and not terrain_obstacle(level, required):
                needed.add("obstacle")
            for kind in sorted(needed):
                if any(rules[m]["kind"] == kind for m in required.union(selected)):
                    continue
                pick = next((m for m in pool if rules[m]["kind"] == kind and
                             not conflicts(required.union(selected, {m}))), None)
                if pick is not None:
                    selected.append(pick)
            if not all(any(rules[m]["kind"] == k for m in required.union(selected))
                       for k in needed):
                continue
        for m in pool:
            if len(selected) >= target:
                break
            if m in selected or conflicts(required.union(selected, {m})):
                continue
            selected.append(m)
        if len(selected) != target or conflicts(required.union(selected)):
            continue
        core = required.union(selected)
        if mix and goal_mix(core, rules) in seen:
            fixed = set(selected).intersection({"numbered"})
            base = required.union(fixed)
            alternatives = (
                extra for extra in combinations([m for m in pool if m not in fixed], target - len(fixed))
                if needed <= {rules[m]["kind"] for m in base.union(extra)}
                and not conflicts(base.union(extra))
                and goal_mix(base.union(extra), rules) not in seen
            )
            best = max(alternatives, key=lambda group: sum(scores[m] for m in group), default=None)
            if best is not None:
                selected = sorted(fixed) + list(best)
                core = required.union(selected)
        extras = [m for m in sorted(variants) if scores[m] >= 0.5 and
                  (not rules[m]["requires"] or rules[m]["requires"] in core)]
        if slide and not terrain_obstacle(level, core) and not any(rules[m]["kind"] == "obstacle" for m in core):
            extras = ["slide"]
        elif extras:
            extras = [max(extras, key=scores.get)]
        benefit = sum(scores[m] for m in selected)
        options.append((mix and goal_mix(core, rules) not in seen, benefit, selected + extras))
    if not options:
        raise ValueError("No feasible combination with the required supply")
    return max(options)[-1]


def rotation(rows, level, size, fixed, unavailable, rng, rules=None):
    mix = rules is None and level >= 13
    if rules is None:
        rules = registry()
        ranks = rank_schedule()
        if chapter_opener(level) or "companion" in rows.get(level, ()):
            fixed = [*fixed, "companion"]
        if any(level - debut in (0, 1) for debut in ranks.values()):
            fixed = [*fixed, "numbered"]
    required, unlocked, unavailable = availability(rows, level, fixed, unavailable, rules)
    if mix and level >= 25:
        if level in rows:
            unavailable = unavailable | reserved_practice(rows, level, rules)
        debut = introduction(level, rules, ranks)
        planned = goal_count(rows[level], rules) if level in rows else None
        if size is None:
            if debut or planned is None:
                size = next_goal_count(rows, level, rules, ranks)
            else:
                size = max(4, planned)
        if debut:
            if size != 3:
                raise ValueError("An introduction needs three goals")
        elif size not in GOAL_WEIGHTS:
            raise ValueError("An ordinary deal needs four to seven goals")
        elif planned is not None and planned < 4 and size == 4:
            if not pip_fallback(rows, level, rules):
                raise ValueError("Unused family combination before a suit goal")
            size = planned
    return draw_available(rows, level, size, required, unlocked, unavailable, rng, rules, mix)


def availability(rows, level, fixed, unavailable, rules):
    debuts = {m: int(rule["debut"]) for m, rule in rules.items()}
    unlocked = {m for m, start in debuts.items() if start <= level}
    required = set(fixed)
    new = {name for name in unlocked if debuts[name] == level}
    if scheduled_lesson(level, rank_schedule()):
        unavailable = unavailable | ((CONTAMINANTS | SPREADERS) & unlocked)
    elif new:
        unavailable = unavailable | {
            name for name in (CONTAMINANTS | SPREADERS) & unlocked if new != {name}
        }
    if 13 <= level <= 20 and "scroll" in rows.get(level, ()):
        required.add("scroll")
    for m in sorted(unlocked):
        start = debuts[m]
        age = level - start
        if rules[m]["kind"] == "arcana" and age != 0:
            unlocked.remove(m)
            continue
        if rules[m]["kind"] == "layout" and age != 0:
            if m in fixed or m in rows.get(level, ()) and m not in unavailable:
                required.add(m)
            else:
                unlocked.remove(m)
            continue
        if (rules[m]["kind"] == "element" or m == "iron") and age >= 20:
            history = range(level - 19, level)
            if all(i in rows and m not in rows[i] for i in history):
                required.add(m)
        practice = 2 if m == "gilding" and start == 21 else 1
        if age in (0, practice):
            required.add(m)
        if rules[m]["kind"] != "layout" and age in (15, 24):
            count = sum(m in rows.get(start + i, ()) for i in range(age))
            if count < (3 if age == 15 else 4):
                required.add(m)
        if rules[m]["kind"] in {"obstacle", "floor"} and age < 25:
            seen = [i for i in range(age) if m in rows.get(start + i, ())]
            if m not in required and len(seen) >= practice_limit(m, rules):
                unlocked.remove(m)
                continue
            if len(seen) + (24 - age) < 6:
                required.add(m)
            if age in (15, 24) and not any(i >= (8 if age == 15 else 16) for i in seen):
                required.add(m)
    required.update({
        rules[m]["requires"] for m in required if m in rules and rules[m]["requires"]
    })
    if "companion" in required:
        unavailable = unavailable | (COMPANION_EXCLUSIONS & rules.keys())
    invalid = (required - unlocked) | (required & unavailable) | (unavailable - debuts.keys())
    if invalid:
        raise ValueError(f"Unavailable required mechanics: {sorted(invalid)}")
    return required, unlocked, unavailable


def draw_available(rows, level, size, required, unlocked, unavailable, rng, rules, mix):
    variants = {m for m in unlocked if rules[m]["kind"] in VARIANTS}
    outside = variants | {m for m in unlocked if rules[m]["kind"] == "arcana"}
    if mix and level >= 25:
        outside.add("numbered")
    core_required = required - outside
    eligible = sorted(
        m for m in unlocked - required - unavailable - variants
        if rules[m]["requires"] not in unavailable
    )
    if size is None:
        target = len(set(rows[level]) - outside) if level in rows else 5
        size = min(len(eligible) + len(core_required), max(len(core_required), target))
    if not 0 <= size - len(core_required) <= len(eligible):
        raise ValueError("Slot count conflicts with required or available mechanics")
    slots = size - len(core_required)
    return sorted(required), paced_draw(
        rows, level, rules, required, eligible, variants - required - unavailable, slots, rng, mix
    )


def check_quantities(catalog=None):
    command = ["dart", str(directory.parents[1] / "bin/check_goals.dart")]
    if catalog is not None:
        command.append(str(Path(catalog).resolve()))
    result = subprocess.run(command, cwd=directory.parents[1], capture_output=True, text=True)
    if result.returncode:
        raise SystemExit(result.stderr.strip() or "Goal quantity validation failed")


def main():
    parser = argparse.ArgumentParser(description="Plan a campaign deal with the scheduled goal count.")
    parser.add_argument("level", type=int, nargs="?")
    parser.add_argument("--check-goals", type=Path, metavar="CATALOG", help="Validate a complete candidate catalog at every pace")
    parser.add_argument("--count", type=int, help="Goal count including any companion from 025")
    parser.add_argument("--seed", type=int)
    parser.add_argument("--fixed", nargs="*", default=[])
    parser.add_argument("--exclude", nargs="*", default=[])
    args = parser.parse_args()
    if args.check_goals is not None:
        if args.level is not None:
            parser.error("Check the candidate separately from drawing a level")
        check_quantities(args.check_goals)
        return
    if args.level is None or args.seed is None:
        parser.error("A level and --seed are required for a draw")
    check_quantities()
    rows = load_plan()
    if not 1 <= args.level <= len(rows) + 1:
        parser.error("Choose an existing level or the next campaign level")
    try:
        required, chosen = rotation(rows, args.level, args.count, args.fixed,
                                    set(args.exclude), random.Random(args.seed))
    except ValueError as error:
        parser.error(str(error))
    rules = registry()
    if args.level >= 25:
        count = goal_count(required + chosen, rules)
        fallback = 0 if introduction(args.level, rules, rank_schedule()) else max(0, 4 - count)
        print("Goals", count + fallback)
        if fallback:
            print("Suit goals", fallback)
    for label, names in (("Required", required), ("Drawn", chosen)):
        print(label, *(m for m in names if rules[m]["kind"] not in VARIANTS))
        print(label, "variants", *(m for m in names if rules[m]["kind"] in VARIANTS))
    if "numbered" in required + chosen:
        ranks = rank_schedule()
        print("Rank limit", max(rank for rank, debut in ranks.items() if debut <= args.level))


if __name__ == "__main__":
    main()
