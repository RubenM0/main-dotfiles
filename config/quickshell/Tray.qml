// Tray icons. Right-click opens a small dropdown, same shape as DropDown.qml.
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

Rectangle {
  id: root

  property var theme
  property string font: "Hack Nerd Font"
  property var targetWindow

  property var activeItem: null
  property Item anchorItem: null
  property bool waitingToClose: false
  property int menuLoads: 0

  implicitHeight: 24
  implicitWidth: trayIcons.implicitWidth + 4
  radius: 12
  color: theme.bgSurface

  function menuEntries() {
    const children = menuReader.children
    return children && children.values ? children.values : []
  }

  function isQuitLabel(text) {
    const label = (text || "").replace(/&/g, "").replace(/[….]+$/, "").trim().toLowerCase()
    return label === "quit" || label === "exit" || label === "close"
      || label.startsWith("quit ") || label.startsWith("exit ")
  }

  // Prefer the app's own tray quit/exit
  function triggerQuit() {
    for (const entry of menuEntries()) {
      if (!entry || entry.isSeparator || entry.hasChildren || entry.enabled === false) continue
      if (!isQuitLabel(entry.text)) continue
      entry.triggered()
      return true
    }
    return false
  }

  function isSystemIcon(item) {
    return item && (item.category === Category.Hardware || item.category === Category.SystemServices)
  }

  function killActive() {
    const item = activeItem
    if (!item || !item.id || isSystemIcon(item)) return
    killProc.running = false
    killProc.command = ["pkill", "-x", "-TERM", item.id]
    killProc.running = true
  }

  function menuSettled() {
    if (menuEntries().length > 0) return true
    if (!activeItem || !activeItem.hasMenu) return true
    return menuLoads >= 2
  }

  function closeActive() {
    if (triggerQuit()) {
      waitingToClose = false
      return
    }
    if (!menuSettled()) {
      waitingToClose = true
      return
    }
    waitingToClose = false
    killActive()
  }

  function openFor(icon, item) {
    if (dropdown.visible && activeItem === item) {
      dropdown.visible = false
      return
    }

    activeItem = item
    anchorItem = icon
    waitingToClose = false

    const nextMenu = item && item.hasMenu ? item.menu : null
    const sameMenu = menuReader.menu === nextMenu && nextMenu !== null
    menuLoads = sameMenu ? 2 : 0
    menuReader.menu = nextMenu
    dropdown.visible = true
  }

  Process {
    id: killProc
    running: false
  }

  QsMenuOpener {
    id: menuReader

    onChildrenChanged: {
      root.menuLoads++
      if (!root.waitingToClose) return
      if (!root.menuSettled()) return
      root.waitingToClose = false
      if (!root.triggerQuit()) root.killActive()
    }
  }

  // There's an issue that some tray not display correctly.
  // https://github.com/quickshell-mirror/quickshell/issues/26
  // https://github.com/quickshell-mirror/quickshell/pull/777
  RowLayout {
    id: trayIcons
    anchors.centerIn: parent
    spacing: 2

    Repeater {
      model: SystemTray.items

      MouseArea {
        id: trayDelegate
        required property SystemTrayItem modelData

        function openNativeMenu() {
          menuAnchor.open()
        }

        Accessible.role: Accessible.Button
        Accessible.name: modelData.tooltipTitle || modelData.title || "System tray item"

        Layout.preferredWidth: 24
        Layout.preferredHeight: 24

        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

        onClicked: (mouse) => {
          if (mouse.button === Qt.LeftButton) {
            dropdown.visible = false
            modelData.activate()
          } else if (mouse.button === Qt.RightButton) {
            root.openFor(trayDelegate, modelData)
          } else if (mouse.button === Qt.MiddleButton) {
            modelData.secondaryActivate()
          }
        }

        IconImage {
          anchors.centerIn: parent
          source: trayDelegate.modelData.icon
          implicitSize: 16
        }

        QsMenuAnchor {
          id: menuAnchor
          menu: trayDelegate.modelData.menu

          anchor.window: trayDelegate.QsWindow.window
          anchor.adjustment: PopupAdjustment.Flip
          anchor.onAnchoring: {
            const window = trayDelegate.QsWindow.window
            const widgetRect = window.contentItem.mapFromItem(
              trayDelegate, 0, trayDelegate.height,
              trayDelegate.width, trayDelegate.height)
            menuAnchor.anchor.rect = widgetRect
          }
        }
      }
    }
  }

  // The window itself
  PopupWindow {
    id: dropdown
    visible: false
    anchor.window: root.targetWindow ? root.targetWindow : root.QsWindow.window
    anchor.item: root.anchorItem ? root.anchorItem : root
    implicitWidth: 130
    implicitHeight: menuContent.implicitHeight + 16
    anchor.rect.x: (root.anchorItem ? root.anchorItem.width : root.width) - implicitWidth
    anchor.rect.y: (root.anchorItem ? root.anchorItem.height : root.height) + 6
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
          model: root.activeItem && root.activeItem.hasMenu ? ["Close", "Menu"] : ["Close"]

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
              color: modelData === "Close" ? root.theme.accentRed : "#cdd6f4"
              font.pixelSize: 13
              font.family: root.font
            }

            MouseArea {
              id: itemArea
              anchors.fill: parent
              hoverEnabled: true
              onClicked: {
                if (modelData === "Close") {
                  root.closeActive()
                } else if (root.anchorItem) {
                  root.anchorItem.openNativeMenu()
                }
                dropdown.visible = false
              }
            }
          }
        }
      }
    }
  }
}
