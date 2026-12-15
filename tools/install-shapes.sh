#!/bin/sh
# install-shapes.sh — install the Huawei Cloud draw.io shapes into the
# current workspace, for the Draw.io Integration VS Code extension and
# for your AI coding agent (opencode, Claude Code, Cursor, ...).
#
# Usage (from your project root):
#   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.sh | bash
#
#   bash install-shapes.sh                  # latest release -> ./drawio-shapes
#   bash install-shapes.sh --ref v5.7      # pin a tag, branch or commit
#   bash install-shapes.sh --dir my-shapes # custom install directory
#
# Installs libraries/ (16 draw.io libraries), icons/ (276 SVGs by category)
# and groups/ (11 container templates), then wires up .vscode/settings.json
# (hediet.vscode-drawio.customLibraries) and .vscode/extensions.json.
# Safe to re-run (refreshes in place). No sudo; writes only under the
# current directory.
set -eu

REPO="wallacelw/drawio-libraries"
DIR="drawio-shapes"
REF=""

usage() {
    cat <<'EOF'
install-shapes.sh — install the Huawei Cloud draw.io shapes into the
current workspace, for the Draw.io Integration VS Code extension and
for your AI coding agent.

Usage (from your project root):
  bash install-shapes.sh                  # latest release -> ./drawio-shapes
  bash install-shapes.sh --ref v5.7      # pin a tag, branch or commit
  bash install-shapes.sh --dir my-shapes # custom install directory

Safe to re-run (refreshes in place). No sudo; writes only under the
current directory.
EOF
}

die() { echo "install-shapes.sh: $*" >&2; exit 2; }

while [ $# -gt 0 ]; do
    case "$1" in
        --ref) [ $# -ge 2 ] || die "--ref needs a value"; REF=$2; shift 2 ;;
        --dir) [ $# -ge 2 ] || die "--dir needs a value"; DIR=$2; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "install-shapes.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

# --- guards ------------------------------------------------------------------
[ -n "$DIR" ] || die "--dir needs a value"
case "$DIR" in
    .|./|/*|*..*) die "--dir must be a simple name inside the project" ;;
esac
# Refuse to clobber same-named directories that are not a previous
# install of these shapes (e.g. --dir src on a project with src/icons).
if [ -e "$DIR/libraries" ] || [ -e "$DIR/icons" ] || [ -e "$DIR/groups" ]; then
    [ -f "$DIR/libraries/HWC Groups.xml" ] || \
        die "refusing to overwrite '$DIR' — it already contains libraries/icons/groups that are not these shapes; pick another --dir"
fi
if [ "$PWD" = "$HOME" ] || [ "$PWD" = "/" ]; then
    echo "install-shapes.sh: run this from your project root, not $PWD" >&2
    exit 1
fi

# --- resolve the release to install -------------------------------------------
if [ -z "$REF" ]; then
    echo "Resolving the latest release..."
    if ! latest_url="$(curl -fsSIL -o /dev/null -w '%{url_effective}' \
            "https://github.com/$REPO/releases/latest")"; then
        echo "install-shapes.sh: could not reach github.com to resolve the latest release" >&2
        exit 1
    fi
    REF="${latest_url##*/}"
    case "$REF" in
        v*) ;;
        *) echo "install-shapes.sh: could not resolve the latest release ($latest_url)" >&2; exit 1 ;;
    esac
fi
echo "Installing shapes from $REF"

# --- download and extract ------------------------------------------------------
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

TARBALL="https://codeload.github.com/$REPO/tar.gz/$REF"
if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$TARBALL" -o "$TMP/shapes.tar.gz"
elif command -v wget >/dev/null 2>&1; then
    wget -qO "$TMP/shapes.tar.gz" "$TARBALL"
else
    echo "install-shapes.sh: need curl or wget" >&2; exit 1
fi

# The tarball root directory varies with the ref (tag v5.6 -> drawio-libraries-5.6).
ROOT_DIR="$(tar -tzf "$TMP/shapes.tar.gz" | head -1 | cut -d/ -f1)"
tar -xzf "$TMP/shapes.tar.gz" -C "$TMP" \
    "$ROOT_DIR/libraries" "$ROOT_DIR/src/icons" "$ROOT_DIR/src/groups"

# --- install into the workspace -------------------------------------------------
mkdir -p "$DIR"
rm -rf "$DIR/libraries" "$DIR/icons" "$DIR/groups"
mv "$TMP/$ROOT_DIR/libraries" "$DIR/libraries"
mv "$TMP/$ROOT_DIR/src/icons"  "$DIR/icons"
mv "$TMP/$ROOT_DIR/src/groups" "$DIR/groups"

n_libs="$(find "$DIR/libraries" -name '*.xml' | wc -l | tr -d ' ')"
n_icons="$(find "$DIR/icons" -name '*.svg' | wc -l | tr -d ' ')"
n_groups="$(find "$DIR/groups" -name '*.xml' | wc -l | tr -d ' ')"
echo "Installed: $n_libs libraries, $n_icons icons, $n_groups group templates -> $DIR/"

# --- wire up VS Code ------------------------------------------------------------
if command -v python3 >/dev/null 2>&1; then
    python3 - "$DIR" <<'PYEOF'
import json, re, sys
from pathlib import Path

shapes = Path(sys.argv[1])

def slug(name):
    return re.sub(r"[^a-z0-9]+", "-", name.lower().replace("&", "")).strip("-")

def load_jsonc(path):
    """Parse JSONC (VS Code allows comments); None if unparsable."""
    if not path.exists():
        return {}
    text = path.read_text(encoding="utf-8-sig")
    out, i, n = [], 0, len(text)
    in_str = False
    while i < n:
        c = text[i]
        if in_str:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(text[i + 1]); i += 2; continue
            if c == '"':
                in_str = False
            i += 1
        elif c == '"':
            in_str = True; out.append(c); i += 1
        elif text.startswith("//", i):
            j = text.find("\n", i)
            i = n if j == -1 else j
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            i = n if j == -1 else j + 2
        else:
            out.append(c); i += 1
    try:
        return json.loads("".join(out))
    except json.JSONDecodeError:
        return None

entries = []
for lib in sorted((shapes / "libraries").glob("*.xml")):
    entries.append({
        "entryId": slug(lib.stem),
        "libName": lib.stem,
        "file": "${" + "workspaceFolder}/" + lib.as_posix(),
    })
assert entries, "no libraries found"

vscode = Path(".vscode")
if vscode.exists() and not vscode.is_dir():
    sys.exit("ERROR: .vscode exists but is not a directory")

def write_json(path, data):
    """Atomic write: an interrupted run never leaves half-written JSON."""
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    tmp.replace(path)

settings = vscode / "settings.json"
data = load_jsonc(settings)
if data is None:
    print("WARNING: .vscode/settings.json exists but could not be parsed "
          "(JSONC with trailing commas?). Paste this into it manually:",
          file=sys.stderr)
    print(json.dumps({"hediet.vscode-drawio.customLibraries": entries}, indent=2),
          file=sys.stderr)
else:
    key = "hediet.vscode-drawio.customLibraries"
    libs = data.get(key)
    if not isinstance(libs, list):
        libs = []
        data[key] = libs
    ids = {e["entryId"] for e in entries}
    files = {e["file"] for e in entries}
    prefix = entries[0]["file"].split("/libraries/", 1)[0] + "/libraries/"

    def is_ours(e):
        # Entries this script manages: same entryId, same file, or any
        # file under <dir>/libraries/ from an older run (libraries
        # renamed/removed upstream get cleaned up on re-run).
        if not isinstance(e, dict):
            return False
        eid = e.get("entryId")
        if isinstance(eid, str) and eid in ids:
            return True
        f = e.get("file")
        return isinstance(f, str) and (f in files or f.startswith(prefix))

    libs[:] = [e for e in libs if not is_ours(e)]
    libs.extend(entries)
    settings.parent.mkdir(parents=True, exist_ok=True)
    write_json(settings, data)
    print(f"Updated .vscode/settings.json: {len(entries)} libraries wired "
          "into the shapes sidebar (managed entries refreshed)")

exts = vscode / "extensions.json"
edata = load_jsonc(exts)
if edata is None:
    print("WARNING: .vscode/extensions.json could not be parsed; add "
          "\"hediet.vscode-drawio\" to its recommendations manually.",
          file=sys.stderr)
else:
    recs = edata.get("recommendations")
    if not isinstance(recs, list):
        recs = []
        edata["recommendations"] = recs
    if "hediet.vscode-drawio" not in recs:
        recs.append("hediet.vscode-drawio")
        exts.parent.mkdir(parents=True, exist_ok=True)
        write_json(exts, edata)
        print("Updated .vscode/extensions.json: recommends hediet.vscode-drawio")
PYEOF
else
    echo "WARNING: python3 not found — shapes are installed, but VS Code" >&2
    echo "is not wired up. Paste this into .vscode/settings.json:" >&2
    echo '"hediet.vscode-drawio.customLibraries": ['
    for lib in "$DIR"/libraries/*.xml; do
        base="$(basename "$lib")"
        name="${base%.xml}"
        id="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/&//g; s/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
        printf '  {"entryId": "%s", "libName": "%s", "file": "${workspaceFolder}/%s/libraries/%s"},\n' \
            "$id" "$name" "$DIR" "$base"
    done | sed '$s/,$//'
    echo ']'
    echo "and add \"hediet.vscode-drawio\" to .vscode/extensions.json recommendations." >&2
fi

echo
echo "Done. Reload the VS Code window and the HWC groups appear in the"
echo "shapes sidebar; your agent finds the shapes under $DIR/."
