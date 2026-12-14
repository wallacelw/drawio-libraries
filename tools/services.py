#!/usr/bin/env python3
"""Generate SERVICES.md — the per-service catalog with icons and descriptions.

Reads src/manifest.json (icon order), src/libraries.json (library order) and
src/descriptions.json (one-line blurbs) and writes SERVICES.md at the repo
root: one section per category with a table of icon, service name and
description, plus the Groups section.

Usage:
  python3 tools/services.py          # write SERVICES.md
  python3 tools/services.py --check  # diff generated vs on-disk, exit nonzero on drift
"""
import json
import re
import sys
import urllib.parse
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
OUT = ROOT / "SERVICES.md"


def github_slug(text: str) -> str:
    """Anchor slug matching GitHub's heading algorithm."""
    slug = text.strip().lower()
    slug = re.sub(r"[^\w\- ]", "", slug)
    return slug.replace(" ", "-")


def icon_img(category: str, filename: str, title: str) -> str:
    path = urllib.parse.quote(f"src/icons/{category}/{filename}", safe="/-_.")
    alt = title.replace("&", "&amp;").replace('"', "'")
    return f'<img src="{path}" width="24" height="24" alt="{alt}" />'


def generate() -> str:
    libs = json.loads((SRC / "libraries.json").read_text(encoding="utf-8"))
    manifest = json.loads((SRC / "manifest.json").read_text(encoding="utf-8"))
    descs = json.loads((SRC / "descriptions.json").read_text(encoding="utf-8"))

    lines = [
        "# Service catalog",
        "",
        "Every shape shipped in the [Huawei Cloud draw.io libraries](./README.md),",
        "with its icon and a one-line description. Icons are the official color",
        "artwork from the Huawei Cloud console and product pages; descriptions for",
        "catalog services come from the official product pages.",
        "",
        "Jump to a category:",
        "",
    ]
    cats = [spec["category"] for spec in libs.values() if spec["type"] == "icons"]
    cats.sort()
    lines.append(" | ".join(f"[{c}](#{github_slug(c)})" for c in cats))
    lines += ["", "---", ""]

    for cat in cats:
        entries = manifest["categories"][cat]
        lines.append(f"## {cat}")
        lines.append("")
        lines.append(f"{len(entries)} shapes — library file "
                      f"`color/HWC {cat} (color).xml`.")
        lines.append("")
        lines.append("| Icon | Service | Description |")
        lines.append("|---|---|---|")
        for e in entries:
            d = descs["icons"].get(e["title"], "")
            d = d.replace("|", "\\|")
            lines.append(f"| {icon_img(cat, e['file'], e['title'])} "
                         f"| **{e['title']}** | {d} |")
        lines.append("")

    groups = json.loads((SRC / "groups" / "manifest.json").read_text(encoding="utf-8"))
    groups = sorted(groups, key=lambda g: g["order"])
    lines += [
        "## Groups (container shapes)",
        "",
        "Architecture container shapes from the `HWC Groups` library. Groups are",
        "intentionally *not* containers: icons placed inside them do not move when",
        "you resize the bounding rectangle.",
        "",
        "| Shape | Description |",
        "|---|---|",
    ]
    for g in groups:
        d = descs["groups"].get(g["title"], "").replace("|", "\\|")
        lines.append(f"| **{g['title']}** | {d} |")
    lines.append("")

    total = sum(len(v) for v in manifest["categories"].values())
    lines += [
        "---",
        "",
        f"*{total} service icons in {len(cats)} categories plus "
        f"{len(groups)} groups. Regenerate with `python3 tools/services.py`.*",
        "",
    ]
    return "\n".join(lines)


def readme_summary() -> str:
    """Markdown bullets summarizing each library for the README contents
    section: category link, shape count, and the full service-name list."""
    libs = json.loads((SRC / "libraries.json").read_text(encoding="utf-8"))
    manifest = json.loads((SRC / "manifest.json").read_text(encoding="utf-8"))
    cats = sorted(spec["category"] for spec in libs.values() if spec["type"] == "icons")
    lines = []
    for cat in cats:
        titles = [e["title"] for e in manifest["categories"][cat]]
        lines.append(
            f"- **[{cat}](./SERVICES.md#{github_slug(cat)}) ({len(titles)})** — "
            + ", ".join(titles))
    lines.append("- **[Groups](./SERVICES.md#groups-container-shapes) (9)** — "
                 "Huawei Cloud, Region, Availability Zone (AZ), Virtual Private "
                 "Cloud (VPC), Subnet, Security Group, Cloud Container Engine "
                 "(CCE), Auto Scaling Group (AS Group), MRS Cluster")
    return "\n".join(lines)


def main() -> None:
    if "--format" in sys.argv[1:]:
        if "readme" in sys.argv[1:]:
            print(readme_summary())
        else:
            sys.exit("unknown --format (use 'readme')")
        return
    content = generate()
    if "--check" in sys.argv[1:]:
        existing = OUT.read_text(encoding="utf-8") if OUT.exists() else ""
        if existing != content:
            print("DRIFT detected: SERVICES.md is out of date. "
                  "Run `python3 tools/services.py`.")
            sys.exit(1)
        print("OK: SERVICES.md matches generated output.")
    else:
        OUT.write_text(content, encoding="utf-8")
        print(f"Wrote {OUT}")


if __name__ == "__main__":
    main()
