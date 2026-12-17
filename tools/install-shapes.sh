#!/bin/sh
# install-shapes.sh — install the Huawei Cloud draw.io shapes into the
# current project, for the Draw.io Integration VS Code extension and
# for your AI coding agent (opencode, Claude Code, Cursor, ...).
#
# It first CHECKS VS Code and reports whether the extension is installed,
# suggesting the marketplace link if not — it never installs the
# extension itself. Then it asks for two things:
#   1. wire up this project for the extension (.vscode/settings.json +
#      .vscode/extensions.json) — only offered when the extension is
#      really installed
#   2. install the drawio-shapes/ package into the project (per project)
#
# Version-aware and idempotent — safe to re-run in any project at any
# time; it detects what is already done and only changes what is needed:
#   - the installed version is recorded in drawio-shapes/.version and
#     compared against the latest release; outdated -> safe upgrade
#   - every installed file is verified against drawio-shapes/.sha256;
#     modified or missing files are offered for restore, extra files
#     are left alone
#   - steps that are already done are reported and skipped
#
# Usage (from your project root):
#   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.sh | bash
#
#   bash install-shapes.sh                  # latest release -> ./drawio-shapes
#   bash install-shapes.sh --ref v5.13      # pin a tag, branch or commit
#   bash install-shapes.sh --dir my-shapes  # custom install directory
#   bash install-shapes.sh --yes            # skip the confirmation prompts
#
# Shows a plan and asks twice — the wiring first (only when the extension
# is installed), then the package — before touching anything; --yes
# skips both prompts. No sudo; writes only under the current directory.
set -eu

# Deterministic ordering everywhere (sort/comm agree, manifests are
# byte-identical across machines).
LC_ALL=C
export LC_ALL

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
current project, for the Draw.io Integration VS Code extension and
for your AI coding agent.

It first CHECKS VS Code and reports whether the extension is installed,
suggesting the marketplace link if not — it never installs the
extension itself. Then it asks for two things:
  1. wire up this project for the extension (.vscode/settings.json +
     .vscode/extensions.json) — only offered when the extension is
     really installed
  2. install the drawio-shapes/ package into the project (per project):
     libraries/ (16 draw.io libraries), icons/ (240 SVGs by category),
     groups/ (11 container templates), plus a .version marker and a
     .sha256 integrity manifest

Version-aware and idempotent — safe to re-run in any project at any
time; it detects what is already done and only changes what is needed:
  - drawio-shapes/ outdated      -> safely upgrades to the latest release
  - files modified or missing     -> offers to restore them (verified
                                    against the .sha256 manifest)
  - steps already done            -> reported and skipped

Usage (from your project root):
  bash install-shapes.sh                  # latest release -> ./drawio-shapes
  bash install-shapes.sh --ref v5.13     # pin a tag, branch or commit
  bash install-shapes.sh --dir my-shapes # custom install directory
  bash install-shapes.sh --yes           # skip the confirmation prompts

Shows a plan and asks twice — the wiring first (only when the extension
is installed), then the package — before touching anything; --yes
skips both prompts. No sudo; writes only under the current directory.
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

count() { if [ -n "$1" ]; then printf '%s\n' "$1" | wc -l | tr -d ' '; else echo 0; fi; }

# Print a newline-separated list, indented, capped at 5 entries.
print_list() {
    printf '%s\n' "$1" | awk -v pre="$2" \
        'NR<=5 { print pre $0 } END { if (NR>5) print pre "… and " NR-5 " more" }'
}

# Human-readable package summary.
pkg_counts() {
    _libs=$(find "$1/libraries" -name '*.xml' | wc -l | tr -d ' ')
    _icons=$(find "$1/icons" -type f | wc -l | tr -d ' ')
    _groups=$(find "$1/groups" -name '*.xml' | wc -l | tr -d ' ')
    echo "$_libs libraries · $_icons icons · $_groups groups"
}

# Print the directory tree the package will occupy ($1 = staged/installed root).
show_tree() {
    _r="$1"
    _libs=$(find "$_r/libraries" -name '*.xml' | wc -l | tr -d ' ')
    _icons=$(find "$_r/icons" -type f | wc -l | tr -d ' ')
    _cats=$(find "$_r/icons" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
    _groups=$(find "$_r/groups" -name '*.xml' | wc -l | tr -d ' ')
    sub "     $DIR/"
    sub "     ├── libraries/     $_libs draw.io libraries (.xml)"
    sub "     ├── icons/         $_icons service SVGs in $_cats categories"
    _list="$(find "$_r/icons" -mindepth 1 -maxdepth 1 -type d | LC_ALL=C sort)"
    _n=$(count "$_list")
    if [ -n "$_list" ]; then
        _i=0
        printf '%s\n' "$_list" | while IFS= read -r _d; do
            _i=$((_i+1))
            if [ "$_i" -lt "$_n" ]; then _g="│   ├──"; else _g="│   └──"; fi
            _c=$(find "$_d" -type f | wc -l | tr -d ' ')
            sub "     $_g $(printf '%-36s' "$(basename "$_d")/")$_c"
        done
    fi
    sub "     ├── groups/        $_groups container templates (.xml)"
    sub "     └── .version       $REF marker + .sha256 integrity manifest"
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
    .|./|/*|*..*|*/*) die "--dir must be a simple name inside the project" ;;
esac
[ -e "$DIR" ] && [ ! -d "$DIR" ] && die "'$DIR' exists and is not a directory"
# Refuse to clobber same-named directories that are not a previous
# install of these shapes (e.g. --dir src on a project with src/icons).
if [ -e "$DIR/libraries" ] || [ -e "$DIR/icons" ] || [ -e "$DIR/groups" ]; then
    [ -f "$DIR/libraries/HWC Groups.xml" ] || \
        die "refusing to overwrite '$DIR' — it already contains libraries/icons/groups that are not these shapes; pick another --dir"
fi
if [ "$PWD" = "$HOME" ] || [ "$PWD" = "/" ]; then
    die "run this from your project root, not $PWD"
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# --- VS Code workspace wiring helper (status + apply share one program) ------
cat > "$TMP/wire.py" <<'PYEOF'
import json, re, sys
from pathlib import Path

mode, shapes, instname = sys.argv[2], Path(sys.argv[1]), sys.argv[3]
KEY = "hediet.vscode-drawio.customLibraries"
EXT_ID = "hediet.vscode-drawio"

def slug(name):
    return re.sub(r"[^a-z0-9]+", "-", name.lower().replace("&", "")).strip("-")

def load_jsonc(path):
    """Parse JSONC (VS Code allows comments); None if unparsable/absent."""
    if not path.exists():
        return None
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
        "file": "${" + "workspaceFolder}/" + instname + "/" +
                lib.relative_to(shapes).as_posix(),
    })
assert entries, "no libraries found"

ids = {e["entryId"] for e in entries}
files = {e["file"] for e in entries}
prefix = "${" + "workspaceFolder}/" + instname + "/libraries/"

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

vscode = Path(".vscode")
settings = vscode / "settings.json"
exts = vscode / "extensions.json"

if mode == "status":
    if settings.exists():
        sdata = load_jsonc(settings)
        if sdata is None:
            print("settings=unparsable")
        else:
            libs = sdata.get(KEY)
            libs = libs if isinstance(libs, list) else []
            ours = [e for e in libs if is_ours(e)]
            good = [e for e in ours
                    if e.get("entryId") in ids and e.get("file") in files]
            missing = len(ids - {e.get("entryId") for e in good})
            stale = len(ours) - len(good)
            user = len(libs) - len(ours)
            state = "ok" if (missing == 0 and stale == 0) else "refresh"
            print(f"settings={state} expected={len(entries)} "
                  f"missing={missing} stale={stale} user={user}")
    else:
        print(f"settings=absent expected={len(entries)} "
              f"missing={len(entries)} stale=0 user=0")
    if exts.exists():
        edata = load_jsonc(exts)
        if edata is None:
            print("rec=unparsable")
        else:
            recs = edata.get("recommendations")
            recs = recs if isinstance(recs, list) else []
            print("rec=" + ("yes" if EXT_ID in recs else "no"))
    else:
        print("rec=no")
    sys.exit(0)

# ---- apply ----
if vscode.exists() and not vscode.is_dir():
    sys.exit("ERROR: .vscode exists but is not a directory")

notes = []

sdata = load_jsonc(settings)
if sdata is None and settings.exists():
    print("WARNING: .vscode/settings.json exists but could not be parsed "
          "(JSONC with trailing commas?). Paste this into it manually:",
          file=sys.stderr)
    print(json.dumps({KEY: entries}, indent=2), file=sys.stderr)
    notes.append("settings.json: manual paste (see snippet above)")
else:
    data = sdata if sdata is not None else {}
    libs = data.get(KEY)
    if not isinstance(libs, list):
        libs = []
        data[KEY] = libs
    libs[:] = [e for e in libs if not is_ours(e)]
    libs.extend(entries)
    settings.parent.mkdir(parents=True, exist_ok=True)
    write_json(settings, data)
    notes.append(f"settings.json: {len(entries)} libraries wired")

edata = load_jsonc(exts)
if edata is None and exts.exists():
    print("WARNING: .vscode/extensions.json could not be parsed; add "
          '"hediet.vscode-drawio" to its recommendations manually.',
          file=sys.stderr)
    notes.append("extensions.json: manual")
else:
    ed = edata if edata is not None else {}
    recs = ed.get("recommendations")
    if not isinstance(recs, list):
        recs = []
        ed["recommendations"] = recs
    if EXT_ID not in recs:
        recs.append(EXT_ID)
        exts.parent.mkdir(parents=True, exist_ok=True)
        write_json(exts, ed)
        notes.append("extensions.json: recommends hediet.vscode-drawio")
    else:
        notes.append("extensions.json: already recommends it")

print(" · ".join(notes))
PYEOF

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

# --- VS Code check (report only — the script never installs the extension) ----
# Detection tries two paths; a miss on one is not a verdict:
#   1. every VS Code-family CLI on PATH (code, code-insiders, codium,
#      cursor, code-oss) via --list-extensions — lists the default
#      profile only
#   2. the extensions directories on disk (~/.vscode/extensions, ...) —
#      catches installs no CLI can see: no CLI on PATH (macOS without
#      the "Install 'code' command" step, tarball installs), extensions
#      under a non-default profile, or the extension living in a second
#      editor (e.g. Insiders) while a different CLI answers first
EXT="missing"
EXT_VIA=""
CLIS=""
EXT_DIRS=""
for cli in code code-insiders codium cursor code-oss; do
    command -v "$cli" >/dev/null 2>&1 || continue
    CLIS="${CLIS:+$CLIS, }$cli"
    if [ -z "$EXT_VIA" ]; then
        if "$cli" --list-extensions 2>/dev/null | grep -Eqi '^hediet\.vscode-drawio(@|$)'; then
            EXT_VIA="$cli --list-extensions"
        fi
    fi
done
for d in "$HOME/.vscode/extensions" "$HOME/.vscode-insiders/extensions" \
         "$HOME/.vscode-oss/extensions" "$HOME/.vscode-server/extensions" \
         "$HOME/.cursor/extensions"; do
    [ -d "$d" ] || continue
    EXT_DIRS="${EXT_DIRS:+$EXT_DIRS }$d"
    if [ -z "$EXT_VIA" ]; then
        for p in "$d"/hediet.vscode-drawio-*; do
            if [ -e "$p" ]; then EXT_VIA="$d"; break; fi
        done
    fi
done
if [ -n "$EXT_VIA" ]; then
    EXT="installed"
elif [ -z "$CLIS" ] && [ -z "$EXT_DIRS" ]; then
    EXT="no-vscode"
fi
MARKET="https://marketplace.visualstudio.com/items?itemName=hediet.vscode-drawio"

echo
sub "  VS Code check (report only — the script never installs the extension):"
if [ -n "$CLIS" ]; then
    sub "    environment — VS Code CLI on PATH: $CLIS"
elif [ -n "$EXT_DIRS" ]; then
    sub "    environment — no VS Code CLI on PATH; extensions dir(s) found: $EXT_DIRS"
else
    sub "    environment — VS Code not detected (no CLI on PATH, no extensions dir)"
fi
case "$EXT" in
    installed)
        sub "    extension   — hediet.vscode-drawio installed ✓ (detected via $EXT_VIA)" ;;
    missing)
        sub "    extension   — hediet.vscode-drawio NOT installed"
        sub "    → install it yourself, if you want the editor integration: $MARKET"
        sub "      (re-run this script after installing it to wire up this workspace)" ;;
    *)
        sub "    extension   — cannot check (no VS Code CLI, no extensions dir)"
        sub "    → if you use VS Code, install the extension yourself: $MARKET"
        sub "      (re-run this script after installing it to wire up this workspace)" ;;
esac

# --- existing installation: version marker + integrity -------------------------
INSTALLED=""
[ -f "$DIR/.version" ] && INSTALLED="$(cat "$DIR/.version")"

HAVE_SUM=0
MOD_LIST=""; MISS_LIST=""; EXTRA_LIST=""
if [ -f "$DIR/.sha256" ] && command -v sha256sum >/dev/null 2>&1; then
    HAVE_SUM=1
    ( cd "$DIR" && sha256sum --quiet -c .sha256 ) >"$TMP/verify.out" 2>&1 || true
    MOD_LIST="$(sed -n 's/: FAILED$//p' "$TMP/verify.out" || true)"
    MISS_LIST="$(sed -n 's/: FAILED open or read$//p' "$TMP/verify.out" || true)"
    find "$DIR/libraries" "$DIR/icons" "$DIR/groups" -type f 2>/dev/null \
        | sed "s|^$DIR/||" | LC_ALL=C sort > "$TMP/paths.old" || true
    awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print }' "$DIR/.sha256" \
        | LC_ALL=C sort > "$TMP/pkg.paths"
    EXTRA_LIST="$(comm -23 "$TMP/paths.old" "$TMP/pkg.paths" || true)"
fi
MOD_N=$(count "$MOD_LIST")
MISS_N=$(count "$MISS_LIST")
EXTRA_N=$(count "$EXTRA_LIST")

# Package action: new | update | repair | uptodate
PKG="new"
if [ -n "$INSTALLED" ] || [ -e "$DIR/libraries" ] || [ -e "$DIR/icons" ] || [ -e "$DIR/groups" ]; then
    if [ "$INSTALLED" = "$REF" ]; then
        if [ "$MOD_N" -gt 0 ] || [ "$MISS_N" -gt 0 ]; then PKG="repair"; else PKG="uptodate"; fi
    else
        PKG="update"
    fi
fi

# --- fetch + stage the release (before the plan, so it is exact) ---------------
STAGE=""
if [ "$PKG" != "uptodate" ]; then
    begin "Fetching release"
    TARBALL="https://codeload.github.com/$REPO/tar.gz/$REF"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$TARBALL" -o "$TMP/shapes.tar.gz"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$TMP/shapes.tar.gz" "$TARBALL"
    else
        echo; die "need curl or wget"
    fi
    # The tarball root directory varies with the ref (tag v5.9 -> drawio-libraries-5.9).
    ROOT_DIR="$(tar -tzf "$TMP/shapes.tar.gz" | head -1 | cut -d/ -f1)"
    tar -xzf "$TMP/shapes.tar.gz" -C "$TMP" \
        "$ROOT_DIR/libraries" "$ROOT_DIR/src/icons" "$ROOT_DIR/src/groups"
    STAGE="$TMP/stage"
    mkdir -p "$STAGE"
    mv "$TMP/$ROOT_DIR/libraries" "$STAGE/libraries"
    mv "$TMP/$ROOT_DIR/src/icons"  "$STAGE/icons"
    mv "$TMP/$ROOT_DIR/src/groups" "$STAGE/groups"
    if command -v sha256sum >/dev/null 2>&1; then
        ( cd "$STAGE" && find libraries icons groups -type f -exec sha256sum {} + ) \
            | awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print h "  " $0 }' \
            | LC_ALL=C sort -k2 > "$TMP/stage.sha256"
        awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print }' "$TMP/stage.sha256" \
            | LC_ALL=C sort > "$TMP/paths.new"
    fi
    end "$(du -h "$TMP/shapes.tar.gz" | cut -f1) — nothing is written before you confirm"
fi

# --- update diff: old manifest vs new manifest ---------------------------------
CH_N=0; AD_N=0; RM_N=0
if [ -f "$DIR/.sha256" ] && [ -f "$TMP/stage.sha256" ]; then
    awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print $0 "\t" h }' "$DIR/.sha256" > "$TMP/old.tsv"
    awk '{ h=$1; sub(/^[0-9a-f]+ +/, ""); print $0 "\t" h }' "$TMP/stage.sha256" > "$TMP/new.tsv"
    DIFF="$(awk -F'\t' '
        NR==FNR { o[$1]=$2; next }
        { if ($1 in o) { if (o[$1] != $2) c++ } else a++; s[$1] }
        END { for (p in o) if (!(p in s)) r++; printf "%d %d %d", c+0, a+0, r+0 }
    ' "$TMP/old.tsv" "$TMP/new.tsv")"
    CH_N=$(printf '%s' "$DIFF" | cut -d' ' -f1)
    AD_N=$(printf '%s' "$DIFF" | cut -d' ' -f2)
    RM_N=$(printf '%s' "$DIFF" | cut -d' ' -f3)
fi
PKG_TOTAL=0
if [ -f "$TMP/stage.sha256" ]; then
    PKG_TOTAL=$(wc -l < "$TMP/stage.sha256" | tr -d ' ')
elif [ -f "$DIR/.sha256" ]; then
    PKG_TOTAL=$(wc -l < "$DIR/.sha256" | tr -d ' ')
fi

# --- workspace wiring status (needs the staged package when updating) -----------
PY_OK=0
command -v python3 >/dev/null 2>&1 && PY_OK=1
SETTINGS="nopython"; WEXP=0; WMISS=0; WSTALE=0; WUSER=0; REC="nopython"
if [ "$PY_OK" = 1 ]; then
    SRC="$DIR"; [ -n "$STAGE" ] && SRC="$STAGE"
    STAT="$(python3 "$TMP/wire.py" "$SRC" status "$DIR")"
    for kv in $STAT; do
        case "$kv" in
            settings=*) SETTINGS="${kv#settings=}" ;;
            expected=*) WEXP="${kv#expected=}" ;;
            missing=*)  WMISS="${kv#missing=}" ;;
            stale=*)    WSTALE="${kv#stale=}" ;;
            user=*)     WUSER="${kv#user=}" ;;
            rec=*)      REC="${kv#rec=}" ;;
        esac
    done
fi
WIRE_PENDING=0
[ "$SETTINGS" = "ok" ] || WIRE_PENDING=1
[ "$REC" = "yes" ] || WIRE_PENDING=1
# Wiring is offered only when the extension is really installed.
WIRE_OFFERED=0
[ "$WIRE_PENDING" = 1 ] && [ "$EXT" = "installed" ] && WIRE_OFFERED=1
PKG_PENDING=0
[ "$PKG" != "uptodate" ] && PKG_PENDING=1

# --- nothing to do? ---------------------------------------------------------------
if [ "$PKG_PENDING" = 0 ] && [ "$WIRE_PENDING" = 0 ]; then
    echo
    ok "Everything is up to date — nothing to do."
    if [ "$HAVE_SUM" = 1 ]; then
        sub "  $DIR/ @ $REF — $PKG_TOTAL files verified against .sha256"
    else
        sub "  $DIR/ @ $REF (integrity manifest not available)"
    fi
    sub "  .vscode/settings.json wired ($WEXP libraries) ·"
    sub "  .vscode/extensions.json recommends hediet.vscode-drawio"
    [ "$EXTRA_N" -gt 0 ] && sub "  note: $EXTRA_N extra file(s) in $DIR/ are not from the package (left alone)"
    exit 0
fi
if [ "$PKG_PENDING" = 0 ] && [ "$WIRE_OFFERED" = 0 ]; then
    # wiring needed, but the extension is not installed — nothing to prompt
    echo
    sub "  1) VS Code wiring — skipped: the extension is not installed (see the check above)"
    if [ "$HAVE_SUM" = 1 ]; then
        sub "  2) $DIR/ @ $REF — up to date · $PKG_TOTAL files verified (nothing to do)"
    else
        sub "  2) $DIR/ @ $REF — up to date (nothing to do)"
    fi
    echo
    ok "Nothing to do — install the extension and re-run to wire up this workspace."
    exit 0
fi

# --- plan -------------------------------------------------------------------------
echo
hdr "  It asks for two things:"
sub "    1) wire up this project for the extension (.vscode/, per project)"
sub "    2) install the $DIR/ package into this project (per project)"
echo

sub "  1) VS Code wiring:"
if [ "$WIRE_OFFERED" = 1 ]; then
    case "$SETTINGS" in
        ok)
            sub "     .vscode/settings.json — already wired ($WEXP libraries) — nothing to do" ;;
        absent)
            sub "     .vscode/settings.json — not configured → will add $WEXP library entries" ;;
        refresh)
            sub "     .vscode/settings.json — will refresh: add $WMISS missing, remove $WSTALE stale → $WEXP correct"
            [ "$WUSER" -gt 0 ] && sub "       (your $WUSER custom entries are kept)" ;;
        unparsable)
            sub "     .vscode/settings.json — could not parse → will print a manual snippet" ;;
        *)
            sub "     .vscode/settings.json — python3 not found → will print a manual snippet" ;;
    esac
    case "$REC" in
        yes)
            sub "     .vscode/extensions.json — already recommends hediet.vscode-drawio — nothing to do" ;;
        no)
            sub "     .vscode/extensions.json — will recommend hediet.vscode-drawio" ;;
        *)
            sub "     .vscode/extensions.json — could not handle automatically → manual" ;;
    esac
elif [ "$WIRE_PENDING" = 0 ]; then
    sub "     already wired ($WEXP libraries) — nothing to do"
else
    sub "     skipped — the extension is not installed (see the check above);"
    sub "     re-run this script after installing it"
fi
echo

sub "  2) this project:"
case "$PKG" in
    new)
        sub "     $DIR/ — new install @ $REF. It will contain:"
        show_tree "$STAGE"
        ;;
    update)
        sub "     $DIR/ — update ${INSTALLED:-existing install (no version marker)} → $REF:"
        if [ -f "$DIR/.sha256" ]; then
            sub "       $PKG_TOTAL files: $CH_N updated · $AD_N added · $RM_N removed (from the release)"
        else
            sub "       full refresh (previous install has no integrity manifest)"
        fi
        if [ "$MOD_N" -gt 0 ]; then
            sub "       ⚠ $MOD_N locally modified file(s) will be reset to the released version:"
            print_list "$MOD_LIST" "         "
        fi
        [ "$MISS_N" -gt 0 ] && sub "       $MISS_N missing file(s) will be restored"
        [ "$EXTRA_N" -gt 0 ] && sub "       $EXTRA_N extra file(s) not from the package — left alone"
        show_tree "$STAGE"
        ;;
    repair)
        sub "     $DIR/ @ $REF — up to date, but the integrity check found:"
        if [ "$MOD_N" -gt 0 ]; then
            sub "       ⚠ $MOD_N modified file(s) — will be restored:"
            print_list "$MOD_LIST" "         "
        fi
        if [ "$MISS_N" -gt 0 ]; then
            sub "       $MISS_N missing file(s) — will be restored:"
            print_list "$MISS_LIST" "         "
        fi
        [ "$EXTRA_N" -gt 0 ] && sub "       $EXTRA_N extra file(s) not from the package — left alone"
        ;;
    uptodate)
        if [ "$HAVE_SUM" = 1 ]; then
            sub "     $DIR/ @ $REF — up to date · $PKG_TOTAL files verified (nothing to do)"
        else
            sub "     $DIR/ @ $REF — up to date · integrity manifest not available (nothing to do)"
        fi
        ;;
esac

# --- prompt 1: wiring (only when the extension is really installed) ---------------
DO_WIRE=0
WIRE_DEFERRED=0
if [ "$WIRE_OFFERED" = 1 ]; then
    echo
    if [ -n "$YES" ] || confirm "Wire up VS Code for this project? (.vscode/settings.json + .vscode/extensions.json)"; then
        DO_WIRE=1
    else
        sub "  Skipped — .vscode/ left unchanged."
    fi
fi

# --- prompt 2: the package ----------------------------------------------------------
DO_PROJ=0
if [ "$PKG_PENDING" = 1 ]; then
    echo
    case "$PKG" in
        new)     Q="Install $DIR/ @ $REF into this project?" ;;
        update)  Q="Update $DIR/ to $REF in this project?" ;;
        repair)  Q="Restore the modified/missing $DIR/ files in this project?" ;;
    esac
    if [ -n "$YES" ] || confirm "$Q"; then
        DO_PROJ=1
    else
        sub "  Skipped — $DIR/ left unchanged."
    fi
fi

# --- apply: package first, then wiring ----------------------------------------------
if [ "$DO_PROJ" = 1 ]; then
    case "$PKG" in
        new)
            begin "  Installing"
            mkdir -p "$DIR"
            mv "$STAGE/libraries" "$STAGE/icons" "$STAGE/groups" "$DIR/"
            end "$(pkg_counts "$DIR")"
            ;;
        update)
            begin "  Updating"
            cp -R "$STAGE/libraries" "$STAGE/icons" "$STAGE/groups" "$DIR/"
            if [ -f "$TMP/pkg.paths" ] && [ -f "$TMP/paths.new" ]; then
                # remove files that belonged to the old package but not the new
                # one (pkg.paths = old manifest, so user extras are untouched)
                comm -23 "$TMP/pkg.paths" "$TMP/paths.new" | while IFS= read -r f; do
                    rm -f "$DIR/$f"
                done
                find "$DIR/libraries" "$DIR/icons" "$DIR/groups" -type d -empty -delete 2>/dev/null || true
            fi
            end "$(pkg_counts "$DIR")"
            ;;
        repair)
            begin "  Restoring"
            { printf '%s\n' "$MOD_LIST"; printf '%s\n' "$MISS_LIST"; } | while IFS= read -r f; do
                [ -n "$f" ] || continue
                mkdir -p "$DIR/$(dirname "$f")"
                cp "$STAGE/$f" "$DIR/$f"
            done
            end "$((MOD_N + MISS_N)) file(s) restored"
            ;;
    esac
    begin "  Stamping"
    printf '%s\n' "$REF" > "$DIR/.version"
    if [ -f "$TMP/stage.sha256" ]; then
        cp "$TMP/stage.sha256" "$DIR/.sha256"
        end ".version = $REF · .sha256 ($PKG_TOTAL files)"
    else
        end ".version = $REF (no .sha256 — sha256sum unavailable)"
    fi
    if [ -f "$DIR/.sha256" ]; then
        begin "  Verifying"
        ( cd "$DIR" && sha256sum --quiet -c .sha256 ) >/dev/null 2>&1
        end "$PKG_TOTAL files OK"
    fi
fi
if [ "$DO_WIRE" = 1 ]; then
    if [ "$PKG_PENDING" = 0 ] || [ "$DO_PROJ" = 1 ]; then
        begin "  Wiring workspace"
        if [ "$PY_OK" = 1 ]; then
            WIRE="$(python3 "$TMP/wire.py" "$DIR" apply "$DIR")"
            end "$WIRE"
        else
            echo "python3 not found — the shapes are installed, but VS Code is not" >&2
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
    else
        sub "  Wiring deferred — $DIR/ was not installed; re-run and install the"
        sub "  files to complete the VS Code wiring."
        WIRE_DEFERRED=1
    fi
fi

# --- done ------------------------------------------------------------------------------
APPLIED=0
[ "$DO_PROJ" = 1 ] && APPLIED=1
[ "$DO_WIRE" = 1 ] && [ "$WIRE_DEFERRED" = 0 ] && APPLIED=1
if [ "$APPLIED" != 1 ]; then
    echo
    echo "Aborted — nothing was changed."
    exit 1
fi

echo
ok "Done — $REPO@$REF"
if [ "$EXT" = "installed" ]; then
    if [ "$DO_WIRE" = 1 ] && [ "$WIRE_DEFERRED" = 0 ]; then
        sub "  VS Code — extension installed · workspace wired"
    elif [ "$WIRE_DEFERRED" = 1 ]; then
        sub "  VS Code — extension installed · wiring deferred (re-run after installing $DIR/)"
    elif [ "$WIRE_OFFERED" = 1 ]; then
        sub "  VS Code — extension installed · wiring skipped (declined)"
    else
        sub "  VS Code — extension installed · workspace already wired"
    fi
elif [ "$EXT" = "missing" ]; then
    sub "  VS Code — extension NOT installed (install it yourself: $MARKET); wiring skipped"
else
    sub "  VS Code — not detected (no CLI on PATH, no extensions dir); wiring skipped — $MARKET"
fi
if [ "$DO_PROJ" = 1 ]; then
    if [ "$PKG_TOTAL" -gt 0 ]; then
        sub "  $DIR/ @ $REF — $PKG_TOTAL files verified"
    else
        sub "  $DIR/ @ $REF — installed"
    fi
    if [ "$DO_WIRE" = 1 ] && [ "$WIRE_DEFERRED" = 0 ]; then
        sub "     reload the VS Code window; the HWC groups appear in the shapes sidebar"
    fi
    sub "     your agent finds the shapes under $DIR/"
elif [ "$PKG_PENDING" = 0 ]; then
    sub "  $DIR/ — already up to date"
else
    sub "  $DIR/ — not changed (skipped)"
fi
sub "  Re-run this script any time, in any project: it detects the installed"
sub "  version, updates when a newer release exists, restores modified or"
sub "  missing files, and skips what is already done."
