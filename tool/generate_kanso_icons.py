"""Generates lib/core/icons/kanso_icon_data.dart from docs/design/kanso_icons.json.

Run from the project root:   python tool/generate_kanso_icons.py
Then:                        dart format lib/core/icons

Why a script? The icon shapes come from the original design boards. Keeping
them in one JSON file and generating the Dart code means nobody copies path
data by hand (and makes typos). Re-run this script whenever the JSON changes.
"""

import json
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "docs" / "design" / "kanso_icons.json"
OUT = ROOT / "lib" / "core" / "icons" / "kanso_icon_data.dart"


def circles_to_path(text: str) -> str:
    """'FILLED circles: (5,12,r2) (12,12,r2)' -> SVG path of filled circles."""
    parts = []
    for cx, cy, r in re.findall(r"\(([\d.]+),([\d.]+),r([\d.]+)\)", text):
        cx, cy, r = float(cx), float(cy), float(r)
        # A circle as two half arcs, starting at its left edge.
        parts.append(
            f"M{cx - r:g} {cy:g}a{r:g} {r:g} 0 1 0 {2 * r:g} 0"
            f"a{r:g} {r:g} 0 1 0 {-2 * r:g} 0z"
        )
    if not parts:
        raise ValueError(f"No circles found in {text!r}")
    return "".join(parts)


def main() -> None:
    data = json.loads(SRC.read_text(encoding="utf-8"))
    icons = []
    for icon in data["icons"]:
        d = icon["d"]
        filled = bool(icon.get("fill"))
        if d.startswith("FILLED circles"):
            d = circles_to_path(d)
        stroke = float(icon.get("strokeWidth", 1.8))
        icons.append((icon["name"], d, stroke, filled, icon.get("source", "")))

    # DESIGN_SYSTEM.md §7: "Other dots stroke 3.4" (TransferOther board).
    # Not in the JSON, so it is built from the moreDots positions. [DERIVED]
    icons.append(
        ("otherDots", "M5 12h.01M12 12h.01M19 12h.01", 3.4, False,
         "[DERIVED] 'Other' account, DESIGN_SYSTEM §7")
    )

    lines = [
        "// GENERATED FILE — do not edit by hand.",
        "// Source: docs/design/kanso_icons.json",
        "// Regenerate: python tool/generate_kanso_icons.py && dart format lib/core/icons",
        "",
        "import 'kanso_icon.dart';",
        "",
        "/// Every Kanso icon (DESIGN_SYSTEM.md §7). 24×24, round caps and joins.",
        "///",
        "/// Use them with the KansoIcon widget: `KansoIcon(KansoIcons.food)`.",
        "/// Icon names stored in the database (categories, wallets, goals) are",
        "/// looked up with [KansoIcons.byName].",
        "abstract final class KansoIcons {",
    ]
    for name, d, stroke, filled, source in icons:
        lines.append(f"  /// {source}" if source else f"  /// {name}")
        lines.append(
            f"  static const {name} = KansoIconData('{name}', '{d}', "
            f"strokeWidth: {stroke:g}{', filled: true' if filled else ''});"
        )
    lines += [
        "",
        "  /// All icons by name, for icon keys stored in the database.",
        "  static const Map<String, KansoIconData> byName = {",
    ]
    lines += [f"    '{name}': {name}," for name, *_ in icons]
    lines += ["  };", "}", ""]

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print(f"Wrote {len(icons)} icons to {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
