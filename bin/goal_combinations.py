import csv
import sys

from bin.mechanic_rotation import board_sizes, candidates, goal_mix, load_plan, registry


def review(plan, sizes, rules):
    history = {}
    seen = set()
    for level in range(1, len(plan) + 1):
        row = plan[level]
        current = goal_mix(row, rules)
        count = unused = 0
        present = False
        for group in candidates(history, level, row, sizes[level], rules):
            count += 1
            unused += group not in seen
            present |= group == current
        yield level, count, unused, present, current in seen
        seen.add(current)
        history[level] = row


if __name__ == "__main__":
    output = csv.writer(sys.stdout, lineterminator="\n")
    output.writerow(["level", "candidate_sets", "unused_sets", "current_allowed", "repeat"])
    for level, *values in review(load_plan(), board_sizes(), registry()):
        output.writerow([f"{level:03}", *values])
