// MediaDropdown.qml
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris

Rectangle {
  id: root

  property var theme
  property string font: "Hack Nerd Font" 
  // The activePlayer from shell.qml
  property var player
  // For the PopupWindow anchor
  property var targetWindow
  // Overall size variable (I am lazy)
  property int baseSize: 18

  // Progress bar for media
  readonly property real progress: {
    if (!player || !player.length || player.length <= 0) return 0
    return player.position / player.length
  }

  // Time remaining text for media
  readonly property string remainingText: {
    if (!player || !player.length || player.length <= 0) return "--:--"
    const remainingTime = Math.max(0, player.length - player.position)
    const mins = Math.floor(remainingTime / 60)
    const secs = Math.floor(remainingTime % 60)
    return mins + ":" + (secs < 10 ? "0" : "") + secs
  }

  // Get the current position from the player
  FrameAnimation {
    running: root.player && root.player.playbackState === MprisPlaybackState.Playing
    onTriggered: if (root.player) root.player.positionChanged()
  }

  signal clicked()

  height: 24
  width: contentRow.width + 16
  radius: 12
  color: mouseArea.containsMouse ? theme.bgHover : theme.bgSurface
  visible: player !== null

  Behavior on color { ColorAnimation { duration: 120 } }

  Row {
    id: contentRow
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: parent.left
    anchors.leftMargin: 8
    spacing: baseSize * 0.6

    // Debug text
    /*
    Text {
      text: "Progress: " + Math.round(root.progress * 100) + "%"
      color: theme.textMuted
      font.pixelSize: 10
    }
    */

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: player && player.isPlaying ? "󰏤" : "󰐊"
      color: theme.accentPrimary
      font.pixelSize: 14
      font.family: root.font
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: {
        if (!player) return ""
        const artist = player.trackArtist || ""
        const title = player.trackTitle || ""
        return artist ? artist + " - " + title : title
      }
      color: theme.textPrimary
      font.pixelSize: 11
      font.family: root.font
      elide: Text.ElideRight
      // Keeps the bar static on media change
      width: 160 
    }
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }

  // The dropdown
  PopupWindow {
    id: dropdown
    visible: false
    anchor.window: root.targetWindow
    anchor.item: root
    anchor.rect.x: root.width - implicitWidth
    anchor.rect.y: root.height + 6
    // Main size value
    implicitWidth: baseSize * 25
    implicitHeight: contentColumn.implicitHeight + 24
    grabFocus: true
    color: "transparent"

    Rectangle {
      anchors.fill: parent
      color: theme.bgBase
      border.color: theme.bgBorder
      border.width: 1
      radius: 10

      ColumnLayout {
        id: contentColumn
        anchors.fill: parent
        anchors.margins: baseSize * 0.75
        spacing: baseSize * 0.6

        // Album art + info
        RowLayout {
          Layout.fillWidth: true
          Layout.topMargin: 4
          Layout.bottomMargin: 4
          spacing: baseSize * 0.5

          Rectangle {
            Layout.preferredWidth: baseSize * 5.5
            Layout.preferredHeight: baseSize * 5.5
            radius: 8
            color: theme.bgSurface
            clip: true

            Image {
              anchors.fill: parent
              anchors.margins: 2
              source: root.player ? root.player.trackArtUrl : ""
              fillMode: Image.PreserveAspectCrop
              asynchronous: true
            }
          }

          ColumnLayout {
            Layout.fillWidth: true
            spacing: baseSize * 0.6

            Text {
              Layout.fillWidth: true
              text: root.player ? (root.player.trackTitle || "Unknown Title") : ""
              color: theme.textPrimary
              font.pixelSize: baseSize - 2
              font.bold: true
              font.family: root.font
              elide: Text.ElideRight
            }

            Text {
              Layout.fillWidth: true
              text: root.player ? (root.player.trackArtist || "Unknown Artist") : ""
              color: theme.textSecondary
              font.pixelSize: baseSize - 4
              font.family: root.font
              elide: Text.ElideRight
            }

            // Progress bar
            Rectangle {
              Layout.fillWidth: true
              Layout.preferredHeight: 6
              radius: 3
              color: theme.bgSurface

              Rectangle {
                width: parent.width * root.progress
                height: parent.height
                radius: 3
                color: theme.accentPrimary
              }
            }

            // Remaining time
            Text {
              text: root.remainingText
              color: theme.textMuted
              font.pixelSize: 11
              font.family: root.font
            }
          }
        }

        // Control buttons
        RowLayout {
          Layout.alignment: Qt.AlignHCenter
          spacing: baseSize * 0.6

          // Previous
          Rectangle {
            Layout.preferredWidth: baseSize * 3
            Layout.preferredHeight: baseSize * 3
            radius: 16
            color: prevArea.containsMouse ? theme.bgHover : "transparent"

            Behavior on color { ColorAnimation { duration: 75 } }

            Text {
              anchors.centerIn: parent
              text: "󰒮"
              color: theme.textPrimary
              font.pixelSize: 28
              font.family: root.font
            }

            MouseArea {
              id: prevArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: if (root.player) root.player.previous()
            }
          }

          // Play / Pause
          Rectangle {
            Layout.preferredWidth: baseSize * 3
            Layout.preferredHeight: baseSize * 3
            radius: 16
            color: playArea.containsMouse ? theme.accentPrimary : theme.bgSurface

            Behavior on color { ColorAnimation { duration: 75 } }

            Text {
              anchors.centerIn: parent
              text: root.player && root.player.isPlaying ? "󰏤" : "󰐊"
              color: playArea.containsMouse ? theme.bgBase : theme.textPrimary
              font.pixelSize: 28
              font.family: root.font
            }

            MouseArea {
              id: playArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: if (root.player) root.player.togglePlaying()
            }
          }

          // Next
          Rectangle {
            Layout.preferredWidth: baseSize * 3
            Layout.preferredHeight: baseSize * 3
            radius: 16
            color: nextArea.containsMouse ? theme.bgHover : "transparent"

            Behavior on color { ColorAnimation { duration: 75 } }

            Text {
              anchors.centerIn: parent
              text: "󰒭"
              color: theme.textPrimary
              font.pixelSize: 28
              font.family: root.font
            }

            MouseArea {
              id: nextArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: if (root.player) root.player.next()
            }
          }
        }
      }
    }
  }

  // Expose a way to toggle the dropdown from outside
  function toggle() {
    dropdown.visible = !dropdown.visible
  }
}
