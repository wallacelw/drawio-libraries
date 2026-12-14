#!/bin/sh
# install-agent.sh — give your AI coding agent draw.io diagram know-how.
#
# Installs the official draw.io skill (SKILL.md + helper scripts) from
# jgraph/drawio-mcp into your agent's skills directory, so the agent can
# create and edit .drawio diagrams on request.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/install-agent.sh | bash
#
#   bash install-agent.sh                    # auto-detect installed agents
#   bash install-agent.sh --agent opencode   # opencode | claude | cursor | all
#   bash install-agent.sh --dir ~/my-agent/skills   # any other agent
#
# Safe to re-run: refreshes the skill in place. No sudo; writes only to
# directories under $HOME.
set -eu

# Pinned upstream commit of jgraph/drawio-mcp (bump to refresh the skill).
DRAWIO_MCP_REF="8b465de2f3a619014401651c8821c9935633c661"

AGENT=""
CUSTOM_DIR=""

usage() {
    cat <<'EOF'
install-agent.sh — install the official draw.io skill (jgraph/drawio-mcp)
into your AI coding agent's skills directory.

Usage:
  bash install-agent.sh                    # auto-detect installed agents
  bash install-agent.sh --agent opencode   # opencode | claude | cursor | all
  bash install-agent.sh --dir ~/my-agent/skills   # any other agent

Safe to re-run: refreshes the skill in place. No sudo; writes only to
directories under $HOME.
EOF
}

die() { echo "install-agent.sh: $*" >&2; exit 2; }

while [ $# -gt 0 ]; do
    case "$1" in
        --agent) [ $# -ge 2 ] || die "--agent needs a value"; AGENT=$2; shift 2 ;;
        --dir)   [ $# -ge 2 ] || die "--dir needs a value"; CUSTOM_DIR=$2; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "install-agent.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

if [ -n "$AGENT" ] && [ -n "$CUSTOM_DIR" ]; then
    die "use either --agent or --dir, not both"
fi

# --- download the skill (SKILL.md + scripts/) into a temp dir -------------
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

TARBALL="https://codeload.github.com/jgraph/drawio-mcp/tar.gz/$DRAWIO_MCP_REF"
if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$TARBALL" -o "$TMP/skill.tar.gz"
elif command -v wget >/dev/null 2>&1; then
    wget -qO "$TMP/skill.tar.gz" "$TARBALL"
else
    echo "install-agent.sh: need curl or wget" >&2; exit 1
fi

tar -xzf "$TMP/skill.tar.gz" -C "$TMP" \
    "drawio-mcp-$DRAWIO_MCP_REF/plugins/claude-code/skills/drawio"
SKILL="$TMP/drawio-mcp-$DRAWIO_MCP_REF/plugins/claude-code/skills/drawio"
[ -f "$SKILL/SKILL.md" ] || {
    echo "install-agent.sh: skill not found in upstream tarball (layout changed?)" >&2;
    exit 1;
}

# --- pick target directories ----------------------------------------------
agent_dir() {
    case "$1" in
        opencode) printf '%s' "$HOME/.config/opencode/skills" ;;
        claude)   printf '%s' "$HOME/.claude/skills" ;;
        cursor)   printf '%s' "$HOME/.cursor/skills" ;;
    esac
}

if [ -n "$CUSTOM_DIR" ]; then
    set -- "$CUSTOM_DIR"
elif [ "$AGENT" = "all" ]; then
    set -- "$(agent_dir opencode)" "$(agent_dir claude)" "$(agent_dir cursor)"
elif [ -n "$AGENT" ]; then
    case "$AGENT" in
        opencode|claude|cursor) set -- "$(agent_dir "$AGENT")" ;;
        *) die "unknown agent '$AGENT' (opencode|claude|cursor|all)" ;;
    esac
else
    for a in opencode claude cursor; do
        d="$(agent_dir "$a")"
        [ -d "$(dirname "$d")" ] && set -- "$@" "$d"
    done
    [ $# -gt 0 ] || die "no agent detected. Install opencode (https://opencode.ai), Claude Code or Cursor first, or pick one explicitly: bash install-agent.sh --agent opencode"
fi

# --- install ----------------------------------------------------------------
echo "Installing drawio skill from jgraph/drawio-mcp@$DRAWIO_MCP_REF"
for target in "$@"; do
    mkdir -p "$target"
    rm -rf "$target/drawio"
    cp -r "$SKILL" "$target/drawio"
    echo "installed drawio skill -> $target/drawio"
done

echo
echo "Done. Start a new agent session and ask for a diagram, e.g.:"
echo "  'create a .drawio of a Huawei Cloud architecture: an ELB in front of"
echo "   two ECS servers, RDS behind them, and an MRS cluster'"
