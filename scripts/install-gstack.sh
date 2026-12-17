#!/usr/bin/env bash
# Install gstack from vendor/gstack into ~/.claude/skills/gstack (Core-10 skills),
# then gstack's Chromium for the browser skills (/qa, /browse, ...).
# Run by the SessionStart hook in .claude/settings.json. Never fails the session.
# A stamp is written only after setup succeeds AND the Core-10 skills are linked,
# so a failed install is retried next session. Full log: ~/.claude/gstack-install.log
REPO="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
SRC="$REPO/vendor/gstack"
DEST="$HOME/.claude/skills/gstack"
STAMP="$DEST/.installed-from-vendor"
BROWSER_STAMP="$DEST/.browser-ok"
LOG="$HOME/.claude/gstack-install.log"
CORE="office-hours autoplan plan-ceo-review plan-eng-review review qa gstack-ship careful freeze unfreeze gstack-upgrade"

core_linked() {
  for s in $CORE; do [ -f "$HOME/.claude/skills/$s/SKILL.md" ] || return 1; done
}

# Chromium is a separate step: if its download fails, the skills stay installed
# and only the browser skills are unavailable. Retried every session until it works.
ensure_browser() {
  [ -f "$BROWSER_STAMP" ] && return 0
  out=$("$DEST/bin/gstack-browser-ensure" --quiet 2>>"$LOG" | tail -1)
  case "$out" in
    BROWSER_OK*) touch "$BROWSER_STAMP" ;;
    *) echo "gstack browser NOT available (/qa, /browse, ...): ${out:-no output}. Will retry next session. Log: $LOG" ;;
  esac
}

[ -f "$SRC/setup" ] || exit 0
if [ -f "$STAMP" ] && cmp -s "$SRC/VERSION" "$STAMP" && core_linked; then
  ensure_browser
  exit 0
fi
if ! command -v bun >/dev/null 2>&1; then
  echo "gstack NOT installed: bun not found (need Bun 1.4.2+). gstack skills are unavailable this session."
  exit 0
fi

mkdir -p "$HOME/.claude/skills"
{
  echo "=== $(date -u +%FT%TZ) installing gstack $(cat "$SRC/VERSION") from $SRC"
  rm -rf "$DEST" && cp -a "$SRC" "$DEST" &&
    (cd "$DEST" && ./setup --no-browser --no-plan-tune-hooks)
} >"$LOG" 2>&1
rc=$?

if [ $rc -eq 0 ] && core_linked; then
  cp "$SRC/VERSION" "$STAMP"
  ensure_browser
  exit 0
fi
rm -f "$STAMP"
echo "gstack install FAILED (setup exit $rc). Core-10 skills may be missing; will retry next session. Log: $LOG"
grep -iE "error|fail" "$LOG" | tail -5
exit 0
