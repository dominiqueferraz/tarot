import csv
import sys
from collections import Counter, defaultdict
from itertools import groupby
from statistics import fmean as mean


def counts(field):
    return Counter({k: int(v) for k, v in (x.split("=") for x in field.split())})


def concentration(values):
    if not values:
        return 0
    return max(values.values()) / sum(values.values())


def summary(rows):
    free = sum(r["free"] for r in rows)
    combos = sum(r["combos"] for r in rows)
    triggers = Counter()
    progress = Counter()
    actions = set()
    goals = set()
    for r in rows:
        actions.update(r["actions"])
        triggers.update(r["triggers"])
        progress.update(r["progress"])
        if r["firstGoal"]:
            goals.add(r["firstGoal"])
    return dict(
        rank_unfinished=mean(bool(r["missingRanks"]) for r in rows),
        chain_and_rank_unfinished=mean(
            r["big"] > 0 and bool(r["missingRanks"]) for r in rows
        ),
        clear=mean(r["stars"] > 0 for r in rows),
        combo=mean(r["combos"] > 0 for r in rows),
        three_waves=mean(r["big"] > 0 for r in rows),
        combo_units_per_level=sum(r["comboUnits"] for r in rows) / len(rows),
        other_units_per_level=sum(r["otherUnits"] for r in rows) / len(rows),
        productive_combos_per_level=sum(r["productive"] for r in rows) / len(rows),
        other_turns_per_level=(free - combos) / len(rows),
        built_requested_rank=mean(r["builtRequestedRank"] for r in rows),
        productive_combo=mean(r["productive"] > 0 for r in rows),
        combos_per_level=combos / len(rows),
        combos_per_turn=combos / free if free else 0,
        peak_waves=mean(r["peak"] for r in rows),
        first_five=mean(0 < r["first"] <= 5 for r in rows),
        ten_quiet_turns=mean(r["longestDry"] >= 10 for r in rows),
        multi_goal_turns=sum(r["multi"] for r in rows) / free if free else 0,
        multiple_options=sum(r["choices"] for r in rows) / free if free else 0,
        stalled=mean(r["stalled"] >= 3 for r in rows),
        stalled_win=mean(r["stalled"] >= 3 and r["stars"] > 0 for r in rows),
        near_limit_win=mean(
            r["stars"] > 0 and r["limit"] - r["moves"] <= 2 for r in rows
        ),
        actions=len(actions),
        trigger_types=len(triggers),
        trigger_share=concentration(triggers),
        progress_share=concentration(progress),
        first_goal_sets=len(goals),
        footprints=len({r["size"] for r in rows}),
        no_combo=not combos,
        no_three_waves=not any(r["big"] for r in rows),
        all_losses=not any(r["stars"] for r in rows),
    )


def windows(source):
    groups = defaultdict(list)
    for (persona, seed), records in groupby(source, lambda r: (r["persona"], r["seed"])):
        rows = list(records)
        end = 30 if persona == "beginner" else 160
        if [int(r["level"]) for r in rows] != list(range(1, end + 1)):
            raise ValueError(f"Incomplete journey for {persona} seed {seed}")
        for r in rows:
            for key in ("actions", "triggers", "progress"):
                r[key] = counts(r[key])
            for key in ("free", "combos", "stars", "big", "productive", "first",
                        "peak", "longestDry", "multi", "choices", "stalled",
                        "moves", "limit", "comboUnits", "otherUnits", "builtRequestedRank"):
                r[key] = int(r[key])
        for width in (1, 5, 10, 20):
            for start in range(end + 1 - width):
                groups[persona, width, start + 1].append(summary(rows[start:start + width]))
    for (persona, width, start), samples in groups.items():
        yield dict(persona=persona, levels=width, start=start, end=start + width - 1,
                   journeys=len(samples), **{
                       key: round(mean(s[key] for s in samples), 5) for key in samples[0]
                   })


if __name__ == "__main__":
    writer = None
    for row in windows(csv.DictReader(sys.stdin)):
        if writer is None:
            writer = csv.DictWriter(sys.stdout, fieldnames=row)
            writer.writeheader()
        writer.writerow(row)
