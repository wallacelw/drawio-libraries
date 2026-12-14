#!/usr/bin/env python3
"""Generate one-click install links for the README.

Each link opens app.diagrams.net with a library loaded straight from
GitHub via raw.githubusercontent.com (pinned to a release tag). Multiple
libraries are joined with
`;U` in the `clibs` URL parameter, which draw.io splits and loads in order.

Usage:
  python3 tools/links.py                          # huaweicloud-latam @ latest tag
  python3 tools/links.py --repo user/repo --tag v4.0
  python3 tools/links.py --format markdown         # README table
  python3 tools/links.py --format json             # machine-readable
"""
import argparse
import json
import sys
import urllib.parse
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIBRARIES = ROOT / "src" / "libraries.json"

APP = "https://app.diagrams.net/?splash=0&libs=0&clibs="


def latest_tag() -> str:
    import subprocess

    try:
        return subprocess.run(
            ["git", "describe", "--tags", "--abbrev=0"],
            capture_output=True,
            text=True,
            check=True,
            cwd=ROOT,
        ).stdout.strip() or "main"
    except subprocess.CalledProcessError:
        return "main"


def build(repo: str, tag: str) -> dict:
    libs = json.loads(LIBRARIES.read_text(encoding="utf-8"))
    entries = []
    for out_name in sorted(libs):
        display = out_name.removeprefix("HWC ").removesuffix(".xml").strip()
        cdn = f"https://raw.githubusercontent.com/{repo}/{tag}/libraries/{out_name}"
        entries.append(
            {
                "file": out_name,
                "name": display,
                "cdn": cdn,
                "oneclick": APP + "U" + urllib.parse.quote(cdn, safe=""),
            }
        )
    install_all = APP + ";".join("U" + urllib.parse.quote(e["cdn"], safe="") for e in entries)
    return {"repo": repo, "tag": tag, "libraries": entries, "install_all": install_all}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default="huaweicloud-latam/drawio-libraries")
    ap.add_argument("--tag", default=None)
    ap.add_argument("--format", choices=["markdown", "json", "plain"], default="plain")
    ap.add_argument("--check", action="store_true",
                    help="verify the READMEs' add-all links match the generated one")
    args = ap.parse_args()

    tag = args.tag or latest_tag()
    data = build(args.repo, tag)

    if args.check:
        import re
        expected = data["install_all"]
        pattern = re.compile(
            r"\[[^]]*\]\((https://app\.diagrams\.net/\?splash=0&libs=0&clibs=[^)]+)\)")
        drift = []
        for name in ("README.md", "README.pt.md"):
            text = (ROOT / name).read_text(encoding="utf-8")
            m = pattern.search(text)
            if not m or m.group(1) != expected:
                drift.append(name)
        if drift:
            print(f"DRIFT detected in: {', '.join(drift)}. The add-all link does "
                  f"not match links.py output for {args.repo}@{tag}. "
                  "Run: python tools/links.py --repo "
                  f"{args.repo} --tag {tag} --format markdown")
            sys.exit(1)
        print(f"OK: README add-all links match {args.repo}@{tag}.")
        return

    if args.format == "json":
        json.dump(data, sys.stdout, indent=2)
        print()
        return

    if args.format == "markdown":
        print(f"[**Add all libraries to draw.io**]({data['install_all']})")
        return

    for e in data["libraries"]:
        print(f"{e['name']}\n  URL:     {e['cdn']}\n  OneClick: {e['oneclick']}")
    print(f"\nInstall all:\n  {data['install_all']}")


if __name__ == "__main__":
    main()
