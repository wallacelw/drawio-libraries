#!/bin/sh
# install-shapes.sh — install the Huawei Cloud draw.io shapes into the
# current workspace, for the Draw.io Integration VS Code extension and
# for your AI coding agent (opencode, Claude Code, Cursor, ...).
#
# Usage (from your project root):
#   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.sh | bash
#
#   bash install-shapes.sh                  # latest release -> ./drawio-shapes
#   bash install-shapes.sh --ref v5.9      # pin a tag, branch or commit
#   bash install-shapes.sh --dir my-shapes # custom install directory
#   bash install-shapes.sh --yes           # skip the confirmation prompt
#
# Shows a plan and asks for confirmation before touching anything.
# Installs libraries/ (16 draw.io libraries), icons/ (276 SVGs by
# category) and groups/ (11 container templates), then wires up
# .vscode/settings.json (hediet.vscode-drawio.customLibraries) and
# .vscode/extensions.json. Safe to re-run (refreshes in place).
# No sudo; writes only under the current directory.
set -eu

REPO="wallacelw/drawio-libraries"
DIR="drawio-shapes"
REF=""
YES=""

# --- terminal output (plain when redirected, or when NO_COLOR is set) ---------
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    BOLD="\033[1m"; DIM="\033[2m"; GREEN="\033[32m"; RST="\033[0m"
else
    BOLD=""; DIM=""; GREEN=""; RST=""
fi
LINE=42

usage() {
    cat <<'EOF'
install-shapes.sh — install the Huawei Cloud draw.io shapes into the
current workspace, for the Draw.io Integration VS Code extension and
for your AI coding agent.

Usage (from your project root):
  bash install-shapes.sh                  # latest release -> ./drawio-shapes
  bash install-shapes.sh --ref v5.9      # pin a tag, branch or commit
  bash install-shapes.sh --dir my-shapes # custom install directory
  bash install-shapes.sh --yes           # skip the confirmation prompt

Shows a plan and asks for confirmation before touching anything.
Safe to re-run (refreshes in place). No sudo; writes only under the
current directory.
EOF
}

die() { echo "install-shapes.sh: $*" >&2; exit 2; }

hdr()  { printf '%b%s%b\n' "$BOLD" "$1" "$RST"; }
sub()  { printf '%b%s%b\n' "$DIM" "$1" "$RST"; }
ok()   { printf '%b✓%b %s\n' "$GREEN" "$RST" "$1"; }

begin() {
    _l="  $1 "
    _n=$(printf '%s' "$_l" | wc -c)
    _d=""
    while [ "$_n" -lt "$LINE" ]; do _d="${_d}."; _n=$((_n+1)); done
    printf '%s' "$_l"
    printf '%b%b ' "$DIM$_d" "$RST"
}
end() { printf '%s\n' "$1"; }

# Ask a yes/no question on the terminal (works even when piped via
# curl | bash, because it reads from /dev/tty). Declines by default.
confirm() {
    printf '%s [y/N] ' "$1"
    if ! read -r ans 2>/dev/null </dev/tty; then
        printf '%s\n' "no (no terminal available — use --yes to skip prompts)"
        return 1
    fi
    case "$ans" in
        y|Y|yes|Yes|YES) return 0 ;;
        *) return 1 ;;
    esac
}

while [ $# -gt 0 ]; do
    case "$1" in
        --ref) [ $# -ge 2 ] || die "--ref needs a value"; REF=$2; shift 2 ;;
        --dir) [ $# -ge 2 ] || die "--dir needs a value"; DIR=$2; shift 2 ;;
        -y|--yes) YES=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "install-shapes.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

# --- guards (before any output; die() prints a clean error) -------------------
[ -n "$DIR" ] || die "--dir needs a value"
case "$DIR" in
    .|./|/*|*..*) die "--dir must be a simple name inside the project" ;;
esac
# Refuse to clobber same-named directories that are not a previous
# install of these shapes (e.g. --dir src on a project with src/icons).
REFRESH=""
if [ -e "$DIR/libraries" ] || [ -e "$DIR/icons" ] || [ -e "$DIR/groups" ]; then
    [ -f "$DIR/libraries/HWC Groups.xml" ] || \
        die "refusing to overwrite '$DIR' — it already contains libraries/icons/groups that are not these shapes; pick another --dir"
    REFRESH=1
fi
if [ "$PWD" = "$HOME" ] || [ "$PWD" = "/" ]; then
    die "run this from your project root, not $PWD"
fi

hdr "Huawei Cloud draw.io shapes"
sub "  project: $PWD"
echo

# --- resolve the release to install -------------------------------------------
if [ -z "$REF" ]; then
    begin "Resolving latest release"
    if ! latest_url="$(curl -fsSIL -o /dev/null -w '%{url_effective}' \
            "https://github.com/$REPO/releases/latest")"; then
        echo
        die "could not reach github.com to resolve the latest release"
    fi
    REF="${latest_url##*/}"
    case "$REF" in
        v*) ;;
        *) echo; die "could not resolve the latest release ($latest_url)" ;;
    esac
    end "$REF"
else
    begin "Release"
    end "$REF (pinned via --ref)"
fi

# --- plan + confirmation -------------------------------------------------------
echo
sub "  Plan:"
sub "    download   $REPO@$REF (tarball from codeload.github.com)"
sub "    install    libraries/, icons/, groups/ into $DIR/"
sub "    update     .vscode/settings.json + .vscode/extensions.json"
if [ -n "$REFRESH" ]; then
    sub "    existing   previous installation detected — it will be refreshed"
else
    sub "    existing   none"
fi
echo
if [ -z "$YES" ]; then
    confirm "Proceed?" || { echo; echo "Aborted — nothing was installed."; exit 1; }
    echo
fi

# --- download and extract ------------------------------------------------------
begin "Downloading tarball"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

TARBALL="https://codeload.github.com/$REPO/tar.gz/$REF"
if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$TARBALL" -o "$TMP/shapes.tar.gz"
elif command -v wget >/dev/null 2>&1; then
    wget -qO "$TMP/shapes.tar.gz" "$TARBALL"
else
    echo; die "need curl or wget"
fi
end "$(du -h "$TMP/shapes.tar.gz" | cut -f1)"

begin "Extracting shapes"
# The tarball root directory varies with the ref (tag v5.9 -> drawio-libraries-5.9).
ROOT_DIR="$(tar -tzf "$TMP/shapes.tar.gz" | head -1 | cut -d/ -f1)"
tar -xzf "$TMP/shapes.tar.gz" -C "$TMP" \
    "$ROOT_DIR/libraries" "$ROOT_DIR/src/icons" "$ROOT_DIR/src/groups"
end "ok"

# --- install into the workspace -------------------------------------------------
begin "Installing into $DIR/"
mkdir -p "$DIR"
rm -rf "$DIR/libraries" "$DIR/icons" "$DIR/groups"
mv "$TMP/$ROOT_DIR/libraries" "$DIR/libraries"
mv "$TMP/$ROOT_DIR/src/icons"  "$DIR/icons"
mv "$TMP/$ROOT_DIR/src/groups" "$DIR/groups"
n_libs="$(find "$DIR/libraries" -name '*.xml' | wc -l | tr -d ' ')"
n_icons="$(find "$DIR/icons" -name '*.svg' | wc -l | tr -d ' ')"
n_groups="$(find "$DIR/groups" -name '*.xml' | wc -l | tr -d ' ')"
if [ -n "$REFRESH" ]; then
    end "$n_libs libraries · $n_icons icons · $n_groups groups (refreshed)"
else
    end "$n_libs libraries · $n_icons icons · $n_groups groups"
fi

# --- wire up VS Code ------------------------------------------------------------
begin "Wiring VS Code"
if command -v python3 >/dev/null 2>&1; then
    WIRE="$(python3 - "$DIR" <<'PYEOF'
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

def write_json(path, data):
    """Atomic write: an interrupted run never leaves half-written JSON."""
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    tmp.replace(path)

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

notes = []

settings = vscode / "settings.json"
data = load_jsonc(settings)
if data is None:
    print("WARNING: .vscode/settings.json exists but could not be parsed "
          "(JSONC with trailing commas?). Paste this into it manually:",
          file=sys.stderr)
    print(json.dumps({"hediet.vscode-drawio.customLibraries": entries}, indent=2),
          file=sys.stderr)
    notes.append("settings.json: manual paste (see snippet above)")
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
    notes.append(f"settings.json: {len(entries)} libraries wired")

exts = vscode / "extensions.json"
edata = load_jsonc(exts)
if edata is None:
    print("WARNING: .vscode/extensions.json could not be parsed; add "
          "\"hediet.vscode-drawio\" to its recommendations manually.",
          file=sys.stderr)
    notes.append("extensions.json: manual")
else:
    recs = edata.get("recommendations")
    if not isinstance(recs, list):
        recs = []
        edata["recommendations"] = recs
    if "hediet.vscode-drawio" not in recs:
        recs.append("hediet.vscode-drawio")
        exts.parent.mkdir(parents=True, exist_ok=True)
        write_json(exts, edata)
        notes.append("extensions.json: recommends hediet.vscode-drawio")
    else:
        notes.append("extensions.json: already recommends it")

print(" · ".join(notes))
PYEOF
)"
    end "$WIRE"
else
    echo "python3 not found — shapes are installed, but VS Code is not" >&2
    echo "wired up. Paste this into .vscode/settings.json:" >&2
    echo '"hediet.vscode-drawio.customLibraries": [' >&2
    for lib in "$DIR"/libraries/*.xml; do
        base="$(basename "$lib")"
        name="${base%.xml}"
        id="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/&//g; s/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
        printf '  {"entryId": "%s", "libName": "%s", "file": "${workspaceFolder}/%s/libraries/%s"},\n' \
            "$id" "$name" "$DIR" "$base" >&2
    done | sed '$s/,$//' >&2
    echo ']' >&2
    echo "and add \"hediet.vscode-drawio\" to .vscode/extensions.json recommendations." >&2
    end "manual (snippet above)"
fi

echo
ok "Done — $REPO@$REF installed into $DIR/"
sub "  reload the VS Code window; the HWC groups appear in the shapes sidebar,"
sub "  and your agent finds the shapes under $DIR/."
