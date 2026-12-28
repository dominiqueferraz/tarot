import argparse
import csv
import random
from pathlib import Path


REFERENCE_END = 220
directory = Path(__file__).resolve().parents[1] / "docs/levels"


def rank_schedule():
    with (directory / "ranks.csv").open() as source:
        return {int(r["rank"]): int(r["debut"]) for r in csv.DictReader(source)}


def registry():
    with (directory / "mechanics.csv").open() as source:
        records = list(csv.DictReader(source))
    rules = {r["mechanic"]: r for r in records}
    if len(rules) != len(records):
        raise ValueError("Duplicate scheduled mechanic")
    validate_rates(rules)
    return rules


SPREADERS = {"mercury", "ink", "vine", "flower"}
VARIANTS = {"fixed_variant", "card_variant"}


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


def priority(rows, name, level, rule):
    rate = float(rule["boards20"]) / 20
    debt = 0
    for i in range(max(int(rule["debut"]), REFERENCE_END + 1 if level > REFERENCE_END else 1), level):
        debt = max(0, debt + rate - int(name in rows.get(i, ())))
    limit = min(1, float(rule["boards20"]) * 0.75)
    due = debt + rate
    if due + rate > min(2, rate * 15) + 1e-8:
        return 10 + due
    return min(1.5, due) / limit


def paced_draw(rows, level, rules, required, eligible, variants, slots, rng, mix=False):
    scores = {}
    previous = set(rows.get(level - 1, ()))
    for m in sorted(set(eligible) | variants):
        score = priority(rows, m, level, rules[m])
        scores[m] = score - (0.25 if m in previous else 0) + rng.random() * 0.1
    options = []
    for numbered in (False, True):
        if "numbered" in required and not numbered:
            continue
        if numbered and "numbered" not in required and "numbered" not in eligible:
            continue
        selected = ["numbered"] if numbered and "numbered" not in required else []
        pool = [m for m in eligible if m != "numbered" and
                (not rules[m]["requires"] or rules[m]["requires"] in required.union(selected))]
        pool.sort(key=scores.get, reverse=True)
        if mix:
            for kind in ("element", "obstacle"):
                if any(rules[m]["kind"] == kind for m in required.union(selected)):
                    continue
                pick = next((m for m in pool if rules[m]["kind"] == kind and
                             not (m in SPREADERS and SPREADERS & required.union(selected))), None)
                if pick is not None:
                    selected.append(pick)
            if not all(any(rules[m]["kind"] == k for m in required.union(selected))
                       for k in ("element", "obstacle")):
                continue
        for m in pool:
            if len(selected) >= slots:
                break
            if m in selected or (m in SPREADERS and SPREADERS & required.union(selected)):
                continue
            selected.append(m)
        if len(selected) != slots or len(SPREADERS & required.union(selected)) > 1:
            continue
        core = required.union(selected)
        extras = [m for m in sorted(variants) if scores[m] >= 0.5 and
                  (not rules[m]["requires"] or rules[m]["requires"] in core)]
        if extras:
            extras = [max(extras, key=scores.get)]
        benefit = sum(scores[m] for m in selected)
        options.append((benefit, selected + extras))
    if not options:
        raise ValueError("No feasible combination with the required supply")
    return max(options)[1]


def rotation(rows, level, size, fixed, unavailable, rng, rules=None):
    mix = rules is None and level >= 13
    if rules is None:
        rules = registry()
        if any(level - debut in (0, 1) for debut in rank_schedule().values()):
            fixed = [*fixed, "numbered"]
    debuts = {m: int(rule["debut"]) for m, rule in rules.items()}
    unlocked = {m for m, start in debuts.items() if start <= level}
    required = set(fixed)
    for m in sorted(unlocked):
        start = debuts[m]
        age = level - start
        if rules[m]["kind"] in {"layout", "arcana"} and age != 0 and not (rules[m]["kind"] == "arcana" and age == 1):
            if m in fixed or m in rows.get(level, ()) and m not in unavailable:
                required.add(m)
            else:
                unlocked.remove(m)
            continue
        if (rules[m]["kind"] == "element" or m == "iron") and age >= 20:
            history = range(level - 19, level)
            if all(i in rows and m not in rows[i] for i in history):
                required.add(m)
        if age in (0, 1):
            required.add(m)
        if rules[m]["kind"] != "layout" and age in (15, 24):
            count = sum(m in rows.get(start + i, ()) for i in range(age))
            if count < (3 if age == 15 else 4):
                required.add(m)
        if rules[m]["kind"] == "obstacle" and age < 25:
            seen = [i for i in range(age) if m in rows.get(start + i, ())]
            if m not in required and len(seen) >= 8:
                unlocked.remove(m)
                continue
            if len(seen) + (24 - age) < 6:
                required.add(m)
            if age in (15, 24) and not any(i >= (8 if age == 15 else 16) for i in seen):
                required.add(m)
    required.update({
        rules[m]["requires"] for m in required if m in rules and rules[m]["requires"]
    })
    invalid = (required - unlocked) | (required & unavailable) | (unavailable - debuts.keys())
    if invalid:
        raise ValueError(f"Unavailable required mechanics: {sorted(invalid)}")
    variants = {m for m in unlocked if rules[m]["kind"] in VARIANTS}
    core_required = required - variants
    eligible = sorted(
        m for m in unlocked - required - unavailable - variants
        if rules[m]["requires"] not in unavailable
    )
    if size is None:
        target = len(set(rows[level]) - variants) if level in rows else 5
        size = min(len(eligible) + len(core_required), max(len(core_required), target))
    if not 0 <= size - len(core_required) <= len(eligible):
        raise ValueError("Slot count conflicts with required or available mechanics")
    slots = size - len(core_required)
    return sorted(required), paced_draw(
        rows, level, rules, required, eligible, variants - required - unavailable, slots, rng, mix
    )


def main():
    parser = argparse.ArgumentParser(description="Draw a fixed campaign board's open slots.")
    parser.add_argument("level", type=int)
    parser.add_argument("--count", type=int)
    parser.add_argument("--seed", type=int, required=True)
    parser.add_argument("--fixed", nargs="*", default=[])
    parser.add_argument("--exclude", nargs="*", default=[])
    args = parser.parse_args()
    rows = load_plan()
    if not 1 <= args.level <= len(rows) + 1:
        parser.error("Choose an existing level or the next campaign level")
    try:
        required, chosen = rotation(rows, args.level, args.count, args.fixed,
                                    set(args.exclude), random.Random(args.seed))
    except ValueError as error:
        parser.error(str(error))
    rules = registry()
    for label, names in (("Required", required), ("Drawn", chosen)):
        print(label, *(m for m in names if rules[m]["kind"] not in VARIANTS))
        print(label, "variants", *(m for m in names if rules[m]["kind"] in VARIANTS))
    if "numbered" in required + chosen:
        ranks = rank_schedule()
        print("Rank limit", max(rank for rank, debut in ranks.items() if debut <= args.level))


if __name__ == "__main__":
    main()
