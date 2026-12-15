# Word clock screensaver

A clock that tells the time in words, in English or Italian. It works as a screensaver on Windows, macOS and Linux,
and it also runs in any web browser.

Unlit letters stay dim, and the words of the current time glow in a soft color, like a nixie tube.
Nothing moves, which is kind to OLED screens. Inspired by word clocks such as the QLOCKTWO;
it is an independent project and not affiliated with or endorsed by their makers.

![Word clock, English](docs/te-en.png)

| Italian | Another theme |
| --- | --- |
| ![Italian grid, 15:48](docs/te-it.png) | ![Ice theme, 10:25](docs/ice-en.png) |

## Try it now

Open `web/index.html` in your browser and press F11 for full screen. Nothing to install.

## Install

**Windows**

1. Download `WordClock.scr` from the latest release.
2. Right-click it and choose **Install**.

It needs the WebView2 runtime, which Windows 11 already includes.

**macOS**

1. Download `WordClock-macos.saver.zip` and unzip it.
2. Open **Terminal** and run these two lines in the folder with the file:

   ```
   xattr -dr com.apple.quarantine WordClock.saver
   open WordClock.saver
   ```

macOS asks for this step because the app is not notarized by Apple. If the screen stays black or shows an error,
please open an issue with your macOS version and the text shown.

**Linux, Wallpaper Engine, Lively and others**

See [docs/TECHNICAL.md](docs/TECHNICAL.md). For wallpaper apps, point them at `web/index.html`.

## Change language and colors

- **Language:** English or Italian, or automatic (follows your system).
- **Themes:** `ember` (default), `ice`, `green`, `mono`.

On **Windows**, open Screen Saver Settings, pick Word Clock, click Settings, and edit the text file that opens.
For example, to get English with the default theme:

```
lang=en&theme=ember
```

On **macOS**, run this in Terminal:

```
defaults -currentHost write com.wordclock.saver query "lang=it&theme=ice"
```

More options (custom colors, hiding the date strip and minute dots) are listed in [docs/TECHNICAL.md](docs/TECHNICAL.md).

## Tested on

Windows 11, macOS (the author's Mac) and Omarchy. One machine per platform so far, so reports from other setups are welcome.

## For developers

How it works, building from source, options, Linux and Omarchy setup: [docs/TECHNICAL.md](docs/TECHNICAL.md).

MIT licensed (see `LICENSE`). The project name is still to be decided; the repo is renamed at the end.
