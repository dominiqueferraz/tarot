import csv
from pathlib import Path

from bin.mechanic_rotation import directory, load_plan, registry


REFERENCE_END = 220


def targets():
    rules = registry()
    with (directory / "ranks.csv").open() as source:
        for row in csv.DictReader(source):
            name = "rank" + row["rank"]
            boards = rules["numbered"]["boards20"]
            if not 0 < float(row["uses20"]) <= float(boards):
                raise ValueError(f"Invalid use rate for {name}")
            rules[name] = dict(row, kind="rank", boards20=boards)
    with (directory / "actions.csv").open() as source:
        for row in csv.DictReader(source):
            name = row["action"]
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


def trajectory(plan, observations, name, rule):
    start = int(rule["debut"])
    offer = "numbered" if rule["kind"] == "rank" else name
    board_rate, use_rate = float(rule["boards20"]) / 20, float(rule["uses20"]) / 20
    boards = uses = wins = board_gap = use_gap = 0
    for level in range(start, len(plan) + 1):
        attempts, used, won = observations[level]
        placed = int(rule["kind"] == "action" or offer in plan[level])
        share = used.get(name, 0) / attempts
        if share and not placed:
            raise ValueError(f"Unplanned {name} use at {level}")
        boards += placed
        uses += share
        wins += won.get(name, 0) / attempts
        age = level - start + 1
        board_gap = max(0, board_gap + board_rate - placed)
        use_gap = max(0, use_gap + use_rate - share)
        yield dict(entity=name, level=level, offered=placed, players=used.get(name, 0),
                   winning_players=won.get(name, 0), attempts=attempts,
                   boards=boards, expected_boards=age * board_rate,
                   uses=uses, expected_uses=age * use_rate, winning_uses=wins,
                   board_gap=board_gap, use_gap=use_gap)


def review(board_gap, use_gap, rule):
    board_limit = min(2, float(rule["boards20"]) * 0.75)
    use_limit = min(2, float(rule["uses20"]) * 0.75)
    if board_gap > board_limit + 1e-8:
        return "offer more"
    if use_gap > use_limit + 1e-8:
        return "improve use"
    return "on pace"


def audit(plan, observations, rules, report):
    failures = {}
    writer = None
    for name, rule in rules.items():
        if rule["kind"] == "arcana":
            continue
        boards = uses = 0
        for row in trajectory(plan, observations, name, rule):
            row["review"] = review(row["board_gap"], row["use_gap"], rule)
            row["extension"] = ""
            if row["level"] > REFERENCE_END:
                boards = max(0, boards + float(rule["boards20"]) / 20 - row["offered"])
                uses = max(0, uses + float(rule["uses20"]) / 20 - row["players"] / row["attempts"])
                row["extension"] = review(boards, uses, rule)
                if row["extension"] != "on pace":
                    failures.setdefault(name, f"{name} at {row['level']}: {row['extension']}")
            if writer is None:
                writer = csv.DictWriter(report, fieldnames=row.keys(), lineterminator="\n")
                writer.writeheader()
            writer.writerow({k: round(v, 5) if isinstance(v, float) else v for k, v in row.items()})
    return list(failures.values())


def main():
    plan, rules = load_plan(), targets()
    observations = samples(Path("build/element-use.csv"), plan, rules)
    with Path("build/mechanic-balance.csv").open("w", newline="") as output:
        failures = audit(plan, observations, rules, output)
    if failures:
        raise SystemExit("Mechanic pacing failed: " + ", ".join(failures))


if __name__ == "__main__":
    main()
