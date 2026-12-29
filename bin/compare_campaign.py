import argparse
import csv
import json
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def sample(root, pairs, dart):
    source = (ROOT / "test/campaign_sample.dart").read_text()
    imports = (root / "test").as_uri()
    for name in ("blind_calibration", "blind_player", "campaign_targets"):
        source = source.replace(f"'{name}.dart'", f"'{imports}/{name}.dart'")
    packages = root / ".dart_tool/package_config.json"
    with tempfile.TemporaryDirectory() as scratch:
        path = Path(scratch) / "sample.dart"
        path.write_text(source)
        output = subprocess.check_output(
            [dart, f"--packages={packages}", path, str(pairs)], cwd=root, text=True
        )
    data = json.loads(output)
    data["revision"] = subprocess.check_output(
        ["git", "describe", "--always", "--dirty"], cwd=root, text=True
    ).strip()
    return data


def baseline(path, pairs, dart, save):
    if path.is_file():
        if save:
            raise ValueError("Use --save-baseline with a checkout")
        return json.loads(path.read_text())
    data = sample(path, pairs, dart)
    if save:
        with save.open("x") as stream:
            json.dump(data, stream, separators=(",", ":"))
    return data


def summary(counter):
    return " ".join(f"{k}={v}" for k, v in counter.most_common())


def compare(before, after):
    old, new = before["players"], after["players"]
    if not old or old.keys() != new.keys():
        raise ValueError("Different player cohorts")
    levels = sorted(set(before["levels"]) | set(after["levels"]))
    for level in levels:
        counts = Counter()
        goals = Counter()
        persistent = Counter()
        shifted = Counter()
        for seed, baseline in old.items():
            a = baseline.get(level)
            b = new[seed].get(level)
            if not a or not b or "error" in a or "error" in b:
                counts["unpaired"] += 1
                continue
            if a["supply"] != b["supply"]:
                raise ValueError(f"Different refill draws at {level} for player {seed}")
            counts["pace_changed"] += a["pace"] != b["pace"]
            if a["won"] and not b["won"]:
                counts["lost"] += 1
                goals.update(b["left"])
            elif b["won"] and not a["won"]:
                counts["gained"] += 1
            elif a["won"]:
                counts["both_won"] += 1
            else:
                counts["both_lost"] += 1
                persistent.update(k for k in b["left"] if k in a["left"])
                shifted.update(k for k in b["left"] if k not in a["left"])
        yield [level, len(old) - counts["unpaired"], counts["both_won"], counts["both_lost"],
               counts["lost"], counts["gained"], counts["gained"] - counts["lost"],
               counts["pace_changed"], counts["unpaired"],
               summary(goals), summary(persistent), summary(shifted)]


def main():
    parser = argparse.ArgumentParser(description="Compare first attempts with matched decision and refill seeds")
    parser.add_argument("baseline", type=Path, help="Baseline checkout or saved JSON sample")
    parser.add_argument("--save-baseline", type=Path, help="Save the baseline sample for reuse")
    parser.add_argument("--pairs", type=int, default=16, help="Players per cohort")
    parser.add_argument("--dart", default="dart")
    args = parser.parse_args()
    before = baseline(args.baseline.resolve(), args.pairs, args.dart, args.save_baseline)
    after = sample(ROOT, args.pairs, args.dart)
    writer = csv.writer(sys.stdout)
    writer.writerow(["level", "matched", "both_won", "both_lost", "lost", "gained", "net",
                     "pace_changed", "unpaired", "unfinished_on_new_losses",
                     "still_unfinished_on_both_losses", "newly_unfinished_on_both_losses"])
    rows = list(compare(before, after))
    writer.writerows(rows)
    print(f"{sum(row[1] for row in rows)} matched, {sum(row[4] for row in rows)} lost, "
          f"{sum(row[5] for row in rows)} gained", file=sys.stderr)
    for run in [before, after]:
        print(f"Board version {run['version']} at {run['revision']}", file=sys.stderr)
        for seed, levels in run["players"].items():
            for level, outcome in levels.items():
                if "error" in outcome:
                    print(seed, level, outcome["error"], file=sys.stderr)
    if not rows or any(row[8] for row in rows):
        raise SystemExit("Incomplete comparison, inspect unpaired attempts")


if __name__ == "__main__":
    main()
