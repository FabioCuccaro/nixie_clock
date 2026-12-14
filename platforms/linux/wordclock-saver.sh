#!/bin/bash
# Generic Linux screensaver: the shared web face in a kiosk browser, started by an idle daemon.
#   wordclock-saver.sh run                   show it now (any key or click quits: it grabs focus)
#   wordclock-saver.sh idle [seconds]        wait for idle, show, hide on activity
#                                            Wayland: swayidle (sway, Hyprland, river...). X11: xprintidle
# Options via env: WORDCLOCK_QUERY="lang=it&theme=ice"   BROWSER_BIN=chromium|google-chrome|brave
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PAGE="file://$ROOT/web/index.html?saver=1&${WORDCLOCK_QUERY:-}"
BROWSER_BIN="${BROWSER_BIN:-$(command -v chromium || command -v google-chrome-stable || command -v google-chrome || command -v brave || true)}"
[[ -n $BROWSER_BIN ]] || { echo "Needs a Chromium-based browser (set BROWSER_BIN)." >&2; exit 1; }
PROFILE="${XDG_RUNTIME_DIR:-/tmp}/wordclock-saver-profile"

show() {
  "$BROWSER_BIN" --user-data-dir="$PROFILE" --kiosk --app="$PAGE" --no-first-run \
    --disable-features=Translate --overscroll-history-navigation=0 >/dev/null 2>&1 &
  echo $! >"$PROFILE.pid"
}
hide() { [[ -f $PROFILE.pid ]] && kill "$(cat "$PROFILE.pid")" 2>/dev/null || true; rm -f "$PROFILE.pid"; }

case "${1:-run}" in
  run) show; wait ;;
  idle)
    secs="${2:-300}"
    if [[ -n ${WAYLAND_DISPLAY:-} ]] && command -v swayidle >/dev/null; then
      exec swayidle -w timeout "$secs" "$0 start" resume "$0 stop"
    elif command -v xprintidle >/dev/null; then
      shown=0
      while sleep 2; do
        idle=$(( $(xprintidle) / 1000 ))
        if (( idle >= secs && !shown )); then show; shown=1; fi
        if (( idle < 2 && shown )); then hide; shown=0; fi
      done
    else echo "Install swayidle (Wayland) or xprintidle (X11)." >&2; exit 1; fi ;;
  start) show ;;
  stop) hide ;;
  *) echo "usage: ${0##*/} run|idle [seconds]" >&2; exit 1 ;;
esac
