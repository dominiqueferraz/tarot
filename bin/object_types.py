import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DIRECTORY = ROOT / "docs/levels"


def read_objects():
    with (DIRECTORY / "objects.csv").open() as source:
        rows = list(csv.DictReader(source))
    objects = {row["object"]: row for row in rows}
    if len(rows) != len(objects):
        raise ValueError("Duplicate object")
    for name, row in objects.items():
        if (row["supply"] not in {"ordinary", "collectible", "batch", "parcel", "openingOnly"}
                or row["role"] not in {"ordinary", "contaminant", "spreader", "aid"}
                or row["footprint"] not in {"full", "any"}
                or row["companion"] not in {"yes", "no"}):
            raise ValueError(f"Invalid object policy for {name}")
    return objects


OBJECTS = read_objects()


def matching(field, value):
    return {name for name, row in OBJECTS.items() if row[field] == value}


FIELDS = {
    "family": "ObjectFamily", "removal": "Removal", "role": "ObjectRole",
    "border": "ShapeBorder", "interior": "ShapeInterior", "defense": "Defense",
    "stages": "Stages", "occupancy": "Occupancy", "mobility": "Mobility",
    "propagation": "Propagation", "reaction": "Reaction", "scoring": "Scoring",
    "target": "HitTarget", "supply": "SupplyKind",
}


def stage_source():
    with (DIRECTORY / "object-stages.csv").open() as source:
        rows = list(csv.DictReader(source))
    states = {row["tile"]: row for row in rows}
    if len(states) != len(rows):
        raise ValueError("Duplicate tile state")
    lines = ["extension _TileTransitions on ElementTile {"]
    for name, row in states.items():
        hits = int(row["hits"])
        for field in ("damage", "legacyDamage"):
            target = row[field]
            if target and (int(states[target]["hits"]) != hits - 1
                           or states[target]["goal"] != row["goal"]):
                raise ValueError(f"Invalid {field} transition for {name}")
        if hits < 1 or (hits > 1) != bool(row["damage"]):
            raise ValueError(f"Invalid durability for {name}")
    for field in ("base", "goal", "hits", "age", "damage", "legacyDamage"):
        default = "null" if field in ("damage", "legacyDamage") else "this"
        kind = "ElementTile?" if default == "null" else "ElementTile"
        if field == "hits":
            default, kind = "1", "int"
        lines.append(f"  {kind} get _{field}State => switch (this) {{")
        for name, row in states.items():
            target = row[field]
            if target and target != name and target != default:
                value = target if field == "hits" else f"ElementTile.{target}"
                lines.append(f"    ElementTile.{name} => {value},")
        lines.append(f"    _ => {default},")
        lines.append("  };")
    return "\n".join([*lines, "}", ""])


def dart_source():
    lines = ["part of 'element_level.dart';", "", "enum ObjectType {"]
    for name, row in OBJECTS.items():
        values = [f"{kind}.{row[field]}" for field, kind in FIELDS.items()]
        values.extend([str(row["footprint"] == "full").lower(),
                       str(row["companion"] == "yes").lower()])
        lines.append(f"  {name}({', '.join(values)}),")
    lines[-1] = lines[-1][:-1] + ";"
    fields = {**FIELDS, "fullSize": "bool", "allowsCompanion": "bool"}
    args = ", ".join(f"this.{field}" for field in fields)
    lines.append(f"  const ObjectType({args});")
    lines.extend(f"  final {kind} {field};" for field, kind in fields.items())
    return "\n".join([*lines, "}", "", stage_source()])


if __name__ == "__main__":
    import subprocess

    target = ROOT / "lib/fool/object_types.dart"
    target.write_text(dart_source())
    subprocess.run(["dart", "format", str(target)], check=True)
