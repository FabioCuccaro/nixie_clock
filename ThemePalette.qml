import QtQuick
import Quickshell
import Quickshell.Io

// The active Omarchy theme's palette, re-read when the theme changes.
// `colors` holds every key of colors.toml (hex strings) over safe defaults.
Item {
  id: root
  visible: false
  width: 0
  height: 0

  readonly property string themeDir: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme"
  property var colors: ({
    background: "#1b1b1a",
    lighter_background: "#272726",
    foreground: "#e8e6df",
    muted: "#6b6a66",
    accent: "#ff5a1f",
    yellow: "#ffc619",
    cyan: "#3ec1d3",
    green: "#d4c23a",
    blue: "#9aa5b1",
    magenta: "#e8559a",
    red: "#ff5a1f"
  })

  // Re-read every few seconds while true.
  property bool polling: true

  // Call while the theme may have changed under us (the directory is swapped
  // wholesale on a theme change, which drops the file watch).
  function reload() { file.reload() }

  function parse(text) {
    var out = {}
    var re = /^\s*([a-z_]+)\s*=\s*["'](#[0-9a-fA-F]{6})["']/gm
    var m
    while ((m = re.exec(text)) !== null) out[m[1]] = m[2]
    return out
  }

  FileView {
    id: file
    path: root.themeDir + "/colors.toml"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.colors = Object.assign({}, root.colors, root.parse(text()))
  }

  Timer {
    interval: 5000
    repeat: true
    running: root.polling
    onTriggered: root.reload()
  }
}
