#!/bin/bash
# Install or remove the word clock for the current user.
#   ./install.sh                     screensaver + lock screen design
#   ./install.sh --screensaver-only
#   ./install.sh --lock-only
#   ./install.sh --build-only        just generate WordClock.js (for WORDCLOCK_PREVIEW=1 qs -p .)
#   ./install.sh --remove            undo both (restores Omarchy's screensaver)
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE="$DIR/../../core/wordclock.js"
SHELL_JSON="$HOME/.config/omarchy/shell.json"
AUTOSTART="$HOME/.config/hypr/autostart.lua"
LOCK_DIR="$HOME/.config/omarchy/lock-designs"
SHARED="$LOCK_DIR/te-wordclock"
MARK="-- wordclock-screensaver"
LINE="o.launch_on_start(\"qs -p $DIR\") $MARK"

set_builtin_timeout() {
  local tmp
  tmp=$(mktemp)
  jq --argjson v "$1" '.idle.screensaver = $v' "$SHELL_JSON" >"$tmp"
  cp "$SHELL_JSON" "$SHELL_JSON.bak.$(date +%s)"
  mv "$tmp" "$SHELL_JSON"
}

stop_daemon() { for p in $(pgrep -f "[q]s -p $DIR" || true); do kill "$p" 2>/dev/null || true; done; }

# QML needs ".pragma library" on top of the shared core logic; the result is git-ignored.
build_logic() { { echo ".pragma library"; cat "$CORE"; } >"$DIR/WordClock.js"; }

install_screensaver() {
  build_logic
  grep -qF -- "$MARK" "$AUTOSTART" || echo "$LINE" >>"$AUTOSTART"
  set_builtin_timeout 0
  stop_daemon
  setsid qs -p "$DIR" >/dev/null 2>&1 &
  echo "Screensaver on: idle after $(jq -r '.timeoutSeconds' "$DIR/config.json")s (config.json)."
}

# The design imports the shared face through symlinks, so edits here apply live.
install_lock() {
  build_logic
  mkdir -p "$SHARED"
  for f in WordClockFace.qml ThemePalette.qml WordClock.js; do ln -sfn "$DIR/$f" "$SHARED/$f"; done
  ln -sfn "$DIR/lock/TeWordClock.qml" "$LOCK_DIR/TeWordClock.qml"
  echo "Lock design added: pick \"Te Word Clock\" in the Lock Screen Explorer (omarchy-shell lock explore)."
}

remove_all() {
  stop_daemon
  sed -i "\|$MARK|d" "$AUTOSTART"
  set_builtin_timeout "$(jq -r '.timeoutSeconds' "$DIR/config.json")"
  rm -f "$LOCK_DIR/TeWordClock.qml"
  rm -rf "$SHARED"
  rm -f "$DIR/WordClock.js"
  echo "Removed. Omarchy's screensaver restored."
}

case "${1:-}" in
  --remove) remove_all ;;
  --screensaver-only) install_screensaver ;;
  --lock-only) install_lock ;;
  --build-only) build_logic; echo "Generated $DIR/WordClock.js" ;;
  "") install_screensaver; install_lock ;;
  *) echo "Unknown option: $1" >&2; exit 1 ;;
esac
