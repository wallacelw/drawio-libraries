#!/bin/sh
# install-shapes.sh — install the Huawei Cloud draw.io shapes into the
# current project, for the Draw.io Integration VS Code extension and
# for your AI coding agent (opencode, Claude Code, Cursor, ...).
#
# It does two things:
#   1. installs the drawio-shapes/ package into the project (per project)
#   2. sets up VS Code: the extension (user-level, installed once per
#      machine — later runs detect it and skip) and this workspace's
#      .vscode/settings.json + .vscode/extensions.json (per project)
#
# Version-aware and idempotent — safe to re-run in any project at any
# time; it detects what is already done and only changes what is needed:
#   - the installed version is recorded in drawio-shapes/.version and
#     compared against the latest release; outdated -> safe upgrade
#   - every installed file is verified against drawio-shapes/.sha256;
#     modified or missing files are offered for restore, extra files
#     are left alone
#   - VS Code steps that are already done are reported and skipped
#
# Usage (from your project root):
#   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-shapes.sh | bash
#
#   bash install-shapes.sh                  # latest release -> ./drawio-shapes
#   bash install-shapes.sh --ref v5.13     # pin a tag, branch or commit
#   bash install-shapes.sh --dir my-shapes # custom install directory
#   bash install-shapes.sh --yes           # skip the confirmation prompt
#
# Shows a plan and asks for confirmation before touching anything.
# No sudo; writes only under the current directory.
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

It does two things:
  1. installs the drawio-shapes/ package into the project (per project):
     libraries/ (16 draw.io libraries), icons/ (276 SVGs by category),
     groups/ (11 container templates), plus a .version marker and a
     .sha256 integrity manifest
  2. sets up VS Code: the Draw.io Integration extension (user-level,
     installed once per machine — later runs detect it and skip) and
     this workspace's .vscode/settings.json + .vscode/extensions.json

Version-aware and idempotent — safe to re-run in any project at any
time; it detects what is already done and only changes what is needed:
  - drawio-shapes/ outdated      -> safely upgrades to the latest release
  - files modified or missing     -> offers to restore them (verified
                                    against the .sha256 manifest)
  - VS Code already configured   -> reported and skipped

Usage (from your project root):
  bash install-shapes.sh                  # latest release -> ./drawio-shapes
  bash install-shapes.sh --ref v5.13     # pin a tag, branch or commit
  bash install-shapes.sh --dir my-shapes # custom install directory
  bash install-shapes.sh --yes           # skip the confirmation prompt

Shows a plan and asks for confirmation before touching anything.
No sudo; writes only under the current directory.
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

# --- VS Code state --------------------------------------------------------------
VSCODE_CLI="$(command -v code 2>/dev/null || command -v code-insiders 2>/dev/null || true)"
EXT="no-cli"; EXT_ACT=0
if [ -n "$VSCODE_CLI" ]; then
    if "$VSCODE_CLI" --list-extensions 2>/dev/null | grep -Eq '^hediet\.vscode-drawio(@|$)'; then
        EXT="installed"
    else
        EXT="missing"; EXT_ACT=1
    fi
fi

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
WIRE_ACT=0
[ "$SETTINGS" = "ok" ] || WIRE_ACT=1
[ "$REC" = "yes" ] || WIRE_ACT=1

# --- nothing to do? ---------------------------------------------------------------
ACTIONS=0
[ "$PKG" != "uptodate" ] && ACTIONS=1
[ "$EXT_ACT" = 1 ] && ACTIONS=1
[ "$WIRE_ACT" = 1 ] && ACTIONS=1
if [ "$ACTIONS" = 0 ]; then
    echo
    ok "Everything is up to date — nothing to do."
    if [ "$HAVE_SUM" = 1 ]; then
        sub "  1) $DIR/ @ $REF — $PKG_TOTAL files verified against .sha256"
    else
        sub "  1) $DIR/ @ $REF (integrity manifest not available)"
    fi
    sub "  2) VS Code — extension installed · settings.json wired"
    sub "     ($WEXP libraries) · extensions.json recommends hediet.vscode-drawio"
    [ "$EXTRA_N" -gt 0 ] && sub "  note: $EXTRA_N extra file(s) in $DIR/ are not from the package (left alone)"
    exit 0
fi

# --- plan -------------------------------------------------------------------------
echo
hdr "  This script does two things:"
sub "    1) install the $DIR/ shape package into this project (per project)"
sub "    2) set up VS Code: the extension (user-level, once per machine)"
sub "       and this workspace's settings (per project)"
echo

case "$PKG" in
    new)
        sub "  1) $DIR/ — new install @ $REF. It will contain:"
        show_tree "$STAGE"
        ;;
    update)
        sub "  1) $DIR/ — update ${INSTALLED:-existing install (no version marker)} → $REF:"
        if [ -f "$DIR/.sha256" ]; then
            sub "     $PKG_TOTAL files: $CH_N updated · $AD_N added · $RM_N removed (from the release)"
        else
            sub "     full refresh (previous install has no integrity manifest)"
        fi
        if [ "$MOD_N" -gt 0 ]; then
            sub "     ⚠ $MOD_N locally modified file(s) will be reset to the released version:"
            print_list "$MOD_LIST" "       "
        fi
        [ "$MISS_N" -gt 0 ] && sub "     $MISS_N missing file(s) will be restored"
        [ "$EXTRA_N" -gt 0 ] && sub "     $EXTRA_N extra file(s) not from the package — left alone"
        show_tree "$STAGE"
        ;;
    repair)
        sub "  1) $DIR/ @ $REF — up to date, but the integrity check found:"
        if [ "$MOD_N" -gt 0 ]; then
            sub "     ⚠ $MOD_N modified file(s) — will be restored:"
            print_list "$MOD_LIST" "       "
        fi
        if [ "$MISS_N" -gt 0 ]; then
            sub "     $MISS_N missing file(s) — will be restored:"
            print_list "$MISS_LIST" "       "
        fi
        [ "$EXTRA_N" -gt 0 ] && sub "     $EXTRA_N extra file(s) not from the package — left alone"
        ;;
    uptodate)
        sub "  1) $DIR/ @ $REF — up to date · $PKG_TOTAL files verified (nothing to do)"
        ;;
esac

echo
sub "  2) VS Code:"
if [ "$EXT" = "installed" ]; then
    sub "     • extension (user-level, done once per machine, then skipped):"
    sub "       hediet.vscode-drawio — already installed — nothing to do"
elif [ "$EXT" = "missing" ]; then
    sub "     • extension (user-level, done once per machine, then skipped):"
    sub "       hediet.vscode-drawio — not installed → will install via the \`code\` CLI"
else
    sub "     • extension (user-level, done once per machine, then skipped):"
    sub "       \`code\` CLI not found — will only add the workspace recommendation;"
    sub "       install the extension from the VS Code marketplace once"
fi
sub "     • this workspace (per project):"
case "$SETTINGS" in
    ok)
        sub "       .vscode/settings.json — already wired ($WEXP libraries) — nothing to do" ;;
    absent)
        sub "       .vscode/settings.json — not configured → will add $WEXP library entries" ;;
    refresh)
        sub "       .vscode/settings.json — will refresh: add $WMISS missing, remove $WSTALE stale → $WEXP correct"
        [ "$WUSER" -gt 0 ] && sub "       (your $WUSER custom entries are kept)" ;;
    unparsable)
        sub "       .vscode/settings.json — could not parse → will print a manual snippet" ;;
    *)
        sub "       .vscode/settings.json — python3 not found → will print a manual snippet" ;;
esac
case "$REC" in
    yes)
        sub "       .vscode/extensions.json — already recommends hediet.vscode-drawio — nothing to do" ;;
    no)
        sub "       .vscode/extensions.json — will recommend hediet.vscode-drawio" ;;
    *)
        sub "       .vscode/extensions.json — could not handle automatically → manual" ;;
esac

echo
if [ -z "$YES" ]; then
    confirm "Proceed?" || { echo; echo "Aborted — nothing was changed."; exit 1; }
    echo
fi

# --- apply 1) the package -----------------------------------------------------------
if [ "$PKG" != "uptodate" ]; then
    echo
    hdr "  1) $DIR/"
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

# --- apply 2) VS Code ------------------------------------------------------------------
if [ "$EXT_ACT" = 1 ] || [ "$WIRE_ACT" = 1 ]; then
    echo
    hdr "  2) VS Code"
    if [ "$EXT" = "installed" ]; then
        begin "  Extension"
        end "hediet.vscode-drawio already installed — skipped (done once per machine)"
    elif [ "$EXT" = "missing" ]; then
        begin "  Extension"
        if "$VSCODE_CLI" --install-extension hediet.vscode-drawio >/dev/null 2>&1; then
            end "hediet.vscode-drawio installed (user-level — done once per machine; later runs skip)"
        else
            echo
            echo "  warning: the \`code\` CLI could not install hediet.vscode-drawio —" >&2
            echo "  install it from the VS Code marketplace once" >&2
        fi
    fi
    if [ "$WIRE_ACT" = 1 ]; then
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
    fi
fi

# --- done ------------------------------------------------------------------------------
echo
ok "Done — $REPO@$REF"
sub "  Re-run this script any time, in any project: it detects the installed"
sub "  version, updates when a newer release exists, restores modified or"
sub "  missing files, and skips what is already done."
sub "  Reload the VS Code window; the HWC groups appear in the shapes sidebar,"
sub "  and your agent finds the shapes under $DIR/."
