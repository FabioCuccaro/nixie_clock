import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "WordClock.js" as WC

// Standalone word-clock screensaver. Idle detection comes from the compositor
// (respecting idle inhibitors); colors follow the current Omarchy theme.
ShellRoot {
  id: root

  readonly property bool preview: Quickshell.env("WORDCLOCK_PREVIEW") === "1"

  property bool active: false
  property bool configReady: false
  property var cfg: ({
    timeoutSeconds: 300,
    language: "auto",
    fontFamily: "JetBrainsMono Nerd Font",
    showMinuteDots: true,
    showFooter: true,
    roles: { intro: "accent", minute: "accent", hour: "accent", tail: "accent" }
  })
  readonly property string lang: WC.pick(cfg.language, Quickshell.env("LC_ALL") || Quickshell.env("LC_TIME") || Quickshell.env("LANG"))

  function show() {
    theme.reload()
    active = true
  }

  ThemePalette {
    id: theme
    polling: root.active
  }

  FileView {
    id: configFile
    path: Quickshell.shellPath("config.json")
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        root.cfg = Object.assign({}, root.cfg, JSON.parse(text()))
      } catch (e) {
        console.warn("wordclock: invalid config.json:", e)
      }
      root.configReady = true
    }
    onLoadFailed: root.configReady = true
  }

  // Omarchy's stay-awake indicator and screensaver toggle live as flag files.
  Process {
    id: gate
    command: ["bash", "-c", "[[ ! -e \"$HOME/.local/state/omarchy/indicators/stay-awake\" && ! -e \"$HOME/.local/state/omarchy/toggles/screensaver-off\" ]]"]
    onExited: function (code) {
      if (code === 0 && idle.isIdle) root.show()
    }
  }

  IdleMonitor {
    id: idle
    // Enabled only once the timeout is final; retiming a live monitor can stall it.
    enabled: !root.preview && root.configReady
    timeout: root.cfg.timeoutSeconds
    respectInhibitors: true
    onIsIdleChanged: {
      if (isIdle) gate.running = true
      else if (!grace.running) root.active = false
    }
  }

  // Showing the overlay can make the compositor report activity; give it a moment.
  Timer {
    id: grace
    interval: 1500
    running: root.active && !root.preview
    onTriggered: if (!idle.isIdle) root.active = false
  }

  Component.onCompleted: if (preview) show()

  Variants {
    model: root.active ? Quickshell.screens : []

    PanelWindow {
      id: win
      required property var modelData
      screen: modelData
      color: theme.colors.background
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "wordclock-screensaver"
      WlrLayershell.keyboardFocus: root.preview ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

      Item {
        anchors.fill: parent
        focus: root.preview
        Keys.onPressed: Qt.quit()

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.BlankCursor
          onClicked: if (root.preview) Qt.quit()
        }

        WordClockFace {
          anchors.fill: parent
          lang: root.lang
          palette: theme.colors
          fontFamily: root.cfg.fontFamily
          showMinuteDots: root.cfg.showMinuteDots
          showFooter: root.cfg.showFooter
          roles: root.cfg.roles
        }
      }
    }
  }
}
