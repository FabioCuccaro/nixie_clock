# Technical notes

Details for people who want to build, change or extend the word clock. For installing and using it, see the [README](../README.md).

## Layout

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

## How it works

`core/wordclock.js` turns a time into lit words for each language grid (5-minute steps, hour rounds up from :35).
`web/index.html` draws the grid on a canvas: dim letters, then the lit ones with two glow passes.
The Windows and macOS hosts only show that page full screen and quit on input. The Omarchy version keeps its
own QML renderer and gets the same logic: `install.sh` prepends `.pragma library` to `core/wordclock.js`.

To add a language, add a grid, words and phrases to `core/wordclock.js` and a case to `core/wordclock.test.js`.

## Options

Options go in the query string of `web/index.html`, the same for every platform:

| option | values |
| --- | --- |
| `lang` | `auto` (browser language), `en`, `it` |
| `theme` | `ember` (default), `ice`, `green`, `mono` |
| `accent`, `bg`, `fg`, `muted` | colors as `%23rrggbb`, override the theme |
| `footer`, `dots` | `0` hides the 12-step strip with time and date, or the four minute dots |
| `time` | `HH:MM`, freezes the clock, for previews |

Example: `web/index.html?lang=it&theme=ice&time=15:48`

Each platform stores the same string in its own place:

- Windows: `%APPDATA%\WordClockSaver\options.txt`, for example `lang=en&theme=ember`.
- macOS: `defaults -currentHost write com.wordclock.saver query "lang=it&theme=ice"`.
- Linux: the `WORDCLOCK_QUERY` environment variable.
- Omarchy: `platforms/omarchy/config.json` (hot-reloaded).

## Building

**Tests**

```
node core/wordclock.test.js
```

**Windows** (.NET 8 SDK):

```
dotnet publish platforms/windows/WordClockSaver.csproj -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -o out
Copy-Item out/WordClock.exe out/WordClock.scr
```

`IncludeNativeLibrariesForSelfExtract` bundles the native `WebView2Loader.dll` inside the exe. Without it the `.scr`
fails on start with "Unable to load DLL 'WebView2Loader.dll'".

**macOS:** `platforms/macos/build.sh` on a Mac. The bundle is not notarized, so downloaded copies need
`xattr -dr com.apple.quarantine WordClock.saver` or System Settings, Privacy & Security, "Open Anyway".

CI (`.github/workflows/build.yml`) runs the tests and builds the Windows and macOS artifacts.

## Linux

Needs a Chromium-based browser and `swayidle` (Wayland) or `xprintidle` (X11):

```
platforms/linux/wordclock-saver.sh idle 300     # after 5 minutes idle
WORDCLOCK_QUERY="lang=it&theme=ice" platforms/linux/wordclock-saver.sh run
```

## Omarchy

`platforms/omarchy/install.sh` (also `--screensaver-only`, `--lock-only`, `--remove`).
It starts a Quickshell daemon from `~/.config/hypr/autostart.lua`, replaces the built-in screensaver by setting
`idle.screensaver` to `0` in `shell.json` (backup saved), and adds a "Te Word Clock" lock design.
It follows the active Omarchy theme. Settings are in `platforms/omarchy/config.json` (hot-reloaded).

## Status

- `core/`, `web/` and `platforms/omarchy` are tested on Linux (the web face was checked in headless Chromium).
- `platforms/macos` runs on the author's Mac (installed from the CI artifact).
- `platforms/windows` runs on the author's Windows 11 PC.
- Only tested on one machine per platform, so reports of other versions or setups are welcome.
