import argparse
import csv
import random
from pathlib import Path


def draw(pool, count, rng):
    remaining = list(dict.fromkeys(pool))
    if not 0 <= count <= len(remaining):
        raise ValueError(f"Cannot draw {count} mechanics from {len(remaining)} choices")
    result = []
    for _ in range(count):
        result.append(remaining.pop(rng.randrange(len(remaining))))
    return result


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
    return rules


VARIANTS = {"fixed_variant", "card_variant"}


def rotation(rows, level, size, fixed, unavailable, rng, rules=None):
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
        if rules[m]["kind"] == "layout" and age != 0:
            if m in fixed or m in rows.get(level, ()) and m not in unavailable:
                required.add(m)
            else:
                unlocked.remove(m)
            continue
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
    chosen = []
    slots = size - len(core_required)
    if "numbered" in eligible:
        independent = [m for m in eligible if not rules[m]["requires"]]
        if rng.randrange(len(independent)) < slots:
            chosen.append("numbered")
        eligible.remove("numbered")
    pool = [m for m in eligible if not rules[m]["requires"] or
            rules[m]["requires"] in required.union(chosen)]
    open_slots = slots - len(chosen)
    chosen.extend(draw(pool, open_slots, rng))
    for m in sorted(variants - required - unavailable):
        dependency = rules[m]["requires"]
        if dependency and dependency not in required.union(chosen):
            continue
        if open_slots and rng.randrange(len(pool)) < open_slots:
            chosen.append(m)
    return sorted(required), chosen


def main():
    parser = argparse.ArgumentParser(description="Draw a fixed campaign board's open slots.")
    parser.add_argument("level", type=int)
    parser.add_argument("--count", type=int)
    parser.add_argument("--seed", type=int, required=True)
    parser.add_argument("--fixed", nargs="*", default=[])
    parser.add_argument("--exclude", nargs="*", default=[])
    args = parser.parse_args()
    report = directory / "mechanic-plan.csv"
    with report.open() as source:
        rows = {int(r["level"]): r["mechanics"].split() for r in csv.DictReader(source)}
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
