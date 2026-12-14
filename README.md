# Word clock screensaver

A word clock (English and Italian) as a screensaver for Windows, macOS, Linux and any browser.
Nixie look: unlit letters sit dim on a dot grid, lit words glow from behind in an accent color.
Nothing moves, which is kind to OLED screens. Inspired by word clocks such as the QLOCKTWO;
it is an independent project and not affiliated with or endorsed by their makers.

![Word clock, Teenage Engineering colors, English](docs/te-en.png)

| Italian | Another theme (`theme=ice`) |
| --- | --- |
| ![Italian grid, 15:48](docs/te-it.png) | ![Ice theme, 10:25](docs/ice-en.png) |

The screenshots use the Teenage Engineering palette (`theme=ember`, the default). On Omarchy the colors
come from the active theme instead.

One shared face, thin wrappers per OS:

```
core/        time-to-words logic (plain JS, tested)          node core/wordclock.test.js
web/         the face: index.html, canvas, no dependencies   open it in any browser
platforms/
  windows/   .scr host, C# + WebView2                        built by CI, works on Windows 11
  macos/     .saver bundle, Swift + WKWebView                built by CI, works on the author's Mac
  linux/     kiosk browser + swayidle or xprintidle
  omarchy/   Quickshell daemon + lock screen design (original version)
```

## Try it

Open `web/index.html` in a browser. Press F11 for full screen.

Options go in the query string, the same for every platform:

| option | values |
| --- | --- |
| `lang` | `auto` (browser language), `en`, `it` |
| `theme` | `ember` (default), `ice`, `green`, `mono` |
| `accent`, `bg`, `fg`, `muted` | colors as `%23rrggbb`, override the theme |
| `footer`, `dots` | `0` hides the 12-step strip with time and date, or the four minute dots |
| `time` | `HH:MM`, freezes the clock, for previews |

Example: `web/index.html?lang=it&theme=ice&time=15:48`

## Install

**Windows.** Download `WordClock.scr` from the latest CI run or release, right-click, Install.
Needs the WebView2 runtime (already on Windows 11). Options: Screen Saver Settings, Settings, edits
`%APPDATA%\WordClockSaver\options.txt`, for example `lang=en&theme=ember` (`lang=auto` follows the system language).

**macOS.** Download `WordClock-macos.saver.zip`, unzip, then clear the download flag, because the bundle is not
notarized by Apple:

```
xattr -dr com.apple.quarantine WordClock.saver
open WordClock.saver
```

Or open it once, then System Settings, Privacy & Security, "Open Anyway". Control-click, Open no longer works on macOS 15.
If the screen stays black or shows an error message, please open an issue with the macOS version and the text shown.
Options: `defaults -currentHost write com.wordclock.saver query "lang=it&theme=ice"`.
Build it yourself on a Mac with `platforms/macos/build.sh`.

**Linux, any desktop.** Needs a Chromium-based browser and `swayidle` (Wayland) or `xprintidle` (X11):

```
platforms/linux/wordclock-saver.sh idle 300     # after 5 minutes idle
WORDCLOCK_QUERY="lang=it&theme=ice" platforms/linux/wordclock-saver.sh run
```

**Omarchy.** `platforms/omarchy/install.sh` (also `--screensaver-only`, `--lock-only`, `--remove`).
It starts a Quickshell daemon from `~/.config/hypr/autostart.lua`, replaces the built-in screensaver by setting
`idle.screensaver` to `0` in `shell.json` (backup saved), and adds a "Te Word Clock" lock design.
It follows the active Omarchy theme. Settings are in `platforms/omarchy/config.json` (hot-reloaded).

**Wallpaper Engine, Lively and similar.** Point them at `web/index.html`.

## Status

- `core/`, `web/` and `platforms/omarchy` are tested on Linux (the web face was checked in headless Chromium).
- `platforms/macos` runs on the author's Mac (installed from the CI artifact, with the Gatekeeper step above).
- `platforms/windows` runs on the author's Windows 11 PC (the .scr bundles `WebView2Loader.dll`).
- Only tested on one machine per platform, so reports of other versions or setups are welcome.
- MIT licensed (see `LICENSE`). The project name is still to be decided; the repo is renamed at the end.

## How it works

`core/wordclock.js` turns a time into lit words for each language grid (5-minute steps, hour rounds up from :35).
`web/index.html` draws the grid on a canvas: dim letters, then the lit ones with two glow passes.
The Windows and macOS hosts only show that page full screen and quit on input. The Omarchy version keeps its
own QML renderer and gets the same logic: `install.sh` prepends `.pragma library` to `core/wordclock.js`.

To add a language, add a grid, words and phrases to `core/wordclock.js` and a case to `core/wordclock.test.js`.
