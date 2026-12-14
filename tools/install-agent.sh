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
    exit 2
}

while [ $# -gt 0 ]; do
    case "$1" in
        --agent) AGENT="${2:-}"; shift 2 ;;
        --dir)   CUSTOM_DIR="${2:-}"; shift 2 ;;
        -h|--help) usage ;;
        *) echo "install-agent.sh: unknown option: $1" >&2; usage ;;
    esac
done

[ -n "$AGENT" ] && [ -n "$CUSTOM_DIR" ] && {
    echo "install-agent.sh: use either --agent or --dir, not both" >&2; exit 2;
}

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

TARGETS=""
if [ -n "$CUSTOM_DIR" ]; then
    TARGETS="$CUSTOM_DIR"
elif [ -n "$AGENT" ] && [ "$AGENT" != "all" ]; then
    case "$AGENT" in
        opencode|claude|cursor) TARGETS="$(agent_dir "$AGENT")" ;;
        *) echo "install-agent.sh: unknown agent '$AGENT' (opencode|claude|cursor|all)" >&2; exit 2 ;;
    esac
else
    for a in opencode claude cursor; do
        d="$(agent_dir "$a")"
        [ -d "$(dirname "$d")" ] && TARGETS="$TARGETS $d"
    done
    if [ -z "$TARGETS" ] && [ "$AGENT" = "all" ]; then
        for a in opencode claude cursor; do TARGETS="$TARGETS $(agent_dir "$a")"; done
    fi
    [ -z "$TARGETS" ] && {
        echo "install-agent.sh: no agent detected." >&2
        echo "Install opencode (https://opencode.ai), Claude Code or Cursor first," >&2
        echo "or pick one explicitly:  bash install-agent.sh --agent opencode" >&2
        exit 1;
    }
fi

# --- install ----------------------------------------------------------------
for target in $TARGETS; do
    mkdir -p "$target"
    rm -rf "$target/drawio"
    cp -r "$SKILL" "$target/drawio"
    echo "installed drawio skill -> $target/drawio"
done

echo
echo "Done. Start a new agent session and ask for a diagram, e.g.:"
echo "  'create a .drawio of a Huawei Cloud architecture: an ELB in front of"
echo "   two ECS servers, RDS behind them, and an MRS cluster'"
