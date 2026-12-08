// name: TE Word Clock
// description: The time spelled out on OP-1 style key pads, in your theme's colors
//
// Same face as the word-clock screensaver (see install.sh, which links the
// shared files into te-wordclock/). A password field sits under the clock.
import QtQuick
import qs.Commons
import "te-wordclock"

DesignBase {
  id: lock
  inputItem: field.input

  readonly property real u: Math.min(width, height) / 100
  readonly property var wordRoles: ({ intro: "accent", minute: "accent", hour: "accent", tail: "accent" })
  readonly property var errorRoles: ({ intro: "urgent", minute: "urgent", hour: "urgent", tail: "urgent" })

  ThemePalette { id: theme }

  Rectangle { anchors.fill: parent; color: theme.colors.background }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: { lock.wakeRequested(); lock.forcePasswordFocus() }
    onPositionChanged: lock.wakeRequested()
  }

  WordClockFace {
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    height: Math.round(parent.height * 0.88)
    lang: Qt.locale().name.slice(0, 2) === "it" ? "it" : "en"
    palette: Object.assign({ urgent: Color.urgent }, theme.colors)
    fontFamily: lock.displayFont
    roles: lock.errorState ? lock.errorRoles : lock.wordRoles
  }

  PasswordField {
    id: field
    lock: lock
    anchors.horizontalCenter: parent.horizontalCenter
    y: Math.round(lock.height * 0.935 - height / 2)
    width: Math.round(lock.u * 30)
    height: Math.round(lock.u * 4.4)
    color: Qt.rgba(0, 0, 0, 0.35)
  }
}
