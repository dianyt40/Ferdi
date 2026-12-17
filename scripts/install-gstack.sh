#!/usr/bin/env bash
# Install gstack from vendor/gstack into ~/.claude/skills/gstack (Core-10 skills).
# Run by the SessionStart hook in .claude/settings.json. Skips when the same
# version is already installed. Never fails the session.
REPO="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
SRC="$REPO/vendor/gstack"
DEST="$HOME/.claude/skills/gstack"

[ -f "$SRC/setup" ] || exit 0
command -v bun >/dev/null 2>&1 || { echo "gstack: bun not found, skipped (install Bun 1.4.2+)" >&2; exit 0; }
if [ -f "$DEST/VERSION" ] && [ -x "$DEST/browse/dist/browse" ] && cmp -s "$SRC/VERSION" "$DEST/VERSION"; then
  exit 0
fi

{
  mkdir -p "$HOME/.claude/skills"
  rm -rf "$DEST"
  cp -a "$SRC" "$DEST"
  cd "$DEST" && ./setup --quiet --no-browser --no-plan-tune-hooks
} >/dev/null 2>&1 || echo "gstack: setup failed; run 'cd ~/.claude/skills/gstack && ./setup' by hand" >&2
exit 0
