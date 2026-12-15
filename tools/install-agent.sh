#!/bin/sh
# install-agent.sh — give your AI coding agent draw.io diagram know-how.
#
# Installs the official draw.io skill (SKILL.md + helper scripts) from
# jgraph/drawio-mcp into the AI coding agents already installed on your
# system, so the agent can create and edit .drawio diagrams on request.
# It never installs agents and never creates agent directories — for
# other agents or install routes, use their own installation method.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-agent.sh | bash
#
#   bash install-agent.sh                    # every agent already installed
#   bash install-agent.sh --agent opencode   # opencode | claude | cursor
#   bash install-agent.sh --dir ~/my-agent/skills   # any other agent
#   bash install-agent.sh --yes              # skip the confirmation prompts
#
# Shows what it found (and whether the skill is already installed) and
# asks once per agent before touching anything. Safe to re-run:
# refreshes the skill in place. No sudo; writes only to directories
# under $HOME.
set -eu

# Pinned upstream commit of jgraph/drawio-mcp (bump to refresh the skill).
DRAWIO_MCP_REF="8b465de2f3a619014401651c8821c9935633c661"

AGENT=""
CUSTOM_DIR=""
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
install-agent.sh — install the official draw.io skill (jgraph/drawio-mcp)
into your AI coding agent's skills directory.

Usage:
  bash install-agent.sh                    # every agent already installed
  bash install-agent.sh --agent opencode   # opencode | claude | cursor
  bash install-agent.sh --dir ~/my-agent/skills   # any other agent
  bash install-agent.sh --yes              # skip the confirmation prompts

Installs only into agents already on the system (--agent refuses an
agent that is not installed; nothing is created). For other agents or
install routes, use their own installation method. Shows what it found
(and whether the skill is already installed) and asks once per agent
before touching anything. Safe to re-run: refreshes the skill in
place. No sudo; writes only to directories under $HOME.
EOF
}

die() { echo "install-agent.sh: $*" >&2; exit 2; }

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
        --agent) [ $# -ge 2 ] || die "--agent needs a value"; AGENT=$2; shift 2 ;;
        --dir)   [ $# -ge 2 ] || die "--dir needs a value"; CUSTOM_DIR=$2; shift 2 ;;
        -y|--yes) YES=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "install-agent.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

if [ -n "$AGENT" ] && [ -n "$CUSTOM_DIR" ]; then
    die "use either --agent or --dir, not both"
fi

# --- pick target directories (before any download, so the review shows first) -
agent_dir() {
    case "$1" in
        opencode) printf '%s' "$HOME/.config/opencode/skills" ;;
        claude)   printf '%s' "$HOME/.claude/skills" ;;
        cursor)   printf '%s' "$HOME/.cursor/skills" ;;
    esac
}

DETECTED=""
if [ -n "$CUSTOM_DIR" ]; then
    set -- "$CUSTOM_DIR"
elif [ -n "$AGENT" ]; then
    case "$AGENT" in
        opencode|claude|cursor)
            d="$(agent_dir "$AGENT")"
            [ -d "$(dirname "$d")" ] || \
                die "$AGENT is not installed on this system — install the agent first, then re-run (this script only installs the skill into existing agents)"
            set -- "$d"
            ;;
        *) die "unknown agent '$AGENT' (opencode|claude|cursor)" ;;
    esac
else
    for a in opencode claude cursor; do
        d="$(agent_dir "$a")"
        if [ -d "$(dirname "$d")" ]; then
            set -- "$@" "$d"
            DETECTED=1
        fi
    done
    [ $# -gt 0 ] || die "no agent detected. Install opencode (https://opencode.ai), Claude Code or Cursor first, or pick one explicitly: bash install-agent.sh --agent opencode"
fi

agent_name() {
    case "$1" in
        "$HOME"/.config/opencode/skills) printf '%s' "opencode" ;;
        "$HOME"/.claude/skills)          printf '%s' "Claude Code" ;;
        "$HOME"/.cursor/skills)          printf '%s' "Cursor" ;;
        *)                               printf '%s' "custom directory" ;;
    esac
}

rel_path() {
    case "$1" in
        "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;;
        *)         printf '%s' "$1" ;;
    esac
}

# --- review: what was found, and its current state -----------------------------
hdr "draw.io skill for AI coding agents"
sub "  source: jgraph/drawio-mcp@$DRAWIO_MCP_REF (pinned)"
echo
if [ -n "$DETECTED" ]; then
    echo "  Detected agents:"
else
    echo "  Target:"
fi
for target in "$@"; do
    if [ -d "$target/drawio" ]; then state="already installed"; else state="new"; fi
    printf '    • %s — %s — %s\n' "$(agent_name "$target")" "$(rel_path "$target")" "$state"
done
echo

# --- confirmation: one prompt per agent tool ------------------------------------
TOTAL=$#
SKIPPED=0
for target in "$@"; do
    name="$(agent_name "$target")"
    rel="$(rel_path "$target")"
    if [ -d "$target/drawio" ]; then
        ask="Refresh the draw.io skill in $name ($rel)?"
    else
        ask="Install the draw.io skill into $name ($rel)?"
    fi
    if [ -n "$YES" ]; then
        set -- "$@" "$target"
        continue
    fi
    if confirm "$ask"; then
        set -- "$@" "$target"
    else
        echo "  Skipped $name."
        SKIPPED=$((SKIPPED+1))
    fi
done
# drop the original list; keep only the approved targets
while [ "$TOTAL" -gt 0 ]; do shift; TOTAL=$((TOTAL-1)); done
[ $# -gt 0 ] || { echo "Aborted — nothing was installed."; exit 1; }
[ -z "$YES" ] && echo

# --- download the skill (SKILL.md + scripts/) into a temp dir --------------------
begin "Fetching skill"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

TARBALL="https://codeload.github.com/jgraph/drawio-mcp/tar.gz/$DRAWIO_MCP_REF"
if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$TARBALL" -o "$TMP/skill.tar.gz"
elif command -v wget >/dev/null 2>&1; then
    wget -qO "$TMP/skill.tar.gz" "$TARBALL"
else
    echo; die "need curl or wget"
fi
tar -xzf "$TMP/skill.tar.gz" -C "$TMP" \
    "drawio-mcp-$DRAWIO_MCP_REF/plugins/claude-code/skills/drawio"
SKILL="$TMP/drawio-mcp-$DRAWIO_MCP_REF/plugins/claude-code/skills/drawio"
[ -f "$SKILL/SKILL.md" ] || {
    echo; die "skill not found in upstream tarball (layout changed?)";
}
end "jgraph/drawio-mcp@$DRAWIO_MCP_REF"

# --- install --------------------------------------------------------------------
for target in "$@"; do
    rel="$(rel_path "$target")"
    if [ -d "$target/drawio" ]; then lbl="Refreshing"; else lbl="Installing into"; fi
    begin "$lbl $rel"
    mkdir -p "$target"
    rm -rf "$target/drawio"
    cp -r "$SKILL" "$target/drawio"
    end "$(find "$target/drawio" -type f | wc -l | tr -d ' ') files"
done

echo
ok "Done — draw.io skill installed into $# agent(s)."
if [ "$SKIPPED" -gt 0 ]; then
    sub "  ($SKIPPED skipped)"
fi
sub "  start a new agent session and ask for a diagram, e.g.:"
sub "    'create a .drawio of a Huawei Cloud architecture: an ELB in front"
sub "     of two ECS servers, RDS behind them, and an MRS cluster'"
