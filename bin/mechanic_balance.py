import argparse
import csv
from collections import deque
from pathlib import Path

from bin.mechanic_rotation import board_sizes, distribution, rank_schedule
from bin.mechanic_rotation import directory, load_plan, rate_at, registry, slot_shares


def targets():
    rules = registry()
    for rank, debut in rank_schedule().items():
        rules[f"rank{rank}"] = dict(kind="rank", debut=debut)
    with (directory / "actions.csv").open() as source:
        for row in csv.DictReader(source):
            name = row["action"]
            if name == "spark" and not row["uses20"]:
                rules[name] = dict(row, kind="shared_action", boards20=20, uses20=0)
                continue
            if name in rules or not 0 < float(row["uses20"]) <= 20:
                raise ValueError(f"Invalid action target for {name}")
            rules[name] = dict(row, kind="action", boards20=20)
    return rules


def counts(field):
    return {name: int(n) for name, n in (entry.split("=") for entry in field.split())}


def samples(path, plan, rules):
    result = {}
    with path.open() as source:
        for row in csv.DictReader(source):
            level = int(row["level"])
            attempts, wins = int(row["attempts"]), int(row["wins"])
            used, won = counts(row["used"]), counts(row["winning_uses"])
            if level != len(result) + 1 or not 0 <= wins <= attempts or not attempts:
                raise ValueError(f"Invalid campaign sample at {level}")
            for name in used.keys() | won.keys():
                if name not in rules or level < int(rules[name]["debut"]):
                    raise ValueError(f"Unregistered use of {name} at {level}")
                hits, clears = used.get(name, 0), won.get(name, 0)
                if not (0 <= clears <= wins and 0 <= hits - clears <= attempts - wins):
                    raise ValueError(f"Invalid use count for {name} at {level}")
            result[level] = attempts, used, won
    if result.keys() != plan.keys():
        raise ValueError("Usage must cover the entire plan")
    return result


def trajectory(plan, observations, name, rule, shares=None):
    start = int(rule["debut"])
    window = deque(maxlen=20)
    expected_boards = expected_uses = 0
    boards = uses = wins = board_gap = use_gap = 0
    for level in range(start, len(plan) + 1):
        attempts, used, won = observations[level] if observations is not None else (0, {}, {})
        placed = int(rule["kind"] in {"action", "shared_action"} or name in plan[level])
        share = used.get(name, 0) / attempts if attempts else 0
        refill = rule["kind"] == "card_variant" and "numbered" in plan[level]
        if share and not (placed or refill):
            raise ValueError(f"Unplanned {name} use at {level}")
        boards += placed
        uses += share
        wins += won.get(name, 0) / attempts if attempts else 0
        board_rate = rate_at(rule, level)
        use_rate = rate_at(rule, level, "uses20") if observations is not None else 0
        expected_boards += board_rate
        expected_uses += use_rate
        pool_rate = shares[level].get(name, board_rate) if shares else board_rate
        window.append((placed, share, board_rate, use_rate, pool_rate))
        offers, activity, target, use_target, pool_target = map(sum, zip(*window))
        board_gap = max(0, board_gap + board_rate - placed)
        use_gap = max(0, use_gap + use_rate - share)
        yield dict(entity=name, level=level, offered=placed, players=used.get(name, 0),
                   winning_players=won.get(name, 0), attempts=attempts,
                   boards=boards, expected_boards=expected_boards,
                   uses=uses, expected_uses=expected_uses, winning_uses=wins,
                   board_gap=board_gap, use_gap=use_gap,
                   window_start=level - len(window) + 1, window_levels=len(window),
                   offer_pct=100 * offers / len(window), use_pct=100 * activity / len(window),
                   pool_target_pct=100 * pool_target / len(window),
                   offer_delta=offers - pool_target,
                   target_pct=100 * target / len(window), use_target_pct=100 * use_target / len(window))


def review(board_gap, use_gap, rule):
    board_limit = min(2, float(rule["boards20"]) * 0.75)
    use_limit = min(2, float(rule["uses20"]) * 0.75)
    if board_gap > board_limit + 1e-8:
        return "offer more"
    if use_gap > use_limit + 1e-8:
        return "improve use"
    return "minimum met"


def rotation_baseline():
    with (directory / "rotation-baseline.csv").open() as source:
        rows = list(csv.DictReader(source))
    bounds = {row["mechanic"]: (float(row["minimum"]), float(row["maximum"])) for row in rows}
    expected = {name for name, rule in registry().items() if rule["kind"] != "arcana"}
    if len(rows) != len(bounds) or bounds.keys() != expected:
        raise ValueError("Review both rolling extremes for every rotating mechanic")
    return bounds


def audit(plan, observations, rules, report, *, baseline=None):
    failures = {}
    writer = None
    if "companion" in rules and "numbered" in rules:
        sizes, ranks = board_sizes(), rank_schedule()
        rotation = {n: r for n, r in rules.items() if r["kind"] not in {"action", "shared_action", "rank"}}
        shares = distribution(plan, rotation, sizes, ranks)
    else:
        shares = {i: slot_shares(i, row, rules) for i, row in plan.items()}
    for name, rule in rules.items():
        if rule["kind"] in {"arcana", "rank"}:
            continue
        for row in trajectory(plan, observations, name, rule, shares):
            row["review"] = review(row["board_gap"], row["use_gap"], rule)
            if rule["kind"] == "shared_action":
                row["use_target_pct"] = row["expected_uses"] = row["use_gap"] = ""
                row["review"] = "shared action"
            elif row["review"] != "minimum met":
                failures.setdefault(name, f"{name} at {row['level']}: {row['review']}")
            delta = round(row["offer_delta"], 5)
            if baseline is not None and rule["kind"] not in {"action", "shared_action"}:
                low, high = baseline[name]
                if not low <= delta <= high:
                    issue = "excess" if delta > high else "shortfall"
                    span = f"{row['window_start']:03}–{row['level']:03}"
                    failures.setdefault((name, issue), f"{name} on {span}: {issue} ({delta:+g})")
                    if row["review"] == "minimum met":
                        row["review"] = issue
            row["distribution"] = ("above pool" if delta > 0 else "below pool" if delta < 0
                                   else "at pool")
            if rule["kind"] == "shared_action":
                row["distribution"] = ""
            if observations is None:
                row = {k: v for k, v in row.items()
                       if "use" not in k and k not in {"players", "winning_players", "attempts"}}
            if writer is None:
                writer = csv.DictWriter(report, fieldnames=row.keys(), lineterminator="\n")
                writer.writeheader()
            writer.writerow({k: round(v, 5) if isinstance(v, float) else v for k, v in row.items()})
    return list(failures.values())


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--plan", action="store_true", help="Check availability without simulated play")
    args = parser.parse_args()
    plan = load_plan()
    build = Path("build")
    build.mkdir(exist_ok=True)
    baseline = rotation_baseline()
    with (build / "mechanic-offers.csv").open("w", newline="") as output:
        issues = audit(plan, None, registry(), output, baseline=baseline)
    if issues:
        raise SystemExit("Mechanic availability failed: " + ", ".join(issues))
    if args.plan:
        return
    rules = targets()
    observations = samples(build / "element-use.csv", plan, rules)
    with (build / "mechanic-balance.csv").open("w", newline="") as output:
        failures = audit(plan, observations, rules, output, baseline=baseline)
    if failures:
        raise SystemExit("Simulated usage failed: " + ", ".join(failures))


if __name__ == "__main__":
    main()
