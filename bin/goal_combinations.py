import csv
import json
import sys

from bin.mechanic_rotation import (
    board_sizes, candidates, check_quantities, directory, goal_mix, load_plan,
    pip_fallback, registry, reserved_practice,
)


def review(plan, sizes, rules):
    history = {}
    seen = set()
    for level in range(1, len(plan) + 1):
        row = plan[level]
        current = goal_mix(row, rules)
        count = unused = 0
        present = False
        excluded = reserved_practice(plan, level, rules)
        for group in candidates(history, level, row, sizes[level], rules, excluded=excluded):
            count += 1
            unused += group not in seen
            present |= group == current
        yield level, count, unused, present, current in seen
        seen.add(current)
        history[level] = row


if __name__ == "__main__":
    check_quantities()
    output = csv.writer(sys.stdout, lineterminator="\n")
    output.writerow(["level", "candidate_sets", "unused_sets", "current_allowed", "repeat"])
    plan, rules = load_plan(), registry()
    puzzles = json.loads((directory.parents[1] / "assets/puzzles/elements.json").read_text())["puzzles"]
    if len(plan) != len(puzzles):
        raise SystemExit("The mechanic plan must cover every puzzle")
    failures = []
    for level, count, unused, present, repeat in review(plan, board_sizes(), rules):
        output.writerow([f"{level:03}", count, unused, present, repeat])
        if not present:
            failures.append(f"{level:03}: ineligible goal mix")
        if repeat and unused:
            failures.append(f"{level:03}: repeat with {unused} unused alternatives")
        if level >= 13 and set(puzzles[level - 1]["goals"]).intersection("COWS"):
            if not pip_fallback(plan, level, rules) or level < 25 and unused:
                failures.append(f"{level:03}: unused family before suit fallback")
    if failures:
        raise SystemExit("\n".join(failures))
