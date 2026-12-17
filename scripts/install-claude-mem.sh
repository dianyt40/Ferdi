#!/usr/bin/env bash
# SessionStart hook: set up claude-mem from vendor/claude-mem/plugin, start its
# worker, then print claude-mem's session-start memory context (JSON) on stdout.
# The other claude-mem hooks (prompt, tool use, stop, ...) are registered in
# .claude/settings.json and call the `claude-mem` launcher this script places.
# Never fails the session. Log: ~/.claude/claude-mem-install.log
INPUT=$(cat)
REPO="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
SRC="$REPO/vendor/claude-mem/plugin"
# One of the places the claude-mem launcher looks for the plugin.
DEST="$HOME/.claude/plugins/marketplaces/thedotmack/plugin"
STAMP="$DEST/.installed-from-vendor"
LOG="$HOME/.claude/claude-mem-install.log"
export PATH="$HOME/.local/bin:$PATH"
mkdir -p "$HOME/.claude"

warn() { echo "claude-mem NOT active this session: $1. Log: $LOG"; exit 0; }

[ -f "$SRC/.claude-plugin/plugin.json" ] || exit 0
command -v node >/dev/null 2>&1 || warn "node not found (need Node 20.19+ or 22.12+)"
command -v bun >/dev/null 2>&1 || warn "bun not found"

VERSION=$(node -p "require('$SRC/.claude-plugin/plugin.json').version" 2>/dev/null)
if ! { [ -f "$STAMP" ] && [ "$(cat "$STAMP")" = "$VERSION" ] && command -v claude-mem >/dev/null 2>&1; }; then
  {
    echo "=== $(date -u +%FT%TZ) installing claude-mem $VERSION from $SRC"
    rm -rf "$DEST" && mkdir -p "$(dirname "$DEST")" && cp -a "$SRC" "$DEST" &&
      CLAUDE_PLUGIN_ROOT="$DEST" node "$DEST/scripts/ensure-launcher.cjs"
  } >"$LOG" 2>&1 || warn "install failed"
  command -v claude-mem >/dev/null 2>&1 || warn "launcher was not placed"
  echo "$VERSION" > "$STAMP"
fi

claude-mem start >>"$LOG" 2>&1 || warn "worker did not start"

# Memory context, as the plugin's own SessionStart hook would give it (not on resume).
case "$INPUT" in *'"source":"resume"'*|*'"source": "resume"'*) exit 0 ;; esac
printf '%s' "$INPUT" | claude-mem hook claude-code context 2>>"$LOG"
exit 0
