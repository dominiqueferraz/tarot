import hashlib
import json
from pathlib import Path
import re


ROOT = Path(__file__).resolve().parents[1]
REVIEWED = {
    "lesson content": "68ef9bdcc2e10f1dbafd64a2e09bf74dc9fe0ec29021f4f4e2f0c5bd484c638a",
    "guide pages": "22aa9d1b9fc561217c492a412f7d1bf306090700738e33bde2c35ee6985cf879",
    "companion instructions": "8892ebc35418bf4307cd1962c11e30c2469422f96735571d6b9153fc25dfb828",
    "app_en.arb": "9341fa65c7c66843e03ad10bab60d246405e818b832fc1799b56283359de8342",
    "app_pt.arb": "baed6873d068f4ab97267e88ecc92a2804adb08a6c4eeaf30828befd61bf2b0f",
    "app_es.arb": "e9ecb5ae089636929aff4a2607438d3111e8f5282e21be4240c762876c20bb54",
}


def guide_content(root):
    fool = root / "lib/fool"
    lessons = (fool / "element_lessons.dart").read_text()
    pages = (fool / "mechanic_pages.dart").read_text().split("class LessonMotion")[0]
    companion = (fool / "element_page.dart").read_text().split(
        "extension CompanionWords on Companion {", 1
    )[1].split("\n}", 1)[0]
    yield "lesson content", lessons
    yield "guide pages", pages
    yield "companion instructions", companion
    keys = set(re.findall(r"\bs\.(\w+)", lessons + pages + companion))
    keys.update({
        "elementFresh", "elementHalf", "elementCrystal", "elementSulfurFresh",
        "elementSulfurKindled", "elementSulfurFlame", "orchardOre", "orchardIngot",
        "orchardMolten", "coins", "phosphorusWhite", "phosphorusRed",
        "phosphorusViolet", "phosphorusBlack",
    })
    for language in ("en", "pt", "es"):
        path = root / f"lib/l10n/app_{language}.arb"
        data = json.loads(path.read_text())
        if missing := keys.difference(data):
            raise SystemExit(f"Missing How to Play text in {path.name}: {sorted(missing)}")
        yield path.name, json.dumps({k: data[k] for k in sorted(keys)}, ensure_ascii=False)


def check_guide(root=ROOT):
    current = {
        name: hashlib.sha256(text.encode()).hexdigest()
        for name, text in guide_content(root)
    }
    if current != REVIEWED:
        changed = [key for key in current if current[key] != REVIEWED.get(key)]
        raise SystemExit(
            "How to Play changed in " + ", ".join(changed) + ". "
            "Keep internal tuning out of the guide. Review player actions and "
            "visible effects in EN, PT and ES before changing the baseline. "
            "See docs/product-requirements.md#how-to-play."
        )


if __name__ == "__main__":
    check_guide()
