// Custom dropdown menu
import Quickshell
import QtQuick
import QtQuick.Layouts

Rectangle {
  id: root
  
  signal itemSelected(string name)

  // Custom properties
  property var targetWindow
  property string buttonText: "Menu"
  property var items: []

  width: 100
  height: 26
  radius: 6
  color: buttonMouseArea.containsMouse ? "#45475a" : "#313244"

  Text {
    anchors.centerIn: parent
    text: root.buttonText
    color: "#cdd6f4"
    font.pixelSize: 13
  }

  // Where can click and event
  MouseArea {
    id: buttonMouseArea
    anchors.fill: parent
    hoverEnabled: true
    onClicked: dropdown.visible = !dropdown.visible
  }

  // The window itself
  PopupWindow {
    id: dropdown
    visible: false
    anchor.window: root.targetWindow
    anchor.item: root
    implicitWidth: 130
    implicitHeight: menuContent.implicitHeight + 16
    anchor.rect.x: root.width - implicitWidth
    anchor.rect.y: root.height + 6
    grabFocus: true

    color: "transparent"

    Rectangle {
      anchors.fill: parent
      color: "#1e1e2e"
      border.color: "#45475a"
      border.width: 2
      radius: 8

      ColumnLayout {
        id: menuContent
        anchors.fill: parent
        anchors.margins: 8
        spacing: 4

        Repeater {
          model: root.items

          Rectangle {
            Layout.fillWidth: true
            height: 28
            radius: 4
            color: itemArea.containsMouse ? "#313244" : "transparent"

            Text {
              anchors.verticalCenter: parent.verticalCenter
              anchors.left: parent.left
              anchors.leftMargin: 8
              text: modelData
              color: "#cdd6f4"
              font.pixelSize: 13
            }

            MouseArea {
              id: itemArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: {
                root.itemSelected(modelData)
                dropdown.visible = false
              }
            }
          }
        }
      }
    }
  }
}
