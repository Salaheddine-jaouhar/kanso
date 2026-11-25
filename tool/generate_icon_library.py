"""Builds assets/icons/lucide.json, the large icon library of the wallet
icon search (feedback 25 Nov 2026, item 8).

Source: the Lucide icon set (https://lucide.dev, ISC licence), npm package
`lucide-static`. Download and unpack it, then run from the project root:

    npm pack lucide-static@1.80.0
    tar xzf lucide-static-1.80.0.tgz
    python tool/generate_icon_library.py <path to the unpacked "package">

Why a script? Lucide draws icons with several shapes (circles, rects,
lines and so on). Kanso draws every icon as one SVG path (KansoIconData).
The script turns each icon into one path, so library icons look exactly
like Kanso icons: same 24 grid, round caps, Kanso stroke of 1.8. Nothing
is downloaded by the app: the JSON ships inside it.

Output: {"source": ..., "icons": [[name, path, "english tags",
"turkish words"], ...]}. Turkish words come from
tool/icon_keywords_tr.json.
"""

import json
import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "icons" / "lucide.json"
LICENSE_OUT = ROOT / "assets" / "icons" / "LUCIDE_LICENSE"
TR = ROOT / "tool" / "icon_keywords_tr.json"


def num(v) -> float:
    return float(v)


def g(v: float) -> str:
    return f"{v:g}"


def ellipse(cx: float, cy: float, rx: float, ry: float) -> str:
    """Two half arcs starting at the left edge."""
    return (
        f"M{g(cx - rx)} {g(cy)}a{g(rx)} {g(ry)} 0 1 0 {g(2 * rx)} 0"
        f"a{g(rx)} {g(ry)} 0 1 0 {g(-2 * rx)} 0z"
    )


def rect(a: dict) -> str:
    x, y = num(a.get("x", 0)), num(a.get("y", 0))
    w, h = num(a["width"]), num(a["height"])
    rx = num(a.get("rx", a.get("ry", 0)))
    ry = num(a.get("ry", rx))
    rx, ry = min(rx, w / 2), min(ry, h / 2)
    if rx == 0:
        return f"M{g(x)} {g(y)}h{g(w)}v{g(h)}h{g(-w)}z"
    return (
        f"M{g(x + rx)} {g(y)}h{g(w - 2 * rx)}"
        f"a{g(rx)} {g(ry)} 0 0 1 {g(rx)} {g(ry)}v{g(h - 2 * ry)}"
        f"a{g(rx)} {g(ry)} 0 0 1 {g(-rx)} {g(ry)}h{g(-(w - 2 * rx))}"
        f"a{g(rx)} {g(ry)} 0 0 1 {g(-rx)} {g(-ry)}v{g(-(h - 2 * ry))}"
        f"a{g(rx)} {g(ry)} 0 0 1 {g(rx)} {g(-ry)}z"
    )


def points(text: str, close: bool) -> str:
    nums = text.replace(",", " ").split()
    pairs = [f"{nums[i]} {nums[i + 1]}" for i in range(0, len(nums), 2)]
    return "M" + "L".join(pairs) + ("z" if close else "")


NUMBER = r"[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?"


def absolute_start(d: str) -> str:
    """A path's first "m" is absolute on its own, but not once the paths
    of one icon are joined: then it would move from where the previous
    shape ended. So it becomes "M"; the pairs after it stay relative
    lines ("l"), as the SVG rules say for a first "m"."""
    m = re.match(rf"^\s*m\s*({NUMBER})\s*,?\s*({NUMBER})", d)
    if not m:
        return d
    rest = d[m.end():].lstrip(" ,")
    more = rest[:1] and (rest[0].isdigit() or rest[0] in "-+.")
    return f"M{m.group(1)} {m.group(2)}" + ("l" if more else "") + rest


def to_path(tag: str, a: dict) -> str:
    if tag == "path":
        return absolute_start(a["d"])
    if tag == "circle":
        r = num(a["r"])
        return ellipse(num(a["cx"]), num(a["cy"]), r, r)
    if tag == "ellipse":
        return ellipse(num(a["cx"]), num(a["cy"]), num(a["rx"]), num(a["ry"]))
    if tag == "rect":
        return rect(a)
    if tag == "line":
        return f"M{a['x1']} {a['y1']}L{a['x2']} {a['y2']}"
    if tag in ("polyline", "polygon"):
        return points(a["points"], close=tag == "polygon")
    raise ValueError(f"unknown shape {tag}")


def main() -> None:
    src = pathlib.Path(sys.argv[1])
    nodes = json.loads((src / "icon-nodes.json").read_text(encoding="utf8"))
    tags = json.loads((src / "tags.json").read_text(encoding="utf8"))
    version = json.loads((src / "package.json").read_text(encoding="utf8"))
    tr = {
        k: v
        for k, v in json.loads(TR.read_text(encoding="utf8")).items()
        if not k.startswith("_")
    }
    missing = sorted(set(tr) - set(nodes))
    if missing:
        sys.exit(f"Turkish words for icons Lucide does not have: {missing}")
    icons = []
    for name in sorted(nodes):
        path = "".join(to_path(tag, attrs) for tag, attrs in nodes[name])
        icons.append([name, path, " ".join(tags.get(name, [])), tr.get(name, "")])
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(
        json.dumps(
            {
                "source": f"lucide-static {version['version']} (ISC)",
                "icons": icons,
            },
            ensure_ascii=False,
            separators=(",", ":"),
        ),
        encoding="utf8",
    )
    shutil.copyfile(src / "LICENSE", LICENSE_OUT)
    print(f"{len(icons)} icons -> {OUT} ({OUT.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
