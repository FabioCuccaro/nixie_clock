# Word clock for Omarchy

A QLOCKTWO-style word clock (English and Italian) as an Omarchy **screensaver** and **lock screen design**.
Nixie look: unlit letters sit dim on a dot grid, lit words glow from behind in the theme's accent color.
It follows the applied Omarchy theme (`~/.local/state/omarchy/current/theme/colors.toml`) and never moves.

## Install

```
./install.sh                     # screensaver + lock design
./install.sh --screensaver-only
./install.sh --lock-only
./install.sh --remove            # undo both, restore Omarchy's screensaver
```

- **Screensaver**: a Quickshell daemon (`qs -p .`) started from `~/.config/hypr/autostart.lua`.
  It replaces the built-in screensaver by setting `idle.screensaver` to `0` in `~/.config/omarchy/shell.json`
  (backup saved next to it). It respects stay-awake, the `screensaver-off` toggle and Wayland inhibitors.
- **Lock design**: symlinked into `~/.config/omarchy/lock-designs/`; pick "Te Word Clock" in the Lock Screen Explorer
  (`omarchy-shell lock explore`). Screensavers are not managed by the Explorer.

## Config (`config.json`, hot-reloaded)

| key | meaning |
| --- | --- |
| `timeoutSeconds` | idle time before the clock appears |
| `language` | `auto` (from locale), `en` or `it` |
| `fontFamily` | font for the dim letters |
| `showMinuteDots` | the four corner dots (minutes past the 5-minute slot) |
| `showFooter` | 12-step strip, time and date |
| `roles` | palette key per word kind: `intro`, `minute`, `hour`, `tail` |

Glyph look (thin wire face, hot core, halo) is set at the top of `WordClockFace.qml`
(`wireFont`, `wireWeight`, `coreWeight`, `glow`).

## Preview and tests

```
WORDCLOCK_PREVIEW=1 qs -p .     # shows the clock now; any key or click quits
node test.js                    # time-to-words logic
```
